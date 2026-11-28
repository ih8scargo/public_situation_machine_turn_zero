import {add, cross, dot, look, scale, subtract, unit} from "./renderer.js"

const eyeOffset = [0, .52, 0]
const gauge = .045
const endpoints = [0, 13]
const mix = (a, b, t) => add(a, scale(subtract(b, a), t))

function bearing(eye, forward, courseUp) {
  const right = unit(cross(forward, courseUp))
  return {eye, forward, right, up: cross(right, forward), lens: 2.05}
}

function intersects(a, b, {min, max}) {
  let entry = 0, exit = 1
  for (let i = 0; i < 3; i++) {
    const delta = b[i] - a[i]
    if (!delta) {
      if (a[i] < min[i] || a[i] > max[i]) return false
      continue
    }
    const first = (min[i] - a[i]) / delta, last = (max[i] - a[i]) / delta
    entry = Math.max(entry, Math.min(first, last))
    exit = Math.min(exit, Math.max(first, last))
    if (entry > exit) return false
  }
  return true
}

export function arrivingCourse(world) {
  // Padding the enclosing boxes admits the entire swept gauge, including between samples.
  const stock = [...world.stock, ...world.shell.stock, ...world.cab.panels, {id: "EIGHTH outer facets", faces: world.facets.map(f => f.face)}]
  const bounds = stock.filter(part => part.faces.length).map(part => {
    const vertices = part.faces.flat()
    return {id: part.id, min: [0, 1, 2].map(i => Math.min(...vertices.map(v => v[i])) - gauge),
      max: [0, 1, 2].map(i => Math.max(...vertices.map(v => v[i])) + gauge)}
  })
  const samples = world.rail.samples.slice(endpoints[0], endpoints[1] + 1)
  const stops = []
  for (let i = 1; i < samples.length; i++) {
    const from = samples[i - 1], to = samples[i]
    for (const [office, offset] of [["COB", [0, 0, 0]], ["alongside eye", eyeOffset]]) {
      const a = add(from.point, offset), b = add(to.point, offset)
      const stop = bounds.find(box => intersects(a, b, box))
      if (stop) stops.push({from: from.id, to: to.id, office, stock: stop.id})
    }
  }
  return {revision: "arriving-bearing-v1", samples, stops, gauge, eyeOffset, stock: bounds.map(b => b.id)}
}

export function coursePose(course, index, angle = 0, reciprocal = false) {
  const start = course.samples[Math.floor(index)], next = course.samples[Math.ceil(index)]
  const fraction = index % 1
  const point = mix(start.point, next.point, fraction)
  const eye = add(point, course.eyeOffset)
  const forward = unit(mix(start.tangent, next.tangent, fraction))
  const up = unit(mix(start.up, next.up, fraction))
  const arrival = bearing(eye, forward, up)
  const base = reciprocal ? unit(subtract(course.samples[0].point, eye)) : forward
  const axis = arrival.up
  const signedForward = unit(add(add(scale(base, Math.cos(angle)), scale(cross(axis, base), Math.sin(angle))),
    scale(axis, dot(axis, base) * (1 - Math.cos(angle)))))
  return {point, arrival, camera: angle || reciprocal ? bearing(eye, signedForward, axis) : arrival}
}

export function flatMonitor(world) {
  const piece = world.stock.find(part => part.id === "cb:monitor")
  const [a, b, c, d] = piece.faces[0]
  const center = scale(add(a, c), .5)
  // A square subwindow of the existing near face, inside both aperture planes.
  const half = .70
  const right = unit(subtract(a, d)), up = unit(subtract(b, a))
  const normal = cross(right, up)
  const corners = [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(([x, y]) =>
    add(add(center, scale(right, x * half)), scale(up, y * half)))
  const fiducials = [center, add(center, scale(right, half)), add(center, scale(up, half))]
  const front = look(add(center, scale(normal, 2.65)), center, 1.75)
  const reciprocal = look(add(center, scale(normal, -2.1)), center, 1.55)
  const aperture = world.cab.aperture
  const signedAperture = eye => [center, ...corners].map(target => ({
    target,
    planes: aperture.z.map(z => {
      const parameter = (z - eye[2]) / (target[2] - eye[2])
      const point = mix(eye, target, parameter)
      const [x, y] = point
      return {point, parameter, margin: Math.min(x - aperture.x[0], aperture.x[1] - x, y - aperture.y[0], aperture.y[1] - y)}
    }),
  }))
  return {id: piece.id + "/face/0", revision: piece.hash, center, right, up, normal, corners, fiducials,
    front, reciprocal, aperture, intercepts: {front: signedAperture(front.eye), reciprocal: signedAperture(reciprocal.eye)}}
}
