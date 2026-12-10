import {Matrix4, Vector4} from "three"

const near = 1e-6
const clipPlanes = [
  p => p.w + p.x, p => p.w - p.x,
  p => p.w + p.y, p => p.w - p.y,
  p => p.w + p.z, p => p.w - p.z
]
const boxFaces = [[0, 1, 3, 2], [4, 6, 7, 5], [0, 4, 5, 1],
  [2, 3, 7, 6], [0, 2, 6, 4], [1, 5, 7, 3]]

// Clip in homogeneous coordinates before dividing by w. The same operation
// clips the resulting screen polygons and two-vertex segments against a sign.
function clip(points, planes, mix) {
  for (const distance of planes) {
    if (!points.length) break
    const next = []
    let from = points.at(-1)
    let start = distance(from)
    for (const to of points) {
      const end = distance(to)
      if ((start >= 0) !== (end >= 0)) next.push(mix(from, to, start / (start - end)))
      if (end >= 0) next.push(to)
      from = to
      start = end
    }
    points = next
  }
  return points
}

function polygons(shape) {
  if (shape.kind === "line") return shape.points.slice(1).map((point, i) => [shape.points[i], point])
  if (shape.kind === "face") return [shape.points]
  const [low, high] = shape.kind === "globe"
    ? [-1, 1].map(sign => shape.center.map(value => value + sign * shape.radius))
    : shape.points
  const corners = [low[0], high[0]].flatMap(x =>
    [low[1], high[1]].flatMap(y => [low[2], high[2]].map(z => [x, y, z])))
  if (shape.kind === "globe" || shape.solid) return boxFaces.map(face => face.map(i => corners[i]))
  // Native open stock contributes its edges. A filled face protects its opening.
  return corners.flatMap((point, i) =>
    [1, 2, 4].filter(bit => !(i & bit)).map(bit => [point, corners[i | bit]]))
}

export function attachmentPoints(thing) {
  return thing.shapes.flatMap(polygons).flatMap(points => [
    points[0].map((_, axis) => points.reduce((sum, point) => sum + point[axis], 0) / points.length),
    ...points
  ])
}

export function screenFootprint(things, camera, {width, height}) {
  const projection = new Matrix4().multiplyMatrices(camera.projectionMatrix, camera.matrixWorldInverse)
  return things.flatMap(thing => thing.shapes.flatMap(polygons)).flatMap(points => {
    const homogeneous = points.map(point => new Vector4(...point, 1).applyMatrix4(projection))
    const visible = clip(homogeneous, clipPlanes, (a, b, t) => a.clone().lerp(b, t))
    const screen = visible.filter(point => point.w > near).map(point => [
      (1 + point.x / point.w) * width / 2, (1 - point.y / point.w) * height / 2
    ])
    return screen.length ? [{points: screen, bounds: extent(screen)}] : []
  })
}

function extent(points) {
  const x = points.map(point => point[0])
  const y = points.map(point => point[1])
  return {left: Math.min(...x), right: Math.max(...x), top: Math.min(...y), bottom: Math.max(...y)}
}

export function clearsFootprint({left, top, width, height}, footprint, margin = 5) {
  const right = left + width + margin
  const bottom = top + height + margin
  left -= margin
  top -= margin
  const planes = [p => p[0] - left, p => right - p[0], p => p[1] - top, p => bottom - p[1]]
  const mix = (a, b, t) => [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t]
  return footprint.every(({bounds, points}) =>
    right < bounds.left || left > bounds.right || bottom < bounds.top || top > bounds.bottom ||
    clip(points, planes, mix).length === 0)
}

// Clip the protected shapes to the thin screen-space strip occupied by a connector.
export function clearsConnection(from, to, footprint) {
  const dx = to[0] - from[0]
  const dy = to[1] - from[1]
  const length = Math.hypot(dx, dy)
  if (length < 4) return false
  const along = ([x, y]) => ((x - from[0]) * dx + (y - from[1]) * dy) / length
  const side = ([x, y]) => ((x - from[0]) * dy - (y - from[1]) * dx) / length
  const planes = [along, p => length - along(p), p => 2 + side(p), p => 2 - side(p)]
  const mix = (a, b, t) => [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t]
  return footprint.every(({points}) => clip(points, planes, mix).length === 0)
}

const inset = 7
const gap = 12

export function inscriptionBox(offset, anchor, size, viewport, footprint) {
  const {width, height} = size
  const left = anchor[0] + offset[0]
  const top = anchor[1] + offset[1]
  const rect = {left, top, width, height}
  return left >= inset && top >= inset &&
    left + width <= viewport.width - inset && top + height <= viewport.height - inset &&
    clearsFootprint(rect, footprint) ? rect : null
}

export function placeInscription(anchor, size, viewport, footprint, preferred, previous, subject = []) {
  const {width, height} = size
  const [x, y] = anchor
  const bounds = footprint.length
    ? extent(footprint.flatMap(({bounds}) => [[bounds.left, bounds.top], [bounds.right, bounds.bottom]]))
    : extent([anchor])
  const above = bounds.top - y - height - gap
  const below = bounds.bottom - y + gap
  const left = bounds.left - x - width - gap
  const right = bounds.right - x + gap
  const clamp = (value, max) => Math.max(inset, Math.min(value, max - inset))
  const diagonals = subject.length ? [-1, 1].map(sign => {
    const reach = Math.max(...subject.flatMap(({points}) =>
      points.map(p => sign * (p[0] - x) + y - p[1]))) / 2 + gap
    return [sign * reach - (sign < 0 ? width : 0), -reach - height]
  }) : []
  const candidates = [
    ...diagonals,
    [gap, -height - gap], [-width - gap, -height - gap],
    [gap, gap], [-width - gap, gap],
    [-width / 2, above], [-width / 2, below],
    [left, -height / 2], [right, -height / 2],
    [left, above], [right, above], [left, below], [right, below]
  ].map(([dx, dy]) => [
    clamp(x + dx, viewport.width - width) - x,
    clamp(y + dy, viewport.height - height) - y
  ])
  for (const offset of [preferred, previous, ...candidates]) {
    const rect = offset && inscriptionBox(offset, anchor, size, viewport, footprint)
    if (rect) return {...rect, offset}
  }
  // If the subject crosses the aperture, search the remaining clear space.
  let closest = null
  let distance = Infinity
  for (let top = inset; top <= viewport.height - height - inset; top += 18) {
    for (let left = inset; left <= viewport.width - width - inset; left += 18) {
      const offset = [left - x, top - y]
      const separation = Math.hypot(offset[0] + width / 2, offset[1] + height / 2)
      if (separation >= distance) continue
      const rect = inscriptionBox(offset, anchor, size, viewport, footprint)
      if (rect) {
        closest = {...rect, offset}
        distance = separation
      }
    }
  }
  return closest
}
