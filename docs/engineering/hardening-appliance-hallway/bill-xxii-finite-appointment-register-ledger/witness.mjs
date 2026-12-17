import assert from "node:assert/strict"
import { execFileSync } from "node:child_process"
import { readFileSync } from "node:fs"

const hall = "docs/engineering/hardening-appliance-hallway/"
const gobbs = "7a4acebaac3410bad19607cc2666afcb72cd9493"
const read = path => JSON.parse(readFileSync(path, "utf8"))
const peer = path => JSON.parse(execFileSync("git", ["show", `${gobbs}:${hall}${path}`]))
const add = (a, b) => a.map((x, i) => x + b[i])
const sub = (a, b) => a.map((x, i) => x - b[i])
const scale = (a, factor) => a.map(x => x * factor)
const dot = (a, b) => a.reduce((sum, x, i) => sum + x * b[i], 0)
const cross = ([x, y, z], [u, v, w]) => [y*w - z*v, z*u - x*w, x*v - y*u]
const length = a => Math.hypot(...a)
const unit = a => scale(a, 1/length(a))
const midpoint = (a, b) => scale(add(a, b), 0.5)
const direction = ([x, y, z]) => [x, z, -y]
const point = a => add(direction(a), [3, 5.02, 0.4])
const inverse = ([x, y, z]) => [x - 3, 0.4 - z, y - 5.02]
const near = (a, b) => assert.ok(Math.abs(a - b) < 1e-9, `${a} vs ${b}`)
const same = (a, b) => near(length(sub(a, b)), 0)
const project = (p, origin, axes) => axes.map(axis => dot(sub(p, origin), axis))
const convert = (p, origin, axes) =>
  axes.reduce((position, axis, index) => add(position, scale(axis, p[index])), origin)
const measure = (from, toward, on, normal) =>
  dot(sub(on, from), normal) / dot(sub(toward, from), normal)
const show = (label, data) => console.log(label, JSON.stringify(data))

const closeout = peer("gobbs-here-engaging/closeout.json")
const opened = peer("gobbs-here-engaging/verification.json")
const tick = peer("gobbs-bill-xxii-oag-tick/verification.json")
const crosswalk = read(hall + "bill-xxi-relation-ledger/atlas-crosswalk.json")
assert.equal(crosswalk.rows.length, 65)
assert.equal(new Set(crosswalk.rows.map(row => row.id)).size, 65)
const counts = Object.fromEntries(Object.entries(Object.groupBy(
  crosswalk.rows.flatMap(row => row.relationIds), id => id)).map(([id, rows]) => [id, rows.length]))
show("Coverage references (rows can cite several relations)", counts)

const needle = closeout.preparedNeedle
assert.equal(needle.ordinal, 2)
assert.equal(needle.cage, "inscription-letter-18")
const { monitor, seat, foot, normal } = needle.geometry.native
const seatOffset = sub(seat, foot)
near(dot(sub(seat, monitor), normal), 2)
same(foot, sub(seat, scale(normal, 2)))
same(point(seat), needle.reciprocal.signed.seat)
const bearings = read(hall + "gobbs-cr143-framing/bearings.json")
const rows = bearings.doors.map(({ id, yaw, basis, first, origin }) => {
  const [u, v, n] = basis
  const bearing = unit(sub(first, origin))
  same(bearing, n)
  near(yaw, Math.atan2(bearing[0], bearing[2]) * 180 / Math.PI)
  same(cross(u, v), n)
  const components = basis.map(axis => dot(seatOffset, axis))
  same(convert(components, [0, 0, 0], basis), seatOffset)
  const mapped = basis.map(direction)
  same(cross(mapped[0], mapped[1]), mapped[2])
  return { id, yaw, components }
})
assert.equal(rows.length, 8)
show("Camera frames and local components of the +2 u Monitor-to-Seat normal", rows)
for (const edge of closeout.ordinaryFiniteEdges.ribbonEdges) {
  assert.deepEqual(edge.ordered_opening, [])
  assert.equal(edge.bar.distinctContacts, 0)
  assert.equal(edge.seam.distinctContacts, 0)
}
show("Filed Road edges", closeout.ordinaryFiniteEdges.ribbonEdges.map(edge => edge.bar.nearest.residual))

const registeredHere = read("priv/grounding/nineteenth-registration.json").planes
  .find(plane => plane.id === "constitutional:HERE")
const tamp = add(registeredHere.center, registeredHere.v)
near(length(registeredHere.v), 1)
same(inverse(point(tamp)), tamp)
show("Square → TAMP OUT", { a: [registeredHere.center, tamp], b: [point(registeredHere.center), point(tamp)] })

const trials = read("priv/grounding/twentieth/cr026-footing-trials.json").sections
const trialFrames = trials.map(trial => {
  const [p, q, , s] = trial.corners_A
  const u = unit(sub(q, p))
  const v = unit(sub(s, p))
  near(length(sub(q, p)), 0.25)
  near(length(sub(s, p)), 0.25)
  same(cross(u, v), trial.ordered_normal_A)
  same(point(trial.center_A), trial.center_B)
  trial.corners_A.forEach((corner, i) => same(inverse(trial.corners_B[i]), corner))
  assert.equal(trial.mounted_support, null)
  return { source: trial.source, center: trial.center_A, u, v,
    normal: trial.ordered_normal_A, margin: trial.prepared_footprint_margin }
})
show("Two prepared Footing frames", trialFrames)
for (const layout of closeout.preparedFooting) {
  assert.equal(layout.variants.length, 4)
  assert.ok(layout.unchanged && layout.returned && layout.stale)
  for (const variant of layout.variants) {
    assert.equal(variant.refused, true)
    assert.equal(variant.mounted, null)
    assert.equal(variant.receipt, null)
    if (variant.relation === "within") assert.ok(variant.interval)
    else assert.equal(variant.interval, null)
  }
}
show("Footing arrangement controls", closeout.preparedFooting[0].variants)

const profileB = opened.profiles.find(profile => profile.input === "touch")
const [chartA, chartB] = profileB.operands
const [entry] = chartB.tableEntryCut
const [exit] = chartB.tableExitCut
const [entryMid, exitMid] = [midpoint(...entry.ends), midpoint(...exit.ends)]
const transverse = chartB.tableDirection
const center = chartB.receiver.corners.reduce((p, q) => add(p, scale(q, 0.25)), [0, 0, 0])
const axes = chartB.receiver.basis
const lead = sub(chartB.two.point, chartB.here.point)
near(dot(lead, transverse), 0)
near(dot(sub(entryMid, chartB.here.point), transverse), 0.605)
near(dot(sub(exitMid, entryMid), transverse), 0.04)
near(length(sub(...entry.ends)), 1.455952433670218)
near(length(sub(...exit.ends)), 1.455952433670218)
same(inverse(entryMid), midpoint(...chartA.tableEntryCut[0].ends))
same(inverse(exitMid), midpoint(...chartA.tableExitCut[0].ends))
const entryLocal = project(entryMid, center, axes)
const exitLocal = project(exitMid, center, axes)
near(entryLocal[2], 0)
near(exitLocal[2], 0)
near(entryLocal[0], exitLocal[0])
near(exitLocal[1] - entryLocal[1], -0.04)
assert.equal(profileB.turn, 0)
assert.equal(profileB.prospective, null)
assert.equal(profileB.newOccupancy, 0)
assert.equal(profileB.materialReceipt, null)
assert.equal(profileB.tone, null)
show("B transverse same-rim comparison", { entryMid, exitMid, entryLocal, exitLocal,
  entryA: inverse(entryMid), exitA: inverse(exitMid), axes })

const returned = tick.ticks.find(row => row.direction === "reverse")
const forward = tick.ticks.find(row => row.direction === "forward")
const terminal = returned.roadSegment[1]
const terminalTangent = unit(sub(...returned.roadSegment.slice().reverse()))
const terminalSubarc = sub(terminal, scale(terminalTangent, 0.01))
near(length(sub(terminal, terminalSubarc)), 0.01)
same(inverse(point(terminalSubarc)), terminalSubarc)
show("TURN 2 Road last .01", { station: returned.realized.previous - 0.01,
  a: [terminalSubarc, terminal], b: [point(terminalSubarc), point(terminal)] })

const archived = read(hall + "gobbs-cr089/verification.json").native.charts[0]
const tipPatch = archived.electedPointer.native
near(length(sub(...tipPatch)), 0.01)
near(length(sub(archived.electedPointer.tip, archived.nativePin)), 2.322380869407309)
near(length(sub(archived.alongside.toward, archived.alongside.from)), 0.01)
show("Earlier Pointer and Glass-adjacent extent", { tipPatch, pointerGap: archived.electedPointer.pin_distance,
  glassAlongside: archived.alongside })

const gauge = forward.gaugePose
const gaugeLength = length(sub(...gauge.section))
const separation = length(sub(terminal, forward.roadSegment[0]))
near(separation - gaugeLength, closeout.conditionalGaugeBound.anyRigidPairLowerBound)
const [lower, upper] = gauge.seat_back.bounds
const back = [0, 0, 1]
const skins = [lower, upper]
const gaugeParameters = skins.map(skin => measure(...gauge.section, skin, back))
const gaugeContacts = gaugeParameters.map(t =>
  add(gauge.section[0], scale(sub(gauge.section[1], gauge.section[0]), t)))
for (const p of gaugeContacts) {
  assert.ok(p[0] > lower[0] && p[0] < upper[0] && p[1] > lower[1] && p[1] < upper[1])
  same(inverse(point(p)), p)
}
near(upper[2] - lower[2], 0.06)
assert.ok(gaugeParameters[0] >= 0 && gaugeParameters[1] <= 1)
const probes = tick.ticks.map(row => {
  const params = skins.map(skin => measure(...row.roadSegment, skin, back))
  assert.ok(params.every(t => t < 0 || t > 1))
  assert.equal(row.stationArrival, null)
  near(Math.abs(row.realized.displacement), 0.00003125)
  return { direction: row.direction, params, realized: row.realized }
})
show("Fixed Gauge entry/exit and comparison with the two realized ticks", { gaugeLength,
  separation, gapBound: separation - gaugeLength,
  gaugeParameters, gaugeContacts, gaugeB: gaugeContacts.map(point), probes })

const sacral = read(hall + "gobbs-two-zero-pittoning/qualification.json").native
const zero = sacral.A.zero
const { left_hip: left, right_hip: right, sacral: pivot } = zero.lower.bodily
const ground = zero.lower.through_sacral.at(-1)
const across = unit(sub(right, left))
const sacralEdge = sub(pivot, left)
const toward = unit(sub(sacralEdge, scale(across, dot(sacralEdge, across))))
const bodyFrame = [across, toward, cross(across, toward)]
const landmarks = [left, right, pivot, ground, zero.lower.native_mouth, zero.upper.native_eye]
for (const landmark of landmarks) {
  const local = project(landmark, pivot, bodyFrame)
  same(convert(local, pivot, bodyFrame), landmark)
  same(local, project(point(landmark), point(pivot), bodyFrame.map(direction)))
}
const investigation = sacral.A.fitment.conjoint_investigation
const stock = investigation.trial.stock
near(length(sub(...stock.ends)), stock.length)
assert.equal(stock.isolated_sleeve.installed, null)
assert.equal(stock.occupied_pan_centerline, null)
show("TEN shaft trial", { ends: stock.ends, endsB: stock.ends.map(point),
  length: stock.length, bore: stock.maximum_radius_from_faces })
const support = investigation.support
const [a, b, c] = [left, right, pivot].map(([x, , z]) => [x, support.point[1], z])
const normalSupport = unit(cross(sub(b, a), sub(c, a)))
const line = sub(pivot, ground)
const parameter = (a[1] - ground[1]) / line[1]
const penetration = add(ground, scale(line, parameter))
same(penetration, support.point)
const margins = [[a, b], [b, c], [c, a]].map(([p, q]) =>
  dot(sub(penetration, p), unit(cross(normalSupport, sub(q, p)))))
margins.forEach((value, i) => near(value, support.support_edge_margins[i]))
assert.ok(margins[1] < 0 && margins[2] < 0)
same(point(zero.lower.native_mouth), sacral.B.zero.lower.native_mouth)
show("TEN body frame, finite support and adverse margins", { bodyFrame, bFrame: bodyFrame.map(direction),
  sides: zero.lower.bodily.sides, parameter, penetration, margins,
  groundToSacral: length(line), lowerToSacral: length(sub(zero.lower.native_mouth, pivot)),
  mouthB: point(zero.lower.native_mouth) })

// Existing Work ledger comparator counts marks; it does not debit the Road or Bobbin.
const work = read("priv/grounding/work-ledger.json")
const { start, increment, unit: measureUnit } = work.programInput
assert.equal(measureUnit, work.records[0].unit)
assert.equal(start + increment, 7)
assert.equal(work.records[0].observed - (start + increment), 1)
console.log("All source-bound comparisons passed")
