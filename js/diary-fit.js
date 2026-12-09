/* Дневник «всё на одном экране»: подбирает минимальную ступень сжатия (css/diary-fit.css, классы dv-fit-1…4 на #schedView),
   при которой все пары выбранного дня помещаются между шапкой и доком. Пары помещаются сами — ступень 0, вид не меняется.
   Пересчёт: смена дня/недели, перерисовка расписания, поворот экрана, смена размера окна. Пока раскрыт список вопросов
   («План лекции», «Вопросы к семинару»), ничего не пересчитываем — иначе карточки прыгали бы под пальцем. */
(function () {
  "use strict";
  var MAX = 4, lastBest = 0, raf = 0, sv = null, sch = null, clsObs = null, force = false, lastKey = "";

  function visible() { return sv && !sv.classList.contains("hidden") && sv.offsetParent !== null; }
  function setTier(t) {
    for (var i = 1; i <= MAX; i++) sv.classList.toggle("dv-fit-" + i, i === t);
  }
  function probe(t) { setTier(t); return fits(); }
  function vh() { return (window.visualViewport && visualViewport.height) || window.innerHeight; }
  /* помещается, если у страницы нет прокрутки (низ последней пары + запас под док не выше низа окна) */
  function fits() {
    return document.documentElement.scrollHeight <= Math.ceil(vh()) + 1;
  }
  /* «отпечаток» того, от чего зависит результат подбора. Каждая проверка fits() — полная пересборка раскладки,
     поэтому если отпечаток тот же (например, тикает таймер «до конца пары»), повторно ничего не меряем */
  function keyOf() {
    var d = sv.querySelector('input[name="day"]:checked');
    var sb = document.getElementById("status-bar"), dg = document.getElementById("day-glance");
    return [Math.round(vh()), screen.width, d ? d.id : "", sch.children.length, sch.getElementsByTagName("*").length,
      sch.getElementsByClassName("is-done").length, sch.getElementsByClassName("is-now").length,
      sb && sb.textContent ? 1 : 0, dg && dg.textContent ? 1 : 0].join("|");
  }
  function fit() {
    raf = 0;
    if (!sv || !sch || !visible()) return;
    if (sch.querySelector("details[open]")) return;
    var key = keyOf();
    if (!force && key === lastKey) return;
    force = false; lastKey = key;
    var cur = 0;
    for (var i = 1; i <= MAX; i++) if (sv.classList.contains("dv-fit-" + i)) cur = i;
    if (sch.style.zoom) sch.style.zoom = "";
    /* ищем с прошлой ступени: у соседних дней она почти та же, так что хватает 1–3 пересборок раскладки вместо 5–20 */
    /* пока идёт анимация появления карточек, их transform раздувает scrollHeight — меряем без трансформаций */
    sv.classList.add("dv-measure");
    var best, t = lastBest;
    if (probe(t)) { while (t > 0 && probe(t - 1)) t--; best = t; }
    else if (t < MAX && !probe(MAX)) best = MAX;          /* даже самая плотная не помогает — промежуточные не пробуем */
    else { t++; while (t < MAX && !probe(t)) t++; best = Math.min(t, MAX); }
    setTier(best);
    lastBest = best;
    /* гарантия: если и самая плотная ступень не помогла — масштабируем расписание под высоту экрана
       (сразу по пропорции, а не шагами по 3 % с пересчётом раскладки на каждом шаге) */
    if (best === MAX && !fits()) {
      var H = document.documentElement.scrollHeight, V = Math.ceil(vh());
      var z = Math.max(0.5, Math.min(1, V / H));
      for (var k = 0; k < 3; k++) {
        sch.style.zoom = z.toFixed(2);
        if (z <= 0.5 || fits()) break;
        z = Math.max(0.5, z - 0.03);
      }
    }
    sv.classList.remove("dv-measure");
    clsObs && clsObs.takeRecords(); /* свои переключения классов не считаем изменением */
    if (best !== cur && window.scrollY > 0) scrollTo(0, 0);
  }
  function queue(f) { if (f === true) force = true; if (!raf) raf = requestAnimationFrame(fit); }

  function init() {
    sv = document.getElementById("schedView");
    sch = document.getElementById("schedule");
    if (!sv || !sch) return;
    new MutationObserver(function () { queue(); }).observe(sch, { childList: true, subtree: true });
    clsObs = new MutationObserver(function () { if (sv.classList.contains("hidden")) lastKey = ""; queue(); });
    clsObs.observe(sv, { attributes: true, attributeFilter: ["class"] });
    var lastDay = -1;
    sv.addEventListener("change", function (e) {
      var t = e.target;
      if (t && t.name === "day") {
        var all = sv.querySelectorAll('input[name="day"]'), n = Array.prototype.indexOf.call(all, t);
        if (lastDay >= 0 && n !== lastDay) sv.dataset.dir = n > lastDay ? "r" : "l";
        lastDay = n;
      }
      queue();
      /* содержимое дня достраивается чуть позже (отметки, вопросы): перепроверяем — если отпечаток не изменился, это бесплатно */
      setTimeout(queue, 150); setTimeout(queue, 450);
    }, true);
    sv.addEventListener("click", function () { setTimeout(queue, 80); setTimeout(queue, 420); }, true);
    document.addEventListener("toggle", function (e) { if (sch.contains(e.target)) queue(true); }, true);
    window.addEventListener("resize", function () { queue(); });
    window.addEventListener("orientationchange", function () { setTimeout(function () { queue(true); }, 250); });
    window.visualViewport && visualViewport.addEventListener("resize", function () { queue(); });
    document.fonts && document.fonts.ready && document.fonts.ready.then(function () { queue(true); });
    setTimeout(function () { queue(true); }, 300);
    queue(true);
  }
  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", init); else init();
})();
