import assert from 'node:assert/strict'
import {execFileSync} from 'node:child_process'
import {readFileSync} from 'node:fs'
import {createHash} from 'node:crypto'

const hall = 'docs/engineering/hardening-appliance-hallway'
const arch = 'lib/public_situation_machine_turn_zero/architecture'
const ground = 'lib/public_situation_machine_turn_zero/grounding'
const work = 'lib/public_situation_machine_turn_zero/workshop'
const web = 'lib/public_situation_machine_turn_zero_web'
const build = 'c45ed02bca452189866c92cdf5de8ef1c682e5a9'
const heldSeal = '07c6899336d7998bdf6517a26d9671b0b1e8a95b'
const commission = ['62515cd06503cfed7f23e8a132ae1b79984e6462', hall + '/conjoined-regarding.md']
const sources = {
  governance: commission,
  gobbsAuthority: ['294740802d19f359abce5d2a65c3f9d88f2429ae', commission[1]],
  earlineAuthority: ['3c02c4c5e476bf3e0f7dda1a00b85be94cc4b29c', commission[1]],
  gobbs44: [heldSeal, hall + '/gobbs-cr044-conjoint-receiving/verification.json'],
  gobbs47: ['cd5a317dfdc35275351eff4ee7e79fd44a1998ba', hall + '/gobbs-cr047-en-furnishing/verification.json'],
  earlineExact: ['b9c3216ec8bbf12f6d0ee33c236942d30b083e2d', 'docs/architecture/constitutional-invariants/rounds/earline-cr048-native-cr047/entry.json'],
  earline45: ['eb8d814655d2339f02ae0d433538a3b7f10de67d', 'docs/architecture/inspectioning/earline-cr045/concordance.md'],
  transverse: ['035e9a8e2a0c9d1a1a45be3dc3b221401f2464d8', hall + '/bill-nineteenth-cr046/transverse-witness.json'],
  purchase: ['8bdf283b603b51015daf4bdc0f449924dfbb0239', hall + '/bill-nineteenth-cr043/purchasing-witness.json'],
  former: ['9e2f7e4a9c45e0bd39c20de5a31bb16af4730793', hall + '/bill-nineteenth-cr040/fitment-witness.json'],
  profile: [build, ground + '/co_stewarding_profile.ex'],
  grounding: [build, ground + '.ex'],
  cabinet: [build, ground + '/cabinet.ex'],
  rail: [build, arch + '/rail_continuity.ex'],
  bearing: [build, arch + '/bearingings.ex'],
  card: [build, arch + '/encompassing_cards.ex'],
  nativeScene: [build, arch + '/at_rest_scene.ex'],
  nativeApp: [build, web + '/live/at_rest_live.ex'],
  room: [build, work + '/room_from_here.ex'],
  base: [build, work + '/room_toy_box.ex'],
  roomLive: [build, web + '/live/architecture_live.ex'],
  panel: [build, web + '/components/room_toy_box_panel.ex'],
  renderer: [build, 'assets/js/at-rest-aperture.js'],
  nativeDocenting: [build, 'assets/js/at-rest-docenting.js'],
  resources: [build, 'assets/package.json'],
  world: [build, 'docs/architecture/inspectioning/machine-atlas/source-world.json'],
  direction: [build, 'priv/grounding/twentieth/twentieth-c-relationings.json']
}

const read = ([ref,path]) => execFileSync('git',['show',ref+':'+path],{maxBuffer: 16*1024*1024})
const data = s => JSON.parse(read(s))
const near = (a,b) => assert.ok(Math.abs(a-b)<1e-10, `${a} vs ${b}`)
const src = (key, pattern) => assert.match(read(sources[key]).toString(), pattern)
const prior = data(sources.transverse)
const fitment = data(sources.purchase)
const older = data(sources.former)
const native = data(sources.gobbs44)
const stock = data(sources.direction)
assert.equal(native.build, build)
assert.match(native.verification.full, /590 tests, 0 failures, 1 skipped/)
assert.match(native.verification.javascript, /272/)
assert.equal(native.isolated.deviceReturn.exactCustody, true)
assert.equal(native.isolated.deviceReturn.exactDeviceReturn, true)
assert.equal(native.isolated.deviceReturn.supersededDesktopRefused, true)
assert.equal(native.isolated.deviceReturn.unauthenticatedRefused, true)
assert.deepEqual(native.isolated.turns, [1,2])
assert.equal(native.ordinary.length, 3)
for (const layout of native.ordinary) {
  assert.equal(new Set(layout.exercisedCards).size, 20)
  assert.equal(new Set(layout.visited).size, 9)
  assert.ok(layout.held && layout.oneAperture && layout.oneCOB && layout.exactProspectiveReturn)
}

const furnishing = data(sources.gobbs47)
assert.equal(furnishing.build, 'c928bbf1b8e8ee8af87ca58652fd21b3c5d85c71')
assert.equal(furnishing.ordinary.length, 3)
assert.deepEqual(furnishing.isolated.turns, [1,2])
assert.equal(furnishing.isolated.deviceReturn.exactDeviceReturn, true)
for (const layout of furnishing.ordinary) {
  assert.equal(layout.cardFacings, 20)
  assert.equal(new Set(layout.visited).size, 9)
  assert.ok(layout.held && layout.oneAperture && layout.oneCOB && layout.exactProspectiveReturn)
  const election = layout.furnishingWitness
  assert.ok(election.confirmed && election.declined && election.staleRefused)
  assert.ok(election.exactReturn && election.localPlacementCleared && election.partialAndSubtracted)
  assert.equal(election.azimuth, 40)
  assert.equal(election.privateFrames, 0)
  assert.equal(election.privateRequests, 0)
  assert.equal(election.ephemeris, 'unavailable')
}
src('profile', /def remember_regard\(entrance, \[scope, revision, sequence\]/)
src('grounding', /def ordinary_sweep\(owner, data, cards/)
src('cabinet', /No current verified File is appointed FOR this receiving Holding/)
src('rail', /zeroeth: Bearingings.zeroeth\(face\)/)
src('bearing', /dot\(cross\(from, toward\), axis\)/)
src('base', /Map.take\(state, \[:door, :pins, :travel, :projection\?\]\)/)
src('room', /OneCubicalDoorway.decorate\(s.doorway\)/)
src('roomLive', /retained_room: RTB.retained_room\(state, socket.assigns.retained_room\)/)
src('panel', /m = T.model\(assigns.state, assigns.retained_room\)/)
src('earline45', /36\.869 seconds across 25 completed render spans/)

const route = fitment.operativeCustody
assert.deepEqual(route[1].preceding, route[0].result)
assert.equal(route[0].stringing.appointment, route[1].stringing.appointment)
assert.notEqual(route[0].chaining.road.registration, route[1].chaining.road.registration)
for (const r of route) {
  assert.equal(r.stringing.extent, 1.5)
  assert.equal(r.stringing.physicalIssue, null)
  assert.equal(r.stringing.physicalGather, null)
  assert.equal(r.chaining.physicalSecuring, null)
  assert.equal(r.v15.ordinaryCorrespondence, null)
}
const gauge = native.isolated.centeredReceiving.gauge
near(gauge.a.signed, prior.intermediate.fixedCandidateIncidence)
near(gauge.prior_eye_signed, prior.intermediate.fixedPriorEyeIncidence)
const bore = older.material.historicalUpper.bore
const halfDiagonal = Math.hypot(...bore.half_section)
const horn = fitment.fitment.centeredReceiver.originalSectionReferences
const hornTrialMargin = horn.boreRadius-halfDiagonal
assert.ok(hornTrialMargin < 0)
near(bore.apothem-halfDiagonal, bore.conservative_margin)
const sourceValve = prior.continuingRoute.historicalValve
const priorAngles = prior.intermediate.hands.map(({degrees, markedDepth, normalA, normalB, up, out}) =>
  ({degrees,markedDepth,normalA,normalB,up:up.A,out:out.A,outB:out.B}))
assert.equal(priorAngles[0].out.withinNativeInterval,true)
near(priorAngles[0].out.parameter,priorAngles[1].out.parameter)
const signs = {handPair:priorAngles,tableUp:prior.referenceGeometry.tableUp,nativeOut:prior.referenceGeometry.localOut,
  fifth:fitment.purchasing.five.structural,seventh:fitment.purchasing.seven.candidate,
  fixedGauge:gauge.a,priorEyeIncidence:gauge.prior_eye_signed, upperMiss:fitment.purchasing.seven.seamResidualA,
  window:prior.regardingNinth,history:{isolatedBore:bore.conservative_margin,lowerThree:bore.interior_occupation,
    pan:prior.continuingRoute.pan,physicalGlass:prior.continuingRoute.separateGlass},
  conditionedHornTrial:{nativeBoreRadius:horn.boreRadius,trialHalfDiagonal:halfDiagonal,margin:hornTrialMargin,
    scope:'same unscaled .12 by .02 trial section, perpendicular and centered in circular Horn reference; the actual carried Horn section remains unqualified'},
  sourceValve, fourClothPurchases:prior.continuingRoute.fourPurchaseCloth, nativeHornAndCup:horn,
  stableCoordinates:{guide:prior.referenceGeometry.seamGuide,center:prior.referenceGeometry.fixedCenter,
    worldZero:data(sources.world).fixed.zero_one[0], ground:stock.here.ground,
    seat:stock.here.seat,sacral:stock.here.sacral}}
assert.deepEqual(signs.stableCoordinates.guide.A, stock.seam.halfSections[0].path[0])

const elixir = String.raw`
alias PublicSituationMachineTurnZero.Workshop.RoomFromHere, as: R
alias PublicSituationMachineTurnZero.Architecture.Bearingings
alias PublicSituationMachineTurnZeroWeb.RoomToyBoxPanel, as: P
s = Enum.reduce([:trace,:select,:place,:open], R.new(), fn a, x ->
  {:ok, n} = R.change(x,x.revision,{:doorway,a})
  n
end)
{:ok, passed} = R.change(s,s.revision,{:doorway,{:progress,1.0}})
base = R.retained_base(s,nil)
retained = R.retained_room(s,nil)
true = retained == R.retained_room(passed,retained)
model = R.model(passed,retained)
true = model == R.model(passed,base) and model == R.model(passed)
a = R.model(s,retained).pieces
b = model.pieces
changed = Enum.zip(a,b) |> Enum.filter(fn {x,y} -> x != y end) |> Enum.map(fn {_,y} -> y.id end)
true = changed == ["doorway:letter-R"]
render = fn cache ->
  P.panel(%{state: passed, retained_room: cache, standing_digest: "cr049-synthetic", __changed__: nil})
end
encode = fn m -> Jason.encode!(Enum.map(m.pieces, &[&1.id,&1.content_hash])) end
{_, old} = :timer.tc(fn -> Phoenix.HTML.Safe.to_iodata(render.(base)) |> IO.iodata_to_binary() end)
{_, new} = :timer.tc(fn -> Phoenix.HTML.Safe.to_iodata(render.(retained)) |> IO.iodata_to_binary() end)
true = old == new
measure = fn label, cache ->
  {modelUs,m} = :timer.tc(fn -> R.model(passed,cache) end)
  {entryUs,heex} = :timer.tc(fn -> render.(cache) end)
  {expandUs,io} = :timer.tc(fn -> Phoenix.HTML.Safe.to_iodata(heex) end)
  {htmlBinaryUs,html} = :timer.tc(fn -> IO.iodata_to_binary(io) end)
  {manifestJsonUs,manifest} = :timer.tc(fn -> encode.(m) end)
  true = html == new
  %{path: label, modelUs: modelUs, componentEntryUs: entryUs, htmlExpandUs: expandUs,
    htmlBinaryUs: htmlBinaryUs, manifestJsonUs: manifestJsonUs, manifestBytes: byte_size(manifest)}
end
samples = Enum.flat_map(1..4, fn i ->
  if rem(i,2) == 0,
    do: [measure.("retained-room",retained),measure.("base-only",base)],
    else: [measure.("base-only",base),measure.("retained-room",retained)]
end)
IO.puts(Jason.encode!(%{samples: samples, htmlBytes: byte_size(new), modelRecords: length(b),
  changedPieces: changed, sourceDigest: model.source_digest,
  retainedTermExternalBytes: :erlang.external_size(retained),
  scope: "Private direct synthetic open-to-passed Doorway. Manifest JSON is the measured 82 ID/digest rows, not a LiveView frame.",
  meridian: %{a: Bearingings.zeroeth("A"), b: Bearingings.zeroeth("B")}}))
`

if (process.argv[2] === '--measure') {
  const peer = process.argv[3]
  assert.equal(execFileSync('git',['-C',peer,'rev-parse','HEAD'],{encoding:'utf8'}).trim(),build)
  const report = execFileSync('mix',['run','--no-start','--no-compile','-e',elixir],
    {cwd:peer,encoding:'utf8',env:{...process.env,MIX_ENV:'test'},maxBuffer:4*1024*1024})
  process.stdout.write(report.trim().split('\n').at(-1)+'\n')
  process.exit(0)
}
const file = process.argv[2] ?? new URL('./standing-witness.json',import.meta.url)
const attached = JSON.parse(readFileSync(file,'utf8'))
const measured = attached.localMeasurement ?? attached
assert.equal(measured.modelRecords, 82)
assert.deepEqual(measured.changedPieces,['doorway:letter-R'])
assert.equal(measured.samples.length,8)
assert.deepEqual(measured.meridian.a.from, signs.stableCoordinates.guide.A)
assert.deepEqual(measured.meridian.a.axis,[1,0,0])
const doorway = native.verification.doorway
const result = {
  executable:build,
  authority:{commit:commission[0],file:commission[1],sha256:createHash('sha256').update(read(commission)).digest('hex')},
  sources, signedGeometry: signs,
  humanStanding:{
    durable:'existing Repo-backed Standing, scoped lanes, File metadata and guarded receipt',
    proof:native.isolated.deviceReturn, turns:native.isolated.turns, isolatedProof:native.isolated.exactReload,
    ordinary:native.ordinary, receipts:route,
    unresolved:'particular authored furnishing election and mounted section, qualified celestial source and authorized cross-profile reception'
  },
  furnishedReference:{zeroeth:measured.meridian, resources:data(sources.resources).dependencies,
    framePolicy:'native guide and A/B are source-defined; celestial epoch, frame, locality and authority required for numerical celestial read',
    ephemerisSupplied:null,
    firstNativeSlice:{executable:furnishing.build, ordinary:furnishing.ordinary,
      deviceReturn:furnishing.isolated.deviceReturn, rail:furnishing.verification.rail}},
  economy:{
    baseKeys:['door','pins','travel','projection?'],
    roomAdditionalKeys:['selection','appointment','seam','pivot','seat_angle','table_angle','follow','gear'],
    electedDecorators:['OneCubicalDoorway','LetterTransformInspection','OpeningSliceProjection'],
    reportedLiveView:doorway.candidate, reportedFullPanel:doorway.model, reportedWireAndBrowser:doorway.browser,
    independentEarlierTimeCap:{seconds:60,renderSpans:25,renderSeconds:36.869,afterMount:true},
    baselineSuite:native.verification.full, baselineJs:native.verification.javascript
  },
  localMeasurement:measured
}
process.stdout.write(JSON.stringify(result,null,2)+'\n')
