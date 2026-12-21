/* Вступительное окно: что поставить — APK или веб-приложение.
   Показывается один раз в обычном браузере. Не показывается в установленном
   приложении, в APK-обёртке (Capacitor) и в Telegram. */
(function () {
  "use strict";
  var APK_URL = "https://drive.google.com/file/d/1OyUI-Lb6pHfv0peeqzPfYDtAARewkdXQ/view?usp=drive_link";
  var KEY = "install:choice";

  function seen() { try { return !!localStorage.getItem(KEY); } catch (e) { return false; } }
  function remember(v) { try { localStorage.setItem(KEY, v); } catch (e) {} }

  var standalone = matchMedia("(display-mode: standalone)").matches ||
    matchMedia("(display-mode: fullscreen)").matches || navigator.standalone === true;
  var telegram = !!(window.Telegram && Telegram.WebApp && Telegram.WebApp.initData) ||
    /tgWebApp/.test(location.hash + location.search);
  if (standalone || telegram || window.Capacitor || seen()) return;

  // Это окно заменяет баннер «Установите журнал», чтобы не предлагать дважды.
  try { localStorage.setItem("absence:inst:snooze", String(Date.now() + 3 * 864e5)); } catch (e) {}

  var ua = navigator.userAgent;
  var ios = /iPhone|iPad|iPod/.test(ua) ||
    (navigator.platform === "MacIntel" && navigator.maxTouchPoints > 1);

  var css = document.createElement("style");
  css.textContent =
    "#instPick{position:fixed;top:0;right:0;bottom:0;left:0;z-index:100000;display:flex;overflow:auto;padding:16px;background:rgba(0,0,0,.55)}" +
    "#instPick .ip{margin:auto;width:100%;max-width:400px;padding:22px 18px 14px;border-radius:24px;background:var(--card,#fff);color:var(--ink,#14181f);box-shadow:0 18px 60px rgba(0,0,0,.4);text-align:center;font-family:-apple-system,BlinkMacSystemFont,'SF Pro Text',Inter,system-ui,sans-serif}" +
    "#instPick h2{margin:0 0 6px;font-size:22px}" +
    "#instPick p{margin:0 0 16px;font-size:14px;opacity:.7}" +
    "#instPick .ip-b{display:flex;align-items:center;gap:12px;box-sizing:border-box;width:100%;margin:0 0 10px;padding:14px;border:1px solid rgba(127,127,127,.3);border-radius:16px;background:rgba(127,127,127,.1);color:inherit;font:inherit;text-align:left;text-decoration:none;cursor:pointer;justify-content:flex-start!important;font-weight:400!important;box-shadow:none!important;border:1px solid rgba(127,127,127,.3)!important}" +
    "#instPick .ip-b i{font-style:normal;font-size:28px}" +
    "#instPick .ip-b b{display:block;font-size:16px}" +
    "#instPick .ip-b small{display:block;font-size:12.5px;opacity:.7}" +
    "#instPick .ip-skip{width:100%;padding:10px;border:0;background:none;color:inherit;font:inherit;font-size:14px;opacity:.65;cursor:pointer;background:none!important;box-shadow:none!important}" +
    "#instPick .ip-how{display:none;margin:0 0 10px;font-size:13.5px;opacity:1}";
  document.head.appendChild(css);

  var box = document.createElement("div");
  box.id = "instPick";
  box.setAttribute("role", "dialog");
  box.setAttribute("aria-modal", "true");
  box.setAttribute("aria-label", "Как установить приложение");
  box.innerHTML =
    '<div class="ip"><h2>Как вам удобнее?</h2><p>Выберите, что установить</p>' +
    (ios ? "" :
      '<a class="ip-b" data-a="apk" target="_blank" rel="noopener"><i>🤖</i><span><b>Скачать APK</b><small>Приложение для Android</small></span></a>') +
    '<button type="button" class="ip-b" data-a="web"><i>🌐</i><span><b>Веб-приложение</b><small>' +
    (ios ? "На экран «Домой» iPhone или iPad" : "Ставится из браузера, без файлов") +
    "</small></span></button>" +
    '<p class="ip-how" role="status"></p>' +
    '<button type="button" class="ip-skip" data-a="skip">Продолжить в браузере</button></div>';
  // Ждём, пока уйдут заставка и приветствие; окно «Что нового» окажется под нашим.
  (function mount() {
    if (document.getElementById("splash") || document.getElementById("hello")) {
      setTimeout(mount, 200);
      return;
    }
    document.body.appendChild(box);
  })();

  var apk = box.querySelector('[data-a="apk"]');
  if (apk) {
    apk.href = APK_URL;
    apk.onclick = function () { remember("apk"); box.remove(); };
  }

  box.querySelector('[data-a="skip"]').onclick = function () {
    remember("skip");
    box.remove();
  };

  box.querySelector('[data-a="web"]').onclick = function () {
    if (ios && window.__iosInstall) {
      remember("web");
      box.remove();
      window.__iosInstall();
      return;
    }
    var ev = window.__ip;
    if (ev) {
      window.__ip = null;
      ev.prompt();
      ev.userChoice.then(function (r) {
        if (r && r.outcome === "accepted") { remember("web"); box.remove(); }
      }, function () {});
      return;
    }
    var how = box.querySelector(".ip-how");
    how.textContent = "Откройте меню браузера и выберите «Установить приложение» или «Добавить на главный экран».";
    how.style.display = "block";
  };
})();
