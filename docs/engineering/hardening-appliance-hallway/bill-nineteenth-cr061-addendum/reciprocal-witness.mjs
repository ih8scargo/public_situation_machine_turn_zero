import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {readFileSync} from "node:fs"

const build = "75915387af094232b916e28fae5b8c40c0a9d650"
const hall = "docs/engineering/hardening-appliance-hallway"
const base = "lib/public_situation_machine_turn_zero/architecture"
const sources = {
  addendum: ["a201e9bdffa9e75c85c27e75852da65a81eb7338",hall + "/conjoined-regarding.md"],
  served: ["6475a4418e35d2d4d47b1f927f42b5e2ada944f7",hall + "/gobbs-cr059-harbor-conditioning/verification.json"],
  earline: ["2e23cffa4e59589e5e10ce4e120af737c0428362","docs/architecture/inspectioning/earline-cr060/evidence.json"],
  m07: ["4239eb7ab350f246c68757b7e92d20fa59e62211","giraffe/GIRAFFE-M01-M18-ADJUDICATIONS.md"],
  earlier: ["4239eb7ab350f246c68757b7e92d20fa59e62211",hall + "/bill-nineteenth-cr056/screens-witness.json"],
  roll: ["6167f51d339917d943bf7f4957f1006118cec5b9",hall + "/bill-eighteenth-yellow-deconfliction/second-xt-correspondencing.json"],
  localHelmet: [build,"assets/js/workshop/regarding.js"],
  nativeRead: [build,base + "/outing_projection.ex"],
  nativeSeat: [build,base + "/embodied_regarding.ex"],
  stage: [build,base + "/bounded_stage_one.ex"],
  needle: [build,base + "/needle_mixing_regarding.ex"]
}
const read = ([sha,path]) => execFileSync("git",["show",sha+":"+path],{encoding:"utf8",maxBuffer:4*1024*1024})
const data = source => JSON.parse(read(source))
const near = (a,b) => assert.ok(Math.abs(a-b)<1e-9,`${a} vs ${b}`)
const plus = (a,b) => a.map((x,i)=>x+b[i])
const minus = (a,b) => a.map((x,i)=>x-b[i])
const dot = (a,b) => a.reduce((sum,x,i)=>sum+x*b[i],0)
const scale = (v,k) => v.map(x=>x*k)
const cross = ([a,b,c],[d,e,f]) => [b*f-c*e,c*d-a*f,a*e-b*d]
const norm = v => Math.hypot(...v)
const unit = v => scale(v,1/norm(v))
const pointB = ([x,y,z]) => [x+3,z+5.02,.4-y]
const vectorB = ([x,y,z]) => [x,z,-y]
const vectorsNear = (a,b) => a.forEach((value,i)=>near(value,b[i]))
const rotate = (v,axis,degrees) => {
  const angle = degrees*Math.PI/180
  return plus(plus(scale(v,Math.cos(angle)),scale(cross(axis,v),Math.sin(angle))),
    scale(axis,dot(axis,v)*(1-Math.cos(angle))))
}

const elixir = String.raw`
alias PublicSituationMachineTurnZero.Architecture.{
  ApplianceShell, AtRestScene, BoundedStageOne, CardMotor, CardRelationings, ClaspedSections,
  ConjointZero, EmbodiedRegarding, FurnishingSurface, NeedleMixingRegarding, OutingProjection, RibbonSection
}
scene = AtRestScene.read()
stock = BoundedStageOne.registration("CR-061", ApplianceShell.read(scene), Map.new(scene.things,&{&1.id,&1}))
select_body = fn face ->
  EmbodiedRegarding.read(0,"monitorPlane",nil,face)
  |> Map.take(~w(face axis seat sacral hips eye sacralRay light))
end
body = %{a: select_body.("A"), b: select_body.("B")}
pan = %{a: ConjointZero.seat_pan("A"), b: ConjointZero.seat_pan("B")}
needle = for chart <- ["A","B"], into: %{} do
  source = NeedleMixingRegarding.read(CardMotor.initial(),chart)
  {chart,source.bar.terminal}
end

road = CardMotor.initial() |> FurnishingSurface.ordinary_proposal() |> FurnishingSurface.road_registration()
section = RibbonSection.section(road)["native"]
[x,y,z] = CardRelationings.point(section["from"]["origin"],"B")
frame = %{"source"=>"synthetic/common/chart/CR-061", "eye"=>[x,y+2,z],
  "basis"=>[[-1,0,0],[0,0,-1],[0,-1,0]],"occluders"=>[]}
file = %{"holding"=>"origin","turn"=>1,"reference"=>"synthetic/file/1","material"=>"synthetic/piece/1"}
receipt = %{"turn"=>1,"material"=>"synthetic/piece/1","revision"=>"synthetic/revision/1","road"=>road}
grant = %{"origin"=>"origin","audience"=>"receiver","reference"=>"synthetic/file/1",
  "revision"=>"synthetic/revision/1","comparison"=>frame}
{:ok, first} = OutingProjection.read(file,receipt,grant,"receiver","A",0)
{:ok, regard} = OutingProjection.read(file,receipt,grant,"receiver","A",24)
{:ok, returned} = OutingProjection.read(file,receipt,grant,"receiver","A",0)
true = first == returned
pane = [[x-10,y+1,z-10],[x+10,y+1,z-10],[x+10,y+1,z+10],[x-10,y+1,z+10]]
{:ok,blocked} = OutingProjection.read(file,receipt,put_in(grant,["comparison","occluders"],[pane]),"receiver","A",0)
{:error, foreign} = OutingProjection.read(file,receipt,grant,"stranger","A",0)
{:error, missing} = OutingProjection.read(file,receipt,Map.delete(grant,"comparison"),"receiver","A",0)
{:error, stale} = OutingProjection.read(file,receipt,%{grant | "revision"=>"stale"},"receiver","A",0)
details = fn r -> Map.take(r,~w(file revision identity receiverFrame points receipt)) end
IO.puts(Jason.encode!(%{
  body: body, pan: pan, needle: needle, stage: Map.take(stock.wedging,[:source,:prepared,:regarding_degrees,:projection_degrees,:swap_residual,:hold]),
  receiver: %{initial: details.(first), changedRegarding: details.(regard), exactReturn: first == returned,
    obstructed: Enum.count(blocked["points"],& &1["occluded"]),
    visibleThroughObstruction: Enum.count(blocked["points"],& &1["visible"]),
    refusals: %{foreign: foreign, missing: missing, stale: stale}}
}))
`
if (process.argv[2] === "--native") {
  const cwd = process.argv[3]
  assert.equal(execFileSync("git",["rev-parse","HEAD"],{cwd,encoding:"utf8"}).trim(),build)
  const out = execFileSync("mix",["run","--no-start","--no-compile","-e",elixir],
    {cwd,encoding:"utf8",env:{...process.env,MIX_ENV:"test"},maxBuffer:4*1024*1024})
  process.stdout.write(out.trim().split("\n").at(-1)+"\n")
  process.exit(0)
}

const archive = JSON.parse(readFileSync(process.argv[2] ?? new URL("./reciprocal-witness.json",import.meta.url)))
const native = archive.native ?? archive
const served = data(sources.served)
assert.equal(served.build,build)
assert.deepEqual([native.stage.regarding_degrees,native.stage.projection_degrees,native.stage.swap_residual],[180,135,45])
assert.match(read(sources.m07),/ONE AFFORDMENTING FAMILY/)
assert.match(read(sources.m07),/exact full formal inscription remains YELLOW/)
assert.match(read(sources.addendum),/SIDE-SIDE POCKETING/)
assert.match(read(sources.nativeRead),/receipt" => nil/)
const {body,pan,receiver,needle} = native
assert.equal(needle.A.over_across.degrees,135)
assert.equal(needle.A.angular_interchange,"refused")
vectorsNear(vectorB(needle.A.over_across.bearing),needle.B.over_across.bearing)
near(Math.acos(dot([1,0,0],needle.A.over_across.bearing))*180/Math.PI,135)
assert.equal(needle.A.roll.degrees,180)
vectorsNear(needle.A.roll.start[2],needle.A.roll.toward[2])
vectorsNear(pointB(body.a.eye.origin),body.b.eye.origin)
vectorsNear(vectorB(body.a.eye.direction),body.b.eye.direction)
vectorsNear(pointB(body.a.sacral),body.b.sacral)
assert.equal(pan.a.mounted_opening,null)
assert.equal(pan.b.material_release,null)
assert.deepEqual(receiver.initial.file,receiver.changedRegarding.file)
assert.equal(receiver.initial.receipt,null)
assert.equal(receiver.changedRegarding.receipt,null)
assert.equal(receiver.exactReturn,true)
assert.ok(receiver.initial.points.some(row=>row.visible))
assert.ok(receiver.obstructed>0)
assert.equal(receiver.visibleThroughObstruction,0)
for (const [i,row] of receiver.initial.points.entries()) {
  assert.deepEqual(row.origin,receiver.changedRegarding.points[i].origin)
  assert.ok(row.inverseResidual<1e-9 && receiver.changedRegarding.points[i].inverseResidual<1e-9)
}
assert.notDeepEqual(receiver.initial.points.map(row=>row.local),receiver.changedRegarding.points.map(row=>row.local))
assert.match(receiver.refusals.missing,/lack a registered common receiver/)

// Local PRETEND body in its own origin coordinates. The common placement is deliberately unset.
const origin = body.a.sacral
const comparisonAxis = unit(body.a.axis)
const relative = point => minus(point,origin)
const opposite = point => rotate(relative(point),comparisonAxis,180)
const eye = opposite(body.a.eye.origin)
const turnedDirection = rotate(body.a.eye.direction,comparisonAxis,180)
const panProfile = pan.a.closed_stock.face.map(opposite)
panProfile.forEach((point,i)=>{
  near(norm(minus(point,eye)),norm(minus(pan.a.closed_stock.face[i],body.a.eye.origin)))
  vectorsNear(rotate(point,comparisonAxis,-180),relative(pan.a.closed_stock.face[i]))
})
near(norm(eye),norm(relative(body.a.eye.origin)))
const localBody = {
  scope:"Synthetic opposite body in its own sacral-relative coordinates, using the source body axis as a local comparison ruler",
  sourceSacral:origin,receiverSacral:[0,0,0],axis:comparisonAxis,seat:opposite(body.a.seat),
  eye:{origin:eye,direction:turnedDirection},closedPan:panProfile,
  independentLightWorldBinding:null,receiverPoseInCommonFrame:null,tailToReceiverSection:null
}

const roll = data(sources.roll)
const [from,toward] = roll.axis_line
const tailAxis = unit(minus(toward,from))
const [u,,normal] = roll.comparison.source_face_basis
const hands = [90,-90].map(degrees=>{
  const offset = rotate(scale(u,.32),tailAxis,degrees)
  return {degrees,depth:dot(offset,normal),offsetA:offset,offsetB:vectorB(offset)}
})
near(hands[0].depth,-.32)
near(hands[1].depth,.32)
vectorsNear(rotate(u,tailAxis,180),scale(u,-1))
vectorsNear(rotate(rotate(u,tailAxis,180),tailAxis,-180),u)
vectorsNear(pointB(from),roll.tail.charts.B.point)
assert.deepEqual(from,roll.tail.point)
assert.match(roll.guards.duplicate_horn,/duplicate roll/)
assert.equal(roll.comparison.new_turn,false)

const helmet = await import("data:text/javascript;base64," + Buffer.from(read(sources.localHelmet)).toString("base64"))
const controls = new Map()
const control = id => {
  if (!controls.has(id)) controls.set(id,{hidden:true,disabled:false,textContent:"",
    setAttribute(){},querySelectorAll(){return []},replaceChildren(){}})
  return controls.get(id)
}
const viewport = {scrollLeft:14,scrollTop:9,previousElementSibling:{},
  scrollTo(...values){this.restored=values}}
const root = {dataset:{flatMaterial:"[]"},querySelector:control}
const draw = ()=>{}
const state = helmet.regardingPresentation(root,viewport,draw)
const model = {
  entities:{part:{vertices:[[0,-2,0],[0,2,0]]}},
  steeling:{stations:[{point:[0,0,0]}],reference_origin:[1,2,3],n_return:{point:[2,2,3]}}
}
assert.equal(state(model),null)
control("#gw-pretend-entry").onclick()
assert.equal(state(model).stand,0)
assert.match(control("#gw-entry-status").textContent,/before Groundward FROM-standing/)
for(let i=0;i<6;i++) control("#gw-elevator-up").onclick()
assert.equal(state(model).height,2)
control("#gw-flat-flip").onclick()
control("#gw-flat-flip").onclick()
assert.deepEqual(viewport.restored,[14,9])
assert.equal(state(model).stand,0)

const earlier = data(sources.earline)
assert.equal(earlier.cr059Candidate.executable,build)
const locks = data(sources.earlier).continuity
process.stdout.write(JSON.stringify({
  build,tree:served.tree,sources,native,
  helmet:{scope:"Exact local Workshop controller via synthetic DOM adapters",
    lowersToStandZero:true,heightBounded:true,flatReturnRetainsScrollAndZero:true},
  oppositeBody:localBody,
  acquiredOrientation:{axisLine:roll.axis_line,tail:roll.tail,head:roll.head,
    measuredOwnReference:roll.comparison.source_face_basis,
    hands,exactInverse:true,refusals:roll.guards,sourceComparisonScope:roll.witness_scope},
  chronologicalBoundary:{priorEye:locks.incidence,fitment:null,committedBViewerOwnRay:null,
    joinedHarborObservation:null,sideSidePocketing:"prospective"},
  authorityBoundary:{sealedCR059:served.conditioning,earlineCR060:earlier.cr059Candidate.authorityBoundary}
},null,2)+"\n")
