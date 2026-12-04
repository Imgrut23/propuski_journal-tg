// ── qCopyJs ──
(function() {
  function i(o) {
    return navigator.clipboard && window.isSecureContext ? navigator.clipboard.writeText(o) : new Promise(function(e, n) {
      var t = document.createElement("textarea");
      t.value = o, t.setAttribute("readonly", ""), t.style.cssText = "position:fixed;top:0;left:0;opacity:0", document.body.appendChild(t), t.select();
      try {
        document.execCommand("copy") ? e() : n();
      } catch (c) {
        n(c);
      }
      t.remove();
    });
  }
  document.addEventListener("click", function(o) {
    var e = o.target.closest && o.target.closest(".q-copy");
    if (e) {
      o.stopPropagation();
      var n = e.closest(".seminar-q-item"), t = (n && n.querySelector(".q-text") || {}).textContent;
      t && (t = t.trim() + `

\u041E\u0442\u0432\u0435\u0442\u044C \u0432 \u0441\u043E\u043E\u0442\u0432\u0435\u0442\u0441\u0442\u0432\u0438\u0438 \u0441 \u0437\u0430\u043A\u043E\u043D\u043E\u0434\u0430\u0442\u0435\u043B\u044C\u0441\u0442\u0432\u043E\u043C \u0420\u0435\u0441\u043F\u0443\u0431\u043B\u0438\u043A\u0438 \u0411\u0435\u043B\u0430\u0440\u0443\u0441\u044C (\u0441 \u0443\u0447\u0451\u0442\u043E\u043C \u043F\u0440\u0438\u043C\u0435\u043D\u0438\u043C\u044B\u0445 \u043A\u043E\u0434\u0435\u043A\u0441\u043E\u0432), \u0438\u0441\u043F\u043E\u043B\u044C\u0437\u0443\u0439 \u0430\u043A\u0442\u0443\u0430\u043B\u044C\u043D\u0443\u044E \u043D\u0430 \u0441\u0435\u0433\u043E\u0434\u043D\u044F\u0448\u043D\u0438\u0439 \u0434\u0435\u043D\u044C \u0440\u0435\u0434\u0430\u043A\u0446\u0438\u044E \u0438 \u0443\u043A\u0430\u0436\u0438 \u0441\u0442\u0430\u0442\u044C\u0438.`, i(t).then(function() {
        e.textContent = "\u2713", e.classList.add("ok"), window.hzToast && hzToast("\u0412\u043E\u043F\u0440\u043E\u0441 \u0441\u043A\u043E\u043F\u0438\u0440\u043E\u0432\u0430\u043D"), setTimeout(function() {
          e.textContent = "\u29C9", e.classList.remove("ok");
        }, 1400);
      }).catch(function() {
        window.hzToast && hzToast("\u041D\u0435 \u0443\u0434\u0430\u043B\u043E\u0441\u044C \u0441\u043A\u043E\u043F\u0438\u0440\u043E\u0432\u0430\u0442\u044C");
      }));
    }
  }, true);
})();
