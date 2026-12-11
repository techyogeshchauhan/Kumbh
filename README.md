# Kumbh Help

## Start the MERN control room

The dashboard runs on React, Express, Node.js and MongoDB. From the project root, use Node.js 22.14 or later and a running local MongoDB service.

```powershell
cd C:\Kumbh
npm --prefix dashboard ci
npm --prefix dashboard start
```

Open [the admin dashboard](http://127.0.0.1:8787/admin). A development installation can still use its legacy operator account. When account authentication is configured, the main entry is Super Admin sign-in and the development-only operator screen is at `/admin/legacy`.

The React dashboard builds on startup. The Express server serves the separate dashboard and the APIs used by the mobile app.

Choose **Kendras → Add kendra** or edit an existing entrance, preview it, and publish. All nine bundled entrances start as illustrative. Mark an entrance verified after its field survey.

## Configure accounts and email

Set the following environment variables on the Express host or in a local, Git-ignored `dashboard/.env`. The account service, SMTP worker and dashboard run in the same MERN service.

| Setting | Purpose |
| --- | --- |
| `KUMBH_AUTH_SECRET` | Persistent secret containing 32 random bytes encoded as base64url. Generate it locally with `node -e "console.log(require('node:crypto').randomBytes(32).toString('base64url'))"` and keep it in the service secret store. Preserve it across deployments because it protects enrolled staff authenticator keys. |
| `KUMBH_WEB_ORIGIN` | Exact dashboard origin, such as `http://localhost:8787` for local passkey testing. In production use the public HTTPS origin. Open the browser at this same origin. |
| `KUMBH_SMTP_HOST`, `KUMBH_SMTP_PORT`, `KUMBH_SMTP_FROM` | SMTP relay and approved sender. Use port 587 with STARTTLS or port 465 with implicit TLS. |
| `KUMBH_SMTP_USER`, `KUMBH_SMTP_PASS`, `KUMBH_SMTP_SECURE` | SMTP credentials and optional implicit TLS setting. Keep credentials in the service secret store. Configure SPF, DKIM and DMARC for the sending domain. |
| `KUMBH_MONGO_URI`, `KUMBH_MONGO_DB` | Existing dedicated MongoDB configuration. Use a separate database for rehearsal. |
| `NODE_ENV` | Set to `production` for deployment to require HTTPS for API requests and disable the legacy operator by default. |
| `KUMBH_LEGACY_OPERATOR`, `KUMBH_ANONYMOUS_SHARING` | Set the legacy operator option to `false` after verifying named accounts. Set anonymous sharing to `false` when assistance-code-only sharing is retired. |
| `KUMBH_STAFF_SHARE_MINUTES` | Maximum on-duty share duration. Defaults to 120 minutes, configurable from 30 through 480 minutes. |

After selecting the intended MongoDB database, create the first named Super Admin and start the server. The setup command prompts for the password and accepts a single protected administrator. In production, terminate HTTPS at the configured reverse proxy, forward the original protocol, and set Express's `KUMBH_TRUST_PROXY` to the trusted proxy address or network.

```powershell
npm --prefix dashboard ci
node --env-file=dashboard/.env dashboard/server/manage.js bootstrap-admin admin@example.org "Control Room Administrator"
npm --prefix dashboard run build
node --env-file=dashboard/.env dashboard/server/index.js
```

1. Open `/admin/login` at the configured origin. Enter the bootstrap password, verify the email code and enroll a passkey.
2. Open **Staff Management** to invite Central Staff, Kendra Staff or another Super Admin. Set the kendra assignments. The recipient opens **Accept staff invitation** from the web dashboard’s `/staff/login` page and uses the emailed code to set their password.
3. Central Staff use `/staff/login` and set up an authenticator app on their first sign-in. They land at `/staff/dashboard`. Super Admin uses `/admin` and has dedicated `/admin/yatris` and `/admin/staff` views.
4. In Flutter, a Yatri verifies their email, captures the registration photo and sets their password. A sign-in uses the password and a fresh camera capture. The app discards the sign-in image after server validation. Processed registration images are kept in a private MongoDB collection and served only through the audited Super Admin photo route.
5. For a live location trial, have Yatris start sharing from **Find a kendra** and Central Staff start on-duty sharing from their Flutter account page. Super Admin sees both groups. The Central Staff dashboard shows its own share and locations around assigned, open and verified kendras. The server assigns the nearest eligible kendra within 3 km.

Existing operator credentials can stay active during cutover and only see anonymous assistance shares. Invite the named staff for the new accounts, verify both portals and the recovery flows, then disable legacy operator access. On phones, the role switch is restricted to explicit demo builds using `--dart-define=KUMBH_DEMO_ROLE_SWITCH=true`. Real staff case work requires online revalidation and remains device-local. Unassigned legacy wristbands stay in local storage and need an explicit kendra assignment before staff can look them up in account mode.

If a Super Admin loses their passkey, the deployment operator verifies their identity before running `node --env-file=dashboard/.env dashboard/server/manage.js recover-admin-factor EMAIL`. This revokes the old sessions and requires email verification and passkey enrollment on the next sign-in. The normal password reset retains the enrolled sign-in factor.

## Connect the pilgrim client

The optional [pilgrim web app](http://127.0.0.1:8787/app/) can share the same origin. Build it separately and point the server to its output directory. Existing pilgrim hash bookmarks continue to open under `/app/` when this option is enabled.

```powershell
flutter build web --base-href /app/ --no-web-resources-cdn
$env:KUMBH_CLIENT_WEB_DIR = (Resolve-Path build/web).Path
npm --prefix dashboard start
```

On an attached Android pilot phone, forward the local service port and install the debug build. Repeat the reverse command for each phone, selecting its serial with `adb -s SERIAL` when several are attached.

```powershell
adb reverse tcp:8787 tcp:8787
flutter run
```

For phones away from the development computer, provide a reachable HTTPS service with WebSocket support and build with `flutter build apk --dart-define=KUMBH_API_URL=https://YOUR-HOST`. Web clients use the serving origin by default. Configure `KUMBH_ORIGINS` as a comma-separated list only for a separate web origin. The optional Flutter define `KUMBH_TILE_URL` selects a compatible tile service; configure attribution for that provider before switching. The standard tile URL is for small interactive trials.

## Publish walking routes

Publish an operator-surveyed network so routes can account for footbridges, gates and closures. A node at a verified kendra entrance must use that kendra's exact ID and coordinates. Give other nodes landmark names in both languages. Paths are bidirectional by default. Set `oneWay` when needed and use `shape` for intermediate coordinates in start-to-end order. The following illustrates the file format with synthetic coordinates.

```json
{
  "nodes": [
    {"id":"GATE-A","name":"परीक्षण द्वार","nameEn":"Test gate","lat":0,"lng":0},
    {"id":"TEST-1","name":"परीक्षण केंद्र","nameEn":"Test entrance","lat":0,"lng":0.001}
  ],
  "paths": [
    {"start":"GATE-A","end":"TEST-1","name":"पैदल मार्ग","nameEn":"Footpath","open":true,"oneWay":false,"shape":[]}
  ]
}
```

Run `npm --prefix dashboard run walkways -- YOUR-SURVEY.json` from the project root. This validates and publishes the entire network as one MongoDB document. Operators can close or reopen individual paths under **Walking paths**. An unreachable destination, a stale phone fix, or an origin outside the surveyed paths produces a fallback message and access to the landmark directory.

In **Yatri → Find a kendra**, choose **Nearest open kendra on foot** or pick a specific entrance. The Android **Share live location** button starts a separate 30-minute session. The phone displays an assistance code and a notification with a stop action. Operators can enter the code, follow the marker, and see its fix time and uncertainty. A stale fix is marked after 60 seconds. A missing heartbeat expires the lease after 120 seconds. Closing the app task or stopping sharing ends collection. A stopped phone retries revocation when connectivity returns.

## Storage and verification

The service connects to `mongodb://127.0.0.1:27017` and uses the dedicated `kumbh_control_room` database. Configure `KUMBH_MONGO_URI`, `KUMBH_MONGO_DB`, `HOST`, and `PORT` for another installation. Operators, logins, kendras, the published walking network, audit events and the latest fix per active share are stored in MongoDB. Expired sessions are excluded from reads and writes immediately; TTL indexes handle cleanup. Staff case records continue to use the phone's local database.

For a first-time import of an earlier installation, run `node dashboard/server/manage.js import-pilot control_room/pilot.sqlite3` against an empty dedicated MongoDB database before starting the server. The importer opens SQLite read-only, verifies each imported record, and records completion. The running dashboard requires only Node.js and MongoDB.

Use `npm --prefix dashboard run manage -- remove-operator NAME` to revoke an operator. To run the regression suite, use `npm --prefix dashboard test`. For the browser check, build the frontend and run `node dashboard/test/browser.mjs` with Chrome installed. Each test uses an isolated local MongoDB database. Android regression checks use `flutter test` and `flutter analyze`.

The RBAC integration test uses a local SMTP capture server and a temporary database. Set `KUMBH_TEST_BROWSER=true` before running `npm --prefix dashboard test` to exercise Super Admin email enrollment and a virtual passkey in Chrome. SMTP delivery through the production relay and background GPS on field phones require separate acceptance checks.

For field acceptance, use two physical Android phones and a separate admin browser. Check lock-screen updates and notification stop, an interrupted connection, denied and approximate permissions, walking error at surveyed entrances, elapsed time from fix to display, and battery drain over an hour. Record results for the actual event network and devices before deployment.
