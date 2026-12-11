import { chromium } from "playwright-core";
import { spawn } from "node:child_process";
import { once } from "node:events";
import { randomUUID, randomBytes } from "node:crypto";
import { mkdtemp, rm, rmdir, writeFile } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { MongoClient } from "mongodb";
import assert from "node:assert/strict";
import { passwordHash } from "../server/db.js";

const uri = "mongodb://127.0.0.1:27017",
  name = "kumbh_control_room_ui_" + randomUUID().replaceAll("-", "");
const client = await new MongoClient(uri).connect(),
  db = client.db(name);
assert.deepEqual(await db.listCollections().toArray(), []);
let server, browser, clientWebDir;
try {
  const pass = randomBytes(20).toString("hex"),
    salt = randomBytes(16).toString("hex");
  await db
    .collection("operators")
    .insertOne({ _id: "ui-pilot", salt, digest: await passwordHash(pass, salt) });
  clientWebDir = await mkdtemp(join(tmpdir(), "kumbh-client-web-"));
  await writeFile(join(clientWebDir, "index.html"), "<title>Pilgrim app fixture</title>");
  server = spawn(process.execPath, ["server/index.js"], {
    cwd: new URL("../", import.meta.url),
    env: {
      ...process.env,
      PORT: "0",
      HOST: "127.0.0.1",
      KUMBH_MONGO_URI: uri,
      KUMBH_MONGO_DB: name,
      KUMBH_CLIENT_WEB_DIR: clientWebDir,
    },
  });
  const base = (await once(server.stdout, "data"))[0]
    .toString()
    .match(/http:\/\/[^\s]+/)[0]
    .replace("/admin", "");
  browser = await chromium.launch({ channel: "chrome", headless: true });
  const page = await browser.newPage({ viewport: { width: 1440, height: 960 } });
  page.setDefaultTimeout(12000);
  const errors = [];
  const tileReferrers = [];
  if (!process.env.KUMBH_PREVIEW_FILE) {
    const tile = Buffer.from(
      "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jM1sAAAAASUVORK5CYII=",
      "base64",
    );
    await page.route("https://tile.openstreetmap.org/**", async (route) => {
      tileReferrers.push(await route.request().headerValue("referer"));
      await route.fulfill({ contentType: "image/png", body: tile });
    });
  }
  page.on("pageerror", (e) => errors.push(e.message));
  await page.goto(base + "/?source=bookmark#/public/kendra");
  await page.waitForURL(base + "/app/?source=bookmark#/public/kendra");
  assert.equal(await page.title(), "Pilgrim app fixture");
  await page.goto(base + "/#/admin");
  await page.waitForURL(base + "/admin#/admin");
  await page.getByRole("button", { name: "English", exact: true }).click();
  await page.getByLabel("Operator name").fill("ui-pilot");
  await page.locator("input[autocomplete=current-password]").fill(pass);
  await page.getByRole("button", { name: "Sign in", exact: true }).click();
  await page.locator(".connect i.green").waitFor();
  if (!process.env.KUMBH_PREVIEW_FILE) {
    await page.locator(".leaflet-tile-loaded").first().waitFor();
    assert.ok(tileReferrers.length > 0);
    assert.ok(tileReferrers.every((referer) => referer === base + "/"),
      "Map tile requests must identify the dashboard origin without exposing its path");
  }
  const device = await (await fetch(base + "/api/sharing", { method: "POST" })).json();
  const headers = { Authorization: "Bearer " + device.token, "Content-Type": "application/json" };
  await fetch(base + "/api/sharing/fix", {
    method: "PUT",
    headers,
    body: JSON.stringify({
      lat: 29.955,
      lng: 78.165,
      accuracy: 6,
      sequence: 1,
      captured: Date.now() / 1000,
    }),
  });
  await page.getByLabel("Find assistance code").fill(device.code);
  await page.locator(".session-list button").first().click();
  await page.getByText("Reported accuracy ±6 m").waitFor();
  if (process.env.KUMBH_PREVIEW_FILE) {
    await page.waitForFunction(() => {
      const tiles = [...document.querySelectorAll(".leaflet-tile-pane img")];
      return tiles.length > 0 && tiles.every(tile => tile.complete && tile.naturalWidth > 0);
    }, undefined, {timeout: 30000});
    await page.screenshot({ path: process.env.KUMBH_PREVIEW_FILE });
  }
  await fetch(base + "/api/sharing", { method: "DELETE", headers });
  await page.locator(".details").waitFor({ state: "hidden" });
  await page.getByRole("navigation").getByRole("button", { name: "Kendras" }).click();
  await page.getByRole("button", { name: "Add kendra" }).click();
  const form = page.getByRole("dialog");
  for (const [label, value] of [
    ["Kendra ID", "UI-TEST"],
    ["Hindi name", "परीक्षण"],
    ["English name", "UI test entrance"],
    ["Latitude", "29.95"],
    ["Longitude", "78.16"],
  ])
    await form.getByLabel(label, { exact: true }).fill(value);
  await form.getByRole("button", { name: "Preview entrance" }).click();
  await form.getByRole("button", { name: "Publish entrance" }).click();
  await page.getByRole("cell", { name: "UI-TEST", exact: true }).waitFor();
  assert.ok(await db.collection("kendras").findOne({ _id: "UI-TEST" }));
  await page.getByRole("navigation").getByRole("button", { name: "Operator activity" }).click();
  await page.getByRole("cell", { name: "publish entrance", exact: true }).waitFor();
  await page.setViewportSize({ width: 390, height: 820 });
  await page.getByRole("navigation").getByRole("button", { name: "Live map" }).click();
  assert.equal(
    await page.evaluate(() => document.documentElement.scrollWidth <= window.innerWidth),
    true,
  );
  await page.getByRole("button", { name: "Sign out" }).click();
  await page.getByLabel("Operator name").waitFor();
  assert.deepEqual(errors, []);
  console.log(
    "React browser check passed: bilingual sign-in, tile referrer, live marker, revocation, kendra preview and publication, audit, mobile layout, sign-out.",
  );
} finally {
  if (browser) await browser.close();
  if (server && server.exitCode === null) {
    const end = once(server, "exit");
    server.kill();
    await end;
  }
  if (clientWebDir) {
    await rm(join(clientWebDir, "index.html"), { force: true });
    await rmdir(clientWebDir);
  }
  await db.dropDatabase();
  await client.close();
}
