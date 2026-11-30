/* Шторки и окна: страница под ними не листается и не обновляется.
   • свайп вниз внутри шторки больше не запускает «потяни для обновления»;
   • когда шторка доскроллена до края, жест не уходит на страницу позади;
   • обычная прокрутка страницы и жесты в просмотрщиках PDF/PPTX не затрагиваются. */
(function () {
  "use strict";
  var root = document.documentElement;
  var IGNORE_FIXED = "#bnav,#topZone,#isl,#bulkMini,#diaryMini,#remMini,#hzPtr,#hzToast,.bg,#tpBg";
  var SKIP = "#libDoc,#pvView,.pdv-scroll,canvas,input,textarea,select";

  /* без «резинки» у всей страницы и у любых окон */
  var st = document.createElement("style");
  st.textContent = "html,body{overscroll-behavior-y:none}.floatBox,[role=dialog],.sheet{overscroll-behavior:contain}";
  (document.head || root).appendChild(st);

  function vScroller(el, cs) {
    var oy = cs.overflowY;
    return (oy === "auto" || oy === "scroll") && el.scrollHeight > el.clientHeight + 1;
  }

  /* что лежит над страницей: есть ли fixed-предок и какие прокручиваемые блоки по пути */
  function probe(target) {
    var fixed = false, scrollers = [], el = target;
    while (el && el.nodeType === 1 && el !== document.body && el !== root) {
      var cs = getComputedStyle(el);
      if (vScroller(el, cs)) scrollers.push(el);
      if (cs.position === "fixed" && !(el.matches && el.matches(IGNORE_FIXED))) fixed = true;
      el = el.parentElement;
    }
    return { fixed: fixed, scrollers: scrollers };
  }

  /* для «потяни для обновления» в index.html */
  window.__inOverlay = function (target) {
    try {
      if (!target || !target.closest) return false;
      if (root.classList.contains("qs-lock") || root.classList.contains("st-lock") || root.classList.contains("lb-lock")) return true;
      var p = probe(target);
      return p.fixed || p.scrollers.length > 0;
    } catch (e) { return false; }
  };

  var active = false, scrollers = [], lastY = 0, startY = 0;

  addEventListener("touchstart", function (e) {
    active = false;
    if (e.touches.length !== 1) return;
    var t = e.target;
    if (!t || !t.closest || t.closest(SKIP)) return;
    var p = probe(t);
    if (!p.fixed) return;           /* обычная страница — не трогаем */
    active = true; scrollers = p.scrollers;
    lastY = startY = e.touches[0].clientY;
  }, { passive: true, capture: true });

  addEventListener("touchmove", function (e) {
    if (!active) return;
    if (e.touches.length !== 1) { active = false; return; }
    var y = e.touches[0].clientY, dy = y - lastY;
    lastY = y;
    if (Math.abs(y - startY) < 6 || dy === 0) return;   /* дрожание пальца при тапе */
    for (var i = 0; i < scrollers.length; i++) {
      var s = scrollers[i];
      var atTop = s.scrollTop <= 0, atBot = s.scrollTop + s.clientHeight >= s.scrollHeight - 1;
      if ((dy > 0 && !atTop) || (dy < 0 && !atBot)) return;   /* блок ещё может листаться */
    }
    if (e.cancelable) e.preventDefault();                       /* край — не отдаём жест странице */
  }, { passive: false });

  addEventListener("touchend", function () { active = false; }, { passive: true });
  addEventListener("touchcancel", function () { active = false; }, { passive: true });
})();
