import { readFile } from "node:fs/promises";
import { randomBytes, randomUUID } from "node:crypto";
import password from "@inquirer/password";
import { db, client, passwordHash, log, setup, databaseName } from "./db.js";
import { network, entrance } from "./domain.js";
import {
  emailSchema,
  makePassword,
  nameSchema,
  passphrase,
  revokeAccount,
  setupAccounts,
  users,
} from "./accounts.js";

async function importPilot(file) {
  if (await db.collection("migrations").findOne({ _id: "pilot-v1" })) {
    console.log("Pilot already migrated.");
    return;
  }
  const { DatabaseSync } = await import("node:sqlite");
  const source = new DatabaseSync(file, { readOnly: true });
  try {
    const tables = [
      [
        "operators",
        "operators",
        (r) => ({ _id: r.name, salt: r.salt, digest: r.digest }),
      ],
      [
        "directory",
        "kendras",
        (r) => ({ _id: r.id, ...entrance.parse(JSON.parse(r.data)) }),
      ],
      [
        "networks",
        "networks",
        (r) => ({
          _id: "published",
          ...network.parse(JSON.parse(r.data)),
          revision: r.revision,
        }),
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
        await db
          .collection(name)
          .updateOne({ _id }, { $setOnInsert: fields }, { upsert: true });
        const saved = await db.collection(name).findOne({ _id });
        for (const field of Object.keys(fields)) {
          if (JSON.stringify(saved[field]) !== JSON.stringify(fields[field]))
            throw Error(
              "Existing " +
                name +
                " record differs. Review migration before cutover.",
            );
        }
      }
      console.log(name + ": " + rows.length + " verified");
    }
    await db
      .collection("migrations")
      .insertOne({ _id: "pilot-v1", at: new Date() });
  } finally {
    source.close();
  }
}
async function main() {
  const [action, value] = process.argv.slice(2);
  if (!value)
    throw Error(
      "Use bootstrap-admin EMAIL NAME, recover-admin-factor EMAIL, operator NAME, remove-operator NAME, walkways FILE or import-pilot SQLITE_FILE.",
    );
  await client.connect();
  if (action === "import-pilot") {
    await importPilot(value);
    return;
  }
  await setup();
  if (action === "bootstrap-admin") {
    const email = emailSchema.parse(value);
    const displayName = nameSchema.parse(process.argv.slice(4).join(" "));
    await setupAccounts();
    if (await users.findOne({ protectedAdmin: true }))
      throw Error("A protected Super Admin already exists.");
    const pass = passphrase.parse(
      await password({
        message: "Super Admin passphrase (at least 15 characters)",
      }),
    );
    const confirmation = await password({ message: "Repeat passphrase" });
    if (pass !== confirmation) throw Error("Passphrases do not match.");
    const now = new Date();
    const { insertedId } = await users.insertOne({
      _id: randomUUID(),
      email,
      displayName,
      role: "super_admin",
      password: await makePassword(pass),
      status: "active",
      protectedAdmin: true,
      authVersion: 1,
      emailBootstrapPending: true,
      createdAt: now,
    });
    await log("local administrator", "bootstrap super admin", insertedId);
  } else if (action === "recover-admin-factor") {
    const email = emailSchema.parse(value);
    const user = await users.findOne(
      { email, role: "super_admin", status: "active" },
      { projection: { authVersion: 1 } },
    );
    if (!user) throw Error("Active Super Admin account unavailable.");
    const confirmation = await password({
      message: "Re-enter the verified Super Admin email to reset the passkey",
    });
    if (confirmation !== email)
      throw Error("Email confirmation did not match.");
    const result = await users.updateOne(
      { _id: user._id, role: "super_admin", authVersion: user.authVersion },
      { $unset: { mfa: "" }, $inc: { authVersion: 1 } },
    );
    if (!result.matchedCount)
      throw Error(
        "Administrator access changed. Review the account before retrying.",
      );
    await revokeAccount(user._id, user.authVersion);
    await log("local administrator", "recover admin passkey", user._id);
  } else if (action === "operator") {
    if (value.length > 80) throw Error("Name is too long");
    const pass = await password({
      message: "Operator passphrase (12–300 characters)",
    });
    if (pass.length < 12 || pass.length > 300)
      throw Error("Invalid passphrase length");
    const salt = randomBytes(16).toString("hex");
    await db
      .collection("operators")
      .replaceOne(
        { _id: value },
        { salt, digest: await passwordHash(pass, salt) },
        { upsert: true },
      );
    await log("local administrator", "set operator password", value);
  } else if (action === "remove-operator") {
    await db.collection("operators").deleteOne({ _id: value });
    await log("local administrator", "remove operator", value);
  } else if (action === "walkways") {
    const g = network.parse(JSON.parse(await readFile(value, "utf8")));
    await db
      .collection("networks")
      .updateOne(
        { _id: "published" },
        { $set: g, $inc: { revision: 1 } },
        { upsert: true },
      );
    await log(
      "local administrator",
      "publish pedestrian network",
      String(g.paths.length),
    );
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
