/* Материалы прямо в карточке пары: под парой появляются файлы её темы (pptx, pdf, docx, Google Презентации…).
   Нажал — файл открылся поверх дневника во встроенном просмотрщике (lib.js → pptx-view.js / pdf-view.js), без перехода.
   Как находит: папка Google Диска с названием предмета → файлы, в названии которых номер темы
   («Тема 3», «т.3», «3. Принципы», «Темы 3-4», «3.1»). Список папки кэшируется на 6 часов, офлайн работает по кэшу. */
(function () {
  "use strict";
  var TTL = 6 * 3600 * 1000, CK = "mat.idx.v1";
  var EXT = /\.(pptx|ppsx|pptm|ppsm|ppt|pps|odp|pdf|docx|doc|xlsx|xls|png|jpe?g|gif|webp|svg|mp4|webm|mp3|m4a|wav|txt|md|csv)$/i;
  var LEGACY = /\.(ppt|pps|odp|doc|xlsx|xls)$/i;
  var GOOD = { "application/vnd.google-apps.presentation": 1, "application/vnd.google-apps.document": 1, "application/vnd.google-apps.spreadsheet": 1, "application/vnd.google-apps.drawing": 1 };
  var FILES = {}, memo = {}, failUntil = {};

  /* ───────── чистая логика (проверяется тестами) ───────── */
  function norm(s) { return String(s || "").toLowerCase().replace(/ё/g, "е").replace(/[^a-zа-я0-9]+/g, " ").trim(); }
  function toks(s) { return norm(s).split(" ").filter(function (w) { return w.length >= 4; }); }
  function stem(w) { return w.slice(0, 6); }
  function subjScore(folder, subj) {
    var a = norm(folder), b = norm(subj);
    if (!a || !b) return 0;
    if (a === b) return 3;
    if (b.length >= 4 && (a.indexOf(b) === 0 || a.indexOf(b) > -1)) return 2;
    if (a.length >= 4 && b.indexOf(a) > -1) return 2;
    var tb = toks(b), ta = toks(a).map(stem);
    if (!tb.length) return 0;
    return tb.every(function (w) { return ta.indexOf(stem(w)) > -1; }) ? 1 : 0;
  }
  function pickFolder(folders, subj) {
    var best = null, bs = 0;
    folders.forEach(function (f) {
      var sc = subjScore(f.name, subj);
      if (sc > bs || (sc === bs && sc && best && f.name.length < best.name.length)) { best = f; bs = sc; }
    });
    return bs ? best : null;
  }
  // "3", "3-4", "3,4", "5/2", "3.1" → [{i:3,d:null}, …]
  function parseKeys(str) {
    var out = [];
    String(str || "").replace(/\/.*$/, "").split(/[,;]/).forEach(function (part) {
      part = part.trim(); if (!part) return;
      var r = /^(\d{1,3})\s*[-–—]\s*(\d{1,3})$/.exec(part);
      if (r) { var a = +r[1], b = +r[2]; if (b >= a && b - a <= 30) for (var i = a; i <= b; i++) out.push({ i: i, d: null }); return; }
      var m = /^(\d{1,3})(?:\.(\d{1,3}))?$/.exec(part);
      if (m) out.push({ i: +m[1], d: m[2] != null ? +m[2] : null });
    });
    return out;
  }
  function fileKeys(name) {
    var n = String(name || "").replace(/\.[a-z0-9]{2,5}$/i, "");
    var NUM = "(\\d{1,3}(?:\\.\\d{1,3})?(?:\\s*[-–—,]\\s*\\d{1,3}(?:\\.\\d{1,3})?)*)";
    var m = new RegExp("(?:^|[\\s._(\\-])(?:тем[аыуе]|т\\.)\\s*[№#]?\\s*" + NUM, "i").exec(n) ||
            new RegExp("^\\s*[№#]?\\s*" + NUM + "(?=\\s*[._)\\-–—\\s]|$)").exec(n);
    return m ? parseKeys(m[1].replace(/\s+/g, "")) : [];
  }
  function matches(cardKeys, fKeys) {
    return cardKeys.some(function (c) {
      return fKeys.some(function (f) { return c.i === f.i && (c.d == null || f.d == null || c.d === f.d); });
    });
  }
  window.matLink = { _norm: norm, _pick: pickFolder, _card: parseKeys, _file: fileKeys, _match: matches };

  /* ───────── Диск + кэш ───────── */
  function cget() { try { return JSON.parse(localStorage.getItem(CK) || "null") || { root: null, f: {} }; } catch (e) { return { root: null, f: {} }; } }
  function cset(c) { try { localStorage.setItem(CK, JSON.stringify(c)); } catch (e) {} }
  function fresh(x) { return x && Date.now() - x.t < TTL; }
  function listCached(id, kind) {            // kind: "root" | "f"
    var c = cget(), hit = kind === "root" ? c.root : c.f[id];
    if (fresh(hit) || (hit && !navigator.onLine)) return Promise.resolve(hit.items);
    return window.libApi.list(id).then(function (items) {
      c = cget();
      var slim = items.map(function (f) { return { id: f.id, name: f.name, mimeType: f.mimeType, size: f.size, webViewLink: f.webViewLink }; });
      if (kind === "root") c.root = { t: Date.now(), items: slim }; else c.f[id] = { t: Date.now(), items: slim };
      cset(c); return slim;
    }).catch(function (e) { if (hit) return hit.items; throw e; });
  }
  function walk(id, depth) {
    return listCached(id, "f").then(function (items) {
      var files = items.filter(function (f) { return f.mimeType !== window.libApi.folder && (GOOD[f.mimeType] || EXT.test(f.name)); });
      var dirs = items.filter(function (f) { return f.mimeType === window.libApi.folder; });
      if (depth >= 2 || !dirs.length) return files;
      return Promise.all(dirs.map(function (d) { return walk(d.id, depth + 1).catch(function () { return []; }); }))
        .then(function (r) { return r.reduce(function (a, x) { return a.concat(x); }, files); });
    });
  }
  function filesOf(subj) {
    var k = norm(subj);
    if (memo[k]) return memo[k];
    return (memo[k] = listCached(window.libApi.root, "root").then(function (items) {
      var dirs = items.filter(function (f) { return f.mimeType === window.libApi.folder; });
      var d = pickFolder(dirs, subj);
      return d ? walk(d.id, 0) : [];
    }).catch(function (e) { delete memo[k]; throw e; }));
  }

  /* ───────── карточки дневника ───────── */
  function ext(f) { var m = /\.([a-z0-9]+)$/i.exec(f.name); return m ? m[1].toLowerCase() : (f.mimeType === "application/vnd.google-apps.presentation" ? "slides" : "doc"); }
  function icon(f) { var e = ext(f); return /^(pptx|ppsx|pptm|ppsm|ppt|pps|odp|slides)$/.test(e) ? "📊" : e === "pdf" ? "📕" : /^(png|jpe?g|gif|webp|svg)$/.test(e) ? "🖼" : /^(mp4|webm)$/.test(e) ? "🎬" : /^(mp3|m4a|wav)$/.test(e) ? "🎧" : /^(xlsx|xls|csv)$/.test(e) ? "📈" : "📄"; }
  function esc(s) { return String(s).replace(/[&<>"']/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]; }); }
  function chip(f) {
    FILES[f.id] = f;
    var e = ext(f), nm = f.name.replace(/\.[a-z0-9]{2,5}$/i, "");
    return '<button type="button" class="mat-chip' + (window.libApi.have(f.id) ? " off" : "") + '" data-mid="' + esc(f.id) + '"><i>' + icon(f) + "</i><span>" + esc(nm) + "</span><em>" + (LEGACY.test(f.name) ? e + " ↗" : e) + "</em></button>";
  }
  function paintCard(card) {
    var name = card.dataset.mname, keys = parseKeys(card.dataset.mtopic);
    if (!name || !keys.length) return;
    card.dataset.mat = "1";
    if ((failUntil[norm(name)] || 0) > Date.now()) { delete card.dataset.mat; return; }
    filesOf(name).then(function (files) {
      var hit = files.filter(function (f) { var fk = fileKeys(f.name); return fk.length && matches(keys, fk); })
        .sort(function (a, b) { return String(a.name).localeCompare(String(b.name), "ru", { numeric: true }); });
      if (!hit.length || !card.isConnected) return;
      var body = card.querySelector(".lesson-body") || card;
      var old = card.querySelector(".mat-row"); if (old) old.remove();
      var row = document.createElement("div"); row.className = "mat-row";
      row.innerHTML = hit.map(chip).join("");
      row.addEventListener("click", function (ev) {
        var b = ev.target.closest && ev.target.closest(".mat-chip"); if (!b) return;
        ev.stopPropagation(); ev.preventDefault();
        var f = FILES[b.dataset.mid]; if (f) window.libApi.open(f);
      });
      body.appendChild(row);
    }).catch(function () { failUntil[norm(name)] = Date.now() + 30000; delete card.dataset.mat; });
  }
  var raf = 0;
  function scan() {
    raf = 0;
    if (!window.libApi || !window.libApi.key) return;
    var cs = document.querySelectorAll(".lesson-card[data-mname]:not([data-mat])");
    for (var i = 0; i < cs.length; i++) paintCard(cs[i]);
  }
  function kick() { if (!raf) raf = requestAnimationFrame(scan); }
  function start() {
    new MutationObserver(kick).observe(document.body, { childList: true, subtree: true });
    window.addEventListener("online", function () { memo = {}; document.querySelectorAll(".lesson-card[data-mat]").forEach(function (c) { if (!c.querySelector(".mat-row")) delete c.dataset.mat; }); kick(); });
    kick();
  }
  if (document.body) start(); else document.addEventListener("DOMContentLoaded", start);
})();
