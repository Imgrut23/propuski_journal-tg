// ── girlJs ──
(function() {
  var o = document.documentElement, l = "absence:girlPrev", c = "absence:girlAuto", u = "absence:boyAuto", m = null, y = /^(никита|илья|фома|лука|кузьма|савва|данила|гоша|миша|саша|женя|валя)$/i;
  function g(t) {
    var e = String(t || "").trim().split(/\s+/), n = (e[1] || "").toLowerCase();
    return !!n && /[ая]$/.test(n) && !y.test(n);
  }
  function p() {
    try {
      return !!(typeof isGuest < "u" && isGuest);
    } catch {
      return false;
    }
  }
  function i(t, e) {
    try {
      if (e === void 0) return localStorage.getItem(t);
      e === null ? localStorage.removeItem(t) : localStorage.setItem(t, e);
    } catch {
      return null;
    }
  }
  function v() {
    var t = document.getElementById("theme-color-meta");
    if (!(!t || !o.classList.contains("girl") && !o.classList.contains("boy")) && o.classList.contains("girl")) {
      var e = o.getAttribute("data-theme") === "dark" ? "#1b1019" : "#fff4f8";
      t.getAttribute("content") !== e && t.setAttribute("content", e);
    } else if (t && o.classList.contains("boy")) {
      var n = o.getAttribute("data-theme") === "dark" ? "#0b0e13" : "#eceff3";
      t.getAttribute("content") !== n && t.setAttribute("content", n);
    }
  }
  function a() {
    var t = i(l);
    o.classList.toggle("girl", t !== null ? t === "1" : i(c) === "1"), o.classList.toggle("boy", t !== null ? t === "m" : i(u) === "1"), v();
  }
  var d = document.getElementById("theme-color-meta");
  d && new MutationObserver(v).observe(d, { attributes: true, attributeFilter: ["content"] }), setInterval(function() {
    if (!document.hidden) {
      var t = "";
      try {
        t = typeof me < "u" && me ? me : "";
      } catch {
      }
      t !== m && (m = t, i(c, g(t) ? "1" : "0"), i(u, t && !g(t) && !p() ? "1" : "0"), a());
    }
  }, 1500);
  function s() {
    var t = document.getElementById("svcBody");
    if (!(!t || document.getElementById("girlPrev"))) {
      var e = document.createElement("div");
      e.id = "girlPrev", e.className = "svc-g", e.style.cssText = "margin-bottom:12px";
      var n = i(l);
      e.innerHTML = '<h2 style="margin:0 0 6px;color:var(--acc)">\u0422\u0435\u043C\u0430 \u043E\u0444\u043E\u0440\u043C\u043B\u0435\u043D\u0438\u044F</h2><p class="mute" style="margin:0 0 8px;font-size:12.5px">\u0416\u0435\u043D\u0441\u043A\u0430\u044F \u0438 \u043C\u0443\u0436\u0441\u043A\u0430\u044F \u0442\u0435\u043C\u044B \u0432\u043A\u043B\u044E\u0447\u0430\u044E\u0442\u0441\u044F \u0441\u0430\u043C\u0438 \u043F\u043E \u0438\u043C\u0435\u043D\u0438. \u0417\u0434\u0435\u0441\u044C \u043C\u043E\u0436\u043D\u043E \u0432\u044B\u0431\u0440\u0430\u0442\u044C \u0432\u0440\u0443\u0447\u043D\u0443\u044E.</p><select id="girlSel"><option value="">\u0410\u0432\u0442\u043E (\u043F\u043E \u0438\u043C\u0435\u043D\u0438)</option><option value="1">\u0416\u0435\u043D\u0441\u043A\u0430\u044F \u0442\u0435\u043C\u0430</option><option value="m">\u041C\u0443\u0436\u0441\u043A\u0430\u044F \u0442\u0435\u043C\u0430</option><option value="0">\u041E\u0431\u044B\u0447\u043D\u0430\u044F \u0442\u0435\u043C\u0430</option></select>', t.insertBefore(e, t.firstChild);
      var r = e.querySelector("select");
      r.value = n === null ? "" : n, r.onchange = function() {
        i(l, r.value === "" ? null : r.value), a();
      };
    }
  }
  var f = document.getElementById("svcBody");
  f && new MutationObserver(s).observe(f, { childList: true });
  var b = document.getElementById("svcBtn");
  b && b.addEventListener("click", function() {
    setTimeout(s, 0), setTimeout(s, 300);
  }), a();
})();
