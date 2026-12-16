import {addressAt, appoint, choosePocket, cob, currentTerm, pocket, settleHeld, stringExtent} from "./model.mjs"
import {awakeFor, closureWitness, revisionOf} from "./closure.mjs"
import {foldCandidate, frameRegisters, innerRibbon, materialComparison, sourceLength} from "./footing-geometry.mjs"

const firstPocket = "rooming:pretend/01/pocketing/01"
const authority = {actualAcquired: false, actualAcquisitionDelta: 0, receipt: null, payout: null}
const stipulatedPassage = "stipulated PRETEND evidence slots from R10/R13/R14"
const evaluatedPassage = "evaluated bounded computational passage and securing"

function passageEvidence(state,passage,revision) {
  if (passage?.revision!==revision || ![passage.completedExit,passage.completedPassage,passage.secured].every(value=>value===true))
    return null
  if (passage.scope===stipulatedPassage) {
    const flags=["grounding","pittoning","rezippering","appointed","satisfied","confirmed"]
    return flags.every(key=>passage[key]===true) &&
      passage.restomping==="appropriate simulated witness" && passage.condition==="presence · earlier R13 fixture" &&
      passage.pendingUnbuttoning==="PRETEND eligible · earlier fixture" ? ["R10","R13","R14"] : null
  }
  if (passage.scope!==evaluatedPassage || passage.pendingUnbuttoning!=="computational entry eligible" ||
      new Set(passage.evidence).size<2) return null
  return passage.evidence.every(id=>state.harbor?.records.some(item=>item.id===id && item.anchor===revision &&
    item.measure?.status==="encounter" && item.result?.value)) ? passage.evidence : null
}

// The revision is a key to the authored TERM. Re-read the actual held
// Pocketing and finite endpoints too. Nested TERMs can share one material.
function orderedFootings(state) {
  const {registers, footings} = state.framework
  const terms = new Set()
  return footings.every((foot, i) => {
    const target = state.grounding[foot.pocket]
    const term = state.towardStanding[foot.pocket]?.terms.find(t => t.id === foot.term)
    if (!target || !term || terms.has(term.id)) return false
    terms.add(term.id)
    const ordinal = i + 1
    const slot = registers.sourceSlots[i]
    if (i === 1 && target.frame === registers.current.id &&
        (target.parent ?? target.adjacentTo) !== footings[0].pocket) return false
    if ((i < registers.capacity && !slot) || foot.id !== registers.current.id + "/footing/" + ordinal ||
        foot.frame !== registers.current.id || foot.ordinal !== ordinal ||
        foot.localFolding?.inheritedStation !== (slot?.station ?? null) ||
        foot.pocket !== target.key || foot.road !== target.road ||
        foot.parent !== (target.parent ?? null) || term.footing !== foot.id ||
        foot.revision !== term.revision || foot.material !== term.material ||
        foot.actualAcquired !== false || foot.receipt !== null) return false
    const extent = JSON.stringify(stringExtent(target,term))
    return JSON.stringify(foot.extent) === extent && JSON.stringify(term.extent) === extent
  })
}

function qualification(state) {
  const {registers,footings,ceiling,passage,lanterns}=state.framework
  if (!state.aboard || state.held || state.computing?.operation || footings.length<registers.capacity || !orderedFootings(state) ||
      !registers.next?.furnished || !registers.entry || ceiling?.id!==registers.ceiling?.id) return null
  const revision=revisionOf(state)
  const evidence=passageEvidence(state,passage,revision)
  if (!evidence || ceiling.revision!==revision ||
      (state.inhabitation && (!awakeFor(state,"ceiling") || !awakeFor(state,"entry")))) return null
  const closure=closureWitness(registers)
  if (!closure.qualified) return null
  const binding=JSON.stringify([revision,registers.current.id,registers.next.id,registers.entry.id,
    registers.next.signedOffset,registers.next.signedTurn,registers.entry.point,registers.entry.normal,ceiling.id,
    lanterns.ceiling?.at(-1)?.id,lanterns.entry?.at(-1)?.id,passage.scope,evidence,passage.pendingUnbuttoning])
  return {revision,closure,binding}
}

function compose(geometry, frameIndex) {
  const registers = frameRegisters(geometry, frameIndex)
  return {
    frameIndex, registers, material: materialComparison(geometry, registers),
    footings: [], ribbon: innerRibbon([], registers), trial: null,
    ceiling: null, passage: null, entry: null, probe: null, lanterns: {},
  }
}

export function composedAtRest(state, geometry) {
  return {...state, framework: {...compose(geometry, 0), history: [], result: null}}
}

function change(state, update, message, status = "PRETEND") {
  return {...state, framework: {...state.framework, ...update, result: {status, message, ...authority}}}
}

const refuse = (state, message, update = {}) => change(state, update, message, "REFUSED")

export function createInnerPocket(state, geometry, mode) {
  if (!state.aboard) return refuse(state, "Return to your appointed office first.")
  const {footings, registers} = state.framework
  const selected = footings.find(footing => footing.pocket === state.view.pocket)
  if (state.held) return refuse(state, "Finish the held TERM before appointing another Pocketing.")
  if (!selected) return refuse(state, "Select a Footing's appointed Pocketing first.")
  const origin = state.grounding[selected.pocket]
  if (origin.room !== addressAt(geometry, state.view.index).key) return refuse(state, "Return to the originating ROOMING.")

  let target
  if (mode === "within") {
    const siblingCount = Object.values(state.grounding).filter(candidate => candidate.parent === origin.key).length
    target = {...origin, key: origin.key + "/within/" + (siblingCount + 1), parent: origin.key,
      depth: (origin.depth ?? 0) + 1, frame: registers.current.id}
  } else if (mode === "adjacent") {
    const siblings = footings.filter(footing => !state.grounding[footing.pocket].parent)
    const previous = siblings.at(-1)
    const previousTarget = state.grounding[previous.pocket]
    const candidate = pocket(geometry, state.view.index, {room: origin.room, tail: previous.extent.interimTail.distance,
      pocketOrdinal: previousTarget.ordinal})
    if (!candidate) return refuse(state, "The next adjacent Pocketing exceeds this ROOMING's inherited Tail bound.")
    target = {...candidate, adjacentTo: previous.pocket, frame: registers.current.id}
  } else {
    return refuse(state, "Choose a nested or side-by-side Pocketing.")
  }
  return change(appoint(choosePocket(state, target), target), {},
    mode === "within" ? "Nested Pocketing appointed at the same aperture." : "Side-by-side Pocketing appointed on the same Road.")
}

export function stageFooting(state, geometry) {
  const {frameIndex, footings, registers} = state.framework
  const term = currentTerm(state)
  if (!state.aboard || !term?.text.trim()) return refuse(state, "Take the Needle at an appointed Pocketing and enter the particular material.")
  if (state.held.pocket !== state.view.pocket) return refuse(state, "RE-REGARD the exact held Pocketing first.")
  const target = state.grounding[state.held.pocket]
  if (target.frame && target.frame !== registers.current.id) {
    return refuse(state, "The held Pocketing stands in an earlier framed succession.")
  }
  if (frameIndex === 0 && footings.length === 0 && (target.key !== firstPocket || term.text !== "ROOM")) {
    return refuse(state, "Begin this witness with the inherited ROOM at Pocketing ONE.")
  }
  if (term.extent.interimTail.distance > target.limit - .10) return refuse(state, "The interim Tail exceeds the signed ROOMING limit.")
  const ordinal = footings.length + 1
  const previousLength = footings.at(-1)?.sourceInterval[1] ?? 0
  const length = sourceLength(ordinal)
  const transition = geometry.operating.assembly.transitions[frameIndex]
  const footing = {
    id: registers.current.id + "/footing/" + ordinal, ordinal, pocket: target.key, parent: target.parent ?? null,
    road: target.road, material: term.material, term: term.id, revision: term.revision, extent: term.extent,
    sourceInterval: [previousLength, previousLength + length], length, frame: registers.current.id,
    localFolding: {from: ordinal - 1, toward: ordinal, phaseOffsetDegrees: -360 * geometry.operating.appointments.footingTurn,
      inheritedStation: transition?.footingStations[ordinal - 1] ?? null},
    outerRoomingLevel: target.turn,
    continuity: ordinal === 1 && target.key === firstPocket ? {
      marks: ["r1", "o1", "o2", "m1"], chair: "rooming:pretend/01/chair/1",
      compactR: state.framework.material.compact,
    } : null,
  }
  const ribbon = foldCandidate([...footings, footing], registers)
  const trial = {footing, ribbon}
  const contact = ribbon.sweep.firstRefusal
  if (!ribbon.feed.admitted) return refuse(state, "The complete strip section refuses at the compact feed gauge.", {trial, probe: null})
  if (contact) {
    const first = contact.first.id.split("/").at(-1)
    const second = contact.second.id.split("/").at(-1)
    const where = first === second ? "two turns of Footing " + first : "Footings " + first + " and " + second
    return refuse(state, "Occupied recontact at " + where + " at the same azimuth. The preceding placement stands.",
      {trial, probe: null})
  }
  return change(state, {trial, probe: null}, "Particular fold staged. Review it before PRETEND local acquisition.")
}

export function acquireFooting(state) {
  if (!state.aboard) return refuse(state, "Return to your appointed office first.")
  const {trial, footings} = state.framework
  const term = currentTerm(state)
  if (!trial || !term || state.held.pocket !== state.view.pocket ||
      trial.footing.term !== term.id || trial.footing.revision !== term.revision ||
      trial.footing.ordinal !== footings.length + 1) return refuse(state, "Stage this exact held revision before local acquisition.")
  if (!trial.ribbon.feed.admitted || trial.ribbon.sweep.firstRefusal) return refuse(state, "Finite stock refuses the held candidate.")
  const footing = {...trial.footing, standing: "local acquired PRETEND", ...authority}
  const next = settleHeld(state, {...term, status: "Footing standing PRETEND", footing: footing.id,
    tail: term.extent.interimTail.distance, ...authority})
  return change(next, {footings: [...footings, footing], ribbon: trial.ribbon, trial: null,
    ceiling: null, passage: null, entry: null, probe: null}, "Local Footing acquired in PRETEND. The current frame continues.")
}

export function compareNextStock(state) {
  const {footings, registers} = state.framework
  const ordinal = footings.length + 1
  const start = footings.at(-1)?.sourceInterval[1] ?? 0
  const length = sourceLength(ordinal)
  const id = registers.current.id + "/stock-comparison/" + ordinal
  const probe = foldCandidate([...footings, {id, length, sourceInterval: [start, start + length]}], registers)
  return probe.sweep.firstRefusal
    ? refuse(state, "The next full-size stock comparison recontacts the Ribbon. Existing material stands.", {probe})
    : change(state, {probe}, "The next stock comparison clears the inner overpass test. Particular Fashioning is a separate choice.")
}

export function inspectCeiling(state) {
  if (!state.aboard) return refuse(state, "Return to your appointed office first.")
  const {registers, footings} = state.framework
  if (footings.length < registers.capacity) return refuse(state, "The ceiling occasion requires at least TWO locally acquired PRETEND Footings.")
  if (state.inhabitation && !awakeFor(state, "ceiling")) return refuse(state, "The current ceiling Lanterning Bug must stand awake through the present revision.")
  return change(state, {ceiling: {revision: revisionOf(state), id: registers.ceiling.id, occasion: "ceiling-reference-inspected", arrived: false}},
    "Current ceiling reference inspected. Next-frame entry is a separate qualification.")
}

export function witnessPassage(state) {
  const {registers, footings} = state.framework
  if (!state.aboard || footings.length < registers.capacity || state.held) {
    return refuse(state, "Complete at least TWO local Footings and finish the held TERM first.")
  }
  const passage = {
    scope: stipulatedPassage, revision: revisionOf(state),
    grounding: true, pittoning: true, restomping: "appropriate simulated witness", rezippering: true,
    condition: "presence · earlier R13 fixture", appointed: true, satisfied: true,
    completedExit: true, completedPassage: true, secured: true, confirmed: true,
    pendingUnbuttoning: "PRETEND eligible · earlier fixture",
  }
  return change(state, {passage, entry: null}, "PRETEND passage and securing read back. Qualify the distinct entry.")
}

export function qualifyEntry(state) {
  const {registers,ceiling,passage,footings}=state.framework
  if (!state.aboard || !registers.next?.furnished || !ceiling || !passage?.completedExit || !passage?.secured || state.held)
    return refuse(state,"Entry requires the furnished next frame, the current ceiling occasion and completed PRETEND exit and securing.",{entry:null})
  const eligible=qualification(state)
  if (!eligible)
    return refuse(state,"The ceiling, entry Lanterning Bug and passage must qualify on the same current revision and prospective Framing.",{entry:null})
  return change(state,{entry:{...eligible,id:registers.entry.id,acquired:false,footings:footings.length,
    pendingUnbuttoning:passage.pendingUnbuttoning}},"This next frame's entry qualifies in PRETEND. The Human must choose RE-STEP.")
}

export function stepFrame(state, geometry) {
  if (!state.aboard) return refuse(state, "Return to your appointed office first.")
  const {registers, frameIndex, footings, ribbon, ceiling, passage, entry, history} = state.framework
  if (footings.length < registers.capacity) return refuse(state, "RE-STEP requires the minimum TWO local Footings.")
  if (state.held) return refuse(state, "The current TERM is held. Finish the particular Fashioning first.")
  if (entry?.id !== registers.entry?.id || !entry || !ceiling || !passage?.secured || entry.footings !== footings.length || !entry.closure?.qualified || entry.acquired !== false) {
    return refuse(state, "RE-STEP refused: the separate next-frame entry condition is unsatisfied.")
  }
  const expected = frameRegisters(geometry, frameIndex)
  if (JSON.stringify(registers) !== JSON.stringify(expected)) {
    return refuse(state, "Recover the original signed Footing slots and frame boundaries.")
  }
  const eligible=qualification(state)
  if (!eligible || entry.revision!==eligible.revision || entry.binding!==eligible.binding) {
    return refuse(state, "The earlier qualification must be renewed against the current authored revision.")
  }
  const standing = {
    from: registers.current.id, toward: registers.next.id,
    deformation: registers.current.id + "/deformationing/" + (history.length + 1) + "/footings/" + footings.length,
    registers, footings, ribbon, ceiling, passage, entry, lanterns: state.framework.lanterns,
    roomings: state.inhabitation?.rooms ?? null, deformationing: state.deformation ?? null, outerRoomingIndex: state.view.index,
    status: "next frame acquired PRETEND", ...authority,
  }
  const next = {...state, deformation: null, pose: "THREE · STANDING · Pretendinging FOR REAL",
    cob: {id: cob, ready: true, side: "HERE ALONGSIDE"}}
  return change(next, {...compose(geometry, frameIndex + 1), history: [...history, standing]},
    "Qualified PRETEND RE-STEP. Prior material stands THROUGH. Next furnished capacity is available.")
}
