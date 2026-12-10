import express from "express";
import { createServer } from "node:http";
import { once } from "node:events";
import { randomBytes, timingSafeEqual } from "node:crypto";
import { fileURLToPath } from "node:url";
import { z } from "zod";
import { db, client, centres, graph, log, passwordHash, secret, sha, setup } from "./db.js";
import { entrance, key, point, walk } from "./domain.js";
import { attachFeed, operator } from "./feed.js";

const app = express();
app.disable("x-powered-by");
app.set(
  "trust proxy",
  process.env.KUMBH_TRUST_PROXY === "true"
    ? true
    : process.env.KUMBH_TRUST_PROXY || "loopback",
);
app.use("/api", (_req, res, next) => {
  res.set("Cache-Control", "no-store");
  next();
});
const origins = (process.env.KUMBH_ORIGINS || "").split(",").filter(Boolean);
app.use("/api", (req, res, next) => {
  if (origins.includes(req.get("Origin"))) {
    res.set("Access-Control-Allow-Origin", req.get("Origin")).vary("Origin");
    res.set("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE");
    res.set("Access-Control-Allow-Headers", "Content-Type, Authorization");
    if (req.method === "OPTIONS") return res.sendStatus(204);
  }
  next();
});
app.use(express.json({ limit: "128kb" }));
const fail = (code, message) => Object.assign(Error(message), { status: code });
const auth = (req) => sha((req.get("authorization") || "").match(/^Bearer (\S+)$/)?.[1] || "");
async function admin(req, _res, next) {
  req.operator = await operator(auth(req));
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
  limit(req, "login", 12);
  const { username, password } = z
    .object({ username: z.string().min(1).max(80), password: z.string().min(1).max(300) })
    .parse(req.body);
  const user = await db.collection("operators").findOne({ _id: username });
  const digest = await passwordHash(password, user?.salt ?? "00".repeat(16));
  if (!user || !timingSafeEqual(Buffer.from(digest, "hex"), Buffer.from(user.digest, "hex")))
    throw fail(401, "Invalid credentials");
  const token = secret();
  await db
    .collection("logins")
    .insertOne({
      _id: sha(token),
      name: username,
      version: user.digest,
      expires: new Date(Date.now() + 8 * 3600000),
    });
  res.json({ token });
});
app.delete("/api/login", async (req, res) => {
  const tokenHash = auth(req);
  const actor = tokenHash ? await operator(tokenHash) : null;
  await db.collection("logins").deleteOne({ _id: tokenHash });
  if (actor) await log(actor, "sign out");
  res.json({});
});
app.get("/api/directory", async (_req, res) => {
  const [kendras, g] = await Promise.all([centres(), graph()]);
  res.json({ kendras, nodes: g.nodes });
});
app.put("/api/kendras/:id", admin, async (req, res) => {
  const row = entrance.parse(req.body);
  if (req.params.id !== row.id) throw fail(422, "Kendra ID cannot change");
  const revision = row.revision++;
  if (revision === 0) await db.collection("kendras").insertOne({ _id: row.id, ...row });
  else {
    const saved = await db.collection("kendras").replaceOne({ _id: row.id, revision }, row);
    if (!saved.matchedCount) throw fail(409, "Refresh the directory and try again");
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
    paths: g.paths.map(({ start, end, name, nameEn, open }) => ({ start, end, name, nameEn, open })),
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
  await log(req.operator, open ? "open walkway" : "close walkway", p.start + "/" + p.end);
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
app.post("/api/sharing", async (req, res) => {
  limit(req, "share", 120);
  const token = secret(),
    now = Date.now(),
    endsAt = new Date(now + duration);
  for (;;) {
    const code = randomBytes(5).toString("hex").toUpperCase();
    try {
      await db
        .collection("shares")
        .insertOne({ _id: sha(token), code, endsAt, purgeAt: new Date(now + leaseMs) });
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
    active = { _id: auth(req), purgeAt: { $gt: now }, endsAt: { $gt: now } };
  const filter = fix
    ? {
        ...active,
        $or: [
          { fix: { $exists: false } },
          { "fix.sequence": { $lt: fix.sequence }, "fix.captured": { $lt: fix.captured } },
        ],
      }
    : active;
  const update = { purgeAt: { $min: ["$endsAt", new Date(now.getTime() + leaseMs)] } };
  if (fix) update.fix = { $literal: fix };
  if (!(await db.collection("shares").updateOne(filter, [{ $set: update }])).matchedCount) {
    if (fix && (await db.collection("shares").findOne(active))) throw fail(409, "Out-of-order fix");
    throw fail(410, "Session ended");
  }
  res.json({});
}
app.put("/api/sharing/fix", async (req, res) => {
  const fix = fixSchema.parse(req.body),
    now = Date.now() / 1000;
  if (fix.captured < now - 60 || fix.captured > now + 15) throw fail(422, "Old or future fix");
  await renew(req, res, fix);
});
app.post("/api/sharing/heartbeat", async (req, res) => renew(req, res, null));
app.delete("/api/sharing", async (req, res) => {
  await db.collection("shares").deleteOne({ _id: auth(req) });
  res.json({});
});
app.use("/api", (_req, res) => res.status(404).json({ detail: "Unknown endpoint" }));
const local = (p) => fileURLToPath(new URL(p, import.meta.url));
app.get("/brand/logo.png", (_req, res) => res.sendFile(local("../../assets/brand/kumbh_help_logo.png")));
app.get("/brand/ghat.webp", (_req, res) => res.sendFile(local("../../assets/brand/haridwar_dusk.webp")));
const clientWebDir = process.env.KUMBH_CLIENT_WEB_DIR;
if (clientWebDir) {
  app.use("/app", express.static(clientWebDir));
  app.get(["/", "/index.html"], (_req, res) => {
    // Hash bookmarks need to be redirected in the browser.
    res.type("html").send(`<!doctype html><meta charset="utf-8">
      <title>Kumbh Help</title>
      <script>
        const target = /^#\\/(public|staff|splash)(\\/|$)/.test(location.hash) ? "/app/" : "/admin";
        location.replace(target + location.search + location.hash);
      </script>
      <a href="/admin">Control room</a> · <a href="/app/">Pilgrim app</a>`);
  });
}
app.get(["/admin", "/admin/"], (_req, res) => res.sendFile(local("../dist/index.html")));
app.use(express.static(local("../dist/")));
app.use((e, _req, res, _next) => {
  const status = e instanceof z.ZodError ? 422 : e.code === 11000 ? 409 : e.status || 500;
  res
    .status(status)
    .json({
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
const server = createServer(app);
const port = Number(process.env.PORT || 8787),
  host = process.env.HOST || "127.0.0.1";
try {
  await once(server.listen(port, host), "listening");
} catch (error) {
  await client.close();
  if (error.code !== "EADDRINUSE") throw error;
  console.error(`Port ${port} is already in use. If the dashboard is running, open http://${host}:${port}/admin`);
  process.exit(1);
}
const sockets = attachFeed(server);
console.log("Kumbh MERN dashboard http://" + host + ":" + server.address().port + "/admin");
const close = () => {
  for (const ws of sockets.clients) ws.terminate();
  server.close(async () => {
    await client.close();
    process.exit(0);
  });
};
process.on("SIGINT", close);
process.on("SIGTERM", close);
