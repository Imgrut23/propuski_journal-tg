// ── hz120Js ──
(function() {
  "use strict";
  const l = (t) => document.getElementById(t), u = matchMedia("(prefers-reduced-motion:reduce)").matches;
  (function() {
    let t = 0, e = 0, n = 0;
    function s(o) {
      if (e && (n += o - e, t++), e = o, t < 45) return requestAnimationFrame(s);
      const a = Math.round(1e3 / (n / t));
      document.documentElement.classList.toggle("hz120", a >= 90), document.documentElement.dataset.hz = a;
    }
    requestAnimationFrame(s);
  })();
  const r = document.createElement("div");
  r.id = "hzToast", r.setAttribute("role", "status"), document.body.appendChild(r);
  let f;
  window.hzToast = function(t) {
    r.textContent = t, r.classList.add("on"), clearTimeout(f), f = setTimeout(() => r.classList.remove("on"), 2200);
  };
  const m = (t) => {
    try {
      navigator.vibrate && navigator.vibrate(t);
    } catch {
    }
  };
  document.addEventListener("click", (t) => {
    const e = t.target.closest && t.target.closest("button");
    !e || e.disabled || (e.matches(".chip,.tile,.day-tab,#bnav button,.q-vote") && m(6), (e.id === "msave" || e.matches(".main[data-bk]") || e.id === "rcYes" || e.id === "rcNo") && m(12));
  }, true);
  const v = l("msave");
  v && v.addEventListener("click", () => setTimeout(() => hzToast("\u041E\u0442\u043C\u0435\u0442\u043A\u0430 \u0441\u043E\u0445\u0440\u0430\u043D\u0435\u043D\u0430 \u2713"), 150));
  const h = window.goTab;
  typeof h == "function" && false;
  const p = l("schedule");
  p && new MutationObserver(() => {
    p.querySelectorAll(".lesson-card").forEach((t, e) => t.style.setProperty("--i", Math.min(e, 8)));
  }).observe(p, { childList: true, subtree: true });
  const c = l("rcBar");
  c && new MutationObserver(() => {
    const t = parseFloat(c.style.width);
    isNaN(t) || c.style.setProperty("--p", t / 100);
  }).observe(c, { attributes: true, attributeFilter: ["style"] }), (function() {
    if (u) return;
    const t = document.createElement("div");
    t.id = "hzPtr", t.innerHTML = "<span>\u21BB</span>", document.body.appendChild(t);
    let e = 0, n = 0, s = false, o = false;
    const a = 70;
    addEventListener("touchstart", (i) => {
      o || scrollY > 0 || i.touches.length !== 1 || (window.__inOverlay && window.__inOverlay(i.target)) || i.target.closest("input,select,textarea,#bnav,.sheet,.floatBox,.rc,.scroll") || (e = i.touches[0].clientY, s = true, n = 0);
    }, { passive: true }), addEventListener("touchmove", (i) => {
      if (!s) return;
      if (n = Math.max(0, i.touches[0].clientY - e), n <= 0 && scrollY > 0) {
        s = false;
        return;
      }
      const d = Math.min(1, n / a), y = -70 + Math.min(n * 0.55, a + 10);
      t.style.transform = "translate3d(0," + y + "px,0) rotate(" + n * 3 + "deg)", t.style.opacity = d;
    }, { passive: true }), addEventListener("touchend", async () => {
      if (s) {
        if (s = false, t.style.transition = "transform .4s var(--spring),opacity .2s", n >= a && typeof pull == "function" && me) {
          o = true, t.classList.add("spin"), t.style.transform = "translate3d(0," + (a - 30) + "px,0)", t.style.opacity = 1, m(10);
          try {
            await pull(), render(), window._dvPaint && window._dvPaint(), hzToast("\u041E\u0431\u043D\u043E\u0432\u043B\u0435\u043D\u043E \u2713");
          } catch {
            hzToast("\u041D\u0435\u0442 \u0441\u0432\u044F\u0437\u0438");
          }
          o = false, t.classList.remove("spin");
        }
        t.style.transform = "translate3d(0,-70px,0)", t.style.opacity = 0, setTimeout(() => {
          t.style.transition = "";
        }, 450);
      }
    }, { passive: true });
  })(), window.hzCount = function(t, e, n) {
    if (u) {
      t.textContent = e;
      return;
    }
    const s = parseFloat(t.textContent) || 0, o = performance.now();
    (function a(i) {
      const d = Math.min(1, (i - o) / (n || 500)), y = 1 - Math.pow(1 - d, 3);
      t.textContent = Math.round(s + (e - s) * y), d < 1 && requestAnimationFrame(a);
    })(o);
  };
})();
