/* Режимы приложения: Лайт / Средний / Полный.
   Хранится в localStorage "set:mode" (по умолчанию «full» — всё работает как раньше).
   Лайт:    журнал и дневник, только классическая тема, без анимаций, без «Материалов».
   Средний: + выбор тем (без «Неба»), живой фон 60 кадров/с и «Лекции».
   Полный:  + живой фон 120 кадров/с, «Небо», «Практикумы» и «Кодексы».
   Файл подключается в <head> до themes/engine.js, чтобы режим был известен до первой отрисовки. */
(function () {
  "use strict";
  var KEY = "set:mode", ORDER = ["lite", "mid", "full"], root = document.documentElement, mode = "full";
  var saved = null;
  try { saved = localStorage.getItem(KEY); if (ORDER.indexOf(saved) > -1) mode = saved; } catch (e) {}
  /* пока режим не выбран вручную: слабому устройству «Полный» (120 FPS, спецэффекты) не включаем */
  if (ORDER.indexOf(saved) < 0) {
    try {
      var mem = navigator.deviceMemory, cpu = navigator.hardwareConcurrency || 8, sd = navigator.connection && navigator.connection.saveData;
      if (sd || (mem && mem <= 2)) mode = "lite";
      else if ((mem && mem <= 4) || cpu <= 4) mode = "mid";
    } catch (e) {}
  }
  var INFO = {
    lite: { name: "Лайт", short: "Лайт", ico: "🍃", sub: "Журнал и дневник, плоский вид, всё мгновенно, без анимаций" },
    mid: { name: "Средний", short: "Средний", ico: "⚖️", sub: "+ плавные переходы, темы с лёгким живым фоном и «Лекции»" },
    full: { name: "Полный", short: "Полный", ico: "🚀", sub: "+ стеклянная панель, пружинные анимации, живой фон 60 FPS, «Небо», «Практикумы» и «Кодексы»" }
  };
  var ALLOW = { lite: [], mid: ["themes", "lib", "live"], full: ["themes", "sky", "lib", "prac", "codes", "live"] };
  var FPS = { lite: 0, mid: 30, full: 60 }; /* частота кадров анимации тем */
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
