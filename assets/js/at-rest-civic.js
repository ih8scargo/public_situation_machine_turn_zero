import * as THREE from "three"
import {discard, marker, stroke} from "./at-rest-architecture"

const vector = xyz => new THREE.Vector3(...xyz)
const ink = {civic: 0x87d0c6, source: 0x9eabc5, light: 0xffd38d, refused: 0xe99283}
const outline = {closed: true}
const comparison = {dashed: true}

function printedPlane(text, width, height, color) {
  const bitmap = document.createElement("canvas")
  bitmap.width = 640
  bitmap.height = 320
  const paint = bitmap.getContext("2d")
  paint.font = "600 235px system-ui"
  paint.textAlign = "center"
  paint.textBaseline = "middle"
  paint.fillStyle = "#fff8e4"
  paint.fillText(text, 320, 172, 600)
  const map = new THREE.CanvasTexture(bitmap)
  map.colorSpace = THREE.SRGBColorSpace
  return new THREE.Mesh(new THREE.PlaneGeometry(width, height),
    new THREE.MeshBasicMaterial({map, color, transparent: true, depthWrite: false, side: THREE.DoubleSide}))
}

function place(mesh, center, basis) {
  mesh.position.copy(vector(center))
  mesh.quaternion.setFromRotationMatrix(new THREE.Matrix4().makeBasis(...basis.map(vector)))
}

export class CivicRegarding {
  constructor(source, protectedStock) {
    this.source = source
    this.stock = protectedStock
    this.group = new THREE.Group()
    this.section = "cob"
    this.viewing = "all"
    this.letter = 0
    this.door = 0
    this.drafts = new Map()
    this.elected = null
    this.ray = new THREE.Raycaster()
    this.draw()
  }

  control(action, value) {
    if (action === "civic-panel") this.section = value
    if (action === "letter-view") this.viewing = value
    if (action === "door-step") this.door = (this.door + Number(value) + this.source.gallery.doors.length) % this.source.gallery.doors.length
    if (action === "letter-step") this.letter = (this.letter + Number(value) + this.source.letters.length) % this.source.letters.length
    if (action === "draft") this.drafts.set(this.door, value.slice(0, 36))
    if (action === "elect-draft" && this.selectedDoor().id === this.source.gallery.eligible && this.drafts.get(this.door)?.trim())
      this.elected = this.door
    this.observer = null
    this.draw()
  }

  selectedDoor() { return this.source.gallery.doors[this.door] }

  view() {
    if (this.section === "cob") {
      const body = this.source.cob
      return body.pointing.optical_comparison
    }
    if (this.section === "gallery") {
      const center = this.selectedDoor().threshold
      return [vector(center).add(new THREE.Vector3(3.6, 2.4, 4)).toArray(), center]
    }
    const glyph = this.source.letters[this.letter].glyph
    if (this.viewing === "all") {
      const box = new THREE.Box3().setFromPoints(this.source.letters.map(letter => vector(letter.glyph.point)))
      const center = box.getCenter(new THREE.Vector3())
      return [center.clone().add(new THREE.Vector3(1.8, 1.85, 3.3)).toArray(), center.toArray()]
    }
    const axis = glyph.basis[this.viewing === "edge" ? 0 : 2]
    return [vector(glyph.point).addScaledVector(vector(axis), 0.58).toArray(), glyph.point]
  }

  lightAt(letter, eye) {
    const position = vector(letter.glyph.point)
    const normal = vector(letter.glyph.basis[2])
    const rayTo = target => vector(target).sub(position).normalize()
    const light = this.source.light.from
    const distance = position.distanceTo(vector(light))
    this.ray.set(position.clone().addScaledVector(rayTo(light), .0001), rayTo(light))
    this.ray.far = distance
    const blocked = this.ray.intersectObjects(this.stock(), false).length > 0
    return {eye: normal.dot(rayTo(eye)), light: normal.dot(rayTo(light)), occluded: blocked}
  }

  draw() {
    discard(this.group)
    if (this.section === "cob") {
      const {pointing, globe, glass_head: glass} = this.source.cob
      this.group.add(stroke(pointing.optical_comparison, ink.civic, comparison),
        stroke([pointing.from, pointing.toward], ink.source),
        marker(globe.center, ink.light, .025), marker(glass, ink.civic),
        stroke([pointing.from, glass], ink.refused, comparison))
    } else if (this.section === "gallery") {
      const door = this.selectedDoor()
      this.group.add(stroke(this.source.gallery.floor, ink.source), stroke(door.floor, ink.civic),
        stroke(door.points, ink.light, outline))
      for (const shape of this.source.gallery.mixing) this.group.add(stroke(shape.points, ink.source, comparison))
      const text = this.drafts.get(this.door)
      if (text) {
        const [a,b,c,d] = door.points.map(vector)
        const u = b.clone().sub(a)
        const v = d.clone().sub(a)
        const normal = u.clone().cross(v).normalize()
        const center = a.clone().add(c).multiplyScalar(.5).addScaledVector(normal, .001)
        const plane = printedPlane(text, u.length() * .9, v.length() * .28, 0xffffff)
        place(plane, center.toArray(), [u.normalize(), v.normalize(), normal].map(x => x.toArray()))
        this.group.add(plane)
      }
    } else this.drawLetters()
  }

  drawLetters() {
    const selected = this.source.letters[this.letter]
    const [eye] = this.view()
    this.illuminated = []
    for (const letter of this.source.letters) {
      const focused = letter === selected
      const letterInk = focused ? ink.light : ink.source
      this.group.add(stroke(letter.centerline, letterInk))
      if (focused) {
        const edges = letter.face
        for (const i of [0, 1]) this.group.add(stroke(edges.map(edge => edge[i]), ink.civic))
        this.group.add(stroke(letter.toes, ink.light, comparison))
      }
      const exposure = this.lightAt(letter, eye)
      const illumination = exposure.occluded ? 0.38 : 0.48 + 0.52 * Math.max(0, exposure.light)
      const span = letter.glyphSpan
      const plane = printedPlane(letter.letter, span, span, new THREE.Color(0xffecc5).multiplyScalar(illumination))
      place(plane, letter.glyph.point, letter.glyph.basis)
      this.group.add(plane)
      this.illuminated.push({letter, plane, illumination})
    }
  }

  updateEye(eye) {
    if (this.section !== "letters") return
    this.observer = eye
    for (const {letter, plane, illumination} of this.illuminated) {
      const ray = vector(eye).sub(vector(letter.glyph.point)).normalize()
      const facing = Math.abs(vector(letter.glyph.basis[2]).dot(ray))
      plane.material.color.setHex(0xffecc5).multiplyScalar(illumination * (0.4 + 0.6 * facing))
    }
  }

  read() {
    const {source, cob, gallery, letters, road} = this.source
    const mode = "civic"
    if (this.section === "cob") return {mode, source, section: this.section, cob,
      status: "One COB · registered Body, measured globe and signed Pointingable comparison. " +
        "The Little Crystal Ball and supported YT tip retain their unfitted source appointments."}
    if (this.section === "gallery") {
      const door = this.selectedDoor()
      const draft = this.drafts.get(this.door) ?? ""
      return {mode, source, section: this.section, door: door.id, sourceAddress: door.draftSource,
        doorCount: gallery.doors.length, draft, eligible: door.id === gallery.eligible, elected: this.elected === this.door,
        occupied: gallery.occupied_material, promotion: gallery.promotion, mixing: gallery.mixing_source,
        status: `${door.id} · ${door.draftSource} · ${draft ? "draft preview" : "empty drafting surface"}. ` +
          (this.elected === this.door ? "Elected locally for the qualified Pocketing. " : "") +
          "Gallery Floor and DOWN UNDER Mixing keep separate sources. Fitted support and custody remain open."}
    }
    const letter = letters[this.letter]
    const exposure = this.lightAt(letter, this.observer ?? this.view()[0])
    return {mode, source, section: this.section, road, native: letters.map(sign => [sign.id, sign.letter, sign.interval]),
      letter: letter.id, glyph: letter.letter, basis: letter.glyph.basis, span: letter.glyphSpan,
      view: this.viewing, exposure, status: `${letter.index} of ${letters.length} · ${letter.word} · ${letter.letter} · ` +
        `${this.viewing} Regard · Eye ${exposure.eye.toFixed(3)} · Light ${exposure.light.toFixed(3)}` +
        (exposure.occluded ? " · source stock occludes Light." : ".")}
  }
}
