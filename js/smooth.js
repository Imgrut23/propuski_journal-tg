/* Плавность по режимам: «Лайт» — мгновенно, «Средний» — мягкие переходы, «Полный» — пружина и каскад карточек.
   Анимируются только transform и opacity, поэтому кадры рисует видеокарта на частоте экрана. */
(function () {
  "use strict";
  var root = document.documentElement, mode = root.getAttribute("data-mode") || "full";
  var reduce = window.matchMedia ? matchMedia("(prefers-reduced-motion: reduce)") : null;
  if (mode === "lite" || !Element.prototype.animate) return;
  var full = mode === "full";
  var EASE = "cubic-bezier(.2,.8,.2,1)", SPRING = "cubic-bezier(.25,1.35,.45,1)";
  function off() { return !!(reduce && reduce.matches); }
  function weak() { return root.classList.contains("perf-low") || root.classList.contains("eco"); }
  function $(id) { return document.getElementById(id); }
  function shown(n) { return n && n.offsetParent !== null; }

  function slide(node, dir, dist, ms) {
    if (!node || off()) return;
    node.animate([{ opacity: 0, transform: "translate3d(" + dir * dist + "px,0,0)" }, { opacity: 1, transform: "translate3d(0,0,0)" }], { duration: ms, easing: EASE });
  }
  function cascade(box) {
    if (!full || !box || off() || weak()) return;
    var c = box.querySelectorAll(".lesson-card,.card,.srow");
    for (var i = 0; i < c.length && i < 8; i++)
      c[i].animate([{ opacity: 0, transform: "translate3d(0,22px,0) scale(.97)" }, { opacity: 1, transform: "none" }], { duration: 380, delay: i * 35, easing: SPRING, fill: "backwards" });
  }

  /* ── нижняя панель и разделы ── */
  function activeBtn() { var n = $("bnav"); return n && n.querySelector("button.on"); }
  function index(b) { return b ? Array.prototype.indexOf.call(b.parentNode.children, b) : 0; }
  var go = window.goTab;
  if (typeof go === "function") window.goTab = function () {
    var a = activeBtn(), ra = a && a.getBoundingClientRect(), ia = index(a), ta = a && a.dataset.tab;
    var res = go.apply(this, arguments);
    var b = activeBtn();
    if (!b || b.dataset.tab === ta || off()) return res;
    var rb = b.getBoundingClientRect(), dir = index(b) > ia ? 1 : -1;
    if (ra && rb.width) {
      try {
        b.animate([{ transform: "translate3d(" + (ra.left - rb.left) + "px,0,0)" }, { transform: "translate3d(0,0,0)" }], { duration: full ? 380 : 220, easing: full ? SPRING : EASE, pseudoElement: "::before" });
      } catch (e) {}
      var ic = b.querySelector("svg");
      if (full && ic) ic.animate([{ transform: "scale(.7)" }, { transform: "scale(1)" }], { duration: 380, easing: SPRING });
    }
    ["schedView", "user-view", "head"].forEach(function (id) {
      var v = $(id); if (!shown(v)) return;
      slide(v, dir, full ? 44 : 22, full ? 260 : 180);
      cascade(v.querySelector(".panel.active") || v);
    });
    return res;
  };

  /* ── дни в дневнике (нажатие и свайп) ── */
  var view = $("schedView"), last = null, shownKey = "", shownAt = 0;
  function order(p) { return p && p.parentNode ? Array.prototype.indexOf.call(p.parentNode.children, p) : 0; }
  if (view && window.MutationObserver) {
    new MutationObserver(function () {
      var p = view.querySelector(".panel.active");
      if (!p || p === last) return;
      var prev = last; last = p;
      if (!prev || !shown(p)) return;
      /* тот же день перерисовался сразу после показа — второй раз не анимируем (иначе моргает) */
      var key = p.className, now = Date.now(), again = key === shownKey && now - shownAt < 800;
      shownKey = key; shownAt = now;
      if (again) return;
      var dir = prev.isConnected && prev.parentNode === p.parentNode && order(p) < order(prev) ? -1 : 1;
      if (window.ANIM) { ANIM.day(p, dir); ANIM.cards(p); return; }
      slide(p, dir, full ? 56 : 28, full ? 260 : 180);
      cascade(p);
    }).observe(view, { subtree: true, childList: true, attributes: true, attributeFilter: ["class"] });
    last = view.querySelector(".panel.active");
  }
})();
