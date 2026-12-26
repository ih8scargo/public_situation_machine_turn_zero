# CR-289 · The Wobbling Square

Open CR-289.html in a current browser. It runs locally. All six views share one example. The earlier studies are under Earlier studies. Their controls run separately.

1. At Seated, choose FIRST TOUCH, Try CENTER and Cancel. Try +⅛. Lift before election. Cancel. The two lock readings stay free.
2. Try +⅛ again. Elect Bar, then Elect Cross. Lift, Pause and BACK HERE. The disk returns to the mint origin. The ring remains on your point. Try Miss and Return A. Choose chart B and Find Cross. Compare the two B points and their original chart. The same mark is still yours.
3. While held, open Section. Compare Level Eye, Aim at CENTER and Reliable FOUR. Switch ray direction. At Pinch, use two touches on the pad or slide right with a mouse. Let go. The accessible Pinch and hold button latches the comparison until Release. Wobble and Flat independently turn the leaf about B. Open Measure OUT by ONE below the picture.
4. Seat & Cup separates the hip trial from the Cloth roll. Helix can be squeezed and released at any mark. Bridge lets you inspect 24 through 28 and reverse the three proposed names. Travel stays at TURN ZERO.
5. Return to Seated and Release Cross separately. Try Tail B trial or Independent for the two other reported addresses. Change Offer only to compare the separate public example. No authority changes. Withdraw example grant simulates withdrawal locally, including clearing the controls. A fresh grant does not recover an old LOCK.

Use Tab, Enter, Space and slider arrow keys. On a small screen, Enlarge drawing lets you pan. Open OUT-Reading-Menting for the numbers and precise holds. Use Save view as SVG for the current main image.

Measurements use filed coordinates. Pinch, centered net, ball, turns, mounting comparisons and memory rules are PRETEND. No account, camera, sound, material or installed receiver is accessed. Tab storage, where available, retains the FIRST TOUCH example and withdrawal, with both controls reopened free. An active Cross surviving a real reload remains unproven.

For reproduction, run `python3 build.py`, `node run.cjs verify.js` and `python3 check.py` in this directory. The browser replay uses Python Playwright and /usr/bin/chromium over an ephemeral loopback port. The self-contained HTML needs neither tool. The JSON contains public reference data and trial numbers. The readings and exact source addresses accompany return.md.

— Projectioning-er MOBS

## Documentary reproduction

For the current six views, put [source.json](source.json) beside the following ten listings using the filenames shown. The ordinary bundle also includes the historical CR-288.html. Without that file the builder links its historical Return. [Trial readings](witness.json) · [Source index](addresses.json). The browser replay uses the fixed Chromium path in check.py.

### frame.html

````html
<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><link rel="icon" href="data:,">
<title>The Wobbling Square · CR-289</title>
<style>
*{box-sizing:border-box}body{background:#f6f4ed;color:#132f37;font:16px/1.48 system-ui,sans-serif;margin:0}main{max-width:1270px;margin:auto;padding:18px 34px 60px}h1,h2,p{margin:0}h1,h2{font:normal clamp(36px,4vw,56px)/1.09 Georgia,serif;letter-spacing:-.044em}h2{font-size:32px;margin:0 0 8px}
.k,small,dt{font:650 12px/1.4 ui-monospace,monospace;text-transform:uppercase;letter-spacing:.07em}header,.identity,.rows,nav,.rail,.mast,.pair,.buttons,.foot{display:flex;align-items:center;gap:10px;flex-wrap:wrap}header,.mast,.rail,.foot{justify-content:space-between}header{border-bottom:1px solid #b2c4bc;padding-bottom:12px}header svg{width:34px}
.mast{margin:18px 0}.mast p{margin-top:5px;color:#406068}select,button{background:#fffcf5;color:inherit;border:1px solid #aebfb8;border-radius:7px;padding:10px 13px;cursor:pointer;font:600 14px/1.35 system-ui;min-height:43px}button:disabled{opacity:.45;cursor:default}
button:hover:enabled,select:hover{background:#ece3cc}button:focus-visible,select:focus-visible,summary:focus-visible,input:focus-visible{outline:3px solid #bd6528;outline-offset:3px}
button[aria-pressed=true],.solid,.solid:hover:enabled{background:#14534e;color:#fff;border-color:#14534e}button[aria-pressed=true]:hover:enabled,.solid:hover:enabled{background:#23695f}button.danger{border-color:#bf8a72;color:#8f3323}
nav{display:grid;grid-template-columns:repeat(6,1fr);gap:6px}nav button{border-color:transparent;white-space:nowrap}nav span{font:12px ui-monospace,monospace;opacity:.74;margin-right:8px}
.rail{background:#e3ede6;border:1px solid #c6d9ce;padding:9px 14px;border-radius:9px;margin:13px 0 18px;gap:8px}.rail b{color:#185951}.rail button{min-height:36px;padding:7px 10px}
#layout{display:grid;grid-template-columns:minmax(0,2.35fr) minmax(278px,1fr);gap:25px}#drawing svg{width:100%;display:block;border-radius:12px}#drawing{min-height:1px}aside{min-width:0}aside p{font-size:15px;color:#405d63}#controls{display:grid;gap:9px;margin:13px 0}#controls button{flex:auto}#controls .buttons{gap:6px}.doors{display:grid;grid-template-columns:repeat(4,1fr);gap:5px}
#note{font-size:16px;min-height:47px;color:#19433f;padding:10px 4px}#note.refused{color:#8d301c}#menu{display:flex;align-items:center;justify-content:center;gap:12px;font-size:17px;min-height:65px;background:#f4cd84;color:#102b35;border:1px solid #d4af6f}
.hold{touch-action:none;-webkit-user-select:none;user-select:none;-webkit-touch-callout:none;position:relative;overflow:hidden}.hold.pressing:after{position:absolute;content:"";height:5px;background:#308677;left:0;bottom:0;width:100%;animation:sweep var(--span) linear;transform-origin:left}@keyframes sweep{from{transform:scaleX(0)}to{transform:scaleX(1)}}
#readings{display:grid;grid-template-columns:repeat(4,1fr);gap:12px;border-top:1px solid #a8bdb6;border-bottom:1px solid #a8bdb6;padding:15px 0;margin:10px 0 16px}dt{color:#245c53;margin-bottom:4px}#readings div:last-child dt{color:#963b27}dd{margin:0;line-height:1.4;font-size:15px}label{font-size:14px;font-weight:600}input[type=range]{display:block;width:100%;accent-color:#12534a;margin:8px 0}output{font:600 14px ui-monospace,monospace;color:#135c53}details{border-top:1px solid #c5cfc8;padding:13px 0}summary{cursor:pointer;color:#144d47;font-weight:650}#facts{display:grid;grid-template-columns:1fr 1fr;gap:16px;margin:16px 0 0;overflow-wrap:anywhere;font-size:15px}#facts b{display:block;color:#175852}#facts p{margin:2px 0}a{color:#135951}.foot{font-size:14px;margin-top:14px}.hint{border-left:3px solid #c28449;padding:7px 12px;background:#eee7d6;border-radius:0 6px 6px 0;font-size:14px}#archive{width:100%;height:900px;border:0}#layout[hidden],#archive[hidden]{display:none}
@media(max-width:900px){nav{grid-template-columns:repeat(3,1fr)}main{padding:14px}#layout{gap:14px}#readings{grid-template-columns:repeat(2,1fr)}}
@media(max-width:750px){#layout{display:flex;flex-direction:column}#note{min-height:0}aside{width:100%}#facts{grid-template-columns:1fr}h2{font-size:27px}.k,small{font-size:11px}#drawing{overflow:auto}nav button{padding:7px 2px;font-size:13px}nav span{font-size:11px;margin-right:4px}.rail{padding:8px}.mast{margin:12px 0}header small:last-child{font-size:10px}.rail .k{width:100%;order:3}.pair{gap:6px}#readings dd{font-size:14px}#big{display:inline-block}}@media(max-width:390px){main{padding:10px}nav span{display:none}#readings{gap:8px}h1{font-size:31px}.pair label{font-size:13px}.pair select{padding:6px}header{gap:4px}.identity{gap:5px}button{padding:9px}.rail b{font-size:14px}}
#zoom{display:none}@media(max-width:750px){#zoom{display:block;font-size:13px;padding:5px 9px;margin-top:6px;min-height:34px}#drawing.large svg{width:800px}#drawing.large{max-width:calc(100vw - 28px);overflow-x:auto;overscroll-behavior-inline:contain}} .pad{touch-action:none;user-select:none;display:grid;place-items:center;border:2px dashed #4a766c;background:#e3ede6;font-size:14px;font-weight:600;padding:14px 0;min-height:74px;border-radius:12px}input[type=range]{width:100%;accent-color:#186458;min-height:25px}#facts{overflow-wrap:anywhere}#facts h3{font-size:16px;margin:5px 0}#facts p{margin-top:3px} #controls label{display:block}.k{letter-spacing:.04em} @media(max-width:390px){nav span{display:none}.pair{gap:5px}} #compare{display:flex;flex-wrap:wrap;justify-content:space-between;gap:8px;background:#e2ede7;padding:12px;border-radius:6px;font:14px/1.55 system-ui}#compare b{display:block;color:#185951} #controls select{max-width:100%} #aux svg{display:block;width:100%;max-width:840px;margin:12px auto;border-radius:12px} </style></head><body><main>
<header><div class="identity"><svg viewBox="0 0 36 36" aria-hidden="true"><path d="M2 8L18 2L34 8V28L18 34L2 28Z" fill="#13554f"/><path d="M2 8L18 15L34 8M18 15V34M2 8L18 34L34 8" fill="none" stroke="#fdf7e9" stroke-width="1.5"/><circle cx="18" cy="15" r="4" fill="#ffb85d"/></svg><small>Projectioning &amp; Lanterning</small></div><small>CR-289　/　PRETEND</small></header>
<div class="mast"><div><h1>The Wobbling Square</h1><p>Station 24　/　Take hold off CENTER. Lift. Find the same point again.</p></div>
<div class="pair"><label for="owner">Offer</label><select id="owner"><option value="A">A → B</option><option value="B">B → A</option></select><label for="chart">Chart</label><select id="chart"><option>A</option><option>B</option></select></div></div>
<nav aria-label="Diorama views"></nav>
<div class="rail"><b id="held"></b><span class="k" id="where"></span><div class="buttons"><button id="previous">↶ Previous</button><button id="back">BACK HERE</button></div></div>
<div id="layout"><section><div id="drawing"></div><button id="zoom" aria-pressed="false">Enlarge drawing</button><p id="note" role="status" aria-live="polite"></p></section><aside><h2 id="title"></h2><p id="help"></p><div id="controls"></div><p class="hint" id="limit"></p></aside></div>
<div id="compare"></div><dl id="readings"></dl>
<details id="gauge"><summary>Measure OUT by ONE and UP through FIVE</summary><div id="aux"></div><p>In A the lines compare two unit directions from one origin. OUT follows ZERO to Table. Rotate +45° around X. The change in depth is invisible on this XY view. Numbers on the right follow your chart. The translation to FIVE is a PRETEND test. No mount follows from it.</p></details>
<details id="inspection"><summary>OUT-Reading-Menting　·　points, owners, directions and refusals</summary><div id="facts"></div></details>
<button id="grant">Withdraw / renew example grant</button>
<details><summary>How to work this study</summary><p>Start seated. Use “Try CENTER” and cancel. Try +⅛ on the same Line. Elect the Bar, then the Cross. Lift, pause and go BACK HERE. Find the Cross again. Release it separately. Use any view while it is held. Each control works by keyboard. Use the arrow keys on sliders. All measurements are in EX-TENT unless marked.</p><p>Mint marks the reference. Gold marks the example. Coral flags a miss or a HOLD. In PRETEND, the two fingers move on a pad, not on the real Glass. The name of a grant, the selected chart, your FIRST TOUCH sample and withdrawal can be kept in this tab. No camera, account or private File is used. No material moves.</p></details>
<details id="prior"><summary>Earlier studies　·　CR-288, CR-287 and CR-286</summary><p>Historical controls run separately. CR-288 here predates the 11121fd4 change. Its combined reset is superseded by separate Cross release. Continue through the earlier studies for Hailing, Rapier and the prior Fold.</p><iframe id="archive" hidden title="Earlier CR-288 study"></iframe></details>
<div class="foot"><span>Documentary trial　·　No signed receipt or material TURN</span><div class="buttons"><a id="source" target="_blank" rel="noopener">CR-289 ↗</a><button id="save">Save view as SVG</button></div></div>
</main><script>
const F=/*INPUT*/;
const commission=/*REF*/;
const archiveDoc=/*ARCHIVE*/;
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
function contract(owner){
 return {owner,recipient:other(owner),source:'Atlas A · same File',file:'public example',revision:1,door:1,pocket:1,line:'L1',mark:7,election:owner==='A'?O:[.125,-.1,0],datum:'illustrative-plane-'+owner,receipt:'demo B58/'+owner,grant:'example/'+owner,stamp:'Screen'}
}
function readPair(owner,ch,trial,live=true){
 const a=contract(owner)
 if(!live)return {refused:'withdrawn'}
 for(const key of Object.keys(a))if(JSON.stringify(a[key])!==JSON.stringify(trial?.[key]))return {refused:key}
 const p=add(F.civic.origin,a.election),q=point(p,ch),k=vector(Z,ch)
 return {...a,chart:ch,point:q,normal:k,inverse:inverse(q,ch),residual:Math.max(dist(inverse(q,ch),p),dist(unvec(k,ch),Z))}
}
function opening(p,q,limits,z){
 const v=sub(q,p)
 if(Math.abs(v[2])<1e-12)return {state:'parallel'}
 const t=(z-p[2])/v[2],at=add(p,mul(v,t)),margins=[0,1].map(i=>Math.min(at[i]-limits[0][i],limits[1][i]-at[i]))
 return {at,t,sign:Math.sign(v[2]),margins,state:t<0?'behind':t>1?'beyond':Math.min(...margins)<-1e-12?'miss':'hit'}
}
function rays(ch){
 const T=p=>point(p,ch),reach=[3,2.4,-.92]
 return [[F.eye,reach,'Eye'],[F.light,F.opening,'Light'],[F.body.Rfingers,reach,'Finger probe'],[F.slate[0],add(F.slate[0],mul(Z,.12)),'Slate corner'],[mean(F.slate[0],F.slate[2]),reach,'Slate center'],[[3,2.4,-2],[3,2.4,-.9],'Centered control'],[[4.1,2.4,-2],[4.1,2.4,-.9],'Lateral control']].map(([p,q,id])=>{
  const run=(start,end)=>['glass','monitor'].flatMap(key=>F.stock[key].map((x,i)=>{
   const r=opening(start,end,F.stock[key],x[2]);return {...r,at:r.at?T(r.at):null,id:key+i}
  })).sort((a,b)=>a.t-b.t)
  const front=run(p,q),back=run(q,p),stop=list=>list.find(a=>a.state==='hit'&&a.id.startsWith('monitor'))?.id||null
  return {id,from:T(p),to:T(q),front,back,stop:stop(front),reverseStop:stop(back)}
 })
}
const cases={touch:[4.32,4.4],beyond:[4.41,4.42],reverse:[4.45,4.3],miss:[4.3,4.45],stale:[4.3,4.45],pass:[4.3,4.45],repeat:[4.3,4.45]}
// A test frame carried into the filed Perch. The extra four corners are illustrative.
function sweep(name,lock,already=false,ch='A'){
 const T=p=>point(p,ch),down=vector([0,-1,0],ch),[l,r]=F.ground.map(T),dir=unit(sub(r,l))
 const perch=F.screens.perch,mid=mean(perch[0],perch[2])
 const locked=perch.map(p=>add(add(mid,mul(sub(p,mid),.5)),name==='miss'?[2,0,0]:O))
 const frame=perch.concat(locked).map(T),scores=frame.map(p=>dot(sub(p,l),down)),along=frame.map(p=>dot(sub(p,l),dir))
 const last=-Math.min(...scores),travel=last+Math.max(...scores)-Math.min(...scores),eps=1e-9
 const finite=along.every(x=>x>=-eps&&x<=dist(l,r)+eps)
 const [prev,next]=cases[name],same=lock&&name!=='stale',full=next-last>eps
 const strict=finite&&next<=travel&&next>prev&&prev-last<=eps&&full
 const reason=!same?'Current elected LOCK required':!finite?'Outside finite edge':already||name==='repeat'?'First receipt already recorded':next<prev?'Reverse travel':prev-last>eps?'Already beyond contact':!full?'Touch only':strict?'First locative PRETEND receipt':'No forward passage'
 return {name,edge:[l,r],frame,down,scores,along,last,travel,finite,prev,next,full,clearance:next-last,strict,reason,grant:same&&strict&&!already&&name!=='repeat',detent:null,turn:0}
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
````

### model.js

````javascript
// CR-289. All state is a detached demonstration. One signed parameter on v=0.
const sqrt2=Math.SQRT2,rt=unit([1,-1,0]),halfPath=[F.seat,[3,1,-3.5],[3.5,1,-3.5]],range=n=>Array.from({length:n},(_,i)=>i)
const initial={view:0,owner:'A',chart:'A',touch:false,phase:'free',u:0,v:0,miss:false,elected:null,bar:null,lock:null,look:false,contact:false,revoked:false,grant:1,turn:0,
 ray:0,angle:30,reverse:false,reciprocal:false,rock:0,pinch:0,same:false,pitch:0,roll:0,winding:0,squeeze:0,step:0,swap:false,slot:1}
const titles=['Seated','Section','Pinch','Seat & Cup','Helix','Bridge']
const active=s=>s.lock??s.bar??s.u, ref=s=>s.phase==='returned'&&!s.look?0:active(s)
const signed=s=>strU(active(s))+(s.v?' / '+strU(s.v):''),herePoint=s=>purchase(active(s),s.chart,s.rock,s.v)
const strU=u=>u===0?'CENTER':(u>0?'+':'−')+fmt(Math.abs(u))
const U=unit(sub([6,3,-2],[3,0,-2])),D5=turn(U,X,45),FIVE=add([6,3,-2],mul(D5,dist(...F.five)))
function purchase(u,ch,depth=0,v=0){
 const a=F.pocket,[hu,hv]=a.halfSpans,delta=add(mul(a.basis[0],u*hu/.5),mul(a.basis[1],v*hv/.5)),p=add(a.center,delta)
 const T=p=>point(p,ch),V=p=>vector(p,ch),n=a.basis[2],face=a.footprint
 const valid=Math.abs(v)+F.crossSource.stockHalf[1]<=.5&&Math.abs(u)+F.crossSource.stockHalf[0]<=F.crossSource.addressHalf
 const directed=[F.eye,F.light].map(q=>{const r=finiteCut(q,p,face),sign=dot(sub(p,q),n);return {from:T(q),at:T(r.p),sign,t:r.t,margin:r.margins,ok:Math.min(...r.margins)>=0&&Math.abs(r.t-1)<1e-9&&sign<0}})
 const b=bend(depth),c=[2,2,0],local=[2+u,2+v,0],m=u+v>0?pivot(local,c,rt,b.angle):local
 // Aligned in this study only. No elected translation or roll onto the physical FIVE.
 const shift=sub(plane(m),F.here.center),to5=q=>add(FIVE,sub(q,F.here.center))
 const ee=unit(sub(b.E,add(b.yt,[0,0,depth*(sqrt2-1)])))
 return {u,v,valid:valid&&directed.every(r=>r.ok),directed,origin:T(a.center),point:T(p),datum:a.key,road:a.road,basis:a.basis.map(V),normal:V(n),scaled:len(delta),cross:T(add(F.throat,[u,v,0])),crossing:T(plane(local)),rocked:T(plane(m)),five:T(FIVE),tip:T(to5(plane(m))),four:F.here.boundary.slice(0,4).map(T),shift:V(shift),local,m,back:u+v>0?pivot(m,c,rt,-b.angle):m,
   originError:dist(p,a.center),inverseError:dist(inverse(T(p),ch),p),vBack:dot(sub(inverse(T(p),ch),a.center),a.basis[1])*.5/hv,uBack:dot(sub(inverse(T(p),ch),a.center),a.basis[0])*.5/hu,
   fold:{...b,enteringTangent:ee,enteringLength:dist(b.E,add(b.yt,[0,0,depth*(sqrt2-1)])),actualDelta:V(sub(plane(m),plane(local)))},mounted:null}
}
function pinch(f,same,ch){
 const k=[.01*Math.sqrt(Math.max(0,1-f*f)),0,0],a=add(joint,add(mul(k,-1),mul(Z,(same?1:-1)*f*.01))),b=add(joint,add(k,mul(Z,f*.01)))
 return {f,same,arms:[dist(a,joint),dist(b,joint)],ends:[a,joint,b].map(p=>point(p,ch)),span:dot(sub(b,a),Z),stockMount:null}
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
const rayNames=['Level Eye','Aim at CENTER','Light to opening','Finger to face','Equal-depth miss','Eye to Pocket','Light to Pocket','Eye through Finger','Reliable FOUR','Center control']
function beams(s){
 const p=purchase(active(s),'A',0,s.v).point
 const start=F.eye,h=F.body.Rfingers
 const [a,b]=[[start,[3,1.63,-.90]],[start,add(start,mul(sub(F.civic.origin,start),1.06))],[F.light,F.opening],[h,[3,2.4,-.92]],[[4.1,2.4,-2],[4.1,2.4,-.9]],[start,p],[F.light,p],[start,add(start,mul(sub(h,start),5))],[start,add(start,mul(sub([3,.4,-1],start),1.05))],[[3,2.4,-2],[3,2.4,-.9]]][s.ray]
 const trace=(from,to)=>['glass','monitor'].flatMap(k=>F.stock[k].map((q,i)=>{
  const hit=opening(from,to,F.stock[k],q[2]);return {...hit,at:hit.at&&point(hit.at,s.chart),id:k+(i?' OUT':' IN')}
 })).sort((x,y)=>x.t-y.t).map((r,i,l)=>({...r,blocked:l.slice(0,i).some(x=>x.state==='hit'&&x.id.startsWith('monitor'))}))
 return {a:s.reverse?b:a,b:s.reverse?a:b,forward:trace(a,b),reverse:trace(b,a),hits:s.reverse?trace(b,a):trace(a,b)}
}
function act(prev,a,n){
 const s={...prev},out=m=>[s,m],no=m=>[prev,m]
 if(a==='view'){s.view=n;return out('Same occasion. '+hints[n])}
 if(a==='chart'){s.chart=n;return out('Chart '+n+' reads the same points once. The Seat, LOCK and FOUR stay put.')}
 if(a==='owner'){s.owner=n;return out('Compare the other public offer. Your Door and Cross stay local.')}
 if(a==='withdraw'){Object.assign(s,{phase:'free',revoked:true,u:0,bar:null,lock:null,contact:false,look:false,pinch:0,rock:0,v:0,miss:false,elected:null});return out('Offering withdrawn. The example clears its local controls too. The Seat and FIRST TOUCH remain yours.')}
 if(a==='renew'){Object.assign(s,{revoked:false,grant:s.grant+1,phase:'free',u:0,v:0,miss:false,elected:null,bar:null,lock:null,contact:false,look:false,pinch:0,rock:0,v:0,miss:false,elected:null});return out('A fresh example. The old grant cannot carry a LOCK. Start again at CENTER.')}
 if(a==='miss'){if(purchase(.48,s.chart,0,.48).valid)return no('Miss test unavailable.');s.miss=true;return out('The red tip is outside the finite address. Your point remains. Follow Diagonal A to return.')}
 if(a==='recall'){s.miss=false;return out('Miss cleared. The original mark and both Lines remain.')}
 if(['rock','pinch'].includes(a)&&n>0&&s.lock===null)return no('Register the point first. At Seated, elect the Bar and then the Cross.')
 if(a==='back'||a==='cancel'){
  s.miss=false
  if(s.lock===null){s.v=0;s.elected=null}

  Object.assign(s,{contact:false,bar:null,look:false,phase:'returned',u:0})
  return out(s.lock===null?'CENTER restored. Your Seat, prior FOUR and FIRST TOUCH remain.':'Bar back at CENTER. Cross still at '+signed(s)+'. Find it, then release separately.')
 }
 if(a==='touch'){s.touch=true;return out('FIRST TOUCH by accessible choice. The two prepared HALFs meet. No position was taken from your body.')}
 if(a==='lift'||a==='pause'){s.contact=false;return out((a==='lift'?'Contact ends. ':'Paused. ')+(s.lock!==null?'The Cross keeps '+signed(s)+'.':s.bar!==null?'Bar alone keeps the point.':'No LOCK. A preview can be cancelled.'))}
 if(a==='find'){if(s.lock===null)return no('There is no current Cross. Elect the Bar, then the Cross.');s.look=true;return out('There it is. '+signed(s)+' is still yours. This changes only your Regard.')}
 if(a==='release'){if(s.lock===null)return no('No Cross to release.');s.lock=null;s.look=false;s.pinch=0;s.rock=0;if(s.bar===null){s.v=0;s.elected=null};return out('Cross released separately. '+(s.bar===null?'CENTER remains.':'The Bar has its own Return.'))}
 let v=0
 if(a==='tail'||a==='independent'){[n,v]=a==='tail'?[.125,-.1]:[.25,-.125];a='try'}
 if(a==='try'||a==='bar'||a==='cross'){
  if(s.revoked)return no('The offer was withdrawn. The old grant cannot answer.')
  if(!s.touch)return no('Start with FIRST TOUCH. The accessible button needs no coordinates.')
  if(s.lock!==null)return no('Your Cross is still held. Release it before replacing this example.')
  if(a==='try'){
   if(s.bar!==null)return no('BACK HERE before changing your locked Bar.')
   if(!purchase(n,s.chart,0,v).valid)return no('The .030 half-stock would leave the face. Point unchanged.')
   Object.assign(s,{u:n,v,elected:s.chart,miss:false,phase:'preview',contact:true,look:false})
   return out('TRY '+signed(s)+'. The gold point is a preview. Lift or cancel freely.')
  }
  if(a==='bar'){
   if(s.phase!=='preview')return no('Try a signed point first. A stale election cannot recover it.')
   s.bar=s.u;s.phase='locked';return out('Bar LOCK at '+signed(s)+'. The Cross still needs its own election.')
  }
  if(s.bar===null)return no('No current Bar LOCK for the Cross.')
  s.lock=s.bar;return out('Cross elected at the same address. Lift, pause and return the Bar.')
 }
 if(a in initial){
  s[a]=n
  const messages={reciprocal:'Same hips. Read the opposite direction before any twist.',ray:'Only the ray changes. Coral means the finite face was missed.',reverse:'Read the same cut from the opposite end. Opaque stock still stops sight.',angle:'Only the viewing angle moved. Your HOLD is unchanged.',rock:'The upper leaf rocks once around B. The gold aid at E stays still.',pinch:n?'Two .010 levers approach. Only their common directed span is counted.':'Released. The two tips are back at their starting positions.',same:'Compare lever senses at the same joint. Two equal lengths can give zero depth.',pitch:'The hips turn once about the fixed sacral example. The Seat remains yours.',roll:'The Cloth turns around the trial ray. Its reach stays short.',winding:'Inspect one station. The winding stays ordered.',squeeze:'Only pitch changes. The gold arrow compares the gathered rise with UP.',step:n===4?'28 can be read. Support across 27→28 is still missing.':'Your Seat stays at 24. Only the inspected station changes.',swap:'The names change. None of the feet moves onto the finite Table.',slot:'This changes only the displayed trial of passage.'}
  return out(messages[a])
 }
 return no('Unavailable.')
}
const hints=['Begin with FIRST TOUCH. Try CENTER, cancel, then try +⅛.','Compare the level Eye with the aim toward CENTER.','Pinch the levers. Rock the leaf independently.','Turn about the sacral point. Compare both Cloth courses.','Gather the winding, then let it go.','Read each foot. Test the reverse pairing and return to 24.']
````

### svg.js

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
const cut=x=>L([x,81],[x,418],fine,1)
function wrap(s,g,caption,foot){
 return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 840 500" role="img" aria-label="'+caption+'"><title>'+caption+'</title><defs><pattern id="grid" width="27" height="27" patternUnits="userSpaceOnUse"><path d="M27 0H0V27" fill="none" stroke="#20414b"/></pattern><radialGradient id="glow" cx=".35" cy=".26" r=".72"><stop stop-color="#ffe8ac"/><stop offset=".7" stop-color="#e99e42"/><stop offset="1" stop-color="#aa582e"/></radialGradient></defs>'+R(0,0,840,500,ink)+R(0,54,840,394,'url(#grid)')+R(0,0,840,54,'#0c222d')+M(25,33,'0'+(s.view+1)+'    /    '+caption,mint)+T(813,35,s.owner+' → '+other(s.owner)+'      ·      CHART '+s.chart,gold,16,'end',700)+g+R(0,448,840,52,'#0c222d')+T(24,480,foot,muted,16)+T(817,480,'TURN 0',mint,16,'end',650)+'</svg>'
}
````

### draw.js

````javascript
const mid=(x,y,t,c=paper,z=16)=>T(x,y,t,c,z,'middle',600),outline=(x,y,w,h,c,r=0)=>'<rect x="'+x+'" y="'+y+'" width="'+w+'" height="'+h+'" rx="'+r+'" fill="none" stroke="'+c+'" stroke-width="2"/>'
const ring=(p,r,c)=>O2(p,r,'none',c,2.3),seq=(a,c,w=2)=>path(a.concat([a[0]]),c,w)
const board=(p,t,c)=>node(p,t,c,13)
const show=(s,g,t)=>wrap(s,g,t,'01 / 01     ·     '+signed(s)+'     /     Bar '+(s.bar!==null?'LOCK':'free')+'     /     Cross '+(s.lock!==null?'LOCK':'free')+'     /     PRETEND')
function seated(s,p){
 const c=[266,229],q=[266+ref(s)*475,229-(s.phase==='returned'&&!s.look?0:s.v)*475],h=[266+active(s)*475,229-s.v*475]
 let g=R(38,79,456,308,'#0c1f29',15)+outline(38,79,456,308,fine,15)+R(52,93,428,272,'#173b47',6)+R(234,387,64,20,fine)+R(178,406,176,8,muted,4)
 g+=outline(124,113,284,232,mint,2)
 for(let i=0;i<=4;i++) g+=L([150+i*58,113],[150+i*58,345],fine,1.5)+L([150,113+i*58],[382,113+i*58],fine,1.5)
 const corners=[p.fold.xt,p.fold.yt,p.fold.ur,p.fold.ul].map(([x,y])=>[266+(x-2)*58,229-(y-2)*58])
 g+=poly(corners,'#234853',blue,2)+L([150,113],[382,345],blue,1.6,'6 5')
 g+=L([63,229],[469,229],mint,2)+L([266,125],[266,333],mint,1.2,'5 4')+ring(c,14,mint)+O2(c,3,mint)
 g+=L([150,345],[382,113],gold,1.8,'6 5')+M(391,129,'A',gold)+M(391,343,'B',blue)
 if(s.miss)g+=L([382,113],[404,91],red,1.8,'4 4')+node([404,91],'×',red,11)
 g+=M(64,157,'L1',mint)+M(64,310,s.v?'u / v':'v = 0',muted)+M(417,157,'24',gold)+M(417,310,'04',blue)
 if(s.lock!==null)g+=ring(h,22,gold)+ring(h,25,gold)
 g+=O2(q,7,gold,ink,2)+mid(266,376,'PRETEND   /   centered net',muted,14)+cut(517)
 g+=M(543,97,'SEAT   /   FIRST TOUCH',mint)
 const a=[564,200],j=[649,200],b=[649,115]
 g+=arrow(a,[633,200],mint,4)+arrow(j,[649,129],gold,4)+board(a,'H',mint)+board(j,'J',paper)+board(b,'P',gold)+mid(605,182,'.50',mint)+T(667,162,'.50',gold,16)
 g+=T(701,127,'UP',gold,20)+M(701,147,'on paper')+M(546,237,'Yours     +     across     =     1.00')
 g+=L([542,259],[811,259],fine,1.5)+M(543,293,'POCKET DISPLACEMENT',mint)+T(541,335,fmt(p.scaled,5),gold,34)+T(543,367,s.look?'Regard the Cross':s.phase==='returned'?'Bar back at CENTER':s.phase==='preview'?'A point to try':s.bar!==null?'Bar appointed':'Ready at CENTER',paper,20)+M(543,402,s.contact?'Contact sample down':'No contact needed')
 if(s.lock!==null&&s.phase==='returned'){
  g+=R(528,266,303,175,ink)+M(543,294,'ORIGIN   /   '+s.chart,mint)+T(543,318,P(p.origin,5),paper,16)
  g+=M(543,350,'CROSS   /   '+s.chart+'    ·    chosen in '+s.elected,gold)+T(543,374,P(p.point,5),paper,16)
  g+=M(543,408,s.look?'Regard held point':'Bar back at CENTER',gold)
 }
 return show(s,g,'STATION 24    /    Looking straight ahead')
}
function section(s,p){
 const a=rad(s.angle),v=([x,y,z])=>[125+162*((z+3)*Math.cos(a)+(x-3)*Math.sin(a)),418-102*y+24*((z+3)*Math.sin(a)-(x-3)*Math.cos(a))]
 const r=beams(s),mask=(key,i)=>{let [[x,y],[X,Y]]=F.stock[key],z=F.stock[key][i][2];return [[x,y,z],[X,y,z],[X,Y,z],[x,Y,z]].map(v)}
 let g=poly(mask('monitor',0),'#224151',blue,2)+poly(mask('glass',0),'#68dbbc3d',mint,2)
 g+=L(v(ground),v(F.seat),mint,6)+L(v([3,1.07,-3.35]),v([3,1.07,-2.65]),muted,9)
 for(let [,i,j,w] of F.segments)g+=L(v(F.body[i]),v(F.body[j]),'#d8e6de',Math.max(w*160,4))
 g+=O2(v(F.body.head),13,paper)+O2(v(F.eye),5,gold)+O2(v(F.light),5,blue)
 g+=L(v(F.eye),v([3,1.63,-1.01]),muted,2,'4 5')+L(v(F.eye),v(F.civic.origin),mint,1.5,'5 5')+ring(v(F.civic.origin),8,mint)
 const door=purchase(active(s),'A',0,s.v)
 g+=poly(F.pocket.footprint.map(v),'#503f32',gold,1.5)+O2(v(door.point),5,gold)
 const stop=r.hits.find(x=>x.state==='hit'&&x.id.startsWith('monitor')),aim=stop?inverse(stop.at,s.chart):r.b
 if(stop)g+=L(v(aim),v(r.b),red,2,'4 4')
 g+='<defs><clipPath id="viewport"><rect x="0" y="56" width="541" height="388"/></clipPath></defs><g clip-path="url(#viewport)">'+arrow(v(r.a),v(aim),gold,3)+'</g>'
 if(s.ray===8)g+=node(v([3,.4,-1]),'R',gold,13)
 g+=M(26,105,'OBLIQUE   /   '+s.angle+'°',mint)+M(26,145,'Eye level   1.63')+M(26,168,'Aim rise    +.77')+M(25,399,'Seat 24',mint)+cut(549)
 g+=M(571,97,(s.reverse?'REVERSE':'FORWARD')+'   /   '+(r.b[2]>r.a[2]?'+':'−')+(s.chart==='A'?'Z':'Y'),mint)+T(571,134,rayNames[s.ray],paper,20)
 for(let [i,x] of r.hits.entries()){
  let y=183+i*46,t=x.blocked?'occluded':x.state==='hit'&&x.id.startsWith('monitor')?'stop':x.state
  g+=M(570,y,x.id.replace('glass','Glass ').replace('monitor','Monitor '))+T(812,y,t,t==='hit'?mint:t==='stop'?gold:red,16,'end',600)
 }
 g+=M(571,372,s.ray===8?'R   /   FOUR center':'Dotted guides only',blue)+M(571,399,'Eye level and aim')
 return show(s,g,'EYE  /  LIGHT  /  POINTING     ·     Finite section')
}
function foldView(s,p){
 const b=p.fold,to=([u,v,h])=>[231+80*(u-2)+14*(v-2),244-62*(v-2)+9*(u-2)-6000*h]
 let g=cut(462)
 const grid=([x,y])=>to([x,y,0])
 for(let i=0;i<=4;i++)g+=L(grid([i,0]),grid([i,4]),fine,1.5)+L(grid([0,i]),grid([4,i]),fine,1.5)
 const proj=x=>x.map(to),end=add([2,2,0],sub([2,2,0],b.E))
 g+=poly(proj([b.xt,b.E,end]),'#2b4f62',blue)+poly(proj([end,b.E,b.rotated[1],b.rotated[2]]),'#285851',mint)
 g+=path(proj([b.xt,b.yt,b.ur,b.ul,b.xt]),paper,1.5,'6 5')+path(proj([b.xt,b.E,b.rotated[1],b.rotated[2],end,b.xt]),mint,2.5)
 g+=L(grid([0,0]),grid([4,4]),gold,1.8,'5 5')+M(414,145,'A',gold)+L(grid([0,4]),grid([4,0]),blue,2)+M(44,94,'B   /   fixed',blue)+M(37,410,'Depth × 75',muted)
 const E=to(b.E),r=to(b.rotated[1]),ur=to(b.rotated[2])
 g+=O2(E,14,'url(#glow)')+T(E[0]-17,E[1]+33,'E',gold,16)+M(r[0]+10,r[1]+4,'YT',mint)+M(ur[0]+12,ur[1]-3,'UR',mint)+M(111,347,'XT',blue)
 g+=ring(grid([2,2]),11,paper)+O2(to(p.m),6,gold,ink,1.7)+M(299,406,'TWO in FOUR',paper)
 g+=M(487,91,'PINCH    /    two equal arms',mint)
 const f=s.pinch,j=[642,193],k=Math.sqrt(1-f*f)*68,arms=[[642-k,193+(s.same?-1:1)*68*f],[642+k,193-68*f]]
 g+=L([501,193],[781,193],muted,1,'6 5')+L([642,109],[642,276],muted,1,'5 5')
 arms.forEach((a,i)=>{const color=i?mint:gold;g+=L(j,a,color,5)+O2(a,9,color)+mid(i?747:533,161+(i?0:79),'.010',color,17)})
 g+=M(493,126,fmt((s.same?-1:1)*Math.asin(f)*180/Math.PI,1)+'°',gold)+M(736,270,fmt(Math.asin(f)*180/Math.PI,1)+'°',mint)+board(j,'J',paper)+mid(642,300,'Directed span   '+fmt(pinch(f,s.same,s.chart).span,4),paper,18)
 g+=L([488,319],[810,319],fine,1)+M(488,350,'LEAF   /   local depth',mint)
 for(let [i,[t,h]] of [['UR',b.depth],['YT',b.rotated[1][2]],['E',0]].entries())g+=M(488+i*111,378,t)+T(488+i*111,407,fmt(h,7),i===2?muted:gold,17)
 return show(s,g,'WOBBLING SQUARE    /    Flat guide and moving leaf')
}
function seatView(s,p){
 const b=body(s.pitch,'A'),q=valve('A',s.roll),sg=s.reciprocal?-1:1
 const v=([x,y,z])=>[219+sg*(x-3)*640,313-(y-1)*665+(z+3)*66]
 let g=cut(432)+M(29,84,s.reciprocal?'M    /    reciprocal':'W    /    FROM HERE',mint)
 g+=L([45,119],[394,119],mint,2)+O2([219,119],4,mint)+M(251,87,'5 mounts HELD',muted)
 g+=R(203,322,32,80,fine)+R(64,281,311,41,'#294c5e',5)+L([64,281],[375,281],blue,3)+mid(219,310,'Cushion',paper)+mid(219,417,'Horse Stanchion',muted)
 g+=path(b.p.map(v),muted,2,'5 5')+path(b.q.map(v),gold,3)
 b.q.forEach((x,i)=>{const a=v(x);g+=node(a,['XT','S','YT'][i],i===1?mint:gold,17)})
 g+=M(454,91,'CUP  /  COLLAR  /  VALVE',mint)
 const w=([x,y,z])=>[541-(z+1.425)*127+(x-2.25)*34,242-(y-1.275)*109+(x-2.25)*27],K=w(F.collar[0]),V=w(q.nearest)
 g+=L(K,V,red,2,'6 4')+L(w(F.collar[0]),w(F.collar[1]),blue,9)+seq(q.cloth.map(w),gold,3)+path(F.route.map(w),mint,3)+poly(F.valve.map(w),mint,mint,3)
 for(let x of q.cloth)g+=L(K,w(x),gold,1.4)+O2(w(x),5,gold)
 g+=O2(K,7,blue)+M(459,305,'Collar',blue)+M(740,339,'Valve',mint)+M(665,133,'Roll '+s.roll+'°',gold)
 g+=M(455,380,'Even the longest reach falls short',red)+T(454,413,fmt(q.gap,6)+'  EX-TENT',paper,21)
 return show(s,g,'DOWN UNDER    /    Two independent comparisons')
}
function helix(s,p){
 const a=coil(0,'A'),b=coil(s.squeeze,'A'),proj=([x,y,z])=>[212+(x-3)*101,249-y*115+(z+3)*39],i=s.winding
 let g=cut(441)+M(29,90,'17 marks    /    16 intervals',mint)+L([212,109],[212,393],blue,2,'5 4')
 const spiral=(f,c,t)=>{const pts=range(193).map(j=>{let h=j/96;return proj([3+1.5*Math.cos(-h*Math.PI*2),-1+h*(1-f),-3+1.5*Math.sin(-h*Math.PI*2)])});return '<polyline points="'+pts.map(q=>q.map(x=>fmt(x,2)).join(',')).join(' ')+'" fill="none" stroke="'+c+'" stroke-width="'+t+'"/>'}
 g+=spiral(0,fine,4)+spiral(s.squeeze,mint,2)
 for(let r of b)g+=O2(proj(r.point),4,ink,mint,2)
 g+=node(proj(b[i].point),i,gold,16)+M(27,420,'Fixed radius   1.50',muted)
 g+=M(469,91,'SNAIL SHELL    /    PRETEND',mint)+T(469,139,'Mark '+i+'    ·    '+i*45+'°',gold,24)
 g+=M(469,184,'Rise per winding')+T(469,216,fmt(1-s.squeeze),paper,23)+M(469,258,'Gathered over two')+T(469,290,fmt(s.squeeze*2),gold,23)
 g+=L([750,312],[750,161],fine,12)
 if(s.squeeze>0)g+=arrow([750,312],[750,312-s.squeeze*198],gold,6)
 g+=mid(750,342,'UP ?',gold,17)+M(469,385,'No drive to FIVE is filed.',red)+M(469,410,'Follow the marks back down.')
 return show(s,g,'CUBICAL LETTER CAGING    /    Gather the Line')
}
function bridgeView(s,p){
 const b=bridge('A',s.swap),v=([x,y,z])=>[93+(x-1.7)*108,396-y*75+(z+3)*17]
 let g=M(27,87,'SEVENTH    /    Y = 3.60',mint)+M(342,87,'Finite Table    /    Y = 3.02',blue)
 const table=[[4.5,3.02,-3.5],[7.5,3.02,-3.5],[7.5,3.02,-.5],[4.5,3.02,-.5]]
 g+=poly(table.map(v),'#274657',blue,2)+path(b.stations.map(v),mint,3)+L(v(b.stations[3]),v(b.stations[4]),red,4)
 for(let r of b.pairs)g+=L(v(r.point),v(r.foot),gold,2)+L(v(r.foot),v(r.nearest),red,1.8,'5 4')+O2(v(r.foot),4,gold)
 g+=node(v(b.stations[s.step]),24+s.step,gold,14)+M(25,245,'24 → 25 → 26 → 27 ⇢ 28',paper)+M(389,245,'All three feet fall outside the top.',red)
 g+=L([27,264],[812,264],fine,2)
 for(let [i,[x,title]] of [[30,'AT'],[121,'TRY'],[320,'RISE'],[462,'LATERAL MISS'],[695,'SUPPORT']].entries())g+=M(x,294,title,muted)
 for(let [i,r] of b.pairs.entries()){
  let y=332+39*i,c=s.step===i+1?gold:paper
  g+=T(30,y,r.station,c,19)+T(121,y,r.name+' ?',c,17)+T(320,y,fmt(r.rise),c,18)+T(462,y,fmt(r.miss,6),red,18)+M(695,y,'HELD',red)
 }
 return show(s,g,'STATION '+(24+s.step)+'    /    Five addresses, four intervals')
}
function picture(s){return [seated,section,foldView,seatView,helix,bridgeView][s.view](s,herePoint(s))}
function gauge(s){
 const p=herePoint(s),r=point(FIVE,s.chart),t=tips(s.chart,1)
 const a=[82,345],b=add(a,[244,-244]),c=add(a,[244,-172.534])
 let g=cut(413)+M(25,94,'ONE   /   structural directions',mint)
 g+=L(a,[326,345],fine,2,'6 4')+L(b,[326,345],fine,2,'6 4')+arrow(a,b,mint,3)+arrow(a,c,gold,3)+L(b,c,red,3,'4 3')+O2(a,5,paper)
 g+=T(280,94,'OUT',mint,17)+T(335,176,'UP',gold,17)+M(98,367,'X = 1 / √2')+M(31,404,'XY only   ·   depth changes by +.50')
 g+=M(437,92,'THE SAME MARK    /    '+signed(s),mint)
 g+=M(437,134,'FIVE  ·  structural')+T(437,161,P(r,6),paper,18)
 g+=M(437,198,'FIVE  ·  translated trial')+T(437,225,P(p.tip,6),gold,18)
 g+=M(437,262,'Due to the Fold alone')+T(437,289,P(p.fold.actualDelta,8),gold,17)
 g+=M(437,332,'Rotated minus original   /   ONE')+T(437,359,P(t.delta,7),mint,17)
 g+=M(437,403,'Incidence mount still HELD',red)
 return wrap({...s,view:6},g,'OUT BY ONE    /    UP FROM FOUR','Independent comparison    ·    measured directions    /    PRETEND placement')
}
````

### controls.js

````javascript
const $=x=>document.getElementById(x),nav=document.querySelector('nav'),key='psm.cr289.demo.1'
let s={...initial},note=hints[0],last=null
try{
 const z=JSON.parse(sessionStorage.getItem(key))
 if(z&&typeof z.touch==='boolean'&&['A','B'].includes(z.owner)&&['A','B'].includes(z.chart)&&typeof z.revoked==='boolean'&&Number.isSafeInteger(z.grant)){
  Object.assign(s,{touch:z.touch,owner:z.owner,chart:z.chart,revoked:z.revoked,grant:z.grant})
  note=z.revoked?'Withdrawn. The example stays closed.':z.touch?'Your FIRST TOUCH remains. This trial reopens at CENTER. Elect both local locks again.':note
 }
}catch{}
const btn=(a,t,v='',cls='')=>'<button type="button" class="'+cls+'" data-do="'+a+'" data-v="'+v+'">'+t+'</button>'
const row=(...t)=>'<div class="buttons">'+t.join('')+'</div>'
const slider=(a,t,min,max,step,unit='')=>'<label>'+t+'　<output id="'+a+'V">'+s[a]+unit+'</output><input type="range" id="'+a+'" aria-label="'+t+'" min="'+min+'" max="'+max+'" step="'+step+'" value="'+s[a]+'" data-unit="'+unit+'"></label>'
const choice=(a,labels)=>'<select id="'+a+'" aria-label="Choose '+a+'">'+labels.map((n,i)=>'<option value="'+i+'" '+(s[a]===i?'selected':'')+'>'+n+'</option>').join('')+'</select>'
const go=i=>btn('view','Next · '+titles[i],i,'solid')
const sweepNames=['Touch only','Forward passage','Reversed','Off edge','Already beyond','Stale occurrence','Repeat']
const sweepKey=['touch','pass','reverse','miss','beyond','stale','repeat']
function controls(){
 switch(s.view){
 case 0:return (s.touch?'':btn('touch','FIRST TOUCH · no coordinates','','solid'))+
 row(btn('try','Try CENTER',0),btn('cancel','Cancel'))+row(btn('try','Try +⅛',.125,'solid'),btn('try','Try −⅛',-.125),btn(s.miss?'recall':'miss',s.miss?'Return A':'Miss'))+
 row(btn('tail','Tail B trial'),btn('independent','Independent'))+row(btn('bar','1 · Elect Bar'),btn('cross','2 · Elect Cross'))+row(btn('lift','Lift'),btn('pause','Pause'),btn('back','BACK HERE'))+
 row(btn('find','Find Cross'),btn('release','Release Cross'))+go(1)
 case 1:return choice('ray',rayNames)+row(btn('reverse',s.reverse?'Read outward':'Reverse ray',+!s.reverse),btn('ray','Aim at CENTER',1))+slider('angle','Regard only',10,50,1,'°')+go(2)
 case 2:return '<div class="pad" id="pad">→　Pinch here or slide right　←</div>'+slider('pinch','Close the two arms',0,1,.01)+row(btn('pinch','Pinch and hold',1),btn('pinch','Release',0))+btn('same',s.same?'Opposed tips':'Test same sense',+!s.same)+slider('rock','Upper-right depth',0,.01,.0005)+row(btn('rock','Wobble',.01),btn('rock','Flat',0))+go(3)
 case 3:return row(btn('reciprocal',s.reciprocal?'Read W':'Read M',+!s.reciprocal),btn('pitch','Neutral',0))+slider('pitch','Hip trial',-45,45,1,'°')+row(btn('pitch','−45°',-45),btn('pitch','+45°',45))+slider('roll','Cloth roll',0,180,1,'°')+row(btn('roll','0°',0),btn('roll','135°',135),btn('roll','180°',180))+go(4)
 case 4:return slider('winding','Read station',0,16,1)+row(btn('winding','Previous mark',Math.max(0,s.winding-1)),btn('winding','Next mark',Math.min(16,s.winding+1)))+slider('squeeze','Gather the Line',0,.75,.05)+row(btn('squeeze','Squeeze ½',.5),btn('squeeze','Let go',0))+go(5)
 case 5:return row(...range(5).map(i=>btn('step',24+i,i,s.step===i?'solid':'')))+btn('swap',s.swap?'Restore proposed order':'Swap LARGE and LITTLE',+!s.swap)+choice('slot',sweepNames)+'<div id="pass"></div>'+go(0)
 }
}
function readings(p){
 const f=p.fold,h=body(s.pitch,s.chart),r=beams(s),pin=pinch(s.pinch,s.same,s.chart),q=valve(s.chart,s.roll),c=coil(s.squeeze,s.chart)[s.winding],b=bridge(s.chart,s.swap),a=contract(s.owner)
 const pp=(p,n=4)=>P(p,n),t=x=>pp(point(x,s.chart)),many=x=>x.map(y=>pp(y)).join(' → '),v=vector(Y,s.chart)
 const facts=[
 ['Your purchase · 01 / 01',s.touch?'H1 · example FIRST TOUCH 7. ':'FIRST TOUCH available. ','Seat '+t(F.seat)+'. '+p.datum+' · '+p.road+'. Prepared Line v = 0. Origin '+pp(p.origin,7)+' → particular '+pp(p.point,7)+'. Signed normal '+pp(p.normal)+'. Inverse u = '+fmt(p.uBack,6)+', v = '+fmt(p.vBack,6)+'.'],
 ['Separate acts','Bar '+(s.bar===null?'free':signed(s))+'. Cross '+(s.lock===null?'free':signed(s))+'. Looking at '+(s.phase==='returned'&&!s.look?'CENTER':signed(s))+'. ','A lift ends the contact example. BACK HERE returns the Bar. Only Release Cross lets the held mark go. A reload recovers the prepared FIRST TOUCH if tab storage is available. This study clears the two temporary locks on reload.'],
 ['Measured from filed data','Throat '+pp(p.cross)+'. Inclined FOUR '+pp(p.crossing)+'. ','Ordered corners '+many(p.four)+'. The Bar’s .15 half-width scales u from ±.50. The Cross uses u directly. Eye and Light signed tests '+p.directed.map(x=>fmt(x.sign,6)).join(' / ')+'.'],
 ['FIVE · PRETEND','Reliable tip '+pp(p.five,7)+'. Example '+pp(p.tip,7)+'. ','Translate the folded displacement once without rolling the basis. Flat reference plus '+pp(p.fold.actualDelta,8)+' due to rocking. The receiver and support stay HELD.'],
 ['Prepared ONE','Here → joint → across   '+halfPath.map(x=>t(x)).join(' → ')+'. ','.50 + .50 developed. Chord '+fmt(Math.SQRT1_2,6)+'. Physical finger and ends remain unmeasured.'],
 ['Separate offering · '+s.owner+' → '+a.recipient,s.revoked?'WITHDRAWN. ':a.receipt+' · '+a.stamp+' · public example grant '+s.grant+'. ','The source mark 7, its datum '+a.datum+' and the recipient’s own prepared CENTER stay distinct. No Door point supplies a missing authored point, Tail pin or receiver.']]
 const extra=[
 [['Straight ahead','The net is centered for reading. ','Line L1 goes from CENTER to the example. The address is magnified independently. Diagonal A returns. B folds. No physical Eye pose is inferred. The retained ring is the Cross. A small gold disk reads the Bar or your current Regard.']],
 [['Directed section',r.hits.map(x=>x.id+' '+(x.at?pp(x.at):'parallel')+' '+x.state+(x.blocked?' behind stop':'')).join(' · ')+'. ','Glass .009 transmits. Monitor .020 stops the ray at the first finite hit. IN and OUT identify the original +Z faces.'],['Eye and Light','Eye '+t(F.eye)+'. Light '+t(F.light)+'. Finger sample '+t(F.body.Rfingers)+'. ','Level Eye misses the bottom of Glass by .12. Civic CENTER '+t(F.civic.origin)+' takes +.77 rise. Reliable FOUR center '+t([3,.4,-1])+' lies below both stocks. The prepared Door target has a different bearing.']],
 [['Two arms','Tips and trial joint '+many(pin.ends)+'. ','Both levers are .010. Their projected separation is '+fmt(pin.span,6)+'. The cut uses the far Monitor face as a trial joint. The separate +.010 face offset stays put.'],['What rocks','From YT '+pp(f.rotated[1],7)+' through fixed E '+pp(f.E,7)+' to XT '+pp(f.xt,7)+'. ','Rigid tangents '+pp(f.incoming,8)+' and '+pp(f.outgoing,8)+'. Go back by negating the second, then the first. Fixed-plan lifted chord '+fmt(f.enteringLength,9)+'. Ball is a guide only.'],['Four reliable courses','XT and YT each run '+[0,.02,.04].map(z=>t(add(F.civic.origin,mul(Z,z)))).join(' → ')+'. ','Four .020 intervals have two sequences of offices. Separate lateral addresses and mounted joints remain open.']],
 [['Hip–Sacral THREE','XT → S → YT   '+many(h.q)+'. ','YT minus XT along world UP '+fmt(h.up,8)+', inclined V '+fmt(h.V,8)+', N '+fmt(h.N,8)+'. Reverse about S once. The five strokes need their own endpoints and mounts.'],['Cup through Collar','Sailcloth '+many(q.original)+'. Trial cloth '+many(q.cloth)+'. ','Collar '+pp(q.collar)+' to Valve '+pp(q.nearest)+'. Ray to Cloth '+q.towardCloth.state+', Valve '+q.towardValve.state+', exit to Cloth '+q.exitToCloth.state+'. No supported attachment.']],
 [['Seventeen marks','Source sample '+c.sample+' · '+pp(c.original)+' → '+pp(c.point)+'. ','Read 0 to 16 or back. Axis '+pp(v)+', step 45°, radius '+fmt(c.radius)+'. The sixteen local face Squares have a separate address.'],['Release','Start at the same mark on each change. ','No gain or drive into FIVE is assigned. Release restores every mark from the source.']],
 [['Five addresses',many(b.stations)+'. ','Chord '+fmt(b.chord,9)+', four chords '+fmt(b.developed,9)+'. The Human stays seated at 24. No supported 27→28 transfer.'],...b.pairs.map(x=>['Station '+x.station+' · '+x.name+' ?','Point '+pp(x.point)+' → foot on y=3.02 plane '+pp(x.foot)+' → nearest top '+pp(x.nearest)+'. ','Ground foot '+pp(x.ground)+'. No signed Detent endpoint.']),['Separate consequence','First Buttoning requests RE-SEATING. ','A later qualified Tail act still needs the prior pin, directed receiving face, support and authority. The two SEVENTH slots remain empty.']]
 ]
 const local=[['Physical endpoints','HELD'],['Glass / Monitor',r.hits.filter(x=>x.state==='hit'&&!x.blocked).map(x=>x.id).join(' · ')||'No finite hit'],['Leaf rise at your point',fmt(p.m[2],8)],['YT − XT along UP',fmt(h.up,8)],['Pitch per winding',fmt(1-s.squeeze,3)],['27 → 28','Support HELD']][s.view]
 $('grant').textContent=s.revoked?'Open fresh example grant':'Withdraw example grant'
 $('compare').innerHTML='<div><b>Origin · '+s.chart+'</b> '+pp(p.origin,6)+'</div><div><b>'+(s.lock!==null?'Cross':'Point')+' · '+s.chart+'</b> '+pp(p.point,6)+'</div><div><b>'+(s.elected?'Chosen in '+s.elected:'No election')+'</b> '+(s.elected?pp(point(inverse(p.point,s.chart),s.elected),6):'Door 01 / Pocket 01')+'</div>'
 $('readings').innerHTML=[['Door · signed u / v',signed(s)],['Pocket · '+s.chart,pp(p.point,5)],['FIVE · trial only',pp(p.tip,5)],local].map(([k,val])=>'<div><dt>'+k+'</dt><dd>'+val+'</dd></div>').join('')
 $('facts').innerHTML=[...extra[s.view],...facts].map(([k,w,y])=>'<div><h3>'+k+'</h3><p>'+w+y+'</p></div>').join('')
 if(s.view===5){
  const g=sweep(sweepKey[s.slot],s.lock!==null,false,s.chart)
  $('pass').textContent=g.reason+' · travel '+g.prev+' → '+g.next+'. No material action.'
 }
}
function render(light=false){
 for(let [i,x] of Array.from(nav.children).entries())x.setAttribute('aria-pressed',s.view===i)
 $('chart').value=s.chart;$('owner').value=s.owner
 $('held').textContent=s.revoked?'Withdrawn':s.touch?'FIRST TOUCH · 7':'Seat held · 24'
 $('where').textContent='Bar '+(s.bar===null?'free':signed(s))+'   /   Cross '+(s.lock===null?'free':signed(s))
 $('aux').innerHTML=gauge(s);$('note').textContent=note;$('drawing').innerHTML=picture(s)
 $('title').textContent=['Take hold','Find the incidence','Rock the leaf','Read W and M','Follow the coil','Test the feet'][s.view]
 $('help').textContent=s.view===0&&s.touch?(s.lock!==null?(s.phase==='returned'?'Find the ring. Change chart or release the Cross.':'Lift, pause and go BACK HERE. Your Cross stays.'):(s.bar!==null?'Elect the Cross on this point, or return the Bar.':'Try a mark. Lift to pause. Elect the Bar when ready.')):hints[s.view]
 $('limit').textContent=['The green center stays put. The gold ring marks your Cross.','The camera turns. The person stays seated. No physical head movement is inferred.','Gold at E is a ball for PRETENDING. Pinch, hold and let go. Wobble is a separate act.','XT and YT keep their names. Roll the Cloth independently of the hips.','The coil turns DOWN in source sample order. Read 96 back by 12 per UP interval.','The pairing is a question. The test below is a separate PRETEND passage.'][s.view]
 $('previous').disabled=!last
 if(!light){
  fingers.clear()
  const f=document.activeElement?.dataset,old=f?.do&&[f.do,f.v],id=document.activeElement?.id
  $('controls').innerHTML=controls()
  if(old)Array.from($('controls').querySelectorAll('button')).find(x=>x.dataset.do===old[0]&&x.dataset.v===old[1])?.focus({preventScroll:true})
  else if(id&&$(id)&&$('controls').contains($(id)))$(id).focus({preventScroll:true})
 }else for(let x of $('controls').querySelectorAll('input')){x.value=s[x.id];$(x.id+'V').textContent=s[x.id]+x.dataset.unit}
 readings(herePoint(s))
 try{sessionStorage.setItem(key,JSON.stringify({owner:s.owner,chart:s.chart,touch:s.touch,revoked:s.revoked,grant:s.grant}))}catch{}
}
function dispatch(a,n,light=false){
 const [next,msg]=act(s,a,n)
 if(next!==s)last=['ray','angle','reverse','reciprocal','rock','pinch','same','pitch','roll','winding','step','swap','slot','squeeze','chart','owner','view'].includes(a)?s:null
 s=next;note=msg;render(light)
}
nav.innerHTML=titles.map((t,i)=>btn('view','<span>0'+(i+1)+'</span>'+t,i)).join('')
document.addEventListener('click',e=>{const b=e.target.closest('[data-do]');if(b)dispatch(b.dataset.do,Number(b.dataset.v))})
for(let k of ['chart','owner'])$(k).onchange=()=>dispatch(k,$(k).value)
$('controls').onchange=e=>{if(e.target.tagName==='SELECT')dispatch(e.target.id,+e.target.value)}
$('controls').oninput=e=>{if(e.target.type==='range')dispatch(e.target.id,+e.target.value,true)}
$('previous').onclick=()=>{if(last){s=last;last=null;note='Previous comparison restored. Your election remains.';render()}}
$('back').onclick=()=>dispatch('back')
$('grant').onclick=()=>dispatch(s.revoked?'renew':'withdraw')
const fingers=new Map()
let span=0
function distance(){return Math.hypot(...sub(...Array.from(fingers.values()).slice(0,2)))}
$('controls').onpointerdown=e=>{
 if(e.target.id!=='pad'||fingers.size>=2)return
 e.target.setPointerCapture(e.pointerId);fingers.set(e.pointerId,[e.clientX,e.clientY])
 if(fingers.size===2)span=distance();else span=e.clientX
 dispatch('pinch',0,true)
}
$('controls').onpointermove=e=>{
 if(!fingers.has(e.pointerId))return
 fingers.set(e.pointerId,[e.clientX,e.clientY])
 const fraction=fingers.size===2?(span-distance())/Math.max(20,span*.6):(e.clientX-span)/90
 dispatch('pinch',Math.max(0,Math.min(1,Math.round(100*fraction)/100)),true)
}
function drop(e){if(fingers.size&&(!e||fingers.has(e.pointerId))){fingers.clear();dispatch('pinch',0,true)}}
for(let evt of ['pointerup','pointercancel','lostpointercapture'])document.addEventListener(evt,drop)
window.onblur=()=>drop()
render()
$('zoom').onclick=()=>{const box=$('drawing');const wide=box.classList.toggle('large');$('zoom').textContent=wide?'Fit drawing':'Enlarge drawing';$('zoom').setAttribute('aria-pressed',wide);box.scrollLeft=0};$('source').href=commission
$('prior').ontoggle=()=>{if($('prior').open){if(!$('archive').srcdoc)$('archive').srcdoc=archiveDoc;$('archive').hidden=false}else{$('archive').hidden=true;$('archive').removeAttribute('srcdoc')}}
$('save').onclick=()=>{const a=document.createElement('a');a.href=URL.createObjectURL(new Blob([picture(s)],{type:'image/svg+xml'}));a.download='CR-289-'+(s.view+1)+'.svg';a.click();setTimeout(()=>URL.revokeObjectURL(a.href),2000)}
````

### build.py

````python
from pathlib import Path
import json
d=Path(__file__).resolve().parent
get=lambda name:(d/name).read_text()
old=get('CR-288.html') if (d/'CR-288.html').exists() else '<h1>Earlier studies</h1><a target="_blank" href="https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/5c58432bc556517856758c82eb5d702931a3f882/docs/correspondencing/projectioning-mobs/cr288-recognition-through-the-cob/return.md#L24-L50">CR-288 Return and plates</a>'
body=get('frame.html')
for key,source in [('INPUT',get('source.json')),('REF',json.dumps('https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/7b956187f8df186513ca9baa91c772ff165b38df/docs/correspondencing/conjoint-cr289-wobbling-square-five-from-four-two-halfs-seventh-seam-at-rest-all-seven-2026-12-26.md')),('SCRIPT','\n'.join(get(name+'.js') for name in ['math','model','svg','draw','controls'])),('ARCHIVE',json.dumps(old).replace('<',r'\u003c'))]:
 body=body.replace('/*'+key+'*/',source)
(d/'CR-289.html').write_text(body)
````

### run.cjs

````javascript
const fs=require('node:fs'),F=JSON.parse(fs.readFileSync('source.json'))
eval(['math','model','svg','draw'].map(n=>fs.readFileSync(n+'.js','utf8')).join('\n')+'\n'+fs.readFileSync(process.argv[2],'utf8'))
````

### verify.js

````javascript
const assert=require('node:assert/strict'),test=(x,y)=>assert.ok(Math.abs(x-y)<1e-10,[x,y].join(' != ')),eq=(x,y)=>test(dist(x,y),0)
const pack={scope:'Documentary PRETEND. No physical grants, release or TURN.',cut:'11121fd44cf8a1e9ef7e929b11cb108fb1b89812',contracts:[],charts:{},sequence:[],plates:[]}
for(let ch of ['A','B']){
 const T=p=>point(p,ch),V=p=>vector(p,ch),h=halfPath.map(T)
 test(dist(h[0],h[1])+dist(h[1],h[2]),1);test(dist(h[0],h[2]),Math.SQRT1_2)
 const w=pack.charts[ch]={halves:h,sections:planes(ch),axle:F.hinge.map(T),civic:T(F.civic.origin),reliable:T([3,.4,-1]),five:T(FIVE),tip:[1,.01,.02].map(k=>tips(ch,k)),pinch:[pinch(0,false,ch),pinch(1,false,ch),pinch(1,true,ch)],trials:[],beams:[],coil:[],bridge:bridge(ch),reversePairing:bridge(ch,true).pairs}
 test(dist(...w.axle),.1);eq(w.tip[2].delta,V([0,-.004142135623731,.01]));test(w.pinch[1].span,.02);test(w.pinch[2].span,0)
 for(let owner of ['A','B']){
  let a=contract(owner),paired=readPair(owner,ch,a)
  test(paired.residual,0);assert.equal(readPair(owner,ch,a,false).refused,'withdrawn')
  for(const field of Object.keys(a))assert.equal(readPair(owner,ch,{...a,[field]:null}).refused,field)
  pack.contracts.push(paired)
 }
 for(let [u,v,expected] of [[0,0,0],[.125,0,.0375],[-.125,0,.0375],[.125,-.10,.0425],[.25,-.125,.07905694150421]]){
  let f=purchase(u,ch,0,v),a=purchase(u,ch,.01,v)
  assert.ok(a.valid);test(a.uBack,u);test(a.vBack,v);eq(a.back,a.local);test(a.scaled,expected);test(a.inverseError,0);eq(f.point,a.point)
  if(u<=0)eq(f.tip,a.tip);else assert.ok(dist(f.tip,a.tip)>0)
  const b=a.fold;test(b.rotated[2][2],.01);test(b.rotated[1][2],.01*(sqrt2-1));test(b.E[2],0);test(b.moving,2-sqrt2);test(b.remaining,sqrt2);test(dist(b.E,b.rotated[1]),b.moving);test(b.enteringLength,Math.hypot(b.moving,b.rotated[1][2]))
  eq(sub(sub(b.xt,mul(b.outgoing,sqrt2)),mul(b.incoming,b.moving)),b.rotated[1])
  if(!u)w.fold=b
  const {fold,...sample}=a
  w.trials.push({...sample,flatTip:f.tip,delta:b.actualDelta})
 }
 assert.ok(!purchase(.48,ch,0,.48).valid)
 for(let ray=0;ray<rayNames.length;ray++){
  let b=beams({...initial,chart:ch,u:.125,ray})
  for(let r of b.forward){
   let reverse=b.reverse.find(x=>x.id===r.id);test(r.t+reverse.t,1);eq(r.at,reverse.at)
  }
  if(ray===0||ray===4)assert.equal(b.hits[0].state,'miss')
  if(ray===1||ray===9)assert.equal(b.hits[0].state,'hit')
  if(ray===8)assert.ok(b.hits.every(x=>x.state==='miss'))
  if(ray===0||ray===1||ray===4||ray===9)assert.equal(b.reverse[0].id,'monitor OUT')
  w.beams.push({id:rayNames[ray],from:T(b.a),to:T(b.b),forward:b.forward,back:b.reverse.map(r=>[r.id,r.t,r.state,r.blocked])})
 }
 w.hips=[0,-45,45].map(deg=>body(deg,ch));test(w.hips[0].V,.052168564059);test(w.hips[1].up,.042975731389);test(w.hips[2].up,-w.hips[1].up);w.hips.forEach(h=>test(h.error,0))
 w.cup=[0,135,180].map(i=>valve(ch,i));for(let x of w.cup){test(x.gap,1.2454452909163);test(x.inverseError,0);assert.equal(x.towardCloth.state,'hit');assert.notEqual(x.exitToCloth.state,'hit')}
 for(let f of [0,.5,.75]){
  let c=coil(f,ch);assert.equal(c.length,17)
  for(let i=0;i<17;i++){test(c[i].radius,1.5);test(c[i].height,i*(1-f)/8);test(c[i].error,0)}
  w.coil.push({fraction:f,stations:c.map(x=>x.point),samples:c.map(x=>x.sample),reversed:c.slice().reverse().map(x=>x.i)})
 }
 const r=w.bridge;test(r.chord,.994976924149);test(r.developed,1.019378259427)
 for(let [i,p] of r.pairs.entries()){test(p.rise,.58);eq(add(p.foot,mul(p.up,p.rise)),p.point);eq(w.reversePairing[i].foot,p.foot);assert.ok(p.miss>2.58&&!p.support)}
 w.strict=Object.keys(cases).map(k=>{const {name,grant,reason,prev,next,last,clearance}=sweep(k,true,false,ch);assert.equal(grant,k==='pass');return {name,prev,next,last,clearance,grant,reason}})
 assert.ok(!sweep('pass',false,false,ch).grant&&!sweep('pass',true,true,ch).grant)
}
let state={...initial}
function doAct(a,v){let [s,message]=act(state,a,v);state=s;pack.sequence.push({a,v,bar:s.bar,cross:s.lock,contact:s.contact,chart:s.chart,elected:s.elected,regard:ref(s),message});assert.equal(s.turn,0)}
function plate(id,o={}){
 const s={...state,...o},svg=picture(s)
 assert.ok(!/NaN|undefined|Infinity/.test(svg))
 fs.writeFileSync('plates/'+id+'.svg',svg+'\n');pack.plates.push(id)
}
doAct('touch');doAct('try',0);plate('01-center');doAct('cancel');doAct('try',.125);doAct('lift');assert.equal(state.bar,null);assert.equal(state.lock,null);doAct('cancel')
doAct('try',.125);doAct('bar');doAct('cross');doAct('lift');doAct('pause');plate('02-lift')
doAct('back');assert.equal(state.bar,null);assert.equal(state.lock,.125);assert.equal(ref(state),0);plate('03-return')
doAct('miss');plate('04-miss');doAct('recall');doAct('chart','B');doAct('find');assert.equal(ref(state),.125);plate('05-find')
doAct('chart','A')
for(const [i,ray] of [[6,0],[7,1],[8,8],[9,4]])plate(('0'+i).slice(-2)+'-section',{view:1,ray})
plate('10-flat',{view:2});plate('11-pinch',{view:2,pinch:1})
plate('12-wobble',{view:2,pinch:1,rock:.01});plate('13-hip',{view:3});plate('14-pivot',{view:3,pitch:-45})
plate('15-reciprocal',{view:3,pitch:-45,reciprocal:true,roll:135,chart:'B'});plate('16-helix',{view:4,winding:12});plate('17-squeeze',{view:4,squeeze:.5,winding:12});plate('18-stations',{view:5,step:2});plate('19-contrary',{view:5,step:4,swap:true})
pack.plates.push('21-out-up');fs.writeFileSync('plates/21-out-up.svg',gauge({...state,rock:.01})+'\n')
doAct('release');assert.equal(state.lock,null);assert.equal(ref(state),0);plate('20-release')
for(let a of ['tail','independent']){doAct('chart','B');doAct(a);doAct('bar');doAct('cross');doAct('back');doAct('chart','A');doAct('find');assert.equal(state.elected,'B');assert.ok(state.v<0);doAct('release')}
doAct('withdraw');doAct('try',.125);assert.equal(state.phase,'free');doAct('renew');doAct('cross');assert.equal(state.lock,null);assert.ok(state.touch)
fs.writeFileSync('witness.json',JSON.stringify(pack)+'\n')
console.log('PASS. Two chart starts, both directions, five signed addresses, ten reversible ray pairs, 17/16, three finite misses, seven passage cases and',pack.plates.length,'plates.')
````

### check.py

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
url='http://127.0.0.1:'+str(server.server_port)+'/CR-289.html'
with sync_playwright() as w:
 b=w.chromium.launch(executable_path='/usr/bin/chromium',args=['--no-sandbox'])
 p=b.new_page(viewport={'width':1250,'height':930},has_touch=True)
 errors=[]
 p.on('pageerror',lambda e: errors.append(str(e)[:160]))
 p.set_default_timeout(6500)
 p.goto(url)
 print('startup',errors,p.title(),flush=True)
 def js(q):return p.evaluate(q)
 def click(k,v=None,key=False):
  a=p.locator('[data-do="'+k+'"]'+('' if v==None else '[data-v="'+str(v)+'"]')).first
  if key:a.press("Enter")
  else:a.click()
 def check(q):
  assert js('Boolean('+q+')'),(q,js('s'),errors)
 def tab(i):click('view',i)
 def change(id,v):p.select_option('#'+id,str(v))
 check('!s.touch && !s.lock')
 click('bar');check("s.phase==='free'")
 click('touch',key=True);click('try',0);check("s.phase==='preview' && s.u===0")
 click('cross');check("s.lock===null")
 click('cancel');click('try',.125);click('lift');check("!s.contact&&s.bar===null&&s.lock===null")
 click('cancel');click('try',.125);click('bar',key=True);click('cross',key=True)
 check("s.lock===.125&&s.bar===.125&&s.elected==='A'");click('lift');click('pause');p.locator('#back').click()
 check("s.lock===.125&&s.bar===null&&ref(s)===0")
 click('miss');check('s.miss&&s.lock===.125');click('recall')
 change('chart','B');click('find',key=True)
 check("ref(s)===.125 && s.elected==='A' && s.chart==='B' && document.getElementById('compare').textContent.includes('7.137190')")
 p.screenshot(path='returned.png')
 tab(1);change('ray',1);click('reverse');check("beams(s).hits[0].id==='monitor OUT'")
 p.locator('#angle').press('ArrowRight');check('s.angle===31&&s.lock===.125')
 tab(2);click('rock',.01);click('pinch',1,key=True);check("s.rock===.01&&s.pinch===1")
 click('pinch',0);pad=p.locator('#pad');pad.scroll_into_view_if_needed();box=pad.bounding_box();x,y=box["x"]+box['width']/2,box["y"]+32
 p.mouse.move(x-60,y);p.mouse.down();p.mouse.move(x+45,y,steps=5);check('s.pinch===1');p.mouse.up();check('s.pinch===0 && s.rock===.01')
 client=p.context.new_cdp_session(p)
 def send(kind,d):
  client.send('Input.dispatchTouchEvent',{'type':kind,'touchPoints':[] if d==0 else [{'x':x-d,'y':y,'id':0},{'x':x+d,'y':y,'id':1}]})
 for ev in ['touchEnd','touchCancel']:
  send('touchStart',78);send('touchMove',20);p.wait_for_function("s.pinch>=.99");send(ev,0);p.wait_for_function('s.pinch===0')
 check('s.lock===.125');click('rock',0)
 tab(3);click('pitch',-45);click('roll',135);click('reciprocal');check('s.pitch===-45&&s.roll===135&&s.reciprocal')
 tab(4);click('squeeze',.5);p.locator('#winding').press('End');check('s.winding===16&&s.squeeze===.5');click('squeeze',0)
 tab(5)
 for i in [1,2,3,4,3,2,1,0]:click('step',i);check('s.step==='+str(i)+'&&s.turn===0')
 click('swap');change('slot',0);check("document.getElementById('pass').textContent.includes('Touch only')")
 p.locator('#inspection summary').click()
 with p.expect_download() as download: p.locator('#save').click()
 assert download.value.suggested_filename=='CR-289-6.svg'
 tab(0);change('chart','A');click('release');check('s.lock===null&&s.touch&&active(s)===0')
 for k in ['tail','independent']:
  change('chart','B');click(k);click('bar');click('cross');click('back');change('chart','A');click('find')
  check("s.elected==='B' && s.lock!==null && s.v<0")
  click('release');check("s.v===0")
 p.reload();check('s.touch&&s.lock===null&&s.bar===null')
 click('try',.125);click('bar');click('cross');p.locator('#grant').click();p.reload()
 click('try',.125);check('s.revoked && s.lock===null && s.bar===null && s.u===0 && s.touch')
 p.locator('#grant').click();click('cross');check('!s.revoked && s.grant===2 && s.lock===null')
 change('owner','B');click('try',.125);click('bar');click('cross')
 for width in [1280,390,320]:
  p.set_viewport_size(dict(width=width,height=900))
  for view in range(6):
   tab(view)
   check("document.documentElement.scrollWidth <= innerWidth+1")
   check("!document.querySelector('main').innerText.includes('undefined')")
   if width==390 and view==2:
    p.locator('#zoom').click();check("document.querySelector('#drawing').scrollWidth>=800");p.locator('#zoom').click()
    p.screenshot(path='mobile.png',full_page=True)
  print(width,'six views fit',flush=True)
 p.locator('#prior summary').click()
 p.frame_locator('#archive').locator('h1').wait_for()
 p.locator('#prior summary').click()
 assert not errors,errors
 print('PASS • Chromium',b.version,'• key, pointer, two contacts, cancel, chart, separate release, examples, grant, reload, SVG and archive')
 b.close()
server.shutdown()
````

### Replayed locally

```text
PASS. Two chart starts, both directions, five signed addresses, ten reversible ray pairs, 17/16, three finite misses, seven passage cases and 21 plates.
startup [] The Wobbling Square · CR-289
1280 six views fit
390 six views fit
320 six views fit
PASS • Chromium 156.0.8078.79 • key, pointer, two contacts, cancel, chart, separate release, examples, grant, reload, SVG and archive
```
