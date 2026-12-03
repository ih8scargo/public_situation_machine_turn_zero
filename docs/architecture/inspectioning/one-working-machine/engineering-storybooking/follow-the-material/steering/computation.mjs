import {add, cross, scale, subtract, unit} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"
import {addressAt, appoint, choosePocket, currentTerm, fashion, present, regard, reregard,
  settleHeld, stringExtent, takeNeedle, targetRegistration, targetsFor, updateTerm} from "./model.mjs"
import {appointLevel, opportunity} from "./inhabit.mjs"
import {fixture} from "./impression.mjs"
import {transverseRibbon} from "./reciprocal.mjs"
import {retainedOrdinaryTerms, settleLocalFooting} from "./sixth-ordinary.mjs"

const scope = {actualAcquisitionDelta: 0, receipt: null, payout: null}
const extents = [4, 6, 8]
const mark = (state, changes) => ({...state, computing: {...state.computing, ...changes}})
const refuse = (state, message) => mark(state, {notice: message})

export function installComputing(state) {
  return {...state, computing: {bearing: 0, extent: 6, windows: [], operation: null, last: null, notice: ""}}
}

export function navigationStops(state, geometry) {
  const {turn} = addressAt(geometry, state.view.index)
  const locality = state.inhabitation
  const stops = Object.values(locality.rooms).filter(room => room.level === turn).flatMap(room => {
    const opening = geometry.addresses.find(address => address.key === room.id)
    const files = Object.values(state.grounding).filter(pocket => pocket.room === room.id).flatMap(pocket => {
      const terms = state.towardStanding[pocket.key]?.terms ?? []
      if (!terms.length) return [{id: pocket.key, index: opening.index, pocket: pocket.key, label: "Pocketing " + pocket.ordinal}]
      return terms.map(term => ({id: term.id, index: opening.index, pocket: pocket.key, term: term.id,
        label: term.text || term.source?.title || "File File " + term.number}))
    })
    return [{id: room.id, index: opening.index, label: "ROOMING " + room.ordinal}, ...files]
  })
  const next = turn === locality.fashionLevel ? opportunity(state, geometry).address : null
  if (next) stops.push({id: "next:" + next.key, index: next.index, label: "Next ROOMING " + (next.ordinal + 1), next: true})
  return stops
}

export function reading(state, geometry) {
  const address = addressAt(geometry, state.view.index)
  const room = state.inhabitation.rooms[address.key] ?? null
  const target = state.grounding[state.view.pocket] ?? null
  const file = target && state.towardStanding[target.key]
  const term = file?.terms.find(term => term.id === state.view.term) ?? file?.terms.at(-1) ?? null
  const antecedent = term?.inputMode === "fresh" ? {...term.source, revision: term.revision}
    : term?.source ?? term?.impressions?.at(-1)?.source ?? {id: target?.room ?? room?.id ?? "world-grounding",
    title: room ? "Groundward ROOMING " + room.ordinal : "World ZERO",
    revision: geometry.atlas.world}
  const source = state.view.groundward === fixture.id ? fixture : antecedent
  const opportunityAtView = navigationStops(state, geometry).find(stop => stop.index === address.index && stop.next)
  const id = term?.id ?? target?.key ?? room?.id ?? opportunityAtView?.id ?? address.key
  return {
    id, source, antecedent, room, target, term, level: address.turn, next: opportunityAtView ?? null,
    file: target ? {id: target.key + "/file-file", revision: term?.revision ?? null} : null,
    bearing: state.computing.bearing < 0 ? "TOWARD FROM" : "TOWARD TOWARD",
    upper: term?.staging?.next.id ?? room?.id ?? null,
    lower: source.id,
  }
}

export function navigate(state, geometry, id) {
  const stop = navigationStops(state, geometry).find(item => item.id === id)
  if (!state.aboard || !stop) return state
  const next = stop.pocket ? reregard(state, geometry, stop.pocket) : regard(state, geometry, stop.index)
  return {...next, view: {...next.view, term: stop.term ?? null, groundward: null}}
}

export function moveNavigation(state, geometry, offset) {
  const stops = navigationStops(state, geometry)
  if (!stops.length) return state
  const index = stops.findIndex(stop => stop.id === reading(state, geometry).id)
  return navigate(state, geometry, stops[index < 0 ? 0 : (index + offset + stops.length) % stops.length].id)
}

export function fashionFrom(state, geometry, level) {
  const next = appointLevel(state, geometry, level)
  if (!state.aboard || next.inhabitation.fashionLevel !== level) return state
  const id = next.inhabitation.receivers[level]
  const address = geometry.addresses.find(address => address.key === id) ?? addressAt(geometry, level * 8)
  const selected = regard(next, geometry, address.index)
  return {...selected, view: {...selected.view, term: null, groundward: null}}
}

export function regardWell(state) {
  if (state.theatre && !state.theatre.groundward?.file) return state
  return {...pivotWedging(state, -30), view: {...state.view, groundward: fixture.id}}
}

export function pivotWedging(state, angle) {
  if (!Number.isFinite(angle)) return state
  return mark(state, {bearing: Math.min(75, Math.max(-75, angle))})
}

export function shiftExtent(state, direction) {
  if (![1, -1].includes(direction)) return state
  const next = Math.min(2, Math.max(0, extents.indexOf(state.computing.extent) + direction))
  return mark(state, {extent: extents[next]})
}

export function extentReading(state, geometry) {
  const {extent} = state.computing
  const source = geometry.cubical.reference_comparisons[extents.indexOf(extent)]
  return {extent, id: source.candidate.id, signedRadiusDifference: source.signed_radius_difference,
    maximumSeparation: source.maximum_separation, sampleCount: source.candidate.points.length,
    fixedSix: state.framework.registers.whole.closureRise, frame: source.frame,
    interpolationLaw: null}
}

function heldAtView(state) {
  const term = currentTerm(state)
  return state.aboard && term && term.id === state.held.term && state.view.pocket === state.held.pocket ? term : null
}

function landings(state, term) {
  const receiving = state.inhabitation.rooms[term.fashioning?.receivingRoom]
  if (!receiving) return null
  return {here: {id: receiving.id, office: "THIS HERE APPROACHING LANDINGING FROM HERE",
    opening: receiving.opening.id, level: receiving.level},
  next: {id: receiving.id + "/staging/" + term.id, office: "THIS NEXT APPROACHING LANDINGING FROM HERE",
    term: term.id, revision: term.revision, placement: "prospective UPSTANDING FOR STAGING",
    scope: "addressed computational comparison · fitted material transfer YELLOW"}}
}

export function beginStringing(state, geometry, kind) {
  if (!["fresh", "well"].includes(kind) || !state.aboard || state.computing.operation) return state
  if (kind === "well" && state.theatre && !state.theatre.groundward?.appointed) {
    return refuse(state, "Select the Groundward Folder File and appoint its particular File File first.")
  }
  const term = currentTerm(state)
  if (term) return heldAtView(state) && kind === "fresh" ? present(state, "Square")
    : refuse(state, "RE-REGARD the held TERM before taking another.")
  const candidates = targetsFor(state, geometry)
  const target = candidates.find(candidate => candidate.key === state.view.pocket) ?? candidates[0]
  if (!target || !state.inhabitation.receivers[state.inhabitation.fashionLevel]) {
    return refuse(state, "Furnish the originating and receiving ROOMING before staging.")
  }
  const chosen = appoint(choosePocket(state, target), target)
  const started = takeNeedle(chosen, target)
  const held = currentTerm(started)
  if (!held) return state
  const source = kind === "well" ? fixture : {id: held.id + "/authored-string", title: "Fresh Stringing",
    origin: "Human-authored within this TERM"}
  const ribbon = kind === "well" ? transverseRibbon(geometry) : null
  const draw = ribbon && {id: ribbon.id, from: ribbon.groundCenter, through: ribbon.center,
    order: ["TWO TOWARD THREE", "ONWARD", "UPSTANDING"], fittedOutlet: null}
  const next = updateTerm(started, {...held, source, inputMode: kind, draw,
    extent: kind === "well" ? stringExtent(target, held) : undefined})
  return mark({...next, view: {...next.view, term: held.id, groundward: null}}, {notice: kind === "well"
    ? "Representation held UP FOR STAGING. The Groundward source remains in place." : "The Needle is held. Enter Stringing."})
}

export function enterStringing(state, text, method = "text") {
  const term = heldAtView(state)
  if (state.computing.operation || term?.inputMode !== "fresh") return state
  const next = fashion(state, text)
  if (next === state) return state
  return updateTerm(next, {...currentTerm(next), lastInput: method})
}

export function reappointReceiver(state, receiver = state.inhabitation.receivers[state.inhabitation.fashionLevel]) {
  const term = heldAtView(state)
  const room = state.inhabitation.rooms[receiver]
  if (!term || !room || state.computing.operation) return refuse(state, "A held TERM and a furnished receiver are required.")
  if (receiver === term.fashioning.receivingRoom) return state
  const next = updateTerm(state, {...term, predecessorReceiving: [...(term.predecessorReceiving ?? []), term.fashioning],
    fashioning: {...term.fashioning, level: room.level, receivingRoom: receiver}})
  return mark(next, {notice: "Receiving ROOMING explicitly reappointed."})
}

export function returnStations(reference) {
  return [0, 24, 48, 72, 96, 120, 144].map(index => ({index, point: reference[index]}))
}

export function confirmStringing(state, geometry, route, ordinarySeal=null) {
  const term = heldAtView(state)
  if (!["computational", "native"].includes(route) || state.computing.operation) return state
  if (!term || !term.inputMode || (term.inputMode === "fresh" && !term.text.trim()) || !landings(state, term)) {
    return refuse(state, "An exact held source and a furnished receiving ROOMING are required.")
  }
  return mark(present(state, "Square"), {notice: "COB Traversaling · PRETEND",
    operation: {kind: "stringing", route, term: term.id, revision: term.revision, source: term.source.id,
      native: route === "native" ? geometry.operating.nativePoses[24].refusal : null,
      ...(ordinarySeal ? {ordinarySeal} : {}), receiving: term.fashioning, pocket: state.held.pocket, station: 0, path: returnStations(geometry.returnArc.points)}})
}

function regionBow(geometry, plane, orientation) {
  const bow = geometry.motor.composition.closure.bow
  const sourceEnd = bow.at(-1)
  const up = unit(plane.up), normal = unit(plane.normal), right = unit(cross(up, normal))
  const lateral = orientation === "sideways" ? right : up
  const transverse = orientation === "sideways" ? up : scale(right, -1)
  const points = bow.map(point => {
    const [u, v, w] = subtract(point, sourceEnd)
    return add(plane.center, add(scale(lateral, u), add(scale(transverse, v), scale(normal, w))))
  })
  const corners = [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(([x, y]) =>
    add(plane.center, add(scale(plane.right, x * plane.halfSpans[0]), scale(plane.up, y * plane.halfSpans[1]))))
  return {reference: "inherited Closure Bow · exact source samples", orientation, points, corners,
    from: points[0], toward: points.at(-1), lateral, transverse, normal,
    direction: unit(subtract(points.at(-1), points[0])),
    curvature: "retained signed source curvature, rigid comparison",
    reciprocal: [...points].reverse(),
    fittedGesture: null}
}

export function appointWindow(state, geometry, orientation) {
  const {term, antecedent, target, file} = reading(state, geometry)
  const stood = term?.staging || term?.footing || ["standing PRETEND", "computational STANDING PRETEND"].includes(term?.status)
  if (!["shoulder", "sideways"].includes(orientation) || !state.aboard || state.computing.operation ||
      !term?.extent || !target || !file || !stood) {
    return refuse(state, "Regard an existing staged File File within its furnished ROOMING first.")
  }
  const earlier = term.revisions[0]?.revision ?? term.revision
  const prior = state.computing.windows.findLast(item => item.term === term.id)
  const impression = term.impressions?.at(-1)
  const plane = impression?.plane ?? {id: target.key + "/registered-plane", ...targetRegistration(target)}
  const {head, interimTail, signedRay} = term.extent
  const material = {id: term.material, extent: term.extent.id, head: head.point, tail: interimTail.point, direction: signedRay}
  const window = {id: file.id + "/netting/" + (state.computing.windows.length + 1),
    antecedent, file: file.id, term: term.id, pocket: target.key, room: target.room,
    revision: term.revision, plane, material, bow: regionBow(geometry, plane, orientation),
    origin: {room: target.room, pocket: target.key, source: antecedent.id},
    receiver: term.staging?.here.id ?? term.fashioning?.receivingRoom ?? target.room,
    cupToCollar: impression?.transfer ?? null, predecessor: prior?.id ?? null,
    condition: {id: "revision-advanced", baseline: earlier,
      authored: "IF the evaluated registered revision is later than the first authored revision, THEN wake this Bug.",
      fixture: true}, evaluation: null, evaluations: []}
  return mark(state, {notice: "Netting and IF–THEN appointed. Evaluation is prospective.",
    windows: [...state.computing.windows, window]})
}

export function windowAtView(state, geometry) {
  const {term} = reading(state, geometry)
  return state.computing.windows.findLast(window => window.term === term?.id) ?? null
}

export function evaluateWindow(state, geometry, version) {
  const window = windowAtView(state, geometry)
  if (!["earlier", "selected"].includes(version) || !window || !state.aboard || state.computing.operation) {
    return refuse(state, "Regard the appointed computational window first.")
  }
  const evaluated = version === "earlier" ? window.condition.baseline : window.revision
  return mark(present(state, "Square"), {notice: "COB evaluates the appointed window · PRETEND",
    operation: {kind: "netting", window: window.id, evaluated, station: 0, path: returnStations(geometry.returnArc.points)}})
}

export function advanceComputing(state, geometry) {
  const operation = state.computing.operation
  if (!operation || state.inhabitation?.departed) return state
  if (state.aboard && operation.station < operation.path.length - 1) {
    return mark(state, {operation: {...operation, station: operation.station + 1}})
  }
  let next = present(state, "Globular")
  let status = "refused"
  let notice = "The prior Standing and held material remain."
  if (operation.kind === "netting" && state.aboard) {
    const windows = state.computing.windows.map(window => {
      if (window.id !== operation.window) return window
      const awake = operation.evaluated > window.condition.baseline
      status = awake ? "fulfilled" : "unfulfilled"
      notice = awake ? "Condition fulfilled. Its Lanterning Bug stands awake." : "Condition unfulfilled. The Bug rests."
      const evaluation = {revision: operation.evaluated, awake, status, traversal: operation.path, ...scope}
      return {...window, evaluation, evaluations: [...window.evaluations, evaluation]}
    })
    next = mark(next, {windows})
  }
  if (operation.kind === "stringing") {
    const term = currentTerm(state)
    const eligible = state.aboard && term?.id === operation.term && term.revision === operation.revision &&
      term.source.id === operation.source && term.fashioning === operation.receiving && landings(state, term)
    if (eligible && operation.route === "computational") {
      const seal=operation.ordinarySeal
      const sameTurn=!seal || (state.theatre.turns.some(turn=>turn.id===seal.turn && turn.target===operation.pocket && turn.openedFrame===seal.frame) &&
        state.framework.registers.current.id===seal.frame && state.view.pocket===operation.pocket &&
        seal.projection.revision===term.revision && seal.projection.material===term.material)
      const furnished=sameTurn && (seal ? settleLocalFooting(next,geometry,seal,term) : next)
      if (furnished) {
        const secured=seal ? {turn:seal.turn,frame:seal.frame,placement:seal.projection,embodied:seal.bodily,
          reference:"SEVENTH · same authored DEFORMATIONING", receipt:null, actualAcquisitionDelta:0,
          sequence:retainedOrdinaryTerms(state,state.grounding[operation.pocket].room).length+1,
          ...(seal.footing ? {localFooting:seal.footing.id} : {})} : null
        const settled=seal && furnished.embodied.localFootingQualification ?
          {...furnished,embodied:{...furnished.embodied,localFootingQualification:null}} : furnished
        next = settleHeld(settled, {...term, staging:eligible,...(secured ? {secured,localProjection:seal.projection} : {}),
          ...(seal?.ninth ? {ninth:seal.ninth} : {}),
          status:secured ? "SEVENTH · secured computational PRETEND" : "UPSTANDING FOR STAGING · computational PRETEND", ...scope})
        status=secured ? "secured-pretend" : "staged"
        notice=seal?.footing ? "COB RE-ZIPPERS. Exact TERM and qualified local Footing stand together in PRETEND." :
          secured ? "Exact TERM retained through SEVENTH. The same TURN stands." :
          "The particular File File stands UP FOR STAGING in PRETEND."
      }
    } else if (eligible) notice = "Native occupied trial refused at " + operation.native.solid + " · " +
      operation.native.margin.toFixed(6) + ". The TERM remains held."
  }
  return mark({...next, cob: {...next.cob, ready: true, side: "HERE ALONGSIDE"}},
    {operation: null, notice, last: {...operation, status, ...scope}})
}

export function relinquishComputing(state) {
  const term = heldAtView(state)
  if (!term?.inputMode || state.computing.operation) return state
  return mark(present(settleHeld(state, {...term, status: "explicitly relinquished · held record retained", ...scope}), "Globular"),
    {notice: "The Human has relinquished this hold. Its revisions remain available."})
}
