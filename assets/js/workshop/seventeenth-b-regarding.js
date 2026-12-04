import {composeSeventeenthBAtRest} from "../../../docs/architecture/inspectioning/one-working-machine/seventeenth-b-at-rest.mjs"
import {composeSeventeenthBSupport} from "../../../docs/architecture/inspectioning/one-working-machine/seventeenth-b-support.mjs"
import {composePerspective,particularDeformation,projectSigned,views} from "../../../docs/architecture/inspectioning/one-working-machine/seventeenth-b-perspectives.mjs"
import {composeSeventeenthCRegistration} from "../../../docs/architecture/inspectioning/one-working-machine/seventeenth-c-registration.mjs"
import {composeSeventeenthCQuarter} from "../../../docs/architecture/inspectioning/one-working-machine/seventeenth-c-quarter.mjs"
import {composeSeventeenthCPassage} from "../../../docs/architecture/inspectioning/one-working-machine/seventeenth-c-passage.mjs"
import {frozenRegarding} from "./seventeenth-d-frozen.js"
import {ribbonRegarding} from "./seventeenth-e-atlas.js"

const SVG = "http://www.w3.org/2000/svg"
const reader = "seventeenth-b-regarding"
const repository = "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/"
const titles = {plan:"Plan",elevation:"Elevation",section:"Perpendicular Sectioning"}
const axisTitles = {
  lineOnly:"Mounting acquisition line",
  centerAndLine:"Sounding Cup center and mounting line",
  signedReference:"Retained signed Needle Bearing",
}
const connectedCards = {
  originating:["seated-pittoning","unit-volume"], groundward:["groundward"], seat:["seat-cup-collar-sailcloth","unit-volume"],
  cup:["seat-cup-collar-sailcloth","c-banner-cage"], collar:["seat-cup-collar-sailcloth"], cushioning:["cushioning","material-seat","c-down-under-seat"],
  "hip-placementings":["hip-reference"], "resting-knee":["knee-wedging"], "upper-leg":["knee-wedging"],
  "here-wedging":["here-square","c-three-squares"], cross:["here-here","c-three-squares"], needle:["needle-centers","issue","needle-correspondence"], glass:["glass"],
  projectioning:["issue","material-stage"], camera:["table-camera"], table:["table","reliable-points"],
  pedal:["wall-valve","c-particular-wall"], valve:["wall-valve","mixing-lockings"], mixing:["staging-over-mixing","material-throughing"], lockings:["staging-over-mixing","mixing-lockings"],
  floor:["onward-stage"], "gallery-door":["longhouse-wall","onward-stage"],
}
const planeNames = {
  cushioning:["cushion-contact","historic-cushion-top"], "hip-reference":["knee-plane"],
  "knee-wedging":["knee-plane"], "material-stage":["longhouse-wall"], glass:["glass-here-face","glass-across-face"],
  monitor:["monitor","monitor-native-here-face","monitor-native-across-face"], "here-here":["here-here","monitor"], "unit-volume":["cushion-contact","knee-plane"],
  issue:["monitor"], "table-camera":["table"], "reliable-points":["table"],
}
const discoverySubjects = {
  "world-zero-offset":["here-square","reliable-points","table-camera"],
  "hip-axis":["hip-reference","table","table-camera"],
  "stage-length":["material-stage","longhouse-wall","onward-stage"],
  "finite-table-monitor":["table","monitor","here-here"],
  "issuing-center":["issue","needle-centers"],
  "volume-support":["unit-volume","seated-pittoning","cushioning"],
}
const composedCards = {
  "retained-purchase":"seated-pittoning", "knee-scissoring":"knee-wedging",
  "table-staging":"table", "reliable-points":"reliable-points", "here-square":"here-square",
  "here-here":"here-here", "pinned-wall":"wall-valve", "intermediate-holding":"staging-over-mixing",
  "needle-obstruction":"needle-centers", "onward-bends":"onward-stage", "gallery-succession":"longhouse-wall",
}

function graphic(tag,attrs,text) {
  const node = document.createElementNS(SVG,tag)
  for (const [key,value] of Object.entries(attrs)) node.setAttribute(key,value)
  if (text) node.textContent = text
  return node
}

function profile() {
  try {
    return JSON.parse(sessionStorage.getItem("psm.17b.regarding") || "{}")
  } catch {
    return {}
  }
}

function saveProfile(data) {
  try {
    sessionStorage.setItem("psm.17b.regarding",JSON.stringify(data))
  } catch {
    // Browser storage can be disabled; the registered counterpart still opens.
  }
}

function profileKey(role,registration) {
  return role + ":" + registration.address
}

function signed(value) {
  return Number.isFinite(value) ? Number(value.toFixed(6)).toString().replace("-","−") : "unqualified"
}

function tuple(values) {
  return Array.isArray(values) ? "(" + values.map(signed).join(", ") + ")" : "unqualified"
}

function measured(value) {
  if (Array.isArray(value)) return tuple(value)
  if (value && typeof value === "object") {
    return Object.entries(value).map(([name,number])=>`${name} ${signed(number)}`).join(" · ")
  }
  return signed(value)
}

function sourceURL(record) {
  if (typeof record === "string") return /^https:\/\//.test(record) ? record : null
  if (!record?.path || !record?.revision) return null
  return repository + record.revision + "/" + record.path.replace(/^\//,"") +
    (record.fragment ? "#" + record.fragment.replace(/^#/,"") : "")
}

function counterparts(role,record) {
  const path = role === "ft" ? "/machine/tf" : "/machine"
  return path + "?" + new URLSearchParams({
    regarding:record.subject,basis:record.basis,address:record.address,
  })
}

function allSubjects(model,materialState = null,grounding = null,reference = null,includeQuarter = true) {
  const support = composeSeventeenthBSupport(model,{retainedStanding:materialState?.standing})
  const existing = [...model.subjects,...support.stations]
  if (!includeQuarter) return new Map(existing.map(subject=>[subject.id,subject]))
  const registration = composeSeventeenthCRegistration({frame:model,support})
  const passage = composeSeventeenthCPassage({materialState,grounding,reference})
  const selected = [materialState?.draft,materialState?.standing,...(materialState?.earlier ?? [])]
    .find(record=>record && record.term===passage.material?.term && record.revision===passage.material?.revision)
  const custody = selected === materialState?.draft ? materialState?.seventeenthHolding : selected?.seventeenth
  const quarter = composeSeventeenthCQuarter({material:selected,custody,appointment:reference})
  const passageSubjects = passage.stations.map(subject=>{
    if (subject.id === "material-throughing") return {...subject,course:passage.course}
    if (subject.id === "mixing-lockings") return {...subject,holding:passage.holding}
    if (subject.id === "two-pocketings") return {...subject,pocketings:passage.pocketings}
    return subject
  })
  const stations = [...registration.stations,...quarter.stations,...passageSubjects]
    .map(subject=>({...subject,quarterTurn:true}))
  return new Map([...existing,...stations].map(subject=>[subject.id,subject]))
}
function worldPaths(item) {
  return item?.paths ?? []
}

function finitePassageSteps(course) {
  return course.quarter.map((section,index)=>({
    id:`quarter-${index}`,name:`Section ${signed(section.fraction)} of the quarter`,
    from:section.sourcePoint ?? section.towardHere.point,
    paths:[section.towardHere.path,section.overAcross.path,...(section.sourcePoint ? [[section.sourcePoint]] : [])],
    section,
  }))
}

function boundsExtent(paths) {
  const points = paths.flat()
  if (!points.length) return null
  return [0,1,2].map(i => {
    const coordinate = points.map(point => point[i])
    return Math.max(...coordinate)-Math.min(...coordinate)
  })
}

function focusHome(owner,id = null) {
  const target = id && document.getElementById(id)
  const local = target && owner.readback.contains(target) ? target : owner.readback.querySelector("h2")
  local?.focus({preventScroll:true})
}

function freezePreferences(value,role) {
  const fallback = role === "tf" ? "elevation" : "plan"
  return {view:views.includes(value?.view) ? value.view : fallback,
    comparison:value?.comparison === true,detail:value?.detail === true,
    returnAxis:Object.hasOwn(axisTitles,value?.returnAxis) ? value.returnAxis : "signedReference",
    passageStep:typeof value?.passageStep === "string" ? value.passageStep : ""}
}

function ellipseProjection(perspective,referencePaths,centered) {
  const fit = (referencePaths.length ? referencePaths : perspective.registered).flat().map(perspective.signed)
  const [min,max] = [Math.min,Math.max].map(bound => [bound(...fit.map(point => point[0])),bound(...fit.map(point => point[1]))])
  const center = centered ? [0,0] : min.map((v,i)=>(v+max[i])/2)
  const extent = Math.max(.35,...fit.map(([x,y]) => Math.hypot(x-center[0],y-center[1])))
  const ratio = 171/extent
  return point => {
    const [u,v] = perspective.signed(point)
    return [300+(u-center[0])*ratio,300-(v-center[1])*ratio]
  }
}

function finiteBearing(path) {
  if (!Array.isArray(path) || path.length < 2) return null
  const from = path[0]
  const toward = path.at(-1)
  const delta = toward.map((value,index)=>value-from[index])
  const length = Math.hypot(...delta)
  return length > 0 ? {from,toward,length,direction:delta.map(value=>value/length)} : null
}

function line(layer,paths,project,attrs) {
  for (const path of paths) {
    const xy = path.map(project)
    const data = {"data-world":JSON.stringify(path),...attrs}
    if (xy.length === 1) {
      const [[cx,cy]] = xy
      layer.append(graphic("circle",{cx,cy,r:4,...data}))
    } else if (xy.length > 1) {
      layer.append(graphic("polyline",{points:xy.map(point=>point.join(",")).join(" "),...data}))
    }
  }
}

export const seventeenthBRegarding = {
  ...frozenRegarding,
  ...ribbonRegarding,
  prepareSeventeenthB() {
    this.reciprocalOrigin = null
    this.reciprocal = null
    this.reciprocalPending = false
    this.reciprocalNotice = null
    this.reciprocalBase = composeSeventeenthBAtRest()
    this.reciprocalSubjects = allSubjects(this.reciprocalBase)
    const initial = this.app.dataset.restRegarding
    if (!initial) return
    const reply = JSON.parse(initial)
    if (reply.registration) {
      this.electReciprocal(reply.registration,false)
    } else {
      this.reciprocalNotice = reply.error
      this.reading = {kind:reader,subject:null}
    }
  },

  isSeventeenthBVisible() {
    return this.reading?.kind === reader
  },

  reciprocalModels() {
    const appointment = this.reciprocal.registration.groundward ?? null
    const baseline = appointment ? composeSeventeenthBAtRest({appointment}) : this.reciprocalBase
    const active = this.reciprocal.comparison
      ? composeSeventeenthBAtRest({appointment,deformation:particularDeformation}) : baseline
    const material = this.app.querySelector("#machine-material-state")?.dataset.state
    const fountain = this.app.querySelector("#machine-fountain")?.dataset.fountainReading
    const materialState = material ? JSON.parse(material) : null
    const grounding = fountain ? JSON.parse(fountain) : null
    const {subject,reference} = this.reciprocal.registration
    const pairedPassage = this.reciprocalSubjects.get(subject)?.quarterTurn === true
    const subjects = appointment || materialState || grounding
      ? allSubjects(baseline,materialState,grounding,reference,pairedPassage) : this.reciprocalSubjects
    return {baseline,active,subjects}
  },

  electReciprocal(registration,focus = true) {
    const subject = this.reciprocalSubjects.get(registration.subject)
    if (!subject) {
      this.reciprocalNotice = "unregistered_subject"
      this.reading = {kind:reader,subject:null}
      if (focus) this.paint()
      return
    }
    if (!this.isSeventeenthBVisible()) {
      this.reciprocalOrigin = {reading:this.reading,cob:this.cob.slice(),azimuth:this.azimuth,
        wedge:this.currentWedge,initialFocus:document.activeElement?.id}
    }
    const preferences = profile()[profileKey(this.role,registration)]
    this.reciprocal = {registration,...freezePreferences(preferences,this.role)}
    this.selectFrozenFromURL(registration)
    this.selectRibbonFromURL(registration)
    this.reciprocalNotice = null
    this.reading = {kind:reader,subject:subject.id}
    if (focus) {
      this.paint()
      focusHome(this)
    }
  },

  requestReciprocal(subject,basis) {
    if (!this.reciprocalSubjects.has(subject) || this.reciprocalPending || this.rehearsal) return
    this.reciprocalPending = true
    this.pushEvent("seventeenth_b_regard",{subject,basis},reply => {
      this.reciprocalPending = false
      if (reply?.registration) this.electReciprocal(reply.registration)
      else {
        this.reciprocalNotice = reply?.error || "unavailable"
        this.notice.textContent = "The signed Regarding could not be resolved from its registered source."
        if (this.isSeventeenthBVisible()) this.refreshReader()
      }
    })
  },

  useSeventeenthBAction(action) {
    const verb = action.fourteenthAction
    if (!verb?.startsWith("seventeenth-b-")) return false
    if (verb === "seventeenth-b-open") {
      this.requestReciprocal(action.subject,action.basis || undefined)
      return true
    }
    if (!this.isSeventeenthBVisible()) return true
    if (verb === "seventeenth-b-return") {
      const retained = this.reciprocalOrigin
      this.reciprocal = null
      this.reciprocalNotice = null
      this.reciprocalOrigin = null
      this.frozenTurn = null
      this.ribbonAtlas = null
      this.closeRibbonPair()
      this.reading = retained?.reading ?? null
      if (retained) {
        this.cob = retained.cob
        this.azimuth = retained.azimuth
        this.currentWedge = retained.wedge
      }
      const url = new URL(location.href)
      if (url.searchParams.has("regarding")) {
        for (const key of ["regarding","basis","address","17d-pose","17d-specimen","17e","17e-session"]) url.searchParams.delete(key)
        history.replaceState(history.state,"",url)
      }
      this.paint()
      if (retained?.initialFocus) document.getElementById(retained.initialFocus)?.focus({preventScroll:true})
      return true
    }
    if (!this.reciprocal) return true
    if (this.useRibbonAtlas(action) || this.useFrozenTurn(action)) {
      this.paint()
      focusHome(this,action.focus)
      return true
    }
    const {registration} = this.reciprocal
    if (verb === "seventeenth-b-match") {
      const saved = profile()
      saved[profileKey(this.role,registration)] = freezePreferences(this.reciprocal,this.role)
      const peer = this.role === "ft" ? "tf" : "ft"
      const key = profileKey(peer,registration)
      saved[key] = {...freezePreferences(saved[key],peer),comparison:this.reciprocal.comparison,
        returnAxis:this.reciprocal.returnAxis,passageStep:this.reciprocal.passageStep}
      saveProfile(Object.fromEntries(Object.entries(saved).slice(-64)))
      return true
    }
    if (verb === "seventeenth-b-view" && views.includes(action.view)) {
      this.reciprocal.view = action.view
      this.chooseParticularFlat(action.view)
    }
    if (verb === "seventeenth-b-comparison")
      this.reciprocal.comparison = !this.reciprocal.comparison
    if (verb === "seventeenth-b-detail")
      this.reciprocal.detail = !this.reciprocal.detail
    if (verb === "seventeenth-b-return-axis" && Object.hasOwn(axisTitles,action.axis))
      this.reciprocal.returnAxis = action.axis
    if (verb === "seventeenth-b-passage-step")
      this.reciprocal.passageStep = action.step
    this.paint()
    focusHome(this,action.focus)
    return true
  },

  reciprocalLinks(card) {
    return (connectedCards[card] || []).filter(id => this.reciprocalSubjects.has(id))
      .map(id => ({id,name:this.reciprocalSubjects.get(id).name}))
  },

  reciprocalComposedCard(card) {
    const matched = composedCards[card]
    return matched && this.reciprocalSubjects.get(matched)
  },

  drawSeventeenthB(canvas) {
    if (!this.isSeventeenthBVisible() || !this.reciprocal) {
      this.hideParticularViewer()
      return
    }
    if (this.ribbonAtlas) return this.drawRibbonAtlas(canvas,{graphic,line,ellipseProjection})
    this.hideParticularViewer()
    if (this.frozenTurn) return this.drawFrozenTurn(canvas,{graphic,line,ellipseProjection})
    const {baseline,active,subjects} = this.reciprocalModels()
    const {view,comparison,detail,registration,returnAxis,passageStep} = this.reciprocal
    const subject = subjects.get(registration.subject)
    const step = subject.course &&
      [...subject.course.sections,...finitePassageSteps(subject.course)].find(item=>item.id===passageStep)
    const changed = active.subjects.find(item => item.id === "knee-wedging")
    const resting = baseline.subjects.find(item => item.id === "knee-wedging")
    const showDeformation = comparison && subject.id === "knee-wedging"
    const context = [...subjects.values()].filter(item => item.id !== subject.id && !item.quarterTurn)
    const registered = step?.paths.length ? step.paths : worldPaths(subject)
    const exercised = showDeformation ? worldPaths(changed) : []
    const localOrigin = step?.from ?? step?.toward ?? subject.point
    const project = composePerspective({view,role:this.role,origin:localOrigin,
      registered,exercised,context:context.flatMap(worldPaths)})
    const projectedLocality = projectSigned(localOrigin,baseline.origin.sacral,project.basis)
    const returnPaths = subject.returnBearing?.layers.flatMap(trace=>trace.paths) ?? []
    const fit = detail ? [...registered,...returnPaths] : [...registered,...returnPaths,...project.context]
    const coordinates = ellipseProjection(project,fit,detail)
    const viewGroup = graphic("g",{
      id:"seventeenth-b-aperture","clip-path":"url(#fourteenth-circle)",
      "data-reference":registration.address,"data-subject":subject.id,
      "data-basis":registration.basis,"data-groundward":registration.groundward?.id || "",
      "data-authority":registration.authority,"data-regard":this.role,"data-view":view,
      "data-origin":JSON.stringify(subject.point),"data-frame":JSON.stringify(project.basis),
      "data-section-plane":JSON.stringify(project.plane),
      "data-comparison":String(comparison),"data-registered":JSON.stringify(registration.reference?.address ?? subject.point),
      "data-projection":JSON.stringify(projectedLocality),"data-sacro":JSON.stringify(baseline.origin.sacral),
      "data-camera":JSON.stringify(baseline.optics.table.point),"data-geometry-revision":baseline.revision,
    })
    if (subject.course) {
      viewGroup.dataset.passage = step?.id ?? "whole"
      viewGroup.dataset.material = subject.course.material?.material ?? ""
      viewGroup.dataset.term = subject.course.material?.term ?? ""
      viewGroup.dataset.turn = subject.course.material?.turn ?? ""
    }
    viewGroup.append(graphic("circle",{cx:300,cy:300,r:219,class:"seventeenth-b-field"}))
    for (const other of context) {
      const cls = view === "section" ? "seventeenth-b-context section-context" : "seventeenth-b-context"
      line(viewGroup,worldPaths(other),coordinates,{class:cls,"data-part":other.id})
    }
    if (comparison && !showDeformation) {
      line(viewGroup,worldPaths(resting),coordinates,{class:"seventeenth-b-rest","data-part":"knee-wedging","data-posture":"AT REST"})
      line(viewGroup,worldPaths(changed),coordinates,{class:"seventeenth-b-exercised","data-part":"knee-wedging","data-posture":"particular"})
    }
    line(viewGroup,registered,coordinates,{
      class:view === "section" ? "seventeenth-b-rest section-context" : "seventeenth-b-rest",
      "data-part":subject.id,"data-posture":"AT REST",
    })
    line(viewGroup,exercised,coordinates,{class:"seventeenth-b-exercised","data-part":subject.id,"data-posture":"particular"})
    line(viewGroup,project.section,coordinates,{class:"seventeenth-b-section","data-part":subject.id,"data-finite-section":"AT REST"})
    line(viewGroup,project.sectionExercised,coordinates,{class:"seventeenth-b-exercised","data-part":subject.id,"data-finite-section":"particular"})
    if (subject.returnBearing) this.drawReturnBearing(viewGroup,subject.returnBearing,returnAxis,project,coordinates)
    const [cx,cy] = coordinates(localOrigin)
    viewGroup.append(graphic("circle",{cx,cy,r:5,class:"seventeenth-b-marker","data-reference-anchor":subject.id}))
    if (registration.reference?.anchor) line(viewGroup,[[registration.reference.anchor]],coordinates,{
      class:"seventeenth-b-appointed","data-part":"appointed-regarding-address",
    })
    viewGroup.append(graphic("text",{x:300,y:457,class:"seventeenth-b-caption"},titles[view]))
    canvas.append(viewGroup)
  },

  readPassage(course,active,children,{notice,source,button,element}) {
    const material = course.material
    if (material) {
      notice(`TERM ${material.term} · TURN ${material.turn} · authored revision ${material.revision}.`)
      notice(`Native Head ${tuple(material.head)} · retained Tail ${tuple(material.tail)}.`)
    } else {
      notice("Prepared passage references. Open a held or furnished TERM through its matching signed reference to regard its originating material.")
    }
    const items = [{id:"",name:"Whole passage"},...course.sections]
    const controls = element("nav",{class:"seventeenth-b-controls","aria-label":"Particular passage localities"})
    const action = item => {
      const id = `seventeenth-c-passage-${item.id || "whole"}`
      return button("seventeenth-b-passage-step",item.name,{
        id,"data-step":item.id,"data-focus":id,"aria-pressed":String(item.id===active),
      })
    }
    for (const item of items) controls.append(action(item))
    const finite = finitePassageSteps(course)
    const sections = element("details",{id:"seventeenth-c-section-stations"})
    sections.open = active.startsWith("quarter-")
    sections.append(element("summary",{},"Finite stations in the quarter-turn"))
    const choices = element("nav",{class:"seventeenth-b-controls","aria-label":"Paired finite Sections"})
    for (const item of finite) choices.append(action(item))
    sections.append(choices)
    const selected = [...course.sections,...finite].find(item=>item.id===active)
    if (selected?.section) {
      const {sourcePoint,developedAddress,towardHere,overAcross,centerSeparation,hold} = selected.section
      if (sourcePoint) notice(`Authored station ${tuple(sourcePoint)} · developed address ${signed(developedAddress)} extent.`)
      notice(`Paired center separation ${signed(centerSeparation)} extent. ${hold}`)
      for (const [name,section] of [["TOWARD HERE",towardHere],["OVER ACROSS",overAcross]]) {
        notice(`${name} · receiving center ${tuple(section.point)} · Bearing ${tuple(section.bearing)}.`)
        if (section.authoredComparison)
          notice(`Signed normal residual ${signed(section.authoredComparison.normalResidual)} · finite miss ${signed(section.authoredComparison.finiteMiss)} extent.`)
      }
    }
    if (selected && !selected.section) {
      notice(selected.condition)
      if (selected.from) notice(`Signed FROM locality ${tuple(selected.from)}.`)
      if (selected.bearing) notice(`Directed Bearing ${tuple(selected.bearing)}.`)
      if (selected.toward) notice(`Signed TOWARD locality ${tuple(selected.toward)}.`)
      const evidence = sourceURL(selected.source)
      if (evidence) source(evidence,"Exact passage source")
    }
    children.push(controls,sections)
  },

  drawReturnBearing(viewGroup,record,axis,project,coordinates) {
    const signedReference = record.axisOffers.signedReference
    const layer = graphic("g",{
      id:"seventeenth-b-return-bearing","data-axis":axis,
      "data-forward-bearing":JSON.stringify(signedReference.forward),
      "data-reciprocal-bearing":JSON.stringify(signedReference.reciprocal),
      "data-inverse-residual":signedReference.inverseResidual,
      "data-native-needle-residual":JSON.stringify(record.needle.oldResidual),
      "data-turn":record.lineage?.turn ?? "",
      "data-term":record.lineage?.term ?? "",
    })
    const traces = record.layers ?? []
    for (const trace of traces) {
      if (trace.axis && trace.axis !== axis) continue
      if (trace.id === "reciprocal-candidate" && axis === "lineOnly") continue
      const attrs = {class:`seventeenth-b-return-trace ${trace.kind}`,"data-return-part":trace.id}
      for (const path of trace.paths) {
        const bearing = finiteBearing(path)
        const data = bearing ? {
          "data-finite-length":bearing.length,
          "data-world-bearing":JSON.stringify(bearing.direction),
          "data-regarded-bearing":JSON.stringify(projectSigned(bearing.direction,[0,0,0],project.basis)),
        } : {}
        line(layer,[path],coordinates,{...attrs,...data})
      }
    }
    viewGroup.append(layer)
  },

  readReturnBearing(record,axis,children,{notice,source,button,element}) {
    notice("The Collar retains the centered Needle and its Purchase angle. The Sail Cloth affords a separately tested reciprocal Bearing TOWARD the next TURN.")
    notice(record.standing)
    if (record.lineage) {
      const {turn,term,turnAddress,predecessor} = record.lineage
      notice(`Retained material ${term} · TURN ${turnAddress ?? turn}${predecessor ? " · predecessor " + predecessor : ""}.`)
      const purchase = record.collar.retainedPose.explicitPurchaseAngle
      if (Number.isFinite(purchase)) notice(`Exact signed Collar Purchase for this TURN ${signed(purchase)}°.`)
      else notice("The retained TURN carries no signed Collar Purchase angle. The observed glyph and historical Purchase remain distinct comparisons.")
    }
    const {rear,issuing,issuingDistance} = record.centers
    notice(`Rear Sounding Cup center ${tuple(rear)} · monitor issuing center ${tuple(issuing)} · separation ${signed(issuingDistance)} extents.`)
    notice(`The native finite shaft misses the lower rear Sounding Cup center by ${signed(record.needle.incidences.rearCenter.finiteDistance)} extents. The inherited signed Needle residual ${measured(record.needle.oldResidual)} and TWO-plane issuing miss ${measured(record.needle.twoPlaneMiss)} retain their original references.`)
    if (record.rail) {
      const {from,toward,direction,length} = record.rail
      notice(`Sail Cloth acquisition line ${tuple(from)} → ${tuple(toward)} · direction ${tuple(direction)} · ${signed(length)} extent.`)
      const url = sourceURL(record.rail.source)
      if (url) source(url,"Exact Sail Cloth mounting source")
      const acquisitions = sourceURL({...record.rail.source,
        path:"docs/architecture/inspectioning/convergence/witness.json",fragment:"L79",
      })
      if (acquisitions) source(acquisitions,"Exact ordered Sail Cloth acquisitions")
    }
    const options = element("nav",{class:"seventeenth-b-controls","aria-label":"Finite return-bearing witnesses"})
    for (const [id,name] of Object.entries(axisTitles)) {
      const offer = record.axisOffers?.[id]
      if (!offer) continue
      const buttonId = `seventeenth-b-axis-${id}`
      options.append(button("seventeenth-b-return-axis",name,{id:buttonId,
        "data-axis":id,"data-focus":buttonId,"aria-pressed":String(id===axis),
      }))
      if (id !== axis) continue
      if (offer.standing) notice(offer.standing)
      if (id === "lineOnly" && offer.rollAlternatives?.length) {
        notice(`The same finite line admits different Needle directions ${offer.rollAlternatives.map(tuple).join(" and ")}.`)
      }
      if (id === "centerAndLine") {
        const direction = offer.candidateNeedle?.direction ?? offer.candidateNeedle
        notice(`The center and mounting line give a candidate direction ${measured(direction)} · upper mark sign ${signed(offer.upperCheck)}. A fitted return remains YELLOW.`)
      }
      if (id === "signedReference") {
        notice(`In the retained frame ${tuple(offer.forward)} · in the reciprocal frame ${tuple(offer.reciprocal)} · inverse residual ${signed(offer.inverseResidual)} extent.`)
        const glyph = record.collar.glyph
        notice(`Retained Collar glyph · A ${tuple(glyph.localA)} · reciprocal B ${tuple(glyph.localB)} · angular separation from the Needle ${signed(glyph.angleToNeedle)}°.`)
        notice(`The Collar glyph returns with direction residual ${signed(glyph.directionInverseResidual)} and endpoint residual ${signed(glyph.pointInverseResidual)} extent.`)
        notice(`Historical authored Purchase ${signed(record.collar.comparison.historicalSignedPurchase)}° in its original signed chart. Actual finite Collar-to-Needle mounting remains YELLOW.`)
      }
    }
    if (options.childElementCount) children.push(options)
  },

  seventeenthBReader(reading,children,{heading,notice,source,button,element}) {
    if (reading.kind !== reader) return false
    const control = (verb,title,attrs) => button("seventeenth-b-"+verb,title,attrs)
    if (this.reciprocal && this.ribbonAtlas) {
      this.readRibbonAtlas(children,{heading,notice,source,button,element},counterparts(this.role,this.reciprocal.registration))
      return true
    }
    if (this.reciprocal && this.frozenTurn) {
      this.readFrozenTurn(children,{heading,notice,source,button,element},counterparts(this.role,this.reciprocal.registration))
      return true
    }
    if (this.reciprocalNotice) notice("The exact signed Regarding address is unavailable or does not match its constituent source.")
    if (this.reciprocal) {
      const {baseline,active,subjects} = this.reciprocalModels()
      const {view,comparison,detail,registration,returnAxis,passageStep} = this.reciprocal
      const subject = subjects.get(registration.subject)
      heading(subject.name)
      notice(`View ${this.role === "ft" ? "A" : "B"} · ${registration.address}`)
      notice(`Native signed locality ${tuple(subject.point)} · ${subject.standing || "registered source"}.`)
      for (const {name,value,unit} of subject.measurements ?? []) {
        notice(`${name} · ${measured(value)}${unit ? " " + unit : ""}.`)
      }
      if (subject.returnBearing)
        this.readReturnBearing(subject.returnBearing,returnAxis,children,{notice,source,button,element})
      if (subject.course) this.readPassage(subject.course,passageStep,children,{notice,source,button,element})
      if (subject.id === "material-throughing") {
        if (this.ribbonRefusal) notice(this.ribbonRefusal)
        children.push(control("ribbon-open","Open the RAIL LINE ribbon Atlas",{id:"seventeenth-e-open","data-focus":"seventeenth-e-card-0"}))
        children.push(control("frozen-open","Regard the frozen TURN",{id:"seventeenth-d-open","data-focus":"seventeenth-d-rest"}))
      }
      if (subject.holding?.originalBearing) {
        const {rooming,pocketing,anchor,bearing} = subject.holding.originalBearing
        notice(`Held FROM ${rooming} TOWARD ${pocketing} · signed anchor ${tuple(anchor)}${typeof bearing === "string" ? ` · ${bearing}` : ""}.`)
      }
      if (subject.pocketings?.length) {
        const elected = element("nav",{class:"seventeenth-b-controls","aria-label":"Exact particular Pocketing addresses"})
        subject.pocketings.forEach(({reference,phase},index)=>elected.append(control("open",`Regard ${phase} Pocketing address`,{
          id:`seventeenth-c-pocketing-${index+1}`,"data-subject":subject.id,
          "data-basis":reference.id,"aria-pressed":String(reference.id===registration.basis),
        })))
        children.push(elected)
      }
      if (registration.groundward) notice(`Groundward origin ${registration.groundward.id}.`)
      else notice("Prepared AT REST source. A particular Human Groundward PITTONING has its own Standing.")
      if (registration.reference) {
        notice(`Retained reference ${registration.reference.id} · ${registration.reference.segmentation} · signed address ${tuple(registration.reference.address)}.`)
      }
      if (registration.bearing) notice(`Directed Bearing ${Array.isArray(registration.bearing) ? tuple(registration.bearing) : registration.bearing}.`)
      const cite = (record,label) => {
        const url = sourceURL(record)
        if (url) source(url,label)
      }
      cite(subject.source,"Exact constituent source")
      cite(registration.source,"Exact registered source")
      const ids = planeNames[subject.id] ?? [subject.id]
      const planes = baseline.planes.filter(plane => ids.includes(plane.id))
      for (const plane of planes) {
        notice(`Plane ${plane.id} · normal ${tuple(plane.normal)} · origin ${tuple(plane.origin)} · extent ${tuple(plane.extent)}.`)
      }
      if (!planes.length) {
        notice(`Signed World bounding extent ${tuple(boundsExtent(worldPaths(subject)))}.`)
      }
      const {basis} = composePerspective({view,role:this.role,origin:subject.point,registered:worldPaths(subject)})
      notice(`Displayed signed locality from the seated PITTONING ${tuple(projectSigned(subject.point,baseline.origin.sacral,basis))}.`)
      for (const item of baseline.discovery) {
        if (discoverySubjects[item.id]?.includes(subject.id)) {
          notice(`${item.finding} · residual ${measured(item.residual)}. ${item.remaining}`)
        }
      }
      if (comparison) {
        const comparison = active.comparisons.particular
        notice(`Prospective scissoring retains the originating PITTONING and reliable geometry. Knee midpoint ${tuple(comparison.still)} → ${tuple(comparison.moved)}.`)
      }
      const nav = element("nav",{class:"seventeenth-b-controls","aria-label":"Independent perspectives"})
      for (const option of views) nav.append(control("view",titles[option],{
        id:`seventeenth-b-${option}`,"data-view":option,
        "data-focus":`seventeenth-b-${option}`,"aria-pressed":String(view===option),
      }))
      nav.append(control("detail","Center on this Thing",{
        id:"seventeenth-b-detail","data-focus":"seventeenth-b-detail","aria-pressed":String(detail),
      }))
      nav.append(control("comparison","Compare a particular scissoring",{
        id:"seventeenth-b-deformation","data-focus":"seventeenth-b-deformation","aria-pressed":String(comparison),
      }))
      nav.append(element("a",{
        id:"seventeenth-b-match",href:counterparts(this.role,registration),
        "data-fourteenth-action":"seventeenth-b-match",
      },`Regard this exact Thing in View ${this.role === "ft" ? "B" : "A"}`))
      children.push(nav)
      const list = element("details",{id:"seventeenth-b-other-subjects"})
      list.append(element("summary",{},"Other registered Things"))
      const links = element("nav",{class:"seventeenth-b-controls","aria-label":"Registered Things"})
      for (const item of subjects.values()) {
        if (item.quarterTurn !== subject.quarterTurn) continue
        links.append(control("open",item.name,{
          id:`seventeenth-b-subject-${item.id}`,"data-subject":item.id,"data-basis":registration.basis,
        }))
      }
      list.append(links)
      children.push(list)
      children.push(control("open",subject.quarterTurn ? "Common AT REST registration" : "Quarter-turn and material THROUGHING",{
        id:"seventeenth-c-related","data-subject":subject.quarterTurn ? "seated-pittoning" : "material-throughing",
        "data-basis":registration.basis,
      }))
    }
    children.push(control("return","Return to the retained Regard",{id:"seventeenth-b-return"}))
    return true
  },
}
