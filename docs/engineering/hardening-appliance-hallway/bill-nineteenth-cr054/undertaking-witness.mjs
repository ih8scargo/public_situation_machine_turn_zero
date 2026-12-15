import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {mkdtempSync, readFileSync, rmSync, writeFileSync} from "node:fs"
import {tmpdir} from "node:os"
import {join} from "node:path"
import vm from "node:vm"

const build = "4dc0cd340e612a30078a8a8072af158f4b93267f"
const successor = "079dd92c821874a089e09e7b2ab42504eea88459"
const hall = "docs/engineering/hardening-appliance-hallway"
const sources = {
  controller: [build, "assets/js/at-rest-en-furnishing.js"],
  nextController: [successor, "assets/js/at-rest-en-furnishing.js"],
  nextServer: [successor, "lib/public_situation_machine_turn_zero_web/live/at_rest_live.ex"],
  nextSource: [successor, "lib/public_situation_machine_turn_zero/grounding.ex"],
  server: [build, "lib/public_situation_machine_turn_zero_web/live/at_rest_live.ex"],
  receiver: [build, "lib/public_situation_machine_turn_zero/architecture/resounding_receiver.ex"],
  sealed: ["23fab6abb490b851c42cba0df7080de1fd042649", hall + "/gobbs-cr050-porting/verification.json"],
  prior: ["8c9c31b6feedec42094ec0d18a1829efcd23bf4c", hall + "/bill-nineteenth-cr049/standing-witness.json"],
  projected: ["9254a096e2ba99fbac453232ba32368a8425cde2", hall + "/bill-nineteenth-cr051/porting-witness.json"],
  olderMaterial: ["9e2f7e4a9c45e0bd39c20de5a31bb16af4730793", hall + "/bill-nineteenth-cr040/fitment-witness.json"]
}
const read = ([sha, path]) => execFileSync("git", ["show", sha + ":" + path], {encoding: "utf8"})
const data = source => JSON.parse(read(source))
const nativeProbe = String.raw`
alias PublicSituationMachineTurnZero.Architecture.EnFurnishing, as: F
reference = F.reference()
reply = %{reading: reference}
bytes = Jason.encode!(reply)
f = fn -> F.reference() end
encode = fn -> Jason.encode!(reply) end
true = F.reference() == reference
true = Jason.encode!(%{reading: F.reference()}) == bytes
ref = fn ->
  {elapsed,term} = :timer.tc(fn ->
    Enum.reduce(1..100, nil, fn _, _ -> f.() end)
  end)
  true = term == reference
  elapsed
end
ser = fn ->
  {elapsed,term} = :timer.tc(fn ->
    Enum.reduce(1..100, nil, fn _, _ -> encode.() end)
  end)
  true = term == bytes
  elapsed
end
_ = ref.()
_ = ser.()
samples = for i <- 1..8 do
  if rem(i,2) == 0 do
    first = ser.()
    %{produce: ref.(), encode: first}
  else
    first = ref.()
    %{produce: first, encode: ser.()}
  end
end
IO.puts(Jason.encode!(%{bytes: byte_size(bytes), sameTerm: true, executionsPerSample: 100,
  samplesUs: samples, guide: reference.guide, inquiry: reference.inquiry,
  celestial: reference.celestial, groundward: reference.groundward,
  cartridge: reference.cartridge, resources: reference.resources, overlays: reference.overlays}))
`
if (process.argv[2] === "--measure") {
  const cwd = process.argv[3]
  assert.equal(execFileSync("git", ["rev-parse", "HEAD"], {cwd, encoding: "utf8"}).trim(), build)
  const out = execFileSync("mix", ["run", "--no-start", "--no-compile", "-e", nativeProbe],
    {cwd, encoding: "utf8", env: {...process.env, MIX_ENV: "test"}})
  process.stdout.write(out.trim().split("\n").at(-1) + "\n")
  process.exit(0)
}

if (process.argv[2] === "--measure-undertaking") {
  const cwd = process.argv[3]
  assert.equal(execFileSync("git", ["rev-parse", "HEAD"], {cwd, encoding: "utf8"}).trim(), successor)
  const original = read([successor, "test/public_situation_machine_turn_zero/grounding/continuing_undertaking_test.exs"])
  const anchor = "    assert exact.turn == 0"
  assert.ok(original.includes(anchor))
  const probe = String.raw`
    expected = guard(human.token)
    timings = Enum.map(1..40, fn _ ->
      {elapsed, result} = :timer.tc(fn -> Grounding.continuing_undertaking(human.token, "personal", expected) end)
      assert {:ok, ^exact} = result
      elapsed
    end)
    IO.puts("CR054_COURSE " <> Jason.encode!(%{samplesUs: timings, equal: true, steps: length(exact.steps)}))
`
  const directory = mkdtempSync(join(tmpdir(),"cr054-course-"))
  const testFile = join(directory,"undertaking_timing_test.exs")
  try {
    writeFileSync(testFile,original.replace(anchor,probe + anchor))
    const output = execFileSync("mix",["test",testFile],{cwd,encoding:"utf8",env:{...process.env,MIX_ENV:"test"}})
    const line = output.split("\n").find(text => text.startsWith("CR054_COURSE "))
    assert.ok(line)
    process.stdout.write(line.slice("CR054_COURSE ".length)+"\n")
  } finally {
    rmSync(directory,{recursive:true,force:true})
  }
  process.exit(0)
}

const archive = JSON.parse(readFileSync(process.argv[2] ?? new URL("./undertaking-witness.json", import.meta.url)))
const packet = archive.packet ?? archive
const browser = archive.successor?.browser
const continuedRead = archive.successor?.measurement
if (browser) {
  assert.equal(browser.build,successor)
  assert.ok(browser.restartedProcess && browser.relinquishment && browser.supersededRefusal)
  assert.deepEqual(browser.recovered,browser.courses[0])
  assert.deepEqual(browser.courses.map(course => course.input),["pointer","touch","keyboard"])
  assert.ok(browser.courses.every(course => course.turn === 0 &&
    JSON.stringify(course.rows) === JSON.stringify(browser.recovered.rows)))
}
if (continuedRead) {
  assert.equal(continuedRead.samplesUs.length,40)
  assert.ok(continuedRead.equal)
  assert.equal(continuedRead.steps,4)
}
assert.deepEqual(packet.inquiry.map(choice => choice.id), ["frame", "source", "return"])
assert.match(packet.celestial.ephemeris.engine, /Astronomy Engine 2\.1\.19/)
assert.equal(packet.samplesUs.length, 8)
assert.equal(packet.sameTerm, true)
assert.ok(packet.bytes > 0)
const server = read(sources.server)
assert.match(server, /socket\.assigns\[:en_furnishing_reference\]\s*\|\|/)
assert.match(server, /source == params\["source"\]/)
assert.match(server, /defp current_packet\?\(socket, params\)/)

const fields = new Map()
const requests = []
const workers = []
const meshes = new Set()
const field = id => {
  if (!fields.has(id)) fields.set(id, {
    value: "", hidden: true, selectedIndex: 0, textContent: "", validity: {valid:true},
    focus() { this.focused = true },
    get valueAsNumber() { return Number(this.value) },
    append(item) { this.options.push(item) },
    replaceChildren(...items) { this.options = items; this.value = items[0]?.value ?? "" }
  })
  return fields.get(id)
}
const sandbox = {
  stroke: (path, color) => ({path, color}),
  discard: mesh => { mesh.disposed = true },
  document: {createElement: () => ({textContent: ""})},
  Option: class { constructor(label, value) { this.label = label; this.value = value } },
  Worker: class {
    constructor(url) { this.url = url; workers.push(this) }
    postMessage(message) { this.message = message }
    terminate() { this.terminated = true }
  }
}
const makeFurnishing = source => {
  const environment = {...sandbox}
  vm.runInNewContext(read(source).replace(/^import[^\n]*\n/m, "").replaceAll("export ", "") +
    "\nglobalThis.Furnishing = AtRestEnFurnishing", environment)
  return new environment.Furnishing(app, {querySelector:field}, () => {})
}
const context = (scope, receiver_revision = [1,2,3]) => ({
  scope, receiver_revision, selected:{id:"ninth-perch", source:"fixture-ninth"}
})
const app = {
  model:{view:{center:{clone() { return this }}, range:4}},
  renderer: {}, aperture:{dataset:{renderer:"three"}},
  scene:{add: mesh => meshes.add(mesh), remove: mesh => meshes.delete(mesh)},
  invalidate() {},
  sendPreference(event, payload, reply) { requests.push({event, payload, reply}) }
}
const fixture = makeFurnishing(sources.controller)
fixture.element = field
const select = c => { app.context = c; fixture.sync(c) }
const ask = () => { fixture.operate("ask"); return requests.at(-1) }
select(context("fixture-scope"))
const replaced = ask()
const current = ask()
const readback = {reading: {...packet, offices:[], cards:[]}}
replaced.reply(readback)
assert.equal(fixture.reading, null)
current.reply(readback)
fixture.operate("continue")
assert.equal(field("controls").hidden, true)
fixture.operate("yes")
assert.equal(field("controls").hidden, false)
fixture.operate("inquiry")
assert.equal(field("status").textContent,packet.inquiry[0].answer)
for (const answer of packet.inquiry.slice(1)) {
  fixture.operate("inquiry-next")
  assert.equal(field("status").textContent,answer.answer)
}
fixture.operate("inquiry-next")
assert.match(field("status").textContent,/End of this inquiry/)
assert.equal(requests.length,2)

fixture.select("guide")
fixture.select("cartridge")
field("subtract").value = "cartridge"
fixture.operate("subtract")
assert.ok(fixture.active.has("guide") && !fixture.active.has("cartridge"))
field("subtract").value = "guide"
fixture.operate("subtract")
field("zero").value = "330"
field("direction").value = "10"
fixture.operate("reference")
assert.match(field("reference").textContent, /40/)
assert.match(field("overlay-status").textContent,/local/)
field("latitude").value = "11.25"
field("longitude").value = "-22.5"
fixture.operate("placement")
field("observation-time").value = "2026-12-15T09:10"
fixture.operate("celestial")
const firstWorker = workers.at(-1)
fixture.operate("celestial")
const laterWorker = workers.at(-1)
assert.equal(firstWorker.terminated,true)
assert.equal(laterWorker.url,"/assets/js/celestial-engine.js")
assert.equal(laterWorker.message.latitude,11.25)
firstWorker.onmessage({data:{refusal:"Late result"}})
assert.match(field("positions").textContent,/Calculating/)
app.model.view = {range:7}
fixture.operate("return")
assert.equal(app.model.view.range,4)
assert.equal(laterWorker.terminated,true)
laterWorker.onmessage({data:{refusal:"Late result"}})
assert.equal(field("positions").textContent,"")
assert.equal(field("latitude").value,"")
assert.equal(meshes.size,0)
assert.ok(field('[data-docent="furnishing-ask"]').focused)
assert.ok(requests.every(r => Object.keys(r.payload).join() === "source"))

const departed = ask()
select(context("different-scope"))
departed.reply(readback)
assert.equal(fixture.reading,null)
const preRevision = ask()
select(context("different-scope",[1,2,4]))
preRevision.reply(readback)
assert.equal(fixture.reading,null)
const declined = ask()
fixture.operate("no")
declined.reply(readback)
assert.equal(fixture.reading,null)
const leftNinth = ask()
select(null)
leftNinth.reply(readback)
assert.equal(fixture.reading,null)

const next = makeFurnishing(sources.nextController)
next.element = field
app.context = context("synthetic-successor")
next.sync(app.context)
next.reading = readback.reading
next.operate("yes")
field("undertaking-limit").value = "1"
next.operate("undertaking-start")
const finished = requests.at(-1)
assert.equal(finished.payload.limit,1)
finished.reply({step:{operation:"Recovering", result:"Saved locality TWO String"},
  progress:1,limit:1,stopping:"The elected source read limit was reached.",turn:0})
assert.ok(field("undertaking-next").disabled)
assert.match(field("undertaking-status").textContent,/elected source read limit/)
field("undertaking-limit").value = "6"
next.operate("undertaking-start")
const unfinished = requests.at(-1)
next.operate("undertaking-cancel")
assert.equal(requests.at(-1).payload.action,"cancel")
unfinished.reply({ticket:"synthetic-unused-ticket",step:{operation:"Recovering"},progress:1,limit:6,turn:0})
assert.equal(field("undertaking-result").options.length,0)
assert.ok(field("undertaking-next").disabled)
assert.match(read(sources.nextServer), /course == session.course/)
assert.match(read(sources.nextSource), /MapSet.member\?\(visited, address\)/)

const prior = data(sources.prior)
const historical = data(sources.olderMaterial).material.historicalUpper
const native = data(sources.sealed)
assert.equal(native.build,build)
assert.equal(native.ordinary.length,3)
assert.ok(native.ordinary.every(x => x.cardFacings === 20 && x.visited.length === 9 && x.exactProspectiveReturn))
assert.deepEqual(native.isolated.turns,[1,2])
assert.ok(native.isolated.portability.independentAuthentication && native.isolated.portability.exactCustody)
const fitment = prior.signedGeometry
const trial = fitment.conditionedHornTrial
const halfDiagonal = Math.hypot(...historical.bore.half_section)
assert.ok(Math.abs(trial.margin-(trial.nativeBoreRadius-halfDiagonal)) < 1e-10)
const maxOffsetAtTable = historical.bore.apothem - halfDiagonal
assert.ok(Math.abs(maxOffsetAtTable-fitment.history.isolatedBore) < 1e-10)
const transform = ([x,y,z]) => [x+3,z+5.02,.4-y]
const inverse = ([x,y,z]) => [x-3,.4-z,y-5.02]
const valveEndpoints = [fitment.sourceValve.route.origin, fitment.sourceValve.flap.site, fitment.sourceValve.route.toward]
for (const point of [...valveEndpoints,...fitment.fourClothPurchases.transported]) {
  assert.ok(inverse(transform(point)).every((value,i) => Math.abs(value-point[i]) < 1e-10))
}
const projection = data(sources.projected).exactProjection.passage
assert.equal(projection.recomposedExact,true)
process.stdout.write(JSON.stringify({
  build, tree:execFileSync("git",["rev-parse",build+"^{tree}"],{encoding:"utf8"}).trim(), sources,
  material:{
    lowerThreeHistoricalOccupation:fitment.history.lowerThree,
    historicalTableConcentricClearance:maxOffsetAtTable,
    hornTrial:trial,
    historicalValve:{addresses:fitment.sourceValve.route.addresses,A:valveEndpoints,B:valveEndpoints.map(transform)},
    cloth:{source:fitment.fourClothPurchases.sailclothSource,A:fitment.fourClothPurchases.transported,
      B:fitment.fourClothPurchases.transported.map(transform)},
    cupAndHornReference:fitment.nativeHornAndCup,
    signedHandComparison:fitment.handPair,
    gauge:fitment.fixedGauge,
    priorEye:fitment.priorEyeIncidence,
    controls:fitment.history,
    mountedCourse:null
  },
  standing:{ordinary:native.ordinary,isolated:native.isolated.portability,turns:native.isolated.turns,pathway:native.pathway},
  controller:{scope:"Exact source with synthetic drawing, network and Worker adapters",
    olderRequestIgnored:true,scopeChangeIgnored:true,receiverRevisionChangeIgnored:true,
    noAndSourceDepartureCancel:true,existingInquiryStopsAtLastSource:true,continueBeforeYes:true,
    localOnlyStatus:true,withdrawCartridgeRetainsGuide:true,exactViewAndAskFocus:true,
    workerReplacementAndReturnTerminate:true,lateWorkerResultIgnored:true,placementNeverEntersControllerRequest:true},
  successor:{build:successor, tree:execFileSync("git",["rev-parse",successor+"^{tree}"],{encoding:"utf8"}).trim(),
    boundedStopDisablesNext:true,cancelledLateReplyIgnored:true,serverRevalidatesCompleteCourse:true,
    browser:browser ?? null,measurement:continuedRead ?? null},
  projection,packet
},null,2)+"\n")
