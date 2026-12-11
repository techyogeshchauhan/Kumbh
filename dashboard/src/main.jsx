import React, { useCallback, useEffect, useMemo, useState } from "react";
import { createRoot } from "react-dom/client";
import {
  Activity,
  ArrowRight,
  Building2,
  Clock3,
  Eye,
  EyeOff,
  Footprints,
  Globe2,
  LocateFixed,
  LogOut,
  Map,
  MapPin,
  Plus,
  Radio,
  RefreshCw,
  Search,
  ShieldCheck,
  Users,
  X,
} from "lucide-react";
import { latLng } from "leaflet";
import LiveMap from "./LiveMap.jsx";
import Editor from "./Editor.jsx";
import { AccountLogin, accountWords, People } from "./Accounts.jsx";
import labels from "./labels.json";
import { api, useFeed, time } from "./client.js";
import "./style.css";

const navigation = [
  ["map", "liveMap", Map],
  ["centres", "kendras", Building2],
  ["paths", "paths", Footprints],
  ["activity", "accessLog", Activity],
];
function Brand({ t }) {
  return (
    <div className="brand">
      <img src="/brand/logo.png" alt="" />
      <div>
        <strong>{t.app}</strong>
        <small>{t.city}</small>
      </div>
    </div>
  );
}
function Language({ t, toggle }) {
  return (
    <button className="language" onClick={toggle}>
      <Globe2 size={16} />
      {t.language}
    </button>
  );
}
function Login({ t, toggle, onLogin }) {
  const [user, setUser] = useState(""),
    [pass, setPass] = useState(""),
    [visible, show] = useState(false),
    [busy, setBusy] = useState(false),
    [error, setError] = useState("");
  async function submit(e) {
    e.preventDefault();
    setBusy(true);
    setError("");
    try {
      const data = await api("login", {
        method: "POST",
        body: { username: user.trim(), password: pass },
      });
      onLogin({ token: data.token, user: user.trim() });
    } catch {
      setError(t.loginFailed);
    } finally {
      setBusy(false);
    }
  }
  return (
    <main className="login">
      <section className="photo">
        <Brand t={t} />
        <div className="photo-label">
          <span>
            <MapPin size={16} />
            {t.place}
          </span>
          <h1>{t.controlRoom}</h1>
        </div>
      </section>
      <section className="entry">
        <Language t={t} toggle={toggle} />
        <form onSubmit={submit}>
          <div className="signin-icon">
            <ShieldCheck size={28} />
          </div>
          <h2>{t.signInControl}</h2>
          <label>
            {t.operatorName}
            <input
              autoComplete="username"
              required
              maxLength="80"
              value={user}
              onChange={(e) => setUser(e.target.value)}
            />
          </label>
          <label>
            {t.passphrase}
            <span className="password">
              <input
                autoComplete="current-password"
                type={visible ? "text" : "password"}
                required
                maxLength="300"
                value={pass}
                onChange={(e) => setPass(e.target.value)}
              />
              <button
                type="button"
                className="icon"
                aria-label={visible ? t.hide : t.show}
                onClick={() => show(!visible)}
              >
                {visible ? <EyeOff size={18} /> : <Eye size={18} />}
              </button>
            </span>
          </label>
          {error && <p role="alert">{error}</p>}
          <button className="primary" disabled={busy}>
            {t.signin}
            <ArrowRight size={18} />
          </button>
        </form>
      </section>
    </main>
  );
}

function Dashboard({ account, logout, clearSession, lang, t, toggle }) {
  const admin = account.role === "super_admin";
  const central = account.role === "central_staff";
  const a = accountWords(lang);
  const links = central
    ? [navigation[0], ["yatris", "lookup", Users]]
    : admin
      ? [...navigation, ["yatris", "yatris", Users], ["staff", "roster", Users]]
      : navigation;
  const [tab, setTab] = useState(() =>
      admin && location.pathname === "/admin/yatris"
        ? "yatris"
        : admin && location.pathname === "/admin/staff"
          ? "staff"
          : "map",
    ),
    [centres, setCentres] = useState([]),
    [ops, setOps] = useState({ paths: [], audit: [] });
  const [err, setErr] = useState(false),
    [actionErr, setActionErr] = useState(""),
    [editor, setEditor] = useState(undefined),
    [onlyOpen, setOnlyOpen] = useState(false);
  const [search, setSearch] = useState(""),
    [freshness, setFresh] = useState(""),
    [sector, setSector] = useState(""),
    [nearby, setNearby] = useState(""),
    [follow, setFollow] = useState("");
  const [bounds, setBounds] = useState({ zoom: 12 }),
    [focus, setFocus] = useState(null),
    [observed, setObserved] = useState([]),
    [last, setLast] = useState(null),
    [pathBusy, setPathBusy] = useState(false);
  const [directorySearch, setDirectorySearch] = useState("");
  const [role, setRole] = useState("");
  const [overview, setOverview] = useState(null);
  const token = account.token,
    display = (k) => (lang === "hi" ? k.name : k.nameEn);
  const view = useMemo(
    () => ({ ...bounds, search, freshness, sector, nearby, follow, role }),
    [bounds, search, freshness, sector, nearby, follow, role],
  );
  const { feed, online } = useFeed(token, view, clearSession);
  const selected = feed?.sessions.find((s) => s.code === follow);
  const sessionList = feed?.list ?? feed?.sessions ?? [];
  const trail = useMemo(() => observed.map((p) => [p.lat, p.lng]), [observed]);
  useEffect(() => {
    if (!admin && !central) return;
    const path = central
      ? "/staff/dashboard"
      : ["/admin", "/admin/yatris", "/admin/staff"][
          tab === "yatris" ? 1 : tab === "staff" ? 2 : 0
        ];
    if (location.pathname !== path) history.replaceState(null, "", path);
  }, [admin, central, tab]);
  useEffect(() => {
    if (feed) setLast(feed.at);
  }, [feed]);
  useEffect(() => {
    if (!follow || (feed !== null && !selected)) {
      setObserved([]);
      return;
    }
    if (!selected) return;
    setObserved((prev) => {
      const end = prev.at(-1);
      if (end?.code === selected.code && end.captured === selected.captured)
        return prev;
      const before =
        end?.code === selected.code && selected.captured - end.captured < 60
          ? prev
          : [];
      return [...before, selected].slice(-30);
    });
  }, [feed, selected, follow]);
  const refresh = useCallback(async () => {
    try {
      const [d, o, summary] = await Promise.all([
        api("directory"),
        central ? null : api("operations", { token }),
        admin ? api("admin/overview") : null,
      ]);
      setCentres(d.kendras);
      if (o) setOps(o);
      if (summary) setOverview(summary);
      setErr(false);
    } catch (e) {
      setErr(true);
      if (e.status === 401 || e.status === 403) clearSession();
    }
  }, [token, clearSession, admin, central]);
  useEffect(() => {
    refresh();
    const id = setInterval(refresh, 15000);
    return () => clearInterval(id);
  }, [refresh]);
  const verified = centres.filter((k) => k.verified && k.open),
    scopes = [...new Set(centres.map((k) => k.sector).filter(Boolean))];
  const nearest = selected
    ? verified.reduce((best, k) => {
        const d = latLng(selected.lat, selected.lng).distanceTo([k.lat, k.lng]);
        return !best || d < best.d ? { k, d } : best;
      }, null)
    : null;
  const rows = centres.filter(
    (k) =>
      (!onlyOpen || (k.verified && k.open)) &&
      [k.id, k.name, k.nameEn, k.sector]
        .join(" ")
        .toLowerCase()
        .includes(directorySearch.trim().toLowerCase()),
  );
  function openArea(id) {
    setNearby(id);
    const k = centres.find((k) => k.id === id);
    if (k) setFocus({ ...k, zoom: 15 });
  }
  async function changePath(i, open) {
    if (pathBusy) return;
    setPathBusy(true);
    setActionErr("");
    try {
      await api("paths/" + i, {
        token,
        method: "PUT",
        body: { revision: ops.revision, open },
      });
      await refresh();
    } catch (e) {
      await refresh();
      setActionErr(e?.status === 409 ? t.conflict : t.saveFailed);
    } finally {
      setPathBusy(false);
    }
  }
  const metrics = [
    [
      t.liveSessions,
      feed?.live,
      Users,
      () => {
        setTab("map");
        setFresh("live");
        setSearch("");
        setSector("");
        setNearby("");
        setFollow("");
      },
    ],
    [
      t.staleSessions,
      feed?.stale,
      Clock3,
      () => {
        setTab("map");
        setFresh("stale");
        setSearch("");
        setSector("");
        setNearby("");
        setFollow("");
      },
    ],
    [
      t.openCentres,
      verified.length,
      Building2,
      () => {
        setOnlyOpen(true);
        setDirectorySearch("");
        setTab("centres");
      },
    ],
    [t.waitingFix, feed?.waiting, LocateFixed, null],
  ];
  if (central) metrics.splice(2, 1);
  function openShare(code) {
    setSearch("");
    setSector("");
    setNearby("");
    setFresh("");
    setRole("");
    setFollow(code);
    setTab("map");
  }
  return (
    <div className="shell">
      <aside>
        <Brand t={t} />
        <nav>
          {links.map(([id, label, Icon]) => (
            <button
              key={id}
              aria-current={tab === id ? "page" : undefined}
              onClick={() => {
                setTab(id);
                if (id === "centres") setOnlyOpen(false);
              }}
            >
              <Icon size={19} />
              <span>{t[label] || a[label]}</span>
            </button>
          ))}
        </nav>
        <div className="operator">
          <ShieldCheck size={20} />
          <div>
            <small>{t.signedOperator}</small>
            <strong>{account.displayName || account.user}</strong>
          </div>
        </div>
      </aside>
      <main className="workspace">
        <header className="top">
          <div>
            <span className="place">
              <MapPin size={14} />
              {t.place}
            </span>
            <h1>{admin ? a.admin : central ? a.staff : t.controlRoom}</h1>
          </div>
          <div className="actions">
            <Language t={t} toggle={toggle} />
            <button
              className="icon"
              aria-label={t.signOutControl}
              title={t.signOutControl}
              onClick={logout}
            >
              <LogOut size={19} />
            </button>
          </div>
        </header>
        {central && <p>{a.staffMobile}</p>}
        <div className="metrics">
          {metrics.map(([label, n, Icon, action]) => {
            const Tag = action ? "button" : "div";
            return (
              <Tag key={label} className="metric" onClick={action || undefined}>
                <span className="metric-icon">
                  <Icon size={20} />
                </span>
                <div>
                  <small>{label}</small>
                  <strong>{n ?? "—"}</strong>
                </div>
              </Tag>
            );
          })}
        </div>
        {(admin || central) && (
          <div className="role-counts">
            {["yatri", "central_staff"].map((type) => (
              <button
                key={type}
                onClick={() => {
                  setRole(type);
                  setFollow("");
                  setTab("map");
                }}
              >
                {a[type]} · {a.live}{" "}
                {feed?.byRole?.[type]?.live ?? (online ? 0 : "—")}
                {admin &&
                  overview &&
                  " / " +
                    overview.counts
                      .filter((r) => r._id.role === type)
                      .reduce((sum, r) => sum + r.count, 0)}
              </button>
            ))}
            {admin && overview && (
              <span>
                {a.mail} · {overview.mailFailures}
              </span>
            )}
          </div>
        )}
        <section className="section-head">
          <h2>
            {t[links.find((n) => n[0] === tab)?.[1]] ||
              a[links.find((n) => n[0] === tab)?.[1]]}
          </h2>
          <div className="connect">
            <i className={online ? "green" : ""} />
            {online ? t.connected : t.disconnected}
            {last && <time>{time(last, lang)}</time>}
            <button
              className="icon"
              aria-label={t.refreshMap}
              onClick={() => {
                setActionErr("");
                refresh();
              }}
            >
              <RefreshCw size={16} />
            </button>
          </div>
        </section>
        {err && <p role="alert">{t.unavailable}</p>}
        {actionErr && <p role="alert">{actionErr}</p>}
        {tab === "map" && (
          <div className="map-grid">
            <article className="card map-card">
              <LiveMap
                centres={centres.filter((k) => !sector || k.sector === sector)}
                feed={feed}
                follow={follow}
                focus={focus}
                select={setFollow}
                edit={central ? undefined : setEditor}
                onView={setBounds}
                lang={lang}
                t={t}
                trail={trail}
              />
              <div className="legend">
                {[
                  [admin || central ? a.yatri : t.live, "yatri"],
                  ...(admin || central
                    ? [[a.central_staff, "staff-location"]]
                    : []),
                  [t.openCentre, "open"],
                  [t.illustrative, "sample"],
                  [t.closedCentre, "closed"],
                ].map(([v, c]) => (
                  <span key={v}>
                    <i className={c} />
                    {v}
                  </span>
                ))}
              </div>
            </article>
            <section className="card panel">
              <h3>
                <Radio size={19} />
                {t.sessions}
              </h3>
              <label className="search">
                <Search size={16} />
                <input
                  aria-label={t.searchCode}
                  placeholder={t.searchCode}
                  maxLength={10}
                  value={search}
                  onChange={(e) => setSearch(e.target.value.toUpperCase())}
                />
              </label>
              {(admin || central) && (
                <label>
                  {a.role}
                  <select
                    value={role}
                    onChange={(e) => {
                      setRole(e.target.value);
                      setFollow("");
                    }}
                  >
                    <option value="">{a.all}</option>
                    {[
                      "yatri",
                      "central_staff",
                      ...(admin ? ["anonymous"] : []),
                    ].map((value) => (
                      <option key={value} value={value}>
                        {a[value]}
                      </option>
                    ))}
                  </select>
                </label>
              )}
              <label>
                {t.status}
                <select
                  value={freshness}
                  onChange={(e) => setFresh(e.target.value)}
                >
                  <option value="">{t.choose}</option>
                  <option value="live">{t.live}</option>
                  <option value="stale">{t.staleSessions}</option>
                </select>
              </label>
              {scopes.length > 0 && (
                <label>
                  {t.sectorLabel}
                  <select
                    value={sector}
                    onChange={(e) => setSector(e.target.value)}
                  >
                    <option value="">{t.allSectors}</option>
                    {scopes.map((s) => (
                      <option key={s}>{s}</option>
                    ))}
                  </select>
                </label>
              )}
              <label>
                {t.kendras}
                <select
                  value={nearby}
                  onChange={(e) => openArea(e.target.value)}
                >
                  <option value="">{t.allKendras}</option>
                  {centres.map((k) => (
                    <option key={k.id} value={k.id}>
                      {display(k)}
                    </option>
                  ))}
                </select>
              </label>
              {sessionList.length ? (
                <div className="session-list">
                  {sessionList.map((s) => (
                    <button key={s.code} onClick={() => setFollow(s.code)}>
                      <span>
                        {s.displayName || s.code}
                        {s.role && <small> · {a[s.role]}</small>}
                      </span>
                      <small>{time(s.captured, lang)}</small>
                    </button>
                  ))}
                </div>
              ) : (
                <p className="empty">{t.noVisible}</p>
              )}
              {selected && (
                <div className="details">
                  <button
                    className="icon"
                    onClick={() => setFollow("")}
                    aria-label={t.releaseSession}
                  >
                    <X size={16} />
                  </button>
                  <strong>{selected.displayName || selected.code}</strong>
                  {selected.role && (
                    <p>
                      {a[selected.role]} · {selected.code}
                    </p>
                  )}
                  <p>
                    {t.lastFix} · {time(selected.captured, lang)}
                  </p>
                  <p>
                    {t.accuracyLabel} ±{Math.round(selected.accuracy)}{" "}
                    {t.metreUnit}
                  </p>
                  {nearest && (
                    <p>
                      {t.nearest} · {display(nearest.k)}
                    </p>
                  )}
                </div>
              )}
            </section>
          </div>
        )}
        {(tab === "yatris" || tab === "staff") && (
          <People
            key={tab}
            staff={tab === "staff"}
            admin={admin}
            centres={centres}
            account={account}
            lang={lang}
            onMap={openShare}
          />
        )}
        {tab === "centres" && (
          <section className="card data">
            <div className="toolbar">
              <label className="search">
                <Search size={16} />
                <input
                  aria-label={t.kendras}
                  placeholder={t.kendras}
                  value={directorySearch}
                  onChange={(e) => setDirectorySearch(e.target.value)}
                />
              </label>
              <label className="toggle">
                <input
                  type="checkbox"
                  checked={onlyOpen}
                  onChange={(e) => setOnlyOpen(e.target.checked)}
                />
                {t.openCentres}
              </label>
              <button className="primary" onClick={() => setEditor(null)}>
                <Plus size={16} />
                {t.newCentre}
              </button>
            </div>
            <div className="scroll">
              <table>
                <thead>
                  <tr>
                    <th>{t.kendraIdLabel}</th>
                    <th>{t.kendras}</th>
                    <th>{t.sectorLabel}</th>
                    <th>{t.status}</th>
                    <th />
                  </tr>
                </thead>
                <tbody>
                  {rows.map((k) => (
                    <tr key={k.id}>
                      <td>{k.id}</td>
                      <td>
                        <strong>{display(k)}</strong>
                        <small>
                          {lang === "hi" ? k.landmark : k.landmarkEn}
                        </small>
                      </td>
                      <td>{k.sector || "—"}</td>
                      <td>
                        {!k.verified
                          ? t.illustrative
                          : k.open
                            ? t.openCentre
                            : t.closedCentre}
                      </td>
                      <td>
                        <button onClick={() => setEditor(k)}>
                          {t.editCentre}
                        </button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
            {!rows.length && <p>{t.noCentres}</p>}
          </section>
        )}
        {tab === "paths" && (
          <section className="card data">
            {ops.paths.length ? (
              ops.paths.map((p, i) => (
                <div className="path-row" key={i}>
                  <div>
                    <strong>{display(p)}</strong>
                    <small>
                      {p.start} → {p.end}
                    </small>
                  </div>
                  <label className="toggle">
                    <input
                      type="checkbox"
                      disabled={pathBusy}
                      checked={p.open}
                      onChange={(e) => changePath(i, e.target.checked)}
                    />
                    {p.open ? t.openCentre : t.closedCentre}
                  </label>
                </div>
              ))
            ) : (
              <p className="empty">{t.emptyPaths}</p>
            )}
          </section>
        )}
        {tab === "activity" && (
          <section className="card data scroll">
            {ops.audit.length ? (
              <table>
                <thead>
                  <tr>
                    {[t.when, t.signedOperator, t.action, t.subject].map(
                      (s) => (
                        <th key={s}>{s}</th>
                      ),
                    )}
                  </tr>
                </thead>
                <tbody>
                  {ops.audit.map((a, i) => (
                    <tr key={i}>
                      <td>
                        {new Date(a.at * 1000).toLocaleString(
                          lang === "hi" ? "hi-IN" : "en-IN",
                        )}
                      </td>
                      <td>{a.actor}</td>
                      <td>{a.action}</td>
                      <td>{a.subject || "—"}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            ) : (
              <p className="empty">{t.emptyAudit}</p>
            )}
          </section>
        )}
      </main>
      {editor !== undefined && (
        <Editor
          centre={editor}
          token={token}
          lang={lang}
          t={t}
          close={() => setEditor(undefined)}
          saved={() => {
            setEditor(undefined);
            refresh();
          }}
        />
      )}
    </div>
  );
}

function App() {
  const [lang, setLang] = useState(() => {
    const requested = new URLSearchParams(location.search).get("lang");
    if (requested === "en" || requested === "hi") return requested;
    return localStorage.getItem("kumbh-room-lang") === "en" ? "en" : "hi";
  });
  const [account, setAccount] = useState(null),
    [config, setConfig] = useState(null),
    t = labels[lang] || labels.hi;
  const staffPortal = location.pathname.startsWith("/staff/");
  const legacyPortal = location.pathname === "/admin/legacy";
  function toggle() {
    const next = lang === "hi" ? "en" : "hi";
    setLang(next);
  }
  useEffect(() => {
    localStorage.setItem("kumbh-room-lang", lang);
    const url = new URL(location.href);
    if (url.searchParams.has("lang")) {
      url.searchParams.delete("lang");
      history.replaceState(history.state, "", url);
    }
    document.documentElement.lang = lang;
    document.title = t.controlRoom + " · " + t.app;
  }, [lang, t]);
  useEffect(() => {
    api("auth/config")
      .then(setConfig)
      .catch((error) => setConfig({ legacy: error.status === 404 }));
    if (!legacyPortal)
      api("auth/me")
        .then(({ account: identity }) => {
          if (identity.role !== "yatri") setAccount(identity);
        })
        .catch(() => {});
  }, [legacyPortal]);
  const clearSession = useCallback(() => {
    if (account?.role)
      history.replaceState(
        null,
        "",
        account.role === "super_admin" ? "/admin/login" : "/staff/login",
      );
    setAccount(null);
  }, [account]);
  const logout = useCallback(() => {
    if (account)
      api(account.token ? "login" : "auth/session", {
        method: "DELETE",
        token: account.token,
      }).catch(() => {});
    clearSession();
  }, [account, clearSession]);
  if (account?.role === "kendra_staff")
    return (
      <main className="account-splash">
        <Brand t={t} />
        <p>{accountWords(lang).kendraMobile}</p>
        <button className="primary" onClick={logout}>
          {t.signOutControl}
        </button>
      </main>
    );
  if (!config && !account)
    return (
      <main className="account-splash">
        <Brand t={t} />
      </main>
    );
  const useLegacy =
    !staffPortal &&
    config?.legacy &&
    (legacyPortal || (!config.accounts && location.pathname === "/admin"));
  return account ? (
    <Dashboard
      key={account.id || account.user}
      account={account}
      logout={logout}
      clearSession={clearSession}
      lang={lang}
      t={t}
      toggle={toggle}
    />
  ) : useLegacy ? (
    <Login t={t} toggle={toggle} onLogin={setAccount} />
  ) : (
    <AccountLogin
      admin={!staffPortal}
      lang={lang}
      brand={<Brand t={t} />}
      language={<Language t={t} toggle={toggle} />}
      onLogin={setAccount}
      legacy={config?.legacy}
    />
  );
}
createRoot(document.getElementById("root")).render(<App />);
