# CR-286 · Reproduce the plates and the measured controls

[Return](return.md) · [Pinned input addresses](addresses.json) · [Coordinates](source.json) · [Result](witness.json)

Use a disposable empty directory with Node 24. Copy source.json and the three named listings below as UTF-8 text. Run `node verify.cjs`. Compare the emitted witness.json and plates against the printed copies. These listings document a detached calculation with invented examples. They contain no application hook or live authorization. The manual sequence and separate browser trial are described in the Return.

Coordinates read by path with `git show 12d1792574e6f1b92dbde1c5b0dee2c713b4da48:<path>` include the following. Input derivation is shown for provenance. The numerical reproduction starts with source.json.

| Local name | Source path |
| --- | --- |
| basis.json | [priv/grounding/twentieth/twentieth-c-relationings.json](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/12d1792574e6f1b92dbde1c5b0dee2c713b4da48/priv/grounding/twentieth/twentieth-c-relationings.json) |
| law.json | [priv/grounding/twentieth/lawful-relationings.json](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/12d1792574e6f1b92dbde1c5b0dee2c713b4da48/priv/grounding/twentieth/lawful-relationings.json) |
| cont.json | [priv/grounding/twentieth/continuing-relationings.json](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/12d1792574e6f1b92dbde1c5b0dee2c713b4da48/priv/grounding/twentieth/continuing-relationings.json) |
| stock.json | [docs/architecture/inspectioning/machine-atlas/source-world.json](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/12d1792574e6f1b92dbde1c5b0dee2c713b4da48/docs/architecture/inspectioning/machine-atlas/source-world.json) |
| op.json | [docs/architecture/inspectioning/one-working-machine/operating-witness.json](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/12d1792574e6f1b92dbde1c5b0dee2c713b4da48/docs/architecture/inspectioning/one-working-machine/operating-witness.json) |
| comp.json | [docs/architecture/inspectioning/one-working-machine/composition.json](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/12d1792574e6f1b92dbde1c5b0dee2c713b4da48/docs/architecture/inspectioning/one-working-machine/composition.json) |
| reg.json | [priv/grounding/eighteenth/civic-registration.json](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/12d1792574e6f1b92dbde1c5b0dee2c713b4da48/priv/grounding/eighteenth/civic-registration.json) |
| perch.json | [docs/architecture/inspectioning/machine-atlas/third/perch-plates/measurements.json](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/12d1792574e6f1b92dbde1c5b0dee2c713b4da48/docs/architecture/inspectioning/machine-atlas/third/perch-plates/measurements.json) |

## derive.py

```python
from pathlib import Path
import json,subprocess
D=Path(__file__).parent
def read(n):return json.loads((D/(n+'.json')).read_text())
def write(n,obj): (D/n).write_text(json.dumps(obj,separators=(',',':'),ensure_ascii=False))
basis,law,cont,stock,op,comp,reg,perch=map(read,'basis law cont stock op comp reg perch'.split())
items={x['id']:x for x in comp['things']}
here=law['squares'][1]
assert here['id']=='constitutional:HERE' and [here[k] for k in ['u','v','normal']]==basis['here']['basis']
fit=law['piece']['fittings']
r=op['route']['ribbon']
i=next(i for i,x in enumerate(r) if 'Valve' in x['id'])
v=r[i]
def lower(name):
 p=[p for path in items[name]['paths'] for p in path]
 return [[x,min(q[1] for q in p),z] for x,z in [(min(q[0] for q in p),max(q[2] for q in p)),(max(q[0] for q in p),max(q[2] for q in p)),(max(q[0] for q in p),min(q[2] for q in p)),(min(q[0] for q in p),min(q[2] for q in p))]]
eight=stock['eight']; opening=[(eight[0][0]+eight[1][0])/2,eight[1][1]-abs(perch['perchTrial']['ray']['delta'][1]),eight[1][2]]
data=dict(here=here,chart=law['chart'],ground=law['squares'][0]['boundary'][:4],seat=law['seat'],sacral=law['pivot'],hips=reg['registration']['hips'],rp=lower('rp-computer'),pp=lower('pp-computer'),marks=[x[0] for x in items['table-supports']['paths']],cup=basis['tongue']['cup']['center'],sail=fit['sail'][0][:4],collar=fit['collar'][0],needle=basis['tongue']['needle']['shaft'],valve=v['vertices'],route=[x['point'] for x in r[i-1:i+2]],slate=basis['paths']['c-slate'][0][:4],cage=basis['paths']['c-cage'][0][:4],eye=fit['human-bearing'][0][0],light=fit['main-projection'][0][0],opening=opening,stock={k:stock['stock']['cb:'+k]['bounds'] for k in ['monitor','glass','table']},aperture=stock['aperture'])
print(data['ground'],data['rp'],data['pp'],data['opening'])
write("source.json",data)
```

## model.js

```js
// All distances in EX-TENTS except the explicitly schematic sign and sight lines.
const add=(a,b)=>a.map((v,i)=>v+b[i]), sub=(a,b)=>a.map((v,i)=>v-b[i]), mul=(a,s)=>a.map(v=>v*s)
const dot=(a,b)=>a.reduce((d,v,i)=>d+v*b[i],0), len=a=>Math.hypot(...a), d=(a,b)=>len(sub(a,b))
const cross=([x,y,z],[a,b,c])=>[y*c-z*b,z*a-x*c,x*b-y*a]
const unit=a=>{if(len(a)<1e-12)throw Error("No direction");return mul(a,1/len(a))}
const deg=a=>a*Math.PI/180, rot=(v,k,a)=>add(add(mul(v,Math.cos(deg(a))),mul(cross(k,v),Math.sin(deg(a)))),mul(k,dot(k,v)*(1-Math.cos(deg(a)))))
const {here,chart:C}=F, O=[0,0,0]
const linear=(p,basis)=>basis.reduce((v,b,i)=>add(v,mul(b,p[i])),O)
const vec=(p,ch)=>ch==='A'?p:linear(p,C.basis), point=(p,ch)=>ch==='A'?p:add(C.table,vec(sub(p,C.native),ch))
const native=(p,ch)=>ch==='A'?p:add(C.native,C.basis.map(axis=>dot(axis,sub(p,C.table))))
const other=ch=>ch==='A'?'B':'A'
const address=(i,j)=>'v'+i+j, edge=(a,b)=>[a,b].sort().join('-')
const stations=[...Array(16)].map((_,i)=>[i%4,Math.floor(i/4)])
const normal=vs=>unit(cross(sub(vs[1],vs[0]),sub(vs.at(-1),vs[0])))
const project=(q,ch)=>point(add(here.boundary[0],linear(q,[here.u,here.v,here.normal])),ch)
function mesh(a,ch){
 if(!Number.isFinite(a)||Math.abs(a)>30)throw Error("Outside illustrative ±30°")
 const B0=project([0,4,0],ch), axis=unit(sub(project([4,0,0],ch),B0)), opposite=other(ch)
 const vertices={},edges={},cells=[],V=id=>vertices[id].after
 let residual=0,unitError=0
 for(let j=0;j<5;j++) for(let i=0;i<5;i++){
  const q=[i,j,0], before=project(q,ch), moving=i+j>4, id=address(i,j)
  const after=moving?add(B0,rot(sub(before,B0),axis,a)):before
  const via=point(native(after,ch),opposite),back=point(native(via,opposite),ch)
  const inverse=moving?add(B0,rot(sub(back,B0),axis,-a)):back
  residual=Math.max(residual,d(inverse,before))
  vertices[id]={ij:[i,j],before,after,via,inverse,moving,seam:i+j===4}
 }
 for(let [i,j] of stations){
  const ids=[address(i,j),address(i+1,j),address(i+1,j+1),address(i,j+1)]
  const links=ids.map((u,k)=>{
    const v=ids[(k+1)%4],key=edge(u,v)
    edges[key]??={from:u,to:v,owners:[]};edges[key].owners.push(cells.length+1)
    unitError=Math.max(unitError,Math.abs(d(V(u),V(v))-1))
    return {edge:key,direction:edges[key].from===u?1:-1}
  })
  const split=i+j===3, faces=split?[[0,1,3],[1,2,3]]:[[0,1,2,3]]
  const center=mul(add(V(ids[1]),V(ids[3])),.5)
  cells.push({id:cells.length+1,station:'constitutional:HERE / '+ch+' / '+i+','+j,column:i,row:j,winding:'LL LR UR UL',ids,links,part:split?'split':i+j<3?'fixed':'moving',center,localCenter:[i+.5,j+.5,0],faces:faces.map(idx=>({boundary:idx.map(k=>ids[k]),normal:normal(idx.map(k=>V(ids[k])))}))})
 }
 const k=unit([1,-1,0]),float=[0,4,0],L=([u,v])=>u+v<=4?[u,v,0]:add(float,rot([u,v-4,0],k,a))
 const ur=L([4,4]), legs=[d(O,[2,2,0]),d([2,2,0],ur)]
 return {a,ch,origin:here.id,axis,B0,vertices,edges,cells,legs,ur,departure:sub(ur,[4,4,0]),unitError,residual}
}
// Finite segment test against a rectangular face. Preserve t even on a miss.
function cut(from,toward,face){
 const v=sub(toward,from),n=normal(face),den=dot(n,v)
 if(Math.abs(den)<1e-12)return {state:'parallel'}
 const t=dot(n,sub(face[0],from))/den,p=add(from,mul(v,t))
 const margins=[face[1],face.at(-1)].map(q=>{const b=sub(q,face[0]),l=dot(sub(p,face[0]),unit(b));return Math.min(l,len(b)-l)})
 return {state:t<0?'behind':t>1?'beyond':Math.min(...margins)<-1e-10?'outside':'hit',t,p,margins}
}
function pane(key,side){const [[x,y,z],[X,Y,Z]]=F.stock[key],w=side?Z:z;return [[x,y,w],[X,y,w],[X,Y,w],[x,Y,w]]}
const through=(from,to,face)=>({forward:cut(from,to,face),reverse:cut(to,from,face)})
function sights(ch){
 const T=p=>point(p,ch)
 return Object.fromEntries(['eye','light'].map(id=>{
  const from=T(F[id]),to=T(F.opening)
  const faces={slate:F.slate,cage:F.cage,glassIn:pane('glass',0),glassOut:pane('glass',1),monitorIn:pane('monitor',0),monitorOut:pane('monitor',1)}
  return [id,{from,to,...Object.fromEntries(Object.entries(faces).map(([k,f])=>[k,through(from,to,f.map(T))]))}]
 }))
}
function tips(ch,t){
 const u=unit(sub([6,3,-2],[3,0,-2])),turned=rot(u,[1,0,0],45)
 const original=vec(mul(u,t),ch), rotated=vec(mul(turned,t),ch),delta=sub(rotated,original)
 return {original,rotated,delta,back:mul(delta,-1),gap:len(delta)}
}
function valve(ch,bearing=0){
 const T=p=>point(p,ch),K=F.collar[0],nearest=F.valve.map(T).sort((a,b)=>d(a,T(K))-d(b,T(K)))[0]
 const limits=[0,1,2].map(i=>{const coords=F.valve.map(q=>q[i]);return Math.max(Math.min(...coords),Math.min(Math.max(...coords),K[i]))})
 const near=d(T(K),T(limits)),radii=F.sail.map(q=>d(T(q),T(F.cup))),reach=Math.max(...radii)
 const direction=unit(sub(limits,K)),forward=[0,0,1],k=unit(cross(forward,direction)),angle=Math.acos(dot(forward,direction))*180/Math.PI
 const turn=v=>rot(rot(v,k,angle),direction,bearing)
 const cloth=F.sail.map(q=>add(K,turn(sub(q,F.cup))))
 const reverse=cloth.map(q=>add(F.cup,rot(rot(sub(q,K),direction,-bearing),k,-angle)))
 const axis=unit(sub(limits,K)),target=add(K,mul(axis,3)),exit=F.route[1]
 const ray=(origin,end,face)=>{const r=cut(T(origin),T(end),face.map(T));return {...r,s:r.t==null?null:r.t*d(end,origin)}}
 return {ch,bearing,collar:T(K),basis:[[1,0,0],[0,1,0],forward].map(u=>vec(turn(u),ch)),nearest:T(limits),radii,near,reach,gap:near-reach,cloth:cloth.map(T),original:F.sail.map(T),inverseError:Math.max(...reverse.map((q,i)=>d(q,F.sail[i]))),towardValve:ray(K,target,F.valve),towardCloth:ray(K,target,cloth),exitToCloth:ray(exit,add(exit,[0,3,0]),cloth),trialRay:[T(K),T(target)],native:F.route.map(T)}
}
const halfway=[[3,1,-3],[3,1,-3.5],[3.5,1,-3.5]]
function floor(ch){
 const T=p=>point(p,ch),hips=[F.hips.left,F.hips.right],diff=sub(hips[1],hips[0])
 const corners=F.ground.map((g,i)=>{
  const loc=mul(sub(g,F.ground.reduce((p,q)=>add(p,mul(q,.25)),O)),.5)
  const expected=add([6,2.98,-2],mul(unit(loc),1.5)),slot=[2,1,4,3][i]
  const path=[g,F.rp[i],F.pp[i],F.marks[slot-1]].map(T)
  return {id:i+1,ground:path[0],rp:path[1],pp:path[2],marker:path[3],slot,offsets:path.slice(1).map((q,k)=>sub(q,path[k])),error:d(T(expected),path[3]),rpError:d(add([3,.12,-3],mul(loc,.4)),F.rp[i]),ppError:d(add([6,0,-2],mul(loc,1.5)),F.pp[i])}
 })
 return {seat:T(F.seat),sacral:T(F.sacral),hips:hips.map(T),hipDifference:vec(diff,ch),dy:diff[1],alongV:dot(diff,here.v),alongN:dot(diff,here.normal),corners}
}
function demand(s,event){
 const fail=reason=>({ok:false,reason})
 for(const k of ['owner','recipient','event','source','region','revision','occurrence','chart','carrier','stamp','order','receipt','grant','datum','election','sequence']){
  if(event[k]!==s[k] || event[k]==null)return fail(k)
 }
 if(!s.active||!event.active)return fail('withdrawn')
 if(!event.expires||event.expires<=event.time)return fail('expired')
 return {ok:true,reason:'synthetic preview only'}
}
function example(owner,chart){
 return {owner,recipient:other(owner),chart,source:'Atlas A · same File',region:'mock sign',revision:'demo 1',occurrence:7,carrier:'H card',stamp:'monitor',order:'LL LR UR UL',receipt:'demo B58/'+owner,grant:'demo/'+owner,datum:'mock directed reference '+owner,election:owner==='A'?'0,0,0':'0.125,-0.1,0',event:'demo-seat/'+owner,sequence:2,active:true,expires:5,time:2}
}
function land(gap,following,tilt,angle){
 const h=[0,0,0],u=rot([1,0,0],[0,0,1],tilt),r=mul(u,gap),length=following?Math.min(1.25,Math.max(1,gap)):1
 const tip=mul(rot(u,[0,0,1],angle),length)
 return {h,r,tip,axis:u,roll:'unappointed',length,remainder:sub(r,tip),distance:d(tip,r)}
}

// Rows of the actual oblique plan drawing in screen-right and screen-up order.
// An orthographic illustration has a direction, not a single optical center.
function regard(ch,phase){
 const sign=[2,3].includes(phase)?-1:1,angle=[1,4].includes(phase)?90:0
 const basis=[[66*sign,0,13*sign],[0,62,-sign*(phase===3?60:44)]]
 const eyeAxis=mul(unit(cross(...basis)),-1)
 const relative=F.ground.map(g=>sub(g,[3,0,-3]))
 const plan=relative.map(v=>rot(v,[1,0,0],angle))
 const xy=plan.map(v=>[202+dot(v,basis[0]),246-dot(v,basis[1])])
 const inverse=plan.map(v=>add([3,0,-3],rot(v,[1,0,0],-angle)))
 const err=Math.max(...inverse.map((v,i)=>d(v,F.ground[i])))
 return {chart:ch,phase,xy,pivot:[2,3].includes(phase)?180:0,plan:angle,sourceEye:point(F.eye,ch),illustrativeDirection:vec(eyeAxis,ch),basis:basis.map(v=>vec(v,ch)),original:F.ground.map(p=>point(p,ch)),turned:plan.map(v=>point(add([3,0,-3],v),ch)),inverse:inverse.map(v=>point(v,ch)),err}
}
```

## render.js

```js
const milk='#f6f1de',muted='#a4c3ca',teal='#78dfca',gold='#ffca76',peach='#ff9071',navy='#102833',field='#275060'
const n=(x,q=3)=>Number(x.toFixed(q)).toFixed(q), P=(p,q=3)=>'('+p.map(v=>n(v,q)).join(', ')+')'
const line=(p,q,c=muted,w=2,dash='')=>'<line x1="'+p[0]+'" y1="'+p[1]+'" x2="'+q[0]+'" y2="'+q[1]+'" stroke="'+c+'" stroke-width="'+w+'" stroke-dasharray="'+dash+'"/>'
const circle=(p,r,c,edge='none',w=2)=>'<circle cx="'+p[0]+'" cy="'+p[1]+'" r="'+r+'" fill="'+c+'" stroke="'+edge+'" stroke-width="'+w+'"/>'
const poly=(ps,c,edge='none',w=1)=>'<polygon points="'+ps.map(p=>p.join(',')).join(' ')+'" fill="'+c+'" stroke="'+edge+'" stroke-width="'+w+'"/>'
const rect=(x,y,w,h,fill,rx=0)=>'<rect x="'+x+'" y="'+y+'" width="'+w+'" height="'+h+'" rx="'+rx+'" fill="'+fill+'"/>'
const label=(x,y,t,c=milk,size=17,anchor='start',bold=500)=>'<text x="'+x+'" y="'+y+'" fill="'+c+'" font-family="system-ui,sans-serif" font-weight="'+bold+'" font-size="'+size+'" text-anchor="'+anchor+'">'+t+'</text>'
const tag=(x,y,t,c=teal)=>label(x,y,t,c,15,'start',700), pathLine=(ps,c,w=2,dash='')=>ps.slice(1).map((p,i)=>line(ps[i],p,c,w,dash)).join('')
const arrow=(p,q,c=teal,w=2)=>{let dx=q[0]-p[0],dy=q[1]-p[1],r=Math.hypot(dx,dy);if(!r)return '';dx/=r;dy/=r;return line(p,q,c,w)+poly([q,[q[0]-dx*11+dy*5,q[1]-dy*11-dx*5],[q[0]-dx*11-dy*5,q[1]-dy*11+dx*5]],c)}
const knot=(p,t,c=teal,r=15)=>circle(p,r,navy,c,2.5)+label(p[0],p[1]+5,t,c,15,'middle',750)
const between=(x,X,y,t,c)=>line([x,y],[X,y],c,1.5)+[x,X].map(u=>line([u,y-6],[u,y+6],c,2)).join('')+label((x+X)/2,y-9,t,c,16,'middle')
const plates=['Hold','Release','Section','Fold','Regard','Valve']
function sheet(s,body,title,foot){
 return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 760 510" role="img" aria-label="'+title+'"><title>'+title+'</title><defs><pattern id="gridpaper" width="30" height="30" patternUnits="userSpaceOnUse"><path d="M 30 0 H 0 V 30" fill="none" stroke="#23414b" stroke-width="1"/></pattern><radialGradient id="orb" cx=".32" cy=".32" r=".73"><stop stop-color="#ffdf9d"/><stop offset=".68" stop-color="#ef933c"/><stop offset="1" stop-color="#8f3927"/></radialGradient></defs>'+rect(0,0,760,510,navy)+rect(0,0,760,510,'url(#gridpaper)')+rect(0,0,760,55,'#0c2029')+tag(23,34,'0'+(s.view+1)+'   /   '+title)+label(737,34,s.owner+' → '+other(s.owner)+'     ·     CHART '+s.chart,gold,15,'end',700)+body+rect(0,460,760,50,'#0c2029')+label(22,491,foot,muted,16)+label(736,491,'#7   A',gold,17,'end',700)+'</svg>'
}
function holdPic(s){
 const r=land(s.gap,s.follow,s.tilt,s.angle),H=[197,329],K=324,to=([x,y])=>[H[0]+K*x,H[1]-K*y],R=to(r.r),T=to(r.tip)
 let g=rect(0,329,197,130,'#215357')+rect(R[0],R[1],760-R[0],460-R[1],'#25546a')
 g+=line([0,329],H,teal,4)+line(R,[760,R[1]],gold,4)
 g+=line([H[0],H[1]],R,'#acd7de',1.7,'7 6')+line([197,329],[197,90],muted,1.5,'4 7')
 g+=label(26,103,'Atlas '+(s.active?'A':'·')+'  ·  same File',milk,19)+label(26,130,'OCCURRENCE 7',gold,14,'start',700)
 g+='<g transform="translate(18,264)">'+line([101,41],[154,8],muted,4)+circle([154,8],7,navy,muted,3)+poly([[0,10],[111,10],[101,41],[11,41]],'#cc5442',peach,2)+[25,85].map(x=>circle([x,52],12,'#0c2029',milk,2)+circle([x,52],4,gold)).join('')+'</g>'
 const a=s.angle+s.tilt,L=K*r.length
 g+='<g transform="translate(197,329) rotate('+(-a)+')">'+rect(0,-19,324,38,'#e8bc78',6)+rect(14,-13,296,26,'#f4da9c',5)
 if(L>324)g+=rect(312,-13,L-312,26,teal,3)
 g+=label(30,6,'A t l a s',navy,17,'start',650)+rect(119,-13,29,26,'#ac482d',3)+label(133,6,'A','#fff9e0',18,'middle',800)+label(156,6,'·   same File',navy,17,'start',600)+'</g>'
 g+=knot(H,'H',teal,18)+label(177,377,'POST',teal,16,'end',700)
 if(r.distance>.01){g+=line(T,R,peach,2,'5 6')+knot(T,'T',milk)+label(Math.min(676,T[0]+9),T[1]-30,'Free tip',milk,15)}
 else g+=label(R[0],R[1]-36,'T meets R',teal,17,'middle',650)
 g+='<g data-drag="gap">'+circle(R,32,'transparent')+knot(R,'R',gold,18)+'</g>'
 g+=between(197,R[0],407,'H → R     '+n(s.gap,2)+' units',gold)+label(29,438,'HERE',teal,14,'start',700)+label(730,438,'LANDING',gold,14,'end',700)
 g+=rect(18,148,264,92,'#183a46',9)+label(33,173,s.active?'ONE   ·   TWO HALFs':'HOLDING RELINQUISHED',milk,15,'start',700)
 if(s.active)g+=line([36,198],[147,198],teal,5)+line([147,198],[262,198],gold,5)+circle([147,198],6,navy,milk)+label(36,225,'Human  .50',teal,15)+label(262,225,'COB  .50',gold,15,'end')
 return sheet(s,g,'THE POST AND THE FREE TIP','PRETEND sign units   ·   HALF lengths developed   ·   Physical endpoints HELD')
}
function sectionPic(s){
 const B=s.chart==='B',X=z=>80+(z+1.034)*9020,station=z=>n(B?5.02+z:z,3)
 let g=tag(24,85,B?'B   +Y   /   signed section':'A   +Z   /   signed section')+label(736,85,'Depth enlarged   ·   XT',muted,15,'end')
 for(let [key,fill,title] of [['glass','#245965','Glass .009'],['monitor','#5a5551','Opaque Monitor .020']]){
  const [[,,a],[,,b]]=F.stock[key],x=X(a),w=X(b)-x
  g+=rect(x,119,w,155,fill,2)+line([x,119],[x,274],milk,2)+line([x+w,119],[x+w,274],milk,2)+label(x+w/2,111,title,milk,15,'middle',650)
 }
 const joint=X(-.99)
 g+=arrow([28,157],[X(-1.01),157],gold,3)+circle([X(-1.01),157],6,peach)+label(X(-1.01)+14,161,'Eye stops',milk,16)
 g+=arrow([716,157],[joint,157],peach,3)+label(701,144,'Reverse stop',peach,15,'end')
 g+=between(X(-1.02),X(-.98),211,'Centered  .04',milk)
 g+=between(X(-1.01),X(-.97),262,'Face origin  .04',gold)
 for(let i=0;i<5;i++){let x=X(-1.01+i*.01);g+=line([x,277],[x,291],muted,2)+label(x,309,station(-1.01+i*.01),i===2?gold:milk,15,'middle')}
 g+=line([joint,181],[joint,421],gold,1.7,'4 6')+tag(joint+9,183,'JOINT')
 g+=tag(22,342,'XT   Actual reference')+arrow([X(-1.01),337],[X(-.97),337],teal,3)
 g+=tag(22,384,'YT   PRETENDING',gold)+line([X(-1.01),379],[joint,379],gold,3)+arrow([joint,379],[X(-.97),379-(s.bend?33:0)],gold,3)
 g+=label(24,425,'Two .01 tips',milk,16)+line([X(-1.01),420],[X(-1),420],milk,4)+line([X(-1),420],[X(-.99),420],peach,4)+circle([X(-1),420],5,gold)
 g+=label(joint+12,426,'Groundward line ↓',gold,15)
 return sheet(s,g,'THROUGH THE MONITOR','Stock ray and paired courses shown separately   ·   Joint coincidence only')
}
function foldPic(s){
 const m=mesh(s.fold,s.chart),base=here.boundary[0]
 function proj(id,raw=false){
  let v=m.vertices[id],a=sub(native(raw?v.before:v.after,s.chart),base)
  const [u,vv,w]=[here.u,here.v,here.normal].map(b=>dot(a,b))
  return [163+u*86+vv*17-w*51,423-vv*70-u*9-w*34]
 }
 let g=pathLine(['v00','v40','v44','v04','v00'].map(v=>proj(v,true)),muted,2,'6 5')
 for(let c of m.cells){
  let shapes=''
  c.faces.forEach((face,i)=>{
    const moving=c.part==='moving'||i===1
    shapes+=poly(face.boundary.map(id=>proj(id)),c.id===s.cell?(moving?'#ac6941':'#337c73'):moving?'#584b38':'#1f5256',moving?'#b99c70':'#659b9b',1.6)
  })
  let center=mul(add(proj(c.ids[1]),proj(c.ids[3])),.5)
  shapes+=label(center[0]+(c.column===c.row?19:0),center[1]+(c.part==='split'?-9:6),String(c.id).padStart(2,'0'),milk,16,'middle',600)
  g+='<g data-cell="'+c.id+'">'+shapes+'</g>'
 }
 g+=pathLine(['v00','v22','v44'].map(v=>proj(v)),gold,4)+arrow(proj('v04'),proj('v40'),teal,4)
 for(let i=0;i<5;i++)g+=circle(proj(address(i,4-i)),6,navy,teal,3)
 const q=proj('v44')
 g+=circle(q,7,gold)+label(q[0]+10,Math.max(76,q[1]-9),'UR   YT',gold,15)
 if(s.fold!==0)g+=line(proj('v44',true),q,peach,2,'3 4')+circle(proj('v44',true),5,navy,peach)
 g+=label(149,442,'LL   XT',gold,15,'end')+label(213,110,'UL   XT',teal,15,'end')+label(523,398,'LR   YT',teal,15)
 g+=tag(26,86,'B   /   SEAM')+label(25,141,'5 fixed',teal,16)+label(25,161,'points',teal,16)
 g+=tag(638,230,'A   /   FOLD',gold)+label(638,268,(s.fold>0?'+':'')+s.fold+'°',gold,36)+label(638,294,'Two legs',muted,16)+label(638,315,'of √8 each',muted,16)
 g+=label(25,277,'CELL '+String(s.cell).padStart(2,'0'),milk,17,'start',700)+label(25,303,m.cells[s.cell-1].part,muted)
 return sheet(s,g,'CONSTITUTIONAL HERE   /   4 × 4','25 vertices   ·   40 edges   ·   16 centers   ·   Split cells 04, 07, 10, 13')
}
function regardPic(s){
 const ch=s.chart,r=floor(ch),phase=s.phase,otherSide=[1,4].includes(phase),dir=otherSide?other(s.owner):s.owner
 let g=tag(25,88,['Approach   /   W','Seated '+s.owner+' toward '+dir+'   /   M','Own Seat   /   pivot 180°','Standing   /   own Seat','Seated again   /   M'][phase])
 const tilt=[1,4].includes(phase)?90:0
 // Orthographic drawing of the same four corners, with a shallow depth cue.
 const map=(p)=>{let [u,h,w]=sub(p,[3,0,-3]);[u,h,w]=rot([u,h,w],[1,0,0],tilt);const sign=phase===2||phase===3?-1:1
  return [202+sign*(u*66+w*13),246-h*62+w*sign*(phase===3?60:44)]}
 const boundary=regard(ch,phase).xy
 g+=poly(boundary,'#1d4a54',teal,2)
 for(let i=1;i<4;i++)g+=line(map([1+i,0,-1]),map([1+i,0,-5]),field)+line(map([1,0,-1-i]),map([5,0,-1-i]),field)
 boundary.forEach((p,i)=>{g+=knot(p,i+1,i===s.corner-1?gold:teal)})
 g+=knot(map(F.ground[s.corner-1]),s.corner,gold)
 g+=label(203,415,otherSide?'Plan of '+dir+'   ·   +90° about +X':'Own Groundward FOUR   ·   '+dir,milk,16,'middle')
 g+=line([398,87],[398,440],field)
 g+=tag(421,106,'HIP READINGS    /    LOCAL A')
 g+=line([451,171],[689,171],muted,1,'4 5')+knot([467,171],'YT',gold,19)+knot([675,171],'XT',teal,19)+knot([571,213],'S',milk)
 g+=label(572,150,'Y   1.180',muted,16,'middle')+label(421,247,'S   Sacral PITTONING',milk,16)
 g+=label(421,275,'ΔY   0     ·     ΔV   +.052169',muted,16)+label(421,297,'Normal   +.031181',muted,16)
 let dy=phase===0?1:-1
 const marks=[0,1,2,3,4].map(i=>[450+i*61,364+(i%2?1:-1)*dy*26])
 g+=pathLine(marks,gold,2.5,'6 6')+marks.map(p=>circle(p,4,navy,gold)).join('')+label(572,421,phase===0?'W   ·   unmounted guide':'M   ·   unmounted guide',gold,16,'middle')
 return sheet(s,g,'TURN THE REGARD','1–4 keep their identities   ·   W/M silhouettes only   ·   Five strokes HELD')
}
function valvePic(s){
 const v=valve(s.chart,s.spin),X=t=>169+276*t, near=X(v.near),front=X(v.reach)
 let g=tag(22,91,'RADIAL LIMIT   /   XT')+label(728,91,'Rigid transport about Collar',muted,16,'end')
 g+=circle([169,258],v.reach*276,'#173c48','#5e9d9b',2)
 g+=circle([169,258],41,'url(#orb)')+circle([169,258],7,navy,milk)
 g+=line([169,258],[169,184],teal,2,'4 4')+label(169,174,'Globe guide',milk,15,'middle')
 g+=label(169,329,'Collar origin',teal,17,'middle',700)+label(169,352,'Knuckle HELD',gold,16,'middle')
 g+=line([169,258],[front,258],teal,2)+line([front,258],[near,258],peach,2,'6 7')
 g+=line([near,208],[near,313],peach,7)+circle([near,258],6,peach)+label(near,194,'Valve',peach,18,'middle',650)
 g+=label((front+near)/2,237,n(v.gap,9),peach,27,'middle',600)+label((front+near)/2,284,'Minimum shortfall',milk,17,'middle')
 g+=between(169,front,397,n(v.reach,6),teal)+between(169,near,440,'Closest Valve point    '+n(v.near,9),muted)
 const map=([x,y])=>[455+(x-2.25)*122,154-(y-1.275)*105]
 const q=v.cloth.map(p=>map(native(p,s.chart)))
 g+=poly(q,'#3b726c',teal,2)+q.map((p,i)=>knot(p,i+1,teal,11)).join('')+label(542,148,'Cloth   /   XY',teal,15)
 g+=label(372,345,'Cup → Collar   ·   rigid',milk,17)+label(372,369,'No mounted continuation',muted,16)
 return sheet(s,g,'THE VALVE REFUSAL','Dashed length is empty space   ·   Globe symbol schematic   ·   Cloth inset')
}
function figure(s){if(s.inset && s.view===2)return detailPic(s);if(s.inset && s.view===4)return cornersPic(s);return [holdPic,holdPic,sectionPic,foldPic,regardPic,valvePic][s.view](s)}
function detailPic(s){
 const T=tips(s.chart,.02),b=s.chart==='B'
 const loc=([x,y,z])=>[75+(b?y:z)*21500,390-(b?-z:y)*19300]
 let g=tag(28,91,'TWO TIPS   /   A Y–Z SECTION')+line([75,404],[75,100],muted)+line([55,390],[359,390],muted)
 g+=arrow(loc([0,0,0]),loc(T.original),teal,3)+arrow(loc([0,0,0]),loc(T.rotated),gold,3)
 g+=pathLine([loc(T.original),[290,loc(T.original)[1]],loc(T.rotated)],peach,2,'6 5')+arrow(loc(T.original),loc(T.rotated),peach,2)
 g+=label(94,119,'+.010',peach)+label(301,162,'−.004142',peach,15)+label(290,223,'45°',gold)+label(90,302,'0°',teal)+label(72,419,'Common comparison origin',muted,15)
 g+=tag(427,92,'ROTATED − UNROTATED')
 for(const [i,t] of [.01,.02].entries()){
  let q=tips(s.chart,t)
  g+=label(425,139+100*i,n(t,2)+'   ·   |Δ|   '+n(q.gap,9),milk,19)+label(425,168+i*100,P(q.delta,8),peach,15)
 }
 g+=label(425,334,'Each .50 has its own .01 fold.',teal,16)+label(425,363,'The signed tip mounts are HELD.',muted,16)+label(425,392,'Reverse by −Δ in this chart.',gold,16)
 return sheet(s,g,'THE WHOLE REMAINDER','Vectors in the selected chart   ·   Drawing suppresses common X only')
}
function cornersPic(s){
 const r=floor(s.chart)
 let g=tag(26,90,'ONE CORNER THROUGH FOUR REFERENCES')
 const cols=['Ground','REAL PRETEND','PRETEND × 2','Table']
 for(let i=0;i<4;i++){
  const x=102+182*i
  g+=label(x,125,cols[i],milk,16,'middle',650)
  const pos=[[-49,48],[49,48],[49,-48],[-49,-48]].map(v=>add([x,213],v))
  g+=i===3?circle([x,213],69,'#214652',muted):poly(pos,'#214652',muted,1.6)
  pos.forEach((p,j)=>{g+=knot(p,i===3?r.corners[j].slot:j+1,j===s.corner-1?gold:teal,14)})
  g+=label(x,308,['1.00 ×','.20 ×','.75 ×','r = 1.50'][i],muted,16,'middle')
 }
 g+=tag(32,356,'TWO THROUGH-ALONGS   /   UNMOUNTED')+line([35,387],[299,387],gold,2,'6 5')+line([35,421],[299,421],teal,2,'6 5')
 g+=circle([35,387],5,gold)+circle([35,421],5,teal)+label(314,392,'Pin P → P + 6 YT',gold)+label(314,426,'Tail Q → Q + 6 YT',teal)
 g+=label(551,359,'Cup   ·   Cloth',milk,16)+poly([[562,383],[671,383],[671,424],[562,424]],'#28525c',teal)+circle([616,436],7,gold)
 for(const [i,p] of [[562,424],[671,424],[671,383],[562,383]].entries())g+=knot(p,i+1,muted,11)
 return sheet(s,g,'GROUNDWARD   /   CORNER '+s.corner,'Plans enlarged separately   ·   No Table-to-Cloth pin or load path')
}
```

## verify.cjs

```js
const fs=require('node:fs'),assert=require('node:assert/strict')
const file=n=>fs.readFileSync(n,'utf8')
const F=JSON.parse(file('source.json'))
const {mesh,regard,sights,tips,example,demand,land,floor,valve,sub,add,mul,unit,len,d,vec,rot,point,through,pane,figure,halfway}=new Function('F',file('model.js')+'\n'+file('render.js')+'\nreturn {mesh,regard,sights,tips,example,demand,land,floor,valve,sub,add,mul,unit,len,d,vec,rot,point,through,pane,figure,halfway}')(F)
const put=(name,body)=>fs.writeFileSync(name,body)
const num=(a,b,t=1e-12)=>assert.ok(Math.abs(a-b)<t,[a,b].toString())
const W={scope:"CR-286 · Synthetic PRETEND only · No grant, material change, installed tolerance or integrated test",entry:"12d1792574e6f1b92dbde1c5b0dee2c713b4da48",precision:"ECMAScript binary64, numerical trial check 1e-12 XT",starts:[],control:[],details:{},rays:{},returns:{}}
for(const ch of ['A','B']){
 let results=[]
 for(const a of [0,-30,30,-15,15]){
  let m=mesh(a,ch),vs=Object.values(m.vertices),es=Object.values(m.edges)
  assert.equal(vs.length,25);assert.equal(es.length,40);assert.equal(es.filter(e=>e.owners.length===1).length,16)
  assert.equal(vs.filter(v=>v.seam).length,5)
  assert.equal(vs.filter(v=>v.moving).length,10)
  assert.equal(vs.filter(v=>d(v.after,v.before)>1e-12).length,a===0?0:10)
  assert.equal(m.cells.filter(c=>c.part==='moving').length,6)
  assert.equal(m.cells.filter(c=>c.part==='fixed').length,6)
  assert.deepEqual(m.cells.filter(c=>c.faces.length===2).map(c=>c.id),[4,7,10,13])
  assert.equal(new Set(m.cells.map(c=>c.center.join())).size,16)
  for (const cell of m.cells){
   const p=m.vertices[cell.ids[1]].after,q=m.vertices[cell.ids[3]].after
   num(d(cell.center,mul(add(p,q),.5)),0)
   if(cell.part==='split'){
    const [u,v]=cell.faces.map(f=>f.normal)
    num(len(sub(u,v)),2*Math.sin(Math.abs(a)*Math.PI/360))
    assert.ok(cell.faces.every(f=>f.boundary.includes(cell.ids[1])&&f.boundary.includes(cell.ids[3])))
   }
  }
  m.legs.forEach(v=>num(v,Math.sqrt(8)))
  if(a===30)num(d(m.departure,[Math.sqrt(3)-2,Math.sqrt(3)-2,Math.sqrt(2)]),0)
  num(m.residual,0);num(m.unitError,0)
  results.push({angle:a,maxEdge:m.unitError,maxInverse:m.residual,departure:m.departure})
  if(a===30)W.details[ch]=m
 }
 W.control.push({ch,folds:results})
 for(let a of [31,-31,NaN])assert.throws(()=>mesh(a,ch))
 const g=floor(ch),valves=[-90,-30,0,30,90].map(a=>valve(ch,a))
 for(const v of valves){
   num(v.gap,1.2454452909162954);num(v.inverseError,0)
   assert.ok(v.towardCloth.s<v.towardValve.s && v.towardCloth.state==='hit'&&v.towardValve.state==='hit')
   assert.ok(v.exitToCloth.margins.some(x=>x<0))
 }
 for(const c of g.corners){num(c.rpError,0);num(c.ppError,0);num(c.error,0)}
 num(g.alongV,.052168564059,1e-10);num(g.alongN,.031181210702,1e-10)
 const ts=[.01,.02].map(a=>tips(ch,a))
 num(ts[1].gap,.010823922002924)
 num(d(ts[1].delta,vec([0,-.004142135623731,.01],ch)),0)
 num(len(add(ts[1].delta,ts[1].back)),0)
 const T=p=>point(p,ch),stockRays=[]
 for(const [from,to] of [[[3,2.4,-1.07],[3,2.4,-.93]],[F.eye,[3,2.4,-.94]],[[1,2,-1.07],[1,2,-.93]]]){
  const layers=['glass','monitor'].flatMap(key=>[0,1].map(side=>({key,side,...through(T(from),T(to),pane(key,side).map(T))})))
  const admitted=layers.filter(l=>l.forward.state==='hit')
  const opticalDepth=key=>{let a=layers.filter(l=>l.key===key);return d(a[0].forward.p,a[1].forward.p)}
  stockRays.push({from:T(from),toward:T(to),layers,firstStop:admitted.length?'monitor near':'none',reverseStop:admitted.length?'monitor far':'none',glassPath:admitted.length?opticalDepth('glass'):null,monitorChordOnly:admitted.length?opticalDepth('monitor'):null})
 }
 num(stockRays[0].glassPath,.009);num(stockRays[0].monitorChordOnly,.02)
 assert.ok(stockRays[1].glassPath>.009);assert.equal(stockRays[2].firstStop,'none')
 const views=[0,1,2,3,4].map(p=>regard(ch,p));assert.deepEqual(views[1],{...views[4],phase:1});views.forEach(v=>num(v.err,0))
 W.rays[ch]={views,addressed:sights(ch),stockRays,tips:ts,floor:g,valves,halves:halfway.map(T),stations:[-1.01,-1,-.99,-.98,-.97].map(z=>T([3,2.4,z]))}
 for(const owner of ['A','B']){
   const seed=example(owner,ch),entry={...seed,priorFour:['LL','LR','UR','UL'],turn:0,H:[0,0,0]},copy=structuredClone(entry)
   assert.ok(demand(seed,seed).ok)
   const refusals={}
   for(const [key,value] of Object.entries({occurrence:1,election:null,owner:'foreign',recipient:'foreign',revision:'old',source:'different',region:'elsewhere',chart:'other',order:'UL UR LR LL',stamp:'table',carrier:'wrong',receipt:'other',grant:'other',datum:null,sequence:1,active:false,expires:1,event:'other'})){
     const result=demand(seed,{...seed,[key]:value});assert.ok(!result.ok);refusals[key]=result.reason
   }
   assert.ok(!demand({...seed,active:false},seed).ok)
   assert.ok(!demand(seed,{...seed,sequence:3}).ok)
   const fixed=land(1.25,false,0,0),follow=land(1.25,true,0,0)
   num(fixed.distance,.25);num(follow.distance,0)
   assert.deepEqual(fixed.h,follow.h)
   const vector=land(1,true,5,30).tip
   const recovered=rot(rot(vector,[0,0,1],-30),[0,0,1],-5)
   num(d(recovered,[1,0,0]),0)
   assert.throws(()=>unit([0,0,0]))
   const p=[.125,-.1,0],q=point(p,'B')
   assert.ok(d(q,point(q,'B'))>1 && d(q,point(p,'A'))>1)
   num(d(sub(q,point([0,0,0],'B')),vec(p,'B')),0)
   assert.deepEqual(entry,copy)
   W.starts.push({entry,fixed,follow,refusals,alsoRefused:['sequence 3','withdrawn reopen','zero direction','±31°'],inverse:recovered,after:entry,exactSnapshot:JSON.stringify(entry)===JSON.stringify(copy)})
 }
}
const poses={
 '01-post':{angle:32},'02-short':{gap:1.25},'03-follow':{gap:1.25,follow:true},
 '04-section':{view:2,bend:true},'05-tips':{view:2,inset:true},
 '06-flat':{view:3},'07-fold':{view:3,fold:30},'08-reverse':{view:3,fold:-30,chart:'B',owner:'B'},
 '09-approach':{view:4},'10-raised':{view:4,phase:1},'11-own':{view:4,phase:2},'12-standing':{view:4,phase:3},'13-reciprocal':{view:4,phase:1,owner:'B',chart:'B'},'14-corners':{view:4,inset:true},'15-refusal':{view:5}
}
fs.mkdirSync('plates',{recursive:true})
for(const [name,p] of Object.entries(poses)){
 const svg=figure({view:0,chart:'A',owner:'A',angle:0,follow:false,tilt:0,gap:1,active:true,cell:7,fold:0,phase:0,corner:1,spin:0,...p})
 assert.ok(!/NaN|undefined|Infinity/.test(svg))
 put('plates/'+name+'.svg',svg+'\n')
}
put('witness.json',JSON.stringify(W,null,1)+'\n')
console.log('Four synthetic starts and controls passed. 15 SVGs. '+JSON.stringify(W.control))
```

