import {expectation, nativePocketChart, protect, requireOriginUse, samePoint, revision as constitutionalRevision} from "../../../../../constitutional-invariants/origin-registration.mjs"
import {add, cross, dot, scale, subtract, unit} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"
import {addressAt, present} from "./model.mjs"
import {appointWindow, returnStations, reading} from "./computation.mjs"
import {appointLantern, awakeFor, revisionOf, traverseLantern} from "./closure.mjs"
import {inspectCeiling, qualifyEntry, stepFrame} from "./restep.mjs"

const authority = {actualAcquired: false, actualAcquisitionDelta: 0, receipt: null, payout: null}
const corners = [[-1, -1], [1, -1], [1, 1], [-1, 1]]
const planes = ["transverse", "longitudinal"]
const branches = ["presence", "and", "or", "through"]
const predicates = ["presence", "ground", "branch"]
const bearings = [-45, -30, 0, 30, 45]
const change = (state, patch) => ({...state, harbor: {...state.harbor, ...patch}})
const note = (state, notice) => change(state, {notice})

export function installHarbor(state) {
  return {...state, harbor: {pockets: {}, records: [], bells: {}, outward: [], notice: ""}}
}

export function harborArchitecture(geometry, state) {
  const {operating, motor, composition} = geometry
  const {registers} = state.framework
  const nativeFrame = operating.assembly.frames[0]
  const {here, toward, crossing} = operating.appointments
  const wall = composition.things.find(thing => thing.id === "longhouse-wall")
  return {
    cob: state.cob.id,
    offices: {
      furnishing: {office: "FURNISHING TRAVERSALING", bearing: "FROM HERE TOWARD THERE", stage: "offered passage"},
      traversaling: {office: "TRAVERSALING FURNISHING", bearing: "FROM OVER ACROSS THERE TOWARD HERE", stage: "reciprocal received evidence"},
      binding: "Storybooking comparison; exact historical A/B office assignment YELLOW",
    },
    zero: {
      frame: registers.current.frame.origin,
      standingGround: registers.standing.center,
      cob: operating.datum.worldZero,
      source: "Native World ZERO and current framed chart are distinct references",
    },
    aperture: {
      here: {span: [here, here], points: nativeFrame.groundFace, office: "HERE"},
      toward: {span: [toward, toward], points: nativeFrame.face, office: "TOWARD"},
      crossing: {extent: crossing, turn: ["TWO", "THREE", "FOUR"], reciprocal: ["FOUR", "THREE", "TWO"]},
      regarding: {station: "FIVE", perch: "NINE"},
    },
    sections: {
      monitor: {origin: motor.composition.monitor.origin, outward: [0, 0, -1]},
      table: {origin: [motor.composition.table.center[0], motor.composition.table.top, motor.composition.table.center[2]], outward: [0, 1, 0]},
      fittedOffset: null,
    },
    purchase: {
      wall: {id: wall.id, course: wall.paths[0], seam: "FOUR–FIVE"},
      surface: {station: "FIVE", mount: null},
      stand: {station: "FIVE", office: "reciprocal Regarding"},
      calibrated: {station: "SIX", extent: registers.whole.closureRise},
      readings: ["YT TOWARD YT", "FROM XT TOWARD YT", "FROM HERE", "Backside ZERO TOWARD ONE through XT TO XT"],
    },
  }
}

function selected(state, geometry) {
  const selection = reading(state, geometry)
  return selection.term && selection.target ? selection : null
}

function address(state, geometry) {
  return selected(state, geometry)?.target.key
}

function standing(selection) {
  return selection?.term.extent && (selection.term.staging || selection.term.footing ||
    ["standing PRETEND", "computational STANDING PRETEND"].includes(selection.term.status))
}

function keepPocket(state, pocket, value, notice) {
  return change(state, {pockets: {...state.harbor.pockets, [pocket]: value}, notice})
}

export function appointReference(state, geometry, planeName, corner) {
  const selection = selected(state, geometry)
  if (!state.aboard || state.computing.operation || !standing(selection) ||
      !planes.includes(planeName) || !corners[corner]) {
    return note(state, "Select standing material and an admissible reference corner.")
  }
  const {target, term} = selection
  const prior = state.harbor.pockets[target.key] ?? {references: [], abouts: [], elections: []}
  const source = term.impressions?.at(-1)?.plane
  const normal = unit(source?.normal ?? target.signedRay)
  const up = unit(source?.up ?? [0, 1, 0])
  const right = unit(cross(normal, up))
  const base = {center: source?.center ?? target.center, normal, right, up, halfSpans: source?.halfSpans ?? [.15, .10]}
  const plane = planeName === "transverse" ? base : {...base, normal: right, right: scale(normal, -1)}
  const [u, v] = corners[corner]
  const point = add(plane.center, add(scale(plane.right, u * plane.halfSpans[0]), scale(plane.up, v * plane.halfSpans[1])))
  const reference = {
    id: target.key + "/here-here/" + (prior.references.length + 1),
    pocket: target.key, wedging: target.atlas, term: term.id, revision: term.revision,
    corner, point, plane, planeName, signedBearing: [u, v], orientation: plane.normal,
    previous: prior.references.at(-1)?.id ?? null,
  }
  return keepPocket(state, target.key, {...prior, references: [...prior.references, reference]},
    "THIS HERE HERE appointed. Earlier reference and material remain recoverable.")
}

export function appointAbout(state, geometry, degrees) {
  const key = address(state, geometry)
  const pocket = state.harbor.pockets[key]
  const reference = pocket?.references.at(-1)
  if (!state.aboard || state.computing.operation || !reference || !bearings.includes(degrees)) {
    return note(state, "Appoint THIS HERE HERE and choose an admitted signed ABOUT-bearing.")
  }
  const radians = degrees * Math.PI / 180
  const direction = add(scale(reference.plane.normal, Math.cos(radians)), scale(reference.plane.right, Math.sin(radians)))
  const about = {id: key + "/about/" + (pocket.abouts.length + 1), reference: reference.id, axis: reference.plane.up,
    degrees, direction, previous: pocket.abouts.at(-1)?.id ?? null}
  return keepPocket(state, key, {...pocket, abouts: [...pocket.abouts, about]}, "Particular ABOUT-bearing appointed.")
}

export function castCondition(state, geometry, {orientation, branch, bugs, purpose = "executive"}) {
  const selection = selected(state, geometry)
  const key = selection?.target.key
  const pocket = state.harbor.pockets[key]
  const reference = pocket?.references.at(-1)
  const about = pocket?.abouts.at(-1)
  if (!state.aboard || state.computing.operation || !standing(selection) || reference?.term !== selection?.term.id ||
      reference?.revision !== selection?.term.revision || !about || about.reference !== reference.id ||
      !branches.includes(branch) || !["local", "executive"].includes(purpose) || ![1, 2, 3].includes(bugs?.length) || !bugs.every(rule => predicates.includes(rule))) {
    return note(state, "Cast requires current material, THIS HERE HERE, ABOUT and an admitted condition.")
  }
  const next = appointWindow(state, geometry, orientation)
  if (next.computing.windows === state.computing.windows) return note(state, next.computing.notice)
  const window = next.computing.windows.at(-1)
  const prior = pocket.elections.at(-1)
  const id = key + "/conditioning/" + (pocket.elections.length + 1)
  const condition = {
    id, frame: state.framework.registers.current.id, reference, about, window, branch,
    purpose,
    baseline: window.condition.baseline, materialRevision: selection.term.revision,
    antecedent: window.antecedent, previous: prior?.id ?? null,
    bugs: bugs.map((rule, i) => ({id: id + "/bug/" + (i + 1), rule})),
  }
  return keepPocket(next, key, {...pocket, elections: [...pocket.elections, condition]},
    "Particular IF–THEN appointed. The Bugs stand prospective.")
}

function trialCourse(window, about, route) {
  const {center, normal, right, up, halfSpans} = window.plane
  const radians = about.degrees * Math.PI / 180
  const direction = add(scale(normal, Math.cos(radians)), scale(right, Math.sin(radians)))
  const anchor = route === "miss" ? add(center, scale(up, halfSpans[1] + .04)) : center
  return [add(anchor, scale(direction, -.35)), add(anchor, scale(direction, .35))]
}

export function finiteEncounter(plane, [from, toward]) {
  const before = dot(subtract(from, plane.center), plane.normal)
  const after = dot(subtract(toward, plane.center), plane.normal)
  if (before >= -1e-9 || after <= 1e-9) return {status: "non-encounter", reason: "No directed through-plane crossing", before, after}
  const fraction = -before / (after - before)
  const point = add(from, scale(subtract(toward, from), fraction))
  const delta = subtract(point, plane.center)
  const uv = [dot(delta, plane.right), dot(delta, plane.up)]
  const present = uv.every((value, i) => Math.abs(value) <= plane.halfSpans[i] + 1e-9)
  return {status: present ? "encounter" : "non-encounter", point, uv, fraction, before, after}
}

function enactBranch(branch, present, ground) {
  if (branch === "presence") return {value: present, subsequent: null}
  if (branch === "and") return {value: present && ground, subsequent: null}
  if (branch === "or") return {value: present || ground, subsequent: null}
  return {value: present && ground, subsequent: present ? "evaluated THROUGHBY presence" : "withheld before presence"}
}

function currentFor(state, target, term, condition) {
  const pocket = state.harbor.pockets[target]
  return condition?.frame === state.framework.registers.current.id &&
    condition.window.term === term?.id && condition.materialRevision === term.revision &&
    condition.reference.id === pocket.references.at(-1)?.id && condition.about.id === pocket.abouts.at(-1)?.id
}

export function beginEncounter(state, geometry, route, revision) {
  const selection = selected(state, geometry)
  const key = selection?.target.key
  const condition = state.harbor.pockets[key]?.elections.at(-1)
  if (!state.aboard || state.held || state.computing.operation || !condition ||
      !currentFor(state, key, selection.term, condition) ||
      !["crossing", "miss", "native"].includes(route) || !["first", "selected"].includes(revision)) {
    return note(state, "Evaluation needs the current condition, references and finished material.")
  }
  const path = returnStations(geometry.returnArc.points)
  const native = route === "native" ? geometry.operating.nativePoses[24].refusal : null
  const operation = {kind: "harbor", key, condition, station: 0, path,
    limit: native ? 1 : path.length - 1, native,
    course: native ? null : trialCourse(condition.window, condition.about, route),
    revision: revision === "first" ? condition.baseline : condition.materialRevision,
    anchor: revisionOf(state), route}
  return {...note(present(state, "Square"), "COB Traversaling the appointed occasion · PRETEND"),
    computing: {...state.computing, operation}}
}

export function advanceEncounter(state, geometry) {
  const op = state.computing.operation
  if (op?.kind !== "harbor") return state
  const valid = state.aboard && revisionOf(state) === op.anchor
  if (valid && op.station < op.limit) {
    return {...state, computing: {...state.computing, operation: {...op, station: op.station + 1}}}
  }
  const {condition} = op
  const {window} = condition
  const measure = valid && !op.native
    ? finiteEncounter(window.plane, op.course)
    : {status: valid ? "native refusal" : "incomplete", refusal: op.native}
  const completed = ["encounter", "non-encounter"].includes(measure.status)
  const presence = measure.status === "encounter"
  const admitGround = completed && (condition.branch !== "through" || presence)
  const ground = admitGround ? {evaluated: op.revision, baseline: condition.baseline,
    advanced: op.revision > condition.baseline, antecedent: condition.antecedent,
    scope: "bounded enrolled revision comparison"} : null
  const gate = completed ? enactBranch(condition.branch, presence, ground?.advanced ?? false) : null
  const awake = {presence, ground: ground?.advanced, branch: gate?.value}
  const bugs = condition.bugs.map(bug => ({...bug, awake: completed && Boolean(awake[bug.rule])}))
  const prior = state.harbor.records.length
  const aperture = harborArchitecture(geometry, state)
  const bell = state.harbor.bells[op.key]?.at(-1)
  const sounding = bell && bell.condition === condition.id && prior >= bell.after &&
    bugs.some(bug => bug.rule === "presence" && bug.awake) && ground?.advanced === true
  const point = measure.point ?? op.path[op.station].point
  const section = Math.abs(dot(subtract(window.material.tail, window.material.head), window.plane.normal))
  const record = {
    id: condition.frame + "/evaluated-term/" + (prior + 1),
    turn: condition.frame + "/traversaling-turn/" + (prior + 1),
    pocket: op.key, condition, anchor: op.anchor, measure, ground, result: gate, bugs,
    consequence: gate ? gate.value ? "THEN · addressed result" : "OTHERWISE · no condition qualification" : "withheld",
    bell: bell?.id ? {appointment: bell.id, sounded: Boolean(sounding)} : null,
    path: op.path, visited: op.path.slice(0, op.station + 1), traversaled: op.course,
    upstanding: {frame: aperture.zero.frame, standingGround: aperture.zero.standingGround, grounded: aperture.zero.cob, point,
      fromZero: point[1] - aperture.zero.cob[1]},
    sectional: {monitor: {...aperture.sections.monitor, comparisonExtent: section},
      table: {...aperture.sections.table, comparisonExtent: section}, fitted: null},
    scope: "bounded directed centerline encounter; occupied physical fit YELLOW", ...authority,
  }
  const outcome = measure.status + " · " + record.consequence
  const next = change(present(state, "Globular"), {records: [...state.harbor.records, record], notice: outcome})
  return {...next, cob: {...next.cob, ready: true, side: "HERE ALONGSIDE"},
    computing: {...state.computing, operation: null}}
}

export function appointBell(state, geometry) {
  const key = address(state, geometry)
  const condition = state.harbor.pockets[key]?.elections.at(-1)
  if (!state.aboard || !condition || state.computing.operation) return note(state, "First appoint the particular Conditioning.")
  const previous = state.harbor.bells[key] ?? []
  const bell = {id: key + "/bell/" + (previous.length + 1), condition: condition.id, after: state.harbor.records.length,
    predicate: "A subsequent occasion wakes its presence Bug AND advances the enrolled Groundward revision."}
  return change(state, {bells: {...state.harbor.bells, [key]: [...previous, bell]},
    notice: "THE OBSERVATIONING CLASS BELL IS IN SESSIONING · awaiting its additional condition."})
}

export function appointOutward(state, geometry, degrees) {
  const selection = selected(state, geometry)
  if (!state.aboard || !selection || state.computing.operation || !bearings.includes(degrees)) return state
  const previous = state.harbor.outward.at(-1)
  const record = {
    id: "outward-rehearsal/" + (state.harbor.outward.length + 1), previous: previous?.id ?? null,
    pocket: selection.target.key, term: selection.term.id, revision: selection.term.revision,
    degrees, reference: "FROM FOUR–FIVE purchase toward prospective OUT AMONG WITH",
    bodily: {cup: geometry.mixing.collar.cup_pivot, wheel: addressAt(geometry, state.view.index).helicalPoint,
      collar: geometry.joints.needle.inkwell, bearingOffice: "FROM the Sounding Cup TOWARD the JANUSITE Collar"},
    engagement: null, publication: null, fit: null, ...authority,
  }
  return change(state, {outward: [...state.harbor.outward, record], notice: "Outward bearing appointed in local PRETEND."})
}

export function harborReadback(state, geometry) {
  const key = address(state, geometry)
  const pocket = state.harbor.pockets[key]
  return {architecture: harborArchitecture(geometry, state), pocket: key, reference: pocket?.references.at(-1) ?? null,
    about: pocket?.abouts.at(-1) ?? null, condition: pocket?.elections.at(-1) ?? null,
    references: pocket?.references ?? [], bearings: pocket?.abouts ?? [], conditions: pocket?.elections ?? [],
    terms: state.harbor.records.filter(record => record.pocket === key), bell: state.harbor.bells[key]?.at(-1) ?? null,
    outward: state.harbor.outward, readiness: executiveReadiness(state)}
}

function evaluatedPocketings(state) {
  const frame = state.framework.registers.current.id
  const anchor = revisionOf(state)
  const pockets = Object.entries(state.harbor.pockets).filter(([, item]) => {
    const condition = item.elections.at(-1)
    return condition?.frame === frame && condition.purpose === "executive"
  })
  const entries = []
  if (pockets.length < 2) return {entries, blocker: "Appoint Conditioning on at least TWO particular Pocketings."}
  for (const [key, office] of pockets) {
    const condition = office.elections.at(-1)
    const term = state.towardStanding[key]?.terms.find(item => item.id === condition.window.term)
    const label = key + " · "
    if (condition.reference.id !== office.references.at(-1)?.id || condition.about.id !== office.abouts.at(-1)?.id) {
      return {entries, blocker: label + "THIS HERE HERE or ABOUT-bearing has changed; renew the cast."}
    }
    if (!currentFor(state, key, term, condition)) return {entries, blocker: label + "The material revision or reference is stale."}
    const result = state.harbor.records.findLast(item => item.condition.id === condition.id)
    if (!result) return {entries, blocker: label + "Evaluate the appointed presence encounter."}
    if (result.anchor !== anchor) return {entries, blocker: label + "The framed material revision has changed; renew the evaluation."}
    if (result.measure.status === "native refusal") return {entries, blocker: label + "Native Traversaling refused before the encounter at " + result.measure.refusal.solid + "."}
    if (result.measure.status !== "encounter") return {entries, blocker: label + "Required passage THROUGH the region has not occurred."}
    if (!result.result?.value) return {entries, blocker: label + "The appointed IF–THEN stands unfulfilled."}
    entries.push(result)
  }
  return {entries, blocker: null}
}

export function executiveReadiness(state) {
  const {footings, registers, ceiling, entry, passage} = state.framework
  if (!state.aboard) return {ready: false, blocker: "Come aboard to undertake executive RE-STEP."}
  if (state.held || state.computing.operation) return {ready: false, blocker: "Finish the held TERM or Traversaling first."}
  if (footings.length < registers.capacity) return {ready: false, blocker: "Furnish at least TWO local Little ROUNDING Footings."}
  const {entries, blocker} = evaluatedPocketings(state)
  const revision = revisionOf(state)
  if (blocker) return {ready: false, blocker}
  if (!awakeFor(state, "ceiling") || ceiling?.revision !== revision) {
    return {ready: false, blocker: "The current ceiling qualification is unfulfilled or stale."}
  }
  if (!awakeFor(state, "entry") || entry?.revision !== revision || !entry.closure?.qualified ||
      passage?.evidence?.join() !== entries.map(item => item.id).join()) {
    return {ready: false, blocker: "The prospective entry and evaluated securing are unfulfilled or stale."}
  }
  return {ready: true, blocker: null, evidence: entries.map(item => item.id)}
}

export function qualifyHarborCeiling(state) {
  return inspectCeiling(traverseLantern(appointLantern(state, "ceiling"), "ceiling"))
}

export function qualifyHarborEntry(state) {
  if (!state.aboard || state.held || state.computing.operation) return state
  const {entries, blocker} = evaluatedPocketings(state)
  if (blocker) return note(state, blocker)
  const {registers, ceiling, footings, ribbon} = state.framework
  const revision = revisionOf(state)
  if (footings.length < registers.capacity || ceiling?.revision !== revision || !awakeFor(state, "ceiling")) {
    return note(state, "Qualify the minimum Footings and current ceiling first.")
  }
  const secured = ribbon.feed.admitted && !ribbon.sweep.firstRefusal &&
    footings.every(footing => footing.standing === "local acquired PRETEND")
  if (!secured || !registers.next?.furnished) return note(state, "The bounded securing or furnished successor refused.")
  const passage = {scope: "evaluated bounded computational passage and securing", evidence: entries.map(item => item.id),
    revision, completedExit: true, completedPassage: true, secured,
    pendingUnbuttoning: "computational entry eligible", ...authority}
  const witnessed = {...state, framework: {...state.framework, passage, entry: null}}
  return qualifyEntry(traverseLantern(appointLantern(witnessed, "entry"), "entry"))
}

export function executiveStep(state, geometry) {
  const ready = executiveReadiness(state)
  if (!ready.ready) return note(state, ready.blocker)
  if (state.embodied?.phase === "table") {
    const registration = state.embodied.registration
    protect(registration?.revision === constitutionalRevision && registration.receiverChart === nativePocketChart,
      "CI-006/088", "ordinary executive evaluator", "missing originating registration or incompatible receiver chart")
    const line = state.embodied.successor ?? state.embodied.nozzle
    protect(line?.pin === registration.zeroeth && line.originRevision === registration.revision && line.chart === registration.chart &&
      samePoint(line.from,expectation.squares.comparisonHere),
      "CI-006/088", "ordinary executive evaluator", "detached central PINNING")
    for (const id of ready.evidence) {
      const encounter = state.harbor.records.find(record => record.id === id)
      const term = state.towardStanding[encounter.pocket]?.terms.find(item => item.id === encounter.condition.window.term)
      if (term?.embodiedOrigin) requireOriginUse(term.embodiedOrigin.registration,registration,"ordinary executive material")
    }
  }
  const next = stepFrame(state, geometry)
  return note(next, next.framework.result.message)
}
