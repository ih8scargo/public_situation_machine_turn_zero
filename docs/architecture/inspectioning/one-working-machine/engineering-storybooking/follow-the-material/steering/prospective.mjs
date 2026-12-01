import {add, dot, scale, subtract} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"
import {turnAbout} from "../../../../../../../assets/js/workshop/floatationing/aperture.js"
import {foldCandidate, innerRibbon, local, profile, sourceLength, world} from "./footing-geometry.mjs"

const norm = vector => Math.hypot(...vector)

export function standingReferences(registers) {
  const {current, next} = registers
  return {
    zero: {office: "CURRENT STANDING — ZERO", id: current.id, origin: current.frame.origin},
    one: next ? {office: "PROSPECTIVE STANDING — ONE", id: next.id, origin: next.frame.origin,
      basis: next.frame.basis, bearing: next.bearing, upOut: next.signedOffset, acquired: false} : null,
  }
}

export function prospectiveComparison({registers, footings}) {
  if (!registers.next || !footings.length) return null
  const {zero, one} = standingReferences(registers)
  const frame = registers.current.frame
  const next = registers.next.frame
  const index = footings.length + 1
  const length = sourceLength(index)
  const start = footings.at(-1).sourceInterval[1]
  const proposed = [...footings, {id: zero.id + "/stock-comparison/" + index,
    sourceInterval: [start, start + length], length}]
  const current = foldCandidate(proposed, registers)
  const points = current.bands.flatMap(band => band.sections.flatMap(section => section.corners))
  const roundTrip = point => local(frame, world(next, local(next, world(frame, point))))
  const passiveResidual = Math.max(...points.map(point => norm(subtract(point, roundTrip(point)))))
  const passiveGap = current.overpass.gap === null ? null :
    norm(subtract(roundTrip(current.overpass.first.point), roundTrip(current.overpass.second.point)))

  // Keep the feed end of the helix fixed. Test sharing the local signed UP/OUT
  // with the loaded winding axis and giving the contacting old interval the UP
  // component as extra axial travel. The stock length fixes its new angular span.
  const rise = dot(one.upOut, frame.up)
  const reach = dot(one.upOut, frame.out)
  const tilt = Math.atan2(reach, rise)
  const active = innerRibbon(proposed, registers, 1, true, rise)
  const pivot = active.feed.lead.at(-1)
  const turn = point => turnAbout(point, pivot, [1, 0, 0], tilt)
  const before = active.bands[0].sections[0].corners
  const bands = active.bands.map(band => ({...band, sections: band.sections.map(section =>
    ({point: turn(section.point), corners: section.corners.map(turn)}))}))
  const occupied = bands.flatMap(band => band.sections.flatMap(section => section.corners))
  const floor = occupied.reduce((lowest, point) => point[1] < lowest[1] ? point : lowest)
  const seamGap = Math.max(...before.map((point, index) => norm(subtract(point, bands[0].sections[0].corners[index]))))
  const overpass = active.overpass.first ? {...active.overpass,
    first: {...active.overpass.first, point: turn(active.overpass.first.point)},
    second: {...active.overpass.second, point: turn(active.overpass.second.point)}} : active.overpass
  const oldest = current.bands.at(-1).sections.at(-1).point
  const moved = bands.at(-1).sections.at(-1).point
  const [first, second] = registers.sourceSlots
  const localPurchase = first && second ? {from: first.station, toward: second.station,
    displacement: subtract(second.contact, first.contact)} : null
  const floorRefusal = floor[1] < -1e-9
  const feedRefusal = seamGap > 1e-9
  return {zero, one, localPurchase,
    current,
    cameraOnly: {reference: one.id, clearance: current.overpass.clearance, sameOccupiedGeometry: true},
    passive: {reference: one.id, maxVertexResidual: passiveResidual,
      clearance: passiveGap === null ? null : passiveGap - profile.thickness},
    prospective: {...active, bands, overpass, rotationDegrees: tilt * 180 / Math.PI, rise, reach,
      terminalDisplacementWorld: subtract(world(frame, moved), world(frame, oldest)),
      floor: {localPoint: floor, worldPoint: world(frame, floor), margin: floor[1]},
      seamGap,
      qualification: "REFUSED · prospective material placement",
      reasons: [
        ...(overpass.overlap ? ["Occupied turns recontact."] : []),
        ...(feedRefusal ? ["The first occupied section twists away from its fixed lead mate."] : []),
        ...(floorRefusal ? ["An occupied corner crosses the current floor."] : []),
        "A fitted linkage and supported occupied sweep toward ONE remain unproved.",
      ],
      accepted: false, actualAcquisitionDelta: 0, receipt: null, payout: null},
  }
}
