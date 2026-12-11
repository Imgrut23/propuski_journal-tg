/* «Новый вид»: переключатель интерфейса Новый / Классический и собственные темы нового вида (data-nt на <html>).
   Тема нового вида хранится в localStorage "absence:neo-theme"; палитры лежат в css/neo.css (там же список id).
   Класс html.neo ставится ещё в <head> (inline-скрипт), чтобы не было вспышки старого вида.
   Хранится в localStorage "absence:neo": "1" — новый (по умолчанию), "0" — классический. */
(function () {
  "use strict";
  var K = "absence:neo", KT = "absence:neo-theme", root = document.documentElement;
  var NT = [{"id": "indigo", "name": "Индиго", "l": ["#eeeff9", "#fdfdfe", "#5b5bf0"], "d": ["#0c0d17", "#151625", "#8b8bff"]}, {"id": "ocean", "name": "Океан", "l": ["#eef6f9", "#fdfefe", "#0b8fb0"], "d": ["#0c1518", "#152226", "#3cc3e6"]}, {"id": "forest", "name": "Лес", "l": ["#eff8f4", "#fdfefe", "#23885a"], "d": ["#0d1712", "#16241d", "#4cc88a"]}, {"id": "sunset", "name": "Закат", "l": ["#f9f1ee", "#fefdfd", "#e5551f"], "d": ["#180f0c", "#261a15", "#ff8a57"]}, {"id": "rose", "name": "Роза", "l": ["#f9eef2", "#fefdfe", "#d93a6e"], "d": ["#180c10", "#26151a", "#ff7aa3"]}, {"id": "violet", "name": "Аметист", "l": ["#f3eef9", "#fefdfe", "#7c4ddb"], "d": ["#110c17", "#1d1525", "#a98bff"]}, {"id": "amber", "name": "Янтарь", "l": ["#f9f5ee", "#fefefd", "#b97a05"], "d": ["#18140c", "#262015", "#f2b42e"]}, {"id": "graphite", "name": "Графит", "l": ["#f3f3f4", "#fefefe", "#30343d"], "d": ["#111213", "#1c1d1f", "#e4e6eb"]}];
  function ntGet() { try { var v = localStorage.getItem(KT) || "indigo"; return NT.some(function (t) { return t.id === v; }) ? v : "indigo"; } catch (e) { return "indigo"; } }
  function ntApply(id) {
    if (id === "indigo") root.removeAttribute("data-nt"); else root.setAttribute("data-nt", id);
    try { localStorage.setItem(KT, id); } catch (e) {}
    ntPaint();
  }
  function ntPaint() {
    var cur = ntGet(), dark = root.getAttribute("data-theme") === "dark";
    document.querySelectorAll(".nt-g button").forEach(function (b) {
      var t = NT.filter(function (x) { return x.id === b.dataset.nt; })[0], c = dark ? t.d : t.l;
      b.setAttribute("aria-pressed", String(b.dataset.nt === cur)); b.style.setProperty("--sw1", t.l[2]); b.style.setProperty("--sw2", t.d[2]);
      var pv = b.firstChild; pv.style.setProperty("--pb", c[0]); pv.style.setProperty("--pc", c[1]); pv.style.setProperty("--pa", c[2]);
    });
  }
  function ntBox() {
    var w = document.createElement("div"); w.className = "nt-pick";
    var h = document.createElement("div"); h.className = "neo-pick-h"; h.textContent = "Цвет нового вида (для темы «Классика»)";
    var g = document.createElement("div"); g.className = "nt-g";
    NT.forEach(function (t) {
      var b = document.createElement("button"); b.type = "button"; b.dataset.nt = t.id;
      b.innerHTML = '<span class="nt-pv"><i></i><i></i><i></i></span><b></b>'; b.querySelector("b").textContent = t.name;
      b.onclick = function () { ntApply(t.id); };
      g.appendChild(b);
    });
    w.appendChild(h); w.appendChild(g); return w;
  }
  ntApply(ntGet());
  /* значения: "1" — новый, "0" — классический («g» — удалённое жидкое стекло — считается новым) */
  function get() { try { var v = localStorage.getItem(K) || "1"; return v === "0" ? "0" : "1"; } catch (e) { return "1"; } }
  function mode() { return root.classList.contains("neo") ? "1" : "0"; }
  function setCls(v) { root.classList.toggle("neo", v !== "0"); root.classList.remove("neo-glass"); }
  function apply(v) {
    v = v === true ? "1" : v === false ? "0" : v === "glass" || v === "g" ? "1" : String(v);
    setCls(v);
    try { localStorage.setItem(K, v); } catch (e) {}
    paint();
    try { window.dispatchEvent(new Event("resize")); } catch (e) {}
  }
  var boxes = [];
  function paint() {
    var m = mode();
    boxes.forEach(function (b) {
      b.querySelectorAll("button[data-neo]").forEach(function (x) { x.setAttribute("aria-pressed", String(x.dataset.neo === m)); });
    });
  }
  function card(title, sub, v, preview) {
    var b = document.createElement("button");
    b.type = "button"; b.dataset.neo = v;
    b.innerHTML = '<span class="neo-pv ' + preview + '"><i></i><i></i><i></i></span><b></b><small></small>';
    b.querySelector("b").textContent = title; b.querySelector("small").textContent = sub;
    b.onclick = function () { apply(v); };
    return b;
  }
  function box() {
    boxes = boxes.filter(function (b) { return b.isConnected; });
    var w = document.createElement("div");
    w.className = "neo-pick";
    var h = document.createElement("div"); h.className = "neo-pick-h"; h.textContent = "Вид интерфейса";
    var g = document.createElement("div"); g.className = "neo-pick-g";
    g.appendChild(card("Новый", "Новая компоновка", "1", "pv-new"));
    g.appendChild(card("Классический", "Как раньше", "0", "pv-old"));
    w.appendChild(h); w.appendChild(g); boxes.push(w); paint();
    return w;
  }
  function inject() {
    /* блок «Вид интерфейса» — первым в экране «Тема» (ios-page[data-id=theme]) */
    var pg = document.querySelector('#stSheet .ios-page[data-id="theme"]');
    if (!pg) return;
    var have = pg.querySelector(":scope > .neo-pick");
    document.querySelectorAll(".neo-pick").forEach(function (x) { if (x !== have) x.remove(); });
    if (!have) pg.insertBefore(box(), pg.firstChild);
    if (!pg.querySelector(":scope > .nt-pick")) { var nb = ntBox(), pin = pg.querySelector(".tp-pin"), a = pg.querySelector(":scope > .neo-pick"), host = pin && pin.parentNode ? pin : a; if (host) host.parentNode.insertBefore(nb, host.nextSibling); else pg.insertBefore(nb, pg.firstChild); ntPaint(); }
  }
  /* журнал выключен — «Обозначения» убираем и из настроек (кнопка/строка с таким текстом) */
  function legendOff() {
    if (!root.classList.contains("journal-off")) return;
    document.querySelectorAll("#stSheet button,#stSheet .st-r,#stSheet li,#stSheet a").forEach(function (el) {
      if ((el.textContent || "").replace(/[^\p{L}]/gu, "").toLowerCase() === "обозначения") el.classList.add("neo-no-legend");
    });
  }
  var q = 0;
  new MutationObserver(function (ms) { if (q || !(function(ms){for(var i=0;i<ms.length;i++){var t=ms[i].target;if(t===document.body||(t.closest&&t.closest("#stSheet")))return true}return false})(ms)) return; q = setTimeout(function () { q = 0; inject(); legendOff(); }, 60); })
    .observe(document.body || document.documentElement, { childList: true, subtree: true });
  document.addEventListener("click", function (e) { if (e.target.closest && e.target.closest("#stTile")) setTimeout(function () { inject(); legendOff(); }, 80); });
  new MutationObserver(ntPaint).observe(root, { attributes: true, attributeFilter: ["data-theme"] });
  window.NeoUI = { set: apply, get: mode, theme: ntApply };
  setCls(get());
  inject();
})();
