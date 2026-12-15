import assert from 'node:assert/strict'
import {execFileSync} from 'node:child_process'
import {createHash} from 'node:crypto'

const hall = 'docs/engineering/hardening-appliance-hallway'
const build = 'b568a9e275df633fc13dfba166767c2a9c6eaf7f'
const commission = ['9d01898835acc8d3425792c9971eb32c7a3c8aa6', hall + '/conjoined-regarding.md']
const sources = {
  centered: ['8bdf283b603b51015daf4bdc0f449924dfbb0239', hall + '/bill-nineteenth-cr043/purchasing-witness.json'],
  calibration: ['d940eebb3b6dd4cda2a17a130f176929230a1f64', hall + '/bill-eighteenth-yellow-deconfliction/restanding-calibration-framing.json'],
  footings: ['50d23cbcfe07ce81bf7af2a9bdc19753035b96ff', hall + '/bill-nineteenth-cr024/ready-witness.json'],
  lilyWorkshop: ['9df3cb1e1013f75f449c704d8921951567470f86', hall + '/one-appliance/workshop-needle-collar/operationing.md'],
  soundReadiness: ['d5d4c8e6e2a703df38f888d61c44386dd1395d0a', hall + '/gobbs-cr042-resounding-readiness/verification.json'],
  gobbs44: ['07c6899336d7998bdf6517a26d9671b0b1e8a95b', hall + '/gobbs-cr044-conjoint-receiving/verification.json'],
  receivingProducer: ['c45ed02bca452189866c92cdf5de8ef1c682e5a9', 'lib/public_situation_machine_turn_zero/architecture/resounding_receiver.ex'],
  geometry: [build, 'priv/grounding/twentieth/twentieth-c-relationings.json'],
  invariantRead: [build, 'lib/public_situation_machine_turn_zero/architecture/projectioning_manifold.ex'],
  nativeBar: [build, 'lib/public_situation_machine_turn_zero/architecture/at_rest_on_on.ex'],
  stock: [build, 'docs/architecture/inspectioning/machine-atlas/source-world.json'],
  perchTrial: [build, 'docs/architecture/inspectioning/machine-atlas/third/perch-plates/measurements.json'],
  responsive: [build, 'priv/grounding/eighteenth/responsive-registration.json'],
  nativePerch: [build, 'lib/public_situation_machine_turn_zero/architecture/ninth_perch.ex'],
  middleU: [build, 'docs/architecture/constitutional-invariants/helical-next-enrichment/proposal.json'],
  earline: ['eb8d814655d2339f02ae0d433538a3b7f10de67d', 'docs/architecture/inspectioning/earline-cr045/concordance.md']
}
const read = ([ref, path]) => execFileSync('git', ['show', ref + ':' + path], {maxBuffer: 16 * 1024 * 1024})
const json = source => JSON.parse(read(source))
const prior = json(sources.centered)
const footing = json(sources.footings)
const calibration = json(sources.calibration)
const geometry = json(sources.geometry)
const barReturn = json(sources.soundReadiness)
const gobbs44 = json(sources.gobbs44)
assert.equal(gobbs44.build, sources.receivingProducer[0])
const receiving = gobbs44.isolated.centeredReceiving
assert.equal(receiving.mounting, null)
assert.equal(gobbs44.isolated.deviceReturn.exactCustody, true)
assert.match(read(sources.receivingProducer).toString(), /directed_projection: nil/)
const {bar, twist} = barReturn.preparedSignedFitment
assert.equal(barReturn.build, build)
assert.equal(bar.middle.glyph, 'U')
assert.equal(bar.middle.index, 13)
assert.deepEqual(bar.middle.interval, [.48, .52])
assert.equal(bar.extents.ordered_signed_measure, null)
assert.equal(twist.applied, false)
assert.match(read(sources.lilyWorkshop).toString(), /two little lily-pad localities, with the large bump toward the first/i)
assert.match(read(sources.invariantRead).toString(), /from_seam\(middle, @toward_here\)/)
assert.match(read(sources.nativePerch).toString(), /Both finite openings must receive/)
assert.match(read(sources.middleU).toString(), /middle U carries the 135° Lettering office/)
assert.match(read(sources.earline).toString(), /Gallery-floor Mixing Region/)

const add = (a, b) => a.map((x, i) => x + b[i])
const scale = (v, s) => v.map(x => x * s)
const sub = (a, b) => add(a, scale(b, -1))
const dot = (a, b) => a.reduce((total, x, i) => total + x * b[i], 0)
const norm = v => Math.hypot(...v)
const unit = v => scale(v, 1 / norm(v))
const cross = ([x, y, z], [a, b, c]) => [y*c-z*b, z*a-x*c, x*b-y*a]
const aToB = ([x, y, z]) => [x+3, z+5.02, .4-y]
const bToA = ([x, y, z]) => [x-3, .4-z, y-5.02]
const vectorB = ([x, y, z]) => [x, z, -y]
const near = (a, b) => assert.ok(Math.abs(a-b) < 1e-10, `${a} versus ${b}`)
const same = (a, b) => near(norm(sub(a, b)), 0)

function paired(point) {
  return {A: point, B: aToB(point), inverseResidual: norm(sub(point, bToA(aToB(point))))}
}

const pointOn = (line, t) => add(line.from, scale(line.direction, t))

function linePlane(line, point, normal) {
  const incidence = dot(line.direction, normal)
  const signedOriginOffset = dot(sub(line.from, point), normal)
  if (Math.abs(incidence) <= 1e-10) {
    return {incidence, signedOriginOffset, parameter: null, point: null, withinNativeInterval: false}
  }
  const parameter = -signedOriginOffset / incidence
  const hit = pointOn(line, parameter)
  return {incidence, signedOriginOffset, parameter, point: hit,
    withinNativeInterval: parameter >= -1e-10 && parameter <= line.length + 1e-10}
}

function pairedLinePlane(line, point, normal) {
  const A = linePlane(line, point, normal)
  const B = linePlane({...line, from: aToB(line.from), direction: vectorB(line.direction)}, aToB(point), vectorB(normal))
  near(A.incidence, B.incidence)
  near(A.signedOriginOffset, B.signedOriginOffset)
  if (A.point) {
    near(A.parameter, B.parameter)
    same(A.point, bToA(B.point))
  } else assert.equal(B.point, null)
  return {A, B, residual: A.point ? norm(sub(A.point, bToA(B.point))) : null}
}

function fromSeam(seam, inward, axis, extent) {
  const normal = cross(axis, inward)
  const center = add(seam, scale(inward, extent / 2))
  const corners = [[-1,-1],[1,-1],[1,1],[-1,1]].map(([u,v]) =>
    add(center, add(scale(axis, u*extent/2), scale(inward, v*extent/2))))
  return {center: paired(center), basisA: [axis, inward, normal], basisB: [axis, inward, normal].map(vectorB),
    cornersA: corners, cornersB: corners.map(aToB)}
}

const centered = prior.fitment.centeredReceiver
const tail = centered.point.A
const [U,V,N] = centered.gaugeBasisA
const axis = unit(sub(centered.axisLineA[1], centered.axisLineA[0]))
same(axis, V)
const workingBarAxis = [1,0,0]
const guide = geometry.seam.halfSections[0].path[0]
near(dot(axis, workingBarAxis), 0)
const extent = 4
const here = fromSeam(guide, [0,0,-1], workingBarAxis, extent)
const monitor = fromSeam(guide, [0,-1,0], workingBarAxis, extent)
const staging = fromSeam(guide, geometry.direction.out.bearing, workingBarAxis, extent)
near(dot(here.basisA[2], monitor.basisA[2]), 0)
const table = prior.purchasing.five.three.A
const tableUp = {from: table, direction: geometry.direction.up.bearing, length: 1}
const localOut = {from: geometry.direction.out.from, direction: geometry.direction.out.bearing, length: 1}
same(pointOn(localOut, 1), geometry.direction.out.toward)
same(pointOn(tableUp, 1), [6,4,-2])

const hands = centered.twistControl.filter(row => Math.abs(row.degrees) === 90).map(row => {
  same(row.normalA, scale(U, Math.sign(row.degrees)))
  const up = pairedLinePlane(tableUp, tail, row.normalA)
  const out = pairedLinePlane(localOut, tail, row.normalA)
  assert.equal(up.A.point, null)
  assert.equal(out.A.withinNativeInterval, true)
  assert.ok(Math.abs(up.A.signedOriginOffset) > .1)
  const offset = sub(out.A.point, tail)
  const transverseRead = [dot(offset, row.transverseA), dot(offset, V), dot(offset, row.normalA)]
  near(transverseRead[2], 0)
  const filedEyeDirection = unit(sub(tail, prior.resolutioning.precedingEye.A))
  const candidateAxisDot = dot(centered.candidateDirectionA, row.normalA)
  const filedEyeAxisDot = dot(filedEyeDirection, row.normalA)
  assert.ok(candidateAxisDot * filedEyeAxisDot < 0)
  return {degrees: row.degrees, candidateAxisDot, filedEyeAxisDot, normalA: row.normalA, normalB: row.normalB,
    transverseA: row.transverseA, transverseB: row.transverseB,
    markedDepth: row.vertexInReceivingChart[2], up, out, outContactInIntermediateBasis: transverseRead}
})
same(hands[0].out.A.point, hands[1].out.A.point)
near(hands[0].out.A.incidence, -hands[1].out.A.incidence)
near(hands[0].markedDepth, -.32)
near(hands[1].markedDepth, .32)
const nativeGauge = receiving.gauge
same(nativeGauge.a.point, tail)
same(nativeGauge.b.point, aToB(tail))
near(nativeGauge.a.signed, centered.candidateIncidence)
near(nativeGauge.b.signed, centered.candidateIncidence)
near(nativeGauge.prior_eye_signed, centered.eyeIncidence)
near(nativeGauge.material_presentation.a.positive_mark_depth, hands[0].markedDepth)
near(nativeGauge.material_presentation.a.negative_mark_depth, hands[1].markedDepth)
const terminal = centered.twistControl.filter(row => Math.abs(row.degrees) === 180)
for (const reading of terminal) same(reading.normalA, scale(N, -1))
const fromBarToTail = sub(tail, bar.pivot)
const fromGuideToBar = sub(bar.pivot, guide)
const barToTailLocal = [dot(fromBarToTail,U),dot(fromBarToTail,V),dot(fromBarToTail,N)]
const barToTailOrthogonal = norm(sub(fromBarToTail, scale(axis, dot(fromBarToTail, axis))))
const padCases = footing.workshop_footings.finite_sections.map(p => {
  same(aToB(p.center_A), p.center_B)
  for (let i=0; i<p.corners_A.length; i++) same(aToB(p.corners_A[i]),p.corners_B[i])
  near(norm(sub(p.corners_A[1],p.corners_A[0])), .25)
  near(norm(sub(p.corners_A[2],p.corners_A[1])), .25)
  return p
})
assert.equal(footing.workshop_footings.mounted_map, null)
assert.equal(footing.workshop_footings.lily_identity_and_bump, null)

// The mounted Flat and the older upper optical perch have different originating points.
const world = json(sources.stock)
const trial = json(sources.perchTrial).perchTrial
const perchStock = json(sources.responsive).screens.perch
const [[left, , front], , [right, crown]] = perchStock
const [[axleLeft], [axleRight]] = world.stock['cb:square-axle'].bounds
const [[, , monitorFront], [, monitorTop, monitorBack]] = world.stock['cb:monitor'].bounds
const stile = axleRight - axleLeft
const readBottom = monitorTop + 2 * stile
const readTop = crown - stile
const rectangle = (l, r, b, t, z) => [[l,b,z], [r,b,z], [r,t,z], [l,t,z]]
const readable = rectangle(axleLeft-stile, left+stile, readBottom, readTop, front)
const nearOpening = rectangle(axleLeft, right-3*stile, readBottom, readTop, front)
const farOpening = rectangle(axleLeft, right-3*stile, readBottom, readTop, front+stile)
const mountedReadOrigin = scale(add(readable[0], readable[2]), .5)
same(mountedReadOrigin, [1.97,3.91,-1])
const eye = prior.resolutioning.representedEye
const [[worldLeft], [worldRight, worldTop, eighthZ]] = world.eight
const eighth = [(worldLeft+worldRight)/2, worldTop-Math.abs(trial.ray.delta[1]), eighthZ]
const perch = sub(eighth, trial.ray.delta)
same(perch, trial.origin)
same(eighth, trial.opening)
const atDepth = (point, z) => add(eye, scale(sub(point, eye), (z-eye[2])/(point[2]-eye[2])))
const nearAtEight = nearOpening.map(p => atDepth(p, eighthZ))
const farAtEight = farOpening.map(p => atDepth(p, eighthZ))
const commonEight = rectangle(Math.max(nearAtEight[0][0],farAtEight[0][0]),
  Math.min(nearAtEight[2][0],farAtEight[2][0]), Math.max(nearAtEight[0][1],farAtEight[0][1]),
  Math.min(nearAtEight[2][1],farAtEight[2][1]), eighthZ)

function finiteFace(from, toward, corners) {
  const u = sub(corners[1], corners[0])
  const v = sub(corners[3], corners[0])
  const plane = linePlane({from, direction: sub(toward,from), length: 1}, corners[0], unit(cross(u,v)))
  const delta = sub(plane.point, corners[0])
  const uv = [dot(delta, u)/dot(u,u), dot(delta, v)/dot(v,v)]
  return {...plane, uv, inside: uv.every(a=>a>=0 && a<=1)}
}
const reverseEye = [farOpening, nearOpening].map(face => finiteFace(eighth, eye, face))
const down = [nearOpening, farOpening, commonEight].map(face => finiteFace(perch, eighth, face))
assert.ok(reverseEye.every(h => h.inside && h.withinNativeInterval))
assert.deepEqual(down.map(hit=>hit.inside && hit.withinNativeInterval), [false,false,true])
const outAtNativeNinth = pairedLinePlane(localOut, nearOpening[0], [0,0,1])
near(outAtNativeNinth.A.parameter, 0)
assert.equal(finiteFace(localOut.from, pointOn(localOut,1), nearOpening).inside, false)

const result = {
  authority: {commit: commission[0], path: commission[1],
    sha256: createHash('sha256').update(read(commission)).digest('hex')},
  sources,
  referenceGeometry: {
    originalHere: geometry.here, reliableHere: here, reliableMonitor: monitor, staging, seamGuide: paired(guide),
    tableUp, localOut, directionsDot: dot(tableUp.direction, localOut.direction),
    tableUpB: {from: aToB(tableUp.from), direction: vectorB(tableUp.direction)},
    localOutB: {from: aToB(localOut.from), direction: vectorB(localOut.direction)},
    oldPerch: geometry.seam.perch, eighthPhase: geometry.seam.eighth, sourceTenthCorner: geometry.seam.tenthCorner,
    fixedCenter: prior.resolutioning.fixedCenter, fixedTableCamera: prior.resolutioning.tableCamera
  },
  regardingNinth: {
    mountedReadOrigin: paired(mountedReadOrigin), readable, stockThickness: monitorBack-monitorFront,
    actualNearAndFarOpenings: [nearOpening, farOpening], commonEight, historicalPerch: paired(perch),
    eighth: paired(eighth), downDirectionA: unit(trial.ray.delta), downDirectionB: vectorB(unit(trial.ray.delta)),
    down, reverseEye, outAtNativeNinth, actualTenthMaterialReceiver: null
  },
  intermediate: {
    tail: paired(tail), axisLineA: centered.axisLineA, axisLineB: centered.axisLineA.map(aToB),
    gaugeBasisA: [U,V,N], gaugeBasisB: [U,V,N].map(vectorB), fixedCandidateIncidence: centered.candidateIncidence,
    fixedPriorEyeIncidence: centered.eyeIncidence, receiverUV: centered.uv,
    hands, terminal, explicitApproachingHand: null, fittedBumpMapping: null, signedMovingSection: null
  },
  onOn: {bar, fixedGuideToBarA: fromGuideToBar, fixedGuideToBarB: vectorB(fromGuideToBar),
    barToTailA: fromBarToTail, barToTailB: vectorB(fromBarToTail), barToTailLocal,
    orthogonalOffsetToTailAxis: barToTailOrthogonal,
    stagedStations: prior.fitment.stations, nativeReadStillHeld: twist},
  bumpsAndPads: {
    offices: {big: 'UP from Table', little: 'OUT FROM HERE'},
    orderedCalibration: [0,1,4,5],
    registeredEndpoints: calibration.registered_boundary_endpoints, workshopPads: padCases,
    localSnail: footing.native_snail, mountedMap: footing.workshop_footings.mounted_map
  },
  currentNativeReadback: {executable: gobbs44.build, gauge: nativeGauge,
    presentation: receiving.presentation, mounted: receiving.mounting,
    independentDeviceContexts: gobbs44.isolated.deviceReturn},
  continuingRoute: {
    five: prior.purchasing.five.structural, sevenCandidate: prior.purchasing.seven.candidate,
    upperSeamResidual: prior.purchasing.seven.seamResidualA, separateGlass: prior.resolutioning.reverseGlass,
    pan: prior.resolutioning.pan, fittedHornCup: centered,
    historicalValve: calibration.valve, fourPurchaseCloth: calibration.retained_cloth,
    nativeValveToCurrentTerminalAxisOffset: calibration.old_flap_to_current_terminal_line_transverse_offset_comparison,
    custody: prior.operativeCustody.map(({pocket,term,result,preceding,letter,stringing,chaining}) =>
      ({pocket,term,result,preceding,letter,stringing,chaining}))
  }
}
process.stdout.write(JSON.stringify(result, null, 2) + '\n')
