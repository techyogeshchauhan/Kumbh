import { z } from "zod";

export const key = z.string().regex(/^[a-zA-Z0-9_-]{1,40}$/);
const label = z.string().trim().min(1).max(160);
export const point = z.object({ lat: z.number().min(-90).max(90), lng: z.number().min(-180).max(180) });
export const node = point.extend({ id: key, name: label, nameEn: label });
export const entrance = node.extend({
  sector: z.string().max(100).default(""),
  landmark: z.string().max(160).default(""),
  landmarkEn: z.string().max(160).default(""),
  hours: z.string().max(80).default(""),
  verified: z.boolean().default(false),
  open: z.boolean().default(true),
  revision: z.number().int().nonnegative().default(0),
});
const walkway = z.object({
  start: key,
  end: key,
  name: label,
  nameEn: label,
  open: z.boolean().default(true),
  oneWay: z.boolean().default(false),
  shape: z.array(point).max(2000).default([]),
});
export const network = z
  .object({ nodes: z.array(node).max(20000), paths: z.array(walkway).max(50000) })
  .refine((g) => {
    const ids = new Set(g.nodes.map((n) => n.id));
    return (
      ids.size === g.nodes.length &&
      g.paths.every((p) => ids.has(p.start) && ids.has(p.end) && p.start !== p.end)
    );
  }, "Check node IDs and walkway endpoints");

export function metres(a, b) {
  const rad = Math.PI / 180;
  const h =
    Math.sin(((b.lat - a.lat) * rad) / 2) ** 2 +
    Math.cos(a.lat * rad) * Math.cos(b.lat * rad) * Math.sin(((b.lng - a.lng) * rad) / 2) ** 2;
  return 12742000 * Math.asin(Math.sqrt(Math.min(1, h)));
}
function projection(o, a, b) {
  const scale = Math.cos((o.lat * Math.PI) / 180),
    x = (b.lng - a.lng) * scale,
    y = b.lat - a.lat;
  const t = Math.max(
    0,
    Math.min(1, ((o.lng - a.lng) * scale * x + (o.lat - a.lat) * y) / (x * x + y * y) || 0),
  );
  return { lat: a.lat + t * y, lng: a.lng + t * (b.lng - a.lng) };
}
function length(shape) {
  return shape.slice(1).reduce((sum, p, i) => sum + metres(shape[i], p), 0);
}

// Binary min-heap for shortest walking paths.
class Queue {
  items = [];
  push(entry) {
    const q = this.items;
    let i = q.length;
    while (i > 0) {
      const parent = (i - 1) >> 1;
      if (q[parent][0] <= entry[0]) break;
      q[i] = q[parent];
      i = parent;
    }
    q[i] = entry;
  }
  pop() {
    const q = this.items,
      first = q[0],
      last = q.pop();
    if (q.length) {
      let i = 0;
      while (i * 2 + 1 < q.length) {
        let child = i * 2 + 1;
        if (child + 1 < q.length && q[child + 1][0] < q[child][0]) child++;
        if (q[child][0] >= last[0]) break;
        q[i] = q[child];
        i = child;
      }
      q[i] = last;
    }
    return first;
  }
}

export function walk(graph, centres, origin, destination) {
  const nodes = new Map(graph.nodes.map((n) => [n.id, n]));
  const goals = new Set(
    centres
      .filter(
        (k) =>
          k.open &&
          k.verified &&
          (!destination || destination === k.id) &&
          nodes.has(k.id) &&
          metres(k, nodes.get(k.id)) <= 12,
      )
      .map((k) => k.id),
  );
  if (!goals.size) return null;
  const edges = new Map(graph.nodes.map((n) => [n.id, []]));
  const distance = new Map();
  let start,
    offset = Infinity,
    nearestNode,
    nearestOffset = Infinity,
    split;
  for (const n of graph.nodes) {
    const d = metres(origin, n);
    if (d < nearestOffset) {
      nearestNode = n.id;
      nearestOffset = d;
    }
    if (d < offset) {
      start = n.id;
      offset = d;
    }
  }
  function edge(a, b, path, shape) {
    edges.get(a).push({ to: b, path, shape, length: length(shape) });
  }
  for (const p of graph.paths) {
    if (!p.open) continue;
    const shape = [nodes.get(p.start), ...p.shape, nodes.get(p.end)];
    edge(p.start, p.end, p, shape);
    if (!p.oneWay) edge(p.end, p.start, p, shape.toReversed());
    for (let i = 1; i < shape.length; i++) {
      const snap = projection(origin, shape[i - 1], shape[i]),
        gap = metres(origin, snap);
      if (gap + 1 < offset) {
        offset = gap;
        split = { snap, i, p, shape };
      }
    }
  }
  if (offset > 100) return null;
  if (split) {
    const { snap, i, p, shape } = split;
    start = "@origin";
    nodes.set(start, { ...snap, name: p.name, nameEn: p.nameEn });
    edges.set(start, []);
    edge(start, p.end, p, [snap, ...shape.slice(i)]);
    if (!p.oneWay) edge(start, p.start, p, [snap, ...shape.slice(0, i).reverse()]);
    else if (nearestNode && nearestOffset <= 100 && nearestNode !== p.end) {
      const n = nodes.get(nearestNode);
      edge(start, nearestNode, p, [snap, n]);
    }
  }
  distance.set(start, offset);
  const previous = new Map(),
    queue = new Queue();
  queue.push([offset, start]);
  while (queue.items.length) {
    const [d, id] = queue.pop();
    if (d !== distance.get(id)) continue;
    if (goals.has(id)) {
      const steps = [];
      for (let back = id; back !== start;) {
        const { from, e } = previous.get(back),
          dest = nodes.get(back);
        steps.push({
          name: e.path.name,
          nameEn: e.path.nameEn,
          to: dest.name,
          toEn: dest.nameEn,
          metres: Math.round(e.length),
          points: e.shape.map((p) => [p.lat, p.lng]),
        });
        back = from;
      }
      return {
        destination: id,
        metres: Math.round(d),
        seconds: Math.round(d / 1.15),
        start: nodes.get(start),
        steps: steps.reverse(),
      };
    }
    for (const e of edges.get(id)) {
      const next = d + e.length;
      if (next < (distance.get(e.to) ?? Infinity)) {
        distance.set(e.to, next);
        previous.set(e.to, { from: id, e });
        queue.push([next, e.to]);
      }
    }
  }
  return null;
}
