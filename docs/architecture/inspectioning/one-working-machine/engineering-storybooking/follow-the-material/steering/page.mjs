import {assemblyComparison} from "./assembly-comparison.mjs"
import {
  addressAt, appoint, choosePocket, comeAboard, currentTerm, fashion, levelName, materialScene, pick,
  prepare, present, project, reference, regard, reregard, reStep, sources, start, takeNeedle, targetsFor, targetVertices,
} from "./model.mjs"
import {bodyDefault, collarTransfer, embodied, recordedImpression, registerImpression, resolveImpression, visibility} from "./impression.mjs"
import {prospectiveComparison, standingReferences} from "./prospective.mjs"
import {innerRibbon, world} from "./footing-geometry.mjs"
import {
  acquireFooting, compareNextStock, composedAtRest, createInnerPocket, inspectCeiling,
  qualifyEntry, stageFooting, stepFrame, witnessPassage,
} from "./restep.mjs"
import {add, dot, near, scale, subtract} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"

import {appointLevel, depart, enter, furnishRoom, inhabit, opportunity} from "./inhabit.mjs"
import {appointLantern, traverseLantern} from "./closure.mjs"
import {furnishMark, gatherStringing, panAtRest, relinquishLine} from "./deformation.mjs"
import {gaugeReadback, transverseRibbon} from "./reciprocal.mjs"
import {installOrbit} from "./orbit.mjs"

import {beginStringing, installComputing, reading, windowAtView} from "./computation.mjs"
import {connectComputing} from "./mobile-computation.mjs"
import {installHarbor, executiveStep, qualifyHarborEntry} from "./harbor.mjs"
import {connectHarbor} from "./harbor-controls.mjs"
import {applianceReading, connectAppliance, installAppliance, registerBodilyStanding} from "./appliance.mjs"
import {buildRegister, exchangeWitness, footingTable, recoveredCob, verifySource} from "./registration.mjs"
import {connectRegistered} from "./inspection-controls.mjs"
import {approachPoint, bodyOffsets, furnishTheatre, installTheatre, openingSquare, recordSquare, theatreRegisters} from "./theatre.mjs"
import {connectTheatre} from "./theatre-controls.mjs"
import {originate} from "./embodied-geometry.mjs"
import {afterReturn,beginOrdinaryStringing,bindMaterial,installEmbodied,termTurn} from "./embodied-use.mjs"
import {installSixthCustody} from "./sixth-custody.mjs"
import {embodiedRegisters,drawEmbodied} from "./embodied-drawing.mjs"
import {connectEmbodied} from "./embodied-controls.mjs"
import {connectComplete} from "./complete-inspection.mjs"
import {bodyPlacement,composePretend} from "../../../../../constitutional-invariants/pretend-registration.mjs"

const $ = id => document.getElementById(id)
const drawing = $("geometry")
const size = 600
let geometry, material, state, orbit, transverse, gauge, restPan, mobile, harbor, appliance, registers, registered, theatre, theatreControls, origin, embodiedControls, embodiedView, completeInspection
let pretendModel,assemblyModel,sixthCustody
let custodyCommitPending=false
const registeredAssembly=()=>assemblyModel ??= assemblyComparison(geometry,origin,theatre,registeredPretend())
const registeredPretend=()=>pretendModel ??= composePretend(geometry,origin,theatre,
  direction=>collarTransfer(geometry,embodied(geometry),direction,true).transfer)
let foldProgress = 1
let stockComparison = null
let angularSettings = bodyDefault
const params = new URLSearchParams(location.search)
const engineering = params.has("engineering")
const legacyPassage = engineering || params.has("comparison")
const humanRoute = !legacyPassage && !params.has("witness")
const theatreRoute = humanRoute && !params.has("registration-witness")
const embodiedRoute = theatreRoute && !params.has("theatre-witness")
const completeRoute = embodiedRoute && params.has("constitutional-pretend")
let scene = humanRoute ? "ball" : params.has("at-rest") ? "frames" : "regard"
let labelMode = engineering ? "all" : "hover"
let outline = "all"
let surveyAddresses = false
let originalPan = false
let animatedExchange = null
const dismissed = new Set()
const viewCamera = (eye, target, lens) => orbit.camera(eye, target, lens)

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
  return svg(close ? "polygon" : "polyline", {points: toPoints(points), class: style, ...data})
}

function course(points, camera, style, closed = false, attributes = {}) {
  const pixels = points.map(point => project(point, camera, size))
  if (closed && pixels.every(pixel => pixel.depth > near)) return polyline(pixels, style, true, attributes)
  let visible = []
  for (const pixel of pixels) {
    if (pixel.depth > near) visible.push(pixel)
    else {
      polyline(visible, style, false, attributes)
      visible = []
    }
  }
  return polyline(visible, style, false, attributes)
}

function label(x, y, name, id, shape) {
  const group = svg("g", {"data-annotation": id})
  group.append(shape, svg("circle", {cx: x, cy: y, r: 9, class: "label-hit"}))
  const key = scene + ":" + id
  if (dismissed.has(key)) return
  const caption = theatreRoute && scene === "ball" ? svg("text",
    {x: x + 8, y: y - 8, "data-label": id, class: "theatre-caption"}, name) : null
  if (caption) group.append(caption)
  const element = svg("text", {x: x + 8 + (caption ? -19 : 0), y: y - 8,
    "data-label": id, tabindex: 0, role: "button", "aria-label": name + " · dismiss label"}, caption ? "×" : name + " ×")
  const dismiss = event => {
    event.stopPropagation()
    dismissed.add(key)
    element.remove()
    caption?.remove()
  }
  element.onclick = dismiss
  element.onkeydown = event => {
    if (!["Enter", " "].includes(event.key)) return
    event.preventDefault()
    dismiss(event)
  }
  group.append(element)
}

function mark(point, camera, name, style = "fine") {
  const p = project(point, camera, size)
  if (p.depth <= near) return
  label(p.x, p.y, name, name, svg("circle", {cx: p.x, cy: p.y, r: 4, class: style}))
}

function regardCamera(address) {
  const rise = address.rise
  return viewCamera([8, 4.6 + rise, 3.7], [4.55, .90 + rise, -2.45], 2.6)
}

function visibleTargets(targets) {
  if (outline === "none") return []
  return outline === "selected" ? targets.filter(target => target.key === state.view.pocket) : targets
}

function drawRegarding(address, targets) {
  const camera = regardCamera(address)
  course(geometry.helix, camera, "helix")
  course(geometry.operating.assembly.frames[0].groundFace, camera, "fine", true)
  course(geometry.operating.assembly.frames[0].face, camera, "fine", true)
  course(geometry.operating.assembly.frames[1].face, camera, "fine", true)
  mark(geometry.operating.datum.seat, camera, "Seat")
  mark(address.helicalPoint, camera, "Cylinder", "active")
  const roomData = state.inhabitation?.rooms
  const level = geometry.addresses.filter(room => room.turn === address.turn &&
    (!roomData || surveyAddresses || roomData[room.key]))
  if (level.length > 1) course([...level.map(room => room.edge), level[0].edge], camera, "fine")
  for (const room of level) {
    course([room.edge, room.helicalPoint], camera, room === address ? "active" : "fine")
    mark(room.edge, camera, (roomData && !roomData[room.key] ? "Survey slice " : "ROOMING ") + (room.ordinal + 1), room === address ? "active" : "fine")
  }
  if (roomData?.[address.key]) {
    const table = geometry.composition.things.find(thing => thing.id === "table")
    course(table.paths[0], camera, "fine", true)
    mark(table.anchor, camera, "RE-Surfacing Table")
  }
  const operation = state.computing?.operation
  if (operation) course(geometry.returnArc.points, camera, "prospective")
  const term = currentTerm(state)
  if (term?.draw && state.held.pocket === state.view.pocket) {
    course([term.draw.from, term.draw.through], camera, "active")
  }
  const center = project(operation?.path[operation.station].point ?? address.helicalPoint, camera, size)
  const cobOutline = state.view.presentation === "Square"
    ? svg("rect", {x: center.x - 16, y: center.y - 16, width: 32, height: 32, class: "fine"})
    : svg("circle", {cx: center.x, cy: center.y, r: 16, class: "fine"})
  cobOutline.setAttribute("data-cob-presentation", state.view.presentation)
  for (const target of visibleTargets(targets)) {
    const vertices = targetVertices(target).map(point => project(point, camera, size))
    if (vertices.some(point => point.depth <= near)) continue
    const style = target.key === state.view.pocket ? "chosen" : "patch"
    const shape = polyline(vertices, style, true, {"data-pocket": target.key})
    const midpoint = project(target.center, camera, size)
    label(midpoint.x, midpoint.y, target.parent ? "WITHIN " + target.depth : "P" + target.ordinal, target.key, shape)
  }
  if (center.depth > near) drawing.append(cobOutline)
}

function drawMaterial() {
  const {source, profiles} = material
  if (scene === "return") {
    const camera = viewCamera([9, 4, 5], [3, -.5, -3], 2.3)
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
    const view = viewCamera(eye, wall.reference, 1.4)
    const camera = orbit.neutral() ? {...view, right, up} : view
    course(wall.points, camera, "active", true)
    mark(wall.points[0], camera, "Same source corner")
    mark(wall.reference, camera, "Signed center")
    text(24, 565, gallery ? "LONGHOUSE Gallery Wall · source face" : "RE-STEP Wall · reciprocal face of the same Wall")
  } else if (scene === "tube") {
    const camera = viewCamera([12, 9, 10], [4.2, 1.9, -2], 2.3)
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
    const camera = viewCamera([8, 7, 10], [3.6, 2.3, -1.4], 2.45)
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
  const camera = viewCamera(world(chart, [5.8, 5.7, -8]), world(frame, [0, 1.9, 1.15]), 2)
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
  const camera = viewCamera([8.7, 4.8, 6.4], [3, 1.45, -2.4], 2.9)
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
  const focused = viewCamera([7.5, 3.65, .3], [3.4, 1.6, -2.7], 2.3)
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
  const camera = viewCamera(world(frame, [6, 6.75, -8]), world(frame, [-.1, 1.8, 1.15]), 2.15)
  if (scene === "cubical") {
    const six = registers.whole
    const sourceCamera = viewCamera([12, 8, -11], [3, 3, 2.5], 2.4)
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
  const camera = viewCamera(add(midpoint, [.10, .16, .32]), midpoint, 1.1)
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
    ceiling, passage, entry, lanterns: state.framework.lanterns, history: history.map(({ribbon, ...standing}) => ({...standing, ribbon: ribbonSummary(ribbon)})), result}
}

function drawReciprocal() {
  const fromNine = scene === "nine-zero"
  const pivot = scene === "transverse" ? [7, 4.4, 1.4] : fromNine ? [6.1, 6.3, 2] : [6.1, 1.2, 2]
  const camera = viewCamera(pivot, [3, 1.1, -1.85], 2.02)
  course(transverse.floor, camera, "helix", true)
  course(transverse.bar, camera, "fine")
  for (const [i, point] of transverse.bar.entries()) mark(point, camera, i === 0 ? "Left support" : "Right support")
  course(transverse.ribbon, camera, "fine", true)
  if (scene === "transverse") {
    course(transverse.swing, camera, "active", true)
    text(24, 573, "Ribbon passage · 45° transverse comparison")
  } else {
    course(fromNine ? transverse.nineTowardZero : transverse.zeroTowardNine, camera, "active")
    mark(transverse.center, camera, "Bug-Eyed Aperture")
    mark(transverse.groundCenter, camera, "Ground directly below")
    svg("rect", {x: 20, y: 446, width: 56, height: 56, class: fromNine ? "active" : "fine"})
    svg("rect", {x: 20, y: 502, width: 56, height: 56, class: fromNine ? "fine" : "active"})
    text(87, 477, "NINE · aperture")
    text(87, 534, "ZERO · Grounding Square")
  }
}

function drawPan() {
  const step = originalPan ? null : state.deformation?.steps.at(-1)
  const value = step ?? restPan
  const camera = viewCamera([4.65, 2.5, -.6], [3.18, 1.12, -3.02], 2.25)
  const bounds = geometry.operating.route.stock["cb:seat"].bounds
  for (const line of boxEdges(bounds)) course(line, camera, "fine")
  const sections = value.ribbon.slice(14, 19)
  course(sections.map(section => section.point), camera, "active")
  for (const section of sections) course(section.vertices, camera, "helix", true)
  if (value.pan.refusals[0]?.hit) mark(value.pan.refusals[0].hit, camera, "Seat Pan encounter", "interference")
  text(24, 558, step ? step.bend + " · retained " + step.written : "Native AT REST · station 24")
  text(24, 579, "Signed Pan margin " + value.pan.minimumSeparatingMargin.toFixed(6))
}

function drawNetting() {
  const window = state.computing && windowAtView(state, geometry)
  if (!window) {
    text(24, 559, "Appoint a window FOR a particular File File.")
    return
  }
  const {plane, bow, material} = window
  const reverse = state.computing.bearing < 0
  const camera = viewCamera(add(plane.center, [reverse ? -1.6 : 1.6, 1.2, reverse ? -1.4 : 1.4]), plane.center, 1.5)
  course(bow.corners, camera, "active", true)
  course(reverse ? bow.reciprocal : bow.points, camera, "prospective")
  course(reverse ? [material.tail, material.head] : [material.head, material.tail], camera, "helix")
  mark(material.head, camera, "JANUSITE Pocketing material THROUGH the window", "active")
  mark(reverse ? bow.toward : bow.from, camera, "Bow · directed origin")
  text(24, 557, reverse ? "TOWARD FROM · registered antecedent" : "TOWARD TOWARD · registered File File")
  text(24, 579, window.evaluation?.awake ? "Lanterning Bug awake · condition fulfilled"
    : window.evaluation ? "Condition unfulfilled" : "Prospective · awaiting evaluation")
}

function drawGauge() {
  const camera = viewCamera([18, 3.1, 6.4], [15, .72, .8], 2)
  course(gauge.reference.points, camera, "active")
  for (const [index, variant] of gauge.candidates.entries()) {
    const selected = state.computing?.extent === [4, 6, 8][index]
    course(variant.candidate.points, camera, selected ? "helix" : "fine")
  }
  text(24, 557, "FOUR · signed variation from a fixed source reference")
  text(24, 579, "Operative Airiness law · unappointed")
}

function drawHarbor() {
  const {data, view, record, reference, condition} = harbor.presentation(state)
  const {aperture, zero, purchase} = data.architecture
  const op = state.computing.operation?.kind === "harbor" ? state.computing.operation : null
  const reciprocal = view === "B"
  drawing.dataset.harborView = view
  if (scene === "purchase") {
    const target = [4.55, 1.8, -1.85]
    const angle = state.computing.bearing * Math.PI / 180
    const eye = add(target, [3.45 * Math.cos(angle) + 4.05 * Math.sin(angle), 3.4,
      4.05 * Math.cos(angle) - 3.45 * Math.sin(angle)])
    const camera = viewCamera(eye, target, 2.3)
    const table = geometry.composition.things.find(thing => thing.id === "table")
    course(purchase.wall.course, camera, "fine", true)
    course(table.paths[0], camera, "active", true)
    mark(table.anchor, camera, "RE-Surfacing Table")
    course(aperture.toward.points, camera, "fine", true)
    course(geometry.returnArc.points, camera, "helix")
    if (record?.traversaled) course(record.traversaled, camera, "active")
    if (record?.measure.point) mark(record.measure.point, camera, "Measured encounter / miss")
    mark(zero.cob, camera, "COB FROM World ZERO")
    mark(zero.frame, camera, "Framing ZERO")
    text(20, 541, "FOUR–FIVE Wall · FIVE Purchase and Regard")
    text(20, 562, "SIX reference / return · YT TOWARD YT")
    text(20, 582, record ? record.measure.status + " · trial " + record.turn.split("/").at(-1) : "Select an evaluated TERM.")
    return
  }
  const window = record?.condition.window ?? condition?.window
  const plane = window?.plane ?? reference?.plane
  if (!plane) {
    const camera = viewCamera([8, 5, 2.3], [4.5, 1.8, -1.8], 2.2)
    course(aperture.here.points, camera, "fine", true)
    course(aperture.toward.points, camera, "active", true)
    mark(zero.frame, camera, "Framing ZERO")
    mark(zero.cob, camera, "COB FROM World ZERO")
    text(24, 553, "FOUR × FOUR · HERE and TOWARD")
    text(24, 577, "TWO THROUGH FOUR · reciprocal Regard FROM FIVE / NINE")
    return
  }
  const {center, normal, right, up, halfSpans} = plane
  const direction = reciprocal ? -1 : 1
  const camera = op ? viewCamera([8, 5.2, 2.2], [4.5, 1.8, -1.8], 2.3)
    : humanRoute
      ? viewCamera(add(center, add(scale(normal, direction * .78), add(scale(up, .72), scale(right, .78)))), center, 2.25)
      : viewCamera(add(center, add(scale(normal, direction * 1.25), add(scale(up, .35), scale(right, .55)))), center, 1.8)
  if (window) {
    course(window.bow.corners, camera, "fine", true)
    course(reciprocal ? window.bow.reciprocal : window.bow.points, camera, "prospective")
    course(reciprocal ? [window.material.tail, window.material.head] : [window.material.head, window.material.tail], camera, "helix")
    const depth = record?.sectional.monitor.comparisonExtent ??
      Math.abs(dot(subtract(window.material.tail, window.material.head), normal))
    const cap = Array.from({length: 25}, (_, i) => {
      const u = i / 12 - 1
      return add(center, add(scale(right, u * halfSpans[0]), scale(normal, -depth * Math.sqrt(1 - u * u))))
    })
    course(cap, camera, reciprocal ? "harbor-return" : "harbor-face", true)
  }
  if (record?.traversaled) course(record.traversaled, camera, "active")
  if (reference) {
    mark(reference.point, camera, "THIS HERE HERE")
    course([reference.point, add(reference.point, scale(reference.orientation, .16))], camera, "active")
  }
  if (record?.measure.point) mark(record.measure.point, camera, record.measure.status, "active")
  if (op) {
    course(geometry.returnArc.points, camera, "prospective")
    mark(op.path[op.station].point, camera, "COB station " + op.path[op.station].index, "active")
  }
  text(22, 525, reciprocal ? "VIEW B · Harbor · convex TOWARD HERE" : "VIEW A · Offer · convex AWAY")
  text(22, 549, "FOUR × FOUR aperture reference · transverse section comparison")
  text(22, 573, record ? "COB UPSTANDING FROM ZERO · " + record.upstanding.fromZero.toFixed(4) +
    " · " + record.measure.status : "Prospective · source material THROUGH the Netting")
}

function plotRegistered(targets, commonCamera = null) {
  const inspection = registered.current()
  const chosen = inspection.record
  const focus = inspection.focused && chosen?.origin
  const detached = String(chosen?.chart ?? "").startsWith("Detached ")
  const center = focus || (detached ? chosen.origin : geometry.composition.center)
  const eye = add(center ?? geometry.composition.center, focus ? [1.2, 1.14, 1.57] : [8, 6, 11])
  const camera = commonCamera ?? viewCamera(eye, center ?? geometry.composition.center, focus ? 1.75 : 1.65)
  const chart = detached && !commonCamera ? registers.filter(row => row.chart === chosen.chart) :
    registers.filter(row => !String(row.chart ?? "").startsWith("Detached "))
  const visible = focus && !commonCamera ? chart.filter(row => row === chosen ||
    chosen?.toward.includes(row.key) || chosen?.through.some(rel => rel.from === row.key || rel.to === row.key)) : chart
  for (const row of visible) {
    const selected = row === chosen || inspection.held?.includes(row.key)
    const style = selected ? "active" : "registered-outline"
    for (const path of row.geometry) {
      if (path.length < 2) continue
      const shape = course(path, camera, style, false, {"data-registration": row.key})
      if (shape && labelMode === "hover" && !dismissed.has(scene + ":registered:" + row.key)) {
        shape.append(svg("title", {}, row.name))
      }
    }
    if (selected || labelMode === "all" || row.geometry.some(path => path.length === 1)) {
      const p = row.origin && project(row.origin, camera, size)
      if (p && p.depth > near) {
        const spot = svg("circle", {cx: p.x, cy: p.y, r: selected ? 6 : 3.2,
          class: style, "data-registration": row.key})
        if (labelMode === "all" && (!selected || commonCamera)) label(p.x, p.y, row.name, "registered:" + row.key, spot)
      }
    }
  }
  if (chosen?.origin && chosen.geometry.length && !commonCamera) {
    const p = project(chosen.origin, camera, size)
    if (p.depth > near) label(p.x, p.y, chosen.name, "registered:" + chosen.key,
      svg("circle", {cx: p.x, cy: p.y, r: 6, class: "active", "data-registration": chosen.key}))
  }
  for (const target of visibleTargets(targets)) {
    course(targetVertices(target), camera, target.key === state.view.pocket ? "chosen" : "patch", true,
      {"data-tube": target.key})
  }
  const receiver = state.appliance.exchange?.receiver
  if (receiver) mark(receiver.reference, camera, "Prospective receiving WEDGING", "active")
  if (chosen?.key === "bridge" || chosen?.key === "pan" || chosen?.key === "seam") {
    const witness = exchangeWitness(geometry)
    course(witness.incoming.path, camera, "prospective")
    for (const section of witness.returning.sections) course(section, camera, "helix")
    mark(witness.refusal.hit, camera, "Native Pan refusal", "interference")
  }
  return camera
}

function tableDivisionDrawing() {
  const table = footingTable(geometry)
  const camera = viewCamera(add(table.center, [2.7, 4.8, 2.2]), table.center, 1.85)
  const material = reading(state, geometry)
  const result = material.term && state.harbor.records.findLast(item => item.condition.window.term === material.term.id)
  for (const {points, diameter} of table.rings) {
    course(points, camera, "division-ring", true, {"data-table-division": diameter})
    const p = project(points[0], camera, size)
    if (p.depth > near) text(p.x + 10, p.y, ["ONE", "TWO", "THREE"][diameter - 1])
  }
  if (result) {
    const depth = result.sectional.table.comparisonExtent
    const tip = add(table.center, [0, depth, 0])
    course([table.center, tip], camera, "active")
    mark(tip, camera, "Inscriptioning extent")
    text(20, 556, "Inscriptioning section · " + depth.toFixed(4) + " chart extents")
  }
  text(20, 580, "Table · invariant diameter comparison")
}

function recoveredPresence(at, form, target, scale, active) {
  const source = recoveredCob
  const anchor = svg("g", {transform: "translate(" + at.x + " " + at.y + ") scale(" + scale + ")",
    "data-recovery": source.revision, "data-cob": "cob", "data-form": form})
  const gradient = svg("radialGradient", {id: "cob-metal", cx: "35%", cy: "25%"})
  gradient.append(...source.gradient.map((color, i) =>
    svg("stop", {offset: [0, .6, 1][i], "stop-color": color})))
  const defs = svg("defs", {})
  defs.append(gradient)
  const angle = Math.atan2(at.y - target.y, at.x - target.x) * 180 / Math.PI -
    Math.atan2(source.pointerEnd[1], source.pointerEnd[0]) * 180 / Math.PI
  const pointer = svg("g", {"data-pointing-able-thing": "historic-pointer", transform: "rotate(" + angle + ") translate(-164 61)"})
  pointer.append(...source.pointer.map((d, i) => svg("path", {d, class: i ? "cob-pointing-tip" : "cob-pointing-stem"})))
  anchor.append(pointer)
  const body = svg("g", {class: form === "Globular" && !active ? "human-cob-glyph" : ""})
  body.append(svg("path", {d: source.paths[0], class: "human-cob-face"}),
    svg("path", {d: source.paths[1], class: "human-cob-ring"}))
  const points = form === "Square" ? source.square : source.globular
  for (const [i, [cx, cy]] of points.entries()) {
    body.append(svg("circle", {cx, cy, r: source.pointRadius, class: "cob-articulation", "data-point-index": i}))
  }
  if (form === "Square") {
    body.append(polyline([...points, points[0]].map(([x, y]) => ({x, y})), "cob-articulation-outline"))
  }
  anchor.append(body)
  return {anchor, body}
}

function nearestRegistered(event) {
  const matrix = drawing.getScreenCTM()
  if (!matrix) return null
  const point = new DOMPoint(event.clientX, event.clientY).matrixTransform(matrix.inverse())
  const tolerance = Math.abs(matrix.inverse().a) * 6
  let nearest = null, limit = tolerance
  const gap = (a, b) => {
    const x = b.x - a.x, y = b.y - a.y
    const span = x * x + y * y
    const fraction = span ? Math.max(0, Math.min(1, ((point.x - a.x) * x + (point.y - a.y) * y) / span)) : 0
    return Math.hypot(point.x - a.x - x * fraction, point.y - a.y - y * fraction)
  }
  for (const candidate of drawing.querySelectorAll("polyline[data-registration], polygon[data-registration], circle[data-registration]")) {
    let distance = Infinity
    if (candidate instanceof SVGCircleElement) {
      distance = Math.max(0, Math.hypot(point.x - candidate.cx.baseVal.value, point.y - candidate.cy.baseVal.value) - candidate.r.baseVal.value)
    } else {
      const points = Array.from(candidate.points)
      if (candidate instanceof SVGPolygonElement) points.push(points[0])
      for (let i = 1; i < points.length; i++) distance = Math.min(distance, gap(points[i - 1], points[i]))
    }
    if (distance < limit) { nearest = candidate; limit = distance }
  }
  return nearest
}

function drawTheatre(targets) {
  if (!state.theatre.opened) return

  const {choice, approval, rail, railView} = state.theatre
  const index = state.view.index
  const address = addressAt(geometry, index)
  const selected = theatre.gallery.find(door => door.id === choice?.id)
  const selection = registered.current()
  const chosen = selection.focusAnchor
  const worldFocus = chosen?.origin && !String(chosen.chart ?? "").startsWith("Detached ")
  const broad = geometry.composition.center
  const approaching = worldFocus ? selection.approach : 0
  const center = worldFocus ? add(scale(chosen.origin, .62 * approaching), scale(broad, 1 - .62 * approaching)) : broad
  const camera = viewCamera(add(center, [8 - approaching, 6 - approaching, 11 - 2 * approaching]),
    center, 1.54 + .05 * approaching)
  drawing.dataset.contextApproach = approaching.toFixed(2)
  svg("rect", {x: 11, y: 11, width: 578, height: 578, rx: 12, class: "human-aperture"})
  plotRegistered(targets, camera)
  const monitor = geometry.joints.exchange.door
  course(monitor.points, camera, "theatre-fixed-glass", true, {"data-theatre-glass": "registered-slate-reference"})
  const table = footingTable(geometry)
  for (const {points, diameter} of table.rings) {
    course(points, camera, "theatre-coil", true, {"data-theatre-table": diameter, "data-registration": "table"})
  }
  for (const door of theatre.gallery) {
    const data = {"data-theatre-door": door.id, "data-selected": String(door === selected)}
    course(door.path, camera, "theatre-door", false, data)
    const p = project(door.origin, camera, size)
    if (p.depth > near) {
      svg("circle", {cx: p.x, cy: p.y, r: 8, ...data, class: "theatre-door-mark", tabindex: 0, role: "button",
        "aria-label": "Select Gallery Door " + door.ordinal})
      text(p.x + 9, p.y - 8, String(door.ordinal), {class: "theatre-number"})
    }
  }

  if (selection.record && ["eye", "head", "transverse-ears", "neck", "monitor", "represented-monitor", "cup"].includes(selection.record.key)) {
    const body = bodyOffsets(geometry, angularSettings)
    course(body.ears, camera, "theatre-body-bearing", false, {"data-registration": "transverse-ears"})
    if (body.intersection) course([body.frames.eye.point, body.intersection.point], camera,
      "theatre-body-bearing", false, {"data-registration": "eye"})
  }

  const standing = rail.find(square => square.id === railView)
  const opening = theatreControls.openingFraction()
  const here = opening < 1 ? openingSquare(theatre, opening) : theatre.corners
  course(standing?.appointed ?? here, camera, "theatre-inherited-square", true,
    {"data-here-square": standing?.id ?? theatre.aperture.id})
  const operation = state.computing.operation
  const data = applianceReading(state, geometry)
  const exchange = state.appliance.exchange
  let cobPoint = geometry.composition.things.find(thing => thing.id === "cob-table-through").anchor
  let pointing = selected?.origin ?? address.edge
  if (selected && !approval) cobPoint = selected.from
  if (approval) {
    cobPoint = approachPoint(approval, theatre, theatreControls.approachFraction())
    pointing = approval.toward
    const plane = approval.plane, position = cobPoint
    const patch = [[-1,-1],[1,-1],[0,1]].map(([a,b]) =>
      add(position, add(scale(plane.right, plane.halfSpans[0] * a), scale(plane.up, plane.halfSpans[1] * b))))
    course(patch, camera, "theatre-approach", true, {"data-theatre-approach": approval.mode})
    course([approval.line.from, position], camera, "human-chain-path", false,
      {"data-theatre-line": approval.id})
  }
  if (exchange?.course.path && data.about === "FROM-STANDING") {
    cobPoint = exchange.point
    pointing = monitor.origin
    drawing.dataset.cobSide = "under"
    course(exchange.course.path, camera, "human-chain-path", false, {"data-exchange": "through-way"})
    course(exchange.course.chainer, camera, "registered-crossing", false, {"data-chaining": "bounded"})
    const p = project(monitor.origin, camera, size)
    if (p.depth > near) svg("circle", {cx: p.x, cy: p.y, r: 6, class: "active", "data-pointer-side": "over"})
  } else if (exchange?.course.sections) {
    cobPoint = exchange.point
    pointing = exchange.receiver?.reference ?? pointing
    drawing.dataset.cobSide = "over"
    course(theatre.foldWorld.fold, camera, "theatre-fold", false, {"data-fold": theatre.foldWorld.id})
    exchange.course.sections.forEach((points, i) => course(points, camera,
      i === 0 ? "human-chain-path" : "registered-crossing", false,
      {"data-exchange": i === 0 ? "over-bridge" : "receiving-reference"}))
    const p = data.preparedReceiver && project(data.preparedReceiver.reference, camera, size)
    if (p?.depth > near) svg("circle", {cx: p.x, cy: p.y, r: 11, class: "actual-receiving-glow",
      "data-receiver": data.preparedReceiver.id})
  }
  if (operation) cobPoint = operation.path[operation.station].point
  const at = project(cobPoint, camera, size)
  const toward = project(pointing, camera, size)
  const handle = $("human-cob")
  const within = at.depth > near && at.x > 48 && at.x < 552 && at.y > 50 && at.y < 550
  handle.hidden = !within
  if (!within) return
  handle.style.left = at.x / 6 + "%"
  handle.style.top = at.y / 6 + "%"
  const executive = $("human-executive-at-cob")
  executive.style.setProperty("--cob-panel-top", Math.max(19, Math.min(56, at.y / 6 + 11)) + "%")
  executive.style.setProperty("--cob-panel-left", Math.max(4, Math.min(48, at.x / 6 - 22)) + "%")
  const {anchor, body} = recoveredPresence(at, data.phase, toward, operation ? .62 : 1.05, Boolean(operation))
  if (exchange && exchange !== animatedExchange && !operation) {
    animatedExchange = exchange
    if (!matchMedia("(prefers-reduced-motion: reduce)").matches) {
      const samples = exchange.course.path ?? exchange.course.sections?.[0] ?? []
      anchor.animate(samples.map(point => {
        const p = project(point, camera, size)
        return {transform: "translate(" + p.x + "px, " + p.y + "px) scale(1.05)"}
      }), {duration: 360, easing: "ease-in-out"})
    }
  }
  const term = currentTerm(state) ?? reading(state, geometry).term
  if (term) {
    body.dataset.material = term.material
    if (term.text) body.append(svg("text", {x: 0, y: 5, "text-anchor": "middle"},
      Array.from(term.text).slice(0, 12).join("")))
  }
  if (labelMode !== "off" && selected && at.depth > near) text(at.x + 5, at.y + 68, "COB", {class: "theatre-number"})
}

function drawBall() {
  const active = addressAt(geometry, state.view.index)
  const underway = state.computing.operation
  const within = state.appliance.relation === "FROM-STANDING"
  const source = geometry.composition.things.find(thing => thing.id === "cob")
  svg("rect", {x: 12, y: 12, width: 576, height: 576, rx: 12, class: "human-aperture"})
  svg("circle", {cx: 300, cy: 285, r: 241, class: "human-rim"})
  svg("circle", {cx: 300, cy: 285, r: 222, class: "human-track"})
  svg("circle", {cx: 300, cy: 285, r: 198, class: "human-track"})
  const stations = geometry.operating.assembly.coil
  const datum = geometry.operating.datum.worldZero
  const projection = p => ({x: 300 + (p[0] - datum[0]) * 55, y: 334 - (p[1] - datum[1]) * 37 + (p[2] - datum[2]) * 17})
  const layerings = [stations.slice(0, 97), stations.slice(96)]
  for (const [index, layering] of layerings.entries()) {
    const shape = polyline(layering.map(projection), index === 0 ? "human-layering-current" : "human-layering")
    shape.dataset.layering = String(index)
  }
  const table = geometry.motor.composition.table
  const receiver = Array.from({length: 33}, (_, i) => {
    const theta = i * Math.PI / 16
    return [table.center[0] + table.radius * Math.cos(theta), table.top, table.center[2] + table.radius * Math.sin(theta)]
  })
  polyline(receiver.map(projection), "human-track", true, {"data-reference": "table"})
  const origin = projection(geometry.operating.datum.seat)
  const toward = projection(active.helicalPoint)
  svg("line", {x1: origin.x, y1: origin.y, x2: toward.x, y2: toward.y, class: "human-track"})
  svg("circle", {cx: toward.x, cy: toward.y, r: 5, class: "human-cob-ring", "data-reference": "cylinder"})
  const offer = opportunity(state, geometry).address
  if (state.aboard && offer) {
    const p = projection(offer.edge)
    svg("circle", {cx: p.x, cy: p.y, r: 7, class: "human-cob-ring", "data-opening": offer.key})
    svg("line", {x1: p.x, y1: p.y, x2: 532, y2: within ? 235 : 436, class: "human-track"})
  }
  const exchange = state.appliance.exchange
  const passageChart = p => ({x: 248 + 53 * (p[0] - 3) + 28 * (p[2] + 1),
    y: 352 - 57 * (p[1] - 2.4)})
  let at = underway ? projection(underway.path[underway.station].point) : {x: 300, y: 294}
  let receiving = null
  if (exchange) {
    const fromAbove = {x: 280, y: 318}
    const way = exchange.course.path?.map(passageChart)
    if (within && way) {
      at = way.at(-1)
      polyline(way, "human-chain-path", false,
        {"data-reference": "transverse-Ribbon", "data-exchange": "through-way"})
      polyline(exchange.course.chainer.map(passageChart), "registered-crossing", false, {"data-chaining": "bounded"})
      svg("line", {x1: 142, y1: 348, x2: 452, y2: 348, class: "registered-crossing"})
      svg("circle", {cx: fromAbove.x, cy: fromAbove.y, r: 7, class: "active", "data-pointer-side": "over"})
      drawing.dataset.cobSide = "under"
    } else if (exchange.course.sections && !underway) {
      for (const [i, points] of exchange.course.sections.entries()) {
        polyline(points.map(passageChart), i === 0 ? "human-chain-path" : "registered-crossing", false,
          {"data-exchange": i === 0 ? "over-bridge" : "receiving-reference"})
      }
      const prepared = applianceReading(state, geometry).preparedReceiver
      if (prepared) receiving = {point: projection(prepared.reference), id: prepared.id}
      drawing.dataset.cobSide = "over"
    }
  }
  const phase = applianceReading(state, geometry).phase
  const handle = $("human-cob")
  handle.style.left = (at.x / 6) + "%"
  handle.style.top = (at.y / 6) + "%"
  const target = within ? {x: 280, y: 318} : projection(exchange?.receiver?.reference ?? active.edge)
  const {anchor, body} = recoveredPresence(at, phase, target, underway ? .75 : 1.7, underway)
  if (exchange && exchange !== animatedExchange && !underway) {
    animatedExchange = exchange
    if (!matchMedia("(prefers-reduced-motion: reduce)").matches) {
      const course = (within ? exchange.course.path : exchange.course.sections?.[0]) ?? []
      anchor.animate(course.map(point => {
        const p = passageChart(point)
        return {transform: "translate(" + p.x + "px, " + p.y + "px) scale(1.7)"}
      }), {duration: 390, easing: "ease-in-out"})
    }
  }
  if (receiving) {
    const {point, id} = receiving
    svg("circle", {cx: point.x, cy: point.y, r: 13, class: "actual-receiving-glow", "data-receiver": id})
  }
  const term = currentTerm(state)
  if (term && phase === "Square" && term.text) {
    body.append(svg("text", {x: 0, y: 5, "text-anchor": "middle"}, [...term.text].slice(0, 12).join("")))
  }

}

function options(element, values, selected) {
  element.replaceChildren(...values.map(([value, label]) => new Option(label, value)))
  element.value = selected
}

function renderDrawing(address = addressAt(geometry, state.view.index), targets = targetsFor(state, geometry)) {
  delete drawing.dataset.harborView
  delete drawing.dataset.cobSide
  drawing.dataset.labelMode = labelMode
  drawing.replaceChildren()
  if (humanRoute && scene !== "ball") svg("circle", {cx: 300, cy: 293, r: 272, class: "human-track"})
  if (embodiedRoute && scene === "ball" && embodiedControls) {
    embodiedView=completeInspection?.active() ? completeInspection.render({drawing,svg,course,text,project}) : drawEmbodied({state,geometry,theatre,origin,targets,controls:embodiedControls.presentation(),
      orbit,registers,selection:registered.current(),drawing,svg,course,text,project,plotRegistered,
      tablePlacement:term=>bodyPlacement(registeredPretend(),geometry,"table",term),registeredAssembly})
    embodiedControls.alignPurchase(embodiedView?.consoling)
  } else if (theatreRoute && scene === "ball" && theatreControls) drawTheatre(targets)
  else if (scene === "ball" && state.appliance) drawBall()
  else if (scene === "registered" && registered) plotRegistered(targets)
  else if (scene === "table-division") tableDivisionDrawing()
  else if (scene === "regard") drawRegarding(address, targets)
  else if (["frames", "cubical", "ribbon", "archive"].includes(scene)) drawFraming()
  else if (scene === "pointer") drawPointer()
  else if (scene.startsWith("standing-") || scene.startsWith("stock-")) drawProspective()
  else if (["cup", "collar", "approach", "rear", "plane"].includes(scene)) {
    const record = recordedImpression(state)
    drawImpression(record, record && visibility(geometry, record))
  }
  else if (["nine-zero", "zero-nine", "transverse"].includes(scene)) drawReciprocal()
  else if (scene === "marks") drawPan()
  else if (scene === "gauge") drawGauge()
  else if (scene === "netting") drawNetting()
  else if (["harbor", "purchase"].includes(scene) && harbor) drawHarbor()
  else drawMaterial()
}

function render() {
  orbit.cancelPending()
  const address = addressAt(geometry, state.view.index)
  const targets = targetsFor(state, geometry)
  const term = currentTerm(state)
  const same = state.held?.pocket === state.view.pocket
  const selected = targets.find(target => target.key === state.view.pocket)
  const delta = address.turn - state.view.reference

  const impression = recordedImpression(state)
  const visibilityComparison = impression && visibility(geometry, impression)
  renderDrawing(address, targets)
  const locality = state.inhabitation
  const room = locality?.rooms[address.key]
  $("caption").textContent = scene === "regard"
    ? locality ? levelName(address.turn) + (room ? " · ROOMING " + room.ordinal : " · invariant WEDGING")
      : address.turn < 0 ? levelName(address.turn) + " · ROOMING " + (address.ordinal + 1)
      : "ROOMING " + (address.index + 1) + " · " + ((address.turn + 1) * 8) + " extents"
    : $("scene").selectedOptions[0]?.textContent ?? "Bug-Eyed Regarding Ball"

  $("standing").textContent = state.pose + (state.cob.ready ? " · COB ready ALONGSIDE" : " · UN-CLASPED")
  $("hold").textContent = term
    ? (same ? "Holding " : "Holding elsewhere · ") + term.material + " · " + state.held.pocket + " · TERM " + term.number + " · revision " + term.revision
    : state.cob.returnedFrom ? "COB returned TOWARD HERE · arc of SIX · material standing OVER ACROSS" : ""
  $("aboard").disabled = state.aboard
  $("aboard").textContent = locality?.departed ? "Return to the appointed office" : "Take the inaugural TURN · come aboard"
  $("depart").disabled = !state.aboard
  $("prev").disabled = !state.aboard || !addressAt(geometry, address.index - 1)
  $("next").disabled = !state.aboard || !addressAt(geometry, address.index + 1)
  $("down").disabled = !state.aboard || address.turn === geometry.minLevel
  $("up").disabled = !state.aboard || address.turn === geometry.maxLevel
  $("rooming").disabled = !state.aboard
  $("reference").disabled = !state.aboard
  $("pocket").disabled = !state.aboard
  $("appoint").disabled = !state.aboard || !selected || Boolean(state.grounding[selected.key])
  $("needle").disabled = !state.aboard || Boolean(locality && !locality.receivers[locality.fashionLevel]) || !selected || !state.grounding[selected.key] || Boolean(term)
  $("globular").setAttribute("aria-pressed", state.view.presentation === "Globular")
  $("square").setAttribute("aria-pressed", state.view.presentation === "Square")
  $("stringing").disabled = !state.aboard || !term || term.inputMode === "well" || !same || state.view.presentation !== "Square"
  const displayedText = term && same ? term.text : ""
  if ($("stringing").value !== displayedText) $("stringing").value = displayedText
  $("restep").disabled = !term
  $("scene").querySelector('[value="return"]').disabled = !state.cob.returnedFrom
  $("action").textContent = state.lastPassage
    ? state.lastPassage.message ?? "Qualified PRETEND · actual acquisition false · receipt and payout nil" : ""
  const roomChoices = geometry.addresses.filter(candidate => !locality || surveyAddresses || locality.rooms[candidate.key])
  options($("rooming"), [["", locality ? "Standing ROOMINGs" : "Signed ROOMINGs"], ...roomChoices.map(candidate =>
    [candidate.index, levelName(candidate.turn) + " · ROOMING " + (candidate.ordinal + 1) +
      (locality && !locality.rooms[candidate.key] ? " · mathematical reference" : "")])],
    roomChoices.includes(address) ? address.index : "")
  if (locality) {
    const offer = opportunity(state, geometry)
    $("fashion-level").disabled = !state.aboard
    $("fashion-level").value = locality.fashionLevel
    $("furnish-room").disabled = !state.aboard
    $("rooming-notice").textContent = (locality.notice ? locality.notice + " · " : "") +
      (offer.address ? "Next opening " + (offer.address.ordinal + 1) + " FROM " + levelName(locality.fashionLevel) : offer.reason)
  }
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
  const registeredPockets = Object.keys(state.grounding)
  options($("recall"), [["", "Appointed Pocketings"], ...registeredPockets.map(key => [key, key])], "")
  $("recall").disabled = !registeredPockets.length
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
  $("lantern-notice").textContent = state.lanternNotice ?? ""
  $("material-notice").textContent = state.materialNotice ?? ""
  write("inhabitation-readback", locality ?? null)
  write("reciprocal-readback", transverse)
  write("gauge-readback", gauge)
  write("deformation-readback", {native: restPan.native.refusal, occupiedAtRest: restPan.length, panAtRest: restPan.pan,
    line: state.deformation?.id, steps: state.deformation?.steps.map(({ribbon, ...record}) => record),
    outstanding: state.deformation?.outstanding, gathered: state.deformation?.gathered,
    totalFurnished: state.deformation?.totalFurnished})
  write("grounding", state.grounding)
  write("toward", state.towardStanding)
  write("readback", {current: state.view, address, aboveBelow: delta === 0 ? "AT reference" : delta > 0 ? "ABOVE" : "BELOW",
    cob: state.cob, wheel: "Cylinder", native: material.source.native, lastPassage: state.lastPassage})
  mobile?.paint(state)
  harbor?.paint(state)
  appliance?.paint(state)
  registered?.paint()
  theatreControls?.paint(state)
  embodiedControls?.paint()
}

function update(newState) {
  if (custodyCommitPending) return
  const previous=state.computing?.operation
  const completed=newState.computing?.last
  if (sixthCustody?.covered && previous?.ordinarySeal && !newState.computing.operation &&
      completed?.status==="secured-pretend" && completed.term===previous.term) {
    custodyCommitPending=true
    sixthCustody.commit(newState).then(()=>{
      custodyCommitPending=false
      applyState(newState)
    },()=>{
      custodyCommitPending=false
      applyState({...state,computing:{...state.computing,operation:null,last:{...previous,status:"custody-refused"},
        notice:"Tuple Ship custody could not confirm this Standing. The exact TERM remains held."}})
    })
    return
  }
  applyState(newState)
}

function applyState(newState) {
  const completed = newState.computing?.last
  const exchange = newState.appliance?.exchange
  if (exchange?.receiver && state.computing.operation && !newState.computing.operation &&
      completed?.status === "staged" && completed.term === exchange.receiver.term) {
    newState = {...newState, appliance: {...newState.appliance, exchange: {...exchange, committed: true,
      confirmation: {term: completed.term, revision: completed.revision, scope: "explicit computational staging", receipt: null}}}}
  }
  if (humanRoute && currentTerm(newState)?.id !== currentTerm(state)?.id && newState.held) {
    newState = registerBodilyStanding(newState, geometry, angularSettings)
  }
  if (theatreRoute) newState = recordSquare(state, newState, theatre)
  if (embodiedRoute) {
    newState=bindMaterial(state,newState,geometry,origin)
    newState=afterReturn(state,newState,geometry,origin)
  }
  if (newState.framework.footings !== state.framework.footings) stockComparison = null
  state = newState
  render()
}

function view(name) {
  if (name === "close-regarding") name = humanRoute ? "registered" : "regard"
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
    const bytes = await response.arrayBuffer()
    if (humanRoute) await verifySource(key, bytes)
    return [key, JSON.parse(new TextDecoder().decode(bytes))]
  }))
  geometry = prepare(Object.fromEntries(pairs), {minLevel: -2})
  material = materialScene(geometry)
  state = composedAtRest(engineering ? start() : installHarbor(installComputing(inhabit(start()))), geometry)
  if (humanRoute) {
    state = installAppliance(state)
    registers = buildRegister(geometry)
    if (theatreRoute) {
      state = installTheatre(state)
      if (embodiedRoute) origin=originate(geometry)
      theatre = furnishTheatre(geometry,origin)
      registers = [...registers, ...theatreRegisters(geometry, theatre)]
      if (embodiedRoute) {
        state=installEmbodied(state,params.has("at-rest") || completeRoute,origin)
        registers=[...registers,...embodiedRegisters(origin)]
      }
    }
  }
  transverse = transverseRibbon(geometry)
  gauge = gaugeReadback(geometry)
  restPan = panAtRest(geometry)
  orbit = installOrbit(drawing, renderDrawing, direction => {
    if (!state.aboard || scene !== "regard") return false
    steer(state.view.index + direction)
    return true
  }, {bind: !embodiedRoute})
  $("label-mode").value = labelMode
  for (const id of ["depart", "inhabit-controls", "lantern-controls", "interior-tip"]) $(id).hidden = engineering
  $("plane-choices").hidden = !engineering
  options($("fashion-level"), geometry.levels.map(level => [level, levelName(level)]), 0)
  view(scene)
  options($("rooming"), geometry.addresses.map(address => [address.index,
    levelName(address.turn) + " · ROOMING " + (address.ordinal + 1)]), 0)
  options($("reference"), geometry.levels.map(level => [level, levelName(level)]), 0)
  $("aboard").onclick = () => update(engineering ? comeAboard(state) : enter(state))
  $("depart").onclick = () => update(depart(state))
  $("fashion-level").onchange = event => update(appointLevel(state, geometry, Number(event.target.value)))
  $("furnish-room").onclick = () => { view("regard"); update(furnishRoom(state, geometry)) }
  $("survey-addresses").onchange = event => { surveyAddresses = event.target.checked; render() }
  $("label-mode").onchange = event => { labelMode = event.target.value; render() }
  $("outline").onchange = event => { outline = event.target.value; render() }
  $("restore-labels").onclick = () => { dismissed.clear(); render() }
  $("orbit-home").onclick = orbit.reset
  $("orbit-plus").onclick = orbit.magnify
  $("orbit-minus").onclick = orbit.reduce
  $("prev").onclick = () => steer(state.view.index - 1)
  $("next").onclick = () => steer(state.view.index + 1)
  $("down").onclick = () => steer(state.view.index - 8)
  $("up").onclick = () => steer(state.view.index + 8)
  $("rooming").onchange = event => { if (event.target.value) steer(Number(event.target.value)) }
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
  $("interior-angle").oninput = event => {
    angularSettings = {...angularSettings, plane: Number(event.target.value)}
    $("interior-degrees").textContent = angularSettings.plane.toFixed(2) + "°"
  }
  $("compare-pan").onclick = () => { originalPan = true; view("marks"); render() }
  $("furnish-mark").onclick = () => { originalPan = false; view("marks"); update(furnishMark(state, geometry)) }
  $("gather-line").onclick = () => update(gatherStringing(state))
  $("relinquish-line").onclick = () => update(relinquishLine(state))
  $("appoint-bug").onclick = () => update(appointLantern(state, $("lantern-slot").value))
  $("traverse-bug").onclick = () => update(traverseLantern(state, $("lantern-slot").value))
  $("register-impression").onclick = () => { view("approach"); update(registerImpression(state, geometry, angularSettings)) }
  $("resolve-impression").onclick = () => update(resolveImpression(state))
  $("fold-progress").oninput = event => { foldProgress = Number(event.target.value) / 100; render() }
  $("ceiling").onclick = () => { view("frames"); update(inspectCeiling(state)) }
  $("passage").onclick = () => update(legacyPassage ? witnessPassage(state) : qualifyHarborEntry(state))
  $("entry").onclick = () => { view("frames"); update(legacyPassage ? qualifyEntry(state) : qualifyHarborEntry(state)) }
  $("advance-frame").onclick = () => { view("frames"); update(legacyPassage ? stepFrame(state, geometry) : executiveStep(state, geometry)) }
  drawing.addEventListener("keydown", event => {
    const target = event.target.closest("[data-theatre-door]")
    if (embodiedRoute || !theatreRoute || !target || !["Enter", " "].includes(event.key)) return
    event.preventDefault()
    theatreControls.choose(target.dataset.theatreDoor)
  })
  function selectInTheatre(event, element) {
    const door = element?.closest("[data-theatre-door]")
    if (door) {
      theatreControls.choose(door.dataset.theatreDoor)
      return
    }
    if (element?.closest("[data-label]")) return
    const item = element?.closest("[data-registration], [data-tube]") ?? nearestRegistered(event)
    if (!item) return
    if (item.dataset.tube && $("human-inspection-tools").hidden) {
      theatreControls.choosePocketing(item.dataset.tube)
      return
    }
    if ($("human-inspection-tools").hidden) $("human-geometry").click()
    registered.choose(item.dataset.registration ?? "tube", event.shiftKey)
  }
  let pickStart = null
  drawing.addEventListener("pointerdown", event => {
    if (!embodiedRoute && theatreRoute && scene === "ball" && event.isPrimary && event.button === 0) {
      pickStart = {id: event.pointerId, x: event.clientX, y: event.clientY}
    }
  })
  drawing.addEventListener("pointerup", event => {
    if (!pickStart || pickStart.id !== event.pointerId) return
    const tapped = Math.hypot(event.clientX - pickStart.x, event.clientY - pickStart.y) < 4
    pickStart = null
    if (tapped && scene === "ball") selectInTheatre(event, document.elementFromPoint(event.clientX, event.clientY))
  })
  drawing.addEventListener("pointercancel", () => { pickStart = null })
  drawing.addEventListener("click", event => {
    if (theatreRoute && scene === "ball") return
    if (scene === "registered") {
      const element = event.target.closest("[data-registration], [data-tube]")
      if (element?.dataset.registration) registered.choose(element.dataset.registration)
      if (element?.dataset.tube && state.aboard) {
        const target = targetsFor(state, geometry).find(target => target.key === element.dataset.tube)
        if (target) update(choosePocket(state, target))
        registered.choose("tube")
      }
      return
    }
    if (scene !== "regard" || !state.aboard) return
    const screen = drawing.getScreenCTM()
    if (!screen) return
    const point = new DOMPoint(event.clientX, event.clientY).matrixTransform(screen.inverse())
    const address = addressAt(geometry, state.view.index)
    const hit = pick(regardCamera(address), visibleTargets(targetsFor(state, geometry)),
      point.x, point.y, size)
    if (hit) update(choosePocket(state, hit.target))
  })
  $("continuing-tools").open = engineering || params.has("retained")
  if (!engineering) {
    $("view-controls-link").href = "#computing"
    const shared = {geometry, read: () => state, apply: update,
      inspect: name => {
        const returnToBall = name === "frames" || name === "regard" && scene !== "regard"
        view(humanRoute && returnToBall ? "ball" : name)
        render()
      }}
    mobile = connectComputing({...shared,beginFresh:current=>{
      if (embodiedRoute && scene==="ball" && current.embodied.phase==="table") {
        if (sixthCustody?.enabled && !sixthCustody.covered) return current
        if (termTurn(current,current.view.pocket)) return beginOrdinaryStringing(current,geometry,theatre)
      }
      return beginStringing(current,geometry,"fresh")
    }})
    harbor = connectHarbor(shared)
    if (humanRoute) {
      appliance = connectAppliance({...shared, currentScene: () => scene})
      registered = connectRegistered({register: registers, geometry, read: () => state, redraw: render, redrawGeometry: renderDrawing,
        bodily: theatreRoute ? () => bodyOffsets(geometry, angularSettings) : null, theatre})
      if (theatreRoute) {
        $("human-appliance").dataset.theatre = ""
        $("diorama").dataset.theatre = ""
        const actions = $("theatre-world-actions")
        $("diorama").after(actions)
        theatreControls = connectTheatre({...shared, theatre, resetView: () => orbit.reset(), redraw: renderDrawing})
        if (embodiedRoute) {
          $("diorama").dataset.embodied="closed"
          completeInspection=connectComplete({geometry,origin,registeredPretend,read:()=>state,draw:renderDrawing,orbit,initial:completeRoute})
          embodiedControls=connectEmbodied({...shared,drawing,theatre,origin,completeInspection,initialFull:completeRoute,view:()=>scene==="ball"?embodiedView:null,
            project, draw:renderDrawing,orbit,register:registered,registeredAssembly,activeScene:()=>scene,acceptDirectEdit:mobile.acceptDirectEdit,
            openPrepared:mobile.openPrepared,custodyStatus:()=>sixthCustody,seeBall:()=>{view("ball");render()}})
          sixthCustody=installSixthCustody({apply:update,read:()=>state})
        }
      }
      $("human-bearing-appoint").onclick = () => update(registerBodilyStanding(state, geometry, angularSettings, true))
    }
  }
  $("controls").hidden = false
  render()
}

load().catch(error => {
  $("standing").textContent = error.message
  console.error(error)
})
