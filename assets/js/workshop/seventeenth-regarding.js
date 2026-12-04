import {composeSeventeenthPurchase} from "../../../docs/architecture/inspectioning/one-working-machine/seventeenth-purchase.mjs"
import {composeSeventeenthSuccession} from "../../../docs/architecture/inspectioning/one-working-machine/seventeenth-succession.mjs"
import {furnishSeventeenthRegarding} from "../../../docs/architecture/inspectioning/one-working-machine/seventeenth-regarding.mjs"

const repository = "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/"
const SVG = "http://www.w3.org/2000/svg"
const center = 300
const basis = {
  section:([x,y,z]) => [0.84*x+0.54*z,-y+0.18*x-0.28*z],
  overhead:([x,,z]) => [x,-z],
  sagittal:([,y,z]) => [z,-y],
}
const repose = Object.freeze({scissor:0,bias:0,operativeFoot:"left",mode:"steady",pocket:{u:0,v:0}})
const footings = ["Little ROUNDING Footing /12","Little ROUNDING Footing /24",
  "Little ROUNDING Footing /36","Little ROUNDING Footing /48"]
const type = "seventeenth-regarding"
const plateNames = {
  A:"Retained embodied purchase", B:"Scissoring and Table staging",
  C:"HERE and HERE-HERE", D:"Lanterning and emerging-Menting", E:"Pinned Wall",
  F:"Consequent Standing", G:"Intermediate Holding", H:"Onward and upstanding",
  I:"Conjoint assembly", J:"Exterior Gathering Stands",
}

function liveData(id,key) {
  const data = document.getElementById(id)?.dataset[key]
  return data ? JSON.parse(data) : {}
}

function graphic(tag,attrs,text) {
  const node = document.createElementNS(SVG,tag)
  for (const [key,value] of Object.entries(attrs)) node.setAttribute(key,value)
  if (text) node.textContent = text
  return node
}

function detail(label,value) {
  return `${label} · ${value}`
}

function signed(value) {
  const number = Number(value)
  return Number.isFinite(number) ? number.toFixed(6).replace(/\.?0+$/,"").replace("-","−") : "unresolved"
}

function tuple(values) {
  return values?.length ? "(" + values.map(signed).join(", ") + ")" : "unresolved"
}

function sourceURL(source) {
  const tail = source?.fragment ? "#" + source.fragment : ""
  return source?.revision && source?.path ? repository+source.revision+"/"+source.path+tail : null
}

function projectPaths(paths, view) {
  const flatten = basis[view]
  const points = paths.flat().map(flatten)
  const x = points.map(point => point[0])
  const y = points.map(point => point[1])
  const cx = (Math.min(...x)+Math.max(...x))/2
  const cy = (Math.min(...y)+Math.max(...y))/2
  const extent = Math.max(0.24,...points.map(point => Math.hypot(point[0]-cx,point[1]-cy)))
  const scale = 167/extent
  return point => {
    const [a,b] = flatten(point)
    return [center+(a-cx)*scale,center+(b-cy)*scale]
  }
}

function stroke(path,project,attrs) {
  const coordinates = path.map(project)
  const common = {"data-world-path":JSON.stringify(path),...attrs}
  if (coordinates.length === 1) {
    const [[cx,cy]] = coordinates
    return graphic("circle",{...common,cx,cy,r:4.5})
  }
  return graphic("polyline",{...common,points:coordinates.map(point => point.join(",")).join(" ")})
}

const closeFace = face => [...face.corners,face.corners[0]]
const isExterior = item => Boolean(item?.region)
const isReserved = key => Object.hasOwn(basis,key)

function lanterningContext(purchase) {
  const {optics,hereHere,reliable,wedging} = purchase
  return [
    {id:"table-reliable-points",paths:reliable.points.map(({point}) => [point])},
    {id:"particular-wedging",paths:wedging.tableWedge},
    {id:"aperture",paths:[[...hereHere.corners,hereHere.corners[0]],[hereHere.center]]},
    {id:"human-regarding-ray",paths:[[optics.regarding.from,optics.regarding.to]]},
    {id:"accompanying-light",paths:[[optics.light.from,optics.light.toward]]},
    {id:"pointing-able-thing",paths:[[optics.pointing.point]]},
    {id:"snail-house-eye",paths:[[optics.snail.point]]},
    {id:"table-camera",paths:[[optics.table.point]]},
  ]
}

export const seventeenthRegarding = {
  prepareSeventeenth() {
    this.seventeenth = null
  },

  isSeventeenthVisible() {
    return this.reading?.kind === type
  },

  seventeenthModels(spec = this.seventeenth?.posture ?? repose) {
    const state = liveData("machine-material-state","state")
    const grounded = liveData("machine-fountain","fountainReading")
    const current = this.role === "tf" ? state.standing : state.draft ?? state.standing
    const standing = state.standing ?? null
    const appointment = this.role === "tf"
      ? standing?.grounding?.appointment ?? null
      : grounded.pittoning ?? current?.grounding?.appointment ?? null
    const custody = this.role === "tf"
      ? standing?.seventeenth ?? null
      : state.seventeenthHolding ?? standing?.seventeenth ?? null
    const elected = this.role === "tf" ? custody?.reference : grounded.particularReference ?? custody?.reference
    const geometricalMaterial = this.role === "tf" ? standing : current
    const purchase = composeSeventeenthPurchase({appointment,...spec})
    return {current,standing,elected,custody,purchase,
      succession:composeSeventeenthSuccession({turn:geometricalMaterial?.turn ?? null,
        material:geometricalMaterial,embodied:purchase,custody}),
    }
  },

  seventeenthRegistry() {
    const model = this.seventeenthModels()
    return {model,read:furnishSeventeenthRegarding(this.sixteenth,model)}
  },

  showSeventeenth(focusId) {
    this.reading = {kind:type,subject:this.seventeenth.elected}
    this.paint()
    const focus = focusId && this.readback.querySelector("#" + focusId)
    const target = focus || this.readback.querySelector("h2")
    target?.focus({preventScroll:true})
  },

  useSeventeenthAction(action) {
    const verb = action.fourteenthAction
    if (!verb?.startsWith("seventeenth-")) return false
    if (verb === "seventeenth-open") {
      if (this.rehearsal) return true
      const {read} = this.seventeenthRegistry()
      if (action.subject && !read.read(action.subject,action.address)) {
        this.notice.textContent = "This Regarding requires the constituent's exact continuing RAIL LINE address."
        return true
      }
      this.seventeenth = {
        elected:action.subject ?? null,posture:{...repose},view:"section",
        source:{reading:this.reading,cob:this.cob.slice(),azimuth:this.azimuth,wedge:this.currentWedge},
      }
      this.showSeventeenth()
      return true
    }
    if (!this.seventeenth || !this.isSeventeenthVisible()) return true
    if (verb === "seventeenth-return") {
      const retained = this.seventeenth.source
      this.seventeenth = null
      this.reading = retained.reading
      this.cob = retained.cob
      this.azimuth = retained.azimuth
      this.currentWedge = retained.wedge
      this.paint()
      this.readback.querySelector('[data-fourteenth-action="seventeenth-open"]')?.focus({preventScroll:true})
      return true
    }
    if (verb === "seventeenth-index") {
      this.seventeenth.elected = null
      this.showSeventeenth()
      return true
    }
    if (verb === "seventeenth-reference") {
      if (this.role !== "tf") this.openOffice("fountain")
      return true
    }
    if (verb === "seventeenth-view" && isReserved(action.view)) {
      this.seventeenth.view = action.view
      this.showSeventeenth("seventeenth-view-" + action.view)
      return true
    }
    if (verb === "seventeenth-posture") {
      const {control,value} = action
      if (control === "held") {
        const reference = this.seventeenthModels().elected
        if (reference) {
          const {scissor,bias,operativeFoot,address,lanterning} = reference
          this.seventeenth.posture = {...repose,
            scissor,bias,operativeFoot,pocket:{u:address[0],v:address[1]},footing:lanterning,
          }
        }
      }
      if (control === "rest") this.seventeenth.posture = {...repose}
      if (control === "mode" && ["steady","xt","yt"].includes(value)) this.seventeenth.posture.mode = value
      if (control === "operativeFoot" && ["left","right"].includes(value)) this.seventeenth.posture.operativeFoot = value
      if (control === "footing" && footings.includes(value)) this.seventeenth.posture.footing = value
      if (control === "scissor" && [-1,0,1].includes(Number(value))) this.seventeenth.posture.scissor = Number(value)
      if (control === "bias" && [-1,0,1].includes(Number(value))) this.seventeenth.posture.bias = Number(value)
      this.showSeventeenth(action.focus)
      return true
    }
    const {read} = this.seventeenthRegistry()
    const next = verb === "seventeenth-traverse"
      ? read.traverse(this.seventeenth.elected,action.subject,action.direction,action.address)
      : read.read(action.subject,action.address)
    if (!next) {
      this.notice.textContent = "That signed Stationing or reciprocal direction cannot be substituted."
      return true
    }
    this.seventeenth.elected = next.id
    this.showSeventeenth()
    return true
  },

  seventeenthAt(subject,attributes = {}) {
    const {read} = this.seventeenthRegistry()
    const item = read.cards.get(subject) || read.stands.get(subject)
    return item && {id:`seventeenth-from-${item.id}`,"data-subject":item.id,
      "data-address":item.address,...attributes}
  },

  seventeenthCardsAt(predecessor) {
    const {read} = this.seventeenthRegistry()
    return [...read.cards.values()].filter(card => card.predecessor.id === predecessor).map(card => ({
      label:card.label,attributes:{id:`seventeenth-from-${card.id}`,"data-subject":card.id,"data-address":card.address},
    }))
  },

  drawSeventeenth(canvas) {
    if (!this.isSeventeenthVisible()) return
    const {model,read} = this.seventeenthRegistry()
    const state = this.seventeenth
    const item = read.cards.get(state.elected) || read.stands.get(state.elected)
    const rest = item && !isExterior(item) &&
      furnishSeventeenthRegarding(this.sixteenth,this.seventeenthModels(repose)).cards.get(item.id)
    const layer = graphic("g",{
      id:"seventeenth-aperture",
      "clip-path":"url(#fourteenth-circle)",
      "data-card":item?.id ?? "index",
      "data-address":item?.address ?? "",
      "data-origin":JSON.stringify(item?.origin ?? model.purchase.origin),
      "data-view":state.view,
      "data-mode":state.posture.mode,
      "data-material":model.current?.term ?? "",
      "data-held-material":model.standing?.term ?? "",
      "data-reference":model.elected?.id ?? "",
      "data-wall":model.custody?.pin?.turnAddress ?? "",
      "data-holding":model.custody?.state ?? "",
      "data-lean":model.purchase.lanterning.apparentValue,
      "data-hip":JSON.stringify(model.purchase.body.knees.left.hip),
      "data-opening":model.purchase.wedging.openingDegrees,
      "data-reliable-count":model.purchase.reliable.points.length,
    })
    layer.append(graphic("circle",{cx:center,cy:center,r:219,class:"seventeenth-field"}))
    if (!item) {
      const choices = [...read.stands.values()]
      for (const stand of choices) {
        const native = this.sixteenth.byStand.get(stand.id)
        const [x,y] = native.marker.map(value => value*170+center)
        const mark = graphic("g",{
          class:"seventeenth-pick",role:"button",tabindex:"0","aria-label":native.title,
          "data-fourteenth-action":"seventeenth-select","data-subject":stand.id,"data-address":stand.address,
        })
        mark.append(graphic("title",{},native.title),graphic("circle",{cx:x,cy:y,r:14}),
          graphic("circle",{cx:x,cy:y,r:3,class:"seventeenth-pick-point"}))
        layer.append(mark)
      }
    } else if (isExterior(item)) {
      const {inner,outer} = item.region
      const paths = [closeFace(inner),closeFace(outer),item.trial.points]
      const project = projectPaths(paths,state.view)
      paths.forEach((path,i) => layer.append(stroke(path,project,{
        class:`seventeenth-drawing ${["seventeenth-baseline","seventeenth-active","seventeenth-trial"][i]}`,
        "data-part":["inner-face","outer-face","rail-extension"][i],
      })))
      for (const sample of item.rail.nativeOuter) layer.append(stroke([sample.point],project,{
        class:"seventeenth-drawing seventeenth-active","data-part":"native-finite-incidence",
      }))
    } else {
      const fixed = rest?.paths ?? []
      const context = item.id === "lanterning" ? lanterningContext(model.purchase) : []
      const project = projectPaths([...fixed,...item.paths,...context.flatMap(record => record.paths)],state.view)
      for (const {id,paths} of context) for (const path of paths) layer.append(stroke(path,project,{
        class:"seventeenth-drawing seventeenth-context","data-part":id,
      }))
      const moved = fixed.length && JSON.stringify(fixed) !== JSON.stringify(item.paths)
      if (moved) for (const path of fixed) layer.append(stroke(path,project,{
        class:"seventeenth-drawing seventeenth-baseline","data-part":item.id,"data-standing":"AT REST",
      }))
      for (const path of item.paths) layer.append(stroke(path,project,{
        class:"seventeenth-drawing seventeenth-active","data-part":item.id,
        "data-standing":moved ? "particular" : "AT REST",
      }))
    }
    const letter = item?.plate ?? (item ? "J" : null)
    layer.append(graphic("text",{x:center,y:420,class:"seventeenth-caption"},
      letter ? `${letter} · ${plateNames[letter]}` : "Exterior Gathering Stands"))
    canvas.append(layer)
  },

  seventeenthReader(reading,children,{heading,notice,source,button,element}) {
    if (reading.kind !== type) return false
    const {model,read} = this.seventeenthRegistry()
    const item = read.cards.get(reading.subject) || read.stands.get(reading.subject)
    const {view} = this.seventeenth
    const cite = (record,label) => {
      const url = sourceURL(record)
      if (url) source(url,label)
    }
    const choose = (target,label,id) => button("seventeenth-select",label,{
      id:id || `seventeenth-elect-${target.id}`,"data-subject":target.id,"data-address":target.address,
    })
    if (!item) {
      heading("Particular WEDGING and continuing Standing")
      const cards = element("nav",{class:"seventeenth-controls","aria-label":"Actual constituent card addresses"})
      for (const card of read.cards.values()) cards.append(choose(card,card.label))
      children.push(cards)
      const stands = element("details",{id:"seventeenth-exterior-addresses"})
      stands.append(element("summary",{},"Plate J · signed Exterior Gathering Stands"))
      const list = element("nav",{class:"seventeenth-controls","aria-label":"Exact exterior addresses"})
      for (const stand of read.stands.values()) list.append(choose(stand,this.sixteenth.byStand.get(stand.id).title))
      stands.append(list)
      children.push(stands)
    } else if (isExterior(item)) {
      const stand = this.sixteenth.byStand.get(item.id)
      heading(stand.title)
      notice(detail("Outer Gathering face",tuple(item.region.outer.center)))
      notice(detail("Inner face",tuple(item.region.inner.center)))
      notice(detail("Region between signed planes",tuple(item.region.openInterval)))
      notice(`Native Rail span ${item.rail.start.from} → ${item.rail.start.to}, fraction ${signed(item.rail.start.fraction)}.`)
      notice(`Native finite face incidences. Inner ${item.rail.nativeInner.length} · outer ${item.rail.nativeOuter.length}.`)
      notice(`Conditional Rail connection. Extent to inner face ${signed(item.trial.extensionLength)} · between faces ${signed(item.trial.span)} · tangent agreement ${signed(item.trial.nativeTangentAgreement)}.`)
      notice(item.standing)
      cite(item.rail.source,"Exact inherited RAIL LINE chart")
      cite(item.source,"Exact constituent source")
      for (const [id,direction] of [[stand.previous,this.sixteenth.directional.towardZero],[stand.next,this.sixteenth.directional.towardNine]]) {
        const adjacent = id && read.stands.get(id)
        if (adjacent) children.push(button("seventeenth-traverse",`${direction} · ${this.sixteenth.byStand.get(id).title}`,{
          id:`seventeenth-traverse-${id}`,"data-subject":id,"data-address":adjacent.address,"data-direction":direction,
        }))
      }
      for (const card of read.cards.values()) {
        if (card.predecessor.id === stand.card) children.push(choose(card,card.label))
      }
    } else {
      heading(item.label)
      notice(detail(item.address,tuple(item.origin)))
      notice(item.standing)
      cite(item.source,"Exact geometrical antecedent")
      cite(item.predecessor.source,"Exact inherited card source")
      const matched = this.reciprocalComposedCard(item.id)
      if (matched) children.push(button("seventeenth-b-open",`Match ${matched.name} through both Views`,{
        id:`seventeenth-b-from-${matched.id}`,"data-subject":matched.id,
      }))
      const edition = this.app.dataset.build
      if (/^[0-9a-f]{40}$/.test(edition)) cite({revision:edition,
        path:`docs/architecture/inspectioning/one-working-machine/seventeenth-${item.model}.mjs`},"Contemporary exact comparison source")
      this.seventeenthDetail(item,model,children,{notice,button,element})
      for (const card of read.cards.values()) {
        if (card.id !== item.id && (card.plate === item.plate || item.predecessor.consequences.includes(card.predecessor.id)))
          children.push(choose(card,card.label))
      }
    }
    if (item) {
      const views = element("nav",{class:"seventeenth-controls","aria-label":"Bearing for the same signed geometry"})
      for (const [id,label] of [["section","Oblique section"],["overhead","Overhead"],["sagittal","Sagittal"]]) {
        views.append(button("seventeenth-view",label,{id:`seventeenth-view-${id}`,
          "data-view":id,"aria-pressed":String(view===id)}))
      }
      children.push(views)
      children.push(button("seventeenth-index","Other constituted Regardings"))
    }
    children.push(button("seventeenth-return","Return to the retained Regard",{id:"seventeenth-return"}))
    return true
  },

  seventeenthDetail(item,model,children,{notice,button,element}) {
    const {posture} = this.seventeenth
    if (item.model === "purchase") {
      const choices = element("div",{class:"seventeenth-controls","aria-label":"Particular comparison posture"})
      const control = (key,value,label,pressed) => {
        const id = `seventeenth-${key}-${String(value).replace(/[^a-z0-9-]/gi,"-")}`
        choices.append(button("seventeenth-posture",label,{id,
          "data-control":key,"data-value":value,"data-focus":id,"aria-pressed":String(pressed)}))
      }
      if (model.elected) control("held",0,"Regard the held reference",false)
      if (["retained-purchase","knee-scissoring","table-staging","reliable-points","lanterning"].includes(item.id)) {
        control("rest",0,"AT REST",posture.scissor === 0 && posture.bias === 0 && posture.mode === "steady")
        control("scissor",1,"Open the scissoring",posture.scissor===1)
        control("scissor",-1,"Reverse the scissoring",posture.scissor===-1)
        notice(`Opening ${signed(model.purchase.wedging.openingDegrees)}° · directed Bearing ${tuple(model.purchase.wedging.direction)}.`)
        if (item.id === "retained-purchase") {
          control("operativeFoot","left","Left operative purchase",posture.operativeFoot==="left")
          control("operativeFoot","right","Right operative purchase",posture.operativeFoot==="right")
        }
      }
      if (item.id === "lanterning") {
        for (const [mode,label] of [["steady","RE-STEPPING STEADY"],["xt","LEAN XT"],["yt","LEAN YT"]])
          control("mode",mode,label,posture.mode===mode)
        for (const foot of footings) control("footing",foot,foot,posture.footing===foot)
        const {values,selected} = model.purchase.lanterning
        notice(`${selected.id} · apparent LEAN XT ${signed(values.xt)}° · LEAN YT ${signed(values.yt)}° · STEADY ${signed(values.steady)}°.`)
        notice("The Human’s Ray FOR Regarding, accompanying Ray of Light, Pointing-able Thing, Snail House Eye and invariant Table Camera retain their own traces.")
      }
      if (item.id === "reliable-points") {
        const points = model.purchase.reliable.points
        for (const point of points) notice(`${point.id} · ${tuple(point.point)} · rim residual ${signed(point.rimResidual)}.`)
      }
      if (item.id === "pocketing") {
        const pocket = model.purchase.pocketing
        notice(`Finite prospective address ${tuple(pocket.address)} · signed edge margin ${signed(pocket.margin)} extent.`)
      }
      if (choices.childElementCount) children.push(choices)
    }
    if (item.id === "here-here" || item.id === "pocketing" || item.id === "pinned-wall") {
      notice(model.elected ? detail("Held particular reference",model.elected.id) :
        "Particular HERE-HERE reference awaits explicit Groundward Appointmenting.")
      if (item.id === "pinned-wall") {
        const pin = model.custody?.pin
        notice(pin ? detail("Pinned XT TOWARD YT TOWARD YT TOWARD YT",pin.turnAddress) :
          "XT TOWARD YT TOWARD YT TOWARD YT · prepared until the discrete TURN is pinned.")
        if (pin?.tailAddress) notice(detail("Retained Tail address",pin.tailAddress))
      }
      if (this.role !== "tf") children.push(button("seventeenth-reference","Open the Groundward Appointmenting",{
        id:"seventeenth-reference-opening",
      }))
    }
    if (["consequent-standing","intermediate-holding","onward-bends"].includes(item.id)) {
      const material = model.custody ? model.current : model.standing
      if (material) notice(`${material.term} · ${material.text} · ${material.source}`)
      if (model.custody) notice(model.custody.state)
      if (item.id === "consequent-standing") {
        const {from,through,toward,roundTrip} = model.succession.consequent
        notice(`From ${tuple(from)} · through ${tuple(through)} · out to ${tuple(toward)} · inverse residual ${signed(roundTrip)}.`)
      }
      notice("Physical receipt remains HELD. The retained native Seat Pan refuses passage at station 24, signed margin −0.15 extent.")
    }
  },
}
