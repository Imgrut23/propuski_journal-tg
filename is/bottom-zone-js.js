// ── bottomZoneJs ──
(function() {
  "use strict";
  var de = document.documentElement, S = 50, t = 0;
  function place() {
    try {
      var d = document.getElementById("diaryMini");
      if (!d) return;
      var r = d.getBoundingClientRect();
      if (!r.width || !r.height) return;
      var right = Math.max(6, innerWidth - r.right + (r.width - S) / 2) + "px", bottom = innerHeight - r.top + 10 + "px";
      if (de.style.getPropertyValue("--tzR") !== right) de.style.setProperty("--tzR", right);
      if (de.style.getPropertyValue("--tzB") !== bottom) de.style.setProperty("--tzB", bottom);
    } catch (e) {
    }
  }
  function later() {
    clearTimeout(t);
    t = setTimeout(place, 120);
  }
  addEventListener("resize", later);
  addEventListener("orientationchange", function() {
    setTimeout(place, 300);
  });
  if (window.visualViewport) visualViewport.addEventListener("resize", later);
  function sync() {
    var m = document.getElementById("menuFab");
    if (m) de.classList.toggle("zb-menu", m.classList.contains("open"));
  }
  var iv = setInterval(function() {
    var m = document.getElementById("menuFab"), d = document.getElementById("diaryMini");
    if (!m || !d) return;
    clearInterval(iv);
    if (window.MutationObserver) new MutationObserver(sync).observe(m, { attributes: true, attributeFilter: ["class"] });
    if (window.ResizeObserver) {
      var ro = new ResizeObserver(later);
      ro.observe(d);
      var b = document.getElementById("bnav");
      b && ro.observe(b);
    }
    sync();
    place();
  }, 250);
  setTimeout(place, 500);
  setTimeout(place, 1600);
})();
