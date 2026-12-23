import assert from "node:assert/strict"
import {readFileSync} from "node:fs"
import {fitmentTreadmillStep} from "../../../../../assets/js/elementary_opening_fitment.js"

const json = path => JSON.parse(readFileSync(new URL(path, import.meta.url), "utf8"))
const atlas = json("./crosswalk.json")
const gallery = json("../cr175/evidence.json")
const prior = json("../cr176/evidence.json")
const road = json("./road-refusal.json")
const world = json("../../../../architecture/inspectioning/machine-atlas/source-world.json")
const pan = json("../../../../architecture/inspectioning/one-working-machine/fourteenth-geometry-authority.json").controls
const EPS = 1e-8
const near = (a,b) => Math.abs(a-b)<EPS
const add = (a,b) => a.map((x,i)=>x+b[i])
const sub = (a,b) => a.map((x,i)=>x-b[i])
const scale = (a,f) => a.map(x=>x*f)
const dot = (a,b) => a.reduce((n,x,i)=>n+x*b[i],0)
const norm = a => Math.hypot(...a)
const unit = a => scale(a,1/norm(a))
const cross = ([a,b,c],[d,e,f]) => [b*f-c*e,c*d-a*f,a*e-b*d]
const close = (a,b) => norm(sub(a,b))<EPS

const surfacing = {origin:[0,0,-3], length:6,width:4, across:[1,0,0],along:[0,0,1],third:[0,1,0],
  billboard:{origin:[0,0,1.25],u:[1,0,0],v:[0,1,0],normalTowardSeat:[0,0,-1]},
  unit:"EX-TENT", depthAuthority:"local PRETEND choice", materialDepth:null,
  eye:world.eye, seat:gallery.seat,camera:gallery.tableCamera,monitor:world.stock["cb:monitor"].bounds,
  fixedPost:world.fixed.post, horseStanchion:null}
assert.equal(dot(surfacing.third,surfacing.billboard.normalTowardSeat),0)
assert.ok(dot(sub(surfacing.eye,surfacing.billboard.origin),surfacing.billboard.normalTowardSeat)>0)

export function project(point) {
  const local=sub(point,surfacing.billboard.origin)
  return {uv:[local[0],local[1]],signedDepth:local[2]}
}
export function restore({uv,signedDepth}) {
  return Number.isFinite(signedDepth) ? add(surfacing.billboard.origin,[...uv,signedDepth]) : null
}
export function marks(depth) {
  assert.ok(Number.isFinite(depth) && depth>=0 && depth<=1)
  const at=(id,x,z,y=0)=>({id,point:add(surfacing.origin,[x,y,z])})
  const list=[at("HERE",0,0),at("OPPOSITE",6,4),at("NEAR MARK",3,.75,depth/2),
    at("FAR MARK",3,3.25,depth/2),at("THIRD MEASURE",3,.75,depth)]
  return list.map(mark=>({...mark,...project(mark.point)}))
}
export function measure(depth,from,toward) {
  const list=marks(depth)
  const a=list.find(m=>m.id===from),b=list.find(m=>m.id===toward)
  if(!a||!b) return null
  const d=sub(b.point,a.point)
  return {from,toward,across:d[0],up:d[1],out:d[2]}
}

const monitor = {source:"source-world.json#/stock/cb:monitor",bounds:surfacing.monitor,
  frontZ:surfacing.monitor[0][2],rearZ:surfacing.monitor[1][2],undersideY:surfacing.monitor[0][1]}
const bellows=prior.bellows.find(row=>row.angle===36)
assert.ok(near(bellows.obstruction.t,.797912844)&&bellows.sectionHit.t===1)
assert.equal(bellows.obstruction.id,"cb:monitor")

const fivePoint=gallery.cupping.purchasingFIVE
const fivePlane=gallery.cupping.purchasingPlane
const [p,q,,r]=fivePlane
const u=sub(q,p), v=sub(r,p), n=unit(cross(u,v))
const fiveOffset=sub(fivePoint,p)
const five={point:fivePoint,plane:fivePlane,uv:[dot(fiveOffset,u)/dot(u,u),dot(fiveOffset,v)/dot(v,v)],
  separation:dot(fiveOffset,n),finite:false,cupPoints:null,interveningProjection:null,qualifiedReceiver:null,
  preparedTwo:gallery.cupping.preparedTWO}
assert.ok(five.uv.every(x=>x>1) && Math.abs(Math.abs(five.separation)-2.773341)<1e-6)

const region=world.seventh.find(row=>row.id==="cb:EIGHT-region-7")
const stations=region.points.map((point,i)=>({station:region.stations[0]+i,chart:"A",point,source:region.id}))
assert.deepEqual(stations.map(s=>s.station),[24,25,26,27,28])
const walked=stations.slice(0,4)
const edges=walked.slice(1).map((p,i)=>({from:walked[i].station,to:p.station,signed:sub(p.point,walked[i].point)}))
const straightLength=edges.reduce((sum,e)=>sum+norm(e.signed),0)
assert.ok(near(straightLength,.764533695))
const controls=()=>{
  const settings={working:.9,maxSpeed:2.4},dt=1/120
  const course={length:straightLength,stations:[0,straightLength]}
  const forward={distance:0,reverse:false,velocity:0}
  const backward={distance:straightLength,reverse:true,velocity:0}
  const stopped={distance:straightLength,reverse:false,velocity:0}
  const a=fitmentTreadmillStep(forward,course,"working",dt,settings)
  const b=fitmentTreadmillStep(backward,course,"working",dt,settings)
  const c=fitmentTreadmillStep(stopped,course,"working",dt,settings)
  assert.ok(near(a.distance,.00003125)&&near(b.distance-straightLength,-.00003125))
  assert.equal(c.distance,stopped.distance)
  assert.equal(c.velocity,0)
  const station=road.nativeGaugeStation
  const allows=next=>["source","station","purpose","thing"].every(key=>station[key]===next[key])
  assert.equal(allows({...station,station:"substituted"}),false)
  return {directed:[a.distance,b.distance-backward.distance],samePositionScrub:{position:a.distance,effectiveTick:null},
    stopped:{displacement:c.distance-stopped.distance,velocity:c.velocity},substitutedReceiver:false,
    gaugeArrival:null,scope:"detached signed VII geometry and existing reducer; native /02 refused before issuing a ticket"}
}
const seven={stations,forward:walked,reverse:[...walked].reverse(),edges,
  reverseEdges:[...edges].reverse().map(e=>({from:e.to,to:e.from,signed:scale(e.signed,-1)})),
  straightLength,developed:1.3*Math.PI*3/16,pan:{station:pan.station,point:pan.panHit,margin:pan.panMargin,
    source:"fourteenth-geometry-authority.json#/controls"},controls:controls()}
assert.equal(seven.pan.station,24)
assert.equal(close(seven.pan.point,seven.forward[0].point),false)
assert.equal(seven.pan.margin,-.15)

const helical=atlas.helical.stations
const stationsAtSamePlan=[helical[0],helical[8]].map(s=>({index:s.index,point:s.point.regarded??s.point}))
assert.ok(near(stationsAtSamePlan[0].point[0],stationsAtSamePlan[1].point[0]) &&
  near(stationsAtSamePlan[0].point[2],stationsAtSamePlan[1].point[2]))
assert.ok(!near(stationsAtSamePlan[0].point[1],stationsAtSamePlan[1].point[1]))

const inspection="8d265cf0897d8212807779563a22966ca5375d84"
const received="f36a39f3d86299745d4bdeb7044bc01bfbc1d2c8"
const nativeReturn="6013332ed5144dd78393527532f4a4f411764567"
const human="5b261e35cacaa1d3acd0246893ec6283984d3cb3"
const cups={
  human:{
    from:"Human HERE",toward:"Gobbs HERE",cup:"Human Cup",preceding:"Human FROM DOWN UNDER",
    frame:"Human C-panel → Gobbs’s appointed Office",lines:[
      {label:"Furnished Particular",author:"Inspectioning-er Mobs",file:"inspectioning-er-mobs-cr176-one-junction-gobbs-furnishing-2026-12-23.md",revision:inspection,term:"CR-176 one-junction",mark:"/02 [0,0]",scope:"office furnishing"},
      {label:"Appointment",author:"Constitutioning Human",file:"conjoint-cr177-six-by-four-five-reciprocal-cups-2026-12-23.md",revision:human,term:"CR-177",mark:null,scope:"Human C-panel hand-delivery"},
      {label:"Receiving",author:"Gobbs",file:"cr176-junction-receiving.md",revision:received,term:"CR-176 one-junction",mark:"/02 [0,0]",scope:"engineering Receiving"}
    ]},
  gobbs:{
    from:"Gobbs HERE",toward:"Human HERE",cup:"Gobbs Cup",preceding:"Gobbs FROM DOWN UNDER",
    frame:"Gobbs's Hallway → Human C-panel",lines:[
      {label:"First refusal",author:"Gobbs",file:"cr176-junction/return.md",revision:nativeReturn,term:"CR-176 one-junction",mark:"/02 [0,0]",scope:"native readback at TURN 0"},
      {label:"Furnished Return",author:"Gobbs",file:"cr176-junction/evidence.json",revision:nativeReturn,term:"CR-176 one-junction",mark:"ten source-ordered Marks",scope:"public Correspondencing witness"}
    ]}}
const levels=["Blank","Intervening I","Intervening II","Open"]
export function disclosure(direction,grant,request,withdrawn=false) {
  const selected=cups[direction]
  if(!selected||![grant,request].every(n=>Number.isInteger(n)&&n>=0&&n<=3)) return null
  const effective=withdrawn?0:Math.min(grant,request)
  return {direction,grant,request,effective,withdrawn,from:selected.from,toward:selected.toward,
    cup:selected.cup,preceding:effective?selected.preceding:null,frame:effective>=2?selected.frame:null,
    lines:selected.lines.slice(0,effective),
    materialReceiver:null,currentTurn:null,receipt:null,debit:0}
}

const cardById=new Map(atlas.cards.map(c=>[c.id,c]))
export function cardLookup({id,chart,locality,ordinal}) {
  const card=cardById.get(id)
  if(!card||card.chart!==chart||card.occupying!==locality||card.ordinal!==ordinal) return null
  return card
}
const localities=[...Map.groupBy(atlas.cards,c=>c.occupying)].map(([id,rows])=>({id,
  cards:rows.map(r=>({id:r.id,ordinal:r.ordinal,chart:r.chart})),
  shared:rows.length>2?"shared subject across registered faces":"reciprocal subject",
  binding:"actual native subject reader; installed Projectioning Law receiver unbound"}))
localities.push(...atlas.sceneLocalities.map(scene=>({
  id:"Scene · "+scene.id, cards:[], shared:"scene address retained with its own source",
  binding:"No sourced Card assignment from the AT REST scene registration: "+JSON.stringify(scene.source??null)
})))
localities.push(...helical.map(s=>({id:"Helical · "+s.index,cards:[],
  shared:"helical reference and winding",binding:"No Card or OAG receiver assignment"})))
localities.push(...gallery.lattice.map(s=>({id:"Lanterning · "+s.address,cards:[],
  shared:"latent T/W comparison",binding:"No Card assignment or mounted emitter in the source"})))
localities.push(...["cb:EIGHT-region-7","Pan station 24","/02 Gauge arrival"].map(id=>({id,cards:[],
  shared:"no Card face assigned by source",binding:"separate native locality"})))
assert.equal(atlas.cards.length,20)
assert.equal(localities.flatMap(l=>l.cards).length,20)
assert.ok(atlas.cards.every(row=>cardLookup({id:row.id,chart:row.chart,locality:row.occupying,ordinal:row.ordinal})))

const twoDepths=marks(.5).slice(2,4)
assert.deepEqual(twoDepths[0].uv,twoDepths[1].uv)
assert.ok(twoDepths[0].signedDepth<twoDepths[1].signedDepth)
assert.ok(twoDepths.every(m=>close(m.point,restore(m))))
assert.equal(restore({uv:twoDepths[0].uv}),null)
assert.equal(road.before.turn,0)
assert.equal(road.after.turn,0)
assert.equal(road.fullStandingEqual,true)
export const station={
  id:"CR-177/PRETEND/1",surfacing,monitor,bellows,five,seven,levels,road:{...road,
    comparativeOpening:2,turn:road.after.turn,receipt:road.after.receipt,balance:road.after.isolatedExtent?.remaining??null},
  helix:{source:atlas.helical.source,points:helical.map(s=>({index:s.index,point:s.point.regarded??s.point})),
    samePlan:stationsAtSamePlan,gaugeArrival:atlas.helical.gauge_station_binding},
  gallery:gallery.plan,
  lattice:gallery.lattice.map(({address,pointA,anchorA,eye,light,evidencedLight})=>({address,pointA,anchorA,eye,light,evidencedLight})),
  cards:atlas.cards, localities, traversals:atlas.traversals, grid:atlas.chart,
  law:atlas.authoredLaw, lawGaps:atlas.requiredLawOperands,
  cupsOrigins:Object.fromEntries(Object.entries(cups).map(([id,v])=>[id,{from:v.from,toward:v.toward,cup:v.cup}]))
}
