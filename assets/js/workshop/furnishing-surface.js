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
    const {paths, marks, camera} = JSON.parse(this.serial)
    this.scene = new THREE.Scene()

    for (const path of paths) {
      const geometry = new THREE.BufferGeometry().setFromPoints(path.points.map(p => new THREE.Vector3(...p)))
      const prospective = ["five-regarding", "receiving", "pinning"].includes(path.office)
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
    camera.lookAt(this.center)
    this.renderer.setSize(width, height, false)
    this.renderer.render(this.scene, camera)
    this.button.setAttribute("aria-pressed", String(Boolean(this.magnified)))
  }
}
