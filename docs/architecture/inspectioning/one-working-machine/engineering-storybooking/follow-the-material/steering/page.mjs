import {
  appoint, cameraFor, choosePocket, comeAboard, currentTerm, fashion, materialScene, pick,
  prepare, present, project, reference, regard, reregard, reStep, sources, start, takeNeedle, targetsFor, targetVertices,
} from "./model.mjs"
import {add, look, near, scale} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"

const $ = id => document.getElementById(id)
const drawing = $("geometry")
const size = 600
let geometry, material, state
let scene = "regard"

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
  const exterior = {...look([11, 7, 12], [4.5, 1, -2.5], 1.85), aspect: 1}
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
    const viewport = pocketCamera(address, target, targets.length)
    const vertices = targetVertices(target).map(point => project(point, viewport, size))
    const style = target.key === state.view.pocket ? "chosen" : "patch"
    polyline(vertices, style, true, {"data-pocket": target.key})
    const midpoint = project(target.center, viewport, size)
    text(midpoint.x, midpoint.y + 5, "P" + target.ordinal, {"text-anchor": "middle"})
  }
  text(24, 578, "Projection · " + address.source.id + " edge · " + address.source.angle.toFixed(3) + "°")
}

function pocketCamera(address, target, count) {
  if (count === 1) return cameraFor(geometry, address.index)
  const regionalAim = [...address.edge]
  regionalAim[1] += (Math.min(count, 4) / 2 - target.ordinal + .5) * .58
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

function options(element, values, selected) {
  element.replaceChildren(...values.map(([value, label]) => new Option(label, value)))
  element.value = selected
}

function render() {
  const address = geometry.addresses[state.view.index]
  const targets = targetsFor(state, geometry)
  const term = currentTerm(state)
  const same = state.held?.pocket === state.view.pocket
  const selected = targets.find(target => target.key === state.view.pocket)
  const delta = address.turn - state.view.reference

  drawing.replaceChildren()
  if (scene === "regard") drawRegarding(address, targets)
  else drawMaterial()
  $("caption").textContent = scene === "regard"
    ? "ROOMING " + (address.index + 1) + " · " + ((address.turn + 1) * 8) + " extents"
    : $("scene").selectedOptions[0].textContent

  $("standing").textContent = state.pose + (state.cob.ready ? " · COB ready ALONGSIDE" : " · UN-CLASPED")
  $("hold").textContent = term
    ? (same ? "Holding " : "Holding elsewhere · ") + term.material + " · " + state.held.pocket + " · TERM " + term.number + " · revision " + term.revision
    : state.cob.returnedFrom ? "COB returned TOWARD HERE · arc of SIX · material standing OVER ACROSS" : ""
  $("aboard").disabled = state.aboard
  $("prev").disabled = !state.aboard || address.index === 0
  $("next").disabled = !state.aboard || address.index === geometry.addresses.length - 1
  $("down").disabled = !state.aboard || address.turn === 0
  $("up").disabled = !state.aboard || address.turn === 2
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
  const registered = Object.keys(state.grounding)
  options($("recall"), [["", "Appointed Pocketings"], ...registered.map(key => [key, key])], "")
  $("recall").disabled = !registered.length
  options($("pocket"), [["", "Select"], ...targets.map(target =>
    [target.key, target.ordinal + " · " + target.distance.toFixed(3)])], state.view.pocket ?? "")
  const write = (id, value) => { $(id).textContent = JSON.stringify(value, null, 2) }
  write("grounding", state.grounding)
  write("toward", state.towardStanding)
  write("readback", {current: state.view, address, aboveBelow: delta === 0 ? "AT reference" : delta > 0 ? "ABOVE" : "BELOW",
    cob: state.cob, wheel: "Cylinder", native: material.source.native, lastPassage: state.lastPassage})
}

function update(newState) {
  state = newState
  render()
}

function steer(index) {
  scene = "regard"
  $("scene").value = scene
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
  geometry = prepare(Object.fromEntries(pairs))
  material = materialScene(geometry)
  state = start()
  options($("rooming"), geometry.addresses.map(address => [address.index, address.key]), 0)
  options($("reference"), [[0, "Inaugural level"], [1, "Level TWO"], [2, "Level THREE"]], 0)
  $("aboard").onclick = () => update(comeAboard(state))
  $("prev").onclick = () => steer(state.view.index - 1)
  $("next").onclick = () => steer(state.view.index + 1)
  $("down").onclick = () => steer(state.view.index - 8)
  $("up").onclick = () => steer(state.view.index + 8)
  $("rooming").onchange = event => steer(Number(event.target.value))
  $("reference").onchange = event => update(reference(state, Number(event.target.value)))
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
  drawing.addEventListener("click", event => {
    if (scene !== "regard" || !state.aboard) return
    const {left, top, width} = drawing.getBoundingClientRect()
    const address = geometry.addresses[state.view.index]
    const targets = targetsFor(state, geometry)
    const hits = targets.map(target => pick(pocketCamera(address, target, targets.length),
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
