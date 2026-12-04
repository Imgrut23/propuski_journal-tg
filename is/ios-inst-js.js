// ── iosInstJs ──
(function() {
  "use strict";
  var el = null;
  window.__iosInstall = function() {
    if (!el) {
      var ua = navigator.userAgent, pad = /iPad/.test(ua) || navigator.platform === "MacIntel" && navigator.maxTouchPoints > 1, chrome = /CriOS|FxiOS|EdgiOS/.test(ua);
      var where = pad ? "\u0432\u0432\u0435\u0440\u0445\u0443 \u0441\u043F\u0440\u0430\u0432\u0430" : chrome ? "\u0432\u0432\u0435\u0440\u0445\u0443 \u0441\u043F\u0440\u0430\u0432\u0430 (\u0432 Chrome) \u0438\u043B\u0438 \u0432 \u043C\u0435\u043D\u044E \xAB\xB7\xB7\xB7\xBB" : "\u0432\u043D\u0438\u0437\u0443 \u043F\u043E \u0446\u0435\u043D\u0442\u0440\u0443";
      el = document.createElement("div");
      el.id = "iosInst";
      el.setAttribute("role", "dialog");
      el.setAttribute("aria-modal", "true");
      el.setAttribute("aria-label", "\u0423\u0441\u0442\u0430\u043D\u043E\u0432\u043A\u0430 \u043D\u0430 iPhone");
      el.innerHTML = '<div class="ii"><h3>\u0423\u0441\u0442\u0430\u043D\u043E\u0432\u043A\u0430 \u043D\u0430 iPhone</h3><p class="ii-s">\u041E\u0442\u043A\u0440\u043E\u0435\u0442\u0441\u044F \u043A\u0430\u043A \u043E\u0431\u044B\u0447\u043D\u043E\u0435 \u043F\u0440\u0438\u043B\u043E\u0436\u0435\u043D\u0438\u0435, \u0431\u0435\u0437 \u0430\u0434\u0440\u0435\u0441\u043D\u043E\u0439 \u0441\u0442\u0440\u043E\u043A\u0438</p><ol><li><i>1</i><span>\u041D\u0430\u0436\u043C\u0438\u0442\u0435 \xAB\u041F\u043E\u0434\u0435\u043B\u0438\u0442\u044C\u0441\u044F\xBB \u2B06\uFE0F \u2014 ' + where + "</span></li><li><i>2</i><span>\u041F\u0440\u043E\u043A\u0440\u0443\u0442\u0438\u0442\u0435 \u0441\u043F\u0438\u0441\u043E\u043A \u0438 \u0432\u044B\u0431\u0435\u0440\u0438\u0442\u0435 <b>\xAB\u041D\u0430 \u044D\u043A\u0440\u0430\u043D \u201C\u0414\u043E\u043C\u043E\u0439\u201D\xBB</b> (\u0435\u0441\u043B\u0438 \u043D\u0435 \u0432\u0438\u0434\u043D\u043E, \u043D\u0430\u0436\u043C\u0438\u0442\u0435 \xAB\u0415\u0449\u0451\xBB)</span></li><li><i>3</i><span>\u041D\u0430\u0436\u043C\u0438\u0442\u0435 <b>\xAB\u0414\u043E\u0431\u0430\u0432\u0438\u0442\u044C\xBB</b> \u2014 \u0438\u043A\u043E\u043D\u043A\u0430 \u043F\u043E\u044F\u0432\u0438\u0442\u0441\u044F \u043D\u0430 \u0433\u043B\u0430\u0432\u043D\u043E\u043C \u044D\u043A\u0440\u0430\u043D\u0435</span></li></ol>" + (pad || chrome ? "" : '<div class="ii-arr" aria-hidden="true">\u2B07\uFE0F</div>') + '<button type="button" class="main ii-ok">\u041F\u043E\u043D\u044F\u0442\u043D\u043E</button></div>';
      document.body.appendChild(el);
      var close = function() {
        el.classList.remove("show");
      };
      el.querySelector(".ii-ok").onclick = close;
      el.addEventListener("click", function(e) {
        if (e.target === el) close();
      });
      document.addEventListener("keydown", function(e) {
        e.key === "Escape" && close();
      });
    }
    requestAnimationFrame(function() {
      el.classList.add("show");
    });
  };
})();
