import {add, dot, scale, subtract} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"
import {apertureIncidence} from "../../../../../../../assets/js/workshop/floatationing/aperture.js"

const tau = 2 * Math.PI
export const profile = {width: .16, thickness: .04}
const radius = .75
const lowest = .10
const limit = 3
const coilDepth = 1.5
const tolerance = 1e-9

export function world(frame, [u, y, depth]) {
  return add(frame.origin, add(scale(frame.right, u), add(scale(frame.up, y), scale(frame.out, depth))))
}

export const local = (frame, point) => [frame.right, frame.up, frame.out].map(axis => dot(subtract(point, frame.origin), axis))

export function frameRegisters(geometry, index) {
  const {assembly, appointments} = geometry.operating
  const frame = assembly.frames[index]
  const id = "restep-frame/" + (index + 1)
  const nextId = "restep-frame/" + (index + 2)
  const native = assembly.transitions[index]
  const next = assembly.frames[index + 1]
  const historic = geometry.cubical.model
  const ceilingCorners = frame.groundFace.map(corner => add(corner, scale(frame.up, appointments.here)))
  const nativeCircle = geometry.composition.things.find(thing => thing.id === "landinging")
  const localAperture = world(frame, [0, historic.halfway[1], 0])
  const section = {center: localAperture, normal: frame.out, right: frame.right, up: frame.up, halfSpans: [.09, .07]}

  return {
    current: {id, name: "THIS HERE RE-STEPPING FRAME", frame},
    standing: {id: nativeCircle.id, name: "THIS ONE STANDINGING LANDINGING FROM HERE", circle: nativeCircle.paths, center: nativeCircle.anchor},
    here: {id: id + "/approaching-face", name: "THIS HERE APPROACHING LANDINGING", face: frame.face, dimensions: [appointments.here, appointments.toward]},
    next: next ? {id: nextId, name: "THIS NEXT APPROACHING RE-STEPPING FRAME", landinging: "THIS NEXT APPROACHING LANDINGING",
      frame: next, face: next.face, signedOffset: native.displacement, signedTurn: native.angle,
      bearing: {from: frame.origin, toward: native.receiver}, furnished: true} : null,
    capacity: historic.frame.minimum_capacity,
    sourceSlots: (native?.footingStations ?? []).map(station => {
      const source = assembly.footings.find(candidate => candidate.station === station)
      return {station, section: source.section, contact: source.contact, status: "reference available"}
    }),
    ceiling: {id: id + "/ceiling-reference", corners: ceilingCorners, normal: frame.up,
      height: ceilingCorners[0][1], arrived: false},
    entry: next ? {id: nextId + "/entry-reference", point: native.receiver, normal: next.out,
      qualification: "signed prospective reference; actual closure and occupied entry pending"} : null,
    whole: {model: historic.frame.id, vertices: historic.vertices, edges: historic.edges,
      height: historic.frame.ceiling, closureRise: historic.frame.measure,
      inauguralApproach: [[historic.halfway[0], historic.frame.ground, historic.halfway[2]], historic.halfway],
      localCeilingComparison: historic.footings[0].ceiling},
    aperture: section,
  }
}

function norm(vector) {
  return Math.hypot(...vector)
}

// Replay the developed chord measure of the unmodified, 32-interval R12 source.
export function sourceLength(ordinal) {
  const depth = 3 * (1 - .5 ** ordinal)
  const source = i => {
    const angle = i * tau / 32
    const offset = 1 - Math.cos(angle)
    return [radius * Math.sin(angle), -depth * offset / 2, radius * offset]
  }
  return Array.from({length: 32}, (_, i) => norm(subtract(source(i + 1), source(i))))
    .reduce((sum, length) => sum + length, 0)
}

const height = slot => limit - (limit - lowest) * .5 ** slot
const centerline = (angle, y) => [radius * (1 - Math.cos(angle)), y, coilDepth + radius * Math.sin(angle)]
const ribbonBand = (angle, y) => {
  const radial = [-Math.cos(angle), 0, Math.sin(angle)]
  return [[-.5, -.5], [.5, -.5], [.5, .5], [-.5, .5]].map(([w, t]) =>
    add(centerline(angle, y), add(scale(radial, w * profile.width), [0, t * profile.thickness, 0])))
}

function joinSeparation(bands) {
  if (!bands.length || bands.at(-1).angle[1] < tau) {
    return {first: null, second: null, gap: null, clearance: null, overlap: false}
  }
  const ends = [0, ...bands.map(band => band.angle[1])]
  const last = ends.at(-1) - tau
  // y(theta + 2pi) - y(theta) is affine between a fold break or a shifted break.
  const breaks = [0, last, ...ends, ...ends.map(angle => angle - tau)]
    .filter(angle => angle >= 0 && angle <= last)
  const at = angle => {
    const band = bands.find(band => angle <= band.angle[1] + tolerance)
    const fraction = (angle - band.angle[0]) / (band.angle[1] - band.angle[0])
    return {id: band.id, point: centerline(angle, band.heights[0] + fraction * (band.heights[1] - band.heights[0]))}
  }
  return breaks.reduce((tightest, angle) => {
    const first = at(angle)
    const second = at(angle + tau)
    const gap = second.point[1] - first.point[1]
    return !tightest || gap < tightest.gap ? {
      first, second, gap, clearance: gap - profile.thickness, overlap: gap <= profile.thickness + tolerance,
    } : tightest
  }, null)
}

export function innerRibbon(footings, registers, progress = 1, sampleSections = true, terminalRise = 0) {
  let angle = 0
  const posed = [...footings].reverse()
  const bands = posed.flatMap((footing, slot) => {
    const incoming = slot === 0
    if (incoming && progress === 0) return []
    const bottom = incoming ? lowest : height(slot - 1) + progress * (height(slot) - height(slot - 1))
    const top = height(slot) + progress * (height(slot + 1) - height(slot)) +
      (slot === posed.length - 1 ? progress * terminalRise : 0)
    const length = footing.length * (incoming ? progress : 1)
    const start = angle
    const sweep = Math.sqrt(length ** 2 - (top - bottom) ** 2) / radius
    angle += sweep
    const axialPerRadian = (top - bottom) / sweep
    const steps = Math.ceil(sweep / tau * 64)
    const sections = sampleSections ? Array.from({length: steps + 1}, (_, i) => {
      const fraction = i / steps
      const phase = start + sweep * fraction
      const y = bottom + (top - bottom) * fraction
      return {point: centerline(phase, y), corners: ribbonBand(phase, y)}
    }) : []
    return [{id: footing.id, sourceInterval: footing.sourceInterval,
      deployedInterval: [footing.sourceInterval[0], footing.sourceInterval[0] + length], length, sections,
      heights: [bottom, top], angle: [start, angle], axialPitch: axialPerRadian * tau,
      curvatureRadius: (radius ** 2 + axialPerRadian ** 2) / radius, scope: "fixed radial width and axial thickness"}]
  })
  const apertureHeight = registers.whole.inauguralApproach[1][1]
  const lead = [[0, apertureHeight, -.125], [0, apertureHeight, 0],
    ...Array.from({length: 25}, (_, i) => {
      const t = i / 24
      return [0, apertureHeight + (lowest - apertureHeight) * (3 * t ** 2 - 2 * t ** 3), .125 + (coilDepth - .125) * t]
    })]
  const aperture = registers.aperture
  const frame = registers.current.frame
  const hit = apertureIncidence(aperture, world(frame, lead[0]), frame.out)
  const margins = aperture.halfSpans.map((span, i) => span - [profile.width, profile.thickness][i] / 2)
  const overpass = joinSeparation(bands)
  const allCorners = bands.flatMap(band => band.sections.flatMap(section => section.corners))
  const containment = allCorners.length ? [0, 1, 2].map(axis => [
    Math.min(...allCorners.map(point => point[axis])), Math.max(...allCorners.map(point => point[axis])),
  ]) : null
  return {
    source: "R12 / one continuous occupied strip through the Ribbon opening",
    occupiedProfile: profile,
    supply: {trialLength: footings.at(-1)?.sourceInterval[1] ?? 0, actualAvailableLength: null,
      deployedLength: bands.reduce((sum, band) => sum + band.length, 0),
      remainingAtFeed: (footings.at(-1)?.length ?? 0) * (1 - progress),
      leadChordMeasure: lead.slice(1).reduce((sum, point, i) => sum + norm(subtract(point, lead[i])), 0)},
    order: "from feed toward oldest Head; newest placed nearest floor",
    feed: {lead, incidence: hit, margins, admitted: hit.admitted && hit.sign > 0 && margins.every(value => value > 0),
      scope: "straight local feed through a transferred compact gauge; lead mate and swept insertion YELLOW"},
    bands, overpass, containment, curvature: "fixed radius; varying pitch and angle span preserve each centreline measure",
    physicalJoin: null,
  }
}

export function foldCandidate(footings, registers) {
  const stations = Array.from({length: 17}, (_, index) => {
    const progress = index / 16
    const phase = innerRibbon(footings, registers, progress, false)
    return {progress, ...phase.overpass, deployedLength: phase.supply.deployedLength,
      remainingAtFeed: phase.supply.remainingAtFeed}
  })
  return {...innerRibbon(footings, registers), sweep: {
    stations, firstRefusal: stations.find(station => station.overlap) ?? null,
    scope: "sampled unfolding/folding placements; lead and continuous swept fixture clearance pending",
  }}
}

export function materialComparison(geometry, registers) {
  const tube = geometry.motor.composition.tube
  const room = geometry.room
  const compact = room.new_profiles.find(profile => profile.id === "projection:compact-opening")
  const reserve = room.snapshots.find(snapshot => snapshot.state.phase === "reserved" && snapshot.state.reservation?.letter === "R")
  const resolved = room.resolved_material.find(profile => profile.id === "doorway:letter-R")
  const frame = registers.current.frame
  const outlet = geometry.operating.route.gates[0]
  const receiver = geometry.joints.exchange.longhouse
  const compare = (point, direction) => ({world: point, local: local(frame, point),
    direction: [frame.right, frame.up, frame.out].map(axis => dot(direction, axis))})
  return {
    tableCenter: geometry.composition.things.find(thing => thing.id === "table").anchor,
    rail: {office: "XT TO XT RAIL LINE FROM HERE", from: geometry.operating.datum.worldZero,
      toward: geometry.operating.datum.axleFoot},
    ribbonOutlet: compare(outlet.origin, outlet.axis),
    tubeMouth: {id: tube.id, ...compare(tube.source.origin, tube.source.axes[2])},
    galleryFace: {id: receiver.id, ...compare(receiver.origin, receiver.n)},
    leftGap: norm(subtract(outlet.origin, tube.source.origin)),
    rightGap: norm(subtract(tube.receiver.origin, receiver.origin)),
    compact: {shape: compact.id, hash: compact.content_hash, dimensions: [.18, .14],
      reservation: reserve.state.reservation, sourceDigest: reserve.source_digest,
      resolved: {id: resolved.id, hash: resolved.content_hash, frame: resolved.standing_locality.frame},
      resolvedWouldHit: room.measurements.resolved_unit_would_hit_compact_insert},
    earlierClosure: geometry.motor.composition.closure,
    scope: "registered comparison in one chart; installed outlet, Tube, Gallery and Ribbon are unjoined",
  }
}
