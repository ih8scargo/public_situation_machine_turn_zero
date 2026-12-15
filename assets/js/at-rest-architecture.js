import * as THREE from "three"

const vector = xyz => new THREE.Vector3(...xyz)
const ink = {glass: 0x76c9c6, reference: 0x86a5c0, passage: 0xf3ca83, refused: 0xf18a78, light: 0xe6a767}
const measure = value => Number(value.toFixed(6))
const coordinates = values => values.map(measure).join(", ")

export function stroke(points, color, {closed = false, dashed = false} = {}) {
  const geometry = new THREE.BufferGeometry().setFromPoints(points.map(vector))
  const material = dashed
    ? new THREE.LineDashedMaterial({color, dashSize: 0.065, gapSize: 0.045})
    : new THREE.LineBasicMaterial({color})
  const path = closed ? new THREE.LineLoop(geometry, material) : new THREE.Line(geometry, material)
  if (dashed) path.computeLineDistances()
  return path
}

export function marker(point, color, radius = 0.025) {
  const mark = new THREE.Mesh(new THREE.SphereGeometry(radius, 12, 8), new THREE.MeshBasicMaterial({color}))
  mark.position.copy(vector(point))
  return mark
}

export function discard(group) {
  const materials = new Set()
  group.traverse(item => {
    item.geometry?.dispose()
    if (item.material) materials.add(item.material)
  })
  for (const material of materials) {
    material.map?.dispose()
    material.dispose()
  }
  group.clear()
}

export class GlassRegarding {
  constructor(source) {
    this.source = source
    this.group = new THREE.Group()
    this.address = 0
    this.side = "A"
    this.profile = false
    this.draw()
  }

  control(action, value) {
    if (action === "address" && this.source.addresses[value]) this.address = value
    if (action === "side") this.side = this.side === "A" ? "B" : "A"
    if (action === "profile") this.profile = !this.profile
    this.draw()
  }

  view() {
    const center = this.source.glass.head
    const offset = this.side === "A" ? [2.8, 1.6, 3.1] : [-3.2, 1.35, -2.1]
    return [center.map((value, axis) => value + offset[axis]), center]
  }

  draw() {
    const group = this.group
    discard(group)
    const {glass, body, cage, needle, one, two, receiver, eye, light} = this.source
    const route = this.source.addresses[this.address]
    const routeColor = route.computational ? ink.passage : ink.refused
    const outlined = {closed: true}
    group.add(
      stroke(glass.face, ink.glass, outlined),
      stroke(glass.post, ink.passage),
      stroke(glass.face.slice(0, 2).map(([x,,z]) => [x, glass.head[1], z]), ink.glass),
      stroke(body.voice, ink.reference),
      marker(body.chest, ink.reference, 0.035),
      marker(glass.head, ink.glass, 0.04),
      marker(cage.toes[1], ink.passage),
      stroke(one.corners, ink.reference, outlined),
      stroke(two.corners, ink.reference, outlined),
      stroke(receiver, routeColor, outlined),
      stroke([eye.from, eye.monitor.point], ink.reference),
      marker(eye.one.point, ink.reference),
      marker(eye.monitor.point, ink.refused),
      stroke([light.origin, light.receiving.point], ink.light),
      stroke([route.glass, route.two], routeColor, {dashed: true}),
      marker(route.glass, ink.glass),
      marker(route.two, routeColor)
    )
    if (route.stock_hit) group.add(marker(route.stock_hit, ink.refused, 0.018))
    const [length, width, height] = cage.allocation.map(([min, max]) => max - min)
    const cube = new THREE.BoxGeometry(width, height, length)
    const allocation = new THREE.EdgesGeometry(cube)
    cube.dispose()
    const volume = new THREE.LineSegments(allocation, new THREE.LineBasicMaterial({color: ink.reference}))
    volume.position.copy(vector(glass.head).add(new THREE.Vector3(0, -height / 2, length / 2)))
    group.add(volume)
    for (const face of cage.ordered_faces) group.add(stroke(face, ink.glass, outlined))
    for (const edge of cage.ribbon) group.add(stroke(edge, ink.passage))
    if (this.profile) {
      const {corners, hits} = this.source.ribbon.profile
      group.add(stroke(needle.opening.slice(0, 4), ink.refused, outlined),
        stroke(corners, ink.passage, outlined), stroke(hits.map(hit => hit.point), ink.refused, outlined))
    }
  }

  read() {
    const source = this.source
    const route = source.addresses[this.address]
    const signed = this.side === "A" ? route : route.b
    return {
      mode: "glass", source: source.source, side: this.side,
      head: this.side === "A" ? source.glass.head : source.glass.head_b,
      gap: source.glass.issuing_separation,
      post: source.glass.post, cage: source.cage,
      address: route.address, target: signed.two, xt: route.xt_extent,
      one: route.in_one, two: route.in_two, receiver: signed.receiving,
      computational: route.computational, physical: route.physical, stock_hit: route.stock_hit,
      inverse: route.returned, reciprocal_error: route.reciprocal_error,
      eye: source.eye, light: source.light, profile: this.profile,
      thickness: source.ribbon.thickness, prospect: source.ribbon.prospect,
      refusal: !route.in_one ? "Outside finite ONE" : !signed.receiving.inside ? "Outside the narrow receiver" : "Opaque Monitor and Glass stock stop physical Through",
      status: `${route.label} · chart ${this.side} · TWO ${coordinates(signed.two)} · ` +
        (route.computational ? "computational incidence. " : "finite receiver refused. ") +
        (this.profile ? `Elected .02 comparison · reservation margin ${measure(source.ribbon.opening_margin)}. ` : "") +
        "Physical Through remains refused. Mounted support and thickness remain open."
    }
  }
}

export function measureSampledOutline(points) {
  const [from, , toward] = points
  const distance = (a, b) => Math.hypot(...b.map((value, axis) => value - a[axis]))
  const developed = points.reduce((sum, point, index) =>
    sum + distance(point, points[(index + 1) % points.length]), 0)
  return {
    from, toward, units: "source extents", chart: "World A · X/Z projection",
    spatial: distance(from, toward),
    projected: Math.hypot(toward[0] - from[0], toward[2] - from[2]),
    developed, count: points.length,
    qualification: "Opposite-corner chord and sample-by-sample closed perimeter"
  }
}

export const describeSampledOutline = measure =>
  `${measure.spatial.toFixed(6)} spatial diagonal, ${measure.projected.toFixed(6)} X/Z projected diagonal, ${measure.developed.toFixed(6)} sampled perimeter · ${measure.units}`
