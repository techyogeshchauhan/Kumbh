import React, { useEffect, useMemo, useRef, useState } from "react";
import { X, MapPin } from "lucide-react";
import { api } from "./client.js";
import LiveMap from "./LiveMap.jsx";

export default function Editor({ centre, token, close, saved, lang, t }) {
  const [k, set] = useState(() => ({
    id: centre?.id ?? "",
    name: centre?.name ?? "",
    nameEn: centre?.nameEn ?? "",
    lat: centre?.lat ?? "",
    lng: centre?.lng ?? "",
    sector: centre?.sector ?? "",
    hours: centre?.hours ?? "",
    landmark: centre?.landmark ?? "",
    landmarkEn: centre?.landmarkEn ?? "",
    verified: centre?.verified ?? false,
    open: centre?.open ?? true,
    revision: centre?.revision ?? 0,
  }));
  const [preview, setPreview] = useState(false),
    [busy, setBusy] = useState(false),
    [error, setError] = useState("");
  const dialog = useRef();
  useEffect(() => {
    dialog.current.showModal();
  }, []);
  const change = (field, value) => set((old) => ({ ...old, [field]: value }));
  const fields = [
    ["id", t.kendraIdLabel],
    ["sector", t.sectorLabel],
    ["name", t.nameHi],
    ["nameEn", t.nameEn],
    ["lat", t.latitudeLabel],
    ["lng", t.longitudeLabel],
    ["landmark", t.landHi],
    ["landmarkEn", t.landEn],
    ["hours", t.hoursLabel],
  ];

  const clean = useMemo(
    () => ({
      ...k,
      id: String(k.id).trim(),
      name: String(k.name).trim(),
      nameEn: String(k.nameEn).trim(),
      sector: String(k.sector).trim(),
      landmark: String(k.landmark).trim(),
      landmarkEn: String(k.landmarkEn).trim(),
      hours: String(k.hours).trim(),
      lat: Number(k.lat),
      lng: Number(k.lng),
    }),
    [k],
  );
  const previewCentres = useMemo(() => [clean], [clean]);
  const previewFocus = useMemo(() => ({ lat: clean.lat, lng: clean.lng }), [clean.lat, clean.lng]);

  async function submit(e) {
    e.preventDefault();
    setError("");
    if (!preview) {
      if (
        !/^[a-zA-Z0-9_-]{1,40}$/.test(clean.id) ||
        !clean.name ||
        !clean.nameEn ||
        !Number.isFinite(clean.lat) ||
        !Number.isFinite(clean.lng) ||
        clean.lat < -90 ||
        clean.lat > 90 ||
        clean.lng < -180 ||
        clean.lng > 180
      ) {
        setError(t.invalidFields);
        return;
      }
      setPreview(true);
      return;
    }
    setBusy(true);
    try {
      await api("kendras/" + encodeURIComponent(clean.id), {
        token,
        method: "PUT",
        body: clean,
      });
      saved();
    } catch (err) {
      setError(
        err.status === 422
          ? t.invalidFields
          : err.status === 409
            ? t.conflict
            : t.saveFailed,
      );
    } finally {
      setBusy(false);
    }
  }
  return (
    <dialog
      ref={dialog}
      className="dialog"
      aria-label={t.editCentre}
      onCancel={(e) => {
        e.preventDefault();
        if (!busy) close();
      }}
    >
      <form onSubmit={submit}>
        <header>
          <h2>
            <MapPin size={20} />
            {preview ? t.reviewCentre : centre ? t.editCentre : t.newCentre}
          </h2>
          <button type="button" className="icon" disabled={busy} onClick={close} aria-label={t.closeMap}>
            <X />
          </button>
        </header>
        {preview ? (
          <>
            <div className="preview">
              <LiveMap centres={previewCentres} focus={previewFocus} lang={lang} t={t} />
            </div>
            <h3>
              {clean.name} · {clean.nameEn}
            </h3>
            <p>
              {[
                clean.id,
                clean.sector,
                clean.landmark,
                clean.landmarkEn,
                clean.hours,
                clean.verified ? t.verifiedEntrance : t.illustrative,
                clean.open ? t.openCentre : t.closedCentre,
              ]
                .filter(Boolean)
                .join(" · ")}
            </p>
          </>
        ) : (
          <div className="fields">
            {fields.map(([field, label]) => {
              const coord = field === "lat" || field === "lng";
              const bound = field === "lat" ? 90 : 180;
              return (
                <label key={field}>
                  {label}
                  <input
                    required={["id", "name", "nameEn", "lat", "lng"].includes(field)}
                    disabled={field === "id" && !!centre}
                    type={coord ? "number" : "text"}
                    min={coord ? -bound : undefined}
                    max={coord ? bound : undefined}
                    step={coord ? "any" : undefined}
                    pattern={field === "id" ? "[A-Za-z0-9_\\-]{1,40}" : undefined}
                    maxLength={
                      field === "id" ? 40 : field === "sector" ? 100 : field === "hours" ? 80 : 160
                    }
                    value={k[field]}
                    onChange={(e) => change(field, e.target.value)}
                  />
                </label>
              );
            })}
            {["verified", "open"].map((f) => (
              <label className="toggle" key={f}>
                <input type="checkbox" checked={k[f]} onChange={(e) => change(f, e.target.checked)} />
                {f === "open" ? t.openCentre : t.verifiedEntrance}
              </label>
            ))}
          </div>
        )}
        {error && <p role="alert">{error}</p>}
        <footer>
          {preview && (
            <button type="button" disabled={busy} onClick={() => setPreview(false)}>
              {t.back}
            </button>
          )}
          <button className="primary" disabled={busy}>
            {preview ? t.publishCentre : t.reviewCentre}
          </button>
        </footer>
      </form>
    </dialog>
  );
}
