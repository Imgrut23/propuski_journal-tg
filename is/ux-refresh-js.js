// ── uxRefreshJs ──
(function() {
  "use strict";
  var $ = function(i) {
    return document.getElementById(i);
  };
  function place() {
    try {
      var U = $("user-view"), A = $("app"), s = $("secTip"), p = $("payBox"), J = $("jrCard");
      if (!U || !A) return;
      var H = $("uHead");
      if (H && J && H.parentNode === U && J.parentNode === U && H.nextElementSibling !== J) U.insertBefore(J, H.nextSibling);
      var inUser = !U.classList.contains("hidden") && U.offsetParent !== null && J && !J.classList.contains("hidden") && !J.classList.contains("tabhide");
      var M = $("mark-card"), base = J; /* плашка безопасности сразу под шапкой, а не в самом низу под докой */
      if (inUser) {
        if (s && (s.parentNode !== U || s.previousElementSibling !== base)) U.insertBefore(s, base.nextSibling);
        if (p && (p.parentNode !== U || p.previousElementSibling !== (s || base))) U.insertBefore(p, (s || base).nextSibling);
      } else {
        [s, p].forEach(function(e) {
          if (e && e.parentNode !== A) A.insertBefore(e, U);
        });
      }
      if (!inUser && s && p && s.nextElementSibling !== p && s.parentNode === A) A.insertBefore(s, p);
    } catch (e) {
    }
  }
  setInterval(function() {
    if (!document.hidden) place();
  }, 600);
  ["applyTab", "render"].forEach(function(n) {
    var f = window[n];
    if (typeof f !== "function") return;
    window[n] = function() {
      var r = f.apply(this, arguments);
      setTimeout(place, 0);
      return r;
    };
  });
  setTimeout(place, 300);
  setTimeout(place, 1500);
})();
