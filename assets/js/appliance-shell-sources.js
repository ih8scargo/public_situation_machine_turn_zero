import * as THREE from "three"
import {Line2} from "three/addons/lines/Line2.js"
import {LineGeometry} from "three/addons/lines/LineGeometry.js"
import {LineMaterial} from "three/addons/lines/LineMaterial.js"

const vector = point => new THREE.Vector3(...point)

function trace(points, color, dashed = false) {
  const geometry = new THREE.BufferGeometry().setFromPoints(points.map(vector))
  const material = dashed ?
    new THREE.LineDashedMaterial({color, depthTest: false, dashSize: .075, gapSize: .05}) :
    new THREE.LineBasicMaterial({color, depthTest: false})
  const line = new THREE.Line(geometry, material).computeLineDistances()
  line.renderOrder = 6
  return line
}

function endMarker(color) {
  const marker = new THREE.Mesh(new THREE.RingGeometry(.048, .075, 18),
    new THREE.MeshBasicMaterial({color, side: THREE.DoubleSide, depthTest: false}))
  marker.renderOrder = 7
  return marker
}

export function shellSourceReadings(theatre, source) {
  const {wedging, needle, optics} = source
  const wedge = new THREE.Group()
  const path = new THREE.Group()
  theatre.add(wedge, path)

  wedge.add(trace(wedging.seam, 0xffdd96))
  wedge.add(trace(wedging.waist_seam, 0x88beb9, true))
  wedge.add(trace([...wedging.waist_lower, wedging.waist_lower[0]], 0x88beb9, true))
  wedge.add(trace([...wedging.groundward_boundary, wedging.groundward_boundary[0]], 0xb7a889, true))

  path.add(trace(needle.shaft, 0xf8db99))
  path.add(trace(needle.tie, 0x90b8ac, true))
  path.add(trace(needle.route, 0x95d0c1))
  path.add(trace(needle.continuation, 0x93cec0, true))
  const stop = new Line2(new LineGeometry().setPositions(needle.blocked.flat()),
    new LineMaterial({color: 0xf2816a, linewidth: 4, depthTest: false, depthWrite: false}))
  const limit = endMarker(0xf2816a)
  const reverseLimit = endMarker(0xf2816a)
  limit.position.copy(vector(needle.blocked[0]))
  reverseLimit.position.copy(vector(needle.blocked[1]))
  stop.renderOrder = 7
  path.add(stop, limit, reverseLimit)

  const sign = endMarker(0xffd796)
  const eye = trace([optics.eye.a, optics.eye.a], 0xc3e2d8, true)
  const light = trace([optics.light.a, optics.light.a], 0xd6a56b, true)
  const elected = trace([needle.shaft.at(-1), needle.shaft.at(-1)], 0xe4c893, true)
  theatre.add(sign, eye, light, elected)

  function lineEnd(line, target) {
    line.geometry.attributes.position.setXYZ(1, ...target)
    line.geometry.attributes.position.needsUpdate = true
    line.geometry.computeBoundingSphere()
    line.computeLineDistances()
  }

  return (review, camera, width, height) => {
    wedge.visible = review?.office === "wedging"
    path.visible = review?.office === "needle"
    sign.visible = eye.visible = light.visible = Boolean(review)
    elected.visible = path.visible
    if (!review) return
    const point = reviewLocality(source, review).point.a
    sign.position.copy(vector(point))
    theatre.updateMatrixWorld(true)
    const orientation = theatre.getWorldQuaternion(new THREE.Quaternion()).invert().multiply(camera.quaternion)
    sign.quaternion.copy(orientation)
    limit.quaternion.copy(orientation)
    reverseLimit.quaternion.copy(orientation)
    stop.material.resolution.set(width, height)
    lineEnd(eye, point)
    lineEnd(light, point)
    if (elected.visible) lineEnd(elected, point)
  }
}

export function reviewLocality(source, review) {
  return review.office === "needle" && review.locality === "center" ?
    source.pocket_center : source.localities[review.locality]
}
