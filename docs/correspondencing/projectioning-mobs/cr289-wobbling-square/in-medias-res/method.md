# Reopen the seated comparison · CR-289

[Return](return.md) · [Nine views](plates/) · [Input](source.json) · [Numerical witness](witness.json) · [Renderer readback](renderer.json)

The single local HTML file runs offline. Use Tab and Enter, arrow keys on the sliders, the seated surface, or two touches on the pinch pad. The pad compares two signed angles with a neutral band. Releasing relaxes to flat. Pointer cancellation restores the entering angle. Lift and Pause are separate study controls. A browser refresh clears example locks. Withdrawal in this tab uses session storage if available. These are examples with no authority to read live data.

The square in the paired views is a magnified part around CENTER. The seated panel shows a .30 × .20 Pocket in the local axes. The oblique panel shows .30 × .30 around the same origin with depth exaggerated. The angle figure enlarges the angle for legibility. The red × is a fixed refused footprint illustrating the route on A, including when an arbitrary click is refused. Save or inspect the accompanying numbers for precision. The Table drawing uses native A plan throughout. Changing display chart signs both addresses and the feet together. No camera calibration or force feedback is assumed.

## Rebuild outside the product tree

Place this Markdown file beside the accompanying source.json in an empty directory. Its [public ancestor](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/d1906a9b9539acc024ce1d85dc30cf47b495e99c/docs/correspondencing/projectioning-mobs/cr289-wobbling-square/source.json) has the same SHA-256 digest, 0f9f78d4cc616efa55476f29376c25ca6e7e4935c48bbdaf2ff6d4cec6503ebd. The [source index](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/d1906a9b9539acc024ce1d85dc30cf47b495e99c/docs/correspondencing/projectioning-mobs/cr289-wobbling-square/addresses.json) identifies the original readings. Changed behavior is pinned in the [Return](return.md). These listings constitute one independent documentary example.

```sh
python3 - <<'PY'
from pathlib import Path
import re
src = Path('method.md').read_text()
for file in ["frame.html","math.js","study.js","shapes.js","views.js","control.js","build.py","run.cjs","renderer.js","verify.js","test.py"]:
    text = src.split('\n### '+file+'\n\n',1)[1].split('\n',1)[1].split('\n````',1)[0]
    Path(file).write_text(text+'\n')
PY
python3 build.py
node run.cjs verify.js
```

Open In-medias-res.html. For the renderer probe, set PSM_REPO to the path of this repository with both pinned commits available. The probe extracts the methods from those Git objects, supplies public fields and substitutes drawing and element recorders. No LiveView, database or server enters that test. The optional browser test uses Python Playwright with /usr/bin/chromium and serves the example on loopback for the duration of the test.

```sh
node run.cjs renderer.js
python3 test.py
```

## Results

```text
PASS. Two pinned renderers, five states each, returned Bar absent. Changed ordinary diagram shows only the center dot on Return.
PASS Chromium 156.0.8078.79 · keyboard and pointer, same and different previews, reciprocal cases, elected ZERO, early lift, cancellation, two touches, Return, release, mock withdrawal, reopen, SVG and widths 1280/390/320.
PASS 6 × 3 signed Fold cases, 6 election courses, both inverses and boundary comparisons, cloth, coil, optics and 9 views.
```

The renderer trial uses the B election and an A preview from the reported discrepancy. Both chart orders run in the separate numerical and browser study. Numeric tolerance for the comparisons is 1e−9 EX-TENT. The unrounded values in the JSON supply the numerical record. The W/M example is rounded at [its separate source](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/3f945fc7c3d9bc1fa259f91e677b89f270237bc6/docs/engineering/hardening-appliance-hallway/earline-tail-cr289-entering.md#L28-L36). A reversed coil with the original indices is a prepared ordering comparison. No drive, signaling or installed support is inferred.

## Listings

### frame.html

````html
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Where the Cross holds · CR-289</title><style>
*{box-sizing:border-box}body{margin:0;background:#f9f5eb;color:#13313a;font:16px/1.46 system-ui,sans-serif}main{max-width:1170px;margin:auto;padding:21px 30px 45px}
header,.row,footer{display:flex;align-items:center;gap:8px;flex-wrap:wrap}header,footer{justify-content:space-between}header{border-bottom:1px solid #aabeb7;padding-bottom:12px}
b,dt,small{font:650 13px/1.5 ui-monospace,monospace;letter-spacing:.035em;color:#155950}h1,h2{font:normal clamp(35px,4vw,54px)/1.1 Georgia,serif;margin:18px 0 6px}h2{font-size:29px}p{margin:5px 0 12px}
button,select,a{font:600 14px system-ui;cursor:pointer;min-height:43px;background:#fffdf8;color:#12343f;padding:10px 13px;border:1px solid #a8bdb6;border-radius:7px}button:enabled:hover,select:hover{border-color:#146455;background:#ecf2e8}.main,button[aria-pressed=true],.main:enabled:hover{background:#14584e;color:white;border-color:#14584e}button:disabled{opacity:.5;cursor:default}button:focus-visible,select:focus-visible,summary:focus-visible,input:focus-visible{outline:3px solid #c66925;outline-offset:2px}#find{background:#ffd17e;border-color:#c9984d}select{margin-left:5px}
.grid{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:14px}.grid svg{width:100%;display:block;border-radius:12px}.info{padding:10px 14px;border-radius:8px;background:#dcece9}.gold{background:#fae9c7}.info output{display:block;font:15px/1.5 ui-monospace,monospace}.gold b{color:#84500c}
#live{min-height:36px;padding:7px 0;color:#165a52;font-weight:550}#live:before{content:'●';margin-right:9px}#controls{margin:13px 0 0}#controls .row{margin-bottom:8px}.dim{font-size:14px;color:#456066}#pair{margin:10px 0 14px}
summary{font-weight:650;cursor:pointer;padding:13px 0}details{border-block-start:1px solid #b8c8be;margin-top:12px}dl{margin:12px 0}dd{margin:3px 0 15px;overflow-wrap:anywhere}#pad{display:block;padding:14px;background:#e1ede6;color:#194c43;border:2px dashed #599085;border-radius:9px;text-align:center;user-select:none;touch-action:none;margin:10px 0;font-size:14px}table{width:100%;border-collapse:collapse;font-size:14px}th,td{border-bottom:1px solid #bccbc3;padding:6px;text-align:left}tr.pick{background:#deede6}.scroll{overflow:auto}footer{border-top:1px solid #bac8be;padding-top:14px;margin-top:15px}a{text-decoration:none}.fine{font:13px/1.6 ui-monospace,monospace;overflow-wrap:anywhere}.line{min-width:0}#course{display:flex;flex-wrap:wrap;align-items:center;justify-content:space-between;gap:7px}
@media(max-width:790px){main{padding:13px}.grid{gap:6px}button,select{font-size:13px;padding:8px 10px}.row{gap:5px}.info{padding:8px}.info output{font-size:13px;overflow-wrap:anywhere}#words,.extra{grid-template-columns:1fr}#pair.zoom{grid-template-columns:1fr}small,b,dt{font-size:12px}#extra{display:block}}@media(min-width:791px){#zoom{display:none}}
.sliders{display:grid;grid-template-columns:1fr 1fr;gap:12px;margin:0 0 10px}.sliders label{display:flex;align-items:center;gap:8px;font-size:14px}.sliders input{accent-color:#14584e;flex:1;min-width:0;width:50%;height:32px}#seated{cursor:crosshair}</style></head><body><main>
<header><b>PROJECTIONING　/　STATION 24</b><small>CR-289　·　PRETEND　·　TURN 0</small></header>
<div id="course"><h1>Where the Cross holds</h1><label>Read both in<select id="chart"><option value="A">Chart A</option><option value="B">Chart B</option></select></label></div>
<p id="intro">You’re seated at Door ONE, Pocketing ONE. The gold ring holds your point. The blue disk follows the Bar.</p>
<div id="controls">
<div class="row"><button data-key="lift">Lift</button><button data-key="pause">Pause</button><button data-key="back" class="main">BACK HERE</button><button id="quick">Preview in A</button><button data-key="find" id="find">Find Cross</button><button data-key="release">Release Cross</button><button id="zoom">Enlarge views</button></div>
<div class="row"><button data-key="try" data-n="0">CENTER</button><button data-key="try" data-n="1">+.125 / −.10</button><button data-key="try" data-n="2">+.25 / −.125</button><button data-key="try" data-n="3">+.40 / 0</button><button data-key="miss">Miss</button><button data-key="recover">Return along A</button><button data-key="cancel">Cancel</button></div></div>
<div role="status" id="live" aria-live="polite"></div>
<div class="grid" id="words" aria-live="polite" aria-atomic="true"><div class="info" id="preview"></div><div class="info gold" id="retain"></div></div>
<div id="pair" class="grid"><div id="seated"></div><div id="oblique"></div></div>
<div class="sliders"><label>Along <input type="range" min="-.47" max=".47" step=".005" id="along" /></label><label>Across <input type="range" min="-.47" max=".47" step=".005" id="across" /></label></div><div class="row"><button data-key="sense" data-n="-1">−0.438527°</button><button data-key="sense" data-n="0">Release to flat</button><button data-key="sense" data-n="1">+0.438527°</button><button data-key="recall">Try held address</button><button data-key="bar">Elect Bar</button><button data-key="cross">Elect Cross</button></div>
<p id="angleRead"></p>
<p class="dim">One instant in both views. The gold ring and blue disk show registered addresses in a close-up of the prepared Square. They are drawn independently of any optical hit. Ivory marks CENTER. A returns. B folds.</p>
<details open><summary>What the Light reaches · what FIVE carries</summary><div id="measure"></div></details>
<h2>Two angles, two finite outlines</h2>
<p>Each pinch starts on the flat reference. Each Table measurement starts at the same projected foot.</p>
<div id="extra" class="grid extra"><div class="line"><div id="pinch"></div><div id="pad">Bring two fingertips together for +, spread for −. Lift to return flat.</div></div><div class="line"><div id="map"></div><div class="row" style="margin-top:10px"><button data-key="step" data-n="25">25</button><button data-key="step" data-n="26">26</button><button data-key="step" data-n="27">27</button><button data-key="step" data-n="28">28</button><button data-key="swap">Reverse names</button></div></div></div>
<div class="scroll" id="feet"></div><p id="footread"></p>
<details><summary>OUT-Reading-Menting · points, both HALFs and the inverse</summary><div id="details"></div></details>
<details><summary>Try the refusals, reopen or start with a different Cross</summary><p>These are public examples. No live identities, permissions, signed receipts, sound or disclosures. An ordinary reload clears temporary locks here. The two prepared HALFs remain.</p>
<div class="row"><button data-key="stale">Old ticket</button><button data-key="foreign">Wrong owner</button><button data-key="bell">Try SEVENTH</button><button data-key="withdraw">Withdraw example</button><button data-key="fresh">Fresh example</button></div>
<p>Start another seated trial with a point already held, including an elected ZERO.</p><div class="row"><button data-start="0">B · CENTER</button><button data-start="1">B · +.125 / −.10</button><button data-start="2">A · +.25 / −.125</button><button data-start="3">B · +.25 / −.125</button></div></details>
<details><summary>How to use this study</summary><p>Lift, pause and choose BACK HERE. Try a preview in the opposite chart. Then click the seated view or use the Along and Across sliders for another preview. Give the Square, miss and follow A back. Find Cross highlights the held ring without moving the preview. Try held address moves the Bar to it. Release Cross is separate. A new election needs a preview and a Bar LOCK.</p><p>Use Tab and Enter or Space. The two signed angle controls latch until released. A two-finger gesture on the pad is momentary. Choose any Station to compare the structural edge and circular rim in A plan. Select Chart B to see both signed readings.</p><p>All geometry is in EX-TENT. Both drawings are schematic. The oblique depth is enlarged. This study makes no physical measurement, camera request or material RE-STEP. A real grant and actual mounting require independent evidence.</p></details>
<footer><small>ALONGSIDE　·　PUBLIC EXAMPLE　·　AT REST YELLOW</small><div class="row"><a href="https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/3f47912d8332bf3b0d14c0ca36e0ee05edec5aae/docs/correspondencing/cr289-supplement-in-medias-res-bobbining-and-reciprocal-return-all-seven-2026-12-26.md" target="_blank" rel="noopener">Supplement ↗</a><button id="save">Save this instant · SVG</button></div></footer>
</main><script>
const F=/*INPUT*/;
/*SCRIPT*/
</script></body></html>
````

### math.js

````javascript
const X=[1,0,0],Y=[0,1,0],Z=[0,0,1],O=[0,0,0],rad=x=>Math.PI*x/180
const add=(p,q)=>p.map((v,i)=>v+q[i]),sub=(p,q)=>p.map((v,i)=>v-q[i]),mul=(p,k)=>p.map(v=>v*k)
const len=p=>Math.hypot(...p),dist=(a,b)=>len(sub(a,b)),unit=p=>{if(len(p)<1e-12)throw Error('No direction');return mul(p,1/len(p))}
const dot=(a,b)=>a.reduce((v,x,i)=>v+x*b[i],0),cross=([a,b,c],[x,y,z])=>[b*z-c*y,c*x-a*z,a*y-b*x]
const mean=(a,b)=>mul(add(a,b),.5),turn=(v,k,a)=>add(add(mul(v,Math.cos(rad(a))),mul(cross(k,v),Math.sin(rad(a)))),mul(k,dot(v,k)*(1-Math.cos(rad(a)))))
const pivot=(p,c,k,a)=>add(c,turn(sub(p,c),k,a)),other=c=>c==='A'?'B':'A'
const vector=([x,y,z],c)=>c==='A'?[x,y,z]:[x,z,-y],point=(p,c)=>c==='A'?p:add(F.chart.table,vector(sub(p,F.chart.native),c))
const inverse=([x,y,z],c)=>c==='A'?[x,y,z]:[x-3,.4-z,y-5.02],unvec=([x,y,z],c)=>c==='A'?[x,y,z]:[x,-z,y]
const fmt=(x,q=3)=>(Math.abs(x)<5e-13?0:x).toFixed(q),P=(p,q=3)=>'('+p.map(v=>fmt(v,q)).join(', ')+')'
const ground=[3,0,-3],pin=add(F.middle,mul(Z,-2)),joint=add(F.civic.origin,mul(Z,.02))
const plane=([u,v,h=0])=>add(F.here.boundary[0],add(mul(F.here.u,u),add(mul(F.here.v,v),mul(F.here.normal,h))))
function bend(depth){
 if(!Number.isFinite(depth)||Math.abs(depth)>.01)throw Error('Outside this study')
 const center=[2,2,0],k=unit([1,-1,0])
 const [xt,yt,ur,ul]=[[-1,-1,0],[1,-1,0],[1,1,0],[-1,1,0]].map(v=>add(center,turn(v,Z,22.5)))
 const angle=Math.asin(depth/(Math.SQRT2*Math.cos(rad(22.5))))*180/Math.PI
 const folded=p=>p[0]+p[1]>4+1e-12?pivot(p,center,k,angle):p
 const run=unit(sub(xt,yt)),s=(4-yt[0]-yt[1])/(run[0]+run[1])
 const E=add(yt,mul(run,s)),M=add(yt,mul(run,s/2)),incoming=unit(sub(E,folded(yt))),outgoing=unit(sub(xt,E))
 return {depth,angle,E,yt,xt,ur,ul,rotated:[xt,yt,ur,ul].map(folded),moving:s,fraction:s/2,remaining:2-s,halfway:folded(M),incoming,outgoing,normalFixed:Z,normalMoving:turn(Z,k,angle),inverse:pivot(folded(yt),center,k,-angle),Eillustration:plane(E)}
}
function planes(ch){
 const base=point(F.civic.origin,ch)[ch==='A'?2:1]
 return ['XT','YT'].flatMap(course=>[0,1].map(i=>({course,part:i+1,axis:vector(Z,ch),from:base+.02*i,toward:base+.02*(i+1),offset:i*.02,remainder:.02*(1-i),lateral:null,mount:null})))
}
const normal=f=>unit(cross(sub(f[1],f[0]),sub(f.at(-1),f[0]))),rotateV=turn,d=dist
function finiteCut(from,toward,face){
 const v=sub(toward,from),n=normal(face),den=dot(n,v)
 if(Math.abs(den)<1e-12)return {state:'parallel'}
 const t=dot(n,sub(face[0],from))/den,p=add(from,mul(v,t))
 const margins=[face[1],face.at(-1)].map(q=>{const b=sub(q,face[0]),l=dot(sub(p,face[0]),unit(b));return Math.min(l,len(b)-l)})
 return {state:t<0?'behind':t>1?'beyond':Math.min(...margins)<-1e-10?'outside':'hit',t,p,margins}
}
function tips(ch,t){
 const u=unit(sub([6,3,-2],[3,0,-2])),turned=rotateV(u,[1,0,0],45)
 const original=vector(mul(u,t),ch), rotated=vector(mul(turned,t),ch),delta=sub(rotated,original)
 return {original,rotated,delta,back:mul(delta,-1),gap:len(delta)}
}
function valve(ch,bearing=0){
 const T=p=>point(p,ch),K=F.collar[0],nearest=F.valve.map(T).sort((a,b)=>d(a,T(K))-d(b,T(K)))[0]
 const limits=[0,1,2].map(i=>{const coords=F.valve.map(q=>q[i]);return Math.max(Math.min(...coords),Math.min(Math.max(...coords),K[i]))})
 const near=d(T(K),T(limits)),radii=F.sail.map(q=>d(T(q),T(F.cup))),reach=Math.max(...radii)
 const direction=unit(sub(limits,K)),forward=[0,0,1],k=unit(cross(forward,direction)),angle=Math.acos(dot(forward,direction))*180/Math.PI
 const turn=v=>rotateV(rotateV(v,k,angle),direction,bearing)
 const cloth=F.sail.map(q=>add(K,turn(sub(q,F.cup))))
 const reverse=cloth.map(q=>add(F.cup,rotateV(rotateV(sub(q,K),direction,-bearing),k,-angle)))
 const axis=unit(sub(limits,K)),target=add(K,mul(axis,3)),exit=F.route[1]
 const ray=(origin,end,face)=>{const r=finiteCut(T(origin),T(end),face.map(T));return {...r,s:r.t==null?null:r.t*d(end,origin)}}
 return {ch,bearing,collar:T(K),basis:[[1,0,0],[0,1,0],forward].map(u=>vector(turn(u),ch)),nearest:T(limits),radii,near,reach,gap:near-reach,cloth:cloth.map(T),original:F.sail.map(T),inverseError:Math.max(...reverse.map((q,i)=>d(q,F.sail[i]))),towardValve:ray(K,target,F.valve),towardCloth:ray(K,target,cloth),exitToCloth:ray(exit,add(exit,[0,3,0]),cloth),trialRay:[T(K),T(target)],native:F.route.map(T)}
}
function coil(f,ch){
 const c=F.coil,pitch=sub(c[0],c[96]),axis=unit(pitch),o=[3,-1,-3]
 return range(17).map(i=>{
  const sample=96-12*(i%8),p=add(c[sample],mul(pitch,Math.floor(i/8))),base=dot(sub(p,o),axis)
  const q=sub(p,mul(axis,base*f)),back=add(q,mul(axis,base*f))
  return {i,sample,deg:i*45,original:point(p,ch),point:point(q,ch),radius:dist(sub(p,mul(axis,base)),o),height:base*(1-f),pitch:vector(mul(pitch,1-f),ch),error:dist(p,back)}
 })
}
const order=['LARGE','MEDIUM','LITTLE']
function bridge(ch,swap=false){
 const t=p=>point(p,ch),seq=F.bridge,table=F.stock.table
 const pairs=seq.slice(1,4).map(([x,y,z],i)=>{
  const yy=table[1][1],foot=[x,yy,z],nearest=[Math.max(table[0][0],x),yy,Math.min(table[1][2],Math.max(table[0][2],z))]
  return {station:i+25,name:order[swap?2-i:i],point:t([x,y,z]),ground:t([x,0,z]),foot:t(foot),up:vector(Y,ch),rise:y-yy,nearest:t(nearest),miss:dist(foot,nearest),detent:null,support:null}
 })
 return {stations:seq.map(t),pairs,chord:dist(seq[0],seq[4]),developed:seq.slice(1).reduce((a,p,i)=>a+dist(p,seq[i]),0),receipt:[null,null],mount:null}
}
function body(deg,ch){
 const a=F.sacral,p=[F.hips.left,a,F.hips.right],q=p.map(h=>pivot(h,a,X,deg)),v=sub(q[2],q[0]),T=p=>point(p,ch)
 return {p:p.map(T),q:q.map(T),up:v[1],V:dot(v,F.here.v),N:dot(v,F.here.normal),seam:[[1,2.4,-1],[5,2.4,-1]].map(T),strokes:range(5).map(()=>null),error:Math.max(...q.map((x,i)=>dist(pivot(x,a,X,-deg),p[i])))}
}
````

### study.js

````javascript
const sqrt2=Math.SQRT2
// Projectioning-er · signed read of the public Door ONE example. No live credentials.
const range=n=>Array.from({length:n},(_,i)=>i),C=[0,0],H=[.125,-.1],I=[.25,-.125],ctrl=[.4,0],P0=F.pocket
const Baxis=unit([1,-1,0]),center=[2,2,0],b0=bend(.01),one=[3,1,-3],legs=[one,[3,1,-3.5],[3.5,1,-3.5]]
const f5=add([6,3,-2],mul(turn(unit([1,1,0]),X,45),Math.sqrt(8)))
const addr=p=>'['+p.map(x=>Number(x.toFixed(6))).join(', ')+']', eq=(a,b)=>JSON.stringify(a)===JSON.stringify(b)
const signed=(p,ch)=>point(p,ch),both=p=>({A:p,B:point(p,'B')})
function sectionRay(start,toward,kind='monitor',side=0){
 const [low,high]=F.stock[kind],r=sub(toward,start),z=F.stock[kind][side][2]
 if(Math.abs(r[2])<1e-12)return {state:'parallel',hit:false}
 const t=(z-start[2])/r[2],p=add(start,mul(r,t)),uv=[0,1].map(i=>(p[i]-low[i])/(high[i]-low[i]))
 const finite=uv.every(q=>q>=0&&q<=1)
 return {t,p,uv,hit:t>0&&finite,state:t<=0?'behind':!finite?'outside':t>1?'on extension':'on segment'}
}
function readMark(a,sense=0){
 const [u,v]=a,[U,V,N]=P0.basis
 if(a.length!==2||!a.every(n=>Number.isFinite(n)&&Math.abs(n)+.03<=.5))return null
 const native=[.3*u,.2*v,0],delta=add(mul(U,native[0]),mul(V,native[1])),p=add(P0.center,delta)
 const direction=(u||v)?native:[1,0,0],bound=Math.max(Math.abs(direction[0])/.15,Math.abs(direction[1])/.10)
 const axes=mul(add(mul(U,direction[0]),mul(V,direction[1])),1/bound)
 const line=[sub(P0.center,axes),add(P0.center,axes)]
 const folded=bend(sense*.01),q=add(center,native),move=q[0]+q[1]>4,qd=move?pivot(q,center,Baxis,folded.angle):q
 const back=move?pivot(qd,center,Baxis,-folded.angle):qd,rel=sub(qd,center),aim=add(F.middle,rel)
 const at=sectionRay(F.light,aim),opposite=sectionRay(F.light,aim,'monitor',1)
 return {a,native,p,original:both(p),delta,distance:len(delta),line,normal:N,flat:q,qd,back,rel,world:plane(qd),
   shift:sub(plane(qd),plane(q)),aim,at,opposite,tip:add(f5,delta),signed:both(add(f5,delta)),
   datum:[P0.key,P0.road,P0.sourceSample,P0.turn,...a],sense,angle:folded.angle}
}
function tables(swapped=false){
 return F.bridge.map((pt,i)=>{
  const [x,y,z]=pt,foot=[x,3.02,z],c=[6,3.02,-2],rim=add(c,mul(unit(sub(foot,c)),1.5)),edge=[4.5,3.02,z]
  return {id:24+i,pt,foot,rim,edge,drop:y-foot[1],leftMiss:dist(foot,edge),rimMiss:dist(foot,rim),name:order[swapped?3-i:i-1]||null,detent:null,support:null}
 })
}
function cloth(ch){
 const a=P0.signedRay,k=unit(cross(Z,a)),deg=Math.atan2(len(cross(Z,a)),dot(Z,a))*180/Math.PI
 return F.sail.map(p=>{
  const q=add(F.collar[0],turn(sub(p,F.cup),k,deg)),back=add(F.cup,turn(sub(q,F.collar[0]),k,-deg))
  return {from:point(p,ch),collar:point(q,ch),back:point(back,ch),error:dist(p,back)}
 })
}
const start=(ch='B',a=H)=>({chart:ch,phase:'locked',touch:true,now:a,cross:{a,elected:ch,owner:'public example',holding:'Seat 24',occasion:7,seq:1,token:'example-1',datum:readMark(a).datum},contact:true,sense:0,miss:false,focus:false,withdrawn:false,ticket:1,serial:1,swap:false,station:25,turn:0})
const cold=revoked=>({...start(),phase:'free',now:C,cross:null,contact:false,withdrawn:revoked,ticket:0})
const reading=s=>({bar:readMark(s.now,s.sense),held:s.cross?readMark(s.cross.a,s.sense):null})
function change(old,key,value){
 let s={...old},ok=t=>[s,t],no=t=>[old,t]
 if(key==='chart'){s.chart=value;return ok('Same points in chart '+value+'. The original election is unchanged.')}
 if(key==='step'||key==='swap'){if(key==='step')s.station=value;else s.swap=!s.swap;return ok('Only the comparison changed. You remain seated at 24.')}
 if(key==='withdraw')return [cold(true),'Example withdrawn. The previous offer and both marks are cleared. No disclosure.']
 if(key==='fresh')return [{...cold(false),chart:s.chart,serial:s.serial+1},'New public example. FIRST TOUCH remains. A fresh Bar and Cross election is required.']
 if(key==='bell')return no('Quiet. No qualified SEVENTH event or current observing permission. No Bell or Lanterning.')
 if(s.withdrawn)return no('Withdrawn. Start a fresh example before trying another point.')
 if(key==='stale'||key==='foreign'){
  const attempted={owner:key==='foreign'?'other':'public example',ticket:key==='stale'?s.ticket-1:s.ticket}
  if(attempted.owner!=='public example'||attempted.ticket!==s.ticket)return no('Refused '+(key==='foreign'?'another owner.':'an old ticket.')+' Your point is unchanged.')
 }
 if(key==='release'){
  if(!s.cross)return no('There is no Cross to release.')
  s.cross=null;s.focus=false;return ok('Cross released separately. The Bar and both prepared HALFs remain.')
 }
 if(key==='lift'||key==='pause'){s.contact=false;return ok((key==='lift'?'Contact lifted. ':'Paused. ')+'Neither act elects or releases a lock.')}
 if(key==='find'){
  if(!s.cross)return no('No Cross is held. Try a point, elect the Bar, then elect the Cross.')
  s.focus=true;return ok('The ring is at '+addr(s.cross.a)+' from '+s.cross.elected+'. Your Bar has not moved.')
 }
 if(key==='miss'){
  if(!readMark([.32,.48])){s.miss=true;return ok('Miss. The example on A at [.32, .48] exceeds the limit (.48 + .03 > .50). Follow A back to the last valid mark.')}
 }
 if(key==='recover'){s.miss=false;return ok('Diagonally back along A. Both last valid positions are unchanged.')}
 if(key==='back'||key==='cancel'){
  s.contact=false;s.sense=0;s.now=C;s.phase='returned';s.miss=false;s.focus=false
  return ok('Bar at CENTER, Square flat. '+(s.cross?'Your Cross still holds '+addr(s.cross.a)+'. Find it or start another preview.':'No Cross is held.'))
 }
 if(key==='try'||key==='recall'){
  if(s.phase==='locked')return no('Use BACK HERE first to free the Bar. The Cross will stay held.')
  if(key==='recall'&&!s.cross)return no('There is no held address.')
  const p=key==='recall'?s.cross.a:value
  if(!readMark(p))return change(old,'miss')
  s.now=p;s.phase='preview';s.ticket++;s.contact=true;s.sense=0;s.miss=false;s.focus=false
  return ok('Bar preview '+addr(p)+'. '+(s.cross?'The gold ring keeps its own appointment.':'No election yet.'))
 }
 if(key==='bar'){
  if(s.phase!=='preview')return no('Choose a finite preview first.')
  s.phase='locked';return ok('Bar locked. The Cross has its own election.')
 }
 if(key==='cross'){
  if(s.cross)return no('Your Cross remains held. Release it separately before replacing it.')
  if(s.phase!=='locked')return no('Elect the Bar before the Cross.')
  s.serial++;s.cross={...start(s.chart,s.now).cross,token:'example-'+s.serial}
  return ok('Cross elected in '+s.chart+' at '+addr(s.now)+'. Lift when ready.')
 }
 if(key==='sense'){
  if(s.phase==='returned'||s.phase==='free')return no('Regard the retained point or start a preview before the Square gives.')
  s.sense=value;return ok(value?'Both views use one angle. The registered point stays on its own leaf.':'Released to flat. Neither election changed.')
 }
 return no('No change.')
}
````

### shapes.js

````javascript
const paper='#fbf6e9',mint='#7fe4c5',gold='#ffcb74',red='#ff9b89',blue='#93c5fc',muted='#adcad1',ink='#102b35',fine='#335563'
const L=(a,b,c=muted,w=2,dash='')=>'<line x1="'+a[0]+'" y1="'+a[1]+'" x2="'+b[0]+'" y2="'+b[1]+'" stroke="'+c+'" stroke-width="'+w+'" stroke-dasharray="'+dash+'"/>'
const path=(a,...args)=>a.slice(1).map((p,i)=>L(a[i],p,...args)).join('')
const poly=(a,c,b='none',w=1)=>'<polygon points="'+a.map(p=>p.join(',')).join(' ')+'" fill="'+c+'" stroke="'+b+'" stroke-width="'+w+'"/>'
const R=(x,y,w,h,c,r=0)=>'<rect x="'+x+'" y="'+y+'" width="'+w+'" height="'+h+'" rx="'+r+'" fill="'+c+'"/>'
const T=(x,y,t,c=paper,size=18,anchor='start',weight=500)=>'<text x="'+x+'" y="'+y+'" fill="'+c+'" font-family="system-ui,sans-serif" font-size="'+size+'" text-anchor="'+anchor+'" font-weight="'+weight+'">'+t+'</text>'
const M=(x,y,t,c=muted)=>T(x,y,t,c,15,'start',650)
const O2=(p,r,c,stroke='none',w=2)=>'<circle cx="'+p[0]+'" cy="'+p[1]+'" r="'+r+'" fill="'+c+'" stroke="'+stroke+'" stroke-width="'+w+'"/>'
const node=(p,t,c=mint,r=15)=>O2(p,r,ink,c,2.4)+T(p[0],p[1]+5,t,c,15,'middle',700)
const arrow=(a,b,c,w=2)=>{let v=unit(sub(b,a)),n=[-v[1],v[0]],p=sub(b,mul(v,12));return L(a,b,c,w)+poly([b,add(p,mul(n,5)),add(p,mul(n,-5))],c)}
````

### views.js

````javascript
const middleText=(x,y,s,c=paper,size=16)=>T(x,y,s,c,size,'middle',620)
const face=(w,h,g,alt)=>'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 '+w+' '+h+'" role="img" aria-label="'+alt+'"><title>'+alt+'</title>'+R(0,0,w,h,ink,13)+g+'</svg>'
const outline=(a,c,w=1.8,ds='')=>path([...a,a[0]],c,w,ds)
const header=(n,title,right)=>M(20,32,n+'   /   '+title,mint)+T(486,32,right,muted,14,'end',600)+L([20,50],[488,50],fine,1)
const dial=(p,color,r)=>O2(p,r,'none',color,2.5)
const shape=(s,here,held)=>{
 let g=''
 if(held){
  if(s.focus)g+=O2(held,26,'#ffca723a')+dial(held,gold,23)
  g+=dial(held,gold,14)+dial(held,gold,10)
 }
 g+=O2(here,7,blue,ink,2)
 return g
}
function paired(s,iso=false){
 const {bar,held}=reading(s),ch=s.chart
 const to=([u,v,z=0])=>iso?[252+965*u+397*v,197+166*u-669*v-48500*z]:[252+1300*u,205-1300*v]
 const map=([u,v])=>to(sub(u+v>0?pivot([2+u,2+v,0],center,Baxis,bar.angle):[2+u,2+v,0],center))
 const tick=[-.15,-.10,-.05,0,.05,.1,.15],a=map([-.15,-.15]),d=map([.15,-.15]),b=map([-.15,.15]),t=map([.15,.15]),o=map([0,0])
 let g=header(iso?'02':'01',iso?'OBLIQUE  ·  FOUR':'SEATED  ·  24',iso?'Depth × 50':'U / V close-up')
 if(iso){
  g+=poly([a,d,b],'#1a3c4c',fine)+poly([b,d,t],'#21544f',fine)
  for(let v of tick){
   for(let [i,j] of [[[v,-.15],[v,.15]],[[-.15,v],[.15,v]]]){
    let k=map(i[0]===j[0]?[v,-v]:[-v,v])
    g+=path([map(i),k,map(j)],'#446776',1)
   }
  }
  g+=outline([a,d,to([.15,.15]),b],muted,1.5,'4 4')+outline([a,d,t,b],mint)
  g+=L(b,d,mint,2.6)+path([a,o,to([.15,.15])],gold,2,'6 5')
  g+=T(147,79,'B',mint,17)+T(474,128,'A',gold,17)
  g+=M(21,342,'B hinge fixed',mint)+T(486,342,fmt(bar.angle,6)+'°',gold,16,'end')
 }else{
  let box=[[-.15,-.1],[.15,-.1],[.15,.1],[-.15,.1]].map(to)
  g+=poly(box,'#163b45',mint,2)
  for(let u of tick)g+=L(to([u,-.1]),to([u,.1]),fine,1)
  for(let v of tick.slice(1,6))g+=L(to([-.15,v]),to([.15,v]),fine,1)
  g+=outline(box,mint,2)+L(to([-.1,-.1]),to([.1,.1]),gold,1.5,'6 6')+L(to([-.1,.1]),to([.1,-.1]),mint,1.8)
  g+=M(99,66,'B',mint)+M(375,66,'A',gold)
  let a=bar.native,l=(a[0]||a[1])?a:X,scale=Math.max(Math.abs(l[0])/.15,Math.abs(l[1])/.1)
  g+=L(to(mul(l,-1/scale)),to(mul(l,1/scale)),blue,1.6,'7 4')
 }
 g+=L(add(o,[-10,0]),add(o,[10,0]),paper,1.7)+L(add(o,[0,-10]),add(o,[0,10]),paper,1.7)
 const h=held&&to(held.rel),k=to(bar.rel)
 if(h)g+=L(o,h,gold,2.5)
 g+=shape(s,k,h)
 if(s.miss){const miss=to([.096,.096]);g+=L(miss,o,red,2,'4 5')+node(miss,'×',red,11)+M(22,369,'MISS   ·   follow A back',red)}
 else g+=M(22,369,iso?'A   /   Invariant Six Return':'PRETEND   /   registered mark',gold)
 g+=R(0,385,508,54,'#0c222d')+T(18,414,iso?'Cross depth   '+(held?fmt(held.rel[2],9):'free'):'Bar  '+addr(s.now.map(x=>+fmt(x,4))),blue,15)+T(490,414,iso?'Eye aim fixed':held?'Cross  '+addr(held.a.map(x=>+fmt(x,4))):'Cross free',gold,15,'end')
 return face(508,432,g,(iso?'Oblique cut':'Seated registration')+' with preview '+addr(s.now)+(held?' and held '+addr(held.a):' and no held mark'))
}
function tipview(s){
 let k=readMark(s.now,s.sense),g=header('03','TWO ANGLES','PRETEND')
 const from=[72,165],ends=[[361,228],[369,165],[361,102]]
 g+=L([72,89],[72,248],mint,3)+M(38,84,'B',mint)+M(28,274,'Hinge',mint)
 for(let j=0;j<3;j++){
  let chosen=j===s.sense+1,c=chosen?gold:j===1?paper:muted
  g+=L(from,ends[j],c,chosen?3.6:1.6,chosen?'':'6 4')+O2(ends[j],chosen?7:4,c)+T(381,ends[j][1]+6,['−.010','flat','+.010'][j],c,17)
 }
 g+=dial(from,mint,9)+M(156,98,'+0.438527°',s.sense===1?gold:muted)+M(156,249,'−0.438527°',s.sense===-1?gold:muted)
 g+=middleText(254,300,'Lever '+fmt(sqrt2*Math.cos(rad(22.5)),7)+'   ·   angle enlarged',paper,16)+middleText(254,338,'Opposed endpoints   .020000',gold,17)
 g+=middleText(254,376,'Structural tips at FIVE   .005411961',blue,16)
 return face(508,400,g,'Opposed pinch angles and separate structural tip difference')
}
function plan(s){
 let row=tables(s.swap),r=row[s.station-24],to=([x,,z])=>[46+(x-1.5)*69,198-(z+2)*69]
 const c=to([6,3.02,-2]),foot=to(r.foot),edge=to(r.edge),rim=to(r.rim)
 let g=header('04','TABLE  ·  A PLAN','Y = 3.02')
 g+=poly([[4.5,0,-.5],[7.5,0,-.5],[7.5,0,-3.5],[4.5,0,-3.5]].map(to),'#284757',blue,2)+O2(c,103.5,'#16453f',mint,2.5)+O2(c,69*.32,ink,mint)
 g+=path(row.map(x=>to(x.foot)),muted,2)
 for(let t of row){g+=O2(to(t.foot),4,muted)+T(to(t.foot)[0]-12,to(t.foot)[1]+5,t.id,t.id===r.id?gold:muted,14,'end')}
 g+=L(foot,edge,blue,2)+L(foot,rim,mint,2.5,'7 4')+O2(foot,6,gold)+dial(foot,10,gold)+O2(edge,5,blue)+O2(rim,5,mint)
 g+=M(24,85,'Station '+r.id+'  /  drop .58',gold)+M(24,120,'Foot on extended plane')+M(24,144,'Both boundaries missed',red)
 g+=T(23,341,'Left edge',blue,16)+T(483,341,fmt(r.leftMiss,9),blue,17,'end')+T(23,374,'Circular rim',mint,16)+T(483,374,fmt(r.rimMiss,9),mint,17,'end')
 return face(508,400,g,'Extended top plane, structural rectangle and circular Water Table at Station '+r.id)
}
function plate(s){
 const subview=(t,x,y)=>'<g transform="translate('+x+' '+y+')">'+t.split('</title>')[1].split('</svg>')[0]+'</g>'
 let g=R(0,0,1056,988,'#f7f3e9')+T(16,35,'CR-289   /   '+s.phase.toUpperCase()+'   ·   Bar '+s.chart+'   ·   '+(s.cross?'Cross elected in '+s.cross.elected:'Cross free')+'   ·   TURN 0',ink,20,'start',650)
 g+=subview(paired(s),14,52)+subview(paired(s,true),534,52)+subview(tipview(s),14,496)+subview(plan(s),534,496)
 let r=reading(s);g+=T(17,930,'Bar   '+s.chart+'   '+P(point(r.bar.p,s.chart),7)+(r.held?'       Cross   '+s.chart+'   '+P(point(r.held.p,s.chart),7):''),ink,17)+T(17,961,'Door 01   /   Pocket 01     ·     Gold ring holds    /    blue disk previews    ·    Appointment overlay only',ink,16)
 return face(1056,988,g,'The same instant from Station 24 and obliquely, pinch arms and Table boundaries')
}
````

### control.js

````javascript
const $=id=>document.getElementById(id),all=k=>Array.from(document.querySelectorAll(k)),choices=[C,H,I,ctrl]
let revoked=false
try{revoked=sessionStorage.getItem('s289withdrawn')==='yes'}catch{}
let s=revoked||performance.getEntriesByType('navigation')[0]?.type==='reload'?cold(revoked):start()
const opposite=()=>other(s.cross?.elected||s.chart),ptr=new Map()
const exampleNote='Try Lift, Pause, BACK HERE and the opposite preview. The original ring stays.'
function show(message){
 const {bar,held}=reading(s),ch=s.chart,T=(p,n=6)=>P(point(p,ch),n),V=p=>P(vector(p,ch),7)
 const card=(label,r,tail)=>'<b>'+label+'</b><output>'+T(r.p,8)+'</output><div class="fine">'+tail+'</div>'
 $('live').textContent=message
 for(const [i,id] of ['along','across'].entries()){$(id).value=s.now[i];$(id).disabled=s.phase==='locked'||s.withdrawn}
 $('chart').value=ch;$('quick').textContent='Preview in '+opposite()
 $('intro').textContent=s.withdrawn?'The previous offering is closed. Open a fresh public example below.':'Door ONE, Pocketing ONE. The blue disk follows the Bar. '+(held?'The gold ring is your Cross.':'The Cross is free.')
 $('preview').innerHTML=card('BAR · '+s.phase.toUpperCase()+' · '+ch,bar,addr(s.now)+' · offset '+fmt(bar.distance,9))
 $('retain').innerHTML=held?card('CROSS LOCK · elected '+s.cross.elected+' · shown '+ch,held,addr(held.a)+' · offset '+fmt(held.distance,9)):'<b>CROSS · FREE</b><output>No elected point</output><span class="fine">Your prepared HALF remains.</span>'
 $('seated').innerHTML=paired(s);$('oblique').innerHTML=paired(s,true);$('pinch').innerHTML=tipview(s);$('map').innerHTML=plan(s)
 for(let b of all('[data-key="sense"]'))b.setAttribute('aria-pressed',+b.dataset.n===s.sense)
 for(let b of all('[data-key="step"]'))b.setAttribute('aria-pressed',+b.dataset.n===s.station)
 $('angleRead').textContent='Fold '+fmt(bar.angle,6)+'° · local Bar depth '+fmt(bar.rel[2],9)+(held?' · held mark depth '+fmt(held.rel[2],9):'')+'. '+(s.miss?'Red × shows a refused footprint on A. Last valid positions stay.':'')
 let mr=r=>'FIVE '+T(r.tip,8)+' · Light target '+T(r.aim,8)+' · near face '+r.at.state+(r.at.t!==undefined?' (t = '+fmt(r.at.t,5)+')':'')+'.'
 $('measure').innerHTML='<div class="grid extra"><div><b>BAR IN '+ch+'</b><p>'+mr(bar)+'</p></div><div><b>CROSS IN '+ch+' · TRIAL</b><p>'+(held?mr(held):'No held point.')+'</p></div></div><p class="dim">FIVE uses the signed Pocket displacement. The Light comparison uses the scaled Fold. The Eye still aims at stock CENTER. This overlay makes a held position visible even when Light misses. No mounted connection follows.</p>'
 let rows=tables(s.swap),r=rows[s.station-24]
 $('feet').innerHTML='<table><thead><tr><th>Station</th><th>Trial name</th><th>Drop</th><th>Left edge miss</th><th>Rim miss</th></tr></thead><tbody>'+rows.slice(1).map(t=>'<tr class="'+(r.id===t.id?'pick':'')+'"><td>'+t.id+'</td><td>'+(t.name?t.name+' ?':'Landing')+'</td><td>'+fmt(t.drop,2)+'</td><td>'+fmt(t.leftMiss,9)+'</td><td>'+fmt(t.rimMiss,9)+'</td></tr>').join('')+'</tbody></table>'
 $('footread').textContent='Station '+r.id+' · '+ch+' '+T(r.pt)+' → foot '+T(r.foot)+'. Return by '+V([0,.58,0])+'. Both misses remain. Support through 27→28 is HELD.'
 const delta=r=>'Δ '+V(r.delta)+' · ordinates '+P(r.native,5)+' · world '+T(r.world,8)+' · world change '+V(r.shift)
 const pairs=[['Same occasion','Seat 24 · local FIRST TOUCH 7 · TURN 0. '+(s.contact?'Contact down.':'No contact.')+' Your .50 and the projected .50 meet at the middle. '+legs.map(x=>T(x,3)).join(' → ')+'. Retrace in reverse.'],['Reliable origin · '+ch,T(P0.center,8)+' · normal '+V(P0.basis[2])+' · Bar '+delta(bar)],['Held '+(held?'in '+s.cross.elected:'point'),held?'Original '+P(point(held.p,s.cross.elected),8)+' · '+delta(held)+'. Its original point and ticket stay separate from the preview.':'No election.'],['Two registered Lines','Pocket Line '+bar.line.map(x=>T(x)).join(' → ')+'. Diagonal B '+[[0,4,0],[4,0,0]].map(p=>T(plane(p))).join(' → ')+'. CENTER to upper right '+T(plane(center))+' → '+T(plane(b0.ur))+'. The inverse uses the opposite signed angle on the same leaf.'],['Fixed guide and particular cut','Eye '+T(F.eye)+' aims at '+T(F.middle)+'. Level sight stops .77 below CENTER and passes .12 below Glass. √2 from ONE ends before Glass at t = 1.966 on the extended Line.'],['Remaining holds','Same-occurrence receiver, lateral mounts, W/M mate, loaded Seat, Cup, coil drive and Table Detents. No Bell, Lanterning or new TURN.']]
 $('details').innerHTML='<dl>'+pairs.map(([k,v])=>'<dt>'+k+'</dt><dd>'+v+'</dd>').join('')+'</dl>'
}
function doIt(k,n){let [q,m]=change(s,k,n);s=q;show(m);try{sessionStorage.setItem('s289withdrawn',s.withdrawn?'yes':'no')}catch{}}
$('chart').onchange=e=>doIt('chart',e.target.value)
$('quick').onclick=()=>{if(s.phase!=='locked'&&!s.withdrawn)doIt('chart',opposite());doIt('try',s.cross?.a||H)}
for(let b of all('[data-key]'))b.onclick=()=>doIt(b.dataset.key,b.dataset.key==='try'?choices[+b.dataset.n]:Number(b.dataset.n))
for(let b of all('[data-start]'))b.onclick=()=>{
 const i=+b.dataset.start
 if(s.withdrawn)return show('Withdrawn. Choose Fresh example first.')
 s=start(i===2?'A':'B',[C,H,I,I][i]);show(exampleNote)
}
$('zoom').onclick=()=>{$('zoom').textContent=$('pair').classList.toggle('zoom')?'Show side by side':'Enlarge views'}
$('save').onclick=()=>{let a=document.createElement('a');a.href=URL.createObjectURL(new Blob([plate(s)],{type:'image/svg+xml'}));a.download='Station24-'+s.chart+'-'+s.phase+'.svg';a.click();setTimeout(()=>URL.revokeObjectURL(a.href),3000)}
let span=0,before=0
const sep=()=>len(sub(...ptr.values()))
$('pad').onpointerdown=e=>{if(ptr.size>=2)return;e.currentTarget.setPointerCapture(e.pointerId);ptr.set(e.pointerId,[e.clientX,e.clientY]);if(ptr.size===2){span=sep();before=s.sense}}
$('pad').onpointermove=e=>{
 if(!ptr.has(e.pointerId))return
 ptr.set(e.pointerId,[e.clientX,e.clientY])
 if(ptr.size===2){const d=span-sep(),n=Math.abs(d)<12?0:Math.sign(d);if(s.sense!==n)doIt('sense',n)}
}
function stop(e){if(e&&!ptr.has(e.pointerId))return;let pair=ptr.size===2;ptr.clear();if(pair)doIt('sense',e?.type==='pointerup'?0:before)}
for(let evt of ['pointerup','pointercancel','lostpointercapture'])$('pad').addEventListener(evt,stop)
window.onblur=()=>stop()
show(s.withdrawn?'Withdrawal survives reload. No Cross displayed.':s.cross?exampleNote:'Reopened at CENTER. FIRST TOUCH remains. This trial clears temporary locks. Elect anew.')

for(const [i,id] of ['along','across'].entries())$(id).oninput=e=>{let a=[...s.now];a[i]=+e.target.value;doIt('try',a)}
$('seated').onclick=e=>{
 const svg=$('seated').querySelector('svg'),p=new DOMPoint(e.clientX,e.clientY).matrixTransform(svg.getScreenCTM().inverse())
 const a=[(p.x-252)/390,(205-p.y)/260].map(x=>Math.round(x*1000000)/1000000)
 if(!readMark(a))doIt('miss')
 else doIt('try',a)
}
````

### build.py

````python
from pathlib import Path
import os
os.chdir(Path(__file__).resolve().parent)
read=lambda n:Path(n).read_text()
Path('In-medias-res.html').write_text(read('frame.html').replace('/*INPUT*/',read('source.json')).replace('/*SCRIPT*/','\n'.join(read(n+'.js') for n in ['math','study','shapes','views','control'])))
````

### run.cjs

````javascript
const fs=require('node:fs'),F=JSON.parse(fs.readFileSync('source.json')),assert=require('node:assert/strict')
eval(['math.js','study.js','shapes.js','views.js',process.argv[2]].map(x=>fs.readFileSync(x,'utf8')).join('\n'))
````

### renderer.js

````javascript
// Read the two pinned renderers from the existing checkout. No LiveView or scene mutation.
const {execFileSync}=require('node:child_process')
const before='11121fd44cf8a1e9ef7e929b11cb108fb1b89812',after='e8001ebc3f457bc4f0a5a172154413ba1530285d'
function probe(commit){
 const js=execFileSync('git',['show',commit+':assets/js/at-rest-aperture.js'],{cwd:process.env.PSM_REPO||'/workspace/public_situation_machine_turn_zero',encoding:'utf8',maxBuffer:5000000})
 const get=name=>{const i=js.indexOf('\n  '+name+'(');assert.ok(i>=0);return js.slice(i,js.indexOf('\n  }',i)+4)}
 let scene=new Set(),els={},arcs=[]
 const marker=(p,color)=>({p,color,removeFromParent(){scene.delete(this)}}),discard=()=>{}
 const pen={clearRect(){arcs=[]},fillRect(){},beginPath(){},closePath(){},moveTo(){},lineTo(){},stroke(){},fill(){},fillText(){},arc(x,y,r){arcs.push([x,y,r])}}
 const render=eval('({'+get('renderBar')+(commit===after?','+get('drawWobblingSquare'):'')+'})')
 const app={...render,native:{},scene:{add:m=>scene.add(m)},element:id=>els[id]??={getContext:()=>pen},invalidate(){},renderWobblingSquare(b){
  const mark=readMark(b.address),r=mark.at,hit=r.hit?[{face:'monitor_near',cut:{uv:r.uv}}]:[]
  this.drawWobblingSquare({local:{before:[[0,0,0],[4,0,0],[4,4,0],[0,4,0]],after:[[0,0,0],[4,0,0],[4,4,0],[0,4,0]],point:mark.flat,folded_point:mark.qd}},{light_courses:{forward:{hits:hit}}},b.phase==='returned')
 }}
 let held=readMark(H),records=[]
 for(let [ticket,[ch,a,phase]] of [['B',H,'locked'],['B',H,'returned'],['A',H,'preview'],['A',I,'preview'],['A',I,'returned']].entries()){
  const m=readMark(a),crossChart=commit===after?ch:'B'
  app.native.bar_cross={chart:crossChart,point:point(held.p,crossChart)}
  app.renderBar({chart:ch,address:a,phase,door:'ROOMING/01',pocket:P0.key,point:point(m.p,ch),exact_return:point(P0.center,ch),native_inverse:m.p,ticket,turn:0,comparison:{courses:[],return_course:{e:b0.E,signed:[O,b0.E],developed_to_e:b0.moving,lifted_chord_to_e:.585801082,incoming_tangent:b0.incoming,outgoing_tangent:b0.outgoing},upright_axle:{endpoints:F.hinge,extent:.1}}},true)
  const text=els['bar-reading'].textContent
  records.push({phase,chart:ch,a,text,barMarker:[...scene].map(m=>m.p),diskRadii:arcs.map(r=>r[2])})
  assert.equal(scene.size,phase==='returned'?0:1)
  if(commit===after){assert.ok(text.includes('in Chart '+ch+'.'));assert.deepEqual(arcs.map(r=>r[2]),phase==='returned'?[3]:[3,5])}
  else assert.ok(!text.includes('in Chart'))
 }
 assert.ok(records[2].text.includes(commit===after?'4.13719':'7.13719'))
 return records
}
fs.writeFileSync('renderer.json',JSON.stringify({scope:'Detached JS. Actual renderBar and changed drawWobblingSquare. Public sample, simulated native chart read, element, scene and canvas spies. No authenticated replay.',[before]:probe(before),[after]:probe(after)},null,2)+'\n')
console.log('PASS. Two pinned renderers, five states each, returned Bar absent. Changed ordinary diagram shows only the center dot on Return.')
````

### verify.js

````javascript
const near=(x,y,r=1e-9)=>assert.ok(Math.abs(x-y)<r,x+' != '+y)
const same=(p,q)=>near(dist(p,q),0)
const proof={scope:'PRETEND comparisons only, signed A and B. No installed mounts, private identifiers or real events.',cases:[],trials:[],charts:{},frames:[]}
for(let a of [C,H,I,ctrl,[-.125,.10],[.1,-.15]]) {
 const ms=[0,1,-1].map(sense=>readMark(a,sense))
 for(let m of ms){
  same(m.flat,m.back);same(m.tip,ms[0].tip);same(inverse(m.original.B,'B'),m.p)
  same(unvec(vector(m.delta,'B'),'B'),m.delta)
  same(inverse(m.signed.B,'B'),m.tip)
  near(dist(m.p,P0.center),len(m.native))
  near(dist(m.flat,center),dist(m.qd,center))
  assert.ok(dist(point(m.original.B,'B'),m.original.B)>1)
 }
 if(eq(a,H)){
  near(ms[0].distance,.0425);same(ms[0].original.B,[7.137189532,2.998880084,-1.21])
  assert.deepEqual(ms.map(m=>m.at.state),['parallel','behind','outside'])
  near(ms[1].rel[2],.0000947093175);near(ms[2].rel[2],-.0000947093175)
 }
 if(eq(a,I))near(ms[0].distance,.079056941504)
 proof.cases.push(ms)
}
const directed={hinge:[[0,4,0],[4,0,0]].map(plane),A:[[0,0,0],[4,4,0]].map(plane),plus:b0,minus:bend(-.01),leg:legs,offset:[one,[3,2,-2]],light:F.light,eye:F.eye,target:F.middle}
same(b0.inverse,b0.yt);near(dist(b0.rotated[2],directed.minus.rotated[2]),.02)
near(dist(legs[0],legs[2]),Math.SQRT1_2);near(dist(...directed.offset),sqrt2)
for(let i of [0,1])near(dist(legs[i],legs[i+1]),.5)
directed.glass=sectionRay(...directed.offset,'glass');near(directed.glass.t,1.966)
directed.level=sectionRay(F.eye,add(F.eye,Z));near(F.middle[1]-directed.level.p[1],.77)
directed.glassLevel=sectionRay(F.eye,add(F.eye,Z),'glass');assert.equal(directed.glassLevel.hit,false)
directed.aim=sectionRay(F.eye,F.middle);assert.equal(directed.aim.hit,true)
proof.directed=directed
proof.sourceMarks=F.marks
proof.table=[tables(),tables(true)]
for(let [i,r] of proof.table[0].slice(1,4).entries()){
 near(r.drop,.58);near(r.leftMiss,[2.775020865,2.701043392,2.580910496][i])
 near(r.rimMiss,[2.839687817,2.730990833,2.590352108][i])
 same(r.foot,proof.table[1][i+1].foot);same(add(r.foot,[0,.58,0]),r.pt)
}
const wm={b:[8.498361316,4.064113804,-1.23],w:[.979232178,0,-.202742057],m:[.773957299,0,.633237790]}
for(let ch of ['A','B']){
 const helix=coil(0,ch),rev=helix.slice().reverse(),g=valve(ch),sail=cloth(ch),t=tips(ch,.01)
 near(t.gap,.005411961);same(t.delta,mul(t.back,-1));near(g.gap,1.245445291)
 assert.equal(sail.length,4);sail.forEach(r=>same(r.from,r.back))
 assert.equal(helix.length,17);assert.deepEqual(rev.slice().reverse(),helix)
 for(let [i,r] of rev.entries()){near(r.radius,1.5);near(len(r.pitch),1);same(inverse(r.point,ch),coil(0,'A')[16-i].point)}
 const hips=body(0,ch);near(hips.V,.052168564)
 const W=vector(wm.w,ch),M=vector(wm.m,ch);assert.ok(dist(W,M)>.8)
 proof.charts[ch]={hips,otherFixture:{center:point(inverse(wm.b,'B'),ch),W,M},sail,extraBearing:0,independentValveTrial:g,reverseOrder:rev.map(r=>r.i),helix,t,sections:planes(ch),marks:F.marks.map(p=>point(p,ch)),feet:bridge(ch),halfs:legs.map(p=>point(p,ch))}
 for(let a of [C,H,I]) {
  let trial=start(ch,a),held=structuredClone(trial.cross)
  for(let [key,v] of [['lift'],['pause'],['back'],['chart',other(ch)],['try',a],['try',eq(a,I)?H:I],['sense',1],['miss'],['recover'],['cancel'],['foreign'],['stale'],['bell'],['find'],['recall'],['bar'],['cross']]){
   const old=trial;let [next,msg]=change(old,key,v);trial=next
   assert.deepEqual(trial.cross,held);assert.equal(trial.turn,0)
   if(['foreign','stale','bell','cross'].includes(key))assert.equal(trial,old)
   if(key==='back')same(trial.now,C)
   if(key==='recall')same(trial.now,a)
  }
  assert.equal(change(trial,'release')[0].cross,null)
  const closed=change(trial,'withdraw')[0];assert.equal(closed.cross,null);assert.equal(change(closed,'try',a)[0],closed)
  proof.trials.push({ch,a,retained:trial.cross,turn:trial.turn})
 }
}
assert.equal(readMark([.32,.48]),null)
let s=start()
const go=(...args)=>{s=change(s,...args)[0]}
fs.mkdirSync('plates',{recursive:true})
const save=id=>{const svg=plate(s);assert.ok(!/NaN|undefined|Infinity/.test(svg));fs.writeFileSync('plates/'+id+'.svg',svg+'\n');proof.frames.push({id,s})}
save('01-held');go('lift');go('pause');go('back');save('02-back');go('chart','A');go('try',I);save('03-two');go('sense',1);save('04-plus');go('miss');save('05-miss');go('recover');go('sense',-1);go('step',26);save('06-minus')
s=start('A',I);go('back');go('chart','B');go('try',H);go('step',27);save('07-reciprocal');go('release');save('08-release');s=start('B',C);save('09-center')
fs.writeFileSync('witness.json',JSON.stringify(proof,null,1)+'\n')
console.log('PASS 6 × 3 signed Fold cases, 6 election courses, both inverses and boundary comparisons, cloth, coil, optics and 9 views.')
````

### test.py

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
url='http://127.0.0.1:'+str(server.server_port)+'/In-medias-res.html'
with sync_playwright() as w:
 b=w.chromium.launch(executable_path='/usr/bin/chromium',args=['--no-sandbox'])
 p=b.new_page(viewport={'width':1250,'height':930},has_touch=True)
 errors=[]
 p.on('pageerror',lambda e: errors.append(str(e)[:160]))
 p.set_default_timeout(6500)
 p.goto(url)
 print('startup',errors,p.title(),flush=True)
 def js(q):return p.evaluate(q)
 def ck(q):assert js('Boolean('+q+')'),(q,js('s'),errors)
 def action(k,n=None,key=False):
  b=p.locator('[data-key="'+k+'"]'+('' if n is None else '[data-n="'+str(n)+'"]'))
  if key:b.press("Enter")
  else:b.click()
 def press(id):p.locator('#'+id).press('Enter')
 def startcase(n):p.locator('[data-start="'+str(n)+'"]').click()
 ck("s.chart==='B' && s.cross.elected==='B'")
 for k in ['lift','pause','back']:action(k,key=True)
 ck("!s.contact && s.phase==='returned' && s.cross.token==='example-1'")
 press('quick');ck("s.chart==='A' && s.cross.elected==='B' && s.phase==='preview' && eq(s.now,H)")
 assert "4.13718953" in p.locator('#retain').inner_text()
 action('try',2,True);action('find',key=True)
 ck("eq(s.now,I) && eq(s.cross.a,H) && s.focus && s.turn===0")
 assert 'shown A' in p.locator('#retain').inner_text()
 p.screenshot(path='after.png')
 token=js('JSON.stringify(s.cross)')
 action('miss');ck("s.miss&&eq(s.now,I)")
 action('recover');ck('!s.miss')
 for n in [1,-1,0]:
  action('sense',n,True);ck('s.sense==='+str(n))
 p.locator("summary").filter(has_text="Try the refusals").click()
 for k in ['stale','foreign','bell']:action(k);assert js('JSON.stringify(s.cross)')==token
 p.locator('#along').press('ArrowLeft');p.locator('#across').press('ArrowRight');ck('s.now[0]===.245&&s.now[1]===-.12')
 p.locator('#seated svg').click(position=dict(x=262,y=227));ck("s.phase==='preview'&&s.turn===0")
 action('cancel');press("quick")
 pad=p.locator('#pad');pad.scroll_into_view_if_needed();box=pad.bounding_box();x,y=box['x']+box['width']/2,box['y']+25
 client=p.context.new_cdp_session(p)
 def gesture(kind,d):
  client.send('Input.dispatchTouchEvent',{'type':kind,'touchPoints':[] if d==0 else [{'x':x-d,'y':y,'id':0},{'x':x+d,'y':y,'id':1}]})
 for end,d,n in [('touchEnd',25,1),('touchCancel',98,-1)]:
  gesture('touchStart',60);gesture('touchMove',d);p.wait_for_function('s.sense==='+str(n));gesture(end,0);p.wait_for_function('s.sense===0')
 for n in [25,26,27,28]:action('step',n)
 action('swap');ck('s.swap && s.turn===0');assert js('JSON.stringify(s.cross)')==token
 with p.expect_download() as dl:press('save')
 assert 'Station24' in dl.value.suggested_filename
 action('release');ck('s.cross===null&&s.touch');p.reload();ck('!s.cross&&s.touch&&s.phase==="free"')
 action('try',0);action('lift');ck('s.phase==="preview"&&!s.cross');action('bar');action('cross');ck('eq(s.cross.a,C)')
 action('release');action('back')
 p.locator('summary').filter(has_text='Try the refusals').click()
 for i in [0,1,2,3]:
  startcase(i);action('back');press('quick');ck('s.chart!==s.cross.elected&&eq(s.cross.a,s.now)')
 action('withdraw');p.reload();ck('s.withdrawn&&!s.cross');action('try',1);ck('s.phase==="free"')
 p.locator('summary').filter(has_text='Try the refusals').click()
 action('fresh');startcase(1);action('back');press('quick');action('try',2);action('sense',1)
 for w in [1280,390,320]:
  p.set_viewport_size(dict(width=w,height=950))
  ck("document.documentElement.scrollWidth<=innerWidth+1")
  ck("!document.body.innerText.includes('undefined') && !document.querySelector('#pair').innerHTML.includes('NaN')")
  if w==390:
   press('zoom');press('zoom');p.evaluate('scrollTo(0,0)');p.screenshot(path='mobile.png')
 p.set_viewport_size(dict(width=1040,height=985));p.set_content('<body style="margin:0">'+js("plate(s)")+'</body>');p.screenshot(path='plate.png',full_page=True)
 assert not errors,errors
 print('PASS Chromium',b.version,'· keyboard and pointer, same and different previews, reciprocal cases, elected ZERO, early lift, cancellation, two touches, Return, release, mock withdrawal, reopen, SVG and widths 1280/390/320.')
 b.close()
server.shutdown()
````
