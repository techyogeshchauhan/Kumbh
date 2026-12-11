import { z } from "zod";
import {
  allowRoles,
  browserRequest,
  emailSchema,
  expiresIn,
  fail,
  nameSchema,
  requireAccount,
  registrationPhotos,
  requireAdmin,
  requireRecentAdmin,
  revokeAccount,
  shares,
  userIdSchema,
  users,
  validateNamedShares,
} from "./accounts.js";
import { invitations } from "./auth.js";
import { centres, log, secret } from "./db.js";
import { mailFailures, sendCode } from "./mail.js";

const staff = ["central_staff", "kendra_staff", "super_admin"];
const assignmentsSchema = z.array(z.string().max(40)).max(30);
const staffDetails = z.object({
  role: z.enum(staff),
  assignments: assignmentsSchema,
  kendraCases: z.boolean().default(false),
});
const projection = {
  displayName: 1,
  role: 1,
  email: 1,
  status: 1,
  assignments: 1,
  kendraCases: 1,
  emailVerifiedAt: 1,
  createdAt: 1,
  protectedAdmin: 1,
};
const query = z.object({
  q: z.string().trim().max(100).default(""),
  after: userIdSchema.optional(),
  status: z.enum(["active", "suspended"]).optional(),
  sharing: z.enum(["live", "stale", "waiting", "off"]).optional(),
  area: z.string().trim().max(40).optional(),
});
const pageSize = 25;
const escaped = (value) => value.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");

function liveFilter() {
  const now = new Date();
  return {
    endsAt: { $gt: now },
    purgeAt: { $gt: now },
    userId: { $exists: true },
  };
}

function locationFilter(value, area, assignments) {
  const filter = liveFilter();
  if (assignments) filter.scope = { $in: assignments };
  if (area && (!assignments || assignments.includes(area))) filter.scope = area;
  if (value === "waiting") filter.fix = { $exists: false };
  if (value === "live")
    filter["fix.captured"] = { $gt: Date.now() / 1000 - 60 };
  if (value === "stale")
    filter["fix.captured"] = { $lte: Date.now() / 1000 - 60 };
  return filter;
}

function directoryEntry(user, share, admin) {
  return {
    id: user._id,
    displayName: user.displayName,
    role: user.role,
    status: user.status,
    ...(admin
      ? {
          email: user.email,
          assignments: user.assignments || [],
          kendraCases: Boolean(user.kendraCases),
          verifiedAt: user.emailVerifiedAt,
          createdAt: user.createdAt,
          protectedAdmin: Boolean(user.protectedAdmin),
        }
      : {}),
    location: share
      ? {
          code: share.code,
          scope: share.scope,
          status: !share.fix
            ? "waiting"
            : Date.now() / 1000 - share.fix.captured >= 60
              ? "stale"
              : "live",
          captured: share.fix?.captured,
          accuracy: share.fix?.accuracy,
        }
      : { status: "off" },
  };
}

function shareLookup(filter) {
  return {
    $lookup: {
      from: "shares",
      localField: "_id",
      foreignField: "userId",
      pipeline: [
        { $match: filter },
        ...validateNamedShares(),
        { $project: { code: 1, scope: 1, fix: 1 } },
        { $limit: 1 },
      ],
      as: "locations",
    },
  };
}

async function list(req, res, roles) {
  const { q, after, status, sharing, area } = query.parse(req.query);
  const admin = req.user.role === "super_admin";
  const assignments = admin ? undefined : req.user.assignments || [];
  if (!admin && (sharing === "off" || (area && !assignments.includes(area))))
    return res.json({ items: [], next: null });
  const filter = {
    role: { $in: roles },
    ...(after ? { _id: { $gt: after } } : {}),
    ...(status ? { status } : {}),
  };
  if (q) {
    const prefix = { $regex: "^" + escaped(q), $options: "i" };
    filter.$or = [{ displayName: prefix }, { _id: prefix }];
    if (admin) filter.$or.push({ email: prefix });
  }
  const condition = locationFilter(sharing, area, assignments);
  const lookup = shareLookup(condition);
  const pipeline = [{ $match: filter }, { $sort: { _id: 1 } }];
  if (sharing || area || !admin) {
    pipeline.push(
      lookup,
      { $match: { "locations.0": { $exists: sharing !== "off" } } },
      { $limit: pageSize + 1 },
    );
  } else pipeline.push({ $limit: pageSize + 1 }, lookup);
  pipeline.push({ $project: { ...projection, locations: 1 } });
  const rows = await users.aggregate(pipeline, { maxTimeMS: 4000 }).toArray();
  res.json({
    items: rows
      .slice(0, pageSize)
      .map((row) => directoryEntry(row, row.locations[0], admin)),
    next: rows.length > pageSize ? rows[pageSize - 1]._id : null,
  });
}

async function details(req, res, roles) {
  const _id = userIdSchema.parse(req.params.id);
  const admin = req.user.role === "super_admin";
  const user = await users.findOne(
    { _id, role: { $in: roles } },
    { projection },
  );
  if (!user) throw fail(404, "Account unavailable");
  const [share] = await shares
    .aggregate([
      {
        $match: {
          ...locationFilter(
            undefined,
            undefined,
            admin ? undefined : req.user.assignments || [],
          ),
          userId: _id,
        },
      },
      ...validateNamedShares(),
      { $limit: 1 },
    ])
    .toArray();
  if (!admin && !share) throw fail(404, "Account unavailable");
  await log(req.user._id, "view account", _id);
  res.json(directoryEntry(user, share, admin));
}

async function checkedAssignments(input) {
  const assignments = [...new Set(input.assignments)];
  const known = new Set((await centres()).map((item) => item.id));
  if (assignments.some((id) => !known.has(id)))
    throw fail(422, "Unknown kendra");
  if (input.role !== "super_admin" && !assignments.length)
    throw fail(422, "Select an assigned kendra");
  return {
    role: input.role,
    assignments: input.role === "super_admin" ? [] : assignments,
    kendraCases:
      input.role === "kendra_staff" ||
      (input.role === "central_staff" && input.kendraCases),
  };
}

async function change(req, res, compute, action) {
  const _id = userIdSchema.parse(req.params.id);
  const target = await users.findOne(
    { _id },
    { projection: { ...projection, authVersion: 1 } },
  );
  if (!target) throw fail(404, "Account unavailable");
  if (target.protectedAdmin || target._id === req.user._id)
    throw fail(403, "Account is protected");
  const fields = await compute(target);
  const result = await users.updateOne(
    { _id, authVersion: target.authVersion },
    {
      $set: fields,
      $inc: { authVersion: 1 },
      ...(fields.role && fields.role !== target.role
        ? { $unset: { mfa: "" } }
        : {}),
    },
  );
  if (!result.matchedCount) throw fail(409, "Account changed");
  await revokeAccount(_id, target.authVersion);
  await log(req.user._id, action, _id);
  res.json({});
}

export function addPeopleRoutes(app) {
  app.use("/api/admin", browserRequest, requireAccount, requireAdmin);
  app.use(
    "/api/yatris",
    browserRequest,
    requireAccount,
    allowRoles("central_staff", "super_admin"),
  );
  app.get("/api/yatris", (req, res) => list(req, res, ["yatri"]));
  app.get("/api/yatris/:id", (req, res) => details(req, res, ["yatri"]));
  app.get("/api/admin/staff", (req, res) => list(req, res, staff));
  app.get("/api/admin/staff/:id", (req, res) => details(req, res, staff));
  app.get("/api/admin/overview", async (_req, res) => {
    const [counts, failures] = await Promise.all([
      users
        .aggregate([
          {
            $group: {
              _id: { role: "$role", status: "$status" },
              count: { $sum: 1 },
            },
          },
        ])
        .toArray(),
      mailFailures(),
    ]);
    res.json({ counts, mailFailures: failures });
  });
  app.get("/api/admin/yatris/:id/photo", async (req, res) => {
    const _id = userIdSchema.parse(req.params.id);
    const user = await users.findOne(
      { _id, role: "yatri" },
      { projection: { _id: 1 } },
    );
    const photo =
      user &&
      (await registrationPhotos.findOne({ _id }, { projection: { bytes: 1 } }));
    if (!photo) throw fail(404, "Photo unavailable");
    await log(req.user._id, "view registration photo", _id);
    res.type("jpeg").send(photo.bytes.buffer);
  });
  app.post(
    "/api/admin/staff/invitations",
    requireRecentAdmin,
    async (req, res) => {
      const input = staffDetails
        .extend({ email: emailSchema, displayName: nameSchema })
        .parse(req.body);
      const fields = await checkedAssignments(input);
      if (
        await users.findOne({ email: input.email }, { projection: { _id: 1 } })
      )
        throw fail(409, "Email already in use");
      const invite = await invitations.findOneAndUpdate(
        { _id: input.email },
        {
          $set: {
            ...fields,
            displayName: input.displayName,
            expires: expiresIn(86400),
          },
          $setOnInsert: { reference: secret() },
        },
        { upsert: true, returnDocument: "after" },
      );
      await sendCode(
        req,
        input.email,
        "invite",
        { reference: invite.reference },
        true,
      );
      await log(req.user._id, "invite staff", invite.reference);
      res.status(202).json({});
    },
  );
  app.patch("/api/admin/users/:id/status", requireRecentAdmin, (req, res) => {
    const fields = z
      .object({ status: z.enum(["active", "suspended"]) })
      .parse(req.body);
    return change(req, res, () => fields, "set account " + fields.status);
  });
  app.patch("/api/admin/users/:id/role", requireRecentAdmin, (req, res) => {
    const input = staffDetails.parse(req.body);
    return change(
      req,
      res,
      (target) => {
        if (target.role === "yatri")
          throw fail(403, "Invite a separate staff account");
        return checkedAssignments(input);
      },
      "change staff role",
    );
  });
  app.patch(
    "/api/admin/staff/:id/assignments",
    requireRecentAdmin,
    (req, res) => {
      const input = staffDetails.omit({ role: true }).parse(req.body);
      return change(
        req,
        res,
        (target) => {
          if (!staff.includes(target.role))
            throw fail(403, "Account is not staff");
          return checkedAssignments({ ...input, role: target.role });
        },
        "change staff assignments",
      );
    },
  );
  app.delete("/api/admin/users/:id/sessions", requireRecentAdmin, (req, res) =>
    change(
      req,
      res,
      () => ({ sessionsRevokedAt: new Date() }),
      "revoke account sessions",
    ),
  );
}
