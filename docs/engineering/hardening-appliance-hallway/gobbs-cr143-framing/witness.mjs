// From repository root. Reuse the signed synthetic Motor setup verbatim.
// No login, disk cabinet, saved profile, secret or browser fixture required.
import {readFileSync} from 'node:fs'
import {execFileSync} from 'node:child_process'
import assert from 'node:assert/strict'

const setup=readFileSync("test/cr143_framing_test.exs","utf8").split("  setup_all do\n")[1].split("\n  end\n")[0]
const source=String.raw`
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestScene, AtRestStorybooking, CardMotor, CardRelationings, CollarRegistration,
  FurnishingSurface, InauguralComingAboard, ResponsiveApproach, TheatreStanding,
  SameMaterialGeometry, SameMaterialSource, AcquiredTail, HelicalNext, HeldPurchase, Computatorium,
  ClaspedSections, TraversalingPurchase, ProjectioningManifold, CardThreshold
}
import PublicSituationMachineTurnZero.Workshop.MaterialRibbon, only: [norm: 1,sub: 2]
fixture= (fn ->
${setup}
end).()
h=HelicalNext.reference()
doors=for d <- ResponsiveApproach.source()["doors"] do
  [x,_,z]=n=d["bearing"]
  yaw=:math.atan2(x,z)*180/:math.pi()
  aimed=Enum.reduce(1..2,ResponsiveApproach.initial(),fn _,s ->
    ResponsiveApproach.command(s,"roundabout",%{"delta"=>yaw/2})
  end)
  %{reading: normal,transverse: u}=ResponsiveApproach.tamping(aimed)
  true=norm(sub(normal,n)) < 1.0e-9
  arrived=ResponsiveApproach.command(aimed,"arrive",%{"id"=>d["id"]})
  true=arrived.lock.id==d["id"]
  true=ResponsiveApproach.command(arrived,"return",%{}).yaw==aimed.yaw
  %{inside: true,parameter: depth}=ProjectioningManifold.incidence(d["points"],h.eye,n)
  true=abs(depth-4.6)<1.0e-9
  %{id: d["id"],yaw: yaw,phase: aimed.phase,arrival: arrived.phase,
    origin: h.eye,first: d["first"],threshold: d["threshold"],face: d["points"],
    basis: [u,[0,1,0],n],depth: depth,installed: d["installed"]}
end
turns=for c <- [fixture.first,fixture.paired,fixture.whole] do
  %{binding: b,turn: t}=SameMaterialSource.read(c)
  %{current: current}=AcquiredTail.read(c,"A")
  r=t["reciprocalSuccession"]
  a=AtRestStorybooking.cob(c,"A")
  back=AtRestStorybooking.cob(c,"B")
  true=a.turn==b.turn and a.phase==back.phase and a.tail==current.tail
  true=b.term==r["revision"] and b.material==r["material"] and b.file==Map.take(r["authoredMarks"]["source"]["descriptor"],~w(id revision))
  true=a.pin==r["pinning"] and a.head==r["headTail"]["head"]["projected"]["point"]
  ref=CollarRegistration.acquired(c["traversaling_purchase"]["turns"],t,"A")
  true=ref["openedAt"]==a.opening
  cup=ref["cupToCollar"]
  valve=ref["valve"]
  true=cup["inverseResidual"]<1.0e-9 and valve["roundTripResidual"]<1.0e-9
  true=is_nil(valve["matchedAttachment"])
  road=r["road"]
  frame=road["receivingFrame"]
  local=CardThreshold.chart(a.tail,frame["center"],frame["basis"])
  true=norm(sub(a.tail,CardThreshold.resolve(local,frame["center"],frame["basis"])))<1.0e-9
  %{a: a,b: back, tailLocal: local, receiver: Map.take(frame,~w(center basis)),
    road: road["path"],marks: b.reservation.extent,
    cap: HeldPurchase.signed_cap(SameMaterialSource.read(c),"A"), cup: cup,valve: valve}
end
body=TraversalingPurchase.medium()
pointed=fixture.observe.(fixture.ready,"point",%{"x"=>180,"y"=>250})
tilted=fixture.observe.(pointed,"tip-table",%{"delta"=>30})
draft=fixture.draft.(tilted,"THIRD · synthetic String",2)
pose=for c <- [fixture.ready,pointed,tilted,draft] do
  a=AtRestStorybooking.cob(c,"A")
  true=a.turn==2 and a.seventh==Enum.at(turns,1).a.seventh
  Map.take(a,[:turn,:following,:plane,:phase])
end
mount=for side <- ~w(A B), into: %{} do
  registered=SameMaterialGeometry.mount(fixture.paired,side)
  true=registered.collar.current==2 and registered.collar.opening==1
  {side, Map.take(registered,[:turn,:table,:quarter_controls,:seat,:xt,:bar,:collar,:mounted])}
end
stock=Map.new(Computatorium.native_world()["stock"],fn {key,v}->{key,v["bounds"]} end)
IO.puts(Jason.encode!(%{mount: mount,stock: stock,chart: CardRelationings.source()["chart"],turns: turns,doors: doors,eye: h.eye,light: h.light,pose: pose,
  sacral: body["sacral"],hips: body["hips"],tableCamera: body["tongue"]["cup"]["centers"]["camera"]}))
`
const raw=execFileSync("mix",["run","--no-start","-e",source],{encoding:"utf8"})
const data=JSON.parse(raw.trim().split("\n").at(-1))

const eps = 1e-9
const sub=(p,q)=>p.map((v,i)=>v-q[i])
const add=(p,q)=>p.map((v,i)=>v+q[i])
const scale=(p,k)=>p.map(v=>v*k)
const dot=(p,q)=>p.reduce((s,v,i)=>s+v*q[i],0)
const cross=([a,b,c],[x,y,z])=>[b*z-c*y,c*x-a*z,a*y-b*x]
const norm=p=>Math.hypot(...p)
const unit=p=>scale(p,1/norm(p))
const at=([p,q],k)=>add(p,scale(sub(q,p),k))
const project=(p,basis)=>basis.map(axis=>dot(axis,p))
const lift=(p,basis)=>basis.reduce((s,v,i)=>add(s,scale(v,p[i])),[0,0,0])
const dist=(p,q)=>norm(sub(p,q))
const chart=data.chart
const B=p=>add(chart.table,lift(sub(p,chart.native),chart.basis))
const A=q=>add(chart.native,project(sub(q,chart.table),chart.basis))
const frame=([a,b,,d])=>[sub(b,a),sub(d,a),unit(cross(sub(b,a),sub(d,a)))]
const path=(points)=>points.map((p,i)=>[p,points[(i+1)%points.length]])
function finite(line,face) {
  const [u,v,n]=frame(face)
  const [p,q]=line.map(x=>sub(x,face[0]))
  const signed=[dot(n,p),dot(n,q)]
  const uv=[p,q].map(x=>[dot(x,u)/dot(u,u),dot(x,v)/dot(v,v)])
  const slope=signed[1]-signed[0]
  if(Math.abs(slope)<eps) return {signed,uv,kind:Math.abs(signed[0])<eps?"coplanar":"parallel"}
  const t=-signed[0]/slope, hit=at(uv,t)
  const inside=[t,...hit].every(x=>x>=-eps && x<=1+eps)
  return {signed,uv,t,hit,kind:inside?"section":"outside"}
}

// Interval on an ordered finite line seen through a bounded rectangle.
// Four side halfspaces through the Eye and a fifth beyond the rectangle.
// No field of view, thickness, opacity or camera mount is inferred.
function through(line,eye,face) {
  const corners=face.map(p=>sub(p,eye))
  const center=at([corners[0],corners[2]],0.5)
  const sides=path(corners).map(([p,q])=>unit(cross(p,q)))
  const n=frame(face)[2]
  if(Math.abs(dot(n,center))<eps) return {kind:"edge on"}
  let lo=0,hi=1
  for(const axis of [...sides,n]){
    const sign=Math.sign(dot(axis,center))
    const d=line.map(x=>sign*dot(axis,sub(x,axis===n?face[0]:eye)))
    if(Math.max(...d)<-eps) return null
    if(Math.min(...d)>=-eps) continue
    const cut=Math.max(0,Math.min(1,d[0]/(d[0]-d[1])))
    if(d[0]<0) lo=Math.max(lo,cut)
    else hi=Math.min(hi,cut)
    if(lo>hi+eps) return null
  }
  return [lo,hi]
}

// Point on the sight segment is E+s(P-E)+u(Q-P), u=s*t.
// Clip this triangle in (s,u) by each native box. An extremum of
// the line fraction u/s on a clipped convex polygon is at a vertex.
function shadow([p,q],origin,[low,high]){
  let polygon=[[eps,0],[1-eps,0],[1-eps,1-eps],[eps,eps]]
  for(let k=0;k<3;k++) for(const side of [1,-1]){
    const margin=([s,u])=>side*(origin[k]+s*(p[k]-origin[k])+u*(q[k]-p[k])-
      (side===1?low[k]:high[k]))
    polygon=path(polygon).flatMap(([v,w])=>{
      const a=margin(v),b=margin(w),out=a>=0?[v]:[]
      if((a>=0)!==(b>=0))out.push(at([v,w],a/(a-b)))
      return out
    })
    if(!polygon.length)return null
  }
  const values=polygon.map(([s,u])=>u/s)
  return [Math.min(...values),Math.max(...values)]
}
function blocked(line,origin) {
  return Object.entries(data.stock).flatMap(([id,bounds])=>{
    const interval=shadow(line,origin,bounds)
    return interval?[{id,interval}]:[]
  })
}
const sample=[[0,0,2],[2,0,2]]
const check=shadow(sample,[0,0,0],[[.25,-1,1],[.5,1,1]])
assert.ok(dist(check,[.25,.5])<eps)
assert.equal(shadow(sample,[0,0,0],[[.25,-1,3],[.5,1,4]]),null)

const {turns,doors,eye,light,pose}=data
for(const mount of Object.values(data.mount)){
  assert.equal(mount.turn,2)
  assert.deepEqual(mount.table.widths,[0.01,0.01])
  assert.equal(mount.table.placement,"unregistered_tip_patch")
  assert.equal(mount.mounted,null)
  const c=mount.quarter_controls.reservation_control
  assert.ok(Math.abs(Math.max(...c.corner_errors)-0.115497606)<eps)
  assert.ok(c.inverse<eps)
  assert.equal(mount.seat.actual_transmission,null)
}
assert.equal(new Set(doors.map(d=>d.id)).size,8)
assert.deepEqual(turns.map(t=>t.a.opening),[1,1,3])
assert.deepEqual(turns[0].a.seventh,turns[1].a.seventh)
assert.deepEqual(turns[0].a.tail,turns[1].a.pin)
assert.deepEqual(turns[1].a.tail,turns[2].a.pin)
assert.equal(pose[0].following.tip,null)
assert.equal(pose[2].following.degrees,30)
assert.notDeepEqual(pose[1].following.table,pose[2].following.table)
assert.deepEqual(pose[2],pose[3])
for(const item of turns) {
  const {a,b,cup,cap,road,valve}=item
  assert.deepEqual(road.at(-1),a.tail)
  const inverse=(p)=>add(cup.cup,lift(project(sub(p,cup.collar),cup.collarBasis),cup.cupBasis))
  const forward=(p)=>add(cup.collar,lift(project(sub(p,cup.cup),cup.cupBasis),cup.collarBasis))
  const offset=(points,other)=>points.map((p,i)=>dist(p,other[i]))
  const reverse=cup.transported.map(inverse)
  const restored=reverse.map(forward)
  const errors=offset(reverse,cup.purchases).concat(offset(restored,cup.transported))
  assert.ok(Math.max(...errors)<eps)
  assert.ok(Math.max(...offset(reverse,cup.purchases.toReversed()))>eps)
  const span=road.slice(1).map((p,i)=>[road[i],p])
  const sections=face=>span.map(line=>finite(line,face))
  item.inspection={reverse,restored,errors,sourceToCollar:offset(cap,cup.transported),
    valve:sections(valve.section),receiving:sections(cup.transported),
    capToValve:path(cap).map(line=>finite(line,valve.section))}
  for(const key of ["reference","seventh","xt_to_xt","xt_toward_yt","yt_toward_yt"]) {
    assert.ok(Math.max(...offset(a[key].map(B),b[key]))<eps)
  }
  assert.equal(valve.matchedAttachment,null)
  assert.equal(a.release,null)
}

// TURN 2. Six endpoint pairs, no numbering of Cameras by circuit edge.
const {a,b}=turns[1]
const pairs=[[0,1],[1,2],[2,3],[3,0],[0,2],[3,1]]
function read(key,door,ij) {
  const face=a[key], line=ij.map(i=>face[i])
  const [p,q]=line, delta=sub(q,p)
  const {origin,basis}=door
  const local=line.map(v=>project(sub(v,origin),basis))
  const vector=project(delta,basis)
  const inverse=Math.max(...local.map((x,i)=>dist(add(origin,lift(x,basis)),line[i])),
    dist(lift(vector,basis),delta),dist(sub(local[1],local[0]),vector),
    ...ij.map(i=>dist(A(b[key][i]),face[i])))
  assert.ok(inverse<eps)
  const normal=frame(face)[2]
  const winding=dot(normal,basis[2])
  const other=key==="reference"?a.seventh:a.reference
  const length=norm(delta)
  assert.ok(Math.abs(length-(Math.abs(ij[1]-ij[0])===2?4*Math.SQRT2:4))<eps)
  const hit=finite(line,door.face)
  const reverse=finite([q,p],door.face)
  assert.equal(hit.kind,reverse.kind)
  if(hit.kind==="section"){
    assert.ok(Math.abs(hit.t+reverse.t-1)<eps)
    assert.ok(dist(hit.hit,reverse.hit)<eps)
    assert.ok(dist(at(line,hit.t),at([q,p],reverse.t))<eps)
    hit.point=at(line,hit.t)
    hit.reverse=reverse.t
  }
  return {local,vector,inverse,length,winding,door:hit,stock:blocked(line,origin),
    otherFace:finite(line,other),throughDoor:through(line,origin,door.face),
    throughOther:through(line,origin,other),lightThroughOther:through(line,light,other)}
}
const rows=doors.flatMap(d=>pairs.map(ij=>({id:d.id,ij,
  screen:read("reference",d,ij),seventh:read("seventh",d,ij)})))
assert.equal(rows.length,48)
assert.equal(finite([eye,doors[0].threshold],doors[0].face).kind,"outside")
assert.equal(finite([eye,add(eye,scale(doors[0].basis[2],5))],doors[0].face).kind,"section")
const sections=rows.filter(r=>r.seventh.door.kind==="section")
assert.deepEqual(sections.map(r=>[r.id,...r.ij]),[["ROOMING/01",0,2]])
assert.equal(rows.filter(r=>r.screen.door.kind==="section").length,0)
if (!process.argv.includes("--plate")) console.log(JSON.stringify({...data,rows},null,2))
if (process.argv.includes("--plate")) {
  // Two projections of exactly the same ordered segments.
  const section=sections[0].seventh.door
  const paper="#fcfaf6",ink="#142b41",blue="#006594",amber="#a7400a",muted="#566376"
  const out=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1040 610" role="img"><title>VIEW A · SEVENTH crossing ROOMING/01 at retained TURN 2</title>',
    '<rect width="1040" height="610" fill="'+paper+'"/><g font-family="system-ui, sans-serif" fill="'+ink+'">']
  function text(x,y,str,size=15,fill=ink,w=400){
    out.push(`<text x="${x}" y="${y}" font-size="${size}" font-weight="${w}" fill="${fill}">${str}</text>`)
  }
  function line(points,color,width=2,dash="none"){
    out.push(`<polyline points="${points.map(p=>p.join(",")).join(" ")}" fill="none" stroke="${color}" stroke-width="${width}" stroke-dasharray="${dash}"/>`)
  }
  const dotAt=([x,y])=>out.push(`<circle cx="${x}" cy="${y}" r="6" fill="${amber}" stroke="${paper}" stroke-width="2"/>`)
  text(38,39,"GOBBS     /     VIEW A     /     TURN 2     /     ROOMING 01",14,muted,700)
  text(38,82,"One finite crossing on the carried SEVENTH",31,ink,700)
  text(38,114,"Six ordered lines per surface under each of eight bearings. The native Eye and the Table Camera remain separate.",16)
  text(38,163,"01    Depth and height from the Eye",19,ink,650)
  text(637,163,"02    The finite Door",19,ink,650)
  const side=([,y,z])=>[73+z*82,342-y*72]
  const front=([u,v])=>[726+u*121,497-v*295]
  for(const h of [-2,-1,0,1,2]){
    line([side([0,h,0]),side([0,h,6])],"#d8dce0",1)
    text(39,347-h*72,(h>0?"+":"")+h,13,muted)
  }
  for(let z=0;z<=6;z++)text(69+z*82,511,String(z),13,muted)
  line([side([0,-2,4.6]),side([0,2,4.6])],muted,2,"4 5")
  for (const record of rows.slice(0,6)) {
    const diagonal=Math.abs(record.ij[0]-record.ij[1])===2
    for (const [key,color] of [["screen",blue],["seventh",amber]]) {
      line(record[key].local.map(side),color,diagonal?1.8:3,diagonal?"6 5":"none")
    }
  }
  dotAt(side(at(sections[0].seventh.local,section.t)))
  line([[726,497],[847,497],[847,202],[726,202],[726,497]],ink,3)
  const [u,v]=section.hit
  line([front([0,v]),front([u,v]),front([u,0])],muted,1.5,"4 4")
  dotAt(front([u,v]))
  text(860,342,"u = "+u.toFixed(5),15,amber,650)
  text(860,364,"v = "+v.toFixed(5),15,amber,650)
  text(725,521,"0.84 × 2.05",14,muted)
  text(637,215,"+2.05",13,muted)
  text(642,498,"Floor",13,muted)
  text(39,551,"Screen",16,blue,700)
  text(121,551,"SEVENTH",16,amber,700)
  text(236,551,"Door plane at 4.6    •    Dashed diagonals",15,muted)
  text(38,585,"Depth overlaps alone do not establish contact. Only corner 0 → 2 passes the finite Door test. Mounting remains held.",16,ink)
  console.log(out.join("\n")+"</g></svg>")
}
