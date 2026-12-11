import * as THREE from "three"
import evidence from "./from-within-evidence.json"

const point = xyz => new THREE.Vector3(...xyz)
const at = (xyz, axis, amount) => point(xyz).addScaledVector(point(axis), amount).toArray()
const six = value => Number(value.toFixed(6))
const vector = points => points.map(six).join(", ")
const {gallery, smaller, larger, regard, projection, receiver, reservation, negative, fold} = evidence

export const withinStages = [
  {
    id: "flooring",
    title: "FROM WITHIN · Gallery Flooring",
    next: "Regard the straight translation",
    focus: gallery.floor_edge,
    eye: [8.8, 4.1, -6.8],
    reading: "The Floor shares the Door’s bottom edge. The signed return FROM THERE reaches TWO, then FOUR. TWO’s vertical shadow falls outside the surveyed Floor.",
    measure: `THROUGH Door at ${six(gallery.ray_hit.parameter)} extents FROM Pocketing ONE. Inward ray FROM TWO reaches FOUR at ${six(larger.inward_ray.parameter)}. Supported sliding and the mounted join remain open.`
  },
  {
    id: "translation",
    title: "FROM WITHIN · straight inlet comparison",
    next: "Regard the receiving aperture",
    focus: receiver.center,
    eye: [3.63, 6.47, -2.85],
    reading: "Prepared /12 and /24 share this inlet. Gold marks the clear start. Red marks first contact and the final pose.",
    measure: `Contact ${vector(negative.contact)} of translation ${vector(negative.travel)} · ${six(100 * negative.fraction)}%. The installed pose of the retained Footing remains open.`
  },
  {
    id: "receiving",
    title: "FROM WITHIN · directed receiving",
    next: "Regard the fold UNDER FROM WITHIN",
    focus: [3.7, 3.55, -1.8],
    eye: [11.4, 7.4, -10.4],
    reading: "NINTH Regarding, the FOUR Projectioning receiver and the raised material collar have separate planes. The independent filed Light refuses forward entry.",
    measure: `HALF FOR HERE ${vector(reservation.here)} · HALF FOR Projectioning TOWARD HERE ${vector(reservation.projection_toward_here)}. The signed Door-to-collar join and installed support remain open.`
  },
  {
    id: "folded",
    title: "FROM WITHIN · retained fold",
    next: null,
    focus: [4.1, 3.2, -.8],
    eye: [10.2, 7.1, -6.9],
    reading: "The newest strip folds UNDER the earlier Footing in the retained R12 frame. Both developed source intervals stand held.",
    measure: `R12 ${fold.profile.width} × ${fold.profile.thickness} · sampled overpass ${six(fold.minimumFinalOverpass)}. The lead belongs to its original feed chart. Its join to the Gallery and native collar remains open.`
  }
]

export function fromWithinGroups(stroke) {
  const mint = 0xaee8d0
  const gold = 0xffd184
  const rose = 0xf59086
  const pale = 0xb8d1fc
  const comparison = 0x9ab3ad
  const closed = (points, color) => readable([...points, points[0]], color)

  function readable(points, color) {
    const line = stroke(points, color)
    // The elected OUT-Reading is an optical trace. The stock stays beneath it.
    line.material.depthTest = false
    line.renderOrder = 8
    return line
  }

  function hull(sections, axis, offset, color) {
    const [low, high] = sections.map(corners => corners.map(xyz => at(xyz, axis, offset)))
    return [closed(low, color), closed(high, color),
      ...low.map((xyz, i) => readable([xyz, high[i]], color))]
  }

  const floor = new THREE.Group()
  floor.add(readable(gallery.floor, mint), closed(gallery.door, gold),
    closed(smaller.points, mint), closed(larger.points, pale),
    readable([gallery.ray_hit.point, gallery.threshold, smaller.center], gold),
    readable([gallery.floor_edge, gallery.ray_hit.point], mint),
    readable([smaller.center, larger.inward_ray.point], pale))

  const straight = new THREE.Group()
  for (const aperture of receiver.apertures) straight.add(closed(aperture, comparison))
  straight.add(...hull(negative.standing.section, receiver.axis, 0, pale),
    ...hull(negative.incoming.section, receiver.axis, negative.travel[0], gold),
    ...hull(negative.incoming.section, receiver.axis, negative.contact[0], rose),
    ...hull(negative.incoming.section, receiver.axis, negative.contact[1], rose))

  const receiving = new THREE.Group()
  for (const section of regard.surfaces) receiving.add(closed(section, pale))
  for (const section of receiver.apertures) receiving.add(closed(section, mint))
  receiving.add(closed(gallery.door, gold), closed(projection.crossing.corners, pale),
    readable([regard.eye, ...regard.hits.map(hit => hit.point), regard.aimed], pale),
    readable([projection.origin, projection.hit.point], gold),
    readable([gallery.floor_edge, gallery.ray_hit.point], gold))
  const light = evidence.light.independent
  receiving.add(readable([light.fixed.origin, at(light.fixed.origin, light.fixed.direction, 2)], rose),
    readable([light.aimed.origin, light.aimed.lower.point, light.aimed.upper.point], mint))

  const folded = new THREE.Group()
  folded.add(closed(fold.floor, comparison), closed(fold.aperture.points, mint), readable(fold.lead, gold))
  for (const band of fold.bands) {
    const color = band.latest ? gold : mint
    folded.add(readable(band.centerline, color), ...band.edges.map(edge => readable(edge, color)))
  }

  const groups = [floor, straight, receiving, folded]
  for (const [i, group] of groups.entries()) {
    group.name = "from-within-" + withinStages[i].id
    group.visible = false
  }
  return groups
}
