import * as THREE from "three"
import { GLTFExporter } from "three/addons/exporters/GLTFExporter.js"
import { GLTFLoader } from "three/addons/loaders/GLTFLoader.js"

// Vertex addressing belongs to psm/sheet/1. The six faces share its eight corners.
const triangles = [
  0, 1, 3, 0, 3, 2, 4, 6, 7, 4, 7, 5,
  0, 4, 5, 0, 5, 1, 2, 3, 7, 2, 7, 6,
  0, 2, 6, 0, 6, 4, 1, 5, 7, 1, 7, 3
]

function makeSheet(sheet) {
  const geometry = new THREE.BufferGeometry()
  geometry.setAttribute("position", new THREE.Float32BufferAttribute(sheet.vertices.flat(), 3))
  geometry.setIndex(triangles)
  geometry.computeVertexNormals()
  const surface = new THREE.Mesh(geometry, new THREE.MeshStandardMaterial({
    color: sheet.material.color, roughness: 0.8, side: THREE.DoubleSide
  }))
  surface.name = sheet.id
  return surface
}

async function decode(data, id) {
  const result = await new GLTFLoader().parseAsync(data, "")
  result.scene.updateMatrixWorld(true)
  const mesh = result.scene.getObjectByName(id) || result.scene.children[0]
  try {
    if (!mesh?.isMesh || mesh.geometry.attributes.position.count !== 8) {
      throw new Error("The returned sheet has a different profile.")
    }
    const positions = mesh.geometry.attributes.position
    return Array.from({length: positions.count}, (_, index) =>
      new THREE.Vector3().fromBufferAttribute(positions, index).applyMatrix4(mesh.matrixWorld).toArray()
    )
  } finally {
    result.scene.traverse(object => {
      object.geometry?.dispose()
      if (object.isMesh) object.material.dispose()
    })
  }
}

export const SheetAugmentation = {
  mounted() {
    this.canvas = this.el.querySelector("canvas")
    this.status = this.el.querySelector("[role=status]")
    this.exchange = this.el.querySelector("[data-sheet-exchange]")
    this.exchange.addEventListener("click", this.onExchange = () => this.roundTrip())
    this.refresh()
  },

  updated() {
    if (this.serial !== this.el.dataset.sheet) this.refresh()
  },

  destroyed() {
    this.exchange.removeEventListener("click", this.onExchange)
    this.disposeScene()
  },

  disposeScene() {
    if (this.mesh) {
      this.mesh.geometry.dispose()
      this.mesh.material.dispose()
    }
    this.renderer?.dispose()
    this.mesh = null
    this.renderer = null
  },

  refresh() {
    this.disposeScene()
    this.serial = this.el.dataset.sheet
    this.sheet = JSON.parse(this.serial)
    this.mesh = makeSheet(this.sheet)

    try {
      this.renderer = new THREE.WebGLRenderer({canvas: this.canvas, antialias: true})
      this.renderer.setSize(520, 290, false)
      this.renderer.setClearColor(0x14292c)
      const scene = new THREE.Scene()
      scene.add(this.mesh, new THREE.HemisphereLight(0xfff3dd, 0x405d73, 2.6))
      const box = new THREE.Box3().setFromObject(this.mesh)
      const center = box.getCenter(new THREE.Vector3())
      const width = box.getSize(new THREE.Vector3()).length() * 0.85
      const camera = new THREE.OrthographicCamera(-width, width, width * 0.56, -width * 0.56, 0.001, 100)
      camera.position.copy(center).add(new THREE.Vector3(0.75, 1, 1.25).multiplyScalar(width + 1))
      camera.lookAt(center)
      this.renderer.render(scene, camera)
      this.canvas.hidden = false
      this.status.textContent = "Three.js · local WebGL 2 view"
    } catch {
      this.canvas.hidden = true
      this.status.textContent = "WebGL 2 unavailable. The registered sheet section and local exchange remain available."
    }
  },

  async roundTrip() {
    const sheet = this.sheet
    const mesh = makeSheet(sheet)
    const exporter = new GLTFExporter()
    this.exchange.disabled = true

    try {
      const gltf = JSON.stringify(await exporter.parseAsync(mesh))
      const glb = await exporter.parseAsync(mesh, {binary: true})
      const formats = {gltf: await decode(gltf, mesh.name), glb: await decode(glb, mesh.name)}
      if (this.sheet.id === sheet.id) {
        this.pushEvent("return-sheet", {id: sheet.id, formats})
      }
    } catch {
      this.status.textContent = "Local exchange could not return this sheet."
    } finally {
      mesh.geometry.dispose()
      mesh.material.dispose()
      this.exchange.disabled = false
    }
  }
}
