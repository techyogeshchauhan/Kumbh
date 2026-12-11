import { useEffect, useRef, useState } from "react";
export async function api(path, { method = "GET", token, body } = {}) {
  const headers = { "X-Kumbh-Request": "1" };
  if (token) headers.Authorization = "Bearer " + token;
  if (body) headers["Content-Type"] = "application/json";
  const response = await fetch("/api/" + path, {
    method,
    headers,
    body: body ? JSON.stringify(body) : undefined,
    signal: AbortSignal.timeout(10000),
  });
  if (!response.ok) {
    const payload = await response.json().catch(() => ({}));
    throw Object.assign(Error(payload.detail || "Request failed"), {
      status: response.status,
    });
  }
  return response.json();
}
export function useFeed(token, view, onExpired) {
  const [feed, setFeed] = useState(null),
    [online, setOnline] = useState(false);
  const socket = useRef(null),
    latest = useRef(view);
  latest.current = view;
  useEffect(() => {
    let alive = true,
      timer;
    function connect() {
      if (!alive) return;
      const ws = new WebSocket(
        (location.protocol === "https:" ? "wss://" : "ws://") +
          location.host +
          "/api/feed",
      );
      socket.current = ws;
      ws.onopen = () =>
        ws.send(
          JSON.stringify({ ...(token ? { token } : {}), view: latest.current }),
        );
      ws.onmessage = (event) => {
        if (!alive) return;
        setFeed(JSON.parse(event.data));
        setOnline(true);
      };
      ws.onclose = (event) => {
        if (!alive) return;
        setOnline(false);
        setFeed(null);
        if (event.code === 1008) {
          onExpired();
          return;
        }
        timer = setTimeout(connect, 1500);
      };
      ws.onerror = () => ws.close();
    }
    connect();
    return () => {
      alive = false;
      clearTimeout(timer);
      socket.current?.close();
    };
  }, [token, onExpired]);
  useEffect(() => {
    const id = setTimeout(() => {
      if (online && socket.current?.readyState === WebSocket.OPEN)
        socket.current.send(JSON.stringify(view));
    }, 120);
    return () => clearTimeout(id);
  }, [view, online]);
  return { feed, online };
}
export const time = (s, lang) =>
  new Date(s * 1000).toLocaleTimeString(lang === "hi" ? "hi-IN" : "en-IN", {
    hour: "2-digit",
    minute: "2-digit",
    second: "2-digit",
  });
