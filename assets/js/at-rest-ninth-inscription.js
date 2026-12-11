import * as THREE from "three"

export class NinthInscription {
  constructor(perch, spec, thing) {
    this.spec = spec
    this.thing = thing
    this.near = perch.readable.corners.map(p => new THREE.Vector3(...p))
    this.far = perch.reciprocal.readable.map(p => new THREE.Vector3(...p))
    this.normal = new THREE.Vector3(...perch.readable.normal)
    this.u = this.near[1].clone().sub(this.near[0])
    this.v = this.near[3].clone().sub(this.near[0])
    this.plane = new THREE.Plane().setFromNormalAndCoplanarPoint(this.normal, this.near[0])
    this.ray = new THREE.Raycaster()
    const canvas = document.createElement("canvas")
    canvas.width = 720
    canvas.height = 294
    const ink = canvas.getContext("2d")
    ink.fillStyle = "#0f242b"
    ink.fillRect(0, 0, canvas.width, canvas.height)
    ink.fillStyle = "#efca8f"
    ink.fillRect(17, 20, 7, 254)
    ink.fillStyle = "#f4efdf"
    ink.font = "650 56px system-ui"
    ink.fillText("Waistband", 54, 120)
    ink.font = "500 38px system-ui"
    ink.fillText("FROM HERE", 54, 193)
    const map = new THREE.CanvasTexture(canvas)
    map.colorSpace = THREE.SRGBColorSpace
    const geometry = new THREE.BufferGeometry()
    geometry.setAttribute("position", new THREE.BufferAttribute(new Float32Array(12), 3))
    geometry.setAttribute("uv", new THREE.Float32BufferAttribute([0,0,1,0,1,1,0,1], 2))
    geometry.setIndex([0,1,2,0,2,3])
    this.mesh = new THREE.Mesh(geometry, new THREE.MeshBasicMaterial({
      map, side:THREE.FrontSide, polygonOffset:true, polygonOffsetFactor:-3, polygonOffsetUnits:-3
    }))
    this.mesh.frustumCulled = false
    this.mesh.visible = false
    this.move(spec.initial)
  }

  resolve(face, u, v) {
    return face[0].clone().addScaledVector(face[1].clone().sub(face[0]),u)
      .addScaledVector(face[3].clone().sub(face[0]),v)
  }

  move([u,v]) {
    const [w,h] = this.spec.extent
    this.address = [THREE.MathUtils.clamp(u,0,1-w), THREE.MathUtils.clamp(v,0,1-h)]
    const [x,y] = this.address
    this.chart = [[x,y],[x+w,y],[x+w,y+h],[x,y+h]]
    const points = this.chart.map(([s,t]) => this.resolve(this.near,s,t))
    const attribute = this.mesh.geometry.getAttribute("position")
    points.forEach((point,i) => attribute.setXYZ(i,...point.toArray()))
    attribute.needsUpdate = true
    this.mesh.geometry.computeBoundingSphere()
  }

  reading() {
    const [u,v] = this.address
    const [w,h] = this.spec.extent
    return {
      source: this.thing.source,
      wedging: this.thing.shapes.find(shape => shape.kind === "face").points,
      chaining: {from: this.thing.origin, toward: this.resolve(this.near,u+w/2,v+h/2).toArray(),
        mountedHeadAttachment: null},
      address: this.address,
      a: this.chart.map(([u,v]) => this.resolve(this.near,u,v).toArray()),
      b: this.chart.map(([u,v]) => this.resolve(this.far,u,v).toArray()),
      normal: this.normal.toArray()
    }
  }

  point(event, canvas, camera) {
    const rect = canvas.getBoundingClientRect()
    const projected = new THREE.Vector2(2*(event.clientX-rect.left)/rect.width-1,
      1-2*(event.clientY-rect.top)/rect.height)
    this.ray.setFromCamera(projected,camera)
    if (this.ray.ray.direction.dot(this.normal) >= 0) return null
    const point = this.ray.ray.intersectPlane(this.plane,new THREE.Vector3())
    if (!point) return null
    const offset = point.sub(this.near[0])
    return [offset.dot(this.u)/this.u.lengthSq(),offset.dot(this.v)/this.v.lengthSq()]
  }

  pickup(point) {
    if (!point) return null
    const local = point.map((coordinate,i) => coordinate-this.address[i])
    return local.every((coordinate,i) => coordinate >= 0 && coordinate <= this.spec.extent[i]) ? local : null
  }

  destroy() {
    this.mesh.geometry.dispose()
    this.mesh.material.map.dispose()
    this.mesh.material.dispose()
  }
}
