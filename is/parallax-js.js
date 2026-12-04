// ── parallaxJs ──
(function() {
  "use strict";
  if (matchMedia("(prefers-reduced-motion:reduce)").matches) return;
  try {
    if (localStorage.getItem("fx:parallax") !== "1") return;
  } catch (e) {
    return;
  }
  var l = document.querySelector(".bg");
  if (!l || !("DeviceOrientationEvent" in window)) return;
  var m = 0, f = 0, o = 0, a = 0, i = null, r = null, h = false, c = 0, L = false;
  function b(e) {
    return Math.max(-1, Math.min(1, e));
  }
  function g(e) {
    if (!(e.gamma == null || e.beta == null)) {
      L = true;
      var u = screen.orientation && screen.orientation.angle || 0, s = e.gamma, d = e.beta, t, n;
      u === 90 ? (t = d, n = -s) : u === 270 || u === -90 ? (t = -d, n = s) : u === 180 ? (t = -s, n = -d) : (t = s, n = d), i === null && (i = t, r = n), i += (t - i) * 0.015, r += (n - r) * 0.015, m = b((t - i) / 20), f = b((n - r) / 20), c || (c = requestAnimationFrame(p));
    }
  }
  function p() {
    c = 0, o += (m - o) * 0.12, a += (f - a) * 0.12, l.style.setProperty("--gx", o.toFixed(3)), l.style.setProperty("--gy", a.toFixed(3)), (Math.abs(m - o) > 2e-3 || Math.abs(f - a) > 2e-3) && (c = requestAnimationFrame(p));
  }
  function E() {
    h || (h = true, addEventListener("deviceorientation", g, true), addEventListener("deviceorientationabsolute", g, true));
  }
  var q = window.DeviceOrientationEvent;
  if (typeof q.requestPermission == "function") {
    var v = false, y = function() {
      v || (v = true, q.requestPermission().then(function(e) {
        e === "granted" && E();
      }).catch(function() {
        v = false;
      }));
    };
    document.addEventListener("click", y, { once: true, capture: true }), document.addEventListener("touchend", y, { once: true, capture: true });
  } else E();
  document.addEventListener("visibilitychange", function() {
    i = null, r = null;
  });
})();
