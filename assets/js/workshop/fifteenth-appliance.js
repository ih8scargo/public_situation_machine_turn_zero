import {composeFifteenthContraption} from "../../../docs/architecture/inspectioning/one-working-machine/fifteenth-contraption.mjs"
import {createFifteenthToyBox} from "../../../docs/architecture/inspectioning/one-working-machine/fifteenth-toy-box.mjs"

const SVG_NS = "http://www.w3.org/2000/svg"
const CENTER = 300
const HALF_SIDE = 243
const INNER_RADIUS = HALF_SIDE * .9
const modelPhases = {
  rest: "rest", pivot: "pivoting", crossing: "crossing", "down-under": "under",
  upstanding: "upstanding",
}
const phaseNames = {
  rest: "AT REST · Standing UPON the Cross",
  pivot: "Pivoting UPON the Table",
  crossing: "Standing DOWN THROUGH the CROSSING",
  "down-under": "Standing FROM DOWN UNDER FOR Projectioning",
  upstanding: "Regarding the UPSTANDING extent",
}
const advance = {
  rest: ["pivot", "Pivot UPON the Table"],
  pivot: ["step", "Step DOWN through the CROSSING"],
  crossing: ["lower", "Regard the appointed pedal contact"],
  "down-under": ["regard", "Regard the UPSTANDING extent"],
}
const screenStation = ([x, y]) => [CENTER + x * HALF_SIDE, CENTER + y * HALF_SIDE]

function graphic(name, attributes, text) {
  const node = document.createElementNS(SVG_NS, name)
  for (const [key, value] of Object.entries(attributes)) node.setAttribute(key, value)
  if (text) node.textContent = text
  return node
}

function line(path, project, attributes = {}) {
  return graphic("polyline", {
    points: path.map(project).map(point => point.map(n => n.toFixed(3)).join(",")).join(" "),
    "data-world": JSON.stringify(path),
    ...attributes,
  })
}

function currentMaterial(role) {
  const state = document.getElementById("machine-material-state")?.dataset.state
  if (!state) return null
  const decoded = JSON.parse(state)
  return (role === "tf" ? decoded?.standing : decoded?.draft ?? decoded?.standing) ?? null
}

function originLink(item) {
  const source = item.source
  if (!source?.path || !source?.revision) return null
  return `https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/${source.revision}/${source.path.replace(/^\//, "")}${source.fragment ? "#" + source.fragment.replace(/^#/, "") : ""}`
}

function phaseProjection(origin, overhead) {
  // Both planes are projections of the same World frame about the Table datum.
  const [tx, ty, tz] = origin
  return overhead
    ? ([x,,z]) => [CENTER + (x-tx)*120, CENTER - (z-tz)*120]
    : ([,y,z]) => [CENTER + (z-tz)*61, CENTER + 26 - (y-ty)*61]
}

function textAt(point, text, anchor = "middle") {
  return graphic("text", {
    x:point[0], y:point[1], class:"fifteenth-geometry-label",
    "text-anchor":anchor,
  }, text)
}

export const fifteenthOffices = {
  prepareFifteenth() {
    const contraption = composeFifteenthContraption()
    this.toyBox = createFifteenthToyBox(this.snapshot.things, contraption)
    this.toySelected = null
    this.rehearsal = null
    this.rehearsalReturn = null
    this.rehearsalMaterial = null
    this.rehearsalView = null
  },

  openToyBox() {
    this.reader("toybox", null)
  },

  selectToy(id, address) {
    const elected = this.toyBox.elect(id, address)
    if (!elected.ok) {
      this.notice.textContent = "The Toy Box refuses this Stationing."
      return
    }
    this.toySelected = elected
    this.reader("toy-office", elected.station.id)
  },

  toyIsVisible() {
    return ["toybox", "toy-office"].includes(this.reading?.kind)
  },

  releaseToyAt([x,y]) {
    if (!this.toyIsVisible()) return false
    const elected = this.drawnToyStations?.find(station => {
      const [sx,sy] = screenStation(station.square)
      return Math.hypot(x-sx,y-sy) < 32
    })
    if (!elected) return false
    this.selectToy(elected.id,elected.address)
    return true
  },

  drawToyBox(canvas) {
    if (!this.toyIsVisible()) {
      this.drawnToyStations = []
      return
    }
    const selected = this.toySelected?.station
    const available = this.toyBox.stations.filter(station =>
      !selected || station.id === selected.id || selected.links.includes(station.id))
    const aperture = graphic("g", {id:"fifteenth-toy-bearings", "data-station":selected?.address ?? ""})
    const preferred = selected ?? this.toyBox.byId.get("pedal")
    const display = preferred ? [preferred, ...available.filter(row => row !== preferred)] : available
    const visible = []
    for (const station of display) {
      if (visible.some(row => {
        const [a,b] = row.square
        return Math.hypot(a-station.square[0], b-station.square[1]) < .28
      })) continue

      visible.push(station)
      const [sx,sy] = screenStation(station.square)
      const [ax,ay] = screenStation(station.aperture)
      const carrier = graphic("g", {
        class:"fifteenth-disc",
        tabindex:"0", role:"button", "aria-label": station.label,
        "data-fourteenth-action":"toy-station", "data-office":station.id,
        "data-address":station.address, "data-datum":JSON.stringify(station.datum),
      })
      carrier.append(graphic("line", {x1:sx,y1:sy,x2:ax,y2:ay,class:"fifteenth-disc-thread"}))
      carrier.append(graphic("circle", {
        cx:sx, cy:sy, r:12, class:station === selected ? "fifteenth-disc-selected" : "fifteenth-disc-shell",
      }))
      carrier.append(graphic("circle", {cx:sx, cy:sy, r:3, class:"fifteenth-disc-center"}))
      aperture.append(carrier)
    }
    const disc = this.toySelected?.disc
    if (disc && selected) {
      const [x,y] = screenStation(disc.carrier)
      aperture.append(graphic("circle",{
        id:"fifteenth-retained-disc", cx:x, cy:y, r:selected.discRadius * HALF_SIDE,
        class:"fifteenth-disc-selected", "data-source":originLink(selected) || "",
        "data-address":disc.address, "data-thing":disc.thing, "data-needle":disc.needle,
      }))
    }
    this.drawnToyStations = visible
    canvas.append(aperture)
  },

  requestContraption(action) {
    if (this.fifteenthPending) return
    const previous = this.reading
    const existing = this.rehearsal
    const electedMaterial = action === "start" ? currentMaterial(this.role) : null
    this.fifteenthPending = true
    this.pushEvent("fifteenth_rehearsal", {action}, reply => {
      this.fifteenthPending = false
      if (!reply?.ok) {
        this.notice.textContent = reply?.reason || "The Contraption refuses that change of Standing."
        const refusal = this.readback.querySelector("#fifteenth-rehearsal-refusal")
        if (refusal) refusal.textContent = this.notice.textContent
        return
      }
      if (action === "start" && !existing) {
        this.rehearsalReturn = {
          reading:previous, cob:this.cob.slice(), azimuth:this.azimuth, wedge:this.currentWedge,
        }
        this.rehearsalMaterial = electedMaterial
        this.rehearsalView = null
        this.reading = {kind:"contraption", subject:"pedal"}
      }
      if (action === "return" || reply.phase === "inactive") {
        const retained = this.rehearsalReturn
        this.rehearsal = null
        this.rehearsalReturn = null
        this.rehearsalMaterial = null
        this.rehearsalView = null
        this.reading = retained?.reading ?? null
        if (retained) {
          this.cob = retained.cob
          this.azimuth = retained.azimuth
          this.currentWedge = retained.wedge
        }
        this.notice.textContent = "Returned to the retained Regard."
      } else {
        this.rehearsal = reply
        if (action === "regard") this.rehearsalView = "camera"
        this.notice.textContent = phaseNames[reply.phase]
      }
      this.paint()
      if (action === "return") {
        this.readback.querySelector("#fifteenth-start")?.focus({preventScroll:true})
      } else {
        this.readback.querySelector("h2")?.focus({preventScroll:true})
      }
    })
  },

  regardContraption() {
    if (!this.rehearsal) return
    this.rehearsalView = this.rehearsalView === "camera" ? "section" : "camera"
    this.draw()
    this.refreshReader()
    this.readback.querySelector("#fifteenth-camera")?.focus({preventScroll:true})
  },

  drawContraption(inside) {
    // The LiveView owns the legal phase. The shared signed model supplies the
    // geometry for that phase, including the invariant Camera and the finite stock.
    const rehearsal = this.rehearsal
    const overhead = this.rehearsalView === "camera"
    const model = composeFifteenthContraption({
      phase:modelPhases[rehearsal.phase],
      regarding:overhead ? "upstanding" : "section",
      material:{...this.rehearsalMaterial,id:rehearsal.material,source:rehearsal.origin},
      gaugeAddress:this.gaugeAddress,
    })
    this.contrapModel = model
    const project = phaseProjection(model.table.datum, overhead)
    const aperture = graphic("g", {
      id:"fifteenth-section",
      role:"img",
      "aria-label": overhead ? "Table Camera plan of the same material" : "Signed section of the Contraption",
      "data-phase": rehearsal.phase,
      "data-camera-origin": JSON.stringify(model.camera.origin),
      "data-camera-target": JSON.stringify(model.camera.toward),
      "data-cross-center": JSON.stringify(model.cross.center),
      "data-cross-corners": JSON.stringify(model.cross.corners),
      "data-table-plane": JSON.stringify(model.crossing.plane),
      "data-view":overhead ? "camera" : "section",
      "data-pedal-travel":model.pedal.travel,
      "data-clearance":model.gap.radialMargin,
      "data-material-under":String(model.line.under),
      "data-line-points": JSON.stringify(model.line.points),
      "data-material": typeof rehearsal.material === "string" ? rehearsal.material : rehearsal.material?.id || "",
      "data-origin": rehearsal.origin || "",
      "data-contact": String(rehearsal.contact),
      "data-valve": rehearsal.valve,
    })
    aperture.append(graphic("rect", {
      x:CENTER-INNER_RADIUS,y:CENTER-INNER_RADIUS,width:INNER_RADIUS*2,height:INNER_RADIUS*2,
      class:"fifteenth-section-backplate",
    }))
    for (const record of model.paths) {
      for (const [index,path] of record.paths.entries()) {
        if (!path.length) continue
        const attributes = {
          id:`fifteenth-path-${record.id}-${index}`,
          class:`fifteenth-world-path fifteenth-${record.type}`,
          "data-part":record.id,
        }
        if (path.length === 1) {
          const [cx,cy] = project(path[0])
          aperture.append(graphic("circle",{cx,cy,r:4,...attributes,"data-world":JSON.stringify(path)}))
        } else {
          aperture.append(line(path,project,attributes))
        }
      }
    }
    const [cameraX,cameraY] = project(model.camera.origin)
    aperture.append(graphic("circle",{cx:cameraX,cy:cameraY,r:6,class:"fifteenth-camera-mark"}))
    const [,tableY] = project(model.table.datum)
    if (!overhead) {
      aperture.append(textAt([cameraX+12,cameraY-12],"Invariant Table Camera","start"))
      aperture.append(textAt([177,tableY-12],"Table plane","start"))
    }
    aperture.append(textAt([CENTER,464],overhead ? "Invariant Table Camera" : "Signed section · +Y up"))
    inside.append(aperture)
  },

  fifteenthReader(reading, children, {heading,notice,source,button,element}) {
    if (reading.kind === "toybox") {
      heading("Toy Box of Affordmentings")
      notice("Read a particular disc through its signed Stationing, or take hold of the COB and release over its Rail carrier.")
      const list = element("ul", {class:"fifteenth-toy-stations"})
      const pedal = this.toyBox.byId.get("pedal")
      const available = this.toyBox.stations
      for (const station of pedal ? [pedal,...available.filter(row => row !== pedal)] : available) {
        const item = element("li")
        item.append(button("toy-station",station.label,{
          id:`fifteenth-station-${station.id}`,"data-office":station.id,"data-address":station.address,
        }))
        list.append(item)
      }
      children.push(list)
      return true
    }
    if (reading.kind === "toy-office") {
      const elected = this.toyBox.regard(this.toySelected)
      if (!elected.ok || elected.station.id !== reading.subject) return false
      const station = elected.station
      heading(station.label)
      if (typeof station.office === "string") notice(station.office)
      for (const item of station.lines || []) notice(item)
      const href = originLink(station)
      if (href) source(href, "Exact constitutional source")
      if (station.id === "pedal" || station.kind === "contraption") {
        children.push(button("contraption", "Rehearse the Contraption", {id:"fifteenth-start"}))
      }
      if (station.thing && this.stations.has(station.thing)) {
        children.push(button("station", "Regard the corresponding Machine Thing", {
          id:"fifteenth-regard-thing", "data-station":station.thing,
        }))
      }
      for (const id of station.links) {
        const adjacent = this.toyBox.stations.find(row => row.id === id)
        if (adjacent) children.push(button("toy-station", adjacent.label,{
          id:`fifteenth-adjoining-${id}`,"data-office":id,"data-address":adjacent.address,
        }))
      }
      children.push(button("toybox","Return to the Toy Box",{id:"fifteenth-return-toy-box"}))
      return true
    }
    if (reading.kind !== "contraption" || !this.rehearsal || !this.contrapModel) return false
    const model = this.contrapModel
    const state = this.rehearsal
    heading(phaseNames[state.phase])
    const readout = element("dl", {class:"fifteenth-measurements"})
    const show = (key, value) => {
      readout.append(element("dt",{},key), element("dd",{},value))
    }
    show("Material", typeof state.material === "string" ? state.material : state.material?.id || "Stationing specimen")
    show("Seat Pan", state.contact ? "Appointed RE-STEP pedal contact" : "Pedal clear of its appointed contact")
    show("Valve", state.valve === "closed" ? "Closed through contact in this PRETEND" : "Retained before contact")
    show("COB UPSTANDING", `${model.line.upstandingExtent.toFixed(3)} extent`)
    show("Invariant Camera", model.camera.origin.join(", "))
    show("Pedal travel", `${model.pedal.travel.toFixed(3)} of ${model.pedal.stroke.toFixed(3)} extent`)
    show("Footing", model.footing.mounted ? "Mounted support" : "Finite support comparison")
    children.push(readout)
    if (model.gauge?.station && model.gauge.posture) {
      const station = model.gauge.station
      const gauge = model.gauge.posture
      const details = element("details", {class:"fifteenth-gauge-office"})
      details.open = Boolean(this.rehearsalGaugeOpen)
      const summary = element("summary",{},"THIS ONE OSCILLATIONING AIRINESS GAUGE")
      details.append(summary,element("p",{},`Sectioning ${station.address} · SIX is the Reliable Reference Arc.`))
      const diagram = graphic("svg",{
        id:"fifteenth-gauge-comparison",viewBox:"0 0 360 120",
        "aria-label":"Finite actual and projected curves for the same material",role:"img",
      })
      const [,y,z] = model.table.datum
      const project = ([,yy,zz]) => [180 + (zz-z)*120,56 - (yy-y)*120]
      diagram.append(
        line(gauge.projected,project,{id:"fifteenth-gauge-projected",class:"fifteenth-gauge-projected"}),
        line(gauge.actual,project,{id:"fifteenth-gauge-actual",class:"fifteenth-gauge-actual"}),
      )
      details.append(diagram,element("p",{},"Solid actual curve · dashed projected curve"))
      details.append(
        button("gauge-step","Earlier Sectioning",{id:"fifteenth-gauge-earlier","data-step":"-1"}),
        button("gauge-step","Next Sectioning",{id:"fifteenth-gauge-next","data-step":"1"}),
      )
      details.addEventListener("toggle", () => {
        if (details.isConnected) this.rehearsalGaugeOpen = details.open
      })
      children.push(details)
    }
    children.push(button("contraption-camera",
      this.rehearsalView === "camera" ? "Return to the signed section" : "Regard through the invariant Camera",
      {id:"fifteenth-camera"}))
    const next = advance[state.phase]
    if (next) children.push(button("contraption-step",next[1],{id:`fifteenth-${next[0]}`,"data-step":next[0]}))
    children.push(button("contraption-step","Return from the Contraption",{id:"fifteenth-return","data-step":"return"}))
    children.push(element("p",{id:"fifteenth-rehearsal-refusal",role:"status"}))
    return true
  },
}
