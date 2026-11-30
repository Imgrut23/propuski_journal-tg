/* Выбор дневника при первом входе: Ваня / Рома / мой.
   «absence:src» = own | vanya | roma. Дневники Вани и Ромы лежат целиком в ext/vanya и ext/roma и работают
   в своём окне (iframe) со своей синхронизацией. В этом режиме мой журнал, часы и отметки скрыты —
   остаются только Материалы (лекции, презентации, кодексы) и Настройки, которые открываются кнопками внизу. */
(function () {
  "use strict";
  var KEY = "absence:src", root = document.documentElement;
  var SRC = {
    vanya: { name: "Дневник Вани", short: "Ваня", sub: "Расписание по группам, материалы занятий, табель", url: "ext/vanya/index.html", ico: "📘" },
    roma: { name: "Дневник Ромы", short: "Рома", sub: "Расписание 4501 · 4502 · 4503 и посещаемость", url: "ext/roma/index.html", ico: "📗" },
    own: { name: "Мой дневник", short: "Мой", sub: "Журнал пропусков, часы и дневник 4501", url: "", ico: "📒" }
  };
  var ORDER = ["vanya", "roma", "own"];
  function cur() { var s = root.dataset.src; return SRC[s] ? s : (s === "ask" ? "own" : "own"); }
  window.EXT = {
    get: cur, order: ORDER, info: SRC,
    set: function (v) {
      if (!SRC[v]) return;
      try { localStorage.setItem(KEY, v); } catch (e) {}
      location.reload();
    }
  };

  function el(tag, cls, html) { var d = document.createElement(tag); if (cls) d.className = cls; if (html != null) d.innerHTML = html; return d; }
  function ready(fn) { if (document.body) fn(); else document.addEventListener("DOMContentLoaded", fn); }

  /* ---------- экран выбора ---------- */
  function chooser() {
    var o = el("div"); o.id = "srcPick"; o.setAttribute("role", "dialog"); o.setAttribute("aria-label", "Выбор дневника");
    var h = '<div class="sp-in"><h1>Какой дневник открыть?</h1><p>Выбор можно поменять в «Настройки → Дневник».</p><div class="sp-list">';
    ORDER.forEach(function (k, i) {
      h += '<button type="button" class="sp-card" data-k="' + k + '"><i>' + SRC[k].ico + '</i><span><b>' + (i + 1) + '. ' + SRC[k].name + '</b><small>' + SRC[k].sub + '</small></span><em>›</em></button>';
    });
    h += "</div></div>";
    o.innerHTML = h;
    o.addEventListener("click", function (e) {
      var b = e.target.closest && e.target.closest(".sp-card"); if (!b) return;
      var k = b.dataset.k;
      try { localStorage.setItem(KEY, k); } catch (x) {}
      if (k === "own") { root.dataset.src = "own"; o.remove(); root.classList.remove("src-lock"); }
      else location.reload();
    });
    root.classList.add("src-lock");
    document.body.appendChild(o);
  }

  /* ---------- оболочка для чужого дневника ---------- */
  function press(id) { var b = document.getElementById(id); if (b) b.click(); }
  function shell(k) {
    var r = el("div"); r.id = "extRoot";
    r.innerHTML = '<iframe id="extFrame" title="' + SRC[k].name + '" src="' + SRC[k].url + '" allow="clipboard-write; fullscreen"></iframe>' +
      '<nav id="extNav" aria-label="Разделы">' +
      '<button type="button" data-a="diary" class="on"><svg viewBox="0 0 24 24"><rect x="4" y="5" width="16" height="15" rx="3"/><path d="M4 10h16M9 3v4M15 3v4"/></svg><span>Дневник</span></button>' +
      '<button type="button" data-a="mat"><svg viewBox="0 0 24 24"><path d="M5 4h10a3 3 0 0 1 3 3v13H8a3 3 0 0 1-3-3z"/><path d="M5 17a3 3 0 0 1 3-3h10"/></svg><span>Материалы</span></button>' +
      '<button type="button" data-a="set"><svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="3"/><path d="M19 12a7 7 0 0 0-.1-1.2l2-1.5-2-3.5-2.3 1a7 7 0 0 0-2-1.2L14 3h-4l-.6 2.6a7 7 0 0 0-2 1.2l-2.3-1-2 3.5 2 1.5A7 7 0 0 0 5 12c0 .4 0 .8.1 1.2l-2 1.5 2 3.5 2.3-1a7 7 0 0 0 2 1.2L10 21h4l.6-2.6a7 7 0 0 0 2-1.2l2.3 1 2-3.5-2-1.5c.1-.4.1-.8.1-1.2z"/></svg><span>Настройки</span></button></nav>';
    r.addEventListener("click", function (e) {
      var b = e.target.closest && e.target.closest("#extNav button"); if (!b) return;
      var a = b.dataset.a;
      if (a === "mat") press("codesTile");
      else if (a === "set") press("stTile");
    });
    document.body.appendChild(r);
  }
  /* мой код сам открывает «Материалы» и «Настройки» из меню; в режиме чужого дневника входим тихим гостем, чтобы эти части работали */
  function quietGuest() {
    var tries = 0;
    (function t() {
      tries++;
      try {
        if (!me) { me = "Гость"; isGuest = true; isHead = false; isTempHead = false; root.classList.add("guest"); show(); }
        return;
      } catch (e) {}
      if (tries < 150) setTimeout(t, 100);
    })();
  }

  var s = root.dataset.src;
  if (s === "vanya" || s === "roma") {
    ready(function () { shell(s); });
    window.addEventListener("load", function () { setTimeout(quietGuest, 600); });
  } else if (s === "ask") {
    ready(chooser);
  }
})();
