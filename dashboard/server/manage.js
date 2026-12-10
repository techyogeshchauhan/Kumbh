import { readFile } from "node:fs/promises";
import { randomBytes } from "node:crypto";
import password from "@inquirer/password";
import { db, client, passwordHash, log, setup, databaseName } from "./db.js";
import { network, entrance } from "./domain.js";

async function importPilot(file) {
  if (await db.collection("migrations").findOne({ _id: "pilot-v1" })) {
    console.log("Pilot already migrated.");
    return;
  }
  const { DatabaseSync } = await import("node:sqlite");
  const source = new DatabaseSync(file, { readOnly: true });
  try {
    const tables = [
      ["operators", "operators", (r) => ({ _id: r.name, salt: r.salt, digest: r.digest })],
      ["directory", "kendras", (r) => ({ _id: r.id, ...entrance.parse(JSON.parse(r.data)) })],
      [
        "networks",
        "networks",
        (r) => ({ _id: "published", ...network.parse(JSON.parse(r.data)), revision: r.revision }),
      ],
      ["audit", "audit", (r) => ({ ...r, _id: "pilot-" + r.id })],
    ];
    for (const [table, name, convert] of tables) {
      const rows = source
        .prepare("SELECT * FROM " + table)
        .all()
        .map(convert);
      for (const row of rows) {
        const { _id, ...fields } = row;
        await db.collection(name).updateOne({ _id }, { $setOnInsert: fields }, { upsert: true });
        const saved = await db.collection(name).findOne({ _id });
        for (const field of Object.keys(fields)) {
          if (JSON.stringify(saved[field]) !== JSON.stringify(fields[field]))
            throw Error("Existing " + name + " record differs. Review migration before cutover.");
        }
      }
      console.log(name + ": " + rows.length + " verified");
    }
    await db.collection("migrations").insertOne({ _id: "pilot-v1", at: new Date() });
  } finally {
    source.close();
  }
}
async function main() {
  const [action, value] = process.argv.slice(2);
  if (!value)
    throw Error("Use operator NAME, remove-operator NAME, walkways FILE or import-pilot SQLITE_FILE.");
  await client.connect();
  if (action === "import-pilot") {
    await importPilot(value);
    return;
  }
  await setup();
  if (action === "operator") {
    if (value.length > 80) throw Error("Name is too long");
    const pass = await password({ message: "Operator passphrase (12–300 characters)" });
    if (pass.length < 12 || pass.length > 300) throw Error("Invalid passphrase length");
    const salt = randomBytes(16).toString("hex");
    await db
      .collection("operators")
      .replaceOne({ _id: value }, { salt, digest: await passwordHash(pass, salt) }, { upsert: true });
    await log("local administrator", "set operator password", value);
  } else if (action === "remove-operator") {
    await db.collection("operators").deleteOne({ _id: value });
    await log("local administrator", "remove operator", value);
  } else if (action === "walkways") {
    const g = network.parse(JSON.parse(await readFile(value, "utf8")));
    await db
      .collection("networks")
      .updateOne({ _id: "published" }, { $set: g, $inc: { revision: 1 } }, { upsert: true });
    await log("local administrator", "publish pedestrian network", String(g.paths.length));
  } else throw Error("Unknown command");
  console.log("Saved to " + databaseName);
}
try {
  await main();
} catch (e) {
  console.error(e.message);
  process.exitCode = 1;
} finally {
  await client.close();
}
