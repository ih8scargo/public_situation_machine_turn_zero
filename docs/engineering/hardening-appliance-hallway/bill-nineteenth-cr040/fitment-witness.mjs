import assert from 'node:assert/strict'
import {execFileSync} from 'node:child_process'
import {writeFileSync} from 'node:fs'

const hallway = 'docs/engineering/hardening-appliance-hallway'
const architecture = 'docs/architecture/inspectioning/one-working-machine'
const sources = {
  original: ['340da2dc08f817fb61526d3387e5a00c5b8fabc3', hallway + '/bill-eighteenth-ready-to-pretend/projectioning.json'],
  continuation: ['544e66f0faafae9a8a27d0d4b9c6965b0709c033', hallway + '/bill-eighteenth-geometry-stabilization/evidence.json'],
  complementary: ['f8ee50b4f4ca41a68063516d795e8ac142ea7935', hallway + '/bill-eighteenth-complementary-engineering/operands.json'],
  peer: ['9335001f25d9d726a9764ad53bb47c0a9ea047ea', hallway + '/gobbs-cr034-tenth-datum/verification.json'],
  currentCustody: ['ca1918e8cffc374a0a50ac61f1e1b5887e19c33c', hallway + '/gobbs-cr038-operative-stringing/verification.json'],
  stringing: ['165f2877aa0771c3a9e296a051338bfd151bd373', hallway + '/bill-nineteenth-cr037/joint-witness.json'],
  secondXT: ['6167f51d339917d943bf7f4957f1006118cec5b9', hallway + '/bill-eighteenth-yellow-deconfliction/second-xt-correspondencing.json'],
  woven: ['ac7c4101ab41fe99f0b779015bfa6cedacbc2ada', 'docs/visual-witnesses/snail-weave/two-woven-turns.json'],
  composition: ['19a1b5888a2cf32e3b5c040975c7ede898fe504e', architecture + '/composition.json'],
  operation: ['19a1b5888a2cf32e3b5c040975c7ede898fe504e', architecture + '/operating-witness.json'],
  collar: ['19a1b5888a2cf32e3b5c040975c7ede898fe504e', 'priv/grounding/twentieth/lawful-relationings.json']
}
const read = ([commit, path]) => JSON.parse(execFileSync('git', ['show', commit + ':' + path], {maxBuffer: 16 * 1024 * 1024}))
const original = read(sources.original)
const continuation = read(sources.continuation)
const complementary = read(sources.complementary)
const current = read(sources.peer).isolatedTwoTurns
const stringing = read(sources.stringing)
const custodyReturn = read(sources.currentCustody)
const currentCustody = custodyReturn.isolated
const secondXT = read(sources.secondXT)
const [wovenFirst, wovenSecond] = read(sources.woven).state.turns
const operation = read(sources.operation)
const collar = read(sources.collar).piece.fittings.sail[0].slice(0, 4)

const add = (a, b) => a.map((x, i) => x + b[i])
const scale = (v, s) => v.map(x => x * s)
const sub = (a, b) => add(a, scale(b, -1))
const dot = (a, b) => a.reduce((sum, x, i) => sum + x * b[i], 0)
const cross = ([x, y, z], [a, b, c]) => [y*c-z*b, z*a-x*c, x*b-y*a]
const norm = v => Math.hypot(...v)
const unit = v => scale(v, 1 / norm(v))
const toB = ([x, y, z]) => [x + 3, z + 5.02, .4 - y]
const toA = ([x, y, z]) => [x - 3, .4 - z, y - 5.02]
const directionB = ([x, y, z]) => [x, z, -y]
const near = (actual, expected) => assert.ok(Math.abs(actual - expected) < 1e-10, `${actual} ≠ ${expected}`)
const nearPoint = (actual, expected) => near(norm(sub(actual, expected)), 0)

function incidence(origin, direction, [corner, right, , top]) {
  const u = sub(right, corner)
  const v = sub(top, corner)
  const normal = unit(cross(u, v))
  const signed = dot(direction, normal)
  assert.ok(Math.abs(signed) > 1e-10)
  const parameter = dot(sub(corner, origin), normal) / signed
  const point = add(origin, scale(direction, parameter))
  const offset = sub(point, corner)
  const uv = [dot(offset, u) / dot(u, u), dot(offset, v) / dot(v, v)]
  return {point, normal, signed, parameter, uv, inside: parameter > 0 && uv.every(x => x >= 0 && x <= 1)}
}

function closestOnSegment(point, [from, to]) {
  const axis = sub(to, from)
  const parameter = Math.min(1, Math.max(0, dot(sub(point, from), axis) / dot(axis, axis)))
  const closest = add(from, scale(axis, parameter))
  const residual = sub(point, closest)
  return {parameter, closest, residual, distance: norm(residual)}
}

const [first, second] = stringing.prior_signed_receipts.receipts
assert.equal(wovenFirst.addresses[1], wovenSecond.addresses[0])
assert.equal(wovenFirst.interval[1], wovenSecond.interval[0])
assert.deepEqual(first.tail.A.point, second.predecessor.tail)
assert.equal(first.material, second.predecessor.material)
assert.equal(first.revision, second.head_authored_predecessor.revision)
assert.equal(second.predecessor.turn, 1)
assert.equal(first.head_source, second.head_source)
const earlier = continuation.receiptSummary
nearPoint(first.tail.A.point, earlier[0].terminal)
nearPoint(second.tail.A.point, earlier[1].terminal)
assert.equal(earlier[0].material, earlier[1].predecessor.material)
assert.equal(current.repeatSafe, true)
assert.equal(current.reorderedAndRecomputed.retainedTurn, 1)
assert.equal(current.reorderedAndRecomputed.currentLockRetained, true)
assert.match(current.reorderedAndRecomputed.reordered, /current signed Cross LOCK/)
const [custodyFirst, custodySecond] = currentCustody.custody
assert.deepEqual(custodySecond.preceding, custodyFirst.result)
assert.equal(currentCustody.peerReceiptExact, true)
assert.equal(currentCustody.reconstructed, true)
assert.notEqual(custodyFirst.chaining.road.registration, custodySecond.chaining.road.registration)
for (const receipt of currentCustody.custody) {
  assert.equal(receipt.stringing.appointment, first.road.receivingAddress[0])
  assert.equal(receipt.stringing.extent, 1.5)
  assert.equal(receipt.stringing.physicalIssue, null)
  assert.equal(receipt.stringing.physicalGather, null)
  assert.equal(receipt.chaining.physicalSecuring, null)
  assert.equal(receipt.v15.ordinaryCorrespondence, null)
  assert.equal(receipt.chaining.disposition, 'retained computational reservation')
  nearPoint(receipt.humanDatum.tail.point, second.tail.A.point)
  nearPoint(receipt.chaining.terminal, second.tail.A.point)
}

const {eye, direction} = current.optical.A
const successorCorners = continuation.incidence.successorCorners
const glassCorners = original.glass.glass.face
const currentFace = incidence(eye, direction, successorCorners)
const oppositeFace = incidence(toB(eye), directionB(direction), successorCorners.map(toB))
const glass = incidence(eye, direction, glassCorners)
const glassB = incidence(toB(eye), directionB(direction), glassCorners.map(toB))
const staleChart = incidence(eye, direction, complementary.preparedB.corners.map(toA))
for (const contact of [currentFace, oppositeFace, staleChart]) {
  assert.equal(contact.inside, true)
  nearPoint([...contact.uv, 0], [.5, .5, 0])
}
nearPoint(currentFace.point, first.tail.A.point)
nearPoint(currentFace.point, toA(oppositeFace.point))
near(currentFace.parameter, 3.2506250608729483)
assert.equal(glass.inside, false)
assert.equal(glassB.inside, false)
nearPoint(glass.point, toA(glassB.point))
near(glass.point[0], 5.413053190864226)
assert.ok(glass.parameter < currentFace.parameter)

const cob = [6, 4, -2]
const bendExit = [6, 4.10, -1.90]
const pickup = [6, 4.10, -1]
const seam = original.glass.glass.edge
const upperA = closestOnSegment(pickup, seam)
const upperB = closestOnSegment(toB(pickup), seam.map(toB))
nearPoint(upperA.residual, [1, 1.70, 0])
nearPoint(directionB(upperA.residual), upperB.residual)
const road = continuation.roadPathA
const samples = road.slice(1).map((point, i) => closestOnSegment(pickup, [road[i], point]))
const closestRoad = samples.reduce((a, b) => a.distance < b.distance ? a : b)
assert.ok(closestRoad.distance > 2)
const turningAxis = unit(sub(...secondXT.axis_line.toReversed()))
const [u, v, n] = secondXT.plane_a.basis
const quarter = cross(turningAxis, u)
nearPoint(turningAxis, v)
nearPoint(quarter, scale(n, -1))
nearPoint(cross(turningAxis, quarter), scale(u, -1))
near(dot(turningAxis, stringing.workshop_upper.axis), 0)
const orientations = secondXT.comparison.presented.map(pose => ({
  degrees: pose.signed_angle, transverseA: pose.transverse_a, normalA: pose.normal_a,
  vertexInReceivingChart: pose.receiver_chart[0], inverseResidual: pose.exact_return_residual
}))
near(orientations.find(pose => pose.degrees === 90).vertexInReceivingChart[2], -.32)
near(orientations.find(pose => pose.degrees === -90).vertexInReceivingChart[2], .32)

const pan = operation.route.native.refusals[0]
near(pan.margin, -.15)
const valve = operation.route.ribbon[16].vertices
const valveAxis = [0, 1, 0]
near(Math.abs(dot(valveAxis, unit(cross(sub(valve[1], valve[0]), sub(valve[3], valve[0]))))), 1)
near(dot(valveAxis, unit(cross(sub(collar[1], collar[0]), sub(collar[3], collar[0])))), 0)
const center = read(sources.composition).center
nearPoint(center, [4.5, 3, -2.5])
const result = {
  sources,
  chronology: {
    wovenSharedAddress: wovenFirst.addresses[1], wovenSharedFraction: wovenFirst.interval[1],
    earlier, acquired: [first, second].map(r => ({
      turn: r.turn, file: earlier[r.turn - 1].authoredFile, revision: r.revision, material: r.material,
      predecessor: r.predecessor, authoredHeadPredecessor: r.head_authored_predecessor,
      cageHeadSource: r.head_source, address: r.road.receivingAddress, A: r.tail.A, B: r.tail.B,
      basis: r.tube.basis, road: r.road
    })),
    archway: current.archway, staleSweepReadback: current.reorderedAndRecomputed
  },
  operativeCustody: {
    executable: custodyReturn.executable,
    peerReceiptExact: currentCustody.peerReceiptExact,
    reconstructed: currentCustody.reconstructed,
    reorderedRefusal: currentCustody.reorderedRefusal,
    receipts: currentCustody.custody.map(r => ({
      term: r.term, preceding: r.preceding, result: r.result, receiver: r.receiver,
      head: r.humanDatum.head, tail: r.humanDatum.tail, stringing: r.stringing,
      chaining: r.chaining, v15: r.v15
    }))
  },
  regarding: {
    centralTargetA: center, centralTargetBComparison: toB(center),
    fixedTableCameraA: original.optics.invariant_camera, fixedTableCameraB: toB(original.optics.invariant_camera),
    structuralTableTargetA: original.optics.structural_table, finishedTableA: original.optics.finished_table,
    situatedCameraFiniteTarget: original.camera.limit_a.image.point,
    representedEye: original.glass.eye, independentLight: original.glass.light, crossA: original.cross,
    zeroAndHalf: continuation.zeroAndHalf, precedingEyeA: eye, precedingDirectionA: direction,
    precedingEyeB: toB(eye), precedingDirectionB: directionB(direction), successorCorners,
    currentFace, oppositeFace, staleChart, glassCorners, glass, glassB,
    signedInverseResidual: norm(sub(toA(oppositeFace.point), currentFace.point)),
    separatelyFiledSuccessorCameraPose: complementary.receivingSightRayB
  },
  material: {
    historicalUpper: {cob, bendExit, pickup, sectionAcross: .12, sectionGauge: .02, seam,
      bore: stringing.workshop_bore, signedBend: stringing.workshop_upper, comparisonA: upperA, comparisonB: upperB},
    acquiredRoad: {road, terminalTangents: continuation.roadTangents, closestToHistoricalPickup: closestRoad},
    pan, physicalReceipt: original.same_pocketing_prior_eye_comparison.terminal_transport.landing_receipt,
    valveAndCollar: {valve, nativeClothSection: collar, valveEntry: 1, transportedCollarIncidence: 0},
    twist: {axisLineA: secondXT.axis_line, axisA: turningAxis, axisB: directionB(turningAxis),
      zeroA: u, orientations, receivingComparisonA: secondXT.plane_a.corners,
      comparisonClothA: secondXT.cloth, historicalHorn: secondXT.historical_horn, guards: secondXT.guards}
  }
}
const target = new URL('./fitment-witness.json', import.meta.url)
const rendered = JSON.stringify(result, null, 2) + '\n'
if (process.argv.includes('--write')) writeFileSync(target, rendered)
else process.stdout.write(rendered)
