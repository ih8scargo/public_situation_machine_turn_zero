const footprint = (points, [x, y]) => {
  for (let i = 1; i < points.length - 1; i++) {
    const [ax, ay] = points[0], [bx, by] = points[i], [cx, cy] = points[i + 1]
    const area = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax)
    if (Math.abs(area) < 1e-6) continue
    const b = ((x - ax) * (cy - ay) - (y - ay) * (cx - ax)) / area
    const c = ((bx - ax) * (y - ay) - (by - ay) * (x - ax)) / area
    if (b >= 0 && c >= 0 && b + c <= 1) return [[0, i, i + 1], [1 - b - c, b, c]]
  }
  return null
}

function worldPoint(piece, indices, weights) {
  if (!piece.geometry) return null
  const weighted = weights.map((weight, i) => weight / piece.depths[indices[i]])
  const total = weighted.reduce((sum, weight) => sum + weight, 0)
  return [0, 1, 2].map(axis => weighted.reduce((sum, weight, i) =>
    sum + weight * piece.geometry[indices[i]][axis], 0) / total)
}

// Pick the drawn edges and admitted faces. Retain other hits at the same point
// for an explicit overlap choice. An opaque foreground piece masks earlier paths.
export function localitiesAt(localities, point) {
  const [x, y] = point
  const candidates = []
  for (const piece of [...localities].reverse()) {
    const points = piece.points
    const face = piece.interior ? footprint(points, point) : null
    let edge
    for (let i = 0; i < points.length - (piece.closed ? 0 : 1); i++) {
      const j = (i + 1) % points.length
      const [ax, ay] = points[i], [bx, by] = points[j]
      const dx = bx - ax, dy = by - ay
      const length = dx * dx + dy * dy
      const t = length ? Math.max(0, Math.min(1, ((x - ax) * dx + (y - ay) * dy) / length)) : 0
      const distance = Math.hypot(x - ax - t * dx, y - ay - t * dy)
      if (distance <= piece.tolerance && (!edge || distance < edge.distance)) {
        edge = {indices: [i, j], weights: [1 - t, t], distance}
      }
    }
    if (edge || face) {
      const [indices, weights] = edge ? [edge.indices, edge.weights] : face
      const rank = piece.priority + (edge ? 20 - edge.distance : 0)
      const target = worldPoint(piece, indices, weights)
      const depth = target ? 1 / weights.reduce((sum, weight, i) =>
        sum + weight / piece.depths[indices[i]], 0) : 0
      candidates.push({...piece, rank, target, depth})
    }
    if (piece.opaque && face) break
  }
  const seen = new Set()
  return candidates.sort((a, b) => b.rank - a.rank || a.depth - b.depth).filter(hit => {
    if (seen.has(hit.id)) return false
    seen.add(hit.id)
    return true
  })
}

export function regardingProjection(width, height, pivotY, yaw, tilt, open, radius, target, approach) {
  const a = Math.cos(yaw), b = Math.sin(yaw)
  const up = Math.sin(tilt), rear = Math.cos(tilt)
  const basis = ([x, y, z]) => {
    const along = x * b + z * a
    return [x * a - z * b, (y - pivotY) * rear - along * up, (y - pivotY) * up + along * rear]
  }
  const [targetX, targetY, targetDepth] = target ? basis(target) : [0, 0, 0]
  // Keep the eye outside the EIGHT comparison at all yaw and elevation angles.
  const fraction = target ? Math.min(approach, (radius - 9) / (radius - targetDepth)) : 0
  const [offsetX, offsetY, depth] = [targetX * fraction, targetY * fraction, radius + (targetDepth - radius) * fraction]
  const eyeAtRest = [radius * b * rear, pivotY + radius * up, radius * a * rear]
  const eye = target ? eyeAtRest.map((value, axis) => value + (target[axis] - value) * fraction) : eyeAtRest
  const lens = Math.min(width / 15, height / 17)
  const project = point => {
    const [x, y, z] = basis(point)
    const size = lens * (open ? radius / (depth - z) : 1)
    return [width / 2 + (x - offsetX) * size, height * (open ? .535 : .48) - (y - offsetY) * size]
  }
  return {project, depthAt: point => depth - basis(point)[2], eye,
    distance: target ? Math.hypot(...eye.map((value, i) => value - target[i])) : null}
}

export function inscribeUnderside(ctx, project) {
  // This strip is inside the floor's outer margin, outside the folding HERE Square.
  const [x, y] = project([-3.12, 0, 2.75])
  const [ux, uy] = project([-2.12, 0, 2.75])
  const [vx, vy] = project([-3.12, 0, 3.75])
  let right = [ux - x, uy - y]
  let down = [vx - x, vy - y]
  const determinant = right[0] * down[1] - right[1] * down[0]
  const rightLength = Math.hypot(...right)
  // Skip a nearly edge-on strip. Orient its two axes to keep letterforms unmirrored.
  if (rightLength < 8 || Math.abs(determinant) / rightLength < 4) return false
  if (determinant < 0) down = down.map(value => -value)
  if (right[0] < -.01 || (Math.abs(right[0]) <= .01 && right[1] > 0)) {
    right = right.map(value => -value)
    down = down.map(value => -value)
  }
  ctx.save()
  ctx.transform(...right, ...down, x, y)
  ctx.font = "600 .25px Georgia"
  ctx.fillStyle = "#fff0ca"
  ctx.textAlign = "center"
  ctx.textBaseline = "middle"
  ctx.fillText("GROUNDWARD", 0, -.28, 1.50)
  ctx.fillText("UNDERSIDE", 0, 0, 1.50)
  ctx.font = ".21px Georgia"
  ctx.fillText("HERE HALF · Y = 0", 0, .28, 1.32)
  ctx.restore()
  return true
}
