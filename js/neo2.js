/* «Новый» интерфейс, компоновка: экран «сейчас» в дневнике, плавающая навигация, плитки в настройках.
   Работает только при html.neo; исходная вёрстка и данные не трогаются: карточки пар остаются на месте,
   мы лишь помечаем их классами (nv-hero / nv-next / nv-past) и рисуем сверху сводку. */
(function () {
  "use strict";
  var root = document.documentElement, $ = function (i) { return document.getElementById(i); };
  function on() { return root.classList.contains("neo"); }
  function mins(t) { var m = /(\d{1,2})[:.](\d{2})/.exec(t || ""); return m ? +m[1] * 60 + +m[2] : null; }
  function pl(n, a, b, c) { n = Math.abs(n) % 100; var d = n % 10; return n > 10 && n < 20 ? c : d > 1 && d < 5 ? b : d === 1 ? a : c; }
  function dur(m) { var h = Math.floor(m / 60), r = m % 60; return (h ? h + " ч " : "") + (r || !h ? r + " мин" : "").trim(); }

  /* ───── дневник ───── */
  var busy = false, heroEl = null;
  function ensureHero() {
    var sc = $("schedule"); if (!sc) return null;
    if (heroEl && heroEl.isConnected) return heroEl;
    heroEl = document.createElement("div"); heroEl.id = "nvHero";
    heroEl.innerHTML = '<div class="nv-top"><div class="nv-k"></div><div class="nv-chip"></div></div><div class="nv-t"></div><div class="nv-m"></div><div class="nv-bar"><i></i></div><div class="nv-left"></div>';
    heroEl.addEventListener("click", function () { var c = document.querySelector("#schedule .lesson-card.nv-hero"); if (c) { c.classList.toggle("nv-open"); if (c.classList.contains("nv-open")) c.scrollIntoView({ block: "nearest", behavior: "smooth" }); } });
    sc.parentNode.insertBefore(heroEl, sc);
    return heroEl;
  }
  function cardInfo(c) {
    var b = c.querySelector(".lesson-time b"), i = c.querySelector(".lesson-time i"), s = c.querySelector(".subject"), n = c.querySelector(".num"), l = c.querySelector(".lesson-location");
    return { el: c, a: mins(b && b.textContent), z: mins(i && i.textContent), subj: s ? s.textContent.trim() : "", n: n ? n.textContent.trim() : "", loc: l ? l.textContent.trim() : "", t1: b ? b.textContent.trim() : "", t2: i ? i.textContent.trim() : "" };
  }
  function setLab(parent, cls, text, show) {
    var e = parent.querySelector(":scope > .nv-lab." + cls);
    if (!show) { if (e) e.remove(); return; }
    if (!e) { e = document.createElement("div"); e.className = "nv-lab " + cls; parent.appendChild(e); }
    if (e.textContent !== text) e.textContent = text;
  }
  function decorate() {
    if (busy) return; busy = true;
    try {
      var sv = $("schedView");
      if (!on() || !sv || sv.classList.contains("hidden")) { if (heroEl) heroEl.style.display = "none"; return; }
      var hero = ensureHero(); if (!hero) return; hero.style.display = "";
      var cards = [].slice.call(document.querySelectorAll("#schedule .lesson-card")), parent = cards[0] && cards[0].parentNode;
      var tab = document.querySelector("#schedView .day-tab.active"), dayLab = function () { var n = tab && tab.querySelector(".day-name"), d = tab && tab.querySelector(".day-num"); return ((n ? n.textContent.trim() : "") + " " + (d ? d.textContent.trim() : "")).trim().toUpperCase() || "ДЕНЬ"; }, isToday = !!(tab && tab.querySelector(".day-num.is-today"));
      var now = new Date(), nm = now.getHours() * 60 + now.getMinutes() + now.getSeconds() / 60;
      var k = hero.querySelector(".nv-k"), t = hero.querySelector(".nv-t"), m = hero.querySelector(".nv-m"), bar = hero.querySelector(".nv-bar i"), left = hero.querySelector(".nv-left");
      document.querySelectorAll("#schedule .lesson-card.nv-hero,#schedule .lesson-card.nv-next,#schedule .lesson-card.nv-past").forEach(function (c) { c.classList.remove("nv-hero", "nv-next", "nv-past"); });
      var chip = hero.querySelector(".nv-chip"), sch = $("schedule");
      sch.querySelectorAll(".nv-dup").forEach(function (e) { e.classList.remove("nv-dup"); });
      hero.classList.remove("nv-per"); hero.removeAttribute("data-kind"); chip.textContent = "";
      var pc = sch.querySelector(".period-card"), nd = sch.querySelector(".no-data");
      var tx = function (el, sel) { var e = el && el.querySelector(sel); return e ? e.textContent.trim() : ""; };
      if (!cards.length) {
        hero.classList.add("nv-idle"); left.textContent = ""; k.textContent = dayLab();
        if (pc) {
          var ty = ((/pc-(session|vacation|practice)/.exec(pc.className) || [])[1]) || "session", first = pc.classList.contains("pc-first");
          var pb = pc.querySelector(".pc-bar i");
          hero.classList.remove("nv-idle"); hero.classList.add("nv-per"); hero.setAttribute("data-kind", ty);
          t.textContent = first ? { session: "Начинается сессия", vacation: "Начинаются каникулы", practice: "Начинается практика" }[ty] : tx(pc, ".pc-badge");
          m.textContent = [tx(pc, ".pc-title"), tx(pc, ".pc-range")].filter(Boolean).join(" · ");
          chip.textContent = first ? "Первый день" : "";
          bar.style.width = pb ? pb.style.width : "0%";
          left.textContent = [].map.call(pc.querySelectorAll(".pc-meta span"), function (x) { return x.textContent.trim(); }).join(" · ");
          pc.classList.add("nv-dup");
        } else if (nd && !nd.classList.contains("dayoff")) {
          hero.setAttribute("data-kind", "off"); t.textContent = tx(nd, ".big") || "Нет данных"; m.textContent = nd.textContent.replace(tx(nd, ".big"), "").trim(); nd.classList.add("nv-dup");
        } else {
          hero.setAttribute("data-kind", "off"); t.textContent = "Выходной"; m.textContent = "Пар в этот день нет"; chip.textContent = "Отдых"; if (nd) nd.classList.add("nv-dup");
        }
        return;
      }
      var st = pc && pc.classList.contains("pc-first") ? tx(pc, ".pc-start") : "";
      var L = cards.map(cardInfo), N = L.length, cur = -1, nxt = -1;
      if (isToday) {
        for (var i = 0; i < N; i++) { if (L[i].a != null && L[i].z != null && nm >= L[i].a && nm < L[i].z) { cur = i; break; } }
        if (cur < 0) for (i = 0; i < N; i++) if (L[i].a != null && L[i].a > nm) { nxt = i; break; }
      }
      var h = cur >= 0 ? cur : nxt >= 0 ? nxt : isToday ? -1 : 0, H = h >= 0 ? L[h] : null;
      hero.classList.remove("nv-idle");
      if (cur >= 0) {
        var tot = Math.max(1, H.z - H.a), pr = Math.min(100, Math.max(0, (nm - H.a) / tot * 100));
        k.textContent = "СЕЙЧАС · ПАРА " + (h + 1) + " ИЗ " + N; t.textContent = H.subj; m.textContent = H.t1 + " – " + H.t2 + (H.loc ? " · " + H.loc : "");
        bar.style.width = pr.toFixed(1) + "%"; left.textContent = "ещё " + dur(Math.ceil(H.z - nm));
      } else if (nxt >= 0) {
        k.textContent = "ДАЛЬШЕ · ПАРА " + (h + 1) + " ИЗ " + N; t.textContent = H.subj; m.textContent = H.t1 + " – " + H.t2 + (H.loc ? " · " + H.loc : "");
        bar.style.width = "0%"; hero.classList.add("nv-idle"); left.textContent = "через " + dur(Math.ceil(H.a - nm)); left.style.display = "";
      } else if (isToday) {
        hero.classList.add("nv-idle"); k.textContent = "НА СЕГОДНЯ ВСЁ"; t.textContent = "Пары закончились"; m.textContent = "Было " + N + " " + pl(N, "пара", "пары", "пар"); left.textContent = "";
      } else {
        hero.classList.add("nv-idle"); k.textContent = dayLab() + " · " + N + " " + pl(N, "ПАРА", "ПАРЫ", "ПАР");
        t.textContent = "Первая пара · " + H.subj; m.textContent = H.t1 + " – " + H.t2 + (H.loc ? " · " + H.loc : ""); left.textContent = "";
      }
      chip.textContent = st || (N + " " + pl(N, "пара", "пары", "пар"));
      if (parent) {
        parent.classList.add("nv-col");
        var wasOpen = H && H.el.classList.contains("nv-open");
        L.forEach(function (x, j) {
          if (j === h && H && isToday) x.el.classList.add("nv-hero");
          else if (isToday && x.z != null && x.z <= nm) x.el.classList.add("nv-past");
          else x.el.classList.add("nv-next");
          if (j !== h) x.el.classList.remove("nv-open");
        });
        var nNext = L.filter(function (x) { return x.el.classList.contains("nv-next"); }).length, nPast = L.filter(function (x) { return x.el.classList.contains("nv-past"); }).length;
        setLab(parent, "nv-l-next", isToday ? "Дальше" : "Расписание дня", nNext > 0);
        setLab(parent, "nv-l-past", "Было", nPast > 0);
      }
    } finally { busy = false; }
  }
  var dt = 0; function soon() { clearTimeout(dt); dt = setTimeout(decorate, 40); }
  function watch() {
    var sc = $("schedule"); if (!sc) return false;
    new MutationObserver(function (ms) { if (busy) return; soon(); }).observe(sc, { childList: true });
    var sv = $("schedView"); if (sv) new MutationObserver(soon).observe(sv, { attributes: true, attributeFilter: ["class"] });
    var tabs = document.querySelector("#schedView .day-tabs"); if (tabs) new MutationObserver(soon).observe(tabs, { attributes: true, subtree: true, attributeFilter: ["class"] });
    return true;
  }

  /* ───── плавающая навигация ───── */
  var fab, fan, scrim;
  function buildNav() {
    scrim = document.createElement("div"); scrim.id = "nvScrim";
    fan = document.createElement("div"); fan.id = "nvFan";
    fab = document.createElement("button"); fab.id = "nvFab"; fab.type = "button"; fab.setAttribute("aria-label", "Разделы"); fab.textContent = "+";
    document.body.appendChild(scrim); document.body.appendChild(fan); document.body.appendChild(fab);
    function close() { root.classList.remove("nv-open"); }
    scrim.onclick = function () { matOpen = false; close(); };
    fab.onclick = function () { if (root.classList.contains("nv-open")) { matOpen = false; close(); return; } fill(); root.classList.add("nv-open"); };
  }
  function pill(label, src, isOn, kind, ico) {
    var b = document.createElement("button"); b.type = "button"; b.title = label; b.setAttribute("aria-label", label); if (ico && ico.html) b.innerHTML = ico.html; else b.textContent = (ico && ico.text) || label.charAt(0); b.className = (isOn ? "on " : "") + (kind || ""); b.dataset.lab = label;
    b.onclick = function () { root.classList.remove("nv-open"); setTimeout(function () { src.click(); }, 30); };
    return b;
  }
  function shown(e) { if (!e || e.hidden || e.classList.contains("hidden")) return false; var d = getComputedStyle(e).display; return d !== "none"; }
  function fill() {
    fan.innerHTML = "";
    /* разделы (бывшая нижняя панель) */
    [].slice.call(document.querySelectorAll("#bnav button")).filter(shown).forEach(function (b) {
      fan.appendChild(pill(b.getAttribute("aria-label") || b.title || "Раздел", b, b.classList.contains("on"), "", { html: b.innerHTML }));
    });
    /* переключатель «Староста / Учащийся» из шапки меню */
    var ms = $("modeSwitch");
    if (ms && shown(ms)) [].slice.call(ms.querySelectorAll("button")).forEach(function (b) { fan.appendChild(pill(b.textContent.trim().replace(/^\S+\s+/, ""), b, b.classList.contains("on") || b.getAttribute("aria-pressed") === "true", "sec", { text: b.textContent.trim().split(/\s/)[0] })); });
    /* бывшие кнопки рядом с панелью */
    [["bulkMini", "bk-hide"], ["calMini", "cal-hide"]].forEach(function (x) {
      var e = $(x[0]); if (e && shown(e) !== null && !e.classList.contains("hidden") && !(x[1] && e.classList.contains(x[1])) && !e.hidden) fan.appendChild(pill(e.getAttribute("aria-label") || e.title, e, false, "sec", { html: e.innerHTML }));
    });
    /* бывшее меню: плитки превращаются в обычные кнопки веера */
    [].slice.call(document.querySelectorAll("#sheet .sheet-grid .tile")).filter(shown).forEach(function (t) {
      var sp = t.querySelector("span"), em = t.querySelector("em"), icon = sp ? sp.textContent.trim() : "";
      var label = em ? em.textContent.trim() : (t.textContent || "").replace(icon, "").trim();
      if (!label) return;
      if (t.id === "codesTile") { fan.appendChild(matRow(label, icon)); return; }
      fan.appendChild(pill(label, t, t.getAttribute("aria-pressed") === "true", t.classList.contains("out") ? "out" : "sec", { text: icon || label.charAt(0) }));
    });
  }
  /* «Материалы»: Кодексы / Практикумы / Презентации выезжают иконками влево от кнопки, без отдельного окна */
  var matOpen = false;
  function matList() {
    var all = [["codes", "⚖️", "Кодексы", "openCodes"], ["prac", "📝", "Практикумы", "openPrac"], ["lib", "📊", "Презентации", "openLib"]];
    return all.filter(function (x) { return x[0] === "lib" || !window.MODE || !MODE.allows || MODE.allows(x[0]); });
  }
  function matRow(label, icon) {
    var row = document.createElement("div"); row.className = "nv-row" + (matOpen ? " open" : "");
    var sub = document.createElement("div"); sub.className = "nv-sub";
    matList().forEach(function (x, i) {
      var b = document.createElement("button"); b.type = "button"; b.className = "sec"; b.title = x[2]; b.setAttribute("aria-label", x[2]); b.textContent = x[1]; b.style.animationDelay = (i * 40) + "ms";
      b.onclick = function () { matOpen = false; root.classList.remove("nv-open"); setTimeout(function () { var f = window[x[3]]; if (typeof f === "function") f(); }, 140); };
      sub.appendChild(b);
    });
    var main = document.createElement("button"); main.type = "button"; main.className = "sec"; main.title = label; main.setAttribute("aria-label", label); main.textContent = icon || "📚";
    main.onclick = function () { matOpen = !matOpen; row.classList.toggle("open", matOpen); };
    var tl = document.createElement("span"); tl.className = "nv-t2"; tl.textContent = label;
    row.appendChild(tl); row.appendChild(sub); row.appendChild(main);
    return row;
  }
  function navVis() {
    var nb = $("bnav"), has = !!(nb && nb.querySelector("button"));
    root.classList.toggle("nv-on", on() && has);
    if (!on() || !has) root.classList.remove("nv-open");
  }

  /* ───── настройки: поиск и цвет плиток ───── */
  function tiles() {
    if (!on()) return;
    var pg = document.querySelector('#stSheet .ios-page[data-id="root"]'); if (!pg) return;
    pg.querySelectorAll(".ios-row").forEach(function (r) {
      var ic = r.querySelector(".ios-ic"); if (ic && !r.style.getPropertyValue("--tc")) { var c = ic.style.getPropertyValue("--ic"); if (c) r.style.setProperty("--tc", c); }
    });
    if (!$("nvSearch")) {
      var inp = document.createElement("input"); inp.id = "nvSearch"; inp.type = "search"; inp.placeholder = "🔍 Поиск по настройкам"; inp.autocomplete = "off";
      inp.oninput = function () {
        var q = inp.value.trim().toLowerCase();
        pg.querySelectorAll(".ios-row").forEach(function (r) { r.style.display = !q || (r.textContent || "").toLowerCase().indexOf(q) >= 0 ? "" : "none"; });
      };
      var hero = pg.querySelector(".ios-hero"); pg.insertBefore(inp, hero ? hero.nextSibling : pg.firstChild);
    }
  }

  function init() {
    buildNav(); navVis(); watch(); decorate(); tiles();
    var nb = $("bnav"); if (nb) new MutationObserver(function () { navVis(); if (root.classList.contains("nv-open")) fill(); }).observe(nb, { childList: true, subtree: true, attributes: true, attributeFilter: ["class"] });
    new MutationObserver(navVis).observe(root, { attributes: true, attributeFilter: ["class"] });
    var tt = 0; new MutationObserver(function (ms) { if (!(function(ms){for(var i=0;i<ms.length;i++){var t=ms[i].target;if(t===document.body||(t.closest&&t.closest("#stSheet")))return true}return false})(ms)) return; clearTimeout(tt); tt = setTimeout(tiles, 60); }).observe(document.body, { childList: true, subtree: true });
    setInterval(function () { if (!document.hidden) decorate(); }, 20000);
    document.addEventListener("visibilitychange", function () { if (!document.hidden) decorate(); });
  }
  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", init); else init();
})();
