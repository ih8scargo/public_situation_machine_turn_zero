import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {readFileSync} from "node:fs"
import vm from "node:vm"

const exact = "c928bbf1b8e8ee8af87ca58652fd21b3c5d85c71"
const previous = "8c9c31b6feedec42094ec0d18a1829efcd23bf4c"
const hall = "docs/engineering/hardening-appliance-hallway"
const sources = {
  overlay: [exact, "assets/js/at-rest-en-furnishing.js"],
  controls: [exact, "lib/public_situation_machine_turn_zero_web/live/at_rest_live_ordinary.html.heex"],
  grounding: [exact, "lib/public_situation_machine_turn_zero/grounding.ex"],
  grantTest: [exact, "test/public_situation_machine_turn_zero/architecture/rooming_fashion_test.exs"],
  native: ["cd5a317dfdc35275351eff4ee7e79fd44a1998ba", hall + "/gobbs-cr047-en-furnishing/verification.json"],
  prior: [previous, hall + "/bill-nineteenth-cr049/standing-witness.json"],
  earlineNative: ["d508cfbf570e96d62263e017e2443d36ef734efa", "docs/architecture/constitutional-invariants/rounds/earline-cr048-native-cr047/return.json"],
  earline: ["9eed9ff02f63f62f5e89c1ddb5936dba9135eb12", "docs/architecture/inspectioning/earline-cr048/qualification.md"],
  packages: [exact, "assets/package-lock.json"],
  manifold: [exact, "assets/manifold-service/package-lock.json"]
}
const read = ([ref, path]) => execFileSync("git", ["show", ref + ":" + path], {encoding: "utf8"})
const data = entry => JSON.parse(read(entry))

const elixir = String.raw`
alias PublicSituationMachineTurnZero.Workshop.RoomFromHere, as: R
alias PublicSituationMachineTurnZero.Architecture.{Bearingings, CardRelationings, EnFurnishing}
s = Enum.reduce([:trace,:select,:place,:open], R.new(), fn a, x ->
  {:ok,n} = R.change(x,x.revision,{:doorway,a})
  n
end)
{:ok, passed} = R.change(s,s.revision,{:doorway,{:progress,1.0}})
{:ok, regarded} = R.change(passed,passed.revision,{:view,"oblique"})
retained = R.retained_room(s,nil)
true = retained == R.retained_room(passed,retained)
open_model = R.model(s,retained)
pass_model = R.model(passed,retained)
regarded_model = R.model(regarded,R.retained_room(regarded,retained))
project = fn m,state -> %{camera: R.camera(state,m), faces: R.faces(m,state), labels: R.labels(m,state)} end
open_projection = project.(open_model,s)
pass_projection = project.(pass_model,passed)
regarded_projection = project.(regarded_model,regarded)
piece_changes = Enum.zip(open_model.pieces,pass_model.pieces)
  |> Enum.reject(fn {a,b} -> a == b end) |> Enum.map(fn {a,_} -> a.id end)
by_piece = fn records -> Enum.group_by(records,& &1.id) end
changed_groups = fn a,b ->
  from = by_piece.(a)
  toward = by_piece.(b)
  Enum.uniq(Map.keys(from) ++ Map.keys(toward))
    |> Enum.filter(&(from[&1] != toward[&1])) |> Enum.sort()
end
guide = EnFurnishing.reference().guide
rotation = fn a -> :math.pi()*a/180 end
dir = fn a -> [:math.cos(rotation.(a)),0,-:math.sin(rotation.(a))] end
b_dir = fn [x,y,z] -> [x,z,-y] end
a_angle = Bearingings.signed_angle(dir.(330),dir.(10),[0,1,0])
b_angle = Bearingings.signed_angle(b_dir.(dir.(330)),b_dir.(dir.(10)),b_dir.([0,1,0]))
true = Enum.all?([guide.a,guide.b], fn g ->
  CardRelationings.native_point(g["from"],g["face"]) |> Enum.zip(guide.a["from"])
  |> Enum.all?(fn {x,y} -> abs(x-y)<1.0e-10 end)
end)
open_faces = by_piece.(open_projection.faces)
open_labels = by_piece.(open_projection.labels)
%{pieces: changed} = partial_model = %{pass_model | pieces: Enum.filter(pass_model.pieces,&(&1.id in piece_changes))}
true = length(changed) == 1
ids = Enum.map(pass_model.pieces, & &1.id)
increment = fn ->
  fresh = project.(partial_model,passed)
  faces = Map.merge(open_faces,by_piece.(fresh.faces))
  labels = Map.merge(open_labels,by_piece.(fresh.labels))
  ordered_faces = ids |> Enum.flat_map(&Map.get(faces,&1,[])) |> Enum.sort_by(&(-&1.depth))
  %{camera: fresh.camera, faces: ordered_faces, labels: Enum.flat_map(ids,&Map.get(labels,&1,[]))}
end
true = increment.() == pass_projection
measure = fn fun ->
  {t,current} = :timer.tc(fun)
  true = current == pass_projection
  t
end
elapsed = for i <- 1..8 do
  full = fn -> measure.(fn -> project.(pass_model,passed) end) end
  partial = fn -> measure.(increment) end
  if rem(i,2) == 0 do
    first = partial.()
    %{full: full.(), recomposed: first}
  else
    first = full.()
    %{full: first, recomposed: partial.()}
  end
end
IO.puts(Jason.encode!(%{
  zero: guide, angles: %{a: a_angle,b: b_angle, counter: Bearingings.signed_angle(dir.(10),dir.(330),[0,1,0])},
  passage: %{changedPieces: piece_changes, records: length(pass_model.pieces),
    equalCamera: open_projection.camera == pass_projection.camera,
    exactFaceOrder: open_projection.faces == pass_projection.faces,
    changedFaceGroups: changed_groups.(open_projection.faces,pass_projection.faces),
    changedLabelGroups: changed_groups.(open_projection.labels,pass_projection.labels),
    faces: length(pass_projection.faces), labels: length(pass_projection.labels),
    cameraChange: pass_projection.camera != regarded_projection.camera,
    regardChangedFaceGroups: length(changed_groups.(pass_projection.faces,regarded_projection.faces)),
    regardChangedLabelGroups: length(changed_groups.(pass_projection.labels,regarded_projection.labels)),
    recomposedExact: true, projectionUs: elapsed}
}))
`

if (process.argv[2] === "--measure") {
  const cwd = process.argv[3]
  assert.equal(execFileSync("git", ["rev-parse", "HEAD"], {cwd, encoding: "utf8"}).trim(), exact)
  const result = execFileSync("mix", ["run", "--no-start", "--no-compile", "-e", elixir],
    {cwd, encoding: "utf8", env: {...process.env, MIX_ENV: "test"}})
  process.stdout.write(result.trim().split("\n").at(-1) + "\n")
  process.exit(0)
}

const overlayCode = read(sources.overlay)
const drawables = new Set()
const fields = new Map()
const field = id => {
  if (!fields.has(id)) {
    fields.set(id, {value: "", textContent: "", hidden: false, validity: {valid: true},
      get valueAsNumber() { return Number(this.value) },
      focus() { this.focused = true }})
  }
  return fields.get(id)
}
const view = {center: {clone: () => [1,2,3]}, range: 4}
const moduleContext = {
  stroke: (path, color) => ({path, color}),
  discard: mesh => { mesh.disposed = true }
}
vm.runInNewContext(overlayCode.replace(/^import[^\n]*\n/m, "").replaceAll("export ", "") +
  "\nglobalThis.Furnishing = AtRestEnFurnishing", moduleContext)
const app = {
  model: {view}, context: {selected: {source: "fixture-ninth"}},
  renderer: {}, aperture: {dataset: {renderer: "three"}},
  scene: {add: mesh => drawables.add(mesh), remove: mesh => drawables.delete(mesh)},
  invalidate() {}
}
const fixture = new moduleContext.Furnishing(app, {querySelector: field}, () => {})
fixture.element = field
fixture.source = "fixture-ninth"
fixture.entering = {...view}
fixture.reading = {
  guide: {u_pivot: {a: [3, 1.1, -3.175]}},
  overlays: [{id: "guide", paths:[[[3,2.4,-1],[4,2.4,-1]]]}],
  cartridge: {parts: ["receiving floor"]}
}
fixture.select("guide")
fixture.select("cartridge")
const choices = read(sources.controls).match(/<select data-en-subtract>[\s\S]*?<\/select>/)[0]
assert.deepEqual([...choices.matchAll(/value="(\w+)"/g)].map(match => match[1]), ["guide", "wedging"])
field("subtract").value = "guide"
fixture.operate("subtract")
assert.ok(fixture.active.has("cartridge"))
fixture.active.clear()
fixture.localZero = 330
fixture.renderOverlays()
assert.equal(drawables.size, 1)
const [line] = drawables
assert.equal(field("overlay-status").textContent, "Overlay Bank at its entering selection.")
app.model.view = {range: 7}
fixture.operate("return")
assert.equal(drawables.size, 0)
assert.equal(line.disposed, true)
assert.equal(fixture.active.size, 0)
assert.equal(fixture.localZero, undefined)
assert.equal(app.model.view.range, 4)
assert.ok(field('[data-docent="furnishing-ask"]').focused)

const grantSource = read(sources.grounding)
const grantTests = read(sources.grantTest)
for (const control of ["draftOnly", "rooming_agent_change(custodian, holding, frame_id", ":stale_agent_draft"]) {
  assert.ok(grantSource.includes(control))
}
for (const control of ["other-rooming", "stranger_entrance", "{:ok, ^saved}", "next_grant", "Human retained String"]) {
  assert.ok(grantTests.includes(control))
}
const native = data(sources.native)
assert.equal(native.build, exact)
assert.deepEqual(native.isolated.turns, [1,2])
assert.equal(native.isolated.deviceReturn.exactCustody, true)
assert.equal(native.isolated.deviceReturn.exactDeviceReturn, true)
assert.equal(native.isolated.deviceReturn.independentAuthentication, true)
assert.equal(native.ordinary.length, 3)
assert.ok(native.ordinary.every(row => row.cardFacings === 20 && row.visited.length === 9 &&
  row.exactProspectiveReturn && row.oneAperture && row.oneCOB &&
  row.furnishingWitness.privateFrames === 0 && row.furnishingWitness.privateRequests === 0))
const independent = data(sources.earlineNative)
assert.equal(independent.witnesses.ordinary.result, "failed")
assert.match(independent.witnesses.ordinary.account, /portrait touch moved focus/)
const inherited = data(sources.prior)
const horn = inherited.signedGeometry.conditionedHornTrial
const centeredHornTrial = {
  ...horn,
  // Conditional extent at a centered circular cut with the historical thickness.
  maximumTrialWidthAtUnchangedThickness: 2 * Math.sqrt(horn.nativeBoreRadius ** 2 - .01 ** 2)
}
assert.ok(Math.abs(horn.margin - (horn.nativeBoreRadius - Math.hypot(.06,.01))) < 1e-10)
const attachment = JSON.parse(readFileSync(process.argv[2] ?? new URL("./porting-witness.json",import.meta.url)))
const exactProjection = attachment.exactProjection ?? attachment
assert.equal(exactProjection.passage.records, 82)
assert.deepEqual(exactProjection.passage.changedPieces, ["doorway:letter-R"])
assert.deepEqual(exactProjection.passage.changedFaceGroups, ["doorway:letter-R"])
assert.deepEqual(exactProjection.passage.changedLabelGroups, ["doorway:letter-R"])
assert.ok(exactProjection.passage.equalCamera && exactProjection.passage.cameraChange)
assert.equal(exactProjection.passage.exactFaceOrder, false)
assert.equal(exactProjection.passage.recomposedExact, true)
assert.equal(exactProjection.passage.projectionUs.length, 8)
for (const [chart, expected] of Object.entries({a:40, b:40, counter:-40})) {
  assert.ok(Math.abs(exactProjection.angles[chart]-expected) < 1e-10)
}
const packages = data(sources.packages).packages
const service = data(sources.manifold).packages
const dependencies = Object.fromEntries(Object.entries({three:packages, paper:packages, tone:packages,
  "manifold-3d":service}).map(([name, lock]) => {
  const {version,resolved,integrity,license} = lock["node_modules/" + name]
  return [name, {version,resolved,integrity,license:license ?? null}]
}))
process.stdout.write(JSON.stringify({
  exact, sources, dependencies,
  scopeWitness: {profileDeviceReturn:native.isolated.deviceReturn, turns:native.isolated.turns,
    rooms:"Exact ROOMING draft grant, authenticated distinct author, idempotent identical retry, stale content refusal, old receipt refused after replacement.",
    receivingElection:null},
  independentOrdinary:independent.witnesses.ordinary,
  overlayWitness:{scope:"Exact CR-047 JavaScript with synthetic drawing and control adapters",
    selectorSupportsCartridge:false, localOnlyPathWithEnteringStatus:true,
    explicitReturnDisposesLocalPath:true, explicitReturnRestoresViewAndFocus:true},
  inheritedFitment:{gauge:inherited.signedGeometry.fixedGauge,
    hornTrial:centeredHornTrial, history:inherited.signedGeometry.history,
    retainedUpperMiss:inherited.signedGeometry.upperMiss},
  exactProjection
},null,2) + "\n")
