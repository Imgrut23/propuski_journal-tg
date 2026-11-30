/* Режимы приложения: Лайт / Средний / Полный.
   Хранится в localStorage "set:mode" (по умолчанию «full» — всё работает как раньше).
   Лайт:    журнал и дневник, только классическая тема, без анимаций, без «Материалов».
   Средний: + выбор тем (без живого «Неба») и «Лекции».
   Полный:  + «живые» анимированные темы, «Небо», «Практикумы» и «Кодексы».
   Файл подключается в <head> до themes.js, чтобы режим был известен до первой отрисовки. */
(function () {
  "use strict";
  var KEY = "set:mode", ORDER = ["lite", "mid", "full"], root = document.documentElement, mode = "full";
  try { var v = localStorage.getItem(KEY); if (ORDER.indexOf(v) > -1) mode = v; } catch (e) {}
  var INFO = {
    lite: { name: "Лайт", short: "Лайт", ico: "🍃", sub: "Журнал и дневник, классическая тема, без анимаций" },
    mid: { name: "Средний", short: "Средний", ico: "⚖️", sub: "+ выбор тем и «Лекции»" },
    full: { name: "Полный", short: "Полный", ico: "🚀", sub: "+ «живые» анимированные темы, «Небо», «Практикумы» и «Кодексы»" }
  };
  var ALLOW = { lite: [], mid: ["themes", "lib"], full: ["themes", "sky", "lib", "prac", "codes"] };
  root.setAttribute("data-mode", mode);
  root.classList.add("mode-" + mode);
  if (mode === "lite") root.classList.add("lite");
  window.MODE = {
    order: ORDER, info: INFO,
    get: function () { return mode; },
    allows: function (f) { return ALLOW[mode].indexOf(f) > -1; },
    set: function (m) {
      if (ORDER.indexOf(m) < 0 || m === mode) return;
      try { localStorage.setItem(KEY, m); } catch (e) {}
      location.reload();
    }
  };
})();
