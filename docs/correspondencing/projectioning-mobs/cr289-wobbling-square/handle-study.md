# Keep the handle · Documentary study

[Finding and HEEx proposal](understage.md). Save the first listing as `Understage.html` and open it in a browser. Everything is in the one file. The trial runs in memory and makes no material or account changes. The optional second listing is the browser replay with Python Playwright and Chromium. It serves only the trial directory on a loopback port during verification.

## Understage.html

````html
<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Keep the handle · Understage</title>
<style>
*{box-sizing:border-box}body{margin:0;background:#faf5e9;color:#14333c;font:16px/1.45 system-ui}main{max-width:1180px;margin:auto;padding:25px}header,footer,.row{display:flex;align-items:center;flex-wrap:wrap;gap:7px}header,footer{justify-content:space-between}small,b,dt{font:700 13px/1.5 ui-monospace,monospace;letter-spacing:.02em}b,dt{color:#196256}h1{font:clamp(36px,5vw,58px)/1.1 Georgia;margin:17px 0 6px}p{margin:7px 0 16px}button,select{cursor:pointer;background:#fffdf8;color:#14333c;border:1px solid #9ab1b2;padding:10px;border-radius:7px;font:600 14px system-ui;min-height:43px}button:enabled:hover{border-color:#197563}button:disabled{opacity:.46;cursor:default}button:focus-visible,select:focus-visible,input:focus-visible{outline:3px solid #ba6523;outline-offset:2px}.primary,button[aria-pressed=true]{background:#16594e;border-color:#16594e;color:white}#go:enabled{background:#ffce7c;color:#16383e}
.grid{display:grid;grid-template-columns:minmax(0,1.9fr) minmax(315px,1fr);gap:20px;margin:16px 0}aside{background:#e7efe8;padding:18px;border-radius:12px}h2{font:28px Georgia;margin:0 0 10px}input{width:100%;accent-color:#126e61;padding:0;margin:0;min-height:32px}label{display:block;font-size:14px;margin-top:10px;font-weight:600}output{float:right;font:16px ui-monospace,monospace}#sheet{display:block;border-radius:12px;background:#102b35;touch-action:none;width:100%;user-select:none;cursor:grab}#sheet:active{cursor:grabbing}#out{margin:10px 0;color:#18473f;font-weight:550}dl{display:grid;grid-template-columns:repeat(3,1fr);margin:0 0 18px;padding:12px;border-block:1px solid #abc4c0;gap:12px}dd{margin:5px 0;font-size:15px}footer{font-size:14px;color:#345967}hr{border:0;border-top:1px solid #aec5bc;margin:16px 0}summary{font-weight:600;cursor:pointer;padding:9px 0}
@media(max-width:800px){main{padding:14px}.grid{display:block}aside{margin-top:12px}dl{grid-template-columns:1fr}small{font-size:11px}}
</style></head><body><main>
<header><b>PROJECTIONING　/　UNDERSTAGE</b><small>CR-289　·　PRETEND ONLY　·　TURN 0</small></header>
<h1>Keep the handle</h1>
<p>Take hold away from CENTER. Move the gold ring. Change your Regard and find the same piece of the COB.</p>
<div class="row"><button data-view="0">Seated</button><button data-view="1">Oblique</button><button data-view="2">From across</button><button id="reset">Original HERE</button></div>
<div class="grid"><div><svg id="sheet" viewBox="0 0 700 484" role="img" aria-label="Reference square, fixed Diagonal B, original point and movable off-center handle"></svg>
<p id="out" role="status" aria-live="polite"></p></div>
<aside><h2>Lock one relation</h2>
<div class="row"><button data-lock="0">Along</button><button data-lock="1">Across</button><button data-lock="2">Fold</button></div>
<label>Along · U <output id="u"></output><input type="range" min="-1.35" max="1.35" step=".005" id="r0"></label>
<label>Across · V <output id="v"></output><input type="range" min="-1.35" max="1.35" step=".005" id="r1"></label>
<label>Fold · upper right <output id="z"></output><input type="range" min="0" max=".01" step=".0001" id="r2"></label>
<div class="row"><button id="give">Give +.010</button><button id="flat">Flatten</button><button id="lift">Lift</button></div>
<hr><h2>From this view</h2>
<div class="row"><button id="clasp" class="primary">RE-CLASP</button><button id="go">PRETEND RE-STEP</button></div>
<div class="row" style="margin-top:9px"><button id="back">BACK HERE</button><button id="undo">Undo step</button></div>
<p id="count"></p></aside></div>
<dl><div><dt>Original Door address</dt><dd>+.125, −.100 · elected in B</dd></div><div><dt>Handle on FOUR · local</dt><dd id="here"></dd></div><div><dt>Change along world UP</dt><dd id="rise"></dd></div></dl>
<details><summary>How this PRETEND works</summary>
<p>The reference mark is EARLINE’s example. Its original Door address stays put. The sliders move a proxy handle on FOUR. The tiny center dot on the piece stays offset from your ring. In the first two views mint marks Diagonal B and dashed gold marks Diagonal A. The third view looks back from the other side. This is a change of view, independent of the original B chart.</p>
<p>Drag from the gold ring or use the sliders by keyboard. With Fold free, use a second finger to close the gap or adjust the Fold slider. Locking changes which quantity must stay put. Lift leaves the preview. A miss or cancelled drag preserves the previous mark. View changes preserve a clasp. A new edit needs a fresh clasp.</p>
<p>RE-CLASP retains this local trial. PRETEND RE-STEP makes it the next starting point in memory. BACK HERE restores the latest starting point, Undo step restores the preceding one and Original HERE resets the study. There is no connection to Phoenix or real authority. The toy COB, handle offsets and gain are illustrative. The Fold rotates the moving half around B. The drawing magnifies the normal component 20 times. Numerical readings keep true scale.</p></details>
<footer><span>Model Eye 1.63 · civic CENTER 2.40 · a .77 difference in world height</span><span>No physical calibration or material step</span></footer>
</main>
<script>
const $=id=>document.getElementById(id),el=$('sheet'),origin=[.125,-.1,0],views=['SEATED','OBLIQUE','FROM ACROSS'],names=['Along','Across','Fold']
let q=[...origin],prior=[[...origin]],lock=2,view=0,clasp=null,drag=null,touches=new Map(),msg='Drag the ring. The dot is the COB’s center. The outline stays at the last starting point.'
const add=(a,b)=>a.map((v,i)=>v+b[i]),sub=(a,b)=>a.map((v,i)=>v-b[i]),fmt=(v,k=4)=>(Math.abs(v)<1e-11?0:v).toFixed(k),str=p=>p.map(n=>fmt(n,6)).join('  ·  ')
function leaf([u,v],d,moving=u+v>0){
 let a=moving?Math.asin(d/(Math.SQRT2*Math.cos(Math.PI/8))):0,k=(u+v)*(Math.cos(a)-1)/2
 return [u+k,v+k,(u+v)*Math.sin(a)/Math.SQRT2]
}
function project([u,v,h]){
 let z=h*20
 return [[350+93*u,239-93*v-93*z],[350+105*u+39*v,242+17*u-68*v-100*z],[350-93*u,239-93*v+93*z]][view]
}
const xy=(x,d=q[2],m)=>project(leaf(x,d,m)),svg=(tag,s)=>'<'+tag+' '+s+'/>'
const line=(a,b,c,w=1.5,ds='')=>svg('line','x1="'+a[0]+'" y1="'+a[1]+'" x2="'+b[0]+'" y2="'+b[1]+'" stroke="'+c+'" stroke-width="'+w+'" stroke-dasharray="'+ds+'"')
const circ=(p,r,c,s='none',w=2)=>svg('circle','cx="'+p[0]+'" cy="'+p[1]+'" r="'+r+'" fill="'+c+'" stroke="'+s+'" stroke-width="'+w+'"')
const polygon=(t,c,k,w=1.5)=>svg('polygon','points="'+t.map(p=>p.join(',')).join(' ')+'" fill="'+c+'" stroke="'+k+'" stroke-width="'+w+'"')
const txt=(x,y,t,c)=>'<text x="'+x+'" y="'+y+'" fill="'+c+'" font-family="system-ui" font-weight="600" font-size="16">'+t+'</text>'
const gold='#ffca75',mint='#7fe4c5',blue='#96cdfa',paper='#f6f3df'
function body(a,isHome){
 let [u,v,d]=a,pt=(x,y)=>xy([u+x,v+y],d,u+v>0)
 let shape=[[-.48,-.17],[.14,-.17],[.14,.32],[-.48,.32]].map(v=>pt(...v))
 return polygon(shape,isHome?'none':'#753f27',isHome?blue:gold,2)+circ(pt(-.17,.075),4,isHome?blue:paper)+circ(pt(0,0),isHome?17:11,'none',isHome?blue:gold,3)
}
function draw(){
 const place=x=>xy(x),a=place([-2,2]),b=place([2,-2]),top=place([2,2]),bot=place([-2,-2]),p=place(q)
 let g=polygon([a,b,bot],'#1c394b','#7193a2')+polygon([a,b,top],'#214f50',mint)
 for(let i=-2;i<=2;i++){
  for(let [x,y] of [[[i,-2],[i,2]],[[-2,i],[2,i]]]){
   let m=place(x[0]===y[0]?[i,-i]:[-i,i])
   g+=line(place(x),m,'#42636c',1)+line(m,place(y),'#42636c',1)
  }
 }
 g+=line(a,b,mint,2.4)+line(bot,[350,view===1?242:239],gold,1.5,'6 6')+line([350,view===1?242:239],top,gold,1.5,'6 6')
 g+=txt(a[0]-9,a[1]-9,'B',mint)+txt(bot[0]-9,bot[1]+21,'A',gold)
 g+=body(prior.at(-1),true)+body(q,false)+circ(p,4,gold)
 if(clasp)g+=circ(p,21,'none',mint,3)
 g+=txt(18,26,views[view],paper)+txt(520,26,clasp?'RE-CLASPED':'PREVIEW',clasp?mint:gold)+txt(18,468,'TURN 0',mint)+txt(479,468,'Normal depth × 20',blue)
 el.innerHTML=g
 document.querySelectorAll('[data-lock]').forEach(x=>x.setAttribute('aria-pressed',+x.dataset.lock===lock))
 document.querySelectorAll('[data-view]').forEach(x=>x.setAttribute('aria-pressed',+x.dataset.view===view))
 for(let i=0;i<3;i++){$('r'+i).value=q[i];$('r'+i).disabled=i===lock;$('uvz'[i]).value=fmt(q[i])}
 $('give').disabled=$('flat').disabled=lock===2
 $('go').disabled=!clasp;$('undo').disabled=prior.length===1
 let h=leaf(q,q[2]);$('here').textContent=str(add(h,[2,2,0]));$('rise').textContent=fmt(.5130441023431512*(h[1]-q[1])-.8583622481510413*h[2],8)+' · Fold only'
 $('out').textContent=msg;$('count').textContent='Local step '+(prior.length-1)+' · '+names[lock]+' fixed'
}
function edit(i,n){if(lock!==i&&q[i]!==n){q[i]=n;clasp=null}}
function update(t){msg=t;draw()}
function end(){drag=null;touches.clear()}
for(let i=0;i<3;i++){
 $('r'+i).oninput=e=>{end();edit(i,+e.target.value);update('Same handle. '+names[lock]+' stays fixed.')}
 document.querySelector('[data-view="'+i+'"]').onclick=()=>{end();view=i;update('Only your Regard changed. The point and clasp stay put.')}
 document.querySelector('[data-lock="'+i+'"]').onclick=()=>{end();lock=i;update(names[i]+' fixed here. Play with the other two.')}
}
$('give').onclick=()=>{end();edit(2,.01);update(q[0]+q[1]>0?'The moving leaf carries the handle.':'The mark lies on the fixed leaf or on B.')}
$('flat').onclick=()=>{end();edit(2,0);update('Flat again. Your two offsets remain.')}
$('lift').onclick=()=>{end();update('Contact ended. Your point remains available. No step followed.')}
$('clasp').onclick=()=>{end();clasp=[...q];update('RE-CLASPED at this point. Look from another side or take one PRETEND step.')}
$('go').onclick=()=>{end();if(!clasp)return;prior.push([...clasp]);clasp=null;update('One local step. The same mark is now your starting point.')}
function restore(){end();q=[...prior.at(-1)];clasp=null;update('This starting point is back. Your view stays here.')}
$('back').onclick=restore;$('undo').onclick=()=>{if(prior.length>1)prior.pop();restore()};$('reset').onclick=()=>{prior=[[...origin]];restore()}
function at(e){let p=new DOMPoint(e.clientX,e.clientY).matrixTransform(el.getScreenCTM().inverse());return [p.x,p.y]}
const span=()=>Math.hypot(...sub(...touches.values()))
el.onpointerdown=e=>{
 if(touches.size>=2)return
 let a=at(e),p=xy(q)
 if(!drag){
  if(Math.hypot(...sub(a,p))>35)return update('Miss. Take the gold ring. The return line A stays visible.')
  drag={before:[...q],saved:clasp,off:sub(a,p)}
 }
 touches.set(e.pointerId,a);el.setPointerCapture(e.pointerId)
 if(touches.size===2){drag.span=span();drag.z=q[2]}
 update('Holding this mark. Move, pinch or lift.')
}
el.onpointermove=e=>{
 if(!drag||!touches.has(e.pointerId))return
 let a=at(e);touches.set(e.pointerId,a)
 if(touches.size===2){
  edit(2,Math.max(0,Math.min(.01,drag.z+(drag.span-span())*.0001)))
  return update(lock===2?'Fold is locked. Release and choose another lock to pinch.':'Pinch adjusts the Fold. The handle keeps its place on the leaf.')
 }
 let p=sub(a,drag.off)
 for(let moving of [true,false]){
  let o=xy([0,0],q[2],moving),[x,y]=sub(p,o),[u,v]=sub(xy([1,0],q[2],moving),o),[w,z]=sub(xy([0,1],q[2],moving),o),det=u*z-w*v
  let t=[(x*z-w*y)/det,(u*y-x*v)/det]
  if(lock<2)t[lock]=q[lock]
  if((t[0]+t[1]>0)!==moving)continue
  if(t.some(n=>Math.abs(n)>1.35))return update('Outside the trial limits. Last valid point retained.')
  edit(0,t[0]);edit(1,t[1]);break
 }
 update(names[lock]+' stays fixed. The COB follows at the same offset.')
}
el.onpointerup=e=>{if(!touches.has(e.pointerId))return;end();update('Lifted. Your point stays. RE-CLASP is available.')}
function cancel(){if(drag){q=drag.before;clasp=drag.saved;end();update('Contact cancelled. Previous point restored.')}}
el.onpointercancel=cancel;el.onlostpointercapture=e=>{if(touches.has(e.pointerId))cancel()};window.onblur=cancel
draw()
</script></body></html>
````

## undercheck.py

````python
from pathlib import Path
import os
from playwright.sync_api import sync_playwright
from http.server import ThreadingHTTPServer,SimpleHTTPRequestHandler
from threading import Thread
D=Path(__file__).resolve().parent
os.chdir(D)
class Handler(SimpleHTTPRequestHandler):
 def log_message(self,*args): pass
server=ThreadingHTTPServer(('127.0.0.1',0),Handler)
Thread(target=server.serve_forever,daemon=True).start()
url='http://127.0.0.1:'+str(server.server_port)+'/Understage.html'
with sync_playwright() as w:
 b=w.chromium.launch(executable_path='/usr/bin/chromium',args=['--no-sandbox'])
 p=b.new_page(viewport={'width':1250,'height':930},has_touch=True)
 errors=[]
 p.on('pageerror',lambda e: errors.append(str(e)[:160]))
 p.set_default_timeout(6500)
 p.goto(url)
 print('startup',errors,p.title(),flush=True)
 def js(x):return p.evaluate(x)
 def op(x):p.locator(x).click()
 def drag(x,y):
  px,py=js("()=>{let r=el.getBoundingClientRect(),[x,y]=xy(q);return [r.x+x*r.width/700,r.y+y*r.height/484]}")
  p.mouse.move(px,py);p.mouse.down();p.mouse.move(px+x,py+y,steps=6);p.mouse.up()
 def setup(v,l):
  op('[data-view="'+str(v)+'"]');op('[data-lock="'+str(l)+'"]')
 for v in range(3):
  for l in range(3):
   setup(v,l);before=js('[...q]');drag(49,-27)
   assert js('q[lock]')==before[l] and js('[...q]')!=before
   if l!=2:op('#give')
   op('#lift');op('#clasp');posed=js('[...q]');setup((v+1)%3,l)
   assert js('clasp')==posed
   op('#go');assert js('prior.length===2 && !clasp')
   op('#undo');assert js('q')==before
 setup(1,2);drag(63,-37);setup(1,0);op('#give');op('#clasp')
 p.screenshot(path="handle.png")
 p.locator('#r1').press('ArrowRight');assert js('!clasp');op('#back')
 p.mouse.click(125,335);assert js('q[0]===.125')
 client=p.context.new_cdp_session(p)
 def touch(kind,d):
  x,y=xy
  client.send('Input.dispatchTouchEvent',{'type':kind,'touchPoints':[] if d==0 else [{'x':x,'y':y,'id':0},{'x':x+d,'y':y,'id':1}]})
 xy=js("()=>{let r=el.getBoundingClientRect(),[x,y]=xy(q);return [r.x+x*r.width/700,r.y+y*r.height/484]}")
 for ev in ['touchCancel','touchEnd']:
  touch('touchStart',140);touch('touchMove',20);p.wait_for_function('q[2]>.008');touch(ev,0)
  p.wait_for_function('!drag')
  if ev=='touchCancel':assert js('q[2]===0')
  else:assert js('q[2]>.008')
 for w in [390,320]:
  p.set_viewport_size({'width':w,'height':820});assert js('document.documentElement.scrollWidth<=innerWidth+1')
 assert not errors,errors
 print('PASS. Three views × three locks, pointer, key edit, view through clasp, step, undo, touch pinch, cancel, lift and small screens.')
 b.close()
server.shutdown()
````

## Observed here

```text
startup [] Keep the handle · Understage
PASS. Three views × three locks, pointer, key edit, view through clasp, step, undo, touch pinch, cancel, lift and small screens.
```
