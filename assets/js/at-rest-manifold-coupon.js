const dot = (a, b) => a.reduce((sum, value, i) => sum + value * b[i], 0)
const volumeTolerance = 1e-10
const lengthTolerance = 1e-9

export function measureAxleCoupon(api, coupon) {
  const objects = []
  const own = object => { objects.push(object); return object }
  const {Manifold, Mesh} = api
  const [lower, upper] = coupon.axial_interval
  const height = upper - lower
  const local = point => coupon.basis.map(axis => dot(axis, point.map((v, i) => v - coupon.origin[i])))
  const box = bounds => {
    const [a, b] = bounds.map(local)
    const size = a.map((value, i) => Math.abs(value - b[i]))
    if (!size.every(value => Number.isFinite(value) && value > lengthTolerance))
      throw new Error("The native floor operand is not a finite closed box.")
    const center = a.map((value, i) => (value + b[i]) / 2)
    return own(own(Manifold.cube(size, true)).translate(center))
  }
  const status = solid => {
    if (solid.status() !== "NoError") throw new Error(`Manifold refused this source: ${solid.status()}.`)
    return solid
  }
  const slice = solid => solid.isEmpty() ? [] : own(solid.slice(height / 2)).toPolygons()
  const margin45 = coupon.bore / 2 - coupon.width / Math.sqrt(2)
  try {
    const floor = status(own(Manifold.union(coupon.floor.map(box))))
    const axle = status(box(coupon.axle))
    const candidate = own(axle.rotate([0, 0, 45]))
    const cases = [
      ["centered", axle, coupon.bore / 2 - coupon.width / 2],
      ["rotated", candidate, margin45],
      ["boundary", own(candidate.translate([margin45, 0, 0])), 0],
      ["displaced", own(candidate.translate([0.020, 0, 0])), margin45 - 0.020]
    ].map(([id, shaft, margin]) => {
      const contact = status(own(floor.intersect(status(shaft))))
      const volume = contact.volume()
      const disposition = volume > volumeTolerance ? "positive-volume interference" :
        margin > lengthTolerance ? "positive clearance" : "boundary contact"
      return {id, disposition, margin, volume, empty: contact.isEmpty(), shaft: slice(shaft), contact: slice(contact)}
    })
    const open = new Mesh({numProp: 3,
      vertProperties: new Float32Array([0, 0, 0, 0.1, 0, 0, 0, 0.1, 0]),
      triVerts: new Uint32Array([0, 1, 2])})
    let invalid
    try {
      invalid = own(Manifold.ofMesh(open)).status()
    } catch (error) {
      invalid = error.message
    }
    if (!invalid || invalid === "NoError") throw new Error("The open-mesh refusal did not qualify.")
    return {cases, floor: slice(floor), invalid, height, volumeTolerance, lengthTolerance}
  } finally {
    for (const object of objects.reverse()) object.delete()
  }
}
