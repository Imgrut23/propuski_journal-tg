// Анонимный вход в Firebase и автоматическая подстановка ?auth=<токен> во все запросы к Realtime Database.
// Подключается в index.html ПЕРЕД остальными скриптами, поэтому код приложения менять не нужно.
(function () {
  "use strict";
  // Web API Key: Firebase Console → Настройки проекта → Общие → «Ключ API для веба». Он не секретный.
  var API_KEY = "AIzaSyBfozHTn2b83IuxHiYGaaozm-dfFM1Zrmc";
  var DB_HOST = "propuski-791e4-default-rtdb.europe-west1.firebasedatabase.app";
  var LS_KEY = "fb:anon";

  if (!window.fetch || window.__fbAuth) return;
  var nativeFetch = window.fetch.bind(window);
  var st = null, pending = null;

  function load() { try { return JSON.parse(localStorage.getItem(LS_KEY) || "null"); } catch (e) { return null; } }
  function save(o) { try { localStorage.setItem(LS_KEY, JSON.stringify(o)); } catch (e) {} }
  function valid(o) { return o && o.idToken && Date.now() < o.exp - 60000; }

  function obtain() {
    var cur = st || load();
    var viaRefresh = cur && cur.refreshToken
      ? nativeFetch("https://securetoken.googleapis.com/v1/token?key=" + API_KEY, {
          method: "POST",
          headers: { "Content-Type": "application/x-www-form-urlencoded" },
          body: "grant_type=refresh_token&refresh_token=" + encodeURIComponent(cur.refreshToken)
        }).then(function (r) { return r.ok ? r.json() : Promise.reject(); })
          .then(function (j) { return { idToken: j.id_token, refreshToken: j.refresh_token, expiresIn: j.expires_in }; })
      : Promise.reject();
    return viaRefresh.catch(function () {
      return nativeFetch("https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=" + API_KEY, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ returnSecureToken: true })
      }).then(function (r) { return r.ok ? r.json() : Promise.reject(); });
    }).then(function (j) {
      st = { idToken: j.idToken, refreshToken: j.refreshToken, exp: Date.now() + (parseInt(j.expiresIn, 10) || 3600) * 1000 };
      save(st);
      return st.idToken;
    });
  }

  function token(force) {
    if (!force) {
      if (!st) st = load();
      if (valid(st)) return Promise.resolve(st.idToken);
    }
    if (!pending) pending = obtain().then(function (t) { pending = null; return t; }, function () { pending = null; return null; });
    return pending;
  }

  function isDb(u) { try { return new URL(u, location.href).host === DB_HOST; } catch (e) { return false; } }
  function withAuth(input, t) {
    var url = new URL(typeof input === "string" ? input : input.url, location.href);
    url.searchParams.set("auth", t);
    return typeof input === "string" || input instanceof URL ? url.toString() : new Request(url.toString(), input);
  }

  window.fetch = function (input, init) {
    var raw = typeof input === "string" ? input : input && input.url ? input.url : String(input);
    if (!isDb(raw)) return nativeFetch(input, init);
    var src = input instanceof Request ? input.clone() : input;
    return token(false).then(function (t) {
      if (!t) return nativeFetch(input, init);
      return nativeFetch(withAuth(input, t), init).then(function (res) {
        if (res.status !== 401) return res;
        return token(true).then(function (t2) { return t2 ? nativeFetch(withAuth(src, t2), init) : res; });
      });
    });
  };
  window.__fbAuth = { token: token };
})();
