/* Стиль карточек: работает поверх любой темы (data-st на <html>). Хранится в localStorage "set:style". В режиме «Лайт» не применяется. */
(function () {
  "use strict";
  var root = document.documentElement, KEY = "set:style";
  var LIST = [
    { id: "auto", name: "Как в теме", ico: "🎨" }, { id: "glass", name: "Стекло", ico: "🪟" }, { id: "flat", name: "Плоский", ico: "▭" },
    { id: "neo", name: "Неоморфизм", ico: "⚪" }, { id: "outline", name: "Контур", ico: "⭕" }, { id: "paper", name: "Бумага", ico: "📄" },
    { id: "gradient", name: "Градиент", ico: "🌈" }, { id: "bubble", name: "Пузыри", ico: "🫧" }, { id: "retro", name: "Ретро", ico: "🕹" },
    { id: "neon", name: "Неон", ico: "💡" }, { id: "sharp", name: "Строгий", ico: "📐" }, { id: "soft", name: "Мягкий", ico: "☁️" }
  ];
  function ok(v) { return LIST.some(function (x) { return x.id === v; }); }
  function get() { var v = null; try { v = localStorage.getItem(KEY); } catch (e) {} return ok(v) ? v : "auto"; }
  function apply(v) {
    if ((root.getAttribute("data-mode") || "full") === "lite" || v === "auto") root.removeAttribute("data-st");
    else root.setAttribute("data-st", v);
  }
  function set(v) { if (!ok(v)) return; try { localStorage.setItem(KEY, v); } catch (e) {} apply(v); }
  window.STYLEPACK = {
    list: LIST, get: get, set: set,
    label: function () { var v = get(); return LIST.filter(function (x) { return x.id === v; })[0].name; },
    lite: (root.getAttribute("data-mode") || "full") === "lite"
  };
  apply(get());
})();
