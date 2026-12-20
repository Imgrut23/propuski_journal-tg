// Собирает папку www/ для APK: только файлы приложения (без лекций, функций, воркеров и т.п.).
// Адрес опубликованного сайта (откуда приложение берёт лекции): переменная SITE_URL, например https://user.github.io/repo/
import fs from "node:fs";
import path from "node:path";

const SRC = "web";
const OUT = "www";
const SITE = process.env.SITE_URL || "";
const COPY = ["index.html", "widget.html", "manifest.webmanifest", "sw.js", "css", "js", "themes", "data", "icons", "vendor"];

fs.rmSync(OUT, { recursive: true, force: true });
fs.mkdirSync(OUT, { recursive: true });
for (const n of COPY) if (fs.existsSync(path.join(SRC, n))) fs.cpSync(path.join(SRC, n), path.join(OUT, n), { recursive: true });

if (!SITE) console.warn("ВНИМАНИЕ: SITE_URL не задан — лекции в приложении не откроются.");
const cfg = `window.SITE_URL=${JSON.stringify(SITE)};`;
fs.writeFileSync(path.join(OUT, "js", "site-url.js"), cfg);
let html = fs.readFileSync(path.join(OUT, "index.html"), "utf8");
html = html.replace(/<script src="js\/core\/lib\.js/, '<script src="js/site-url.js"></script><script src="js/core/lib.js');
fs.writeFileSync(path.join(OUT, "index.html"), html);
console.log("www готов:", OUT);
