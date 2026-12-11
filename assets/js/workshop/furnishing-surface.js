import * as THREE from "three"

// The server owns the signed points. Magnification changes only the view of those points.
export const FurnishingSurface = {
  mounted() {
    this.canvas = this.el.querySelector("canvas")
    this.status = this.el.querySelector("[role=status]")
    this.button = this.el.querySelector("[data-surface-view]")
    this.button.addEventListener("click", this.onZoom = () => {
      this.magnified = !this.magnified
      this.draw()
    })
    this.canvas.addEventListener("click", this.onPoint = event => {
      if (!this.hits?.length) return
      const rect = this.canvas.getBoundingClientRect()
      const x = event.clientX - rect.left
      const y = event.clientY - rect.top
      const nearby = this.hits
        .map(hit => ({...hit, gap: Math.hypot(hit.x - x, hit.y - y)}))
        .sort((left, right) => left.gap - right.gap)[0]
      if (nearby.gap <= 16) {
        this.pushEvent("responsive-control", {operation: "surface-address", address: nearby.id})
      }
    })
    try {
      this.renderer = new THREE.WebGLRenderer({canvas: this.canvas, antialias: true})
      this.renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2))
      this.renderer.setClearColor(0x102025)
      this.resize = new ResizeObserver(() => this.draw())
      this.resize.observe(this.el)
      this.refresh()
    } catch {
      this.renderer?.dispose()
      this.renderer = null
      this.canvas.hidden = true
      this.button.hidden = true
      this.status.textContent = "The finite signed view is available."
    }
  },
  updated() {
    if (this.renderer && this.serial !== this.el.dataset.surface) this.refresh()
  },
  destroyed() {
    this.resize?.disconnect()
    this.button.removeEventListener("click", this.onZoom)
    this.canvas.removeEventListener("click", this.onPoint)
    this.release()
    this.renderer?.dispose()
  },
  release() {
    this.scene?.traverse(object => {
      object.geometry?.dispose()
      object.material?.dispose()
    })
  },
  refresh() {
    this.release()
    this.serial = this.el.dataset.surface
    const {paths, marks, camera, addresses = [], selected} = JSON.parse(this.serial)
    this.scene = new THREE.Scene()

    for (const path of paths) {
      const geometry = new THREE.BufferGeometry().setFromPoints(path.points.map(p => new THREE.Vector3(...p)))
      const prospective = ["ninth-regarding", "receiving", "pinning", "from-mark"].includes(path.office)
      const color = path.color
      const material = prospective
        ? new THREE.LineDashedMaterial({color, dashSize: .12, gapSize: .08})
        : new THREE.LineBasicMaterial({color})
      const line = new THREE.Line(geometry, material)
      if (prospective) line.computeLineDistances()
      this.scene.add(line)
    }
    const breakpoints = new THREE.BufferGeometry().setFromPoints(Object.values(marks).map(p => new THREE.Vector3(...p)))
    this.scene.add(new THREE.Points(breakpoints, new THREE.PointsMaterial({color: 0xf2dbab, size: 5, sizeAttenuation: false})))
    this.targets = addresses.map(id => ({id, point: new THREE.Vector3(...marks[id])}))
    this.viewPoints = this.targets.length
      ? paths.flatMap(path => path.points.map(point => new THREE.Vector3(...point)))
      : []
    if (selected && marks[selected]) {
      const point = new THREE.Vector3(...marks[selected])
      const geometry = new THREE.BufferGeometry().setFromPoints([point])
      this.scene.add(new THREE.Points(geometry, new THREE.PointsMaterial({color: 0x73dbb5, size: 9, sizeAttenuation: false})))
    }
    this.eye = new THREE.Vector3(...camera)
    this.center = new THREE.Vector3(...marks.bar)
    this.status.textContent = "Three.js · registered Surfacings"
    this.draw()
  },
  draw() {
    if (!this.renderer || !this.scene) return
    const width = this.el.clientWidth
    const height = this.canvas.clientHeight
    if (!width || !height) return
    const half = this.magnified ? 3.2 : 5.6
    const ratio = width / height
    const camera = new THREE.OrthographicCamera(-half * ratio, half * ratio, half, -half, .01, 50)
    camera.position.copy(this.eye)
    if (this.targets.length) {
      camera.position.sub(this.center).multiplyScalar(3).add(this.center)
    }
    camera.lookAt(this.center)
    if (this.viewPoints.length && !this.magnified) {
      camera.updateMatrixWorld()
      let fitted = half
      for (const point of this.viewPoints) {
        const view = point.clone().applyMatrix4(camera.matrixWorldInverse)
        fitted = Math.max(fitted, 1.12 * Math.abs(view.x) / ratio, 1.12 * Math.abs(view.y))
      }
      camera.left = -fitted * ratio
      camera.right = fitted * ratio
      camera.top = fitted
      camera.bottom = -fitted
      camera.updateProjectionMatrix()
    }
    this.renderer.setSize(width, height, false)
    this.renderer.render(this.scene, camera)
    this.hits = this.targets.map(({id, point}) => {
      const view = point.clone().project(camera)
      return {id, x: (view.x + 1) * width / 2, y: (1 - view.y) * height / 2}
    })
    if (this.hits.length) this.canvas.dataset.registeredPoints = JSON.stringify(this.hits)
    this.button.setAttribute("aria-pressed", String(Boolean(this.magnified)))
  }
}
