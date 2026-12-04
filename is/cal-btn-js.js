// ── calBtnJs ──
(function() {
  "use strict";
  var e = function(t) {
    return document.getElementById(t);
  }, c = e("calU"), n = e("calSheet"), a = e("calMini"), i = e("calScrim"), r = e("calSlot");
  if (!c || !n || !a) return;
  c.removeAttribute("data-t"), c.classList.remove("card"), r.appendChild(c);
  function s(t) {
    if (n.classList.toggle("open", t), i.classList.toggle("open", t), n.setAttribute("aria-hidden", t ? "false" : "true"), a.setAttribute("aria-pressed", t ? "true" : "false"), document.documentElement.classList.toggle("cal-open", t), t) try {
      renderCal();
    } catch {
    }
  }
  function l() {
    var t = !!(me && !isGuest && (tab === "me" || tab === "self") && !schedOn);
    a.classList.toggle("cal-hide", !t), !t && n.classList.contains("open") && s(false);
  }
  a.onclick = function() {
    var t = e("menuFab");
    e("sheet") && e("sheet").classList.contains("open") && t && t.click();
    var o = e("bulkCard");
    o && o.classList.contains("open") && e("bulkClose") && e("bulkClose").click(), s(!n.classList.contains("open"));
  }, i.onclick = function() {
    s(false);
  }, e("calClose").onclick = function() {
    s(false);
  }, e("menuFab").addEventListener("click", function() {
    n.classList.contains("open") && s(false);
  }), document.addEventListener("keydown", function(t) {
    t.key === "Escape" && s(false);
  });
  var u = window.applyTab;
  window.applyTab = function() {
    var t = u.apply(this, arguments);
    try {
      l();
    } catch {
    }
    return t;
  };
  var d = window.syncSched;
  window.syncSched = function() {
    var t = d.apply(this, arguments);
    try {
      l();
    } catch {
    }
    return t;
  };
})();
