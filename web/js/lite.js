(function(){"use strict";
/* плавно показываем только то, по чему перешли: вкладку или окно */
document.addEventListener("click",function(){setTimeout(function(){
  [].forEach.call(document.querySelectorAll("body > div, body > main > *, body > div > section"),function(el){
    var on=el.offsetParent!==null||getComputedStyle(el).display!=="none"&&getComputedStyle(el).visibility!=="hidden";
    if(on&&el.__off){el.classList.remove("lite-in");void el.offsetWidth;el.classList.add("lite-in")}
    el.__off=!on;
  })},0)},true);
})();
(function(){"use strict";var r=document.documentElement,K="lite:";
function get(k){try{return localStorage.getItem(K+k)||""}catch(e){return""}}
function set(k,v){try{localStorage.setItem(K+k,v)}catch(e){}}
function apply(){var t=get("theme");if(t&&r.getAttribute("data-theme")!==t)r.setAttribute("data-theme",t);document.body.style.zoom=get("big")?"1.12":""}
new MutationObserver(apply).observe(r,{attributes:true,attributeFilter:["data-theme"]});apply();
function open(){var o=document.getElementById("liteSet");if(o)o.remove();o=document.createElement("div");o.id="liteSet";o.className="lite-in";
o.innerHTML='<div><h3>Настройки</h3><p>Тема</p><nav><button data-t="">Авто</button><button data-t="light">Светлая</button><button data-t="dark">Тёмная</button></nav><button data-a="big">Крупный текст: '+(get("big")?"вкл":"выкл")+'</button><button data-a="upd">Обновить сайт</button><button data-a="x">Готово</button></div>';
o.querySelector('[data-t="'+get("theme")+'"]').className="on";
o.onclick=function(e){var b=e.target.closest("button");if(e.target===o){o.remove();return}if(!b)return;var t=b.getAttribute("data-t"),a=b.getAttribute("data-a");
if(t!==null){set("theme",t);if(!t){location.reload();return}apply();open()}
else if(a==="big"){set("big",get("big")?"":"1");apply();open()}
else if(a==="upd"){Promise.resolve(window.caches&&caches.keys().then(function(k){return Promise.all(k.map(function(n){return caches.delete(n)}))})).then(function(){location.reload()})}
else o.remove()};
document.body.appendChild(o)}
document.addEventListener("click",function(e){if(e.target.closest&&e.target.closest("#stTile"))setTimeout(open,60)},true);
})();
