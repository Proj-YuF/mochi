// Serve optimized media through Mochi's origin. The client supplies an
// object key. Only the configured media origin can serve that key.
const MEDIA_ORIGIN = "https://media.booruview.com";
const OBJECT_KEY = /^[a-f0-9]{2}\/[a-f0-9]{2}\/(?:sample_|samplevid_)?[a-f0-9]{32}\.(?:webp|gif|mp4|webm)$/i;

export async function onRequest({ request, params }) {
    if (request.method !== "GET" && request.method !== "HEAD") {
        return new Response(null, { status: 405, headers: { Allow: "GET, HEAD" } });
    }

    const key = Array.isArray(params.path) ? params.path.join("/") : "";
    if (!OBJECT_KEY.test(key)) {
        return new Response(null, { status: 404 });
    }

    const headers = new Headers();
    for (const name of ["range", "if-range", "if-none-match", "if-modified-since"]) {
        const value = request.headers.get(name);
        if (value) headers.set(name, value);
    }

    let upstream;
    try {
        upstream = await fetch(new URL(key, MEDIA_ORIGIN + "/"), {
            method: request.method,
            headers,
            redirect: "error",
        });
    } catch {
        return new Response(null, { status: 502 });
    }

    const responseHeaders = new Headers();
    for (const name of [
        "accept-ranges", "cache-control", "content-length", "content-range",
        "content-type", "etag", "last-modified",
    ]) {
        const value = upstream.headers.get(name);
        if (value) responseHeaders.set(name, value);
    }
    responseHeaders.set("X-Content-Type-Options", "nosniff");
    responseHeaders.set("Content-Security-Policy", "default-src 'none'; sandbox");

    if (upstream.ok && !/^(?:image|video)\//i.test(responseHeaders.get("content-type") ?? "")) {
        return new Response(null, { status: 502 });
    }
    return new Response(upstream.body, { status: upstream.status, headers: responseHeaders });
}
