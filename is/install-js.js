// ── installJs ──
(function() {
  "use strict";
  var a = "absence:inst:snooze", o = "absence:inst:never", d = 864e5;
  function r(t) {
    try {
      return localStorage.getItem(t);
    } catch {
      return null;
    }
  }
  function l(t, i) {
    try {
      localStorage.setItem(t, i);
    } catch {
    }
  }
  var s = navigator.userAgent, u = /iphone|ipad|ipod/i.test(s) || navigator.platform === "MacIntel" && navigator.maxTouchPoints > 1, b = u || /android/i.test(s);
  function f() {
    return matchMedia("(display-mode: standalone)").matches || navigator.standalone === true;
  }
  function v() {
    return !!(window.Telegram && Telegram.WebApp && Telegram.WebApp.initData);
  }
  function c() {
    return location.protocol === "file:" || f() || v() || r(o) === "1" || +r(a) > Date.now() ? false : !!window.__ip || b;
  }
  var e = document.createElement("div");
  e.id = "instBar", e.setAttribute("role", "dialog"), e.setAttribute("aria-label", "\u0423\u0441\u0442\u0430\u043D\u043E\u0432\u043A\u0430 \u043F\u0440\u0438\u043B\u043E\u0436\u0435\u043D\u0438\u044F"), e.setAttribute("aria-hidden", "true"), e.innerHTML = '<div class="ib"><div class="ib-top"><div class="ib-ic" aria-hidden="true">\u{1F4D2}</div><div class="ib-tt"><b>\u0423\u0441\u0442\u0430\u043D\u043E\u0432\u0438\u0442\u0435 \u0436\u0443\u0440\u043D\u0430\u043B \u043D\u0430 \u0442\u0435\u043B\u0435\u0444\u043E\u043D</b><span>\u041E\u0442\u043A\u0440\u043E\u0435\u0442\u0441\u044F \u043A\u0430\u043A \u043E\u0431\u044B\u0447\u043D\u043E\u0435 \u043F\u0440\u0438\u043B\u043E\u0436\u0435\u043D\u0438\u0435, \u0431\u0435\u0437 \u0431\u0440\u0430\u0443\u0437\u0435\u0440\u0430</span></div><button type="button" class="ib-x" aria-label="\u0417\u0430\u043A\u0440\u044B\u0442\u044C">\u2715</button></div><ul><li>\u26A1 \u0417\u0430\u043F\u0443\u0441\u043A \u043E\u0434\u043D\u0438\u043C \u0442\u0430\u043F\u043E\u043C \u0441 \u0433\u043B\u0430\u0432\u043D\u043E\u0433\u043E \u044D\u043A\u0440\u0430\u043D\u0430</li><li>\u{1F4F6} \u041E\u0442\u043C\u0435\u0442\u043A\u0438 \u0441\u043E\u0445\u0440\u0430\u043D\u044F\u044E\u0442\u0441\u044F \u0431\u0435\u0437 \u0438\u043D\u0442\u0435\u0440\u043D\u0435\u0442\u0430 \u0438 \u0441\u0430\u043C\u0438 \u0443\u0445\u043E\u0434\u044F\u0442 \u043D\u0430 \u0441\u0435\u0440\u0432\u0435\u0440, \u043A\u043E\u0433\u0434\u0430 \u0441\u0432\u044F\u0437\u044C \u0432\u0435\u0440\u043D\u0451\u0442\u0441\u044F</li></ul><div class="ib-how" id="ibHow"></div><div class="ib-acts"><button type="button" class="main ib-go">\u0423\u0441\u0442\u0430\u043D\u043E\u0432\u0438\u0442\u044C</button><button type="button" class="ib-later">\u041F\u043E\u0437\u0436\u0435</button></div><button type="button" class="ib-never">\u0411\u043E\u043B\u044C\u0448\u0435 \u043D\u0435 \u043F\u043E\u043A\u0430\u0437\u044B\u0432\u0430\u0442\u044C</button></div>', document.body.appendChild(e);
  function p() {
    c() && (e.classList.add("show"), e.setAttribute("aria-hidden", "false"));
  }
  function n(t, i) {
    e.classList.remove("show"), e.setAttribute("aria-hidden", "true"), i ? l(o, "1") : t && l(a, String(Date.now() + t * d));
  }
  e.querySelector(".ib-x").onclick = e.querySelector(".ib-later").onclick = function() {
    n(3);
  }, e.querySelector(".ib-never").onclick = function() {
    n(0, true);
  }, e.querySelector(".ib-go").onclick = function() {
    var t = document.getElementById("ibHow");
    if (window.__ip) {
      var i = document.querySelector(".inst");
      if (i) {
        i.click(), n(3);
        return;
      }
    }
    t.innerHTML = u ? "\u041D\u0430\u0436\u043C\u0438\u0442\u0435 <b>\xAB\u041F\u043E\u0434\u0435\u043B\u0438\u0442\u044C\u0441\u044F\xBB</b> \u2B06\uFE0F \u0432\u043D\u0438\u0437\u0443 Safari, \u0437\u0430\u0442\u0435\u043C <b>\xAB\u041D\u0430 \u044D\u043A\u0440\u0430\u043D \u201C\u0414\u043E\u043C\u043E\u0439\u201D\xBB</b> \u0438 <b>\xAB\u0414\u043E\u0431\u0430\u0432\u0438\u0442\u044C\xBB</b>." : "\u041E\u0442\u043A\u0440\u043E\u0439\u0442\u0435 \u043C\u0435\u043D\u044E \u0431\u0440\u0430\u0443\u0437\u0435\u0440\u0430 <b>\u22EE</b> \u0438 \u0432\u044B\u0431\u0435\u0440\u0438\u0442\u0435 <b>\xAB\u0423\u0441\u0442\u0430\u043D\u043E\u0432\u0438\u0442\u044C \u043F\u0440\u0438\u043B\u043E\u0436\u0435\u043D\u0438\u0435\xBB</b> \u0438\u043B\u0438 <b>\xAB\u0414\u043E\u0431\u0430\u0432\u0438\u0442\u044C \u043D\u0430 \u0433\u043B\u0430\u0432\u043D\u044B\u0439 \u044D\u043A\u0440\u0430\u043D\xBB</b>.", t.classList.add("show");
  }, addEventListener("appinstalled", function() {
    n(0, true);
  });
  function m() {
    var t = document.getElementById("hello");
    return !t || t.offsetParent === null && getComputedStyle(t).display === "none";
  }
  var g = 0;
  (function t() {
    c() && (m() || ++g > 60 ? setTimeout(p, 900) : setTimeout(t, 500));
  })();
})();
