import {navigate,reading} from "./computation.mjs"
import {depart,enter} from "./inhabit.mjs"
import {bindEmbodiedGestures} from "./embodied-interaction.mjs"
import {authorAtCob, beginOrdinaryStringing, currentMaterial, eligibleCobEdit, sealOrdinaryTerm, stageLocalFooting, termTurn,
  inauguralAct, nearCourse, openEmbodied, remeasure, restandNeighbor, turnDoors} from "./embodied-use.mjs"
import {nextLocalFootingSource, ordinaryReferences, retainedOrdinaryTerms, stagingSource} from "./sixth-ordinary.mjs"
import {r59Stands,tunnelingReadings,upOnePair} from "./sixth-geometry.mjs"
import {tabSource} from "./embodied-geometry.mjs"
import {installLanterning} from "./seventh-lanterning.mjs"
import {installObservationaryNetting} from "./eighth-netting.mjs"

const $=id=>document.getElementById(id)
const steps={
  closed:["YOUR VERY OWN SITUATIONING DOLLHOUSE THEATRE FROM HERE","Pull the tab to stand open the Toy Box FROM HERE."],
  exterior:["FROM NINE · Exterior Regarding","PUFF TOWARD the Theatre"],
  "theatre-puffed":["Ribbon FOR Tunneling","RE-STEP through the SEAM"],
  interior:["Gallery Door","PUFF TOWARD this Door"],
  "door-puffed":["The ROOMING approaches","RE-STEP · Groundward FROM"],
  grounded:["Standing FROM Groundward","POOF THROUGH the COB"],
  "pocket-poofed":["Pocketing approaches","RE-STEP to the Table"],
  table:["RE-Surfacing Table","Take up the Quilling Stitching Needle"],
}

export function connectEmbodied({drawing,geometry,theatre,origin,view,project,read,apply,draw,orbit,register,seeBall,activeScene,completeInspection,initialFull,acceptDirectEdit,openPrepared,registeredAssembly,custodyStatus}) {
  const aperture=$("diorama"), controls=$("embodied-controls")
  const proof=$("embodied-proof"), surface=$("embodied-surface")
  aperture.append(controls,$("embodied-disclosure"),$("embodied-regard-buttons"),$("embodied-thing"),$("continuing-material"),
    $("seventh-regarding"),$("seventh-embodiment"),$("eighth-netting"))
  const lanterning=installLanterning({node:$("seventh-lanterning"),read,apply})
  drawing.setAttribute("role","group")
  aperture.after($("embodied-apron"))
  $("embodied-proof").append($("human-way"))
  surface.append($("human-work"))
  $("embodied-apron").after($("human-inspection-tools"))
  const terms=$("retained-term")
  let retainedKey=""
  let compact=false, regarded=null, showMouths=false, footingNotice=""
  let seventhSubject=null, eighthReciprocal=false, glassReciprocal=false, prospectiveGlass=false
  let bodyRegistration=null, previousOrdinaryOrbit=null
  function repaintRegarding() { draw();paint() }
  $("seventh-regarding").ontoggle=()=>{
    if (!$("seventh-regarding").open) {
      seventhSubject=null
      eighthReciprocal=glassReciprocal=prospectiveGlass=false
    }
    repaintRegarding()
  }
  $("seventh-letter").ontoggle=repaintRegarding
  $("seventh-embodiment").ontoggle=async()=>{
    if (!$("seventh-embodiment").open) {
      if (previousOrdinaryOrbit) orbit.restore(previousOrdinaryOrbit)
      previousOrdinaryOrbit=null
      repaintRegarding()
      return
    }
    if (!bodyRegistration) {
      try {
        const module=await import("./seventh-embodiment.mjs")
        bodyRegistration={inspect:module.seventhEmbodiment,source:await module.loadSeventhEmbodiment()}
      } catch (error) {
        $("seventh-embodiment-reading").textContent=error.message
        return
      }
    }
    if ($("seventh-embodiment").open && !previousOrdinaryOrbit) {
      previousOrdinaryOrbit=orbit.snapshot()
      orbit.reset()
    }
    repaintRegarding()
  }
  for (const part of ["hip","head","aperture"]) $("seventh-embodiment-"+part).onchange=repaintRegarding
  $("seventh-eighth-reciprocal").onclick=()=>{eighthReciprocal=!eighthReciprocal;repaintRegarding()}
  $("seventh-glass-reciprocal").onclick=()=>{glassReciprocal=!glassReciprocal;repaintRegarding()}
  $("seventh-glass-prospective").onclick=()=>{prospectiveGlass=!prospectiveGlass;repaintRegarding()}
  function seventhPresentation(state,material) {
    if (state.embodied.phase!=="table" || !bodyRegistration || !$("seventh-embodiment").open) return null
    const target=state.grounding[state.view.pocket]
    const retained=retainedOrdinaryTerms(state,target?.room)
    const retainedTerm=retained.find(term=>term.id===regarded) ?? (material.term?.secured ? material.term : null) ?? retained.at(-1)
    return bodyRegistration.inspect(geometry,origin,bodyRegistration.source,{
      hip:Number($("seventh-embodiment-hip").value),head:Number($("seventh-embodiment-head").value),
      apertureTurn:Number($("seventh-embodiment-aperture").value),term:material.term ?? retainedTerm,retainedTerm,projection:material.projection,
    })
  }
  $("retained-term").onchange=()=>{
    const state=read()
    if (state.embodied.localSuccessions?.length || state.held) {
      regarded=terms.value || null
      selectedThing=null
      draw()
      paint()
      return
    }
    const next=navigate(state,geometry,terms.value)
    if (next!==state) {selectedThing=null;apply(next)}
  }
  $("assembly-comparison").ontoggle=()=>{
    if (!$("assembly-comparison").open) {$("assembly-family").value="";draw();paint()}
  }
  $("assembly-family").onchange=()=>{
    $("assembly-sample").value=0
    draw()
    paint()
  }
  $("assembly-sample").oninput=()=>{draw();paint()}
  $("human-inspection-tools").classList.add("embodied-inspection")
  $("embodied-left-ground").append($("theatre-groundward"))
  $("embodied-left-ground").append($("human-well-actions"))
  $("embodied-other-route").href=location.pathname + (read().embodied.premise ? "" : "?at-rest")
  $("embodied-other-route").textContent=read().embodied.premise ? "Inaugural Toy Box" : "Regard expressly PRETEND AT REST"
  let full=initialFull, held=null, neighbor=null, notice="", keyPull=false, displacement=[0,0,0], labelMotion=0
  aperture.dataset.full=String(full)
  let frameTime=null, approach=1, withdrawnTerm=null, selectedThing=null
  const authorInput=$("embodied-author")
  const ownCustody=()=>!custodyStatus()?.enabled || custodyStatus().covered
  const observationary=installObservationaryNetting({geometry,theatre,origin,read,apply,redraw:repaintRegarding,custody:ownCustody})
  function author(event) {
    if (event.isComposing || !ownCustody()) return
    regarded=null
    footingNotice=""
    if (acceptDirectEdit((state,world,text)=>authorAtCob(state,world,text,theatre),authorInput.value)) authorInput.value=""
  }
  authorInput.oninput=author
  authorInput.oncompositionend=author
  function inspectThing(target) {
    selectedThing=target
    $("embodied-thing-reading").textContent=target.readback
    draw()
    paint()
  }
  const disclosureOpen=term=>Boolean(term && withdrawnTerm!==term.id)
  function setDisclosure(open,{focus=true}={}) {
    const state=read()
    const term=currentMaterial(state,geometry,origin).term
    if (!term || full || activeScene()!=="ball" || state.embodied.phase!=="table") return
    withdrawnTerm=open ? null : term.id
    draw()
    paint()
    if (focus) $(open && !$("mobile-editor").hidden ? "mobile-text" : open ? "embodied-dismiss" : "embodied-reopen").focus({preventScroll:true})
  }
  const take=()=>{
    if (read().computing.operation || read().embodied.phase!=="table" || !ownCustody()) return
    regarded=null
    footingNotice=""
    $("mobile-cob").click()
    $("mobile-text").focus({preventScroll:true})
  }
  function step() {
    const state=read()
    const {phase}=state.embodied
    if (phase==="table") {take();return}
    if (phase==="closed") {
      const p=tabSource.purchase.length
      if (!keyPull) {
        keyPull=true
        notice="Press Down to draw, then Enter to release."
        draw()
        paint()
      } else if (displacement[1]<0) {
        resolve("pull",{start:[0,-p,0],end:[0,-p+displacement[1],0],raw:[0,0],method:"keyboard"})
      }
      return
    }
    const commands={exterior:"puff-theatre","theatre-puffed":"step-within",interior:"puff-door","door-puffed":"step-groundward",
      grounded:"poof-pocket","pocket-poofed":"step-table"}
    const next=inauguralAct(state,geometry,theatre,origin,commands[phase])
    if (next===state) { notice="This WEDGING has no current qualified opening."; paint();return }
    notice=""
    selectedThing=null
    const animated=["door-puffed","pocket-poofed","theatre-puffed"].includes(next.embodied.phase) &&
      !matchMedia("(prefers-reduced-motion: reduce)").matches
    approach=animated?0:1
    if (frameTime!==null) cancelAnimationFrame(frameTime)
    apply(next)
    orbit.reset()
    if (animated) {
      const began=performance.now()
      function frame(now) {
        approach=Math.min(1,(now-began)/430)
        draw()
        frameTime=approach<1 ? requestAnimationFrame(frame) : null
      }
      frameTime=requestAnimationFrame(frame)
    }
  }
  function turn(offset) {
    notice=""
    orbit.reset()
    apply(turnDoors(read(),offset,theatre.gallery.length))
  }
  function chooseNeighbor() {
    const state=read()
    const next=neighbor ? restandNeighbor(state,geometry,neighbor) : state
    notice=next===state ? "The addressed WEDGING needs an available adjacent Pocketing and no pending Operationing." :
      "COB RE-STANDS toward the appointed neighboring WEDGING."
    held=neighbor=null
    if (next!==state) apply(next)
    else {draw();paint()}
  }
  function hit(target,compare=false) {
    if (!target) return
    if (target.action==="step") step()
    else if (target.action==="consoling") setDisclosure(true)
    else if (target.action==="author") authorInput.focus({preventScroll:true})
    else if (target.seventh) {
      seventhSubject=target.seventh
      eighthReciprocal=false
      glassReciprocal=false
      repaintRegarding()
    }
    else if (target.netting) observationary.selectedThing(target.netting)
    else if (target.readback) inspectThing(target)
    else if (target.neighbor) {neighbor=target.neighbor;paint()}
    else if (target.registration && full) {
      if ($("human-inspection-tools").hidden) {
        $("human-inspection-tools").hidden=false
      }
      register.choose(target.registration,compare)
    }
  }
  function resolve(intent,data) {
    const phase=read().embodied.phase
    if (full && completeInspection.active()) {completeInspection.interaction(intent,data);return}
    if (intent==="pull") {
      const next=openEmbodied(read(),origin,data)
      keyPull=false
      displacement=[0,0,0]
      notice=next===read() ? "Draw the square tab DOWN from its circular purchase." : ""
      apply(next)
    } else if (intent==="pull-preview") {displacement=data.displacement;draw()}
    else if (intent==="pick") hit(data.target,data.compare)
    else if (intent==="hold") {
      if (data.target.neighbor && (read().held || read().computing.operation)) {
        held=neighbor=null
        notice="Finish the held TERM or Traversaling before RE-STANDING."
        paint()
        return
      }
      held=data.target
      neighbor=held.neighbor ?? null
      notice=neighbor ? "Retained WEDGING purchase · sweep to RE-STAND." : "Purchase retained."
      draw()
      paint()
    } else if (intent==="sweep") {
      if (data.target.neighbor) chooseNeighbor()
      else if (data.target.floor) {labelMotion+=data.displacement[0]*.25;draw();paint()}
      else if (data.target.action==="step") step()
      held=null
    } else if (intent==="cancel") {
      held=neighbor=null
      displacement=[0,0,0]
      keyPull=false
      notice=""
      draw()
      paint()
    } else if (intent==="orbit" && phase!=="closed") {
      orbit.orbit(data.dx,data.dy,data.pan)
    } else if (intent==="zoom" && phase!=="closed") orbit.scaleBy(data.factor)
    else if (intent==="key-target") {
      if (data.key==="pull") step()
      else {
        const target=view()?.targets.find(item=>item.id===data.key)
        if (data.hold && target?.press) {
          resolve("hold",{target})
          if (neighbor) $("embodied-neighbor").focus({preventScroll:true})
        }
        else hit(target)
      }
    } else if (intent==="key") {
      if (data.key==="Escape") {
        if (!$("embodied-surface").hidden) setDisclosure(false,{focus:false})
        else resolve("cancel",{})
      }
      else if (phase==="closed" && keyPull && data.key==="ArrowDown") {
        displacement=[0,-.2,0]
        draw()
      } else if (held?.floor && data.shift && ["ArrowLeft","ArrowRight"].includes(data.key)) {
        labelMotion+=data.key==="ArrowRight"?18:-18
        draw()
      }
      else if (phase!=="closed" && data.key==="Home") orbit.reset()
      else if (phase!=="closed" && ["+","=","-"].includes(data.key)) orbit.scaleBy(data.key==="-" ? 1/1.18 : 1.18,true)
      else if (phase!=="closed" && data.key.startsWith("Arrow")) {
        const moves={ArrowLeft:[-20,0],ArrowRight:[20,0],
          ArrowUp:[0,20],ArrowDown:[0,-20]}
        orbit.orbit(...moves[data.key],data.shift)
      }
    }
  }
  bindEmbodiedGestures(drawing,{view,project,resolve})
  bindDisclosureButton("embodied-next",step)
  $("embodied-next").onkeydown=event=>{
    if (read().embodied.phase==="closed" && event.key==="ArrowDown") {
      event.preventDefault()
      resolve("key",{key:"ArrowDown"})
    }
    if (event.key==="Escape") resolve("cancel",{})
  }
  $("embodied-left").onclick=()=>turn(-1)
  $("embodied-right").onclick=()=>turn(1)
  $("embodied-neighbor").onclick=chooseNeighbor
  $("embodied-remeasure").onclick=()=>apply(remeasure(read(),$("embodied-particular").valueAsNumber))
  $("embodied-medium").onclick=()=>apply(remeasure(read(),origin.medium.measure,origin.medium.id))
  $("embodied-through").onclick=()=>apply(nearCourse(read(),geometry,"well"))
  $("embodied-over").onclick=()=>apply(nearCourse(read(),geometry,"here"))
  const detailClick=$("human-geometry").onclick
  $("human-geometry").onclick=()=>{
    if (read().embodied.phase==="closed") return
    full=!full
    aperture.dataset.full=String(full)
    if (!full && completeInspection.active()) completeInspection.setActive(false)
    held=neighbor=null
    notice=""
    if (activeScene()!=="ball") seeBall()
    detailClick()
    $("human-inspection-tools").hidden=!full
    orbit.reset()
    draw()
    paint()
  }
  $("complete-open").onclick=()=>{
    if (!full) return
    completeInspection.setActive(!completeInspection.active())
    draw()
    paint()
  }
  function bindDisclosureButton(id,activate) {
    const button=$(id)
    let touch=null
    button.onclick=event=>{
      if (event.pointerType!=="touch") activate()
    }
    button.onpointerdown=event=>{
      if (event.pointerType==="touch") touch={id:event.pointerId,x:event.clientX,y:event.clientY}
    }
    button.onpointercancel=()=>{touch=null}
    button.onpointerup=event=>{
      if (touch?.id!==event.pointerId) return
      const {x,y}=touch
      touch=null
      if (Math.hypot(event.clientX-x,event.clientY-y)<8) activate()
    }
  }
  bindDisclosureButton("embodied-dismiss",()=>setDisclosure(false))
  bindDisclosureButton("embodied-reopen",()=>setDisclosure(true))
  bindDisclosureButton("embodied-return",()=>{orbit.reset();drawing.focus({preventScroll:true})})
  bindDisclosureButton("embodied-approach",()=>orbit.scaleBy(.83))
  bindDisclosureButton("embodied-withdraw-regard",()=>orbit.scaleBy(1/.83))
  bindDisclosureButton("embodied-thing-close",()=>{selectedThing=null;draw();paint();drawing.focus({preventScroll:true})})
  surface.onkeydown=event=>{
    if (event.key!=="Escape") return
    event.preventDefault()
    setDisclosure(false)
  }
  bindDisclosureButton("qualify-local-footing",()=>{
    const prior=read(), next=stageLocalFooting(prior,geometry)
    footingNotice=next===prior ? "This exact TERM has no available qualified local Footing." : ""
    if (next===prior) paint()
    else apply(next)
  })
  bindDisclosureButton("seal-particular-term",()=>{
    if (!ownCustody()) {
      footingNotice="RE-BUCKLE to your own Tuple Ship before securing."
      paint()
      return
    }
    const prior=read(), next=sealOrdinaryTerm(prior,geometry,origin)
    footingNotice=next===prior ? "PRETEND securing refused. The exact held TERM and prior Standing continue." : ""
    if (next===prior) paint()
    else apply(next)
  })
  bindDisclosureButton("depart-standing",()=>{
    const state=read()
    apply(state.aboard ? depart(state) : enter(state))
  })
  bindDisclosureButton("material-return",()=>{
    const state=read()
    if (regarded) {
      regarded=null
      draw()
      paint()
      return
    }
    const latest=state.towardStanding[state.view.pocket]?.terms.findLast(term=>term.secured)
    if (latest) apply(navigate(state,geometry,latest.id))
  })
  bindDisclosureButton("refashion-material",()=>{
    const state=read(), next=beginOrdinaryStringing(state,geometry,theatre,terms.value)
    if (next===state) return
    regarded=null
    footingNotice=""
    openPrepared(next)
  })
  bindDisclosureButton("ordinary-mouths",()=>{
    showMouths=!showMouths
    $("ordinary-mouths").setAttribute("aria-pressed",String(showMouths))
    $("ordinary-mouths").textContent=showMouths ? "Regard through Tunnel" : "Show Tunnel mouths"
    draw()
    paint()
  })
  bindDisclosureButton("referencing-size",()=>{
    compact=!compact
    aperture.dataset.display=compact ? "compact" : "spacious"
    $("referencing-size").setAttribute("aria-pressed",String(compact))
    $("referencing-size").textContent=compact ? "Spacious display" : "Compact display"
    draw()
    paint()
  })
  proof.ontoggle=paint
  function paint() {
    const state=read()
    const {phase,viewing,labor,premise}=state.embodied
    const table=phase==="table", interior=phase==="interior"
    const auxiliary=activeScene()!=="ball"
    const active=steps[phase]
    aperture.dataset.embodied=phase
    aperture.dataset.opened="true"
    aperture.dataset.full=String(full)
    $("human-heading").hidden=false
    $("human-geometry").disabled=phase==="closed"
    $("human-geometry").textContent=full ? "Return to working Regard" : "Inspect Things"
    $("theatre-opening").hidden=$("theatre-world-actions").hidden=$("human-face-controls").hidden=true
    controls.hidden=auxiliary
    $("embodied-apron").hidden=false
    $("embodied-regard-buttons").hidden=auxiliary || full || phase==="closed"
    $("embodied-thing").hidden=auxiliary || full || phase==="closed" || !selectedThing
    $("embodied-locality").textContent=interior ? "FLOORING ZERO · Gallery Door "+(viewing+1) : active[0]
    $("embodied-notice").textContent=notice || (phase==="closed" ? "Draw DOWN · keyboard Enter, Down, Enter" :
      table && state.embodied.arrivals && !state.held ? "COB quietly Globular · material Standing retained" : premise ?? "")
    $("embodied-next").textContent=active[1]
    $("embodied-next").hidden=full || table && !state.computing.operation && Boolean(state.held)
    $("embodied-next").disabled=table && (Boolean(state.computing.operation) || !ownCustody()) || interior && viewing!==0
    $("embodied-left").hidden=$("embodied-right").hidden=!interior || full
    $("embodied-neighbor").hidden=!neighbor || full
    $("embodied-seat").hidden=!labor
    $("embodied-measure").textContent=labor ? labor.measure.profile+" · "+labor.measure.value.toFixed(6)+" PRETEND extents" : ""
    $("embodied-ground").hidden=!["grounded","pocket-poofed","table"].includes(phase)
    $("human-well-actions").hidden=state.appliance.relation!=="FROM-STANDING"
    if (!table) $("mobile-draw").disabled=true
    const neighborSurface=neighbor && view()?.targets.find(target=>target.neighbor===neighbor)
    if (neighborSurface) {
      const p=project(neighborSurface.face.center,view().camera,600)
      $("embodied-neighbor").style.setProperty("--neighbor-x",Math.max(5,Math.min(61,p.x/6))+"%")
      $("embodied-neighbor").style.setProperty("--neighbor-y",Math.max(20,Math.min(74,p.y/6))+"%")
    }
    const ready=$("harbor-green").dataset.ready==="true"
    const executive=$("embodied-executive")
    executive.hidden=!ready || full || !table
    if (!executive.hidden) executive.append($("harbor-green"),$("harbor-step"))
    proof.hidden=!table
    $("human-way").hidden=!table || !proof.open
    $("human-inspection-tools").hidden=!full
    completeInspection.paint(full && !auxiliary)
    const material=currentMaterial(state,geometry,origin)
    const heldTerm=material.term?.id===state.held?.term
    const disclosure=$("embodied-disclosure")
    const direct=Boolean(!auxiliary && !full && ownCustody() && eligibleCobEdit(state))
    disclosure.hidden=auxiliary || full || !table || (!material.term && !direct)
    $("embodied-held-lane").hidden=disclosure.hidden || !material.term
    surface.hidden=disclosure.hidden || !disclosureOpen(material.term)
    $("embodied-author-label").hidden=!direct
    $("embodied-reopen").hidden=!surface.hidden || !material.term
    $("embodied-reopen").setAttribute("aria-expanded",String(!surface.hidden))
    const purchase=view()?.consoling
    alignPurchase(purchase)
    surface.dataset.origin=purchase?.id ?? "AI:cob"
    surface.dataset.term=material.term?.id ?? ""
    surface.dataset.material=material.term?.material ?? ""
    surface.dataset.revision=material.term?.revision ?? ""
    $("embodied-flat").hidden=heldTerm && !$("mobile-editor").hidden
    $("embodied-flat").textContent=material.term?.text || material.term?.source?.title || ""
    $("embodied-flat").dataset.material=material.term?.material ?? ""
    $("embodied-flat").dataset.revision=material.term?.revision ?? ""
    $("embodied-voice").textContent=heldTerm ? "INTO · WITHIN · FROM the registered COB. JANUSITE connections shown in PRETEND. What shall this Stringing stand TOWARD?" :
      "Retained material. JANUSITE connections shown in PRETEND."
    paintContinuity(state,material,table && !full && !auxiliary)
    observationary.paint(state,table && !full && !auxiliary)
    $("seventh-embodiment").hidden=auxiliary || full || !table
    const embodied=view()?.embodiment
    $("seventh-embodiment-data").textContent=embodied ? JSON.stringify(embodied) : ""
    if (embodied) {
      const {pointing,bodilyReach,material}=embodied.reach
      const extent=value=>Number.isFinite(value) ? value.toFixed(3) : "YELLOW"
      $("seventh-embodiment-reading").textContent="HERE-side Pointing "+extent(pointing.extent)+
        " · archived shoulder to held Needle "+extent(bodilyReach.heldNeedle?.shoulder_distance)+
        (material ? " · appointed material "+extent(material.placedExtent)+
          " · developed "+extent(material.developed)+" · projected chord "+extent(material.projectedChord) : "")+
        " · occupied fitting YELLOW."
    }
    $("seventh-regarding").hidden=auxiliary || full || !table
    const encounter=view()?.encounter
    const glass=view()?.glass
    $("seventh-regarding-data").textContent=JSON.stringify({encounter:encounter ?? null,glass:glass ?? null})
    $("seventh-regarding-guide").hidden=Boolean(encounter)
    $("seventh-eighth-reading").textContent=encounter ?
      encounter.relation+" · "+encounter.ordered.find(office=>office.startsWith("EIGHTH"))+
      " · COB OUT-Reading-Menting · "+encounter.subject.name+" · "+encounter.subject.office : ""
    $("seventh-eighth-reciprocal").hidden=!encounter
    $("seventh-glass").hidden=!glass
    $("seventh-glass-reading").textContent=glass ?
      "Regard "+glass.subject.name+" THROUGH "+glass.reference.name+" · "+glass.reference.section+
      (glass.prospective ? " · PRETEND "+glass.prospective.name+" offset" : "")+" · loaded fit YELLOW" : ""
    $("seventh-glass-prospective").setAttribute("aria-pressed",String(Boolean(glass?.prospective)))
    $("seventh-letter").hidden=auxiliary || full || !table
    const letter=view()?.letter
    $("seventh-letter-data").textContent=letter ? JSON.stringify(letter) : ""
    $("seventh-letter-reading").textContent=letter ? (letter.authored ?
      letter.authored.roles.standing+" · "+letter.authored.letter+" · "+letter.authored.id+" · "+letter.authored.source+
        " · Quilling → CUBICAL Letter Cage → COB Pointing → Doll’s Toes → Collar purchase and Sail Cloth" :
      "Native R · "+letter.native.id+" · lead and trailing Toe addresses, upper carriage without Stitching. Type R to inspect your particular tracing.") : ""
    const assembly=$("assembly-family").value
    $("assembly-comparison").hidden=phase==="closed" || full || auxiliary
    $("assembly-sample-label").hidden=!["seam","cloth"].includes(assembly)
    $("assembly-sample").max=assembly==="seam" ? "18" : "6"
    $("assembly-data").hidden=!assembly
    $("assembly-data").textContent=assembly ? JSON.stringify(registeredAssembly()[assembly],null,2) : ""
    $("embodied-readback").textContent=JSON.stringify({...state.embodied, material,
      local:state.view, scope:"PRETEND · no actual receipts or acquisition"},null,2)
  }
  function paintContinuity(state,material,visible) {
    $("continuing-material").hidden=!visible
    lanterning.paint(state,visible)
    const {target}=reading(state,geometry)
    const references=ordinaryReferences(state,geometry,target)
    const retained=retainedOrdinaryTerms(state,target?.room)
    const localSuccessions=(state.embodied.localSuccessions ?? []).filter(item=>item.rooming.id===target?.room)
    const qualification=state.embodied.localFootingQualification
    const held=material.term?.id===state.held?.term ? material.term : null
    const qualified=Boolean(held && qualification?.term===held.id && qualification.revision===held.revision)
    const turn=termTurn(state,target?.key,held?.ordinaryTurn)?.id ?? null
    const currentRead=material.projection?.chart ? tunnelingReadings(material.projection,material.term,target,material.nozzle,turn) : null
    const key=retained.map(({id})=>id).join()
    if (key!==retainedKey) {
      retainedKey=key
      terms.replaceChildren(new Option("Select retained material",""),
        ...retained.map(term=>new Option("TERM "+term.number+" · "+term.text,term.id)))
    }
    const selection=retained.find(term=>term.id===(regarded ?? state.view.term))
    terms.value=selection?.id ?? ""
    terms.disabled=!state.aboard || Boolean(state.computing.operation)
    $("retained-term-label").hidden=!retained.length
    $("material-return").hidden=!regarded && (retained.length<2 || !terms.value || terms.value===retained.at(-1)?.id)
    $("material-return").textContent=state.held ? "Return to current Fashioning" : "Return to latest TERM"
    $("refashion-material").hidden=!selection || Boolean(held)
    $("refashion-material").disabled=!state.aboard || !ownCustody() || Boolean(state.computing.operation)
    const standing=selection ?? retained.at(-1)
    const five=standing ? tunnelingReadings(standing.secured.placement,standing,state.grounding[standing.secured.placement.pocketing],material.nozzle) : null
    const gallerySource=references ? stagingSource(geometry,theatre.gallery[state.embodied.viewing]) : null
    $("ordinary-offices").hidden=!gallerySource
    $("ordinary-staging-source").textContent=gallerySource ?
      gallerySource.office+" · Gallery Door "+theatre.gallery[state.embodied.viewing].ordinal : ""
    $("ordinary-two").hidden=!held || !currentRead
    $("ordinary-two").textContent=held ? "TWO · STAGING FOR STANDING · "+held.text : ""
    $("ordinary-five").hidden=!five
    $("ordinary-five").textContent=standing ? "FIVE · STANDING FOR STAGING · "+standing.text : ""
    $("ordinary-local-footings").hidden=!references
    $("ordinary-local-standing").textContent=references ?
      references.rooming.id+" · retained floor "+references.rooming.floor.origin[1]+" · "+
      localSuccessions.length+" qualified local Footings · FOR "+state.framework.registers.capacity : ""
    $("depart-standing").textContent=state.aboard ? "Leave the Machine" : "Return to the Machine"
    $("seal-particular-term").hidden=!visible || material.term?.id!==state.held?.term || !material.term?.text?.trim()
    $("seal-particular-term").disabled=!state.aboard || Boolean(state.computing.operation)
    $("qualify-local-footing").hidden=$("seal-particular-term").hidden || !nextLocalFootingSource(state,geometry) ||
      localSuccessions.some(item=>item.pocket===target?.key)
    $("qualify-local-footing").disabled=$("seal-particular-term").disabled || qualified
    $("qualify-local-footing").textContent=qualified ? "Local Footing qualified · PRETEND" : "Qualify local Footing"
    const operation=state.computing.operation
    const last=state.computing.last
    $("term-securing-status").textContent=!state.aboard ? "The Machine stands as left." :
      operation?.ordinarySeal ? "COB · PRETEND taking and securing "+operation.station+" / "+(operation.path.length-1) :
      footingNotice || (qualified ? "Exact local Footing qualified FOR this PRETEND RE-STEP." :
        last?.ordinarySeal || last?.native ? state.computing.notice : "")
    const projection=material.projection
    $("reservation-detail").hidden=!projection
    const contentKey=projection ? projection.term+"/"+projection.revision : ""
    if ($("reservation-reading").dataset.key!==contentKey) {
      $("reservation-reading").dataset.key=contentKey
      $("reservation-reading").textContent=projection ?
        "Head · ZERO  |  interim Tail · ONE  |  "+projection.spaces.length+" reserved graphemes" : ""
      $("reservation-letters").replaceChildren(...(projection?.spaces ?? []).map(slot=>{
        const item=document.createElement("li")
        item.textContent=JSON.stringify(slot.character)+" · Toes "+slot.leadingToe.q.toFixed(3)+" → "+slot.trailingToe.q.toFixed(3)
        return item
      }))
    }
    $("continuity-data").textContent=JSON.stringify({aboard:state.aboard,held:state.held,turn,
      frame:state.framework.frameIndex,history:state.framework.history.length,footings:state.framework.footings,
      road:target?.road,groundward:target?.room,towardFolder:target?.room ? target.room+"/toward-standing" : null,
      pocketFile:target?.key ? target.key+"/file-file" : null,view:state.view,projection,bodily:material.embodied,retained,
      references, localSuccessions, qualifiedLocalFooting:qualified ? qualification : null, cob:state.cob,
      historicalTurns:state.theatre.turns,
      regarded, TWO:held ? currentRead : null, FIVE:five, heldMaterial:held, refashioning:held?.refashioning ?? null,
      materialOffices:{forStaging:gallerySource,
        forStanding:held && currentRead ? {term:held.id,revision:held.revision,pocketing:currentRead.pocketing} : null,
        standingForStaging:standing ? {term:standing.id,revision:standing.revision,pocketing:five.pocketing} : null},
      worldStands:references ? r59Stands(geometry) : null,
      nextUpstanding:references ? {...upOnePair(geometry), localFooting:localSuccessions.at(-1)?.id ?? null} : null})
  }
  function alignPurchase(purchase) {
    const disclosure=$("embodied-disclosure")
    disclosure.style.setProperty("--purchase-x",((purchase?.edge ?? 300)/6)+"%")
    disclosure.dataset.origin=purchase?.id ?? ""
    disclosure.dataset.visiblePurchase=String(Boolean(purchase))
  }
  return {paint,alignPurchase,presentation:()=>({full,held,displacement,labelMotion,neighbor,approach,disclosureOpen,selectedThing,regarded,showMouths,
    assembly:$("assembly-family").value,sample:$("assembly-sample").valueAsNumber,canAuthor:ownCustody(),
    netting:observationary.model(read()),
    seventh:{enabled:$("seventh-regarding").open,subject:seventhSubject,eighthReciprocal,glassReciprocal,prospectiveGlass,
      letter:$("seventh-letter").open,embodiment:seventhPresentation(read(),currentMaterial(read(),geometry,origin))}}),resolve}
}
