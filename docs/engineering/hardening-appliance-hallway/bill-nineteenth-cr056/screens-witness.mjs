import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {readFileSync} from "node:fs"

const build = "ae624c253d422648f35742d084031c4caff70b2b"
const hall = "docs/engineering/hardening-appliance-hallway"
const arch = "lib/public_situation_machine_turn_zero/architecture/"
const sources = {
  commissioning: ["697feee36445d78ad47d96c85437d34b6e15f10e", hall + "/conjoined-regarding.md"],
  served: ["275768d9cbbf434e0e6c6100f3356a07626a8e2a", hall + "/gobbs-cr053-continuing-undertaking/verification.json"],
  chronological: ["544e66f0faafae9a8a27d0d4b9c6965b0709c033", hall + "/bill-eighteenth-geometry-stabilization/evidence.json"],
  twoScreens: ["6167f51d339917d943bf7f4957f1006118cec5b9", hall + "/bill-eighteenth-yellow-deconfliction/second-xt-correspondencing.json"],
  groundward: ["a7606b92d1715c720ce7d2bb33d630ee0df04de1", hall + "/gobbs-groundward-upstanding/plate.json"],
  prior: ["71dc360e4eb3420fc98b4d54c4fa9405c55ba3e3", hall + "/bill-nineteenth-cr054/undertaking-witness.json"],
  purchases: ["8bdf283b603b51015daf4bdc0f449924dfbb0239", hall + "/bill-nineteenth-cr043/purchasing-witness.json"],
  weaving: [build, arch + "groundward_upstanding.ex"],
  harbor: [build, arch + "harbor_mouthing.ex"],
  cards: [build, arch + "at_rest_docenting.ex"],
  appliance: [build, "lib/public_situation_machine_turn_zero_web/live/at_rest_live.ex"]
}
const read = ([sha,path]) => execFileSync("git",["show",sha+":"+path],{encoding:"utf8",maxBuffer:4*1024*1024})
const data = entry => JSON.parse(read(entry))
const near = (a,b) => assert.ok(Math.abs(a-b)<1e-9,`${a} vs ${b}`)
const mapPoint = ([x,y,z]) => [x+3,z+5.02,.4-y]
const mapBack = ([x,y,z]) => [x-3,.4-z,y-5.02]
const dot = (a,b) => a.reduce((sum,value,i) => sum+value*b[i],0)
const minus = (a,b) => a.map((value,i) => value-b[i])

const probe = String.raw`
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestHarbor, AtRestScene, BoundedStageOne, CardMotor, CardRelationings, Computatorium,
  ConjointZero, GroundwardUpstanding, HarborMouthing, HelicalNext, NinthPerch,
  ProjectioningLaw, SituatedCamera, TransverseRegarding, TraversalingPurchase
}
cards = CardMotor.initial()
sources = Map.new(AtRestScene.read().things, &{&1.id,&1})
phase = BoundedStageOne.phase_registration(sources)
perch = NinthPerch.read()
medium = TraversalingPurchase.medium()
half = for chart <- ["A","B"], into: %{} do
  plate = GroundwardUpstanding.plate(chart)
  {chart,plate.prepared_step}
end
paired = ConjointZero.regard(medium,HelicalNext.reference(),perch,%{folder: %{"id"=>"personal"}},nil,"A").paired_extent
folds = for station <- -5..5 do
  angle = station * 9
  reference = Computatorium.reference()
  signs = for chart <- ["A","B"], into: %{} do
    fold = TransverseRegarding.elected_incidence(reference,station,angle,[],chart)["nativeFold"]
    {chart,fold}
  end
  %{station: station, degrees: angle, charts: signs}
end
harbor = ProjectioningLaw.harbor_mouthing(AtRestHarbor.read(sources),phase,cards)
tamp = SituatedCamera.tamping_reference(cards,sources,"personal")
{:ok,"tamp"} = SituatedCamera.tamping_step(tamp,"square","away")
{:ok,"square"} = SituatedCamera.tamping_step(tamp,"tamp","toward")
{:error,_} = SituatedCamera.tamping_step(tamp,"tamp","away")
tamp_charts = for chart <- ["A","B"], into: %{} do
  comparison = SituatedCamera.tamping_comparison(tamp,"tamp",chart)
  {chart,Map.take(comparison,[:source,:center,:held_here,:interval,:axis,:inverse_residual,:joint])}
end
initial = for chart <- ["A","B"], into: %{} do
  {chart,HarborMouthing.read(cards,chart)}
end
IO.puts(Jason.encode!(%{
  halves: half, closed: %{eye: phase.closed_eye, light: phase.closed_light, panMargin: phase.margin},
  openReference: %{optics: perch.optics, eighthReference: perch.eighth_reference, paired: paired},
  folds: folds,tamping: tamp_charts, harbor: %{initial: initial, charts: harbor.charts}
}))
`

if (process.argv[2] === "--native") {
  const cwd = process.argv[3]
  assert.equal(execFileSync("git",["rev-parse","HEAD"],{cwd,encoding:"utf8"}).trim(),build)
  const out = execFileSync("mix",["run","--no-start","--no-compile","-e",probe],
    {cwd,encoding:"utf8",env:{...process.env,MIX_ENV:"test"},maxBuffer:4*1024*1024})
  process.stdout.write(out.trim().split("\n").at(-1)+"\n")
  process.exit(0)
}

const input = JSON.parse(readFileSync(process.argv[2] ?? new URL("./screens-witness.json",import.meta.url)))
const native = input.native ?? input
const chronology = data(sources.chronological)
const receipts = chronology.receiptSummary
const [first,next] = receipts
const prior = data(sources.prior)
const purchases = data(sources.purchases).operativeCustody
const served = data(sources.served)
assert.equal(served.build,build)
assert.deepEqual(served.isolated.turns,[1,2])
assert.equal(first.turn,1)
assert.equal(next.turn,2)
assert.deepEqual(first.authoredFile,next.authoredFile)
assert.deepEqual(first.terminal,next.predecessor.tail)
assert.deepEqual(receipts.map(row => row.compiledMarks.count),[23,50])
assert.ok(receipts.every(row => row.compiledMarks.markDerivedExtent === null && row.compiledMarks.extentPerMark === null))
assert.deepEqual(receipts.map(row => row.road.registration),purchases.map(row => row.chaining.road.registration))
assert.deepEqual(purchases[0].result,purchases[1].preceding)
assert.equal(purchases[0].stringing.extent,1.5)
assert.notEqual(purchases[0].term,purchases[1].term)
assert.deepEqual(purchases[0].letter.sourceInterval,purchases[1].letter.sourceInterval)
near(chronology.incidence.A.uv[0],.5)
near(chronology.incidence.A.uv[1],.5)
near(chronology.incidence.B.uv[0],.5)
near(chronology.incidence.B.uv[1],.5)
assert.equal(chronology.incidence.nativeGlassControl.finiteHit,false)
assert.match(read(sources.weaving),/"fittedSegmentPinning" => nil/)
assert.match(read(sources.weaving),/exact_file_wall_crossing: nil/)
assert.match(read(sources.harbor),/"receipt" => nil/)
assert.match(read(sources.harbor),/def filed_appointment\(cards, entry\)/)
assert.match(read(sources.cards),/def sounding\(cards, source/)
assert.match(read(sources.appliance),/at-rest-groundward-plate/)
assert.match(read(sources.appliance),/at-rest-docenting-sounding/)
assert.equal(native.harbor.initial.A.appointment,null)
assert.equal(native.harbor.initial.B.appointment,null)
near(native.harbor.initial.A.eighthPhase,-45)
near(native.closed.panMargin,-.15)
for (const chart of ["a","b"]) {
  assert.equal(native.closed.eye[chart].hit.inside,true)
  assert.equal(native.closed.light[chart].hit.inside,false)
}
for (const chart of ["A","B"]) {
  const half = native.halves[chart]
  assert.deepEqual(half.order.map(item=>item.id),["half-here","half-across"])
  near(half.developed,1)
  near(half.chord,Math.sqrt(.5))
  assert.equal(native.harbor.charts[chart].regarding.available,true)
  assert.equal(native.harbor.charts[chart].passage.standing,"REFUSED")
  assert.equal(native.harbor.charts[chart].passage.opened_polygon,null)
  for (const pose of native.folds) {
    const measured = pose.charts[chart]
    assert.equal(measured.distinctContacts,1)
    const second = measured.closestSubsequentQuarterSegment
    assert.equal(second.address,"/seam/halfSections/0/path/1→2")
    near(second.residual,.087942731381)
  }
}
assert.deepEqual(native.folds.map(row=>row.station),[-5,-4,-3,-2,-1,0,1,2,3,4,5])
for (const pose of native.folds) {
  const comparison = pose.charts.A.contacts[0].point
  mapPoint(comparison).forEach((n,i)=>near(n,pose.charts.B.contacts[0].point[i]))
  mapBack(pose.charts.B.contacts[0].point).forEach((n,i)=>near(n,comparison[i]))
}
const openLight = native.openReference.optics.aimed_light
assert.deepEqual(openLight.hits.map(row=>row.parameter),[0,.048,1])
assert.ok(openLight.through && openLight.hits.every(row=>row.inside))
assert.equal(native.openReference.paired.stations.length,17)
assert.equal(native.openReference.paired.mounted_lanterning,null)
assert.ok(native.openReference.paired.max_rate_residual<1e-9)
const sacral = [3,1.10,-3.175]
const light = [3,3.63,-1]
const target = native.openReference.eighthReference
const direction = minus(target,light)
const fromLight = minus(sacral,light)
const staticClosestParameter = dot(direction,fromLight)/dot(direction,direction)
assert.ok(staticClosestParameter<0)
process.stdout.write(JSON.stringify({
  sources, build,tree:served.tree,native,
  continuity:{
    chronology:receipts, custody:purchases, incidence:chronology.incidence,
    sacral:{A:sacral,B:mapPoint(sacral)}, staticLightToEighthClosestParameter:staticClosestParameter,
    staticScope:"unchanging Groundward landmarks and one aimed comparison; no successive-TURN Light/sacral or B viewer receipt",
    signedHandComparison:prior.material.signedHandComparison,
    supportedMountedSecondContact:null, committedBViewerOwnRay:null,fittedSegmentPinning:null
  },
  separateMaterialRefusals:{
    lowerThree:prior.material.lowerThreeHistoricalOccupation,
    table:prior.material.historicalTableConcentricClearance,
    horn:prior.material.hornTrial,
    valve:prior.material.historicalValve,
    cloth:prior.material.cloth,
    cup:prior.material.cupAndHornReference
  }
},null,2)+"\n")
