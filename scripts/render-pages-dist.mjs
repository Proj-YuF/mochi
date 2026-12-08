// Render dist/ into pages-dist/ for the Cloudflare Pages deploy.
//
// dist/index.html is a Go html/template: the self-hosted API executes
// it to inject account data (see the note at the top of that file).
// Served raw, the template comment before the doctype throws the
// browser into quirks mode and the app boots unstyled, so CI deploys
// a rendered copy instead. dist/ itself stays in template form.
//
// The rendering mirrors what the API's template execution produces
// for a logged-out visitor with S3_ORIGIN unset (and what the local
// screenshot harness in mochi-shots/server.mjs does): strip the
// leading template comment, {{.AccountData}} becomes null, and
// "{{.S3Origin}}" becomes "".

import { cpSync, readFileSync, rmSync, writeFileSync } from "node:fs";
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
html = html.replace(/"?\{\{\s*\.S3Origin\s*\}\}"?/g, '""');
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
writeFileSync(indexPath, html);
console.log("render-pages-dist: dist/ -> pages-dist/ (index.html rendered)");
