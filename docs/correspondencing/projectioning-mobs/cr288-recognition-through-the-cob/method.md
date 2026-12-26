# CR-288 · Detached reading and control listings

[Return](return.md) · [Eighteen plates](plates/) · [Coordinates](source.json) · [Readings](witness.json) · [Source addresses](addresses.json)

These are the listings of a documentary study. No project route, product build, signed user or live service is attached.

**Check the measurements.** Save source.json and the listings model.js, draw.js and verify.cjs to an empty directory as UTF-8. Run `node verify.cjs` with Node 24. Compare witness.json and plates with the posted readings. The tests use ECMAScript binary64. The 10⁻¹² trial check and the native 10⁻⁹ crossing comparison have different purposes.

**Repeat the six views locally.** Save controls.js, frame.html and build.py alongside those files. With the earlier CR-287.html supplied in the Human bundle, run `python3 build.py`. The earlier document is used only for the historical accordion. To read the six new views without that archive, replace the line beginning `old=` in build.py with `old='<p>Historical CR-287 archive unavailable.</p>'`. All six new views work independently of the earlier study. The final browser assertion about loading the twelve-view archive needs the actual file. Never load these examples as signed receipts.

**Coordinates.** The [CR-287 input preparation](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/59b53c1baa1ac8236a5db6732a63d64705e3cf3b/docs/correspondencing/projectioning-mobs/cr287-bobbining-through-center/method.md) supplies the earlier public references. For derive.py, put that source.json at ../cr287-projectioning/source.json and the following two additional sources under the names shown. For the trial itself use the already prepared source.json printed here.

* resp.json from [responsive registration](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/a286e0b785b0314a3f070fafb31b90fcb81c0b76/priv/grounding/eighteenth/responsive-registration.json)
* basis.json from [twentieth-c](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/a286e0b785b0314a3f070fafb31b90fcb81c0b76/priv/grounding/twentieth/twentieth-c-relationings.json)
* Prepared terminal in A carried to the precision given by [XXV](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/cd7e08358275ebbf13f2004029424924ed2d1eb5/docs/engineering/hardening-appliance-hallway/bill-xxii-janusite-atlas/cr287-xxv/entering-worked.md). The position of the synthetic local Letter and the centered Line guide, the carried inner sweep frame, input timing for the menu, pointer variation, optical test endpoints and illustrative controls are choices within PRETEND.

## Human controls



1. You enter just after a coordinate-free FIRST TOUCH with H held. Briefly tap the gold Waistband. It stays closed. Hold for 650 ms or activate it with Enter or Space. The two other hold controls illustrate separate disclosures. A movement over 5 pixels, interrupted pointer, second contact or focus loss cancels a pending hold.
2. Regard Door ONE. Try PRETEND. Deliberately select Line CENTER in Pocketing ONE. The gold Bar and green ring appear only on their separate requests. The first missing ordinary binding is between this particular selection and the signed mounted Bar receiver. The drawing is a local trial.
3. In Encounter E, move the upper-right depth. Compare the lower-right YT, half-depth and E. Read the incoming and outgoing tangents in OUT-Reading-Menting. The local depth passes through zero and stays there.
4. Last point is a different test. With the trial Crossing LOCK active, try Touch, Rest beyond, Reverse, Miss edge, Stale lock, Pass and Repeat. Only the first eligible passage records a local example receipt. Attempt RE-STEP.
5. Open Hailing. Receive a notice, then Answer. Stage separately. Check the own Head and Tail and the offered ones. Try the next Buttoning and 0 over O. Change chart, reload and switch back. Withdrawal removes the offered reading. To try another independent outcome, begin a new example, or use BACK HERE before withdrawal. The browser remembers only public mock state in this tab. No credentials, private coordinates or messages enter the application.
6. Oblique. Turn the Regard. Lay down the Slate at the far Glass and stand it back up. The two motions have separate controls. On a narrow screen, enlarge the drawing and pan horizontally. Save any view as SVG.
7. Previous reverses recorded trial changes within a step. BACK HERE or Escape declines the course and restores the entry chart. A withdrawn grant stays unavailable. Ending the mock holding requires Relinquish H and the separate confirmation. The retained historical CR-287 study has independent controls and qualifications.


## model.js

```js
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
// The example's Line is an explicit local guide. No file, mark or election is read from a user.
const lineEnds=[[1,2,0],[3,2,0]],C=mean(...lineEnds),address='01 / 01 / L1 / CENTER'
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
function door(i,ch){
 const t=F.doors[i-1],T=p=>point(p,ch),base=F.doors[0].bearing
 return {id:t.id,eye:T(F.surveyEye),first:T(t.first),threshold:T(t.threshold),bearing:vector(t.bearing,ch),face:t.points.map(T),relative:Math.atan2(dot(Y,cross(base,t.bearing)),dot(base,t.bearing))*180/Math.PI,stanchion:[T(ground),T(F.seat)],mounted:t.installed,headAngle:null,tailPin:null,back:inverse(T(t.threshold),ch)}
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
function glass(angle,ch){
 const origin=[3,2.4,F.stock.glass[1][2]],T=p=>point(p,ch)
 const slate=F.slate.map(p=>pivot(p,origin,X,angle)),back=slate.map(p=>pivot(p,origin,X,-angle))
 return {origin:T(origin),axis:vector(X,ch),angle,slate:slate.map(T),back:back.map(T),error:Math.max(...back.map((q,i)=>dist(q,F.slate[i])))}
}
function space(ch,angle=0){
 const T=p=>point(p,ch),c=mean(...F.stock.glass)
 const refs={seat:F.seat,contact:F.contact,bodyHip:F.body.hip,chest:F.body.chest,voice:F.voice[0],ground,civicCOB:F.cob,glass:c,reliableMonitor:add(F.middle,mul(Y,-2)),comparisonPin:pin,preparedTerminal:F.terminal,joint,Ecomparison:bend(.01).Eillustration}
 return {points:Object.fromEntries(Object.entries(refs).map(([k,p])=>[k,T(p)])),separation:dist(F.terminal,joint),up:sub(F.sacral,F.seat),pinCourse:[pin,add(pin,mul(Y,6))].map(T),terminalCourse:[F.terminal,add(F.terminal,mul(Y,6))].map(T),
 measurements:['chest','bodyHip','voice'].map(k=>({reference:k,toGlass:dist(refs[k],c),normalGap:dot(sub(c,refs[k]),Z),toReliable:dist(refs[k],refs.reliableMonitor)})),glass:glass(angle,ch)}
}
const start=(owner='A',chart='A')=>({owner,chart,entry:chart,view:0,held:true,menu:false,door:1,preview:false,elected:false,bar:false,lock:false,locative:false,repeatPass:false,trial:'touch',depth:10,hail:'before',staged:false,revoked:false,az:25,slate:0,tilt:0,confirm:false,focus:'',turn:0})
function intent(s,action,value){
 const fail=msg=>({s,msg,ok:false}),ok=(diff,msg)=>({s:{...s,...diff},msg,ok:true})
 if(action==='fresh')return {s:start(s.owner,s.entry),msg:'Fresh public example. No grant imported.',ok:true}
 if(!s.held)return fail('Holding ended. Begin a fresh example.')
 if(action==='back')return {s:{...start(s.owner,s.entry),revoked:s.revoked,hail:s.revoked?'withdrawn':'before'},msg:'Prior ordered FOUR, H and entry chart restored. TURN ZERO.'+(s.revoked?' Withdrawal still applies.':''),ok:true}
 if(action==='owner')return s.revoked?fail('Start a fresh example first.'): {s:start(value,s.chart),msg:'Separate example and HERE.',ok:true}
 if(action==='view')return ok({view:value,confirm:false},'Only the view changed.')
 if(action==='chart')return ok({chart:value},'Same course. Points and directions are read in '+value+'.')
 if(action==='manual')return ok({menu:true,view:0},'Gallery open. No point selected.')
 if(action==='door')return s.elected?fail('Release this point with BACK HERE before changing Door.'):ok({door:value,preview:false},'Regard only. HERE stays fixed.')
 if(action==='preview')return !s.menu?fail('Open the Gallery first.'):ok({preview:true},'PRETEND only. No new appointment.')
 if(action==='select'){
  if(s.door!==1)return fail('Door mismatch. This Line belongs to Door ONE.')
  if(!s.preview||!s.menu)return fail('Open the Gallery and enter PRETEND first.')
  return ok({elected:true,view:1},'You appointed this Line CENTER. Bar attachment still needs its own request.')
 }
 if(action==='bar')return s.elected?ok({bar:true},'Bar held at this CENTER in the drawing. The actual receiving mount remains HELD.'):fail('Deliberately select the Line CENTER first.')
 if(action==='lock')return s.bar?ok({lock:true},'Same point, separate trial Crossing LOCK. No signed lock was issued.'):fail('The selected point has no Bar request yet.')
 if(action==='unlock')return ok({lock:false},'Crossing LOCK released. H and any first receipt remain.')
 if(action==='sweep'){
  const r=sweep(value,s.lock,s.locative,s.chart)
  return ok({trial:value,repeatPass:value==='pass'&&s.locative,locative:s.locative||r.grant},r.reason+'. No Detent or material TURN.')
 }
 if(action==='step')return fail('RE-STEP held. No qualified next landing, signed command, elected receiver, release or support. Tail stays.')
 if(action==='hail')return s.revoked?fail('Withdrawn. No reopening.'):s.hail==='before'?ok({hail:'received'},'Notice only. The offered Head has not been staged.'):fail('This Hailing already has an outcome.')
 if(action==='answer'||action==='decline')return s.hail==='received'&&!s.revoked?ok({hail:action==='answer'?'answered':'declined'},action==='answer'?'First Buttoning in PRETEND. Your Head now faces the offer. Your Tail stays. No material acceptance.':'Declined. Your Head and Tail remain.'):fail('A current unanswered Hailing is required.')
 if(action==='stage')return s.hail==='answered'&&!s.revoked?ok({staged:true},'Display staged from the bounded example. No travel.'):fail('Answer this Hailing first.')
 if(action==='return')return ok({staged:false,hail:s.revoked?'withdrawn':'returned'},'Your own Head and Tail are restored. H remains.')
 if(action==='withdraw')return ok({revoked:true,hail:'withdrawn',staged:false},'Withdrawal persists. Incoming detail cleared. H remains.')
 if(action==='release')return ok({confirm:true},'Only the holding Human can end this trial.')
 if(action==='keep')return ok({confirm:false},'H retained.')
 if(action==='end')return s.confirm&&value===s.owner?ok({held:false,lock:false,bar:false,staged:false,confirm:false},'Owner ended the mock purchase.'):fail('Only the confirmed holding owner may relinquish H.')
 if(action==='zero')return fail('0 over O is a reference. No confirming event or Head receipt.')
 if(action==='gesture')return ok({focus:value},value)
 if(['depth','az','slate','tilt'].includes(action))return ok({[action]:value},action==='az'?'Regard changed. Material is still.':action==='slate'?'Slate trial moved. Regard is still.':action==='depth'?'B stays fixed. Only the upper-side fold changes.':'Head comparison turned. Tail stays pinned.')
 return fail('No change.')
}
```

## draw.js

```js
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
const head=['Door ONE','The Bar','Encounter E','Last point','Hailing','Oblique']
function wrap(s,g,caption,foot){
 return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 840 500" role="img" aria-label="'+caption+'"><title>'+caption+'</title><defs><pattern id="grid" width="27" height="27" patternUnits="userSpaceOnUse"><path d="M27 0H0V27" fill="none" stroke="#20414b"/></pattern><radialGradient id="glow" cx=".35" cy=".26" r=".72"><stop stop-color="#ffe8ac"/><stop offset=".7" stop-color="#e99e42"/><stop offset="1" stop-color="#aa582e"/></radialGradient></defs>'+R(0,0,840,500,ink)+R(0,54,840,394,'url(#grid)')+R(0,0,840,54,'#0c222d')+M(25,33,'0'+(s.view+1)+'    /    '+caption,mint)+T(813,35,s.owner+' → '+other(s.owner)+'      ·      CHART '+s.chart,gold,16,'end',700)+g+R(0,448,840,52,'#0c222d')+T(24,480,foot,muted,16)+T(817,480,'TURN 0',mint,16,'end',650)+'</svg>'
}
function gallery(s){
 const C=[218,264]
 let g=M(25,87,'YOUR HERE    /    GALLERY PLAN')+cut(425)+O2(C,134,'#12333d',fine)+O2(C,89,'none',fine)
 for(let i=0;i<8;i++){
  const u=[Math.sin(rad(45*i)),-Math.cos(rad(45*i))],A=add(C,mul(u,134)),p=add(A,mul(u,-24)),ac=s.door===i+1,v=[u[1],-u[0]]
  g+=L(C,p,ac?gold:fine,ac?3:1,ac?'':'3 4')+'<g transform="translate('+A.join(' ')+') rotate('+(45*i)+')">'+R(-24,-19,48,40,ac?'#7a532c':'#1c424f',5)+L([-24,21],[-24,-19],ac?gold:muted,2)+L([-24,-19],[24,-19],ac?gold:muted,2)+L([24,-19],[24,21],ac?gold:muted,2)+'</g>'+T(A[0],A[1]+7,i+1,ac?gold:paper,20,'middle',700)
 }
 g+=node(C,'H',mint,20)+T(218,303,'Seat',mint,16,'middle')
 const i=s.door,t=door(i,s.chart)
 g+=M(454,89,s.menu?'GALLERY OPEN   /   LOOK ONLY':'FIRST TOUCH   /   HOLD HERE',gold)
 g+=T(456,140,s.menu?'Door 0'+i:'H stays with you',paper,31)
 if(!s.menu){
   g+=R(457,174,328,73,'#1f4d56',9)+[0,1,2].map(i=>L([481,198+i*12],[514,198+i*12],gold,4)).join('')+T(538,219,'Waistband',paper,24)
   g+=T(457,295,'Press and hold the menu.',mint,19)+T(457,328,'Or use Enter or Space.',muted,17)+T(457,394,'Human .50   +   COB .50',gold,21)
 }else{
   g+=M(456,182,'SURVEYED THRESHOLD   /   '+s.chart)+T(455,220,P(t.threshold),mint,23)+M(456,260,'RELATIVE TO DOOR ONE')+T(456,296,fmt(t.relative,2)+'° about local +Y',gold,21)
   g+=L([455,318],[795,318],fine)+T(456,356,s.preview&&i===1?'Pocketing ONE   ·   Line 1':i===1?'ONE ahead   ·   PRETEND available':'Different Door   ·   survey only',paper,18)
   if(s.preview&&i===1)g+=L([464,397],[784,397],gold,3)+node([624,397],'C',s.elected?mint:gold)
   else g+=T(456,399,'Your Seat has not moved.',muted,17)
 }
 return wrap(s,g,'THE WAISTBAND','Plan arranged for reading. The threshold uses the filed Door bearing.')
}
function bar(s){
 let g=M(24,88,'DOOR 01    /    POCKETING 01    /    LINE 1')+cut(471)
 const p=[248,243],q=turn([135,0,0],Z,s.tilt),t=[p[0]+q[0],p[1]-q[1]]
 g+=poly([[62,136],[430,136],[430,350],[62,350]],'#163b48',fine,2)
 for(let i=1;i<4;i++)g+=L([62+92*i,136],[62+92*i,350],fine,1)+L([62,136+53.5*i],[430,136+53.5*i],fine,1)
 g+=L([248,136],[248,350],s.bar?gold:muted,s.bar?7:1,s.bar?'':'5 6')
 g+=L([99,243],[397,243],s.bar?gold:muted,s.bar?7:2)+L(p,t,blue,3)+node(t,'R',blue)+node(p,s.elected?'C':'?',s.elected?gold:muted,18)
 if(s.lock)g+=O2(p,27,'none',mint,3)
 g+=T(248,389,s.lock?'Crossing LOCK   ·   local':s.bar?'Bar held at C   ·   local':s.elected?'C appointed by '+s.owner:'C awaiting election',s.lock?mint:gold,20,'middle')
 g+=T(248,421,'H stays HERE through every change.',muted,16,'middle')
 g+=M(501,90,'ONE ADDRESS')+T(501,132,'Line CENTER',paper,28)+T(501,170,P(point(plane(C),s.chart),4),mint,20)
 for(const [i,name] of ['Human elected C','Bar request','Crossing LOCK','Mounted receiver'].entries()){
  const hit=[s.elected,s.bar,s.lock,false][i],y=222+49*i
  g+=O2([512,y],7,hit?mint:ink,hit?mint:muted)+T(533,y+6,name,paper,17)+T(807,y+6,hit?'trial':i===3?'HELD':'open',hit?mint:i===3?red:muted,16,'end')
 }
 return wrap(s,g,'POINT AND LOCK','Illustrative guide on the inclined FOUR. The author’s point remains separate.')
}
function encounter(s){
 const a=bend(s.depth/1000),m=([u,v])=>[53+78*u,408-78*v]
 let g=M(24,84,'TWO WITHIN FOUR    /    22½°')+cut(408)+M(437,87,'DEPTH FROM YT    /    ENLARGED')
 for(let j=0;j<5;j++)g+=L(m([0,j]),m([4,j]),fine,1.5)+L(m([j,0]),m([j,4]),fine,1.5)
 g+=poly([a.xt,a.yt,a.ur,a.ul].map(m),'#204858',paper,2)+L(m([0,4]),m([4,0]),mint,3)
 g+=L(m(a.yt),m(a.E),gold,5)+L(m(a.E),m(a.xt),mint,4)+node(m(C),'C')+node(m(a.E),'E',gold,13)+node(m(a.yt),'YT',gold,16)+node(m(a.xt),'XT')+node(m(a.ur),'R',blue)
 g+=T(45,122,'B',mint,17,'end')+T(382,425,'B',mint,17)
 const ht=a.rotated[1][2],y=213,yy=y-17500*ht,yy2=(yy+y)/2
 g+=L([447,y],[801,y],muted,1,'4 4')+L([450,yy],[550,y],gold,4)+L([550,y],[795,y],mint,4)+node([450,yy],'YT',gold)+node([550,y],'E')+O2([500,yy2],5,paper)+T(788,y-15,'√2 at ZERO',mint,17,'end')
 g+=M(439,317,'YT     '+fmt(ht,9),gold)+M(439,345,'½       '+fmt(a.halfway[2],9),paper)+M(439,373,'E       '+P(a.E.slice(0,2),6),mint)+M(439,411,'BOTH DETENTS UNSET',red)
 return wrap(s,g,'YT TOWARD XT   /   ACROSS B','Depth changes up to E. The last √2 stays at ZERO.')
}
function passage(s){
 const u=sweep(s.trial,s.lock,false,s.chart),top=185,y=top+(u.next-u.last)*380
 let g=M(25,89,'FINITE GROUNDWARD EDGE    /    LAST POINT')+cut(453)+R(83,top,293,202,'#153e46')
 const off=s.trial==='miss'?70:0
 g+=L([83,top],[376,top],mint,4)+node([83,top],'1')+node([376,top],'2')+L([88+off,y],[370+off,y],gold,4)+O2([370+off,y],6,gold)
 g+=arrow([212,top-68],[212,top+96],blue,2)+M(103,317,'CONTACT AT   4.400')+M(103,352,'DOWN   /   A −Y   ·   B +Z')+T(104,392,'Travel magnified',muted,16)
 g+=M(480,92,s.trial==='stale'?'STALE LOCK   /   REFUSED':s.lock?'SAME POINT   /   TRIAL LOCK':'CROSSING LOCK REQUIRED',s.lock?mint:red)+T(480,142,fmt(u.prev)+' → '+fmt(u.next),paper,26)
 g+=M(480,190,'SIGNED CLEARANCE')+T(480,228,fmt(u.clearance,4)+' XT',gold,25)
 g+=T(480,279,s.repeatPass?'Already recorded':u.reason,u.grant&&!s.repeatPass?mint:red,17)
 g+=T(480,327,s.locative?'First receipt   ·   PRETEND':'First receipt   ·   none',paper,19)+T(480,365,'SEVENTH pair   ·   unset',muted,17)+T(480,399,'Consequential RE-STEP   ·   HELD',red,17)
 return wrap(s,g,'THE LAST POINT','Two tests. The framing must fit and the last point must pass under the same LOCK.')
}
function hail(s){
 const z=s.hail,answered=z==='answered',present=answered||z==='received',p=[195,244],r=[630,244]
 let g=M(26,89,'RECIPIENT   /   '+other(s.owner))+M(517,89,'OFFERING   /   '+s.owner)+T(420,140,z.toUpperCase(),s.revoked?red:mint,19,'middle',700)
 g+=O2(p,88,'#173d49',fine)+O2(p,73,'none',fine)+L(p,[195,335],mint,3)+node([195,335],'I')+node(p,'H')
 let b=answered?[273,244]:[195,166]
 g+=arrow(p,b,gold,4)+node(p,'H')+node(b,'O',gold)+T(195,376,answered?'Your Head turns':'Your own Head',paper,19,'middle')+T(195,403,'Tail retained',mint,16,'middle')
 if(present){
  g+=O2(r,88,'#173d49',fine)+L(r,[630,335],gold,3)+node([630,335],'I',gold)+arrow(r,[552,244],gold,4)+node([552,244],'O',gold)+node(r,answered?'7':'?',gold)
  if(answered)g+=L([294,244],[527,244],blue,2,'6 5')+T(413,209,'OVER ACROSS',blue,15,'middle')
  if(s.staged)g+=O2([238,203],12,mint)+O2([267,203],12,'url(#glow)')+M(213,177,other(s.owner)+'    '+s.owner)+poly([[379,229],[444,215],[444,286],[379,300]],'#27525d',gold,2)+node([411,258],s.elected?'C':'7',gold)+T(411,323,s.elected?'01 / 01 · C':'Letter at 7',gold,15,'middle')
  g+=T(630,376,s.staged?'Offered face staged':answered?'Answer recorded':'Notice only',gold,19,'middle')+T(630,403,s.staged?'Source Tail stays at origin':'No material acceptance',muted,16,'middle')
 }else g+=O2(r,87,'none',fine,2)+T(630,250,s.revoked?'Withdrawn':'Screen clear',muted,18,'middle')
 return wrap(s,g,'THE RECIPROCAL SCREEN','LETTER O and I name offices. Numerals 0 and 1 supply no confirmation.')
}
function oblique(s){
 const a=rad(s.az),project=([x,y,z])=>{let dx=x-3,dz=z+3;return [237+75*(dx*Math.cos(a)+dz*Math.sin(a)),366-44*y+13*(dz*Math.cos(a)-dx*Math.sin(a))]}
 const g0=F.ground.map(project),m=project(pin),e=project(bend(s.depth/1000).Eillustration),q=project(F.terminal)
 let g=poly(g0,'#143e47',fine,1)+M(24,84,'OBLIQUE    /    '+s.az+'°')
 const [l,r]=F.stock.glass
 const f=[[l[0],l[1],l[2]],[r[0],l[1],l[2]],[r[0],r[1],l[2]],[l[0],r[1],l[2]]]
 g+='<g opacity=".68">'+poly(f.map(project),'#24516a',blue,2)+'</g>'+poly(glass(s.slate,'A').slate.map(project),'none',gold,1.4)
 g+=L(project(ground),project(F.seat),gold,6)
 for(const part of F.furniture)g+=path(part.map(project),gold,1.4)
 for(const [id,A,B,radius] of F.segments)g+=L(project(F.body[A]),project(F.body[B]),mint,Math.max(2,radius*42))
 g+=O2(project(F.body.head),6,mint)+O2(project(F.cob),13,'url(#glow)')
 const xy=[project(F.seat),project(F.body.head),project(F.cob),project(f[3]),e,m,q]
 const ids=['Seat','Piece','Civic COB','Glass','E study','Pin guide','Terminal']
 const colors=[gold,mint,gold,blue,mint,red,red]
 const labels=[[73,392],[63,301],[280,113],[69,201],[459,401],[75,254],[460,184]]
 for(let i=0;i<xy.length;i++){
  let p=xy[i],h=labels[i]
  g+=L(h,p,colors[i],1,'4 3')+O2(p,3,colors[i])+R(h[0]-46,h[1]-14,92,28,'#0c222d',6)+T(h[0],h[1]+5,ids[i],colors[i],15,'middle',650)
 }
 g+=cut(538)+M(558,91,'SIGNED POINTS   /   '+s.chart)
 const u=space(s.chart).points
 for(const [i,k] of ['seat','chest','civicCOB','glass','Ecomparison','comparisonPin','preparedTerminal'].entries()){
  let y=125+44*i
  g+=T(559,y,i===1?'Piece   ·   chest':ids[i],colors[i],14)+T(559,y+19,P(u[k],3),paper,16)
 }
 return wrap(s,g,'BODY AND APPARATUS','E and the fallback pin are comparisons. The actual pin needs its own opening.')
}
function picture(s){return [gallery,bar,encounter,passage,hail,oblique][s.view](s)}
```

## verify.cjs

```js
const fs=require('node:fs'),assert=require('node:assert/strict')
const read=n=>fs.readFileSync(n,'utf8'),put=(n,v)=>fs.writeFileSync(n,v)
const F=JSON.parse(read('source.json'))
const api=['contract','readPair','point','plane','vector','inverse','sub','unit','len','dist','sweep','bend','rays','door','space','planes','start','intent','picture','cases','C','lineEnds','pin','joint','dot','turn','Y','X','Z']
const {contract,readPair,point,plane,vector,inverse,sub,unit,len,dist,sweep,bend,rays,door,space,planes,start,intent,picture,cases,C,lineEnds,pin,joint,dot,turn,Y,X,Z}=new Function('F',read('model.js')+'\n'+read('draw.js')+'\nreturn {'+api.join(',')+'}')(F)
const near=(a,b)=>assert.ok(Math.abs(a-b)<1e-12,[a,b].join(' != '))
const W={scope:'Detached CR-288. Public mock selection only. No integrated, material or grant action.',cut:'a286e0b785b0314a3f070fafb31b90fcb81c0b76',starts:[],charts:{},folds:[],bearing:[]}
for(const owner of ['A','B'])for(const ch of ['A','B']){
 const before=start(owner,ch),other=ch==='A'?'B':'A',a=contract(owner)
 const pair=readPair(owner,ch,a),dest=readPair(owner,other,a)
 assert.equal(pair.receipt,dest.receipt);assert.equal(pair.mark,7);near(pair.residual,0);near(dest.residual,0)
 assert.ok(dist(pair.point,dest.point)>1);near(dist(pair.normal,dest.normal),Math.SQRT2)
 const rejects={}
 for(const [k,v] of Object.entries({election:null,owner:a.recipient,recipient:owner,source:'another',revision:2,datum:null,door:2,pocket:2,line:'L2',grant:'other',mark:1,stamp:'Table',receipt:'wrong'})){
   const fail=readPair(owner,ch,{...a,[k]:v})
   assert.equal(fail.refused,k);rejects[k]=fail.refused
 }
 assert.equal(readPair(owner,ch,a,false).refused,'withdrawn')
 let s=before,history=[]
 const apply=(op,value)=>{const act=intent(s,op,value);s=act.s;assert.equal(s.turn,0);history.push([op,act.msg]);return act.ok}
 assert.ok(!apply('bar')&&!apply('lock')&&!apply('select'))
 apply('manual');apply('preview');assert.ok(!s.elected&&!s.bar&&!s.lock)
 apply('select');assert.ok(s.elected&&!s.bar);assert.ok(!apply('door',2))
 apply('bar');assert.ok(s.bar&&!s.lock)
 apply('lock');assert.ok(s.lock)
 apply('chart',other)
 const reload=JSON.parse(JSON.stringify(s))
 assert.deepEqual(reload,s)
 apply('chart',ch)
 assert.deepEqual(readPair(owner,ch,a),pair)
 for(const sample of ['touch','beyond','reverse','miss','stale']){apply('sweep',sample);assert.ok(!s.locative)}
 apply('sweep','pass');assert.ok(s.locative)
 apply('sweep','repeat');assert.ok(s.locative);assert.ok(!apply('step'))
 assert.ok(!apply('stage'));apply('hail');assert.ok(!s.staged)
 apply('answer');assert.ok(!s.staged);apply('stage');assert.ok(s.staged)
 assert.ok(!apply('zero'))
 apply('return');assert.ok(!s.staged);apply('back');assert.deepEqual(s,before)
 apply('release');assert.ok(!apply('end',a.recipient));assert.ok(s.held);apply('end',owner);assert.ok(!s.held)
 apply('fresh');apply('hail');apply('answer');apply('stage');apply('withdraw');apply('back')
 assert.ok(!apply('hail')&&!apply('stage')&&s.held&&s.revoked)
 W.starts.push({owner,ch,pair,dest,rejects,reload,history,afterWithdrawal:s})
}
for(const y of [-.010,-.005,0,.005,.010]){
 const b=bend(y)
 near(b.moving,2-Math.SQRT2);near(b.fraction,1-1/Math.SQRT2)
 near(b.remaining,Math.SQRT2);near(b.rotated[1][2],(Math.SQRT2-1)*y)
 near(b.halfway[2],b.rotated[1][2]/2);near(b.rotated[2][2],y);near(b.E[0]+b.E[1],4)
 near(dist(b.yt,b.inverse),0);near(dist(b.E,b.rotated[1]),b.moving)
 near(dist(b.halfway,b.E),b.moving/2)
 near(dot(b.incoming,b.normalMoving),0);near(dot(b.outgoing,b.normalFixed),0)
 near(b.outgoing[2],0);near(b.incoming[2],-y/Math.SQRT2)
 if(y)assert.ok(dist(b.normalMoving,b.normalFixed)>0)
 W.folds.push(b)
}
assert.throws(()=>bend(.011))
for(const ch of ['A','B']){
 const T=p=>point(p,ch),V=v=>vector(v,ch)
 const records=Array.from({length:8},(_,i)=>door(i+1,ch))
 for(const [i,d] of records.entries()){near(dist(d.back,F.doors[i].threshold),0);near(len(d.bearing),1);near(dist(d.eye,d.threshold),3)}
 const samples=Object.keys(cases).map(name=>sweep(name,true,false,ch))
 assert.deepEqual(samples.filter(t=>t.grant).map(t=>t.name),['pass'])
 samples.forEach(t=>{near(t.last,4.4);near(t.travel,8.4);assert.equal(t.turn,0)})
 assert.ok(!sweep('pass',true,true,ch).grant&&!sweep('pass',false,false,ch).grant)
 const frames=[0,45,90].map(a=>space(ch,a))
 for(const f of frames){near(f.glass.error,0);near(f.separation,2.6145502514956)}
 const intervals=planes(ch);for(const r of intervals)near(r.toward-r.from,.02)
 const center=T(plane(C)),edge=lineEnds.map(p=>T(plane(p)))
 near(dist(edge[0],center),1);near(dist(edge[1],center),1)
 const optics=rays(ch);assert.deepEqual(optics.map(r=>r.stop),['monitor0',null,'monitor0','monitor0','monitor0','monitor0','monitor0'])
 assert.equal(optics[3].front[0].state,'miss');near(Math.min(...optics[5].front[0].margins),.65);near(Math.min(...optics[6].front[0].margins),-.3)
 const Vdir=v=>V(sub(plane(v),plane([0,0,0])))
 const tangents=W.folds.map(b=>({depth:b.depth,incoming:Vdir(b.incoming),outgoing:Vdir(b.outgoing),reverse:[Vdir(b.outgoing).map(u=>-u),Vdir(b.incoming).map(u=>-u)]}))
 W.charts[ch]={tangents,center,edge,doors:records,samples,frames,intervals,optics,priorFour:F.here.boundary.slice(0,4).map(T),tipComponent:V([0,-.00414213562373095,.01])}
 const old=V(X),axis=V(Y),next=V(turn(X,Y,30)),cross=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]]
 const angle=(a,b)=>Math.atan2(dot(axis,cross(a,b)),dot(a,b))*180/Math.PI
 near(angle(old,next),30);near(angle(next,old),-30)
 W.bearing.push({chart:ch,scope:'illustrative only. No prior terminal selected.',old,axis,next,degrees:angle(old,next),inverse:angle(next,old),succeedingXT:null})
}
const st={...start(),menu:true,preview:true,elected:true,bar:true,lock:true}
const plates={'01-here':{...start()},'02-gallery':{...st,elected:false,bar:false,lock:false},'03-appointment':{view:1,bar:false,lock:false},'04-bar':{view:1,lock:false},'05-lock':{view:1,tilt:24},'06-encounter':{view:2},'07-flat':{view:2,depth:0},'08-touch':{view:3},'09-first':{view:3,locative:true,trial:'pass'},'10-before':{view:4},'11-notice':{view:4,hail:'received'},'12-answer':{view:4,hail:'answered'},'13-staged':{view:4,hail:'answered',staged:true},'14-declined':{view:4,hail:'declined'},'15-withdrawn':{view:4,hail:'withdrawn',revoked:true},'16-oblique':{view:5},'17-slate':{view:5,slate:90},'18-regard':{view:5,az:55,chart:'B',owner:'B',entry:'B'}}
fs.mkdirSync('plates',{recursive:true})
for(const [name,v] of Object.entries(plates)){
 const body=picture({...st,...v})
 assert.ok(!/undefined|NaN|Infinity/.test(body));put('plates/'+name+'.svg',body+'\n')
}
put('witness.json',JSON.stringify(W,null,1)+'\n')
console.log('PASS four synthetic starts, thirteen mismatched fields each, withdrawal, eight doors in two charts, first-only finite passage, five depths, inverse, signed bearing, optics, 18 plates.')
console.log('E',W.folds.at(-1).E,'YT',W.folds.at(-1).rotated[1][2],'halfway',W.folds.at(-1).halfway[2])
console.log('Terminal to joint',W.charts.A.frames[0].separation,'Slate inverse',Math.max(...Object.values(W.charts).flatMap(k=>k.frames.map(f=>f.glass.error))))
```

## frame.html

```html
<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><link rel="icon" href="data:,">
<title>One point through the COB · CR-288</title>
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
#zoom{display:none}@media(max-width:750px){#zoom{display:block;font-size:13px;padding:5px 9px;margin-top:6px;min-height:34px}#drawing.large svg{width:800px}#drawing.large{max-width:calc(100vw - 28px);overflow-x:auto;overscroll-behavior-inline:contain}} </style></head><body><main>
<header><div class="identity"><svg viewBox="0 0 36 36" aria-hidden="true"><path d="M2 8L18 2L34 8V28L18 34L2 28Z" fill="#13554f"/><path d="M2 8L18 15L34 8M18 15V34M2 8L18 34L34 8" fill="none" stroke="#fdf7e9" stroke-width="1.5"/><circle cx="18" cy="15" r="4" fill="#ffb85d"/></svg><small>Projectioning &amp; Lanterning</small></div><small>CR-288　/　PRETEND</small></header>
<div class="mast"><div><h1>One point through the COB</h1><p>Keep H. Appoint one CENTER. Follow what changes.</p></div>
<div class="pair"><label for="owner">Offer</label><select id="owner"><option value="A">A → B</option><option value="B">B → A</option></select><label for="chart">Chart</label><select id="chart"><option>A</option><option>B</option></select></div></div>
<nav aria-label="Diorama views"></nav>
<div class="rail"><b id="held"></b><span class="k" id="where"></span><div class="buttons"><button id="previous">↶ Previous</button><button id="back">BACK HERE</button></div></div>
<div id="layout"><section><div id="drawing"></div><button id="zoom" aria-pressed="false">Enlarge drawing</button><p id="note" role="status" aria-live="polite"></p></section><aside><h2 id="title"></h2><p id="help"></p><div id="controls"></div><p class="hint" id="limit"></p></aside></div>
<dl id="readings"></dl>
<details id="inspection"><summary>OUT-Reading-Menting　·　points, owners, directions and refusals</summary><div id="facts"></div></details>
<details><summary>How to work this study</summary><p>Hold the Waistband for 650 ms, or use Enter or Space. Select PRETEND, then appoint the point. Request the Bar, then the trial Crossing LOCK. Views 03 and 04 distinguish E from finite passage. In 05, receive a notice, answer, stage and withdraw. Use 06 to turn the Regard separately from the Slate. Arrows operate ranges. Previous reverses a trial change. Escape or BACK HERE declines it. The session keeps public example state only. A withdrawn example stays closed until you start a new example.</p><p>The first frame starts just after accessible FIRST TOUCH. Neither physical contact nor a pointing ray is assumed. Each owner has its own HERE. The receipt, authority checks and staged graphics are local examples. No application command or outbound Hailing is sent.</p></details>
<details id="prior"><summary>Earlier twelve views　·　CR-287, including Rapier and the fold</summary><p>Historical study at 12d17925, with separate controls. At a286e0b7 the opposite-chart correction and ordered source faces now stand. Mounting remains HELD. The earlier study is isolated from this appointment.</p><iframe id="archive" hidden title="Earlier CR-287 study"></iframe></details>
<div class="foot"><span>Documentary trial　·　No signed receipt or material TURN</span><div class="buttons"><a id="source" target="_blank" rel="noopener">CR-288 ↗</a><button id="save">Save view as SVG</button></div></div>
</main><script>
const F=/*INPUT*/;
const commission=/*REF*/;
const archiveDoc=/*ARCHIVE*/;
/*SCRIPT*/
</script></body></html>
```

## controls.js

```js
const $=x=>document.getElementById(x),nav=document.querySelector('nav'),params=new URLSearchParams(location.search),parse=k=>params.get(k)==='B'?'B':'A'
const key='study288.3.'+parse('offer')+parse('chart')
const first=start(parse('offer'),parse('chart'))
let s={...first},stack=[],notice='The two .50 offices stay held after lift. Try the gold menu.',press=null,error=false
function valid(a){
 return a&&Object.keys(a).length===Object.keys(first).length&&Object.entries(first).every(([k,v])=>typeof a[k]===typeof v)&&['A','B'].includes(a.owner)&&['A','B'].includes(a.entry)&&['A','B'].includes(a.chart)&&Object.hasOwn(cases,a.trial)&&['before','received','answered','returned','declined','withdrawn'].includes(a.hail)&&Number.isInteger(a.door)&&a.door>=1&&a.door<=8&&Number.isInteger(a.view)&&a.view>=0&&a.view<=5&&a.turn===0&&Math.abs(a.depth)<=10&&(!a.lock||a.bar)&&(!a.bar||a.elected)&&(!a.elected||a.door===1)&&(!a.revoked||(a.hail==='withdrawn'&&!a.staged))&&(!a.staged||a.hail==='answered')
}
try{const saved=JSON.parse(sessionStorage.getItem(key));if(valid(saved)){s={...saved,confirm:false};notice=s.revoked?'Withdrawn example. Reopening remains refused.':'Public example recovered in this tab. No authenticated session.'}}catch{}
function persist(){try{sessionStorage.setItem(key,JSON.stringify({...s,confirm:false}))}catch{}}
const btn=(a,t,cls='',v='')=>'<button type="button" class="'+cls+'" data-do="'+a+'" data-v="'+v+'">'+t+'</button>'
const row=(...t)=>'<div class="buttons">'+t.join('')+'</div>'
const rng=(k,title,min,max,scale=1)=>'<label>'+title+'　<output id="'+k+'V">'+(k==='depth'?fmt(s[k]/1000,3):s[k]+'°')+'</output><input aria-label="'+title+'" id="'+k+'" type="range" min="'+min+'" max="'+max+'" step="'+scale+'" value="'+s[k]+'"></label>'
const holdBtn=(id,txt,ms)=>'<button id="'+id+'" data-hold="'+id+'" class="hold" style="--span:'+ms+'ms">'+txt+'</button>'
const go=(v,t)=>btn('view',t,'solid',v)
function controls(){
 if(!s.held)return btn('fresh','Begin a fresh example','solid')
 if(s.confirm)return '<p>End your mock HOLDING ON YOUR HOLDING?</p>'+row(btn('keep','Keep H'),btn('end','Relinquish H','danger',s.owner))
 if(s.view===0){
  if(!s.menu)return holdBtn('menu','☰　Waistband · hold',650)+btn('manual','Open Gallery with one action')+row(holdBtn('cob','Hold COB',650),holdBtn('object','Hold object',450))+btn('release','Relinquish H…')
  return '<div class="doors">'+F.doors.map((d,i)=>btn('door','0'+(i+1),s.door===i+1?'solid':'',i+1)).join('')+'</div>'+(!s.preview?btn('preview','Try PRETEND','solid'):btn('select',s.elected?'Inspect this point':'Select Line CENTER','solid'))+btn('release','Relinquish H…')
 }
 if(s.view===1)return (!s.elected?go(0,'Go to Door ONE'):!s.bar?btn('bar','Request Bar at C','solid'):!s.lock?btn('lock','Try Crossing LOCK','solid'):btn('unlock','Release Crossing LOCK'))+rng('tilt','Turn the pointer',-30,30)+row(go(2,'Follow YT to E'),go(4,'Hailing'))+btn('release','Relinquish H…')
 if(s.view===2)return rng('depth','Upper-right depth',-10,10)+row(btn('depth','−.010','',-10),btn('depth','Flat','',0),btn('depth','+.010','',10))+go(3,'Test the last point')
 if(s.view===3)return (s.lock?'':go(1,'Return to the Bar'))+row(...Object.keys(cases).map((k,i)=>btn('sweep',['Touch','Rest beyond','Reverse','Miss edge','Stale lock','Pass','Repeat'][i],s.trial===k?'solid':'',k)))+btn('step','Try consequential RE-STEP')+go(4,'Answer a Hailing')
 if(s.view===4)return (s.staged?btn('step','Try next Buttoning'):s.revoked?btn('fresh','New public example'):s.hail==='before'?btn('hail','Receive a notice','solid'):s.hail==='received'?row(btn('answer','Answer · first Buttoning','solid'),btn('decline','Decline')):s.hail==='answered'&&!s.staged?btn('stage','Stage offered surface','solid'):'')+
 (['received','answered'].includes(s.hail)?row(btn('return','Return privately'),btn('withdraw','Withdraw grant','danger')):'')+btn('zero','Test 0 over O')+go(5,'See the oblique view')
 return rng('az','Turn the Regard',10,55)+rng('slate','Pivot Slate at Glass',0,90)+row(btn('slate','Lay down','',90),btn('slate','Stand up','',0))+btn('back','BACK HERE','solid')
}
const explain=(t,v)=>'<div><b>'+t+'</b><p>'+v+'</p></div>'
function details(){
 const ch=s.chart,t=p=>P(point(p,ch)),d=door(s.door,ch),pair=readPair(s.owner,ch,contract(s.owner),!s.revoked),a=bend(s.depth/1000),u=sweep(s.trial,s.lock,false,ch),r=space(ch,s.slate),h=s.hail
 const shared=[['Owner and occasion',s.owner+' offers to '+other(s.owner)+'. Distinct HEREs. '+(h==='answered'&&!s.revoked?'Public sample Folder → File → Atlas A · same File, revision 1, Letter A at 7, distinct from 1. ':'')+'The appointed Line CENTER is a separate comparison.'],['Offered point and datum',s.revoked?'Withdrawn. Offered derivative unavailable.':h==='answered'?pair.receipt+' · local '+P(pair.election)+' on the illustrative Monitor plane → '+P(pair.point)+' in '+ch+', normal '+P(pair.normal,0)+'. Same reference, one transport. Inverse residual '+pair.residual.toExponential(2)+'.':'No disclosed point before a current answer. The fixture uses public invented values.']]
 const specific=[
 [['Groundward approach',d.id+'   '+P(d.eye)+' → '+P(d.first)+' → '+P(d.threshold)+'. Direction '+P(d.bearing,6)+'. Return by reversing. Door ONE is straight ahead in the menu. The plan is schematic.'],['Horse Stanchion',d.stanchion.map(p=>P(p)).join(' → ')+'. The local UP course measures 1. The precise .10 UP OVER endpoints, installed pin, inherited angle and Seat attachment need separate evidence.']],
 [['Point through the Bar',s.elected?address+' · guide '+lineEnds.map(p=>t(plane(p))).join(' → ')+'. C '+t(plane(C))+'. Pointer tip '+t(plane(add(C,turn(X,Z,s.tilt))))+'.':'The Line is a preview until deliberate election.'],['Locked or held', 'Bar '+(s.bar?'requested at C':'absent')+' · Crossing '+(s.lock?'trial locked at C':'open')+'. No current signed receiver binds this exact selection through both locks. The POOFING Crossing LOCK, Needle and manual release are independent.']],
 [['B fixed, E shared','Local E '+P(a.E,9)+' at '+fmt(a.moving,9)+' XT from YT. Moving fraction '+fmt(a.fraction,9)+'. Remaining √2. Hinge '+fmt(a.angle,9)+'°. The two sides have separate normals.'],['Tangent into and out of E',P(a.incoming,9)+' → '+P(a.outgoing,9)+'. A predecessor terminal, directed axis and succeeding authorized Frame are required to appoint an XT angle.'],['Four intervals',planes(ch).map(p=>p.course+p.part+'  '+fmt(p.from)+' → '+fmt(p.toward)).join('   ·   ')+'. Axis '+P(vector(Z,ch),0)+'. Each lateral mounting remains HELD.']],
 [['One affine interval',u.edge.map(v=>P(v)).join(' → ')+'. Longitudinal footprint '+fmt(Math.min(...u.along))+' to '+fmt(Math.max(...u.along))+'. Strictly past the last point means clearance greater than 10⁻⁹. A smaller test frame accompanies the filed Perch.'],['Beyond the test','E is not the sweep threshold. A fresh same-lock crossing can produce one local receipt. A signed command, current receiver, release and support remain necessary. Repeating never adds a second receipt.']],
 [['Own Screen','Recipient '+other(s.owner)+' keeps their own Head and Tail. Answer turns the recipient’s Head only in this comparison. Entering receipt and real material transfer are separate.'],['Offered relation',s.staged&&!s.revoked?(s.elected?'Same example '+address+' at '+t(plane(C))+'. ':'')+'Source '+s.owner+' · Head O stays at the offered Line, Tail I stays at its source. They are read beside the recipient’s pair. No terminal or plane is adopted.':'No staged source.'],['Glyphs retain their offices','Leading Toe loop ≠ Head. LETTER O (I11, I26) and numeral 0 are distinct. 0 needs an actual confirmation and receipt. LETTER I (I16, I27) names Interim Interim Tail. 1 references the whole bounded Ribbon Passageway. Optical I and PLUS remain distinct.']],
 [['Signed references','Seat '+P(r.points.seat)+' · Piece chest '+P(r.points.chest)+' · civic COB '+P(r.points.civicCOB)+' · finite Glass center '+P(r.points.glass)+'. The Slate pivots by '+s.slate+'° at the far Glass face center '+P(r.glass.origin)+'. Inverse error '+r.glass.error.toExponential(2)+'.'],['Three origins','Prepared pin fallback '+P(r.points.comparisonPin)+' · prepared terminal '+P(r.points.preparedTerminal)+' · probe joint '+P(r.points.joint)+'. Terminal to joint '+fmt(r.separation,9)+' XT. E is mapped to the inclined FOUR for display only.'],['Finite paths',rays(ch).map(x=>x.id+' → '+(x.stop||'miss')).join(' · ')+'. The Glass and opaque Monitor remain separate.'],['Offset to Glass center',r.measurements.map(x=>x.reference+' '+fmt(x.toGlass,6)).join(' · ')+'. The body hip is a control. The Piece CENTER and the deterministic registration remain unbound.']]
 ]
 return [...shared,...specific[s.view]].map(v=>explain(...v)).join('')
}
function draw(rebuild=true){
 const a=bend(s.depth/1000)
 $('owner').value=s.owner;$('chart').value=s.chart
 $('owner').disabled=!s.held||s.revoked;$('chart').disabled=!s.held
 $('held').textContent=s.held?'● H held  ·  .50 + .50':'H relinquished'
 $('where').textContent=s.held?(s.owner+' → '+other(s.owner)+'   /   '+(s.elected?'01 · 01 · L1 · C':'Door 0'+s.door+' · prepared')+'   /   '+(s.revoked?'withdrawn':s.lock?'trial lock':s.bar?'trial bar':'no lock')):'Local study ended'
 $('previous').disabled=!s.held||!stack.length;$('back').disabled=!s.held
 nav.querySelectorAll('button').forEach((b,i)=>{b.disabled=!s.held;b.setAttribute('aria-pressed',s.view===i)})
 $('title').textContent=!s.held?'Holding ended':[s.menu?'Regard a Door':'Start at the Waistband','One deliberate selection','Where does depth end?','Did the last point pass?','Your own Screen','Look from the side'][s.view]
 $('help').textContent=!s.held?'A new example begins with no lock.':[s.menu?'Door ONE leads to Pocketing ONE. First try a position, then appoint the CENTER.':'Hold the menu for 650 ms. A short touch leaves the Gallery closed. Keyboard users can use Enter or Space.','The gold Bar and green Crossing ring have separate requests. Keep C still while R moves.','Slide through flat. The same E meets both tangents. Read the depth along the developed Return.','Try Touch, then Pass. The first receipt is locative only. Test a missed edge or a stale lock.','Observe before answering. Then turn the recipient’s Head and stage the offered surface separately.','Change the Regard alone. Then lay down the Slate and stand it up at the Glass.'][s.view]
 $('drawing').innerHTML=s.held?picture(s):wrap(s,T(420,249,'No active purchase',paper,27,'middle'),'HOLDING ENDED','Only the separate owner confirmation ends the mock holding.')
 if(rebuild)$('controls').innerHTML=controls()
 for(const input of $('controls').querySelectorAll('input')){input.value=s[input.id];$(input.id+'V').textContent=input.id==='depth'?fmt(s.depth/1000,3):s[input.id]+'°'}
 $('limit').textContent=!s.held?'No material effect.':['Movement over 5 px, cancellation or a second contact stops a pending hold. A lift leaves H in place.','A trial request holds C here. No receipt binds this occurrence to a mounted Bar.','At ZERO depth the path continues another √2. This is insufficient evidence of a Detent.','The actual paired Detents are unset. The local test cannot authorize a TURN.','After Answer, compare both COBs in Stage. The recipient’s Tail stays held. Withdrawal clears it and denies reopen.','The cyan E and red pin labels denote comparisons. Neither supplies the actual Tail pin.'][s.view]
 const facts=[
 ['H, both .50 offices and own HERE.',s.preview?'A position is being tried.':'Choose a Door to regard.', 'Only a survey reading changes.','An actual finger and both endpoints.'],
 ['C remains on the same Line.',s.elected?'C chosen by '+s.owner+'.':'No elected CENTER.', 'The pointer rotates by '+s.tilt+'°.','A receiver binding C through both locks.'],
 ['Seam B and E stay fixed.','Upper-right '+fmt(a.depth,3)+' XT.','YT depth '+fmt(a.rotated[1][2],9)+'.','A unique crease normal and the next XT.'],
 ['One finite edge and one lock.',s.trial+' control.',s.locative?'One trial receipt.':'No receipt yet.','Detent, support and consequential travel.'],
 ['Recipient’s own Tail.',s.hail+'.',s.staged?'Bounded example staged.':'No adopted surface.','Head confirmation and material passage.'],
 ['Seat, Glass and civic COB.',s.az+'° Regard, '+s.slate+'° Slate.','Only the selected relation changes.','Actual pin, mount and loaded support.']
 ][s.view]
 $('readings').innerHTML=s.held?facts.map((t,i)=>'<div><dt>'+['Fixed','Elected or tried','Coupled','HELD'][i]+'</dt><dd>'+t+'</dd></div>').join(''):''
 $('note').textContent=notice;$('note').className=error?'refused':''
 $('facts').innerHTML=s.held?details():'';$('save').disabled=!s.held
 persist()
}
function send(action,value,rebuild=true){
 if(action==='previous'){
  if(stack.length){s=stack.pop();notice='Prior view and reading restored.';error=false;draw()}
  return
 }
 const result=intent(s,action,value)
 if(result.ok&&JSON.stringify(s)!==JSON.stringify(result.s)){
  if(['back','owner','withdraw','fresh','end','answer','return','decline'].includes(action)||(!s.locative&&result.s.locative))stack=[]
  else if(action!=='gesture'){stack.push({...s,confirm:false});if(stack.length>200)stack.shift()}
 }
 s=result.s;error=!result.ok;notice=result.msg;draw(rebuild)
}
nav.innerHTML=head.map((name,i)=>btn('view','<span>0'+(i+1)+'</span>'+name,'',i)).join('')
$('owner').onchange=e=>send('owner',e.target.value)
$('chart').onchange=e=>send('chart',e.target.value)
$('previous').onclick=()=>send('previous');$('back').onclick=()=>send('back')
$('controls').oninput=e=>{if(e.target.type==='range')send(e.target.id,Number(e.target.value),false)}
const finish=which=>which==='menu'?send('manual'):send('gesture',which==='cob'?'Understage disclosed in PRETEND. The Gallery remains closed.':'Selected-object reading expanded. The Gallery remains closed.')
function stop(message){
 if(!press)return
 let p=press;press=null;clearTimeout(p.timer);p.btn.classList.remove('pressing')
 if(p.btn.hasPointerCapture(p.id))p.btn.releasePointerCapture(p.id)
 if(message){notice=message;error=false;draw(false)}
}
document.addEventListener('pointerdown',e=>{
 if(press){stop('Second contact. Hold cancelled. H retained.');return}
 const btn=e.target.closest('[data-hold]')
 if(!btn||!e.isPrimary||e.button!==0)return
 const which=btn.dataset.hold,ms=which==='object'?450:650
 btn.setPointerCapture(e.pointerId);btn.classList.add('pressing')
 const p=press={btn,id:e.pointerId,x:e.clientX,y:e.clientY}
 p.timer=setTimeout(()=>{if(p!==press)return;stop();finish(which)},ms)
})
document.addEventListener('pointermove',e=>{if(press&&e.pointerId===press.id&&Math.hypot(e.clientX-press.x,e.clientY-press.y)>5)stop('Movement cancelled the hold. H retained.')})
document.addEventListener('pointerup',e=>{if(press&&e.pointerId===press.id)stop('Short touch. No view or appointment changed.')})
for(const name of ['pointercancel','lostpointercapture'])document.addEventListener(name,e=>{if(press?.id===e.pointerId)stop('Contact cancelled. H retained.')})
window.addEventListener('blur',()=>stop('Input lost. H retained.'))
document.addEventListener('visibilitychange',()=>{if(document.hidden)stop('Input lost. H retained.')})
document.addEventListener('contextmenu',e=>{if(e.target.closest('[data-hold]'))e.preventDefault()})
document.addEventListener('keydown',e=>{if(e.key==='Escape'&&s.held){if(press)stop('Hold cancelled.');else send('back')}})
document.addEventListener('click',e=>{
 const b=e.target.closest('button');if(!b)return
 if(b.dataset.hold&&e.detail===0)return finish(b.dataset.hold)
 if(b.dataset.do){const a=b.dataset.do,v=b.dataset.v;send(a,['view','door','depth','slate'].includes(a)?Number(v):v)}
})
$('zoom').onclick=()=>{const box=$('drawing');const wide=box.classList.toggle('large');$('zoom').textContent=wide?'Fit drawing':'Enlarge drawing';$('zoom').setAttribute('aria-pressed',wide);box.scrollLeft=0};$('source').href=commission
$('prior').ontoggle=()=>{if($('prior').open){if(!$('archive').srcdoc)$('archive').srcdoc=archiveDoc;$('archive').hidden=false}else{$('archive').hidden=true;$('archive').removeAttribute('srcdoc')}}
$('save').onclick=()=>{const a=document.createElement('a');a.href=URL.createObjectURL(new Blob([picture(s)],{type:'image/svg+xml'}));a.download='CR-288-'+(s.view+1)+'.svg';a.click();setTimeout(()=>URL.revokeObjectURL(a.href),2000)}
draw()
```

## build.py

```python
from pathlib import Path
import json
d=Path(__file__).resolve().parent
get=lambda name:(d/name).read_text()
old=get('../cr287-projectioning/CR-287.html') if (d.parent/'cr287-projectioning/CR-287.html').exists() else get('CR-287.html')
body=get('frame.html')
for key,source in [('INPUT',get('source.json')),('REF',json.dumps('https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/01fdd64b54e5406be04e52f23e65bff2d2a965d8/docs/correspondencing/conjoint-cr288-recognition-through-the-cob-human-furnishing-bar-lock-detent-and-reciprocal-hailing-all-seven-2026-12-26.md')),('SCRIPT','\n'.join(get(name+'.js') for name in ['model','draw','controls'])),('ARCHIVE',json.dumps(old).replace('<',r'\u003c'))]:
 body=body.replace('/*'+key+'*/',source)
(d/'CR-288.html').write_text(body)
```

## check.py

```python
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
url='http://127.0.0.1:'+str(server.server_port)+'/CR-288.html'
with sync_playwright() as w:
 b=w.chromium.launch(executable_path='/usr/bin/chromium',args=['--no-sandbox'])
 p=b.new_page(viewport={'width':1250,'height':930},has_touch=True)
 errors=[]
 p.on('pageerror',lambda e: errors.append(str(e)[:160]))
 p.set_default_timeout(6500)
 p.goto(url)
 print('startup',errors,p.title(),flush=True)
 def state():return p.evaluate('({...s})')
 def note():return p.locator('#note').inner_text()
 def click(action,value=None):
  item='[data-do="'+action+'"]'+('' if value==None else '[data-v="'+str(value)+'"]')
  p.locator(item).first.click()
 def view(i):click('view',i)
 def hold(id,ms):
  el=p.locator('#'+id);el.scroll_into_view_if_needed();r=el.bounding_box();p.mouse.move(r['x']+r['width']/2,r['y']+r['height']/2);p.mouse.down();p.wait_for_timeout(ms);p.mouse.up()
 def shot(n):p.screenshot(path=n+'.png',full_page=True)
 start=state()
 assert start['held'] and not start['elected']
 hold('menu',85);assert not state()['menu'] and 'Short touch' in note(),note()
 menu=p.locator('#menu');menu.hover();p.mouse.down();r=menu.bounding_box();p.mouse.move(r['x']+1,r['y']+1);p.wait_for_timeout(690);p.mouse.up()
 assert 'Movement' in note() and not state()['menu']
 menu.hover();p.mouse.down();p.evaluate('window.dispatchEvent(new Event("blur"))');p.mouse.up();assert state()['held'] and not state()['menu']
 hold('cob',750);assert 'Understage' in note() and not state()['menu']
 hold('object',530);assert 'object' in note() and not state()['menu']
 hold('menu',760);assert state()['menu'] and not state()['elected']
 click('door',2);click('preview');click('select');assert 'mismatch' in note() and not state()['elected']
 p.locator('#back').click();assert state()==start
 print('PASS short, drag, blur, independent holds, Door mismatch, exact reset',flush=True)
 for owner in 'AB':
  for ch in 'AB':
   p.goto(url+'?offer='+owner+'&chart='+ch)
   before=state()
   assert before['owner']==owner and before['chart']==ch
   p.locator('#menu').press('Enter')
   assert state()['menu'] and not state()['elected']
   click('preview');assert not state()['elected']
   click('select');assert state()['elected'] and not state()['bar']
   click('bar');assert state()['bar'] and not state()['lock']
   click('lock');assert state()['lock']
   click('unlock');assert state()['held'] and state()['bar'] and not state()['lock'];click('lock')
   view(2);p.locator('#depth').press('Home');assert state()['depth']==-10
   p.locator('#previous').click();assert state()['depth']==10
   view(3)
   for k in ['touch','beyond','reverse','miss','stale']:
    click('sweep',k);assert not state()['locative'] and state()['turn']==0
   click('sweep','pass');assert state()['locative']
   click('sweep','pass');assert 'already' in note()
   click('sweep','repeat');click('step');assert 'held' in note() and state()['turn']==0
   view(4);click('hail');assert not state()['staged']
   click('answer');assert state()['hail']=='answered' and not state()['staged']
   click('stage');assert state()['staged'];click('step');assert state()['turn']==0 and state()['staged']
   click('zero');assert 'receipt' in note()
   snapshot=state()
   def pair():return p.evaluate('readPair(s.owner,s.chart,contract(s.owner),!s.revoked)')
   a=pair();assert a['mark']==7
   p.locator('#chart').select_option('B' if ch=='A' else 'A');c=pair()
   assert a['point']!=c['point'] and a['normal']!=c['normal'] and a['receipt']==c['receipt']
   snap=state();p.reload();assert snap==state() and pair()==c
   p.locator('#chart').select_option(ch);assert state()==snapshot and pair()==a
   p.locator('#back').click();assert state()==before
   view(4);click('hail');click('decline');assert state()['hail']=='declined' and not state()['staged']
   p.locator('#back').click();view(4);click('hail');click('answer');click('stage');click('return');assert not state()['staged'] and state()['hail']=='returned'
   p.locator('#back').click();view(4);click('hail');click('answer');click('stage');click('withdraw')
   assert state()['held'] and state()['revoked'] and not state()['staged'] and pair()=={'refused':'withdrawn'}
   p.reload();assert state()['revoked'] and 'demo B58' not in p.locator('#facts').text_content()
   assert p.locator('#previous').is_disabled()
   p.locator('#back').click();assert state()['revoked']
   view(4);click('fresh');assert state()==before
   view(5);p.locator('#az').press('End');assert state()['slate']==0
   click('slate',90);assert state()['az']==55
   p.locator('#previous').click();assert state()['slate']==0 and state()['az']==55
   p.keyboard.press('Escape');assert state()==before
   click('release');click('keep');assert state()['held']
   click('release');click('end');assert not state()['held']
   click('fresh');assert state()==before
   print('PASS',owner,'first chart',ch,'all stages, inverse, chart reload, withdrawal and owner end',flush=True)
 for width in [1280,390,320]:
  p.set_viewport_size({'width':width,'height':900})
  for v in range(6):
   view(v);p.locator('#inspection').evaluate('el=>el.open=true')
   assert p.evaluate('document.documentElement.scrollWidth<=innerWidth'),(v,width)
   if v==5 and width==390:
    shot('phone');p.locator('#zoom').click();assert p.evaluate('document.querySelector(\"#drawing\").scrollWidth>750');p.locator('#zoom').click()
   p.locator('#inspection').evaluate('el=>el.open=false')
  p.locator('#back').click()
 print('PASS six views at 1280, 390, 320',flush=True)
 p.set_viewport_size({'width':390,'height':850});p.evaluate('scrollTo(0,0)')
 menu.scroll_into_view_if_needed();r=menu.bounding_box();x=r['x']+50;y=r['y']+28
 c=p.context.new_cdp_session(p)
 def touch(verb,pts):c.send('Input.dispatchTouchEvent',dict(type='touch'+verb,touchPoints=[dict(x=a,y=b,id=i+1) for i,(a,b) in enumerate(pts)]))
 touch('Start',[(x,y)]);touch('Cancel',[]);p.wait_for_timeout(720);assert not state()['menu']
 touch('Start',[(x,y)]);touch('Start',[(x,y),(x+30,y)]);touch('End',[]);p.wait_for_timeout(740);assert not state()['menu'] and state()['held'],note()
 touch('Start',[(x,y)]);p.wait_for_timeout(755);touch('End',[]);p.wait_for_timeout(100)
 assert state()['menu'] and not state()['preview'] and not state()['elected'],state()
 print('PASS emulated touch cancellation, second contact, hold and lift',flush=True)
 p.locator('#prior summary').click()
 p.frame_locator('#archive').locator('nav button').first.wait_for()
 assert p.frame_locator('#archive').locator('nav button').count()==12
 print('PASS earlier 12 views loaded',flush=True)
 assert not errors,errors
 b.close()
server.shutdown()
```

## derive.py

```python
from pathlib import Path
import json
here=Path(__file__).resolve().parent
read=lambda p:json.loads(p.read_text())
old=read(here.parent/'cr287-projectioning/source.json')
r=read(here/'resp.json')
b=read(here/'basis.json')
F={k:old[k] for k in 'seat sacral cob chart ground body segments contact here stock eye light opening aperture slate middle civic furniture'.split()}
F.update(voice=b['paths']['c-voice'][0],doors=[{k:t[k] for k in ['id','first','threshold','bearing','points','installed']} for t in r['doors']],surveyEye=r['pointer']['from'],screens={k:r['screens'][k][:4] for k in ['here','perch']},terminal=[5.498361316136,1.63,-.955886195889])
(here/'source.json').write_text(json.dumps(F,separators=(',',':'))+'\n')
```

## checks.log

```text
PASS four synthetic starts, thirteen mismatched fields each, withdrawal, eight doors in two charts, first-only finite passage, five depths, inverse, signed bearing, optics, 18 plates.
E [ 2.7653668647301792, 1.2346331352698205, 0 ] YT 0.004142135623730951 halfway 0.002071067811865474
Terminal to joint 2.614550251495605 Slate inverse 2.220446049250313e-16
```

## browser-final.log

```text
startup [] One point through the COB · CR-288
PASS short, drag, blur, independent holds, Door mismatch, exact reset
PASS A first chart A all stages, inverse, chart reload, withdrawal and owner end
PASS A first chart B all stages, inverse, chart reload, withdrawal and owner end
PASS B first chart A all stages, inverse, chart reload, withdrawal and owner end
PASS B first chart B all stages, inverse, chart reload, withdrawal and owner end
PASS six views at 1280, 390, 320
PASS emulated touch cancellation, second contact, hold and lift
PASS earlier 12 views loaded
```
