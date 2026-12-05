import {nativePocketChart, samePoint, squareUse} from "../../../../../constitutional-invariants/origin-registration.mjs"
import {add, cross, dot, scale, subtract, unit} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"
import {turnAbout} from "../../../../../../../assets/js/workshop/floatationing/aperture.js"
import {embodied} from "./impression.mjs"
import {currentTerm, pocket, targetRegistration} from "./model.mjs"
import {furnishRoom, opportunity} from "./inhabit.mjs"
import {exchangeWitness} from "./registration.mjs"

const zero = [0, 0, 0], x = [1, 0, 0], y = [0, 1, 0], z = [0, 0, 1]
const radians = angle => angle * Math.PI / 180
const mix = (a, b, t) => add(a, scale(subtract(b, a), t))
const midpoint = (a, b) => mix(a, b, .5)
const datum = (geometry, id) => geometry.composition.things.find(thing => thing.id === id)
const nativeChart = "Composed World"
const detachedGalleryBoundary = [[-1,-2],[1,-2],[2,-1],[2,1],[1,2],[-1,2],[-2,1],[-2,-1]]
const basis = [x, y, z]
const baseline = "044cf6ad8c8e41f3cc84f0d6b1625bbe474decc9"
const column = (point, axes) => axes.map(axis => dot(point, axis))

export function stageFurnishment(geometry,origin) {
  const [left,right]=origin.seam.projected
  const along=unit(subtract(right,left)), down=scale(origin.next.basis[1],-1)
  const span=Math.hypot(...subtract(right,left))
  const {widths:stock,opening}=geometry.ninth.cursorTrial
  const center=midpoint(left,right)
  const edges=[(span-opening[0])/2,(span+opening[0])/2]
  const point=(u,v)=>add(left,add(scale(along,u),scale(down,v)))
  const face=(a,b,c,d)=>[point(a,b),point(c,b),point(c,d),point(a,d)]
  const depth=geometry.operating.appointments.here
  return {id:"apron", support:origin.seam.id, seam:[left,right], center, span, along, down, depth,
    panels:[face(0,0,edges[0],depth),face(edges[1],0,span,depth),face(edges[0],opening[1],edges[1],depth)],
    aperture:{id:"stage:ribbon-opening", vertices:face(edges[0],0,edges[1],opening[1]),
      size:opening, stock, margins:opening.map((extent,i)=>(extent-stock[i])/2)},
    issuance:{id:"seam:originating-string-line", origin:center, office:"originating SEAM issuance", cursorTransform:null},
    eye:{id:origin.references.ceiling.id, origin:center},
    mount:null, source:"Round-two perpendicular Stage Apron and retained .30 × .16 Ribbon comparison"}
}

export function inauguralPassage(stage,origin,labor) {
  if (!stage?.aperture || !labor || !labor.purchase || !Number.isFinite(labor.directed) || labor.directed<=0 ||
      stage.support!==origin.seam.id || stage.panels?.length!==3 || Math.abs(stage.span-4)>1e-8 ||
      !stage.seam.every((point,i)=>samePoint(point,origin.seam.projected[i])) ||
      !samePoint(stage.issuance?.origin,stage.eye?.origin) ||
      !samePoint(stage.center,midpoint(...stage.seam)) ||
      !samePoint(stage.eye.origin,stage.center)) return null
  const {aperture}=stage
  if (aperture.vertices?.length!==4 || aperture.size?.length!==2 || aperture.stock?.length!==2 ||
      !aperture.size.every((size,i)=>size>aperture.stock[i] && aperture.stock[i]>0 &&
        Math.abs(aperture.margins[i]-(size-aperture.stock[i])/2)<1e-8)) return null
  const [a,b,c,d]=aperture.vertices
  if (!samePoint(midpoint(a,b),stage.center) ||
      !samePoint(subtract(b,a),scale(stage.along,aperture.size[0])) ||
      !samePoint(subtract(d,a),scale(stage.down,aperture.size[1])) ||
      !samePoint(c,add(b,subtract(d,a)))) return null
  return {id:stage.aperture.id, support:stage.support, pull:labor.id, center:stage.center,
    directedOpening:aperture.vertices, scope:"PRETEND signed aperture and Ribbon section comparison", actualAcquisitionDelta:0, receipt:null}
}

export function furnishTheatre(geometry, origin = null) {
  const door = geometry.joints.exchange.door
  const table = datum(geometry, "table")
  const rail = datum(geometry, "rail")
  const eye = geometry.atlas.eye
  const aperture = datum(geometry, "here-square")
  const corners = origin?.here.corners ?? aperture.paths[0].slice(0, 4)
  const fold = datum(geometry, "fold")
  const doorSource = "machine-atlas/third/measurements.json#/reinspection/roomings"
  // The registered Theatre uses the eight World ROOMING edges. The older flat Gallery has a separate chart.
  const gallery = geometry.atlas.reinspection.roomings.map((room, i, rooms) => {
    const left = midpoint(rooms[(i + rooms.length - 1) % rooms.length].edge, room.edge)
    const right = midpoint(room.edge, rooms[(i + 1) % rooms.length].edge)
    return {id: "theatre:door/" + (i + 1), ordinal: i + 1, room: room.id, origin: room.edge,
      from: room.seam, toward: room.first, direction: room.u, angle: room.angle,
      path: [left, room.edge, right], scope: "World Gallery edge and first working extent; mounted jamb and Table joint unproved",
      table: {id: table.id, reference: table.anchor, standing: room.first, mount: null},
      detached: {id: "flat-drafting/door/" + i, chart: "Detached eight-door plan",
        vertices: [[0,0], detachedGalleryBoundary[i], detachedGalleryBoundary[(i+1)%rooms.length]],
        source: "WedgingGeometry.outline/0; ComingAboardAppliance.doors/0", commonTransform: null},
      source: doorSource}
  })
  const bellows = [0, 12, 24, 36].map((angle, sample) => {
    const theta = radians(angle)
    const center = add(door.origin, [.9 * (1 - Math.cos(theta)), 0, .9 * Math.sin(theta)])
    const u = [Math.cos(theta), 0, -Math.sin(theta)]
    const normal = cross(u, y)
    const vertices = [[-1,-1],[1,-1],[1,1],[-1,1]].map(([a, b]) => add(center, add(scale(u, a * .31), scale(y, b * .31))))
    return {sample, angle, center, vertices, basis: [u, y, normal], authority: "inherited Bellows presentation sample"}
  })
  const next = origin?.next.corners ?? geometry.motor.composition.landings.particular
  const bridgeEnd = datum(geometry, "bridge").paths[0].at(-1)
  const tube = geometry.motor.composition.tube.receiver.origin
  const course = exchangeWitness(geometry)
  const hereFrame = squareFrame(corners)
  const returningFrame = squareFrame(next)
  const lifted = expressBetween(hereFrame, returningFrame, bridgeEnd)
  return {gallery, table, rail, eye, bellows, corners, next, aperture, fold,
    stage:origin ? stageFurnishment(geometry,origin) : null,
    originUse:origin ? {...squareUse(origin,"ordinary Theatre"),receiverChart:nativePocketChart} : null,
    foldWorld: geometry.operating.circularFold,
    fit: {bridgeEnd, tube, interval: Math.hypot(...subtract(tube, bridgeEnd)),
      remainder: subtract(tube, bridgeEnd), unmounted: true,
      above: course.returning.seamSample, incoming: course.incoming.path.at(-1),
      leadElevation: course.returning.seamSample[1] - course.incoming.path.at(-1)[1],
      geometry: {hereFrame, returningFrame, transformedBridgeComparison: lifted,
        transformedInterval: Math.hypot(...subtract(tube, lifted)),
        scope: "Rigid frame comparison only; neither Bridge nor Tube is carried by this computation."},
      nativeRefusal: course.refusal,
      upOne: geometry.motor.composition.landings.upOne,
      landings: ["landinging", "here-approaching", "next-approaching"].map(id => datum(geometry, id)).filter(Boolean),
      inChart: "Native World, bounded bridge and Tube addresses. Coming Aboard Fold hinge is separately charted."}}
}

function squareFrame([a, b, c, d]) {
  const right = unit(subtract(b, a)), up = unit(subtract(d, a))
  return {origin: midpoint(a, c), basis: [right, up, cross(right, up)]}
}

export function openingSquare(theatre, fraction) {
  const {hereFrame, returningFrame} = theatre.fit.geometry
  const center = mix(returningFrame.origin, hereFrame.origin, fraction)
  const rightFrom = returningFrame.basis[0], rightToward = hereFrame.basis[0]
  const angle = Math.atan2(dot(y, cross(rightFrom, rightToward)), dot(rightFrom, rightToward))
  return theatre.next.map(point =>
    turnAbout(add(center, subtract(point, returningFrame.origin)), center, y, angle * fraction))
}

function expressBetween(from, toward, point) {
  const local = column(subtract(point, from.origin), from.basis)
  return toward.basis.reduce((result, axis, i) => add(result, scale(axis, local[i])), toward.origin)
}

export function installTheatre(state) {
  return {...state, theatre: {opened: null, groundward: null, choice: null, approval: null, turns: [], rail: [], railView: null}}
}

export function openTheatre(state, theatre, pull) {
  if (state.theatre.opened || !pull || pull.cancel || pull.dy < 28 || Math.abs(pull.dx) > pull.dy * .65) return state
  return {...state, theatre: {...state.theatre, opened: {
    id: "toy-box/pull/1", direction: "DOWN TOWARD HERE", chart: "HERE and originating Fold readbacks",
    release: [pull.dx, pull.dy], here: theatre.corners, reaching: theatre.next, fold: theatre.fold.paths,
    coordinateAuthority: "One inherited originating occasion", actualAcquisitionDelta: 0, receipt: null,
  }}}
}

export function selectDoor(state, geometry, door, selectedPocket = null) {
  if (!state.theatre.opened || !door) return state
  const address = geometry.addresses.find(candidate =>
    candidate.turn === state.inhabitation.fashionLevel && candidate.source.id === door.room)
  if (!address) return state
  const selected = {id: door.id, room: address.key, reference: address.edge, limit: address.source.limit,
    bearing: address.source.u, source: door.source, revision: geometry.atlas.baseline,
    available: opportunity(state, geometry).address?.key === address.key,
    pocket: selectedPocket?.room === address.key ? selectedPocket.key :
      state.grounding[state.view.pocket]?.room === address.key ? state.view.pocket : null}
  return {...state, theatre: {...state.theatre, choice: selected, approval: null}}
}

export function prepareApproach(state, geometry, theatre, mode) {
  const chosen = state.theatre.choice
  const address = geometry.addresses.find(item => item.key === chosen?.room)
  if (!address || !["room", "pocket"].includes(mode) || state.computing.operation) return state
  const target = mode === "pocket" ? state.grounding[chosen.pocket] ?? pocket(geometry, address.index) : null
  if (mode === "pocket" && (!state.inhabitation.rooms[address.key] || !target)) return state
  const plane = target ? targetRegistration(target) :
    {center: add(address.source.first, scale(y, address.rise)), right: cross(address.source.u, y),
      up: y, normal: address.source.u, halfSpans: [.31,.31]}
  const from = address.edge
  const samples = theatre.bellows.map(section => ({...section, authority: "Presentationing only"}))
  const line = {from: address.eye, toward: plane.center, direction: unit(subtract(plane.center, address.eye))}
  const settled = {id: chosen.room + "/TURN/" + mode, source: chosen.id, mode, samples, from, toward: plane.center,
    line, plane, square: theatre.corners, originUse:theatre.originUse, bearing: address.source.angle, target: target?.key ?? null,
    bend: Math.acos(Math.min(1, Math.abs(dot(line.direction, z)))) * 180 / Math.PI,
    revision: chosen.revision, authority: "STAGING only", predecessor: state.theatre.approval?.id ?? null}
  return {...state, theatre: {...state.theatre, approval: settled}}
}

export function approachPoint(approval, theatre, fraction) {
  const span = theatre.bellows.length - 1
  const phase = Math.max(0, Math.min(1, fraction)) * span
  const i = Math.min(span - 1, Math.floor(phase))
  const displacement = subtract(mix(theatre.bellows[i].center, theatre.bellows[i + 1].center, phase - i),
    mix(theatre.bellows[0].center, theatre.bellows[span].center, fraction))
  return add(mix(approval.from, approval.toward, fraction), displacement)
}

export function registerTurn(state, approval) {
  const turns = state.theatre.turns
  const appointed = {...approval, id: approval.id + "/" + (turns.length + 1),
    authority: "one Human-appointed discrete TURN", predecessor: turns.findLast(turn => turn.source === approval.source)?.id ?? null}
  return {...state, theatre: {...state.theatre, approval: appointed, turns: [...turns, appointed]}}
}

export function standWithin(state, geometry) {
  const {approval, choice} = state.theatre
  if (!state.aboard || state.computing.operation || approval?.mode !== "room" ||
      approval.authority !== "STAGING only" || opportunity(state, geometry).address?.key !== choice?.room) return state
  const next = furnishRoom(state, geometry)
  return registerTurn(next, approval)
}

export function offsetBetween(from, toward) {
  if (!from?.point || !toward?.point) return {status: "Missing registered coordinates"}
  if (from.chart !== toward.chart) return {status: "Incompatible charts", from: from.chart, toward: toward.chart}
  const displacement = subtract(toward.point, from.point)
  const left = from.basis ?? basis, right = toward.basis ?? basis
  return {status: "Derived from registered coordinates", chart: from.chart,
    from: from.point, toward: toward.point, displacement, distance: Math.hypot(...displacement),
    basis: left, towardBasis: right, translationInSource: column(displacement, left),
    chartOrigins: [from.frameOrigin ?? from.point, toward.frameOrigin ?? toward.point],
    relativeOrientation: left.map(axis => column(axis, right)),
    source: [from.source, toward.source], revision: baseline}
}

export function bodyOffsets(geometry, settings) {
  const body = embodied(geometry, settings)
  const motor = geometry.motor.composition
  const datumSource = "operating-witness.json#/datum"
  const compositionSource = "motor-witness.json#/composition"
  const frame = (point, source, axes = basis) => ({point, chart: nativeChart, source, basis: axes})
  const head = body.neck
  const direction = body.headDirection
  const shifted = body.eye
  const orientedEar = geometry.operating.datum.ear.map(p => {
    const hip = turnAbout(p, motor.sacral, y, radians(settings.hip))
    return turnAbout(hip, head, body.cup.axes[0], -radians(settings.head))
  })
  const face = motor.monitor
  const incidence = dot(direction, face.axes[2])
  const t = Math.abs(incidence) < 1e-9 ? null : dot(subtract(face.origin, shifted), face.axes[2]) / incidence
  const m = add(shifted, scale(direction, t ?? 0))
  const frames = {
    "world-zero": frame(geometry.operating.datum.worldZero, datumSource),
    "groundward-zero": frame(datum(geometry, "groundward-zero").anchor, datumSource),
    "axle-foot": frame(geometry.operating.datum.axleFoot, datumSource),
    landinging: frame(datum(geometry, "landinging").anchor, datum(geometry, "landinging").source),
    seat: frame(datum(geometry, "seat").anchor, datum(geometry, "seat").source),
    "seated-one": frame(body.seat, compositionSource), sacral: frame(body.hipPivot, compositionSource),
    "seat-contact": frame(motor.contact, compositionSource), "neck": frame(head, compositionSource, body.cup.axes),
    "head": frame(midpoint(...orientedEar), datumSource, [body.cup.axes[0], cross(direction, body.cup.axes[0]), direction]),
    eye: frame(shifted, "embodied · neck pitch and sacral yaw"),
    monitor: frame(datum(geometry, "monitor").anchor, datum(geometry, "monitor").source),
    "represented-monitor": frame(face.origin, compositionSource, face.axes), "near": frame(motor.near.origin, compositionSource, motor.near.axes),
    "gallery-door": frame(geometry.joints.exchange.door.origin, "joints-witness.json#/exchange/door"),
    cup: frame(body.cup.origin, compositionSource, body.cup.axes),
    "collar-impressioning": frame(geometry.joints.needle.inkwell, "joints-witness.json#/needle/inkwell"),
  }
  frames["transverse-ears"] = frames.head
  return {frames, ears: orientedEar, bearing: direction, intersection: t !== null && t >= 0 ?
    {point: m, signedDistance: t, coordinates: column(subtract(m, face.origin), face.axes), namedPlane: "represented monitor"} : null,
    physicalMount: null}
}

export function theatreRegisters(geometry, theatre) {
  const neutral = bodyOffsets(geometry, {hip: 0, head: 0})
  const addRow = (key, name, path, source, toward, office) => ({
    id: key, key, name, geometry: [path], origin: path.at(-1), chart: nativeChart,
    source, revision: baseline, predecessor: source, dimensions: null, toward, through: [],
    form: "derived from the registered source chart", group: "Situationing Dollhouse Theatre",
    status: ["Source-backed"], disposition: "REGISTERED within source scope",
    office, inspection: "Bug-Eyed Regarding Ball", according: "Preserve exact reference and authority",
  })
  return [
    ...theatre.gallery.map(door => ({...addRow(door.id, "Gallery Door " + door.ordinal, door.path, door.source,
      ["roundabout-gallery", "table"], door.scope), origin: door.origin, form: "signed World plan edge",
        through: [{id: door.detached.id, attachment: door.detached}, {id: "AI:table", comparison: door.table}]})),
    addRow("transverse-ears", "Transverse head bearing between the ears", neutral.ears,
      "operating-witness.json#/datum/ear", ["head", "neck", "eye"], "Bodily reference with measured source endpoints"),
    addRow("represented-monitor", "Monitor · represented plane", [geometry.motor.composition.monitor.origin],
      "motor-witness.json#/composition/monitor", ["monitor", "seam", "glass"], "Independent modeled monitor frame"),
    addRow("axle-foot", "Square axle · Groundward foot", [geometry.operating.datum.axleFoot],
      "operating-witness.json#/datum/axleFoot", ["axle", "landinging", "groundward-zero"], "Native World datum"),
  ]
}

export function registeredOffset(a, b, bodily) {
  function record(row) {
    if (!row) return null
    const current = bodily.frames[row.key]
    if (current) return current
    const frame = row.chart?.axes && row.chart?.origin ? row.chart : null
    return {point: row.origin, basis: frame?.axes ?? basis, frameOrigin: frame?.origin,
      chart: frame ? nativeChart : row.chart ?? nativeChart, source: row.source}
  }
  return offsetBetween(record(a), record(b))
}

export function recordSquare(previous, next, theatre) {
  if (previous.framework.frameIndex === next.framework.frameIndex || !next.theatre) return next
  const term = currentTerm(previous) ?? previous.towardStanding[previous.view.pocket]?.terms.at(-1)
  const history = next.theatre.rail
  const result = next.framework.history.at(-1)
  const id = "square/furnished/" + next.framework.frameIndex
  const standing = {id, predecessor: history.at(-1)?.id ?? "toy-box/pull/1", reference: theatre.corners,
    appointed: theatre.next, upOne: theatre.fit.upOne, station: next.framework.frameIndex, consequence: result ?? null,
    material: term?.material ?? null, term: term?.id ?? null, bearing: term?.originatingImpression?.at(-1) ?? null,
    discreteTurn: previous.theatre.approval ?? previous.theatre.turns.at(-1) ?? null, receiving: previous.view.pocket, regard: previous.view,
    authority: "bounded executive computational RE-STEP"}
  return {...next, theatre: {...next.theatre, rail: [...history, standing], railView: standing.id, approval: null}}
}

export function navSquare(state, id) {
  const destination = state.theatre.rail.find(entry => entry.id === id)
  if (!destination || state.held || state.computing.operation) return state
  return {...state, view: {...state.view, ...destination.regard},
    theatre: {...state.theatre, railView: id}}
}
