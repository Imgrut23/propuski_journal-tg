/* Ответы на зачёты: список вопросов с поиском, карточка ответа, отметка «выучил» и режим «Тренировка».
   Данные — в exam-ans-data.js (window.EXAM_ANS). Работает офлайн, прогресс хранится в localStorage («ans:known:<предмет>»).
   Открывается из меню «Материалы» → «Ответы на зачёт»: window.openAnswers([id предмета]). */
(function () {
  "use strict";
  var D = [], DATA_SRC = "exam-ans-data.js?v=b3d5aa92", loading = null;
  var root = null, body = null, topT = null, backB = null;
  var S = { f: "all", sub: null, tab: "q", q: "", cur: null, tr: null, show: false, y: 0 };

  function esc(s) { return String(s == null ? "" : s).replace(/[&<>"']/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]; }); }
  function norm(s) { return String(s || "").toLowerCase().replace(/ё/g, "е"); }
  /* Какие предметы есть в ответах (название в расписании → id). Добавляя предмет в exam-ans-data.js, допишите его сюда. */
  var IDX = { "таможенное право": "tamozh" };
  window.ansId = function (name) { return IDX[norm(name)] || null; };
  function plain(h) { return h.replace(/<[^>]+>/g, " ").replace(/\s+/g, " "); }
  function subj(id) { for (var i = 0; i < D.length; i++) if (D[i].id === id) return D[i]; return null; }
  /* Данные (137 КБ) подгружаются только при первом открытии «Ответов на зачёт», а не при старте сайта. */
  function prep() {
    D = window.EXAM_ANS || [];
    D.forEach(function (s) { s.items.forEach(function (it) { it._t = norm(it.q); it._a = norm(plain(it.a)); }); });
  }
  function loadData(cb) {
    if (D.length) return cb(true);
    if (window.EXAM_ANS) { prep(); return cb(D.length > 0); }
    if (loading) { loading.push(cb); return; }
    loading = [cb];
    var sc = document.createElement("script");
    sc.src = DATA_SRC;
    sc.onload = function () { prep(); var q = loading; loading = null; q.forEach(function (f) { f(D.length > 0); }); };
    sc.onerror = function () { var q = loading; loading = null; q.forEach(function (f) { f(false); }); };
    document.head.appendChild(sc);
  }

  /* ───────── прогресс ───────── */
  function kget(id) { try { var a = JSON.parse(localStorage.getItem("ans:known:" + id) || "[]"); return Array.isArray(a) ? a : []; } catch (e) { return []; } }
  function kset(id, a) { try { localStorage.setItem("ans:known:" + id, JSON.stringify(a)); } catch (e) {} }
  function jget(k, d) { try { var v = JSON.parse(localStorage.getItem(k)); return v == null ? d : v; } catch (e) { return d; } }
  function jset(k, v) { try { localStorage.setItem(k, JSON.stringify(v)); } catch (e) {} }
  function today() { var d = new Date(); return d.getFullYear() + "-" + (d.getMonth() + 1) + "-" + d.getDate(); }
  function doneToday(id) { var o = jget("ans:day:" + id, null); return o && o.d === today() ? o.c : 0; }
  function addToday(id, k) { var o = jget("ans:day:" + id, null); if (!o || o.d !== today()) o = { d: today(), c: 0 }; o.c = Math.max(0, o.c + k); jset("ans:day:" + id, o); }
  function stars(id) { var a = jget("ans:star:" + id, []); return Array.isArray(a) ? a : []; }
  function toggleStar(id, n) { var a = stars(id), i = a.indexOf(n); if (i < 0) a.push(n); else a.splice(i, 1); jset("ans:star:" + id, a); return i < 0; }
  function miss(id) { var o = jget("ans:miss:" + id, {}); return o && typeof o === "object" ? o : {}; }
  var FS = [15, 17, 19, 13];
  function applyFs() { if (root) root.style.setProperty("--ea-fs", FS[jget("ans:fs", 0) % FS.length] + "px"); }
  function isKnown(id, n) { return kget(id).indexOf(n) > -1; }
  function toggleKnown(id, n, on) {
    var a = kget(id), i = a.indexOf(n);
    if (on === undefined) on = i < 0;
    if (on && i < 0) a.push(n); else if (!on && i > -1) a.splice(i, 1);
    kset(id, a); if (on !== (i > -1)) addToday(id, on ? 1 : -1); return on;
  }

  /* ───────── каркас ───────── */
  function build() {
    if (root) return;
    root = document.createElement("div");
    root.id = "ansView"; root.className = "ea-hide"; root.setAttribute("role", "dialog"); root.setAttribute("aria-label", "Ответы на зачёт");
    root.innerHTML = '<div class="ea-top"><div role="button" tabindex="0" class="ea-x" data-a="back" id="eaBack" aria-label="Назад">‹</div><div class="ea-title" id="eaTitle">Ответы на зачёт</div><div role="button" tabindex="0" class="ea-x" data-a="close" aria-label="Закрыть">✕</div></div><div class="ea-body" id="eaBody"></div>';
    document.body.appendChild(root); applyFs();
    body = root.querySelector("#eaBody"); topT = root.querySelector("#eaTitle"); backB = root.querySelector("#eaBack");
    root.addEventListener("click", onClick);
    root.addEventListener("keydown", function (e) {
      if ((e.key === "Enter" || e.key === " ") && e.target.getAttribute && e.target.getAttribute("role") === "button") { e.preventDefault(); onClick(e); }
    });
    root.addEventListener("input", function (e) { if (e.target.id === "eaSearch") { S.q = e.target.value; paintList(); } });
    document.addEventListener("keydown", function (e) { if (e.key === "Escape" && shown()) back(); });
    window.addEventListener("popstate", function () {
      if (!shown()) return;
      if (canBack()) { try { history.pushState({ ans: 1 }, ""); } catch (e) {} back(true); }
      else { hide(); }
    });
  }
  function shown() { return root && !root.classList.contains("ea-hide"); }
  function hide() { if (!root) return; root.classList.add("ea-hide"); document.documentElement.classList.remove("lb-lock"); }
  function close() {
    hide();
    try { if (history.state && history.state.ans) history.back(); } catch (e) {}
  }
  function canBack() { return S.cur != null || (D.length > 1 && S.sub != null); }
  function back() {
    if (S.cur != null) { S.cur = null; render(); body.scrollTop = S.y; return; }
    if (D.length > 1 && S.sub != null) { S.sub = null; S.tab = "q"; S.q = ""; render(); return; }
    close();
  }

  /* ───────── экраны ───────── */
  function render() {
    if (!root) return;
    var s = subj(S.sub);
    backB.style.display = canBack() ? "" : "none";
    body.classList.toggle("ea-nopad", S.cur != null || (S.tab === "tr" && !!subj(S.sub)));
    if (!s) { topT.textContent = "Ответы на зачёт"; return renderPick(); }
    topT.textContent = S.cur != null ? s.name : s.name;
    if (S.cur != null) return renderCard(s);
    renderMain(s);
  }
  function renderPick() {
    body.innerHTML = '<div class="ea-pick">' + D.map(function (s) {
      var k = kget(s.id).length;
      return '<div role="button" tabindex="0" class="ea-sub" data-a="sub" data-id="' + esc(s.id) + '"><span class="ea-ico">' + esc(s.ico || "📘") + '</span><span class="ea-st"><b>' + esc(s.name) + '</b><i>' + esc(s.sub || "") + (k ? " · выучено " + k : "") + '</i></span><em>›</em></div>';
    }).join("") + "</div>";
  }
  function head(s) {
    var k = kget(s.id).length, n = s.items.length, p = n ? Math.round(k * 100 / n) : 0;
    return '<div class="ea-prog"><div class="ea-pt"><span>Выучено <b>' + k + "</b> из " + n + '</span><span>' + p + '%</span></div><div class="ea-bar"><i style="width:' + p + '%"></i></div></div>' +
      '<div class="ea-tabs" role="tablist"><div role="button" tabindex="0" role="tab" data-a="tab" data-t="q" class="' + (S.tab === "q" ? "on" : "") + '">Вопросы</div><div role="button" tabindex="0" role="tab" data-a="tab" data-t="tr" class="' + (S.tab === "tr" ? "on" : "") + '">Тренировка</div></div>';
  }
  function examFor(s) {
    var all = window.HZ_EXAMS || {}, key = null, k;
    try { key = GROUP; } catch (e) {}
    if (!all[key]) for (k in all) { key = k; break; }
    var list = all[key] || [], now = new Date(), t0 = new Date(now.getFullYear(), now.getMonth(), now.getDate()), best = null;
    list.forEach(function (e) {
      if (e[2] === "Консультация" || norm(e[3]) !== norm(s.name)) return;
      var m = /^(\d{4})-(\d{2})-(\d{2})$/.exec(e[0]); if (!m) return;
      var d = new Date(+m[1], +m[2] - 1, +m[3]);
      if (d >= t0 && (!best || d < best.d)) best = { d: d, e: e };
    });
    return best && { d: best.d, e: best.e, days: Math.round((best.d - t0) / 864e5) };
  }
  var MON = ["янв", "фев", "мар", "апр", "мая", "июн", "июл", "авг", "сен", "окт", "ноя", "дек"];
  function dword(n) { var a = n % 100, b = a % 10; return a > 10 && a < 20 ? "дней" : b === 1 ? "день" : b > 1 && b < 5 ? "дня" : "дней"; }
  function plan(s) {
    var known = kget(s.id).length, left = s.items.length - known, x = examFor(s), out = "";
    if (x) {
      var per = left ? Math.ceil(left / Math.max(1, x.days)) : 0, dn = doneToday(s.id);
      out += '<div class="ea-plan' + (x.days <= 3 ? " hot" : "") + '"><b>' + esc(x.e[2]) + " · " + x.d.getDate() + " " + MON[x.d.getMonth()] + (x.e[1] ? ", " + esc(x.e[1]) : "") + "</b><span>" +
        (x.days <= 0 ? "сегодня" : x.days === 1 ? "завтра" : "через " + x.days + " " + dword(x.days)) + " · " +
        (left ? "осталось " + left + (x.days > 0 ? " · по " + per + " в день" : "") : "всё выучено 🎉") + "</span>" +
        (left && x.days > 0 ? '<div class="ea-day"><i style="width:' + Math.min(100, Math.round(dn * 100 / per)) + '%"></i></div><em>Сегодня: ' + dn + " из " + per + "</em>" : "") + "</div>";
    }
    var last = jget("ans:last:" + s.id, null);
    if (last && byN(s, last) && !S.q) out += '<div role="button" tabindex="0" class="ea-cont" data-a="open" data-n="' + last + '">Продолжить с вопроса ' + last + " ›</div>";
    return out;
  }
  function renderMain(s) {
    var h = head(s) + (S.tab === "q" ? plan(s) : "");
    if (S.tab === "q") {
      h += '<div class="ea-chips">' + [["all", "Все"], ["todo", "Не выучено"], ["star", "★ Сложные"]].map(function (c) { return '<div role="button" tabindex="0" data-a="flt" data-f="' + c[0] + '" class="' + (S.f === c[0] ? "on" : "") + '">' + c[1] + "</div>"; }).join("") + '</div><div class="ea-sw"><input id="eaSearch" type="search" inputmode="search" autocomplete="off" enterkeyhint="search" placeholder="Поиск по вопросам и ответам" value="' + esc(S.q) + '"></div><div id="eaList"></div>';
      body.innerHTML = h; paintList();
    } else {
      body.innerHTML = h + '<div id="eaTr"></div>'; paintTrain(s);
    }
  }
  function filtered(s) {
    var q = norm(S.q).trim(), kn = kget(s.id), st = stars(s.id), base = s.items;
    if (S.f === "todo") base = base.filter(function (it) { return kn.indexOf(it.n) < 0; });
    else if (S.f === "star") base = base.filter(function (it) { return st.indexOf(it.n) > -1; });
    if (!q) return base;
    var w = q.split(/\s+/);
    return base.filter(function (it) { return w.every(function (x) { return it._t.indexOf(x) > -1 || it._a.indexOf(x) > -1; }); });
  }
  function paintList() {
    var s = subj(S.sub), box = body.querySelector("#eaList"); if (!s || !box) return;
    var known = kget(s.id), st = stars(s.id), a = filtered(s);
    if (!a.length) { box.innerHTML = '<div class="ea-empty"><b>' + (S.f === "star" && !S.q ? "Сложных вопросов пока нет" : S.f === "todo" && !S.q ? "Всё выучено 🎉" : "Ничего не найдено") + '</b>' + (S.f === "star" && !S.q ? "Отмечайте ★ в карточке вопроса" : "Попробуйте другое слово") + '</div>'; return; }
    box.innerHTML = '<div class="ea-list">' + a.map(function (it) {
      var k = known.indexOf(it.n) > -1;
      return '<div role="button" tabindex="0" class="ea-row' + (k ? " ok" : "") + '" data-a="open" data-n="' + it.n + '"><span class="ea-n">' + it.n + '</span><span class="ea-t">' + (st.indexOf(it.n) > -1 ? "★ " : "") + esc(it.q) + '</span><span class="ea-ck" aria-hidden="true">' + (k ? "✓" : "›") + "</span></div>";
    }).join("") + "</div>" + (S.q ? '<div class="ea-cnt">Найдено: ' + a.length + " из " + s.items.length + "</div>" : "");
  }
  function copyCard(s, el) {
    var it = byN(s, S.cur); if (!it) return;
    var tmp = document.createElement("div");
    tmp.innerHTML = it.a.replace(/<\/(p|li|ul|ol)>|<br\s*\/?>/gi, "$&\n");
    var txt = it.n + ". " + it.q + "\n\n" + tmp.textContent.replace(/\n{3,}/g, "\n\n").trim();
    function ok() { var o = el.textContent; el.textContent = "Скопировано ✓"; setTimeout(function () { el.textContent = o; }, 1300); }
    try { navigator.clipboard.writeText(txt).then(ok, fb); } catch (e) { fb(); }
    function fb() { var ta = document.createElement("textarea"); ta.value = txt; ta.style.cssText = "position:fixed;opacity:0"; document.body.appendChild(ta); ta.select(); try { document.execCommand("copy"); ok(); } catch (e) {} ta.remove(); }
  }
  function byN(s, n) { for (var i = 0; i < s.items.length; i++) if (s.items[i].n === n) return s.items[i]; return null; }
  function renderCard(s) {
    var it = byN(s, S.cur); if (!it) { S.cur = null; return render(); }
    var k = isKnown(s.id, it.n), i = s.items.indexOf(it);
    body.innerHTML = '<div class="ea-card"><div class="ea-qn">Вопрос ' + it.n + " из " + s.items.length + '</div><div class="ea-tools"><span role="button" tabindex="0" data-a="star" class="' + (stars(s.id).indexOf(it.n) > -1 ? "on" : "") + '">' + (stars(s.id).indexOf(it.n) > -1 ? "★ Сложный" : "☆ Сложный") + '</span><span role="button" tabindex="0" data-a="copy">Копировать</span><span role="button" tabindex="0" data-a="fs">Aa</span></div><h2 class="ea-q">' + esc(it.q) + '</h2><div class="ea-a">' + it.a + "</div></div>" +
      '<div class="ea-nav"><div role="button" tabindex="0" data-a="prev" class="' + (i <= 0 ? "dis" : "") + '">‹ Назад</div><div role="button" tabindex="0" class="ea-kn' + (k ? " on" : "") + '" data-a="known">' + (k ? "✓ Выучено" : "Отметить ✓") + '</div><div role="button" tabindex="0" data-a="next" class="' + (i >= s.items.length - 1 ? "dis" : "") + '">Далее ›</div></div>';
    jset("ans:last:" + s.id, it.n);
    body.scrollTop = 0;
  }
  function pickTrain(s) {
    var known = kget(s.id), pool = s.items.filter(function (it) { return known.indexOf(it.n) < 0; });
    if (!pool.length) { S.tr = null; return; }
    var cand = pool.length > 1 ? pool.filter(function (it) { return it.n !== S.tr; }) : pool;
    var ms = miss(s.id), st = stars(s.id), tot = 0, w = cand.map(function (it) { var x = 1 + 2 * (ms[it.n] || 0) + (st.indexOf(it.n) > -1 ? 2 : 0); tot += x; return x; }), r = Math.random() * tot, i = 0;
    while (i < cand.length - 1 && r >= w[i]) { r -= w[i]; i++; }
    S.tr = cand[i].n; S.show = false;
  }
  function paintTrain(s) {
    var box = body.querySelector("#eaTr"); if (!box) return;
    var known = kget(s.id), left = s.items.length - known.length;
    if (S.tr == null || known.indexOf(S.tr) > -1) pickTrain(s);
    if (S.tr == null) { box.innerHTML = '<div class="ea-empty"><b>Все ' + s.items.length + ' вопросов выучены 🎉</b>Можно пройти заново<br><div role="button" tabindex="0" class="ea-btn" data-a="reset">Начать заново</div></div>'; return; }
    var it = byN(s, S.tr);
    box.innerHTML = '<div class="ea-card"><div class="ea-qn">Осталось ' + left + " · вопрос " + it.n + '</div><h2 class="ea-q">' + esc(it.q) + "</h2>" +
      (S.show ? '<div class="ea-a">' + it.a + "</div>" : '<div class="ea-hint">Вспомните ответ, затем проверьте себя</div>') + "</div>" +
      (S.show ? '<div class="ea-nav"><div role="button" tabindex="0" data-a="again">↻ Ещё раз</div><div role="button" tabindex="0" class="ea-kn on" data-a="trknow">✓ Знаю</div></div>' :
        '<div class="ea-nav"><div role="button" tabindex="0" data-a="skip">Другой вопрос</div><div role="button" tabindex="0" class="ea-kn on" data-a="reveal">Показать ответ</div></div>');
  }

  /* ───────── события ───────── */
  function onClick(e) {
    var t = e.target.closest("[data-a]"); if (!t || t.classList.contains("dis")) return;
    var a = t.dataset.a, s = subj(S.sub);
    if (a === "close") return close();
    if (a === "back") return back();
    if (a === "sub") { S.sub = t.dataset.id; S.tab = "q"; S.q = ""; S.cur = null; S.tr = null; return render(); }
    if (!s) return;
    if (a === "tab") { S.tab = t.dataset.t; if (S.tab === "tr") { S.tr = null; S.show = false; } return render(); }
    if (a === "open") { S.y = body.scrollTop; S.cur = +t.dataset.n; return render(); }
    if (a === "prev" || a === "next") {
      var i = s.items.indexOf(byN(s, S.cur)) + (a === "next" ? 1 : -1);
      if (s.items[i]) { S.cur = s.items[i].n; render(); } return;
    }
    if (a === "known") { toggleKnown(s.id, S.cur); return render(); }
    if (a === "reveal") { S.show = true; return paintTrain(s); }
    if (a === "again") { var mm = miss(s.id); mm[S.tr] = (mm[S.tr] || 0) + 1; jset("ans:miss:" + s.id, mm); pickTrain(s); return paintTrain(s); }
    if (a === "skip") { pickTrain(s); return paintTrain(s); }
    if (a === "flt") { S.f = t.dataset.f; return render(); }
    if (a === "star") { toggleStar(s.id, S.cur); return render(); }
    if (a === "fs") { jset("ans:fs", (jget("ans:fs", 0) + 1) % FS.length); applyFs(); return; }
    if (a === "copy") { copyCard(s, t); return; }
    if (a === "trknow") { toggleKnown(s.id, S.tr, true); S.tr = null; return render(); }
    if (a === "reset") { if (confirm("Сбросить прогресс по этому предмету?")) { kset(s.id, []); S.tr = null; render(); } return; }
  }

  window.openAnswers = function (id) {
    loadData(function (ok) {
      if (!ok) { alert("Ответы на зачёт пока не добавлены или не удалось загрузить (нет сети)."); return; }
      openNow(id);
    });
  };
  function openNow(id) {
    build();
    S.cur = null; S.q = ""; S.tab = "q"; S.tr = null; S.show = false;
    S.sub = D.length === 1 ? D[0].id : (id && subj(id) ? id : null);
    root.classList.remove("ea-hide");
    document.documentElement.classList.add("lb-lock");
    try { if (!(history.state && history.state.ans)) history.pushState({ ans: 1 }, ""); } catch (e) {}
    render(); body.scrollTop = 0;
  }
})();
