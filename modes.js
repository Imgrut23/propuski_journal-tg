/* Режимы приложения: Лайт / Средний / Полный.
   Хранится в localStorage "set:mode" (по умолчанию «full» — всё работает как раньше).
   Лайт:    журнал и дневник, только классическая тема, без анимаций, без «Материалов».
   Средний: + выбор тем (без «Неба»), живой фон 60 кадров/с и «Лекции».
   Полный:  + живой фон 120 кадров/с, «Небо», «Семинары» и «Кодексы».
   Файл подключается в <head> до themes/engine.js, чтобы режим был известен до первой отрисовки. */
(function () {
  "use strict";
  var KEY = "set:mode", ORDER = ["lite", "mid", "full"], root = document.documentElement, mode = "full";
  /* Пока режим не выбран вручную — подбирается по устройству: слабое → «Лайт», среднее → «Средний», остальные → «Полный». */
  (function () {
    try {
      var n = navigator, mem = n.deviceMemory || 0, cores = n.hardwareConcurrency || 0;
      var save = n.connection && n.connection.saveData, calm = window.matchMedia && matchMedia("(prefers-reduced-motion: reduce)").matches;
      if (save || calm || (mem && mem <= 2) || (cores && cores <= 2)) mode = "lite";
      else if ((mem && mem <= 4) || (cores && cores <= 4)) mode = "mid";
    } catch (e) {}
  })();
  try { var v = localStorage.getItem(KEY); if (ORDER.indexOf(v) > -1) mode = v; } catch (e) {}
  var INFO = {
    lite: { name: "Лайт", short: "Лайт", ico: "🍃", sub: "Журнал и дневник, классическая тема, без анимаций" },
    mid: { name: "Средний", short: "Средний", ico: "⚖️", sub: "+ темы с живым фоном 60 FPS, «Презентации» и «Лекции»" },
    full: { name: "Полный", short: "Полный", ico: "🚀", sub: "+ живой фон 120 FPS, «Небо», «Семинары» и «Кодексы»" }
  };
  var ALLOW = { lite: [], mid: ["themes", "lib", "live"], full: ["themes", "sky", "lib", "prac", "codes", "live"] };
  var FPS = { lite: 0, mid: 60, full: 120 }; /* частота кадров анимации тем */
  root.setAttribute("data-mode", mode);
  root.classList.add("mode-" + mode);
  if (mode === "lite") root.classList.add("lite");
  window.MODE = {
    order: ORDER, info: INFO,
    get: function () { return mode; },
    allows: function (f) { return ALLOW[mode].indexOf(f) > -1; },
    fps: function () { return FPS[mode]; },
    set: function (m) {
      if (ORDER.indexOf(m) < 0 || m === mode) return;
      try { localStorage.setItem(KEY, m); } catch (e) {}
      location.reload();
    }
  };
})();
