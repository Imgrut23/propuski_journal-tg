(function(){"use strict";
// Удобства для мыши: колесо прокручивает горизонтальные ленты (дни, чипы, таблицы).
if(!window.matchMedia||!matchMedia("(hover:hover) and (pointer:fine)").matches)return;
function hscroller(el){for(;el&&el!==document.body;el=el.parentElement){var cs=getComputedStyle(el);if(/(auto|scroll)/.test(cs.overflowX)&&el.scrollWidth>el.clientWidth+1&&!(/(auto|scroll)/.test(cs.overflowY)&&el.scrollHeight>el.clientHeight+1))return el}return null}
document.addEventListener("wheel",function(e){
 if(e.ctrlKey||e.shiftKey||e.deltaX!==0||e.deltaY===0)return;
 var el=hscroller(e.target);if(!el)return;
 var max=el.scrollWidth-el.clientWidth,x=el.scrollLeft;
 if((e.deltaY>0&&x>=max-1)||(e.deltaY<0&&x<=0))return;
 el.scrollLeft=x+e.deltaY;e.preventDefault()
},{passive:false});
})();
