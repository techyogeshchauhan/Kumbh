import { WebSocketServer, WebSocket } from "ws";
import { z } from "zod";
import { centres, db, log, sha } from "./db.js";
import { metres } from "./domain.js";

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
});
export async function operator(hash) {
  const session = await db.collection("logins").findOne({ _id: hash, expires: { $gt: new Date() } });
  if (!session) return null;
  const user = await db
    .collection("operators")
    .findOne({ _id: session.name, digest: session.version }, { projection: { _id: 1 } });
  return user ? session.name : null;
}
async function snapshot(v) {
  const now = Date.now(),
    search = v.search.trim().toUpperCase(),
    result = { at: now / 1000, live: 0, stale: 0, waiting: 0, sessions: [], list: [], clusters: [] };
  const buckets = new Map(),
    anchors = v.sector || v.nearby ? await centres() : [];
  const near = anchors.find((k) => k.id === v.nearby);
  const active = db
    .collection("shares")
    .find(
      { purgeAt: { $gt: new Date(now) }, endsAt: { $gt: new Date(now) } },
      { projection: { _id: 0, code: 1, fix: 1 } },
    );
  for await (const { code, fix } of active) {
    if (!fix) {
      result.waiting++;
      continue;
    }
    const stale = now / 1000 - fix.captured >= 60;
    result[stale ? "stale" : "live"]++;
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
        (fix.lat < v.south || fix.lat > v.north || fix.lng < v.west || fix.lng > v.east)
      )
        continue;
    }
    const entry = { code, stale, ...fix };
    if (!search || code.startsWith(search)) result.list.push(entry);
    if (v.zoom >= 14 || search || followed) {
      result.sessions.push(entry);
      continue;
    }
    const cell = 360 / 2 ** (Math.floor(v.zoom) + 2);
    const id = Math.floor((fix.lat + 90) / cell) + ":" + Math.floor((fix.lng + 180) / cell);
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
  const wss = new WebSocketServer({ server, path: "/api/feed", maxPayload: 4096 });
  wss.on("connection", (ws) => {
    let hash = null,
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
        if (!(await operator(hash))) {
          ws.close(1008);
          return;
        }
        const data = await snapshot(view);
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
          const candidate = sha(z.string().min(20).max(128).parse(msg.token));
          const name = await operator(candidate);
          if (!name) throw Error("Sign in first");
          await log(name, "open map");
          hash = candidate;
          clearTimeout(deadline);
          if (msg.view !== undefined) view = filter.parse(msg.view);
        } else {
          const next = filter.parse(msg),
            previous = view;
          view = next;
          if (next.follow && previous.follow !== next.follow) {
            const actor = await operator(hash);
            if (!actor) throw Error("Sign in first");
            await log(actor, "follow session", next.follow);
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
