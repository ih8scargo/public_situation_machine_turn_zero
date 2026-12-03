import {nativePocketChart, requireOriginUse, squareUse} from "../../../../../constitutional-invariants/origin-registration.mjs"
import {subtract} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"
import {currentTerm, appoint, choosePocket, pocket as candidatePocket, reregard, updateTerm} from "./model.mjs"
import {enter} from "./inhabit.mjs"
import {beginStringing, confirmStringing, enterStringing, reading} from "./computation.mjs"
import {reStandCob, moveCob} from "./appliance.mjs"
import {inauguralPassage, prepareApproach, registerTurn, selectDoor, standWithin} from "./theatre.mjs"
import {embodiedAddress} from "./assembly-comparison.mjs"
import {sectionProfile,termProjection} from "./reservations.mjs"
import {securedNinthMaterial} from "./ninth-material.mjs"
import {qualifyLocalFooting, retainedOrdinaryTerms} from "./sixth-ordinary.mjs"
import {pinnedLine, pullLabor, reappointMeasure, validatePin} from "./embodied-geometry.mjs"

function originatingUse(origin, consumer) {
  return {...squareUse(origin,consumer), receiverChart:nativePocketChart}
}

export function installEmbodied(state, atRest, origin) {
  const next = atRest ? {...enter(state),theatre:{...state.theatre,opened:{premise:"Expressly PRETEND AT REST"}}} : state
  return {...next, embodied: {phase: atRest ? "interior" : "closed", viewing:0, labor:null, occasions:[],
    premise: atRest ? "Expressly PRETEND AT REST · applicable inaugural exterior work presumed" : null,
    inaugural:null, nozzle:null, successor:null, arrivals:0, registration:originatingUse(origin,"ordinary state")}}
}

function change(state, values) {
  return {...state, embodied:{...state.embodied,...values}}
}

function record(state, phase, office, witness, movement) {
  const {occasions} = state.embodied
  return change(state,{phase,occasions:[...occasions,{id:"using/"+(occasions.length+1), office, witness, movement, registration:state.embodied.registration,
    receipt:null, actualAcquisitionDelta:0}]})
}

export function openEmbodied(state, origin, gesture) {
  if (state.embodied.phase !== "closed") return state
  const labor = pullLabor(origin,gesture)
  const standing= labor ? {...state,theatre:{...state.theatre,opened:{id:labor.id, release:labor.raw,
    direction:"DOWN TOWARD HERE", here:origin.here.corners, next:origin.next.corners, scope:"source-charted labor"}}} : state
  return labor ? record(change(standing,{labor}),"exterior","PULL FROM HERE",labor.id,"M01") : state
}

export function remeasure(state,value,profile) {
  const next = reappointMeasure(state.embodied.labor,value,profile)
  return next === state.embodied.labor ? state : change(state,{labor:next})
}

export function turnDoors(state,offset,count) {
  if (state.embodied.phase !== "interior" || ![-1,1].includes(offset)) return state
  return change(state,{viewing:(state.embodied.viewing+offset+count)%count})
}

export function inauguralAct(state, geometry, theatre, origin, action) {
  if (state.held || state.computing.operation) return state
  const {phase,viewing,registration} = state.embodied
  requireOriginUse(registration,originatingUse(origin,"ordinary interaction"),"ordinary interaction")
  requireOriginUse(theatre.originUse,registration,"ordinary Theatre interaction")
  if (phase === "exterior" && action === "puff-theatre") {
    const comparison=inauguralPassage(theatre.stage,origin,state.embodied.labor)
    if (!comparison || state.theatre.opened?.id!==comparison.pull) return state
    return record(change(state,{inaugural:comparison}),"theatre-puffed",
      "First PUFFING · Ribbon FOR Tunneling",origin.seam.id,"M06")
  }
  if (phase === "theatre-puffed" && action === "step-within") {
    const opening = state.embodied.occasions.at(-1)
    const passage=inauguralPassage(theatre.stage,origin,state.embodied.labor)
    return passage && opening?.witness === origin.seam.id &&
      JSON.stringify(state.embodied.inaugural)===JSON.stringify(passage) && state.theatre.opened?.id===passage.pull ?
      record(enter(state),"interior","Qualified local RE-STEP · Standing FROM WITHIN",opening.id,"M06") : state
  }
  const door = theatre.gallery[viewing]
  if (phase === "interior" && action === "puff-door") {
    const selected = selectDoor(state,geometry,door)
    // Regard may reach all eight doors. The sparse next-use path binds the current opportunity.
    if (!selected.theatre.choice?.available) return state
    const approached = prepareApproach(selected,geometry,theatre,"room")
    if (approached.theatre.approval?.mode!=="room") return state
    return record(approached,"door-puffed","Second PUFFING · TOWARD Gallery Door",door.id,"M08")
  }
  if (phase === "door-puffed" && action === "step-groundward") {
    requireOriginUse(state.theatre.approval?.originUse,registration,"ordinary Groundward qualification")
    const next = standWithin(state,geometry)
    return next !== state ? record(next,"grounded","Qualified local RE-STEP · Groundward FROM",next.theatre.approval.id,"M08") : state
  }
  if (phase === "grounded" && action === "poof-pocket") {
    const next = prepareApproach(state,geometry,theatre,"pocket")
    return next!==state && next.theatre.approval?.mode==="pocket" ? record(next,"pocket-poofed","Particular POOFING THROUGH the COB",next.theatre.approval.target,"M06") : state
  }
  if (phase === "pocket-poofed" && action === "step-table") {
    const {approval,choice} = state.theatre
    if (approval?.mode!=="pocket" || approval.authority!=="STAGING only" || approval.source!==choice?.id ||
        approval.revision!==choice.revision) return state
    requireOriginUse(approval.originUse,registration,"ordinary Pocketing qualification")
    const aperture = reading(state,geometry)
    // The previous authorized Room furnishes the source of this exact prospective Pocketing.
    const address = geometry.addresses.find(candidate=>candidate.key===choice.room)
    const target = aperture.target?.key === approval.target ? aperture.target :
      state.grounding[approval.target] ?? theatrePocket(geometry,address)
    if (!target || target.key !== approval.target || !state.inhabitation.rooms[target.room]) return state
    const next = registerTurn(appoint(choosePocket(state,target),target),
      {...approval,openedFrame:state.framework.registers.current.id})
    const nozzle = pinnedLine(origin,origin.next.center)
    validatePin(origin,nozzle)
    return record(change(next,{nozzle}),"table","Qualified Pocketing RE-STEP · Table available",target.key,"M06")
  }
  return state
}

export function eligibleCobEdit(state) {
  const target=state.grounding[state.view.pocket]
  return state.embodied.phase==="table" && state.aboard && !state.held && !state.computing.operation &&
    target && state.inhabitation.rooms[target.room] && termTurn(state,target.key)
}

export function beginOrdinaryStringing(state,geometry,theatre,antecedent=null) {
  if (!eligibleCobEdit(state)) return state
  const from=state.grounding[state.view.pocket]
  const heldRecord=antecedent && retainedOrdinaryTerms(state,from.room).find(term=>term.id===antecedent)
  if (antecedent && !heldRecord) return state
  const framing=state.framework.registers.current.id
  const successor=state.embodied.localSuccessions?.findLast(item=>item.rooming.id===from.room && item.framing.id===framing)?.nextPocketing
  const pocket=heldRecord?.secured.placement.pocketing ?? successor?.key ?? from.key
  const destination=state.grounding[pocket]
  if (!destination || destination.room!==from.room) return state
  const selected=reregard(state,geometry,pocket)
  const sourceTurn=termTurn(state,from.key)
  const appointing=Boolean(heldRecord || destination.key!==from.key)
  let next=selected
  if (appointing) {
    const choice={...selected.theatre.choice,pocket}
    const prepared=prepareApproach({...selected,theatre:{...selected.theatre,choice}},geometry,theatre,"pocket")
    const approval=prepared.theatre.approval
    if (approval?.authority!=="STAGING only" || approval.target!==pocket) return state
    next=registerTurn(prepared,{...approval,openedFrame:state.framework.registers.current.id,
      priorStanding:heldRecord?.secured.turn ?? sourceTurn.id})
  }
  const begun=beginStringing(next,geometry,"fresh")
  if (currentTerm(begun)?.id===currentTerm(state)?.id || begun.held?.pocket!==pocket) return state
  if (!appointing) return begun
  const term=currentTerm(begun)
  const refashioning=heldRecord ? {
    office:"RE-Fashioning", term:heldRecord.id, turn:heldRecord.secured.turn, revision:heldRecord.revision,
    material:heldRecord.material, source:heldRecord.source, placement:heldRecord.secured.placement,
    predecessor:heldRecord.refashioning?.term ?? null,
  } : null
  return updateTerm(begun,{...term,ordinaryTurn:termTurn(next,pocket).id,...(refashioning ? {refashioning} : {})})
}

export function authorAtCob(state,geometry,text,theatre) {
  if (typeof text!=="string" || !text.trim()) return state
  const begun=beginOrdinaryStringing(state,geometry,theatre)
  return begun===state ? state : enterStringing(begun,text)
}

export function stageLocalFooting(state,geometry) {
  if (state.embodied.phase!=="table") return state
  const target=state.grounding[state.view.pocket]
  const term=currentTerm(state)
  const footing=qualifyLocalFooting(state,geometry,target,termTurn(state,target?.key,term?.ordinaryTurn))
  return footing ? change(state,{localFootingQualification:footing}) : state
}

export function termTurn(state,pocket,identity=null) {
  return state.theatre.turns.findLast(turn=>(!identity || turn.id===identity) && turn.mode==="pocket" && turn.target===pocket &&
    turn.openedFrame===state.framework.registers.current.id && turn.authority==="one Human-appointed discrete TURN") ?? null
}

export function nativeSealBoundary(geometry) {
  const pose=geometry.operating.nativePoses[24]
  return pose?.index===24 && pose.refusal?.solid==="cb:seat" && Math.abs(pose.refusal.margin+.15)<1e-8
}

export function sealOrdinaryTerm(state,geometry,origin,explain=()=>{}) {
  const term=currentTerm(state)
  const {target}=reading(state,geometry)
  const turn=termTurn(state,target?.key,term?.ordinaryTurn)
  const comparison=termProjection(term,target,sectionProfile(geometry))
  const unavailable=message=>{explain(message);return state}
  if (state.embodied.phase!=="table" || !state.aboard || state.computing.operation)
    return unavailable("The working Table must be available for a new PRETEND RE-STEP.")
  if (!term?.embodiedOrigin || !term.text.trim() || !comparison?.chart)
    return unavailable("The exact authored revision has no registered material Head, Tail and Projectioning chart.")
  if (!turn || state.held.pocket!==target.key)
    return unavailable("The discrete TURN must furnish this exact receiving Pocketing.")
  if (term.extent.interimTail.distance>target.limit-.10)
    return unavailable("The interim Tail exceeds the receiving Pocketing limit with its .10 extent reserve.")
  if (!nativeSealBoundary(geometry))
    return unavailable("The native Seat Pan refusal at station 24 with −.15 extent margin must remain registered.")
  validatePin(origin,term.embodiedOrigin)
  const pending=state.embodied.localFootingQualification
  const footing=pending?.term===term.id && pending.revision===term.revision && pending.turn===turn.id ? pending : null
  const seal={turn:turn.id,frame:state.framework.registers.current.id,projection:comparison,
    bodily:embodiedAddress(origin,target,term),nativeRefusal:geometry.operating.nativePoses[24].refusal,footing}
  if (!term.ninth) return confirmStringing(state,geometry,"computational",seal)
  const ninth=securedNinthMaterial(term.ninth,term,seal)
  if (!ninth) return unavailable("The prospective Road and Chaining record must match this exact TERM, TURN and revision.")
  const next=confirmStringing(state,geometry,"computational",{...seal,ninth})
  return next.computing.operation ? next : unavailable(next.computing.notice)
}

function theatrePocket(geometry,address) {
  return address ? candidatePocket(geometry,address.index) : null
}

export function currentMaterial(state, geometry, origin) {
  const registration = originatingUse(origin,"ordinary material")
  requireOriginUse(state.embodied.registration,registration,"ordinary material")
  const local = reading(state,geometry)
  const eligible = state.held?.pocket === local.target?.key ? currentTerm(state) : null
  const term = eligible ?? local.term
  if (term?.embodiedOrigin) {
    requireOriginUse(term.embodiedOrigin.registration,registration,"ordinary material ancestry")
    validatePin(origin,term.embodiedOrigin)
  }
  const terminal = term?.extent?.interimTail?.point
  const nozzle = terminal ? pinnedLine(origin,terminal,state.embodied.nozzle?.id) : state.embodied.successor ?? state.embodied.nozzle
  if (nozzle) validatePin(origin,nozzle)
  const start=term?.extent?.head?.point
  const antecedent=term?.embodiedOrigin?.toward
  const issuance = start && antecedent ? {antecedent, head:start, gap:Math.hypot(...subtract(start,antecedent)),
    scope:"source endpoints; physical joining remains separate"} : null
  const projection=termProjection(term,local.target,sectionProfile(geometry))
  return {term, nozzle, terminal, issuance, registration,projection,
    embodied:embodiedAddress(origin,local.target,term),
    newMaterial: start && terminal ? {id:term.material, revision:term.revision, from:start, toward:terminal,
      office:"YT TOWARD YT · new material", pocketing:local.target?.key} : null}
}

export function bindMaterial(previous, next, geometry, origin) {
  const held = currentTerm(next)
  if (!held || held.id === currentTerm(previous)?.id || held.embodiedOrigin) return next
  const line = previous.embodied.successor ?? previous.embodied.nozzle
  if (!line) return next
  validatePin(origin,line)
  const ancestry = {...line, registration:originatingUse(origin,"ordinary TERM binding"), term: currentMaterial(previous,geometry,origin).term?.id ?? null}
  const key = next.held.pocket, file = next.towardStanding[key]
  return {...next,towardStanding:{...next.towardStanding,[key]:{...file,
    terms:[...file.terms.slice(0,-1),{...held,embodiedOrigin:ancestry}]}}}
}

export function afterReturn(previous, next, geometry, origin) {
  if (previous.framework.frameIndex === next.framework.frameIndex) return next
  const {nozzle, term} = currentMaterial(previous,geometry,origin)
  return record(change(next,{successor:nozzle,arrivals:next.embodied.arrivals+1}),"table",
    "Executive material RE-STEP · continuing Standing",term?.id ?? nozzle?.id ?? null,"M12")
}

export function restandNeighbor(state, geometry, key) {
  if (state.held || state.computing.operation || state.embodied.phase !== "table") return state
  const from = state.grounding[state.view.pocket]
  const to = state.grounding[key]
  if (!from || !to || from.key === to.key || from.room !== to.room ||
      !(from.adjacentTo === to.key || to.adjacentTo === from.key || to.parent === from.key || from.parent === to.key)) return state
  return choosePocket(reStandCob(state),to)
}

export function nearCourse(state, geometry, side) {
  if (["closed","exterior","theatre-puffed"].includes(state.embodied.phase)) return state
  return moveCob(state,geometry,side)
}
