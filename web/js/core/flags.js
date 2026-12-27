// Классы на <html> вместо дорогих селекторов html:has(...).
(function () {
  "use strict";
  var root = document.documentElement;
  var flags = [["app", "hidden", true, "f-apphid"], ["topZone", "open", true, "f-tz"], ["splash", "out", false, "f-splash"]];
  var seen = new WeakSet();
  var attr = new MutationObserver(sync);
  function sync() {
    flags.forEach(function (f) {
      var el = document.getElementById(f[0]);
      if (el && !seen.has(el)) { seen.add(el); attr.observe(el, { attributes: true, attributeFilter: ["class"] }); }
      root.classList.toggle(f[3], !!el && el.classList.contains(f[1]) === f[2]);
    });
  }
  new MutationObserver(sync).observe(document.body, { childList: true });
  sync();
})();
