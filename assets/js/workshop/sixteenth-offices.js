import {assembleSixteenthOffices} from "../../../docs/architecture/inspectioning/one-working-machine/sixteenth-offices.mjs"
import {composeFifteenthContraption} from "../../../docs/architecture/inspectioning/one-working-machine/fifteenth-contraption.mjs"
import {composeSixteenthGeometry} from "../../../docs/architecture/inspectioning/one-working-machine/sixteenth-geometry.mjs"

const apertureCenter = 300
const repose = Object.freeze({phase:"rest"})
const phaseMap = {rest:"rest", pivot:"pivoting", crossing:"crossing", "down-under":"under", upstanding:"upstanding"}
const readers = ["working-cards","working-card","working-accounts","exterior-stand"]
const repository = "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/"

function graphic(name, attrs, text) {
  const node = document.createElementNS("http://www.w3.org/2000/svg", name)
  for (const [key,value] of Object.entries(attrs)) node.setAttribute(key,value)
  if (text) node.textContent = text
  return node
}

function sourceUrl(reference) {
  const path = reference?.path ?? reference?.file
  if (!path || !/^[a-f0-9]{40}$/.test(reference?.revision ?? "")) return null
  const fragment = reference.fragment ? "#" + reference.fragment.replace(/^#/,"") : ""
  return repository + reference.revision + "/" + path.replace(/^\//,"") + fragment
}

function projection([ax,ay,az], angle, scale) {
  const cosine = Math.cos(angle)
  const sine = Math.sin(angle)
  return ([worldX,worldY,worldZ]) => {
    const [x,y,z] = [worldX-ax,worldY-ay,worldZ-az]
    return [apertureCenter+(x*cosine-z*sine)*scale, apertureCenter-(y*.8+(z*cosine+x*sine)*.48)*scale]
  }
}

function stroke(path, project, className, attrs = {}) {
  const coordinates = path.map(project)
  const common = {class:className,"data-world-path":JSON.stringify(path),...attrs}
  if (coordinates.length === 1) {
    const [[cx,cy]] = coordinates
    return graphic("circle",{...common,cx,cy,r:4})
  }
  return graphic("polyline",{...common,points:coordinates.map(([x,y]) => `${x.toFixed(3)},${y.toFixed(3)}`).join(" ")})
}

const decimal = value => (Math.round(value*10000)/10000).toString().replace("-","−")
const signed = value => `(${value.map(decimal).join(", ")})`

function outline(face) { return [...face.corners, face.corners[0]] }

function shownPhase(model) {
  if (model.phase === "rest") return "AT REST"
  return model.phase === "exercised" ? "Exercised appointed contact" : "Qualified PRETEND posture"
}

export const sixteenthOffices = {
  prepareSixteenth() {
    this.sixteenthRest = composeSixteenthGeometry(repose)
    this.sixteenthContraptionRest = composeFifteenthContraption()
    this.sixteenth = assembleSixteenthOffices(this.snapshot.things, {
      contraption:this.sixteenthContraptionRest, originating:this.sixteenthRest,
    })
    this.sixteenthReturn = null
    this.sixteenthMobile = 0
    this.sixteenthFrozen = true
    this.sixteenthPicks = []
  },

  sixteenthIsVisible() {
    return readers.includes(this.reading?.kind)
  },

  releaseSixteenthAt([x,y]) {
    if (this.reading?.kind !== "working-cards") return false
    const pick = this.sixteenthPicks.find(candidate => candidate.node.isPointInFill(new DOMPoint(x,y)))
    if (!pick) return false
    return this.useSixteenthAction({
      fourteenthAction:"exterior-stand", stand:pick.stand.id, address:pick.stand.address,
    })
  },

  rememberSixteenth() {
    if (this.sixteenthReturn) return
    this.sixteenthReturn = {
      reading:this.reading, cob:this.cob.slice(), azimuth:this.azimuth, wedge:this.currentWedge,
    }
    this.sixteenthMobile = 0
    this.sixteenthFrozen = true
  },

  useSixteenthAction(action) {
    switch (action.fourteenthAction) {
      case "working-cards":
        this.rememberSixteenth()
        if (this.reading?.kind !== "working-cards") this.reader("working-cards")
        return true
      case "working-accounts":
        this.rememberSixteenth()
        if (this.reading?.kind !== "working-accounts") this.reader("working-accounts")
        return true
      case "working-card": {
        const result = this.sixteenth.read({card:action.card,address:action.address})
        if (!result.ok) {
          this.notice.textContent = "The elected card requires its own RAIL LINE address."
          return true
        }
        this.rememberSixteenth()
        if (this.reading?.kind !== "working-card" || this.reading.subject !== action.card)
          this.reader("working-card",action.card)
        return true
      }
      case "exterior-stand": {
        const stand = this.sixteenth.byStand.get(action.stand)
        if (stand?.address !== action.address) {
          this.notice.textContent = "The Exterior Stand requires its own signed address."
          return true
        }
        this.rememberSixteenth()
        this.sixteenthMobile = 0
        if (this.reading?.kind !== "exterior-stand" || this.reading.subject !== stand.id)
          this.reader("exterior-stand",stand.id)
        return true
      }
      case "exterior-reciprocal": {
        if (this.reading?.kind !== "exterior-stand") return true
        const from = this.sixteenth.byStand.get(this.reading.subject)
        const result = this.sixteenth.navigate(from.id,action.stand,action.direction,from.origin)
        if (result.ok) {
          this.sixteenthMobile = 0
          this.reader("exterior-stand",result.stand.id)
        } else {
          this.notice.textContent = result.reason
        }
        return true
      }
      case "exterior-turn":
        this.sixteenthMobile += action.bearing === "left" ? -Math.PI/12 : Math.PI/12
        this.draw()
        this.refreshReader()
        this.readback.querySelector(`[data-fourteenth-action="exterior-turn"][data-bearing="${action.bearing}"]`)?.focus({preventScroll:true})
        return true
      case "working-overlay":
        this.sixteenthFrozen = !this.sixteenthFrozen
        this.draw()
        this.refreshReader()
        this.readback.querySelector("#sixteenth-working-overlay")?.focus({preventScroll:true})
        return true
      case "working-return": {
        const retained = this.sixteenthReturn
        if (!retained) return true
        this.reading = retained.reading
        this.cob = retained.cob.slice()
        this.azimuth = retained.azimuth
        this.currentWedge = retained.wedge
        this.sixteenthReturn = null
        this.paint()
        this.readback.querySelector("#sixteenth-open-working-cards, h2")?.focus({preventScroll:true})
        return true
      }
      default: return false
    }
  },

  currentSixteenthOffice(card) {
    const active = this.rehearsal
    const model = this.sixteenthObservationModel?.() ?? this.sixteenthRest
    const contraption = active?.phase ? composeFifteenthContraption({
      phase:phaseMap[active.phase], material:{...this.rehearsalMaterial,id:active.material,source:active.origin},
      gaugeAddress:this.gaugeAddress,
    }) : this.sixteenthContraptionRest
    const readback = this.sixteenth.read({
      card:card.id, address:card.station.address,
      posture:model.phase !== "rest" ? model.phase : active?.phase ?? "rest",
      contraption, originating:model,
    })
    const state = document.getElementById("machine-material-state")?.dataset.state
    const visible = state ? JSON.parse(state) : {}
    const retained = this.role === "tf" ? visible.standing : visible.draft ?? visible.standing
    const material = this.observation?.material ?? this.rehearsalMaterial ?? retained
    return {...readback,material,appointment:model.origin.appointment?.id ?? null}
  },

  drawSixteenthOffice(canvas) {
    const reading = this.reading
    this.sixteenthPicks = []
    if (!this.sixteenthIsVisible() || reading.kind === "working-accounts") return
    const presentation = graphic("g", {id:"sixteenth-office-geometry",class:"sixteenth-office-geometry"})
    canvas.append(presentation)
    if (reading.kind === "working-cards") {
      const center = [4.5,1.63,-2.5]
      const project = projection(center,-Math.PI/8,43)
      for (const stand of this.sixteenth.stands) {
        const [cx,cy] = project(stand.geometry.outer.center)
        const pick = graphic("g",{
          role:"button", tabindex:"0", class:"sixteenth-stand-pick", "aria-label":stand.title,
          "data-fourteenth-action":"exterior-stand", "data-stand":stand.id, "data-address":stand.address,
          "data-origin":JSON.stringify(stand.origin),
        })
        pick.append(graphic("title",{},stand.title))
        const hit = graphic("circle",{cx,cy,r:12,class:"sixteenth-stand-hit"})
        pick.append(hit)
        pick.append(graphic("circle",{cx,cy,r:5,class:"sixteenth-stand-dot"}))
        presentation.append(pick)
        this.sixteenthPicks.push({stand,node:hit})
      }
      return
    }
    const stand = reading.kind === "exterior-stand" ? this.sixteenth.byStand.get(reading.subject) : null
    const card = this.sixteenth.byCard.get(stand?.card ?? reading.subject)
    if (!card) return
    const result = this.currentSixteenthOffice(card)
    presentation.setAttribute("data-world-origin",JSON.stringify(result.origin))
    presentation.setAttribute("data-card",card.id)
    presentation.setAttribute("data-address",card.station.address)
    presentation.setAttribute("data-posture",result.posture)
    presentation.setAttribute("data-material",result.material?.term ?? "")
    presentation.setAttribute("data-appointment",result.appointment ?? "")
    if (stand) {
      presentation.setAttribute("data-exterior-address",stand.address)
      const {inner,outer,bearing} = stand.geometry
      const [dx,,dz] = bearing
      const project = projection([4.5,1.63,-2.5],Math.atan2(dx,dz)+this.sixteenthMobile,43)
      presentation.append(stroke([stand.origin,stand.geometry.section,inner.center,outer.center],project,"sixteenth-exterior-string"))
      presentation.append(stroke(outline(inner),project,"sixteenth-exterior-inner",{id:"sixteenth-exterior-inner"}))
      presentation.append(stroke(outline(outer),project,"sixteenth-exterior-outer",{id:"sixteenth-exterior-outer"}))
      presentation.append(stroke([card.origin],project,"sixteenth-constituent"))
      const [x,y] = project(outer.center)
      presentation.append(graphic("text",{x,y:y-14,class:"sixteenth-stand-inscription"},card.label))
      return
    }
    const reach = Math.max(1.15, ...[...result.current,...card.atRest].flat().map(point =>
      Math.hypot(...point.map((value,index) => value-card.origin[index]))))
    const project = projection(card.origin,-Math.PI/7+this.sixteenthMobile,162/reach)
    if (this.sixteenthFrozen && result.posture !== "rest") {
      for (const path of card.atRest) presentation.append(stroke(path,project,"sixteenth-frozen"))
    }
    for (const path of result.current) presentation.append(stroke(path,project,"sixteenth-constituent"))
    presentation.append(stroke([card.origin],project,"sixteenth-exterior-origin"))
  },

  sixteenthReader(reading, children, {heading,notice,source,button,element}) {
    if (!readers.includes(reading.kind)) return false
    const openCard = card => button("working-card",card.label,{
      "data-card":card.id,"data-address":card.station.address,
    })
    const openStand = stand => button("exterior-stand",stand.title,{
      "data-stand":stand.id,"data-address":stand.address,
    })
    const cite = (reference, label) => {
      const link = sourceUrl(reference)
      if (link) source(link,label)
    }
    const bearings = () => {
      children.push(button("exterior-turn","Regard from the left",{"data-bearing":"left"}))
      children.push(button("exterior-turn","Regard from the right",{"data-bearing":"right"}))
    }
    if (reading.kind === "working-cards") {
      heading("WORKING-ABLE Cards and Exterior Stands")
      notice("Elect a signed Exterior Stand in the aperture, or open a card at its RAIL LINE address.")
      const picks = element("div",{class:"sixteenth-card-picks",id:"sixteenth-core-cards"})
      for (const stand of this.sixteenth.stands) picks.append(openStand(stand))
      children.push(picks)
      const rest = element("details",{id:"sixteenth-other-cards"})
      rest.append(element("summary",{},"Find a particular Thing AT REST"))
      const list = element("div",{class:"sixteenth-card-picks"})
      for (const card of this.sixteenth.cards) list.append(openCard(card))
      rest.append(list)
      children.push(rest)
      children.push(button("working-accounts","Inspect Toy Box office custody",{id:"sixteenth-working-accounting"}))
    } else if (reading.kind === "working-accounts") {
      heading("Toy Box office custody")
      const furnished = this.sixteenth.accounts.length-this.sixteenth.sourceOnly.length
      const {stationCount,localizedOffices,sourceOnly,coreCount} = this.sixteenth.predecessor
      notice(`${this.sixteenth.accounts.length} inherited office identities. The Fifteenth furnished ${stationCount} signed Stationings across ${localizedOffices} offices, with ${coreCount} core Stationings and ${sourceOnly} offices in source custody. ${furnished} offices have local cards in this comparison. ${this.sixteenth.sourceOnly.length} await a local carrier.`)
      const report = element("ul",{id:"sixteenth-office-account-list",class:"sixteenth-office-account-list"})
      for (const account of this.sixteenth.accounts) {
        const office = this.sixteenth.offices.find(item => item.id === account.id)
        const row = element("li",{"data-office":account.id,"data-standing":account.carrier ? "carrier" : "source-only"})
        row.append(element("strong",{},office.canonicalInscriptioning ?? office.whatFor ?? office.id))
        row.append(element("p",{},account.carrier ? "Locally furnished FOR Regarding." : "Historical source custody. Local carrier remains YELLOW."))
        const link = sourceUrl(account.source)
        if (link) row.append(element("a",{href:link,target:"_blank",rel:"noopener"},"Exact inherited source"))
        for (const id of account.workingCards) row.append(openCard(this.sixteenth.byCard.get(id)))
        report.append(row)
      }
      children.push(report)
      children.push(button("working-cards","Return to the card addresses"))
    } else if (reading.kind === "exterior-stand") {
      const stand = this.sixteenth.byStand.get(reading.subject)
      if (!stand) return false
      const card = this.sixteenth.byCard.get(stand.card)
      heading(stand.title)
      notice(stand.line)
      notice(`${stand.address} · Outer local center ${signed(stand.geometry.outer.center)} · signed normal ${signed(stand.geometry.normal)}.`)
      notice(`Inner SIX center ${signed(stand.geometry.inner.center)} · RAIL LINE ${stand.station}.`)
      if (stand.tuple) notice(stand.tuple)
      if (stand.inscription.wedge) notice(stand.inscription.wedge)
      notice(stand.inscription.passage)
      notice(`Rail comparison sample ${stand.railEvidence.sample} · ${signed(stand.railEvidence.point)}.`)
      children.push(openCard(card))
      children.push(button("observation-open","Observe the Walking Contraption from this Stand",{
        id:"sixteenth-stand-observation","data-stand":stand.id,
      }))
      for (const [adjacent,direction,label] of [
        [stand.previous,this.sixteenth.directional.towardZero,"Regard antecedent"],
        [stand.next,this.sixteenth.directional.towardNine,"Continue toward"],
      ]) {
        const target = this.sixteenth.byStand.get(adjacent)
        if (target) children.push(button("exterior-reciprocal",`${label} · ${target.title}`,{
          "data-stand":target.id,"data-direction":direction,
        }))
      }
      bearings()
      cite(stand.source,"Exact originating source")
      cite(this.sixteenth.refs.tuple,"Constitutional Tuple")
      cite(this.sixteenth.refs.segmentationings,"Signed enclosure antecedent")
      const joining = this.seventeenthAt(stand.id)
      if (joining) children.push(button("seventeenth-open","Regard this finite face and RAIL LINE",joining))
      children.push(button("working-cards","Find another Stand"))
    } else {
      const card = this.sixteenth.byCard.get(reading.subject)
      if (!card) return false
      const result = this.currentSixteenthOffice(card)
      heading(card.label)
      notice(card.station.office)
      notice(`${card.thing} · ${card.station.address} · signed locality ${signed(card.origin)}.`)
      if (result.material?.term && result.material?.source) notice(`Your words remain ${result.material.term} · ${result.material.source}.`)
      if (result.scope) notice(result.scope)
      notice(result.posture === "rest" ? `AT REST · ${card.atRest.length} registered paths or signed points.` :
        `${shownPhase({phase:result.posture})} · ${result.current.length} paths or signed points from the continuing geometry.`)
      if (result.comparison) {
        const {contact,groundContact} = result.comparison
        notice(`Groundward bearer ${groundContact ? "meets" : "awaits"} the finite floor. Seat Pan contact ${contact ? "measured" : "awaiting"} in the Sixteenth comparison.`)
      }
      if (result.state) notice(`Fifteenth contact ${result.state.contact ? "measured" : "awaiting"} · Valve ${result.state.closed ? "closed" : "open"} in the retained PRETEND witness.`)
      if (card.id === "pan" || card.id === "pedal") notice("Native Ribbon station 24 · signed margin −0.15 extent · physical receipt refused.")
      if (result.posture !== "rest") children.push(button("working-overlay",
        this.sixteenthFrozen ? "Hide the AT REST reference" : "Show the AT REST reference",{id:"sixteenth-working-overlay"}))
      const stand = this.sixteenth.byStand.get(card.exterior)
      if (stand) children.push(openStand(stand))
      bearings()
      for (const id of card.consequences) {
        const target = this.sixteenth.byCard.get(id)
        if (target) children.push(openCard(target))
      }
      for (const edge of card.antecedents) cite(edge.source,`${edge.directedOffice} · ${edge.from}`)
      cite(card.source,"Exact constituent source")
      for (const subject of this.reciprocalLinks(card.id)) {
        children.push(button("seventeenth-b-open",`Match ${subject.name} through both Views`,{
          id:`seventeenth-b-from-${subject.id}`,"data-subject":subject.id,
        }))
      }
      for (const particular of this.seventeenthCardsAt(card.id)) {
        children.push(button("seventeenth-open",particular.label,particular.attributes))
      }
      const observation = card.exterior ?? ({
        valve:"pedal", pan:"pedal", cross:"crossing", ankle:"knee", "foot-purchase":"knee",
        "upper-leg":"knee", "hip-placementings":"knee", collar:"cup", cushioning:"cup",
        floor:"gallery", "back-plane":"gallery", "light-ray":"gallery",
      })[card.id]
      if (observation) children.push(button("observation-open","Regard the Walking Contraption",{
        id:"sixteenth-card-observation","data-stand":observation,
      }))
      if (card.action === "ground") children.push(button("ground","Regard the Groundward office"))
      children.push(button("working-cards","Find another card"))
    }
    children.push(button("working-return","Return to the retained Regard",{id:"sixteenth-working-return"}))
    return true
  },
}
