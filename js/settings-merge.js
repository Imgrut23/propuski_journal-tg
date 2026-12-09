/* Настройки в стиле iOS: главный список -> отдельные экраны, переключатели, варианты с галочкой.
   Старая логика (settingsJs) остаётся источником правды: наши строки только нажимают её кнопки.
   Блоки группы/админа временно переезжают в экраны настроек и возвращаются при закрытии. */
(function () {
  "use strict";
  var moved = [], sh = null, box = null, ios = null, obs = null, msgObs = null, watching = false;

  var flipped = false, prevTab = null;
  function realAdmin() {
    try { return !isGuest && !!me && norm(me) === norm(SUPER_ADMIN); } catch (e) { return false; }
  }
  function role() {
    try {
      if (realAdmin()) return "admin"; /* привилегии админа не пропадают в режиме «Учащийся» */
      if (isGuest || !isHead) return "user";
      if (typeof isJourn === "function" && isJourn()) return "user"; /* журналист: только заполнение журнала */
      return norm(me) === norm(SUPER_ADMIN) ? "admin" : "head";
    } catch (e) { return "user"; }
  }
  function $(id) { return document.getElementById(id); }
  function div(cls, html) { var d = document.createElement("div"); if (cls) d.className = cls; if (html != null) d.innerHTML = html; return d; }

  function take(el, into) {
    if (!el || !el.parentNode) return;
    var ph = document.createComment("sm");
    el.parentNode.insertBefore(ph, el);
    var t = el.getAttribute("data-t");
    if (t !== null) { el.removeAttribute("data-t"); el.classList.remove("tabhide"); }
    if (el.tagName === "DETAILS") el.open = true;
    el.querySelectorAll("details").forEach(function (d) { d.open = true; });
    into.appendChild(el);
    moved.push({ el: el, ph: ph, t: t });
  }
  function restore() {
    if (flipped) {
      flipped = false;
      try { isHead = false; tab = prevTab; } catch (e) {}
    }
    moved.forEach(function (m) {
      if (m.t !== null) m.el.setAttribute("data-t", m.t);
      if (m.ph.parentNode) { m.ph.parentNode.insertBefore(m.el, m.ph); m.ph.parentNode.removeChild(m.ph); }
    });
    moved = [];
    try { applyTab(); } catch (e) {}
  }


  /* ---------- пункты, переехавшие из меню ---------- */
  function tileOk(id) { var t = $(id); return t && !t.classList.contains("hidden") ? t : null; }
  function closeThen(fn) { var ok = $("stOk"); ok && ok.click(); setTimeout(fn, 140); }
  function installed() { try { return matchMedia("(display-mode: standalone)").matches || navigator.standalone === true; } catch (e) { return false; } }
  function inTg() { return !!(window.Telegram && Telegram.WebApp && Telegram.WebApp.initData); }
  /* из нижнего меню эти плитки убираем: теперь они в настройках (inline !important сильнее любых слоёв) */
  function hideMenuTiles() {
    ["infoBtn", "libTile"].forEach(function (id) {
      var t = $(id); if (t) t.style.setProperty("display", "none", "important");
    });
    document.querySelectorAll("#sheet .inst").forEach(function (t) { t.style.setProperty("display", "none", "important"); });
    var sv = $("svcBtn"); if (sv) sv.style.setProperty("display", "none", "important");
  }
  /* компактная шапка дневника — всегда включена (класс на <html>), отдельного переключателя в настройках нет */
  function dvcOn() { return true; }
  function headViewOn() { try { return localStorage.getItem("set:headview") === "1"; } catch (e) { return false; } }
  /* «Только дневник» — личный переключатель на этом устройстве (set:diaryonly = "1"): прячет журнал только у меня, у остальных ничего не меняется */
  function diaryOnlyOn() { try { return localStorage.getItem("set:diaryonly") === "1"; } catch (e) { return false; } }
  function dvcApply() { document.documentElement.classList.toggle("dv-compact", dvcOn()); }
  dvcApply();
  hideMenuTiles();
  (function () { var m = $("modeSwitch"); if (m) m.style.setProperty("display", "none", "important"); })();

  /* одна кнопка «Материалы» в меню: нажал — открывается окно выбора Кодексы / Практикумы / Презентации */
  function closeMenu() { var sc = $("sheetScrim"); sc && sc.click(); }
  function matItems() {
    var all = [
      { k: "codes", ico: "⚖️", t: "Кодексы", d: "Статьи и поиск по номеру", f: function () { window.openCodes && window.openCodes(); } },
      { k: "prac", ico: "📝", t: "Практикумы", d: "Задачи и разборы", f: function () { window.openPrac && window.openPrac(); } },
      { k: "lib", ico: "📊", t: "Презентации", d: "Лекции и презентации с Google Диска", f: function () { window.openLib && window.openLib(); } }
    ];
    return all.filter(function (x) { return !window.MODE || x.k === "lib" || MODE.allows(x.k); });
  }
  /* окно выбора «Материалы»: создаётся заранее и открывается сразу (раньше панель строилась при первом нажатии и раздвигала меню — оно «проползало») */
  var matEl = null;
  function matClose() {
    if (!matEl) return;
    matEl.classList.remove("show"); matEl.setAttribute("aria-hidden", "true");
    var t = $("codesTile"); t && (t.setAttribute("aria-expanded", "false"), t.classList.remove("on"));
  }
  function matFill() {
    var list = matEl.querySelector(".mp-list"); list.innerHTML = "";
    matItems().forEach(function (it) {
      var b = document.createElement("button"); b.type = "button"; b.dataset.k = it.k;
      b.innerHTML = "<span class=\"mp-ic\">" + it.ico + "</span><span class=\"mp-tx\"><b>" + it.t + "</b><small>" + it.d + "</small></span><i>›</i>";
      b.addEventListener("click", function (e) { e.stopPropagation(); matClose(); setTimeout(it.f, 140); });
      list.appendChild(b);
    });
  }
  function matBuild() {
    if (matEl || !document.body) return matEl;
    matEl = document.createElement("div"); matEl.id = "matPick"; matEl.setAttribute("role", "dialog"); matEl.setAttribute("aria-modal", "true"); matEl.setAttribute("aria-label", "Материалы"); matEl.setAttribute("aria-hidden", "true");
    matEl.innerHTML = "<div class=\"mp-box\"><div class=\"mp-h\">Материалы</div><div class=\"mp-list\"></div></div>";
    matEl.addEventListener("click", function (e) { if (e.target === matEl) matClose(); });
    document.addEventListener("keydown", function (e) { e.key === "Escape" && matClose(); });
    document.body.appendChild(matEl); matFill();
    return matEl;
  }
  function materials() {
    /* доступна только одна вкладка — выбор не нужен */
    if (matItems().length < 2) { closeMenu(); window.openLib && window.openLib(); return; }
    var p = matBuild(); if (!p) return;
    matFill();
    closeMenu();
    p.setAttribute("aria-hidden", "false"); p.classList.add("show");
    var t = $("codesTile"); t && (t.setAttribute("aria-expanded", "true"), t.classList.add("on"));
  }
  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", matBuild); else matBuild();
  function setupMaterials() {
    var t = $("codesTile");
    if (!t) return;
    t.style.removeProperty("display");
    t.title = "Материалы"; t.setAttribute("aria-label", "Материалы");
    t.innerHTML = "<span>📚</span>Материалы";
    t.onclick = materials;
  }
  setupMaterials();

  /* ---------- строительные блоки ---------- */
  var COLORS = { blue: "#0a84ff", green: "#30b350", orange: "#ff9500", red: "#ff3b30", purple: "#af52de", gray: "#8e8e93", teal: "#30b0c7", pink: "#ff2d55" };
  function icon(emoji, color) {
    var s = div("ios-ic", emoji);
    s.style.setProperty("--ic", COLORS[color] || COLORS.gray);
    return s;
  }
  function row(o) {
    var r = div("ios-row" + (o.cls ? " " + o.cls : ""));
    r.setAttribute("role", "button");
    if (o.icon) r.appendChild(icon(o.icon, o.color));
    var t = div("ios-t", ""); t.textContent = o.title; r.appendChild(t);
    if (o.value !== undefined) { var v = div("ios-v"); v.textContent = o.value; r.appendChild(v); r._v = v; }
    if (o.sw) { var sw = div("ios-sw", "<i></i>"); r.appendChild(sw); r._sw = sw; }
    else if (o.chev) r.appendChild(div("ios-chev", "›"));
    if (o.check) { var c = div("ios-ck", "✓"); r.appendChild(c); r._ck = c; }
    r.onclick = o.onclick || null;
    return r;
  }
  function group(caption, rows, foot) {
    var g = div("ios-grp");
    if (caption) { var c = div("ios-cap"); c.textContent = caption; g.appendChild(c); }
    var l = div("ios-list"); rows.forEach(function (r) { l.appendChild(r); }); g.appendChild(l);
    var f = null;
    if (foot !== undefined) { f = div("ios-foot"); f.textContent = foot || ""; g.appendChild(f); }
    g._foot = f;
    return g;
  }

  var pages = {}, cur = "root", titles = {}, ui = {};
  function addPage(id, title) {
    var p = div("ios-page"); p.dataset.id = id; titles[id] = title;
    ios.querySelector(".ios-body").appendChild(p);
    pages[id] = p;
    return p;
  }
  /* «назад»: системная кнопка/жест Android через history, свайп в сторону на iPhone */
  var navPushed = false, fromPop = false;
  var isIOS = /iPhone|iPad|iPod/.test(navigator.userAgent) || (navigator.platform === "MacIntel" && navigator.maxTouchPoints > 1);
  function go(id) {
    try {
      if (id !== "root" && !navPushed) { history.pushState({ stPage: 1 }, ""); navPushed = true; }
      else if (id === "root" && navPushed) {
        navPushed = false;
        if (!fromPop && history.state && history.state.stPage) history.back();
      }
    } catch (e) {}
    if (id === "theme" && ui.buildTheme) ui.buildTheme();
    cur = id;
    Object.keys(pages).forEach(function (k) { pages[k].classList.toggle("on", k === id); });
    ios.querySelector(".ios-title").textContent = titles[id];
    ios.querySelector(".ios-back").style.visibility = id === "root" ? "hidden" : "visible";
    box.scrollTop = 0;
  }
  window.addEventListener("popstate", function () {
    if (cur === "root" || !navPushed) return;
    var sh = document.getElementById("stSheet");
    if (!sh || !sh.classList.contains("show")) return;
    fromPop = true; try { go("root"); } finally { fromPop = false; }
  });
  (function () {
    var sh = document.getElementById("stSheet");
    if (sh && window.MutationObserver) new MutationObserver(function () {
      if (!sh.classList.contains("show") && cur !== "root") go("root");
    }).observe(sh, { attributes: true, attributeFilter: ["class"] });
    if (!isIOS || !sh) return;
    var x0 = 0, y0 = 0, t0 = 0, ok = false;
    sh.addEventListener("touchstart", function (e) {
      ok = false;
      if (cur === "root" || e.touches.length !== 1) return;
      if (e.target.closest && e.target.closest("input,textarea,select,.tp-chips")) return;
      x0 = e.touches[0].clientX; y0 = e.touches[0].clientY; t0 = Date.now(); ok = true;
    }, { passive: true });
    sh.addEventListener("touchend", function (e) {
      if (!ok) return; ok = false;
      var t = e.changedTouches[0], dx = t.clientX - x0, dy = t.clientY - y0;
      if (Math.abs(dx) > 70 && Math.abs(dy) < Math.abs(dx) * 0.5 && Date.now() - t0 < 700) go("root");
    }, { passive: true });
  })();

  /* список вариантов с галочкой поверх старого переключателя-сегмента */
  function radios(segId) {
    var seg = $(segId), rows = [];
    if (!seg) return rows;
    seg.querySelectorAll("button").forEach(function (b) {
      var rw = row({ title: b.textContent, check: true, onclick: function () {
        /* тема меняется одним кадром: без этого кнопки и поля докрашиваются с опозданием */
        var de = document.documentElement;
        if (segId === "sgTheme") { de.classList.add("th-now"); setTimeout(function () { de.classList.remove("th-now"); }, 400); }
        b.click(); refresh();
      } });
      rw._b = b; rw.classList.add("ios-radio");
      rows.push(rw);
    });
    return rows;
  }
  function pressed(segId) {
    var seg = $(segId), res = null;
    if (seg) seg.querySelectorAll("button").forEach(function (b) { if (b.getAttribute("aria-pressed") === "true") res = b; });
    return res;
  }

  function refresh() {
    if (!ios) return;
    ios.querySelectorAll(".ios-radio").forEach(function (r) {
      r.classList.toggle("sel", r._b.getAttribute("aria-pressed") === "true");
    });
    var th = pressed("sgTheme");
    if (ui.theme) {
      var md = th ? th.textContent : "Авто", pk = window.TP && window.TP.get() ? window.TP.name() : "";
      ui.theme._v.textContent = pk ? pk + " · " + md : md;
    }
    refreshPacks();
    var vb = $("sgVib"), vOn = true;
    if (vb) { var off = vb.querySelector('button[data-v="0"]'); vOn = !(off && off.getAttribute("aria-pressed") === "true"); }
    if (ui.vib) ui.vib._sw.classList.toggle("on", vOn);
    if (ui.hv) ui.hv._sw.classList.toggle("on", headViewOn());
    if (window.STYLEPACK && ui.styleRoot) ui.styleRoot._v.textContent = STYLEPACK.label();
    if (window.ANIM) {
      if (ui.ripple) ui.ripple._sw.classList.toggle("on", ANIM.get("ripple") === "1");
      if (ui.animRoot) ui.animRoot._v.textContent = ANIM.label("day");
    }
    if (ui.dio) ui.dio._sw.classList.toggle("on", diaryOnlyOn());
    var bio = $("stBio"), bOn = !!bio && bio.getAttribute("aria-pressed") === "true";
    if (ui.bioRow) ui.bioRow._v.textContent = bOn ? "Вкл" : "Выкл";
    if (ui.bioSw) { ui.bioSw._sw.classList.toggle("on", bOn); ui.bioSw.classList.toggle("dis", !!(bio && bio.disabled)); }
    if (ui.delayList) ui.delayList.classList.toggle("dim", !bOn);
    var m = $("stMsg"), txt = m ? m.textContent : "";
    ["bioFoot", "rootFoot"].forEach(function (k) { if (ui[k]) ui[k].textContent = txt; });
  }

  /* ---------- сборка ---------- */
  function titleOf(n) {
    var h = n.querySelector("h2"); if (h && h.textContent.trim()) return h.textContent.trim();
    var z = n.querySelector(".saZTx b"); if (z) return z.textContent.trim();
    var s = n.querySelector(":scope > summary"); if (s) return s.textContent.trim();
    return "Настройка";
  }
  var ICONS = [
    [/временный/i, "👑", "orange"], [/цквр/i, "🎖", "purple"], [/паролю/i, "🔑", "gray"],
    [/выход всех/i, "🚪", "red"], [/qr/i, "📲", "blue"], [/telegram/i, "✈️", "teal"],
    [/лимит/i, "🔢", "orange"], [/список/i, "👥", "green"], [/сброс данных/i, "♻️", "red"],
    [/обнулить пропуски у всех/i, "🗑", "red"], [/пропуски одного/i, "🧾", "blue"], [/функции/i, "🧩", "purple"]
  ];
  function iconFor(t) {
    for (var i = 0; i < ICONS.length; i++) if (ICONS[i][0].test(t)) return ICONS[i];
    return [null, "⚙️", "gray"];
  }
  function itemsOf(id) {
    var d = $(id), out = [];
    if (!d || d.classList.contains("hidden")) return out;
    var c = d.querySelector(":scope > .set-content");
    if (!c) return out;
    Array.prototype.forEach.call(c.children, function (n) {
      if (n.classList.contains("set-divider") || n.classList.contains("hidden") || n.tagName === "P") return;
      out.push(n);
    });
    return out;
  }
  function itemRows(ids, extraFirst) {
    var rows = [], first = true;
    ids.forEach(function (id) {
      itemsOf(id).forEach(function (n) {
        var t = titleOf(n), ic = iconFor(t), pid = "p_" + rows.length + "_" + id;
        var pg = addPage(pid, t);
        if (first && extraFirst) take(extraFirst, pg);
        first = false;
        take(n, pg);
        rows.push(row({ icon: ic[1], color: ic[2], title: t, chev: true, onclick: (function (p) { return function () { go(p); }; })(pid) }));
      });
    });
    return rows;
  }

  /* ---------- оформления (themes/engine.js): поиск, разделы, сетка тем и фазы «Неба» ---------- */
  var TP_CAT_KEY = "set:tpcat";
  /* мини-экран: слева день, справа ночь (страница, карточка, акцентная кнопка, строка текста) */
  function pvHTML(p) {
    var v = p.pv || [[p.sw[0], "#fff", p.sw[1], "#000"], [p.sw[2], "#222", p.sw[3], "#fff"]];
    return v.map(function (h, k) {
      return '<div class="tp-h ' + (k ? "d" : "l") + '" style="--pg:' + h[0] + ';--cd:' + h[1] + ';--ac:' + h[2] + ';--ik:' + h[3] + '"><s><u></u><u></u></s><b></b></div>';
    }).join("");
  }
  var TP_REC_KEY = "set:tprecent";
  function getRecent() { try { var a = JSON.parse(localStorage.getItem(TP_REC_KEY) || "[]"); return Array.isArray(a) ? a : []; } catch (e) { return []; } }
  function pushRecent(id) {
    try { var a = getRecent().filter(function (x) { return x !== id; }); a.unshift(id); localStorage.setItem(TP_REC_KEY, JSON.stringify(a.slice(0, 8))); } catch (e) {}
  }
  var TP_FAV_KEY = "set:tpfav";
  function getFav() { try { var a = JSON.parse(localStorage.getItem(TP_FAV_KEY) || "[]"); return Array.isArray(a) ? a : []; } catch (e) { return []; } }
  function toggleFav(id) {
    var a = getFav(), k = a.indexOf(id);
    if (k > -1) a.splice(k, 1); else a.unshift(id);
    try { localStorage.setItem(TP_FAV_KEY, JSON.stringify(a.slice(0, 40))); } catch (e) {}
    return k < 0;
  }
  function packCard(p, i) {
    var TP = window.TP, M = window.MODE, c = div("tp-card");
    c.setAttribute("role", "radio"); c.tabIndex = 0; c.dataset.id = p.id; c.style.setProperty("--i", i || 0);
    var live = p.live && M && M.fps && M.fps() > 0 ? '<em class="tp-live">LIVE</em>' : "";
    c.innerHTML = '<div class="tp-pv">' + pvHTML(p) + live + '</div>' +
      '<div class="tp-nm"><span>' + p.ico + '</span><b></b><small></small></div>';
    var fv = document.createElement("button"); fv.type = "button"; fv.className = "tp-fav"; fv.setAttribute("aria-label", "В избранное");
    var isF = getFav().indexOf(p.id) > -1; fv.textContent = isF ? "★" : "☆"; if (isF) c.classList.add("fav");
    fv.onclick = function (ev) {
      ev.stopPropagation(); ev.preventDefault();
      var on = toggleFav(p.id); fv.textContent = on ? "★" : "☆"; c.classList.toggle("fav", on);
      if (ui.tpCat === "fav" || ui.tpFavSort) setTimeout(function () { renderPacks(); buildChipsCounts(); }, 120);
      else buildChipsCounts();
    };
    c.querySelector(".tp-pv").appendChild(fv);
    c.querySelector(".tp-nm b").textContent = p.name;
    c.querySelector(".tp-nm small").textContent = p.sub;
    var pickIt = function (e) {
      TP.set(p.id, e); pushRecent(p.id);
      /* выделение сразу и дёшево; полная перерисовка списка — после перехода, чтобы не тормозить смену темы */
      try { var par = c.parentNode; if (par) { var old = par.parentNode.parentNode.querySelectorAll(".tp-card.sel"); for (var q = 0; q < old.length; q++) old[q].classList.remove("sel"); } c.classList.add("sel"); } catch (er) {}
      setTimeout(refresh, 480);
    };
    c.onclick = pickIt;
    c.onkeydown = function (e) { if (e.key === "Enter" || e.key === " ") { e.preventDefault(); var r = c.getBoundingClientRect(); pickIt({ clientX: r.left + r.width / 2, clientY: r.top + r.height / 2 }); } };
    return c;
  }
  /* крупная карточка «Сейчас» сверху экрана тем */
  function paintHero() {
    var TP = window.TP, h = ui.tpHero;
    if (!TP || !h) return;
    var cur = TP.get(), p = null;
    TP.packs.forEach(function (x) { if (x.id === cur) p = x; });
    if (!p) return;
    h.innerHTML = '<div class="tp-pv big">' + pvHTML(p) + '</div><div class="tp-ht"><small>Сейчас</small><b></b><span></span></div>';
    h.querySelector(".tp-ht b").textContent = p.ico + " " + p.name;
    h.querySelector(".tp-ht span").textContent = p.sub;
  }
  function tpVisible() {
    var TP = window.TP, M = window.MODE;
    return TP.packs.filter(function (p) { return !M || p.id !== "sky" || M.allows("sky"); });
  }
  /* карточки добавляются порциями по кадрам: экран появляется сразу, а не «собирается» на глазах и не вешает поток */
  function tpGrid(items) {
    var g = div("tp-grid"), n = 0, tok = ui.tpTok = (ui.tpTok | 0) + 1, TP = window.TP;
    function more() {
      if (tok !== ui.tpTok) return;
      var from = n, end = Math.min(items.length, n + (n ? 12 : 8)), cur = TP && TP.get();
      for (; n < end; n++) {
        var c = packCard(items[n], n);
        var on = c.dataset.id === cur; if (on) c.classList.add("sel"); c.setAttribute("aria-checked", String(on));
        g.appendChild(c);
      }
      if (n < items.length) requestAnimationFrame(more);
    }
    more();
    return g;
  }
  /* список тем: один плоский список без разделов (поиск и фильтр «Живые» — в закреплённой панели сверху) */
  function renderPacks() {
    var TP = window.TP, body = ui.tpBody;
    if (!TP || !body) return;
    body.textContent = "";
    var all = tpVisible(), q = (ui.tpQ || "").trim().toLowerCase(), cat = ui.tpCat || "all";
    var items = all;
    if (q) items = all.filter(function (p) { return (p.name + " " + p.sub + " " + p.id).toLowerCase().indexOf(q) > -1; });
    else if (cat === "live") items = all.filter(function (p) { return p.live; });
    else if (cat === "dark") items = all.filter(function (p) { return p.dark && p.dark.page && lumOf(p.dark.page) < .2 && (!p.light || lumOf(p.light.page) < .2); });
    if (cat === "fav" && !q) items = all.filter(function (p) { return getFav().indexOf(p.id) > -1; });
    else { var fvs = getFav(); items = items.slice().sort(function (a, b) { return (fvs.indexOf(b.id) > -1 ? 1 : 0) - (fvs.indexOf(a.id) > -1 ? 1 : 0); }); }
    if (cat === "fav" && !q && !items.length) { body.appendChild(div("tp-empty", "Пока пусто. Нажмите ☆ на плитке темы, чтобы добавить её в избранное.")); refreshPacks(); return; }
    if (!items.length) body.appendChild(div("tp-empty", "Ничего не нашлось. Попробуйте «зима», «рубин», «Париж» или «Claude»."));
    else body.appendChild(tpGrid(items));
    refreshPacks();
  }
  function lumOf(h) { try { h = String(h).replace("#", ""); if (h.length === 3) h = h.replace(/./g, "$&$&"); var r = parseInt(h.substr(0, 2), 16) / 255, g = parseInt(h.substr(2, 2), 16) / 255, b = parseInt(h.substr(4, 2), 16) / 255; return .2126 * r + .7152 * g + .0722 * b; } catch (e) { return .5; } }
  function buildChips() {
    var TP = window.TP, all = tpVisible(), wrap = ui.tpChips;
    wrap.textContent = "";
    var defs = [{ id: "all", name: "Все", n: all.length }];
    defs.push({ id: "live", name: "Живые", n: all.filter(function (p) { return p.live; }).length });
    defs.push({ id: "fav", name: "★ Избранные", n: getFav().filter(function (id) { return all.some(function (p) { return p.id === id; }); }).length });
    /* без разделов по темам: только «Все» и «Живые» */
    if (!defs.some(function (d) { return d.id === ui.tpCat; })) ui.tpCat = "all";
    defs.forEach(function (d) {
      var b = document.createElement("button"); b.type = "button"; b.className = "tp-chip"; b.dataset.cat = d.id;
      b.innerHTML = '<span></span><small></small>'; b.firstChild.textContent = d.name; b.lastChild.textContent = d.n;
      b.onclick = function () {
        ui.tpCat = d.id; try { localStorage.setItem(TP_CAT_KEY, d.id); } catch (e) {}
        if (ui.tpInp && ui.tpInp.value) { ui.tpInp.value = ""; ui.tpQ = ""; ui.tpFind.classList.remove("has"); }
        syncChips(); renderPacks();
      };
      wrap.appendChild(b);
    });
    var rnd = document.createElement("button"); rnd.type = "button"; rnd.className = "tp-chip rnd"; rnd.textContent = "🎲"; rnd.setAttribute("aria-label", "Случайная тема"); rnd.title = "Случайная тема";
    rnd.onclick = function (e) { TP.random(e); setTimeout(refresh, 0); };
    wrap.appendChild(rnd);
    syncChips();
  }
  function buildChipsCounts() {
    if (!ui.tpChips) return;
    var n = getFav().length, b = ui.tpChips.querySelector('.tp-chip[data-cat="fav"] small'); if (b) b.textContent = n;
  }
  function syncChips() {
    if (!ui.tpChips) return;
    var on = ui.tpQ ? "" : ui.tpCat;
    ui.tpChips.querySelectorAll(".tp-chip[data-cat]").forEach(function (b) { b.classList.toggle("on", b.dataset.cat === on); });
  }
  function fpsText() {
    var M = window.MODE, f = M && M.fps ? M.fps() : 0;
    return f ? f + " FPS" : "Выкл";
  }
  function buildPacks(page) {
    var TP = window.TP, M = window.MODE;
    if (!TP) return;
    if (M && !M.allows("themes")) {
      page.appendChild(group("Оформление", [], "В режиме «Лайт» доступна только классическая тема. Другие темы открываются в режимах «Средний» и «Полный»: Настройки → Режим."));
      return;
    }
    /* частота живого фона зависит от режима */
    var f = M && M.fps ? M.fps() : 0, mode = M ? M.get() : "full";
    ui.animRow = row({ icon: "🎞", color: "teal", title: "Анимация фона", value: fpsText(), chev: true, onclick: function () { go("mode"); } });
    page.appendChild(group("", [ui.animRow], f >= 60 ? "Живой фон работает на 60 кадрах в секунду. Отключается при экономии заряда и если в системе включено «Уменьшение движения»."
      : "Живой фон работает на 30 кадрах в секунду. 60 кадров доступны в режиме «Полный»: Настройки → Режим."));

    ui.tpHero = div("tp-hero"); page.appendChild(ui.tpHero); paintHero();
    var bar = div("tp-bar");
    ui.tpFind = div("tp-find", '<input type="text" inputmode="search" placeholder="Поиск темы" aria-label="Поиск темы" autocomplete="off" enterkeyhint="search"><button type="button" aria-label="Очистить">✕</button>');
    ui.tpInp = ui.tpFind.querySelector("input");
    /* inline !important: общие правила полей ввода в слоях сильнее любых наших стилей */
    ui.tpInp.style.setProperty("padding", "0 34px 0 36px", "important");
    ui.tpInp.style.setProperty("height", "38px", "important");
    ui.tpInp.style.setProperty("min-height", "0", "important");
    var clr = ui.tpFind.querySelector("button");
    ui.tpInp.oninput = function () { ui.tpQ = ui.tpInp.value; ui.tpFind.classList.toggle("has", !!ui.tpQ); syncChips(); renderPacks(); };
    clr.onclick = function () { ui.tpInp.value = ""; ui.tpInp.oninput(); ui.tpInp.focus(); };
    ui.tpChips = div("tp-chips"); ui.tpChips.setAttribute("role", "tablist");
    bar.appendChild(ui.tpFind); bar.appendChild(ui.tpChips);
    page.appendChild(bar);
    ui.tpBody = div("tp-body"); page.appendChild(ui.tpBody);
    ui.tpBar = bar;
    /* поиск и разделы прилипают под шапкой настроек */
    requestAnimationFrame(function () { var nv = ios && ios.querySelector(".ios-nav"); if (nv && nv.offsetHeight) bar.style.top = (nv.offsetHeight - 1) + "px"; });
    ui.tpQ = "";
    try { ui.tpCat = localStorage.getItem(TP_CAT_KEY) || ""; } catch (e) { ui.tpCat = ""; }
    if (!ui.tpCat) { var cp = null; TP.packs.forEach(function (x) { if (x.id === TP.get()) cp = x; }); ui.tpCat = cp && cp.cat ? cp.cat : "all"; }
    buildChips(); renderPacks();

    var rows = [{ id: "", name: "По часам" }].concat(TP.phases);
    var ph = rows.map(function (r) {
      var rw = row({ title: r.name, check: true, onclick: function (e) { TP.setPhase(r.id, e); setTimeout(refresh, 0); } });
      rw.classList.add("tp-phrow"); rw._ph = r.id;
      return rw;
    });
    if (M && !M.allows("sky")) return;
    ui.phaseGrp = group("Время суток в «Небе»", ph, "Можно зафиксировать фазу, чтобы посмотреть, как выглядит тема.");
    ui.phaseGrp.classList.add("tp-ph");
    page.appendChild(ui.phaseGrp);
  }
  function refreshPacks() {
    var TP = window.TP;
    if (!TP || !ios) return;
    var cur = TP.get();
    paintHero();
    ios.querySelectorAll(".tp-card").forEach(function (c) {
      var on = c.dataset.id === cur;
      c.classList.toggle("sel", on); c.setAttribute("aria-checked", String(on));
    });
    var ov = TP.phase();
    ios.querySelectorAll(".tp-phrow").forEach(function (r) { r.classList.toggle("sel", r._ph === ov); });
    if (ui.phaseGrp) ui.phaseGrp.classList.toggle("hide", cur !== "sky");
  }
  var tpChT = 0;
  /* перерисовка списка тем — не в тот же кадр, что смена темы (иначе лаг), и без повторов подряд */
  window.addEventListener("tp:change", function () { clearTimeout(tpChT); tpChT = setTimeout(function () { try { refreshPacks(); if (ui.theme) refresh(); } catch (e) {} }, 500); });

  function build() {
    var old = box.querySelector(".ios");
    if (old) old.parentNode.removeChild(old);
    if (obs) obs.disconnect(); if (msgObs) msgObs.disconnect();
    pages = {}; titles = {}; ui = {};
    ios = div("ios",
      '<div class="ios-nav"><button type="button" class="ios-back">‹ Назад</button><b class="ios-title">Настройки</b><button type="button" class="ios-done">Готово</button></div><div class="ios-body"></div>');
    box.appendChild(ios);
    ios.querySelector(".ios-done").onclick = function () { var ok = $("stOk"); ok && ok.click(); };
    ios.querySelector(".ios-back").onclick = function () { go("root"); };
    var r = role();

    var root = addPage("root", "Настройки");

    /* шапка с названием и группой */
    var heroSub = "";
    try { heroSub = (typeof grpTitle == "function" && typeof GROUP != "undefined") ? grpTitle(GROUP) : ""; } catch (e) {}
    root.appendChild(div("ios-hero", '<div class="ios-hero-i">📒</div><div class="ios-hero-t"><b>Журнал пропусков</b><span></span></div>'));
    var hs = root.querySelector(".ios-hero-t span"); if (hs) { hs.textContent = heroSub || "Настройки приложения"; }

    /* экран «Тема»: тяжёлый (сетка карточек), поэтому строится только при первом открытии, а не при каждом входе в настройки */
    var pTheme = addPage("theme", "Тема");
    var themeBuilt = false;
    ui.buildTheme = function () {
      if (themeBuilt) return; themeBuilt = true;
      var modeGrp = group("", radios("sgTheme"));
      modeGrp.classList.add("tp-seg");
      pTheme.appendChild(modeGrp);
      buildPacks(pTheme);
      /* порядок: «Сейчас» → День/Ночь/Авто → поиск → темы → анимация фона */
      if (ui.tpBar && ui.tpBar.parentNode === pTheme) {
        /* закреплённая панель сверху: День/Ночь/Авто + поиск + фильтры; темы прокручиваются под ней */
        var pin = div("tp-pin");
        pTheme.insertBefore(pin, ui.tpBar);
        pin.appendChild(modeGrp); pin.appendChild(ui.tpBar);
      }
      var ag = null;
      if (ui.animRow) { ag = ui.animRow.closest(".ios-grp"); if (ag) pTheme.appendChild(ag); }
      /* прокручивается только список тем; шапка и панель фильтров стоят на месте */
      if (ui.tpBody && ui.tpBody.parentNode === pTheme) {
        var tpSc = div("tp-scroll");
        pTheme.appendChild(tpSc);
        tpSc.appendChild(ui.tpBody);
        if (ag) tpSc.appendChild(ag);
      }
    };
    /* экран «Биометрия» */
    var pBio = addPage("bio", "Вход по биометрии");
    ui.bioSw = row({ title: "Вход по биометрии", sw: true, onclick: function () { var b = $("stBio"); if (b && !b.disabled) b.click(); } });
    var gBio = group("", [ui.bioSw], "Отпечаток, Face ID или код телефона при открытии журнала.");
    ui.bioFoot = div("ios-foot ios-msg"); gBio.appendChild(ui.bioFoot);
    pBio.appendChild(gBio);
    var dl = group("Блокировать после сворачивания", radios("sgDelay"));
    ui.delayList = dl; pBio.appendChild(dl);

    /* главный экран */
    ui.theme = row({ icon: "🎨", color: "purple", title: "Тема", value: "", chev: true, onclick: function () { go("theme"); } });
    ui.vib = row({ icon: "📳", color: "green", title: "Вибрация", sw: true, onclick: function () {
      var vb = $("sgVib"); if (!vb) return;
      var off = vb.querySelector('button[data-v="0"]'), on = vb.querySelector('button[data-v="1"]');
      var isOn = !(off && off.getAttribute("aria-pressed") === "true");
      (isOn ? off : on).click(); refresh();
    } });
    /* только для разработчика: по умолчанию вид студента, режим старосты включается здесь */
    ui.hv = realAdmin() ? row({ icon: "👑", color: "red", title: "Режим старосты", sw: true, onclick: function () {
      var on = !headViewOn();
      try { localStorage.setItem("set:headview", on ? "1" : "0"); } catch (e) {}
      if (ui.hv) ui.hv._sw.classList.toggle("on", on);
      if (on) { flipped = false; prevTab = null; } else { flipped = true; prevTab = null; }
      closeThen(function () {
        try { flipped = false; isHead = on; isTempHead = false; tab = null; setSched(false, true); scrollTo(0, 0); show(); } catch (e) {}
      });
    } }) : null;
    /* журнал скрывается только на этом устройстве; староста без журнала остался бы без дневника, поэтому ему строка не нужна */
    ui.dio = (r === "admin" || (r === "user" && !isHead)) ? row({ icon: "📖", color: "green", title: "Только дневник (скрыть журнал)", sw: true, onclick: function () {
      var on = !diaryOnlyOn();
      try { localStorage.setItem("set:diaryonly", on ? "1" : "0"); } catch (e) {}
      if (ui.dio) ui.dio._sw.classList.toggle("on", on);
      closeThen(function () {
        try { if (on && isHead) setSched(true, true); navKey = null; tab = on ? "diary" : (isHead ? "today" : "mark"); applyTab(); render(); scrollTo(0, 0); } catch (e) {}
      });
    } }) : null;
    ui.bioRow = row({ icon: "🔐", color: "blue", title: "Биометрия", value: "", chev: true, onclick: function () { go("bio"); } });
    ui.stress = row({ icon: "⚡", color: "orange", title: "Стресс-тест", value: "FPS", chev: true, onclick: function () { try { var sh = document.getElementById("stSheet"); sh && sh.classList.remove("show"); } catch (e) {} window.StressTest && StressTest.open(); } });
    var genGrp = group("Основное", [ui.vib, ui.stress].concat(ui.hv ? [ui.hv] : [], ui.dio ? [ui.dio] : [], [ui.bioRow]));

    /* режим приложения: Лайт / Средний / Полный (modes.js) */
    if (window.MODE) {
      var pMode = addPage("mode", "Режим"), curMode = MODE.get();
      var modeRows = MODE.order.map(function (k) {
        var r = row({ icon: MODE.info[k].ico, color: "blue", title: MODE.info[k].name + " — " + MODE.info[k].sub, check: true, onclick: function () { if (k !== curMode) MODE.set(k); else go("root"); } });
        r.classList.add("ios-radio");
        r._b = { getAttribute: function () { return k === curMode ? "true" : "false"; } };
        return r;
      });
      pMode.appendChild(group("Что показывать", modeRows, "После выбора приложение перезапустится. Журнал и дневник доступны во всех режимах."));
      ui.modeRoot = row({ icon: "🎚", color: "orange", title: "Режим работы", value: MODE.info[curMode].short, chev: true, onclick: function () { go("mode"); } });
    }



    /* стиль карточек поверх любой темы (stylepack.js) */
    if (window.STYLEPACK && !STYLEPACK.lite) {
      var pStyle = addPage("style", "Стиль карточек");
      var stRows = STYLEPACK.list.map(function (it) {
        var rw = row({ icon: it.ico, color: "purple", title: it.name, check: true });
        rw.classList.add("ios-radio");
        rw._b = { getAttribute: function () { return STYLEPACK.get() === it.id ? "true" : "false"; } };
        rw.onclick = function () { STYLEPACK.set(it.id); refresh(); };
        return rw;
      });
      pStyle.appendChild(group("Вид карточек и кнопок", stRows, "Работает с любой темой: цвета берутся из выбранной темы. «Как в теме» — родной вид темы."));
      ui.styleRoot = row({ icon: "🎭", color: "purple", title: "Стиль карточек", value: STYLEPACK.label(), chev: true, onclick: function () { go("style"); } });
    }

    /* анимации: переходы между днями, карточки, фон, «рябь» (anim.js) */
    if (window.ANIM) {
      var pAnim = addPage("anim", "Анимации");
      var preview = function (kind, id, grp) {
        var l = grp.querySelector(".ios-list"); if (!l) return;
        if (kind === "day") ANIM.day(l, 1, id); else if (kind === "card") ANIM.cards(l, id);
      };
      var animGroup = function (kind, caption, items, extra, foot) {
        var rows = extra.concat(items).map(function (it) {
          var rw = row({ icon: it.ico, color: "teal", title: it.name, check: true });
          rw.classList.add("ios-radio");
          rw._b = { getAttribute: function () { return ANIM.get(kind) === it.id ? "true" : "false"; } };
          return rw;
        });
        var ids = extra.concat(items);
        var g = group(caption, rows, foot);
        rows.forEach(function (rw, i) {
          rw.onclick = function () { ANIM.set(kind, ids[i].id); refresh(); preview(kind, ids[i].id, g); };
        });
        return g;
      };
      pAnim.appendChild(animGroup("day", "Переключение дней", ANIM.DAY, [{ id: "mix", name: "Микс — каждый раз новая", ico: "🎲" }, { id: "none", name: "Без анимации", ico: "⏹" }], "Выбранный вариант проигрывается на списке сразу при выборе."));
      pAnim.appendChild(animGroup("card", "Появление карточек", ANIM.CARD, [{ id: "mix", name: "Микс", ico: "🎲" }, { id: "none", name: "Без анимации", ico: "⏹" }], ""));
      pAnim.appendChild(animGroup("bg", "Фон", ANIM.BG, [], "Фон живёт отдельно от дневника: при переключении дней он не дёргается. В экономном режиме частиц меньше."));
      ui.ripple = row({ icon: "💧", color: "blue", title: "Рябь при нажатии", sw: true, onclick: function () { ANIM.set("ripple", ANIM.get("ripple") === "1" ? "0" : "1"); refresh(); } });
      pAnim.appendChild(group("", [ui.ripple]));
      ui.animRoot = row({ icon: "✨", color: "pink", title: "Анимации", value: ANIM.label("day"), chev: true, onclick: function () { go("anim"); } });
    }

    /* новый порядок: сначала всё про вид и скорость в одном блоке, затем основное */
    root.appendChild(group("Оформление и скорость", [ui.theme, ui.modeRoot, ui.styleRoot, ui.animRoot].filter(Boolean),
      "Работает медленно? Выбери режим «Лайт» или «Средний»: они отключают тяжёлые эффекты."));
    root.appendChild(genGrp);

    if (r !== "user") {
      var gr = itemRows(["grpRoles", "grpSkin", "grpBase"]);
      if (gr.length) root.appendChild(group("Группа", gr));
    }
    if (r === "admin") {
      var ar = itemRows(["saCard"], $("saMsg"));
      if (ar.length) root.appendChild(group("Админ", ar));
    }
    if (tileOk("svcBtn")) {
      root.appendChild(group("Сервис", [row({ icon: "🛠", color: "gray", title: "Сервисное меню", chev: true, onclick: function () {
        closeThen(function () { var b = $("svcBtn"); b && b.click(); });
      } })]));
    }
    /* О дневнике: установка, инфо и лог, что нового */
    var pAbout = addPage("about", "О дневнике");
    var isIn = installed(), tg = inTg();
    var instRow = row({ icon: "📲", color: "blue", title: "Приложение", value: isIn ? "Установлено" : tg ? "В Telegram" : "Не установлено", chev: !isIn && !tg, onclick: function () {
      if (isIn || tg) return;
      var b = document.querySelector("#sheet .inst"); b && b.click();
    } });
    pAbout.appendChild(group("", [instRow], isIn ? "Журнал открыт как приложение." : tg ? "Вы открыли журнал внутри Telegram." : "Нажмите, чтобы установить журнал на экран телефона."));
    pAbout.appendChild(group("", [
      row({ icon: "ℹ️", color: "blue", title: "Инфо и лог", chev: true, onclick: function () {
        closeThen(function () { var b = $("infoBtn"); b && b.click(); });
      } }),
      row({ icon: "✨", color: "orange", title: "Что нового", chev: true, onclick: function () {
        closeThen(function () { var b = $("infoBtn"); b && b.click(); setTimeout(function () { var n = $("tabNew"); n && n.click(); }, 60); });
      } })
    ]));
    var rep = row({ icon: "🛠", color: "gray", title: "Скопировать отчёт об ошибке", onclick: function () { var b = $("stRep"); b && b.click(); } });
    var gRep = group("", [row({ icon: "ℹ️", color: "blue", title: "О дневнике", chev: true, onclick: function () { go("about"); } }), rep], "");
    ui.rootFoot = gRep._foot;
    root.appendChild(gRep);

    obs = new MutationObserver(refresh);
    obs.observe(box, { attributes: true, subtree: true, attributeFilter: ["aria-pressed", "disabled"] });
    var m = $("stMsg");
    if (m) { msgObs = new MutationObserver(refresh); msgObs.observe(m, { childList: true, characterData: true, subtree: true }); }
    refresh();
    go("root");
  }

  function ensure() {
    sh = $("stSheet");
    box = sh && sh.querySelector(".st");
    if (!box) return false;
    if (!box.dataset.sm) {
      box.dataset.sm = "3";
      ["rPerf", "rOled"].forEach(function (id) {
        var n = box.querySelector("#" + id);
        if (n && n.parentNode) n.parentNode.removeChild(n);
      });
      try { localStorage.removeItem("set:oled"); document.documentElement.classList.remove("oled-opt"); } catch (e) {}
      var rs = box.querySelector("#stReset");
      if (rs && rs.parentNode) rs.parentNode.removeChild(rs);
    }
    if (!watching) {
      watching = true;
      new MutationObserver(function () {
        var shown = sh.classList.contains("show");
        lock(shown);
        if (!shown) restore();
      }).observe(sh, { attributes: true, attributeFilter: ["class"] });
      /* затемнённая область не крутит страницу под шторкой */
      sh.addEventListener("touchmove", function (e) {
        if (e.target === sh) e.preventDefault();
      }, { passive: false });
    }
    return true;
  }

  function lock(on) {
    document.documentElement.classList.toggle("st-lock", !!on);
    document.body && document.body.classList.toggle("st-lock", !!on);
  }

  function sync() {
    if (!ensure()) return;
    lock(sh.classList.contains("show"));
    hideMenuTiles();
    restore();
    /* режим «Учащийся»: на время настроек подгружаем блоки старосты/админа, потом возвращаем вид студента */
    try {
      if (realAdmin() && !isHead) {
        prevTab = tab; isHead = true; tab = "set"; flipped = true;
        try { renderHead(); } catch (e) {}
        try { window.renderSA && window.renderSA(); } catch (e) {}
        try { qrSync(); } catch (e) {}
      }
    } catch (e) {}
    build();
    setTimeout(refresh, 300); /* биометрия определяется асинхронно */
  }

  document.addEventListener("click", function (e) {
    if (!(e.target.closest && e.target.closest("#stTile"))) return;
    /* шторка уже создана — собираем настройки до первого кадра открытия; при самом первом открытии ждём, пока её создаст settingsJs */
    if (document.getElementById("stSheet")) sync(); else setTimeout(sync, 40);
  }, true);
})();
