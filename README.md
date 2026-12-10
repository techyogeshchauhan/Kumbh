# Kumbh Help

## Start the MERN control room

The dashboard runs on React, Express, Node.js and MongoDB. From the project root, use Node.js 22.14 or later and a running local MongoDB service.

```powershell
cd C:\Kumbh
npm --prefix dashboard ci
npm --prefix dashboard start
```

Open [the admin dashboard](http://127.0.0.1:8787/admin). The existing supervisor account uses its original passphrase. On a new installation, run `npm --prefix dashboard run operator -- supervisor` once and enter a passphrase at the prompt. The same command rotates an existing operator's password.

The React dashboard builds on startup. The Express server serves the dashboard and the APIs used by the mobile app. The Android app opens the React dashboard in the device browser.

Choose **Kendras → Add kendra** or edit an existing entrance, preview it, and publish. All nine bundled entrances start as illustrative. Mark an entrance verified after its field survey.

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

For field acceptance, use two physical Android phones and a separate admin browser. Check lock-screen updates and notification stop, an interrupted connection, denied and approximate permissions, walking error at surveyed entrances, elapsed time from fix to display, and battery drain over an hour. Record results for the actual event network and devices before deployment.
