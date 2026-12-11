import {
  createCipheriv,
  createDecipheriv,
  createHmac,
  randomBytes,
  scrypt,
  timingSafeEqual,
} from "node:crypto";
import { promisify } from "node:util";
import { z } from "zod";
import { db, passwordHash, secret, sha } from "./db.js";

export const users = db.collection("users");
export const sessions = db.collection("logins");
export const challenges = db.collection("authChallenges");
export const shares = db.collection("shares");
export const registrationPhotos = db.collection("registrationPhotos");
export const legacyEnabled =
  process.env.KUMBH_LEGACY_OPERATOR === "true" ||
  (process.env.NODE_ENV !== "production" &&
    process.env.KUMBH_LEGACY_OPERATOR !== "false");
export const staffRoles = ["central_staff", "kendra_staff"];
export const emailSchema = z
  .string()
  .trim()
  .max(254)
  .toLowerCase()
  .pipe(z.email());
export const userIdSchema = z.uuid();
export const passphrase = z
  .string()
  .min(15)
  .max(300)
  .refine(
    (value) =>
      !/^(?:password|passphrase|qwerty|123456789012345|kumbhhelp)[\d!@#$]*$/i.test(
        value,
      ) && !/^(.)\1+$/su.test(value),
  );
export const nameSchema = z.string().trim().min(2).max(100);
export const tokenSchema = z.string().regex(/^[\w-]{43}$/);
export const cookieName = "kumbh_session";
export const fail = (status, message) =>
  Object.assign(new Error(message), { status });
export const expiresIn = (seconds) => new Date(Date.now() + seconds * 1000);
export const bearer = (req) =>
  req.headers.authorization?.match(/^Bearer ([\w-]{43})$/)?.[1];
const derive = promisify(scrypt);
let passwordJobs = 0;
const sessionLifetime = 8 * 3600;
const sessionIdle = 3600;
const validSecret = /^[\w-]{43}$/;
export const accountsConfigured = () =>
  validSecret.test(process.env.KUMBH_AUTH_SECRET || "");

function authKey() {
  const key = process.env.KUMBH_AUTH_SECRET || "";
  if (!accountsConfigured()) throw fail(503, "Account service is unavailable");
  return Buffer.from(key, "base64url");
}

export const keyedHash = (value) =>
  createHmac("sha256", authKey()).update(value).digest("hex");

export function seal(value) {
  const iv = randomBytes(12);
  const cipher = createCipheriv("aes-256-gcm", authKey(), iv);
  const data = Buffer.concat([cipher.update(value, "utf8"), cipher.final()]);
  return Buffer.concat([iv, cipher.getAuthTag(), data]).toString("base64url");
}

export function unseal(value) {
  const data = Buffer.from(value, "base64url");
  const cipher = createDecipheriv(
    "aes-256-gcm",
    authKey(),
    data.subarray(0, 12),
  );
  cipher.setAuthTag(data.subarray(12, 28));
  return Buffer.concat([
    cipher.update(data.subarray(28)),
    cipher.final(),
  ]).toString("utf8");
}

export async function makePassword(
  value,
  salt = randomBytes(16).toString("hex"),
) {
  if (passwordJobs >= 2) throw fail(503, "Sign-in service is busy");
  passwordJobs++;
  try {
    const digest = await derive(value, Buffer.from(salt, "hex"), 64, {
      N: 131072,
      r: 8,
      p: 1,
      maxmem: 160 * 1024 * 1024,
    });
    return { salt, digest: digest.toString("hex"), scheme: "scrypt-v2" };
  } finally {
    passwordJobs--;
  }
}

export async function matchesPassword(value, credential) {
  if (credential?.scheme === "scrypt-v1") {
    const digest = await passwordHash(value, credential.salt);
    return timingSafeEqual(
      Buffer.from(digest, "hex"),
      Buffer.from(credential.digest, "hex"),
    );
  }
  const { digest } = await makePassword(
    value,
    credential?.salt || "00".repeat(16),
  );
  return (
    credential?.scheme === "scrypt-v2" &&
    timingSafeEqual(
      Buffer.from(digest, "hex"),
      Buffer.from(credential.digest, "hex"),
    )
  );
}

const burst = db.collection("authLimits");
export async function throttle(key, maximum, seconds) {
  const window = Math.floor(Date.now() / (seconds * 1000));
  const _id = keyedHash("limit:" + key + ":" + seconds + ":" + window);
  try {
    const row = await burst.findOneAndUpdate(
      { _id },
      {
        $inc: { count: 1 },
        $setOnInsert: { expires: new Date((window + 2) * seconds * 1000) },
      },
      { upsert: true, returnDocument: "after" },
    );
    if (row.count > maximum) throw fail(429, "Try again later");
  } catch (error) {
    if (error.code !== 11000) throw error;
    throw fail(429, "Try again later");
  }
}

export async function issueGrant(kind, fields = {}, seconds = 300) {
  const token = secret();
  await challenges.insertOne({
    _id: sha(token),
    kind,
    expires: expiresIn(seconds),
    ...fields,
  });
  return token;
}

export function grantFilter(kind, token) {
  return { _id: sha(token), kind, expires: { $gt: new Date() } };
}

export async function consumeGrant(kind, token, extra = {}) {
  const row = await challenges.findOneAndDelete({
    ...grantFilter(kind, token),
    ...extra,
  });
  if (!row) throw fail(401, "Challenge expired or already used");
  return row;
}

export function requestToken(req) {
  return (
    bearer(req) ||
    req.headers.cookie
      ?.split(/;\s*/)
      .find((part) => part.startsWith(cookieName + "="))
      ?.slice(cookieName.length + 1)
  );
}

export function cookieSettings(req) {
  return {
    httpOnly: true,
    sameSite: "lax",
    secure: req.secure || process.env.NODE_ENV === "production",
    path: "/",
  };
}

export function allowedOrigin(req) {
  const origin = req.headers.origin;
  const expected =
    process.env.KUMBH_WEB_ORIGIN ||
    (req.secure ? "https://" : "http://") + req.headers.host;
  return !origin || origin === expected;
}

export function browserRequest(req, _res, next) {
  if (!allowedOrigin(req)) throw fail(403, "Origin denied");
  if (
    !["GET", "HEAD", "OPTIONS"].includes(req.method) &&
    req.get("X-Kumbh-Request") !== "1"
  )
    throw fail(403, "Request verification required");
  next();
}

const identityProjection = {
  displayName: 1,
  email: 1,
  role: 1,
  assignments: 1,
  kendraCases: 1,
  authVersion: 1,
  status: 1,
};

export function publicIdentity(user) {
  return {
    id: user._id,
    displayName: user.displayName,
    email: user.email,
    role: user.role,
    assignments: user.assignments || [],
    kendraCases: user.kendraCases === true,
  };
}

async function readSession(identity, touch = false) {
  const now = new Date();
  const session = await sessions.findOne({
    ...identity,
    userId: { $exists: true },
    expires: { $gt: now },
    idleUntil: { $gt: now },
  });
  if (!session) return null;
  const user = await users.findOne(
    {
      _id: session.userId,
      authVersion: session.authVersion,
      status: "active",
      emailVerifiedAt: { $type: "date" },
    },
    { projection: identityProjection },
  );
  if (!user) return null;
  if (
    touch &&
    session.idleUntil.getTime() - now.getTime() < (sessionIdle - 60) * 1000
  ) {
    await sessions.updateOne(
      { _id: session._id, idleUntil: { $gt: now } },
      {
        $max: {
          idleUntil: new Date(
            Math.min(
              session.expires.getTime(),
              expiresIn(sessionIdle).getTime(),
            ),
          ),
        },
      },
    );
  }
  return { user, session };
}

export function resolveSession(hash, touch = false) {
  return readSession({ tokenHash: hash }, touch);
}

export function resolveSessionId(id) {
  return readSession({ _id: id });
}

export function sessionForRequest(req, touch = false) {
  const token = requestToken(req);
  return token && validSecret.test(token)
    ? resolveSession(sha(token), touch)
    : null;
}

export async function requireAccount(req, _res, next) {
  const account = await sessionForRequest(req, true);
  if (!account) throw fail(401, "Sign in required");
  Object.assign(req, account);
  next();
}

export function allowRoles(...roles) {
  return (req, _res, next) => {
    if (!roles.includes(req.user.role)) throw fail(403, "Access denied");
    next();
  };
}

export const requireAdmin = allowRoles("super_admin");
export function requireRecentAdmin(req, _res, next) {
  if (Date.now() - req.session.verifiedAt.getTime() > 15 * 60 * 1000)
    throw fail(403, "Sign in again before changing access");
  next();
}

export async function startSession(req, res, user, client) {
  const previous = client === "web" ? await sessionForRequest(req) : null;
  const token = secret();
  const expires = expiresIn(sessionLifetime);
  await sessions.insertOne({
    _id: secret(),
    tokenHash: sha(token),
    userId: user._id,
    authVersion: user.authVersion,
    client,
    verifiedAt: new Date(),
    expires,
    idleUntil: expiresIn(sessionIdle),
  });
  if (previous) {
    await sessions.deleteOne({ _id: previous.session._id });
    await shares.deleteMany({ sessionHash: previous.session._id });
  }
  if (client === "web")
    res.cookie(cookieName, token, { ...cookieSettings(req), expires });
  res.json({
    account: publicIdentity(user),
    ...(client === "mobile" ? { token } : {}),
  });
}

export async function rotateSession(req, res) {
  const token = secret();
  const { _id, tokenHash, expires, client } = req.session;
  const result = await sessions.updateOne(
    { _id, tokenHash, expires: { $gt: new Date() } },
    { $set: { tokenHash: sha(token) } },
  );
  if (!result.matchedCount) throw fail(409, "Session already refreshed");
  if (client === "web")
    res.cookie(cookieName, token, { ...cookieSettings(req), expires });
  res.json({
    account: publicIdentity(req.user),
    ...(client === "mobile" ? { token } : {}),
  });
}

export async function revokeAccount(userId, version) {
  // Version-qualified cleanup cannot remove a fresh login created after an account change.
  await Promise.all([
    sessions.deleteMany({ userId, authVersion: version }),
    shares.deleteMany({ userId, authVersion: version }),
  ]);
}

// A writer may race revocation. Read eligibility always follows the issuing session
// and current account version, independently of asynchronous document cleanup.
export function validateNamedShares() {
  const now = new Date();
  return [
    {
      $lookup: {
        from: "logins",
        localField: "sessionHash",
        foreignField: "_id",
        pipeline: [
          { $match: { expires: { $gt: now }, idleUntil: { $gt: now } } },
          { $project: { _id: 1 } },
        ],
        as: "ownerSession",
      },
    },
    {
      $lookup: {
        from: "users",
        localField: "userId",
        foreignField: "_id",
        let: { version: "$authVersion" },
        pipeline: [
          {
            $match: {
              status: "active",
              $expr: { $eq: ["$authVersion", "$$version"] },
            },
          },
          { $project: { _id: 1 } },
        ],
        as: "ownerAccount",
      },
    },
    {
      $match: {
        $or: [
          { userId: { $exists: false } },
          {
            "ownerSession.0": { $exists: true },
            "ownerAccount.0": { $exists: true },
          },
        ],
      },
    },
    { $unset: ["ownerSession", "ownerAccount"] },
  ];
}

export async function setupAccounts() {
  await Promise.all([
    users.createIndex({ email: 1 }, { unique: true }),
    users.createIndex({ role: 1, status: 1, _id: 1 }),
    users.createIndex({ role: 1, _id: 1 }),
    users.createIndex(
      { protectedAdmin: 1 },
      { unique: true, partialFilterExpression: { protectedAdmin: true } },
    ),
    challenges.createIndex({ expires: 1 }, { expireAfterSeconds: 0 }),
    registrationPhotos.createIndex({ createdAt: 1 }),
    burst.createIndex({ expires: 1 }, { expireAfterSeconds: 0 }),
    sessions.createIndex({ userId: 1, authVersion: 1 }),
    sessions.createIndex({ tokenHash: 1 }, { unique: true, sparse: true }),
    shares.createIndex({ userId: 1, authVersion: 1 }),
    shares.createIndex({ grantHash: 1 }, { unique: true, sparse: true }),
    shares.createIndex({ scope: 1, "fix.lat": 1, "fix.lng": 1, purgeAt: 1 }),
    shares.createIndex({ "fix.lat": 1, "fix.lng": 1, purgeAt: 1 }),
  ]);
}

export function startPhotoCleanup() {
  async function clean() {
    const orphaned = await registrationPhotos
      .aggregate([
        {
          $match: {
            createdAt: { $lt: expiresIn(-3600) },
            attached: { $ne: true },
          },
        },
        {
          $lookup: {
            from: "users",
            localField: "_id",
            foreignField: "_id",
            as: "account",
          },
        },
        { $match: { "account.0": { $exists: false } } },
        { $project: { _id: 1 } },
        { $limit: 100 },
      ])
      .toArray();
    if (orphaned.length)
      await registrationPhotos.deleteMany({
        _id: { $in: orphaned.map(({ _id }) => _id) },
      });
  }
  const timer = setInterval(
    () =>
      clean().catch(() =>
        console.error("Could not clean up Kumbh registration photos"),
      ),
    600000,
  ).unref();
  return () => clearInterval(timer);
}
