import assert from "node:assert/strict";
import { spawn } from "node:child_process";
import { randomBytes, randomUUID } from "node:crypto";
import { once } from "node:events";
import { setTimeout as delay } from "node:timers/promises";
import { test } from "node:test";
import { MongoClient } from "mongodb";
import { TOTP, Secret } from "otpauth";
import { chromium } from "playwright-core";
import sharp from "sharp";
import { SMTPServer } from "smtp-server";
import { WebSocket } from "ws";
import { makePassword } from "../server/accounts.js";

test(
  "Yatri photo and recovery, staff scopes, browser passkey and live-session revocation",
  { timeout: 90000 },
  async (t) => {
    const uri = "mongodb://127.0.0.1:27017";
    const name = "kumbh_control_room_rbac_" + randomUUID().replaceAll("-", "");
    const mongo = await new MongoClient(uri).connect();
    const db = mongo.db(name);
    const messages = [];
    const smtp = new SMTPServer({
      disabledCommands: ["STARTTLS", "AUTH"],
      onData(stream, session, callback) {
        let body = "";
        stream.on("data", (chunk) => {
          body += chunk;
        });
        stream.on("end", () => {
          const parts = body.split(/\r?\n\r?\n/);
          const headers = parts.shift();
          const text = parts.join("\n\n");
          const decoded = /content-transfer-encoding:\s*base64/i.test(headers)
            ? Buffer.from(text, "base64").toString()
            : text;
          messages.push({
            recipient: session.envelope.rcptTo[0].address,
            body: decoded,
          });
          callback();
        });
      },
    });
    await new Promise((resolve) => smtp.listen(0, "127.0.0.1", resolve));
    let child, browser;
    t.after(async () => {
      await browser?.close();
      if (child && child.exitCode === null) {
        const exit = once(child, "exit");
        child.kill();
        await exit;
      }
      await new Promise((resolve) => smtp.close(resolve));
      await db.dropDatabase();
      await mongo.close();
    });
    const sharedPassword = randomBytes(20).toString("base64url");
    const adminId = randomUUID();
    const browserTest = process.env.KUMBH_TEST_BROWSER === "true";
    await db.collection("users").insertOne({
      _id: adminId,
      email: "admin@example.test",
      displayName: "Pilot Admin",
      ...(browserTest
        ? { emailBootstrapPending: true }
        : { emailVerifiedAt: new Date() }),
      createdAt: new Date(),
      password: await makePassword(sharedPassword),
      status: "active",
      role: "super_admin",
      protectedAdmin: true,
      authVersion: 1,
    });
    child = spawn(process.execPath, ["server/index.js"], {
      cwd: new URL("../", import.meta.url),
      env: {
        ...process.env,
        PORT: "0",
        HOST: "127.0.0.1",
        NODE_ENV: "test",
        KUMBH_LEGACY_OPERATOR: "false",
        KUMBH_MONGO_URI: uri,
        KUMBH_MONGO_DB: name,
        KUMBH_CLIENT_WEB_DIR: "",
        KUMBH_AUTH_SECRET: randomBytes(32).toString("base64url"),
        KUMBH_WEB_ORIGIN: "",
        KUMBH_SMTP_HOST: "127.0.0.1",
        KUMBH_SMTP_PORT: String(smtp.server.address().port),
        KUMBH_SMTP_LOCAL_CAPTURE: "true",
        KUMBH_SMTP_SECURE: "false",
        KUMBH_SMTP_FROM: "mail@example.test",
        KUMBH_SMTP_USER: "",
        KUMBH_ANONYMOUS_SHARING: "false",
      },
      stdio: ["ignore", "pipe", "inherit"],
    });
    const [stdout] = await Promise.race([
      once(child.stdout, "data"),
      once(child, "exit").then(([code]) => {
        throw Error("Test server exited with " + code);
      }),
    ]);
    const base = String(stdout)
      .match(/http:\/\/[^\s]+/)[0]
      .replace("127.0.0.1", "localhost")
      .replace("/admin", "");
    async function req(path, method = "GET", body, options = {}) {
      return fetch(base + "/api/" + path, {
        method,
        headers: {
          "x-kumbh-request": "1",
          ...(body ? { "content-type": "application/json" } : {}),
          ...(options.token
            ? { authorization: "Bearer " + options.token }
            : {}),
          ...(options.cookie ? { cookie: options.cookie } : {}),
          ...(options.headers || {}),
        },
        body: body ? JSON.stringify(body) : undefined,
      });
    }
    async function expect(response, status) {
      const actual = await response;
      assert.equal(actual.status, status, actual.url);
      if (actual.headers.get("content-type")?.includes("application/json"))
        return actual.json();
      return actual;
    }
    async function codeFor(email, subject) {
      for (let i = 0; i < 60; i++) {
        const match = messages.find(
          (entry) => entry.recipient === email && entry.body.includes(subject),
        );
        const code = match?.body.match(/^\d{6}\r?$/m)?.[0].trim();
        if (code) return code;
        await delay(200);
      }
      const deliveries = await db
        .collection("mailOutbox")
        .find(
          {},
          {
            projection: { _id: 0, purpose: 1, state: 1, attempts: 1 },
          },
        )
        .toArray();
      throw Error(
        "Expected SMTP code was not captured. Inbox size " +
          messages.length +
          ", queue " +
          JSON.stringify(deliveries),
      );
    }
    const post = (path, body, status = 200, options = {}) =>
      expect(req(path, "POST", body, options), status);
    const read = (path, status, options = {}) =>
      expect(req(path, "GET", undefined, options), status);

    await post("login", {}, 404);
    await read("yatris", 401);
    await post("sharing", {}, 401);
    await post(
      "auth/yatri/register/start",
      { email: "denied@example.test" },
      403,
      { headers: { origin: "https://external.example" } },
    );

    // Drive privileged sign-in and passkey enrollment with Chrome's virtual authenticator.
    let admin;
    if (browserTest) {
      browser = await chromium.launch({ channel: "chrome", headless: true });
      const page = await browser.newPage();
      const cdp = await page.context().newCDPSession(page);
      await cdp.send("WebAuthn.enable");
      await cdp.send("WebAuthn.addVirtualAuthenticator", {
        options: {
          protocol: "ctap2",
          transport: "internal",
          hasResidentKey: true,
          hasUserVerification: true,
          isUserVerified: true,
          automaticPresenceSimulation: true,
        },
      });
      await page.goto(base + "/admin/login?lang=en");
      await page
        .getByLabel("Email", { exact: true })
        .fill("admin@example.test");
      await page.getByLabel("Password", { exact: true }).fill(sharedPassword);
      const loginResponse = page.waitForResponse((response) =>
        response.url().endsWith("/api/auth/admin/login"),
      );
      await page.getByRole("button", { name: "Sign in", exact: true }).click();
      assert.equal((await loginResponse).status(), 200);
      await page
        .getByLabel("Six-digit code")
        .fill(await codeFor("admin@example.test", "Set up your Kumbh Help"));
      await page.getByRole("button", { name: "Verify", exact: true }).click();
      await page.getByRole("button", { name: "Continue with passkey" }).click();
      await page.getByRole("heading", { name: "Live map" }).waitFor();
      await page.getByRole("button", { name: "Yatri Management" }).click();
      await page.getByText("No matching accounts").waitFor();
      await page.reload();
      await page.getByText("No matching accounts").waitFor();
      await page.getByRole("button", { name: "Sign out", exact: true }).click();
      await page
        .getByLabel("Email", { exact: true })
        .fill("admin@example.test");
      await page.getByLabel("Password", { exact: true }).fill(sharedPassword);
      await page.getByRole("button", { name: "Sign in", exact: true }).click();
      await page.getByRole("button", { name: "Continue with passkey" }).click();
      await page.getByRole("heading", { name: "Live map" }).waitFor();
      const signedIn = (await page.context().cookies()).find(
        (cookie) => cookie.name === "kumbh_session",
      );
      assert.equal(signedIn.httpOnly, true);
      admin = { cookie: "kumbh_session=" + signedIn.value };
    } else {
      const grant = randomBytes(32).toString("base64url");
      const { sha } = await import("../server/db.js");
      await db.collection("logins").insertOne({
        _id: "verified-admin-test-session",
        tokenHash: sha(grant),
        userId: adminId,
        authVersion: 1,
        client: "web",
        verifiedAt: new Date(),
        idleUntil: new Date(Date.now() + 600000),
        expires: new Date(Date.now() + 600000),
      });
      admin = { cookie: "kumbh_session=" + grant };
    }

    const { kendras } = await read("directory", 200);
    const [inside, outside] = kendras;
    for (const kendra of [inside, outside]) {
      await expect(
        req(
          "kendras/" + kendra.id,
          "PUT",
          { ...kendra, verified: true },
          admin,
        ),
        200,
      );
    }
    const email = "yatri@example.test";
    const photo = (
      await sharp({
        create: { width: 150, height: 150, channels: 3, background: "blue" },
      })
        .jpeg()
        .toBuffer()
    ).toString("base64");
    const signInPhoto = (
      await sharp({
        create: { width: 150, height: 150, channels: 3, background: "red" },
      })
        .jpeg()
        .toBuffer()
    ).toString("base64");
    await post("auth/yatri/register/start", { email }, 202);
    await post(
      "auth/yatri/login/start",
      { email, password: sharedPassword, client: "mobile" },
      401,
    );
    const code = await codeFor(email, "Verify your Kumbh Help");
    const attempts = await Promise.all(
      Array.from({ length: 2 }, () =>
        req("auth/yatri/register/verify", "POST", { email, code }),
      ),
    );
    assert.deepEqual(
      attempts.map((response) => response.status).sort(),
      [200, 401],
    );
    const { grant } = await attempts.find((response) => response.ok).json();
    await post(
      "auth/yatri/register/complete",
      { grant, displayName: "Pilot Yatri", password: sharedPassword },
      422,
    );
    await post(
      "auth/yatri/register/complete",
      {
        grant,
        displayName: "Pilot Yatri",
        password: sharedPassword,
        photo,
        role: "super_admin",
      },
      201,
    );
    const login = await post("auth/yatri/login/start", {
      email,
      password: sharedPassword,
      client: "mobile",
    });
    await post(
      "auth/yatri/login/complete",
      { ...login, photo: Buffer.alloc(150, 42).toString("base64") },
      422,
    );
    const yatri = await post("auth/yatri/login/complete", {
      ...login,
      photo: signInPhoto,
    });
    assert.equal(yatri.account.role, "yatri");
    await post("auth/yatri/login/complete", { ...login, photo }, 401);
    await read("admin/overview", 403, yatri);
    await read("sharing/map", 403, yatri);
    const uploaded = await read(
      "admin/yatris/" + yatri.account.id + "/photo",
      200,
      admin,
    );
    assert.equal(uploaded.headers.get("content-type"), "image/jpeg");
    const stored = sharp(Buffer.from(await uploaded.arrayBuffer()));
    assert.equal((await stored.metadata()).width, 150);
    const rgb = await stored.raw().toBuffer();
    assert(
      rgb[2] > rgb[0],
      "Sign-in photo must not replace the registration photo",
    );
    assert.equal(await db.collection("registrationPhotos").countDocuments(), 1);

    const staffEmail = "staff@example.test";
    await post(
      "admin/staff/invitations",
      {
        email: staffEmail,
        displayName: "Pilot Staff",
        role: "central_staff",
        assignments: [inside.id],
      },
      202,
      admin,
    );
    const invite = await post("auth/staff/invitations/verify", {
      email: staffEmail,
      code: await codeFor(staffEmail, "Your Kumbh Help staff invitation"),
    });
    await post(
      "auth/staff/invitations/accept",
      { ...invite, password: sharedPassword },
      201,
    );
    await post(
      "auth/admin/login",
      { email: staffEmail, password: sharedPassword },
      401,
    );
    const enrollment = await post("auth/staff/login", {
      email: staffEmail,
      password: sharedPassword,
      client: "mobile",
    });
    const setup = await post("auth/mfa/enroll", {
      grant: enrollment.grant,
      code: await codeFor(staffEmail, "Set up your Kumbh Help"),
    });
    const authenticator = new TOTP({
      secret: Secret.fromBase32(setup.setupKey),
    });
    const staff = await post("auth/mfa/verify", {
      grant: setup.grant,
      kind: "totp",
      code: authenticator.generate(),
    });
    assert.equal(staff.account.role, "central_staff");
    await read("admin/overview", 403, staff);
    await read("operations", 403, staff);
    await read("admin/yatris/" + yatri.account.id + "/photo", 403, staff);
    if (browser) {
      const page = await browser.newPage();
      await page.goto(base + "/staff/login?lang=en");
      await page.getByLabel("Email", { exact: true }).fill(staffEmail);
      await page.getByLabel("Password", { exact: true }).fill(sharedPassword);
      await page.getByRole("button", { name: "Sign in", exact: true }).click();
      await page
        .getByLabel("Six-digit code")
        .fill(authenticator.generate({ timestamp: Date.now() + 30_000 }));
      await page.getByRole("button", { name: "Verify", exact: true }).click();
      await page.waitForURL(base + "/staff/dashboard");
      assert.equal(
        await page.getByRole("button", { name: "Yatri lookup" }).count(),
        1,
      );
      assert.equal(
        await page.getByRole("button", { name: "Staff Management" }).count(),
        0,
      );
      await page.close();
    }

    const { token: yatriShare, code: yatriCode } = await post(
      "sharing",
      {},
      200,
      yatri,
    );
    const staffShare = await post("sharing", {}, 200, staff);
    const fix = (point, sequence = 1) => ({
      lat: point.lat,
      lng: point.lng,
      accuracy: 12,
      sequence,
      captured: Date.now() / 1000,
    });
    const update = (token, point, sequence, status = 200) =>
      expect(
        req("sharing/fix", "PUT", fix(point, sequence), { token }),
        status,
      );
    await update(yatriShare, outside);
    await update(staffShare.token, inside);
    assert.equal((await read("yatris", 200, staff)).items.length, 0);
    assert.equal(
      (await read("sharing/map?zoom=18", 200, staff)).sessions.length,
      1,
    );
    assert.equal(
      (await read("sharing/map?zoom=18", 200, admin)).sessions.length,
      2,
    );
    await update(yatriShare, inside, 2);
    const scoped = (await read("yatris", 200, staff)).items[0];
    assert.equal(scoped.id, yatri.account.id);
    assert.equal(scoped.email, undefined);
    assert.equal(
      (await read("sharing/map?zoom=18&role=yatri", 200, staff)).sessions[0]
        .code,
      yatriCode,
    );

    const socket = new WebSocket(base.replace("http", "ws") + "/api/feed", {
      headers: { Cookie: admin.cookie },
    });
    t.after(() => socket.terminate());
    await once(socket, "open");
    const updatePromise = once(socket, "message");
    socket.send(JSON.stringify({ view: { zoom: 18 } }));
    assert.equal(
      JSON.parse(String((await updatePromise)[0])).sessions.length,
      2,
    );

    const renewed = await post("auth/refresh", {}, 200, yatri);
    await read("auth/me", 401, yatri);
    await read("auth/me", 200, renewed);
    await update(yatriShare, inside, 3);
    const resetPassword = randomBytes(20).toString("base64url");
    await post("auth/password/forgot", { email }, 202);
    await post("auth/password/forgot", { email: "unknown@example.test" }, 202);
    const reset = await post("auth/password/verify", {
      email,
      code: await codeFor(email, "Reset your Kumbh Help"),
    });
    await post("auth/password/reset", { ...reset, password: resetPassword });
    await post(
      "auth/password/reset",
      { ...reset, password: resetPassword },
      401,
    );
    await read("auth/me", 401, renewed);
    await update(yatriShare, inside, 4, 410);
    assert.equal(
      (await read("sharing/map?zoom=18", 200, admin)).sessions.length,
      1,
    );
    assert(
      !messages.some((entry) => entry.recipient === "unknown@example.test"),
    );
    await post(
      "auth/yatri/login/start",
      { email, password: sharedPassword, client: "mobile" },
      401,
    );
    await post("auth/yatri/login/start", {
      email,
      password: resetPassword,
      client: "mobile",
    });
    await expect(
      req(
        "admin/users/" + staff.account.id + "/status",
        "PATCH",
        { status: "suspended" },
        admin,
      ),
      200,
    );
    await read("auth/me", 401, staff);
    await update(staffShare.token, inside, 2, 410);
    await expect(
      req(
        "admin/users/" + adminId + "/status",
        "PATCH",
        { status: "suspended" },
        admin,
      ),
      403,
    );
    await db.collection("users").insertMany(
      Array.from({ length: 29 }, (_, i) => ({
        _id: randomUUID(),
        displayName: "Population " + i,
        email: "row" + i + "@example.test",
        role: "yatri",
        status: "active",
        authVersion: 1,
        emailVerifiedAt: new Date(),
      })),
    );
    const first = await read("yatris", 200, admin);
    assert.equal(first.items.length, 25);
    assert(first.next);
    const second = await read("yatris?after=" + first.next, 200, admin);
    assert.equal(second.items.length, 5);
    assert.equal(second.next, null);
    assert.equal(
      new Set([...first.items, ...second.items].map((row) => row.id)).size,
      30,
    );
    assert.equal(
      (await read("yatris?q=Pilot%20Yatri&sharing=off", 200, admin)).items[0]
        .id,
      yatri.account.id,
    );
  },
);
