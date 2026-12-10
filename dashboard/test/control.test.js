import { test } from "node:test";
import assert from "node:assert/strict";
import { spawn } from "node:child_process";
import { once } from "node:events";
import { randomUUID } from "node:crypto";
import { MongoClient } from "mongodb";
import WebSocket from "ws";
import { network, walk } from "../server/domain.js";
import { passwordHash } from "../server/db.js";

const gate = { id: "GATE", lat: 0, lng: 0, name: "द्वार", nameEn: "Gate" };
const bridge = { ...gate, id: "BRIDGE", lat: 0.006 };
const a = { ...gate, id: "A", lng: 0.001 },
  b = { ...gate, id: "B", lng: -0.003 };
const graph = network.parse({
  nodes: [gate, bridge, a, b],
  paths: [
    ["GATE", "BRIDGE"],
    ["BRIDGE", "A"],
    ["GATE", "B"],
  ].map(([start, end]) => ({ start, end, name: "पथ", nameEn: "Path" })),
});
test("shortest verified walking path, snap between nodes and closure", () => {
  const ks = [a, b].map((k) => ({ ...k, open: true, verified: true }));
  assert.equal(walk(graph, ks, gate).destination, "B");
  assert.equal(walk(graph, ks, { lat: 0, lng: -0.0015 }).destination, "B");
  assert.equal(walk(graph, ks, gate, "A").steps.length, 2);
  assert.equal(
    walk(
      graph,
      ks.map((k) => ({ ...k, verified: false })),
      gate,
    ),
    null,
  );
  const closed = structuredClone(graph);
  closed.paths[2].open = false;
  assert.equal(walk(closed, ks, gate).destination, "A");
  // Origin 60m off a node still routes when within 100m snap threshold.
  assert.equal(walk(graph, ks, { lat: 0.0005, lng: 0 }).destination, "B");
});

test(
  "Express and Mongo pilot with two phones and a control-room socket",
  { timeout: 30000 },
  async (t) => {
    const name = "kumbh_control_room_test_" + randomUUID().replaceAll("-", "");
    const uri = "mongodb://127.0.0.1:27017";
    const mongo = await new MongoClient(uri).connect(),
      db = mongo.db(name);
    assert.deepEqual(await db.listCollections().toArray(), []);
    const child = spawn(process.execPath, ["server/index.js"], {
      cwd: new URL("../", import.meta.url),
      env: {
        ...process.env,
        PORT: "0",
        HOST: "127.0.0.1",
        KUMBH_MONGO_URI: uri,
        KUMBH_MONGO_DB: name,
        KUMBH_CLIENT_WEB_DIR: "",
      },
      stdio: ["ignore", "pipe", "pipe"],
    });
    t.after(async () => {
      if (child.exitCode === null) {
        const stopped = once(child, "exit");
        child.kill();
        await stopped;
      }
      await db.dropDatabase();
      await mongo.close();
    });
    const [output] = await once(child.stdout, "data");
    const base = output
      .toString()
      .match(/http:\/\/[^\s]+/)[0]
      .replace("/admin", "");
    async function req(path, method = "GET", body, token) {
      return fetch(base + "/api/" + path, {
        method,
        headers: {
          ...(body ? { "content-type": "application/json" } : {}),
          ...(token ? { authorization: "Bearer " + token } : {}),
        },
        body: body ? JSON.stringify(body) : undefined,
      });
    }
    const salt = "00".repeat(16),
      password = "test-pilot-passphrase";
    await db
      .collection("operators")
      .insertOne({ _id: "tester", salt, digest: await passwordHash(password, salt) });
    assert.equal((await req("operations")).status, 401);
    assert.equal((await req("login", "POST", { username: "tester", password: "bad" })).status, 401);
    const { token } = await (await req("login", "POST", { username: "tester", password })).json();
    const dir = await (await req("directory")).json();
    assert.equal(dir.kendras.length, 9);
    for (const k of [a, b])
      assert.equal((await req("kendras/" + k.id, "PUT", { ...k, verified: true }, token)).status, 200);
    assert.equal((await req("kendras/A", "PUT", { ...a, verified: true }, token)).status, 409);
    await db.collection("networks").insertOne({ _id: "published", ...graph, revision: 1 });
    assert.equal((await (await req("route", "POST", gate)).json()).destination, "B");
    assert.equal((await req("paths/2", "PUT", { revision: 1, open: false }, token)).status, 200);
    assert.equal((await (await req("route", "POST", gate)).json()).destination, "A");
    const one = await (await req("sharing", "POST")).json(),
      two = await (await req("sharing", "POST")).json();
    const fix = { lat: 29.95, lng: 78.16, accuracy: 6, captured: Date.now() / 1000, sequence: 1 };
    assert.equal((await req("sharing/fix", "PUT", fix, one.token)).status, 200);
    assert.equal((await req("sharing/fix", "PUT", fix, one.token)).status, 409);
    assert.equal(
      (await req("sharing/fix", "PUT", { ...fix, captured: fix.captured - 70 }, two.token)).status,
      422,
    );
    assert.equal((await req("sharing/fix", "PUT", fix, two.token)).status, 200);
    const ws = new WebSocket(base.replace("http", "ws") + "/api/feed");
    t.after(() => ws.terminate());
    await once(ws, "open");
    async function update(msg) {
      const reading = once(ws, "message");
      ws.send(JSON.stringify(msg));
      return JSON.parse((await reading)[0]);
    }
    assert.equal((await update({ token })).live, 2);
    assert.equal((await update({ zoom: 12 })).list.length, 2);
    assert.equal((await update({ follow: one.code, search: " " + one.code + " " })).sessions[0].code, one.code);
    await db
      .collection("shares")
      .updateOne({ code: one.code }, { $set: { "fix.captured": Date.now() / 1000 - 61 } });
    await req("sharing/heartbeat", "POST", undefined, one.token);
    const staleFollow = await update({ follow: one.code, freshness: "live", search: "" });
    assert.equal(staleFollow.sessions[0].code, one.code);
    assert.equal(staleFollow.sessions[0].stale, true);
    assert.equal((await update({ search: one.code })).sessions[0].stale, true);
    assert.equal((await req("sharing", "DELETE", undefined, one.token)).status, 200);
    assert.equal((await update({ search: one.code })).sessions.length, 0);
    assert.equal((await req("sharing/fix", "PUT", fix, one.token)).status, 410);
    await db.collection("shares").updateOne({ code: two.code }, { $set: { purgeAt: new Date(0) } });
    assert.equal((await req("sharing/heartbeat", "POST", undefined, two.token)).status, 410);
    assert.equal((await update({})).live, 0);
    for (const path of ["/", "/admin", "/admin/"]) {
      const response = await fetch(base + path);
      assert.equal(response.status, 200);
      assert.match(await response.text(), /id="root"/);
    }
    assert.equal((await fetch(base + "/app/")).status, 404);
    const closed = once(ws, "close");
    await req("login", "DELETE", undefined, token);
    ws.send("{}");
    assert.equal((await closed)[0], 1008);
    assert.equal((await req("operations", "GET", undefined, token)).status, 401);
    const signOutAudit = await db.collection("audit").findOne({ action: "sign out" });
    assert.equal(signOutAudit.actor, "tester");
  },
);
