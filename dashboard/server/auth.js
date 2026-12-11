import { randomUUID } from "node:crypto";
import {
  generateAuthenticationOptions,
  generateRegistrationOptions,
  verifyAuthenticationResponse,
  verifyRegistrationResponse,
} from "@simplewebauthn/server";
import { Secret, TOTP } from "otpauth";
import sharp from "sharp";
import { z } from "zod";
import {
  accountsConfigured,
  browserRequest,
  challenges,
  consumeGrant,
  cookieName,
  cookieSettings,
  emailSchema,
  fail,
  grantFilter,
  issueGrant,
  makePassword,
  matchesPassword,
  nameSchema,
  passphrase,
  legacyEnabled,
  publicIdentity,
  registrationPhotos,
  requireAccount,
  revokeAccount,
  rotateSession,
  seal,
  sessions,
  shares,
  staffRoles,
  startSession,
  throttle,
  tokenSchema,
  unseal,
  users,
} from "./accounts.js";
import { db, log } from "./db.js";
import { otpSchema, queueMail, sendCode, verifyCode } from "./mail.js";

export const invitations = db.collection("staffInvitations");
const emailInput = z.object({ email: emailSchema });
const codeInput = emailInput.extend({ code: otpSchema });
const clientType = z.enum(["mobile", "web"]).default("web");
const loginInput = emailInput.extend({
  password: z.string().min(1).max(300),
  client: clientType,
});
const photoInput = z
  .string()
  .min(64)
  .max(780000)
  .regex(/^[A-Za-z0-9+/]+={0,2}$/);
const grantInput = z.object({ grant: tokenSchema });
const active = { status: "active", emailVerifiedAt: { $type: "date" } };
const verifiedOrBootstrap = {
  status: "active",
  $or: [
    { emailVerifiedAt: { $type: "date" } },
    { protectedAdmin: true, emailBootstrapPending: true },
  ],
};
const credentials = {
  displayName: 1,
  email: 1,
  password: 1,
  role: 1,
  assignments: 1,
  authVersion: 1,
  kendraCases: 1,
  mfa: 1,
  emailBootstrapPending: 1,
};

function clientFor(req, client) {
  if (
    client === "mobile" &&
    (req.headers.origin || req.headers["sec-fetch-site"])
  )
    throw fail(403, "Use browser sign-in");
  return client;
}

async function picture(input) {
  try {
    const image = sharp(Buffer.from(input, "base64"), {
      limitInputPixels: 4_000_000,
      failOn: "warning",
    });
    const { format, width, height, pages } = await image.metadata();
    if (
      !["jpeg", "png", "webp"].includes(format) ||
      width < 96 ||
      height < 96 ||
      pages > 1
    )
      throw Error("Unsupported image");
    return await image
      .rotate()
      .resize(640, 640, { fit: "inside", withoutEnlargement: true })
      .jpeg({ quality: 76 })
      .toBuffer();
  } catch {
    throw fail(422, "Invalid camera photo");
  }
}

async function checkedPassword(req, input, roles) {
  await throttle("login:ip:" + req.ip, 150, 600);
  await throttle("login:" + input.email, 12, 600);
  const loginStatus = roles.includes("super_admin")
    ? verifiedOrBootstrap
    : active;
  const user = await users.findOne(
    { email: input.email, ...loginStatus },
    { projection: credentials },
  );
  if (
    !(await matchesPassword(input.password, user?.password)) ||
    !roles.includes(user.role)
  )
    throw fail(401, "Invalid credentials");
  return user;
}

async function grantUser(kind, grant) {
  const row = await challenges.findOne(grantFilter(kind, grant));
  const user =
    row &&
    (await users.findOne(
      {
        _id: row.userId,
        authVersion: row.version,
        ...(kind === "enroll-email" ? verifiedOrBootstrap : active),
      },
      { projection: credentials },
    ));
  if (!user) throw fail(401, "Invalid or expired sign-in challenge");
  return { row, user };
}

function originConfig(req) {
  const configured = process.env.KUMBH_WEB_ORIGIN;
  const origin =
    configured || (req.secure ? "https://" : "http://") + req.headers.host;
  if (
    process.env.NODE_ENV === "production" &&
    (!configured || !origin.startsWith("https://"))
  )
    throw fail(503, "Passkey origin is unavailable");
  return { origin, rpID: new URL(origin).hostname };
}

function authenticator(user, secret) {
  return new TOTP({
    issuer: "Kumbh Help",
    label: user.email,
    secret,
    algorithm: "SHA1",
    digits: 6,
    period: 30,
  });
}

async function factorOptions(req, res, user, client, secret) {
  const kind = user.role === "super_admin" ? "passkey" : "totp";
  const enroll = !user.mfa;
  const fields = {
    userId: user._id,
    version: user.authVersion,
    client,
    enroll,
  };
  if (kind === "passkey") {
    const { origin, rpID } = originConfig(req);
    const options = enroll
      ? await generateRegistrationOptions({
          rpName: "Kumbh Help",
          rpID,
          userName: user.email,
          userDisplayName: user.displayName,
          userID: new TextEncoder().encode(user._id),
          attestationType: "none",
          authenticatorSelection: {
            userVerification: "required",
            residentKey: "preferred",
          },
        })
      : await generateAuthenticationOptions({
          rpID,
          userVerification: "required",
          allowCredentials: [
            { id: user.mfa.id, transports: user.mfa.transports },
          ],
        });
    const grant = await issueGrant(kind, {
      ...fields,
      origin,
      rpID,
      expectedChallenge: options.challenge,
    });
    return res.json({ factor: kind, grant, options, enroll });
  }
  const grant = await issueGrant(kind, {
    ...fields,
    ...(enroll ? { secret: seal(secret.base32) } : {}),
  });
  res.json({
    factor: kind,
    grant,
    enroll,
    ...(enroll ? { setupKey: secret.base32 } : {}),
  });
}

async function completePasskey(row, user, response) {
  const expected = {
    expectedChallenge: row.expectedChallenge,
    expectedOrigin: row.origin,
    expectedRPID: row.rpID,
    requireUserVerification: true,
  };
  if (row.enroll) {
    const result = await verifyRegistrationResponse({ ...expected, response });
    if (!result.verified || !result.registrationInfo)
      throw fail(401, "Passkey verification failed");
    const { id, publicKey, counter, transports } =
      result.registrationInfo.credential;
    return {
      kind: "passkey",
      id,
      publicKey: Buffer.from(publicKey).toString("base64url"),
      counter,
      transports,
    };
  }
  const result = await verifyAuthenticationResponse({
    ...expected,
    response,
    credential: {
      ...user.mfa,
      publicKey: new Uint8Array(Buffer.from(user.mfa.publicKey, "base64url")),
    },
  });
  if (!result.verified) throw fail(401, "Passkey verification failed");
  return { ...user.mfa, counter: result.authenticationInfo.newCounter };
}

function completeTotp(row, user, code) {
  const key = unseal(row.enroll ? row.secret : user.mfa.secret);
  const timestamp = Date.now();
  const delta = authenticator(user, Secret.fromBase32(key)).validate({
    token: otpSchema.parse(code),
    window: 1,
    timestamp,
  });
  const counter = Math.floor(timestamp / 30000) + delta;
  if (delta === null || (!row.enroll && counter <= user.mfa.counter))
    throw fail(401, "Invalid or already used authenticator code");
  return {
    kind: "totp",
    secret: row.enroll ? row.secret : user.mfa.secret,
    counter,
  };
}

export function addAuthRoutes(app) {
  app.use("/api/auth", browserRequest);
  app.get("/api/auth/config", (_req, res) =>
    res.json({
      accounts: accountsConfigured(),
      legacy: legacyEnabled,
      anonymousSharing: process.env.KUMBH_ANONYMOUS_SHARING !== "false",
    }),
  );
  for (const path of ["/register/start", "/register/resend"]) {
    app.post("/api/auth/yatri" + path, async (req, res) => {
      const { email } = emailInput.parse(req.body);
      const [existing, pending] = await Promise.all([
        users.findOne({ email }, { projection: { _id: 1 } }),
        invitations.findOne(
          { _id: email, expires: { $gt: new Date() } },
          { projection: { _id: 1 } },
        ),
      ]);
      await sendCode(req, email, "register", {}, !existing && !pending);
      res.status(202).json({});
    });
  }
  app.post("/api/auth/yatri/register/verify", async (req, res) => {
    const { email, code } = codeInput.parse(req.body);
    await verifyCode(req, email, "register", code);
    res.json({ grant: await issueGrant("register", { email }) });
  });
  app.post("/api/auth/yatri/register/complete", async (req, res) => {
    const input = grantInput
      .extend({
        displayName: nameSchema,
        password: passphrase,
        photo: photoInput,
      })
      .parse(req.body);
    const valid = grantFilter("register", input.grant);
    if (!(await challenges.findOne(valid)))
      throw fail(401, "Registration expired");
    await throttle("photo:register:" + req.ip, 60, 600);
    const photo = await picture(input.photo);
    const password = await makePassword(input.password);
    const row = await consumeGrant("register", input.grant);
    const now = new Date();
    const _id = randomUUID();
    await registrationPhotos.insertOne({ _id, bytes: photo, createdAt: now });
    await users.insertOne({
      _id,
      email: row.email,
      displayName: input.displayName,
      password,
      role: "yatri",
      status: "active",
      emailVerifiedAt: now,
      createdAt: now,
      authVersion: 1,
    });
    await registrationPhotos
      .updateOne({ _id }, { $set: { attached: true } })
      .catch(() =>
        console.error("Could not mark Kumbh registration photo as attached"),
      );
    res.status(201).json({});
  });
  app.post("/api/auth/yatri/login/start", async (req, res) => {
    const input = loginInput.parse(req.body);
    const client = clientFor(req, input.client);
    const user = await checkedPassword(req, input, ["yatri"]);
    res.json({
      grant: await issueGrant(
        "yatri-photo",
        { userId: user._id, version: user.authVersion, client },
        180,
      ),
    });
  });
  app.post("/api/auth/yatri/login/complete", async (req, res) => {
    const { grant, photo } = grantInput
      .extend({ photo: photoInput })
      .parse(req.body);
    const { row, user } = await grantUser("yatri-photo", grant);
    clientFor(req, row.client);
    await throttle("photo:login:" + user._id, 10, 300);
    await picture(photo);
    await consumeGrant("yatri-photo", grant);
    await startSession(req, res, user, row.client);
  });

  for (const [path, roles] of [
    ["staff", staffRoles],
    ["admin", ["super_admin"]],
  ]) {
    app.post("/api/auth/" + path + "/login", async (req, res) => {
      const input = loginInput.parse(req.body);
      const client = clientFor(req, input.client);
      if (path === "admin" && client !== "web")
        throw fail(403, "Use browser sign-in");
      const user = await checkedPassword(req, input, roles);
      if (!user.mfa) {
        await sendCode(
          req,
          user.email,
          "enroll",
          { userId: user._id, version: user.authVersion },
          true,
        );
        const grant = await issueGrant("enroll-email", {
          userId: user._id,
          version: user.authVersion,
          client,
        });
        return res.json({ factor: "email", grant });
      }
      await factorOptions(req, res, user, client);
    });
  }
  app.post("/api/auth/mfa/enroll", async (req, res) => {
    const { grant, code } = grantInput
      .extend({ code: otpSchema })
      .parse(req.body);
    const { row, user } = await grantUser("enroll-email", grant);
    clientFor(req, row.client);
    if (user.mfa) throw fail(409, "Sign-in factor already set up");
    const target = await verifyCode(req, user.email, "enroll", code);
    if (target.userId !== user._id || target.version !== user.authVersion)
      throw fail(401, "Invalid enrollment");
    await consumeGrant("enroll-email", grant);
    if (user.emailBootstrapPending) {
      await users.updateOne(
        {
          _id: user._id,
          authVersion: user.authVersion,
          ...verifiedOrBootstrap,
        },
        {
          $set: { emailVerifiedAt: new Date() },
          $unset: { emailBootstrapPending: "" },
        },
      );
    }
    await factorOptions(req, res, user, row.client, new Secret({ size: 20 }));
  });
  app.post("/api/auth/mfa/verify", async (req, res) => {
    const { grant, kind, code, response } = grantInput
      .extend({
        kind: z.enum(["totp", "passkey"]),
        code: otpSchema.optional(),
        response: z.record(z.string(), z.unknown()).optional(),
      })
      .parse(req.body);
    const { row, user } = await grantUser(kind, grant);
    clientFor(req, row.client);
    if (
      row.enroll === Boolean(user.mfa) ||
      (!row.enroll && user.mfa.kind !== kind)
    )
      throw fail(409, "Sign-in factor changed");
    await throttle("factor:" + user._id, 8, 300);
    let mfa;
    try {
      mfa =
        kind === "passkey"
          ? await completePasskey(row, user, response)
          : completeTotp(row, user, code);
    } catch {
      throw fail(401, "Sign-in factor verification failed");
    }
    await consumeGrant(kind, grant);
    const filter = row.enroll
      ? { mfa: { $exists: false } }
      : { "mfa.counter": user.mfa.counter };
    const saved = await users.updateOne(
      { _id: user._id, authVersion: user.authVersion, ...active, ...filter },
      { $set: { mfa } },
    );
    if (!saved.matchedCount) throw fail(409, "Sign-in factor changed");
    if (row.enroll) await log(user._id, "enroll sign-in factor");
    await startSession(req, res, user, row.client);
  });

  app.post("/api/auth/password/forgot", async (req, res) => {
    const { email } = emailInput.parse(req.body);
    const user = await users.findOne(
      { email, ...active },
      { projection: { authVersion: 1 } },
    );
    await sendCode(
      req,
      email,
      "reset",
      { userId: user?._id, version: user?.authVersion },
      Boolean(user),
    );
    res.status(202).json({});
  });
  app.post("/api/auth/password/verify", async (req, res) => {
    const { email, code } = codeInput.parse(req.body);
    const target = await verifyCode(req, email, "reset", code);
    res.json({ grant: await issueGrant("reset", target) });
  });
  app.post("/api/auth/password/reset", async (req, res) => {
    const input = grantInput.extend({ password: passphrase }).parse(req.body);
    await grantUser("reset", input.grant);
    await throttle("reset:ip:" + req.ip, 60, 600);
    const password = await makePassword(input.password);
    const row = await consumeGrant("reset", input.grant);
    const user = await users.findOneAndUpdate(
      { _id: row.userId, authVersion: row.version, ...active },
      {
        $set: { password, passwordChangedAt: new Date() },
        $inc: { authVersion: 1 },
      },
      { projection: { email: 1 } },
    );
    if (!user) throw fail(401, "Password reset expired");
    await revokeAccount(user._id, row.version);
    await log(user._id, "reset password");
    await queueMail(user.email, "changed").catch(() =>
      console.error("Could not queue Kumbh password-change email"),
    );
    res.json({});
  });

  app.post("/api/auth/staff/invitations/verify", async (req, res) => {
    const { email, code } = codeInput.parse(req.body);
    const target = await verifyCode(req, email, "invite", code);
    res.json({
      grant: await issueGrant("invite", { email, reference: target.reference }),
    });
  });
  app.post("/api/auth/staff/invitations/accept", async (req, res) => {
    const input = grantInput.extend({ password: passphrase }).parse(req.body);
    const row = await challenges.findOne(grantFilter("invite", input.grant));
    const invite =
      row &&
      (await invitations.findOne({
        _id: row.email,
        reference: row.reference,
        expires: { $gt: new Date() },
      }));
    if (!invite) throw fail(401, "Invitation expired");
    await throttle("invite:accept:" + req.ip, 60, 600);
    const password = await makePassword(input.password);
    await consumeGrant("invite", input.grant);
    const claimed = await invitations.findOneAndDelete({
      _id: row.email,
      reference: row.reference,
      expires: { $gt: new Date() },
    });
    if (!claimed) throw fail(401, "Invitation expired");
    const now = new Date();
    const { role, displayName, assignments, kendraCases } = claimed;
    const { insertedId } = await users.insertOne({
      _id: randomUUID(),
      email: row.email,
      password,
      role,
      displayName,
      assignments,
      kendraCases,
      status: "active",
      authVersion: 1,
      createdAt: now,
      emailVerifiedAt: now,
    });
    await log(insertedId, "accept staff invitation");
    res.status(201).json({});
  });
  app.get("/api/auth/me", requireAccount, (req, res) =>
    res.json({ account: publicIdentity(req.user) }),
  );
  app.post("/api/auth/refresh", requireAccount, rotateSession);
  app.delete("/api/auth/session", requireAccount, async (req, res) => {
    await sessions.deleteOne({ _id: req.session._id });
    await shares.deleteMany({ sessionHash: req.session._id });
    await log(req.user._id, "sign out");
    res.clearCookie(cookieName, cookieSettings(req)).json({});
  });
}
