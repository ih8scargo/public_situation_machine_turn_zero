import {add, cross, look, projection, scale, subtract} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"
import {apertureIncidence, turnAbout} from "../../../../../../../assets/js/workshop/floatationing/aperture.js"
import {screenRay} from "../../../../../../../assets/js/workshop/floatationing/inspection.js"

const oneWorkingMachine = "docs/architecture/inspectioning/one-working-machine"
export const sources = {
  atlas: "docs/architecture/inspectioning/machine-atlas/third/measurements.json",
  joints: "docs/architecture/inspectioning/machine-atlas/third/joints-witness.json",
  operating: oneWorkingMachine + "/operating-witness.json",
  motor: oneWorkingMachine + "/motor-witness.json",
  room: "docs/architecture/geometry/diagrams/opening-slice-projection-v15-witness.json",
}

const up = [0, 1, 0]
const first = 1.5
const roomingsPerTurn = 8
const turns = 3
const samplesPerTurn = 96
const step = samplesPerTurn / roomingsPerTurn
const pad = number => String(number).padStart(2, "0")
const riseBy = height => scale(up, height)
const graphemes = new Intl.Segmenter(undefined, {granularity: "grapheme"})
const letters = ["R", "O1", "O2", "M"]
const slots = ["r1", "o1", "o2", "m1"]
export const cob = "THIS ONE NEVER-ENDING BOBBINING STRINGING THING"

export function prepare({atlas, joints, operating, motor, room}) {
  const rooms = atlas.reinspection.roomings
  const coil = operating.assembly.coil
  const pitch = coil[0][1] - coil[samplesPerTurn][1]
  const footingRadians = operating.appointments.footingTurn * 2 * Math.PI
  const nativePitch = coil.slice(0, samplesPerTurn + 1).reverse()
  const helix = Array.from({length: turns}, (_, turn) =>
    nativePitch.map(point => add(point, riseBy(turn * pitch)))).flat()
  const addresses = Array.from({length: turns * roomingsPerTurn}, (_, index) => {
    const turn = Math.floor(index / roomingsPerTurn)
    const ordinal = index % roomingsPerTurn
    const source = rooms[ordinal]
    const phaseIndex = samplesPerTurn - ordinal * step
    const helicalPoint = add(coil[phaseIndex], riseBy(turn * pitch))
    const rise = helicalPoint[1] - coil[samplesPerTurn][1]
    return {
      key: "rooming:pretend/" + pad(index + 1), index, ordinal, turn, source,
      phaseIndex, helicalPoint, rise, cylinderRadians: index * footingRadians,
      eye: add(atlas.eye, riseBy(rise)), edge: add(source.edge, riseBy(rise)),
      readback: turnAbout(source.u, [0, 0, 0], up, -source.angle * Math.PI / 180),
    }
  })
  const returnArc = {
    id: "room:six-arc", source: "snail-radial-arc-v1 · Layering ZERO world samples",
    points: [...coil].reverse(), purchases: [120, 96, 72, 48, 24, 0],
    scope: "Reciprocal reference readback with an unfitted physical return join",
  }
  return {atlas, joints, operating, motor, room, pitch, helix, addresses, returnArc}
}

export function pocket(geometry, index, standing = null) {
  const address = geometry.addresses[index]
  if (standing && standing.room !== address.key) return null
  const distance = standing ? standing.tail + first : first
  if (distance > address.source.limit - .10) return null
  const ordinal = standing ? standing.pocketOrdinal + 1 : 1
  const center = standing ? add(address.eye, scale(address.source.u, distance))
    : add(address.source.first, riseBy(address.rise))
  return {
    key: address.key + "/pocketing/" + pad(ordinal), room: address.key,
    road: address.key + "/road/1", atlas: address.source.id, world: geometry.atlas.world,
    phaseIndex: address.phaseIndex, turn: address.turn, ordinal, distance, center,
    atlasBaseline: geometry.atlas.baseline, zero: geometry.operating.datum.worldZero, sourceEye: geometry.atlas.eye,
    appointmentBy: "THIS ONE CONSTITUTIONING HUMAN FROM HERE", authority: "isolated PRETEND witness",
    limit: address.source.limit, edge: address.edge, signedRay: address.source.u,
  }
}

export function cameraFor(geometry, index) {
  const address = geometry.addresses[index]
  return {...look(address.eye, address.edge, 1.3), aspect: 1}
}

export function targetRegistration(target) {
  return {
    center: target.center, normal: target.signedRay, right: cross(target.signedRay, up),
    up, halfSpans: [.15, .10],
  }
}

export function targetVertices(target) {
  const {center, right, up: vertical, halfSpans} = targetRegistration(target)
  return [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(([x, y]) =>
    add(center, add(scale(right, x * halfSpans[0]), scale(vertical, y * halfSpans[1]))))
}

export function pick(camera, targets, x, y, size) {
  const ray = screenRay(camera, x, y, size, size)
  return targets.map(target => ({target, ...apertureIncidence(targetRegistration(target), camera.eye, ray)}))
    .filter(hit => hit.admitted)
    .sort((a, b) => a.depth - b.depth)[0] ?? null
}

export function project(point, camera, size) {
  return projection(point, camera, size, size)
}

export function start() {
  return {
    aboard: false, pose: "ONE · AT REST", cob: {id: cob, ready: true, side: "HERE"},
    view: {index: 0, pocket: null, presentation: "Globular", reference: 0},
    grounding: {}, towardStanding: {}, held: null, lastPassage: null,
  }
}

export function comeAboard(state) {
  if (state.aboard) return state
  return {...state, aboard: true, pose: "TWO · STAGED", cob: {...state.cob, ready: false}}
}

export function regard(state, geometry, index) {
  if (!state.aboard || !geometry.addresses[index]) return state
  return {...state, view: {...state.view, index, pocket: null}}
}

export function choosePocket(state, target) {
  if (!state.aboard) return state
  return {...state, view: {...state.view, pocket: target?.key ?? null}}
}

export function reregard(state, geometry, key) {
  const target = state.grounding[key]
  if (!target) return state
  const index = geometry.addresses.findIndex(address => address.key === target.room)
  return choosePocket(regard(state, geometry, index), target)
}

export function present(state, presentation) {
  if (!["Globular", "Square"].includes(presentation)) return state
  return {...state, view: {...state.view, presentation}}
}

export function reference(state, turn) {
  if (!Number.isInteger(turn) || turn < 0 || turn >= turns) return state
  return {...state, view: {...state.view, reference: turn}}
}

export function appoint(state, target) {
  if (!state.aboard || !target || state.view.pocket !== target.key) return state
  if (state.grounding[target.key]) return state
  return {...state, grounding: {...state.grounding, [target.key]: target}}
}

export function takeNeedle(state, target) {
  if (!target || state.held || !state.grounding[target.key] || state.view.pocket !== target.key) return state
  const file = state.towardStanding[target.key] ?? {grounding: target.key, terms: []}
  const number = file.terms.length + 1
  const term = {
    id: target.key + "/term/" + number, number, text: "", revision: 0, revisions: [],
    material: target.room === "rooming:pretend/01" && target.ordinal === 1 ? "room-string/1" : target.key + "/string/1",
    status: "held",
  }
  return {...state, pose: "TWO · STAGED", cob: {...state.cob, ready: false},
    held: {pocket: target.key, term: term.id},
    view: {...state.view, presentation: "Square"},
    towardStanding: {...state.towardStanding, [target.key]: {...file, terms: [...file.terms, term]}},
  }
}

export const currentTerm = state => state.held ? state.towardStanding[state.held.pocket].terms.at(-1) : null

function updateTerm(state, term) {
  const key = state.held.pocket
  const file = state.towardStanding[key]
  return {...state, towardStanding: {...state.towardStanding,
    [key]: {...file, terms: [...file.terms.slice(0, -1), term]}}}
}

export function fashion(state, text) {
  const term = currentTerm(state)
  if (!term || state.view.pocket !== state.held.pocket || state.view.presentation !== "Square" || term.text === text) return state
  const revision = term.revision + 1
  return updateTerm(state, {...term, text, revision, revisions: [...term.revisions, {revision, text}]})
}

export function tailOf(state, target) {
  const term = state.towardStanding[target.key]?.terms.findLast(term => term.status === "standing PRETEND")
  return term ? {room: target.room, tail: term.tail, pocketOrdinal: target.ordinal} : null
}

export function targetsFor(state, geometry) {
  const targets = [pocket(geometry, state.view.index)]
  for (const target of targets) {
    const tail = tailOf(state, target)
    if (!tail) break
    const next = pocket(geometry, state.view.index, tail)
    if (!next) break
    targets.push(next)
  }
  return targets
}

function readMaterial(geometry) {
  const {atlas, joints, operating, motor, room} = geometry
  const wall = joints.exchange.longhouse
  const tube = motor.composition.tube
  const native = operating.nativePoses[24]
  const relieved = operating.poses.at(-1)
  const allocations = room.measurements.resolved_allocations
  const profiles = letters.map(name => room.resolved_material.find(profile => profile.id === "doorway:letter-" + name))
  const snapshots = letters.map(letter => ["reserved", "through", "review"].map(phase => room.snapshots.find(
    snapshot => snapshot.state.phase === phase && snapshot.state.reservation?.letter === letter,
  )))
  const compact = room.new_profiles.find(profile => profile.id === "projection:compact-opening")
  const bounded = Boolean(compact?.content_hash) && snapshots.every((set, index) =>
    set.every(snapshot => snapshot?.acquired_delta === 0 &&
      snapshot.state.reservation.law_hash === room.law.hash &&
      snapshot.state.reservation.source_identity === profiles[index]?.id &&
      snapshot.state.reservation.source_hash) &&
    set[1].state.progress === 1 && set[2].state.reservation.resolved) &&
    tube.successful === tube.selected && tube.course.length === tube.carrier.length &&
    tube.carrier.length > 1 && tube.carrier.every((carrier, i) => carrier.station === tube.course[i].station) &&
    relieved.materialReadback.phase === "secured trial" && relieved.acquired === false &&
    relieved.receipt === null && relieved.payout === null && room.measurements.acquired_delta === 0 &&
    room.measurements.reservation_sweep_intersections.length === 0 &&
    room.measurements.resolved_unit_would_hit_compact_insert === true &&
    profiles.every((profile, index) => profile?.standing_locality.law_hash === room.law.hash &&
      allocations[index]?.letter === letters[index] && allocations[index].inside_ROOM &&
      allocations[index].intersections.length === 0)
  const landmarks = ["Mixing · ONWARD", "Mixing · UPSTANDING", "LONGHOUSE receiver"].map(id => {
    const pose = operating.poses.find(pose => pose.id === id)
    return {id, index: pose.index, point: pose.endpoint}
  })
  const source = {
    rail: {from: operating.datum.worldZero, toward: operating.datum.axleFoot, direction: "XT TO XT"},
    ribbonOpening: {locality: "Projectioning Crossing", center: operating.route.aperture,
      halfSpans: operating.route.crossingOpening, signedFrame: operating.route.gates[0]},
    tube: {id: tube.id, course: tube.course, carrier: tube.carrier,
      source: tube.source, receiver: tube.receiver, direction: tube.selected,
      sourceRevision: motor.sourceRevision, independentFixture: motor.composition.authored.id},
    gallery: {door: operating.route.longhouse, floor: operating.route.floor,
      section: operating.route.nativeRoute, landmarks},
    cushions: {
      sameCob: cob,
      humanSupport: {side: "HERE", seat: operating.datum.seat},
      materialReceiving: {side: "OVER ACROSS", through: tube.receiver.origin,
        retainedSupport: relieved.materialReadback.support, fit: "YELLOW"},
    },
    reservation: {law: room.law.hash, measurements: room.measurements,
      dependencies: room.dependencies, compact: compact?.content_hash},
    wall: {id: "LONGHOUSE Gallery Wall", reference: wall.origin, points: wall.points,
      galleryBasis: [wall.u, wall.v, wall.n], reStepBasis: [scale(wall.u, -1), wall.v, scale(wall.n, -1)],
      scope: wall.finite_clearance_scope},
    native: {id: native.id, index: native.index, condition: native.condition},
    effectiveAperture: {local: [4, 4], nativeCab: [1.8, 1.5], crossingExtent: operating.appointments.crossing,
      atlasAperture: atlas.reinspection.aperture},
  }
  return {source, bounded, relieved, profiles, snapshots}
}

function refusal(state, message) {
  return {...state, lastPassage: {status: "REFUSED", message, acquired: false, receipt: null, payout: null}}
}

export function reStep(state, geometry, route) {
  const term = currentTerm(state)
  if (!term || state.held.pocket !== state.view.pocket) return refusal(state, "Return to the held Pocketing.")
  const target = state.grounding[state.held.pocket]
  const tail = target.distance + Math.hypot(.045 * [...graphemes.segment(term.text)].length, .14)
  if (term.text !== "ROOM" || target.room !== "rooming:pretend/01" || target.ordinal !== 1 || tail > target.limit - .10) {
    return refusal(state, "The inherited signed receiving comparison is qualified for ROOM at the first Pocketing.")
  }
  const {source, bounded, relieved, profiles, snapshots} = readMaterial(geometry)
  if (route === "native") return refusal(state, source.native.condition + " · station " + source.native.index)
  if (route !== "relieved" || !bounded) return refusal(state, "The inherited relieved, compact and receiving bounds must all be present.")

  const deformation = {
    id: term.id + "/deformationing/" + term.revision, locality: "OVER ACROSS · resolved Gallery chart",
    continuation: "rooming:pretend/01/chair/1",
    material: term.material, road: target.road, priorRoadComparison: {available: 2, room: 1.8, difference: .2, payout: null},
    letters: profiles.map((profile, index) => ({
      id: slots[index], receiver: profile.id, hash: profile.content_hash, locality: profile.standing_locality,
      stages: snapshots[index].map(snapshot => ({
        phase: snapshot.state.phase, sourceDigest: snapshot.source_digest,
        reservation: snapshot.state.reservation, progress: snapshot.state.progress,
      })),
    })),
    source, joint: "PRETEND correspondence · inherited source and receiving bounds have an unfitted join",
    onward: ["TWO TOWARD THREE", "ONWARD", "UPSTANDING", "NINE · Situationing Staging UPON the Road"],
    support: relieved.materialReadback.support, acquired: false, receipt: null, payout: null,
  }
  const standing = updateTerm(state, {...term, tail, status: "standing PRETEND", deformation})
  return {...standing, pose: "THREE · STANDING · Pretendinging FOR REAL", held: null,
    cob: {id: cob, ready: true, side: "HERE ALONGSIDE", returnedFrom: "OVER ACROSS",
      course: geometry.returnArc.id, sampleCount: geometry.returnArc.points.length,
      purchases: geometry.returnArc.purchases},
    lastPassage: {status: "PRETEND", deformation: deformation.id, acquired: false, receipt: null, payout: null},
  }
}

export function materialScene(geometry) {
  const {source, profiles} = readMaterial(geometry)
  return {source, profiles}
}
