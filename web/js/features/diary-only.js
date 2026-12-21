/* Режим «только дневник»: прячем всё, что относилось к входу и журналу,
   а выбор группы (раньше был в окне входа) переносим на плашку в шапке дневника. */
(function () {
  "use strict";
  var css = document.createElement("style");
  css.textContent =
    "#grpPill{position:relative;cursor:pointer}" +
    "#grpPill::after{content:' ▾'}" +
    "#grpOver{position:absolute;opacity:0;font-size:16px;cursor:pointer}";
  document.head.appendChild(css);

  // Встроенный style с !important перебивает стили тем и слоёв.
  function hide() {
    ["logout", "guestTile", "legendBtn", "bnav", "dvBackBtn"].forEach(function (id) {
      var el = document.getElementById(id);
      if (el && el.style.getPropertyPriority("display") !== "important") {
        el.style.setProperty("display", "none", "important");
      }
    });
  }
  hide();
  setInterval(hide, 1000);

  var pill = document.getElementById("grpPill");
  var source = document.getElementById("grpPick");
  if (!pill || !source) return;

  // Прозрачный список поверх плашки. Внутрь самой плашки его не кладём:
  // её текст переписывается при смене группы.
  var list = document.createElement("select");
  list.id = "grpOver";
  list.setAttribute("aria-label", "Группа");
  pill.parentNode.style.position = "relative";
  pill.parentNode.appendChild(list);

  function sync() {
    if (list.options.length !== source.options.length) list.innerHTML = source.innerHTML;
    if (document.activeElement !== list) list.value = source.value;
    list.style.left = pill.offsetLeft + "px";
    list.style.top = pill.offsetTop + "px";
    list.style.width = pill.offsetWidth + "px";
    list.style.height = pill.offsetHeight + "px";
  }
  sync();
  setInterval(sync, 1000);

  list.onchange = function () {
    applyGroup(list.value);
    startGuest();
    list.blur();
  };
})();
