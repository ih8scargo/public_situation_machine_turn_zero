const tolerance = 1e-9

export function measureNinthPerch(api, perch) {
  const {Manifold} = api
  const objects = []
  const keep = object => {
    objects.push(object)
    if (object.status() !== "NoError") throw new Error("Manifold refused a NINTH operand.")
    return object
  }
  const box = ([low, high]) => {
    const size = high.map((value, i) => value - low[i])
    if (!size.every(value => Number.isFinite(value) && value > tolerance))
      throw new Error("The signed NINTH section requires positive thickness.")
    return keep(keep(Manifold.cube(size)).translate(low))
  }
  const components = solid => solid.decompose().map(keep).length
  const overlap = (left, right) => keep(left.intersect(right)).volume()
  const cast = (solid, ray) => solid.rayCast(ray.from, ray.toward).length
  try {
    const supports = perch.supports.map(section => box(section.bounds))
    const panel = box(perch.plate.bounds)
    const frame = keep(Manifold.union(supports))
    const assembly = keep(Manifold.union([frame, panel]))
    const [low, high] = perch.supports[0].bounds
    const depth = high[2] - low[2]
    const [groundLeft, groundRight] = perch.supports.slice(0, 2).map(section => {
      const [a, b] = section.bounds
      return box([[a[0], a[1] - depth, a[2]], [b[0], a[1], b[2]]])
    })
    const contacts = [groundLeft, groundRight].map((pad, i) => {
      const [a, b] = perch.supports[i].bounds
      return {
        area: (b[0] - a[0]) * (b[2] - a[2]),
        penetration: overlap(pad, supports[i]),
        lowered: overlap(pad, keep(supports[i].translate([0, -depth / 2, 0])))
      }
    })
    const detached = keep(panel.translate([0, 0, 2 * depth]))
    const {center, radius, levels: [bottom, top]} = perch.protected.table
    const tableSegments = 128
    // A circumscribed cylinder proves separation from the native circular Table envelope.
    const outer = radius / Math.cos(Math.PI / tableSegments)
    const column = keep(Manifold.cylinder(top - bottom, outer, outer, tableSegments))
    const table = keep(keep(column.rotate([-90, 0, 0])).translate([center[0], bottom, center[2]]))
    const protectedStock = Object.entries(perch.protected.boxes).map(([id, bounds]) => [id, box(bounds)])
    protectedStock.push(["table-envelope", table])
    const interference = Object.fromEntries(protectedStock.map(([id, solid]) => [id, overlap(solid, assembly)]))
    const rayHits = ray => [assembly, ...protectedStock.map(([, solid]) => solid)]
      .reduce((total, solid) => total + cast(solid, ray), 0)
    const clear = {
      eye: rayHits(perch.optics.eye),
      aimedLight: rayHits(perch.optics.aimed_light),
      reverse: rayHits(perch.optics.reciprocal_eye)
    }
    const behindFlat = [perch.origin[0], perch.origin[1], low[2] + depth]
    const blocked = cast(assembly, {from: perch.optics.eye.from, toward: behindFlat})
    const result = {
      components: components(assembly), detachedComponents: components(keep(Manifold.union([frame, detached]))),
      volume: assembly.volume(), flatStockVolume: panel.volume(), triangles: assembly.numTri(),
      supportContacts: contacts, interference, rayHits: {...clear, blocked}, tolerance
    }
    result.qualified = result.components === 1 && result.detachedComponents === 2 &&
      result.volume > tolerance && result.flatStockVolume > tolerance &&
      contacts.every(contact => contact.area > tolerance && Math.abs(contact.penetration) < tolerance && contact.lowered > tolerance) &&
      Object.values(interference).every(volume => Math.abs(volume) < tolerance) &&
      Object.values(clear).every(hits => hits === 0) && blocked > 0 &&
      perch.optics.eye.through && perch.optics.aimed_light.through && perch.optics.reciprocal_eye.through &&
      !perch.optics.upper_inherited.through && !perch.optics.five_control.through
    return result
  } finally {
    for (const object of objects.reverse()) object.delete()
  }
}
