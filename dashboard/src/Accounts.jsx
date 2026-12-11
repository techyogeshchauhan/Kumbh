import React, { useEffect, useState } from "react";
import {
  startAuthentication,
  startRegistration,
} from "@simplewebauthn/browser";
import { api } from "./client.js";

const words = {
  en: {
    admin: "Super Admin",
    staff: "Central Staff",
    signIn: "Sign in",
    email: "Email",
    password: "Password",
    forgot: "Forgot password?",
    invite: "Accept staff invitation",
    code: "Six-digit code",
    verify: "Verify",
    sent: "If the address is eligible, a code will arrive by email.",
    resend: "Resend code",
    sendCode: "Send email code",
    newPassword: "New password",
    save: "Save",
    back: "Back to sign-in",
    setup:
      "Add this key to your authenticator app, then enter its current code.",
    passkey: "Continue with passkey",
    bad: "Could not complete the request. Check the details and try again.",
    complete: "Password saved. Sign in to continue.",
    setupCode: "Enter the code sent to your work email.",
    yatris: "Yatri Management",
    roster: "Staff Management",
    search: "Search by name, registration ID or email",
    lookup: "Yatri lookup",
    scopedSearch: "Search sharing Yatris by name or registration ID",
    all: "All",
    active: "Active",
    suspended: "Suspended",
    live: "Live",
    stale: "Stale",
    waiting: "Waiting for a fix",
    off: "Not sharing",
    map: "View on map",
    name: "Name",
    role: "Role",
    area: "Kendra",
    location: "Location",
    status: "Account status",
    next: "Next",
    prev: "Previous",
    noRows: "No matching accounts",
    details: "Details",
    photo: "View registration photo",
    hide: "Hide photo",
    verified: "Email verified",
    suspend: "Suspend",
    activate: "Reactivate",
    revoke: "Revoke sessions",
    send: "Send invitation",
    invited: "Invitation queued for email delivery.",
    kendra_staff: "Kendra Staff",
    central_staff: "Central Staff",
    super_admin: "Super Admin",
    yatri: "Yatri",
    anonymous: "Assistance code",
    cases: "Allow kendra case work",
    mail: "Recent email failures",
    change: "Save staff access",
    staffMobile: "Use the Kumbh Help app to start or stop on-duty sharing.",
    signAgain: "Sign in again to make access changes.",
    updated: "Account updated",
    passwordHint: "Use at least 15 characters.",
    kendraMobile: "Open the Kumbh Help app for your kendra workspace.",
  },
  hi: {
    admin: "सुपर एडमिन",
    staff: "केंद्रीय स्टाफ",
    signIn: "साइन इन",
    email: "ईमेल",
    password: "पासवर्ड",
    forgot: "पासवर्ड भूल गए?",
    invite: "स्टाफ आमंत्रण स्वीकार करें",
    code: "छह अंकों का कोड",
    verify: "सत्यापित करें",
    sent: "पात्र ईमेल पते पर कोड भेजा जाएगा।",
    resend: "कोड फिर भेजें",
    sendCode: "ईमेल कोड भेजें",
    newPassword: "नया पासवर्ड",
    save: "सहेजें",
    back: "साइन इन पर वापस जाएँ",
    setup: "यह कुंजी अपने ऑथेंटिकेटर ऐप में जोड़ें और उसका मौजूदा कोड भरें।",
    passkey: "पासकी से जारी रखें",
    bad: "अनुरोध पूरा नहीं हुआ। विवरण जाँचें और फिर प्रयास करें।",
    complete: "पासवर्ड सहेजा गया। जारी रखने के लिए साइन इन करें।",
    setupCode: "कार्य ईमेल पर भेजा गया कोड भरें।",
    yatris: "यात्री प्रबंधन",
    roster: "स्टाफ प्रबंधन",
    search: "नाम, पंजीकरण आईडी या ईमेल से खोजें",
    lookup: "यात्री खोज",
    scopedSearch: "नाम या पंजीकरण आईडी से साझा कर रहे यात्री खोजें",
    all: "सभी",
    active: "सक्रिय",
    suspended: "निलंबित",
    live: "लाइव",
    stale: "पुरानी स्थिति",
    waiting: "स्थान की प्रतीक्षा",
    off: "साझा नहीं",
    map: "नक्शे पर देखें",
    name: "नाम",
    role: "भूमिका",
    area: "केंद्र",
    location: "स्थान",
    status: "खाता स्थिति",
    next: "अगला",
    prev: "पिछला",
    noRows: "कोई खाता नहीं मिला",
    details: "विवरण",
    photo: "पंजीकरण फोटो देखें",
    hide: "फोटो छिपाएँ",
    verified: "ईमेल सत्यापित",
    suspend: "निलंबित करें",
    activate: "फिर सक्रिय करें",
    revoke: "सत्र समाप्त करें",
    send: "आमंत्रण भेजें",
    invited: "ईमेल आमंत्रण भेजने के लिए कतार में है।",
    kendra_staff: "केंद्र कर्मचारी",
    central_staff: "केंद्रीय स्टाफ",
    super_admin: "सुपर एडमिन",
    yatri: "यात्री",
    anonymous: "सहायता कोड",
    cases: "केंद्र के मामलों का अधिकार दें",
    mail: "हाल के ईमेल विफल",
    change: "स्टाफ पहुँच सहेजें",
    staffMobile: "ड्यूटी पर स्थान साझा करने के लिए कुंभ हेल्प ऐप खोलें।",
    signAgain: "पहुँच बदलने के लिए फिर साइन इन करें।",
    updated: "खाता अपडेट हुआ",
    passwordHint: "कम से कम 15 अक्षर रखें।",
    kendraMobile: "अपने केंद्र के कार्य के लिए कुंभ हेल्प ऐप खोलें।",
  },
};
export const accountWords = (lang) => words[lang] || words.en;

export function AccountLogin({
  admin,
  lang,
  brand,
  language,
  onLogin,
  legacy,
}) {
  const a = accountWords(lang);
  const [step, setStep] = useState("login");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [code, setCode] = useState("");
  const [challenge, setChallenge] = useState(null);
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState("");
  const [error, setError] = useState("");
  const post = (path, body) => api("auth/" + path, { method: "POST", body });
  function go(next) {
    setStep(next);
    setError("");
    setMessage("");
    setCode("");
    setPassword("");
  }
  function factor(data) {
    setChallenge(data);
    go(data.factor);
    if (data.factor === "email") setMessage(a.setupCode);
  }
  async function submit(event) {
    event.preventDefault();
    if (busy) return;
    setBusy(true);
    setError("");
    try {
      switch (step) {
        case "login":
          factor(
            await post((admin ? "admin" : "staff") + "/login", {
              email,
              password,
            }),
          );
          break;
        case "forgot":
          await post("password/forgot", { email });
          go("resetCode");
          setMessage(a.sent);
          break;
        case "resetCode":
        case "invite": {
          const data = await post(
            step === "invite" ? "staff/invitations/verify" : "password/verify",
            { email, code },
          );
          setChallenge(data);
          go(step === "invite" ? "invitePassword" : "resetPassword");
          break;
        }
        case "resetPassword":
        case "invitePassword":
          await post(
            step === "resetPassword"
              ? "password/reset"
              : "staff/invitations/accept",
            { grant: challenge.grant, password },
          );
          go("login");
          setMessage(a.complete);
          break;
        case "email":
          factor(await post("mfa/enroll", { grant: challenge.grant, code }));
          break;
        case "totp":
          onLogin(
            (
              await post("mfa/verify", {
                grant: challenge.grant,
                kind: "totp",
                code,
              })
            ).account,
          );
          break;
        case "passkey": {
          const input = { optionsJSON: challenge.options };
          const response = await (challenge.enroll
            ? startRegistration(input)
            : startAuthentication(input));
          onLogin(
            (
              await post("mfa/verify", {
                grant: challenge.grant,
                kind: "passkey",
                response,
              })
            ).account,
          );
          break;
        }
      }
    } catch {
      setError(a.bad);
    } finally {
      setBusy(false);
    }
  }
  const emailField = ["login", "forgot", "invite", "resetCode"].includes(step);
  const codeField = ["email", "totp", "invite", "resetCode"].includes(step);
  const passwordField = ["login", "resetPassword", "invitePassword"].includes(
    step,
  );
  return (
    <main className="login">
      <section className="photo">{brand}</section>
      <section className="login-content account-signin">
        <div className="account-inner">
          <div className="account-heading">
            {brand}
            {language}
          </div>
          <h1>{admin ? a.admin : a.staff}</h1>
          <form className="account-form" onSubmit={submit}>
            {emailField && (
              <label>
                {a.email}
                <input
                  type="email"
                  autoComplete="username"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  required
                />
              </label>
            )}
            {passwordField && (
              <label>
                {step === "login" ? a.password : a.newPassword}
                <input
                  type="password"
                  autoComplete={
                    step === "login" ? "current-password" : "new-password"
                  }
                  value={password}
                  minLength={step === "login" ? 1 : 15}
                  onChange={(e) => setPassword(e.target.value)}
                  required
                />
                {step !== "login" && <small>{a.passwordHint}</small>}
              </label>
            )}
            {challenge?.enroll && step === "totp" && (
              <p>
                {a.setup}
                <code className="setup-key">{challenge.setupKey}</code>
              </p>
            )}
            {codeField && (
              <label>
                {a.code}
                <input
                  type="text"
                  inputMode="numeric"
                  autoComplete="one-time-code"
                  value={code}
                  onChange={(e) => setCode(e.target.value)}
                  pattern="[0-9]{6}"
                  required
                />
              </label>
            )}
            {message && <p role="status">{message}</p>}
            {error && (
              <p role="alert" className="account-error">
                {error}
              </p>
            )}
            <button className="primary" disabled={busy}>
              {step === "passkey"
                ? a.passkey
                : step === "login"
                  ? a.signIn
                  : codeField
                    ? a.verify
                    : step === "forgot"
                      ? a.sendCode
                      : a.save}
            </button>
          </form>
          <div className="account-links">
            {step === "login" ? (
              <>
                <button onClick={() => go("forgot")}>{a.forgot}</button>
                {!admin && (
                  <button onClick={() => go("invite")}>{a.invite}</button>
                )}
                <a href={admin ? "/staff/login" : "/admin/login"}>
                  {admin ? a.staff : a.admin}
                </a>
                {legacy && admin && (
                  <a href="/admin/legacy">
                    {lang === "hi" ? "पायलट ऑपरेटर" : "Pilot operator"}
                  </a>
                )}
              </>
            ) : (
              <>
                <button onClick={() => go("login")}>{a.back}</button>
                {step === "resetCode" && (
                  <button onClick={() => go("forgot")}>{a.resend}</button>
                )}
              </>
            )}
          </div>
        </div>
      </section>
    </main>
  );
}

const defaultAccess = {
  role: "central_staff",
  assignments: [],
  kendraCases: false,
};
function StaffAccess({ value, onChange, centres, a, lang }) {
  return (
    <>
      <label>
        {a.role}
        <select
          value={value.role}
          onChange={(e) => onChange({ ...value, role: e.target.value })}
        >
          {["central_staff", "kendra_staff", "super_admin"].map((role) => (
            <option key={role} value={role}>
              {a[role]}
            </option>
          ))}
        </select>
      </label>
      {value.role !== "super_admin" && (
        <label>
          {a.area}
          <select
            multiple
            required
            value={value.assignments}
            onChange={(e) =>
              onChange({
                ...value,
                assignments: Array.from(
                  e.target.selectedOptions,
                  (o) => o.value,
                ),
              })
            }
          >
            {centres.map((k) => (
              <option key={k.id} value={k.id}>
                {lang === "hi" ? k.name : k.nameEn}
              </option>
            ))}
          </select>
        </label>
      )}
      {value.role === "central_staff" && (
        <label className="inline-check">
          <input
            type="checkbox"
            checked={value.kendraCases}
            onChange={(e) =>
              onChange({ ...value, kendraCases: e.target.checked })
            }
          />
          {a.cases}
        </label>
      )}
    </>
  );
}

export function People({ staff, admin, centres, account, lang, onMap }) {
  const a = accountWords(lang);
  const endpoint = staff ? "admin/staff" : "yatris";
  const [filter, setFilter] = useState({
    q: "",
    status: "",
    sharing: "",
    area: "",
  });
  const [pages, setPages] = useState([""]);
  const [result, setResult] = useState({ items: [], next: null });
  const [selected, setSelected] = useState(null);
  const [access, setAccess] = useState(defaultAccess);
  const [invite, setInvite] = useState({
    ...defaultAccess,
    displayName: "",
    email: "",
  });
  const [showPhoto, setShowPhoto] = useState(false);
  const [feedback, setFeedback] = useState("");
  const [busy, setBusy] = useState(false);
  const [revision, refresh] = useState(0);
  const [loading, setLoading] = useState(true);
  function update(key, value) {
    setPages([""]);
    setFilter((state) => ({ ...state, [key]: value }));
  }
  useEffect(() => {
    const query = new URLSearchParams(
      Object.entries({ ...filter, after: pages.at(-1) }).filter(
        ([, value]) => value,
      ),
    );
    let active = true;
    setLoading(true);
    const timer = setTimeout(async () => {
      try {
        const data = await api(endpoint + "?" + query);
        if (active) setResult(data);
      } catch {
        if (active) setFeedback(a.bad);
      } finally {
        if (active) setLoading(false);
      }
    }, 200);
    return () => {
      active = false;
      clearTimeout(timer);
    };
  }, [filter, pages, endpoint, revision, a]);
  async function run(action, success) {
    if (busy) return;
    setBusy(true);
    setFeedback("");
    try {
      await action();
      if (success) setFeedback(success);
    } catch (error) {
      setFeedback(error.status === 403 ? a.signAgain : a.bad);
    } finally {
      setBusy(false);
    }
  }
  function open(id) {
    setShowPhoto(false);
    return run(async () => {
      const person = await api(endpoint + "/" + id);
      setSelected(person);
      setAccess({
        role: person.role,
        assignments: person.assignments || [],
        kendraCases: person.kendraCases || false,
      });
    });
  }
  function modify(suffix, body, method = "PATCH") {
    return run(async () => {
      await api("admin/users/" + selected.id + suffix, { method, body });
      setSelected(await api(endpoint + "/" + selected.id));
      refresh((n) => n + 1);
    }, a.updated);
  }
  const managed =
    admin && selected && !selected.protectedAdmin && selected.id !== account.id;
  return (
    <section className="panel people">
      <h2>{staff ? a.roster : admin ? a.yatris : a.lookup}</h2>
      {staff && (
        <details className="invite-form">
          <summary>{a.send}</summary>
          <form
            className="account-form"
            onSubmit={(e) => {
              e.preventDefault();
              run(async () => {
                await api("admin/staff/invitations", {
                  method: "POST",
                  body: invite,
                });
                setInvite({ ...defaultAccess, displayName: "", email: "" });
              }, a.invited);
            }}
          >
            <label>
              {a.name}
              <input
                required
                value={invite.displayName}
                onChange={(e) =>
                  setInvite({ ...invite, displayName: e.target.value })
                }
              />
            </label>
            <label>
              {a.email}
              <input
                required
                type="email"
                value={invite.email}
                onChange={(e) =>
                  setInvite({ ...invite, email: e.target.value })
                }
              />
            </label>
            <StaffAccess
              value={invite}
              onChange={setInvite}
              centres={centres}
              a={a}
              lang={lang}
            />
            <button className="primary" disabled={busy}>
              {a.send}
            </button>
          </form>
        </details>
      )}
      <div className="people-filter">
        <input
          type="search"
          aria-label={admin ? a.search : a.scopedSearch}
          placeholder={admin ? a.search : a.scopedSearch}
          value={filter.q}
          onChange={(e) => update("q", e.target.value)}
        />
        {admin && (
          <select
            aria-label={a.status}
            value={filter.status}
            onChange={(e) => update("status", e.target.value)}
          >
            <option value="">{a.status}</option>
            <option value="active">{a.active}</option>
            <option value="suspended">{a.suspended}</option>
          </select>
        )}
        <select
          aria-label={a.location}
          value={filter.sharing}
          onChange={(e) => update("sharing", e.target.value)}
        >
          <option value="">{a.location}</option>
          {["live", "stale", "waiting", ...(admin ? ["off"] : [])].map(
            (value) => (
              <option key={value} value={value}>
                {a[value]}
              </option>
            ),
          )}
        </select>
        <select
          aria-label={a.area}
          value={filter.area}
          onChange={(e) => update("area", e.target.value)}
        >
          <option value="">{a.area}</option>
          {centres
            .filter((k) => admin || account.assignments.includes(k.id))
            .map((k) => (
              <option key={k.id} value={k.id}>
                {lang === "hi" ? k.name : k.nameEn}
              </option>
            ))}
        </select>
      </div>
      {feedback && <p role="status">{feedback}</p>}
      <div className="people-table" aria-busy={loading}>
        <table>
          <thead>
            <tr>
              <th>{a.name}</th>
              {admin && <th>{a.email}</th>}
              <th>{a.role}</th>
              <th>{a.status}</th>
              <th>{a.location}</th>
              <th>{a.details}</th>
            </tr>
          </thead>
          <tbody>
            {result.items.map((person) => (
              <tr key={person.id}>
                <td>{person.displayName}</td>
                {admin && <td>{person.email}</td>}
                <td>{a[person.role]}</td>
                <td>{a[person.status]}</td>
                <td>
                  {a[person.location.status]} {person.location.scope || ""}
                </td>
                <td>
                  <button onClick={() => open(person.id)} disabled={busy}>
                    {a.details}
                  </button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
        {!loading && result.items.length === 0 && <p>{a.noRows}</p>}
      </div>
      <div className="account-links">
        <button
          disabled={pages.length <= 1 || loading}
          onClick={() => setPages((p) => p.slice(0, -1))}
        >
          {a.prev}
        </button>
        <button
          disabled={!result.next || loading}
          onClick={() => setPages((p) => [...p, result.next])}
        >
          {a.next}
        </button>
      </div>
      {selected && (
        <section className="person-detail">
          <h3>{selected.displayName}</h3>
          <p>{selected.id}</p>
          {admin && selected.verifiedAt && (
            <p>
              {a.verified} ·{" "}
              {new Date(selected.verifiedAt).toLocaleDateString(
                lang === "hi" ? "hi-IN" : "en-IN",
              )}
            </p>
          )}
          <div className="account-links">
            {selected.location.captured && (
              <button onClick={() => onMap(selected.location.code)}>
                {a.map}
              </button>
            )}
            {admin && !staff && (
              <button onClick={() => setShowPhoto(!showPhoto)}>
                {showPhoto ? a.hide : a.photo}
              </button>
            )}
            {managed && (
              <>
                <button
                  disabled={busy}
                  onClick={() =>
                    modify("/status", {
                      status:
                        selected.status === "active" ? "suspended" : "active",
                    })
                  }
                >
                  {selected.status === "active" ? a.suspend : a.activate}
                </button>
                <button
                  disabled={busy}
                  onClick={() => modify("/sessions", undefined, "DELETE")}
                >
                  {a.revoke}
                </button>
              </>
            )}
          </div>
          {showPhoto && (
            <img
              className="registration-photo"
              src={"/api/admin/yatris/" + selected.id + "/photo"}
              alt={a.photo}
            />
          )}
          {staff && managed && (
            <form
              className="account-form"
              onSubmit={(e) => {
                e.preventDefault();
                modify("/role", access);
              }}
            >
              <StaffAccess
                value={access}
                onChange={setAccess}
                centres={centres}
                a={a}
                lang={lang}
              />
              <button className="primary" disabled={busy}>
                {a.change}
              </button>
            </form>
          )}
        </section>
      )}
    </section>
  );
}
