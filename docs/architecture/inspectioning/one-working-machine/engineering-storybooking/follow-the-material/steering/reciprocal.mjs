import {add, subtract} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"
import {turnAbout} from "../../../../../../../assets/js/workshop/floatationing/aperture.js"

export function transverseRibbon(geometry, degrees = 45) {
  const {ninth, joints, operating} = geometry
  const anchor = ninth.configurationTrial.barDefault
  const axis = [1, 0, 0]
  const width = operating.appointments.here
  const ends = point => [-width / 2, width / 2].map(dx => add(point, [dx, 0, 0]))
  const bar = ends(anchor)
  const seam = ends(joints.exchange.door.origin)
  const half = ninth.cursorTrial.widths[1] / 2
  const ribbon = [add(seam[0], [0, -half, 0]), add(seam[1], [0, -half, 0]),
    add(seam[1], [0, half, 0]), add(seam[0], [0, half, 0])]
  const swing = ribbon.map(point => turnAbout(point, anchor, axis, degrees * Math.PI / 180))
  const center = joints.exchange.door.origin
  const groundCenter = [center[0], operating.datum.nativeGroundY, center[2]]
  return {
    id: "transverse-Ribbon",
    office: "TRANSVERSE SEAM · Ribbon passage OUT OVER ACROSS",
    relation: {support: "transverse SEAM", passage: "Way shaped in correspondence with the Ribbon", material: "finite JANUSITE Ribbon"},
    axis, bar, width, seam, ribbon, swing, degrees, center, groundCenter,
    floor: [[-2, 0, -2], [2, 0, -2], [2, 0, 2], [-2, 0, 2]].map(offset => add(groundCenter, offset)),
    nineTowardZero: [center, groundCenter], zeroTowardNine: [groundCenter, center],
    vertical: subtract(center, groundCenter),
    scope: "native +X supporting-line origin, constitutional FOUR span, and signed 45° swing comparison; mounted purchases pending",
  }
}

export function gaugeReadback(geometry) {
  const candidates = geometry.cubical.reference_comparisons
  return {
    label: "THIS ONE OSCILLATIONING AIRINESS GAUGE",
    office: "FOUR · return-inspection and material comparison relative to the fixed reference from THREE",
    reference: candidates[0].reference, frame: candidates[0].frame,
    candidates: candidates.map(({candidate, signed_radius_difference, maximum_separation}) =>
      ({candidate, signedRadiusDifference: signed_radius_difference, maximumSeparation: maximum_separation})),
    rearBearing: geometry.mixing.gauge,
    operativeLaw: null, oscillatingStock: null, gaugedAiriness: null,
  }
}
