// ── dockMenuJs ──
(function() {
  function $(i) {
    return document.getElementById(i);
  }
  function build() {
    var nav = $("bnav"), fab = $("menuFab");
    if (!nav || !fab) return false;
    if ($("dockMenu")) return true;
    var b = document.createElement("button");
    b.type = "button";
    b.id = "dockMenu";
    b.setAttribute("aria-label", "\u041C\u0435\u043D\u044E");
    b.setAttribute("aria-expanded", "false");
    b.innerHTML = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" aria-hidden="true"><path d="M4 7h16M4 12h16M4 17h16"/></svg>';
    b.addEventListener("click", function(e) {
      e.stopPropagation();
      fab.click();
    });
    nav.insertAdjacentElement("afterend", b);
    function sync() {
      var o = fab.classList.contains("open");
      b.classList.toggle("open", o);
      b.setAttribute("aria-expanded", o ? "true" : "false");
    }
    new MutationObserver(sync).observe(fab, { attributes: true, attributeFilter: ["class"] });
    sync();
    function vis() {
      var cs = getComputedStyle(nav), app2 = $("app");
      var hide = cs.display === "none" || app2 && app2.classList.contains("hidden");
      document.documentElement.classList.toggle("dock-hide", !!hide);
    }
    new MutationObserver(vis).observe(document.documentElement, { attributes: true, attributeFilter: ["class"] });
    var app = $("app");
    app && new MutationObserver(vis).observe(app, { attributes: true, attributeFilter: ["class"] });
    vis();
    setInterval(vis, 1e3);
    return true;
  }
  if (!build()) {
    var n = 0, iv = setInterval(function() {
      if (build() || ++n > 60) clearInterval(iv);
    }, 250);
  }
})();
