# CR-287 · Detached calculation and plate listings

[Return](return.md) · [Ordered input coordinates](source.json) · [Source addresses](addresses.json) · [Results](witness.json)

For cross-reading in an empty directory, save source.json as supplied and copy the five JavaScript listings to the exact filenames below. With Node 24 run `node verify.cjs`. No server, package install or application account is required. Compare the generated plates and witness.json. The verification uses the source as documentary evidence, with invented receipt fields. The Human's separate local HTML carries the interactive controls.

The Python listing at the end records provenance only. The derivation uses the CR-286 coordinates, composition, source-world, operating-witness, twentieth-c-relationings, continuing-relationings and civic-registration files in the [previous listing](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/ffaac118dda0f229c7f3597b1cf95b6dd298c5f0/docs/correspondencing/projectioning-mobs/cr286-bendingable-one/method.md). Its two additional source files were read with git show at the same 12d17925 cut.

* body.json from [body-witness.json](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/12d1792574e6f1b92dbde1c5b0dee2c713b4da48/docs/architecture/inspectioning/machine-atlas/third/human/body-witness.json)
* configurationings.json from [configurationings.json](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/12d1792574e6f1b92dbde1c5b0dee2c713b4da48/priv/grounding/eighteenth/configurationings.json)

The model uses EX-TENT and binary64 arithmetic. The 10⁻¹² threshold checks the detached calculation only. The coil and eye are references. The 3-unit cylinder, ruler placements, open-air lift, shifted upstanding pose and mock letter plane are controls supplied by Projectioning-er.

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

## study.js

```js
// CR-287 | detached comparison using the CR-286 vector kernel
const X=[1,0,0],Y=[0,1,0],Z=[0,0,1],mean=(a,b)=>mul(add(a,b),.5)
const ax=mean(F.axle[0],[F.axle[1][0],0,F.axle[1][2]])
const center=F.here.center,hinge=F.flat
const standCenter=add(F.sacral,mul(F.civic.normal,dot(sub(F.middle,F.sacral),F.civic.normal)))
const around=(p,h,k,a)=>add(h,rot(sub(p,h),k,a))
const initial={turnG:0,look:0,material:0,eyeTurn:0,inside:0,station:0,standing:false,reverse:false,courseID:0,axisView:false,sixMode:0,withdrawn:false}
function signedPair(owner,source,destination,withdrawn=false){
 if(withdrawn)return {refused:'No live trial grant'}
 const ex=example(owner,source)
 // Public illustrative placement independent of the private author frame
 const mark=owner==='A'?O:[.125,-.1,0],p=add(F.civic.origin,mark),k=Z
 const pair=ch=>({chart:ch,point:point(p,ch),normal:vec(k,ch),datum:ex.datum,occurrence:7,receipt:ex.receipt})
 const incoming=pair(source),wanted=pair(destination)
 const back=[X,Y,Z].map(u=>dot(wanted.normal,vec(u,destination)))
 return {mark,incoming,wanted,contraryPointGap:d(wanted.point,incoming.point),normalGap:d(wanted.normal,incoming.normal),inverse:native(wanted.point,destination),normalBack:back,error:Math.max(d(native(wanted.point,destination),p),d(back,k))}
}
function courses(ch){
 const axis=vec(Z,ch),dim=ch==='A'?2:1,origin=point(F.civic.origin,ch)[dim]
 return ['XT','YT'].flatMap((name,j)=>[0,1].map(i=>{
  let a=i*.02,b=a+.02
  return {id:name+(i+1),neighbor:(j?'XT':'YT')+(i+1),section:ch,axis,from:origin+a,toward:origin+b,offsets:[a,b],inverse:[origin+b,origin+a],travel:mul(axis,.02),remainder:.04-b,lateral:null,mounted:null,office:['Actual Elevationing reference','Return toward actual Elevationing','Resolve toward actual Elevationing','PRETENDING Elevationing'][2*j+i]}
 }))
}
function bearing(ch,angle,reverse){
 const k=unit(tips(ch,.01).delta),forward=vec(rot(Z,X,angle),ch),look=mul(forward,reverse?-1:1)
 const origin=add([6,3,-2],mul(rot(unit([3,3,0]),X,45),d(...F.five)))
 return {origin:point(origin,ch),k,look,displayNormal:mul(forward,-1),dot:dot(k,look),angle,reverse,frontEye:point(around(add(F.civic.origin,mul(Z,reverse?2.1:-2.65)),hinge,X,angle),ch)}
}
function bent(angle,g,ch){
 const m=mesh(angle,'A'),u=m.vertices.v44.after,l=m.vertices.v00.after,h=m.vertices.v22.after
 const world=p=>point(around(p,ax,Y,g),ch)
 const endpoints=[world(l),world(h),world(u)],mid=mean(endpoints[0],endpoints[2])
 return {angle,g,endpoints,mid,miss:d(mid,endpoints[1]),carried:d(point(h,ch),endpoints[1]),back:around(native(endpoints[1],ch),ax,Y,-g),local:[2,2,0],axis:vec(Y,ch),legs:m.legs,diagonalB:[world(m.vertices.v04.after),world(m.vertices.v40.after)]}
}
function issue(ch,a,e){
 const edge=rot(mul(Z,-1),X,a),v=add(X,edge),view=rot(Z,Y,e),right=rot(X,Y,e)
 const pix=q=>[dot(right,q),dot(Y,q)],flat=pix(v),depth=dot(view,v)
 const root=F.civic.origin,local=[O,X,v,edge]
 return {angle:a,eye:e,view:vec(view,ch),material:local.map(p=>point(add(root,p),ch)),screen:local.map(pix),edge:vec(edge,ch),diagonal:vec(v,ch),actual:len(v),projection:len(flat),depth,transverse:Math.abs(depth)<1e-12,back:vec(rot(edge,X,-a),ch),jointDepth:courses(ch)[3].from}
}
function span(mode){
 // 6 + 6 counterexamples along one illustrative ruler, never a placement
 const a=[0,6],b=[[6,12],[4,10],[7,13],[6,0]][mode],lo=Math.min(...b),hi=Math.max(...b)
 return {a,b,overlap:Math.max(0,Math.min(6,hi)-lo),gap:Math.max(lo-6,0),directed:b[1]-b[0],endDistance:Math.abs(b[0]-6),union:12-Math.max(0,Math.min(6,hi)-lo)}
}
function piece(up){
 const p=structuredClone(F.body)
 if(up){
  const leg=d(p.Lhip,p.Lknee)+d(p.Lknee,p.Lankle),dy=leg+p.Lankle[1]-p.Lhip[1]-.08
  for(const k of Object.keys(p))p[k]=add(p[k],[0,dy,.58])
  for(const side of ['L','R']){
   const H=side+'hip',K=side+'knee',A=side+'ankle',T=side+'toe'
   p[K]=sub(p[H],mul(Y,d(F.body[H],F.body[K])))
   p[A]=sub(p[K],mul(Y,d(F.body[K],F.body[A])))
   p[T]=add(p[A],sub(F.body[T],F.body[A]))
  }
 }
 return p
}
function within(s){
 const p=piece(s.standing),sample=F.coil[s.station],C=mean(p.Lseat,p.Rseat),eye=mean(p.Leye,p.Reye)
 const refs=[['Piece',p.hip],['Seat',F.seat],['Pocketing guide',center],['Rooming guide',ax],['Table',[6,3.02,-2]],['Next landing',null]]
 const records=refs.map(([name,origin])=>{
  if(!origin)return {name,refusal:'No measured receiving junction'}
  const signed=point(origin,s.chart),offset=vec(sub(sample,origin),s.chart)
  return {name,origin:signed,offset,outer:point(sample,s.chart),back:native(add(signed,offset),s.chart)}
 })
 const shift=sub(eye,F.eye),toward=unit(sub(p.Rfingers,center)),beyond=add(p.Rfingers,mul(toward,1.30))
 return {records,sample,beyond,contact:C,seatGap:d(C,F.contact),finger:p.Rfingers,eye,shift,
  pointing:unit(sub(center,p.Rfingers)),towardBody:sub(p.Rfingers,center),step:s.station,degrees:3.75*s.station,spatialChord:d(sample,F.coil[0]),seatStation:point(F.seat,s.chart)}
}
function tunnel(ch){
 const T=p=>point(p,ch)
 const faces=['glass','monitor'].flatMap(k=>[0,1].map(i=>[k+i,pane(k,i)]))
 for(const z of F.aperture.z){const {x:[x,X1],y:[y,Y1]}=F.aperture;faces.push(['aperture '+z,[[x,y,z],[X1,y,z],[X1,Y1,z],[x,Y1,z]]])}
 const probe=(id,p,q)=>{
  const v=unit(sub(q,p)),far=add(p,mul(v,6))
  const rows=faces.map(([id,f])=>{
   const ab=f.map(T),a=T(p),b=T(far),r=through(a,b,ab),sign=dot(normal(ab),vec(v,ch))
   return {id,sign,forward:r.forward,reverse:r.reverse,extent:r.forward.t==null?null:r.forward.t*6}
  }).sort((a,b)=>a.extent-b.extent)
  const hits=rows.filter(r=>r.forward.state==='hit')
  return {id,from:T(p),toward:T(q),testedTo:T(far),rows,firstOpaque:hits.find(x=>x.id.startsWith('monitor'))?.id||null,reverseOpaque:rows.slice().reverse().find(r=>r.reverse.state==='hit'&&r.id.startsWith('monitor'))?.id||null}
 }
 return [probe('Eye toward stock center',F.eye,F.civic.origin),probe('Light toward upper opening',F.light,F.opening),probe('Finger toward inclined CENTER',F.body.Rfingers,center),probe('Issued comparison extended',...F.issued)]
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
 return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 760 510" role="img" aria-label="'+title+'"><title>'+title+'</title><defs><pattern id="gridpaper" width="30" height="30" patternUnits="userSpaceOnUse"><path d="M 30 0 H 0 V 30" fill="none" stroke="#23414b" stroke-width="1"/></pattern><radialGradient id="orb" cx=".32" cy=".32" r=".73"><stop stop-color="#ffdf9d"/><stop offset=".68" stop-color="#ef933c"/><stop offset="1" stop-color="#8f3927"/></radialGradient></defs>'+rect(0,0,760,510,navy)+rect(0,0,760,510,'url(#gridpaper)')+rect(0,0,760,55,'#0c2029')+tag(23,34,String(s.view+1).padStart(2,'0')+'   /   '+title)+label(737,34,s.owner+' → '+other(s.owner)+'     ·     CHART '+s.chart,gold,15,'end',700)+body+rect(0,460,760,50,'#0c2029')+label(22,491,foot,muted,16)+label(736,491,'#7   A',gold,17,'end',700)+'</svg>'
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
function figure(s){if(s.view>=6)return studies[s.view-6](s);if(s.inset && s.view===2)return detailPic(s);if(s.inset && s.view===4)return cornersPic(s);return [holdPic,holdPic,sectionPic,foldPic,regardPic,valvePic][s.view](s)}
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

## draw.js

```js
const sep=(x=391)=>line([x,81],[x,430],field)
const desc=(x,y,t,c=muted)=>label(x,y,t,c,16)
function compare(s){
 const r=signedPair(s.owner,s.entered,s.chart,s.withdrawn),stale=s.chart!==s.entered
 let g=tag(26,94,'ONE OCCURRENCE   /   B58')+label(30,154,'Atlas',milk,38)+label(129,154,'A',gold,38)+label(172,154,'·  same File',milk,32)
 g+=line([128,164],[157,164],gold,3)+label(138,189,'7',gold,15,'middle')+label(42,189,'1',muted,15,'middle')+sep(355)
 g+=line([37,268],[316,268],teal,2)+knot([112,268],'H')+circle([255,268],19,'url(#orb)')+tag(29,326,'H   ·   THE HUMAN KEEPS .50')+desc(29,354,'The COB keeps the other .50.')+desc(29,409,'Local example   ·   no private file')
 if(s.withdrawn)g+=tag(384,177,'WITHDRAWAL   /   REFUSED',peach)+label(384,233,'Pair unavailable',milk,28)+desc(384,279,'H cannot overrule a grant.')
 else for(const [i,p] of [r.incoming,r.wanted].entries()){
  const y=94+i*187,clr=i?teal:stale?peach:gold
  g+=tag(380,y,(i?'RE-READ FOR ':'INCOMING   /   ')+p.chart,clr)+label(377,y+46,P(p.point,3),milk,23)+desc(380,y+81,'Normal   '+P(p.normal,0),clr)+desc(380,y+119,i?'Qualified comparison only':stale?'Carried unchanged would be wrong':'Same chart at entry')
 }
 return sheet(s,g,'FIVE   /   THE SAME RECEIPT','Synthetic placement on a public plane   ·   Material face HELD')
}
function paired(s){
 const spans=courses(s.chart),t=spans[s.courseID]
 let g=tag(30,93,'FIRST .02')+tag(363,93,'JOINT')+tag(596,93,'SECOND .02')
 for(let j=0;j<5;j++){
  const x=84+148*j
  g+=line([x,117],[x,329],j===2?gold:field,j===2?2:1,'5 5')+label(x,348,n(spans[0].from+.01*j),milk,17,'middle')
 }
 for(let i=0;i<4;i++){
  const x=84+i%2*296,y=i<2?163:270,col=i<2?teal:gold
  if(i%2===0)g+=tag(24,y+5,i<2?'XT':'YT',col)
  g+=arrow([x,y],[x+296,y],col,s.courseID===i?5:2)+label(x+146,y-12,['Actual','Re-referenced','Resolving','PRETENDING'][i],s.courseID===i?milk:muted,18,'middle')+circle([x,y],6,col)
 }
 g+=knot([380,163],'J',teal)+knot([380,270],'J',gold)+tag(38,400,t.id+'  /  '+(s.chart==='A'?'Z':'Y')+'    '+n(t.from)+' → '+n(t.toward),gold)+desc(358,398,'Spacing across courses is unknown.')+desc(38,431,'Each division is .01   ·   Drawing separates the courses for reading.')
 return sheet(s,g,'FOUR DIRECTED INTERVALS','Depth agrees   ·   No shared lateral position or common mount proved')
}
function hand(s){
 const b=bent(s.fold,s.turnG,s.chart),r=bearing(s.chart,s.look,s.reverse)
 let g=tag(26,91,'TURN THE HILT   /   G')+sep(367)+tag(396,91,'DIAGONAL A   /   SIDE VIEW')
 const mid=[174,238],a=s.turnG,tip=[mid[0]+123*Math.cos(deg(a)),mid[1]-120*Math.sin(deg(a))]
 g+=circle(mid,127,'none',field)+circle(mid,95,'none',field)+line([33,238],[319,238],field)+line([174,106],[174,368],field)
 g+='<g transform="rotate('+(-a)+' 174 238)"><path d="M174 220 C205 175 247 294 299 231 L299 243 C245 320 206 221 174 259Z" fill="#efae5b" stroke="#ffdb9b" stroke-width="2"/>'
 for(const [x,y] of [[195,219],[236,261],[284,253]])g+=poly([[x-7,y],[x,y-6],[x+8,y],[x,y+6]],milk)+poly([[x-7,y],[x,y+6],[x,y+16],[x-7,y+9]],peach)+poly([[x+8,y],[x,y+6],[x,y+16],[x+8,y+10]],teal)
 g+='</g>'+knot(mid,'G')+circle(tip,6,milk)+desc(23,404,'CUBICAL purchases   ·   illustrative')+desc(23,431,'Frame sweeps '+n(s.turnG,1)+'°   ·   H held')
 const L=[399,250],C=[552,250],U=[552+153*Math.cos(deg(s.fold)),250-153*Math.sin(deg(s.fold))],M=mean(L,U)
 g+=line(L,U,peach,2,'6 6')+pathLine([L,C,U],teal,4)+circle(M,5,peach)+line(C,M,peach,2)+knot(C,'C')+label(L[0],278,'LL')+label(U[0],U[1]-13,'UR',milk,17,'middle')+label(549,137,'B through C',teal,16,'middle')
 g+=desc(401,369,'Chord miss   '+n(b.miss,9),peach)+desc(401,395,'C carried   '+n(b.carried,6),teal)+desc(401,425,'Tip · Regard   '+n(r.dot,6))
 return sheet(s,g,'THROUGH CENTER','Solid legs retain C   ·   Dashed chord shortcuts the fold   ·   No Detent')
}
function circleStudy(s){
 const top=s.axisView
 let g=tag(22,89,top?'SECTION   /   UPRIGHT':'FROM DOWN UNDER   /   X, Z')+sep(401)+tag(417,89,'TWO SIX COURSES')
 const map=([x,y,z])=>top?[202+51*(x-3),377-y*44]:[200+66*(x-3),261-66*(z+3)]
 const range=Array.from({length:65},(_,i)=>i*2*Math.PI/64)
 const ground=[...F.footing,F.footing[0]],rise=v=>v.map(p=>add(p,mul(Y,3)))
 const rim=range.map(a=>add(standCenter,[2*Math.cos(a),2*Math.sin(a),0]))
 if(top){
   g+=pathLine(rise(ground).map(map),gold,2,'5 5')
   for(const x of [-1.5,1.5])g+=line(map(add(ax,[x,0,0])),map(add(ax,[x,3,0])),gold,1.5,'5 5')
   g+=line(map(ax),map(F.post[1]),muted,1.7,'4 5')+line(map(ax),map(add(ax,[0,.94,0])),teal,5)
   g+=label(216,119,'6   post',muted,16)+label(292,240,'3 ?',gold)+label(224,389,'0',teal)
 }else g+=poly(F.ground.map(map),'none',muted,1.6)
 g+=pathLine(ground.map(map),gold,3)+pathLine(rim.map(map),teal,3)+knot(map(ax),'G',gold)+knot(map(standCenter),'S')
 g+=desc(19,439,'G   r 1.5   ·   S   r 2 in another plane')
 const r=span(s.sixMode),xx=x=>429+22*x
 for(const [i,l] of [r.a,r.b].entries()){
  let y=161+i*72
  g+=arrow([xx(l[0]),y],[xx(l[1]),y],i?gold:teal,4)+label((xx(l[0])+xx(l[1]))/2,y-15,l[0]+' → '+l[1],milk,17,'middle')
 }
 g+=line([xx(6),125],[xx(6),265],muted,1,'3 4')+label(xx(6),291,'6',teal,16,'middle')
 g+=desc(427,339,'Overlap '+r.overlap+'    ·    Gap '+r.gap)+desc(427,373,'Unique span   '+r.union+' XT',gold)+desc(427,413,'Trial ruler   ·   joint unproved')
 return sheet(s,g,'CIRCLES AND SPANS','Cylinder height 3 is a proposal   ·   No opening inferred at 6')
}
function optics(s){
 let u=issue(s.chart,s.material,s.eyeTurn)
 let g=tag(24,90,'SIDE   /   LOCAL Y, Z')+sep(355)+tag(384,90,'ORTHOGRAPHIC REGARD')
 const j=[183,285],y=deg(s.material),t=[183-128*Math.cos(y),285-128*Math.sin(y)]
 g+=line([183,125],[183,362],muted,2,'7 5')+line([34,285],[311,285],field)+arrow(j,t,gold,5)+knot(j,'O',gold)+label(191,135,'+Y',teal)+label(297,310,'+Z',muted)+label(30,386,'Lift   '+n(s.material,1)+'°',gold,22)+desc(30,421,'−Z stands to +Y at +90°')
 const pts=u.screen.map(([x,y])=>[477+x*145,320-y*145])
 g+=rect(378,115,354,244,'#153a48',8)+line([387,320],[720,320],field)+poly(pts,'#245463',teal,2.5)+arrow(pts[0],pts[2],gold,3)+circle(pts[0],6,teal)+label(394,390,'Trace   '+n(u.projection,6)+' XT',gold,20)+desc(394,425,'Depth   '+n(u.depth,6)+'   ·   Eye '+n(s.eyeTurn,1)+'°')
 return sheet(s,g,'EDGE-ON   /   ACROSS','Unit CUBICAL diagonal   ·   Projected length and true length differ with depth')
}
function bodyPic(s){
 if(s.inset)return cobStudy(s)
 const w=within(s),p=piece(s.standing),a=s.eyeTurn,rec=w.records[s.inside]
 const map=q=>{let [x,y,z]=rot(sub(q,ax),Y,-a);return [169+128*(z+.38*x),420-154*y+18*x]}
 let g=tag(25,90,s.standing?'UPSTANDING   /   TRIAL POSE':'UPRIGHT   /   SEATED')+sep(393)
 g+=pathLine([map(ax),map(F.seat)],muted,12)+line([31,420],[354,420],field)
 for(let f of F.furniture)g+=pathLine(f.map(map),gold,1.5)
 for(const [i,A,B,r] of F.segments)g+=line(map(p[A]),map(p[B]),i.startsWith('L')?'#448582':teal,Math.max(4,202*r))+circle(map(p[B]),Math.max(3,r*96),teal)
 g+=circle(map(p.head),18,teal)+circle(map(w.eye),4,navy)+circle(map(w.finger),5,gold)+knot(map(F.sacral),'S',gold,11)
 const end=map(center),back=map(w.beyond)
 g+=line([Math.max(8,back[0]),Math.min(430,back[1])],map(w.finger),peach,1.8,'4 4')+line(map(w.finger),end,gold,2,'5 4')+knot(end,'C',teal,11)+desc(31,448,'Seat fixed   ·   pointing comparison')
 g+=tag(417,88,'WITHIN   /   '+rec.name.toUpperCase())
 const plane=q=>{let [x,y,z]=rot(sub(q,ax),Y,-a);return [559+x*71,182-54*y-32*z]}
 g+=pathLine(F.coil.map(plane),muted,2)+circle(plane(w.sample),9,'url(#orb)')+knot(plane(ax),'G',teal,11)
 g+=desc(416,333,'Roundabout station   '+s.station+' / 144')+desc(416,367,'Outer   '+P(point(w.sample,s.chart),2),teal)
 g+=rec.origin?desc(416,401,'Offset   '+P(rec.offset,2),gold):desc(416,401,'No receiving junction',peach)
 g+=desc(416,434,'Regard   '+n(a,1)+'°   ·   sample retained')
 return sheet(s,g,'WITHIN   /   THE PIECE','Same example   ·   Station marker only   ·   Roller Feet and transfer HELD')
}
const studies=[compare,paired,hand,circleStudy,optics,bodyPic]
function cobStudy(s){
 let g=tag(22,88,'FRONT   /   X, Y')+sep(379)+tag(403,88,'SIDE   /   Z, Y')
 const surface=[6,3.02,-2],G=F.seat,R=F.cob,sw=s.chart
 for(let i of [0,1]){
  const project=([x,y,z])=>[i?448+52*(z+3):76+74*(x-3),392-y*40]
  const p=project(G),r=project(R),t=project(surface)
  g+=line([i?410:28,392],[i?733:357,392],muted,1)
  g+=line(p,r,peach,2,'5 5')+line(p,[p[0],392],gold,6)+line([p[0]-20,p[1]],[p[0]+20,p[1]],gold,5)
  g+=line([p[0],p[1]-11],[p[0],r[1]],muted,1,'4 5')+circle(r,12,'url(#orb)')+label(r[0],r[1]-23,'COB',milk,17,'middle')
  g+=line([t[0]-54,t[1]],[t[0]-11,t[1]],teal,5)+line([t[0]+11,t[1]],[t[0]+54,t[1]],teal,5)+label(t[0],t[1]-15,'Table',teal,16,'middle')
  g+=label(p[0]+25,p[1]+4,'Seat',gold)+desc(i?409:21,433,i?'ΔZ   +4.500   ·   same points':'ΔX   0   ·   apparent alignment')
  if(i)g+=between(p[0],r[0],200,'4.5 XT',peach)
 }
 return sheet(s,g,'SEAT AND COB   /   A PROJECTIONS','Witness coordinates shown in local A   ·   Dashed separation is not a mount')
}
```

## verify.cjs

```js
const fs=require('node:fs'),assert=require('node:assert/strict')
const f=p=>fs.readFileSync(p,'utf8'),F=JSON.parse(f('source.json'))
const code=['model.js','study.js','render.js','draw.js'].map(f).join('\n')
const {d,add,sub,unit,mean,vec,point,rot,X,Y,Z,mesh,bearing,courses,bent,signedPair,piece,within,tunnel,issue,span,standCenter,ax,initial,figure,example,demand,tip,valve}=new Function('F',code+'\nreturn {d,add,sub,unit,mean,vec,point,rot,X,Y,Z,mesh,bearing,courses,bent,signedPair,piece,within,tunnel,issue,span,standCenter,ax,initial,figure,example,demand,tip:tips,valve}')(F)
const near=(v,w)=>assert.ok(Math.abs(v-w)<1e-12,[v,w].join(' ≠ '))
const W={authority:'Detached PRETEND from 12d17925, invented receipt and public example plane only',charts:{},starts:[],six:[0,1,2,3].map(span)}
const base={...initial,owner:'A',chart:'A',entered:'A',active:true,view:6,gap:1.25,follow:true,tilt:0,angle:0,fold:0,cell:7,phase:0,corner:1,spin:0,press:false,inset:false}
for(const owner of ['A','B'])for(const ch of ['A','B']){
 const other=ch==='A'?'B':'A',test=dest=>signedPair(owner,ch,dest),s=example(owner,ch),start=test(ch)
 const contrary=test(other),back=test(ch)
 assert.deepEqual(start,back);near(start.error,0);near(contrary.error,0)
 assert.ok(contrary.contraryPointGap>1&&contrary.normalGap>1)
 assert.equal(start.wanted.receipt,contrary.wanted.receipt)
 assert.ok(signedPair(owner,ch,other,true).refused)
 const refused={}
 for(const [k,v] of Object.entries({grant:'other',occurrence:1,election:null,revision:'stale',owner:'foreign',stamp:'table',chart:'foreign',active:false,expires:0,datum:null})){
   const r=demand(s,{...s,[k]:v});assert.equal(r.ok,false);refused[k]=r.reason
 }
 W.starts.push({owner,ch,start,contrary,back,refused})
}
const dist=F.footing.map(q=>d(q,ax))
dist.forEach(r=>near(r,1.5))
near(d(...F.issued),.21)
for(const [i,rim] of F.bore.entries())rim.forEach(v=>near(d(v,[6,i?2.98:3.02,-2]),.32))
for(const chart of ['A','B']){
 const T=q=>point(q,chart),V=q=>vec(q,chart),s={...base,chart}
 const lines=courses(chart)
 lines.forEach(l=>near(l.toward-l.from,.02));near(lines[0].toward,lines[1].from);near(lines[3].from,lines[2].toward)
 const turns=[0,15,22.5,32,45,90].flatMap(a=>[false,true].map(b=>bearing(chart,a,b)))
 near(turns[4].dot,1);near(turns[5].dot,-1);near(d(turns[4].k,turns[4].look),0)
 near(d(rot(V(Z),V(X),90),V([0,-1,0])),0)
 const folds=[0,-30,30].flatMap(a=>[0,-90,22.5,90].map(g=>bent(a,g,chart)))
 for(const b of folds){near(b.miss,b.angle?.7320508075688773:0);near(d(b.back,F.here.center),0);b.legs.forEach(r=>near(r,Math.sqrt(8)))}
 const lifts=[0,45,90].flatMap(a=>[-45,0,45].map(e=>issue(chart,a,e)))
 for(const l of lifts){near(l.actual,Math.SQRT2);near(l.projection**2+l.depth**2,2);near(d(l.back,V([0,0,-1])),0)}
 near(lifts[1].projection,1);near(lifts[7].projection,Math.SQRT2);assert.deepEqual(lifts[6].material,lifts[8].material)
 const views=[]
 for(const standing of [false,true]){
  const model=piece(standing)
  for(const [id,a,b] of F.segments)near(d(model[a],model[b]),d(F.body[a],F.body[b]))
  const bodyPoints=Object.fromEntries(Object.entries({...model,civicXT:F.hips.left,civicYT:F.hips.right,Sacral:F.sacral,Light:F.light,Eye:mean(model.Leye,model.Reye),C:F.here.center,Seat:F.seat,COB:F.cob}).map(([id,q])=>[id,{point:T(q),fromFoot:V(sub(q,ax))}]))
  const visits=[]
  for(let station=0;station<F.coil.length;station++){
    const w=within({...s,station,standing})
    for(const r of w.records.slice(0,5))near(d(w.sample,r.back),0)
    assert.ok(w.records[5].refusal)
    if(station%48===0)visits.push(w)
  }
  views.push({standing,bodyPoints,visits})
 }
 const m=mesh(30,chart)
 assert.equal(m.cells.length,16);assert.equal(Object.keys(m.edges).length,40);assert.equal(Object.keys(m.vertices).length,25);assert.equal(Object.values(m.vertices).filter(v=>v.seam).length,5);assert.equal(m.cells.filter(c=>c.faces.length===2).length,4)
 const stop=valve(chart,0);near(stop.gap,1.2454452909162954)
 W.charts[chart]={seatToCOB:V(sub(F.cob,F.seat)),tableToCOB:V(sub(F.cob,[6,3.02,-2])),lines,turns,folds,lifts,views,probes:tunnel(chart),tip:[tip(chart,.01),tip(chart,.02)],seams:{G:F.post.map(T),Goccupied:[T(ax),T(add(ax,[0,.94,0]))],sacral:T(F.sacral),sacralAxis:V(F.lower),flat:T(F.flat),axis:V(X),landingCenter:T(standCenter),ground:T(ax),direction:V(Y)},valveGap:stop.gap}
}
const poses={'16-seat-cob':{view:11,inset:true},'01-receipt':{chart:'B'},'02-reverse':{owner:'B',entered:'B'},'03-joints':{view:7,courseID:3},'04-joints-b':{view:7,courseID:1,chart:'B'},'05-hilt':{view:8,turnG:25,look:22.5,fold:30},'06-chord':{view:8,turnG:0,fold:30,reverse:true,look:22.5},'07-ground':{view:9},'08-section':{view:9,axisView:true,sixMode:1},'09-edge':{view:10},'10-across':{view:10,material:90},'11-regard':{view:10,material:90,eyeTurn:45},'12-seated':{view:11},'13-up':{view:11,standing:true,inside:1},'14-table':{view:11,inside:4,station:96},'15-held':{view:11,inside:5,station:144}}
fs.mkdirSync('plates',{recursive:true})
for (const [id,pose] of Object.entries(poses)){
 const svg=figure({...base,...pose})
 assert.ok(!/undefined|NaN|Infinity/.test(svg));fs.writeFileSync('plates/'+id+'.svg',svg+'\n')
}
fs.writeFileSync('witness.json',JSON.stringify(W,null,1)+'\n')
console.log('PASS · four paired starts, two charts, four intervals, 12 folds per chart, two poses, 145 stations per pose, 16 plates.')
console.log('Two poses, two charts, all body segment lengths retained. Contact separation',W.charts.A.views.map(v=>v.visits[0].seatGap))
console.log('Controls',W.charts.A.probes.map(r=>[r.id,r.firstOpaque,r.reverseOpaque]))
```

## derive.py

```python
import json
from pathlib import Path
here=Path(__file__).resolve().parent
p=here.parent/'cr286-projectioning'
read=lambda f:json.loads(f.read_text())
F=read(p/'source.json')
t={t['id']:t['paths'] for t in read(p/'comp.json')['things']}
s=read(p/'stock.json')
b=read(here/'body.json')
five=read(here/'configurationings.json')['things']['five']['paths'][0]
F.update(axle=s['stock']['cb:square-axle']['bounds'],post=s['fixed']['post'],flat=s['shared_edge']['points'][0],civic=read(p/'reg.json')['registration']['monitor'],middle=read(p/'basis.json')['seam']['halfSections'][0]['path'][0],lower=read(p/'cont.json')['pivot']['lower']['axis'],bore=t['table-bore'][:2],footing=sum([a[:-1] for a in t['landinging']],[]),issued=t['stringing-line'][0],through=t['cob-table-through'][0],coil=read(p/'op.json')['assembly']['coil'],body=b['landmarks'],segments=b['segments'],contact=t['seat-contact'][0][0],furniture=t['seat'],five=five,cob=read(p/'reg.json')['registration']['cob']['point'])
print(five,F['through'],F['middle'],F['segments'][0],F['coil'][-1])
(here/'source.json').write_text(json.dumps(F,separators=(',',':'))+'\n')
```

