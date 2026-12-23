import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"

const fixture = "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr178-road-gauge/browser.mjs"
const expected = "1ccb32e54c6a60567c7306bbfe9fb16d63d381b1"
const git = (...args) => execFileSync("git", args, {encoding: "utf8"}).trim()
assert.equal(git("rev-parse", "HEAD"), expected)

async function seatedReadback({app, query, until, activate, evaluate, read, entry, write, fixture, assert}) {
  const selectPerch = '#at-rest-thing-list [data-thing="ninth-perch"]'
  await until("!!" + query(selectPerch))
  await activate(selectPerch)
  await until(app + '?.context?.selected?.id === "ninth-perch"')

  const plan = () => evaluate('(() => {' +
    'const panel = document.querySelector("#at-rest-gallery-plan");' +
    'return {body: JSON.parse(panel.dataset.body), reference: JSON.parse(panel.dataset.reference),' +
    'doors: Array.from(panel.querySelectorAll("[data-plan-door]"), el => Number(el.dataset.planDoor))}' +
    '})()')
  const originalPlan = await plan()
  assert.deepEqual(originalPlan.doors, [1, 2, 3, 4, 5, 6, 7, 8])

  const regard = (event, params) => evaluate('new Promise(resolve => {' +
    'const x = ' + app + '; const selection = x.context.selected;' +
    'x.sendPreference(' + JSON.stringify(event) + ', {' +
    '...' + JSON.stringify(params) + ', source: selection.source,' +
    'holding: selection.groundward?.folder?.id, revision: x.root.dataset.build}, resolve)' +
    '})')
  const readConjoint = (action, token) => regard("at-rest-conjoint", {action, token})
  console.log("Reading seated NINTH in chart A.")
  const a = await readConjoint("elect")
  assert.equal(a.refusal, undefined)
  console.log("Reading seated NINTH in chart B.")
  const b = await readConjoint("B", a.token)
  assert.equal(b.refusal, undefined)
  const snapshots = {}
  for (const [chart, packet] of [["A", a], ["B", b]]) {
    const {airiness_doll: body} = packet.reading.tupleship
    const tip = packet.reading.motor_course.interfaces[0].reference
    const {passage} = tip.workshop_projection
    assert.match(body.down.source, /landinging/)
    assert.match(body.up.alongside, /CO-SITUATIONING DOLL/)
    assert.equal(body.up.mounted_transform, null)
    assert.equal(tip.actual_return.finite_line, null)
    assert.equal(passage.id, "inscription-letter-13")
    assert.equal(passage.chart, chart)
    assert.ok(Math.abs(passage.forward.parameter - 0.6) < 1e-12)
    assert.ok(Math.abs(passage.reverse.parameter - 0.4) < 1e-12)
    snapshots[chart] = {
      perch: body.perch, seat: body.seat,
      down: {source: body.down.source, support: body.down.support, from: body.down.from},
      up: {source: body.up.source, from: body.up.from, toward: body.up.toward},
      signedBar: body.seam, workshopProjection: passage,
      mountedReturn: tip.actual_return.finite_line
    }
  }
  assert.deepEqual(await readConjoint("return", a.token), {returned: true})

  const mark = (from, toward) => regard("at-rest-on-on", {
    operation: "table-reference", from, toward
  })
  console.log("Checking registered OAG Marks and the prepared Cup boundary.")
  const forward = await mark("table-center", "table-left")
  assert.equal(forward.refusal, undefined)
  const reverse = await mark("table-left", "table-center")
  assert.equal(reverse.refusal, undefined)
  const f = forward.table_reference, r = reverse.table_reference
  assert.equal(f.preceding_turn, 0)
  assert.equal(f.inscription_binding, null)
  assert.equal(f.mounted_gauge, null)
  for (const chart of ["A", "B"]) {
    assert.deepEqual(f.charts[chart].from, r.charts[chart].toward)
    assert.deepEqual(f.charts[chart].toward, r.charts[chart].from)
    f.charts[chart].displacement.forEach((value, i) =>
      assert.ok(Math.abs(value + r.charts[chart].displacement[i]) < 1e-12))
  }
  for (const axis of ["across", "up_by", "out_by"]) {
    assert.ok(Math.abs(f.versus_return[axis] - r.offset[axis]) < 1e-12)
  }
  assert.ok(f.inverse_residual < 1e-12 && r.inverse_residual < 1e-12)
  const cupMark = await mark("table-center", "cup:seat-of-purchases")
  assert.equal(cupMark.refusal, "Elect two registered invariant Table marks at NINTH.")
  assert.equal(cupMark.table_reference, undefined)
  const preparedCup = await evaluate('(() => {' +
    'const w = ' + app + '.context.restep.wedging;' +
    'if (!w?.cup_source) return null;' +
    'return {source: w.cup_source, mounted: w.mounted, A: w.charts.A.cup, B: w.charts.B.cup}' +
    '})()')
  if (preparedCup) assert.equal(preparedCup.mounted, null)
  assert.deepEqual(await plan(), originalPlan)
  const held = await read()
  assert.equal(held.turn, entry.turn)
  assert.equal(held.sequence, entry.sequence)
  assert.deepEqual(held.receiver.slice(0, 3), entry.receiver.slice(0, 3))
  assert.equal(held.receipt, null)
  const readMark = ({from, toward, source, offset, charts, mounted_gauge, inscription_binding}) =>
    ({from, toward, source, offset, mounted_gauge, inscription_binding,
      charts: Object.fromEntries(Object.entries(charts).map(([key, value]) =>
        [key, {from: value.from, toward: value.toward, displacement: value.displacement}]))})
  write("earline-regard.json", {
    build: fixture.build, held: {turn: held.turn, sequence: held.sequence, receipt: held.receipt},
    originalPlan, snapshots, preparedCup, oag: {forward: readMark(f), reverse: readMark(r), cupMark}
  })
}

const source = git("show", expected + ":" + fixture)
const insertion = "    await gauge()\n    const early = "
assert.equal(source.split(insertion).length, 2)
const call = "await (" + seatedReadback.toString() +
  ")({app, query, until, activate, evaluate, read, entry, write, fixture, assert});\n"
const instrumented = source.replace(insertion, () => call + insertion)
try {
  await import("data:text/javascript;base64," + Buffer.from(instrumented).toString("base64"))
} catch (error) {
  console.error(error.message)
  process.exitCode = 1
}
