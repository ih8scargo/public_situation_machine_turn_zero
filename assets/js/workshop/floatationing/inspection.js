import {add, cross, dot, far, near, project, projection, scale, sectionDistance, sectionPlane, subtract, unit} from "./renderer.js"

import {turnAbout} from "./aperture.js"

const epsilon = 1e-7
export const clearance = .18
export const keyboardTurn = Math.PI / 12
export const wheelGain = .005
export const keyboardNear = .25

export function screenRay(camera, x, y, width, height) {
  const horizontal = (x / width * 2 - 1) * camera.aspect / camera.lens
  const vertical = (1 - y / height * 2) / camera.lens
  return unit(add(camera.forward, add(scale(camera.right, horizontal), scale(camera.up, vertical))))
}

function triangle(origin, direction, a, b, c) {
  const ab = subtract(b, a), ac = subtract(c, a)
  const p = cross(direction, ac), determinant = dot(ab, p)
  if (Math.abs(determinant) <= epsilon) return null
  const from = subtract(origin, a), q = cross(from, ab)
  const u = dot(from, p) / determinant, v = dot(direction, q) / determinant
  const distance = dot(ac, q) / determinant
  return u >= -epsilon && v >= -epsilon && u + v <= 1 + epsilon && distance > epsilon ? distance : null
}

export function surfaceHits(scene, origin, direction, section, accept = () => true) {
  const hits = []
  for (const surface of scene.surfaces) {
    const [first, second, third] = surface.face
    const u = unit(subtract(second, first)), normal = unit(cross(u, subtract(third, first)))
    const distances = []
    for (let i = 2; i < surface.face.length; i++) {
      const distance = triangle(origin, direction, first, surface.face[i - 1], surface.face[i])
      if (distance === null) continue
      const point = add(origin, scale(direction, distance))
      if (surface.clip && sectionDistance(point, section) > epsilon || !accept(point)) continue
      distances.push(distance)
    }
    if (!distances.length) continue
    const distance = Math.min(...distances)
    const point = add(origin, scale(direction, distance))
    hits.push({id: surface.id, label: surface.label, revision: surface.revision, point, distance,
      transparent: surface.transparent, clip: surface.clip, frame: {origin: first, u, v: cross(normal, u), normal}})
  }
  return hits.sort((a, b) => a.distance - b.distance || a.id.localeCompare(b.id))
}

function clippedSegment(a, b, section, projectionCamera) {
  let first = 0, last = 1
  const clipUpper = (x, y, limit) => {
    if (x > limit && y > limit) return false
    if (x > limit) first = Math.max(first, (limit - x) / (y - x))
    if (y > limit) last = Math.min(last, (limit - x) / (y - x))
    return first <= last
  }
  if (section && !clipUpper(sectionDistance(a, section), sectionDistance(b, section), epsilon)) return null
  const depth = point => dot(subtract(point, projectionCamera.eye), projectionCamera.forward)
  if (!clipUpper(-depth(a), -depth(b), -near) || !clipUpper(depth(a), depth(b), far)) return null
  const at = t => add(a, scale(subtract(b, a), t))
  return [at(first), at(last), first, last]
}

// The section is a Regarding mask. Retained stock still bounds the camera sweep.
export function sweepRegarding(geometry, eye, origin, axis, requested) {
  const step = Math.PI / 72
  const count = Math.ceil(Math.abs(requested) / step)
  const section = sectionPlane({section: "open"})
  let end = eye, angle = 0
  for (let i = 1; i <= count; i++) {
    const attempted = Math.sign(requested) * Math.min(i * step, Math.abs(requested))
    const next = turnAbout(eye, origin, axis, attempted)
    const delta = subtract(next, end), length = Math.hypot(...delta)
    if (length <= epsilon) return {eye: end, angle, samples: i - 1,
      reason: angle ? undefined : "No resolved turning radius."}
    const obstruction = surfaceHits(geometry, end, unit(delta), section)
      .find(hit => !hit.transparent && hit.distance < length + .045)
    if (obstruction) return {eye: end, angle, samples: i - 1, obstruction, attempted}
    end = next
    angle = attempted
  }
  return {eye: end, angle, samples: count}
}

// Check the actual screen direction and visibility of each endpoint before tracing a source chord.
export function railChord(view, state, a, b) {
  const {geometry, camera, width, height} = view
  const section = sectionPlane(state)
  const points = [a, b].map(point => {
    if (sectionDistance(point, section) > epsilon) return null
    const pixel = project(point, camera, width, height)
    if (!pixel || dot(subtract(point, camera.eye), camera.forward) > far) return null
    const delta = subtract(point, camera.eye), length = Math.hypot(...delta)
    const obstruction = surfaceHits(geometry, camera.eye, unit(delta), section)
      .find(hit => !hit.transparent && hit.distance < length - .015)
    return obstruction ? null : pixel
  })
  if (points.some(point => !point)) return {reason: "The RAIL chord is hidden or outside the aperture."}
  const vector = subtract(points[1], points[0]), length = Math.hypot(...vector)
  if (length < 1) return {reason: "The RAIL chord is too near end-on to resolve a screen direction."}
  return {points, vector, direction: scale(vector, 1 / length), length}
}

// Resolve a screen purchase on the finite, rendered chord. Perspective requires
// a depth correction before returning to the material interval.
export function railPurchase(view, state, rail, index, pixel, tolerance = 9) {
  const a = rail[index], b = rail[index + 1]
  const chord = railChord(view, state, a.point, b.point)
  if (chord.reason) return chord
  const projected = Math.max(0, Math.min(1, dot(subtract(pixel, chord.points[0]), chord.direction) / chord.length))
  const nearest = add(chord.points[0], scale(chord.vector, projected))
  const gap = Math.hypot(...subtract(pixel, nearest))
  if (gap > tolerance) return {reason: "The pointer left the admitted RAIL chord.", gap}
  const depth = p => dot(subtract(p, view.camera.eye), view.camera.forward)
  const t = projected * depth(a.point) / ((1 - projected) * depth(b.point) + projected * depth(a.point))
  const blend = (first, last) => add(first, scale(subtract(last, first), t))
  const point = blend(a.point, b.point)
  const ray = subtract(point, view.camera.eye)
  const obstruction = surfaceHits(view.geometry, view.camera.eye, unit(ray), sectionPlane(state))
    .find(hit => !hit.transparent && hit.distance < Math.hypot(...ray) - .015)
  if (obstruction) return {reason: "The RAIL chord is occluded by " + obstruction.id + ".", obstruction}
  return {index, t, gap, point, pair: [a.id, b.id], progress: a.distance + t * (b.distance - a.distance),
    tangent: unit(blend(a.tangent, b.tangent)), up: unit(blend(a.up, b.up)), chord}
}

export function pick(view, state, x, y) {
  const {geometry, camera, width, height} = view
  const direction = screenRay(camera, x, y, width, height)
  const section = sectionPlane(state)
  const admitted = p => {
    const depth = dot(subtract(p, camera.eye), camera.forward)
    return depth >= near - epsilon && depth <= far + epsilon
  }
  const surfaces = surfaceHits(geometry, camera.eye, direction, section, admitted)
  const faces = surfaces.filter(hit => hit.distance <= (surfaces[0]?.distance ?? 0) + .006)
  const lines = []

  for (const line of geometry.paths) {
    for (let i = 1; i < line.path.length; i++) {
      const clipped = clippedSegment(line.path[i - 1], line.path[i], line.clip ? section : null, camera)
      if (!clipped) continue
      const [a, b, first, last] = clipped
      const pa = projection(a, camera, width, height), pb = projection(b, camera, width, height)
      const dx = pb.x - pa.x, dy = pb.y - pa.y
      const t = Math.max(0, Math.min(1, ((x - pa.x) * dx + (y - pa.y) * dy) / (dx * dx + dy * dy || 1)))
      const pixelGap = Math.hypot(pa.x + t * dx - x, pa.y + t * dy - y)
      if (pixelGap > 7) continue
      const along = t * pa.depth / ((1 - t) * pb.depth + t * pa.depth)
      const point = add(a, scale(subtract(b, a), along))
      const depth = dot(subtract(point, camera.eye), camera.forward)
      const lineRay = unit(subtract(point, camera.eye))
      const occludingFace = surfaceHits(geometry, camera.eye, lineRay, section, admitted).find(hit => !hit.transparent)
      if (occludingFace && occludingFace.distance < Math.hypot(...subtract(point, camera.eye)) - .015) continue

      const sample = line.samples?.[(first + along * (last - first)) < .5 ? 0 : 1]
      const record = {id: sample?.id ?? line.id, point,
        frame: {origin: line.path[i - 1], u: unit(subtract(line.path[i], line.path[i - 1])), up: sample?.up},
        pixelGap, depth, clip: line.clip}
      lines.push(record)
    }
  }
  lines.sort((a, b) => a.pixelGap - b.pixelGap || a.depth - b.depth)
  const best = lines[0]
  if (!best) return faces
  const adjoining = lines.filter(l => l.pixelGap <= best.pixelGap + 1 && Math.abs(l.depth - best.depth) <= .12)
  const tied = faces.filter(face => Math.abs(dot(subtract(face.point, camera.eye), camera.forward) - best.depth) < .015)
  return [...new Map([...tied, ...adjoining.slice().reverse(), best].map(hit => [hit.id, hit])).values()]
}

function fixedEyeWitness(witness) {
  const {eye, bearing, axes} = witness.record
  const [right, up] = axes
  const lens = witness.states[0].t / witness.states[0].half
  const camera = {eye, forward: bearing, right, up, lens, aspect: 1}
  const ordered = [[0, 1], [1, 1], [1, 0], [0, 0]]

  const sections = witness.states.map(section => {
    const distance = dot(subtract(section.origin, eye), section.normal)
    const corners = ordered.map(([x, y]) => {
      const direction = screenRay(camera, x, y, 1, 1)
      const signedIncidence = dot(direction, section.normal)
      const point = add(eye, scale(direction, distance / signedIncidence))
      const inverse = projection(point, camera, 1, 1)
      return {point, signedIncidence, inverseResidual: Math.hypot(x - inverse.x, y - inverse.y)}
    })
    return {depth: distance, halfWidth: section.half, corners}
  })
  const returnError = Math.max(...sections[0].corners.map((c, i) =>
    Math.hypot(...subtract(c.point, sections.at(-1).corners[i].point))))
  return {source: witness.source, sourceSHA256: witness.source_sha256, address: witness.record.address,
    origin: eye, signedBearing: bearing, sections, returnError}
}

export function lockSelection(state, camera, geometry, source, worldDigest, witness) {
  if (!source.point) return {error: "Choose a finite point, edge, or face for Regarding LOCK."}
  const offset = subtract(source.point, camera.eye)
  if (dot(offset, camera.forward) < near) return {error: "Source lies behind this Regarding. Turn or use its registered section."}
  const range = Math.hypot(...offset)
  const forward = unit(offset)
  const right = unit(cross(forward, camera.up))
  if (Math.hypot(...right) < epsilon) return {error: "The prior UP axis is parallel to this bearing. Turn before taking LOCK."}
  const up = cross(right, forward)
  const obstruction = surfaceHits(geometry, camera.eye, forward, sectionPlane(state))
    .find(hit => !hit.transparent && hit.distance < range - .015)
  const plane = sectionPlane(state)
  const eyeSide = sectionDistance(camera.eye, plane)
  const rate = dot(forward, plane.slice(0, 3))
  const sectionDepth = source.clip && sectionDistance(source.point, plane) > epsilon
    ? (eyeSide <= epsilon && rate > epsilon ? Math.max(0, -eyeSide / rate) : 0)
    : Infinity
  const limit = Math.max(0, Math.min(12, range - clearance, sectionDepth,
    obstruction ? obstruction.distance - clearance : Infinity))

  // Fixed-eye section calibration: intersect the positive bearing with the
  // plane normal to it at this named depth and invert the screen-center ray.
  const calibrationDepth = Math.max(near, Math.min(1, range))
  const calibrated = {eye: camera.eye, forward, right, up, lens: camera.lens, aspect: 1}
  const inverse = screenRay(calibrated, .5, .5, 1, 1)
  const sectionPoint = add(camera.eye, scale(forward, calibrationDepth))
  const incidence = dot(inverse, forward)
  const mapped = add(camera.eye, scale(inverse, calibrationDepth / incidence))

  return {
    source: source.id, revision: source.revision ?? worldDigest, point: source.point, local: source.frame,
    eye: camera.eye, forward, right, up, lens: camera.lens, range, limit, obstruction,
    section: state.section, clearance, sectionBoundary: Number.isFinite(sectionDepth) ? sectionDepth : null,
    archivedFixedEye: fixedEyeWitness(witness),
    calibration: {kind: "fixed-eye inspection section", depth: calibrationDepth, normal: forward,
      signedIncidence: incidence, mapped, inverseResidual: Math.hypot(...subtract(mapped, sectionPoint))},
  }
}
