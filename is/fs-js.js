// ── fsJs ──
(function() {
  "use strict";
  var c = function(e) {
    return document.getElementById(e);
  }, s = document.documentElement;
  function g(e) {
    try {
      return localStorage.getItem(e);
    } catch {
      return null;
    }
  }
  var d = { "320x568@2": "iPhone SE 1 / 5s", "375x667@2": "iPhone 6/7/8/SE 2-3", "414x736@3": "iPhone Plus (6-8)", "375x812@3": "iPhone X/XS/11 Pro/12-13 mini", "414x896@2": "iPhone XR/11", "414x896@3": "iPhone XS Max/11 Pro Max", "390x844@3": "iPhone 12/13/14", "428x926@3": "iPhone 12-14 Pro Max / 14 Plus", "393x852@3": "iPhone 14 Pro/15/16", "430x932@3": "iPhone 14 Pro Max/15 Plus/15 Pro Max/16 Plus", "402x874@3": "iPhone 16 Pro", "440x956@3": "iPhone 16 Pro Max" };
  function h() {
    var e = navigator.userAgent || "";
    if (/iPhone/.test(e)) {
      var t = Math.min(screen.width, screen.height), n = Math.max(screen.width, screen.height);
      return d[t + "x" + n + "@" + Math.round(devicePixelRatio)] || "iPhone";
    }
    if (/iPad/.test(e)) return "iPad";
    var r = e.match(/Android[^;]*;\s*([^;)]+?)(?:\s+Build|\))/), i = r && r[1].trim();
    return i && i !== "K" && !/^Android/i.test(i) ? i : /Android/.test(e) ? "Android" : /Windows|Macintosh|Linux|CrOS/.test(e) ? "\u043A\u043E\u043C\u043F\u044C\u044E\u0442\u0435\u0440" : "";
  }
  window.__devModel = h();
  function f(e) {
    var t = document.createElement("div");
    t.style.cssText = "position:fixed;visibility:hidden;pointer-events:none;padding-" + e + ":env(safe-area-inset-" + e + ",0px)", document.body.appendChild(t);
    var n = parseFloat(getComputedStyle(t)["padding" + e.charAt(0).toUpperCase() + e.slice(1)]) || 0;
    return t.remove(), n;
  }
  function o() {
    var e = f("top") > 24;
    s.classList.toggle("has-cutout", e);
    var t = c("login");
    if (t) {
      var n = c("devModel");
      if (!n) {
        var r = t.querySelector("h1");
        if (!r) return;
        n = document.createElement("p"), n.id = "devModel", n.className = "mute", n.style.cssText = "text-align:center;margin:-6px 0 12px", r.insertAdjacentElement("afterend", n);
      }
      n.textContent = "\u{1F4F1} " + (window.__devModel || "\u0443\u0441\u0442\u0440\u043E\u0439\u0441\u0442\u0432\u043E") + (e ? " \xB7 \u0432\u044B\u0440\u0435\u0437 \u0443\u0447\u0442\u0451\u043D" : "");
    }
  }
  var u = navigator.userAgentData;
  u && u.getHighEntropyValues && u.getHighEntropyValues(["model"]).then(function(e) {
    e && e.model && (window.__devModel = e.model), o();
  }).catch(function() {
  }), o(), addEventListener("resize", o), addEventListener("orientationchange", function() {
    setTimeout(o, 300);
  });
  function v(e) {
    try {
      fetch(sessUrl(e), { cache: "no-store" }).then(function(t) {
        return t.json();
      }).then(function(t) {
        if (t && t.dv === DEV) return fetch(sessUrl(e), { method: "DELETE", keepalive: true });
      }).catch(function() {
      });
    } catch {
    }
  }
  var a = c("logout");
  if (a) {
    var l = a.onclick;
    a.onclick = function(e) {
      var t, n;
      try {
        t = me, n = isGuest;
      } catch {
      }
      if (t && !n && e && e.isTrusted) try {
        logAct("\u0432\u044B\u0445\u043E\u0434", t, t);
      } catch {
      }
      var r = l && l.call(a, e);
      return t && !n && v(t), r;
    };
  }
  function m() {
    var e = window.Telegram && Telegram.WebApp;
    if (!e || !e.initData) return false;
    try {
      e.ready(), e.expand(), e.disableVerticalSwipes && e.disableVerticalSwipes();
      var t = function() {
        s.classList.toggle("tg-fs", !!e.isFullscreen);
      };
      t(), e.onEvent && (e.onEvent("fullscreenChanged", t), e.onEvent("safeAreaChanged", t), e.onEvent("contentSafeAreaChanged", t));
    } catch {
    }
    return true;
  }
})();
