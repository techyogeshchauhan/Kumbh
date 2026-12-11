import express from "express";
import { createServer } from "node:http";
import { once } from "node:events";
import { randomBytes, timingSafeEqual } from "node:crypto";
import { fileURLToPath } from "node:url";
import { z } from "zod";
import {
  db,
  client,
  centres,
  graph,
  log,
  passwordHash,
  secret,
  sha,
  setup,
} from "./db.js";
import { entrance, key, point, walk } from "./domain.js";
import { attachFeed, locationSnapshot, operator } from "./feed.js";
import {
  allowedOrigin,
  browserRequest,
  legacyEnabled,
  requireAccount,
  requestToken,
  resolveSessionId,
  sessionForRequest,
  setupAccounts,
  startPhotoCleanup,
} from "./accounts.js";
import { addAuthRoutes, invitations } from "./auth.js";
import { setupMail, startMailWorker } from "./mail.js";
import { addPeopleRoutes } from "./people.js";
import { metres } from "./domain.js";

const app = express();
app.disable("x-powered-by");
app.use((_req, res, next) => {
  res.set({
    "X-Content-Type-Options": "nosniff",
    "X-Frame-Options": "DENY",
    "Referrer-Policy": "no-referrer",
    "Permissions-Policy": "camera=(self), geolocation=(self), microphone=()",
  });
  next();
});
app.set(
  "trust proxy",
  process.env.KUMBH_TRUST_PROXY === "true"
    ? true
    : process.env.KUMBH_TRUST_PROXY || "loopback",
);
app.use("/api", (req, res, next) => {
  res.set("Cache-Control", "no-store");
  if (process.env.NODE_ENV === "production" && !req.secure)
    return res.status(426).json({ detail: "HTTPS is required" });
  next();
});
const origins = (process.env.KUMBH_ORIGINS || "").split(",").filter(Boolean);
app.use("/api", (req, res, next) => {
  if (origins.includes(req.get("Origin"))) {
    res.set("Access-Control-Allow-Origin", req.get("Origin")).vary("Origin");
    res.set("Access-Control-Allow-Methods", "GET, POST, PUT, PATCH, DELETE");
    res.set(
      "Access-Control-Allow-Headers",
      "Content-Type, Authorization, X-Kumbh-Request",
    );
    if (req.method === "OPTIONS") return res.sendStatus(204);
  }
  next();
});
app.use(
  ["/api/auth/yatri/register/complete", "/api/auth/yatri/login/complete"],
  express.json({ limit: "800kb" }),
);
app.use(express.json({ limit: "128kb" }));
const fail = (code, message) => Object.assign(Error(message), { status: code });
const auth = (req) =>
  sha((req.get("authorization") || "").match(/^Bearer (\S+)$/)?.[1] || "");
async function admin(req, res, next) {
  const account = await sessionForRequest(req, true);
  if (account) {
    if (account.user.role !== "super_admin") throw fail(403, "Access denied");
    req.operator = account.user._id;
    return browserRequest(req, res, next);
  }
  req.operator = legacyEnabled ? await operator(auth(req)) : null;
  if (!req.operator) throw fail(401, "Sign in required");
  next();
}
const limits = new Map();
setInterval(() => {
  for (const [k, v] of limits) if (v.end <= Date.now()) limits.delete(k);
}, 60000).unref();
function limit(req, kind, max) {
  const k = kind + req.ip,
    now = Date.now();
  let v = limits.get(k);
  if (!v || v.end <= now) {
    v = { n: 0, end: now + 60000 };
    limits.set(k, v);
  }
  if (++v.n > max) throw fail(429, "Try again later");
}
app.post("/api/login", async (req, res) => {
  if (!legacyEnabled) throw fail(404, "Use the new sign-in");
  limit(req, "login", 12);
  const { username, password } = z
    .object({
      username: z.string().min(1).max(80),
      password: z.string().min(1).max(300),
    })
    .parse(req.body);
  const user = await db.collection("operators").findOne({ _id: username });
  const digest = await passwordHash(password, user?.salt ?? "00".repeat(16));
  if (
    !user ||
    !timingSafeEqual(
      Buffer.from(digest, "hex"),
      Buffer.from(user.digest, "hex"),
    )
  )
    throw fail(401, "Invalid credentials");
  const token = secret();
  await db.collection("logins").insertOne({
    _id: sha(token),
    name: username,
    version: user.digest,
    expires: new Date(Date.now() + 8 * 3600000),
  });
  res.json({ token });
});
app.delete("/api/login", async (req, res) => {
  if (!legacyEnabled) throw fail(404, "Use the new sign-in");
  const tokenHash = auth(req);
  const actor = tokenHash ? await operator(tokenHash) : null;
  await db.collection("logins").deleteOne({ _id: tokenHash });
  if (actor) await log(actor, "sign out");
  res.json({});
});
addAuthRoutes(app);
addPeopleRoutes(app);
app.get("/api/directory", async (_req, res) => {
  const [kendras, g] = await Promise.all([centres(), graph()]);
  res.json({ kendras, nodes: g.nodes });
});
app.put("/api/kendras/:id", admin, async (req, res) => {
  const row = entrance.parse(req.body);
  if (req.params.id !== row.id) throw fail(422, "Kendra ID cannot change");
  const revision = row.revision++;
  if (revision === 0)
    await db.collection("kendras").insertOne({ _id: row.id, ...row });
  else {
    const saved = await db
      .collection("kendras")
      .replaceOne({ _id: row.id, revision }, row);
    if (!saved.matchedCount)
      throw fail(409, "Refresh the directory and try again");
  }
  await log(req.operator, "publish entrance", row.id);
  res.json(row);
});
app.get("/api/operations", admin, async (_req, res) => {
  const [g, events] = await Promise.all([
    graph(),
    db
      .collection("audit")
      .find({}, { projection: { _id: 0 } })
      .sort({ at: -1 })
      .limit(25)
      .toArray(),
  ]);
  res.json({
    revision: g.revision,
    paths: g.paths.map(({ start, end, name, nameEn, open }) => ({
      start,
      end,
      name,
      nameEn,
      open,
    })),
    audit: events,
  });
});
app.put("/api/paths/:index", admin, async (req, res) => {
  if (!/^\d{1,5}$/.test(req.params.index)) throw fail(422, "Invalid path");
  const i = Number(req.params.index),
    { revision, open } = z
      .object({ revision: z.number().int().positive(), open: z.boolean() })
      .parse(req.body);
  const field = "paths." + i;
  const previous = await db
    .collection("networks")
    .findOneAndUpdate(
      { _id: "published", revision, [field]: { $exists: true } },
      { $set: { [field + ".open"]: open }, $inc: { revision: 1 } },
      { returnDocument: "before" },
    );
  if (!previous) throw fail(409, "Walking network changed");
  const p = previous.paths[i];
  await log(
    req.operator,
    open ? "open walkway" : "close walkway",
    p.start + "/" + p.end,
  );
  res.json({});
});
app.post("/api/route", async (req, res) => {
  const origin = point.extend({ destination: key.nullish() }).parse(req.body),
    [g, ks] = await Promise.all([graph(), centres()]);
  const route = walk(g, ks, origin, origin.destination);
  if (!route) throw fail(404, "No published walking route");
  res.json(route);
});
const leaseMs = 120000,
  duration = 1800000;
let scopeDirectory;
async function verifiedKendras() {
  if (!scopeDirectory || scopeDirectory.expires <= Date.now()) {
    const result = centres().then((rows) =>
      rows.filter((row) => row.verified && row.open),
    );
    scopeDirectory = { result, expires: Date.now() + 5000 };
  }
  return scopeDirectory.result;
}
app.post("/api/sharing", async (req, res) => {
  limit(req, "share", 120);
  if (!allowedOrigin(req)) throw fail(403, "Origin denied");
  const account = await sessionForRequest(req, true);
  if (!account && requestToken(req))
    throw fail(401, "Sign in again to share location");
  if (!account && process.env.KUMBH_ANONYMOUS_SHARING === "false")
    throw fail(401, "Sign in to share location");
  if (account && !["yatri", "central_staff"].includes(account.user.role))
    throw fail(403, "Location sharing is unavailable for this role");
  if (account && req.get("X-Kumbh-Request") !== "1")
    throw fail(403, "Request verification required");
  const token = secret(),
    grantHash = sha(token),
    now = Date.now(),
    staffMinutes = Math.max(
      30,
      Math.min(480, Number(process.env.KUMBH_STAFF_SHARE_MINUTES) || 120),
    ),
    endsAt = new Date(
      now +
        (account?.user.role === "central_staff"
          ? staffMinutes * 60000
          : duration),
    );
  for (;;) {
    const code = randomBytes(5).toString("hex").toUpperCase();
    try {
      const base = { code, endsAt, purgeAt: new Date(now + leaseMs) };
      const collection = db.collection("shares");
      if (account) {
        await collection.replaceOne(
          { _id: "user:" + account.user._id },
          {
            ...base,
            grantHash,
            userId: account.user._id,
            role: account.user.role,
            authVersion: account.user.authVersion,
            sessionHash: account.session._id,
            displayName: account.user.displayName,
            startedAt: new Date(now),
          },
          { upsert: true },
        );
      } else await collection.insertOne({ _id: grantHash, ...base });
    } catch (e) {
      if (e.code === 11000) continue;
      throw e;
    }
    return res.json({ token, code, expires: endsAt.getTime() / 1000 });
  }
});
const fixSchema = point.extend({
  accuracy: z.number().positive().max(5000),
  captured: z.number().positive(),
  sequence: z.number().int().positive(),
});
async function renew(req, res, fix) {
  const now = new Date(),
    hash = auth(req),
    collection = db.collection("shares"),
    active = {
      $or: [{ _id: hash }, { grantHash: hash }],
      purgeAt: { $gt: now },
      endsAt: { $gt: now },
    };
  const share = await collection.findOne(active, {
    projection: { sessionHash: 1, userId: 1 },
  });
  if (
    !share ||
    (share.sessionHash && !(await resolveSessionId(share.sessionHash)))
  )
    throw fail(410, "Session ended");
  const identity = {
    _id: share._id,
    ...(share.sessionHash ? { grantHash: hash } : {}),
    purgeAt: active.purgeAt,
    endsAt: active.endsAt,
  };
  const filter = fix
    ? {
        ...identity,
        $or: [
          { fix: { $exists: false } },
          {
            "fix.sequence": { $lt: fix.sequence },
            "fix.captured": { $lt: fix.captured },
          },
        ],
      }
    : identity;
  const update = {
    purgeAt: { $min: ["$endsAt", new Date(now.getTime() + leaseMs)] },
  };
  if (fix) {
    update.fix = { $literal: fix };
    if (share.userId) {
      const eligible = await verifiedKendras();
      const closest = eligible.reduce((best, k) => {
        const distance = metres(fix, k);
        return distance <= 3000 && (!best || distance < best.distance)
          ? { id: k.id, distance }
          : best;
      }, null);
      update.scope = { $literal: closest?.id ?? null };
    }
  }
  if (!(await collection.updateOne(filter, [{ $set: update }])).matchedCount) {
    if (fix && (await collection.findOne(identity)))
      throw fail(409, "Out-of-order fix");
    throw fail(410, "Session ended");
  }
  res.json({});
}
app.put("/api/sharing/fix", async (req, res) => {
  const fix = fixSchema.parse(req.body),
    now = Date.now() / 1000;
  if (fix.captured < now - 60 || fix.captured > now + 15)
    throw fail(422, "Old or future fix");
  await renew(req, res, fix);
});
app.post("/api/sharing/heartbeat", async (req, res) => renew(req, res, null));
app.delete("/api/sharing", async (req, res) => {
  const hash = auth(req);
  await db
    .collection("shares")
    .deleteOne({ $or: [{ _id: hash }, { grantHash: hash }] });
  res.json({});
});
app.get("/api/sharing/me", requireAccount, async (req, res) => {
  const now = new Date();
  const share = await db
    .collection("shares")
    .findOne(
      {
        userId: req.user._id,
        sessionHash: req.session._id,
        authVersion: req.user.authVersion,
        endsAt: { $gt: now },
        purgeAt: { $gt: now },
      },
      { projection: { code: 1, endsAt: 1, fix: 1 } },
    );
  res.json({ share });
});
app.get("/api/sharing/map", requireAccount, locationSnapshot);
app.use("/api", (_req, res) =>
  res.status(404).json({ detail: "Unknown endpoint" }),
);
const local = (p) => fileURLToPath(new URL(p, import.meta.url));
app.get("/brand/logo.png", (_req, res) =>
  res.sendFile(local("../../assets/brand/kumbh_help_logo.png")),
);
app.get("/brand/ghat.webp", (_req, res) =>
  res.sendFile(local("../../assets/brand/haridwar_dusk.webp")),
);
const clientWebDir = process.env.KUMBH_CLIENT_WEB_DIR;
if (clientWebDir) {
  app.use("/app", express.static(clientWebDir));
  app.get(["/", "/index.html"], (_req, res) => {
    // Hash bookmarks need to be redirected in the browser.
    res.type("html").send(`<!doctype html><meta charset="utf-8">
      <title>Kumbh Help</title>
      <script>
        const target = /^#\\/(public|staff|splash|auth|entry|account)(\\/|$)/.test(location.hash) ? "/app/" : "/admin";
        location.replace(target + location.search + location.hash);
      </script>
      <a href="/admin">Control room</a> · <a href="/app/">Pilgrim app</a>`);
  });
}
app.get(
  [
    "/admin",
    "/admin/",
    "/admin/login",
    "/admin/legacy",
    "/admin/yatris",
    "/admin/staff",
    "/staff/login",
    "/staff/dashboard",
  ],
  (_req, res) => res.sendFile(local("../dist/index.html")),
);
app.use(express.static(local("../dist/")));
app.use((e, _req, res, _next) => {
  const status =
    e instanceof z.ZodError ? 422 : e.code === 11000 ? 409 : e.status || 500;
  res.status(status).json({
    detail:
      status === 500
        ? "Service unavailable"
        : status === 422
          ? "Invalid input"
          : status === 409
            ? "Record changed or already exists"
            : e.message,
  });
});
await setup();
await Promise.all([
  setupAccounts(),
  setupMail(),
  invitations.createIndex({ expires: 1 }, { expireAfterSeconds: 0 }),
]);
const server = createServer(app);
const port = Number(process.env.PORT || 8787),
  host = process.env.HOST || "127.0.0.1";
try {
  await once(server.listen(port, host), "listening");
} catch (error) {
  await client.close();
  if (error.code !== "EADDRINUSE") throw error;
  console.error(
    `Port ${port} is already in use. If the dashboard is running, open http://${host}:${port}/admin`,
  );
  process.exit(1);
}
const sockets = attachFeed(server);
const stopMail = startMailWorker();
const stopPhotoCleanup = startPhotoCleanup();
console.log(
  "Kumbh MERN dashboard http://" +
    host +
    ":" +
    server.address().port +
    "/admin",
);
const close = () => {
  stopMail();
  stopPhotoCleanup();
  for (const ws of sockets.clients) ws.terminate();
  server.close(async () => {
    await client.close();
    process.exit(0);
  });
};
process.on("SIGINT", close);
process.on("SIGTERM", close);
