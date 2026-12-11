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
    heroEl.innerHTML = '<div class="nv-k"></div><div class="nv-t"></div><div class="nv-m"></div><div class="nv-bar"><i></i></div><div class="nv-left"></div>';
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
      var tab = document.querySelector("#schedView .day-tab.active"), isToday = !!(tab && tab.querySelector(".day-num.is-today"));
      var now = new Date(), nm = now.getHours() * 60 + now.getMinutes() + now.getSeconds() / 60;
      var k = hero.querySelector(".nv-k"), t = hero.querySelector(".nv-t"), m = hero.querySelector(".nv-m"), bar = hero.querySelector(".nv-bar i"), left = hero.querySelector(".nv-left");
      document.querySelectorAll("#schedule .lesson-card.nv-hero,#schedule .lesson-card.nv-next,#schedule .lesson-card.nv-past").forEach(function (c) { c.classList.remove("nv-hero", "nv-next", "nv-past"); });
      if (!cards.length) {
        hero.classList.add("nv-idle"); k.textContent = tab ? tab.textContent.replace(/\s+/g, " ").trim().toUpperCase() : "ДЕНЬ"; t.textContent = "Пар нет"; m.textContent = "Свободный день"; left.textContent = "";
        return;
      }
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
        hero.classList.add("nv-idle"); k.textContent = (tab ? tab.textContent.replace(/\s+/g, " ").trim().toUpperCase() + " · " : "") + N + " " + pl(N, "ПАРА", "ПАРЫ", "ПАР");
        t.textContent = H.subj; m.textContent = "Первая в " + H.t1 + (H.loc ? " · " + H.loc : ""); left.textContent = "";
      }
      if (parent) {
        parent.classList.add("nv-col");
        var wasOpen = H && H.el.classList.contains("nv-open");
        L.forEach(function (x, j) {
          if (j === h && H) x.el.classList.add("nv-hero");
          else if (isToday && x.z != null && x.z <= nm) x.el.classList.add("nv-past");
          else x.el.classList.add("nv-next");
          if (j !== h) x.el.classList.remove("nv-open");
        });
        var nNext = L.filter(function (x, j) { return j !== h && x.el.classList.contains("nv-next"); }).length, nPast = L.filter(function (x) { return x.el.classList.contains("nv-past"); }).length;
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
    scrim.onclick = close;
    fab.onclick = function () { if (root.classList.contains("nv-open")) { close(); return; } fill(); root.classList.add("nv-open"); };
  }
  function pill(label, src, isOn) {
    var b = document.createElement("button"); b.type = "button"; b.textContent = label; if (isOn) b.className = "on";
    b.onclick = function () { root.classList.remove("nv-open"); setTimeout(function () { src.click(); }, 30); };
    return b;
  }
  function fill() {
    fan.innerHTML = "";
    var nb = [].slice.call(document.querySelectorAll("#bnav button")).filter(function (b) { return !b.hidden && getComputedStyle(b).display !== "none"; });
    nb.forEach(function (b) { fan.appendChild(pill(b.getAttribute("aria-label") || b.title || "Раздел", b, b.classList.contains("on"))); });
    [["bulkMini", "bk-hide"], ["calMini", "cal-hide"]].forEach(function (x) {
      var e = $(x[0]); if (e && !e.classList.contains("hidden") && !(x[1] && e.classList.contains(x[1])) && !(e.hidden)) fan.appendChild(pill(e.getAttribute("aria-label") || e.title, e, false));
    });
    var mf = $("menuFab"); if (mf) fan.appendChild(pill("Меню", mf, false));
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
    var nb = $("bnav"); if (nb) new MutationObserver(navVis).observe(nb, { childList: true });
    new MutationObserver(navVis).observe(root, { attributes: true, attributeFilter: ["class"] });
    var tt = 0; new MutationObserver(function () { clearTimeout(tt); tt = setTimeout(tiles, 60); }).observe(document.body, { childList: true, subtree: true });
    setInterval(function () { if (!document.hidden) decorate(); }, 20000);
    document.addEventListener("visibilitychange", function () { if (!document.hidden) decorate(); });
  }
  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", init); else init();
})();
