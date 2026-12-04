// ── ntfStackJs ──
(function() {
  "use strict";
  var d = document, root = d.documentElement;
  function $(i) {
    return d.getElementById(i);
  }
  var st = $("ntfStack");
  if (!st) {
    st = d.createElement("div");
    st.id = "ntfStack";
    st.setAttribute("aria-live", "polite");
    d.body.appendChild(st);
  }
  var np = $("netPill");
  if (np && np.parentNode !== st) st.insertBefore(np, st.firstChild);
  var MAX = 3, TTL = 2600;
  function live() {
    return Array.prototype.slice.call(st.querySelectorAll(".ntf:not(.out)"));
  }
  function dismiss(el) {
    if (!el || el._gone) return;
    el._gone = true;
    clearTimeout(el._t);
    el.classList.add("out");
    setTimeout(function() {
      if (el.parentNode) el.parentNode.removeChild(el);
    }, 260);
  }
  function arm(el) {
    clearTimeout(el._t);
    el._t = setTimeout(function() {
      dismiss(el);
    }, TTL);
  }
  window.hzToast = function(msg) {
    msg = String(msg == null ? "" : msg);
    if (!msg) return;
    var same = live().filter(function(e) {
      return e.textContent === msg;
    })[0];
    if (same) {
      arm(same);
      same.classList.remove("bump");
      void same.offsetWidth;
      same.classList.add("bump");
      return;
    }
    var el = d.createElement("div");
    el.className = "ntf";
    el.setAttribute("role", "status");
    el.textContent = msg;
    el.addEventListener("click", function() {
      dismiss(el);
    });
    st.appendChild(el);
    arm(el);
    var l = live();
    while (l.length > MAX) dismiss(l.shift());
  };
  function lift() {
    var ib = $("instBar"), h = 0;
    if (ib && ib.classList.contains("show")) {
      var b = ib.firstElementChild || ib;
      h = Math.round(b.getBoundingClientRect().height) + 20;
    }
    root.style.setProperty("--ntf-ib", h + "px");
  }
  lift();
  setInterval(lift, 1000);
  addEventListener("resize", lift);
})();
