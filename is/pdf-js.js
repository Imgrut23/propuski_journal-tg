// ── pdfJs ──
(function() {
  "use strict";
  var p = function(o) {
    return document.getElementById(o);
  }, w = ["\u0432\u0441", "\u043F\u043D", "\u0432\u0442", "\u0441\u0440", "\u0447\u0442", "\u043F\u0442", "\u0441\u0431"], v = ["\u044F\u043D\u0432\u0430\u0440\u044F", "\u0444\u0435\u0432\u0440\u0430\u043B\u044F", "\u043C\u0430\u0440\u0442\u0430", "\u0430\u043F\u0440\u0435\u043B\u044F", "\u043C\u0430\u044F", "\u0438\u044E\u043D\u044F", "\u0438\u044E\u043B\u044F", "\u0430\u0432\u0433\u0443\u0441\u0442\u0430", "\u0441\u0435\u043D\u0442\u044F\u0431\u0440\u044F", "\u043E\u043A\u0442\u044F\u0431\u0440\u044F", "\u043D\u043E\u044F\u0431\u0440\u044F", "\u0434\u0435\u043A\u0430\u0431\u0440\u044F"];
  function x() {
    return (window.HZ_EXAMS || {})[GROUP] || [];
  }
  function b(o) {
    var e = /* @__PURE__ */ new Date(o + "T12:00");
    return w[e.getDay()] + ", " + e.getDate() + " " + v[e.getMonth()];
  }
  function m(o) {
    var e = Math.abs(o) % 100, a = e % 10;
    return e > 10 && e < 20 ? "\u0434\u043D\u0435\u0439" : a === 1 ? "\u0434\u0435\u043D\u044C" : a > 1 && a < 5 ? "\u0434\u043D\u044F" : "\u0434\u043D\u0435\u0439";
  }
  function y() {
    var o = p("from").value, e = p("to").value, a = o || e, h = stats(o, e, !!a), c = Object.keys(h).map(function(t) {
      var n = h[t].by;
      return { n: t, pn: n.\u041F\u041D || 0, b: n.\u0411 || 0, up: n.\u0423\u041F || 0, sb: n.\u0421\u0411 || 0, om: n.\u041E\u041C || 0, c: n.\u0426 || 0, tot: h[t].tot };
    });
    c.sort(function(t, n) {
      return n.pn - t.pn || n.tot - t.tot || t.n.localeCompare(n.n, "ru");
    });
    var s = function(t) {
      return c.reduce(function(n, f) {
        return n + f[t];
      }, 0);
    }, i = /* @__PURE__ */ new Date(), l = new Date(i.getFullYear(), i.getMonth(), i.getDate()), D = a ? "\u0441 " + (o ? fmt(o) : "\u043D\u0430\u0447\u0430\u043B\u0430") + " \u043F\u043E " + fmt(e || workDate()) : "\u0437\u0430 \u0432\u0441\u0451 \u0432\u0440\u0435\u043C\u044F", k = c.filter(function(t) {
      return t.pn > 0;
    }).slice(0, 3).map(function(t) {
      return esc(t.n) + " \u2014 " + t.pn + " \u0447";
    }).join("; ") || "\u043F\u0440\u043E\u0433\u0443\u043B\u043E\u0432 \u043D\u0435\u0442", d = function(t) {
      return '<td class="n">' + (t || "") + "</td>";
    }, z = c.map(function(t, n) {
      return "<tr" + (t.pn ? ' class="pn"' : "") + "><td>" + (n + 1) + '</td><td class="l">' + esc(t.n) + "</td>" + d(t.pn / 2) + d(t.pn) + d(t.b) + d(t.up) + d(t.sb) + d(t.om) + d(t.c) + '<td class="n b">' + t.tot + "</td></tr>";
    }).join(""), R = '<tr class="t"><td></td><td class="l">\u0418\u0442\u043E\u0433\u043E</td><td class="n">' + s("pn") / 2 + '</td><td class="n">' + s("pn") + '</td><td class="n">' + s("b") + '</td><td class="n">' + s("up") + '</td><td class="n">' + s("sb") + '</td><td class="n">' + s("om") + '</td><td class="n">' + s("c") + '</td><td class="n b">' + s("tot") + "</td></tr>", g = "", u = x();
    if (u.length) {
      var r = u.filter(function(t) {
        return /* @__PURE__ */ new Date(t[0] + "T12:00") >= l;
      })[0], U = r ? "\u0411\u043B\u0438\u0436\u0430\u0439\u0448\u0435\u0435: " + esc(r[2].toLowerCase()) + " \u043F\u043E \u0434\u0438\u0441\u0446\u0438\u043F\u043B\u0438\u043D\u0435 \xAB" + esc(r[3]) + "\xBB, " + b(r[0]) + " \xB7 \u0434\u043E \u043D\u0435\u0433\u043E " + Math.round((/* @__PURE__ */ new Date(r[0] + "T12:00") - l) / 864e5) + " " + m(Math.round((/* @__PURE__ */ new Date(r[0] + "T12:00") - l) / 864e5)) : "\u0412\u0441\u0435 \u0437\u0430\u0447\u0451\u0442\u044B \u0438 \u044D\u043A\u0437\u0430\u043C\u0435\u043D\u044B \u043F\u0440\u043E\u0439\u0434\u0435\u043D\u044B.";
      g = "<h2>\u0417\u0430\u0447\u0451\u0442\u044B \u0438 \u044D\u043A\u0437\u0430\u043C\u0435\u043D\u044B \xB7 \u0433\u0440\u0443\u043F\u043F\u0430 " + esc(grpTitle(GROUP)) + '</h2><p class="s">' + U + '</p><table><thead><tr><th class="l">\u0414\u0430\u0442\u0430</th><th>\u0412\u0440\u0435\u043C\u044F</th><th class="l">\u0412\u0438\u0434</th><th class="l">\u0414\u0438\u0441\u0446\u0438\u043F\u043B\u0438\u043D\u0430</th><th class="l">\u041F\u0440\u0435\u043F\u043E\u0434\u0430\u0432\u0430\u0442\u0435\u043B\u044C, \u0430\u0443\u0434\u0438\u0442\u043E\u0440\u0438\u044F</th><th>\u041E\u0441\u0442\u0430\u043B\u043E\u0441\u044C</th></tr></thead><tbody>' + u.map(function(t) {
        var n = Math.round((/* @__PURE__ */ new Date(t[0] + "T12:00") - l) / 864e5), f = n < 0 ? "\u043F\u0440\u043E\u0448\u043B\u043E" : n === 0 ? "\u0441\u0435\u0433\u043E\u0434\u043D\u044F" : n + " " + m(n);
        return '<tr class="' + (t[2] === "\u042D\u043A\u0437\u0430\u043C\u0435\u043D" ? "ex" : "") + '"><td class="l">' + b(t[0]) + "</td><td>" + esc(t[1]) + '</td><td class="l">' + esc(t[2]) + (t[5] ? "*" : "") + '</td><td class="l">' + esc(t[3]) + '</td><td class="l">' + esc(t[4]) + "</td><td>" + f + "</td></tr>";
      }).join("") + '</tbody></table><p class="s">* \u0434\u0430\u0442\u0430 \u0442\u0440\u0435\u0431\u0443\u0435\u0442 \u043F\u043E\u0434\u0442\u0432\u0435\u0440\u0436\u0434\u0435\u043D\u0438\u044F.</p>';
    }
    var M = '@page{size:A4;margin:12mm}*{box-sizing:border-box}body{font:11.5px/1.4 -apple-system,"Segoe UI",Roboto,Arial,sans-serif;color:#1d2330;margin:0}h1{font-size:19px;margin:0 0 2px}h2{font-size:14px;margin:20px 0 6px;page-break-after:avoid}.s{margin:3px 0 8px;color:#555}table{width:100%;border-collapse:collapse;margin-top:4px}th,td{border:1px solid #cfd3da;padding:3px 5px;text-align:center}th{background:#eef0f4;font-weight:600;font-size:10.5px}.l{text-align:left}tr{page-break-inside:avoid}tr.pn td{background:#fdeceb}tr.ex td{font-weight:600}tr.t td{background:#eef0f4;font-weight:700}td.b{font-weight:700}.sm{display:flex;gap:18px;flex-wrap:wrap;margin:8px 0}.sm div{border:1px solid #cfd3da;border-radius:6px;padding:5px 10px}.sm b{display:block;font-size:15px}.f{margin-top:14px;color:#888;font-size:10px}', O = function() {
      return "";
    };
    return '<!doctype html><html lang="ru"><head><meta charset="utf-8"><title>\u041E\u0442\u0447\u0451\u0442 \u043F\u043E \u043F\u0440\u043E\u043F\u0443\u0441\u043A\u0430\u043C \xB7 ' + esc(grpTitle(GROUP)) + '</title><meta name="viewport" content="width=device-width,initial-scale=1"><style>' + M + "</style></head><body><h1>\u041E\u0442\u0447\u0451\u0442 \u043F\u043E \u043F\u0440\u043E\u043F\u0443\u0441\u043A\u0430\u043C \xB7 \u0433\u0440\u0443\u043F\u043F\u0430 " + esc(grpTitle(GROUP)) + '</h1><p class="s">\u041F\u0435\u0440\u0438\u043E\u0434: ' + D + (a ? "" : " (\u0441 \u0443\u0447\u0451\u0442\u043E\u043C \u0440\u0430\u043D\u0435\u0435 \u0432\u043D\u0435\u0441\u0451\u043D\u043D\u044B\u0445 \u0447\u0430\u0441\u043E\u0432)") + " \xB7 \u0441\u0444\u043E\u0440\u043C\u0438\u0440\u043E\u0432\u0430\u043D " + i.toLocaleDateString("ru-RU") + '</p><div class="sm"><div><b>' + c.length + "</b>\u0441\u0442\u0443\u0434\u0435\u043D\u0442\u043E\u0432</div><div><b>" + s("pn") + " \u0447</b>\u043F\u0440\u043E\u0433\u0443\u043B\u044B (\u041F\u041D)</div><div><b>" + s("pn") / 2 + "</b>\u043F\u0430\u0440 \u043F\u0440\u043E\u0433\u0443\u043B\u043E\u0432</div><div><b>" + s("tot") + ' \u0447</b>\u0432\u0441\u0435\u0433\u043E \u043F\u0440\u043E\u043F\u0443\u0441\u043A\u043E\u0432</div></div><p class="s">\u0411\u043E\u043B\u044C\u0448\u0435 \u0432\u0441\u0435\u0433\u043E \u043F\u0440\u043E\u0433\u0443\u043B\u043E\u0432: ' + k + '.</p><table><thead><tr><th>\u2116</th><th class="l">\u0421\u0442\u0443\u0434\u0435\u043D\u0442</th><th>\u041F\u0430\u0440 \u041F\u041D</th><th>\u041F\u041D, \u0447</th><th>\u0411, \u0447</th><th>\u0423\u041F, \u0447</th><th>\u0421\u0411, \u0447</th><th>\u041E\u041C, \u0447</th><th>\u0426, \u0447</th><th>\u0412\u0441\u0435\u0433\u043E, \u0447</th></tr></thead><tbody>' + z + R + '</tbody></table><p class="s">\u041F\u041D \u2014 \u043D\u0435\u0438\u0437\u0432\u0435\u0441\u0442\u043D\u0430 (\u043F\u0440\u043E\u0433\u0443\u043B), \u0411 \u2014 \u0431\u043E\u043B\u0435\u0437\u043D\u044C, \u0423\u041F \u2014 \u043F\u043E \u0437\u0430\u044F\u0432\u043B\u0435\u043D\u0438\u044E, \u0421\u0411 \u2014 \u0441\u043F\u043E\u0440\u0442\u0438\u0432\u043D\u044B\u0435 \u0441\u0431\u043E\u0440\u044B, \u041E\u041C \u2014 \u043E\u0431\u0449\u0435\u0441\u0442\u0432\u0435\u043D\u043D\u044B\u0435 \u043C\u0435\u0440\u043E\u043F\u0440\u0438\u044F\u0442\u0438\u044F, \u0426 \u2014 \u0426\u041A\u0412\u0420. 1 \u043F\u0430\u0440\u0430 = 2 \u0447\u0430\u0441\u0430.</p>' + g + "<script>onload=function(){setTimeout(function(){print()},400)}<\/script></body></html>";
  }
  function T(o) {
    var e = document.createElement("iframe");
    e.style.cssText = "position:fixed;right:0;bottom:0;width:0;height:0;border:0", document.body.appendChild(e);
    var a = e.contentWindow.document;
    a.open(), a.write(o), a.close(), setTimeout(function() {
      try {
        e.contentWindow.focus(), e.contentWindow.print();
      } catch {
      }
    }, 500), setTimeout(function() {
      e.remove();
    }, 6e4);
  }
  p("pdfBtn").onclick = function() {
    if (!(!me || !isHead || isGuest || isJourn())) {
      var o;
      try {
        o = y();
      } catch {
        window.hzToast && hzToast("\u041D\u0435 \u0443\u0434\u0430\u043B\u043E\u0441\u044C \u0441\u043E\u0431\u0440\u0430\u0442\u044C \u043E\u0442\u0447\u0451\u0442");
        return;
      }
      window.hzToast && hzToast("\u041E\u0442\u043A\u0440\u044B\u0432\u0430\u044E \u043E\u0442\u0447\u0451\u0442: \u0432\u044B\u0431\u0435\u0440\u0438\u0442\u0435 \xAB\u0421\u043E\u0445\u0440\u0430\u043D\u0438\u0442\u044C \u043A\u0430\u043A PDF\xBB");
      var e = URL.createObjectURL(new Blob([o], { type: "text/html;charset=utf-8" })), a = window.open(e, "_blank");
      a || T(o), setTimeout(function() {
        URL.revokeObjectURL(e);
      }, 12e4);
      try {
        logAct("\u0441\u0444\u043E\u0440\u043C\u0438\u0440\u043E\u0432\u0430\u043B PDF-\u043E\u0442\u0447\u0451\u0442 \u043F\u043E \u043F\u0440\u043E\u043F\u0443\u0441\u043A\u0430\u043C");
      } catch {
      }
    }
  };
})();
