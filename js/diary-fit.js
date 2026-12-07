/* Дневник «всё на одном экране»: подбирает минимальную ступень сжатия (css/diary-fit.css, классы dv-fit-1…4 на #schedView),
   при которой все пары выбранного дня помещаются между шапкой и доком. Пары помещаются сами — ступень 0, вид не меняется.
   Пересчёт: смена дня/недели, перерисовка расписания, поворот экрана, смена размера окна. Пока раскрыт список вопросов
   («План лекции», «Вопросы к семинару»), ничего не пересчитываем — иначе карточки прыгали бы под пальцем. */
(function () {
  "use strict";
  var MAX = 4, raf = 0, sv = null, sch = null, clsObs = null;

  function visible() { return sv && !sv.classList.contains("hidden") && sv.offsetParent !== null; }
  function setTier(t) {
    for (var i = 1; i <= MAX; i++) sv.classList.toggle("dv-fit-" + i, i === t);
  }
  /* помещается, если у страницы нет прокрутки (низ последней пары + запас под док не выше низа окна) */
  function fits() {
    var vh = (window.visualViewport && visualViewport.height) || window.innerHeight;
    return document.documentElement.scrollHeight <= Math.ceil(vh) + 1;
  }
  function fit() {
    raf = 0;
    if (!sv || !sch || !visible()) return;
    if (sch.querySelector("details[open]")) return;
    var cur = 0;
    for (var i = 1; i <= MAX; i++) if (sv.classList.contains("dv-fit-" + i)) cur = i;
    var best = MAX;
    for (var t = 0; t <= MAX; t++) {
      setTier(t);
      if (fits()) { best = t; break; }
    }
    /* гарантия: если и самая плотная ступень не помогла — масштабируем расписание ровно под высоту экрана */
    sch.style.zoom = "";
    if (best === MAX && document.documentElement.scrollHeight > window.innerHeight + 1) {
      var z = 1;
      while (z > 0.5 && document.documentElement.scrollHeight > window.innerHeight + 1) { z -= 0.03; sch.style.zoom = z.toFixed(2); }
    }
    if (sch.style.zoom) setTimeout(queue, 160); /* перепроверка после масштабирования */
    clsObs && clsObs.takeRecords(); /* свои переключения классов не считаем изменением */
    if (best !== cur && window.scrollY > 0) scrollTo(0, 0);
  }
  function queue() { if (!raf) raf = requestAnimationFrame(fit); }

  function init() {
    sv = document.getElementById("schedView");
    sch = document.getElementById("schedule");
    if (!sv || !sch) return;
    new MutationObserver(queue).observe(sch, { childList: true });
    clsObs = new MutationObserver(queue);
    clsObs.observe(sv, { attributes: true, attributeFilter: ["class"] });
    var sb = document.getElementById("status-bar");
    sb && new MutationObserver(queue).observe(sb, { childList: true, subtree: true, characterData: true });
    var dg = document.getElementById("day-glance");
    dg && new MutationObserver(queue).observe(dg, { childList: true, characterData: true, subtree: true });
    var lastDay = -1;
    sv.addEventListener("change", function (e) {
      var t = e.target;
      if (t && t.name === "day") {
        var all = sv.querySelectorAll('input[name="day"]'), n = Array.prototype.indexOf.call(all, t);
        if (lastDay >= 0 && n !== lastDay) sv.dataset.dir = n > lastDay ? "r" : "l";
        lastDay = n;
      }
      setTimeout(queue, 0); setTimeout(queue, 350);
    }, true);
    sv.addEventListener("click", function () { setTimeout(queue, 60); setTimeout(queue, 400); }, true);
    document.addEventListener("toggle", function (e) { if (sch.contains(e.target)) queue(); }, true);
    window.addEventListener("resize", queue);
    window.addEventListener("orientationchange", function () { setTimeout(queue, 250); });
    window.visualViewport && visualViewport.addEventListener("resize", queue);
    document.fonts && document.fonts.ready && document.fonts.ready.then(queue);
    setTimeout(queue, 300);
    queue();
  }
  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", init); else init();
})();
