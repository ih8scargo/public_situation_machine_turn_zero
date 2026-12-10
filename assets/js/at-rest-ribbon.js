import * as THREE from "three"
import {purchasedPosition, takeSurfacePurchase} from "./at-rest-surface-purchase"

const point = value => new THREE.Vector3(...value)
const epsilon = 1e-8

function polyhedron(points, faces, material) {
  const positions = faces.flatMap(face =>
    face.slice(1, -1).flatMap((current, i) => [face[0], current, face[i + 2]])
  ).flatMap(index => points[index])
  const geometry = new THREE.BufferGeometry()
  geometry.setAttribute("position", new THREE.Float32BufferAttribute(positions, 3))
  geometry.computeVertexNormals()
  return new THREE.Mesh(geometry, material)
}

function path(points, color, closed = false) {
  const geometry = new THREE.BufferGeometry().setFromPoints(points.map(point))
  const material = new THREE.LineBasicMaterial({color})
  return closed ? new THREE.LineLoop(geometry, material) : new THREE.Line(geometry, material)
}

function ribbonSkin(rings, material) {
  const faces = [[0, 3, 2, 1]]
  for (let ring = 1; ring < rings.length; ring++) {
    const offset = 4 * (ring - 1)
    for (let i = 0; i < 4; i++) {
      const next = (i + 1) % 4
      faces.push([offset + i, offset + next, offset + next + 4, offset + i + 4])
    }
  }
  const end = 4 * (rings.length - 1)
  faces.push([end, end + 1, end + 2, end + 3])
  return polyhedron(rings.flat(), faces, material)
}

export class RibbonPreview {
  constructor(prepared, comparison) {
    this.prepared = prepared
    this.source = comparison
    this.group = new THREE.Group()
    this.material = new THREE.Group()
    this.optics = new THREE.Group()
    this.group.add(this.material, this.optics)
    this.ribbonMaterial = new THREE.MeshStandardMaterial({color: 0xf5ba62, side: THREE.DoubleSide})
    this.markerMaterial = new THREE.MeshStandardMaterial({color: 0xf5efda, side: THREE.DoubleSide})
    this.skin = ribbonSkin(comparison.coupon.sections, this.ribbonMaterial)
    this.marker = comparison.distal.facesAtZero.map(points => polyhedron(points,
      Array.from({length: points.length / 4}, (_, i) => [4*i, 4*i + 1, 4*i + 2, 4*i + 3]),
      this.markerMaterial))
    this.material.add(this.skin, ...this.marker)
    this.material.add(path(comparison.coupon.detachedPath.map(station => station.point), 0x54401d))
    const cube = comparison.two
    for (const face of cube.faces) this.optics.add(path(face.map(i => cube.vertices[i]), 0x7cc6bc, true))
    this.optics.add(path(cube.receiverCorners, 0xbef3e2, true))
    this.optics.add(path(comparison.one.corners, 0x91b8ef, true))
    this.optics.add(path(comparison.lip.opening, 0xff927f, true))
    const rays = comparison.optical
    this.optics.add(path([rays.neutralOrigin, rays.centeredNativeEyeAtTWO.point], 0x91b8ef))
    this.optics.add(path([rays.aimedOrigin, rays.aimedEyeAtONE.point], 0xbef3e2))
    this.optics.add(path(rays.lightPath, 0xf6bf6d))
    this.optics.visible = false
    this.ray = new THREE.Raycaster()
    this.stations = comparison.coupon.phases.slice(0, 6)
    this.start = this.stations[0].translation
    this.end = this.stations.at(-1).translation
    this.move(this.start)
  }

  move(translation, raised = false) {
    this.translation = THREE.MathUtils.clamp(translation, this.start, this.end)
    this.raised = raised
    this.material.position.set(0, raised ? this.source.coupon.raisedOffset : 0, this.translation)
    this.material.updateMatrixWorld(true)
    this.ribbonMaterial.color.setHex(raised ? 0xff7c68 : 0xf5ba62)
    this.markerMaterial.color.setHex(raised ? 0xffc2a2 : 0xf5efda)
  }

  step(direction) {
    const candidate = direction > 0
      ? this.stations.find(station => station.translation > this.translation + epsilon)
      : this.stations.findLast(station => station.translation < this.translation - epsilon)
    if (candidate) this.move(candidate.translation)
  }

  aim(event, canvas, camera) {
    const bounds = canvas.getBoundingClientRect()
    const ndc = new THREE.Vector2(2*(event.clientX - bounds.left)/bounds.width - 1,
      1 - 2*(event.clientY - bounds.top)/bounds.height)
    this.ray.setFromCamera(ndc, camera)
  }

  purchase(event, canvas, camera) {
    if (this.raised) return null
    this.aim(event, canvas, camera)
    const hit = this.ray.intersectObjects([this.skin, ...this.marker], false)[0]
    if (!hit) return null
    const normal = camera.position.clone().sub(hit.point)
    normal.z = 0
    if (normal.lengthSq() < epsilon) return null
    return {
      ...takeSurfacePurchase([hit.point.z], [this.translation]),
      source: hit.object === this.skin ? this.prepared.source : this.source.distal.source,
      contact: this.material.worldToLocal(hit.point.clone()).toArray(),
      plane: new THREE.Plane().setFromNormalAndCoplanarPoint(normal.normalize(), hit.point)
    }
  }

  drag(purchase, event, canvas, camera) {
    this.aim(event, canvas, camera)
    const contact = this.ray.ray.intersectPlane(purchase.plane, new THREE.Vector3())
    if (contact) this.move(purchasedPosition(purchase, [contact.z])[0])
  }

  reading(purchase) {
    const {coupon, profile, road, distal} = this.source
    const exact = this.stations.find(station => Math.abs(station.translation - this.translation) < epsilon)
    const limits = this.stations[0].limits.map(limit => limit + (this.translation - this.start))
    const order = limits[1] < -epsilon ? ["FOUR", "THREE"] : limits[0] > epsilon ? ["THREE", "FOUR"] : null
    const position = this.material.position
    const chaining = coupon.detachedPath.map(station => point(station.point).add(position).toArray())
    const forward = chaining.slice(1).map((end, i) => point(end).sub(point(chaining[i])).toArray())
    return {
      ...this.prepared,
      revision: this.source.sourceRevision,
      phase: this.raised ? "raised refusal" : exact?.name ?? (order ? order.join(" → ") : "partial passage"),
      translation: this.translation, limits, order, raised: this.raised,
      stock: this.raised ? coupon.raisedRibbonStock : coupon.lowSweptStock,
      width: profile.sourceWidth, trialThickness: profile.borrowedComparisonThickness,
      mountedThickness: profile.mountedThickness,
      developed: coupon.detachedPath.at(-1).developed,
      chord: point(chaining[0]).distanceTo(point(chaining.at(-1))),
      axial: chaining.at(-1)[2] - chaining[0][2],
      projected: Math.hypot(chaining.at(-1)[0] - chaining[0][0], chaining.at(-1)[2] - chaining[0][2]),
      nativeInterval: road.interval, nativeRoadLength: road.developed,
      nativeLeadingFraction: road.fraction,
      address: this.prepared.address,
      chaining, forward, reciprocal: forward.map(vector => vector.map(x => -x)).reverse(),
      wedging: coupon.sections.map(ring => ring.map(vertex => point(vertex).add(position).toArray())),
      t: distal.source, distalContact: point(distal.seatContactCandidate).add(position).toArray(),
      pickup: purchase && {source: purchase.source, contact: purchase.contact, offset: purchase.offset}
    }
  }

  destroy() {
    this.group.removeFromParent()
    const materials = new Set()
    this.group.traverse(part => {
      part.geometry?.dispose()
      if (part.material) materials.add(part.material)
    })
    for (const material of materials) material.dispose()
  }
}
