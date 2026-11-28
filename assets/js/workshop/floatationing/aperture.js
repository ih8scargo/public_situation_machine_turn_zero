import {add, cross, dot, look, scale, subtract, unit} from "./renderer.js"

const magnitude = value => Math.hypot(...value)
const normalizeMargin = value => Math.abs(value) < 1e-8 ? 0 : value

export function signedAperture(world, monitor) {
  const {x, y, z} = world.cab.aperture
  const [far, near] = [...z].sort((a, b) => a - b)
  const axis = [0, 0, 1]
  const reference = depth => ({
    source: "CAB · signed panel section",
    center: [(x[0] + x[1]) / 2, (y[0] + y[1]) / 2, depth],
    right: [1, 0, 0], up: [0, 1, 0], normal: axis,
    halfSpans: [(x[1] - x[0]) / 2, (y[1] - y[0]) / 2],
  })
  const hinge = world.inspection.up_over
  const tangent = [1, 0, 0]
  const up = world.inspection.axis.direction
  return {
    revision: world.digest,
    display: {source: monitor.id, revision: monitor.revision, center: monitor.center,
      right: monitor.right, up: monitor.up, normal: monitor.normal, corners: monitor.corners},
    reference: reference(near), tunnelingExit: reference(far),
    signedDepth: [near, far].map(depth => dot(subtract(reference(depth).center, monitor.center), axis)),
    seam: {source: hinge.flat_id, origin: hinge.points[0], tangent, up, tangentDotUp: dot(tangent, up),
      qualification: "Digital shared edge · source-owned material mate YELLOW"},
    qualification: "Native digital CAB/monitor registration · embodied aperture mount YELLOW",
  }
}

export function apertureIncidence(reference, eye, ray) {
  const sign = dot(ray, reference.normal)
  if (Math.abs(sign) < 1e-8) return {sign, admitted: false, reason: "Regarding Ray is parallel to the reference plane."}
  const depth = dot(subtract(reference.center, eye), reference.normal) / sign
  const point = add(eye, scale(ray, depth))
  const shift = subtract(point, reference.center)
  const margins = [reference.right, reference.up].map((basis, index) =>
    normalizeMargin(reference.halfSpans[index] - Math.abs(dot(shift, basis))))
  return {sign, depth, point, margins, admitted: depth >= 0 && margins.every(margin => margin >= 0)}
}

export function apertureCourse(world) {
  const facet = world.facets.find(face => face.id === "cb:yt-pipe/outer/28-29/2-3")
  const region = world.seventh.regions[0]
  const edge = world.six.edges[0]
  return [
    {id: facet.id, point: facet.frame.origin, frame: facet.frame, revision: facet.revision,
      label: "EIGHTH", increment: "a", purpose: "Enter through the addressed EIGHTH material facet."},
    {id: region.id, point: region.points.at(-1), path: region.points, revision: world.digest,
      label: "SEVENTH", increment: "b", purpose: "Read the interpolating course and its retained source extent."},
    {id: "room:SIX/edge/0", point: scale(add(edge[0], edge[1]), .5), path: edge, revision: world.six.digest,
      label: "SIXTH", increment: "c", purpose: "Take a Regarding purchase on the retained SIX boundary and compare the Crossing."},
  ].map(record => ({...record, clip: true, kind: "addressed Regarding", via: "Bug-Eyed aperture"}))
}

export function turnAbout(point, origin, axis, angle) {
  const offset = subtract(point, origin)
  return add(origin, add(add(scale(offset, Math.cos(angle)), scale(cross(axis, offset), Math.sin(angle))),
    scale(axis, dot(axis, offset) * (1 - Math.cos(angle)))))
}

export function crossingPose(aperture, monitor, index, apertureSide) {
  const hinge = aperture.seam
  const angle = index * Math.PI / 8
  const base = apertureSide === "reciprocal" ? monitor.reciprocal : monitor.front
  const rotate = point => turnAbout(point, hinge.origin, hinge.tangent, angle)
  const rotateVector = vector => turnAbout(vector, [0, 0, 0], hinge.tangent, angle)
  return {angle, eye: rotate(base.eye), forward: rotateVector(base.forward),
    right: rotateVector(base.right), up: rotateVector(base.up), lens: base.lens,
    normal: rotateVector(aperture.display.normal)}
}

export function framingWitness(world, comparisons) {
  const ground = world.fixed.zero_one[1]
  const zero = world.fixed.zero_one[0]
  const one = world.fixed.zero_one[2]
  const up = unit(subtract(one, ground))
  // R01 HERE to NEXT supplies the +Z comparison direction. The material join has its own receipt.
  const over = world.coordinates.depth
  const out = add(up, over)
  const end = add(one, out)
  const seam = world.seventh.regions[0]
  const ramp = seam.points.map((point, i, points) => {
    const t = i / (points.length - 1)
    return add(point, scale(out, t * t * (3 - 2 * t)))
  })
  const nextTangent = unit(subtract(ramp.at(-1), ramp.at(-2)))
  const localOver = unit(out)
  const localUp = unit(turnAbout(up, [0, 0, 0], cross(over, up), Math.PI / 4))
  const downAndOut = unit(subtract(localOver, localUp))
  const developed = points => points.slice(1).reduce((length, p, i) => length + magnitude(subtract(p, points[i])), 0)
  return {ground, zero, one, up, over, normal: cross(over, up), out, end,
    extent: magnitude(out), signedDegrees: Math.atan2(dot(out, up), dot(out, over)) * 180 / Math.PI,
    projectedXZ: Math.hypot(out[0], out[2]),
    localProjectioning: {origin: end, localUp, localOver, downAndOut,
      down: dot(downAndOut, localUp), out: dot(downAndOut, localOver),
      reciprocalUpstanding: scale(downAndOut, -1), transportedEndTangent: nextTangent,
      qualification: "Next-chart vector comparison · no acquired recursively fashioned stock"},
    source: seam.id, native: seam.points, ramp,
    inverse: ramp.map((point, i) => subtract(point, scale(out, (i / (ramp.length - 1)) ** 2 *
      (3 - 2 * i / (ramp.length - 1))))),
    developed: {native: developed(seam.points), carried: developed(ramp)},
    rigidSIX: world.six.digest, frozen: comparisons.frozen_pose.digest,
    acquiredFootings: [], ceiling: null, eligibility: false,
    refusal: "YELLOW · terminal WEDGE and signed SEVENTH/SIX receiver require finite support. Framing acquisition, Footings and Ceiling withheld."}
}

export function tableRegarding(world, comparisons, height) {
  const table = world.stock.find(piece => piece.id === "cb:table")
  const vertices = table.faces.flat()
  const bounds = [0, 1, 2].map(axis => [Math.min(...vertices.map(point => point[axis])),
    Math.max(...vertices.map(point => point[axis]))])
  const origin = [(bounds[0][0] + bounds[0][1]) / 2, bounds[1][1], (bounds[2][0] + bounds[2][1]) / 2]
  const point = add(origin, [0, height, 0])
  const seams = comparisons.seams.filter(sample => sample.index >= 4 && sample.index <= 7)
  const vector = seams.length ? subtract(point, seams[0].point) : null
  const line = vector ? seams.map(sample => add(sample.point, vector)) : []
  const outer = 1.5, bore = .32
  const cuts = Array.from({length: 4}, (_, i) => i / 3)
  return {source: table.id, revision: table.hash, point, origin, height, up: [0, 1, 0], line,
    sourceSeams: seams.map(sample => sample.id), inverse: vector ? scale(vector, -1) : null,
    localExtent: outer, reciprocalExtent: 2 * outer,
    comparisonMeasures: {
      linearCuts: cuts.map(t => 2 * outer * t),
      radialCuts: cuts.map(t => bore + (outer - bore) * t),
      equalAreaRadiusCuts: cuts.map(t => Math.sqrt(bore * bore + (outer * outer - bore * bore) * t)),
      angularCuts: cuts.map(t => 2 * Math.PI * t),
      outerArcPerThird: outer * 2 * Math.PI / 3,
      outerChordPerThird: 2 * outer * Math.sin(Math.PI / 3)
    },
    camera: look(add(point, [2.5, 1, 4]), scale(add(point, origin), .5), 2.05),
    qualification: "YELLOW · Table-top comparison datum. No fitted RE-ZIPPERING receiver or appointed assisted COB Card."}
}
