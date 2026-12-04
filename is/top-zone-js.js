// ── topZoneJs ──
(function() {
  function $(i) {
    return document.getElementById(i);
  }
  function build() {
    if ($("topZone")) return true;
    var m = $("menuFab"), d = $("diaryMini"), c = $("calMini"), b = $("bulkMini");
    if (!m || !d) return false;
    var z = document.createElement("div");
    z.id = "topZone";
    var r = document.createElement("div");
    r.className = "tz-row";
    var t = document.createElement("button");
    t.type = "button";
    t.id = "tzToggle";
    t.setAttribute("aria-label", "\u0415\u0449\u0451 \u043A\u043D\u043E\u043F\u043A\u0438");
    t.setAttribute("aria-expanded", "false");
    var more = document.createElement("div");
    more.id = "tzMore";
    r.appendChild(t);
    [c, b, m].forEach(function(e) {
      e && more.appendChild(e);
    });
    more.addEventListener("click", function() {
      setTimeout(function() {
        z.classList.remove("open");
        t.setAttribute("aria-expanded", "false");
      }, 150);
    });
    r.appendChild(more);
    z.appendChild(r);
    document.body.appendChild(z);
    t.addEventListener("click", function(e) {
      e.stopPropagation();
      var o = z.classList.toggle("open");
      t.setAttribute("aria-expanded", o ? "true" : "false");
    });
    document.addEventListener("click", function(e) {
      if (z.classList.contains("open") && !z.contains(e.target)) {
        z.classList.remove("open");
        t.setAttribute("aria-expanded", "false");
      }
    });
    return true;
  }
  if (!build()) {
    var n = 0, iv = setInterval(function() {
      if (build() || ++n > 40) clearInterval(iv);
    }, 250);
  }
})();
