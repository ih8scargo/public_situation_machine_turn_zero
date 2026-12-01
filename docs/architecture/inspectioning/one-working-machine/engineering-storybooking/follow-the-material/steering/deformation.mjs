import {add, cross, dot, subtract, unit} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"
import {turnAbout} from "../../../../../../../assets/js/workshop/floatationing/aperture.js"
import {clearance} from "../../../stock-clearance.mjs"
import {currentTerm, settleHeld, updateTerm} from "./model.mjs"
import {recordedImpression, sectionThroughPlane} from "./impression.mjs"
import {standingReferences} from "./prospective.mjs"

const points = ["Mixing · ONWARD", "Groundward Selectioning Valve", "Mixing · UPSTANDING"]
const names = ["ONWARD", "UPSTANDING"]
const segmenter = new Intl.Segmenter(undefined, {granularity: "grapheme"})
const marks = value => Array.from(segmenter.segment(value), entry => entry.segment)
const courseLength = ribbon => ribbon.slice(1).reduce((acc, frame, i) =>
  acc + Math.hypot(...subtract(frame.point, ribbon[i].point)), 0)
const nil = {actualAcquisitionDelta: 0, receipt: null, payout: null}
const message = (state, text) => ({...state, materialNotice: text})

export function panAtRest(geometry) {
  const {route, nativePoses} = geometry.operating
  return {native: nativePoses[24], ribbon: route.ribbon, length: courseLength(route.ribbon),
    pan: clearance(route.ribbon, [["cb:seat", route.stock["cb:seat"].bounds]]), ...nil}
}

function bend(ribbon, impression, index) {
  const pivot = ribbon.find(section => section.id === points[index]).point
  const axis = impression.plane.right
  const normal = impression.plane.normal
  const nativeNormal = unit(subtract(impression.plane.center, impression.approach.origin))
  const signedBend = Math.atan2(dot(axis, cross(nativeNormal, normal)), dot(nativeNormal, normal))
  const angle = impression.transfer.angle * Math.PI / 180
  const rotate = vector => turnAbout(turnAbout(vector, [0, 0, 0], impression.transfer.axis, angle),
    [0, 0, 0], axis, signedBend)
  const place = point => add(pivot, rotate(subtract(point, pivot)))
  return {ribbon: ribbon.map(section => section.id === points[index + 1] ? {
    ...section, point: place(section.point), vertices: section.vertices.map(place),
    normal: rotate(section.normal), width: rotate(section.width), up: rotate(section.up), axis: rotate(section.axis),
  } : section), signedBend: signedBend * 180 / Math.PI, pivot}
}

export function furnishMark(state, geometry) {
  const term = currentTerm(state)
  const old = state.deformation
  const index = old?.steps.length ?? 0
  if (!state.aboard || !term?.extent || state.held.pocket !== state.view.pocket) return message(state, "Return to the exact held Stringing Line first.")
  if (index >= names.length) return message(state, "The two inherited Mixing bends have been exercised.")
  const authored = marks(term.text)
  if (authored.length !== index + 1 || (old && (old.term !== term.id ||
      old.steps.some((step, i) => step.mark !== authored[i])))) {
    return message(state, "Append one semantical marking to the same held Line, preserving the earlier marks.")
  }
  const impression = old?.impression ?? recordedImpression(state)
  if (!impression || impression.term !== term.id || (!old && impression.revision !== term.revision)) {
    return message(state, "Register the originating angular Impressioning for the first marking.")
  }
  const baseline = old?.baseline ?? panAtRest(geometry)
  const previous = old?.steps.at(-1)
  const {ribbon, signedBend, pivot} = bend(previous?.ribbon ?? baseline.ribbon, impression, index)
  const occupied = courseLength(ribbon)
  const prior = previous?.ledger.occupied ?? baseline.length
  const delta = occupied - prior
  const priorOutstanding = old?.outstanding ?? 0
  const reused = Math.min(priorOutstanding, Math.max(0, delta))
  const furnished = Math.max(0, delta - reused)
  const outstanding = priorOutstanding - reused + Math.max(0, -delta)
  const section = ribbon.find(section => section.id === points[index + 1])
  const direction = unit(subtract(section.point, pivot))
  const wall = geometry.joints.exchange.longhouse
  const gallery = sectionThroughPlane(section.vertices, direction, {origin: wall.origin, axes: [wall.u, wall.v, wall.n]})
  const passage = sectionThroughPlane(section.vertices, direction, geometry.motor.composition.tube.source)
  const pan = clearance(ribbon, [["cb:seat", geometry.operating.route.stock["cb:seat"].bounds]])
  const step = {
    bend: names[index], correspondence: points[index + 1], mark: authored.at(-1), written: term.text,
    revision: term.revision, extent: term.extent, ribbon, pivot, signedBend, pan, passage, gallery,
    support: {pittoning: impression.body.gimbal, floorDoor: impression.mixing.floorDoor.originalInletGauge,
      span: "finite piecewise course · no installed continuous motion qualification"},
    prospective: standingReferences(state.framework.registers).one,
    ledger: {occupied, delta, reused, furnished, outstanding, secured: 0, resolvedRoadOccupation: null,
      supply: "Bobbining · hypothetical draw against measured demand", acquired: false}, ...nil,
  }
  const deformation = {id: old?.id ?? (term.id + "/stringing-line"), term: term.id, impression, baseline,
    steps: [...(old?.steps ?? []), step], outstanding, gathered: old?.gathered ?? 0,
    totalFurnished: (old?.totalFurnished ?? 0) + furnished, ...nil}
  const next = updateTerm(state, {...term, deformation: {id: deformation.id, steps: deformation.steps.map(({ribbon, ...record}) => record),
    outstanding, gathered: deformation.gathered, totalFurnished: deformation.totalFurnished}})
  return message({...next, deformation}, names[index] + " · signed Pan margin " + pan.minimumSeparatingMargin.toFixed(6) +
    " · " + (pan.clear ? "selected section clear in this final comparison" : "occupied refusal retained"))
}

export function gatherStringing(state) {
  const line = state.deformation
  const term = currentTerm(state)
  if (!state.aboard || !term || term.id !== line?.term || line.outstanding <= 0) {
    return message(state, "The held Line has no outstanding extent available for this gathering comparison.")
  }
  const gathered = line.gathered + line.outstanding
  const next = updateTerm(state, {...term, deformation: {...term.deformation, outstanding: 0, gathered}})
  return message({...next, deformation: {...line, outstanding: 0, gathered}},
    "Outstanding extent gathered in PRETEND. Occupied extent and authored marks remain.")
}

export function relinquishLine(state) {
  const term = currentTerm(state)
  if (!state.aboard || !term || term.id !== state.deformation?.term || state.held.pocket !== state.view.pocket ||
      state.deformation.steps.at(-1)?.revision !== term.revision) {
    return message(state, "Return to the last measured revision of the held Line first.")
  }
  return message(settleHeld(state, {...term, status: "STAGED · explicitly relinquished PRETEND", ...nil}),
    "The measured Line is retained as staged material. The occupied joint remains withheld.")
}
