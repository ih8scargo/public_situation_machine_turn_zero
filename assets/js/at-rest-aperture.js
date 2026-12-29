import {mountScoop} from "./at-rest-scoop.js"
import {parkedBearing, recoverBearing, claspReceipt, showDetent} from "./at-rest-decoder.js"
import {readPanel, describe as describeWall} from "./at-rest-wall"
import {GroundwardLocalFile} from "./groundward-local-file.mjs"
import {AtRestScore, OperatorClock} from "./at-rest-score"
import {clearWaterAgar, showWaterAgar} from "./at-rest-water-table.mjs"
import {resetElevationings, showElevationings} from "./at-rest-elevationings.mjs"
import {resetGalleryCourse, showGalleryCourse} from "./at-rest-gallery-course.mjs"
import {showInauguralHolding} from "./at-rest-inaugural-holding.mjs"
import {showDeflectioning} from "./at-rest-deflectioning.mjs"
import {showFoldedSquare} from "./at-rest-folded-square.mjs"
import {showAgar} from "./at-rest-agar.js"
import {showPreReference} from "./at-rest-pre-reference.mjs"
import {showPittoning} from "./at-rest-glass-return.mjs"
import {AtRestDocenting} from "./at-rest-docenting"
import {GalleryPlan} from "./at-rest-gallery"
import {AtRestDoorRegard} from "./at-rest-door-regard"
import {AtRestConjoint} from "./at-rest-conjoint"
import {AtRestRoomingFashion} from "./at-rest-rooming-fashion"
import {drawClosureScreen} from "./at-rest-en-furnishing.js"
import {EncompassingCards} from "./appliance-encompassing-cards"
import {foldedSquareCanvasPoint} from "./continuity-production.js"
import * as THREE from "three"
import {Line2} from "three/addons/lines/Line2.js"
import {LineGeometry} from "three/addons/lines/LineGeometry.js"
import {LineMaterial} from "three/addons/lines/LineMaterial.js"
import {attachmentPoints, clearsConnection, clearsFootprint, inscriptionBox, placeInscription, screenFootprint} from "./at-rest-inscriptioning"
import {NinthInscription} from "./at-rest-ninth-inscription"
import {discard, GlassRegarding, marker, stroke} from "./at-rest-architecture"
import {HarborRegarding} from "./at-rest-harbor"
import {CivicRegarding} from "./at-rest-civic"
import {RecursiveRegarding} from "./at-rest-recursive"
import {embodimentKeys} from "./at-rest-embodying.mjs"
import {TwoOriginsRegarding} from "./at-rest-two-origins"
import {BoundedFurnishing, changeGauge} from "./at-rest-bounded-furnishing"
import {fitmentTreadmillStep} from "./elementary_opening_fitment.js"
import {RibbonPreview} from "./at-rest-ribbon"
import {orbitOffset, orbitPanScale, pivotOrbit, rangeOrbit, wheelOrbitFactor} from "./at-rest-orbit"
import {purchasedPosition, takeSurfacePurchase} from "./at-rest-surface-purchase"
import {theatrePresentation} from "./at-rest-theatre"
import {AtRestTamping, RoundaboutRegarding} from "./at-rest-roundabout"
import {AtRestTablePlane} from "./at-rest-table-plane"
import {AtRestUndulation} from "./at-rest-undulation"
import {AtRestSounding} from "./at-rest-sounding"
import {bindLocalRegard} from "./at-rest-local-regard"
import {bindGroundwardLedge} from "./at-rest-groundward-ledge"
import {RuggingSteering} from "./at-rest-rugging-steering.js"
import {SeventhPivot} from "./at-rest-seventh-pivot.js"
import {bindGoldRingCalibration} from "./at-rest-gold-ring"
import {fountainGaugeGeometry} from "../../docs/architecture/inspectioning/one-working-machine/fountain-geometry.mjs"

const vector = values => new THREE.Vector3(...values)
const accent = 0xffcf89
const swirlOrigin = [275, 272]
const swirlVector = ([x, y]) => [x - swirlOrigin[0], y - swirlOrigin[1]]

function swirlStep(from, toward) {
  const [a, b] = swirlVector(from)
  const [c, d] = swirlVector(toward)
  return Math.atan2(a * d - b * c, a * c + b * d)
}

function swirlWraps(points) {
  const bearing = point => {
    const [x, y] = swirlVector(point)
    return Math.atan2(y, x)
  }
  let wraps = 0
  for (let i = 1; i < points.length; i++) {
    const from = points[i - 1], toward = points[i]
    const difference = bearing(toward) - bearing(from)
    wraps += Math.round((swirlStep(from, toward) - difference) / (2 * Math.PI))
  }
  return wraps
}

function nativeSwirlSamples(points) {
  if (points.length <= 96) return points

  // Keep the actual endpoints, extent and closest approach to the origin.
  // The native reader still checks the selected samples and their winding.
  const last = points.length - 1
  const indices = new Set(Array.from({length: 91}, (_, i) => Math.round(i * last / 90)))
  const extrema = [([x]) => x, ([x]) => -x, ([, y]) => y, ([, y]) => -y,
    point => Math.hypot(...swirlVector(point))]
  for (const measure of extrema) {
    let index = 0, value = measure(points[0])
    for (let i = 1; i <= last; i++) {
      const current = measure(points[i])
      if (current < value) {
        index = i
        value = current
      }
    }
    indices.add(index)
  }
  const samples = [...indices].sort((a, b) => a - b).map(index => points[index])
  return swirlWraps(samples) === swirlWraps(points) ? samples : null
}

const colors = {
  cob: 0xffbd72, here: 0x83dfd3, "working-seam": 0xffd7a3, "transverse-bar": 0x8eb9e9,
  "projectioning-cross": 0xd5bafd, "projectioning-crossing": 0x7e8ec8, table: 0x88d7bc,
  six: 0x567f98, eight: 0x465968, rail: 0x9aaede, "gallery-floor": 0x6da7a6,
  "projectioning-light": 0xeab88d, "regarding-eye": 0xaadfdc, "ninth-perch": 0x85c7ba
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
    if (shape.inscription) {
      const canvas = document.createElement("canvas")
      canvas.width = 768
      canvas.height = 334
      const ink = canvas.getContext("2d")
      ink.fillStyle = "#17323a"
      ink.fillRect(0, 0, canvas.width, canvas.height)
      ink.fillStyle = "#eef7ea"
      ink.textAlign = "center"
      ink.font = "600 70px system-ui"
      const [title, ...subtitle] = shape.inscription.split(" ")
      ink.fillText(title, canvas.width / 2, 143)
      ink.font = "500 43px system-ui"
      ink.fillText(subtitle.join(" "), canvas.width / 2, 224)
      const texture = new THREE.CanvasTexture(canvas)
      texture.colorSpace = THREE.SRGBColorSpace
      geometry.setAttribute("uv", new THREE.Float32BufferAttribute([0, 0, 1, 0, 1, 1, 0, 1], 2))
      const face = new THREE.Mesh(geometry,
        new THREE.MeshBasicMaterial({map: texture, polygonOffset: true, polygonOffsetFactor: -1, polygonOffsetUnits: -1}))
      return [face, line([...shape.points, shape.points[0]], color, width)]
    }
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
  group.visible = !thing.registration.elective
  scene.add(group)
  return group
}

const fieldOfView = 44
const relatedFootprints = {
  cob: ["projectioning-crossing"],
  gauge: ["seat-back"],
  pointingable: ["bodily-cob"],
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

function tableCameraAccount(registration, target) {
  const {aimed: {ray}, vertical, mount, chart} = registration
  const cut = ray.cut ? ` at ${ray.cut.parameter.toFixed(9)} EX-TENT` : ""
  const obstruction = ray.obstruction
    ? ` · opaque Monitor at ${ray.obstruction.distance.toFixed(9)} EX-TENT` : ""
  const returned = ray.return ? ` · Return ${formatValue(ray.return)}` : ""
  return `View ${chart} · invariant TABLE Camera at ${formatValue(mount.origin)} toward ${target} · ` +
    `${ray.state.replaceAll("_", " ")}${cut}${obstruction}${returned}. ` +
    `Structural downward ray ${vertical.state.replaceAll("_", " ")}. Physical installation held.`
}

function pocketOpticsAccount(side, optics, normal) {
  const ray = (office, reading) => {
    const receiver = reading.receiving
    const aperture = reading.aperture
    const cut = receiver ? ` · receiving t=${receiver.parameter.toFixed(9)}, signed ${receiver.signed.toFixed(9)}` : ""
    const monitor = aperture ? ` · aperture t=${aperture.parameter.toFixed(9)}` : " · parallel to aperture"
    return `${office} ${formatValue(reading.origin)}${cut}${monitor}`
  }
  return `View ${side} · target ${formatValue(optics.target)} · ordered face normal ${formatValue(normal)} · ` +
    `${ray("seated Eye", optics.eye)} · ${ray("aimed Light", optics.projection)}. ` +
    `Prepared Monitor through ${optics.monitorThrough ? "comparison" : "refused"}.`
}

function lightCameraContraryAccount(reading) {
  const measure = value => value.toFixed(9)
  const depth = reading.equal_depth ? "equal signed depth" : `depth difference ${measure(reading.depth_difference)} EX-TENT`
  const cameraDistance = reading.camera_distance === null ? "no plane cut" : `${measure(reading.camera_distance)} EX-TENT`
  return `Detached origin contrary · ${depth} · Light (${formatValue(reading.light_origin)}) → ${measure(reading.light_distance)} EX-TENT · ` +
    `TABLE Camera (${formatValue(reading.camera_origin)}) → ${cameraDistance} · separation ${measure(reading.origin_separation)} EX-TENT. ` +
    "Substituting the Camera for the Light is refused."
}

const openingRayLabels = {
  own: "Filed Door bearing",
  linear: "Linear HALF from the Seat",
  angular: "Angular HALF from the Seat",
  centered_ray: "From plan center to the same boundary mark",
  moved_origin: "Moved origin, same filed bearing",
  camera_door: "TABLE Camera to Door center",
  camera_shell: "TABLE Camera to EIGHT boundary mark",
  axis: "Horse Stanchion to TABLE axis"
}

function openingRayRead(row, trial) {
  return row.half?.[trial] ?? row.opening[trial]
}

function openingRayResult(read) {
  if (read.obstruction) return "meets the opaque Monitor before the target"
  if (!read.incidence) return "parallel to the opening plane"
  if (read.incidence.parameter <= 0) return "the opening plane is behind the origin"
  if (read.target && read.incidence.parameter > read.target_distance + 1e-9) return "reaches the chosen mark before the opening plane"
  return read.incidence.inside ? "hits the finite opening" : "misses the finite opening"
}

function openingRayAccount(row, trial, chart) {
  const read = openingRayRead(row, trial)
  const signed = read.charts[chart]
  const crossing = read.incidence
    ? `Plane cut ${formatValue(signed.point)} · t ${formatValue(read.incidence.parameter)} EX-TENT · UV ${formatValue(read.incidence.uv)} · signed incidence ${formatValue(read.incidence.signed)}. ` +
      `Jamb margin ${formatValue(read.jamb_margin)} EX-TENT · A Return ${formatValue(signed.returned)} · residual ${signed.residual.toExponential(3)} EX-TENT.`
    : "No finite plane cut."
  const target = read.target
    ? `Target ${formatValue(signed.target)} · ${formatValue(read.target_distance)} EX-TENT. ` +
      (read.obstruction ? `First Monitor cut at ${formatValue(read.obstruction.distance)} EX-TENT. ` : "")
    : ""
  return `${openingRayLabels[trial]} · ${openingRayResult(read)} · chart ${chart} from ${formatValue(signed.origin)} along ${formatValue(signed.direction)} · A azimuth ${formatValue(read.azimuth)}°. ${target}${crossing}`
}

function seatBackAccount(cap, chart, origin) {
  if (!cap) return `${origin} · Seat-back bounds clear on the selected finite segment.`
  const signed = cap.charts[chart]
  const cut = row => `${row.faces.map(face => `${face.label} (side ${face.side.toFixed(9)})`).join(" & ")} ` +
    `at ${row.distance.toFixed(9)} EX-TENT · point ${formatValue(row.point)} · A inverse ${formatValue(row.native_inverse)}.`
  return [
    `${origin} · Seat-back ${cap.state.replaceAll("_", " ")} · length in bounds ${cap.length.toFixed(9)} EX-TENT.`,
    ...signed.forward.map(cut),
    cap.clips_at_target ? "The selected endpoint clips the interval." : "",
    ...signed.reverse.map(row => "From the selected endpoint back · " + cut(row)),
    "Z− is the registered rear face. Its declared outward normal is −Z in A; the ordered face winding gives +Z.",
    "These are stock encounters. Optical behavior, fitted support and directed receiving remain held."
  ].filter(Boolean).join(" ")
}

const galleryLimits = {
  opaque_monitor: "The opaque Monitor stops the reliable ray before its comparison endpoint.",
  parallel: "The ray is parallel to the selected face.",
  behind: "The selected face is behind the virtual origin.",
  at_origin: "The virtual origin touches the selected face.",
  finite_hit: "The ray reaches the interior of the finite face.",
  edge: "The ray reaches the boundary of the finite face.",
  outside: "The ray meets the plane outside the finite face."
}

class Aperture {
  constructor(root, hook) {
    this.root = root
    this.conjoint = root.dataset.constitutionalSuccession === "true"
    this.hook = hook
    this.canvas = this.element("canvas")
    this.aperture = this.element("aperture")
    this.data = JSON.parse(this.element("scene-source").dataset.scene)
    this.things = new Map(this.data.things.map(thing => [thing.id, thing]))
    this.model = viewModel(this.data)
    this.abort = new AbortController()
    const scoop = this.element("scoop")
    if (scoop) mountScoop(scoop, this.abort.signal)
    this.listen(this.element("rooming-route-door"), "change", event => this.readRooming(event.target.value, event.target))
    for (const name of ["previous", "next", "opposite"]) {
      const button = this.element(`rooming-route-${name}`)
      this.listen(button, "click", () => this.readRooming(this.roomingRegard?.reading.route[name], button))
    }
    this.listen(this.element("rooming-route-withhold"), "click", () => {
      const regard = this.roomingRegard
      if (!regard) return
      this.restoreRoomingRay(false)
      regard.withheld = true
      regard.closure = null
      this.updateRoomingView()
    })
    this.listen(this.element("rooming-route-elect"), "click", () => {
      const regard = this.roomingRegard
      if (!regard?.reading.route.available.opening || this.native.phase !== "within" || this.native.token) return
      const door = regard.reading.room.id
      this.backToGallery()
      this.select(door, false, () => {
        if (this.selected !== door) return
        this.element("native-iii").querySelector('[data-native-iii="door"]:not([hidden])')?.focus({preventScroll: true})
      })
    })
    this.listen(this.element("rooming-pocketing"), "change", () => {
      if (this.roomingRegard?.virtual || this.roomingRegard?.inspectionRequest) this.inspectRoomingRay()
      else this.updateRoomingView()
    })
    this.listen(this.element("rooming-virtual-preview"), "click", () => this.inspectRoomingRay())
    this.listen(this.element("rooming-virtual-return"), "click", () => this.restoreRoomingRay())
    this.listen(this.element("rooming-closure-mode"), "change", () => this.renderNative())
    for (const [control, stage] of [["start", "from"], ["return", "toward"], ["cancel", null]]) {
      this.listen(this.element(`rooming-closure-${control}`), "click", () => {
        if (!this.roomingRegard) return
        this.roomingRegard.closure = stage
        this.renderNative()
        if (!stage) this.element("rooming-closure-start").focus({preventScroll: true})
      })
    }
    this.listen(this.element("rooming-ray"), "change", () => this.updateRoomingRay())
    this.listen(this.element("gallery-regard-chart"), "change", () => {
      this.renderNative()
      this.renderGalleryAgar()
      this.invalidate()
    })
    this.contacts = new Map()
    this.offsets = new Map()
    this.placements = new Map()
    this.retained = new Map()
    this.openRetained = new Set()
    this.rehearsal = {phase: "rest", step: 0}
    this.native = {phase: "rest"}
    const plan = this.element("gallery-plan")
    if (plan) this.galleryPlan = new GalleryPlan(this, plan)
    this.bindWobblingContact()
    const doorRegard = this.element("door-regard")
    if (doorRegard) this.doorRegard = new AtRestDoorRegard(this, doorRegard)
    this.gauge = {address: 12, pivot: 0, refusal: false, reciprocal: false, prospect: false}
    this.furnishingHistory = []
    this.furnishingSequence = 0
    this.anchorSamples = new Map()
    this.mode = "orbit"
    this.theatreMode = "machine"
    this.renderCount = 0
    this.ray = new THREE.Raycaster()
    this.ray.params.Line2 = {threshold: 4}
    const chooser = this.element("hit-choices")
    this.listen(chooser, "pointerdown", event => {
      this.overlapPress = event.target.closest("button[data-thing]")
    })
    this.listen(chooser, "pointercancel", () => { this.overlapPress = null })
    this.listen(root, "click", event => this.click(event))
    this.listen(this.canvas, "keydown", event => this.key(event))
    this.listen(this.element("architecture"), "keydown", event => {
      if (event.key !== "Escape") return
      if (this.roomingRegard || this.roomingRequest) {
        this.nativeAction("back-gallery")
        event.preventDefault()
      } else if (this.escapeFurnishing()) {
        event.preventDefault()
      }
    })
    this.bindEmbodying()
    for (const id of ["coming-aboard", "native-iii"]) this.element(id)?.addEventListener("toggle", event => {
      if (!event.currentTarget.open) this.cancelRehearsalGesture()
      if (id === "native-iii") this.renderInauguralPreparation()
    }, {signal: this.abort.signal})
    const localRegard = this.element("local-regard")
    if (localRegard) bindLocalRegard(localRegard, this.abort.signal)
    bindGoldRingCalibration(this.element("ring-calibration"), this.abort.signal)
    this.groundwardLedge = bindGroundwardLedge(this.element("groundward-ledge"), this.abort.signal)
    if (this.element("rugging") && this.element("regarding-wheel"))
      this.ruggingSteering = new RuggingSteering(this, this.element("rugging"), this.element("regarding-wheel"))
    if (this.element("seventh-pivot"))
      new SeventhPivot(this, this.element("seventh-pivot"), this.root.ownerDocument.getElementById("ninth-course-seventh-pivot"))
    this.listen(this.element("reopen-retained"), "click", () => this.toggleRetained())
    this.listen(this.element("out-bearing"), "click", () => this.toggleBearing(this.selected))
    this.listen(this.element("ninth-measure"), "click", () => this.inspectPerch())
    this.groundwardLocal = new GroundwardLocalFile(window, ({status, bound, available, supported, busy}) => {
      this.element("groundward-local").hidden = !available
      this.element("groundward-local-folder").disabled = !supported || busy
      this.element("groundward-local-file").disabled = !bound || busy
      this.element("groundward-local-clear").hidden = !bound
      this.element("groundward-local-status").textContent = status
    })
    this.listen(this.element("groundward-local-folder"), "click", () => this.groundwardLocal.choose())
    this.listen(this.element("groundward-local-file"), "click", () => this.groundwardLocal.check())
    this.listen(this.element("groundward-local-clear"), "click", () => this.groundwardLocal.clear())
    this.listen(this.element("groundward-open"), "click", () => this.readGroundward("open"))
    this.listen(this.element("rooming-agar-file"), "click", event => {
      const reading = this.roomingRegard?.reading
      if (!reading?.agar_holding) return
      const chart = this.element("gallery-regard-chart").value
      this.readGroundward("open", {agar: {
        opener: event.currentTarget,
        holding: {id: reading.agar_holding, label: "authorized Groundward Folder"},
        geometry: reading.agar[chart], water: reading.water[chart], rooming: reading.room.id
      }})
    })
    this.listen(this.element("groundward-return"), "click", () => this.cancelGroundward())
    this.listen(this.element("groundward-use"), "click", () => this.readGroundward("use-for-stringing"))
    if (this.element("groundward-filing")) {
      this.listen(this.element("groundward-appoint"), "click", () => this.readGroundward("appoint-pending"))
      this.listen(this.element("groundward-prepare"), "click", () => this.readGroundward("pocketing-preview"))
      this.listen(this.element("groundward-confirm"), "click", () => {
        this.readGroundward("pocketing-confirm", {id: this.groundward?.pocketing?.ticket})
      })
    }
    this.listen(this.element("groundward-entries"), "click", event => {
      const control = event.target.closest("button[data-resource]")
      if (control) this.readGroundward(control.dataset.resource, control.dataset)
    })
    this.listen(root, "keydown", event => {
      if (event.key === "Escape" && this.groundwardBrowse) {
        event.preventDefault()
        event.stopPropagation()
        this.cancelGroundward()
      }
    }, {capture: true})
    this.listen(this.element("saved-list"), "click", event => {
      const address = event.target.closest("button[data-reopen]")?.dataset.reopen
      if (!address) return
      this.element("things").open = false
      this.element("things").querySelector("summary").focus()
      this.sendPreference("at-rest-reopen", {address}, reply => this.acceptReply(reply))
    })
    if (this.conjoint) {
      const locality = this.element("signed-locality")
      this.localityFamilies = JSON.parse(locality.dataset.localities)
      this.listen(locality, "toggle", () => this.readLocality())
    }
    this.listen(this.element("on-ninth"), "click", () => this.toggleNinthInscription())
    if (this.element("ninth-draft")) this.mountNinthDraft()
    const docenting = this.element("docenting")
    if (docenting) this.docenting = new AtRestDocenting(this, docenting)
    const twoOrigins = this.element("two-origins")
    if (twoOrigins) this.twoOrigins = new TwoOriginsRegarding(this, twoOrigins)
    const roomingFashion = this.element("rooming-fashion")
    if (roomingFashion) this.roomingFashion = new AtRestRoomingFashion(this, roomingFashion)
    const basis = this.element("native-basis")
    if (basis) {
      const roundabout = this.element("roundabout")
      if (roundabout) this.roundabout = new RoundaboutRegarding(this, roundabout)
      this.listen(basis, "toggle", () => this.readNativeBasis())
      this.listen(basis, "click", event => {
        const motion = event.target.closest("button[data-helical]")?.dataset.helical
        if (motion) this.regardHelical(motion)
        const phase = event.target.closest("button[data-seat-phase]")?.dataset.seatPhase
        if (phase) this.readSeatPhase(phase)
        const horn = event.target.closest("button[data-ribbon-horn]")?.dataset.ribbonHorn
        if (horn) this.regardRibbonHorn(horn)
        const sample = event.target.closest("button[data-ribbon-sample]")?.dataset.ribbonSample
        if (sample !== undefined) this.showRibbonHorn(Number(sample))
      })
      this.listen(basis, "keydown", event => {
        if (event.key === "Escape" && this.hornRibbon && event.target.closest("#at-rest-horn-ribbon")) {
          event.preventDefault()
          this.regardRibbonHorn("return")
          this.element("horn-ribbon").querySelector("summary").focus()
          return
        }
        if (event.key !== "Escape" || this.helicalIndex === undefined) return
        event.preventDefault()
        this.regardHelical("return")
        basis.querySelector("summary").focus({preventScroll: true})
      })
    }

    this.listen(this.element("cob-bearing"), "click", () => this.toggleCobBearing())
    this.listen(this.element("ribbon"), "toggle", () => {
      if (!this.element("ribbon").open) this.closeRibbon()
    })
    this.listen(this.element("architecture"), "toggle", () => {
      if (!this.element("architecture").open) this.closeArchitecture()
    })
    this.listen(this.element("wall-panel"), "input", () => {
      this.restoreTargetView()
      this.element("chair-fields").hidden = !this.element("use-chair").checked
      if (!this.architecture?.wallTrial && !this.element("wall-result").textContent) return
      this.element("wall-result").textContent = ""
      if (this.architecture) {
        this.architecture.wallTrial = null
        this.architecture.draw()
        this.renderArchitecture()
      }
    })
    this.listen(this.element("gallery-draft"), "input", event => this.architectureAction("draft", event.target.value))
    this.listen(this.element("closure-letter"), "change", event =>
      this.requestOnOn("closure", {action: "letter", value: Number(event.target.value)}))
    for (const address of ["oag-from", "oag-toward"])
      this.listen(this.element(address), "change", () => this.readTableReference())
    const panel = this.element("current")
    for (const element of panel.querySelectorAll("[id]")) element.dataset.field = element.id.slice("at-rest-".length)
    this.signTemplate = panel.cloneNode(true)
    this.signTemplate.removeAttribute("id")
    for (const element of this.signTemplate.querySelectorAll("[id]")) element.removeAttribute("id")
    this.registerSign(panel)
    for (const control of this.element("comparison-tray").querySelectorAll("[data-gauge]")) {
      this.listen(control, "click", () => {
        this.changeComparison(control.dataset.gauge)
        this.fillComparison(panel)
        this.placeLabelsIfReady()
      })
    }
    const tablePlane = this.element("table-plane")
    if (tablePlane) this.tablePlane = new AtRestTablePlane(this, tablePlane)
    const tamping = this.element("tamping")
    if (tamping) this.tamping = new AtRestTamping(this, tamping)
    const conjoint = this.element("conjoint")
    if (conjoint) this.conjointRegard = new AtRestConjoint(this, conjoint)
    const offices = this.element("inherited-offices")
    if (offices) this.listen(offices, "toggle", () => {
      if (offices.open) this.readInheritedOffices(offices)
    })
    const undulation = this.element("undulation")
    if (undulation) this.undulation = new AtRestUndulation(this, undulation)
    this.sounding = new AtRestSounding(this.element("sounding"), this.abort.signal,
      changes => this.sendPreference("at-rest-sounding-preference", {changes}))
    const pulse = this.element("pulse")
    if (pulse) this.pulse = new OperatorClock(pulse, this.abort.signal)
    const score = this.element("score")
    if (score) this.score = new AtRestScore(score, this.sounding,
      (operation, data) => this.requestOnOn(operation, data), this.abort.signal, this.pulse, () => {
        if (this.architecture?.onOn) this.placeStanding()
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
    this.stageLight = key
    this.theatre = theatrePresentation(this.data.theatre, line)
    this.scene.add(this.theatre.group)
    const spec = this.data.ninth_inscription
    this.ninthInscription = new NinthInscription(this.things.get("ninth-perch").registration.perch,
      spec, this.things.get(spec.source))
    this.scene.add(this.ninthInscription.mesh)
    this.meshes = new Map(this.data.things.map(thing => [thing.id, addThing(this.scene, thing)]))
    this.opaqueParts = [...this.meshes.values()].flatMap(group =>
      group.children.filter(part => part.isMesh && !part.material.transparent))
    this.watchSize = new ResizeObserver(() => this.resize())
    this.watchSize.observe(this.canvas)
    this.listen(window, "blur", () => this.cancelOnOnDrag())
    this.watchSize.observe(this.element("current"))
    for (const type of ["pointerdown", "pointermove", "pointerup", "pointercancel", "lostpointercapture"]) {
      this.listen(this.aperture, type, event => this.pointer(event))
    }
    this.listen(this.canvas, "wheel", event => {
      if (event.ctrlKey) return
      event.preventDefault()
      if (this.onOnDrag) return
      this.moveRange(wheelOrbitFactor(event.deltaY))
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
    const params = restore && this.selected
      ? {restore: this.selected, source: this.things.get(this.selected).source} : {}
    if (restore) params.reset_groundward = true
    this.hook.pushEvent("at-rest-context", params, reply => {
      if (this.contextRequest !== request) return
      this.contextRequest = null
      this.acceptReply(reply, true)
      if (restore && reply.context) this.conjointRegard?.reconnect(reply.context)
    })
  }

  acceptReply({context, arrangements, refusal}, snapshot = false) {
    if (refusal) {
      this.element("pick-status").textContent = refusal
      return
    }
    if (arrangements && context?.geometry_revision === this.data.geometry_revision &&
        (snapshot || !this.context || (this.context.scope === context.scope &&
          this.context.generation <= context.generation))) {
      for (const [id, stored] of Object.entries(arrangements)) {
        if (id === "_sound") this.sounding.apply(stored)
        if (typeof stored?.source !== "string" || this.things.get(id)?.source !== stored.source) continue
        const state = this.offsets.get(id) ?? {}
        Object.assign(state, {known: true, preferred: stored.offset, width: stored.width,
          openPreference: stored.expanded ?? true, hidden: stored.hidden ?? false,
          retained: stored.retained === true, ninthAddress: stored.ninth_address})
        this.offsets.set(id, state)
      }
    }
    this.receiveContext(context, snapshot)
    this.updateSavedSigns()
    this.placeLabelsIfReady()
  }

  sendPreference(event, data, reply = result => {
    if (result.refusal) this.element("pick-status").textContent = result.refusal
  }) {
    if (!this.context) return
    this.hook.pushEvent(event, {...data, scope: this.context.scope,
      geometry_revision: this.context.geometry_revision, receiver_revision: this.context.receiver_revision}, reply)
  }

  readGroundward(action, {id, revision, agar} = {}) {
    const context = this.context
    const comparison = agar ?? this.groundwardAgar
    const holding = comparison?.holding ?? context?.selected?.groundward?.folder
    if (!holding || this.groundwardRequest || (action === "open") === Boolean(this.groundward)) return

    if (action === "open") {
      const view = this.model.view
      this.groundwardPrior = {...view, center: view.center.clone()}
      this.groundwardBrowse = crypto.randomUUID()
      this.groundwardAgar = comparison
    }
    const request = this.groundwardRequest = {}
    if (action === "file" || action === "folder") this.groundwardLocal.show(null)
    const panel = this.element("groundward")
    const status = this.element("groundward-status")
    panel.setAttribute("aria-busy", "true")
    this.sendPreference("at-rest-groundward", {
      action, id, revision, holding: holding.id, browse: this.groundwardBrowse,
      step: this.groundward?.step ?? null,
      office: comparison ? "agar" : null,
      rooming: comparison?.rooming,
      chart: comparison?.geometry.chart
    }, reply => {
      if (request !== this.groundwardRequest) return
      this.groundwardRequest = null
      panel.removeAttribute("aria-busy")
      if (reply.context) this.acceptReply({context: reply.context})
      if (reply.refusal) {
        if (!this.groundward) this.closeGroundward()
        else this.groundwardLocal.show(this.groundward)
        const output = panel.hidden ? this.element("pick-status") : status
        output.textContent = reply.refusal
        return
      }
      if (!reply.reading) {
        this.closeGroundward()
        return
      }
      this.groundward = reply.reading
      this.renderGroundward(holding)
      const pointer = this.element("groundward-pointer")
      if (pointer) {
        pointer.hidden = !reply.file_pointer
        pointer.textContent = reply.file_pointer?.text ?? ""
      }
      panel.hidden = false
      status.textContent = reply.filing_status || ""
      const opener = comparison?.opener ?? this.element("groundward-open")
      opener.setAttribute("aria-expanded", "true")
      this.element(reply.reading.file ? "groundward-title" : "groundward-folder").focus({preventScroll: true})
    })
  }

  cancelGroundward(notify = true) {
    const browse = this.groundwardBrowse
    if (!browse) return
    const comparison = this.groundwardAgar
    const holding = comparison?.holding.id ?? this.context?.selected?.groundward?.folder?.id
    this.closeGroundward()
    if (notify && holding) this.sendPreference("at-rest-groundward", {action: "cancel", browse, holding,
      office: comparison ? "agar" : null})
  }

  renderGroundward(holding) {
    const {folder, file} = this.groundward
    this.groundwardLocal.show(this.groundward)
    this.element("groundward-folder").textContent = folder.label
    this.element("groundward-origin").textContent = `FROM ${holding.label}`
    const opening = this.groundward.opening
    this.element("groundward-opening").textContent = opening ?
      `THE PUBLIC · ${opening.developed.toFixed(6)} u · ${opening.offices.join(" · ")} · mounted E held` : ""
    const entries = this.element("groundward-entries")
    entries.replaceChildren()
    const children = folder.children.filter(child =>
      ["folder", "text", "structured", "record"].includes(child.kind))
    const parent = folder.parent ? [{id: folder.parent, kind: "folder", label: "Parent Folder"}] : []
    for (const child of [...parent, ...children]) {
      const item = document.createElement("li")
      const button = document.createElement("button")
      button.type = "button"
      button.textContent = child.label
      button.dataset.id = child.id
      button.dataset.resource = child.kind === "folder" ? "folder" : "file"
      if (child.revision) button.dataset.revision = child.revision
      if (child.kind !== "folder") button.setAttribute("aria-pressed", String(file?.id === child.id))
      item.append(button)
      entries.append(item)
    }
    this.element("groundward-file").hidden = !file
    this.element("groundward-title").textContent = file?.label ?? ""
    this.element("groundward-source").textContent = file
      ? `Originating File · ${file.scope} · ${file.source} · ${file.revision}` : ""
    this.element("groundward-preview").textContent = file
      ? (typeof file.preview === "string" ? file.preview : JSON.stringify(file.preview, null, 2)) : ""
    const trace = this.groundward.agar_trace
    const agar = this.element("groundward-agar")
    agar.hidden = !trace
    if (trace) {
      this.element("groundward-agar-trace").textContent = [
        `Groundward EN-STANDING-MENTING Folder File · ${this.groundward.folder.label}`,
        `Grounding EN-Standing-Menting Folder registration · ${trace.grounding_folder ?? "NIL"}`,
        `File File ${trace.file.id} · source ${trace.file.source} · revision ${trace.file.revision}`,
        `Holding revision ${trace.holding_revision} · owner scope ${trace.owner_scope ?? "NIL"} · TERM ${trace.term ?? "NIL"} · TURN ${trace.turn}`,
        `${trace.handler} → ${trace.target}`,
        "File-to-angle registration NIL. Unfold to regard the prepared opening and detached XT/YT trial."
      ].join("\n")
      const glass = this.element("groundward-agar-glass")
      glass.open = false
      const pittoning = this.element("groundward-pittoning")
      pittoning.open = false
      showPittoning(pittoning.querySelector("[data-pittoning-content]"), this.groundward.pittoning)
      showPreReference(this.element("groundward-pre-reference"), this.groundward.pre_reference)
      showWaterAgar(glass.querySelector("[data-water-agar]"), this.groundwardAgar.water, trace)
      showAgar(glass.querySelector("[data-agar-view]"), this.groundwardAgar.geometry)
    }
    const panel = this.element("groundward")
    panel.querySelector("[data-bind-gallery-file]")?.remove()
    if (file && this.groundwardAgar?.bind) {
      const bind = document.createElement("button")
      bind.type = "button"
      bind.dataset.bindGalleryFile = ""
      bind.textContent = "Use this exact File for ONE"
      bind.onclick = () => this.groundwardAgar.bind(result => {
        if (result?.placement) this.cancelGroundward()
        else this.element("groundward-status").textContent =
          result?.refusal || "Recover the current Gallery framing."
      })
      this.element("groundward-use").before(bind)
    }
    this.element("groundward-use").hidden = !file || Boolean(this.groundwardAgar) || !this.context?.native_iii.receipt
    const filing = this.element("groundward-filing")
    if (filing) {
      filing.hidden = !file || Boolean(this.groundwardAgar) || !this.context?.native_iii.receipt
      this.element("groundward-confirm").hidden = !this.groundward.pocketing
    }
  }

  closeGroundward(restore = true) {
    const prior = this.groundwardPrior
    const opener = this.groundwardAgar?.opener ?? this.element("groundward-open")
    this.groundwardAgar = null
    this.element("groundward").querySelector("[data-bind-gallery-file]")?.remove()
    this.groundwardLocal.show(null)
    this.groundwardRequest = this.groundward = this.groundwardPrior = this.groundwardBrowse = null
    const panel = this.element("groundward")
    panel.hidden = true
    panel.removeAttribute("aria-busy")
    this.element("groundward-entries").replaceChildren()
    this.element("groundward-source").textContent = ""
    this.element("groundward-preview").textContent = ""
    this.element("groundward-title").textContent = ""
    this.element("groundward-origin").textContent = ""
    this.element("groundward-opening").textContent = ""
    this.element("groundward-folder").textContent = "Groundward Folder"
    this.element("groundward-status").textContent = ""
    clearWaterAgar(this.element("groundward-agar-glass").querySelector("[data-water-agar]"))
    this.element("groundward-agar").hidden = true
    this.element("groundward-agar-glass").open = false
    opener.setAttribute("aria-expanded", "false")
    if (restore && prior) {
      this.cancelInput()
      this.model.view = prior
      this.invalidate()
      opener.focus({preventScroll: true})
    }
  }

  saveSign(address, changes) {
    this.sendPreference("at-rest-arrange", {address, changes})
  }

  field(panel, name) { return panel.querySelector(`[data-field="${name}"]`) }

  registerSign(panel) {
    this.listen(this.field(panel, "thing"), "click", () => this.select(panel.dataset.source, true))
    this.listen(this.field(panel, "details-toggle"), "click", event => {
      event.preventDefault()
      const id = panel.dataset.source
      const open = !this.field(panel, "readback-details").open
      this.offsets.get(id).openPreference = open
      this.saveSign(id, {expanded: open})
      this.placeLabelsIfReady()
    })
    const grip = this.field(panel, "move-inscription")
    for (const type of ["pointerdown", "pointermove", "pointerup", "pointercancel", "lostpointercapture"]) {
      this.listen(grip, type, event => this.moveInscription(event, panel.dataset.source))
    }
    this.listen(grip, "keydown", event => this.keyInscription(event, panel.dataset.source))
    this.listen(panel, "click", event => {
      const control = event.target.closest("button[data-sign-width],button[data-sign-hide],button[data-sign-retain]")
      if (!control) return
      const id = panel.dataset.source
      const state = this.offsets.get(id)
      if (control.hasAttribute("data-sign-hide")) {
        state.hidden = true
        this.saveSign(id, {hidden: true})
      } else if (control.hasAttribute("data-sign-retain")) {
        state.retained = !state.retained
        if (state.retained) this.openRetained.add(id)
        else this.openRetained.delete(id)
        this.saveSign(id, {retained: state.retained})
      } else {
        state.width = Math.min(400, Math.max(160, (state.width ?? 216) + Number(control.dataset.signWidth)))
        this.saveSign(id, {width: state.width})
      }
      this.updateSavedSigns()
      this.placeLabelsIfReady()
    })
    this.listen(this.field(panel, "follow"), "click", event =>
      this.sendPreference("at-rest-follow", {address: event.currentTarget.dataset.toward},
        reply => this.acceptReply(reply)))
    this.listen(this.field(panel, "coupon"), "click", () => this.inspectCoupon(panel))
  }

  updateSavedSigns() {
    const list = this.element("saved-list")
    const retained = []
    for (const [address, state] of this.offsets) {
      if (!state.known) continue
      let button = list.querySelector(`[data-reopen="${CSS.escape(address)}"]`)
      if (!button) {
        button = document.createElement("button")
        button.type = "button"
        button.dataset.reopen = address
        list.append(button)
      }
      button.textContent = `${state.hidden ? "Reveal" : "Reopen"} ${this.things.get(address).label}`
      if (state.retained && !state.hidden) retained.push(address)
    }
    const control = this.element("reopen-retained")
    control.hidden = retained.length === 0
    const opened = retained.length > 0 && retained.every(id => this.openRetained.has(id))
    control.setAttribute("aria-pressed", String(opened))
    control.textContent = opened ? "Close retained signs" : "Show retained signs"
  }

  toggleRetained() {
    const close = this.element("reopen-retained").getAttribute("aria-pressed") === "true"
    this.openRetained.clear()
    if (!close) {
      for (const [id, state] of this.offsets) {
        if (state.retained && !state.hidden) this.openRetained.add(id)
      }
    }
    this.updateSavedSigns()
    this.placeLabelsIfReady()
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
      const restoring = this.furnishing || this.furnishingRequest
      this.closeGroundward(false)
      this.closeArchitecture(false)
      this.closeRibbon(false)
      this.cancelInput()
      this.restoreBearing()
      if (restoring) {
        const status = this.element("architecture-status")
        status.hidden = false
        status.textContent = "The source Standing changed. Open the current Reading to continue."
      }
    }
    this.pulse?.observe(current, packet)
    if (current) this.score?.stop()
    if (current !== packet) {
      if (this.architecture?.focus === "embodying") {
        this.resetEmbodying()
        this.architecture.draw()
        this.renderArchitecture()
      }
      this.parkedGallery = null
      this.element("bearing")?.replaceChildren()
      this.element("detent")?.replaceChildren()
    }
    this.context = packet
    this.sounding.receiveScope(packet.scope)
    this.aperture.dataset.contextGeneration = String(packet.generation)
    this.aperture.dataset.receiverRevision = JSON.stringify(packet.receiver_revision)
    this.selected = packet.selected?.id
    this.tablePlane?.synchronize(this.selected)
    this.undulation?.synchronize(this.selected)
    this.tamping?.synchronize(this.selected)
    this.conjointRegard?.synchronize(packet)
    this.roomingFashion?.sync(packet)
    const offices = this.element("inherited-offices")
    if (offices) {
      offices.open = false
      offices.hidden = !["seat","seat-cushion","mixing-down-under","table","working-seam","ninth-perch",
        "gallery-floor","groundward-cylinder","transverse-bar","pointingable"].includes(this.selected) &&
        !this.selected?.startsWith("ROOMING/")
    }
    const basis = this.element("native-basis")
    if (basis) {
      this.roundabout?.release()
      this.nativeBasisRequest = null
      this.nativeBasisA = null
      this.clearHelical()
      basis.open = false
      basis.hidden = !["bodily-cob", "seat", "working-seam", "transverse-bar", "ninth-perch"].includes(this.selected)
    }
    this.twoOrigins?.refresh()
    if (this.conjoint) {
      const locality = this.element("signed-locality")
      locality.open = false
      locality.hidden = !this.localityFamilies[this.selected]
      this.localityRead = null
    }
    this.native = packet.native_iii
    this.renderNative()
    this.docenting?.render()
    const ribbonPrepare = this.element("ribbon").querySelector('[data-ribbon="prepare"]')
    ribbonPrepare.disabled = !packet.ribbon_available || Boolean(this.ribbonPreview)
    if (!this.ribbonPreview) this.element("ribbon-status").textContent = packet.ribbon_available
      ? "Prepare the T from the signed center of Pocketing 1."
      : "Confirm ROOMING 1 · Pocketing 1 at its center and recover the empty TURN 0."
    const flatAddress = this.data.ninth_inscription.source
    if (this.selected !== flatAddress && this.ninthInscription?.mesh.visible && !this.ninthDraftPrior)
      this.closeNinthInscription()
    this.element("on-ninth").hidden = this.selected !== flatAddress
    this.element("cob-bearing").hidden = this.selected !== "pointingable" && this.selected !== "bodily-cob"
    this.element("cob-bearing").textContent = "Take up COB’s Regarding"
    const elected = this.things.get(this.selected)?.registration
    const bearingControl = this.element("out-bearing")
    bearingControl.hidden = !elected?.out_bearing && !elected?.perch
    this.element("ninth-measure").hidden = !elected?.perch
    this.element("groundward-open").hidden = !packet.selected?.groundward?.folder
    this.element("ninth-report").hidden = true
    if (!this.bearingView) bearingControl.textContent = elected?.perch ? "Regard Flat from seated HERE" : "45° OUT Bearing"
    if (this.selected) {
      this.aperture.dataset.selected = this.selected
      this.renderReadback(packet.selected)
    } else delete this.aperture.dataset.selected
    if (this.meshes && this.aperture.dataset.renderer === "three") {
      this.element("center").disabled = !this.selected
      this.element("isolate").disabled = !this.selected
      this.updateSelection()
    }
  }

  cancelInput() {
    this.cancelRibbonPurchase()
    this.cancelNinthDrag()
    this.cancelOnOnDrag()
    this.cancelRehearsalGesture()
    this.cancelRestepGesture()
    this.cancelDoorGesture()
    this.cancelInscription()
    const ids = [...this.contacts.keys()]
    for (const contact of this.contacts.values()) clearTimeout(contact.disclosure)
    this.contacts.clear()
    for (const id of ids) {
      if (this.aperture.hasPointerCapture(id)) this.aperture.releasePointerCapture(id)
    }
    this.overlapPress = null
    this.element("hit-choices").hidden = true
  }

  updateDisclosure() {
    const mode = this.root.dataset.disclosure
    if (mode === this.disclosure) return
    this.disclosure = mode
    this.hover(null)
    const state = this.offsets.get(this.selected)
    if (state) state.openPreference = mode === "all"
    this.placeLabelsIfReady()
  }

  listen(target, name, handler, options = {}) {
    target.addEventListener(name, handler, {...options, signal: this.abort.signal})
  }

  fallback() {
    this.roundabout?.release()
    this.closeArchitecture()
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
    const {center, zoom} = this.model.view
    this.camera.position.set(...orbitOffset(this.model.view)).add(center)
    this.camera.lookAt(center)
    this.camera.zoom = zoom
    this.camera.updateMatrixWorld()
    this.camera.updateProjectionMatrix()
    if (this.architecture?.updateEye) {
      this.architecture.updateEye(this.camera.position.toArray())
      this.renderArchitecture(false)
    }
    this.conjointRegard?.updateZeroRegarding()
    const trial = this.architecture?.wallTrial
    if (trial) {
      const point = vector(trial.ray?.target ?? trial.target).project(this.camera)
      const where = Math.abs(point.z)>1?"outside camera depth":
        [point.x>1?"right":point.x< -1?"left":"",point.y>1?"above":point.y< -1?"below":""].filter(Boolean).join(" ")
      const label = this.element("wall-locator")
      const status = where?"Target off frame · "+where:"Target in frame · clearance unverified"
      if (label.textContent!==status) label.textContent=status
    }
    this.renderer.render(this.scene, this.camera)
    if (this.roomingRegard) this.renderRoomingDepth()
    this.renderCrossBearing()
    this.readStoryScreen?.()
    this.placeLabels()
    this.aperture.dataset.renderer = "three"
    const view = snapshot(this.model, this.camera)
    this.aperture.dataset.view = JSON.stringify(view)
    this.roundabout?.readCamera(view, this.camera)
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
    this.place(this.element("cob"), selected?.id === "bodily-cob" ? null : this.things.get("bodily-cob"))
    this.place(this.element("here"), selected?.id === "here" ? null : this.things.get("here"))
    this.place(hint, hovered && ![this.selected, "bodily-cob", "here"].includes(hovered.id) ? hovered : null)
    const directed = selected?.registration.from ? selected : null
    this.place(this.element("directed-from"), directed, directed?.registration.from)
    this.place(this.element("directed-toward"), directed, directed?.registration.toward)
    this.placeStanding()
    this.conjointRegard?.placeInscriptionLabels()
  }

  placeStanding() {
    const architecture = this.architecture
    const origin = this.element("standing-origin")
    const near = this.element("standing-near")
    const far = this.element("standing-far")
    const seated = architecture?.section === "diorama" && architecture.seat
    const seat = seated && (architecture.seatReading ?? architecture.source.seat_back)
    const onOn = architecture?.section === "on-on" && architecture.source.on_on
    const markers = this.furnishing?.marks() ?? []
    const word = this.score?.field("word").textContent
    if (!this.furnishing && onOn && architecture.onOn && word && !architecture.closure)
      markers.push([architecture.onOn.grip, word])
    let gaugeVisibility = ""
    for (let i = 0; i < 2; i++) {
      const label = this.element(`furnishing-mark-${i + 1}`)
      label.hidden = !markers[i]
      if (markers[i]) {
        label.textContent = markers[i][1]
        label.style.whiteSpace = "normal"
        label.style.maxInlineSize = "min(36ch, 65%)"
        label.style.overflowWrap = "anywhere"
        const visibility = this.standingMark(markers[i][0], label)
        if (i === 0 && this.furnishing?.gauge && visibility !== "visible") gaugeVisibility = ` · Gauge ${visibility}`
      }
    }
    if (!seat && !onOn && !this.furnishing) {
      origin.hidden = near.hidden = far.hidden = true
      return
    }

    const status = this.standingMark((this.furnishing?.source || seat || onOn).from_here)
    origin.hidden = false
    let offset = ""
    if (seat && !this.furnishing) {
      this.standingMark(seat.here_here, near)
      const regard = this.standingMark(seat.over_across, far)
      if (regard !== "visible") offset = ` · OVER ACROSS ${regard}`
    } else near.hidden = far.hidden = true
    origin.textContent = `FROM HERE · ${status}${offset}${gaugeVisibility}`
  }

  standingMark(point, label) {
    const world = vector(point)
    const projected = world.clone().project(this.camera)
    const within = Math.max(Math.abs(projected.x), Math.abs(projected.y), Math.abs(projected.z)) < .98
    let status = "outside the aperture"
    if (within) {
      const distance = world.distanceTo(this.camera.position)
      // Screen-space lines need a camera even before the first pointer pick.
      this.ray.setFromCamera(projected, this.camera)
      const solid = this.opaqueParts.filter(part => part.parent.visible)
      const occluded = this.ray.intersectObjects(solid, false).some(hit => hit.distance < distance - .01)
      status = occluded ? "occluded" : "visible"
    }
    if (label) {
      label.hidden = status !== "visible"
      label.style.left = `${50 + projected.x * 50}%`
      label.style.top = `${50 - projected.y * 50}%`
    }
    return status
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
    const active = this.context?.selected
    const primary = this.element("current")
    const fallback = this.aperture.dataset.renderer === "fallback"
    this.placement = null
    this.placements.clear()
    this.protectedFootprint = []
    const entries = []
    if (active?.id === this.selected && active) entries.push([active.id, primary])
    else primary.hidden = true
    for (const [id, state] of this.offsets) {
      const existing = this.retained.get(id)
      if (!state.retained || !this.openRetained.has(id) || state.hidden || fallback || id === active?.id) {
        if (existing) existing.hidden = true
        continue
      }
      const panel = existing ?? this.makeRetained(id)
      entries.push([id, panel])
    }
    if (fallback && active) {
      primary.hidden = Boolean(this.offsets.get(active.id)?.hidden)
      this.field(primary, "readback-details").open = this.offsets.get(active.id)?.openPreference ?? true
      this.field(primary, "move-inscription").hidden = true
      primary.style.removeProperty("--at-rest-context-x")
      primary.style.removeProperty("--at-rest-context-y")
      primary.toggleAttribute("data-active", true)
      this.field(primary, "connection").hidden = true
      return
    }
    if (!this.camera) return
    const viewport = this.canvas.getBoundingClientRect()
    const obstacles = [this.element("things").querySelector("summary"), this.element("caption")]
      .map(control => screenBox(control.getBoundingClientRect(), viewport))
    const protectedIds = new Set(entries.filter(([id]) => !this.offsets.get(id)?.hidden)
      .flatMap(([id]) => [id, ...(relatedFootprints[id] ?? [])]))
    const footprints = new Map([...protectedIds].filter(id => this.meshes.get(id)?.visible)
      .map(id => [id, screenFootprint([this.things.get(id)], this.camera, viewport)]))
    const cageCenters = this.conjointRegard?.cageCenters() ?? []
    const cageTargets = screenFootprint([{shapes: cageCenters.map(point =>
      ({kind: "line", points: [point, point]}))}], this.camera, viewport)
    this.protectedFootprint = [...footprints.values()].flat().concat(cageTargets)
    if (this.theatreMode === "machine" && this.comparisonPaths?.length)
      this.protectedFootprint.push(...screenFootprint([{shapes: this.comparisonPaths}], this.camera, viewport))
    for (const [id, panel] of entries) {
      panel.toggleAttribute("data-active", id === active?.id)
      const placement = this.placeSign(this.things.get(id), panel, viewport, obstacles, footprints.get(id),
        cageTargets.length > 0)
      if (placement) {
        this.placements.set(id, placement)
        placement.obstacle = screenBox(panel.getBoundingClientRect(), viewport)
        obstacles.push(placement.obstacle)
        if (id === active?.id) this.placement = placement
      }
    }
    if (this.placement) {
      const otherSources = [...footprints].filter(([id]) => id !== active.id).flatMap(([, parts]) => parts)
      this.lightConnection(primary, this.things.get(active.id), this.placement,
        [...otherSources, ...obstacles.filter(p => p !== this.placement.obstacle)])
    }
    const status = this.element("placement-status")
    const reading = this.element("placement-reading")
    reading.hidden = !active || Boolean(this.placement)
    if (!reading.hidden) {
      const thing = this.things.get(active.id)
      const hidden = this.offsets.get(active.id)?.hidden
      const notice = hidden ? `${thing.label} · sign hidden.` :
        `${thing.label} has no clear visible attachment in this view.`
      if (status.textContent !== notice) status.textContent = notice
      this.element("placement-office").textContent = thing.standing
      this.element("placement-source").textContent = thing.source
    }
  }

  makeRetained(id) {
    const panel = this.signTemplate.cloneNode(true)
    this.registerSign(panel)
    this.fillSign(this.things.get(id), panel)
    this.retained.set(id, panel)
    this.element("retained").append(panel)
    return panel
  }

  placeSign(thing, readback, viewport, obstacles, subject, temporaryPlacement) {
    const details = this.field(readback, "readback-details")
    const state = this.offsets.get(thing.id) ?? {}
    this.field(readback, "move-inscription").hidden = false
    this.field(readback, "connection").hidden = true
    const retain = readback.querySelector("[data-sign-retain]")
    retain.setAttribute("aria-pressed", String(Boolean(state.retained)))
    retain.textContent = state.retained ? "Release" : "Retain"
    const attachment = !state.hidden && this.attachment(thing, state.point)
    if (!attachment) {
      this.hideReadback(readback)
      return null
    }
    const {projected, point} = attachment
    const anchor = [(1 + projected.x) * viewport.width / 2, (1 - projected.y) * viewport.height / 2]
    const footprint = [...this.protectedFootprint, ...obstacles]
    readback.hidden = false
    readback.style.setProperty("--at-rest-preferred-width", `${state.width ?? 216}px`)
    const find = () => placeInscription(anchor, readback.getBoundingClientRect(), viewport, footprint,
      state.preferred, details.open ? state.expanded : state.compact, subject)

    details.open = state.openPreference ?? true
    readback.style.removeProperty("--at-rest-detail-limit")
    let box = find()
    if (!box && details.open) {
      readback.style.setProperty("--at-rest-detail-limit", `${Math.max(48, viewport.height * 0.28)}px`)
      box = find()
    }
    if (!box && details.open) {
      readback.style.setProperty("--at-rest-preferred-width", `${Math.min(state.width ?? 216, 178)}px`)
      box = find()
    }
    if (!box && details.open) {
      details.open = false
      readback.style.setProperty("--at-rest-preferred-width", `${state.width ?? 216}px`)
      box = find()
    }
    if (!box) {
      this.hideReadback(readback)
      return null
    }

    const {left, top, offset} = box
    if (!temporaryPlacement) {
      state[details.open ? "expanded" : "compact"] = offset
      state.point = point
      this.offsets.set(thing.id, state)
    }
    readback.style.setProperty("--at-rest-context-x", `${left}px`)
    readback.style.setProperty("--at-rest-context-y", `${top}px`)
    return {anchor, point, viewport, footprint, box}
  }

  lightConnection(panel, thing, {anchor, point, box, viewport}, obstacles) {
    const connection = this.field(panel, "connection")
    const {left, top, width, height} = box
    const visible = candidate => {
      const projected = this.project(thing, candidate)
      if (!projected || !this.visibleAttachment(thing, candidate, projected)) return null
      return [(1 + projected.x) * viewport.width / 2, (1 - projected.y) * viewport.height / 2]
    }
    for (const candidate of [point, ...this.sampleAttachments(thing)]) {
      const target = candidate === point ? anchor : visible(candidate)
      if (!target) continue
      const dx = target[0] - left - width / 2
      const dy = target[1] - top - height / 2
      const edge = Math.min(Math.abs(width / (2 * dx)), Math.abs(height / (2 * dy)), 1)
      const x = width / 2 + dx * edge
      const y = height / 2 + dy * edge
      if (!clearsConnection([left + x, top + y], target, obstacles)) continue
      Object.assign(connection.style, {left: `${x}px`, top: `${y}px`,
        width: `${Math.hypot(dx, dy) * (1 - edge)}px`,
        transform: `rotate(${Math.atan2(dy, dx)}rad)`})
      connection.dataset.source = thing.id
      connection.dataset.anchor = JSON.stringify(candidate)
      connection.hidden = false
      return
    }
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
    for (const point of this.sampleAttachments(thing)) {
      const visible = test(point)
      if (visible) return visible
    }
    return null
  }

  sampleAttachments(thing) {
    if (!this.anchorSamples.has(thing.id)) this.anchorSamples.set(thing.id, attachmentPoints(thing))
    return this.anchorSamples.get(thing.id)
  }

  visibleAttachment(thing, point, projected) {
    if (thing.registration.normal &&
        vector(thing.registration.normal).dot(this.camera.position.clone().sub(vector(point))) <= 0) return false
    this.ray.setFromCamera(projected, this.camera)
    const depth = vector(point).sub(this.ray.ray.origin).dot(this.ray.ray.direction)
    return !this.ray.intersectObjects(this.opaqueParts, false).some(hit =>
      hit.object.parent.visible && hit.object.userData.id !== thing.id && hit.distance < depth - 0.001)
  }

  preferInscription(address, offset) {
    const {anchor, box, viewport, footprint} = this.placements.get(address)
    if (!inscriptionBox(offset, anchor, box, viewport, footprint)) return
    this.offsets.get(address).preferred = offset
    this.placeLabels()
  }

  moveInscription(event, address) {
    const grip = event.currentTarget
    const placement = this.placements.get(address)
    if (event.type === "pointerdown") {
      if (event.button !== 0 || !placement || this.inscriptionDrag) return
      const state = this.offsets.get(address)
      this.inscriptionDrag = {id: event.pointerId, address, grip, state, previous: {...state},
        start: [event.clientX, event.clientY], offset: placement.box.offset}
      grip.setPointerCapture(event.pointerId)
      return
    }
    const drag = this.inscriptionDrag
    if (drag?.id !== event.pointerId || drag.address !== address) return
    if (event.type === "pointerup") {
      this.inscriptionDrag = null
      if (drag.state.preferred !== drag.previous.preferred)
        this.saveSign(address, {offset: drag.state.preferred})
    } else if (event.type === "pointermove" && placement) {
      this.preferInscription(address, [drag.offset[0] + event.clientX - drag.start[0],
        drag.offset[1] + event.clientY - drag.start[1]])
    } else this.cancelInscription()
  }

  cancelInscription() {
    const drag = this.inscriptionDrag
    if (!drag) return
    this.inscriptionDrag = null
    Object.assign(drag.state, drag.previous, {preferred: drag.previous.preferred})
    const grip = drag.grip
    if (grip.hasPointerCapture(drag.id)) grip.releasePointerCapture(drag.id)
    this.invalidate()
  }

  keyInscription(event, address) {
    const placement = this.placements.get(address)
    if (!placement) return
    const state = this.offsets.get(address)
    const steps = {ArrowLeft: [-12, 0], ArrowRight: [12, 0], ArrowUp: [0, -12], ArrowDown: [0, 12]}
    if (event.key === "Home") {
      Object.assign(state, {preferred: null, compact: null, expanded: null})
      this.saveSign(address, {offset: null})
      this.placeLabels()
    } else if (steps[event.key]) {
      const before = state.preferred
      this.preferInscription(address, placement.box.offset.map((value, i) => value + steps[event.key][i]))
      if (before !== state.preferred) this.saveSign(address, {offset: state.preferred})
    } else return
    event.preventDefault()
  }

  click(event) {
    const choice = event.target.closest("button[data-thing]")
    const view = event.target.closest("button[data-view]")
    const rehearsal = event.target.closest("button[data-rehearsal]")
    const native = event.target.closest("button[data-native-iii]")
    const door = event.target.closest("button[data-native-door]")
    const theatre = event.target.closest("button[data-theatre]")
    const ribbon = event.target.closest("button[data-ribbon]")
    const architecture = event.target.closest("button[data-architecture]")
    if (architecture)
      this.architectureAction(architecture.dataset.architecture, architecture.dataset.value, undefined, event)
    const station = event.target.closest("button[data-station-regard]")
    if (station) {
      const value = Number(station.dataset.stationRegard)
      this.fiveStation = Math.abs(value) === 1 ? (this.fiveStation ?? 24) + value : value
      this.renderFiveStations(this.native.bar?.wobbling?.five_stations, this.native.bar_cross)
      this.syncGroundwardLedge(this.native.bar, this.native.bar_cross)
    }
    if (event.target.closest("button[data-open-groundward-ledge]") && this.native.bar_cross && this.native.bar_available) {
      const ledge = this.element("groundward-ledge")
      this.element("native-iii").open = true
      ledge.open = true
      ledge.querySelector("summary").focus()
      ledge.scrollIntoView({block:"nearest"})
    }
    if (ribbon) this.ribbonAction(ribbon.dataset.ribbon)
    if (theatre) this.showTheatre(theatre.dataset.theatre)
    if (native?.dataset.nativeIii === "touch") {
      const input = event.detail === 0 ? "Keyboard or assistive activation" :
        event.pointerType === "touch" ? "Touch control" : "Pointer control"
      this.nativeAction("touch", {}, {input})
    } else if (native?.dataset.nativeIii === "bar-fold") {
      this.nativeAction("bar-fold", {sense:Number(native.dataset.foldSense)})
    } else if (native) this.nativeAction(native.dataset.nativeIii)
    const understage = event.target.closest("button[data-understage]")
    if (understage) this.understageAction(understage.dataset.understage)
    if (door) {
      const id = door.dataset.nativeDoor
      if (!this.conjoint) this.select(id)
      else if (["within", "rooming"].includes(this.native.phase) &&
          !this.rehearsalContact && id !== this.nativeDoorRequest && id !== this.selected) {
        this.nativeDoorRequest = id
        this.select(id, false, () => {
          if (this.nativeDoorRequest === id) this.nativeDoorRequest = null
          if (this.selected === id) door.focus({preventScroll: true})
        })
      }
    }
    if (rehearsal) {
      const action = rehearsal.dataset.rehearsal
      const samples = action === "swirl" ? Array.from({length: 25}, (_, i) => {
        const angle = Math.PI * i / 14
        return [275 + 100 * Math.cos(angle), 272 + 100 * Math.sin(angle)]
      }) : undefined
      this.rehearse(action, {door: rehearsal.dataset.door, address: action === "lock" ? [0, 0] : undefined, samples})
    }
    if (choice) {
      const fromList = choice.closest("#at-rest-thing-list")
      const fromOverlap = choice.closest("#at-rest-hit-choices")
      // A touch that opened the menu may dispatch its compatibility click
      // onto a new button. Require a fresh press on the offered choice.
      if (fromOverlap && event.detail > 0 && this.overlapPress !== choice) return
      this.overlapPress = null
      if (event.detail > 0 && !fromList && !fromOverlap && this.aperture.dataset.renderer === "three") return
      if (fromList) this.element("things").open = false
      this.select(choice.dataset.thing)
      if (fromList) this.element("things").querySelector("summary").focus()
      if (fromOverlap) this.canvas.focus({preventScroll: true})
    }
    if (view) this.act(view.dataset.view)
  }

  select(id, fromSign = false, onReply) {
    if (!this.things.has(id)) return
    if (this.ninthNavigation) this.finishNinthView()
    if (this.roomingRegard && id !== this.selected) {
      this.element("native-status").textContent = "Return to the Gallery before electing another Door."
      return
    }
    this.roundabout?.release()
    this.closeArchitecture(false)
    if (this.theatreMode !== "machine") this.showTheatre("machine")
    this.element("pick-status").textContent = ""
    this.element("hit-choices").hidden = true
    this.hook.pushEvent("at-rest-regard", {address: id}, reply => {
      this.acceptReply(reply)
      onReply?.(reply)
      if (fromSign && this.selected === id) {
        const panel = this.element("current")
        const target = panel.hidden ? this.element("things").querySelector("summary") : this.field(panel, "thing")
        target.focus({preventScroll: true})
      }
    })
  }

  readNativeBasis() {
    this.roundabout?.release()
    const detail = this.element("native-basis")
    if (!detail) return
    const reading = this.element("native-basis-reading")
    this.hornRibbon = null
    this.hornRibbonRequest = null
    reading.replaceChildren()
    const request = this.nativeBasisRequest = Symbol()
    if (!detail.open || !this.context?.selected) {
      this.clearHelical()
      return
    }
    const status = this.element("native-basis-status")
    const chart = this.reciprocalNinth ? "B" : "A"
    status.textContent = "Read the current signed source."
    this.sendPreference("at-rest-native-basis", {
      chart, a: this.nativeBasisA, revision: this.root.dataset.build, source: this.context.selected.source
    }, ({basis, refusal, token}) => {
      if (request !== this.nativeBasisRequest || !detail.open) return
      status.textContent = refusal ?? "View " + chart + " · " + this.context.selected.source
      if (!basis) return
      if (token) this.nativeBasisA = token
      // The server renders this source-elected HEEx section. The existing hook
      // retains its canvas and provisional pose throughout either chart.
      reading.innerHTML = basis
      this.helicalSource = JSON.parse(reading.querySelector("[data-basis]").dataset.basis).helical
      if (this.helicalIndex !== undefined) this.drawHelical()
      if (token && this.inauguralRoundabout === this.context && this.native.phase === "seated") {
        this.inauguralRoundabout = null
        this.roundabout.elect()
      }
    })
  }

  regardInauguralRoundabout() {
    if (!this.roundabout || this.native.phase !== "seated" || this.reciprocalNinth) return
    const open = () => {
      if (this.native.phase !== "seated" || this.selected !== "bodily-cob") return
      this.inauguralRoundabout = this.context
      this.roundabout.panel.open = true
      const basis = this.element("native-basis")
      if (basis.open) this.readNativeBasis()
      else basis.open = true
    }
    if (this.selected === "bodily-cob") open()
    else this.select("bodily-cob", false, open)
  }

  readSeatPhase(action) {
    const output = this.element("seat-phase")
    const request = this.seatPhaseRequest = Symbol()
    this.sendPreference("at-rest-stage-one-read", {
      action, chart: this.helicalSource.chart, revision: this.root.dataset.build,
      source: this.context.selected.source
    }, ({reading, refusal}) => {
      if (request !== this.seatPhaseRequest || !output.isConnected) return
      output.textContent = refusal ?? (reading.limit ?
        reading.limit + " " + reading.registration.opened_yt_toward_yt.refusal :
        `${reading.registration.source} · Pending. Seat remains closed.`)
    })
  }

  regardRibbonHorn(action) {
    const panel = this.element("horn-ribbon")
    if (!panel) return
    const status = this.element("ribbon-horn-status")
    if (action === "return") {
      this.hornRibbonRequest = null
      this.hornRibbon = null
      this.showRibbonHorn(0)
      status.textContent = "Returned to the entering Horn Regard."
      return
    }

    const held = this.hornRibbon
    const release = action === "re-sound"
    if (release && !held) return
    const ship = release ? held.ship : action === "own" ? "own" : "approaching"
    const hand = release ? held.ribbon?.signed_hand ?? 1 : ship === "own" ? 1 : Number(action)
    const enteredLock = this.context.restep?.token
    const request = this.hornRibbonRequest = Symbol()
    this.sendPreference("at-rest-horn-ribbon", {
      action: release ? "re-sound" : "regard", chart: this.helicalSource.chart,
      revision: this.root.dataset.build, source: this.context.selected.source, a: this.nativeBasisA,
      ship, hand, receiver: held?.receiving.source,
      lock: release && ship === "own" ? held.lock : undefined
    }, ({reading, refusal, context}) => {
      if (this.hornRibbonRequest !== request || !panel.isConnected || !panel.open) return
      if (context) this.acceptReply({context})
      if (reading) {
        this.hornRibbon = reading
        if (!release && reading.ship === "own") this.hornRibbon.lock = enteredLock
        this.showRibbonHorn(0)
      }
      if (refusal) status.textContent = refusal
    })
  }

  showRibbonHorn(index) {
    const panel = this.element("horn-ribbon")
    const reading = this.hornRibbon
    const station = reading?.ribbon?.trace[index]
    this.element("ribbon-horn-samples").hidden = !station
    panel.querySelector('[data-ribbon-horn="return"]').disabled = !reading
    panel.querySelector('[data-ribbon-horn="re-sound"]').disabled = !reading
    this.element("ribbon-horn-measures").textContent = reading ?
      JSON.stringify({...reading, lock: undefined, elected_station: station}, null, 2) : ""
    if (!reading) return
    const pending = reading.pending_return
    this.element("ribbon-horn-status").textContent = pending?.released ?
      "UN-BUTTONING Return qualified through the Lanterning Bugs." :
      pending?.refusal ? pending.refusal : station ?
      `PRETEND Ribbon purchase ${station.purchase} · ${Math.round(station.degrees)}° · View ${reading.chart}. ` +
        reading.consequential :
      "Own Tuple Ship · ZERO, ZERO Regarding held. " + reading.consequential
  }

  readInheritedOffices(panel) {
    const context = this.context
    this.sendPreference("at-rest-inherited-offices", {
      source:context.selected.source, revision:this.root.dataset.build, chart:this.reciprocalNinth ? "B" : "A"
    }, ({reading,refusal}) => {
      if (!panel.open || context !== this.context) return
      this.element("inherited-offices-status").textContent = refusal || reading.offices.map(office => office.name).join(" · ")
      this.element("inherited-offices-measures").textContent = reading ? JSON.stringify(reading,null,2) : ""
    })
  }

  regardHelical(motion) {
    if (!this.helicalSource || !this.scene) return
    if (motion === "onward") {
      const source = this.context.selected.source
      this.sendPreference("at-rest-onward", {source,revision:this.root.dataset.build}, ({refusal}) => {
        if (this.context.selected.source === source && this.element("helical-station"))
          this.element("helical-station").textContent = refusal
      })
      return
    }
    if (motion === "return") {
      this.clearHelical(false)
      this.element("helical-station").textContent = "Returned to the entering Regard."
      return
    }
    const next = (this.helicalIndex ?? 0) + (motion === "previous" ? -1 : 1)
    if (!this.helicalSource.stations[next]) {
      this.element("helical-station").textContent = "The signed station interval ends here."
      return
    }
    this.helicalIndex = next
    this.drawHelical()
  }

  drawHelical() {
    const {fixed_eye: eye, stations, chart} = this.helicalSource
    const {point, index, degrees} = stations[this.helicalIndex]
    if (this.helicalRay) {
      this.scene.remove(this.helicalRay)
      discard(this.helicalRay)
    }
    // Regarding selects the ray from the fixed Eye in the existing renderer.
    // It does not alter Eye, Light, camera or the signed ordinary receiver.
    this.helicalRay = stroke([eye.a, point.a], accent)
    this.scene.add(this.helicalRay)
    this.element("helical-station").textContent =
      "Station " + index + " · " + degrees + "° · " + chart + " [" + point.regarded.map(x => x.toFixed(3)).join(", ") + "]"
    this.invalidate()
  }

  clearHelical(clearSource = true) {
    if (this.helicalRay) {
      this.scene.remove(this.helicalRay)
      discard(this.helicalRay)
      this.helicalRay = null
      this.invalidate()
    }
    this.helicalIndex = undefined
    if (clearSource) this.helicalSource = null
  }

  readLocality() {
    const details = this.element("signed-locality")
    const reading = this.element("signed-locality-reading")
    const measures = this.element("signed-locality-measures")
    const election = this.localityFamilies[this.selected]
    this.localityRead = null
    measures.hidden = true
    if (!details.open || !election || !this.context) return
    const signature = this.localityRead = Symbol()
    const chart = this.reciprocalNinth ? "B" : "A"
    reading.textContent = "Reading the elected native source…"
    this.sendPreference("at-rest-succession-locality", {
      revision: this.root.dataset.build, chart, source: this.context.selected.source
    }, ({registration, refusal}) => {
      if (signature !== this.localityRead) return
      reading.textContent = refusal ?? `${election[1]} · ${registration.id} · ${registration.chart} · ${registration.digest}`
      if (!registration) return
      this.element("signed-locality-geometry").textContent = JSON.stringify({
        source: registration.source, frame: registration.frame,
        geometry: registration.geometry, qualification: registration.consequential.boundary
      }, null, 2)
      measures.hidden = false
    })
  }

  renderReadback(thing) {
    this.fillSign(this.things.get(thing.id), this.element("current"), thing.groundward)
    this.placeLabelsIfReady()
  }

  fillSign(thing, panel, groundward) {
    panel.dataset.source = thing.id
    const title = this.field(panel, "thing")
    title.textContent = thing.label
    title.setAttribute("aria-label", `Regard ${thing.label}`)
    this.field(panel, "details-toggle").setAttribute("aria-label", `Show furnishing geometry · ${thing.label}`)
    this.field(panel, "office").textContent = thing.standing
    const source = this.field(panel, "source")
    source.textContent = thing.source
    const details = this.field(panel, "registration")
    const {from, toward, axis, extent, basis, normal, local, pan_trial, reciprocal, relation, bounds,
      structural_table, finished_table, invariant_camera, support, bodily, waistband, optical_comparison, pinning, perch} = thing.registration
    const fields = [["World", thing.origin], ["Frame", this.data.frame]]
    if (from) fields.push(["FROM", from], ["TOWARD", toward], ["Axis", axis], ["Extent", extent])
    if (Array.isArray(basis)) fields.push(["Ordered basis", basis])
    if (normal) fields.push(["Outward normal", normal])
    if (local) fields.push(["FOUR HERE", local], ["View B", reciprocal], ["Pan comparison", pan_trial])
    if (bounds) fields.push(["Finite bounds", bounds])
    if (structural_table) fields.push(["Structural Table", structural_table], ["Finished Table", finished_table],
      ["Invariant Camera", invariant_camera], ["Support reference", support.points])
    if (relation) fields.push(["Common interval", relation.interval])
    if (bodily) fields.push(["World A section", bodily.a], ["DOWN UNDER counterpart", bodily.down],
      ["Signed View B", bodily.b], ["Inverse residual", bodily.inverse_residual.toExponential(3)],
      ["Roller Feet", bodily.feet.map(foot => `${foot.obligation} · contact open`)])
    if (waistband) fields.push(["Full S-E-A-M", waistband.seam], ["Short Bar", waistband.bar],
      ["HERE direction", waistband.here_direction], ["Receiving prospect", Object.values(waistband.comparison)])
    if (pinning) fields.push(["Seat-local HALF", pinning.half], ["Translated HALF", pinning.translated],
      ["Lower-left TWO purchase", pinning.purchase], ["Radial extent", pinning.radial_extent],
      ["Independent finite receiver", pinning.receiver_extent], ["Face normal", pinning.normal],
      ["Prepared YT", pinning.there], ["Earlier XT", pinning.earlier], ["Tail chord", pinning.chord.toFixed(9)],
      ["Appointed station extents", pinning.stations], ["Signed View B", pinning.signed],
      ["Inverse residual", pinning.inverse_residual.toExponential(3)])
    if (optical_comparison) fields.push(["Comparative optical segment", optical_comparison])
    if (perch) {
      fields.push(["Readable Flat", perch.readable.corners], ["Supported thickness", perch.readable.thickness],
        ["Groundward contacts", perch.groundward.contacts], ["Finite EIGHTH receiver", perch.eighth],
        ["Eye and Light receipt at EIGHTH", [perch.optics.eye.through, perch.optics.aimed_light.through]],
        ["Upper and FIVE comparison through", [perch.optics.upper_inherited.through, perch.optics.five_control.through]],
        ["Reciprocal Flat", perch.reciprocal.readable])
      if (groundward) fields.push(["Standing-Menting Folder", groundward.folder?.label ??
        "No signed Holding at this locality"], ["Standing-Menting File", groundward.file ?
        [groundward.file.reference, groundward.file.material, groundward.file.turn, groundward.file.digest] :
        (groundward.file_status === "unavailable" ? "Expected current material File is unavailable" :
          "No acquired material File at this Holding")])
    }
    details.replaceChildren(...fields.flatMap(([label, value]) => {
      const term = document.createElement("dt")
      const definition = document.createElement("dd")
      term.textContent = label
      definition.textContent = formatValue(value)
      return [term, definition]
    }))
    const follow = this.field(panel, "follow")
    const note = this.field(panel, "relation-note")
    follow.hidden = !relation || panel !== this.element("current")
    note.hidden = !relation
    if (relation) {
      follow.dataset.toward = relation.toward
      follow.textContent = "Follow relation"
      follow.setAttribute("aria-label", relation.office)
      follow.title = relation.office
      note.textContent = relation.refusal
    }
    this.fillComparison(panel)
    const coupon = thing.registration.coupon && panel === this.element("current")
    this.field(panel, "coupon").hidden = !coupon
    this.field(panel, "coupon-reading").hidden = !coupon || !this.couponResult
    if (coupon && this.couponResult) this.showCoupon(panel, thing.registration.coupon, this.couponResult)
  }

  async inspectPerch() {
    const packet = this.context
    const perch = packet?.selected?.registration.perch
    if (!perch) return
    const output = this.element("ninth-report")
    const control = this.element("ninth-measure")
    control.disabled = true
    output.hidden = false
    delete output.dataset.mount
    output.textContent = "Measuring the finite NINTH mounting…"
    try {
      const {readNinthPerch} = await import("../manifold-service/read-axle-section")
      const result = await readNinthPerch(perch)
      if (this.context !== packet) return
      output.textContent = result.qualified ?
        `NINTH mounting measured. ${result.components} connected solid · ${formatValue(result.volume)} cubic extents · ${result.supportContacts.length} Groundward contacts. Eye, aimed Light and reverse clear. Flat blocks the occupied control.` :
        "NINTH mounting refused the finite fit. Regard the signed source section."
      output.dataset.mount = result.qualified ? "qualified" : "refused"
    } catch {
      if (this.context === packet) output.textContent =
        "The Manifold section is unavailable. The signed NINTH surfaces remain available."
    } finally {
      control.disabled = false
    }
  }

  async inspectCoupon(panel) {
    const address = panel.dataset.source
    const coupon = this.things.get(address)?.registration.coupon
    if (!coupon || this.selected !== address) return
    const request = {}
    this.couponRequest = request
    const packet = this.context
    const output = this.field(panel, "coupon-report")
    this.field(panel, "readback-details").open = true
    this.offsets.get(address).openPreference = true
    this.field(panel, "coupon-reading").hidden = false
    output.textContent = "Calculating the finite Manifold section…"
    this.placeLabelsIfReady()
    try {
      const {readAxleSection} = await import("../manifold-service/read-axle-section")
      const result = await readAxleSection(coupon)
      if (this.selected !== address || this.context !== packet || this.couponRequest !== request) return
      this.couponResult = result
      this.showCoupon(panel, coupon, result)
    } catch {
      if (this.selected !== address || this.couponRequest !== request) return
      output.textContent = "The Manifold section is unavailable. The signed native axle and bore readings remain available."
    }
    this.placeLabelsIfReady()
  }

  showCoupon(panel, coupon, result) {
    const measured = result.cases.map(row =>
      `${row.id}: ${row.disposition}, margin ${formatValue(row.margin)}, volume ${row.volume.toExponential(3)}`)
    this.field(panel, "coupon-report").textContent =
      `v13 floor section · ${coupon.axial_interval.join("–")}. ${measured.join(". ")}. Open mesh refused. Mounted load path remains open.`
    const image = this.field(panel, "coupon-paper")
    image.src = result.paper
    image.hidden = false
    if (!this.scene) return
    this.clearComparison()
    const section = result.floor.map(points => ({points, color: 0x8bb5b6}))
      .concat(result.displaced.shaft.map(points => ({points, color: accent})),
        result.displaced.contact.map(points => ({points, color: 0xe87670})))
    const resolve = ([x, y]) => [coupon.origin[0] + x, coupon.origin[1] + result.height / 2, coupon.origin[2] - y]
    this.comparisonPaths = section.map(({points, color}) => ({
      kind: "line", color, points: [...points, points[0]].map(resolve)
    }))
    this.comparisonMesh = new THREE.Group()
    this.comparisonMesh.add(...this.comparisonPaths.map(path => line(path.points, path.color, 2)))
    this.scene.add(this.comparisonMesh)
    this.invalidate()
  }

  changeComparison(action) {
    if (action === "prospect" || action === "inverse") this.gauge.prospect = action === "prospect"
    else changeGauge(this.gauge, action)
  }

  fillComparison(panel) {
    const active = panel === this.element("current")
    const id = panel.dataset.source
    const gauge = id === "gauge"
    const flats = id === "paired-flats"
    this.field(panel, "comparison").hidden = !gauge && !flats
    const current = this.element("comparison-current")
    if (active) {
      const tray = this.element("comparison-tray")
      tray.hidden = !gauge && !flats
      this.hook.el.classList.toggle("at-rest-has-comparison", !tray.hidden)
      current.hidden = tray.hidden
      this.element("gauge-tools").hidden = !gauge
      this.element("flats-tools").hidden = !flats
      this.clearComparison()
    }
    if (active && id === "pointingable" && this.scene) {
      const points = this.things.get(id).registration.optical_comparison
      const optical = line(points, 0xa6d3d4, 1)
      optical.material.transparent = true
      optical.material.opacity = 0.38
      this.comparisonMesh = new THREE.Group()
      this.comparisonMesh.add(optical)
      this.scene.add(this.comparisonMesh)
      this.invalidate()
    }
    const perch = this.things.get(id)?.registration.perch
    if (active && perch && this.scene) {
      const rays = [
        {points: [perch.optics.eye.from, perch.optics.eye.toward], color: 0x9dcbef},
        {points: [perch.optics.aimed_light.from, perch.optics.aimed_light.toward], color: accent},
        {points: [...perch.eighth, perch.eighth[0]], color: 0x8ad5ba}
      ]
      this.comparisonPaths = rays.map(ray => ({kind: "line", ...ray}))
      this.comparisonMesh = new THREE.Group()
      this.comparisonMesh.add(...rays.map(ray => line(ray.points, ray.color, 1.5)))
      this.scene.add(this.comparisonMesh)
      this.invalidate()
    }
    if (!gauge && !flats) return

    const report = this.field(panel, "comparison-report")
    const paths = []
    const readPath = (points, color) => paths.push({kind: "line", points, color})
    if (gauge) {
      const {pivot, address, refusal, reciprocal} = this.gauge
      const {station, returnInspection} = fountainGaugeGeometry(pivot, address)
      const readings = station.readings.map(({bearing, delta}) => `${bearing}: ${formatValue(delta)}`).join(" · ")
      const finite = refusal ? returnInspection.raisedControl :
        (reciprocal ? returnInspection.fromTwo : returnInspection.fromThere)
      report.textContent = `A04 ${address + 1} of 25 · ${formatValue(station.angle)}° · X pivot ${pivot}°. ${readings}. ${finite.interior ? "Finite Seat-back incidence" : "Refusal outside the finite Seat-back face"} · ${!refusal && reciprocal ? "FROM TWO" : "FROM THERE"} · signed margin ${formatValue(finite.edgeMargin)}. Material receipt empty.`
      if (active) current.textContent = `A04 ${address + 1}/25 · ${pivot}° · ${finite.interior ? (!refusal && reciprocal ? "FROM TWO" : "FROM THERE") : "Finite refusal"}`
      for (const {from, toward, bearing} of station.readings) readPath([from, toward], bearing === 6 ? 0x83dfd3 : accent)
      readPath([finite.from, finite.toward], finite.interior ? 0x83dfd3 : 0xf4a09b)
    } else {
      const {flats} = this.things.get(id).registration
      const points = flats.points.map(point => this.gauge.prospect ? point.prospect : point.returned)
      const residual = Math.max(...flats.points.map(point => point.residual))
      report.textContent = `${this.gauge.prospect ? "UP OVER prospect" : "Four original points restored"} · ${points.map(formatValue).join(" / ")}. Signed A→B→A residual ${residual.toExponential(2)}. The mounted passage remains open.`
      if (active) current.textContent = this.gauge.prospect ? "UP OVER prospect" : "Four original points"
      readPath([...points, points[0]], accent)
    }
    if (active && this.scene) {
      this.comparisonMesh = new THREE.Group()
      this.comparisonPaths = paths
      this.comparisonMesh.add(...paths.map(path => line(path.points, path.color, 2)))
      this.scene.add(this.comparisonMesh)
      this.invalidate()
    }
  }

  clearComparison() {
    if (!this.comparisonMesh) return
    this.comparisonMesh.removeFromParent()
    for (const part of this.comparisonMesh.children) {
      part.geometry.dispose()
      part.material.dispose()
    }
    this.comparisonMesh = null
    this.comparisonPaths = null
  }

  updateSelection() {
    this.element("isolate").setAttribute("aria-pressed", String(Boolean(this.isolated)))
    const atlas = this.architecture?.atlasRead?.()
    for (const [id, group] of this.meshes) {
      const focus = atlas?.bindings.some(b=>b.id===id)
      group.visible = this.theatreMode === "machine" &&
        (this.selected === id || (!this.isolated && !this.things.get(id).registration.elective))
      for (const part of group.children) {
        const selected = atlas ? focus && atlas.focus!=="house" : id === this.selected
        part.material.color.copy(part.userData.color)
        if (atlas && !focus) part.material.color.multiplyScalar(atlas.focus==="house" ? .68 : .38)
        if (selected) part.material.color.setHex(atlas ? 0x79dbcd : accent)
        if (part.material.isLineMaterial) part.material.linewidth = part.userData.width + (selected ? 2 : 0)
        if (part.material.transparent) part.material.opacity = selected ? 0.24 : 0.12
      }
    }
    this.invalidate()
  }

  aimRay(event) {
    const bounds = this.canvas.getBoundingClientRect()
    const point = new THREE.Vector2(
      ((event.clientX - bounds.left) / bounds.width) * 2 - 1,
      1 - ((event.clientY - bounds.top) / bounds.height) * 2
    )
    this.ray.setFromCamera(point, this.camera)
    return point
  }

  hitIds(event, includeOccluded = false) {
    const point = this.aimRay(event)
    const active = [...this.meshes.values()].filter(group => group.visible)
    const hits = this.ray.intersectObjects(active, true).filter(hit => this.withinSource(hit, point))
    const front = hits.find(hit => hit.object.isMesh && !hit.object.material.transparent)
    const visible = front && !includeOccluded ? hits.filter(hit => hit.distance <= front.distance + 0.01) : hits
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
    const visible = new Set(this.hitIds(event))
    if (this.conjointRegard?.pickSupport(this.ray, this.opaqueParts)) return
    if (this.conjointRegard?.pickCage(this.ray, this.opaqueParts)) return
    const ids = this.hitIds(event, true)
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
    this.overlapPress = null
    choices.hidden = false
    choices.replaceChildren(...ids.map(id => {
      const button = document.createElement("button")
      button.type = "button"
      button.dataset.thing = id
      button.textContent = this.things.get(id).label
      if (!visible.has(id)) button.textContent += " · behind foreground"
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

  firstTouchPurchase(event) {
    if (this.native.phase !== "rest" || this.context?.standing.identity !== "recognized" ||
        !this.element("native-iii").open || this.aperture.dataset.renderer !== "three" ||
        this.hitIds(event)[0] !== "seated-human") return null

    const group = this.meshes.get("seated-human")
    const hit = this.ray.intersectObject(group, true).find(row => row.point)
    const {origin, direction} = this.ray.ray
    const {x, y, z} = direction
    return {
      input: event.pointerType === "touch" ? "Screen touch" : "Screen pointer",
      source: this.things.get("seated-human").source,
      context: this.context,
      origin: origin.toArray(),
      point: hit?.point.toArray(),
      direction: direction.toArray(),
      elevation: Math.atan2(y, Math.hypot(x, z)) * 180 / Math.PI,
      monitor: this.firstTouchOffset(event, this.ray.ray)
    }
  }

  firstTouchOffset(event, ray) {
    const aperture = this.canvas.getBoundingClientRect()
    const display = [(event.clientX - aperture.left) / aperture.width,
      (event.clientY - aperture.top) / aperture.height]
    const source = JSON.parse(this.element("first-touch-purchase").dataset.monitor)
    const faces = source.faces
    const a = faces.A
    const plane = new THREE.Plane().setFromNormalAndCoplanarPoint(vector(a.basis[2]), vector(a.origin))
    const incidence = ray.intersectPlane(plane, new THREE.Vector3())
    const base = {display, source: source.source, centerward: source.centerward}
    if (!incidence || display.some(value => !Number.isFinite(value) || value < 0 || value > 1))
      return {...base, refusal: "No forward Monitor face intersection from this viewport contact."}

    const local = a.basis.map(axis => incidence.clone().sub(vector(a.origin)).dot(vector(axis)))
    const uv = source.dimensions.map((size, axis) => 0.5 + local[axis] / size)
    if (uv.some(value => value < -1e-9 || value > 1 + 1e-9))
      return {...base, refusal: "Ray misses the finite Monitor face.", uv}

    const world = (face, components) => face.basis.reduce((point, axis, index) =>
      point.addScaledVector(vector(axis), components[index]), vector(face.origin))
    const b = world(faces.B, local)
    const inverse = faces.B.basis.map(axis => b.clone().sub(vector(faces.B.origin)).dot(vector(axis)))
    return {...base, uv, local, depth: ray.origin.distanceTo(incidence),
      a: incidence.toArray(), b: b.toArray(), inverseResidual: world(a, inverse).distanceTo(incidence),
      eyeOffsetA: incidence.clone().sub(vector(a.eye)).toArray(),
      eyeOffsetB: b.clone().sub(vector(faces.B.eye)).toArray()}
  }

  renderFirstTouch(purchase) {
    const status = this.element("first-touch-purchase")
    const retained = this.native?.first_touch
    if (!purchase) {
      status.textContent = retained ? [
        "FIRST TOUCH Chaining · occasion " + retained.occasion + " · " + retained.mode.replaceAll("-", " "),
        "COB .50 toward the Finger · Human .50 retained",
        retained.presentation.standing,
        "Seated HERE retained · later POOFING Cross LOCK is separately elected"
      ].join(" · ") : ""
      return
    }
    const coordinates = values => values.map(value => value.toFixed(6)).join(", ")
    const monitor = purchase.monitor
    const center = monitor ?? JSON.parse(status.dataset.monitor)
    const centerward = `Fixed bodily Eye → Monitor center (${coordinates(center.centerward)}).`
    const offset = monitor && (monitor.refusal
      ? `Viewport (${coordinates(monitor.display)}) · ${monitor.refusal}${monitor.uv ? " UV (" + coordinates(monitor.uv) + ")." : ""}`
      : `Viewport (${coordinates(monitor.display)}) · Monitor UV (${coordinates(monitor.uv)}) · ray depth ${monitor.depth.toFixed(6)}. Signed Monitor-local OFFSET (${coordinates(monitor.local)}). A point (${coordinates(monitor.a)}), B point (${coordinates(monitor.b)}), inverse residual ${monitor.inverseResidual.toExponential(2)}. Bodily Eye → touched point A (${coordinates(monitor.eyeOffsetA)}), B (${coordinates(monitor.eyeOffsetB)}).`)
    status.textContent = [
      purchase.point
        ? `${purchase.input} · seated Human source ${purchase.source}. Hit (${coordinates(purchase.point)}) on the registered landmark trace. Presentation ray FROM (${coordinates(purchase.origin)}) along (${coordinates(purchase.direction)}) · signed elevation ${purchase.elevation.toFixed(6)}° from horizontal.`
        : `${purchase.input} · native first TOUCH accepted.`,
      centerward,
      offset ?? "Screen ray and particular OFFSET unavailable for this control.",
      ...(retained ? ["COB .50 toward the Finger · Human .50 retained · FIRST TOUCH occasion " +
        retained.occasion] : []),
      "Physical finger angle remains unmeasured. No material TURN."
    ].join(" ")
  }

  pointer(event) {
    if (event.type === "pointerdown") this.roundabout?.release()
    if (this.doorGesture(event) || this.restepGesture(event) || this.purchaseOnOn(event)) return
    const label = event.target.closest(".at-rest-labels [data-thing]")
    const waistband = event.type === "pointerdown" && event.button === 0 && !this.architecture &&
      this.native.phase === "seated" && this.roundabout && !this.reciprocalNinth &&
      (label ? label.dataset.thing === "waistband" :
        event.target === this.canvas && this.hitIds(event)[0] === "waistband")
    const purchased = !this.architecture && (this.ribbonPreview ? this.purchaseRibbon(event) : this.purchaseNinth(event))
    if (purchased || (!waistband && this.rehearseGesture(event))) return
    const {pointerId: id, clientX: x, clientY: y} = event
    if (event.type === "pointerdown") {
      if (event.button !== 0 || (event.target !== this.canvas && !label)) return
      const firstTouch = !label && event.isPrimary ? this.firstTouchPurchase(event) : null
      this.contacts.set(id, {x, y, originX: x, originY: y, moved: false, thing: label?.dataset.thing, firstTouch})
      if (this.contacts.size > 1) {
        for (const contact of this.contacts.values()) {
          contact.moved = true
          clearTimeout(contact.disclosure)
        }
      } else if (waistband) {
        const contact = this.contacts.get(id)
        contact.pressSource = "waistband"
        contact.disclosure = setTimeout(() => {
          if (this.contacts.get(id) !== contact || contact.moved || this.native.phase !== "seated") return
          contact.disclosed = true
          this.element("native-iii").open = true
          this.regardInauguralRoundabout()
        }, 650)
      } else if (!this.architecture && this.element("understage") &&
          (label ? ["projectioning-cross", "projectioning-crossing", "cob"].includes(label.dataset.thing) :
            this.hitIds(event).some(id => ["projectioning-cross", "projectioning-crossing", "cob"].includes(id)))) {
        const contact = this.contacts.get(id)
        contact.disclosure = setTimeout(() => {
          if (this.contacts.get(id) !== contact || contact.moved) return
          contact.disclosed = true
          this.openUnderstage(this.canvas)
        }, 650)
      } else if (!this.architecture && this.selected && (label ? label.dataset.thing === this.selected :
        this.hitIds(event).includes(this.selected))) {
        const contact = this.contacts.get(id)
        const address = this.selected
        contact.pressSource = address
        contact.disclosure = setTimeout(() => {
          if (this.contacts.get(id) !== contact || contact.moved || address !== this.selected) return
          contact.disclosed = true
          if (this.things.get(address).registration.out_bearing) {
            this.toggleBearing(address)
            return
          }
          this.offsets.get(address).openPreference = true
          this.saveSign(address, {expanded: true})
          this.placeLabelsIfReady()
        }, 450)
      }
      this.element("hit-choices").hidden = true
      if (!label) {
        if (event.pointerType === "touch" && this.conjointRegard?.cages.open) {
          this.aimRay(event)
          // A compatibility mouse event would focus the canvas again after the cage pick.
          if (this.conjointRegard.cageHit(this.ray, this.opaqueParts)) event.preventDefault()
        }
        this.canvas.focus({preventScroll: true})
      }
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
      if (!contact.disclosed && contact.pressSource &&
          (contact.thing ? document.elementFromPoint(x, y)?.closest("[data-thing]")?.dataset.thing !== contact.thing :
            !this.hitIds(event).includes(contact.pressSource))) {
        clearTimeout(contact.disclosure)
        contact.pressSource = null
      }
      if (!contact.moved || contact.disclosed) return
      clearTimeout(contact.disclosure)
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
    clearTimeout(contact.disclosure)
    if (event.type === "pointerup" && !contact.moved && !contact.disclosed &&
        Math.hypot(x - contact.originX, y - contact.originY) <= 5) {
      if (this.architecture) {
        if (this.architecture.pick?.(event, this.canvas, this.camera)) this.renderArchitecture()
      } else if (this.context?.restep?.prepared && !this.context.restep.token &&
          (contact.thing === "projectioning-cross" || (!contact.thing && this.hitIds(event, true)[0] === "projectioning-cross"))) {
        this.nativeAction("material-lock")
      } else if (!this.roomingRegard && contact.firstTouch) {
        if (contact.firstTouch.context === this.context && this.native.phase === "rest" &&
            this.element("native-iii").open && this.hitIds(event)[0] === "seated-human")
          this.nativeAction("touch", {}, contact.firstTouch)
      } else if (contact.thing) this.select(contact.thing)
      else if (!this.tablePlane?.pickThree(event)) this.pick(event)
    }
  }

  rehearse(action, data = {}) {
    this.sendPreference("at-rest-rehearsal", {step: this.rehearsal.step, action, ...data}, reply => {
      if (reply.rehearsal && reply.rehearsal.step >= this.rehearsal.step) {
        this.rehearsal = reply.rehearsal
        this.renderRehearsal()
      }
      if (reply.refusal) this.element("rehearsal-status").textContent = reply.refusal
    })
  }

  mountNinthDraft() {
    const panel = this.element("ninth-draft"), action = this.element("draft-regard")
    let contact
    let canceled = false
    this.listen(action, "pointerdown", event => {
      contact = {id: event.pointerId, x: event.clientX, y: event.clientY, focus: document.activeElement}
      canceled = false
      action.setPointerCapture(event.pointerId)
    })
    this.listen(action, "pointermove", event => {
      if (contact?.id === event.pointerId && Math.hypot(event.clientX - contact.x, event.clientY - contact.y) > 6)
        canceled = true
    })
    this.listen(action, "pointercancel", () => { contact = null; canceled = true })
    this.listen(action, "lostpointercapture", () => {
      if (contact && !contact.released) canceled = true
    })
    this.listen(action, "pointerup", event => {
      if (contact?.id === event.pointerId) {
        contact.released = true
        if (document.elementFromPoint(event.clientX, event.clientY)?.closest("button") !== action) canceled = true
      }
    })
    this.listen(action, "click", event => {
      const focus = event.detail ? contact?.focus : document.activeElement
      const eligible = !event.detail || !canceled
      contact = null
      if (eligible) this.regardNinthDraft(panel, focus)
    })
    this.listen(this.element("draft-return"), "click", () => this.returnNinthDraft())
    if (this.conjoint) {
      this.listen(this.element("draft-bearing"), "click", () => this.regardReciprocalNinth())
      this.listen(this.element("ninth-switch"), "click", () => this.regardReciprocalNinth())
      this.listen(this.element("ninth-back"), "click", () => this.finishNinthView())
      const under = this.element("understage")
      this.listen(under, "toggle", () => {
        this.ninthEntryScroll = under.open ? [window.scrollX, window.scrollY] : null
      })
      this.listen(window, "resize", () => {
        if (this.ninthNavigation) requestAnimationFrame(() => this.centerNinthView())
      })
      const editor = this.element("ninth-local-draft"), field = this.element("native-string")
      for (const id of ["draft-edit", "signed-editor-link"]) {
        this.listen(this.element(id), "click", () => {
          if (editor.hidden) this.editorEntrance = document.activeElement
          editor.hidden = false
          this.element("draft-edit").setAttribute("aria-expanded", "true")
          field.focus()
        })
      }
      const leaveEditor = () => {
        editor.hidden = true
        this.element("draft-edit").setAttribute("aria-expanded", "false")
        this.editorEntrance?.focus({preventScroll: true})
        this.editorEntrance = null
      }
      this.listen(field, "input", () => { this.localDraftEdited = true })
      this.listen(this.element("draft-editor-return"), "click", leaveEditor)
      this.listen(editor, "keydown", event => {
        if (event.key !== "Escape") return
        event.preventDefault()
        event.stopPropagation()
        leaveEditor()
      }, {capture: true})
      this.listen(this.canvas, "keydown", event => {
        if (event.key !== "Escape" || !this.ninthDraftPrior) return
        if (this.ninthDrag) this.cancelNinthDrag()
        else this.returnNinthDraft()
        event.preventDefault()
        event.stopImmediatePropagation()
      }, {capture: true})
    }
    this.listen(panel, "keydown", event => {
      if (event.key === "Escape" && this.ninthDraftPrior && !event.target.closest("#at-rest-ninth-local-draft")) {
        event.preventDefault()
        event.stopPropagation()
        this.returnNinthDraft()
      }
    }, {capture: true})
    this.listen(this.element("draft-shade"), "click", () => {
      const shaded = panel.toggleAttribute("data-shaded")
      this.element("draft-shade").setAttribute("aria-pressed", String(shaded))
    })
  }

  centerNinthView() {
    if (!this.ninthNavigation || this.architecture) return
    this.canvas.scrollIntoView({block:"center",inline:"nearest",behavior:"instant"})
  }

  finishNinthView() {
    if (!this.ninthNavigation || this.contacts.size || this.ninthDrag) return
    const {scroll,view} = this.ninthNavigation
    if (this.reciprocalNinth) this.regardReciprocalNinth()
    if (this.reciprocalNinth) return
    this.model.view = view
    this.ninthNavigation = null
    this.element("ninth-navigation").hidden = true
    this.canvas.focus({preventScroll:true})
    window.scrollTo(...scroll)
    this.invalidate()
  }

  regardReciprocalNinth() {
    if (!this.context || this.contacts.size || this.ninthDrag || this.ninthDraftPrior ||
        this.architecture || this.ribbonPreview || this.groundwardBrowse) return
    this.conjointRegard?.close()
    this.twoOrigins?.shakeOff(false)
    if (!this.ninthNavigation && this.selected==="ninth-perch") {
      const view = this.model.view
      this.ninthNavigation = {scroll:this.ninthEntryScroll ?? [window.scrollX,window.scrollY],
        view:{...view,center:view.center.clone()}}
      this.element("ninth-navigation").hidden = false
    }
    if (!this.reciprocalNinth) {
      const perch = this.things.get("ninth-perch").registration.perch
      const {from, toward} = perch.optics.reciprocal_eye
      this.reciprocalNinth = this.viewFrom(from, toward)
      this.aperture.dataset.regardChart = "B"
    } else {
      this.model.view = this.reciprocalNinth
      this.reciprocalNinth = null
      delete this.aperture.dataset.regardChart
    }
    if (this.ninthNavigation) {
      const toggle = this.element("ninth-switch")
      toggle.textContent = this.reciprocalNinth ? "Show A" : "Show B"
      toggle.focus({preventScroll:true})
      this.centerNinthView()
    }
    this.doorRegard?.render()
    this.galleryPlan?.sync()
    this.element("draft-bearing").setAttribute("aria-pressed", String(Boolean(this.reciprocalNinth)))
    if (this.element("signed-locality").open) this.readLocality()
    this.twoOrigins?.refresh()
    this.readNativeBasis()
    this.invalidate()
  }

  regardNinthDraft(panel, focus) {
    if (this.ninthDraftPrior || this.contacts.size || this.ninthDrag || !this.ninthInscription ||
        !this.context || this.groundwardBrowse || this.rehearsalContact) return
    this.conjointRegard?.close()
    const input = this.element("native-string")
    const flat = this.ninthInscription
    const output = this.element("draft-regarding")
    this.ninthDraftPrior = {
      view: {...this.model.view, center: this.model.view.center.clone()}, visible: flat.mesh.visible,
      address: [...flat.address], focus,
      source: JSON.stringify(this.context.receiver_revision), draft: input.value, start: input.selectionStart,
      end: input.selectionEnd, direction: input.selectionDirection, scroll: input.scrollLeft,
      panelScroll: panel.scrollTop, windowScroll: [window.scrollX, window.scrollY]
    }
    flat.mesh.visible = true
    const perch = this.things.get("ninth-perch").registration.perch
    if (this.conjoint && this.reciprocalNinth) this.viewFrom(perch.optics.reciprocal_eye.from, perch.origin)
    else this.viewFrom(perch.groundward.eye, perch.origin)
    if (this.conjoint) {
      this.aperture.dataset.regarding = "ninth-flat"
      this.showNinthReading()
    }
    output.textContent = input.value || "No draft entered"
    output.hidden = false
    this.element("draft-return").hidden = false
    this.element("draft-regard").setAttribute("aria-expanded", "true")
    panel.dataset.source = flat.spec.source
    this.invalidate()
  }

  returnNinthDraft() {
    const prior = this.ninthDraftPrior
    if (!prior) return
    const input = this.element("native-string")
    const panel = this.element("ninth-draft")
    const flat = this.ninthInscription
    this.cancelNinthDrag()
    flat.move(prior.address)
    flat.mesh.visible = prior.visible
    this.model.view = prior.view
    this.ninthDraftPrior = null
    if (this.conjoint) {
      delete this.aperture.dataset.regarding
      delete this.aperture.dataset.ninthReading
      this.element("on-ninth-reading").hidden = true
    }
    this.element("draft-regarding").hidden = true
    this.element("draft-return").hidden = true
    this.element("draft-regard").setAttribute("aria-expanded", "false")
    // New typed work or a changed native source stays with the only editor.
    if (input.value === prior.draft && JSON.stringify(this.context.receiver_revision) === prior.source) {
      input.setSelectionRange(prior.start, prior.end, prior.direction)
      input.scrollLeft = prior.scroll
    }
    prior.focus?.focus({preventScroll: true})
    panel.scrollTop = prior.panelScroll
    window.scrollTo(...prior.windowScroll)
    this.invalidate()
  }

  toggleNinthInscription() {
    const flat = this.ninthInscription
    if (!flat || this.selected !== flat.spec.source) return
    if (this.conjoint) {
      if (this.ninthDraftPrior) this.returnNinthDraft()
      else this.regardNinthDraft(this.element("ninth-draft"), document.activeElement)
      return
    }
    this.closeArchitecture()
    this.closeRibbon()
    if (flat.mesh.visible) {
      this.closeNinthInscription()
      return
    }
    if (this.theatreMode !== "machine") this.showTheatre("machine")
    if (this.bearingView) this.restoreBearing()
    const perch = this.things.get("ninth-perch").registration.perch
    this.ninthView = this.viewFrom(perch.groundward.eye, perch.origin)
    flat.move(this.offsets.get(flat.spec.source)?.ninthAddress ?? flat.spec.initial)
    flat.mesh.visible = true
    this.aperture.dataset.ninthFlat = flat.spec.source
    this.element("on-ninth").textContent = "Return from NINTH Flat"
    this.showNinthReading()
    this.invalidate()
  }

  closeNinthInscription() {
    this.cancelNinthDrag()
    this.ninthInscription.mesh.visible = false
    delete this.aperture.dataset.ninthFlat
    delete this.aperture.dataset.ninthReading
    if (this.ninthView) this.model.view = this.ninthView
    this.ninthView = null
    this.element("on-ninth").textContent = "Furnish Waistband Flat upon NINTH"
    this.element("on-ninth-reading").hidden = true
    this.invalidate()
  }

  purchaseNinth(event) {
    const flat = this.ninthInscription
    if (!flat?.mesh.visible) return false
    const drag = this.ninthDrag
    if (event.type === "pointerdown" && event.target === this.canvas && event.button === 0 && !drag) {
      const point = flat.point(event,this.canvas,this.camera)
      if (!flat.pickup(point)) return false
      this.ninthDrag = {id:event.pointerId, ...takeSurfacePurchase(point, flat.address)}
      this.aperture.setPointerCapture(event.pointerId)
    } else if (drag?.id !== event.pointerId) return false
    else if (event.type === "pointermove") {
      const point = flat.point(event,this.canvas,this.camera)
      if (point) flat.move(purchasedPosition(drag, point))
    } else if (event.type === "pointerup") {
      this.ninthDrag = null
      const position = flat.address
      if (this.conjoint && this.ninthDraftPrior) {
        this.showNinthReading()
        this.invalidate()
        return true
      }
      this.sendPreference("at-rest-ninth-arrange", {address:position}, result => {
        if (result.saved) this.offsets.get(flat.spec.source).ninthAddress = position
        else {
          flat.move(drag.previous)
          this.element("pick-status").textContent = result.refusal
          this.invalidate()
        }
        this.showNinthReading()
      })
    } else this.cancelNinthDrag()
    this.showNinthReading()
    this.invalidate()
    return true
  }

  cancelNinthDrag() {
    if (!this.ninthDrag) return
    this.ninthInscription.move(this.ninthDrag.previous)
    const {id} = this.ninthDrag
    this.ninthDrag = null
    if (this.aperture.hasPointerCapture(id)) this.aperture.releasePointerCapture(id)
    this.invalidate()
  }

  showNinthReading() {
    const reading = this.ninthInscription.reading()
    this.aperture.dataset.ninthReading = JSON.stringify(reading)
    const output = this.element("on-ninth-reading")
    output.hidden = false
    output.textContent = `Waistband · Flat TOWARD HERE · ${reading.address.map(x => x.toFixed(3)).join(" / ")}. Head-through-XT fit remains open.`
  }

  ribbonAction(action) {
    this.closeArchitecture()
    if (action === "prepare") {
      if (this.aperture.dataset.renderer !== "three") {
        this.element("ribbon-status").textContent = "Direct RIBBON Purchase needs the live WebGL aperture."
        return
      }
      const context = this.context
      this.sendPreference("at-rest-prepare-ribbon", {}, reply => {
        if (this.context !== context || !this.element("ribbon").open || this.ribbonPreview) return
        if (!reply.prepared) {
          this.element("ribbon-status").textContent = reply.refusal
          return
        }
        const prior = {
          view: {...this.model.view, center: this.model.view.center.clone()},
          theatre: this.theatreMode,
          ninth: this.ninthInscription.mesh.visible
        }
        if (this.theatreMode !== "machine") this.showTheatre("machine")
        this.cancelInput()
        if (prior.ninth) this.ninthInscription.mesh.visible = false
        this.ribbonPreview = new RibbonPreview(reply.prepared, reply.comparison)
        this.scene.add(this.ribbonPreview.group)
        this.ribbonReverse = false
        this.ribbonPrior = prior
        this.viewFrom([4.65, 2.7, 0.5], reply.comparison.coupon.origin)
        this.aperture.dataset.ribbonPreview = reply.prepared.source
        this.element("ribbon-controls").hidden = false
        this.element("ribbon").querySelector('[data-ribbon="prepare"]').disabled = true
        this.renderRibbon()
      })
      return
    }
    const preview = this.ribbonPreview
    if (!preview) return
    if (action === "return") return this.closeRibbon()
    this.cancelRibbonPurchase()
    switch (action) {
      case "push": preview.step(1); break
      case "draw": preview.step(-1); break
      case "reverse":
        this.ribbonReverse = !this.ribbonReverse
        this.viewFrom(this.ribbonReverse ? [4.65, 2.7, -2.5] : [4.65, 2.7, 0.5],
          preview.source.coupon.origin)
        break
      case "cob": {
        const [from, toward] = this.things.get("pointingable").registration.optical_comparison
        this.viewFrom(from, toward)
        break
      }
      case "raised":
        if (preview.raised) preview.move(this.ribbonBeforeRaised)
        else {
          this.ribbonBeforeRaised = preview.translation
          preview.move(preview.stations[3].translation, true)
        }
        break
      case "optics":
        if (preview.optics.visible) {
          preview.optics.visible = false
          this.model.view = this.ribbonOpticalView
          this.ribbonOpticalView = null
        } else {
          preview.optics.visible = true
          this.ribbonOpticalView = this.viewFrom([8, 4.4, 2], preview.source.two.centerOfFront)
        }
        break
      case "cancel":
        this.lastRibbonPurchase = null
        preview.move(preview.start)
        break
    }
    this.renderRibbon()
  }

  bindEmbodying() {
    const panel = this.element("embodying")
    if (!panel) return
    const focus = this.element("embodying-focus")
    this.embodyPointers = new Map()
    const preview = () => this.architecture?.focus === "embodying" ? this.architecture.embodying : null
    const scope = () => this.context && JSON.stringify([this.context.scope,this.context.receiver_revision])
    const show = () => {
      if (!preview()) return
      this.architecture.draw()
      this.renderArchitecture()
    }
    const begin = (id,intent) => {
      const state = preview(), key = scope()
      if (!state || !key || !this.architecture.source.atlas.embodying.pocket) return false
      state.occupy(key)
      if (!state.begin(id,intent,key)) return false
      show()
      return true
    }
    const release = id => { if (preview()?.release(id)) show() }
    const cancel = () => {
      if (!preview()) return
      this.resetEmbodying()
      show()
    }
    this.listen(focus,"keydown",event=>{
      if (event.key === "Escape") {
        cancel()
        return
      }
      const intent = embodimentKeys[event.code]
      if (!preview() || !intent || event.altKey || event.ctrlKey || event.metaKey) return
      event.preventDefault()
      if (!event.repeat) begin("key:"+event.code,intent)
    })
    this.listen(focus,"keyup",event=>release("key:"+event.code))
    this.listen(focus,"blur",cancel)
    this.listen(window,"blur",cancel)
    this.listen(panel,"pointerdown",event=>{
      const pad = event.target.closest("[data-embody-contact]")
      if (!pad || event.button !== 0 || !begin("pointer:"+event.pointerId,pad.dataset.embodyContact)) return
      event.preventDefault()
      try {
        pad.setPointerCapture(event.pointerId)
        this.embodyPointers.set(event.pointerId,{pad,y:event.clientY})
      } catch {
        cancel()
      }
    })
    this.listen(panel,"pointermove",event=>{
      const contact = this.embodyPointers.get(event.pointerId)
      if (!contact || Math.abs(contact.y-event.clientY)<5) return
      if (preview()?.track("pointer:"+event.pointerId,(contact.y-event.clientY)/48,scope())) show()
    })
    this.listen(panel,"pointerup",event=>{
      this.embodyPointers.delete(event.pointerId)
      release("pointer:"+event.pointerId)
    })
    for (const type of ["pointercancel","lostpointercapture"]) {
      this.listen(panel,type,event=>{
        if (this.embodyPointers.has(event.pointerId)) cancel()
      })
    }
  }

  resetEmbodying() {
    this.architecture?.embodying?.clear()
    for (const [id,{pad}] of this.embodyPointers ?? []) {
      this.embodyPointers.delete(id)
      if (pad.hasPointerCapture(id)) pad.releasePointerCapture(id)
    }
  }

  architectureAction(action, value, initialSection, event, onOpen) {
    if (action === "return") return this.closeArchitecture()
    if (action === "open") {
      if (this.ninthNavigation) this.finishNinthView()
      if (this.aperture.dataset.renderer !== "three") return
      const context = this.context
      const panel = this.element("architecture")
      const request = this.architectureRequest = Symbol()
      this.sendPreference("at-rest-architecture", {view: value}, reply => {
        if (this.architectureRequest !== request || this.context !== context || !panel.open) return
        if (reply.context) this.acceptReply({context: reply.context})
        if (!reply.source) {
          this.element("architecture-status").hidden = false
          this.element("architecture-status").textContent = reply.refusal
          return
        }
        this.closeArchitecture()
        const prior = {
          view: {...this.model.view, center: this.model.view.center.clone()},
          theatre: this.theatreMode,
          ninth: this.ninthInscription.mesh.visible,
          ribbon: this.ribbonPreview?.group.visible
        }
        if (this.theatreMode !== "machine") this.showTheatre("machine")
        this.cancelInput()
        if (prior.ninth) this.ninthInscription.mesh.visible = false
        if (prior.ribbon) this.ribbonPreview.group.visible = false
        this.architecturePrior = prior
        const Regarding = {glass: GlassRegarding, harbor: HarborRegarding, civic: CivicRegarding, framing: RecursiveRegarding}[value]
        this.architecture = new Regarding(reply.source,
          () => this.opaqueParts.filter(part => part.parent.visible && !part.isLineSegments2))
        if (initialSection) this.architecture.control("framing-panel", initialSection)
        this.scene.add(this.architecture.group)
        this.viewFrom(...this.architecture.view())
        this.renderArchitecture()
        onOpen?.()
      })
      return
    }
    if (!this.architecture) return
    if (action.startsWith("furnishing-")) {
      this.furnishingAction(action, value)
      return
    }
    this.furnishingRequest = null
    if (this.furnishing) this.closeFurnishing(false, true)
    if (action==="wall-frame") {
      const trial=this.architecture.wallTrial
      if (!trial) return
      if (this.targetPrior) this.restoreTargetView()
      else {
        const point=trial.ray?.target ?? trial.target
        this.targetPrior=this.viewFrom(vector(point).add(new THREE.Vector3(3,2,4)).toArray(),point)
        this.element("wall-frame").textContent="Restore camera"
      }
      this.invalidate()
      return
    }
    if (this.targetPrior) this.restoreTargetView()
    if (action.startsWith("atlas-")) {
      const arch=this.architecture
      if (arch.section!=="diorama" || !arch.source.atlas) return
      if (!arch.focus && action!=="atlas-focus") return
      if (action==="atlas-show") {
        this.atlasScroll = [window.scrollX,window.scrollY]
        const back = this.element("atlas-back")
        back.hidden = false
        back.focus({preventScroll:true})
        this.canvas.scrollIntoView({block:"center",inline:"nearest",behavior:"instant"})
        return
      }
      if (action==="atlas-back") {
        this.element("atlas-back").hidden = true
        this.element("atlas-show").focus({preventScroll:true})
        if (this.atlasScroll) window.scrollTo(...this.atlasScroll)
        this.atlasScroll = null
        return
      }
      if (action==="atlas-park") {
        this.parkedGallery=parkedBearing(this.context,arch)
        this.element("bearing").textContent=this.parkedGallery ? "Parked · "+arch.atlasRead().title : "Recover the current Holding."
        return
      }
      if (action==="atlas-recover" && !recoverBearing(this.parkedGallery,this.context,arch)) {
        this.element("bearing").textContent="No bearing parked for this source and revision."
        return
      }
      if (action==="atlas-decline" || action==="atlas-return") {
        this.parkedGallery=null
        this.element("bearing").textContent=""
        action="atlas-return"
      }
      if (!arch.focus) {
        arch.atlasPrior = {side: arch.side, view: {...this.model.view, center: this.model.view.center.clone()}}
      }
      if (action === "atlas-focus") {
        arch.atlasPrior.opener = event?.target.closest('button[data-architecture="atlas-focus"]')
      }
      const returnFocus = action === "atlas-return" ? arch.atlasPrior.opener : null
      if (arch.focus==="embodying" && ["atlas-return","atlas-focus","atlas-embodying-plane"].includes(action))
        this.resetEmbodying()
      if (action==="atlas-return") arch.side=arch.atlasPrior.side
      arch.control(action,value)
      if (arch.focus) {
        if (arch.focus!=="pairs" || !["atlas-pair","atlas-step"].includes(action))
          this.viewFrom(...arch.view())
      } else {
        this.model.view=arch.atlasPrior.view
        arch.atlasPrior=null
      }
      this.renderArchitecture()
      if (returnFocus?.isConnected) returnFocus.focus({preventScroll: true})
      return
    }
    if (action === "wall-read" || action === "wall-clear") {
      const arch = this.architecture
      if (arch.section !== "diorama" || !arch.seatReading || !arch.seat) return
      if (action === "wall-clear") this.clearWall()
      else {
        try {
          arch.wallTrial = readPanel(this.element("wall-panel"),arch.seatReading)
        } catch (error) {
          arch.wallTrial = null
          this.element("wall-result").textContent = error.message
        }
      }
      arch.draw()
      this.renderArchitecture()
      return
    }
    if (["seat-receiver","seat-return","framing-seat","framing-panel"].includes(action)) this.clearWall()
    if (["seat-receiver","seat-return","seat-keep","seat-recall","seat-forget"].includes(action)) {
      this.regardSeat(action, value)
      return
    }
    if (["successor-office", "successor-fashion", "successor-release"].includes(action)) {
      this.ceilingAction(action, value)
      return
    }
    if (action === "framing-seat") this.seatRequest = null
    if (action === "on-on-step") {
      const reading = this.architecture.onOn
      const contact = reading?.contact ?? this.architecture.source.on_on.bar.center
      this.moveOnOn((reading?.station ?? this.architecture.source.on_on.station) + Number(value), contact)
      return
    }
    if (action === "on-on-reciprocal") {
      const reading = this.architecture.onOn
      if (reading) {
        this.cancelOnOnDrag()
        this.requestOnOn("reciprocal", {side: reading.side === "A" ? "B" : "A"})
      }
      return
    }
    if (action === "on-on-return") {
      if (this.onOnDrag?.pair) return this.cancelOnOnDrag()
      if (this.architecture.tableReference || this.architecture.tableReferenceRequest) {
        this.architecture.tableReference = null
        this.architecture.tableReferenceRequest = null
        this.architecture.tableReferenceRefusal = null
        this.architecture.draw()
        this.renderArchitecture()
        return
      }
      this.requestOnOn("return")
      return
    }
    if (action === "on-on-tone" || action === "on-on-sound") {
      if (!event?.isTrusted || !this.onOnTone) return
      const guard = this.onOnTone.guard
      if (action === "on-on-sound") this.requestOnOn("sound", {guard})
      else this.requestOnOn("tone", {guard, hz: this.element("on-on-hz").value,
        level: this.element("on-on-level").value})
      return
    }
    if (action === "on-on-scan") {
      this.requestOnOn("scan")
      return
    }
    if (action.startsWith("closure-")) {
      const command = action.slice("closure-".length)
      const data = {action: command, value}
      if (command === "shift") {
        const [relation, delta] = value.split(":")
        Object.assign(data, {relation, delta: Number(delta)})
      }
      this.requestOnOn("closure", data)
      return
    }
    if (action === "on-on-source") {
      const detail = this.element("on-on-detail")
      detail.hidden = !detail.hidden
      this.element("architecture").querySelector('[data-architecture="on-on-source"]')
        .setAttribute("aria-expanded", String(!detail.hidden))
      return
    }
    if (this.architecture.section === "on-on" && ["side", "framing-panel"].includes(action)) {
      this.cancelOnOnDrag()
      if (action === "side" && (this.architecture.onOn || this.onOnRequest)) return
      if (action === "framing-panel" && value !== "on-on") this.resetOnOn()
    }
    if (action === "authored-point-read" || action === "authored-point-elect") {
      const panel = this.element("authored-point")
      const select = panel.querySelector("[data-authored-point-mark]")
      const output = panel.querySelector("[data-authored-point-result]")
      const election = panel.querySelector("[data-authored-point-election]")
      const isRead = action === "authored-point-read"
      const placement = this.originalAuthoringPoint
      const values = ["u", "v"].map(axis => panel.querySelector(`[data-authored-point-${axis}]`).valueAsNumber)
      if (!isRead && (!placement || values.some(value => !Number.isFinite(value)))) {
        output.textContent = "Enter a finite local point on the current authored face."
        return
      }
      const params = isRead ? {action:"read"} : {
        action:"elect", placement_stamp:placement.stamp, occasion:placement.occasion,
        mark:select.value, local:[...values, 0]
      }
      election.disabled = true
      this.sendPreference("at-rest-authored-point", params, reply => {
        election.disabled = false
        if (reply.refusal) {
          output.textContent = reply.refusal
          return
        }
        if (reply.context) this.acceptReply({context:reply.context})
        this.originalAuthoringPoint = reply.placement
        const original = reply.placement?.original ?? reply.placement?.accepted
        election.hidden = !reply.placement?.marks?.length || Boolean(reply.placement?.original || reply.placement?.stale)
        if (!election.hidden) {
          select.replaceChildren(...reply.placement.marks.map(row =>
            new Option(`${row.address} · ${row.mark}`, row.identity)))
        }
        output.textContent = original ?
          `Original mark ${original.mark.address} · ${original.local.join(", ")} locally · signed datum ${original.datum.slice(0, 12)}` :
          (reply.placement?.stale ? "Recover the earlier signed frame for this original election." :
            reply.placement ? "Choose the authored occurrence and its local point." : "Recover a current signed authored Line.")
      })
      return
    }
    if (action === "stringing-save") {
      const reading = this.architecture.read()
      if (!reading.material?.eligible) return
      const text = this.element("native-string").value
      this.sendPreference("at-rest-fashion-string", {text, occasion: reading.occasion}, reply => {
        if (reply.saved) {
          if (this.conjoint && this.element("native-string").value === text) this.localDraftEdited = false
          this.acceptReply({context: reply.context})
          this.roomingFashion?.refreshDraft()
          this.closeArchitecture()
          this.architectureAction("open", "framing", "stringing")
        } else this.element("architecture-status").textContent = reply.refusal
      })
      return
    }
    if (action === "civic-ribbon") {
      this.closeArchitecture()
      this.element("ribbon").open = true
      this.ribbonAction("prepare")
      return
    }
    if (this.architecture.focus==="embodying" && ["side","framing-panel"].includes(action))
      this.resetEmbodying()
    this.architecture.control(action, value)
    if (["side", "harbor-panel", "civic-panel", "letter-step", "letter-view", "door-step", "framing-seat", "framing-panel", "coiling-source"].includes(action))
      this.viewFrom(...this.architecture.view())
    this.renderArchitecture()
  }

  ceilingAction(action, value) {
    const architecture = this.architecture
    if (architecture.section !== "successor") return
    const input = this.element("ceiling-string")
    const context = this.context
    const request = this.ceilingRequest = Symbol()
    architecture.ceilingProspect = architecture.ceilingRefusal = null

    if (action === "successor-office") {
      input.value = ""
      architecture.control(action, value)
    } else if (action === "successor-release") {
      input.value = ""
    } else {
      const text = input.value
      this.sendPreference("at-rest-ceiling-prospect", {
        text, target: architecture.framingOffice, occasion: architecture.source.draft_occasion
      }, reply => {
        if (this.ceilingRequest !== request || this.architecture !== architecture ||
            this.context !== context || architecture.section !== "successor" || input.value !== text) return
        architecture.ceilingProspect = reply.prospect ?? null
        architecture.ceilingRefusal = reply.refusal ?? null
        architecture.draw()
        this.renderArchitecture()
      })
    }
    architecture.draw()
    this.renderArchitecture()
  }

  furnishingAction(action, value) {
    if (action === "furnishing-open") {
      if (this.onOnRequest) return
      const request = this.furnishingRequest = ++this.furnishingSequence
      const parent = this.architecture
      const context = this.context
      const focus = document.activeElement
      const {station, thingId, source, purpose} = this.element("toy-gauge").dataset
      const election = value === "gauge" ? {station, thing: thingId, source, purpose} : {}
      this.sendPreference("at-rest-bounded-furnishing", {mode: value, request, ...election}, reply => {
        if (request !== this.furnishingRequest || parent !== this.architecture || context !== this.context ||
            reply.request !== request || reply.scope !== context.scope) return
        this.furnishingRequest = null
        if (!reply.source) {
          this.element("architecture-status").textContent = reply.refusal
          return
        }
        if (value !== "gauge") this.closeFurnishing(false, true)
        this.cancelInput()
        const view = this.model.view
        const previous = this.furnishing
        this.furnishingHistory.push({view: {...view, center: view.center.clone()}, focus, previous, context})
        if (previous) previous.group.visible = false
        this.furnishing = new BoundedFurnishing(reply.source, previous?.gauge)
        parent.group.visible = false
        this.scene.add(this.furnishing.group)
        this.viewFrom(...this.furnishing.view())
        this.renderArchitecture()
      })
      return
    }
    if (!this.furnishing) return
    if (action === "furnishing-return") return this.closeFurnishing()
    if (action === "furnishing-treadmill" && this.furnishing.gauge) return this.gaugeTreadmill(value)
    if (action === "furnishing-table-course") {
      const previous = this.furnishing.tableStation
      const stations = ["door", "four", "within", "table"]
      if (value !== stations[stations.indexOf(previous) + 1] || this.furnishing.tableUp) return
      this.viewFrom(...this.furnishing.tableRegard(value))
    }
    if (action === "furnishing-upbearing" && this.furnishing.tableStation === "table") {
      if (this.furnishing.tableUp) {
        this.furnishing.tableRegard("table")
        this.model.view = this.furnishing.tablePrior
        this.furnishing.tablePrior = null
      } else {
        const view = this.model.view
        this.furnishing.tablePrior = {...view, center: view.center.clone()}
        this.viewFrom(...this.furnishing.tableRegard("table", true))
      }
    }
    if (action === "furnishing-gauge" && this.furnishing.gauge) {
      const view = this.model.view
      if (value === "roof" && !this.furnishing.offset)
        this.furnishing.beforeRoof = {...view, center: view.center.clone(), focus: document.activeElement}
      this.furnishing.gaugeAction(value)
      if (["roof","resolve","five","seven"].includes(value) && !this.furnishing.notice)
        this.viewFrom(...this.furnishing.view())
      if (!this.furnishing.offset && this.furnishing.beforeRoof) {
        const {focus, ...previous} = this.furnishing.beforeRoof
        this.model.view = previous
        this.furnishing.beforeRoof = null
        focus?.focus({preventScroll: true})
      }
    }
    if (action === "furnishing-pivot") {
      const [table, direction] = value.split(":")
      this.furnishing.pivot(table, Number(direction))
    }
    if (action === "furnishing-side") this.furnishing.reciprocal()
    this.renderArchitecture()
  }

  gaugeTreadmill(direction) {
    const furnishing = this.furnishing
    if (furnishing.treadmillBusy) return
    if (direction === "return") {
      const ticket = furnishing.treadmillTicket
      if (!ticket) return
      this.gaugeTreadmillEvent("return", {ticket}, ({returned, refusal}) => {
        if (furnishing !== this.furnishing) return
        if (returned) furnishing.treadmillTicket = furnishing.treadmillReading = null
        this.element("gauge-treadmill-status").textContent = returned ? "" : refusal
      })
      return
    }
    if (furnishing.treadmillTicket) return
    furnishing.treadmillBusy = true
    this.gaugeTreadmillEvent("begin", {direction}, ({ticket, course, refusal}) => {
      if (furnishing !== this.furnishing) {
        if (ticket) this.gaugeTreadmillEvent("return", {ticket}, () => {})
        return
      }
      if (!ticket) {
        furnishing.treadmillBusy = false
        this.element("gauge-treadmill-status").textContent = refusal
        return
      }
      furnishing.treadmillTicket = ticket
      const drive = fitmentTreadmillStep(course.drive, course.course, "working",
        course.tick_seconds, course.settings)
      this.gaugeTreadmillEvent("step", {ticket, drive}, ({tick, refusal: stepRefusal}) => {
        furnishing.treadmillBusy = false
        if (furnishing !== this.furnishing) return
        furnishing.treadmillReading = tick
        const movement = tick?.realized
        const displacement = movement ? `${movement.displacement > 0 ? "+" : ""}${movement.displacement.toFixed(8)}` : ""
        const gauge = tick?.station_binding
        const cut = gauge?.finite_crossing ? "finite crossing" : "finite miss"
        const correspondence = gauge
          ? ` · Gauge ${cut}, signed separation ${formatValue(gauge.charts.A.separation)} · ${gauge.charts.A.distance.toFixed(9)} EX-TENT`
          : ""
        this.element("gauge-treadmill-status").textContent = movement ?
          `Acquired TURN ${tick.source.turn} · realized ${displacement} u · Road Point ${formatValue(tick.road_point.a)}${correspondence} · ${tick.station_arrival == null ? "Gauge station arrival held" : "Gauge station arrival recorded"}. ${tick.refusal || ""}` :
          stepRefusal || ""
      })
    })
  }

  gaugeTreadmillEvent(treadmill, input, read) {
    const {station, thingId, source, purpose} = this.element("toy-gauge").dataset
    this.sendPreference("at-rest-bounded-furnishing", {
      mode: "gauge", treadmill, request: ++this.furnishingSequence,
      station, thing: thingId, source, purpose, ...input
    }, read)
  }

  closeFurnishing(focus = true, all = false) {
    this.furnishingRequest = null
    if (!this.furnishing) return
    let prior
    do {
      prior = this.furnishingHistory.pop()
      const ticket = this.furnishing.treadmillTicket
      if (ticket) this.gaugeTreadmillEvent("return", {ticket}, () => {})
      this.element("gauge-treadmill-status").textContent = ""
      this.furnishing.destroy()
      this.furnishing = prior.previous
    } while (all && this.furnishing)
    if (this.furnishing) this.furnishing.group.visible = true
    else this.architecture.group.visible = true
    this.model.view = prior.view
    delete this.aperture.dataset.furnishingReading
    this.renderArchitecture()
    if (focus && prior.context === this.context && prior.focus?.isConnected) prior.focus.focus({preventScroll: true})
  }

  escapeFurnishing() {
    if (this.furnishingRequest) {
      this.furnishingRequest = null
      return true
    }
    if (!this.furnishing) return false
    this.closeFurnishing()
    return true
  }

  restoreTargetView() {
    if (!this.targetPrior) return
    this.model.view=this.targetPrior
    this.targetPrior=null
    this.element("wall-frame").textContent="Frame target"
    this.invalidate()
  }

  clearWall() {
    this.restoreTargetView()
    this.element("wall-locator").textContent=""
    this.element("wall-frame").hidden=true
    if (this.architecture) this.architecture.wallTrial = null
    const panel = this.element("wall-panel")
    panel.open = false
    this.element("use-chair").checked = false
    this.element("chair-fields").hidden = true
    this.element("wall-result").textContent = ""
    for (const field of panel.querySelectorAll("[data-wall]")) {
      if (field.tagName === "SELECT") field.selectedIndex = 0
      else field.value = field.defaultValue
    }
  }

  regardSeat(action, value) {
    const architecture = this.architecture
    if (architecture.section !== "diorama" || !architecture.seat) return
    if (action === "seat-return") {
      architecture.seatReading = architecture.seatRefusal = null
      if (architecture.seatPrior) this.model.view = architecture.seatPrior
      architecture.seatPrior = null
      this.seatRequest = null
      architecture.draw()
      this.renderArchitecture()
      return
    }

    const choice = action === "seat-receiver"
    const receiver = choice ? architecture.source.seat_back.receivers[Number(value)] : architecture.seatReading
    if (!receiver || (!choice && !architecture.referenceSlot)) return
    const fields = ["unit","six","range"]
    const field = name => this.element("room-"+name)
    const packet = {address: choice ? receiver.key : receiver.pocket}
    const storage = slot => "at-rest:reference:"+slot
    const unavailable = () => { architecture.seatRefusal = "Tab storage unavailable. Return to HERE or elect again." }
    if (action === "seat-keep") {
      packet.reference_action = "keep"
      for (const name of fields) packet[name] = field(name).value.trim()
    } else if (!choice) {
      try {
        const key = storage(architecture.referenceSlot)
        if (action === "seat-forget") sessionStorage.removeItem(key)
        else {
          packet.reference_action = "recall"
          packet.bookmark = sessionStorage.getItem(key)
        }
      } catch {
        unavailable()
        this.renderArchitecture()
        return
      }
    }
    const request = this.seatRequest = Symbol()
    const context = this.context
    const view = {...this.model.view, center: this.model.view.center.clone()}
    this.sendPreference("at-rest-seat-back", packet, reply => {
      if (this.seatRequest !== request || this.context !== context || this.architecture !== architecture ||
          architecture.section !== "diorama" || !architecture.seat) return
      architecture.seatRefusal = reply.refusal ?? null
      if (reply.source) {
        architecture.seatPrior ??= view
        this.clearWall()
        architecture.seatReading = reply.source
        architecture.referenceSlot = reply.slot
        for (const name of fields) field(name).value = reply.inputs?.[name] ?? ""
        if (reply.bookmark && action === "seat-keep") {
          try { sessionStorage.setItem(storage(reply.slot),reply.bookmark) }
          catch { unavailable() }
        }
      }
      architecture.draw()
      this.renderArchitecture()
    })
  }

  barContact(event) {
    const [from, toward] = this.architecture.source.on_on.bar.endpoints.map(vector)
    const bounds = this.canvas.getBoundingClientRect()
    const ndc = new THREE.Vector2(2 * (event.clientX - bounds.left) / bounds.width - 1,
      1 - 2 * (event.clientY - bounds.top) / bounds.height)
    this.ray.setFromCamera(ndc, this.camera)
    const point = new THREE.Vector3()
    this.ray.ray.distanceSqToSegment(from, toward, undefined, point)
    const hit = point.clone().project(this.camera)
    if (Math.hypot((hit.x - ndc.x) * bounds.width / 2, (hit.y - ndc.y) * bounds.height / 2) > 12)
      return null
    const half = Math.sign(point.distanceToSquared(from) - point.distanceToSquared(toward))
    from.project(this.camera)
    toward.project(this.camera)
    const axis = new THREE.Vector2((toward.x - from.x) * bounds.width / 2,
      (from.y - toward.y) * bounds.height / 2)
    const span = axis.length()
    if (span < 16) return null
    return {id: event.pointerId, type: event.pointerType, start: [event.clientX, event.clientY],
      axis: axis.normalize(), span, point: point.toArray(), half, delta: 0}
  }

  purchaseOnOn(event) {
    const architecture = this.architecture
    if (this.furnishing || architecture?.section !== "on-on" || architecture.closure) return false
    const drag = this.onOnDrag
    if (event.type === "pointerdown") {
      if (drag?.pair) return true
      const joining = drag && drag.first.type === "touch" && event.pointerType === "touch"
      if (event.button !== 0 || event.target !== this.canvas || this.onOnRequest ||
          (!joining && (!event.isPrimary || drag || this.contacts.size))) return Boolean(drag)
      const contact = this.barContact(event)
      if (!drag) {
        if (!contact) return false
        const station = architecture.onOn?.station ?? architecture.source.on_on.station
        this.onOnDrag = {id: contact.id, first: contact, station, architecture, context: this.context}
      } else {
        if (drag.first.id === contact?.id) return true
        if (!contact || contact.half * drag.first.half !== -1) {
          this.cancelOnOnDrag("Hold opposite halves of the gold Bar.")
          return true
        }
        drag.caption = this.element("caption").textContent
        drag.pair = [drag.first, contact].sort((a,b) => a.half - b.half)
        architecture.onOnPreview = null
      }
      this.aperture.setPointerCapture(event.pointerId)
      if (drag?.pair) this.previewBarPair(drag)
      return true
    }
    if (!drag) return false
    const contact = (drag.pair ?? [drag.first]).find(item => item.id === event.pointerId)
    if (!contact) return true
    if (event.type === "pointermove" && this.aperture.hasPointerCapture(contact.id)) {
      const displacement = new THREE.Vector2(event.clientX - contact.start[0], event.clientY - contact.start[1])
      const delta = Math.round(displacement.dot(contact.axis) * 6 / contact.span)
      if (delta === contact.delta) return true
      contact.delta = delta
      if (drag.pair) this.previewBarPair(drag)
      else {
        const [left, right] = architecture.source.on_on.bar.endpoints.map(vector)
        const fraction = Math.min(1, Math.max(0, .5 + (drag.station + delta) / 6))
        architecture.onOnPreview = left.lerp(right, fraction).toArray()
        architecture.draw()
        this.invalidate()
      }
    } else {
      this.cancelOnOnDrag()
      if (!drag.pair && event.type === "pointerup" && contact.delta)
        this.moveOnOn(drag.station + contact.delta, architecture.onOn?.contact ?? contact.point)
    }
    return true
  }

  previewBarPair(drag) {
    // One request in flight. Intermediate motion is superseded, never replayed.
    if (drag.pending) {
      drag.dirty = true
      return
    }
    const {architecture, context, pair} = drag
    const token = this.onOnToken
    const side = architecture.onOn?.side ?? architecture.side
    const data = token ? {operation: "pair", token, side, source: architecture.source.on_on.bar.source,
      contacts: pair.map(({id, point, delta}) => ({id, point, delta}))} : {operation: "begin"}
    drag.pending = true
    this.sendPreference("at-rest-on-on", data, reply => {
      if (this.onOnDrag !== drag) return
      drag.pending = false
      if (this.context !== context || this.architecture !== architecture || this.onOnToken !== token ||
          architecture.section !== "on-on" || pair.some(c => !this.aperture.hasPointerCapture(c.id)))
        return this.cancelOnOnDrag()
      if (reply.refusal) return this.cancelOnOnDrag(reply.refusal)
      if (!token && reply.token) this.onOnToken = reply.token
      if (drag.dirty || (!token && reply.token)) {
        drag.dirty = false
        return this.previewBarPair(drag)
      }
      if (!reply.pair) return this.cancelOnOnDrag("Recover the current signed Bar.")
      const {contacts, common, differential} = reply.pair
      this.element("caption").textContent = `PRETEND · L ${contacts[0].delta} · R ${contacts[1].delta} · Common ${common} · Δ ${differential}`
      architecture.barPair = reply.pair
      architecture.draw()
      this.renderArchitecture()
    })
  }

  cancelOnOnDrag(reason) {
    const drag = this.onOnDrag
    if (!drag) return
    this.onOnDrag = null
    for (const {id} of drag.pair ?? [drag.first]) {
      if (this.aperture.hasPointerCapture(id)) this.aperture.releasePointerCapture(id)
    }
    if (drag.pair) this.element("caption").textContent = drag.caption
    const {architecture} = drag
    architecture.onOnPreview = null
    architecture.barPair = null
    if (architecture !== this.architecture) return
    if (reason) architecture.onOnRefusal = reason
    architecture.draw()
    if (drag.pair || reason) this.renderArchitecture()
    else this.invalidate()
  }

  moveOnOn(station, point) {
    if (this.onOnRequest || this.architecture?.section !== "on-on") return
    const {bar} = this.architecture.source.on_on
    const side = this.architecture.onOn?.side ?? this.architecture.side
    const input = {station, point, source: bar.source, side}
    if (this.onOnToken) this.requestOnOn("move", input)
    else this.requestOnOn("begin", {}, () => this.requestOnOn("move", input))
  }

  readTableReference() {
    const {architecture, context} = this
    if (architecture?.section !== "on-on" || context?.selected?.id !== "ninth-perch") return
    const request = architecture.tableReferenceRequest = Symbol()
    const {selected} = context
    const from = this.element("oag-from").value
    const toward = this.element("oag-toward").value
    this.sendPreference("at-rest-on-on", {operation: "table-reference", from, toward,
      source: selected.source, holding: selected.groundward?.folder?.id}, reply => {
      if (this.context !== context || this.architecture !== architecture || architecture.section !== "on-on" ||
          architecture.tableReferenceRequest !== request) return
      architecture.tableReferenceRequest = null
      architecture.tableReferenceRefusal = reply.refusal ?? null
      if (reply.table_reference) architecture.tableReference = reply.table_reference
      architecture.draw()
      this.renderArchitecture()
    })
  }

  renderTableReference(reading) {
    const panel = this.element("oag-table")
    const marks = this.architecture.source.table_marks
    const reference = reading.table_reference
    panel.hidden = reading.section !== "on-on" || this.selected !== "ninth-perch" || !marks
    if (panel.hidden) return
    for (const name of ["from", "toward"]) {
      const control = this.element("oag-"+name)
      if (!control.options.length)
        control.replaceChildren(...marks.map(mark=>new Option(mark.label, mark.id)))
      if (!this.architecture.tableReferenceRequest)
        control.value = reference?.[name] ?? "table-center"
    }
    const output = this.element("oag-reading")
    if (!reference) {
      output.textContent = this.architecture.tableReferenceRefusal ?? "Choose two invariant marks to read their signed offset."
      return
    }
    const chart = reading.readback?.side ?? reading.side
    const signed = reference.charts[chart]
    const coordinate = p => "["+p.map(x=>x.toFixed(6)).join(", ")+"]"
    const endpoints = [reference.from,reference.toward].map(id=>signed.marks.find(mark=>mark.id===id))
    const {across, up_by, out_by} = reference.offset
    const alongside = reference.alongside
    const authored = alongside
      ? `File ${alongside.file.label ?? alongside.file.id} · Slate ${coordinate(alongside.slate.centers[chart])} · TERM ${alongside.term.ordinal} (${alongside.term.digest.slice(0,12)}) · preceding TURN ${reference.preceding_turn}. `
      : "Current File and TERM could not be read together. "
    output.textContent = this.architecture.tableReferenceRefusal ??
      `View ${chart} · ${endpoints.map(m=>m.label+" "+coordinate(m.point)+" · "+m.source).join(" → ")}. `+
      `ACROSS ${across.toFixed(6)} · UP BY ${up_by.toFixed(6)} · OUT BY ${out_by.toFixed(6)} EX-TENTS. `+
      authored+
      reference.why
  }

  requestOnOn(operation, data = {}, then) {
    this.cancelOnOnDrag()
    if (operation === "return") {
      this.score?.clear()
      this.onOnRequest = null
      this.sounding.release()
    }
    if (this.onOnRequest) return
    const architecture = this.architecture
    this.score?.stop()
    const scoreSerial = this.score?.serial
    this.sounding.stopNative()
    this.element("on-on-sound-reading").textContent = ""
    const request = this.onOnRequest = Symbol()
    const context = this.context
    const view = operation === "move" && !architecture.onOn ?
      {...this.model.view, center: this.model.view.center.clone()} : null
    this.sendPreference("at-rest-on-on", {operation, token: this.onOnToken, ...data}, reply => {
      if (this.onOnRequest !== request) return
      this.onOnRequest = null
      if (this.context !== context || this.architecture !== architecture || architecture.section !== "on-on") return
      if (reply.token) this.onOnToken = reply.token
      architecture.onOnRefusal = reply.refusal ?? null
      architecture.closureOutReading = reply.out_reading ?? null
      architecture.scan = reply.scan ?? null
      if (reply.reading) {
        this.onOnPrior ??= view
        architecture.onOn = reply.reading
      }
      if (reply.closure) {
        const opening = !architecture.closure
        const priorClosure = architecture.closure
        architecture.closure = reply.closure
        if (opening) {
          const [x, y, z] = reply.closure.fit.a
          this.viewFrom([x + .55, y + .4, z + .65], [x, y, z])
        }
        this.regardClosure(priorClosure, reply.closure)
      }
      if (reply.returned) {
        this.model.view = this.onOnPrior ?? this.model.view
        this.onOnPrior = null
        this.closureViewPrior = null
        architecture.onOn = null
        architecture.closure = null
      }
      if (reply.reading || reply.score) this.score?.read(reply.score, architecture.onOn)
      if (this.score && operation.startsWith("score-") && this.score.serial === scoreSerial) {
        if (reply.refusal) this.score.stop(reply.refusal)
        if (reply.plan) this.score.start(reply.plan)
      }
      if (reply.selectioning) this.sounding.selection(reply.selectioning)
      if (reply.refusal) this.sounding.stopNative()
      if (reply.tone) {
        this.onOnTone = reply.tone
        this.element("on-on-hz").value = reply.tone.hz
        this.element("on-on-level").value = +(reply.tone.level * 100).toFixed(8)
      }
      if (operation === "sound" || operation === "tone") {
        const m = reply.sound
        this.element("on-on-sound-reading").textContent = reply.refusal ??
          (m ? "Station "+m.station+" · c/(c+q) = "+m.ratio+" · "+m.hz+" → "+m.endpoint.toFixed(6)+
            " Hz · "+(m.level*100).toFixed(2)+"% cap · "+this.sounding.native(m)+
            " Secure purchase pending." : "Tone saved for comparison. No sound requested.")
      }
      architecture.draw()
      this.renderArchitecture()
      if (reply.token) then?.()
    })
  }

  regardClosure(previous, closure) {
    if (previous?.facet_direction === closure.facet_direction && previous?.body_regard === closure.body_regard) return
    if (closure.facet_direction) {
      const {origin, hit} = closure.facets[closure.facet_direction]
      const prior = this.viewFrom(origin, hit.point)
      this.closureViewPrior ??= prior
    } else if (closure.body_regard) {
      const center = closure.encompassing.body.sacral
      const eye = vector(center).add(new THREE.Vector3(1.7, 1.15, 2.1)).toArray()
      const prior = this.viewFrom(eye, center)
      this.closureViewPrior ??= prior
    } else if (this.closureViewPrior) {
      this.model.view = this.closureViewPrior
      this.closureViewPrior = null
    }
  }

  resetOnOn() {
    this.score?.clear()
    if (this.onOnRequest || this.onOnToken) this.sounding.release()
    this.onOnTone = null
    this.element("on-on-sound-reading").textContent = ""
    this.cancelOnOnDrag()
    if (this.onOnToken) this.sendPreference("at-rest-on-on", {operation: "return", token: this.onOnToken}, () => {})
    this.onOnRequest = null
    this.onOnToken = null
    this.onOnPrior = null
    this.closureViewPrior = null
    this.architecture.onOn = null
    this.architecture.onOnRefusal = null
    this.architecture.tableReference = null
    this.architecture.tableReferenceRequest = null
    this.architecture.tableReferenceRefusal = null
    this.architecture.closure = null
    this.architecture.scan = null
  }

  renderArchitecture(redraw = true) {
    const reading = this.architecture.read()
    const furnishing = this.furnishing?.read()
    const mouthing = reading.mode === "harbor" && reading.section === "five" &&
      this.architecture.source.mouthing
    if (mouthing) {
      const signed = mouthing.charts[reading.side]
      reading.mouthing = signed
      reading.status = signed.regarding.available ?
        "Observationing Harbor · Gauge Regard available · passage REFUSED" :
        "Observationing Harbor · finite Regard unavailable · passage REFUSED"
      this.element("harbor-regard").textContent = mouthing.gauge.title +
        " · View " + signed.chart + " · " + mouthing.regard
      this.element("harbor-refusal").textContent = mouthing.refusal
      this.element("harbor-signed").textContent = JSON.stringify({
        source: mouthing.source, gauge: mouthing.gauge.source, ...signed
      }, null, 2)
    }
    const encoded = JSON.stringify(reading)
    if (this.aperture.dataset.architectureReading !== encoded)
      this.aperture.dataset.architectureReading = encoded
    if (!redraw && !furnishing && reading.mode === "civic" && reading.section === "letters") {
      const status = this.element("architecture-status")
      if (status.textContent !== reading.status) status.textContent = reading.status
      return
    }
    if (furnishing) this.aperture.dataset.furnishingReading = JSON.stringify(furnishing)
    const panel = this.element("architecture")
    for (const tools of panel.querySelectorAll("[data-architecture-tools]"))
      tools.hidden = tools.dataset.architectureTools !== reading.mode
    for (const tools of panel.querySelectorAll("[data-architecture-section]"))
      tools.hidden = tools.dataset.architectureSection !== (furnishing ? "furnishing" : reading.section)
    this.element("furnishing-tables").hidden = furnishing?.mode !== "tables"
    this.element("furnishing-gauge").hidden = furnishing?.mode !== "gauge"
    const previous = this.furnishingHistory.at(-1)?.previous?.source.mode
    const priorLabel = {toy: "Rail THREE", tables: "Table Regards", gauge: "prior Gauge"}[previous]
    const returnLabel = priorLabel ?? (reading.seat ? "Seat-back" : "held Regarding")
    this.element("toy-return").textContent = `Return to ${returnLabel}`
    if (furnishing?.mode === "tables") {
      panel.querySelector('[data-architecture="furnishing-side"]').setAttribute("aria-pressed", String(furnishing.side === "B"))
      const stages = ["door", "four", "within", "table"]
      for (const choice of panel.querySelectorAll('[data-architecture="furnishing-table-course"]')) {
        choice.disabled = choice.dataset.value !== stages[stages.indexOf(furnishing.tableStation) + 1]
        choice.setAttribute("aria-pressed", String(choice.dataset.value === furnishing.tableStation))
      }
      const up = panel.querySelector('[data-architecture="furnishing-upbearing"]')
      up.disabled = furnishing.tableStation !== "table"
      up.textContent = furnishing.tableUp ? "Return to preceding Table Regard" : "45° UP TOWARD right"
      this.element("table-course-reading").textContent = furnishing.tableUp ?
        "Four underside support marks and XT WEDGING. Named contact and load path remain open." : ""
    }
    for (const choice of panel.querySelectorAll("[data-architecture=bellows-hold]"))
      choice.setAttribute("aria-pressed", String(choice.dataset.value === reading.hold))
    for (const station of panel.querySelectorAll("[data-architecture=bellows-station]"))
      station.disabled = reading.hold === "through"
    for (const receiver of panel.querySelectorAll("[data-architecture=bellows-receiver]"))
      receiver.disabled = reading.hold === "toward"
    if (reading.mode === "civic") {
      panel.querySelector('[data-architecture="civic-ribbon"]').disabled = !reading.cob?.ribbon_ready
      panel.querySelector('[data-architecture="elect-draft"]').disabled = !reading.eligible || !reading.draft?.trim()
      if (reading.section === "gallery" && this.element("gallery-draft").value !== reading.draft)
        this.element("gallery-draft").value = reading.draft
    }
    if (reading.section === "coiling") {
      const trial = reading.filed_trial
      const intervals = reading.signed_intervals.map(({first, last, from, toward, developed, chord}) =>
        `/${first} → /${last} · local Snail ${from.point.map(x => x.toFixed(6)).join(", ")} to ${toward.point.map(x => x.toFixed(6)).join(", ")} · analytic developed ${developed.toFixed(9)} · spatial chord ${chord.toFixed(9)} source extents`)
      const trialPoints = trial[`corners_${reading.chart}`].map(corner => `[${corner.map(x => x.toFixed(6)).join(", ")}]`)
      const text = [
        ...intervals, reading.reference,
        `${trial.source} · finite prepared trial · View ${reading.chart} · ${trialPoints.join(" → ")} · ordered normal [${trial[`ordered_normal_${reading.chart}`]}]`,
        `Footprint margin ${trial.prepared_footprint_margin.toFixed(9)} source extents · A↔B inverse residual ${trial.inverse_residual.toExponential(2)}`,
        "FROM STANDING and FOR INTERPOLATIONING mounting · YELLOW. Snail-to-Harbor fit and inverse await signed operands."
      ].join(" · ")
      const output = this.element("coiling-measure")
      if (output.textContent !== text) output.textContent = text
      this.element("coiling-measure-source").href = trial.filing
      this.element("coiling-referencing").textContent = reading.fashionable.length ?
        `Prepared RE-REFERENCING · ${reading.hold.toUpperCase()} held · ${reading.fashionable.join(" and ").toUpperCase()} available.` :
        reading.condition === "prepared-reclasp" ? "Prepared RE-CLASPING · selected stations retained." : ""
    }
    if (reading.mode === "framing") {
      panel.querySelector('[data-architecture-tools="framing"] > [data-architecture="side"]')
        .setAttribute("aria-pressed", String(reading.side === "B"))
      const atlas = reading.atlas
      const focus = atlas && atlas.focus+":"+atlas.door
      if (this.atlasFocus!==focus) {
        this.atlasFocus=focus
        this.updateSelection()
      }
      if (!atlas) {
        this.element("atlas-back").hidden = true
        this.atlasScroll = null
      }
      this.element("pairs").hidden = atlas?.focus !== "pairs"
      if (atlas?.focus==="pairs") this.renderSeatPairs(this.architecture.source.atlas.pairs,atlas.index)
      const embodying = this.element("embodying")
      embodying.hidden = atlas?.focus !== "embodying"
      if (!embodying.hidden) {
        const {input,plane} = atlas.embodying
        for (const button of embodying.querySelectorAll("[data-embody-contact]")) {
          button.disabled = !plane
          button.setAttribute("aria-pressed",String(input.active.includes(button.dataset.embodyContact)))
        }
        for (const button of embodying.querySelectorAll('[data-architecture="atlas-embodying-plane"]')) {
          button.disabled = !plane
          button.setAttribute("aria-pressed",String(Number(button.dataset.value) === input.plane))
        }
      }
      this.element("decoder").hidden = atlas?.focus !== "gallery"
      const centerTrial = this.element("atlas-center")
      centerTrial.hidden = atlas?.focus !== "circle"
      centerTrial.setAttribute("aria-pressed",String(Boolean(this.architecture?.centerTrial)))
      this.element("atlas-detail").hidden = !atlas
      for (const button of panel.querySelectorAll('[data-architecture="atlas-focus"],[data-architecture="atlas-view"]'))
        button.setAttribute("aria-pressed",String(button.dataset.value===(button.dataset.architecture==="atlas-focus"?atlas?.focus:atlas?.aspect)))
      if (atlas) {
        const set = (name,value)=>{
          const el=this.element("atlas-"+name)
          if(el.textContent!==value) el.textContent=value
        }
        const motions=this.element("atlas-motions")
        motions.hidden=!atlas.motion
        for (const b of motions.querySelectorAll('[data-architecture="atlas-motion"]'))
          b.setAttribute("aria-pressed",String(b.dataset.value===atlas.motion))
        motions.querySelector('[data-architecture="atlas-target"]').textContent=atlas.zoomTarget?"Frame assembly":"Frame target"
        set("title",atlas.title+" · Chart "+atlas.chart)
        set("note",atlas.note)
        set("sources",atlas.bindings.map(b=>b.id+" ["+b.point.map(n=>n.toFixed(3)).join(", ")+"] · "+b.source).join("\n"))
        for (const b of panel.querySelectorAll('[data-architecture="atlas-step"]')) {
          b.hidden=atlas.index===null
          b.disabled=atlas.focus==="cards" && (b.dataset.value==="1"?atlas.index===9:atlas.index===0)
        }
      }
      const room = this.element("room-reference")
      this.element("wall-panel").hidden = !reading.seat?.wall
      const trial = this.architecture.wallTrial
      this.element("wall-frame").hidden=!trial
      if (!trial) this.element("wall-locator").textContent=""
      if (trial) {
        const out = this.element("wall-result")
        const summary = describeWall(trial,reading.side)
        if (out.textContent !== summary) out.textContent = summary
      }
      room.hidden = !reading.seat?.reference
      if (room.hidden) {
        room.open = false
        for (const name of ["unit","six","range"]) this.element("room-"+name).value = ""
      }
      this.element("seat-receivers").hidden = !reading.seat || !this.context?.native_iii.receipt
      for (const choice of panel.querySelectorAll('[data-architecture="seat-receiver"]')) {
        const receiver = reading.seat?.receivers[Number(choice.dataset.value)]
        choice.setAttribute("aria-pressed", String(Boolean(receiver && reading.seat.pocket === receiver.key)))
      }
      panel.querySelector('[data-architecture="seat-return"]').disabled = !this.architecture.seatReading
      this.renderTableReference(reading)
      this.element("on-on-return").disabled = !reading.readback && !reading.pair && !reading.table_reference
      const reciprocal = this.element("on-on-reciprocal")
      reciprocal.disabled = !reading.readback || Boolean(reading.closure)
      reciprocal.textContent = reading.readback?.side === "B" ? "Regard FROM HERE" : "Regard FROM OVER ACROSS"
      this.element("on-on-scan").disabled = !reading.readback
      this.element("on-on-sound").disabled = !reading.readback || Boolean(reading.closure)
      this.element("on-on-tone").disabled = this.element("on-on-sound").disabled
      if (!reading.readback) this.element("on-on-sound-reading").textContent = ""
      const weighting = reading.readback?.weighting
      const weightOutput = this.element("on-on-weighting")
      weightOutput.hidden = !weighting
      if (weighting) {
        const {machine_piece, cob, conjoint} = weighting.reference
        const {side, station, conditioning} = weighting.regarding
        weightOutput.textContent = `${weighting.affordmenting} Weighting · Machine Piece ${machine_piece} · COB ${cob} · ` +
          `Conjoint ${conjoint}. Prepared Regarding · View ${side} · Bar station ${station} · ` +
          `${conditioning.join(" · ")}.`
      } else {
        weightOutput.textContent = ""
      }
      this.element("on-on-scan-reading").hidden = !reading.scan
      this.element("on-on-scan-reading").textContent = reading.scan ? `${reading.scan.source}. ${reading.scan.refusal}` : ""
      if (reading.section === "on-on") {
        this.renderClosure(reading)
        const {bar, eye, light, half, piton} = reading.instrument
        const appointed = bar.what_for
        const hit = sight => sight.hit ? `${sight.hit.inside ? "within face" : "outside face"} ` +
          `at ${formatValue(sight.hit.point)} · t ${formatValue(sight.hit.parameter)}` : "parallel"
        const receivers = reading.readback?.receivers.map(receiver =>
          `${receiver.office} ${receiver.finite ? "finite hit" : "finite refusal"} at ${receiver.source}`)
        const projection = reading.readback?.succeeding_projection
        this.element("on-on-detail").textContent = `${bar.source}. Eye ${hit(eye)}. ` +
          `Projectioning Light ${hit(light)}. Table HALF ${half.extent}. ` +
          (receivers ? `View ${reading.readback.side} · Bar purchase ${reading.readback.purchase_side}. ` +
            `${receivers.join(". ")}. Mounted passage held. ` : "") +
          (projection ? `Successor ${projection.source} · Tail ${projection.finite ? "finite hit" : "finite refusal"}. ` : "") +
          `Footing ${reading.occupied.segment_a} meets ${reading.occupied.segment_b}. ${piton.refusal} ` +
          `PITTONING PIVOTING ON-ON BAR · What-FOR upon What-FOUR · ${appointed.extents.letter_extents}/${appointed.extents.bar_extents} · middle ${appointed.middle.glyph}${appointed.middle.index} at ${formatValue(appointed.pivot)} · ` +
          "ordered Bar-to-Letter measure and PITON mount remain YELLOW."
      }
      if (reading.infrastructure) this.renderFramingCourse(panel, reading)
      const seventhReading = this.element("seventh-reading")
      const seventh = reading.seventh
      seventhReading.hidden = !seventh
      seventhReading.textContent = seventh ?
        `CUBICAL elevation ${seventh.cubical.elevation.toFixed(8)}° · View ${reading.side} · ` +
        `ZERO ${seventh.zero.qualified ? "registered" : "refused"} · ` +
        `SEVENTH material remainder ${seventh.remainder.available.toFixed(9)}` : ""
      this.element("coiling-alternatives").hidden = reading.condition !== "unclasped"
      panel.querySelector('[data-architecture="successor-floor"]').disabled = !reading.ceiling?.prepared || !reading.preparedCount
      for (const choice of panel.querySelectorAll("[data-architecture=successor-pocket]"))
        choice.setAttribute("aria-pressed", String(Boolean(reading.pockets?.[Number(choice.dataset.value)]?.elected)))
      for (const choice of panel.querySelectorAll("[data-architecture=successor-office]"))
        choice.setAttribute("aria-pressed", String(choice.dataset.value === reading.electedOffice))
      this.element("ceiling-fashioning").hidden = reading.electedOffice !== "nextApproachingCeiling"
      this.element("ceiling-reading").textContent = this.architecture.ceilingRefusal ??
        (reading.prospect ? `Held Stringing · ${reading.prospect.section.road}. Mounted Closure and same-Door entry remain open.` : "")
      for (const control of panel.querySelectorAll("[data-architecture=coiling-shift]"))
        control.disabled = control.dataset.value.startsWith(`${reading.hold}:`)
      for (const control of panel.querySelectorAll("[data-architecture=coiling-hold]"))
        control.setAttribute("aria-pressed", String(control.dataset.value === reading.hold))
      const draftInput = this.element("native-string")
      const draft = reading.material
      if (draft && !this.localDraftEdited && draftInput.dataset.readRevision !== draft.draft_revision) {
        draftInput.value = draft.draft
        draftInput.dataset.readRevision = draft.draft_revision
      }
      draftInput.disabled = !draft?.eligible && !this.element("ninth-draft")
      const sourceReading = this.element("native-string-source")
      const source = draft?.elected_source ?? draft?.draft_source
      sourceReading.hidden = !source
      sourceReading.textContent = source ? `${source.label} · ${source.revision}` : ""
      panel.querySelector('[data-architecture="stringing-save"]').disabled = !draft?.eligible
    }
    panel.querySelector('[data-architecture="return"]').hidden = false
    panel.querySelector('[data-architecture="profile"]').setAttribute("aria-pressed", String(reading.profile))
    this.element("architecture-status").hidden = false
    const status = furnishing?.status ?? reading.status
    if (this.element("architecture-status").textContent !== status)
      this.element("architecture-status").textContent = status
    if (redraw) this.invalidate()
  }

  renderFramingCourse(panel, reading) {
    const {side, chronology, chronologyOrder, corner, infrastructure} = reading
    const course = this.element("framing-course")
    course.hidden = !corner
    panel.querySelector('[data-architecture="framing-course-order"]')
      .setAttribute("aria-pressed", String(chronologyOrder === "reverse"))
    this.element("framing-course-status").textContent = chronology.length ?
      `Chart ${side} · ${chronologyOrder} Regarding of ${chronology.length} source TURNs.` :
      `Chart ${side} · ${chronologyOrder} Regarding · no signed TURN in this Holding.`
    this.element("framing-history").replaceChildren(...chronology.map(entry => {
      const row = document.createElement("li")
      row.textContent = `TURN ${entry.turn} · ${entry.source ?? "signed source"} · ${entry.point_office} ${formatValue(entry.regard_point)}`
      return row
    }))

    const {bar, piton, prepared_pinning, axle, fixed_optics, issuing, head, retained_purchase, six_return, tone_profile} = infrastructure
    const face = sight => {
      if (!sight.hit) return "no plane incidence"
      return sight.hit.inside ? "finite hit" : "finite miss"
    }
    this.element("janusite-bar").textContent =
      `Prepared PINNING HALF ${formatValue(prepared_pinning.half)}. ` +
      `Bar ${bar.source} · ${formatValue(bar.endpoints)}. ${piton.source}. ${piton.refusal} ` +
      `JANUSITE Rodding (provisional) · signed floor coupon · ${formatValue(axle.width)} u axle, ` +
      `${formatValue(axle.bore)} u bore, Y ${formatValue(axle.axial_interval)}. Loaded axle and annular Folder contact held.`
    this.element("janusite-optics").textContent =
      `Fixed Eye · ${face(fixed_optics.eye)}. Fixed Light · ${face(fixed_optics.light)}. ` +
      "Mounted WIDTH, original installed Screen and succeeding angular readback held."
    this.element("janusite-purchase").textContent = (retained_purchase ?
      `${retained_purchase.phase} opening purchase · TURN ${retained_purchase.opening}. ` :
      head ? `Prepared Head · ${head}. ` : "Head awaits the signed opening. ") +
      `Prepared Wall comparison · ${issuing.wall}. The installed Back Wall and Sleeve joint remain held.`
    this.element("janusite-return").textContent =
      `${six_return.extent} extents through HERE ${formatValue(six_return.center)}. Signed owner-local endpoints held. ` +
      `Groundward TOWARD Ceiling ${formatValue(infrastructure.groundward_to_ceiling)}.`
    this.element("janusite-tone").textContent =
      `${tone_profile.elected ? "Elected" : "Default"} local comparison profile · ${tone_profile.hz} Hz. ` +
      "The signed SEVENTH comparison and operative RE-SOUNDING have separate elections."
  }

  renderClosure(reading) {
    const closure = reading.closure
    const tools = this.element("closure-tools")
    tools.hidden = !closure
    this.element("open-closure").disabled = !reading.readback || Boolean(closure)
    this.element("on-on-back").disabled = Boolean(closure)
    this.element("on-on-ahead").disabled = Boolean(closure)
    if (!closure) return

    for (const button of tools.querySelectorAll('[data-architecture="closure-hold"]')) {
      button.disabled = closure.reclasp
      button.setAttribute("aria-pressed", String(button.dataset.value === closure.hold))
    }
    for (const button of tools.querySelectorAll('[data-architecture="closure-shift"]'))
      button.disabled = closure.reclasp || button.dataset.value.startsWith(`${closure.hold}:`)
    tools.querySelector('[data-architecture="closure-reclasp"]').disabled = closure.reclasp
    tools.querySelector('[data-architecture="closure-half"]').disabled = !closure.selected || closure.half === 2
    for (const button of tools.querySelectorAll('[data-architecture="closure-arrange"]'))
      button.setAttribute("aria-pressed", String(button.dataset.value === closure.arrangement))
    for (const button of tools.querySelectorAll('[data-architecture="closure-facet"]'))
      button.disabled = !closure.sequence
    for (const button of tools.querySelectorAll('[data-architecture="closure-head"]')) {
      button.hidden = !closure.body_regard
      button.setAttribute("aria-pressed", String(Number(button.dataset.value) === closure.head_turn))
    }
    tools.querySelector('[data-architecture="closure-body"]').setAttribute("aria-pressed", String(closure.body_regard))
    const sequence = closure.sequence
    const body = closure.encompassing.body
    const neighbour = sequence?.trial_neighbour
    const pocketing = sequence?.pocketing
    const course = pocketing?.parent ? `FROM WITHIN ${pocketing.parent}` :
      pocketing ? `${pocketing.standing} ALONGSIDE WITH ${pocketing.approaching}` : ""
    this.element("closure-sequence").textContent = closure.body_regard ?
      `Seat Cushion and Windbag · issued extent FOR OUT-Reading ${formatValue(body.issued_extent)} · ` +
        `retained Road ${formatValue(body.remaining_road)}. Mounted pressure transfer remains open.` :
      closure.facet_direction ?
      "Reciprocal finite facet comparison. Displaced incidence refuses. Occupied passage remains open." :
      sequence ? `${course}. Standing ${sequence.standing.address} · HALF ${formatValue(sequence.standing.interval)}. ` +
        `THROUGHBY ${sequence.incoming.address} · HALF ${formatValue(sequence.incoming.interval)}. ` +
        `Trial swept bounds separate from ${sequence.sweep.nearest_stock.id} by ${formatValue(sequence.sweep.nearest_stock.bound_separation)}. ` +
        (neighbour.translation_clear ? "Prepared neighbour clear of this translation. " :
          `Prepared neighbour contacts over ${formatValue(neighbour.contact_interval)}. `) +
        "The installed Standing pose remains open." : ""
    const carrier = closure.fit.carriers[closure.selected]
    const letterControl = this.element("closure-letter")
    const {letters, road, inscriptions, inherited_entry: entry} = closure.encompassing
    if (letterControl.dataset.registration !== road.registration) {
      letterControl.dataset.registration = road.registration
      letterControl.replaceChildren(...letters.map(letter => {
        const option = document.createElement("option")
        option.value = letter.index
        option.textContent = `${letter.word} · ${letter.letter}${letter.index}`
        return option
      }))
    }
    letterControl.value = closure.letter
    const letter = letters.find(item => item.index === closure.letter)
    const side = closure.side.toLowerCase()
    this.element("closure-letter-reading").textContent = `${letter.id} · ${road.identity} · ${closure.side} ` +
      `Toes ${formatValue(letter.toes[side])} · glyph ${formatValue(letter.glyph[side])}. ` +
      `Projected glyph ${formatValue(letter.projected_glyph)}. ${inscriptions.join(" · ")}. ` +
      (entry.prepared ? `Native entry prepared · ${entry.stage}.` : entry.refusal)
    const stations = closure.relations.map(at => at.index).join(" → ")
    const light = closure.light.crossing
    const boundary = closure.receiving_boundary
    const fixedLight = boundary.light.incidence
    const passage = boundary.passage
    const stock = passage.support.stock_candidates[0]
    const piece = boundary.support.machine_piece
    const {near, far, monitor_near: monitor, reliable_four: four} = piece.aperture_widths.faces
    const nearSpan = near.signed_ray_span
    const spanReading = nearSpan === null ? "paired forward NEAR span held" :
      `signed NEAR ray span ${nearSpan.toFixed(4)} u`
    const chart = closure.side.toLowerCase()
    const ceiling = boundary.shared.ceiling.receiving_normal[chart]
    const flooring = boundary.shared.flooring.receiving_normal[chart]
    const mouthReading = !fixedLight ? "parallel to the trial mouth" :
      fixedLight.parameter <= 0 ? "meets the trial mouth plane behind its origin" :
        !fixedLight.inside ? "passes outside the finite trial mouth" :
          "reaches the finite trial mouth"
    this.element("closure-reading").textContent = `FROM HERE ${formatValue(closure.from_here)}. ` +
      `Native relations ${stations}. ${closure.reclasp ? "RE-CLASPING prepared." : `Holding ${closure.hold.toUpperCase()}.`} ` +
      (carrier ? `Centered trial ${carrier.address} clears with margins ${formatValue(carrier.margins)}. ` : "Both occupied trial sections share this inlet. ") +
      `HALF ${closure.half} · local ${formatValue(closure.light.local_height)}. ` +
      `Light ${light?.parameter < 0 ? "reaches the Crossing plane behind its origin" : "awaits a qualified forward receiver"}. ` +
      `${boundary.door.id} · Ceiling Closure ${formatValue(ceiling)} · approaching Floor ${formatValue(flooring)}. ` +
      `Independent Light ${mouthReading}. ` +
      `Nearest named stock ${closure.fit.nearest_stock.id} · bounds separation ${formatValue(closure.fit.nearest_stock.bound_separation)}. ` +
      `Surveyed threshold to inlet rise ${formatValue(passage.survey.inlet_rise)}. ` +
      `Nearby Collar stock ${stock.id} · bound separation ${formatValue(stock.bound_separation)}. ` +
      `Registered widths · NEAR ${near.width.toFixed(2)} u · FAR ${far.width.toFixed(2)} u · ` +
      `Monitor stock at S-E-A-M at TWO ${monitor.width.toFixed(2)} u · reliable FOUR ${four.width.toFixed(2)} u · ${spanReading}. ` +
      `${piece.appointment} · signed loaded Needle–Collar–receiver purchase and successor receipt remain open.`
    const read = this.architecture?.closureOutReading
    if (read) {
      const displacement = read.offsets?.map(row => formatValue(row.vector)).join(" / ")
      this.element("closure-reading").textContent += read.status === "refused"
        ? ` ${read.operation} held · unchanged Footing Return · ${read.reason}`
        : ` ${read.operation} · registered chart ${read.chart} · signed Footing delta ${displacement} EX-TENTS · prepared only.`
    }
  }

  closeArchitecture(restorePresentation = true) {
    this.architectureRequest = null
    if (!this.architecture) return
    this.closeFurnishing(false, true)
    if (this.architecture.section === "on-on") this.resetOnOn()
    this.resetEmbodying()
    const group = this.architecture.group
    group.removeFromParent()
    discard(group)
    this.architecture = null
    if (this.atlasFocus) {
      this.atlasFocus=null
      this.updateSelection()
    }
    this.clearWall()
    this.element("room-reference").open = false
    for (const name of ["unit","six","range"]) this.element("room-"+name).value = ""
    const prior = this.architecturePrior
    this.architecturePrior = null
    if (restorePresentation && prior.theatre !== "machine") this.showTheatre(prior.theatre)
    if (prior.ninth) this.ninthInscription.mesh.visible = true
    if (prior.ribbon && this.ribbonPreview) this.ribbonPreview.group.visible = true
    this.model.view = prior.view
    const panel = this.element("architecture")
    for (const tools of panel.querySelectorAll("[data-architecture-tools]")) tools.hidden = true
    panel.querySelector('[data-architecture="return"]').hidden = true
    this.element("architecture-status").hidden = true
    this.element("atlas-back").hidden = true
    this.atlasScroll = null
    delete this.aperture.dataset.architectureReading
    this.invalidate()
  }

  closeRibbon(restorePresentation = true) {
    if (!this.ribbonPreview) return
    this.cancelRibbonPurchase()
    this.ribbonPreview.destroy()
    this.ribbonPreview = null
    this.lastRibbonPurchase = null
    this.ribbonOpticalView = null
    const prior = this.ribbonPrior
    this.ribbonPrior = null
    if (restorePresentation && prior.theatre !== "machine") this.showTheatre(prior.theatre)
    if (prior.ninth) this.ninthInscription.mesh.visible = true
    this.model.view = prior.view
    const panel = this.element("ribbon")
    panel.querySelector('[data-ribbon="prepare"]').disabled = !this.context?.ribbon_available
    this.element("ribbon-controls").hidden = true
    this.element("ribbon-status").textContent = "Returned to the prior Bearing and exact native Standing."
    delete this.aperture.dataset.ribbonPreview
    delete this.aperture.dataset.ribbonReading
    this.invalidate()
  }

  purchaseRibbon(event) {
    const preview = this.ribbonPreview
    if (!preview) return false
    const drag = this.ribbonDrag
    if (event.type === "pointerdown" && event.target === this.canvas && event.isPrimary && event.button === 0 && !drag) {
      const purchase = preview.purchase(event, this.canvas, this.camera)
      if (!purchase) return false
      this.ribbonDrag = {id: event.pointerId, ...purchase}
      this.lastRibbonPurchase = this.ribbonDrag
      this.aperture.setPointerCapture(event.pointerId)
    } else if (drag?.id !== event.pointerId) return false
    else if (event.type === "pointermove") preview.drag(drag, event, this.canvas, this.camera)
    else if (event.type === "pointerup") this.ribbonDrag = null
    else this.cancelRibbonPurchase()
    this.renderRibbon()
    return true
  }

  cancelRibbonPurchase() {
    if (!this.ribbonDrag) return
    const {id, previous} = this.ribbonDrag
    this.ribbonDrag = null
    this.lastRibbonPurchase = null
    this.ribbonPreview.move(previous[0])
    if (this.aperture.hasPointerCapture(id)) this.aperture.releasePointerCapture(id)
    this.renderRibbon()
  }

  renderRibbon() {
    const preview = this.ribbonPreview
    const reading = preview.reading(this.lastRibbonPurchase)
    const panel = this.element("ribbon")
    panel.querySelector('[data-ribbon="optics"]').setAttribute("aria-pressed", String(preview.optics.visible))
    panel.querySelector('[data-ribbon="raised"]').setAttribute("aria-pressed", String(reading.raised))
    for (const direction of ["draw", "push"])
      panel.querySelector(`[data-ribbon="${direction}"]`).disabled = reading.raised
    this.aperture.dataset.ribbonReading = JSON.stringify(reading)
    this.element("ribbon-reading").textContent =
      `${reading.phase} · signed bounds ${reading.limits.map(x => x.toFixed(3)).join(" / ")} · ` +
      `developed ${reading.developed.toFixed(6)} · chord ${reading.chord.toFixed(6)} · ` +
      `axial ${reading.axial.toFixed(6)} · projected ${reading.projected.toFixed(6)}.`
    this.element("ribbon-status").textContent = reading.raised
      ? `Raised RIBBON refused · Monitor ${reading.stock["cb:monitor"].toFixed(9)} · Glass ${reading.stock["cb:glass"].toFixed(9)}.`
      : preview.optics.visible
        ? `Neutral Eye hits ONE and misses TWO. Aimed Eye hits TWO and misses ONE. The independent Light goes to the Slate. ` +
          `Trial lip margin ${Math.min(...preview.source.lip.comparisonMargins.flat()).toFixed(6)}. Mounted lip remains open.`
        : "Detached RIBBON and prepared T · width .36 · comparison thickness .02 · TURN 0. Drag the ribbon or T to take Purchase."
    this.invalidate()
  }

  toggleCobBearing() {
    if (this.bearingView) {
      this.restoreBearing()
      return
    }
    const [from,toward] = this.things.get("pointingable").registration.optical_comparison
    this.bearingView = this.viewFrom(from,toward)
    this.aperture.dataset.outBearing = "bodily-cob"
    this.element("cob-bearing").textContent = "Return to prior Bearing"
    this.invalidate()
  }

  viewFrom(eye, center) {
    this.roundabout?.release()
    const view = this.model.view
    const original = {...view, center:view.center.clone()}
    view.center.copy(vector(center))
    const sight = vector(eye).sub(view.center)
    view.range = sight.length()
    view.zoom = 1
    view.yaw = Math.atan2(sight.x,sight.z)
    view.elevation = Math.asin(sight.y/view.range)
    return original
  }

  showTheatre(mode) {
    if (!this.theatre) return
    if (mode !== "machine") this.closeArchitecture(false)
    if (mode !== "machine") this.closeRibbon(false)
    if (mode !== "machine" && this.ninthInscription?.mesh.visible) this.closeNinthInscription()
    if (mode === "machine" && this.theatreView) {
      this.model.view = this.theatreView
      this.theatreView = null
    } else if (mode !== "machine" && !this.theatreView) {
      this.theatreView = {...this.model.view, center: this.model.view.center.clone()}
      const initial = this.model.initial
      this.model.view = {...initial, center:initial.center.clone()}
    }
    if (mode === "through-ninth") {
      const perch = this.things.get("ninth-perch").registration.perch
      this.viewFrom(perch.optics.eye.from, perch.optics.eye.toward)
    } else if (mode !== "machine" && this.theatreMode === "through-ninth") {
      const initial = this.model.initial
      this.model.view = {...initial,center:initial.center.clone()}
    }
    this.theatreMode = mode
    this.theatre.show(mode)
    this.stageLight.visible = mode === "machine"
    for (const drawing of [this.nativeCross, this.comparisonMesh, this.inauguralDrawing]) {
      if (drawing) drawing.visible = mode === "machine"
    }
    this.aperture.dataset.theatre = mode
    for (const button of this.element("theatre").querySelectorAll("[data-theatre]"))
      button.setAttribute("aria-pressed", String(button.dataset.theatre === mode))
    const reading = this.element("theatre-status")
    reading.hidden = mode === "machine"
    reading.textContent = {
      empty: "8 × 8 × 8 Snailhouse · FOUR FROM HERE · FOUR OVER ACROSS",
      cutaway: this.data.theatre.cutaway.refusal,
      "through-ninth": "Seated Eye through the mounted NINTH to the signed EIGHTH target.",
      contraption: "6 × 6 × 6 Contraptioning geometry within the Snailhouse",
      gallery: "Eight opening slices and the surveyed Doors. Fitted receivers have their own qualification.",
      bellows: "Signed Bellows section at the retained CAB. Outer-rim mounting remains open."
    }[mode] ?? ""
    this.updateSelection()
  }

  openUnderstage(focus) {
    const room = this.element("understage")
    if (!room) return
    if (!this.understagePrior) {
      const view = this.model.view
      this.understagePrior = {view: {...view, center: view.center.clone()}, selected: this.selected, focus}
    }
    room.open = true
    room.querySelector("summary").focus({preventScroll: true})
  }

  understageAction(action) {
    const room = this.element("understage")
    if (action.startsWith("corner-")) return this.fourCrossingAction(action.slice(7))
    if (action === "return") {
      this.fourCrossingAction("return")
      this.docenting?.clearGlass()
      if (this.docenting?.standEntering) return this.docenting.leaveStand(() => this.understageAction("return"))
      if (this.docenting?.entering) return this.docenting.leave(() => this.understageAction("return"))
      if (this.ninthNavigation) this.finishNinthView()
      const prior = this.understagePrior
      this.understagePrior = null
      this.element("architecture").open = false
      this.closeArchitecture()
      room.open = false
      const restore = () => {
        if (prior) this.model.view = prior.view
        this.invalidate()
        const returnFocus = prior?.focus ?? room.querySelector("summary")
        returnFocus.focus({preventScroll: true})
      }
      if (prior?.selected && prior.selected !== this.selected) this.select(prior.selected, false, restore)
      else restore()
      return
    }
    if (!this.understagePrior) this.openUnderstage(room.querySelector("summary"))
    if (action === "cross") return this.select("projectioning-crossing")
    if (action === "mixing") return this.select("gallery-floor")
    if (action === "draft") return this.element("draft-edit").click()
    if (action === "material-regard") return this.nativeAction(action, {
      pivot: this.element("purchase-pivot").valueAsNumber
    })
    this.element("architecture").open = true
    if (action === "optics") return this.architectureAction("open", "glass")
    this.architectureAction("open", "framing", "diorama", undefined, () => {
      if (action === "seat") this.architectureAction("framing-seat")
      else this.furnishingAction("furnishing-open", action)
    })
  }

  fourCrossingAction(corner) {
    const output = this.element("four-crossing-reading")
    if (!output) return
    const request = this.fourCrossingRequest = Symbol()
    if (corner === "return") {
      const prior = this.fourCrossingPrior
      this.fourCrossingPrior = null
      this.fourCrossingCorner = null
      delete output.dataset.reading
      if (!prior) return
      const restore = () => {
        this.model.view = prior.view
        this.invalidate()
        prior.focus.focus({preventScroll: true})
        output.textContent = "Entering Regarding restored"
      }
      if (prior.selected === this.selected) restore()
      else if (prior.selected) this.select(prior.selected, false, restore)
      else {
        this.sendPreference("at-rest-docenting-clear", {}, reply => {
          if (this.fourCrossingRequest !== request) return
          if (reply.refusal) {
            this.fourCrossingPrior = prior
            output.textContent = reply.refusal
            return
          }
          this.acceptReply(reply)
          restore()
        })
      }
      return
    }

    const cameraView = corner === "table-camera"
    const selectedCorner = cameraView ? this.fourCrossingCorner ?? "lower-left" : corner
    const chart = this.element("four-crossing-chart").value
    this.fourCrossingPrior ??= {
      view: {...this.model.view, center: this.model.view.center.clone()},
      focus: document.activeElement, selected: this.selected
    }
    const elect = () => {
      if (request !== this.fourCrossingRequest) return
      const context = this.context
      this.sendPreference("at-rest-four-crossing", {
        corner: selectedCorner, chart, revision: this.root.dataset.build, source: context.selected.source
      }, ({reading, refusal}) => {
        if (request !== this.fourCrossingRequest || context !== this.context) return
        if (!reading) {
          output.textContent = refusal
          return
        }
        this.fourCrossingCorner = reading.selected.corner
        const registration = reading.mounted_registration
        if (cameraView) {
          const {origin, target} = registration.aimed.render
          this.viewFrom(origin, target)
        } else {
          this.viewFrom(reading.render.origin, reading.render.target)
        }
        output.dataset.reading = JSON.stringify(reading)
        output.textContent = cameraView
          ? tableCameraAccount(registration, "FOUR Crossing") +
            ` ${reading.selected.corner} marks an independent entrance at ${formatValue(reading.selected.from)}. Returned Camera ${formatValue(registration.mount.returned_origin)} in native A.`
          : reading.chart + " · " + reading.selected.corner + " · " + reading.regard.office +
            " · ZEROETH " + formatValue(reading.zeroeth.from) + " → " + formatValue(reading.zeroeth.toward)
        this.invalidate()
      })
    }
    if (this.selected !== "projectioning-crossing") this.select("projectioning-crossing", false, elect)
    else elect()
  }

  cancelDoorGesture() {
    const contact = this.doorContact
    if (!contact) return
    this.doorContact = null
    if (this.aperture.hasPointerCapture(contact.id)) this.aperture.releasePointerCapture(contact.id)
  }

  doorGesture(event) {
    const {type, pointerId: id} = event
    const contact = this.doorContact
    const context = this.context
    const selected = context?.selected
    const rect = this.canvas.getBoundingClientRect()
    const point = () => [600 * (event.clientX - rect.left) / rect.width, 600 * (event.clientY - rect.top) / rect.height]

    if (contact) {
      if (id !== contact.id) {
        if (type === "pointerdown") this.cancelDoorGesture()
        return true
      }
      if (type === "pointermove") return true
      this.cancelDoorGesture()
      if (type === "pointerup" && contact.context === context) {
        const toward = point()
        if (Math.hypot(toward[0] - contact.from[0], toward[1] - contact.from[1]) > 5) {
          this.nativeAction("door-sweep", {...contact.binding, from: contact.from, toward})
        }
      }
      return true
    }

    if (type !== "pointerdown" || !event.isPrimary || event.button !== 0 || event.target !== this.canvas ||
        !selected?.door_receiver || !["within", "rooming"].includes(this.native.phase) ||
        this.architecture || this.roomingRegard || !this.hitIds(event).includes(selected.id)) return false

    const hit = this.ray.intersectObject(this.meshes.get(selected.id), true).find(hit => !hit.object.material.isLineMaterial && hit.object.isMesh)
    if (!hit) return false
    this.doorContact = {
      id, context, from: point(),
      binding: {door: selected.id, source: selected.source, receiver: selected.door_receiver, contact: hit.point.toArray()}
    }
    this.aperture.setPointerCapture(id)
    return true
  }

  cancelRestepGesture() {
    const swipe = this.restepContact
    if (!swipe) return
    this.restepContact = null
    clearTimeout(swipe.timer)
    if (this.aperture.hasPointerCapture(swipe.id)) this.aperture.releasePointerCapture(swipe.id)
  }

  restepGesture(event) {
    const contact = this.restepContact
    const {type, pointerId: id} = event
    if (contact && contact.id !== id) {
      if (type === "pointerdown") {
        this.cancelRestepGesture()
        if (this.embodiedSweepRequired()) this.docenting?.furnishing?.embodied?.clear()
      }
      return true
    }

    if (!contact && (type !== "pointerdown" || !event.isPrimary || event.button !== 0 ||
        event.target !== this.canvas || !this.context?.restep?.token || this.architecture || this.roomingRegard))
      return false

    const embodied = this.docenting?.furnishing?.embodied
    if (!contact && this.embodiedSweepRequired() && !embodied?.canSweep()) {
      this.element("restep-status").textContent = "Lift and tap the held reference before the native sweep."
      return true
    }
    const rect = this.canvas.getBoundingClientRect()
    const point = [600 * (event.clientX - rect.left) / rect.width, 600 * (event.clientY - rect.top) / rect.height]
    if (type === "pointerdown") {
      if (point[1] > 108) return false
      if (this.reciprocalNinth || this.onOnDrag?.pair) return false
      const swipe = {id, point, context: this.context, view: this.aperture.dataset.view,
        started: event.timeStamp}
      this.restepContact = swipe
      swipe.timer = setTimeout(() => {
        if (this.restepContact !== swipe) return
        swipe.held = true
        this.openUnderstage(this.canvas)
      }, 650)
      this.aperture.setPointerCapture(id)
    } else if (type === "pointermove") {
      if (Math.hypot(point[0] - contact.point[0], point[1] - contact.point[1]) > 8)
        clearTimeout(contact.timer)
    } else {
      this.cancelRestepGesture()
      if (type === "pointerup" && !contact.held && contact.context === this.context &&
          event.timeStamp - contact.started < 650 && !this.reciprocalNinth &&
          contact.view === this.aperture.dataset.view && !this.architecture && !this.roomingRegard &&
          point[1] - contact.point[1] >= 32 &&
          point[1] - contact.point[1] > Math.abs(point[0] - contact.point[0])) {
        this.nativeAction("restep-sweep", {from: contact.point, toward: point})
      } else if (this.embodiedSweepRequired() && !contact.held) {
        embodied?.clear()
      }
    }
    return true
  }

  embodiedSweepRequired() {
    return this.context?.selected?.id === "ninth-perch" &&
      (this.context.embodied_required || this.docenting?.furnishing?.embodied?.required)
  }

  nativeAction(action, data = {}, purchase = null) {
    if (action === "bar-return-find") {
      this.returnFromCross()
      return
    }
    if (action === "bar-release-cross") return this.nativeAction("unlock", {cross_token:this.native.token})
    if (action === "bar-resume-cross") {
      const held = this.native.bar_cross
      if (!held || held.door !== this.selected || this.native.bar?.phase === "locked") return
      for (const [i, input] of ["bar-u", "bar-v"].entries()) this.element(input).value = held.address[i]
      return this.nativeAction("bar-preview", {cross_token:this.native.token})
    }
    if (action === "touch" && (!this.context || this.inauguralTouch)) return
    if (action === "approach-roundabout") {
      this.regardInauguralRoundabout()
      return
    }
    if (action === "reclasp-unstaged") {
      this.closeArchitecture()
      const status=this.element("restep-status")
      const note="PRETEND · RE-CLASPING · AT REST. Material standing retained. No TURN."
      if (status.textContent!==note) status.textContent=note
      return
    }
    if (action === "restep-accessible")
      return this.nativeAction("restep-sweep", {from: [300, 0], toward: [300, 360]})
    if (["material-lock", "restep-sweep"].includes(action) && this.onOnDrag?.pair) return
    if (action === "restep-sweep") {
      if (data.toward[1] <= 300) {
        this.element("restep-status").textContent =
          "Sweep TOWARD HERE from the upper Monitor to strictly below its equator."
        return
      }
      if (this.embodiedSweepRequired()) {
        const handoff = this.docenting?.furnishing?.embodied?.consumeSweep()
        if (!handoff) {
          this.element("restep-status").textContent = "Lift and tap the held reference before the native sweep."
          return
        }
        data.embodied_contact = handoff
      }
      Object.assign(data, {token: this.context?.restep?.token, face: this.reciprocalNinth ? "B" : "A"})
    }
    if (action === "regard-rooming") {
      this.readRooming()
      return
    }
    if (action === "rooming-camera" && this.roomingRegard) {
      this.restoreRoomingRay(false)
      this.roomingRegard.tableCamera = !this.roomingRegard.tableCamera
      this.updateRoomingView()
      return
    }
    if (action === "back-gallery" || (action === "return" && this.roomingRegard)) {
      this.backToGallery()
      return
    }
    if (this.roomingRegard) return
    this.closeArchitecture()
    if (action === "return") {
      this.renderFirstTouch(null)
      if (this.successorView) {
        this.model.view = this.successorView
        this.successorView = null
        this.invalidate()
        if (this.native.successor_pending) this.nativeAction("cancel-successor")
        return
      }
      if (this.nativeView) {
        this.model.view = this.nativeView
        this.nativeView = null
        this.invalidate()
      } else this.act("return")
      return
    }
    const params = {action, ...data}
    if (action.startsWith("bar-")) params.source = this.context.selected?.source
    if (action === "bar-preview") {
      const address = ["bar-u", "bar-v"].map(id => this.element(id).valueAsNumber)
      if (!address.every(Number.isFinite)) {
        this.element("bar-refusal").textContent = "Enter both signed coordinates."
        return
      }
      Object.assign(params, {address, chart: this.element("bar-chart").value, door: this.selected})
    }
    if (action.startsWith("bar-") && action !== "bar-preview") params.ticket = this.native.bar?.ticket
    if (action === "bar-chart") params.chart = this.element("bar-chart").value
    if (action === "bar-find-cross" || action === "bar-reclasp") params.ticket = this.native.token
    if (action === "relinquish-holding") Object.assign(params, {
      challenge: this.native.holding_release_challenge, intent: "relinquish-first-touch"
    })
    if (action === "touch" && !this.nativeView)
      this.nativeView = {...this.model.view, center: this.model.view.center.clone()}
    if (action === "touch") {
      this.renderFirstTouch(null)
      this.inauguralTouch = true
      const mode = {
        "Screen touch": "touch",
        "Screen pointer": "pointer",
        "Touch control": "touch-control",
        "Pointer control": "pointer-control",
        "Keyboard or assistive activation": "keyboard-or-assistive"
      }[purchase?.input] ?? "unmeasured-command"
      params.firstTouchInput = purchase?.monitor ? {
        mode, viewport: purchase.monitor.display, monitor: purchase.monitor.source,
        origin: purchase.origin, ray: purchase.direction
      } : {mode}
    }
    if (action === "pocket") {
      const opening = this.native.opening_pocketing
      if (!opening || opening.door !== this.native.door?.id) return
      Object.assign(params, {
        action: "poof-opening", source: this.context.selected.source,
        door: opening.door, receiver: opening.receiver, address: [0, 0]
      })
    }
    if (action === "successor" && this.native.successor) {
      const address = ["successor-u", "successor-v"].map(id => this.element(id).valueAsNumber)
      if (!address.every(Number.isFinite)) {
        this.element("native-status").textContent = "Enter the two signed coordinates for the next Pocketing."
        return
      }
      const view = this.model.view
      const {door, source} = this.native.successor
      this.successorView = {...view, center: view.center.clone()}
      Object.assign(params, {door, source, placement: "from-within", address})
    }
    if (action === "confirm") Object.assign(params, {
      token: this.native.token, face: this.reciprocalNinth ? "B" : "A"
    })
    const entering=this.context
    this.sendPreference("at-rest-native-iii", params, reply => {
      const current=this.context
      const confirmation = this.element("native-iii").querySelector('[data-native-iii="confirm"]')
      const returnSecondFocus = action === "confirm" && entering.native_iii.successor_pending &&
        !reply.refusal && reply.context?.native_iii?.successor_receipt && current === entering &&
        [confirmation, document.body].includes(document.activeElement)
      if (action === "touch") this.inauguralTouch = false
      if (!reply.refusal && action === "bar-return" && current === entering) {
        this.fiveStation = 24
        this.groundwardLedge?.returnToHere()
      }
      if (reply.context) this.acceptReply({context:reply.context})
      if (returnSecondFocus) this.element("native-status").focus({preventScroll:true})
      if (!reply.refusal && current === entering && this.native.token === params.ticket) {
        if (action === "bar-find-cross" && this.native.bar_cross) this.findCross(this.native.bar_cross)
        if (action === "bar-reclasp" && this.native.bar_cross) {
          this.reclaspCrossToken = params.ticket
          this.renderCrossBearing()
        }
      }
      if (action === "touch" && current === entering && !reply.refusal && reply.context &&
          this.native.phase === "seated") {
        this.renderFirstTouch(purchase)
        const touch = this.element("native-iii").querySelector('[data-native-iii="touch"]')
        if ([touch, document.body].includes(document.activeElement)) {
          this.element("first-touch-purchase").focus({preventScroll:true})
        }
      }
      if (action==="restep-sweep" && (current===entering || current===this.context)) {
        showDetent(this.element("detent"),claspReceipt(entering,params,reply,this.context))
        this.doorRegard?.render()
      }
      if (action.startsWith("bar-") || data.cross_token) this.element("bar-refusal").textContent = reply.refusal ?? ""
      else if (reply.refusal) {
        const target =
          action.startsWith("material-") || action === "restep-sweep" ? "restep-status" : "native-status"
        this.element(target).textContent = reply.refusal
      }
    })
  }

  renderGalleryAgar() {
    const reading = this.roomingRegard?.reading
    if (!reading?.agar) return
    const chart = this.element("gallery-regard-chart").value
    const panel = this.element("rooming-agar")
    this.element("rooming-agar-file").disabled = !reading.agar_holding
    showWaterAgar(panel.querySelector("[data-water-agar]"), reading.water[chart])
    showElevationings(panel.querySelector("[data-elevationings]"), this.roomingRegard, (data, reply) =>
      this.sendPreference("at-rest-elevationings", {
        ...data, rooming: reading.room.id, source: this.context?.selected?.source
      }, reply))
    showGalleryCourse(panel.querySelector("[data-gallery-course]"), reading.room.id, chart, {
      binding: this.roomingRegard.binding,
      request: reply => this.sendPreference("at-rest-gallery-course", {
        rooming: reading.room.id, source: this.context?.selected?.source
      }, reply),
      navigate: (door, focus) => this.readRooming(door, focus),
      pending: () => Boolean(this.roomingRequest),
      touch: this.context?.native_iii?.first_touch,
      drawbridge: (data, callback) => this.sendPreference("at-rest-drawbridge", {
        ...data, rooming: reading.room.id, source: this.context?.selected?.source
      }, callback),
      frame: (data, callback) => this.sendPreference("at-rest-gallery-framing", {
        ...data, rooming: reading.room.id, source: this.context?.selected?.source
      }, callback),
      openFramingFile: (opener, bind) => {
        if (!reading.agar_holding) return
        this.readGroundward("open", {agar: {
          opener, bind,
          holding: {id: reading.agar_holding, label: "authorized Groundward Folder"},
          geometry: reading.agar[chart], water: reading.water[chart], rooming: reading.room.id
        }})
      },
      lookCourseCamera: ({origin, target}) => {
        this.viewFrom(origin, target)
        this.invalidate()
      },
      pivotWrist: (saved,degrees,axis) => {
        const radians=THREE.MathUtils.degToRad(degrees)
        const center=saved.view.center.clone()
        if (axis) {
          const origin=vector(axis)
          center.sub(origin).applyAxisAngle(new THREE.Vector3(0,1,0),radians).add(origin)
        }
        this.model.view={...saved.view,center,yaw:saved.view.yaw+radians}
        this.invalidate()
      },
      lookFraming: point => {
        this.viewFrom(reading.eye, point)
        this.invalidate()
      },
      paintFraming: preview => {
        const group = this.roomingRegard?.framingDrawing
        if (!group) return
        for (const child of [...group.children]) {
          child.removeFromParent()
          discard(child)
        }
        if (preview) {
          const colors = [0x82cbbf, 0xf9bc79]
          preview.source.forEach(outline => group.add(stroke(outline, 0xa3b3ba, {closed:true,dashed:true})))
          preview.outlines.forEach((outline, i) => group.add(stroke(outline, colors[i], {closed:true})))
          preview.feet.forEach((outline, i) => group.add(stroke(outline, colors[i], {closed:true})))
          if (preview.mark) group.add(marker(preview.mark, 0xdbb5ff))
        }
        this.invalidate()
      },
      paintDrawbridge: (mark, centered, readiness) => {
        const group = this.roomingRegard?.drawbridgeDrawing
        if (!group) return
        for (const child of [...group.children]) {
          child.removeFromParent()
          discard(child)
        }
        if (mark) {
          group.add(stroke([mark.from, mark.toward], 0xf9bc79, {dashed: true}))
          group.add(marker(mark.from, 0x82cbbf), marker(mark.toward, 0xf9bc79))
        }
        if (centered) {
          group.add(stroke(centered.forward, 0xdbb5ff, {dashed: true}),
            stroke(centered.line, 0x82cbbf), stroke(centered.stanchion, 0xf9bc79))
          for (const face of centered.faces) group.add(stroke(face, 0xf9bc79, {closed: true, dashed: true}))
          if (centered.pin) group.add(marker(centered.pin, 0xdbb5ff))
        }
        for (const face of readiness?.faces ?? []) {
          group.add(stroke(face, 0x8ad4ff, {closed: true, dashed: true}))
        }
        this.invalidate()
      },
      projectRoundabout: ray => {
        const group = this.roomingRegard?.roundaboutDrawing
        if (!group) return
        for (const child of [...group.children]) {
          child.removeFromParent()
          discard(child)
        }
        if (ray) {
          for (const sample of ray.samples) {
            group.add(stroke([ray.origin, sample.point], 0xdbb5ff, {dashed: true}))
            group.add(marker(sample.point, 0xdbb5ff))
          }
        }
        this.invalidate()
      },
      capture: () => {
        const view = this.model.view
        return {view: {...view, center: view.center.clone()},
          table: this.roomingRegard.tableCamera, pocket: this.element("rooming-pocketing").value}
      },
      restore: saved => {
        if (!this.roomingRegard) return
        this.element("rooming-pocketing").value = saved.pocket
        this.roomingRegard.tableCamera = saved.table
        this.updateRoomingView()
        this.model.view = {...saved.view, center: saved.view.center.clone()}
        this.invalidate()
      },
      camera: () => ({
        position: this.camera.position.toArray(),
        forward: this.camera.getWorldDirection(new THREE.Vector3()).toArray(),
        up: new THREE.Vector3(0, 1, 0).applyQuaternion(this.camera.quaternion).toArray(),
        target: this.model.view.center.toArray(),
        table: this.roomingRegard.tableCamera, pocket: this.element("rooming-pocketing").value
      })
    })
    showDeflectioning(panel.querySelector("[data-deflectioning]"), reading.deflectioning, this.camera)
    showFoldedSquare(panel.querySelector("[data-folded-square]"), this.roomingRegard, (degrees, reply) =>
      this.sendPreference("at-rest-folded-square", {
        degrees, rooming: reading.room.id, source: this.context?.selected?.source
      }, reply))
    showAgar(panel.querySelector("[data-agar-view]"), reading.agar[chart], reading.marks[chart])
  }

  setRoomingRequest(request = null) {
    this.roomingRequest = request
    this.element("rooming-route").disabled = Boolean(request)
  }

  backToGallery() {
    const previous = this.roomingRegard
    clearWaterAgar(this.element("rooming-agar").querySelector("[data-water-agar]"))
    this.roomingRegard = null
    resetElevationings(this.element("rooming-agar").querySelector("[data-elevationings]"))
    const course = this.element("rooming-agar").querySelector("[data-gallery-course]")
    course.open = false
    resetGalleryCourse(course)
    this.setRoomingRequest()
    if (!previous) return
    previous.drawing.removeFromParent()
    discard(previous.drawing)
    this.model.view = previous.view
    this.invalidate()
    this.renderNative()
    previous.focus.focus({preventScroll: true})
  }

  readRooming(target, control) {
    const prior = this.roomingRegard
    if (this.roomingRequest || !this.context?.selected || (prior && (!target || target === prior.reading.room.id))) return
    const context = this.context
    const view = this.model.view
    const request = {
      view: prior?.view ?? {...view, center: view.center.clone()},
      focus: prior?.focus ?? this.element("native-iii").querySelector('[data-native-iii="regard-rooming"]')
    }
    const previousDoor = prior?.reading.room.id ?? context.selected.id
    request.binding = JSON.stringify([context.scope, context.geometry_revision, context.receiver_revision])
    this.setRoomingRequest(request)

    this.sendPreference("at-rest-native-iii", {
      action: "regard-rooming", source: context.selected.source, ...(target ? {rooming: target, prior_rooming: previousDoor} : {})
    }, ({rooming_regard: reading, refusal}) => {
      if (this.roomingRequest !== request) return
      this.setRoomingRequest()
      if (context !== this.context) return
      if (!reading) {
        this.element("native-status").textContent = refusal
        if (prior) {
          this.element("rooming-route-door").value = prior.reading.room.id
          control?.focus({preventScroll: true})
        }
        return
      }
      if (prior) {
        prior.drawing.removeFromParent()
        discard(prior.drawing)
      }
      const {pivot, pockets} = reading.gallery
      const drawing = new THREE.Group()
      const own = reading.gallery.own_aperture.charts.A
      drawing.add(stroke(own.four, 0xf9bc79, {closed:true}))
      if (own.hit) drawing.add(stroke([own.eye, own.hit], accent), marker(own.hit, accent))
      drawing.add(marker(pivot, accent), stroke([pivot, ...pockets.map(row => row.center)], accent, {dashed: true}))
      for (const row of pockets) {
        const directed = row.shell_margin >= 0 && row.optics.A.directedReceiving
        drawing.add(stroke(row.footprint, directed ? 0x82cbbf : 0xf18c79, {closed: true, dashed: true}))
      }
      const cameraDrawings = [reading.gallery.own_aperture, ...pockets].map(row => {
        const {ray, render} = row.table_camera.A.aimed
        const stop = ray.obstruction?.point ?? ray.cut?.point ?? render.target
        const path = new THREE.Group()
        path.add(stroke([render.origin, stop], 0x87cac7, {dashed: true}), marker(stop, 0x87cac7))
        path.visible = false
        drawing.add(path)
        return path
      })
      const comparison = new THREE.Group()
      const virtualDrawing = new THREE.Group()
      const capDrawing = new THREE.Group()
      const roundaboutDrawing = new THREE.Group()
      const drawbridgeDrawing = new THREE.Group()
      const framingDrawing = new THREE.Group()
      drawing.add(comparison, virtualDrawing, capDrawing, roundaboutDrawing, drawbridgeDrawing, framingDrawing)
      this.scene.add(drawing)
      this.roomingRegard = {...request, reading, drawing, cameraDrawings, comparison, virtualDrawing, capDrawing, roundaboutDrawing, drawbridgeDrawing, framingDrawing, previousDoor, tableCamera: false}
      this.element("rooming-source-join-values").replaceChildren()
      this.element("rooming-virtual").open = false
      this.element("rooming-closure").open = false
      this.element("rooming-closure-mode").value = "bearing"
      this.element("rooming-yaw").value = reading.gallery.selected_plan.entered_azimuth
      this.element("rooming-pitch").value = "0"
      for (const axis of ["x", "y", "z"]) this.element(`rooming-offset-${axis}`).value = "0"
      this.element("rooming-pocketing").value = "0"
      for (const option of this.element("rooming-pocketing").options) {
        const ordinal = Number(option.value)
        if (ordinal) {
          option.textContent = reading.survey.native_receivers[ordinal - 1]
            ? `Filed Pocketing ${ordinal} comparison`
            : `Transported Pocketing ${ordinal} comparison`
        }
      }
      const ray = this.element("rooming-ray")
      ray.value = "own"
      for (const option of ray.options) {
        if (["linear", "angular"].includes(option.value)) option.disabled = !reading.gallery.selected_plan.half
      }
      this.updateRoomingView()
      this.element("rooming-route-door").value = reading.room.id
      this.renderGalleryAgar()
      const returnFocus = control ?? this.element("native-iii").querySelector('[data-native-iii="back-gallery"]')
      returnFocus.focus({preventScroll: true})
    })
  }

  updateRoomingView() {
    const regard = this.roomingRegard
    if (!regard) return
    const target = Number(this.element("rooming-pocketing").value)
    regard.registeredPocketing = String(target)
    const {eye, toward, gallery} = regard.reading
    const pocket = gallery.pockets[target - 1]
    for (const [index, drawing] of regard.cameraDrawings.entries()) {
      drawing.visible = regard.tableCamera && index === target
    }
    if (regard.tableCamera) {
      const {origin, target: aim} = (pocket ?? gallery.own_aperture).table_camera.A.aimed.render
      this.viewFrom(origin, aim)
    } else {
      this.viewFrom(eye, pocket?.center ?? toward)
    }
    this.drawRoomingCap(regard.tableCamera
      ? (pocket ? pocket.camera_cap : gallery.selected_plan.opening.camera_door.cap)
      : (pocket ? pocket.eye_cap : gallery.opening_cap))
    this.invalidate()
    this.renderNative()
  }

  renderRoomingDepth() {
    const read = this.roomingRegard.reading
    const chart = this.element("gallery-regard-chart").value
    const selected = Number(this.element("rooming-pocketing").value)
    const {gallery} = read
    const [first, second] = gallery.pockets.map(row => row.center)
    const eyes = gallery.plan.charts[chart].eye
    const signed = read.route.charts[chart]
    const sign = value => chart === "A" ? value : [value[0] + 3, value[2] + 5.02, .4 - value[1]]
    const surveyedDoor = gallery.selected_plan.door_center
    const points = [eyes, sign(surveyedDoor), sign(first), sign(second)]
    const labels = ["Eye", "Door", "ONE", "TWO"]
    const active = selected + 1
    const plane = chart === "A" ? 2 : 1
    const canvas = this.element("rooming-depth-plan")
    const ctx = canvas.getContext("2d")
    const extent = axis => {
      const values = [...points, ...signed.finite_door].map(point => point[axis])
      return [Math.min(...values), Math.max(...values)]
    }
    const [minX, maxX] = extent(0)
    const [minZ, maxZ] = extent(plane)
    const gap = 42
    const scale = Math.min((canvas.width - gap * 2) / Math.max(.5, maxX - minX),
      (canvas.height - gap * 2) / Math.max(.5, maxZ - minZ))
    const position = point => [canvas.width / 2 + (point[0] - (minX + maxX) / 2) * scale,
      canvas.height / 2 + (point[plane] - (minZ + maxZ) / 2) * scale]

    ctx.fillStyle = "#142620"
    ctx.fillRect(0, 0, canvas.width, canvas.height)
    ctx.font = "13px system-ui"
    ctx.fillStyle = "#d8eee7"
    ctx.fillText(`Signed ${chart} plan · ${chart === "A" ? "X / Z" : "X′ / Y′"} · selected ${labels[active]}`, 13, 20)
    const line = (vertices, color, width = 1) => {
      ctx.beginPath()
      vertices.forEach((point, index) => ctx[index ? "lineTo" : "moveTo"](...position(point)))
      ctx.strokeStyle = color
      ctx.lineWidth = width
      ctx.stroke()
    }
    line(signed.finite_door, "#e7b075", 2)
    line([points[0], points[3]], "#a9cebe")
    points.forEach((point, index) => {
      const [x, y] = position(point)
      ctx.beginPath()
      ctx.arc(x, y, index === active ? 5 : 3, 0, 2 * Math.PI)
      ctx.fillStyle = index === active ? "#ffce75" : "#dce9e4"
      ctx.fill()
      ctx.fillText(labels[index], x + 7, y + (index % 2 ? 14 : -7))
    })

    const distance = vector(first).distanceTo(vector(second))
    const eyeDepth = vector(selected ? [first, second][selected - 1] : surveyedDoor)
      .distanceTo(vector(gallery.plan.charts.A.eye))
    const clipped = (p, camera) => {
      const ndc = vector(p).project(camera)
      return Math.max(Math.abs(ndc.x), Math.abs(ndc.y), Math.abs(ndc.z)) > 1
    }
    const table = this.camera.clone()
    table.position.copy(vector(gallery.plan.charts.A.camera))
    table.lookAt(vector(surveyedDoor))
    table.updateMatrixWorld()
    const frames = points.slice(2).map((_, index) => {
      const p = [first, second][index]
      return `${labels[index + 2]} ${clipped(p, this.camera) ? "clipped" : "in frame"}`
    })
    const label = [
      `Selected ${labels[active]} · ${eyeDepth.toFixed(9)} EX-TENTS from the seated Eye · signed ${chart} ${formatValue(points[active])}.`,
      `ONE to TWO in world space · ${distance.toFixed(9)} EX-TENTS. Current view: ${frames.join(" · ")}.`,
      `Invariant TABLE Camera aimed at Door: ONE ${clipped(first, table) ? "clipped" : "in frame"} · TWO ${clipped(second, table) ? "clipped" : "in frame"}.`
    ].join("\n")
    const output = this.element("rooming-depth")
    if (output.textContent !== label) output.textContent = label
    canvas.setAttribute("aria-label", label.replaceAll("\n", " "))
  }

  drawRoomingCap(cap) {
    const group = this.roomingRegard.capDrawing
    for (const part of [...group.children]) {
      part.removeFromParent()
      discard(part)
    }
    if (!cap) return

    const contacts = cap.charts.A.forward
    if (contacts.length === 2) {
      group.add(stroke(contacts.map(row => row.point), 0xcda868, {dashed: true}))
    }
    for (const [index, contact] of contacts.entries()) {
      group.add(marker(contact.point, index === 0 ? 0xcda868 : 0xf18c79))
    }
  }

  updateRoomingRay() {
    const regard = this.roomingRegard
    if (!regard) return
    const {comparison, reading} = regard
    for (const part of [...comparison.children]) {
      part.removeFromParent()
      discard(part)
    }
    const chosen = this.element("rooming-ray").value
    if (chosen === "axis") {
      const {axis} = reading.gallery.inspection
      const {origin, point} = axis.charts.A
      const cut = axis.cuts[reading.gallery.door].incidence
      comparison.add(stroke([origin, point], 0x82cbbf, {dashed: true}), marker(point, 0x82cbbf))
      if (cut) comparison.add(stroke([origin, cut.point], 0xf18c79, {dashed: true}), marker(cut.point, 0xf18c79))
      this.invalidate()
      this.renderNative()
      return
    }
    const ray = openingRayRead(reading.gallery.selected_plan, chosen)
    const endpoint = ray.obstruction?.point ?? ray.target ?? (ray.incidence?.parameter > 0 ? ray.incidence.point : null)
    if (chosen !== "own" && endpoint) {
      const color = !ray.obstruction && ray.incidence?.inside ? 0x82cbbf : 0xf18c79
      comparison.add(stroke([ray.origin, endpoint], color, {dashed: true}), marker(endpoint, color))
    }
    this.invalidate()
    this.renderNative()
  }

  inspectRoomingRay() {
    const regard = this.roomingRegard
    if (!regard) return
    const value = name => this.element(`rooming-${name}`).valueAsNumber
    const pitch = value("pitch")
    const yaw = value("yaw")
    const offset = ["x", "y", "z"].map(axis => value(`offset-${axis}`))
    if (![yaw, pitch, ...offset].every(Number.isFinite) || Math.abs(pitch) > 90) {
      this.element("native-status").textContent = "Enter a heading, an elevation between −90° and 90°, and each Eye offset."
      return
    }

    const request = {}
    regard.inspectionRequest = request
    this.sendPreference("at-rest-native-iii", {
      action: "inspect-rooming-ray",
      rooming: regard.reading.room.id,
      source: this.context.selected.source,
      target: Number(this.element("rooming-pocketing").value),
      pitch, yaw: yaw % 360, offset
    }, ({rooming_inspection: reading, refusal}) => {
      if (this.roomingRegard !== regard || regard.inspectionRequest !== request) return
      regard.inspectionRequest = null
      if (!reading) {
        this.element("native-status").textContent = refusal
        return
      }

      const {origin, aim, endpoint} = reading.render
      const prior = this.viewFrom(origin, aim)
      regard.registeredView ??= prior
      regard.virtual = reading
      const drawing = regard.virtualDrawing
      for (const part of [...drawing.children]) {
        part.removeFromParent()
        discard(part)
      }
      drawing.add(stroke([origin, endpoint], 0x82cbbf, {dashed: true}), marker(endpoint, 0x82cbbf))
      if (reading.obstruction) drawing.add(marker(reading.obstruction.point, 0xf18c79))
      regard.capDrawing.visible = false
      for (const [index, event] of (reading.cap?.charts.A.forward ?? []).entries()) {
        drawing.add(marker(event.point, index === 0 ? 0xcda868 : 0xf18c79))
      }
      this.invalidate()
      this.renderNative()
    })
  }

  restoreRoomingRay(render = true) {
    const regard = this.roomingRegard
    if (!regard) return
    regard.inspectionRequest = null
    if (!regard.registeredView) return
    this.model.view = regard.registeredView
    this.element("rooming-pocketing").value = regard.registeredPocketing
    regard.registeredView = regard.virtual = null
    regard.capDrawing.visible = true
    for (const part of [...regard.virtualDrawing.children]) {
      part.removeFromParent()
      discard(part)
    }
    if (render) {
      this.invalidate()
      this.renderNative()
      this.element("rooming-virtual-preview").focus({preventScroll: true})
    }
  }

  renderSeatedWedging(w) {
    const panel=this.element("seated-wedging")
    if (!panel) return
    const fields=panel.querySelectorAll("p")
    panel.hidden=!w
    if (!w) {
      panel.open=false
      for(const field of fields) field.textContent=""
      return
    }
    const [binding,seat,course,support]=fields
    const p=w.binding
    const xyz=v=>"("+v.map(n=>n.toFixed(3)).join(", ")+")"
    const line=v=>v.map(xyz).join(" → ")
    const label=p.phase==="locked"?"Cross locked · prospective":"Filed PRETEND"
    binding.textContent=label+" · TURN "+p.turn+" · "+p.file+" · "+p.pocket+" ["+p.address.join(", ")+
      "] · Seat occasion "+p.seated+" · confirmation "+p.confirmation+" · current occasion "+p.occasion+"."
    const c=w.charts.A
    seat.textContent="Shared Seat "+xyz(c.seat)+" · sacral "+xyz(c.sacral)+" · "+w.seat.machine_piece+
      " · Square Axle "+w.seat.axle.width.toFixed(3)+" EX-TENT. Apron ↔ Groundward corner error "+
      w.cubicle.ordered_error.toExponential(2)+". Mount held."
    course.textContent=Object.entries(w.charts).map(([side,x])=>side+" · first XT "+line(x.first)+
      " · second XT "+line(x.second)).join(" / ")+". "+w.sections.length+" WEDGING sections · inverse error "+
      w.inverse.toExponential(2)+". "+(w.cob?"COB pin "+xyz(w.cob.pin)+" · FIFTH "+xyz(c.fifth):"No new COB receipt.")
    support.textContent="Stock endpoint gaps in EX-TENTS · "+w.comparison.map(x=>x.id+" "+x.gaps.map(n=>n.toFixed(4)).join(" / ")).join(" · ")+
      ". Purchasing Surfacing → Flapping Wall · working Bar "+line(w.surfacing.bar)+
      ". ONE CUBICAL · "+w.cubicle.purchases.map(p=>p.office+" ½ · fold "+p.fold).join(" / ")+". THROUGH and WITHIN axes held. OAG "+w.surfacing.gauge.office+". Ordered support, WIDTH, Window and Road arrival held."
  }

  renderRoomingClosure(regarding, pocket, chart) {
    const closure = regarding?.reading.gallery.cap_closure
    const panel = this.element("rooming-closure")
    const output = this.element("rooming-closure-reading")
    const canvas = this.element("rooming-closure-screen")
    panel.hidden = !closure || !pocket
    if (panel.hidden) {
      output.textContent = ""
      canvas.hidden = true
      return ""
    }

    const mode = this.element("rooming-closure-mode").value
    const course = closure.comparisons[mode]
    const stage = regarding.closure
    const row = course[stage]
    const held = this.native.bar_cross
    const seatOccasion = this.native.first_touch?.occasion
    const trials = closure.pockets[pocket.ordinal - 1]
    const reading = (label, trial) => `${label} · ${trial.edge ? "upper edge" : trial.finite ? "inside face" : "outside face"} · ` +
      `UV ${formatValue(trial.uv)} · Seat-back ${trial.cap?.replaceAll("_", " ") ?? "clear"} · ` +
      `Monitor ${trial.monitor ? "intersects" : "clear"} · rear clearance ${trial.rear_clearance.toFixed(9)} EX-TENT.`
    const point = values => values.map(value => value.toFixed(9)).join(", ")
    const prepared = row?.charts[chart]
    const original = course.from.charts[chart].original
    const landmarks = closure.landmarks
    const body = landmarks.charts[chart]
    this.element("rooming-closure-return").disabled = !stage
    this.element("rooming-closure-cancel").disabled = !stage
    canvas.hidden = !row
    drawClosureScreen(canvas, closure.screen, row)
    output.textContent = [
      `View ${chart} · ${closure.door} · Pocketing ${pocket.ordinal} · target ${point(pocket.optics[chart].target)}.`,
      `Groundward G ${point(body.ground)} · Seat S ${point(body.seat)} · Sacral P ${point(body.sacral)} · Eye ${point(body.eye)}.`,
      `S → P ${point(body.seat_to_sacral)} · Pan depth ${landmarks.pan_depth.toFixed(3)} · front to P ${landmarks.front_to_sacral.toFixed(3)} · P to rear ${landmarks.sacral_to_rear.toFixed(3)} · CAP upper elevation ${landmarks.cap_height.toFixed(2)} EX-TENTS.`,
      Number.isInteger(seatOccasion) ? `Your Seat occasion ${seatOccasion}.` : "",
      held?.door === "ROOMING/01"
        ? `Your recorded Door ONE point ${point(held.held.point)} in chart ${held.held.chart} · datum ${held.datum.source} · reference ${held.datum.reference} · original TURN ${held.datum.turn}.`
        : "The seated Eye and this Pocketing remain the prepared comparison sources.",
      `FORE EDGE FROM TURN ZERO · ordered A endpoints ${closure.fore_edge.points.map(point).join(" → ")} · directed +X.`,
      ...closure.sections.map(({depth, row}) =>
        `Depth ${depth.toFixed(2)} EX-TENT · Eye cut ${point(row.charts[chart].original)} · raised ${point(row.charts[chart].raised)}.`),
      `Saved .39 point ${point(original)} · proposed .38 point ${point(course.toward.charts[chart].original)}.`,
      `Normal depth .01 EX-TENT · ${mode === "fixed_x" ? "fixed native X" : "retained bearing"} path ${course.distance.toFixed(9)} EX-TENT · A inverse offset ${point(course.reverse)}.`,
      ...(prepared ? [
        `Groundward ${point(prepared.ground)} · raised ${point(prepared.raised)} · A axis extension at ${point(row.axis_extension)} · signed overhang ${row.signed_overhang.toFixed(9)} EX-TENT.`,
        `YT TOWARD YT TOWARD HERE · NINTH parent Square ${point(prepared.ninth)} · readable Flat UV ${point(row.ninth.readable_uv)}.`,
        `Inverse to ${point(prepared.inverse)} · residual ${row.error.toExponential(2)} EX-TENT.`
      ] : []),
      reading("+.10 horizontal", trials.horizontal_10),
      reading("+.13 horizontal", trials.horizontal_13),
      reading("+.13 aimed at original center", trials.center_reaim),
      reading("+.13 aimed .09975 above center", trials.upper_reaim),
      stage === "toward" ? "Closure comparison · HOLDING IN STANDING · the final .01 EX-TENT is available at TURN ZERO." : "",
      "Signed attachment to the elected receiver remains held."
    ].filter(Boolean).join("\n")
    if (stage === "toward") return " You brought the comparison back from .39 to .38. The final .01 is still available. You can change your Regard or return to the point you held. You remain at TURN ZERO."
    if (stage === "from") return " PRETEND comparison at .39. You can resolve back to .38."
    return ""
  }

  renderNative() {
    if (this.native?.first_touch && this.element("first-touch-purchase")?.textContent === "")
      this.renderFirstTouch(null)
    this.renderInauguralPreparation()
    this.doorRegard?.render()
    const native = this.native
    const panel = this.element("native-iii")
    showInauguralHolding(this.element("inaugural-holding"), native.inaugural_holding, (data, done) =>
      this.sendPreference("at-rest-inaugural-holding", data, reply => {
        if (reply.context) this.acceptReply({context: reply.context})
        done(reply)
      }))
    const rooming = native.phase === "rooming"
    const within = native.phase === "within" || rooming
    const selectedDoor = this.selected?.startsWith("ROOMING/")
    const ordinal = selectedDoor && Number(this.selected.split("/")[1])
    const visible = {touch: native.phase === "rest" && this.context?.standing.identity !== "return_required",
      "approach-roundabout": native.phase === "seated" && Boolean(this.roundabout) && !this.reciprocalNinth,
      door: within && selectedDoor,
      pocket: rooming && !native.token && this.selected === native.door?.id &&
        this.selected === native.opening_pocketing?.door && this.context?.standing.identity === "recognized",
      successor: Boolean(native.successor) && !native.successor_pending &&
        [native.successor?.door, "ninth-perch"].includes(this.selected),
      lock: (rooming || native.successor_pending) && Boolean(native.prospect) && !native.token,
      "default-lock": rooming && this.selected === native.door?.id && !native.prospect && !native.token,
      unlock: Boolean(native.token),
      confirm: Boolean(native.token) && (native.phase !== "confirmed" || native.successor_pending),
      close: rooming,
      "relinquish-holding": Boolean(native.holding_release_challenge),
      "bar-preview": native.bar_available && native.bar?.phase !== "locked",
      "bar-lock": ["preview", "regarded"].includes(native.bar?.phase),
      "bar-cross": native.bar?.phase === "locked" && !native.token,
      "bar-return": ["preview", "locked", "regarded"].includes(native.bar?.phase),
      "bar-regard": native.bar?.phase === "returned" && native.bar.appointed,
      "bar-chart": Boolean(native.bar),
      "bar-find-cross": native.bar_available && Boolean(native.bar_cross),
      "bar-return-find": native.bar_available && Boolean(native.bar_cross) && this.foundCross?.token === native.token,
      "bar-reclasp": native.bar_available && Boolean(native.bar_cross),
      "bar-resume-cross": native.bar_available && Boolean(native.bar_cross) && native.bar?.phase !== "locked",
      "bar-release-cross": native.bar_available && Boolean(native.bar_cross),
      "bar-fold": Boolean(native.bar?.wobbling) && native.bar.phase !== "returned",
      return: native.phase !== "rest"}
    const restep = this.context?.restep
    visible["material-lock"] = Boolean(restep?.prepared && !restep.token)
    visible["material-unlock"] = visible["restep-accessible"] = Boolean(restep?.token)
    visible["reclasp-unstaged"] = Boolean(restep && !restep.token && !restep.prepared && this.context.standing.holding)
    let regarding = this.roomingRegard
    if (regarding && regarding.binding !== JSON.stringify([
      this.context.scope, this.context.geometry_revision, this.context.receiver_revision
    ])) {
      this.roomingRegard = null
      this.setRoomingRequest()
      regarding.drawing.removeFromParent()
      discard(regarding.drawing)
      this.model.view = regarding.view
      this.invalidate()
      regarding = null
    }
    if (regarding) {
      for (const office of Object.keys(visible)) visible[office] = false
    }
    const release = this.element("first-holding-release")
    release.hidden = !visible["relinquish-holding"]
    if (release.hidden) release.open = false
    this.element("first-holding-receipt").hidden = !native.holding_release
    this.renderBar(regarding ? null : native.bar, native.bar_available && !regarding)
    this.element("successor-address").hidden = !visible.successor
    visible["regard-rooming"] = selectedDoor && !regarding
    visible["back-gallery"] = Boolean(regarding)
    visible["rooming-camera"] = Boolean(regarding)
    this.element("rooming-options").hidden = !regarding
    this.element("rooming-virtual-return").disabled = !regarding?.virtual
    this.element("native-doors").hidden = !within || Boolean(regarding)
    const offer = this.element("first-turn-offer")
    const prepared = native.gallery?.prepared
    offer.hidden = !prepared || Boolean(regarding)
    const prospect = prepared && native.prospect?.pocket === prepared.pocket ? native.prospect : null
    const reading = prepared ? [
      `Crossing prepared · ${prepared.door} · Pocketing ${prepared.pocket.split("/").at(-1)}.`,
      `Pocketing survey center in A (${prepared.center.map(formatValue).join(", ")}).`,
      `Selected · ${this.things.get(this.selected)?.label ?? "awaiting selection"}.`,
      native.door ? `Native ROOMING · ${native.door.id}.` : "Native ROOMING election pending.",
      prospect ? `Pocketing address [${prospect.address.join(", ")}].` : "",
      native.token ? "Native LOCK held." : "Native LOCK open."
    ].filter(Boolean).join(" ") : ""
    if (offer.textContent !== reading) offer.textContent = reading
    const observation = this.element("approach-terminal")
    const trace = native.approach?.terminal
    const elected = native.approach?.door
    observation.hidden = !trace || Boolean(regarding)
    observation.textContent = trace ?
      `Aperture terminal ${formatValue(trace.terminal)} · outward change ${formatValue(trace.outward)} · ` +
      `bearing ${formatValue(trace.bearing)}°. ` +
      (elected ? `Elected ${elected.id} · native Bearing ${formatValue(elected.bearing)}.` : "Awaiting a separate Door election.") : ""
    this.element("approach-relationings").hidden = !native.gallery && !trace
    for (const button of panel.querySelectorAll("[data-native-door]"))
      button.setAttribute("aria-pressed", String(button.dataset.nativeDoor === this.selected))
    for (const button of panel.querySelectorAll("[data-native-iii]")) {
      const action = button.dataset.nativeIii
      button.hidden = !visible[action]
      if (action === "rooming-camera") button.setAttribute("aria-pressed", String(Boolean(regarding?.tableCamera)))
      if (action === "bar-fold" && !button.hidden) {
        const sense = Math.sign(native.bar.wobbling.square.angle_degrees)
        const selected = Number(button.dataset.foldSense) === sense
        button.setAttribute("aria-pressed", String(selected))
      }
      if (button.dataset.nativeIii === "door" && ordinal) button.textContent = `Open ROOMING ${ordinal}`
    }
    const doorOrdinal = Number(native.door?.id.split("/")[1])
    const notes = {
      rest: "AT REST",
      seated: "Inaugural PUFFING · draw the signed SWIRL to Regard FROM WITHIN.",
      within: "FROM WITHIN · Elect a Gallery Door.",
      rooming: native.token ? `ROOMING ${doorOrdinal} · HERE Square open · Cross locked for Confirmationing.` :
        native.prospect ? `ROOMING ${doorOrdinal} · Cross unlocked toward Pocketing 1.` :
          `ROOMING ${doorOrdinal} · ${native.door?.floorSource}. The fitted passage remains open.`,
      confirmed: `ROOMING 1 · Pocketing 1 confirmed · signed occasion ${native.receipt?.sequence}.`,
      return: "Return to the signed Groundward Standing."
    }
    const filed = native.successor_receipt
    const succession = filed
      ? `ROOMING ${Number(filed.door.split("/")[1])} · Pocketing ${Number(filed.source.split("/").at(-1))} confirmed FROM WITHIN · ` +
        `${filed.door} · ${filed.source} ${formatValue(filed.address)} · signed occasion ${filed.occasion}. ` +
        (native.successor_boundary?.why ?? "")
      : native.successor_pending
        ? (native.token ? "Pocketing 2 · Cross locked for Confirmationing." : "Pocketing 2 · exact first Pocketing retained through the prospective Crossing.") +
          ` ${native.prospect.source} ${formatValue(native.prospect.address)}.`
        : null
    const status = this.element("native-status")
    if (regarding) {
      const {room, gallery} = regarding.reading
      const {own_aperture: own} = gallery
      const chart = this.element("gallery-regard-chart").value
      const pocket = gallery.pockets[Number(this.element("rooming-pocketing").value) - 1]
      const pockets = gallery.pockets.map(row => {
        const projected = row.pretend.inside_opening ? "within the projected Opening" : "outside the projected Opening"
        const optics = row.optics[chart]
        const light = optics.projection.receiving
        const optical = row.shell_margin < 0 ? "outside the finite EIGHT comparison"
          : optics.directedReceiving && row.eye_monitor ? "directed pair, with the Eye cut earlier by the opaque Monitor"
          : optics.directedReceiving ? "directed comparison"
          : light?.inside && light.signed > 0 ? `wrong-side receiving · Light at finite CENTER, signed +${light.signed.toFixed(9)} EX-TENT`
          : "receiving pair refused"
        return `Pocketing ${row.ordinal} · PRETEND registration ${projected} · ${optical}`
      })
      const seated =
        `FROM WITHIN ${room.id} · ${formatValue(gallery.degrees)}° around the fixed Seat. You are still seated at the Horse Stanchion. ` +
        `Its own threshold ray ${own.incidence?.inside && own.incidence.parameter > 0 ? "hits within the opening" : "misses the finite opening"}. ` +
        `${pockets.join(" · ")}. ${own.first_missing ? "This Door needs its own directed receiver." : "Mounted passage held."} Back to Gallery returns the prior Regard.`
      const next = (own.first_missing ? " This Door needs its own directed receiver." : " Mounted passage held.") +
        " Back to Gallery returns the prior Regard."
      let account = seated
      if (pocket) {
        const optics = pocket.optics[chart]
        const optical = pocket.shell_margin < 0 ? "The prepared Pocketing exceeds the finite EIGHT comparison."
          : optics.directedReceiving
            ? pocket.eye_monitor
              ? `The prepared pair is directed at CENTER. The seated Eye reaches the opaque Monitor first at ${formatValue(pocket.eye_monitor.distance)} EX-TENT.`
              : "The prepared pair is directed at CENTER. Monitor passage remains held."
            : optics.projection.receiving?.signed > 0 && optics.projection.receiving.inside
              ? "The Light reaches finite CENTER from the wrong side."
              : "The prepared Eye and Light do not qualify as a directed pair."
        const view = regarding.tableCamera ? `TABLE Camera at ${formatValue(pocket.table_camera[chart].mount.origin)}`
          : `Seated Eye at ${formatValue(optics.eye.origin)}`
        account = `View ${chart} · ${view} · ${room.id} Pocketing ${pocket.ordinal}. ${optical}${next}`
      } else if (regarding.tableCamera) {
        account = tableCameraAccount(own.table_camera[chart], room.id) +
          " You are still seated at the Horse Stanchion." + next
      } else if (chart === "B") {
        account = `View B · Horse Stanchion Seat ${formatValue(gallery.plan.charts.B.seat)}. ${seated}`
      }
      const survey = regarding.reading.survey
      const signedSurvey = survey.charts[chart]
      const route = regarding.reading.route
      const routeChart = route.charts[chart]
      const mark = regarding.reading.marks[chart]
      const incoming = routeChart.from_prior_door
      const jumpAllowed = this.context.standing.identity === "recognized" &&
        ["within", "rooming", "confirmed"].includes(native.phase)
      this.element("rooming-route").hidden = !jumpAllowed
      const electDoor = this.element("rooming-route-elect")
      electDoor.hidden = native.phase !== "within" || !route.available.opening || Boolean(native.token)
      const sourceRows = this.element("rooming-source-join-values")
      if (!sourceRows.children.length) {
        sourceRows.replaceChildren(...regarding.reading.joins.rows.map(row => {
          const item = document.createElement("li")
          item.textContent = `${row.sheet} · ${row.id} · ${row.witness}. First missing: ${row.first_missing}.`
          return item
        }))
      }
      this.element("rooming-route-reading").textContent = [
        `FROM ${regarding.previousDoor} · TOWARD ${room.id} · entering selected Thing ${route.from}.`,
        incoming && `Prior Door comparison ${incoming.degrees.toFixed(6)}° · first ${formatValue(incoming.from_first)} → turned first ${formatValue(incoming.turned_to_first)} → local second ${formatValue(incoming.toward_second)} · inverse ${formatValue(incoming.origin_recovered)}.`,
        `View ${chart} · seated Eye ${formatValue(routeChart.regard_origin)} · toward ${formatValue(routeChart.regard_toward)} · ray ${formatValue(routeChart.direction)}.`,
        `Fixed Seat ${formatValue(routeChart.fixed.seat)} · Sacral ${formatValue(routeChart.fixed.sacral)} · Eye Bar ${formatValue(routeChart.fixed.eye_bar)} · invariant Camera ${formatValue(routeChart.fixed.camera)}.`,
        `XT Table ${formatValue(routeChart.fixed.xt_table)} · prepared Ribbon face ${formatValue(routeChart.fixed.prepared_ribbon_face)}. Supported YT offset and new occupation unset.`,
        `${mark ? "Standing COB mark " + formatValue(mark.point) : "Standing COB mark unavailable"} · ${regarding.withheld ? "Withheld proposed mark" : "Surveyed proposed mark"} ${formatValue(routeChart.proposed_mark)}.`,
        route.available.opening
          ? `Own opening ${route.available.opening.receiver}. ${route.available.successor ? "Pocketing TWO needs the authenticated FIRST and its own successor controls." : "Further receiver unset."}`
          : route.available.refusal,
        "Back to Gallery restores the entering view and Standing."
      ].filter(Boolean).join("\n")
      const {pair, repinning, reciprocal, door_height_trial: heightTrial} = survey
      const trialRay = heightTrial.charts[chart]
      const reciprocalRows = []
      if (reciprocal) {
        const a = reciprocal.adjustments
        const signed = reciprocal.charts[chart]
        const decimal = value => value.toFixed(9)
        const fromH = signed.reversed_five_from_h
        const fromTurnedH = signed.reversed_five_from_turned_h
        const aim = signed.turned_five_camera_aim
        const scissoring = survey.scissoring
        reciprocalRows.push(
          `ROOMING/01 ↔ /05 · M half-turn exchanges shell cuts (residual ${decimal(a.shell_residual)}). Door center residual ${decimal(a.door_center_residual)} EX-TENTS · corners ${a.corner_residuals.map(decimal).join(", ")}.`,
          `H reversal of /05 ${decimal(a.reversed_five_bearing)}° · ${decimal(a.local_adjustment)}° toward /01. Eye-height jamb misses ${decimal(-fromH.jamb_margin)} from H and ${decimal(-fromTurnedH.jamb_margin)} from turned H.`,
          `Prepared Scissoring offsets at depths ${scissoring.margins.map(row => row.depth).join(", ")} · ` +
            `jamb margins ${scissoring.margins.map(row => decimal(row.jamb_margin)).join(", ")} · zero at ${decimal(scissoring.zero_at)}. Filed issuing point and mount unset.`,
          `Signed Eye ${formatValue(signed.eye)} · turned H at Eye height ${formatValue(signed.turned_h_at_eye_height)} · fixed Camera ${formatValue(signed.camera)}, DOWN ${formatValue(signed.camera_down)}.`,
          `Fixed Camera aim at M-turned /05 misses finite /01 at UV ${formatValue(aim.uv)} · returned Camera ${formatValue(aim.returned)}. /01 opening ${reciprocal.first} · /05 opening unset. ${reciprocal.trigger}`
        )
      }
      const trialPin = repinning.prepared[chart]
      const points = values => values.map(formatValue).join(" → ")
      this.element("rooming-registration").textContent = [
        survey.opening
          ? `Opening ONE · ${survey.opening.receiver}. From the elected signed ROOMING, POOF previews this receiver.`
          : `${room.id} · Opening Pocketing unset. Furnish a native directed receiver for this surveyed Door. Rotated stock remains a comparison.`,
        `H ${survey.survey.from_h.toFixed(6)}° · M ${survey.survey.from_m.toFixed(6)}° · first approach, threshold, Door center ${points(signedSurvey.first_threshold_center)}.`,
        `Parent offset ${formatValue(signedSurvey.parent_offset)} · local offset ${formatValue(signedSurvey.local_offset)} · inverse ${points(signedSurvey.inverse)} EX-TENTS.`,
        `Parent pivot ${formatValue(signedSurvey.seat)} · signed axis ${formatValue(signedSurvey.parent_axis)} · ${signedSurvey.parent_degrees}°. ` +
          `Remove local displacement first. Wrong-order inverse ${formatValue(signedSurvey.wrong_order_inverse)} · residual ${signedSurvey.wrong_order_residual.toFixed(9)} EX-TENT.`,
        `Second space · normal gap ${pair.face_clearance.toFixed(9)} EX-TENT · opening / shell evidence below. ` +
          (pair.next_receiver ? `Filed ${pair.next_receiver}; occupation needs the signed successor.` : "Second native receiver unset."),
        "Two compatible Pocketings are required for the next Framing. Further Pocketings require a new placed receiver and predecessor.",
        `Common FOUR comparison · terminal/origin ${formatValue(trialPin.trial_terminal)} · UV ${formatValue(trialPin.uv)} · ` +
          `normal ${formatValue(trialPin.normal)} · residual ${trialPin.residual} EX-TENT. This circuit carries no ROOMING occurrence.`,
        `Originating J pin unset. ${repinning.trigger} ${repinning.evidence}`,
        `Opposite bearing from Table plan at Eye height · ${heightTrial.opposite} reversed toward ${heightTrial.door}. ` +
          `Finite ${heightTrial.finite_entry ? "entry" : "miss"} · jamb margin ${trialRay.jamb_margin?.toFixed(6)} EX-TENT · ` +
          `UV ${formatValue(trialRay.uv)} · signed origin ${formatValue(trialRay.origin)} · native inverse ${formatValue(trialRay.returned)}. ` +
          (heightTrial.opening ? `Filed opening ${heightTrial.opening}.` : `Own directed opening unset. ${heightTrial.trigger}`),
        ...reciprocalRows
      ].join("\n")
      const plan = gallery.plan
      const signed = plan.charts[chart]
      const selected = gallery.selected_plan
      const trial = this.element("rooming-ray").value
      const trials = [...new Set([trial, "camera_door", "camera_shell", ...(selected.half ? ["linear", "angular"] : [])])].filter(key => key !== "axis")
      const {axis, elevations} = gallery.inspection
      const axisOpening = axis.cuts[room.id]
      const axisShell = axis.charts[chart]
      const axisCut = axisOpening.charts[chart]
      const height = elevations.charts[chart]
      const virtual = regarding.virtual
      if (trial === "axis") {
        account += ` TABLE axis · forward EIGHT boundary at ${formatValue(axis.shell.distance)} EX-TENT. ` +
          (axisOpening.incidence?.parameter < 0 ? "The separate Door plane lies behind the seated Eye." : "The separate Door plane misses the finite opening.")
      } else if (trial !== "own") {
        const reading = openingRayRead(selected, trial)
        account += ` ${openingRayLabels[trial]} ${openingRayResult(reading)}.`
      }
      if (virtual) {
        account = `You are still seated at the Horse Stanchion. PRETEND viewpoint in chart ${chart}, ${room.id} ${virtual.target}. ` +
          galleryLimits[virtual.first_limit] +
          ` Origin ${virtual.charts[chart].origin.join(" · ")} · native offset ${virtual.offset.join(" · ")} · heading ${virtual.yaw}° · elevation ${virtual.pitch}°. Return to the registered view or Back to Gallery.`
      }
      const cap = virtual ? virtual.cap : regarding.tableCamera
        ? (pocket ? pocket.camera_cap : selected.opening.camera_door.cap)
        : (pocket ? pocket.eye_cap : gallery.opening_cap)
      const observer = virtual ? "Virtual origin" : regarding.tableCamera ? "TABLE Camera" : "Seated Eye"
      if (cap) {
        const monitor = virtual ? virtual.obstruction : regarding.tableCamera
          ? (pocket ?? own).table_camera.A.aimed.ray.obstruction
          : pocket?.eye_monitor
        account += cap.interval[0] <= (monitor?.distance ?? Infinity)
          ? " The line meets the Seat-back bounds first."
          : " The line also meets the Seat-back bounds."
      }
      if (native.bar_cross?.door === "ROOMING/01") account += " Your Door ONE point is held."
      account += this.renderRoomingClosure(regarding, pocket, chart)
      if (status.textContent !== account) status.textContent = account
      this.element("rooming-plan-reading").textContent = [
        `Chart ${chart} · Post ${signed.post.map(formatValue).join(" → ")} · Seat ${formatValue(signed.seat)} · Eye ${formatValue(signed.eye)} · Camera ${formatValue(signed.camera)}.`,
        `Distinct spatial centers · SIX ${formatValue(signed.six)} · EIGHT ${formatValue(signed.eight)}. Their shared A plan center is ${formatValue(plan.middle_plan)}. HALF ${formatValue(plan.half_vector)}.`,
        `Post pivot residual ${gallery.post_pivot_residual.toExponential(3)} EX-TENT · signed inverse returns the Eye to A ${formatValue(signed.returned_eye)} (error ${signed.inverse_residual.toExponential(3)} EX-TENT).`,
        `${selected.door} · EIGHT boundary ${selected.before_door ? "before" : "after"} the Door center along its own ray · ${selected.corners.filter(row => row.outside).length} of four Door corners outside the EIGHT plan.`,
        `Detached contrary · Moving the origin from the Horse Stanchion to the center of EIGHT at the same bearing shifts Q by ${formatValue(selected.recentered_offset)} EX-TENT.`,
        ...trials.map(key => openingRayAccount(selected, key, chart)),
        seatBackAccount(cap, chart, observer),
        ...(pocket ? [seatBackAccount(pocket.light_cap, chart, "Aimed Light")] : []),
        ...(trial !== "own" && trial !== "axis"
          ? [seatBackAccount(openingRayRead(selected, trial).cap, chart, openingRayLabels[trial])]
          : []),
        `TABLE axis · entered direction ${formatValue(axisShell.direction)} from ${formatValue(axisShell.origin)}.`,
        `Forward EIGHT boundary ${formatValue(axisShell.point)} · t +${formatValue(axis.shell.distance)} EX-TENT · native inverse ${formatValue(axisShell.inverse)}.`,
        axisOpening.incidence
          ? `Separate Door plane endpoint ${formatValue(axisCut.point)} · signed t ${formatValue(axisOpening.incidence.parameter)} EX-TENT · ${openingRayResult(axisOpening)} · native inverse ${formatValue(axisCut.returned)}.`
          : "The TABLE axis is parallel to the selected Door plane.",
        `UP FROM HERE · Groundward ZERO ${formatValue(height.groundward_zero)} · Post foot ${formatValue(height.foot)} · Seat ${formatValue(height.seat)} · Eye ${formatValue(height.eye)}.`,
        `Swapping ZERO for the Post foot shifts A by ${formatValue(elevations.wrong_foot_displacement)} EX-TENT. Raising the Eye comparison by .10 gives signed offset ${formatValue(height.offset)} EX-TENT. ` +
          `Eight horizontal depth changes ${formatValue(elevations.horizontal_depths)} · native inverse ${formatValue(height.inverse)}.`,
        ...(virtual ? [
          `PRETENDING · chart ${chart} origin ${formatValue(virtual.charts[chart].origin)} · offset ${formatValue(virtual.charts[chart].displacement)} EX-TENT · direction ${formatValue(virtual.charts[chart].direction)}.`,
          `REGARDING · ${virtual.door} ${virtual.target} · ${galleryLimits[virtual.first_limit]}`,
          virtual.reading.incidence
            ? `Plane endpoint ${formatValue(virtual.charts[chart].point)} · t ${formatValue(virtual.reading.incidence.parameter)} EX-TENT · UV ${formatValue(virtual.reading.incidence.uv)} · signed incidence ${formatValue(virtual.reading.incidence.signed)}.`
            : "The comparison has no finite plane cut.",
          virtual.obstruction
            ? `First Monitor cut ${formatValue(virtual.charts[chart].obstruction)} at ${formatValue(virtual.obstruction.distance)} EX-TENT.`
            : "The named Monitor is clear on this tested segment.",
          `PURCHASING and TRAVERSALING require their own authorized receiving. Native Eye Return ${formatValue(virtual.charts[chart].constitutional_return)}.`
        ] : []),
        ...(selected.half ? [`Linear minus angular bearing at the fixed Eye · ${formatValue(selected.half.separation)}°.`] : []),
        `Opposite ${selected.opposite.door} · Half-turn about M maps Q with residual ${formatValue(selected.opposite.cut_residual)} EX-TENT. ` +
          `Finite Door center residual ${formatValue(selected.opposite.center_residual)} EX-TENT · four corner residuals ${formatValue(selected.opposite.corner_residuals)} EX-TENT. ` +
          `Camera aimed at the rotated center ${openingRayResult(selected.opposite.camera)}.`,
        ...plan.doors.map(row =>
          `${row.door} · A azimuth H ${formatValue(row.entered_azimuth)}° / M ${formatValue(row.centered_azimuth)}° · Q (${formatValue(signed.cuts[row.door])}) · ${row.cut.faces.join(" & ")} · ${formatValue(row.cut.distance)} EX-TENT` +
          (row.half ? ` · HALF of ${row.half.between.join(" and ")} (${row.half.half_angles.map(formatValue).join("° / ")}°)` : "")),
        "The Machine furnishes the filed references and the prepared stock. This Regard issues no traversal or material."
      ].join("\n")
      this.element("rooming-signed").textContent = [
        own.source,
        ...Object.entries(own.charts).map(([side, row]) =>
          `View ${side} · opening origin ${formatValue(row.origin)} · axes ${row.basis.map(axis => `[${formatValue(axis)}]`).join(" / ")} · ` +
          `Eye ${formatValue(row.eye)} → ${row.hit ? formatValue(row.hit) : "no plane cut"} · Return ${row.return ? formatValue(row.return) : "held"}.`),
        ...Object.values(own.table_camera).map(registration => tableCameraAccount(registration, room.id)),
        ...gallery.pockets.map(row => `Pocketing ${row.ordinal} · ${row.pretend.address} · ` +
          `finite shell margin ${formatValue(row.shell_margin)} EX-TENT · exact inverse residual ${row.inverse_residual.toExponential(3)}. ` +
          `${row.eight_plan.filter(corner => corner.outside).length} of four footprint corners outside the EIGHT plan. ` +
          (row.eye_monitor ? `A Eye’s first opaque Monitor cut ${formatValue(row.eye_monitor.point)} at ${formatValue(row.eye_monitor.distance)} EX-TENT. ` : "") +
          `Detached Door TWO bearing ${row.transported_two.finite_hit ? "hits the finite Pocketing" : "misses the finite Pocketing"}. ` +
          `Transported from the same Eye · ${Object.entries(row.transported_bearings).map(([door, read]) =>
            `${door} ${read.limit === "behind" ? "extension behind H" : read.limit.replaceAll("_", " ")}` +
            (read.uv ? ` · t ${formatValue(read.parameter)} EX-TENT · UV ${formatValue(read.uv)} · side ${formatValue(read.side)} · inverse residual ${read.return_residual.toExponential(3)} EX-TENT` : "")).join(" / ")}. ` +
          Object.entries(row.table_camera).map(([side, registration]) =>
            tableCameraAccount(registration, `Pocketing ${row.ordinal}`) + " " +
            pocketOpticsAccount(side, row.optics[side], registration.target.basis.normal) + " " +
            lightCameraContraryAccount(row.light_camera_contrary[side])).join(" "))
      ].join("\n")
    } else {
      this.renderRoomingClosure(null)
      const account = succession ?? notes[native.phase]
      if (status.textContent !== account) status.textContent = account
      this.element("rooming-signed").textContent = ""
      this.element("rooming-plan-reading").textContent = ""
    }
    this.element("rooming-details").hidden = !regarding
    this.element("rooming-plan").hidden = !regarding
    this.renderSeatedWedging(restep?.wedging)
    const standing = this.element("restep-status")
    if (standing) {
      const acquired = restep?.acquired
      standing.textContent = restep?.token
        ? "Cross locked · Face A · sweep down promptly from the top of the Monitor TOWARD HERE, or activate RE-STEP with Enter. Long press opens Regarding."
        : acquired ? `COMMON ONWARD · RE-CLASPED at TURN ${acquired.turn} · ${acquired.pocket}`
        : restep?.prepared ? "Prospective standing · elect the Projectioning Cross when ready."
        : ""
      if (restep?.wharf_receiving && standing.textContent) {
        const {office, locality} = restep.wharf_receiving
        standing.textContent = `${office} · Common receiving for the ${locality}. ${standing.textContent}`
      }
      if (restep?.elected_line) {
        const {pocket, address, preceding} = restep.elected_line
        standing.textContent += ` · Ordered A/B Cross elected for ${pocket} [${address.join(", ")}] from TURN ${preceding}.`
      } else if (acquired?.signed_corners) {
        standing.textContent += " · Filed ordered Cross available in A and B."
      }
      if (acquired?.isolated_extent) {
        const {opening, issued, remaining, prepared, carried, office} = acquired.isolated_extent
        standing.textContent += " · Synthetic SEVENTH · " + office +
          " · prepared " + (prepared ?? "unstaged") + " · carried " + carried +
          " · EX-TENT opening " + opening + " · issued " + issued + " · remaining " + remaining +
          " · one A/B receipt · physical payout unmeasured."
      }
      if (restep?.seventh_staging) {
        const {prepared, filed, carried_fraction: carried} = restep.seventh_staging
        const phases = [
          prepared && `Prepared SEVENTH fraction ${prepared.fraction}`,
          filed && `Filed Bar fraction ${filed.fraction}`,
          (prepared ?? filed)?.charts?.A &&
            `Signed Bar extent ${(prepared ?? filed).charts.A.extent.toFixed(6)} u`,
          `Carried SEVENTH fraction ${carried}`
        ].filter(Boolean)
        standing.textContent = [standing.textContent, ...phases].filter(Boolean).join(" · ")
      }
    }
    const localSource = this.element("understage-source")
    if (localSource) {
      const prepared = restep?.prepared
      const acquired = restep?.acquired
      const source = prepared?.documented_source?.descriptor ?? acquired?.authored_origin?.descriptor
      const reserve = (prepared ?? acquired)?.reservation?.interval
      const interval = reserve?.map(value => Number(value.toFixed(6))).join("–")
      const anchor = prepared
        ? `Prospective · ${prepared.pocket}`
        : acquired ? `Acquired at TURN ${acquired.turn} · Tail furnishes the next Pointingable Thing` : ""
      localSource.textContent = [
        anchor, source?.label,
        interval && `Registered Road interval ${interval}`,
        Number.isInteger(prepared?.mark_count) && `${prepared.mark_count} occupied authored addresses`,
        acquired?.marks && `${acquired.marks.count} acquired authored addresses`
      ].filter(Boolean).join(" · ")
    }
    const mixingStatus = this.element("mixing-lockings")
    const mixing = this.context?.mixing
    if (mixingStatus && mixing) {
      const locking = name => mixing.lockings[name] ? "open" : "closed"
      mixingStatus.textContent = [
        `Incoming LOCKING ${locking("incoming")}`,
        mixing.cordoned ? "material cordoned under the current Holding" : "cordon empty",
        `outgoing LOCKING ${locking("outgoing")}`
      ].join(" · ")
      this.element("mixing-sources").textContent = `${mixing.floor} · ${mixing.region}`
    }
    this.galleryPlan?.sync()
    panel.dataset.phase = native.phase
    panel.dataset.hereOpen = String(Boolean(native.token))
    this.renderNativeCross(native.table, Boolean(native.prospect || native.receipt))
  }

  renderBar(bar, available) {
    this.element("bar-appointment").hidden = !available
    if (!available) this.element("bar-refusal").textContent = ""
    const locked = bar?.phase === "locked"
    for (const id of ["bar-u", "bar-v"]) this.element(id).disabled = locked
    const point = values => "(" + values.map(value => Number(value.toFixed(9))).join(", ") + ")"
    const address = values => "[" + values.join(", ") + "]"
    const reading = this.element("bar-reading")
    const crossReading = this.element("bar-cross-reading")
    const course = this.element("bar-course")
    course.hidden = !bar
    const cross = available ? this.native.bar_cross : null
    const returned = bar?.phase === "returned"

    if (bar) {
      const phase = {preview: "PRETEND", locked: "Bar LOCK · your appointment", returned: "BACK HERE",
        regarded: "Regard held point"}
      const viewed = returned ? bar.exact_return : bar.point
      reading.textContent = `Current Regard · ${phase[bar.phase]} · ${bar.door} · ${bar.pocket} · ` +
        `Chart ${bar.chart} ${point(viewed)} at ${address(returned ? [0, 0] : bar.address)}. TURN ${bar.turn}.`
      const {courses, return_course: path} = bar.comparison
      this.element("bar-course-values").textContent = [
        ...courses.map(row => `${row.id} · ${point(row.from)} → ${point(row.to)} · ${row.office.replaceAll("_", " ")} · ${row.stock.toFixed(3)} EX-TENT. Distinct lateral origin, adjoining face and normal held.`),
        `Prepared E ${point(path.e)} in the filed local FOUR · chart ${bar.chart} ${point(path.signed[1])}.`,
        `YT to E · plane station ${path.developed_to_e.toFixed(6)} · lifted chord ${path.lifted_chord_to_e.toFixed(6)} EX-TENT.`,
        `Incoming tangent ${point(path.incoming_tangent)} · outgoing tangent ${point(path.outgoing_tangent)}.`,
        `Filed upright axle · ${bar.comparison.upright_axle.endpoints.map(point).join(" → ")} · ${bar.comparison.upright_axle.extent.toFixed(2)} EX-TENT.`,
        "E is a prepared crease. For J, retain the exact XT→YT terminal P with its occurrence and signed receiver.",
        "The four prepared intervals share comparison endpoints. A signed originating YT→YT pin, same-occurrence U13 swing, support and finite HERE Return remain held."
      ].join("\n")
    } else {
      reading.textContent = available ?
        "Current Regard · no Bar election. FIRST TOUCH keeps both HALFs. Try a point before electing each LOCK." : ""
    }
    crossReading.textContent = cross ?
      `Gold ring · Cross LOCK · ${cross.door} · ${cross.pocket} · address ${address(cross.address)}. ` +
      `Elected in Chart ${cross.held.chart} at ${point(cross.held.point)}. ` +
      `Chart ${cross.chart} comparison ${point(cross.point)} from CENTER ${point(cross.center)}. ` +
      `OFFSET ${point(cross.offset)} · ${Number(cross.extent.toFixed(12))} EX-TENT.` :
      (available ? "Cross LOCK open. The Cross needs its own election." : "")

    if (this.foundCross && this.foundCross.token !== this.native.token) {
      if (this.selected === this.foundCross.door) this.model.view = this.foundCross.view
      this.foundCross = null
    }
    this.renderRingLocality(cross, point)
    this.renderCrossBearing()
    this.renderWobblingSquare(bar, point)
    this.syncGroundwardLedge(bar, cross)
    this.drawBarPoints(bar, cross)
    const markerKey = bar ? `${bar.ticket}/${bar.phase}` : null
    const crossKey = cross ? this.native.token : null
    if (this.barMarkerKey === markerKey && this.barCrossMarkerKey === crossKey) return

    this.barMarkerKey = markerKey
    this.barCrossMarkerKey = crossKey
    for (const key of ["barMarker", "barCrossMarker"]) {
      if (!this[key]) continue
      this[key].removeFromParent()
      discard(this[key])
      this[key] = null
    }
    if (bar && this.scene) {
      this.barMarker = marker(returned ? bar.native_return : bar.native_point, locked ? 0xffc782 : 0x86bab5, .016)
      this.barMarker.name = "door-one-current-regard"
      this.scene.add(this.barMarker)
    }
    if (cross && this.scene) {
      const [along, across] = cross.native_basis.map(vector)
      const center = vector(cross.native_point)
      const ring = Array.from({length:48}, (_, index) => {
        const turn = index * Math.PI / 24
        return center.clone().addScaledVector(along, .024 * Math.cos(turn))
          .addScaledVector(across, .024 * Math.sin(turn)).toArray()
      })
      this.barCrossMarker = stroke(ring, 0xffc782, {closed: true})
      this.barCrossMarker.name = "door-one-held-cross"
      this.scene.add(this.barCrossMarker)
    }
    this.invalidate()
  }

  findCross(cross) {
    if (!this.camera || this.camera.position.distanceToSquared(vector(cross.native_point)) < 1e-12) return
    const view = this.viewFrom(this.camera.position.toArray(), cross.native_point)
    if (this.foundCross?.token !== this.native.token) {
      this.foundCross = {view, door:cross.door, token:this.native.token}
    }
    this.renderNative()
    this.element("native-iii").querySelector('[data-native-iii="bar-return-find"]').focus({preventScroll:true})
    this.invalidate()
  }

  returnFromCross() {
    if (!this.foundCross || this.foundCross.token !== this.native.token) return
    this.model.view = this.foundCross.view
    this.foundCross = null
    this.renderNative()
    this.element("native-iii").querySelector('[data-native-iii="bar-find-cross"]').focus({preventScroll:true})
    this.invalidate()
  }

  renderCrossBearing() {
    const status = this.element("cross-find-status")
    const cross = this.native?.bar_available && !this.roomingRegard ? this.native.bar_cross : null
    let next = ""
    if (cross && this.camera) {
      const target = vector(cross.native_point)
      const clip = target.clone().project(this.camera)
      const outside = Math.max(Math.abs(clip.x), Math.abs(clip.y), Math.abs(clip.z)) > 1
      const bearing = target.sub(this.camera.position).normalize().toArray().map(n => Number(n.toFixed(4)))
      const scope = this.reclaspCrossToken === this.native.token ? "PRETEND RE-CLASP. The Cross still holds. " : ""
      if (outside) next = `${scope}Ring outside this view. Viewer bearing in A (${bearing.join(", ")}). Find Cross to turn the view.`
      else if (this.foundCross?.token === this.native.token && Math.hypot(clip.x, clip.y) < 0.02) {
        next = `${scope}Cross centered in this view. The Bar stays where it was. Return to prior Regard is available.`
      } else next = scope
    }
    if (status && status.textContent !== next) status.textContent = next
  }

  syncGroundwardLedge(bar, cross) {
    const entrance = this.root.querySelector("[data-open-groundward-ledge]")
    if (entrance) entrance.disabled = !cross
    this.groundwardLedge?.sync({
      token:cross ? this.native.token : null, point:cross?.point, chart:cross?.chart,
      station:this.fiveStation ?? 24, fold:bar?.wobbling?.square.angle_degrees ?? 0
    })
  }

  renderRingLocality(cross, point) {
    const panel = this.element("ring-locality")
    panel.hidden = !cross
    if (!cross) return
    const {five, face, ten, zero, prepared_ray: ray, fold, synthetic, conditional_six: six, line_comparison: lines, groundward_sources: sources, structural_comparison: tips} = cross.locality
    const chain = points => points.map(point).join(" → ")
    const n = value => Number(value.toFixed(6))
    this.element("ring-locality-values").textContent = [
      `FIVE · ${five.source}. Point ${point(five.point)}. OFFSET ${point(five.offset)} EX-TENT.`,
      `Ordered Line ${chain(five.line)}. Inverse A ${point(five.inverse)}. Residual ${five.residual.toExponential(2)} EX-TENT.`,
      `Pocketing face origin ${point(face.origin)} · ordered FOUR ${chain(face.corners)} · sides ${face.sides.map(n).join(" × ")} EX-TENT.`,
      `Along, Across, directed normal ${chain(face.basis)} · inverse goes back to A.`,
      `Seated Eye ${point(ray.origin)} · directed approach ${point(ray.direction)} · signed gap to the Pocketing face ${n(ray.signed_gap)} EX-TENT.`,
      ray.incidence && `Finite local coordinates ${point(ray.incidence.uv)} · registered point ${point(ray.incidence.point)}.`,
      `TEN · ${ten.source}. Filed reference ${point(ten.reference)}. ${ten.first_missing}`,
      `ZERO · reliable Door CENTER ${point(zero.appointed_center)} · filed Machine ZERO ${point(zero.machine_reference)}. ${zero.first_missing}`,
      fold && `Held point's PRETEND image ${point(fold.image)} · Netting comparison ${point(fold.projected)} · inverse ${point(fold.inverse)}.`,
      lines && `Prepared lines to +${n(lines.edge)} Along: held Across ${n(lines.held)}, preview Across ${n(lines.preview)}. Signed bearings ${n(lines.held_bearing)}° and ${n(lines.preview_bearing)}°. Bisector ${n(lines.bisector)}°, from 22.5° by ${n(lines.bisector_from_two)}°. The common angular datum is still needed.`,
      lines && `Signed difference from CENTER ${n(lines.angle_from_center)}° · change of direction through the held mark ${n(lines.angle_through_held)}°.`,
      `Conditional XT TOWARD YT through SIX ${point(six.from)} → ${point(six.toward)} · inverse ${point(six.inverse)}. ${six.first_missing}`,
      `Native Guide ${point(sources.guide.origin)} · axis ${point(sources.guide.axis)} EX-TENT.`,
      ...sources.frames.map(frame => `${frame.id} source FOUR ${chain(frame.corners)} · origin ${point(frame.origin)} · basis ${chain(frame.basis)}.`),
      `Structural tip difference in A ${point(tips.delta)} EX-TENT · XZ ${point(tips.in_xz)} · XY ${point(tips.in_xy)} · inverse ${point(tips.inverse)}.`,
      `Two .010 legs develop ${tips.developed.toFixed(3)} EX-TENT. Separation ${tips.separation.toFixed(9)} EX-TENT. The direction is ${tips.below_positive_z.toFixed(6)}° below A +Z. ${tips.first_missing}`,
      `Perpendicular ideal Monitor comparison · finite X-span ${point(tips.monitor.x_span)}. ${tips.perpendicular_drops.map(drop => `${point(drop.source)} → ${point(drop.extension)} · ${drop.inside ? "finite hit" : "finite miss"} · inverse ${point(drop.inverse)}`).join(" / ")}.`,
      "Synthetic optics · mm. One ordered test Square in each plane. Physical fingertip pose remains unmeasured.",
      ...synthetic.map(trial => trial.projected ?
        `${trial.id}: ${trial.ring_diameter} mm ring · gap ${trial.signed_gap} mm · projected marked diameters ${trial.projected.map(n).join(" × ")} mm · ` +
          `finite position ${point(trial.point)} · nearest edge ${n(trial.nearest_edge)} mm · inverse residual ${trial.inverse_residual.toExponential(2)} mm.` :
        `${trial.id}: ${trial.result.replaceAll("_", " ")}. ` +
          (trial.miss ? `Local UV ${point(trial.miss.uv)}. Edge clearance ${n(trial.miss.edge)} mm.` :
            "Finite image position held."))
    ].filter(Boolean).join("\n")
  }

  drawBarPoints(bar, cross) {
    const canvas = this.element("bar-points")
    canvas.hidden = !bar && !cross
    if (canvas.hidden) return
    const ink = canvas.getContext("2d")
    if (!ink) return
    const locate = ([u, v]) => [134 + u * 230, 65 - v * 90]
    canvas.dataset.regardAddress = bar ? (bar.phase === "returned" ? "0,0" : bar.address.join(",")) : ""
    canvas.dataset.crossAddress = cross ? cross.address.join(",") : ""
    canvas.dataset.crossChart = cross?.held.chart ?? ""
    ink.fillStyle = "#142327"
    ink.fillRect(0, 0, 268, 142)
    ink.strokeStyle = "#9baeb0"
    ink.strokeRect(19, 20, 230, 90)
    ink.beginPath()
    ink.moveTo(128, 65)
    ink.lineTo(140, 65)
    ink.moveTo(134, 59)
    ink.lineTo(134, 71)
    ink.stroke()

    if (bar) {
      const [x, y] = locate(bar.phase === "returned" ? [0, 0] : bar.address)
      ink.beginPath()
      ink.arc(x, y, 4, 0, Math.PI * 2)
      ink.fillStyle = "#98e5d3"
      ink.fill()
    }
    if (cross) {
      const [x, y] = locate(cross.address)
      ink.beginPath()
      ink.arc(x, y, 8, 0, Math.PI * 2)
      ink.strokeStyle = "#ffd18e"
      ink.lineWidth = 2
      ink.stroke()
      ink.lineWidth = 1
    }
    ink.font = "13px system-ui"
    ink.fillStyle = "#fff4e2"
    ink.fillText("● Current Regard     ○ Cross LOCK", 26, 130)
  }

  bindWobblingContact() {
    const canvas = this.element("wobbling-diagram")
    const status = this.element("wobbling-contact")
    if (!canvas || !status) return
    const contacts = new Map()
    let startingSeparation = null
    const readPosition = event => [event.clientX, event.clientY]
    const separation = () => {
      const [first, second] = contacts.values()
      return Math.hypot(second[0] - first[0], second[1] - first[1])
    }

    this.listen(canvas, "pointerdown", event => {
      if (event.button !== 0 || contacts.size >= 2 ||
          (contacts.size === 1 && event.pointerType !== "touch")) return
      contacts.set(event.pointerId, readPosition(event))
      canvas.setPointerCapture(event.pointerId)

      if (contacts.size === 2) startingSeparation = separation()
      status.textContent = contacts.size === 2
        ? `Two contacts · ${startingSeparation.toFixed(2)} CSS px apart. Compare squeeze or spread, then elect a prepared Fold.`
        : "Contact on the PRETEND view. Use the Fold buttons to elect or release the pinch."
    })
    this.listen(canvas, "pointermove", event => {
      if (!contacts.has(event.pointerId)) return
      contacts.set(event.pointerId, readPosition(event))
      if (startingSeparation === null) return
      const delta = separation() - startingSeparation
      status.textContent = `Two contacts · separation ${separation().toFixed(2)} CSS px · change ${delta.toFixed(2)} CSS px. The elected Fold is unchanged.`
    })
    for (const name of ["pointerup", "pointercancel", "lostpointercapture"]) {
      this.listen(canvas, name, event => {
        if (!contacts.delete(event.pointerId)) return
        startingSeparation = null
        status.textContent = name === "pointerup" ?
          "Contact lifted. The Human keeps their HALF." : "Contact ended. The Human keeps their HALF."
      })
    }
  }

  renderFiveStations(witness, cross) {
    const panel = this.element("five-stations")
    const status = this.element("five-stations-status")
    const table = this.element("five-stations-rows")
    const values = this.element("five-stations-values")
    const buttons = [...panel.querySelectorAll("button[data-station-regard]")]
    if (!witness?.rows) {
      status.textContent = witness?.refusal ?? ""
      table.replaceChildren()
      values.textContent = ""
      for (const button of buttons) button.disabled = true
      return
    }
    const {rows, maximum, chart, body, first_missing} = witness
    const row = rows.find(item => item.station === this.fiveStation) ?? rows[0]
    const [start, end] = [rows[0].station, rows.at(-1).station]
    this.fiveStation = row.station
    const signedHeight = n => `${n < 0 ? "" : "+"}${n.toFixed(4)}`
    const point = coordinates => `(${coordinates.map(n => Number(n.toFixed(9))).join(", ")})`
    const next = [
      `Station ${row.station}.`,
      cross ? "Your point is still held." : "The Cross is open.",
      `Chart ${chart}. Prepared trial ${signedHeight(row.signed_up)} EX-TENT UP.`,
      row.station === maximum ? "Greatest departure." : "",
      row.station === end ? first_missing : ""
    ].filter(Boolean).join(" ")
    if (status.textContent !== next) status.textContent = next
    for (const button of buttons) {
      const key = Number(button.dataset.stationRegard)
      button.disabled = (key === -1 && row.station === start) || (key === 1 && row.station === end)
    }
    table.replaceChildren(...rows.map(item => {
      const tr = document.createElement("tr")
      if (item.station === row.station) tr.setAttribute("aria-current", "true")
      for (const [index, word] of [`Station ${item.station}`, point(item.reference), signedHeight(item.signed_up)].entries()) {
        const cell = document.createElement(index === 0 ? "th" : "td")
        if (index === 0) cell.scope = "row"
        cell.className = "pr-3"
        cell.textContent = word
        tr.append(cell)
      }
      return tr
    }))
    values.textContent = [
      `${row.id} · ${witness.region} · source revision ${witness.source_revision}.`,
      `Fixed reference ${point(row.reference)} · trial ${point(row.trial)} · signed delta ${point(row.delta)}.`,
      `Seat ${point(body.seat)} · offset ${point(row.from_seat)}.`,
      `Sacral ${point(body.sacral)} · offset ${point(row.from_sacral)}.`,
      `Left XT ${point(body.left_xt)} · offset ${point(row.from_left.offset)} · inverse ${point(row.from_left.inverse)}.`,
      `Right YT ${point(body.right_yt)} · offset ${point(row.from_right.offset)} · inverse ${point(row.from_right.inverse)}.`,
      `Return to source A ${point(row.native_inverse)} · ${witness.intervals.length} intervals · return order ${witness.return_order.join(" → ")}.`,
      `A04 relative address ${row.a04_address} at ${row.relative_degrees}° · installed Gauge transfer held.`,
      ...witness.hip_pitches.map(({pitch, axis, returned, out_reading: read}) =>
        `Hip pitch ${pitch}° about ${point(axis)} · hips and S ${read.after.map(point).join(" → ")} · inverse ${returned.map(point).join(" → ")}. Station reference stays fixed.`),
      cross ? `Held Cross ${point(cross.point)} · original datum ${cross.datum}.` : "",
      `W/M held. ${witness.w_m_first_missing}`
    ].filter(Boolean).join("\n")
  }

  renderWobblingSquare(bar, point) {
    const panel = this.element("wobbling-square")
    const w = bar?.wobbling
    panel.hidden = !w
    if (!w) {
      if (!bar) this.fiveStation = 24
      this.element("wobbling-contact").textContent = ""
      return
    }

    const cross = this.native.bar_cross
    this.renderFiveStations(w.five_stations, cross)
    const {five, square, netting, body, cup, seventh, halves} = w
    this.element("wobbling-reststanding").textContent = seventh.re_standing.refusal
    const line = values => values.map(point).join(" → ")
    const displace = five.offset.map(value => Number(value.toFixed(6)))
    const held = bar.phase === "returned"
    const cut = netting.pocketing.cut
    panel.dataset.barPhase = bar.phase
    panel.dataset.fold = String(Math.sign(square.angle_degrees))
    this.element("wobbling-point").textContent =
      `Reliable CENTER ${point(five.reference)} · ${held ? "held" : "particular"} FIVE ${point(five.point)} · ` +
      `OFFSET ${point(displace)} EX-TENT · ${cut?.finite ? "finite Pocketing incidence" : "finite Pocketing miss"}. ` +
      `${square.angle_degrees ? "Pinch " + square.angle_degrees.toFixed(6) + "°." : "Flat reference."} ` +
      "The Human keeps their HALF."
    const opacity = course => {
      const glass = course.visible_glass.join(" → ") || "none"
      return `Glass ${glass}; opaque stop ${course.opaque_stop ?? "none"}; misses ${course.misses.join(", ") || "none"}`
    }

    const fromOne = netting.offset_from_one
    const leadingGlass = fromOne.extension.hits.find(row => row.face === "near")
    this.element("wobbling-values").textContent = [
      `Door ONE Line ${line(five.line)} · datum ${bar.datum.source}.`,
      `Own ordered FOUR ${line(bar.datum.four)} · Return to ${point(five.return)}.`,
      ...halves.offices.map(half => `${half.office} ½ EX-TENT · ${line(half.ends)}`),
      halves.one && `ONE ${line(halves.one)} · joint ${point(halves.joint)} · inverse ${line(halves.inverse)}.`,
      `ONE Eye Bar ${line(netting.stationary_aim)} · ONE Projectioning Line ${line(netting.light_line)}.`,
      `Eye forward · ${opacity(netting.eye_courses.forward)}. Reverse · ${opacity(netting.eye_courses.reverse)}.`,
      `Light forward · ${opacity(netting.light_courses.forward)}. Reverse · ${opacity(netting.light_courses.reverse)}.`,
      `Level seated Eye · ${opacity(netting.level_eye)}. Equal-depth lateral trial · ${opacity(netting.lateral_miss)}.`,
      `Prepared √2 from ONE ${point(fromOne.from)} → ${point(fromOne.toward)} · OFFSET ${point(fromOne.vector)}.`,
      leadingGlass && `Front Glass on the extended Line at ${point(leadingGlass.cut.point)}, t=${leadingGlass.cut.parameter.toFixed(6)}.`,
      `Pinch ends and joint ${line(square.pinch.ordered)} · .010 each · ` +
        `lever ${square.pinch.lever.toFixed(6)} · signed angular ends ${square.pinch.angles_degrees.map(n => n.toFixed(6)).join("°, ")}°.`,
      `Diagonal B hinge ${line(square.diagonal_b)} · Invariant Six Return along Diagonal A ${line(square.diagonal_a_reverse)}.`,
      `Globular A04 prepared ${w.scissoring.samples.map(row => `${row.address} at ${row.degrees}°`).join(" · ")}. ${w.scissoring.first_missing}`,
      `Fold inverse ${point(square.inverse)} · stock FIVE .010 tips ${line([square.structural_tips.unrotated, square.structural_tips.from, square.structural_tips.rotated])}.`,
      `Stock tip separation ${square.structural_tips.magnitude.toFixed(9)} EX-TENT · distinct PRETEND opposed span ${square.pinch.span.extent.toFixed(3)}.`,
      `Seated Hip–Sacral THREE ${line(body.ordered)} · W ${line(body.w_seam)} · W inverse ${line(body.reverse_w_seam)}. ${body.w_m_refusal}`,
      `World rise ${body.hip.neutral_up.toFixed(6)} · inclined V ${body.hip.inclined_v.toFixed(6)}. ${body.first_missing}`,
      `ONE from ground to Seat ${line([w.body_from_one.ground, w.body_from_one.seat])} · Seat to Eye ${point(w.body_from_one.eye_from_seat)} · Light ${point(w.body_from_one.light)}.`,
      `Archived hip minus current sacral pivot ${point(w.body_from_one.archived_hip_from_sacral)}.`,
      ...w.body_from_one.landmarks.map(row => `${row.id} from Seat ${point(row.offset)} · inverse ${point(row.inverse)}.`),
      ...w.body_from_one.holds,
      `Cup and Collar axis ${line(cup.collar_axis)} · four Sailcloth purchases ${line(cup.sailcloth)} · ` +
        `Valve clearance ${cup.order.separation.toFixed(6)} EX-TENT · ${cup.first_missing}`,
      `135° Projectioning and 180° RE-SOUNDING · ${line(cup.mixing)} · prepared separate orientations.`,
      `SEVENTH ${seventh.bridge.points.map(row => row.address).join(" → ")} · inverse ${seventh.bridge.return_order.join(" → ")}.`,
      ...seventh.groundward_feet.map(row => `Station ${row.station} · Water Table foot ${point(row.from)} → ${point(row.up)} · ` +
        `rise ${row.height.toFixed(6)} · structural left-edge margin ${row.left_edge_margin.toFixed(9)} · ` +
        `circular Water Table rim margin ${row.rim_margin.toFixed(9)}.`),
      `Structural left edge ${line(seventh.table.structural_left_edge)} · circular rim from ${point(seventh.table.center)}.`,
      `Table references ${line(seventh.table_references)}. ${seventh.first_missing}`,
      `Table order ${seventh.prepared_orders.furnishing.join(" → ")} · reciprocal ${seventh.prepared_orders.traversaling.join(" → ")}.`,
      `Station 28 projected rim margin ${seventh.bridge_landing.rim_margin.toFixed(9)}. ` +
        "27 → 28 needs the directed mounted receiver and same-occurrence support.",
      `Helix ${seventh.helix.stations.length} points / ${seventh.helix.interval_count} intervals · ` +
        `pitch ${point(seventh.helix.pitch)} · radius ${seventh.helix.radius.toFixed(6)}. ${seventh.helix.first_missing}`,
      `Helix return ${seventh.helix.reverse.map(row => row.index).join(" → ")}.`,
      `Placed coil ${seventh.helix.placed_sample_count} samples · stations 8 and 16 ${line([seventh.helix.ground_to_seat_turn.from.regarded, seventh.helix.ground_to_seat_turn.toward.regarded])}.`,
      `U13 .50, prepared TWO at sample ${seventh.helix.u13.prepared_next.dense_sample} · prepared comparison alongside FIVE.`,
      `OAG at the registered Table center ${point(seventh.gauge.center)} · pivot ${seventh.gauge.pivot_degrees}° about ${point(seventh.gauge.axis)} · reciprocal ${seventh.gauge.reciprocal_degrees}°.`,
      ...seventh.gauge.comparisons.map(row => `Station ${row.station} · A04 ${row.address} · raised arc ${point(row.raised_traversal)} · raised Gauge ${point(row.raised_gauge)} · inverse ${point(row.inverse)} · radial gap ${row.radial_gap.toFixed(3)} EX-TENT.`),
      ...seventh.gauge.sector.rows.map(row =>
        `Station ${row.station} · coil sample ${row.sample}/${seventh.gauge.sector.chord_count} · ${row.relative_up.toFixed(5)} EX-TENT relative UP · ${row.letter}${row.occurrence.split("-").at(-1)} · ${point(row.chart_point)} → native ${point(row.inverse)}.`),
      `Station 26 · placed-chord point ${point(seventh.gauge.sector.address_26.exact)} · sample offset ${seventh.gauge.sector.address_26.placed_sample_offset.toFixed(9)} EX-TENT.`,
      ...Object.entries(seventh.gauge.sector.address_26.resolutions).map(([divisions, reading]) =>
        `${divisions} subdivisions · ${reading.occurrence} · bracket ${reading.bracket.map(n => n.toFixed(3)).join("→")} · snap error ${reading.snapped_offset.toFixed(9)}, straight interpolation error ${reading.interpolated_offset.toFixed(9)} EX-TENT · leading Toe ${point(reading.toes.leading.point)} · trailing Toe ${point(reading.toes.trailing.point)}.`),
      ...seventh.gauge.sector.seams.map(seam =>
        `Seam ${seam.address.toFixed(2)} at ${point(seam.point)} · descending into ${seam.descending_into} · ascending into ${seam.ascending_into}.`),
      `N18 · common leading CENTER error ${seventh.gauge.sector.n18_comparison.common_rim_center_error.toExponential(3)} EX-TENT · leading-Toe separation ${seventh.gauge.sector.n18_comparison.leading_toe_separation.toFixed(9)} EX-TENT.`,
      `FOUR · centered ${seventh.gauge.sector.four_bearing.centered}° · from H ${seventh.gauge.sector.four_bearing.actual.toFixed(6)}° · Station 25 ${seventh.gauge.sector.four_bearing.station_25}° · difference ${seventh.gauge.sector.four_bearing.difference.toFixed(6)}° · finite UV ${formatValue(seventh.gauge.sector.four_bearing.station_25_read.uv)}.`,
      seventh.gauge.sector.first_missing,
      `Station 26 and coil sample 42 · aligned bearing residual ${seventh.gauge.sample_42.bearing_residual.toExponential(2)}. U13 and prepared TWO retain sample ${seventh.gauge.u13.dense_sample}. ${seventh.gauge.first_missing}`,
      ...seventh.gauge.tines.map(tine => `${tine.office} · ${line(tine.endpoints)} · inverse ${line([...tine.endpoints].reverse())}.`),
      `ZEROETH Bearing ${line(seventh.gauge.zeroeth.line)} · return ${line([...seventh.gauge.zeroeth.line].reverse())}.`
    ].filter(Boolean).join("\n")

    this.element("wobbling-values").textContent += "\n" + [
      `Preview Fold on the ${square.face} · image ${point(square.particular)} · inverse ${point(square.inverse)}.`,
      cross && `Held Fold on the ${cross.locality.fold.face} · image ${point(cross.locality.fold.image)} · inverse ${point(cross.locality.fold.inverse)}.`,
      `Fixed normal ${point(square.normals.fixed)} · moving normal ${point(square.normals.moving)}. The crease keeps both faces available.`,
      ...square.reference_marks.map(mark => `${mark.office.replaceAll("_", " ")} ${point(mark.original)} → ${point(mark.image)} · inverse ${point(mark.inverse)}.`)
    ].filter(Boolean).join("\n")
    this.drawWobblingSquare(square, netting, held, cross?.locality.fold)
  }

  drawWobblingSquare(square, netting, held, crossFold) {
    const canvas = this.element("wobbling-diagram")
    const pen = canvas.getContext("2d")
    if (!pen) return
    pen.clearRect(0, 0, canvas.width, canvas.height)
    pen.fillStyle = "#142327"
    pen.fillRect(0, 0, canvas.width, canvas.height)
    pen.font = "15px system-ui"
    pen.fillStyle = "#f4ece0"
    pen.fillText("Monitor · prepared view", 16, 24)
    pen.fillText("Square · oblique", 276, 24)

    const stroke = (vertices, color, close = false) => {
      pen.beginPath()
      vertices.forEach(([x, y], i) => i === 0 ? pen.moveTo(x, y) : pen.lineTo(x, y))
      if (close) pen.closePath()
      pen.strokeStyle = color
      pen.lineWidth = 2
      pen.stroke()
    }
    const dot = ([x, y], color, radius) => {
      pen.beginPath()
      pen.arc(x, y, radius, 0, Math.PI * 2)
      pen.fillStyle = color
      pen.fill()
    }
    const screen = [130, 115]
    const projected = netting.light_courses.forward.hits.find(row => row.face === "monitor_near")
    stroke([[28, 54], [232, 54], [232, 174], [28, 174]], "#9baeb0", true)
    stroke([[120, 115], [140, 115]], "#9baeb0")
    stroke([[130, 105], [130, 125]], "#9baeb0")
    if (projected && !held) {
      const [u, v] = projected.cut.uv
      const target = [28 + 204 * u, 174 - 120 * v]
      stroke([screen, target], "#ffd18e")
      dot(target, "#ffd18e", 4)
    }

    const oblique = foldedSquareCanvasPoint
    const {before, after, point, folded_point: folded} = square.local
    stroke(before.map(oblique), "#9baeb0", true)
    stroke(after.map(oblique), "#98e5d3", true)
    stroke([[0, 4, 0], [4, 0, 0]].map(oblique), "#98e5d3")
    stroke([[0, 0, 0], [4, 4, 0]].map(oblique), "#9baeb0")
    dot(oblique([2, 2, 0]), "#f4ece0", 3)
    if (!held) {
      stroke([point, folded].map(oblique), "#98e5d3")
      dot(oblique(folded), "#98e5d3", 4)
    }
    if (crossFold) {
      const [x, y] = oblique(crossFold.local.folded_point)
      pen.beginPath()
      pen.arc(x, y, 8, 0, 2 * Math.PI)
      pen.strokeStyle = "#ffd18e"
      pen.lineWidth = 2
      pen.stroke()
    }
  }

  renderInauguralPreparation() {
    const panel = this.element("native-preparation")
    if (!panel) return
    const prepared = this.element("native-iii").open ? this.native.preparation : null
    panel.hidden = !prepared
    if (this.inauguralDrawing) {
      this.inauguralDrawing.removeFromParent()
      discard(this.inauguralDrawing)
      this.inauguralDrawing = null
    }
    if (prepared) {
      const labels = prepared.half_offices.map(({office}) => {
        const item = document.createElement("li")
        item.textContent = office
        return item
      })
      panel.querySelector("ul").replaceChildren(...labels)
      if (this.scene) {
        this.inauguralDrawing = new THREE.Group()
        this.inauguralDrawing.visible = this.theatreMode === "machine"
        this.inauguralDrawing.add(stroke(prepared.needle, accent, {dashed: true}))
        for (const half of prepared.half_offices)
          this.inauguralDrawing.add(stroke(half.points, 0x83dfd3))
        this.scene.add(this.inauguralDrawing)
      }
    }
    if (this.scene) this.invalidate()
  }

  renderNativeCross(table, showCross) {
    if (!this.scene) return
    const key = table ? JSON.stringify([table, showCross]) : null
    if (key === this.nativeCrossKey) return
    this.nativeCrossKey = key
    if (this.nativeCross) {
      this.scene.remove(this.nativeCross)
      for (const part of this.nativeCross.children) {
        part.geometry.dispose()
        part.material.dispose()
      }
      this.nativeCross = null
    }
    if (table) {
      const [x, y, z] = table.table
      const mark = 0.09
      this.nativeCross = new THREE.Group()
      this.nativeCross.add(line(table.tablePath, 0x93c9ba, 1.2))
      if (showCross) {
        this.nativeCross.add(line([[x - mark, y, z], [x + mark, y, z]], accent, 3),
          line([[x, y, z - mark], [x, y, z + mark]], accent, 3))
      }
      this.scene.add(this.nativeCross)
    }
    this.invalidate()
  }

  renderRehearsal() {
    const {phase, door, lock, reading} = this.rehearsal
    for (const button of this.element("coming-aboard").querySelectorAll("[data-rehearsal]")) {
      const visible = {touch: phase === "rest", swirl: phase === "seated", door: phase === "within",
        lock: phase === "within" && Boolean(door), confirm: Boolean(lock), reset: phase !== "rest"}
      button.hidden = !visible[button.dataset.rehearsal]
    }
    const status = {
      rest: "Read-only rehearsal · AT REST",
      seated: "Rehearsal POOF · Draw the signed SWIRL in the aperture, or replay it.",
      within: lock ? "Rehearsal LOCK · ROOMING 1 · Pocketing 1" :
        door ? `Surveyed Door 1 · ${door.floorSource}. Mounted passage remains open.` :
          "Rehearsal FROM WITHIN · Regard a Gallery Door.",
      confirmed: `Rehearsal Confirmationing · ROOMING 1 · Pocketing 1 · ${reading?.pocket ?? ""}`
    }
    this.element("coming-aboard").dataset.phase = phase
    this.element("rehearsal-status").textContent = status[phase]
  }

  rehearseGesture(event) {
    const {pointerId: id, type} = event
    const contact = this.rehearsalContact
    const native = this.native.phase === "seated" && this.element("native-iii").open
    const rehearsal = this.rehearsal.phase === "seated" && this.element("coming-aboard")?.open
    if (!contact && !(type === "pointerdown" && event.isPrimary && event.button === 0 &&
        event.target === this.canvas && (native || rehearsal))) return false
    if (contact && id !== contact.id) {
      if (this.conjoint && type === "pointerdown") this.cancelRehearsalGesture()
      return true
    }
    const rect = this.canvas.getBoundingClientRect()
    const sample = [550 * (event.clientX - rect.left) / rect.width, 544 * (event.clientY - rect.top) / rect.height]
    if (type === "pointerdown") {
      this.rehearsalContact = {id, native, samples: [sample], yaw: this.model.view.yaw, radians: 0}
      this.aperture.setPointerCapture(id)
      this.canvas.focus({preventScroll:true})
    } else if (type === "pointermove") {
      contact.radians += swirlStep(contact.samples.at(-1), sample)
      contact.samples.push(sample)
      this.model.view.yaw = contact.yaw + THREE.MathUtils.clamp(contact.radians / 8, -0.6, 0.6)
      this.invalidate()
    } else {
      this.cancelRehearsalGesture()
      if (type === "pointerup") {
        contact.samples.push(sample)
        const samples = nativeSwirlSamples(contact.samples)
        if (!samples) {
          const status = this.element(contact.native ? "native-status" : "rehearsal-status")
          status.textContent = "The SWIRL could not be read within the native sample range. Draw it again."
        } else if (contact.native) this.nativeAction("swirl", {samples})
        else this.rehearse("swirl", {samples})
      }
    }
    return true
  }

  cancelRehearsalGesture() {
    const contact = this.rehearsalContact
    if (!contact) return
    this.rehearsalContact = null
    this.model.view.yaw = contact.yaw
    if (this.aperture.hasPointerCapture(contact.id)) this.aperture.releasePointerCapture(contact.id)
    this.invalidate()
  }

  toggleBearing(address) {
    if (this.bearingView) {
      this.restoreBearing()
      return
    }
    const thing = this.things.get(address)
    const {perch, pinning, out_bearing: out} = thing?.registration ?? {}
    if (!this.camera || address !== this.context?.selected?.id) return
    if (perch) {
      const view = this.model.view
      this.bearingView = {...view, center: view.center.clone()}
      view.center.copy(vector(perch.origin))
      const sight = vector(perch.groundward.eye).sub(view.center)
      view.range = sight.length()
      view.zoom = 1
      view.yaw = Math.atan2(sight.x, sight.z)
      view.elevation = Math.asin(sight.y / view.range)
      this.aperture.dataset.outBearing = address
      this.element("out-bearing").textContent = "Return to prior Bearing"
      this.invalidate()
      return
    }
    if (!pinning || !out) return
    const normal = vector(pinning.normal).normalize()
    const outInFace = vector(out).addScaledVector(normal, -vector(out).dot(normal))
    if (outInFace.lengthSq() < 1e-12) return
    const sight = normal.clone().add(outInFace.normalize()).normalize()
    const view = this.model.view
    this.bearingView = {...view, center: view.center.clone()}
    const corners = thing.shapes.find(shape => shape.kind === "face").points
    view.center = corners.reduce((center, p) => center.add(vector(p)), new THREE.Vector3())
      .divideScalar(corners.length)
    view.yaw = Math.atan2(sight.x, sight.z)
    view.elevation = Math.asin(sight.y)
    this.aperture.dataset.outBearing = address
    this.element("out-bearing").textContent = "Return from OUT Bearing"
    this.invalidate()
  }

  restoreBearing() {
    if (!this.bearingView) return false
    this.model.view = this.bearingView
    this.bearingView = null
    this.element("cob-bearing").textContent = "Take up COB’s Regarding"
    delete this.aperture.dataset.outBearing
    this.element("out-bearing").textContent = this.things.get(this.selected)?.registration.perch ?
      "Regard Flat from seated HERE" : "45° OUT Bearing"
    this.invalidate()
    return true
  }

  orbit(dx, dy) {
    this.roundabout?.release()
    pivotOrbit(this.model.view, dx, dy, this.canvas.clientWidth, this.canvas.clientHeight)
  }

  pan(dx, dy) {
    this.roundabout?.release()
    const view = this.model.view
    const scale = orbitPanScale(view, this.camera.getEffectiveFOV(), this.canvas.clientHeight)
    const across = new THREE.Vector3().setFromMatrixColumn(this.camera.matrixWorld, 0)
    const up = new THREE.Vector3().setFromMatrixColumn(this.camera.matrixWorld, 1)
    view.center.addScaledVector(across, -dx * scale).addScaledVector(up, dy * scale)
  }

  moveRange(factor) {
    rangeOrbit(this.model.view, factor, this.model.span)
  }

  act(action) {
    this.roundabout?.release()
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
        if (this.restoreBearing()) break
        model.view = {...model.initial, center: model.initial.center.clone()}
        this.isolated = false
        this.updateSelection()
        break
    }
    this.invalidate()
  }

  key(event) {
    if (!this.renderer || this.aperture.dataset.renderer === "fallback" || event.ctrlKey || event.metaKey) return
    if (event.key === "Escape" && this.rehearsalContact) {
      this.cancelRehearsalGesture()
      event.preventDefault()
      return
    }
    if (event.key === "Escape" && this.escapeFurnishing()) {
      event.preventDefault()
      return
    }
    if (event.key === "Escape" && this.restoreBearing()) {
      event.preventDefault()
      return
    }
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

  regardCard(row, action, receiver, read) {
    const material = action === "material"
    const pose = material ? receiver.approaches[row.id] : row[action]
    const {eye, focus, hit} = pose
    const direction = vector(focus).sub(vector(eye))
    if (!direction.lengthSq()) return "Coincident reference refused."
    this.drawCardMeasure(read, "developed")
    this.cardMeasure.add(stroke(row.corners, 0x82cbbf, {closed: true}),
      stroke([row.from.focus, row.through.focus], accent, {dashed: true}),
      marker(row.through.focus, 0xf8b370, .035))
    this.viewFrom(eye, focus)
    this.invalidate()
    if (!material) return hit.inside ? "Center within the source face." :
      "Upper-right boundary. Finite entry refused."
    const {centered, native, identity, phase} = receiver
    // Incidence points are chart-local. The ray parameter survives the
    // signed transform, so reconstruct the intersection in scene coordinates.
    const contact = hit && vector(eye).addScaledVector(direction, hit.parameter)
    const ray = new THREE.Ray(vector(eye), direction.normalize())
    const monitor = new THREE.Box3(...receiver.monitor.map(vector))
    const stop = ray.intersectBox(monitor, new THREE.Vector3())
    const blocked = monitor.containsPoint(ray.origin) || (stop && hit && hit.parameter > 0 &&
      stop.distanceTo(ray.origin) < contact.distanceTo(ray.origin) - 1e-9)
    const verdict = !pose.forward_inside ? "No forward finite contact." :
      blocked ? "Monitor obstructs this direction." : "Forward interior comparison. Visibility remains separate."
    const color = pose.forward_inside && !blocked ? 0x82cbbf : 0xf58f7d
    this.cardMeasure.add(stroke(native, color, {closed: true}), stroke(centered, accent),
      stroke(native.slice(0, 2), 0x76c9c6), marker(centered[1], accent, .035))
    if (hit && hit.parameter > 0) this.cardMeasure.add(stroke([eye, blocked && stop ? stop.toArray() : contact.toArray()], color, {dashed: true}))
    return (read.chart === "A" ? "RE-STEPPING Wall pause" : "Purchasing Surfacing") +
      " · " + phase + " · " + identity.pocket + " · " + identity.draft_revision +
      ". SECOND XT toward YT · " + receiver.axes.yt.map(n => n.toFixed(4)).join(" / ") + ". " + verdict
  }

  drawCardMeasure(reading, measure, references) {
    if (!this.scene) return
    this.cardMeasure?.removeFromParent()
    if (this.cardMeasure) discard(this.cardMeasure)
    this.cardMeasure = null
    if (reading) {
      const group = new THREE.Group()
      if (measure === "datum") {
        const {zero, human, through} = references.tenth
        group.add(marker(zero, 0x82cbbf), stroke(through, 0xf8b370),
          ...Object.values(human).map(coordinate => marker(coordinate, accent)))
      } else if (measure === "fifth") {
        const {structural, wall, direct} = references.fifth
        group.add(stroke(structural, accent), stroke(wall.face, 0x82cbbf, {closed: true}),
          stroke(direct.ray, 0xf18c79, {dashed: true}))
        if (wall.contact) group.add(marker(wall.contact.point, 0xf8b370))
        if (wall.outside) group.add(marker(wall.outside.point, 0xf18c79))
      } else {
        this.drawBearingMeasure(group, reading, measure)
      }
      this.cardMeasure = group
      this.scene.add(group)
    }
    this.invalidate()
  }

  drawBearingMeasure(group, reading, measure) {
    const {perimeter, path, projected} = reading.measuring.native
    const start = vector(path[0])
    const delta = vector(path.at(-1)).sub(start)
    const length = delta.length()
    const endpoints = [path[0], path.at(-1)]
    const nativeBow = measure === "bow" && reading.bow?.native
    const points = nativeBow || {developed: path, projected}[measure] || endpoints
    group.add(stroke(perimeter, 0x82cbbf, {closed: true}),
      stroke(points, accent, {dashed: measure === "projected"}))
    if (length > 0) {
      const tip = Math.min(length / 4, .2)
      const arrow = new THREE.ArrowHelper(delta.normalize(), start, length, 0xf8b370, tip, tip / 2)
      arrow.line.geometry = arrow.line.geometry.clone()
      arrow.cone.geometry = arrow.cone.geometry.clone()
      group.add(arrow)
    }
  }

  renderSeatPairs(pairs,index) {
    const choices=this.element("pair-choices")
    const runs=this.element("pair-runs")
    if (this.pairSource!==pairs) {
      this.pairSource=pairs
      const button=(i,label,hit)=>{
        const el=document.createElement("button")
        el.type="button"
        el.dataset.architecture="atlas-pair"
        el.dataset.value=String(i)
        el.dataset.hit=String(hit)
        el.textContent=label
        return el
      }
      const {groups,rows}=pairs
      const both=rows.filter(row=>row.upper.hit && row.lower.hit).length
      const onlyLower=rows.filter(row=>!row.upper.hit && row.lower.hit).length
      const counts=groups.filter(g=>g.upper && g.lower).map(g=>g.count).join(" + ")
      this.element("pair-counts").textContent=rows.length+" pairs · "+both+" both HIT ("+counts+") · "+onlyLower+" lower only"
      runs.replaceChildren(...groups.map(g=>button(g.first,g.first+"–"+g.last+" "+(g.upper?"HIT":"MISS"),g.upper)))
      choices.replaceChildren(...rows.map(({upper,lower})=>{
        const el=button(upper.index,String(upper.index),upper.hit)
        el.setAttribute("aria-label","Upper "+upper.index+" "+(upper.hit?"HIT":"MISS")+
          ", lower "+lower.index+" "+(lower.hit?"HIT":"MISS"))
        return el
      }))
    }
    pairs.groups.forEach((g,i)=>runs.children[i].setAttribute("aria-pressed",String(index>=g.first && index<=g.last)))
    for (const el of choices.children) el.setAttribute("aria-pressed",String(Number(el.dataset.value)===index))
  }

  destroy() {
    this.doorRegard?.clearMarkers()
    this.cancelOnOnDrag()
    this.conjointRegard?.release(false, false)
    if (this.roomingRegard) discard(this.roomingRegard.drawing)
    this.roomingFashion?.reset(false)
    this.tamping?.clear()
    this.tablePlane?.destroy()
    this.undulation?.finish()
    this.roundabout?.release()
    for (const contact of this.contacts.values()) clearTimeout(contact.disclosure)
    this.onOnRequest = null
    this.score?.clear()
    this.sounding.destroy()
    this.abort.abort()
    this.observeDisclosure.disconnect()
    this.watchSize?.disconnect()
    if (this.frame) cancelAnimationFrame(this.frame)
    this.ninthInscription?.mesh.removeFromParent()
    this.architecture?.group.removeFromParent()
    if (this.architecture) discard(this.architecture.group)
    this.ribbonPreview?.destroy()
    this.scene?.traverse(part => {
      part.geometry?.dispose()
      part.material?.map?.dispose()
      part.material?.dispose()
    })
    this.ninthInscription?.destroy()
    this.renderer?.dispose()
  }
}

export const AtRestAperture = {
  mounted() {
    this.appliance = new Aperture(this.el.closest("#at-rest"), this)
    this.handleEvent("at-rest:context", packet => this.appliance.receiveContext(packet))
    this.handleEvent("at-rest:harbor-authority-changed", () => {
      this.encompassing?.withdrawDoorReceived()
      this.appliance.docenting?.furnishing?.exchange.withdrawIncoming()
    })
    this.appliance.syncContext()
    const course = this.appliance.root.querySelector("[data-ninth-course]")
    if (course) {
      this.courseAbort = new AbortController()
      this.encompassing = new EncompassingCards(course,
        (payload, reply) => this.pushEvent("at-rest-encompassing-read", payload, reply),
        {chart: () => this.appliance.reciprocalNinth ? "B" : "A",
          openAgar: (opener, geometry) => {
            const holding = this.appliance.context?.selected?.groundward?.folder
            if (geometry && holding) this.appliance.readGroundward("open", {agar: {opener, geometry, holding}})
          },
          selected: () => ({rail: 0, seat: 1, "projectioning-cross": 2, table: 3, "working-seam": 3,
            here: 4, "reciprocal-five": 5, six: 6, "ninth-perch": 9})[this.appliance.selected],
          changed: (reading, measure, references) => this.appliance.drawCardMeasure(reading, measure, references),
          view: {
            capture: () => {
              const current = this.appliance.model.view
              return {...current, center: current.center.clone()}
            },
            motor: (read, move) => {
              this.appliance.drawCardMeasure(read, "developed")
              for (const path of move.paths) this.appliance.cardMeasure.add(stroke(path, accent))
            },
            regard: (...args) => this.appliance.regardCard(...args),
            center: points => {
              const box = new THREE.Box3().setFromPoints(points.map(vector))
              box.getCenter(this.appliance.model.view.center)
              this.appliance.invalidate()
            },
            restore: view => {
              this.appliance.model.view = view
              this.appliance.invalidate()
            }
          },
          scroll: document.scrollingElement, signal: this.courseAbort.signal})
    }
  },
  disconnected() {
    this.encompassing?.disconnected()
    this.el.querySelectorAll("[data-gallery-course]").forEach(host=>host.onwristdisconnect?.())
    this.appliance.nativeDoorRequest = null
    this.appliance.inauguralTouch = false
    this.appliance.conjointRegard?.disconnect()
    this.appliance.cancelGroundward(false)
    this.appliance.cancelInput()
  },
  reconnected() { this.appliance.syncContext(true) },
  destroyed() {
    this.courseAbort?.abort()
    this.appliance.destroy()
  }
}
