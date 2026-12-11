import { WebSocketServer, WebSocket } from "ws";
import { z } from "zod";
import { centres, db, log, sha } from "./db.js";
import { metres } from "./domain.js";
import {
  allowedOrigin,
  legacyEnabled,
  requestToken,
  resolveSession,
  validateNamedShares,
} from "./accounts.js";

const filter = z.object({
  west: z.number().default(-180),
  east: z.number().default(180),
  north: z.number().default(90),
  south: z.number().default(-90),
  zoom: z.number().min(0).max(24).default(10),
  search: z.string().max(12).default(""),
  follow: z.string().max(12).default(""),
  freshness: z.enum(["", "live", "stale"]).default(""),
  sector: z.string().max(100).default(""),
  nearby: z.string().max(40).default(""),
  role: z.enum(["", "yatri", "central_staff", "anonymous"]).default(""),
});
export async function operator(hash) {
  if (!legacyEnabled) return null;
  const session = await db
    .collection("logins")
    .findOne({ _id: hash, expires: { $gt: new Date() } });
  if (!session) return null;
  const user = await db
    .collection("operators")
    .findOne(
      { _id: session.name, digest: session.version },
      { projection: { _id: 1 } },
    );
  return user ? session.name : null;
}
function visibility(user) {
  if (!user) return { userId: { $exists: false } };
  if (user.role === "super_admin") return {};
  return {
    userId: { $exists: true },
    $or: [{ userId: user._id }, { scope: { $in: user.assignments || [] } }],
  };
}

async function viewer(hash, legacy) {
  if (legacy) {
    const name = await operator(hash);
    return name ? { name, user: null } : null;
  }
  const account = await resolveSession(hash);
  if (!["super_admin", "central_staff"].includes(account?.user.role))
    return null;
  return { name: account.user._id, user: account.user };
}

const countsByScope = new Map();
const markerProjection = {
  _id: 0,
  code: 1,
  fix: 1,
  role: 1,
  userId: 1,
  displayName: 1,
};

function countShares(base, scope, now, cache) {
  const cacheKey = JSON.stringify(scope);
  const saved = countsByScope.get(cacheKey);
  if (cache && saved && saved.expires > now) return saved.promise;
  const promise = db
    .collection("shares")
    .aggregate(
      [
        { $match: base },
        ...validateNamedShares(),
        {
          $group: {
            _id: { $ifNull: ["$role", "anonymous"] },
            live: {
              $sum: {
                $cond: [{ $gt: ["$fix.captured", now / 1000 - 60] }, 1, 0],
              },
            },
            stale: {
              $sum: {
                $cond: [
                  {
                    $and: [
                      { $ne: [{ $type: "$fix" }, "missing"] },
                      { $lte: ["$fix.captured", now / 1000 - 60] },
                    ],
                  },
                  1,
                  0,
                ],
              },
            },
            waiting: {
              $sum: { $cond: [{ $eq: [{ $type: "$fix" }, "missing"] }, 1, 0] },
            },
          },
        },
      ],
      { maxTimeMS: 1800 },
    )
    .toArray();
  if (cache) {
    if (countsByScope.size > 128) countsByScope.clear();
    countsByScope.set(cacheKey, { promise, expires: now + 750 });
  }
  return promise;
}

async function snapshot(v, user) {
  const now = Date.now(),
    search = v.search.trim().toUpperCase(),
    result = {
      at: now / 1000,
      live: 0,
      stale: 0,
      waiting: 0,
      sessions: [],
      list: [],
      clusters: [],
    };
  const buckets = new Map(),
    anchors = v.sector || v.nearby ? await centres() : [];
  const near = anchors.find((k) => k.id === v.nearby);
  const scope = visibility(user);
  const base = {
    purgeAt: { $gt: new Date(now) },
    endsAt: { $gt: new Date(now) },
    ...scope,
  };
  const query = { fix: { $exists: true } };
  if (v.role) query.role = v.role === "anonymous" ? { $exists: false } : v.role;
  if (search) query.code = { $regex: "^" + search.replace(/[^A-Z0-9]/g, "#") };
  else {
    query["fix.lat"] = { $gte: v.south, $lte: v.north };
    query["fix.lng"] = { $gte: v.west, $lte: v.east };
  }
  if (v.freshness) {
    query["fix.captured"] =
      v.freshness === "stale"
        ? { $lte: now / 1000 - 60 }
        : { $gt: now / 1000 - 60 };
  }
  const shares = db.collection("shares");
  const [counts, markers, followed] = await Promise.all([
    countShares(base, scope, now, user?.role === "super_admin"),
    shares
      .aggregate(
        [
          { $match: { ...base, ...query } },
          { $sort: { "fix.captured": -1, code: 1 } },
          { $limit: 1200 },
          ...validateNamedShares(),
          { $project: markerProjection },
        ],
        { maxTimeMS: 1800 },
      )
      .toArray(),
    v.follow
      ? shares
          .aggregate(
            [
              { $match: { ...base, code: v.follow, fix: { $exists: true } } },
              ...validateNamedShares(),
              { $project: markerProjection },
            ],
            { maxTimeMS: 1800 },
          )
          .next()
      : null,
  ]);
  if (followed && !markers.some(({ code }) => code === followed.code))
    markers.push(followed);
  result.byRole = Object.fromEntries(
    counts.map(({ _id, ...stats }) => [_id, stats]),
  );
  for (const countsForRole of counts) {
    result.live += countsForRole.live;
    result.stale += countsForRole.stale;
    result.waiting += countsForRole.waiting;
  }
  for (const { code, fix, role, userId, displayName } of markers) {
    const stale = now / 1000 - fix.captured >= 60;
    const followed = v.follow === code;
    if (!followed) {
      if (v.freshness && v.freshness !== (stale ? "stale" : "live")) continue;
      if (search && !code.startsWith(search)) continue;
      if (v.nearby && (!near || metres(fix, near) > 1000)) continue;
      if (v.sector) {
        const closest = anchors.reduce(
          (best, k) => (!best || metres(fix, k) < metres(fix, best) ? k : best),
          null,
        );
        if (closest?.sector !== v.sector) continue;
      }
      if (
        !search &&
        (fix.lat < v.south ||
          fix.lat > v.north ||
          fix.lng < v.west ||
          fix.lng > v.east)
      )
        continue;
    }
    const entry = {
      code,
      stale,
      ...fix,
      ...(userId ? { role, userId, displayName } : {}),
    };
    if (!search || code.startsWith(search)) result.list.push(entry);
    if (v.zoom >= 14 || search || followed) {
      result.sessions.push(entry);
      continue;
    }
    const cell = 360 / 2 ** (Math.floor(v.zoom) + 2);
    const id =
      Math.floor((fix.lat + 90) / cell) +
      ":" +
      Math.floor((fix.lng + 180) / cell);
    const bucket = buckets.get(id) ?? { count: 0, lat: 0, lng: 0 };
    bucket.count++;
    bucket.lat += fix.lat;
    bucket.lng += fix.lng;
    buckets.set(id, bucket);
  }
  result.list.sort((a, b) => b.captured - a.captured);
  if (result.list.length > 50) result.list.length = 50;
  result.clusters = [...buckets.values()].map((b) => ({
    count: b.count,
    lat: b.lat / b.count,
    lng: b.lng / b.count,
  }));
  return result;
}

export function attachFeed(server) {
  const wss = new WebSocketServer({
    server,
    path: "/api/feed",
    maxPayload: 4096,
  });
  wss.on("connection", (ws, request) => {
    if (!allowedOrigin(request)) return ws.close(1008);
    let hash = null,
      legacy = false,
      view = filter.parse({}),
      busy = false,
      scheduled = false,
      authenticating = false;
    const deadline = setTimeout(() => ws.close(1008), 8000);
    async function send() {
      if (!hash || ws.readyState !== WebSocket.OPEN) return;
      if (busy) {
        scheduled = true;
        return;
      }
      busy = true;
      try {
        const account = await viewer(hash, legacy);
        if (!account) {
          ws.close(1008);
          return;
        }
        const data = await snapshot(view, account.user);
        if (!(await viewer(hash, legacy))) return ws.close(1008);
        if (ws.readyState === WebSocket.OPEN) ws.send(JSON.stringify(data));
      } catch {
        ws.close(1011);
      } finally {
        busy = false;
        if (scheduled) {
          scheduled = false;
          void send();
        }
      }
    }
    const interval = setInterval(send, 2000);
    ws.on("message", async (raw) => {
      try {
        const msg = JSON.parse(raw);
        if (!hash) {
          if (authenticating) throw Error("Sign in first");
          authenticating = true;
          legacy = Boolean(msg.token);
          const candidate = sha(
            z
              .string()
              .regex(/^[\w-]{43}$/)
              .parse(msg.token || requestToken(request)),
          );
          const account = await viewer(candidate, legacy);
          if (!account) throw Error("Sign in first");
          await log(account.name, "open map");
          hash = candidate;
          clearTimeout(deadline);
          if (msg.view !== undefined) view = filter.parse(msg.view);
        } else {
          const next = filter.parse(msg),
            previous = view;
          view = next;
          if (next.follow && previous.follow !== next.follow) {
            const actor = await viewer(hash, legacy);
            if (!actor) throw Error("Sign in first");
            const now = new Date();
            const [target] = await db
              .collection("shares")
              .aggregate([
                {
                  $match: {
                    ...visibility(actor.user),
                    code: next.follow,
                    purgeAt: { $gt: now },
                    endsAt: { $gt: now },
                  },
                },
                ...validateNamedShares(),
                { $project: { userId: 1, code: 1 } },
              ])
              .toArray();
            if (target)
              await log(
                actor.name,
                "follow session",
                target.userId || target.code,
              );
          }
        }
        await send();
      } catch {
        ws.close(1008);
      }
    });
    ws.on("close", () => {
      clearTimeout(deadline);
      clearInterval(interval);
    });
    ws.on("error", () => ws.terminate());
  });
  return wss;
}

export async function locationSnapshot(req, res) {
  if (!["super_admin", "central_staff"].includes(req.user.role))
    return res.status(403).json({ detail: "Access denied" });
  const view = { ...req.query };
  for (const key of ["west", "east", "north", "south", "zoom"]) {
    if (typeof view[key] === "string" && view[key].trim())
      view[key] = Number(view[key]);
  }
  res.json(await snapshot(filter.parse(view), req.user));
}
