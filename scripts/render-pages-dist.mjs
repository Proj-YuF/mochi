// Render dist/ into pages-dist/ for the Cloudflare Pages deploy.
//
// dist/index.html is a Go html/template: the self-hosted API executes
// it to inject account data (see the note at the top of that file).
// Served raw, the template comment before the doctype throws the
// browser into quirks mode and the app boots unstyled, so CI deploys
// a rendered copy instead. dist/ itself stays in template form.
//
// The rendering mirrors what the API's template execution produces
// for a logged-out visitor: strip the leading template comment, set
// account data to null, and use the Booruview media CDN.

import { createHash } from "node:crypto";
import { cpSync, readFileSync, readdirSync, rmSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const src = join(root, "dist");
const out = join(root, "pages-dist");

rmSync(out, { recursive: true, force: true });
cpSync(src, out, { recursive: true });

const indexPath = join(out, "index.html");
let html = readFileSync(indexPath, "utf-8");
html = html.replace(/\{\{\/\*[\s\S]*?\*\/\}\}/, "");
html = html.replace(/\{\{\s*\.AccountData\s*\}\}/g, "null");
html = html.replace(/"?\{\{\s*\.S3Origin\s*\}\}"?/g, '"https://media.booruview.com"');
// The comment strip leaves blank lines before the doctype; drop them
// so the file starts with the doctype itself.
html = html.replace(/^\s+(?=<!doctype)/i, "");

if (html.includes("{{")) {
    console.error(
        "render-pages-dist: index.html still contains template " +
            "markers after rendering; refusing to ship it",
    );
    process.exit(1);
}
// Pages sends the production policy as a response header. Compute the
// hashes from the emitted scripts, including the Vite entry module.
html = html.replace(/<meta\b[^>]*http-equiv="Content-Security-Policy"[^>]*>/i, "");
const scriptHashes = new Set();
const hash = (contents) => "sha256-" + createHash("sha256").update(contents).digest("base64");
const styleHashes = new Set(
    [...html.matchAll(/<style\b[^>]*>([\s\S]*?)<\/style>/gi)].map((match) => hash(match[1])),
);
html = html.replace(/<script\b([^>]*)>([\s\S]*?)<\/script>/gi, (tag, attributes, body) => {
    if (/\btype="application\/json"/i.test(attributes)) return tag;
    const source = attributes.match(/\bsrc="(\/assets\/[\w.-]+)"/i);
    if (source) {
        const integrity = hash(readFileSync(join(out, source[1])));
        scriptHashes.add(integrity);
        return `<script${attributes} integrity="${integrity}">${body}</script>`;
    }
    if (/\bsrc=/i.test(attributes)) {
        throw new Error("Unexpected script source in Pages HTML");
    }
    scriptHashes.add(hash(body));
    return tag;
});
// Lazy chunks load by dynamic import and modulepreload, hash every
// emitted script so script-src covers them without 'self'
for (const name of readdirSync(join(out, "assets"))) {
    if (name.endsWith(".js")) {
        scriptHashes.add(hash(readFileSync(join(out, "assets", name))));
    }
}
const policy = [
    "default-src 'none'",
    // 'self' covers lazy chunk dynamic imports, hashes cover inline
    "script-src 'self' " + [...scriptHashes].map((value) => `'${value}'`).join(" "),
    "style-src 'self' " + [...styleHashes].map((value) => `'${value}'`).join(" "),
    "style-src-attr 'none'",
    "font-src 'self'",
    "img-src 'self' data: blob: https://img4.gelbooru.com https://media.booruview.com",
    "media-src 'self' blob: https://img4.gelbooru.com https://media.booruview.com",
    "connect-src 'self'",
    "manifest-src 'self'",
    "object-src 'none'",
    "base-uri 'none'",
    "frame-ancestors 'none'",
    "form-action 'self'",
].join("; ");

writeFileSync(indexPath, html);
writeFileSync(join(out, "_headers"), `/*
  Content-Security-Policy: ${policy}
  X-Content-Type-Options: nosniff

/mochi-version.json
  Cache-Control: no-store

/assets/*
  Cache-Control: public, max-age=31536000, immutable

/theme/*
  Cache-Control: public, max-age=86400, stale-while-revalidate=604800
`);
console.log("render-pages-dist: dist/ -> pages-dist/ (index.html rendered)");
