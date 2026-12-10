import * as THREE from "three"
import {Line2} from "three/addons/lines/Line2.js"
import {LineGeometry} from "three/addons/lines/LineGeometry.js"
import {LineMaterial} from "three/addons/lines/LineMaterial.js"
import {attachmentPoints, clearsFootprint, inscriptionBox, placeInscription, screenFootprint} from "./at-rest-inscriptioning"

const vector = values => new THREE.Vector3(...values)
const accent = 0xffcf89
const colors = {
  cob: 0xffbd72, here: 0x83dfd3, "working-seam": 0xffd7a3, "transverse-bar": 0x8eb9e9,
  "projectioning-cross": 0xd5bafd, "projectioning-crossing": 0x7e8ec8, table: 0x88d7bc,
  six: 0x567f98, eight: 0x465968, rail: 0x9aaede, "gallery-floor": 0x6da7a6,
  "projectioning-light": 0xeab88d, "regarding-eye": 0xaadfdc
}

function line(points, color, width) {
  const geometry = new LineGeometry().setPositions(points.flat())
  const material = new LineMaterial({color, linewidth: width})
  return new Line2(geometry, material)
}

function shapeMesh(shape, color, width) {
  if (shape.kind === "line") return [line(shape.points, color, width)]
  if (shape.kind === "globe") {
    const globe = new THREE.Mesh(
      new THREE.SphereGeometry(shape.radius, 32, 24),
      new THREE.MeshStandardMaterial({
        color: 0xcf742e, emissive: 0x9f491c, roughness: 0.32, metalness: 0.25,
        polygonOffset: true, polygonOffsetFactor: 1, polygonOffsetUnits: 1
      })
    )
    globe.position.copy(vector(shape.center))
    return [globe]
  }
  if (shape.kind === "face") {
    const geometry = new THREE.BufferGeometry()
    geometry.setAttribute("position", new THREE.Float32BufferAttribute(shape.points.flat(), 3))
    geometry.setIndex([0, 1, 2, 0, 2, 3])
    const fill = new THREE.Mesh(geometry, new THREE.MeshBasicMaterial({
      color, transparent: true, opacity: 0.12, side: THREE.DoubleSide, depthWrite: false
    }))
    return [fill, line([...shape.points, shape.points[0]], color, width)]
  }

  const [low, high] = shape.points.map(vector)
  const size = high.clone().sub(low)
  const center = high.clone().add(low).multiplyScalar(0.5)
  const geometry = new THREE.BoxGeometry(...size.toArray())
  const edges = new THREE.EdgesGeometry(geometry)
  const position = edges.getAttribute("position")
  const parts = []
  for (let i = 0; i < position.count; i += 2) {
    const points = [i, i + 1].map(index =>
      new THREE.Vector3().fromBufferAttribute(position, index).add(center).toArray())
    parts.push(line(points, color, width))
  }
  edges.dispose()
  if (shape.solid) {
    const solid = new THREE.Mesh(geometry, new THREE.MeshStandardMaterial({
      color: 0x294052, roughness: 0.65, polygonOffset: true, polygonOffsetFactor: 1,
      polygonOffsetUnits: 1
    }))
    solid.position.copy(center)
    parts.push(solid)
  } else geometry.dispose()
  return parts
}

function addThing(scene, thing) {
  const group = new THREE.Group()
  const color = colors[thing.id] ?? (thing.id.startsWith("ROOMING/") ? 0x7eafaa : 0x83a1b7)
  const width = ["cob", "working-seam"].includes(thing.id) ? 3 : 1.3
  for (const shape of thing.shapes) {
    for (const part of shapeMesh(shape, color, width)) {
      part.userData = {id: thing.id, color: part.material.color.clone(), width}
      group.add(part)
    }
  }
  scene.add(group)
  return group
}

const fieldOfView = 44
const relatedFootprints = {
  cob: ["projectioning-crossing"],
  "transverse-bar": ["working-seam"],
  "working-seam": ["transverse-bar"]
}

function screenBox(rect, viewport) {
  const left = rect.left - viewport.left
  const right = rect.right - viewport.left
  const top = rect.top - viewport.top
  const bottom = rect.bottom - viewport.top
  return {bounds: {left, right, top, bottom}, points: [[left, top], [right, top], [right, bottom], [left, bottom]]}
}

function viewModel(data) {
  const span = vector(data.world_bounds[1]).sub(vector(data.world_bounds[0])).length()
  const center = vector(data.center)
  const cob = vector(data.things.find(thing => thing.id === "cob").origin).sub(center)
  const yaw = Math.atan2(cob.x, cob.z)
  const elevation = 0.48
  const outward = new THREE.Vector3(
    Math.cos(elevation) * Math.sin(yaw), Math.sin(elevation), Math.cos(elevation) * Math.cos(yaw))
  const right = new THREE.Vector3(0, 1, 0).cross(outward).normalize()
  const up = outward.clone().cross(right)
  const limit = Math.tan(fieldOfView * Math.PI / 360) * 0.91
  const points = data.things.flatMap(thing => thing.shapes.flatMap(shape => {
    if (shape.kind === "globe") {
      return shape.center.map((coordinate, axis) => {
        const points = [shape.center.slice(), shape.center.slice()]
        points[0][axis] = coordinate - shape.radius
        points[1][axis] = coordinate + shape.radius
        return points
      }).flat()
    }
    if (shape.kind !== "box") return shape.points
    const [low, high] = shape.points
    return [low[0], high[0]].flatMap(x =>
      [low[1], high[1]].flatMap(y => [low[2], high[2]].map(z => [x, y, z])))
  }))
  const range = Math.max(...points.map(coordinates => {
    const p = vector(coordinates).sub(center)
    return p.dot(outward) + Math.max(Math.abs(p.dot(right)), Math.abs(p.dot(up))) / limit
  }))
  const initial = {center, yaw, elevation, range, zoom: 1}
  return {initial, span, view: {...initial, center: center.clone()}}
}

function snapshot(model, camera) {
  const {center, yaw, elevation, range, zoom} = model.view
  return {center: center.toArray(), yaw, elevation, range, zoom, eye: camera.position.toArray()}
}

function formatValue(value) {
  if (Array.isArray(value)) return value.map(formatValue).join(" · ")
  if (typeof value === "number") return String(Math.round(value * 1e6) / 1e6)
  return String(value)
}

class Aperture {
  constructor(root, hook) {
    this.root = root
    this.hook = hook
    this.canvas = this.element("canvas")
    this.aperture = this.element("aperture")
    this.data = JSON.parse(this.element("scene-source").dataset.scene)
    this.things = new Map(this.data.things.map(thing => [thing.id, thing]))
    this.model = viewModel(this.data)
    this.abort = new AbortController()
    this.contacts = new Map()
    this.offsets = new Map()
    this.anchorSamples = new Map()
    this.mode = "orbit"
    this.renderCount = 0
    this.ray = new THREE.Raycaster()
    this.ray.params.Line2 = {threshold: 4}
    this.listen(root, "click", event => this.click(event))
    this.listen(this.canvas, "keydown", event => this.key(event))
    this.listen(this.element("thing"), "click", event => {
      event.preventDefault()
      this.wantsReadback = !this.element("readback-details").open
      this.placeLabelsIfReady()
    })
    this.listen(this.aperture, "pointerleave", () => this.hover(null))
    this.disclosure = root.dataset.disclosure
    this.observeDisclosure = new MutationObserver(() => this.updateDisclosure())
    this.observeDisclosure.observe(root, {attributes: true, attributeFilter: ["data-disclosure"]})
    try {
      this.renderer = new THREE.WebGLRenderer({canvas: this.canvas, alpha: true, antialias: true})
    } catch {
      this.fallback()
      return
    }
    this.scene = new THREE.Scene()
    this.camera = new THREE.PerspectiveCamera(fieldOfView, 1, 0.025, this.model.span * 10)
    this.scene.add(new THREE.HemisphereLight(0xfff0d9, 0x344f75, 3))
    const key = new THREE.DirectionalLight(0xffdfb3, 3)
    key.position.set(2, 12, 7)
    this.scene.add(key)
    this.meshes = new Map(this.data.things.map(thing => [thing.id, addThing(this.scene, thing)]))
    this.opaqueParts = [...this.meshes.values()].flatMap(group =>
      group.children.filter(part => part.isMesh && !part.material.transparent))
    const grip = this.element("move-inscription")
    for (const type of ["pointerdown", "pointermove", "pointerup", "pointercancel", "lostpointercapture"]) {
      this.listen(grip, type, event => this.moveInscription(event))
    }
    this.listen(grip, "keydown", event => this.keyInscription(event))
    this.watchSize = new ResizeObserver(() => this.resize())
    this.watchSize.observe(this.canvas)
    this.watchSize.observe(this.element("current"))
    for (const type of ["pointerdown", "pointermove", "pointerup", "pointercancel", "lostpointercapture"]) {
      this.listen(this.aperture, type, event => this.pointer(event))
    }
    this.listen(this.canvas, "wheel", event => {
      if (event.ctrlKey) return
      event.preventDefault()
      this.moveRange(Math.exp(Math.max(-1, Math.min(1, event.deltaY * 0.0015))))
      this.invalidate()
    }, {passive: false})
    this.listen(this.canvas, "webglcontextlost", event => {
      event.preventDefault()
      this.fallback()
    })
    this.listen(this.canvas, "webglcontextrestored", () => {
      this.clearFallback()
      this.invalidate()
    })
    this.resize()
  }

  element(id) { return this.root.querySelector("#at-rest-" + id) }

  syncContext(restore = false) {
    const request = this.contextRequest = {}
    const params = restore && this.selected ? {restore: this.selected} : {}
    this.hook.pushEvent("at-rest-context", params, ({context}) => {
      if (this.contextRequest !== request) return
      this.contextRequest = null
      this.receiveContext(context, true)
    })
  }

  receiveContext(packet, snapshot = false) {
    const current = this.context
    if (!packet || !Array.isArray(packet.receiver_revision) ||
        !Number.isSafeInteger(packet.generation)) return
    if (current?.scope === packet.scope && packet.generation <= current.generation) return
    if (packet.geometry_revision !== this.data.geometry_revision ||
        (packet.selected && this.things.get(packet.selected.id)?.source !== packet.selected.source)) {
      this.cancelInput()
      this.element("pick-status").textContent = "The registered geometry has changed. Open the current Machine."
      return
    }
    if (!snapshot && (!current || packet.scope !== current.scope ||
        packet.generation !== current.generation + 1)) {
      this.cancelInput()
      if (!this.contextRequest) this.syncContext()
      return
    }

    if (current && (current.scope !== packet.scope ||
        current.receiver_revision.some((value, index) => value !== packet.receiver_revision[index]))) {
      this.cancelInput()
    }
    this.context = packet
    this.aperture.dataset.contextGeneration = String(packet.generation)
    this.aperture.dataset.receiverRevision = JSON.stringify(packet.receiver_revision)
    if (packet.selected) {
      this.selected = packet.selected.id
      this.aperture.dataset.selected = this.selected
      this.renderReadback(packet.selected)
      if (this.meshes && this.aperture.dataset.renderer === "three") this.updateSelection()
    }
  }

  cancelInput() {
    this.cancelInscription()
    const ids = [...this.contacts.keys()]
    this.contacts.clear()
    for (const id of ids) {
      if (this.aperture.hasPointerCapture(id)) this.aperture.releasePointerCapture(id)
    }
    this.element("hit-choices").hidden = true
  }

  updateDisclosure() {
    const mode = this.root.dataset.disclosure
    if (mode === this.disclosure) return
    this.disclosure = mode
    this.hover(null)
    this.wantsReadback = mode === "all"
    this.placeLabelsIfReady()
  }

  listen(target, name, handler, options = {}) {
    target.addEventListener(name, handler, {...options, signal: this.abort.signal})
  }

  fallback() {
    this.aperture.dataset.renderer = "fallback"
    this.element("fallback").hidden = false
    this.canvas.hidden = true
    this.placeReadback()
    for (const control of this.root.querySelectorAll("[data-view]")) control.disabled = true
  }

  clearFallback() {
    this.aperture.dataset.renderer = "three"
    this.element("fallback").hidden = true
    this.canvas.hidden = false
    for (const control of this.root.querySelectorAll("[data-view]")) control.disabled = false
    this.element("center").disabled = !this.selected
    this.element("isolate").disabled = !this.selected
  }

  resize() {
    if (this.aperture.dataset.renderer === "fallback") return
    const bounds = this.canvas.getBoundingClientRect()
    if (!bounds.width || !bounds.height) return
    const changed = !this.bounds || this.bounds.width !== bounds.width || this.bounds.height !== bounds.height ||
      this.bounds.x !== bounds.x || this.bounds.y !== bounds.y
    if (!changed) {
      this.placeLabelsIfReady()
      return
    }
    if (this.bounds) this.cancelInput()
    this.bounds = bounds
    this.renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2))
    this.renderer.setSize(bounds.width, bounds.height, false)
    this.camera.aspect = bounds.width / bounds.height
    this.camera.updateProjectionMatrix()
    this.placeLabelsIfReady()
    this.invalidate()
  }

  invalidate() {
    if (!this.renderer || this.frame || this.aperture.dataset.renderer === "fallback") return
    this.frame = requestAnimationFrame(() => {
      this.frame = null
      this.draw()
    })
  }

  draw() {
    const {center, yaw, elevation, range, zoom} = this.model.view
    const horizontal = range * Math.cos(elevation)
    this.camera.position.set(horizontal * Math.sin(yaw), range * Math.sin(elevation),
      horizontal * Math.cos(yaw)).add(center)
    this.camera.lookAt(center)
    this.camera.zoom = zoom
    this.camera.updateMatrixWorld()
    this.camera.updateProjectionMatrix()
    this.renderer.render(this.scene, this.camera)
    this.placeLabels()
    this.aperture.dataset.renderer = "three"
    this.aperture.dataset.view = JSON.stringify(snapshot(this.model, this.camera))
    this.aperture.dataset.draws = String(++this.renderCount)
    this.aperture.dataset.firstFrameMs ??= String(Math.round(performance.now()))
    if (this.pointerTime !== undefined) {
      this.aperture.dataset.pointerFrameMs = (performance.now() - this.pointerTime).toFixed(2)
      this.pointerTime = undefined
    }
  }

  placeLabels() {
    const selected = this.things.get(this.selected)
    const hovered = this.things.get(this.hovered)
    const hint = this.element("hover")
    hint.textContent = hovered?.label ?? ""
    this.placeReadback()
    const caption = this.element("caption")
    const {bounds} = screenBox(caption.getBoundingClientRect(), this.canvas.getBoundingClientRect())
    caption.style.visibility = clearsFootprint({
      left: bounds.left, top: bounds.top, width: bounds.right - bounds.left, height: bounds.bottom - bounds.top
    }, this.protectedFootprint, 1) ? "" : "hidden"
    this.place(this.element("cob"), selected?.id === "cob" ? null : this.things.get("cob"))
    this.place(this.element("here"), selected?.id === "here" ? null : this.things.get("here"))
    this.place(hint, hovered && ![this.selected, "cob", "here"].includes(hovered.id) ? hovered : null)
    const directed = selected?.registration.from ? selected : null
    this.place(this.element("directed-from"), directed, directed?.registration.from)
    this.place(this.element("directed-toward"), directed, directed?.registration.toward)
  }

  placeLabelsIfReady() {
    if (this.camera && this.aperture.dataset.renderer === "three") this.placeLabels()
    else this.placeReadback()
  }

  sourcePoint(thing, endpoint) {
    const point = vector(endpoint ?? thing.origin)
    if (!endpoint && thing.registration.toward) point.lerp(vector(thing.registration.toward), 0.5)
    return point
  }

  project(thing, endpoint = null) {
    const projected = thing && this.sourcePoint(thing, endpoint).project(this.camera)
    return projected && this.meshes.get(thing.id).visible &&
      Math.abs(projected.x) < 0.96 && Math.abs(projected.y) < 0.96 && Math.abs(projected.z) < 1
      ? projected : null
  }

  place(label, thing, endpoint = null) {
    const projected = this.project(thing, endpoint)
    label.hidden = !projected
    if (!projected) return
    label.style.left = `${50 + projected.x * 50}%`
    label.style.top = `${50 - projected.y * 50}%`
    label.dataset.source = thing.id
    if (this.protectedFootprint?.length) {
      const box = label.getBoundingClientRect()
      const {x, y} = this.canvas.getBoundingClientRect()
      const rect = {left: box.left - x, top: box.top - y, width: box.width, height: box.height}
      const placed = this.placement?.box
      if (!clearsFootprint(rect, this.protectedFootprint, 1) ||
          (placed && rect.left < placed.left + placed.width && rect.left + rect.width > placed.left &&
            rect.top < placed.top + placed.height && rect.top + rect.height > placed.top)) label.hidden = true
    }
  }

  placeReadback() {
    const readback = this.element("current")
    const details = this.element("readback-details")
    const thing = this.context?.selected
    const grip = this.element("move-inscription")
    const fallback = this.aperture.dataset.renderer === "fallback"
    this.placement = null
    this.protectedFootprint = []
    grip.hidden = fallback
    if (!thing || thing.id !== this.selected) {
      readback.hidden = true
      return
    }
    readback.dataset.source = thing.id
    if (fallback) {
      readback.hidden = false
      details.open = Boolean(this.wantsReadback)
      readback.style.removeProperty("--at-rest-context-x")
      readback.style.removeProperty("--at-rest-context-y")
      delete readback.dataset.edge
      return
    }

    if (!this.camera) return
    const viewport = this.canvas.getBoundingClientRect()
    const ids = [thing.id, ...(relatedFootprints[thing.id] ?? [])]
    this.protectedFootprint = screenFootprint(ids.filter(id => this.meshes.get(id)?.visible)
      .map(id => this.things.get(id)), this.camera, viewport)
    const offsets = this.offsets.get(thing.id) ?? {}
    const attachment = this.attachment(thing, offsets.point)
    if (!attachment) {
      this.hideReadback(readback)
      return
    }
    const {projected, point} = attachment
    const anchor = [(1 + projected.x) * viewport.width / 2, (1 - projected.y) * viewport.height / 2]
    const obstacles = [this.element("things").querySelector("summary"), this.element("caption")]
      .map(control => screenBox(control.getBoundingClientRect(), viewport))
    const footprint = [...this.protectedFootprint, ...obstacles]
    readback.hidden = false
    const measure = () => readback.getBoundingClientRect()
    const find = () => placeInscription(anchor, measure(), viewport, footprint,
      offsets.preferred, details.open ? offsets.expanded : offsets.compact)

    details.open = Boolean(this.wantsReadback)
    readback.style.removeProperty("--at-rest-detail-limit")
    let box = find()
    if (!box && details.open) {
      readback.style.setProperty("--at-rest-detail-limit", `${Math.max(48, viewport.height * 0.28)}px`)
      box = find()
    }
    if (!box && details.open) {
      details.open = false
      box = find()
    }
    if (!box) {
      this.hideReadback(readback)
      return
    }

    const {left, top, width, height, offset} = box
    offsets[details.open ? "expanded" : "compact"] = offset
    offsets.point = point
    this.offsets.set(thing.id, offsets)
    this.placement = {anchor, point, viewport, footprint, box}
    readback.style.setProperty("--at-rest-context-x", `${left}px`)
    readback.style.setProperty("--at-rest-context-y", `${top}px`)
    const dx = anchor[0] - left - width / 2
    const dy = anchor[1] - top - height / 2
    readback.dataset.edge = Math.abs(dx / width) > Math.abs(dy / height)
      ? (dx < 0 ? "left" : "right") : (dy < 0 ? "top" : "bottom")
  }

  hideReadback(readback) {
    if (readback.contains(document.activeElement)) this.canvas.focus({preventScroll: true})
    readback.hidden = true
  }

  attachment(thing, previous) {
    const test = point => {
      if (!point) return null
      const projected = this.project(thing, point)
      return projected && this.visibleAttachment(thing, point, projected) ? {point, projected} : null
    }
    const registered = this.sourcePoint(thing).toArray()
    const retained = test(previous) ?? test(registered)
    if (retained) return retained
    if (!this.anchorSamples.has(thing.id)) {
      this.anchorSamples.set(thing.id, attachmentPoints(this.things.get(thing.id)))
    }
    for (const point of this.anchorSamples.get(thing.id)) {
      const visible = test(point)
      if (visible) return visible
    }
    return null
  }

  visibleAttachment(thing, point, projected) {
    this.ray.setFromCamera(projected, this.camera)
    const depth = vector(point).sub(this.ray.ray.origin).dot(this.ray.ray.direction)
    return !this.ray.intersectObjects(this.opaqueParts, false).some(hit =>
      hit.object.parent.visible && hit.object.userData.id !== thing.id && hit.distance < depth - 0.001)
  }

  preferInscription(offset) {
    const {anchor, box, viewport, footprint} = this.placement
    if (!inscriptionBox(offset, anchor, box, viewport, footprint)) return
    this.offsets.get(this.selected).preferred = offset
    this.placeLabels()
  }

  moveInscription(event) {
    const grip = event.currentTarget
    if (event.type === "pointerdown") {
      if (event.button !== 0 || !this.placement || this.inscriptionDrag) return
      const state = this.offsets.get(this.selected)
      this.inscriptionDrag = {id: event.pointerId, state, previous: {...state},
        start: [event.clientX, event.clientY], offset: this.placement.box.offset}
      grip.setPointerCapture(event.pointerId)
      return
    }
    const drag = this.inscriptionDrag
    if (drag?.id !== event.pointerId) return
    if (event.type === "pointerup") this.inscriptionDrag = null
    else if (event.type === "pointermove" && this.placement) {
      this.preferInscription([drag.offset[0] + event.clientX - drag.start[0],
        drag.offset[1] + event.clientY - drag.start[1]])
    } else this.cancelInscription()
  }

  cancelInscription() {
    const drag = this.inscriptionDrag
    if (!drag) return
    this.inscriptionDrag = null
    Object.assign(drag.state, drag.previous, {preferred: drag.previous.preferred})
    const grip = this.element("move-inscription")
    if (grip.hasPointerCapture(drag.id)) grip.releasePointerCapture(drag.id)
    this.invalidate()
  }

  keyInscription(event) {
    if (!this.placement) return
    const steps = {ArrowLeft: [-12, 0], ArrowRight: [12, 0], ArrowUp: [0, -12], ArrowDown: [0, 12]}
    if (event.key === "Home") {
      this.offsets.delete(this.selected)
      this.placeLabels()
    } else if (steps[event.key]) {
      this.preferInscription(this.placement.box.offset.map((value, i) => value + steps[event.key][i]))
    } else return
    event.preventDefault()
  }

  click(event) {
    const choice = event.target.closest("button[data-thing]")
    const view = event.target.closest("button[data-view]")
    if (choice) {
      const fromList = choice.closest("#at-rest-thing-list")
      const fromOverlap = choice.closest("#at-rest-hit-choices")
      if (event.detail > 0 && !fromList && !fromOverlap && this.aperture.dataset.renderer === "three") return
      if (fromList) this.element("things").open = false
      this.select(choice.dataset.thing)
      if (fromList) this.element("things").querySelector("summary").focus()
      if (fromOverlap) this.canvas.focus({preventScroll: true})
    }
    if (view) this.act(view.dataset.view)
  }

  select(id) {
    const thing = this.things.get(id)
    if (!thing) return
    this.selected = id
    this.aperture.dataset.selected = id
    this.element("pick-status").textContent = ""
    this.element("hit-choices").hidden = true
    this.hook.pushEvent("at-rest-regard", {address: id}, ({context, refusal}) => {
      if (refusal) this.element("pick-status").textContent = refusal
      else this.receiveContext(context)
    })
    if (!this.meshes || this.aperture.dataset.renderer === "fallback") return
    this.element("center").disabled = false
    this.element("isolate").disabled = false
    this.updateSelection()
  }

  renderReadback(thing) {
    this.wantsReadback ??= this.disclosure === "all"
    this.element("thing").textContent = this.things.get(thing.id).label
    this.element("thing").setAttribute("aria-label", `Show furnishing geometry · ${this.things.get(thing.id).label}`)
    this.element("office").textContent = thing.standing
    const source = this.element("source")
    source.textContent = thing.source
    const details = this.element("registration")
    const {from, toward, axis, extent, basis} = thing.registration
    const fields = [["World", thing.origin], ["Frame", this.context.frame]]
    if (from) fields.push(["FROM", from], ["TOWARD", toward], ["Axis", axis], ["Extent", extent])
    if (Array.isArray(basis)) fields.push(["Ordered basis", basis])
    details.replaceChildren(...fields.flatMap(([label, value]) => {
      const term = document.createElement("dt")
      const definition = document.createElement("dd")
      term.textContent = label
      definition.textContent = formatValue(value)
      return [term, definition]
    }))
    this.placeLabelsIfReady()
  }

  updateSelection() {
    this.element("isolate").setAttribute("aria-pressed", String(Boolean(this.isolated)))
    for (const [id, group] of this.meshes) {
      group.visible = !this.isolated || this.selected === id
      for (const part of group.children) {
        const selected = id === this.selected
        part.material.color.copy(part.userData.color)
        if (selected) part.material.color.setHex(accent)
        if (part.material.isLineMaterial) part.material.linewidth = part.userData.width + (selected ? 2 : 0)
        if (part.material.transparent) part.material.opacity = selected ? 0.24 : 0.12
      }
    }
    this.invalidate()
  }

  hitIds(event) {
    const bounds = this.canvas.getBoundingClientRect()
    const point = new THREE.Vector2(
      ((event.clientX - bounds.left) / bounds.width) * 2 - 1,
      1 - ((event.clientY - bounds.top) / bounds.height) * 2
    )
    this.ray.setFromCamera(point, this.camera)
    const active = [...this.meshes.values()].filter(group => group.visible)
    const hits = this.ray.intersectObjects(active, true).filter(hit => this.withinSource(hit, point))
    const front = hits.find(hit => hit.object.isMesh && !hit.object.material.transparent)
    const visible = front ? hits.filter(hit => hit.distance <= front.distance + 0.01) : hits
    return [...new Set(visible.map(hit => hit.object.userData.id))]
  }

  hover(event) {
    const next = event && this.disclosure === "hover" && event.pointerType === "mouse" &&
      event.target === this.canvas && this.aperture.dataset.renderer === "three"
      ? this.hitIds(event)[0] : null
    if (next === this.hovered) return
    this.hovered = next
    if (this.camera) this.placeLabels()
  }

  pick(event) {
    const ids = this.hitIds(event)
    const choices = this.element("hit-choices")
    if (!ids.length) {
      choices.hidden = true
      this.element("pick-status").textContent = "No registered Thing at this point."
      return
    }
    if (ids.length === 1) {
      this.select(ids[0])
      return
    }
    choices.hidden = false
    choices.replaceChildren(...ids.map(id => {
      const button = document.createElement("button")
      button.type = "button"
      button.dataset.thing = id
      button.textContent = this.things.get(id).label
      return button
    }))
    this.element("pick-status").textContent = "Several Things meet here. Choose which to Regard."
  }

  withinSource(hit, point) {
    const thing = this.things.get(hit.object.userData.id)
    const {from, toward} = thing.registration
    if (!from) return true
    const a = vector(from).project(this.camera)
    const b = vector(toward).project(this.camera)
    const dx = b.x - a.x
    const dy = b.y - a.y
    const parameter = ((point.x - a.x) * dx + (point.y - a.y) * dy) / (dx * dx + dy * dy)
    return parameter >= 0 && parameter <= 1
  }

  pointer(event) {
    const {pointerId: id, clientX: x, clientY: y} = event
    if (event.type === "pointerdown") {
      const label = event.target.closest(".at-rest-labels [data-thing]")
      if (event.button !== 0 || (event.target !== this.canvas && !label)) return
      this.contacts.set(id, {x, y, originX: x, originY: y, moved: false, thing: label?.dataset.thing})
      if (this.contacts.size > 1) {
        for (const contact of this.contacts.values()) contact.moved = true
      }
      this.element("hit-choices").hidden = true
      if (!label) this.canvas.focus({preventScroll: true})
      this.aperture.setPointerCapture(id)
      return
    }

    const contact = this.contacts.get(id)
    if (!contact) {
      if (event.type === "pointermove") this.hover(event)
      return
    }
    if (event.type === "pointermove") {
      const dx = x - contact.x
      const dy = y - contact.y
      if (Math.hypot(x - contact.originX, y - contact.originY) > 5) contact.moved = true
      if (!contact.moved) return
      if (this.contacts.size > 1) {
        const peer = [...this.contacts].find(([other]) => other !== id)[1]
        const before = Math.hypot(contact.x - peer.x, contact.y - peer.y)
        const after = Math.hypot(x - peer.x, y - peer.y)
        if (before > 4 && after > 4) this.moveRange(before / after)
        this.pan(dx / 2, dy / 2)
      } else if (this.mode === "pan" || event.shiftKey) this.pan(dx, dy)
      else this.orbit(dx, dy)
      contact.x = x
      contact.y = y
      this.pointerTime = event.timeStamp
      this.invalidate()
      return
    }

    this.contacts.delete(id)
    if (event.type === "pointerup" && !contact.moved &&
        Math.hypot(x - contact.originX, y - contact.originY) <= 5) {
      if (contact.thing) this.select(contact.thing)
      else this.pick(event)
    }
  }

  orbit(dx, dy) {
    const view = this.model.view
    view.yaw -= dx / this.canvas.clientWidth * Math.PI * 2
    view.elevation = THREE.MathUtils.clamp(view.elevation + dy / this.canvas.clientHeight * Math.PI,
      -Math.PI / 2 + 0.03, Math.PI / 2 - 0.03)
  }

  pan(dx, dy) {
    const view = this.model.view
    const scale = 2 * view.range * Math.tan(this.camera.getEffectiveFOV() * Math.PI / 360) /
      this.canvas.clientHeight
    const across = new THREE.Vector3().setFromMatrixColumn(this.camera.matrixWorld, 0)
    const up = new THREE.Vector3().setFromMatrixColumn(this.camera.matrixWorld, 1)
    view.center.addScaledVector(across, -dx * scale).addScaledVector(up, dy * scale)
  }

  moveRange(factor) {
    const model = this.model
    model.view.range = THREE.MathUtils.clamp(model.view.range * factor, model.span * 0.03, model.span * 5)
  }

  act(action) {
    if (!this.renderer || this.aperture.dataset.renderer === "fallback") return
    const model = this.model
    switch (action) {
      case "orbit":
      case "pan":
        this.mode = action
        this.element("orbit").setAttribute("aria-pressed", String(action === "orbit"))
        this.element("pan").setAttribute("aria-pressed", String(action === "pan"))
        break
      case "toward": this.moveRange(0.84); break
      case "away": this.moveRange(1 / 0.84); break
      case "magnify": model.view.zoom = Math.min(4, model.view.zoom * 1.2); break
      case "reduce": model.view.zoom = Math.max(0.4, model.view.zoom / 1.2); break
      case "center": {
        const thing = this.things.get(this.selected)
        model.view.center.copy(vector(thing.origin))
        if (thing.registration.toward) model.view.center.lerp(vector(thing.registration.toward), 0.5)
        break
      }
      case "isolate":
        this.isolated = !this.isolated
        this.updateSelection()
        break
      case "return":
        model.view = {...model.initial, center: model.initial.center.clone()}
        this.isolated = false
        this.updateSelection()
        break
    }
    this.invalidate()
  }

  key(event) {
    if (!this.renderer || this.aperture.dataset.renderer === "fallback" || event.ctrlKey || event.metaKey) return
    const arrows = {ArrowLeft: [-24, 0], ArrowRight: [24, 0], ArrowUp: [0, 24], ArrowDown: [0, -24]}
    const actions = {PageUp: "toward", PageDown: "away", "+": "magnify", "=": "magnify", "-": "reduce", Home: "return"}
    if (arrows[event.key]) {
      const delta = arrows[event.key]
      if (event.shiftKey || this.mode === "pan") this.pan(delta[0], -delta[1])
      else this.orbit(...delta)
      this.invalidate()
    } else if (actions[event.key]) this.act(actions[event.key])
    else return
    event.preventDefault()
  }

  destroy() {
    this.abort.abort()
    this.observeDisclosure.disconnect()
    this.watchSize?.disconnect()
    if (this.frame) cancelAnimationFrame(this.frame)
    this.scene?.traverse(part => {
      part.geometry?.dispose()
      part.material?.dispose()
    })
    this.renderer?.dispose()
  }
}

export const AtRestAperture = {
  mounted() {
    this.appliance = new Aperture(this.el.closest("#at-rest"), this)
    this.handleEvent("at-rest:context", packet => this.appliance.receiveContext(packet))
    this.appliance.syncContext()
  },
  disconnected() { this.appliance.cancelInput() },
  reconnected() { this.appliance.syncContext(true) },
  destroyed() { this.appliance.destroy() }
}
