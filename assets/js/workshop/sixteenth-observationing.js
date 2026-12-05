import {composeSixteenthGeometry} from "../../../docs/architecture/inspectioning/one-working-machine/sixteenth-geometry.mjs"

const SVG = "http://www.w3.org/2000/svg"
const HOME = "originating-pittoning"
const RAIL = {
  "originating-pittoning": ["traversaling-cup", "here-square"],
  "traversaling-cup": ["resting-knee-foot"],
  "resting-knee-foot": ["rounding-footing"],
  "here-square": ["needle-purchase", "gallery-reciprocal"],
  "needle-purchase": ["rounding-footing"],
  "rounding-footing": ["crossing"],
  "crossing": ["pedal-valve", "gallery-reciprocal"],
  "pedal-valve": ["gallery-reciprocal"],
}
const PHASES = {
  rest: "AT REST",
  ankle: "Ankle Purchase · PRETEND",
  walking: "Walking posture · PRETEND",
  exercised: "Exercised posture · PRETEND",
}
const STAND = {
  [HOME]:"originating", "traversaling-cup":"cup", "resting-knee-foot":"knee",
  "here-square":"here", "needle-purchase":"needle", "rounding-footing":"footing",
  crossing:"crossing", "pedal-valve":"pedal", "gallery-reciprocal":"gallery",
}
const REPOSITORY = "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/"
const SOURCE_ROOT = "docs/architecture/inspectioning/one-working-machine/"

function graphic(tag, attrs, content) {
  const node = document.createElementNS(SVG, tag)
  for (const [key,value] of Object.entries(attrs)) node.setAttribute(key,value)
  if (content) node.textContent = content
  return node
}

function liveData(id, property) {
  const value = document.getElementById(id)?.dataset[property]
  return value ? JSON.parse(value) : {}
}

function address(station) {
  return JSON.stringify(station.point)
}

function law(id, elected) {
  return (RAIL[id] || []).includes(elected) || (RAIL[elected] || []).includes(id)
}

function sourceHref(record, revision) {
  const supplied = typeof record.source === "string"
    ? record.source.split(/[; ·]/)[0]
    : record.source?.path
  if (!supplied) return null
  if (/^https:\/\//.test(supplied)) return supplied
  const [raw, fragment] = supplied.split("#")
  if (!/^[a-zA-Z0-9_/.-]+\.[a-z]+$/.test(raw)) return null
  const path = raw.includes("/") ? raw : SOURCE_ROOT + raw
  const ref = record.source?.revision || revision
  return ref && REPOSITORY + ref + "/" + path + (fragment ? "#" + fragment : "")
}

function projection(baseline) {
  const flatten = ([x,y,z]) => [.85*x+.54*z, -y+.23*x-.36*z]
  const registered = baseline.stations.map(station => flatten(station.point))
  const x = registered.map(point => point[0])
  const y = registered.map(point => point[1])
  const cx = (Math.min(...x)+Math.max(...x))/2
  const cy = (Math.min(...y)+Math.max(...y))/2
  const reach = Math.max(...registered.map(point => Math.hypot(point[0]-cx,point[1]-cy)), 1)
  const scale = 155 / reach
  return point => {
    const [px,py] = flatten(point)
    return [300+(px-cx)*scale, 295+(py-cy)*scale]
  }
}

function addPath(layer, record, project, className) {
  for (const path of record.paths) {
    if (path.length === 1) {
      const [cx,cy] = project(path[0])
      layer.append(graphic("circle",{
        class:className, cx,cy,r:2.7, "data-part":record.id,"data-world":JSON.stringify(path),
      }))
      continue
    }
    layer.append(graphic("polyline",{
      class:className,
      points:path.map(project).map(point => point.join(",")).join(" "),
      "data-part":record.id,
      "data-world":JSON.stringify(path),
    }))
  }
}

function thingName(station) {
  return station.name || station.id
}

export const sixteenthObservationing = {
  prepareObservationing() {
    this.observation = null
    this.observationWorking = null
  },

  openObservationing(standId) {
    if (this.rehearsal) return
    const station = Object.keys(STAND).find(id => STAND[id] === standId) || HOME
    if (this.observation) {
      this.observation.station = station
      if (this.observationWorking)
        this.useObservationingAction({fourteenthAction:"working-return"})
      this.showObservationing()
      return
    }
    const state = liveData("machine-material-state","state")
    const fountain = liveData("machine-fountain","fountainReading")
    const snapshot = this.role === "tf" ? state.standing : state.draft ?? state.standing
    // Reciprocal Regarding uses the immutable B origin; a subsequently appointed
    // FT origin belongs to the continuing Fashioning side.
    const appointment = this.role === "tf"
      ? state.standing?.grounding?.appointment ?? null
      : fountain.pittoning ?? snapshot?.grounding?.appointment ?? null
    this.observation = {
      station,
      phase:"rest",
      material:snapshot ?? null,
      held:state.standing ?? null,
      appointment,
      returnTo:{reading:this.reading,cob:this.cob.slice(),azimuth:this.azimuth,wedge:this.currentWedge},
    }
    this.showObservationing()
  },

  showObservationing() {
    this.reading = {kind:"observationing",subject:this.observation.station}
    this.paint()
    this.readback.querySelector("h2")?.focus({preventScroll:true})
  },

  returnObservationing() {
    if (!this.observation) return
    const {reading,cob,azimuth,wedge} = this.observation.returnTo
    this.observation = null
    this.reading = reading
    this.cob = cob
    this.azimuth = azimuth
    this.currentWedge = wedge
    this.paint()
    this.readback.querySelector("#sixteenth-open-observationing, #sixteenth-card-observation, h2")?.focus({preventScroll:true})
  },

  observationGeometry(phase = this.observation.phase) {
    return composeSixteenthGeometry({appointment:this.observation.appointment,phase,
      material:this.observation.material,held:this.observation.held})
  },

  sixteenthObservationModel() {
    return this.observation ? this.observationGeometry() : null
  },

  useObservationingAction(action) {
    const verb = action.fourteenthAction
    if (verb === "observation-open") {
      this.openObservationing(action.stand)
      return true
    }
    if (verb === "working-return" && this.observationWorking) {
      const priorOffice = this.observationWorking.priorOffice
      this.observationWorking = null
      this.useSixteenthAction(action)
      this.sixteenthReturn = priorOffice
      this.readback.querySelector("#sixteenth-observe-card, h2")?.focus({preventScroll:true})
      return true
    }
    if (!verb?.startsWith("observation-")) return false
    if (!this.observation || this.reading?.kind !== "observationing") return true
    if (verb === "observation-return") {
      this.returnObservationing()
      return true
    }
    if (verb === "observation-rehearse") {
      this.requestContraption("start")
      return true
    }
    if (verb === "observation-card") {
      const electedStand = this.sixteenth.byStand.get(STAND[this.observation.station])
      if (action.address !== electedStand?.address) return true
      this.observationWorking = {priorOffice:this.sixteenthReturn}
      this.sixteenthReturn = null
      if (action.office === "stand") {
        this.useSixteenthAction({fourteenthAction:"exterior-stand",stand:electedStand.id,address:electedStand.address})
      } else {
        const card = this.sixteenth.byCard.get(electedStand.card)
        this.useSixteenthAction({fourteenthAction:"working-card",card:card.id,address:card.station.address})
      }
      return true
    }
    if (verb === "observation-compare" && Object.hasOwn(PHASES, action.posture)) {
      this.observation.phase = action.posture
      this.showObservationing()
      return true
    }
    if (verb === "observation-traverse") {
      const station = this.observationGeometry().stations.find(candidate => candidate.id === action.destination)
      if (!station || !law(this.observation.station,station.id) || address(station) !== action.address) {
        this.notice.textContent = "Return to a registered antecedent or consequence of this Thing."
        return true
      }
      this.observation.station = station.id
      this.showObservationing()
    }
    return true
  },

  drawObservationing(canvas) {
    if (!this.observation || this.reading?.kind !== "observationing") return
    const model = this.observationGeometry()
    const baseline = this.observationGeometry("rest")
    const station = model.stations.find(candidate => candidate.id === this.observation.station)
    const project = projection(baseline)
    const origin = model.origin.sacral
    const layer = graphic("g",{
      id:"sixteenth-observation-aperture",
      "clip-path":"url(#fourteenth-circle)",
      "data-station":station.id,
      "data-phase":model.phase,
      "data-identity":typeof model.identity === "string" ? model.identity : JSON.stringify(model.identity),
      "data-material":this.observation.material?.term || "",
      "data-origin":JSON.stringify(origin),
      "data-appointment":this.observation.appointment?.id || "",
    })
    layer.append(graphic("circle",{cx:300,cy:300,r:219,class:"sixteenth-observation-field"}))

    for (const record of baseline.paths) {
      addPath(layer,record,project,
        record.id === station.id ? "sixteenth-baseline-path sixteenth-selected-path" : "sixteenth-reference-path")
    }
    if (station.id === HOME) {
      for (const letter of model.origin.opening.letters) {
        const [x,y] = project(letter.point)
        layer.append(graphic("text",{x:x+7,y:y+11,class:"sixteenth-opening-letter",
          "data-letter-id":letter.id},letter.letter))
      }
    }
    const active = model.paths.find(record => record.id === station.id)
    if (active && model.phase !== "rest") addPath(layer,active,project,"sixteenth-exercised-path")
    const [x,y] = project(station.point)
    const next = model.stations.filter(candidate => law(station.id,candidate.id))
    for (const target of next) {
      const [tx,ty] = project(target.point)
      layer.append(graphic("line",{x1:x,y1:y,x2:tx,y2:ty,class:"sixteenth-station-relation"}))
    }
    for (const target of next) {
      const [cx,cy] = project(target.point)
      const election = graphic("g",{
        class:"sixteenth-route-station",
        "data-fourteenth-action":"observation-traverse",
        "data-destination":target.id,
        "data-address":address(target),
        "aria-label":thingName(target),
        role:"button",tabindex:0,
      })
      election.append(graphic("circle",{cx,cy,r:13,class:"sixteenth-station-purchase"}),
        graphic("circle",{cx,cy,r:3,class:"sixteenth-station-point"}))
      layer.append(election)
    }
    layer.append(graphic("circle",{cx:x,cy:y,r:7,class:"sixteenth-station-elected"}))
    layer.append(graphic("text",{x:300,y:458,class:"sixteenth-observation-title"},PHASES[model.phase]))
    canvas.append(layer)
  },

  observationingReader(reading, children, {heading,notice,source,button,element}) {
    if (reading.kind !== "observationing") return false
    const model = this.observationGeometry()
    const station = model.stations.find(candidate => candidate.id === reading.subject)
    heading(thingName(station))
    const appointment = this.observation.appointment
    notice(appointment
      ? `Originating PITTONING ${appointment.id}. ${appointment.bearing} · ${appointment.file?.id || ""}.`
      : "Prepared originating Approach. A particular Groundward PITTONING awaits your Appointmenting.")
    const material = this.observation.material
    if (material?.term) notice(`Your words remain ${material.term} · ${material.source}.`)
    if (typeof station.standing === "string") notice(station.standing)
    if (station.id === HOME) notice("THERE-HERE ENGAGEMENTING · T–H–E through ZERO and ONE.")
    if (station.id === "resting-knee-foot" || station.id === "pedal-valve") {
      const sample = model.gauge.compared
      notice(`OSCILLATIONING AIRINESS GAUGE · Sectioning ${sample.station} · pad height ${sample.padHeight.toFixed(6)} extent · Seat Pan gap ${sample.seatPanGap.toFixed(6)} extent.`)
      if (station.id === "pedal-valve") notice("The separate native passage at station 24 retains signed margin −0.15 extent.")
    }
    const stand = this.sixteenth.byStand.get(STAND[station.id])
    const provenance = sourceHref(station,model.revision) ||
      (stand?.source && sourceHref(stand,model.revision))
    if (provenance) source(provenance,"Exact geometrical source")

    const compare = element("div",{class:"sixteenth-postures","aria-label":"Compare postures"})
    for (const [posture,name] of Object.entries(PHASES)) {
      compare.append(button("observation-compare",name,{
        id:`sixteenth-compare-${posture}`,
        "data-posture":posture,
        "aria-pressed":String(model.phase === posture),
      }))
    }
    children.push(compare)

    const nav = element("nav",{class:"sixteenth-course-relations","aria-label":"Exact antecedents and consequences"})
    for (const candidate of model.stations.filter(item => law(station.id,item.id))) {
      const relation = (RAIL[station.id] || []).includes(candidate.id) ? "TOWARD" : "FROM"
      nav.append(button("observation-traverse",`${relation} ${thingName(candidate)}`,{
        id:`sixteenth-toward-${candidate.id}`,
        "data-destination":candidate.id,
        "data-address":address(candidate),
      }))
    }
    children.push(nav)
    if (stand) {
      children.push(button("observation-card","Regard the WORKING-ABLE card",{
        id:"sixteenth-observe-card","data-office":"card","data-address":stand.address,
      }))
      children.push(button("observation-card","Regard the signed Exterior Stand",{
        id:"sixteenth-observe-stand","data-office":"stand","data-address":stand.address,
      }))
    }
    if (["rounding-footing", "crossing", "pedal-valve"].includes(station.id)) {
      children.push(button("observation-rehearse","Exercise the PRETEND RE-STEP",{id:"sixteenth-observe-rehearsal"}))
    }
    children.push(button("observation-return","Return to the retained Regard",{id:"sixteenth-observation-return"}))
    return true
  },
}
