// Proxy /api/* to the self-hosted API.
//
// The API is served at the root of its own hostname, so the /api
// prefix is stripped here. Request headers are forwarded as-is,
// which carries the session Cookie; the visitor IP is restated in
// Cf-Connecting-Ip because the API rate-limits on that header and
// the fetch below would otherwise present this Worker's egress IP.
// The upstream response (including any Set-Cookie) is returned
// untouched.

const API_ORIGIN = "https://mochi-api.yuri.foundation";

export async function onRequest(context) {
  const { request } = context;
  const incoming = new URL(request.url);

  const target = new URL(
    incoming.pathname.slice("/api".length) || "/",
    API_ORIGIN,
  );
  target.search = incoming.search;

  const headers = new Headers(request.headers);
  headers.delete("host");
  const visitorIp = request.headers.get("CF-Connecting-IP");
  if (visitorIp) {
    headers.set("Cf-Connecting-Ip", visitorIp);
  }

  const init = { method: request.method, headers, redirect: "manual" };
  if (request.method !== "GET" && request.method !== "HEAD") {
    init.body = request.body;
    init.duplex = "half";
  }

  return fetch(target, init);
}
