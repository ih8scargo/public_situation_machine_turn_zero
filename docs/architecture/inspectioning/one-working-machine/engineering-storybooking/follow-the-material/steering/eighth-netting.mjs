import {add,scale,subtract,unit} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"
import {eighthGeometry,eighthParticular} from "./eighth-geometry.mjs"
import {authorAtCob,bindMaterial,eligibleCobEdit,sealOrdinaryTerm,termTurn} from "./embodied-use.mjs"
import {relinquishComputing} from "./computation.mjs"
import {currentTerm,updateTerm} from "./model.mjs"
import {retainedOrdinaryTerms} from "./sixth-ordinary.mjs"
import {tunnelingReadings} from "./sixth-geometry.mjs"
import {ninthGeometry} from "./ninth-geometry.mjs"
import {ordinaryNinthMaterial} from "./ninth-material.mjs"

export function nettingView(orbit,paths,bearing=null) {
  const points=paths.flat()
  const center=[0,1,2].map(axis=>(Math.max(...points.map(p=>p[axis]))+Math.min(...points.map(p=>p[axis])))/2)
  const radius=Math.max(...points.map(point=>Math.hypot(...subtract(point,center))))
  const direction=bearing ? scale(bearing,-1) : unit([4,3,6])
  return orbit.camera(add(center,scale(direction,radius*2.8)),center,1.55)
}

export function confirmObservation(registered,draft,room,pocket,earlier) {
  const name=draft.name.trim(), hereHere=draft.hereHere.trim(), words=draft.words.trim() || name
  if (!draft.selected || !name || !hereHere || !room || !pocket || !words) return null
  const particular=eighthParticular(registered,draft)
  if (!particular) return null
  return {
    disposition:"STAGING FOR STANDING",
    observation:registered.thing.id,
    name,hereHere,words,room,pocket,
    source:registered.thing.source,sourceRevision:registered.thing.revision,
    sourceSupport:registered.thing.support,
    sourceOrientation:registered.thing.orientation,
    sourcePaths:registered.thing.paths,
    origin:registered.origins,
    region:particular.region,held:particular.held,variation:particular.variation,original:particular.original,
    frames:particular.frames,wedging:particular.wedging,reach:particular.reach,ray:particular.ray,
    slices:particular.slices,light:particular.light,reciprocal:particular.reciprocal,
    predecessor:earlier ? {term:earlier.id,revision:earlier.revision,turn:earlier.secured.turn} : null,
    actualAcquisitionDelta:0,receipt:null,
  }
}

function observationAt(term) {
  return term?.fieldside?.observation
}

export function installObservationaryNetting({geometry,origin,theatre,read,apply,redraw,custody}) {
  const $=id=>document.getElementById(id)
  const panel=$("eighth-netting")
  const fields=$("eighth-fields")
  const form=$("eighth-form")
  const inspection=$("eighth-inspection")
  const conjoint=$("ninth-inspection")
  const platform=$("ninth-platform")
  const history=$("eighth-history")
  let registered,draft,confirmed,confirmedNinth,prepared,earlierId,antecedentId,notice,sliceIndex=0,commonOnward=false
  let sequenceKey=""

  const roomOf=state=>state.grounding[state.view.pocket]?.room
  const retained=state=>retainedOrdinaryTerms(state,roomOf(state)).filter(term=>observationAt(term))
  const currentDraft=()=>({selected:false,selection:[0,0],held:"outer",variation:0,name:"",hereHere:"",words:""})
  function reset() {
    draft=currentDraft()
    confirmed=confirmedNinth=prepared=earlierId=antecedentId=null
    notice=""
    sliceIndex=0
    commonOnward=false
    platform.value="0"
    form.reset()
    history.value=""
  }
  reset()
  function revise(values) {
    if (prepared) return
    draft={...draft,...values}
    confirmed=confirmedNinth=earlierId=null
    notice=""
    redraw()
  }
  function selectedThing({id,source,revision,selection}) {
    if (!registered || id!==registered.thing.id || source!==registered.thing.source || revision!==registered.thing.revision) return
    revise({selected:true,selection:selection ?? [0,0]})
  }
  function refresh() {
    if (panel.open && !registered) {
      const inherited=eighthGeometry(geometry,origin,theatre)
      registered={...inherited,ninth:ninthGeometry(geometry,origin,theatre,{inherited})}
    }
    redraw()
  }
  panel.ontoggle=refresh
  inspection.ontoggle=redraw
  conjoint.ontoggle=redraw
  platform.onchange=redraw
  for (const [id,key] of [["eighth-name","name"],["eighth-here","hereHere"],["eighth-words","words"]])
    $(id).oninput=()=>revise({[key]:$(id).value})
  $("eighth-frame").onchange=()=>revise({held:$("eighth-frame").value})
  $("eighth-variation").onchange=()=>revise({variation:Number($("eighth-variation").value)})
  $("eighth-region").onchange=()=>{
    const selected=$("eighth-region").value.split(",").map(Number)
    revise({selection:selected})
  }
  $("eighth-at-rest").onclick=()=>{$("eighth-variation").value="0";revise({variation:0})}
  $("eighth-common-onward").onclick=()=>{commonOnward=!commonOnward;redraw()}
  $("eighth-slice").oninput=()=>{sliceIndex=$("eighth-slice").valueAsNumber;redraw()}
  $("eighth-select").onclick=()=>{
    if (registered) selectedThing(registered.thing)
  }
  $("eighth-cancel").onclick=()=>{
    const state=read()
    if (state.computing.operation) return
    const relinquished=prepared && currentTerm(state)?.id===prepared ? relinquishComputing(state) : null
    reset()
    notice="Prospective Fashioning cancelled. The ROOMING and earlier Standing remain."
    if (relinquished) apply(relinquished)
    else redraw()
  }
  function contemplate(state,words) {
    const next=authorAtCob(state,geometry,words,theatre)
    if (next===state) return null
    const prospective=bindMaterial(state,next,geometry,origin)
    const term=currentTerm(prospective)
    const turn=termTurn(prospective,prospective.held.pocket,term.ordinaryTurn)
    const material=ordinaryNinthMaterial(prospective,geometry,origin,registered,turn)
    return material ? {state:prospective,material} : null
  }
  function carried() {
    return confirmed && confirmedNinth ? {...confirmedNinth,fieldside:{...confirmed,receivingPocketing:confirmedNinth.pocket}} : null
  }
  $("ninth-carry-fieldside").onclick=()=>{
    const transfer=carried()
    if (!transfer || prepared) return
    const url=URL.createObjectURL(new Blob([JSON.stringify(transfer)],{type:"application/json"}))
    const link=document.createElement("a")
    link.href=url
    link.download="ninth-fieldside-term.json"
    link.click()
    setTimeout(()=>URL.revokeObjectURL(url),0)
  }
  form.onsubmit=event=>{
    event.preventDefault()
    if (prepared || !custody() || !eligibleCobEdit(read())) return
    const state=read()
    const terms=retained(state)
    const earlier=terms.find(term=>term.id===antecedentId) ?? terms.at(-1)
    confirmed=confirmObservation(registered,draft,roomOf(state),state.view.pocket,earlier)
    confirmedNinth=confirmed ? contemplate(state,confirmed.words)?.material ?? null : null
    earlierId=null
    notice=confirmed ? "" : "Appoint a region, name the Thing and furnish HERE HERE."
    redraw()
  }
  $("eighth-step").onclick=()=>{
    const state=read()
    let prospective=state
    if (!custody() || state.computing.operation) return
    if (!prepared) {
      if (!confirmed || confirmed.room!==roomOf(state) || confirmed.pocket!==state.view.pocket || !eligibleCobEdit(state)) return
      const proposed=contemplate(state,confirmed.words)
      if (!proposed || JSON.stringify(proposed.material)!==JSON.stringify(confirmedNinth)) {
        notice="The signed Road cannot reserve this exact TERM in the current TURN. The authored prospect remains."
        redraw()
        return
      }
      const term=currentTerm(proposed.state)
      prospective=updateTerm(proposed.state,{...term,ninth:proposed.material,
        fieldside:{...confirmed,term:term.id,material:term.material,authoredRevision:term.revision,
          receivingPocketing:proposed.state.held.pocket}})
    }
    const held=currentTerm(prospective)
    if (!held?.fieldside || (prepared && held.id!==prepared) || held.revision!==held.fieldside.authoredRevision) return
    const next=sealOrdinaryTerm(prospective,geometry,origin,reason=>{notice=reason})
    if (prospective===next) redraw()
    else {
      prepared=held.id
      apply(next)
    }
  }
  $("eighth-new").onclick=()=>{reset();redraw()}
  $("eighth-rereference").onclick=()=>{
    const earlier=model(read())?.settled
    if (!earlier) return
    const {name,hereHere,held,variation,region,words}=earlier.fieldside
    reset()
    antecedentId=earlier.id
    draft={selected:true,selection:region.address,name,hereHere,held,variation,words}
    for (const [id,value] of [["eighth-name",name],["eighth-here",hereHere],["eighth-words",words],
      ["eighth-frame",held],["eighth-variation",String(variation)]]) $(id).value=value
    redraw()
  }
  history.onchange=()=>{earlierId=history.value || null;redraw()}

  function model(state) {
    if (!registered || !panel.open || state.embodied.phase!=="table") return null
    const terms=retained(state)
    const settled=terms.find(term=>term.id===(earlierId ?? prepared))
    const retainedReading=settled ? tunnelingReadings(settled.secured.placement,settled,
      state.grounding[settled.secured.placement.pocketing],state.embodied.nozzle) : null
    const configuration=settled?.fieldside ?? (draft.selected ? eighthParticular(registered,draft) : null)
    const disposition=settled ? settled.fieldside : confirmed
    const material=settled?.ninth ?? currentTerm(state)?.ninth ?? confirmedNinth ??
      (draft.selected ? contemplate(state,draft.words.trim() || draft.name.trim())?.material ?? null : null)
    return {registered,configuration,selected:draft.selected,inspect:inspection.open,settled,retainedReading,disposition,
      region:draft.selection,commonOnward,sliceIndex,material,ninthInspect:conjoint.open,
      ninth:conjoint.open ? ninthGeometry(geometry,origin,theatre,{slide:Number(platform.value),inherited:registered}) : null}
  }
  function paint(state,visible) {
    panel.hidden=!visible
    if (!visible || !panel.open || !registered) return
    const terms=retained(state), key=terms.map(term=>term.id).join()
    if (key!==sequenceKey) {
      sequenceKey=key
      history.replaceChildren(new Option("Current Fashioning",""),
        ...terms.map(term=>new Option(term.fieldside.name+" · TERM "+term.number,term.id)))
    }
    const entry=model(state)
    const settled=entry.settled
    const running=Boolean(state.computing.operation)
    history.value=earlierId ?? settled?.id ?? ""
    $("eighth-history-label").hidden=!terms.length
    fields.hidden=!entry.selected || Boolean(settled)
    $("eighth-select").hidden=entry.selected || Boolean(settled)
    const selected=draft.selection.join(",")
    const region=$("eighth-region")
    region.querySelector("[data-pointed]")?.remove()
    if (![...region.options].some(option=>option.value===selected)) {
      const choice=new Option("Pointed "+draft.selection.map(n=>n.toFixed(2)).join(", "),selected)
      choice.dataset.pointed=""
      region.append(choice)
    }
    region.value=selected
    for (const child of fields.querySelectorAll("input,textarea,select,button"))
      child.disabled=Boolean(prepared) || !state.aboard
    $("eighth-step").hidden=(!confirmed && !prepared) || Boolean(settled)
    $("eighth-step").disabled=running || !state.aboard || !custody()
    $("ninth-carry-fieldside").hidden=!carried() || Boolean(prepared)
    $("eighth-new").hidden=!settled
    $("eighth-rereference").hidden=!settled
    $("eighth-cancel").disabled=running || !state.aboard
    $("eighth-confirm").disabled=Boolean(prepared) || !state.aboard || !custody()
    $("eighth-common-onward").setAttribute("aria-pressed",String(commonOnward))
    const slices=entry.configuration?.slices ?? []
    $("eighth-slice").max=String(Math.max(0,slices.length-1))
    $("eighth-slice").disabled=!slices.length
    $("eighth-slice").value=String(sliceIndex)
    const disposition=settled ? "FIVE · scoped PRETEND RE-REGARDING" :
      prepared && running ? "COB Traversaling · qualified PRETEND RE-STEP" :
        confirmed ? "TWO · confirmed STAGING FOR STANDING" : null
    const appointment=settled?.fieldside ?? confirmed
    $("eighth-reading").textContent=notice || (disposition && appointment ?
      disposition+" · "+appointment.name+" · HERE HERE "+appointment.hereHere : entry.selected ? "Point to a region or choose its signed address." : "")
    const currentSlice=slices[settled ? slices.length-1-sliceIndex : sliceIndex]
    $("eighth-inspection-reading").textContent=entry.configuration ?
      "TWO · Projectioning Cross. THREE · working SEAM. FOUR · HERE Square. Held "+entry.configuration.held+
      ". COMMON ONWARD · TOWARD the Gallery Door."+
      (currentSlice ? " Bellows Camera · "+currentSlice.angle+"° source slice. " : "") : "Point to the Thing first."
    paintNinth(entry)
    $("eighth-data").textContent=JSON.stringify({room:roomOf(state),pocket:state.view.pocket,origins:registered.origins,
      thing:registered.thing,frames:registered.frames,floors:registered.floors,commonOnward:registered.commonOnward,
      bellows:registered.bellows,bellowsCamera:registered.bellowsCamera,particular:entry.configuration,confirmed,settled,reading:entry.retainedReading,
      commonOnwardActive:commonOnward,sliceIndex,
      held:state.held,turns:state.theatre.turns,footings:state.framework.footings,
      localSuccessions:state.embodied.localSuccessions ?? [],acquisition:state.computing.last?.actualAcquisitionDelta ?? 0,
      ninth:entry.material,conjoint:entry.ninth,transfer:prepared ? null : carried()})
  }
  function paintNinth({material,ninth,settled}) {
    const measure=n=>n.toFixed(3)+" extents"
    $("ninth-geometry-reading").textContent=ninth ? "TWO Cross · THREE Table · FOUR Crossing. " +
      "Platform slide " + measure(ninth.platform.slide.amount) + ". " + ninth.handoff.disposition + ". " +
      "Airiness variance −.5 / 0 / +.5. Native Seat Pan refusal −.15." : ""
    $("ninth-road").textContent=material ? measure(material.road.length)+" available on signed B for this TURN. " +
      (settled ? measure(material.accounts.road.occupied)+" retained in the developed Road comparison." :
        measure(material.accounts.road.occupied)+" in the developed prospective Road comparison.") : "Appoint material to the selected region."
    $("ninth-authored").textContent=material ? material.text+" · revision "+material.revision+" · projected "+
      measure(material.placement.projected)+" · developed "+measure(material.placement.developed) : ""
    $("ninth-stringing").textContent=material ? "The COB · THIS ONE NEVER-ENDING BOBBINING STRINGING THING · physical issue and gather unmeasured." : ""
    $("ninth-chaining").textContent=material ? material.accounts.chaining.reservations.length+" signed reservations · "+material.accounts.chaining.disposition : ""
    $("ninth-zeroeth").textContent=material ? "FROM WITHIN THIS OUR CURRENT LOCAL MOMENT · the same ROOMING"+
      (settled ? " · exact earlier TERM available reciprocally." : " · prospective TERM in its current TURN.") : ""
  }
  return {paint,model,selectedThing}
}
