import { readFile } from "node:fs/promises";
import { randomBytes, createHash, scrypt } from "node:crypto";
import { promisify } from "node:util";
import { MongoClient } from "mongodb";

export const sha = (value) => createHash("sha256").update(value).digest("hex");
export const secret = () => randomBytes(32).toString("base64url");
const derive = promisify(scrypt);
export async function passwordHash(password, salt) {
  return (await derive(password, Buffer.from(salt, "hex"), 64, { N: 16384, r: 8, p: 1 })).toString(
    "hex",
  );
}
export const databaseName = process.env.KUMBH_MONGO_DB || "kumbh_control_room";
if (!/^kumbh_control_room(?:_[a-z0-9_]+)?$/.test(databaseName))
  throw Error("Use a dedicated Kumbh control-room database.");
export const client = new MongoClient(process.env.KUMBH_MONGO_URI || "mongodb://127.0.0.1:27017", {
  serverSelectionTimeoutMS: 4500,
});
export const db = client.db(databaseName);
export const centres = () =>
  db
    .collection("kendras")
    .find({}, { projection: { _id: 0 } })
    .sort({ id: 1 })
    .toArray();
export const graph = async () =>
  (await db.collection("networks").findOne({ _id: "published" })) ?? {
    nodes: [],
    paths: [],
    revision: 0,
  };
export const log = (actor, action, subject = "") =>
  db.collection("audit").insertOne({ at: Date.now() / 1000, actor, action, subject });
export async function setup() {
  await client.connect();
  await Promise.all([
    db.collection("shares").createIndex({ purgeAt: 1 }, { expireAfterSeconds: 0 }),
    db.collection("shares").createIndex({ code: 1 }, { unique: true }),
    db.collection("logins").createIndex({ expires: 1 }, { expireAfterSeconds: 0 }),
    db.collection("audit").createIndex({ at: -1 }),
  ]);
  if (!(await db.collection("kendras").findOne({}, { projection: { _id: 1 } }))) {
    const config = JSON.parse(
      await readFile(new URL("../../assets/config/app_config.json", import.meta.url), "utf8"),
    );
    await db
      .collection("kendras")
      .bulkWrite(
        config.kendras.map((k) => ({
          updateOne: {
            filter: { _id: k.id },
            update: {
              $setOnInsert: {
                ...k,
                open: true,
                verified: false,
                revision: 1,
                sector: "",
                hours: "",
                landmark: "",
                landmarkEn: "",
              },
            },
            upsert: true,
          },
        })),
      );
  }
}
