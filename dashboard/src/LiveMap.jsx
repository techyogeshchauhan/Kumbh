import React, { useEffect, useRef } from "react";
import L from "leaflet";
import "leaflet/dist/leaflet.css";

function createMarker(layer, p, css, content, label, action) {
  const badge = document.createElement("span");
  badge.className = "map-pin " + css;
  badge.textContent = content;
  const tooltip = document.createElement("span");
  tooltip.textContent = label;
  const mark = L.marker([p.lat, p.lng], {
    title: label,
    alt: label,
    icon: L.divIcon({
      className: "pin-box",
      html: badge,
      iconSize: [30, 30],
      iconAnchor: [15, 15],
    }),
  })
    .bindTooltip(tooltip)
    .addTo(layer);
  if (action) mark.on("click", action);
}

export default function LiveMap({
  centres,
  feed,
  follow,
  focus,
  select,
  edit,
  onView,
  lang,
  t,
  trail = [],
}) {
  const el = useRef(),
    map = useRef(),
    centreLayer = useRef(),
    liveLayer = useRef(),
    lastFollow = useRef(""),
    callbacks = useRef({});
  callbacks.current = { onView, select, edit };

  useEffect(() => {
    const m = L.map(el.current, { zoomControl: false }).setView(
      [29.955, 78.165],
      12,
    );
    map.current = m;
    L.control.zoom({ position: "topright" }).addTo(m);
    L.tileLayer(
      import.meta.env.VITE_TILE_URL ||
        "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
      {
        maxZoom: 19,
        // OpenStreetMap requires the requesting site's origin for browser tiles.
        referrerPolicy: "strict-origin",
        attribution:
          '© <a href="https://www.openstreetmap.org/copyright">OpenStreetMap contributors</a>',
      },
    ).addTo(m);
    centreLayer.current = L.layerGroup().addTo(m);
    liveLayer.current = L.layerGroup().addTo(m);
    function view() {
      const b = m.getBounds();
      callbacks.current.onView?.({
        zoom: m.getZoom(),
        west: b.getWest(),
        east: b.getEast(),
        north: b.getNorth(),
        south: b.getSouth(),
      });
    }
    m.on("moveend", view);
    view();
    const resize = new ResizeObserver(() => m.invalidateSize());
    resize.observe(el.current);
    return () => {
      resize.disconnect();
      m.remove();
      map.current = null;
      centreLayer.current = null;
      liveLayer.current = null;
    };
  }, []);

  useEffect(() => {
    if (focus)
      map.current?.setView([focus.lat, focus.lng], focus.zoom ?? 16, {
        animate: false,
      });
  }, [focus]);

  const selected = feed?.sessions.find((s) => s.code === follow);
  useEffect(() => {
    const m = map.current;
    if (!m) return;
    if (!follow) {
      lastFollow.current = "";
      return;
    }
    if (!selected) return;
    if (lastFollow.current !== follow) {
      lastFollow.current = follow;
      m.setView([selected.lat, selected.lng], Math.max(m.getZoom(), 16), {
        animate: false,
      });
    } else {
      m.panTo([selected.lat, selected.lng], { animate: false });
    }
  }, [follow, selected?.lat, selected?.lng]);

  useEffect(() => {
    const layer = centreLayer.current;
    if (!layer) return;
    layer.clearLayers();
    for (const k of centres) {
      createMarker(
        layer,
        k,
        k.verified ? (k.open ? "open" : "closed") : "sample",
        "⌂",
        k[lang === "hi" ? "name" : "nameEn"],
        () => callbacks.current.edit?.(k),
      );
    }
  }, [centres, lang]);

  useEffect(() => {
    const layer = liveLayer.current;
    if (!layer) return;
    layer.clearLayers();
    for (const c of feed?.clusters ?? []) {
      createMarker(layer, c, "cluster", String(c.count), t.liveSessions, () =>
        map.current?.setView([c.lat, c.lng], 15),
      );
    }
    for (const s of feed?.sessions ?? []) {
      createMarker(
        layer,
        s,
        (s.role === "central_staff" ? "staff-location" : "yatri") +
          (s.stale ? " stale-location" : ""),
        s.role === "central_staff" ? "◆" : "●",
        s.displayName || s.code,
        () => callbacks.current.select?.(s.code),
      );
    }
    if (selected) {
      L.circle([selected.lat, selected.lng], {
        radius: selected.accuracy,
        color: "#147b98",
        weight: 1,
        fillOpacity: 0.12,
      }).addTo(layer);
    }
    if (trail.length > 1)
      L.polyline(trail, { color: "#166e86", weight: 3 }).addTo(layer);
  }, [feed, selected, t, trail]);

  return <div className="map" ref={el} aria-label={t.liveMap} />;
}
