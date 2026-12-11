import { randomInt } from "node:crypto";
import nodemailer from "nodemailer";
import { z } from "zod";
import { db, secret, sha } from "./db.js";
import {
  challenges,
  expiresIn,
  fail,
  keyedHash,
  seal,
  throttle,
  unseal,
} from "./accounts.js";

const mail = db.collection("mailOutbox");
export const otpSchema = z.string().regex(/^\d{6}$/);
const templates = {
  register: ["Verify your Kumbh Help email", "अपना कुंभ हेल्प ईमेल सत्यापित करें"],
  reset: ["Reset your Kumbh Help password", "अपना कुंभ हेल्प पासवर्ड रीसेट करें"],
  invite: ["Your Kumbh Help staff invitation", "कुंभ हेल्प स्टाफ का आमंत्रण"],
  enroll: ["Set up your Kumbh Help sign-in factor", "कुंभ हेल्प खाता सुरक्षा सेट करें"],
  changed: [
    "Your Kumbh Help password was changed",
    "आपका कुंभ हेल्प पासवर्ड बदला गया",
  ],
};

function smtp() {
  const host = process.env.KUMBH_SMTP_HOST;
  const from = process.env.KUMBH_SMTP_FROM;
  if (!host || !from) return null;
  const port = Number(process.env.KUMBH_SMTP_PORT || 587);
  const secure = port === 465 || process.env.KUMBH_SMTP_SECURE === "true";
  const devSink =
    process.env.NODE_ENV !== "production" &&
    host === "127.0.0.1" &&
    process.env.KUMBH_SMTP_LOCAL_CAPTURE === "true";
  const auth = process.env.KUMBH_SMTP_USER
    ? { user: process.env.KUMBH_SMTP_USER, pass: process.env.KUMBH_SMTP_PASS }
    : undefined;
  return {
    from,
    transport: nodemailer.createTransport({
      host,
      port,
      secure,
      requireTLS: !secure && !devSink,
      ignoreTLS: devSink,
      auth,
      connectionTimeout: 6000,
      greetingTimeout: 6000,
      socketTimeout: 10000,
    }),
  };
}

function otpId(purpose, email) {
  return keyedHash("otp:" + purpose + ":" + email);
}

export async function queueMail(email, purpose, code, challenge, reference) {
  await mail.insertOne({
    _id: secret(),
    purpose,
    challenge,
    reference,
    payload: seal(JSON.stringify({ email, code })),
    expires: expiresIn(600),
    next: new Date(),
    attempts: 0,
    state: "queued",
  });
}

export async function sendCode(req, email, purpose, target, deliver) {
  if (!process.env.KUMBH_SMTP_HOST || !process.env.KUMBH_SMTP_FROM)
    throw fail(503, "Email delivery is unavailable");
  await throttle("mail:ip:" + req.ip, 120, 600);
  await throttle("mail:" + purpose + ":" + email, 6, 600);
  const _id = otpId(purpose, email);
  const code = String(randomInt(1000000)).padStart(6, "0");
  const revision = secret();
  try {
    await challenges.updateOne(
      { _id, next: { $lte: new Date() } },
      {
        $set: {
          kind: "otp",
          revision,
          target,
          deliver,
          expires: expiresIn(600),
          next: expiresIn(60),
          digest: keyedHash("code:" + _id + ":" + revision + ":" + code),
          attempts: 0,
          consumed: false,
        },
      },
      { upsert: true },
    );
  } catch (error) {
    if (error.code === 11000) return;
    throw error;
  }
  try {
    await queueMail(email, purpose, code, _id, revision);
  } catch (error) {
    await challenges.deleteOne({ _id, revision });
    throw error;
  }
}

export async function verifyCode(req, email, purpose, code) {
  await throttle("verify:ip:" + req.ip, 150, 600);
  await throttle("verify:" + purpose + ":" + email, 15, 600);
  const _id = otpId(purpose, email);
  const active = { _id, expires: { $gt: new Date() }, consumed: false };
  const attempt = await challenges.findOneAndUpdate(
    { ...active, attempts: { $lt: 5 } },
    { $inc: { attempts: 1 } },
    { returnDocument: "after" },
  );
  if (!attempt) throw fail(401, "Invalid or expired email code");
  const match = await challenges.findOneAndUpdate(
    {
      ...active,
      revision: attempt.revision,
      deliver: true,
      digest: keyedHash("code:" + _id + ":" + attempt.revision + ":" + code),
    },
    { $set: { consumed: true }, $unset: { digest: "" } },
  );
  if (!match) throw fail(401, "Invalid or expired email code");
  return match.target;
}

export async function setupMail() {
  await Promise.all([
    mail.createIndex({ expires: 1 }, { expireAfterSeconds: 0 }),
    mail.createIndex({ state: 1, next: 1 }),
  ]);
}

export function startMailWorker() {
  const sender = smtp();
  if (!sender) return () => {};
  let running = false;
  async function flush() {
    if (running) return;
    running = true;
    try {
      for (let i = 0; i < 5; i++) {
        const now = new Date();
        const job = await mail.findOneAndUpdate(
          {
            next: { $lte: now },
            expires: { $gt: now },
            state: "queued",
            attempts: { $lt: 3 },
          },
          { $set: { next: expiresIn(45) }, $inc: { attempts: 1 } },
          { sort: { next: 1 }, returnDocument: "after" },
        );
        if (!job) break;
        const updateFilter = { _id: job._id, attempts: job.attempts };
        try {
          const current =
            !job.challenge ||
            (await challenges.findOne(
              {
                _id: job.challenge,
                revision: job.reference,
                deliver: true,
                consumed: false,
                expires: { $gt: new Date() },
              },
              { projection: { _id: 1 } },
            ));
          if (current) {
            const { email, code } = JSON.parse(unseal(job.payload));
            const [subject, hindi] = templates[job.purpose];
            const text = code
              ? subject +
                "\n" +
                hindi +
                "\n\n" +
                code +
                "\n\nExpires in 10 minutes. Keep this code private.\nकोड 10 मिनट के लिए मान्य है। कोड किसी से साझा न करें।"
              : subject +
                "\n" +
                hindi +
                "\n\nContact the control room if you did not request this change.";
            await sender.transport.sendMail({
              from: sender.from,
              to: email,
              subject,
              text,
            });
          }
          await mail.updateOne(updateFilter, {
            $set: { state: current ? "sent" : "superseded" },
            $unset: { payload: "" },
          });
        } catch {
          const next =
            job.attempts >= 3
              ? { $set: { state: "failed" }, $unset: { payload: "" } }
              : { $set: { next: expiresIn(20 * job.attempts) } };
          await mail.updateOne(updateFilter, next);
        }
      }
    } catch {
      console.error("Kumbh mail worker could not access its queue");
    } finally {
      running = false;
    }
  }
  const timer = setInterval(() => void flush(), 1000).unref();
  return () => {
    clearInterval(timer);
    sender.transport.close();
  };
}

export const mailFailures = () =>
  mail.countDocuments({ state: "failed", expires: { $gt: new Date() } });
