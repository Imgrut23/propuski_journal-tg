/* Вход через Telegram переехал в дневник (режим «Только дневник», флаг set:diaryonly):
   - гость в дневнике видит карточку «Войти через Telegram» (открывает экран входа уже с Telegram-кнопкой);
   - вошедший ученик видит там же блок «Привязать Telegram» (перенесён из настроек группы).
   Сам вход (onTgAuth, tgFinish, пароли) не менялся. */
(function () {
  "use strict";
  var root = document.documentElement;
  function only() { try { return localStorage.getItem("set:diaryonly") === "1"; } catch (e) { return false; } }
  function sync() { root.classList.toggle("diary-only", only()); }
  sync();
  try { if (window.Telegram && Telegram.WebApp && Telegram.WebApp.initData) root.classList.add("tg-twa"); } catch (e) {}
  window.addEventListener("storage", sync);

  function mount() {
    var sched = document.getElementById("schedule");
    if (!sched || document.getElementById("dvTgGuest")) return;
    var sect = document.querySelector(".qrUserOnly");
    if (sect) {
      var card = document.createElement("div");
      card.id = "dvTgCard"; card.className = "card";
      card.appendChild(sect);
      var h = sect.querySelector("h2"); if (h) h.textContent = "Вход через Telegram";
      var b = document.getElementById("tgBindBtn"); if (b) b.textContent = "Привязать Telegram";
      sched.parentNode.insertBefore(card, sched.nextSibling);
    }
    var g = document.createElement("div");
    g.id = "dvTgGuest"; g.className = "card";
    g.innerHTML = '<h2>Вход через Telegram</h2><p class="mute">Войдите, чтобы отмечать вопросы к семинарам и пользоваться своим аккаунтом.</p><button type="button" class="main" id="dvTgGuestBtn" style="width:100%">Войти через Telegram</button>';
    sched.parentNode.insertBefore(g, sched.nextSibling);
    g.querySelector("button").onclick = function () {
      root.classList.add("tg-show");
      var out = document.getElementById("logout"); if (out) out.click();
    };
  }
  /* Telegram-кнопка снова прячется, когда экран входа закрылся */
  var lg = document.getElementById("login");
  if (lg && window.MutationObserver) new MutationObserver(function () {
    if (lg.classList.contains("hidden")) root.classList.remove("tg-show");
  }).observe(lg, { attributes: true, attributeFilter: ["class"] });
  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", mount); else mount();
})();
