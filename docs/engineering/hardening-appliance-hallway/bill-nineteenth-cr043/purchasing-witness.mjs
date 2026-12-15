import assert from 'node:assert/strict'
import {execFileSync} from 'node:child_process'
import {createHash} from 'node:crypto'

const hall = 'docs/engineering/hardening-appliance-hallway'
const invariant = 'docs/architecture/constitutional-invariants'
const executable = 'f10698624a39eaf98a6661afefaff179538e7c41'
const seal = 'ca1918e8cffc374a0a50ac61f1e1b5887e19c33c'
const lawPath = 'lib/public_situation_machine_turn_zero/architecture/projectioning_law.ex'
const authorities = {
  commission: ['3250e97fe172f2e0247d70dfd437d7b43d2f26e4', hall + '/conjoined-regarding.md'],
  shipAppointment: ['b98b3f4a2119c11cf00bae089741a72ba7ec6e8f', hall + '/conjoined-regarding.md'],
  centeredReceiver: ['de4a4d40636e8bf4478c39caf2dc9df5699e4be4', hall + '/conjoined-regarding.md'],
  relationingCorrection: ['0e5c9b564179ff40d7f48aa8379649a410be03cb', hall + '/conjoined-regarding.md'],
  morphology: ['5894f3bcbd5e6741bdd862288371988393a8daa6', hall + '/conjoined-regarding.md']
}
const sources = {
  five: ['2a812d84c4df38fe6493272be5a1cc0a1c1bf074', hall + '/bill-nineteenth-cr035/extent-witness.json'],
  turn: ['9e2f7e4a9c45e0bd39c20de5a31bb16af4730793', hall + '/bill-nineteenth-cr040/fitment-witness.json'],
  operative: [seal, hall + '/gobbs-cr038-operative-stringing/verification.json'],
  law: [executable, lawPath],
  bar: [executable, invariant + '/twenty-fifth-seven-at-rest.md'],
  bellows: [executable, invariant + '/round-eight-geometry.md'],
  nativeSteering: [executable, 'docs/architecture/inspectioning/machine-atlas/third/standing-witness.json'],
  nativeCup: [executable, 'priv/grounding/twentieth/twentieth-c-relationings.json'],
  nativeCollar: [executable, 'priv/grounding/twentieth/lawful-relationings.json'],
  historicalShip: ['54f6add83043ad1ca9605e83c0c208bf2ca15936', 'docs/architecture/constitutional-operationings/twenty-fourth-supplemental-commissioning.md'],
  middleU: [executable, invariant + '/helical-next-enrichment/proposal.json']
}
const read = ([ref, path]) => execFileSync('git', ['show', ref + ':' + path], {maxBuffer: 16 * 1024 * 1024})
const json = spec => JSON.parse(read(spec))
const sha256 = spec => createHash('sha256').update(read(spec)).digest('hex')
assert.match(read(authorities.morphology).toString(), /PITTONING \(P-I-T-T-O-N-I-N-G\) is canonical/)
assert.match(read(authorities.shipAppointment).toString(), /STEWARDLY CO-OCCUPANCYING SHIP/)
assert.match(read(authorities.centeredReceiver).toString(), /IS an optical or material receiving office/)
assert.match(read(authorities.relationingCorrection).toString(), /throughby the Public Situation Machine and the apparatus available for Fashioning and RE-Fashioning/)
assert.match(read(sources.historicalShip).toString(), /Authentication alone shall not constitute the taking up of the Seat/)
const historicalFive = json(sources.five)
const sealedTurn = json(sources.turn)
const operative = json(sources.operative)
assert.equal(operative.executable, executable)
assert.match(read(sources.law).toString(), /bar_extents: 26, letter_extents: 25, ordered_signed_measure: nil/)
assert.match(read(sources.bellows).toString(), /\*\*0, 2, 5, 7, 10\*\*/)
assert.match(read(sources.bar).toString(), /0\.202915533136/)
const [first, second] = operative.isolated.custody
const steering = json(sources.nativeSteering)
const rearCup = json(sources.nativeCup).tongue.cup.center
const [nativeCollar] = json(sources.nativeCollar).piece.fittings.collar

const sum = (a, b) => a.map((x, i) => x + b[i])
const scale = (v, s) => v.map(x => x * s)
const sub = (a, b) => sum(a, scale(b, -1))
const dot = (a, b) => a.reduce((total, x, i) => total + x * b[i], 0)
const norm = v => Math.hypot(...v)
const unit = v => scale(v, 1 / norm(v))
const cross = ([x, y, z], [a, b, c]) => [y*c-z*b, z*a-x*c, x*b-y*a]
const AtoB = ([x, y, z]) => [x + 3, z + 5.02, .4 - y]
const BtoA = ([x, y, z]) => [x - 3, .4 - z, y - 5.02]
const vectorB = ([x, y, z]) => [x, z, -y]
const close = (a, b) => assert.ok(Math.abs(a - b) < 1e-10, `${a} versus ${b}`)
const same = (a, b) => close(norm(sub(a, b)), 0)

function planeHit(from, toward, corners) {
  const [base, right, , top] = corners
  const u = sub(right, base)
  const v = sub(top, base)
  const normal = unit(cross(u, v))
  const direction = sub(toward, from)
  const signed = dot(normal, direction)
  if (Math.abs(signed) <= 1e-10) {
    return {point: null, uv: null, t: null, signed, normal, onSegment: false,
      inside: false, planeOffset: dot(normal, sub(from, base))}
  }
  const t = dot(normal, sub(base, from)) / signed
  const point = sum(from, scale(direction, t))
  const offset = sub(point, base)
  const uv = [dot(offset, u) / dot(u, u), dot(offset, v) / dot(v, v)]
  return {point, uv, t, signed, normal, onSegment: t >= -1e-10 && t <= 1 + 1e-10,
    inside: uv.every(n => n >= 0 && n <= 1)}
}

// Each cast below uses filed geometry and its existing finite plane; it is an applicability control.
function candidateCast(from, toward, corners) {
  const a = planeHit(from, toward, corners)
  const b = planeHit(AtoB(from), AtoB(toward), corners.map(AtoB))
  if (a.point && b.point) {
    same(a.point, BtoA(b.point))
    close(a.t, b.t)
  } else {
    assert.equal(a.point, b.point)
    close(a.planeOffset, b.planeOffset)
  }
  assert.equal(a.inside, b.inside)
  return {from: paired(from), toward: paired(toward), A: a, B: b}
}

function paired(point) {
  return {A: point, B: AtoB(point), inverseResidual: norm(sub(point, BtoA(AtoB(point))))}
}

const five = historicalFive.structural_five_to_ninth.from
const four = historicalFive.wall_and_finite_controls.center.point
const three = historicalFive.table.structural_center ?? sealedTurn.regarding.structuralTableTargetA
const fourPolygon = historicalFive.wall_and_finite_controls.face
const positiveFour = planeHit(five, four, fourPolygon)
const reciprocalFour = planeHit(four, five, fourPolygon)
const reciprocalFourB = planeHit(AtoB(four), AtoB(five), fourPolygon.map(AtoB))
const offFour = planeHit(five, historicalFive.wall_and_finite_controls.off_face.point, fourPolygon)
assert.equal(positiveFour.inside, true)
assert.equal(reciprocalFour.inside, true)
assert.equal(offFour.inside, false)
close(positiveFour.t, 1)
close(reciprocalFour.t, 0)
close(positiveFour.signed, -reciprocalFour.signed)
same(reciprocalFour.point, BtoA(reciprocalFourB.point))
close(offFour.uv[0], 1.0625)

const structuralDirect = historicalFive.structural_five_to_ninth
const reverseDirect = structuralDirect.hits.map(h => ({
  ...h, tFromNinth: 1 - h.parameter, reversedSigned: -h.signed
})).reverse()
assert.deepEqual(reverseDirect.map(h => h.inside), [true, false, false])
for (const hit of reverseDirect) {
  same(hit.point, sum(structuralDirect.toward, scale(sub(five, structuralDirect.toward), hit.tFromNinth)))
}

const regarding = sealedTurn.regarding
const tail = second.humanDatum.tail.point
same(tail, second.chaining.terminal)
same(tail, regarding.currentFace.point)
const eye = regarding.precedingEyeA
const forwardTail = planeHit(eye, tail, regarding.successorCorners)
const reverseGlass = planeHit(tail, eye, regarding.glassCorners)
const reverseGlassB = planeHit(AtoB(tail), AtoB(eye), regarding.glassCorners.map(AtoB))
assert.equal(forwardTail.inside, true)
assert.equal(reverseGlass.onSegment, true)
assert.equal(reverseGlass.inside, false)
same(reverseGlass.point, regarding.glass.point)
same(reverseGlass.point, BtoA(reverseGlassB.point))
close(reverseGlass.point[0] - regarding.glassCorners[1][0], 1.613053190864226)
close(regarding.glassCorners[0][1] - reverseGlass.point[1], .12)

const upper = sealedTurn.material.historicalUpper
const seven = upper.pickup
const [seamStart, seamEnd] = upper.seam
const seamAxis = sub(seamEnd, seamStart)
const infiniteAddress = dot(sub(seven, seamStart), seamAxis) / dot(seamAxis, seamAxis)
const seamResidual = sub(seven, seamEnd)
close(infiniteAddress, 1.25)
same(seamResidual, [1, 1.7, 0])
same(vectorB(seamResidual), sub(AtoB(seven), AtoB(seamEnd)))
const departureAxis = unit(sub(seven, upper.bendExit))
const candidateToFiveGlass = candidateCast(seven, five, regarding.glassCorners)
const candidateToFiveFour = candidateCast(seven, five, fourPolygon)
const candidateToGaugeGlass = candidateCast(seven, tail, regarding.glassCorners)
const candidateToGaugeReceiver = candidateCast(seven, tail, regarding.successorCorners)
const candidateToCrossGlass = candidateCast(seven, regarding.crossA, regarding.glassCorners)
const candidateTowardHere = candidateCast(seven, regarding.centralTargetA, regarding.glassCorners)
assert.equal(candidateToFiveGlass.A.onSegment, true)
assert.equal(candidateToFiveGlass.A.inside, false)
assert.equal(candidateToGaugeReceiver.A.inside, true)
close(candidateToGaugeReceiver.A.t, 1)
assert.equal(candidateToGaugeGlass.A.onSegment, false)
assert.equal(candidateToCrossGlass.A.onSegment, false)
assert.equal(candidateTowardHere.A.inside, false)
const appointedAxis = sealedTurn.material.twist.axisA
const [gaugeU, gaugeV, gaugeN] = second.receiver.frame.basis
const candidateDirection = unit(sub(tail, seven))
const eyeDirection = unit(sub(tail, eye))
const candidateIncidence = dot(candidateDirection, gaugeN)
const eyeIncidence = dot(eyeDirection, gaugeN)
assert.ok(candidateIncidence < 0 && eyeIncidence > 0)
same(appointedAxis, gaugeV)
same(sealedTurn.material.twist.axisLineA[0], tail)
same(cross(appointedAxis, gaugeN), gaugeU)

function rotate(vector, degrees) {
  const radians = degrees * Math.PI / 180
  return sum(sum(scale(vector, Math.cos(radians)),
    scale(cross(appointedAxis, vector), Math.sin(radians))),
  scale(appointedAxis, dot(appointedAxis, vector) * (1 - Math.cos(radians))))
}

const twistControl = sealedTurn.material.twist.orientations.map(pose => {
  const normal = rotate(gaugeN, pose.degrees)
  const transverse = rotate(gaugeU, pose.degrees)
  same(normal, pose.normalA)
  same(transverse, pose.transverseA)
  same(rotate(normal, -pose.degrees), gaugeN)
  return {degrees: pose.degrees, normalA: normal, normalB: vectorB(normal), transverseA: transverse,
    transverseB: vectorB(transverse), center: paired(tail), gaugeIncidence: candidateIncidence,
    materialNormalDotCandidate: dot(candidateDirection, normal),
    vertexInReceivingChart: pose.vertexInReceivingChart}
})
same(twistControl[3].normalA, twistControl[4].normalA)
close(twistControl[3].materialNormalDotCandidate, -candidateIncidence)
const diagnosticAxis = unit(sub(seven, five))
// Two endpoints define a directed line. Changing the transverse basis around it leaves the endpoints fixed.
const transverse = unit(cross(diagnosticAxis, [0, 1, 0]))
const secondTransverse = unit(cross(diagnosticAxis, transverse))
close(dot(transverse, secondTransverse), 0)
close(dot(transverse, diagnosticAxis), 0)
close(dot(secondTransverse, diagnosticAxis), 0)

assert.deepEqual(second.preceding, first.result)
assert.equal(first.stringing.appointment, second.stringing.appointment)
assert.equal(first.sourceLetter.cage, second.sourceLetter.cage)
assert.notEqual(first.chaining.road.registration, second.chaining.road.registration)
assert.notEqual(first.term, second.term)
assert.equal(operative.isolated.peerReceiptExact, true)
assert.equal(operative.isolated.reconstructed, true)
for (const receipt of [first, second]) {
  assert.equal(receipt.stringing.extent, 1.5)
  assert.equal(receipt.stringing.physicalIssue, null)
  assert.equal(receipt.stringing.physicalGather, null)
  assert.equal(receipt.chaining.physicalSecuring, null)
  assert.equal(receipt.v15.ordinaryCorrespondence, null)
}

const result = {
  authorities: Object.fromEntries(Object.entries(authorities).map(([name, spec]) =>
    [name, {commit: spec[0], path: spec[1], sha256: sha256(spec)}])),
  sources,
  purchasing: {
    five: {structural: paired(five), four: paired(four), three: paired(three), fourPolygon,
      positiveFour, reciprocalFour, reciprocalFourB, offFour, reverseDirect,
      r62: historicalFive.piton,
      gaugePrepared01: historicalFive.prepared_tail.receiving,
      gaugeRetained02: {point: paired(tail), frame: second.receiver.frame, frameB: second.receiver.frameB,
        signedTailPurchase: second.receiver.signedTailPurchase, forwardTail}
    },
    seven: {candidate: paired(seven), sourcePhase: 'historical upper Workshop PRETEND', bendAxisA: upper.signedBend.axis,
      bendExit: upper.bendExit, departureAxis, section: [upper.sectionAcross, upper.sectionGauge],
      seam: upper.seam, infiniteAddress, nearestFinitePoint: paired(seamEnd), seamResidualA: seamResidual,
      seamResidualB: vectorB(seamResidual), missDistance: norm(seamResidual),
      appointedReceivingOffice: "acquired /02 Gauge, opposite signed side, UV (.5,.5)",
      mountedThisSideTransfer: null, authoredPointer: null, installedBasis: null}
  },
  resolutioning: {
    fixedCenter: paired(regarding.centralTargetA), tableCamera: paired(regarding.fixedTableCameraA),
    situatedTargetA: regarding.situatedCameraFiniteTarget, recipientPose: regarding.separatelyFiledSuccessorCameraPose,
    precedingEye: paired(eye), forwardTail, reverseGlass, reverseGlassB,
    independentLight: regarding.independentLight.origin, representedEye: regarding.representedEye.from,
    cross: paired(regarding.crossA), zeroAndHalf: regarding.zeroAndHalf,
    bellowsSourcePartition: [0, 2, 5, 7, 10], orderedReturnPartition: [10, 7, 5, 2, 0],
    diagnosticDegreesOfFreedom: {axisOnly: diagnosticAxis, transverse, secondTransverse},
    pan: sealedTurn.material.pan,
    candidateDirections: {candidateToFiveGlass, candidateToFiveFour, candidateToGaugeGlass,
      candidateToGaugeReceiver, candidateToCrossGlass, candidateTowardHere},
    note: 'CR-043-C appoints the opposite-side centered Gauge office. The measured chord establishes the directed finite contact; actual mounted source applicability, shared material, departure and clearance still need qualification.'
  },
  relationingReadback: {
    governingCorrection: authorities.relationingCorrection, historicalWarrant: sources.historicalShip, nativeHumanProfile: 'Grounding.CoStewardingProfile',
    existingScopeAndHolding: 'Grounding, AtRestLive, TerminalBearinging',
    retainedRegard: 'CoStewardingProfile.remember_regard/3 and retained_regard/1; active Holding, signed NINTH and geometry',
    signedReceipt: 'AtRestRestep.sweep → Grounding.ordinary_sweep → CardMotor → reciprocalSuccession.stringingCustody',
    particularizing: 'Human election through existing supported controls',
    nativeEncompassingPinning: null,
    standingForEmergence: 'Relationing between the Constitutioning Human and this terrestrial computer, through the existing Public Situation Machine and apparatus for Fashioning and RE-Fashioning.'
  },
  operativeCustody: [first, second].map(r => ({
    origin: r.origin, term: r.term, authoredSource: r.authoredSource, pocket: r.pocket, preceding: r.preceding,
    result: r.result, letter: r.sourceLetter, head: r.humanDatum.head, tail: r.humanDatum.tail,
    seventh: r.humanDatum.seventh, stringing: r.stringing, chaining: r.chaining, v15: r.v15
  })),
  fitment: {
    centeredReceiver: {point: paired(tail), uv: candidateToGaugeReceiver.A.uv, gaugeBasisA: [gaugeU, gaugeV, gaugeN],
      axisLineA: sealedTurn.material.twist.axisLineA, candidateDirectionA: candidateDirection,
      candidateDirectionB: vectorB(candidateDirection), candidateIncidence, eyeIncidence, twistControl,
      cupAppointment: 'UP OVER the Horn FROM HERE',
      originalSectionReferences: {wheelA: steering.wheel, hornA: steering.horn, boreRadius: steering.bore,
        rearSoundingCupA: rearCup, hornToRearCupA: sub(rearCup, steering.horn), nativeCollarA: nativeCollar},
      installedCupSection: null, appointedPhysicalHand: null},
    barExtents: 26, cageExtents: 25, orderedSignedMeasure: null,
    stations: [{station: 1, fold: 9, signedNormal: .372703348565, grip: [3.4, 1.1, -1], valveT: 1.496529876684,
      collarT: .200325127876, finiteMatched: false},
    {station: -3, fold: -27, signedNormal: -1.118110045694, grip: [1.8, 1.1, -1], valveT: -.515669052128,
      collarT: .202915533136, finiteCollar: [2.439068246689, 1.308447460625, -1.359355662395], finiteMatched: false}],
    valve: sealedTurn.material.valveAndCollar, twistAxisA: sealedTurn.material.twist.axisA,
    twistAxisB: sealedTurn.material.twist.axisB, orderedCloth: sealedTurn.material.twist.comparisonClothA,
    twistControls: sealedTurn.material.twist.orientations, twistGuards: sealedTurn.material.twist.guards,
    commonBarToSevenMount: null
  }
}
process.stdout.write(JSON.stringify(result, null, 2) + '\n')
