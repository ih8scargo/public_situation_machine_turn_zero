import {
  addressAt, appoint, cameraFor, choosePocket, comeAboard, currentTerm, fashion, levelName, materialScene, pick,
  prepare, present, project, reference, regard, reregard, reStep, sources, start, takeNeedle, targetsFor, targetVertices,
} from "./model.mjs"
import {bodyDefault, embodied, recordedImpression, registerImpression, resolveImpression, visibility} from "./impression.mjs"
import {prospectiveComparison, standingReferences} from "./prospective.mjs"
import {innerRibbon, world} from "./footing-geometry.mjs"
import {
  acquireFooting, compareNextStock, composedAtRest, createInnerPocket, inspectCeiling,
  qualifyEntry, stageFooting, stepFrame, witnessPassage,
} from "./restep.mjs"
import {add, look, near, scale} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"

const $ = id => document.getElementById(id)
const drawing = $("geometry")
const size = 600
let geometry, material, state
let foldProgress = 1
let stockComparison = null
let angularSettings = bodyDefault
let scene = new URLSearchParams(location.search).has("at-rest") ? "frames" : "regard"

function svg(tag, attributes, content) {
  const element = document.createElementNS("http://www.w3.org/2000/svg", tag)
  for (const [name, value] of Object.entries(attributes)) element.setAttribute(name, value)
  if (content) element.textContent = content
  drawing.append(element)
  return element
}

function text(x, y, value, attributes = {}) {
  svg("text", {x, y, ...attributes}, value)
}

const section = (x1, y1, x2, y2, style) => svg("line", {x1, y1, x2, y2, class: style})
const toPoints = points => points.map(({x, y}) => [x.toFixed(2), y.toFixed(2)].join(",")).join(" ")
function polyline(points, style, close = false, data = {}) {
  if (points.length < 2) return
  svg(close ? "polygon" : "polyline", {points: toPoints(points), class: style, ...data})
}

function course(points, camera, style, closed = false) {
  const pixels = points.map(point => project(point, camera, size))
  if (closed && pixels.every(pixel => pixel.depth > near)) return polyline(pixels, style, true)
  let visible = []
  for (const pixel of pixels) {
    if (pixel.depth > near) visible.push(pixel)
    else {
      polyline(visible, style)
      visible = []
    }
  }
  polyline(visible, style)
}

function mark(point, camera, label, style = "fine") {
  const p = project(point, camera, size)
  if (p.depth <= near) return
  svg("circle", {cx: p.x, cy: p.y, r: 4, class: style})
  text(p.x + 8, p.y - 8, label)
}

function drawRegarding(address, targets) {
  const camera = cameraFor(geometry, address.index)
  const seating = geometry.operating.datum.seat
  const exterior = {...look([11, 7, 12], [4.5, address.turn / 2, -2.5], 1.85), aspect: 1}
  course(geometry.helix, exterior, "helix")
  course(geometry.operating.assembly.frames[0].groundFace, exterior, "fine", true)
  course(geometry.operating.assembly.frames[0].face, exterior, "fine", true)
  course(geometry.operating.assembly.frames[1].face, exterior, "fine", true)
  mark(seating, exterior, "Seat")
  mark(address.helicalPoint, exterior, "Cylinder / " + address.phaseIndex, "active")
  geometry.addresses.filter(room => room.turn === address.turn).forEach(room => {
    course([room.edge, room.helicalPoint], exterior, room === address ? "active" : "fine")
  })
  section(24, 300, 576, 300, "seam")
  text(24, 289, "TOWARD-STANDING")
  text(24, 323, "FROM-STANDING")
  text(24, 555, "ZERO · ONE · TWO · THREE · FOUR · FIVE · SIX · SEVEN · EIGHT · NINE")
  const level = geometry.addresses.filter(room => room.turn === address.turn)
  course([...level.map(room => room.edge), level[0].edge], camera, "fine")
  for (const room of level) {
    mark(room.edge, camera, room.source.id.slice(-2), room === address ? "active" : "fine")
  }
  const edge = project(address.edge, camera, size)
  svg("circle", {cx: edge.x, cy: edge.y, r: 14, class: "active"})
  const cobOutline = state.view.presentation === "Square"
    ? svg("rect", {x: 248, y: 248, width: 104, height: 104, class: "fine"})
    : svg("circle", {cx: 300, cy: 300, r: 52, class: "fine"})
  cobOutline.setAttribute("data-cob-presentation", state.view.presentation)

  for (const target of [...targets].reverse()) {
    // Pocketings share the source ray. Separate their display footprints vertically
    // with camera viewports only when more than one candidate is visible.
    const viewport = pocketCamera(address, target, targets)
    const vertices = targetVertices(target).map(point => project(point, viewport, size))
    const style = target.key === state.view.pocket ? "chosen" : "patch"
    polyline(vertices, style, true, {"data-pocket": target.key})
    const midpoint = project(target.center, viewport, size)
    text(midpoint.x, midpoint.y + 5, target.parent ? "WITHIN " + target.depth : "P" + target.ordinal, {"text-anchor": "middle"})
  }
  text(24, 578, "Projection · " + address.source.id + " edge · " + address.source.angle.toFixed(3) + "°")
}

function pocketCamera(address, target, targets) {
  if (targets.length === 1) return cameraFor(geometry, address.index)
  const regionalAim = [...address.edge]
  regionalAim[1] += (targets.length / 2 - targets.indexOf(target) - .5) * .58
  return {...look(address.eye, regionalAim, 1.3), aspect: 1}
}

function drawMaterial() {
  const {source, profiles} = material
  if (scene === "return") {
    const camera = {...look([9, 4, 5], [3, -.5, -3], 2.3), aspect: 1}
    const arc = geometry.returnArc
    course(arc.points, camera, "active")
    arc.purchases.forEach((sample, index) => mark(arc.points[144 - sample], camera, String(6 - index)))
    mark(arc.points.at(-1), camera, "TOWARD HERE")
    text(24, 565, "Reciprocal reference readback · physical return join pending")
  } else if (scene === "wall" || scene === "reciprocal") {
    const wall = source.wall
    const gallery = scene === "wall"
    const [right, up, normal] = gallery ? wall.galleryBasis : wall.reStepBasis
    const eye = add(wall.reference, scale(normal, 1.5))
    const camera = {...look(eye, wall.reference, 1.4), right, up, aspect: 1}
    course(wall.points, camera, "active", true)
    mark(wall.points[0], camera, "Same source corner")
    mark(wall.reference, camera, "Signed center")
    text(24, 565, gallery ? "LONGHOUSE Gallery Wall · source face" : "RE-STEP Wall · reciprocal face of the same Wall")
  } else if (scene === "tube") {
    const camera = {...look([12, 9, 10], [4.2, 1.9, -2], 2.3), aspect: 1}
    course([source.rail.from, source.rail.toward], camera, "active")
    mark(source.rail.from, camera, "XT TO XT")
    const opening = source.ribbonOpening.signedFrame
    course(opening.aperture, camera, "active", true)
    mark(opening.origin, camera, "Ribbon opening")
    course(source.tube.course.map(frame => frame.point), camera, "tube")
    for (const frame of source.tube.carrier) course(frame.vertices, camera, "fine", true)
    mark(source.tube.source.origin, camera, "Tube issue")
    mark(source.tube.receiver.origin, camera, "Cage mouth")
    mark(source.tube.course.at(-1).point, camera, "Table Tail")
    text(24, 565, "Separate inherited frames · examine the unfitted join")
  } else {
    const camera = {...look([8, 7, 10], [3.6, 2.3, -1.4], 2.45), aspect: 1}
    course(source.gallery.section, camera, "tube")
    mark(source.gallery.floor, camera, "Gallery Floor · DOWN UNDER")
    mark(source.gallery.door, camera, "Gallery Door · NINE", "active")
    for (const landmark of source.gallery.landmarks.slice(0, 2)) {
      mark(landmark.point, camera, landmark.id)
    }
    const allocated = Object.values(state.towardStanding).some(file =>
      file.terms.some(term => term.status === "standing PRETEND"))
    for (const profile of profiles) {
      const {faces} = profile.geometry
      const bounds = profile.standing_locality.bounds
      const center = bounds.map(([min, max]) => (min + max) / 2)
      for (const face of faces) course(face, camera, allocated ? "active" : "fine", true)
      mark(center, camera, profile.id.split("-").at(-1))
    }
    text(24, 565, allocated ? "OVER ACROSS · retained PRETEND Standing" : "Retained v15 receiver profiles · source comparison")
  }
}

function drawProspective() {
  const {registers} = state.framework
  const frame = registers.current.frame
  const useNextCamera = scene === "stock-regard" || scene === "standing-one"
  const chart = useNextCamera && registers.next ? registers.next.frame : frame
  const camera = {...look(world(chart, [5.8, 5.7, -8]), world(frame, [0, 1.9, 1.15]), 2), aspect: 1}
  course(frame.groundFace, camera, "fine", true)
  course(frame.face, camera, "fine", true)
  if (registers.next) {
    course(registers.next.face, camera, "prospective", true)
    course([registers.next.bearing.from, registers.next.bearing.toward], camera, "prospective")
    mark(registers.next.frame.origin, camera, "ONE · available")
  }
  mark(frame.origin, camera, "ZERO · current", "active")
  if (!scene.startsWith("stock") || !stockComparison) return
  const ribbon = scene === "stock-one" ? stockComparison.prospective : stockComparison.current
  course(ribbon.feed.lead.map(point => world(frame, point)), camera, "active")
  for (const band of ribbon.bands) {
    course(band.sections.map(({point}) => world(frame, point)), camera, "helix")
    band.sections.filter((_, i) => i % 10 === 0).forEach(({corners}) =>
      course(corners.map(point => world(frame, point)), camera, "fine", true))
  }
  const hit = ribbon.overpass
  if (hit.first) course([hit.first.point, hit.second.point].map(point => world(frame, point)),
    camera, hit.overlap ? "interference" : "active")
  if (scene === "stock-one") mark(ribbon.floor.worldPoint, camera, "Lowest occupied corner", "interference")
  text(24, 560, "Inner overpass clearance " + ribbon.overpass.clearance.toFixed(6))
  text(24, 581, scene === "stock-one" ? "Active placement · feed and support refusal" :
    scene === "stock-regard" ? "Regard from ONE · occupied placement unchanged" : "Current finite placement")
}

function boxEdges(bounds) {
  const [lo, hi] = bounds
  const v = [lo, [hi[0], lo[1], lo[2]], [hi[0], hi[1], lo[2]], [lo[0], hi[1], lo[2]]]
  const far = v.map(point => [point[0], point[1], hi[2]])
  return [[...v, v[0]], [...far, far[0]], ...v.map((point, i) => [point, far[i]])]
}

function drawImpression(record, comparison) {
  const body = record?.body ?? embodied(geometry, angularSettings)
  const camera = {...look([8.7, 4.8, 6.4], [3, 1.45, -2.4], 2.9), aspect: 1}
  if (scene === "cup" || scene === "collar") {
    course(body.gimbal.post, camera, "fine")
    course(body.cup.purchases, camera, "active", true)
    mark(body.cup.origin, camera, "Sounding Cup")
    mark(body.cup.back, camera, "Bodily back")
    mark(body.gimbal.pivot, camera, "PITTONING reference")
    course([body.eye, add(body.eye, scale(body.headDirection, .6))], camera, "fine")
    course(body.light.ray, camera, "prospective")
    if (scene === "collar" && record) {
      course(record.transfer.comparing, camera, "helix", true)
      mark(record.transfer.collar.origin, camera, "Collar FROM WITHIN")
      course([body.cup.origin, record.transfer.collar.origin], camera, "active")
      course(record.mixing.given, camera, "fine")
      course(record.mixing.particular, camera, "prospective")
      mark(record.mixing.particular[2], camera, "Particular contour")
    }
    return
  }
  if (!record) {
    text(24, 565, "Register the held appointment to read its exact plane.")
    return
  }
  const {plane} = record
  const shape = [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(([u, v]) =>
    add(plane.center, add(scale(plane.right, u * plane.halfSpans[0]), scale(plane.up, v * plane.halfSpans[1]))))
  const sample = scene === "rear" ? comparison.rear : comparison.appointed
  const focused = {...look([7.5, 3.65, .3], [3.4, 1.6, -2.7], 2.3), aspect: 1}
  course(shape, focused, "active", true)
  for (const edge of boxEdges(comparison.stock)) course(edge, focused, "fine")
  course([sample.origin, sample.obstruction ?? sample.target], focused, sample.obstruction ? "interference" : "active")
  mark(sample.origin, focused, scene === "rear" ? "Rear Regarding" : "Appointed approach")
  mark(plane.center, focused, "Same exact plane")
  if (sample.obstruction) mark(sample.obstruction, focused, "Seat-back obstruction", "interference")
  course([record.exactExtent.head.point, record.exactExtent.interimTail.point], focused, "prospective")
  text(24, 565, "Central sight line · " + sample.visibility)
}

function drawFraming() {
  const archived = scene === "archive" ? state.framework.history.at(-1) : null
  const {registers, ribbon, trial, probe, footings} = archived ?? state.framework
  const frame = registers.current.frame
  const camera = {...look(world(frame, [6, 6.75, -8]), world(frame, [-.1, 1.8, 1.15]), 2.15), aspect: 1}
  if (scene === "cubical") {
    const six = registers.whole
    const sourceCamera = {...look([12, 8, -11], [3, 3, 2.5], 2.4), aspect: 1}
    six.edges.forEach(edge => course(edge.map(i => six.vertices[i]), sourceCamera, "fine"))
    course(six.inauguralApproach, sourceCamera, "active")
    mark(six.inauguralApproach[0], sourceCamera, "Ground")
    mark(six.inauguralApproach[1], sourceCamera, "R32 · straight UP halfway", "active")
    text(24, 565, "Whole SIX source chart · local bisection ceiling THREE")
    return
  }
  course(frame.groundFace, camera, "fine", true)
  course(registers.here.face, camera, "fine", true)
  if (scene === "frames") {
    for (const sector of registers.standing.circle) course(sector, camera, "helix")
    const roof = registers.ceiling.corners
    course(roof, camera, "active", true)
    mark(roof[0], camera, "Current ceiling", "active")
    if (registers.next) {
      course(registers.next.face, camera, "prospective", true)
      course([registers.next.bearing.from, registers.next.bearing.toward], camera, "prospective")
      mark(registers.entry.point, camera, "Next entry · prospective")
    }
    mark(registers.standing.center, camera, "Circular Groundward Landinging")
    text(24, 558, "FOUR HERE / TOWARD · minimum " + registers.capacity + " available")
    text(24, 579, "Current framing kept through " + footings.length + " local Footing(s)")
    return
  }
  const candidate = probe ?? trial?.ribbon
  const incoming = probe?.bands[0] ?? trial?.footing
  const shown = candidate && foldProgress < 1
    ? innerRibbon([...footings, incoming], registers, foldProgress)
    : candidate ?? ribbon
  course(shown.feed.lead.map(point => world(frame, point)), camera, "prospective")
  mark(registers.aperture.center, camera, "Fixed feed center", "active")
  shown.bands.forEach((band, slot) => {
    const style = slot === 0 ? "active" : "helix"
    course(band.sections.map(({point}) => world(frame, point)), camera, style)
    band.sections.filter((_, i) => i % 12 === 0).forEach(section =>
      course(section.corners.map(point => world(frame, point)), camera, "fine", true))
  })
  if (shown.overpass.overlap) {
    const {first, second} = shown.overpass
    course([first.point, second.point].map(point => world(frame, point)), camera, "interference")
    mark(world(frame, second.point), camera, "Finite recontact", "interference")
  }
  text(24, 560, "Continuous .16 × .04 strip · newest nearest floor")
  text(24, 580, (archived ? "DEFORMATIONING · prior framed Standing" : probe ? "Stock comparison" :
    trial ? "Staged comparison" : "Retained PRETEND material") +
    " · " + shown.bands.length + " fold(s)" + (candidate ? " · " + Math.round(foldProgress * 100) + "%" : ""))
}

function drawPointer() {
  const term = currentTerm(state)
  const extent = term?.extent ?? state.framework.footings.at(-1)?.extent
  if (!extent) {
    text(24, 560, "Take the Needle and enter the particular material.")
    return
  }
  const {head, interimTail, length} = extent
  const midpoint = scale(add(head.point, interimTail.point), .5)
  const camera = {...look(add(midpoint, [.10, .16, .32]), midpoint, 1.1), aspect: 1}
  course([head.point, interimTail.point], camera, "active")
  mark(head.point, camera, "Head")
  mark(interimTail.point, camera, "Interim Tail")
  mark(midpoint, camera, "Pointer · exact extent reference")
  text(24, 560, "Held signed measure " + length.toFixed(9) + " · revision " + extent.pointer.revision)
}

const ribbonSummary = ribbon => ({...ribbon,
  bands: ribbon.bands.map(({sections, ...band}) => ({...band, sectionCount: sections.length}))})

function frameworkReadback() {
  const {registers, material, footings, ribbon, trial, probe, ceiling, passage, entry, history, result} = state.framework
  return {registers, material, footings, ribbon: ribbonSummary(ribbon),
    trial: trial && {footing: trial.footing, ribbon: ribbonSummary(trial.ribbon)},
    probe: probe && ribbonSummary(probe),
    ceiling, passage, entry, history: history.map(({ribbon, ...standing}) => ({...standing, ribbon: ribbonSummary(ribbon)})), result}
}

function options(element, values, selected) {
  element.replaceChildren(...values.map(([value, label]) => new Option(label, value)))
  element.value = selected
}

function render() {
  const address = addressAt(geometry, state.view.index)
  const targets = targetsFor(state, geometry)
  const term = currentTerm(state)
  const same = state.held?.pocket === state.view.pocket
  const selected = targets.find(target => target.key === state.view.pocket)
  const delta = address.turn - state.view.reference

  const impression = recordedImpression(state)
  const visibilityComparison = impression && visibility(geometry, impression)
  drawing.replaceChildren()
  if (scene === "regard") drawRegarding(address, targets)
  else if (["frames", "cubical", "ribbon", "archive"].includes(scene)) drawFraming()
  else if (scene === "pointer") drawPointer()
  else if (scene.startsWith("standing-") || scene.startsWith("stock-")) drawProspective()
  else if (["cup", "collar", "approach", "rear", "plane"].includes(scene)) drawImpression(impression, visibilityComparison)
  else drawMaterial()
  $("caption").textContent = scene === "regard"
    ? address.turn < 0 ? levelName(address.turn) + " · ROOMING " + (address.ordinal + 1)
      : "ROOMING " + (address.index + 1) + " · " + ((address.turn + 1) * 8) + " extents"
    : $("scene").selectedOptions[0].textContent

  $("standing").textContent = state.pose + (state.cob.ready ? " · COB ready ALONGSIDE" : " · UN-CLASPED")
  $("hold").textContent = term
    ? (same ? "Holding " : "Holding elsewhere · ") + term.material + " · " + state.held.pocket + " · TERM " + term.number + " · revision " + term.revision
    : state.cob.returnedFrom ? "COB returned TOWARD HERE · arc of SIX · material standing OVER ACROSS" : ""
  $("aboard").disabled = state.aboard
  $("prev").disabled = !state.aboard || !addressAt(geometry, address.index - 1)
  $("next").disabled = !state.aboard || !addressAt(geometry, address.index + 1)
  $("down").disabled = !state.aboard || address.turn === geometry.minLevel
  $("up").disabled = !state.aboard || address.turn === geometry.maxLevel
  $("rooming").disabled = !state.aboard
  $("reference").disabled = !state.aboard
  $("pocket").disabled = !state.aboard
  $("appoint").disabled = !selected || Boolean(state.grounding[selected.key])
  $("needle").disabled = !selected || !state.grounding[selected.key] || Boolean(term)
  $("globular").setAttribute("aria-pressed", state.view.presentation === "Globular")
  $("square").setAttribute("aria-pressed", state.view.presentation === "Square")
  $("stringing").disabled = !term || !same || state.view.presentation !== "Square"
  const displayedText = term && same ? term.text : ""
  if ($("stringing").value !== displayedText) $("stringing").value = displayedText
  $("restep").disabled = !term
  $("scene").querySelector('[value="return"]').disabled = !state.cob.returnedFrom
  $("action").textContent = state.lastPassage
    ? state.lastPassage.message ?? "Qualified PRETEND · actual acquisition false · receipt and payout nil" : ""
  $("rooming").value = state.view.index
  $("reference").value = state.view.reference
  $("level-status").textContent = levelName(address.turn) + " · " + (delta === 0 ? "AT reference" :
    Math.abs(delta) + (delta > 0 ? " ABOVE " : " BELOW ") + levelName(state.view.reference))
  const {registers, footings, ceiling, entry, result, history} = state.framework
  $("frame-status").textContent = registers.current.name + " " + (state.framework.frameIndex + 1) + " · " + footings.length + " local / minimum " +
    registers.capacity + " · ceiling " + (ceiling ? "inspected" : "furnished") + " · entry " +
    (entry ? "qualified PRETEND" : registers.entry ? "prospective" : "outside furnished witness") +
    (registers.next ? " · COB TOWARD next Landinging" : "") +
    (history.length ? " · PRETEND frame changes " + history.length : "")
  $("frame-action").textContent = result ? result.status + " · " + result.message : ""
  $("scene").querySelector('[value="archive"]').disabled = history.length === 0
  $("fold-progress").disabled = scene !== "ribbon" || !(state.framework.trial || state.framework.probe)
  $("fold-progress").value = Math.round(foldProgress * 100)
  $("fold-percent").textContent = $("fold-progress").value + "%"
  const registered = Object.keys(state.grounding)
  options($("recall"), [["", "Appointed Pocketings"], ...registered.map(key => [key, key])], "")
  $("recall").disabled = !registered.length
  options($("pocket"), [["", "Select"], ...targets.map(target =>
    [target.key, (target.parent ? "WITHIN " + target.depth : target.ordinal) + " · " + target.distance.toFixed(3)])], state.view.pocket ?? "")
  const write = (id, value) => { $(id).textContent = JSON.stringify(value, null, 2) }
  $("compare-one").disabled = !registers.next || !footings.length
  for (const name of ["stock-current", "stock-regard", "stock-one"]) {
    $("scene").querySelector('[value="' + name + '"]').disabled = !stockComparison
  }
  const {current: caseA, cameraOnly, passive, prospective: caseC} = stockComparison ?? {}
  $("stock-result").textContent = caseC ? caseC.qualification : ""
  write("stock-readback", stockComparison && {zero: stockComparison.zero, one: stockComparison.one, localPurchase: stockComparison.localPurchase,
    current: ribbonSummary(caseA), cameraOnly, passive, prospective: ribbonSummary(caseC)})
  $("angular-action").textContent = state.impressionResult?.message ?? ""
  write("angular-readback", {currentSettings: angularSettings, recorded: impression, visibility: visibilityComparison,
    result: state.impressionResult ?? null})
  write("frame-readback", {...frameworkReadback(), standingReferences: standingReferences(registers)})
  write("grounding", state.grounding)
  write("toward", state.towardStanding)
  write("readback", {current: state.view, address, aboveBelow: delta === 0 ? "AT reference" : delta > 0 ? "ABOVE" : "BELOW",
    cob: state.cob, wheel: "Cylinder", native: material.source.native, lastPassage: state.lastPassage})
}

function update(newState) {
  if (newState.framework.footings !== state.framework.footings) stockComparison = null
  state = newState
  render()
}

function view(name) {
  scene = name
  $("scene").value = name
}

function steer(index) {
  view("regard")
  update(regard(state, geometry, index))
}

function chosen() {
  return targetsFor(state, geometry).find(target => target.key === state.view.pocket)
}

async function load() {
  const pairs = await Promise.all(Object.entries(sources).map(async ([key, path]) => {
    const response = await fetch("/" + path)
    if (!response.ok) throw Error("Could not read " + path)
    return [key, await response.json()]
  }))
  geometry = prepare(Object.fromEntries(pairs), {minLevel: -2})
  material = materialScene(geometry)
  state = composedAtRest(start(), geometry)
  view(scene)
  options($("rooming"), geometry.addresses.map(address => [address.index,
    levelName(address.turn) + " · ROOMING " + (address.ordinal + 1)]), 0)
  options($("reference"), geometry.levels.map(level => [level, levelName(level)]), 0)
  $("aboard").onclick = () => update(comeAboard(state))
  $("prev").onclick = () => steer(state.view.index - 1)
  $("next").onclick = () => steer(state.view.index + 1)
  $("down").onclick = () => steer(state.view.index - 8)
  $("up").onclick = () => steer(state.view.index + 8)
  $("rooming").onchange = event => steer(Number(event.target.value))
  $("reference").onchange = event => update(reference(state, Number(event.target.value), geometry))
  $("pocket").onchange = event => update(choosePocket(state, targetsFor(state, geometry).find(target => target.key === event.target.value)))
  $("appoint").onclick = () => update(appoint(state, chosen()))
  $("recall").onchange = event => {
    if (!event.target.value) return
    scene = "regard"
    $("scene").value = scene
    update(reregard(state, geometry, event.target.value))
  }
  $("needle").onclick = () => update(takeNeedle(state, chosen()))
  $("globular").onclick = () => update(present(state, "Globular"))
  $("square").onclick = () => update(present(state, "Square"))
  $("stringing").oninput = event => update(fashion(state, event.target.value))
  $("restep").onclick = () => update(reStep(state, geometry, $("route").value))
  $("scene").onchange = event => {
    scene = event.target.value
    render()
  }
  $("frame-view").onclick = () => { view("frames"); render() }
  $("nested").onclick = () => { view("regard"); update(createInnerPocket(state, geometry, "within")) }
  $("adjacent").onclick = () => { view("regard"); update(createInnerPocket(state, geometry, "adjacent")) }
  $("stage-fold").onclick = () => { foldProgress = 1; view("ribbon"); update(stageFooting(state, geometry)) }
  $("acquire-fold").onclick = () => { foldProgress = 1; view("ribbon"); update(acquireFooting(state)) }
  $("stock-probe").onclick = () => { foldProgress = 1; view("ribbon"); update(compareNextStock(state)) }
  $("compare-one").onclick = () => {
    stockComparison = prospectiveComparison(state.framework)
    view("stock-one")
    $("scene").querySelector('[value="stock-one"]').disabled = false
    render()
  }
  for (const [key, id] of Object.entries({hip: "hip", head: "head", aim: "aim", plane: "plane", source: "angular-source"})) {
    $(id).onchange = event => {
      angularSettings = {...angularSettings, [key]: key === "source" ? event.target.value : Number(event.target.value)}
      render()
    }
  }
  $("register-impression").onclick = () => { view("approach"); update(registerImpression(state, geometry, angularSettings)) }
  $("resolve-impression").onclick = () => update(resolveImpression(state))
  $("fold-progress").oninput = event => { foldProgress = Number(event.target.value) / 100; render() }
  $("ceiling").onclick = () => { view("frames"); update(inspectCeiling(state)) }
  $("passage").onclick = () => update(witnessPassage(state))
  $("entry").onclick = () => { view("frames"); update(qualifyEntry(state)) }
  $("advance-frame").onclick = () => { view("frames"); update(stepFrame(state, geometry)) }
  drawing.addEventListener("click", event => {
    if (scene !== "regard" || !state.aboard) return
    const {left, top, width} = drawing.getBoundingClientRect()
    const address = addressAt(geometry, state.view.index)
    const targets = targetsFor(state, geometry)
    const hits = targets.map(target => pick(pocketCamera(address, target, targets),
      [target], event.clientX - left, event.clientY - top, width)).filter(Boolean)
    hits.sort((a, b) => a.depth - b.depth)
    if (hits[0]) update(choosePocket(state, hits[0].target))
  })
  drawing.addEventListener("keydown", event => {
    if (event.key !== "ArrowLeft" && event.key !== "ArrowRight") return
    event.preventDefault()
    steer(state.view.index + (event.key === "ArrowLeft" ? -1 : 1))
  })
  drawing.addEventListener("wheel", event => {
    if (!state.aboard || scene !== "regard" || !event.shiftKey || !event.deltaY) return
    event.preventDefault()
    steer(state.view.index + Math.sign(event.deltaY))
  }, {passive: false})
  $("controls").hidden = false
  render()
}

load().catch(error => {
  $("standing").textContent = error.message
  console.error(error)
})
