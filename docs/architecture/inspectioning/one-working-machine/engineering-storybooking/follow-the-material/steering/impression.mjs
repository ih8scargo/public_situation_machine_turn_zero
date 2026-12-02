import {embodiedReferences, protect} from "../../../../../constitutional-invariants/origin-registration.mjs"
import {add, cross, dot, scale, subtract, unit} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"
import {apertureIncidence, turnAbout} from "../../../../../../../assets/js/workshop/floatationing/aperture.js"
import {addressAt, currentTerm, settleHeld, stringExtent, targetRegistration, updateTerm} from "./model.mjs"
import {standingReferences} from "./prospective.mjs"

const X = [1, 0, 0], Y = [0, 1, 0], Z = [0, 0, 1], zero = [0, 0, 0]
const radians = degrees => degrees * Math.PI / 180
const degrees = angle => angle * 180 / Math.PI
const norm = vector => Math.hypot(...vector)
const angle = (a, b) => degrees(Math.atan2(norm(cross(a, b)), dot(a, b)))
const length = course => course.slice(1).reduce((sum, point, i) => sum + norm(subtract(point, course[i])), 0)
export const fixture = {id: "fixture:local-field-note", revision: "9960532fcc9d563a85f3bbc0ab8ee36fb5b560c79223bfb6e69b41357b450514",
  title: "Local Field Note", path: "./local-field-note.txt", origin: "REAL REAL · controlled local resource"}
const scope = {actualAcquired: false, actualAcquisitionDelta: 0, receipt: null, payout: null}
export const bodyDefault = {hip: 0, head: 0, aim: 0, plane: 0, source: "string"}
const hips = [-10, 0, 10], heads = [-15, 0, 15], aims = [-1, 0, 1]

function rotate(from, toward, fallback) {
  const axis = cross(from, toward)
  const turn = norm(axis) < 1e-10 ? fallback : unit(axis)
  const delta = radians(angle(from, toward))
  return {axis: turn, degrees: degrees(delta), apply: vector => turnAbout(vector, zero, turn, delta)}
}

const components = (frame, point) => frame.axes.map(axis => dot(subtract(point, frame.origin), axis))
const place = (frame, chart) => frame.axes.reduce((point, axis, i) => add(point, scale(axis, chart[i])), frame.origin)
const via = (from, to, point) => place(to, components(from, point))
const asFrame = ({origin, u, v, n}) => ({origin, axes: [u, v, n]})

export function embodied(geometry, settings = bodyDefault) {
  const native = geometry.operating.datum
  const {body} = geometry.atlas.reinspection
  const exhibit = id => geometry.composition.things.find(thing => thing.id === id)
  const cupSource = exhibit("cup").anchor
  const yaw = radians(settings.hip)
  const hipTurn = point => turnAbout(point, native.sacral, Y, yaw)
  const basis = [X, Y, Z].map(axis => turnAbout(axis, zero, Y, yaw))
  const neck = hipTurn(native.neck)
  const headTurn = point => turnAbout(hipTurn(point), neck, basis[0], -radians(settings.head))
  const eye = headTurn(geometry.atlas.eye)
  return {
    medium: "STEADY PLUS STEADY", seat: native.seat, hipPivot: native.sacral, neck, eye,
    setting: {hip: settings.hip, head: settings.head},
    headDirection: turnAbout(basis[2], zero, basis[0], -radians(settings.head)),
    cup: {origin: hipTurn(cupSource), axes: basis, nativeOrigin: cupSource,
      back: hipTurn([body.pivot[0], body.pivot[1], body.back]), purchases: exhibit("sail").paths[0].slice(0, 4),
      direction: "FROM behind", office: "The Sail Cloth is my Sounding Cup"},
    light: {id: "Ray of Light · independent surveyed lamp boundary", ray: exhibit("light-boundary-1").paths[0]},
    gimbal: {pivot: geometry.joints.needle.gimbal.point, post: geometry.joints.post,
      axes: [geometry.joints.needle.gimbal.axisA, geometry.joints.needle.gimbal.axisB],
      office: "THIS ONE GIMBALIZINGINGINGABLE PITTONINGING PIVOTING ON-ON THING"},
  }
}

export function sectionThroughPlane(vertices, direction, receiving) {
  const orientation = dot(direction, receiving.axes[2])
  if (Math.abs(orientation) < 1e-9) return {orientation, hit: null, direction: "parallel"}
  const intersections = vertices.map(point => {
    const t = dot(subtract(receiving.origin, point), receiving.axes[2]) / orientation
    return {parameter: t, chart: components(receiving, add(point, scale(direction, t)))}
  })
  return {orientation, intersections, transverseExtent: [0, 1].map(index => {
    const offsets = intersections.map(intersection => intersection.chart[index])
    return [Math.min(...offsets), Math.max(...offsets)]
  }), raysAhead: intersections.every(point => point.parameter > 0), positiveSignedIncidence: orientation > 0};
}

function resolveContour(geometry, rotation, direction) {
  const {mix, exchange} = geometry.joints
  const source = mix.course
  const hinge = source[1]
  const particular = source.map((point, index) => index === 2
    ? add(hinge, rotation.apply(subtract(point, hinge))) : point)
  const floor = asFrame(exchange.floor)
  const door = asFrame(exchange.door)
  const native = geometry.operating.nativePoses[24]
  const tube = geometry.motor.composition.tube
  const r58 = mix.sectionFrames.find(section => section.station === 62)
  const expressAtDoor = point => add(tube.receiver.origin, turnAbout(subtract(point, exchange.rim), zero, Z, -Math.PI / 2))
  const expressAtFloor = point => add(exchange.rim, turnAbout(subtract(point, tube.receiver.origin), zero, Z, Math.PI / 2))
  const gauge = exchange.gauge
  const gaugeReadback = gauge.floor_chart_corners.map(expressAtDoor)
  const turns = r58.vertices.map(point => add(r58.center, rotation.apply(subtract(point, r58.center))))
  return {
    office: "Mixing Chamber DOWN UNDER · particular SEVENTH comparison",
    given: source, particular, basin: mix.basin, six: geometry.motor.composition.six,
    developed: {given: length(source), particular: length(particular)},
    offices: ["TWO TOWARD THREE", "first bend ONWARD", "second bend UPSTANDING",
      "Gallery Floor", "Gallery Door", "LONGHOUSE Gallery Wall", "particular Road"],
    rail: [geometry.operating.datum.worldZero, geometry.operating.datum.axleFoot],
    opening: geometry.operating.route.gates[0],
    tube: {id: tube.id, mouth: tube.source, receiving: tube.receiver,
      impressionSection: sectionThroughPlane(turns, direction, tube.source),
      admitted: false, support: "signed readback only · fitted Ribbon outlet / Tube / Wall unjoined"},
    floorDoor: {floor, door, mappedFloor: exchange.floor.points.map(point => via(floor, door, point)),
      residual: Math.max(...exchange.floor.points.map(point => norm(subtract(point, via(door, floor, via(floor, door, point)))))),
      scope: "reversible corresponding source charts; independent finite spans",
      originalInletGauge: {axis: Z, degrees: -90, from: exchange.rim, toward: tube.receiver.origin,
        station: gauge.source_section.station, mapped: gaugeReadback,
        orderedResidual: Math.max(...gaugeReadback.map((point, i) => norm(subtract(point, gauge.door_chart_corners[i])))),
        inverseResidual: Math.max(...gaugeReadback.map((point, i) => norm(subtract(expressAtFloor(point), gauge.floor_chart_corners[i])))),
        centeredMargin: gauge.centered_margin, offsetWidthMargin: gauge.offset_plus_width_025_margin}},
    wall: exchange.longhouse, nativeRefusal: {station: native.index, condition: native.condition},
    compact: {resolvedWouldHit: geometry.room.measurements.resolved_unit_would_hit_compact_insert},
    occupiedStock: {section: r58, particularCorners: turns, phaseDifference: angle(r58.normal, direction)},
  }
}

export function collarTransfer(geometry, body, direction, originRegistered) {
  const rotation = rotate(body.cup.axes[2], direction, body.cup.axes[1])
  const collar = {origin: geometry.joints.needle.inkwell, axes: body.cup.axes.map(rotation.apply),
    reference: "Inkwell Collar / STAGING", stock: "R58 /62 · independently retained",
    office: "flexible JANUSITE Collar FROM WITHIN"}
  const forward = body.cup.purchases.map(point => via(body.cup, collar, point))
  const inverseResidual = Math.max(...forward.map((point, i) =>
    norm(subtract(body.cup.purchases[i], via(collar, body.cup, point)))))
  const reflection = originRegistered ? embodiedReferences(geometry).bodily.reflection : null
  if (reflection) protect(Number.isFinite(rotation.degrees) && inverseResidual < 1e-8,
    "CI-023/024", "ordinary bodily registration", "signed Collar purchase and reciprocal Sounding Cup reflection")
  return {rotation, transfer:{direction:"FROM THE SOUNDING CUP TOWARD THE JANUSITE COLLAR", collar,
    axis:rotation.axis,angle:rotation.degrees,comparing:forward,inverseResidual,
    ...(reflection ? {reflection, particularPurchase:rotation.degrees} : {})}}
}

function makeImpression(state, geometry, settings, target, extent, term) {
  const body = embodied(geometry, settings)
  const source = targetRegistration(target)
  const plane = {...source, id: target.key + "/plane/" + settings.plane,
    normal: turnAbout(source.normal, zero, source.right, radians(settings.plane)),
    up: turnAbout(source.up, zero, source.right, radians(settings.plane)) }
  const address = addressAt(geometry, state.view.index)
  const origin = add(address.eye, scale(source.right, settings.aim * source.halfSpans[0]))
  const direction = unit(subtract(plane.center, origin))
  const hit = apertureIncidence(plane, origin, direction)
  const {rotation,transfer} = collarTransfer(geometry,body,direction,Boolean(state.embodied))
  const sourceRecord = settings.source === "fixture" ? fixture : {
    id: term.text === "ROOM" && term.material === "room-string/1" ? term.material : term.id + "/authored-string",
    revision: term.revision, origin: "the particular Human-authored String",
  }
  return {
    id: term.id + "/impression/" + ((term.impressions?.length ?? 0) + 1),
    discreteTurn: term.id + "/turn", term: term.id, revision: term.revision,
    source: sourceRecord, room: target.room, wedging: target.atlas, pocket: target.key, road: target.road,
    world: target.world, exactExtent: extent, plane, body,
    fashioning: term.fashioning ?? null,
    regardingRay: {id: "THIS ONE RAY FOR THIS ONE CONSTITUTIONING HUMAN'S REGARDING FROM HERE",
      origin: body.eye, direction: body.headDirection},
    approach: {origin, direction, terminal: hit.point, incidence: hit.sign, admitted: hit.admitted,
      yawFromWedge: degrees(Math.atan2(dot(direction, source.right), dot(direction, source.normal))),
      elevation: degrees(Math.asin(direction[1]))},
    transfer,
    standing: standingReferences(state.framework.registers),
    mixing: resolveContour(geometry, rotation, direction),
    authorization: {sourceScope: settings.source === "fixture" ? "controlled local fixture" : "this authored String",
      operation: "isolated computational PRETEND resolution", actualAcquisition: false},
  }
}

export function recordedImpression(state) {
  const file = state.towardStanding[state.view.pocket]
  return file?.terms.findLast(term => term.impressions?.length)?.impressions.at(-1) ?? null
}

const result = (state, status, message) => ({...state, impressionResult: {status, message, ...scope}})

export function registerImpression(state, geometry, settings) {
  const term = currentTerm(state)
  if (!state.aboard || !term || state.held.pocket !== state.view.pocket) return result(state, "REFUSED", "Return to the exact held TERM.")
  if (!hips.includes(settings.hip) || !heads.includes(settings.head) ||
      !aims.includes(settings.aim) || !Number.isFinite(settings.plane) || Math.abs(settings.plane) > 180 ||
      !["string", "fixture"].includes(settings.source)) {
    return result(state, "REFUSED", "Choose a furnished PRETEND bearing and source.")
  }
  if (settings.source === "string" && !term.text.trim()) return result(state, "REFUSED", "Author a String or select the local fixture.")
  const target = state.grounding[state.held.pocket]
  const extent = term.extent ?? stringExtent(target, term)
  if (extent.interimTail.distance > target.limit - .10) return result(state, "REFUSED", "The interim Tail exceeds this ROOMING.")
  const record = makeImpression(state, geometry, settings, target, extent, term)
  if (!record.approach.admitted || record.approach.incidence <= 0) return result(state, "REFUSED", "The approach misses the signed plane.")
  const grounding = {...state.grounding, [target.key]: {...target, appointments: [...(target.appointments ?? []),
    {impression: record.id, source: record.source, cup: record.body.cup, plane: record.plane}]}}
  const next = updateTerm({...state, grounding}, {...term, extent,
    impressions: [...(term.impressions ?? []), record]})
  return result(next, "PRETEND", "The directed Impressioning stands through this authored revision.")
}

export function resolveImpression(state) {
  const term = currentTerm(state)
  const record = term?.impressions?.at(-1)
  if (!state.aboard || !record || record.revision !== term.revision || record.pocket !== state.view.pocket) {
    return result(state, "REFUSED", "Register the exact current revision at its appointed Pocketing first.")
  }
  const next = settleHeld(state, {...term, status: "computational STANDING PRETEND",
    source: record.source, material: record.source.id, workingThread: term.material, resolution: {impression: record.id, revision: term.revision,
      placement: record.plane, prospective: record.standing.one?.id ?? null,
      receiving: {door: record.mixing.floorDoor.door.origin, wall: record.mixing.wall.id, road: record.road}, ...scope}})
  return result({...next, pose: "THREE · STANDING · Pretendinging FOR REAL",
    cob: {...next.cob, ready: true, side: "HERE ALONGSIDE"}}, "PRETEND",
    "Computational Resolutioning furnished. The native material refusal remains.")
}

function boxHit(origin, terminal, bounds) {
  let enter = 0, exit = 1
  const delta = subtract(terminal, origin)
  for (let i = 0; i < 3; i++) {
    const [low, high] = bounds.map(point => point[i])
    if (Math.abs(delta[i]) < 1e-9) {
      if (origin[i] < low || origin[i] > high) return null
      continue
    }
    const a = (low - origin[i]) / delta[i], b = (high - origin[i]) / delta[i]
    enter = Math.max(enter, Math.min(a, b))
    exit = Math.min(exit, Math.max(a, b))
    if (enter > exit) return null
  }
  return enter < 1 ? add(origin, scale(delta, enter)) : null
}

export function visibility(geometry, record) {
  const stock = geometry.operating.route.stock["cb:seat-back"]
  const rear = [record.body.seat[0], geometry.atlas.eye[1], record.body.cup.nativeOrigin[2]]
  const sample = origin => {
    const obstruction = boxHit(origin, record.plane.center, stock.bounds)
    return {origin, target: record.plane.center, visibility: obstruction ? "occluded" : "clear of Seat-back",
      obstruction, source: record.source.id, pocket: record.pocket, authorization: record.authorization}
  }
  return {appointed: sample(record.approach.origin), rear: sample(rear), stock: stock.bounds}
}
