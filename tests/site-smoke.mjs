// Headless smoke test of the published site: serve the built site (tools/build_pages.sh) under its GitHub Pages
// sub-path, then for EVERY cell open the OIP editor in Chrome and fail unless the cell loads from its scene file,
// the PLC runs and the robot picks at least one carton, with no uncaught page error and no failed request.
// The landing page must be served too and link to every cell.
//   tools/build_pages.sh _build/site && node tests/site-smoke.mjs _build/site
import { createServer } from "node:http";
import { readFile, readdir } from "node:fs/promises";
import { extname, join, normalize, resolve } from "node:path";
import { chromium } from "playwright-core";

const BASE = "/oip-cells/";
const root = resolve(process.argv[2] ?? "_build/site");
const cells = (await readdir(new URL("../cells", import.meta.url))).sort();
const types = { ".html": "text/html", ".js": "text/javascript", ".mjs": "text/javascript", ".css": "text/css", ".json": "application/json", ".png": "image/png", ".svg": "image/svg+xml", ".glb": "model/gltf-binary", ".wasm": "application/wasm", ".woff2": "font/woff2" };
const server = createServer(async (req, res) => {
  const p = decodeURIComponent(new URL(req.url, "http://x").pathname);
  if (!p.startsWith(BASE)) { res.writeHead(404); res.end(); return; }
  const rel = normalize(p.slice(BASE.length)).replace(/^(\.\.[/\\])+/, "");
  try {
    const file = join(root, rel === "." ? "index.html" : rel.endsWith("/") ? rel + "index.html" : rel);
    const body = await readFile(file);
    // OIP asks for cross-origin isolation (SharedArrayBuffer for the physics worker)
    res.writeHead(200, { "content-type": types[extname(file)] ?? "application/octet-stream", "cross-origin-opener-policy": "same-origin", "cross-origin-embedder-policy": "require-corp" });
    res.end(body);
  } catch { res.writeHead(404); res.end(); }
});
await new Promise((r) => server.listen(0, "127.0.0.1", r));
const origin = `http://127.0.0.1:${server.address().port}`;

const browser = await chromium.launch({ channel: process.env.PW_CHANNEL || "chrome", args: ["--use-angle=swiftshader", "--enable-unsafe-swiftshader"] });
const problems = [];
const results = [];
const landing = await fetch(`${origin}${BASE}`);
const landingHtml = await landing.text();
if (landing.status !== 200) problems.push(`landing page: http ${landing.status}`);
for (const cell of cells) if (!landingHtml.includes(`href="${cell}/"`)) problems.push(`landing page does not link to ${cell}/`);
for (const cell of cells) {
  const PROJECT = `${cell}-cell`;
  const url = `${origin}${BASE}${cell}/app/?hook`;
  const page = await browser.newPage({ viewport: { width: 1600, height: 1000 } });
  const bad = (m) => problems.push(`[${cell}] ${m}`);
  page.on("pageerror", (e) => bad(`pageerror: ${e.message}`));
  const ignored = (u) => new URL(u).pathname === "/favicon.ico";
  page.on("response", (r) => { if (r.status() >= 400 && !ignored(r.url())) bad(`http ${r.status()}: ${r.url()}`); });
  // ERR_ABORTED is the page cancelling its own in-flight fetches (a scene swap); any other failure is a fault
  page.on("requestfailed", (r) => { if (r.failure()?.errorText !== "net::ERR_ABORTED") bad(`requestfailed: ${r.url()} ${r.failure()?.errorText}`); });
  await page.goto(url, { waitUntil: "load" });
  try {
    await page.waitForFunction((name) => window.__oip?.store?.getState().projectName === name, PROJECT, { timeout: 120000 });
    await page.waitForFunction(() => (window.__oip?.controller?.plcWatch?.Picked ?? 0) >= 1, null, { timeout: 180000, polling: 1000 });
    const r = await page.evaluate(() => ({ picked: __oip.controller.plcWatch.Picked, parts: __oip.store.getState().scene.parts.length }));
    results.push(`ok: ${url} opened "${PROJECT}" (${r.parts} parts), PLC picked ${r.picked}`);
  } catch (e) { bad(`cell did not come up: ${e.message.split("\n")[0]}`); }
  await page.close();
}
await browser.close();
server.close();

if (problems.length) { console.error(problems.join("\n")); process.exit(1); }
console.log(results.join("\n") + "\nno errors");
