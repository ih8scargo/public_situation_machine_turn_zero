// Picking uses the same projected paths, admission and paint order as the Toy Box.
export function localityAt(localities, [x, y]) {
  for (const piece of [...localities].reverse()) {
    const points = piece.points
    let inside = false
    for (let i = 0; i < points.length - (piece.closed ? 0 : 1); i++) {
      const [ax, ay] = points[i]
      const [bx, by] = points[(i + 1) % points.length]
      const dx = bx - ax, dy = by - ay
      const length = dx * dx + dy * dy
      const t = length ? Math.max(0, Math.min(1, ((x - ax) * dx + (y - ay) * dy) / length)) : 0
      if (Math.hypot(x - ax - t * dx, y - ay - t * dy) <= piece.tolerance) return piece.id
      if (piece.closed && (ay > y) !== (by > y) && x < ax + (y - ay) * dx / dy) inside = !inside
    }
    if (piece.interior && inside) return piece.id
  }
  return null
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
