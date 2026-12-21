import {Group, Vector3} from "three"
import {discard, marker, stroke} from "./at-rest-architecture"
import {pretendMissRows} from "./at-rest-directed-harbor"

const view = camera => ({...camera, center: camera.center.clone()})
const extent = value => Number.isFinite(value) ? value.toFixed(9) : "YELLOW"
const point = values => values ? `[${values.map(value => value.toFixed(6)).join(", ")}]` : "YELLOW"
const pair = values => values?.map(point).join(" → ") ?? "YELLOW"
const packetKey = context => JSON.stringify([
  context?.scope, context?.geometry_revision, context?.receiver_revision, context?.selected?.source
])
const geometryKey = context => JSON.stringify([
  context?.scope, context?.geometry_revision, context?.receiver_revision?.[0], context?.selected?.source
])

function budgetRows(budget) {
  if (!budget) return []
  const {stringing, chaining, receipt} = budget
  const phase = receipt ? `Filed TURN ${receipt.turn}` : "UN-CLASPING · preparation"
  const quantity = value => Number.isFinite(value) ? `${extent(value)} EX-TENTS` : "held"
  return [
    [`${phase} · Stringing`, `Appointment ${quantity(stringing.appointment.extent)} per ${stringing.appointment.occasion}. ` +
      `Opening supply ${quantity(stringing.opening_supply)} · issued ${quantity(stringing.issued)} · paid out ${quantity(stringing.paid_out)} · ` +
      `released ${quantity(stringing.released)} · secured ${quantity(stringing.secured)} · returned ${quantity(stringing.returned)} · ` +
      `remaining ${quantity(stringing.remaining_supply)}.`],
    [`${phase} · Chaining`, `${chaining.source} · ${chaining.reservation.disposition} · ` +
      `allocation ${quantity(chaining.available_allocation)} · used ${quantity(chaining.used)} · ` +
      `secured ${quantity(chaining.secured)} · returned ${quantity(chaining.returned)} · remaining ${quantity(chaining.remaining_allowance)}.`]
  ]
}

function circuitDrawing(data, chart) {
  const figure = document.createElement("figure")
  figure.dataset.roomingCircuit = ""
  const caption = document.createElement("figcaption")
  caption.textContent = "Seated circuit from Groundward ZERO · Gallery bearings 01–08 · blue authored Road · violet archived Longhouse route · gray Workshop route · gold ON-ON and reliable reference · dashed Table Projectioning marks"
  figure.append(caption)
  const canvas = document.createElement("canvas")
  canvas.width = 840
  canvas.height = 320
  canvas.style.cssText = "width:100%;height:auto;max-width:52.5rem;display:block"
  canvas.setAttribute("role", "img")
  canvas.setAttribute("aria-label", `Scaled seated circuit plan and elevation, chart ${chart}. Signed coordinates follow the drawing.`)
  const g = canvas.getContext("2d")
  const seeded = data.places.find(place => place.id === "Seated Eye").point
  const paths = data.paths.map(path => ({...path, active: false})).concat(data.approaches.map(row => ({
    id: row.id, points: [seeded,row.threshold], active: row.elected
  })))
  const metrics = data.places.map(place => place.point).concat(paths.flatMap(path => path.points))
  const origin = data.origin
  const chartPoint = (point, axis, sign) => [point[0]-origin[0],sign*(point[axis]-origin[axis])]
  const views = chart === "A" ? [[2,1,"Plan · X / Z"],[1,1,"Elevation · X / Y"]] :
    [[1,1,"Plan · X / Y"],[2,-1,"Elevation · X / −Z"]]
  const bounds = views.map(([axis, sign]) => {
    const points = metrics.map(point => chartPoint(point, axis, sign))
    return [0,1].map(i => [Math.min(...points.map(p => p[i])),Math.max(...points.map(p => p[i]))])
  })
  const scale = Math.min(...bounds.flatMap(([x,y]) => [360/(x[1]-x[0] || 1),224/(y[1]-y[0] || 1)]))
  const colors = {"Furnished Road":"#2370b2","Longhouse route":"#7047a2","Workshop route":"#616b77","ON-ON Bar":"#9b6500","Reliable 1.30":"#9b6500"}

  g.fillStyle = "#f5f7fa"
  g.fillRect(0,0,840,320)
  views.forEach(([axis, sign, title], i) => {
    const [x,y] = bounds[i]
    const draw = point => {
      const [u,v] = chartPoint(point,axis,sign)
      return [420*i+210+(u-(x[0]+x[1])/2)*scale,158-(v-(y[0]+y[1])/2)*scale]
    }
    g.font = "16px system-ui"
    g.fillStyle = "#192738"
    g.fillText(`${title} · ${chart}`,420*i+20,24)
    for (const path of paths) {
      g.setLineDash(path.id.startsWith("Projectioning ") ? [3,4] : [])
      g.beginPath()
      path.points.forEach((point,index) => index ? g.lineTo(...draw(point)) : g.moveTo(...draw(point)))
      g.strokeStyle = path.active ? "#16736c" : (colors[path.id] ?? "#9aa5b1")
      g.lineWidth = path.active || colors[path.id] ? 2 : 1
      g.stroke()
    }
    g.font = "12px system-ui"
    g.fillStyle = "#23384e"
    if (i === 0) {
      for (const room of data.approaches) {
        const [x,y] = draw(room.threshold)
        g.fillText(room.id.slice(-2),x+4,y-4)
      }
    }
    for (const place of data.places) {
      const label = {"Groundward ZERO":"G","K":"K","W":"W","Structural Table":"Table","Elected Pocketing":"Pocketing"}[place.id]
      if (!label || (i === 0 && label === "K")) continue
      const [x,y] = draw(place.point)
      g.fillRect(x-2,y-2,4,4)
      g.fillText(label,x+5,y+13)
    }
    g.fillRect(420*i+20,292,scale,1.5)
    g.fillText("1 EX-TENT",420*i+20,310)
  })
  figure.append(canvas)
  return figure
}

export class AtRestRoomingFashion {
  constructor(appliance, panel) {
    this.appliance = appliance
    this.panel = panel
    this.layer = new Group()
    this.measureLayer = new Group()
    this.measurePanel = panel.querySelector("[data-rooming-measuring]")
    this.measureStatus = panel.querySelector("[data-rooming-measure-status]")
    this.measureValues = panel.querySelector("[data-rooming-measure-values]")
    this.measureChart = panel.querySelector("[data-rooming-measure-chart]")
    this.measureExtent = panel.querySelector("[data-rooming-measure-extent]")
    this.measureSetting = panel.querySelector("[data-rooming-measure-setting]")
    this.locality = "one"
    this.status = panel.querySelector("[data-rooming-fashion-status]")
    this.saved = panel.querySelector("[data-rooming-fashion-saved]")
    this.road = panel.querySelector("[data-rooming-fashion-road]")
    this.scope = panel.querySelector("[data-rooming-fashion-scope]")
    this.pending = panel.querySelector("[data-rooming-fashion-pending]")
    this.within = panel.querySelector("[data-rooming-fashion-within]")
    this.correspondence = panel.querySelector("[data-rooming-fashion-correspondence]")
    this.summary = panel.querySelector(":scope > summary")
    this.controls = new Map([...panel.querySelectorAll("[data-rooming-fashion]")].map(button =>
      [button.dataset.roomingFashion, button]))

    appliance.listen(this.summary, "click", () => {
      if (!panel.open) this.capture()
    })
    appliance.listen(panel, "toggle", event => {
      if (event.target !== panel) return
      if (panel.open) {
        this.capture()
        this.request("read")
      } else this.reset()
    })
    appliance.listen(panel, "click", event => {
      const action = event.target.closest("[data-rooming-fashion]")?.dataset.roomingFashion
      if (action) this.act(action)
    })
    appliance.listen(this.measurePanel, "toggle", () => {
      if (this.measurePanel.open) this.requestMeasure()
      else this.clearMeasure()
    })
    appliance.listen(this.measureSetting, "change", () => this.requestMeasure())
    appliance.listen(this.measureChart, "change", () => this.renderMeasure())
    appliance.listen(this.measureExtent, "change", () => this.drawMeasure())
    const escape = event => {
      if (event.key !== "Escape" || !panel.open) return
      event.preventDefault()
      event.stopImmediatePropagation()
      this.close()
    }
    appliance.listen(panel, "keydown", escape)
    appliance.listen(appliance.canvas, "keydown", escape, {capture:true})
  }

  capture() {
    this.entry ??= {pose: view(this.appliance.model.view), focus: this.summary}
  }

  sync(context) {
    const available = context.selected?.id === "ninth-perch" &&
      Boolean(context.native_iii?.receipt && context.standing?.holding)
    this.panel.hidden = !available

    if (this.packet && (!available || geometryKey(this.packet) !== geometryKey(context))) {
      this.reset(false)
      this.panel.open = false
    } else if (available && this.panel.open && packetKey(this.packet) !== packetKey(context)) {
      this.inFlight = null
      this.clearMeasure()
      this.request("read")
    }
  }

  refreshDraft() {
    if (!this.panel.open) return
    this.clearMeasure()
    this.inFlight = null
    this.request("read")
  }

  act(action) {
    if (action === "return") return this.close()
    if (action === "one" || action === "two") return this.regard(action)
    if (!this.reading) return

    const {record, frame, stringRevision, revision} = this.reading
    const guard = {frame:frame.identity, expected:revision}
    const input = {
      save: {...guard, locality:this.locality, digest:stringRevision},
      pending: {...guard, locality:"two", draft:record.two?.id},
      elect: {...guard, pending:record.pending?.id, receiver:record.pending?.preparedReceiver},
      confirm: {...guard, election:record.election?.id, receiver:record.election?.receiver,
        pin:record.election?.pinReference}
    }[action]
    this.request(action, input)
  }

  request(action, input = {}) {
    const {appliance} = this
    const context = appliance.context
    if (this.inFlight || this.panel.hidden || context?.selected?.id !== "ninth-perch") return
    this.packet = context
    this.inFlight = {context}
    const pending = this.inFlight
    const holding = context.selected.groundward?.folder?.id
    this.updateControls()
    appliance.sendPreference("at-rest-rooming-fashion", {
      action, holding, source:context.selected.source, ...input
    }, ({reading, refusal}) => {
      if (pending !== this.inFlight || !this.panel.open) return
      this.inFlight = null
      if (packetKey(context) !== packetKey(appliance.context)) {
        this.sync(appliance.context)
        return
      }
      if (refusal || !reading) {
        this.status.textContent = refusal || "Recover the current ROOMING Framing."
        this.updateControls()
        return
      }

      if (action === "rooming" || action === "pocketing") {
        const detail = action === "rooming" ?
          Object.keys(reading.framing).map(key => key.toUpperCase()).join(" and ") :
          reading.constituted.pocket
        this.correspondence.textContent = [reading.office, reading.room.id, detail].filter(Boolean).join(" · ")
      } else {
        this.reading = reading
        if (action === "poof") this.regard("two")
        this.render()
        if (this.measurePanel.open) this.requestMeasure()
        this.status.textContent = {
          save: `Locality ${this.locality.toUpperCase()} saved in ROOMING Framing.`,
          pending: "PENDING UN-BUTTONING appointed at locality TWO.",
          elect: "The particular Pocketing is elected for separate Confirmationing.",
          poof: reading.poofing
        }[action] || "ROOMING Framing is ready for the current String."
      }
      this.updateControls()
    })
  }

  regard(locality) {
    const current = this.reading?.frame?.[locality]
    if (!current) return
    this.locality = locality
    this.appliance.model.view.center.copy(new Vector3(...current.pointA))
    this.appliance.invalidate()
    this.render()
    this.updateControls()
  }

  render() {
    const {frame, record, road, standing, regarding, projectioning} = this.reading
    const zeros = Object.values(projectioning.reservedZeros)
    this.road.textContent = road.text
    this.road.title = road.placement
    this.scope.textContent = `${road.wall} · ${road.purchasing} · ${road.reciprocal}. ${standing.office} · ${regarding.office}. ` +
      zeros.map(({office, standing, arc, directions}) => {
        const reference = directions?.charts[this.appliance.aperture.dataset.view] ?? directions?.charts.A
        const bearing = direction => direction?.signedBearing == null ? "unavailable" : `${Number(direction.signedBearing.toFixed(6))}°`
        const signed = reference ? ` Source bearing ${bearing(reference.forward)} · reciprocal ${bearing(reference.reciprocal)}.` : ""
        return `${office} · ${standing}. ${arc.circle} · ${arc.office} THROUGH SIX.${signed}`
      }).join(" ")
    this.within.textContent = this.locality === "two" && record.two ?
      `FROM WITHIN · my saved TWO toward ${frame.two.address.join(", ")} · TURN ${frame.antecedent.turn} · Exact Return restores the entering Regard.` : ""
    this.pending.textContent = record.election?.tailComputation ?
      "Elected at TWO · separate Head and Tail comparisons closed · material Qualificationing held." :
      record.pending?.headComputation ? "TWO retains a closed Head comparison and prospective Tail address." :
      record.pending ? "Earlier pending String retained. Re-appoint PENDING UN-BUTTONING at TWO to close its Head comparison." :
      "Elect a saved String at TWO."
    this.saved.replaceChildren(...["one", "two"].flatMap(locality => {
      const title = document.createElement("dt")
      title.textContent = `Locality ${locality.toUpperCase()}`
      const text = document.createElement("dd")
      text.textContent = record[locality]?.text ?? "Awaiting Fashioning"
      if (record[locality]) text.title = record[locality].authored.descriptor?.label || "Local String"
      return [title, text]
    }))
    if (this.appliance.scene) {
      discard(this.layer)
      this.layer.add(stroke([frame.one.pointA, frame.two.pointA], 0x8ee5d2, {dashed:true}))
      this.layer.add(marker(frame[this.locality].pointA, 0xffd18b, 0.055))
      this.appliance.scene.add(this.layer)
      this.appliance.invalidate()
    }
  }

  requestMeasure() {
    if (!this.panel.open || !this.measurePanel.open || !this.reading) return
    this.clearMeasure()
    const {frame, stringRevision} = this.reading
    const {appliance} = this
    const context = appliance.context
    const request = this.measureRequest = {}
    this.measureStatus.textContent = "Reading the signed ROOMING…"
    const setting = this.measureSetting.value
    appliance.sendPreference("at-rest-rooming-fashion", {
      action: "measure",
      frame: frame.identity,
      digest: stringRevision,
      index: setting === "" ? null : Number(setting),
      holding: context.selected.groundward?.folder?.id,
      source: context.selected.source
    }, ({reading, refusal}) => {
      if (this.measureRequest !== request || packetKey(context) !== packetKey(appliance.context)) return
      this.measureRequest = null
      if (!reading) {
        this.measureStatus.textContent = refusal || "Elect the current signed ROOMING."
        return
      }
      this.measuring = reading
      this.renderMeasure()
    })
  }

  renderMeasure() {
    const reading = this.measuring
    if (!reading) return
    const ongoing = reading.acquired
    const interval = values => values?.map(extent).join(" → ") ?? "YELLOW"
    const retained = ongoing?.stringing_custody
    const material = ongoing
      ? `Acquired TURN ${ongoing.turn} · ${ongoing.material} · TERM ${ongoing.revision} · fashioned receipt interval ${interval(ongoing.interval)} · ${ongoing.road ?? "YELLOW"}` +
        (retained ? ` · ${retained.chaining.disposition} · ${retained.sourceLetter.cage} · ${retained.origin} → ${retained.reciprocal}` : "")
      : "No acquired receipt. Fashioned extent awaits the signed material TURN."
    if (reading.prepared_refusal) {
      this.measureStatus.textContent = `Material TURN ${reading.turn} · ${reading.prepared_refusal}`
      this.renderMeasureRows([["Actual material and fashioned extent", material], ...budgetRows(ongoing?.budget)])
      return
    }
    const chart = this.measureChart.value
    const places = reading.charts[chart]
    const condition = reading.projection.condition
    const degrees = reading.bearing
    const fraction = condition.humanFraction
    const tailFrom = reading.tail.preceding
    const opening = places.opening
    const [halfFrom, halfJoint, halfToward] = places.half
    const vector = (from, toward) => point(toward.map((value, axis) => value - from[axis]))
    this.measureStatus.textContent = `View ${chart} · material TURN ${reading.turn} · TERM ${reading.term} · ` +
      (reading.formation === null ? "Current signed reading." : "FOR INTERPOLATIONING · prepared trial. Relinquish with Exact Return.")
    const custody = reading.custody
    const landing = places.conditional_landing
    const froms = reading.two_froms
    const settings = reading.out_by_settings
    const resolution = reading.resolutioning
    const describe = course =>
      `${point(course.from)} → ${point(course.toward)} · ACROSS / UP BY / OUT BY ${point(course.components)} · ` +
      `Return ${point(course.return_from)} → ${point(course.return_toward)} ${point(course.return_components)} · physical length ${extent(course.length)}`
    const rows = [
      ["FROM STANDING · Road spatial chord", `${extent(reading.road.chord)} source extents · ${pair(places.road)}`],
      ["Developed String", `${extent(reading.road.developed)} sampled source extents · ${reading.road.source} · ${reading.road.registration}`],
      ["Projected incidence", `${reading.projection.incidence ?? "YELLOW"} · ${point(places.incidence)} · parameter ${extent(reading.projection.parameter)} · ${reading.road.receivingAddress?.join(" · ") ?? reading.pocket}`],
      ["Prepared Fashioning", `${extent(reading.projection.presented)} projected developed source extents · ${reading.projection.source} · selected fraction ${fraction ?? "awaiting election"}`],
      ["Closure-conditioned read", `Available difference ${extent(condition.available)} · prepared particularization ${extent(condition.particular)} · remainder ${extent(condition.remaining)} · reciprocal residual ${extent(condition.reciprocalResidual)}. Mounted closure maximum · YELLOW.`],
      ["Resolutioning", `${resolution.for_here} EX-TENTS FOR HERE · ${resolution.for_over_across} FOR OVER ACROSS · THROUGH ${resolution.through}. ` +
        `Prepared fraction ${extent(resolution.prepared_fraction)}. Supported accommodation held.`],
      ["Conditional LANDING", landing.intervals.map(section =>
        `${section.office} ${extent(section.extent)} · ${point(section.from)} → ${point(section.toward)}`).join("; ") +
        `. Station 24 stock margin ${extent(landing.boundary.nativeStation24.margin)}. ` +
        (landing.above.projectedContinuationAvailable ? "Projected continuation above closure is available. " : "Projected continuation is held. ") +
        "Occupied passage at Station 24 is refused."],
      ["Reserved Road interval", `${interval(reading.road.interval)} source extents · native Footing fraction ${reading.reservation_fraction} · ${reading.road.registration}`],
      ["Registered quarter opening", `${reading.opening_degrees}° · origin ${point(opening.origin)} · axis ${point(opening.axis)} · direction ${point(opening.from)} → ${point(opening.toward)} · ${reading.opening_source}`],
      ["Detached HALF comparison", `HALF FOR HERE ${vector(halfFrom, halfJoint)} · HALF FOR HERE FROM OVER ACROSS FROM HERE ${vector(halfJoint, halfToward)} · common point ${point(halfJoint)} · ${reading.half_source}`],
      ["Registered Groundward ZERO", `${point(places.zero)} · ${reading.zero_source} · signed chart inverse residual ${extent(reading.head.reciprocal_residual)}.`],
      ["Head comparison", `${extent(reading.head.chord)} source extents · ${pair(places.head)} · ${reading.head.source} · chart inverse residual ${extent(reading.head.reciprocal_residual)}`],
      ["Tail following the registered Head", `${pair(places.tail)} · ${reading.tail.source} · signed purchase ${extent(reading.tail.purchase?.[chart])}° · ${tailFrom ? `preceding TURN ${tailFrom.turn} · material ${tailFrom.material ?? "YELLOW"}.` : "Preceding acquired Head awaits its receipt."} Fitted PINNING YELLOW.`],
      ["FIFTH purchase inquiry", `${reading.purchasing.contact ? "Prepared Tail meets the finite receiver" : "Prepared finite Tail purchase refused"} · ${point(places.incidence)} · ${reading.purchasing.receiver} / ${reading.purchasing.address?.join(", ")} · ${reading.purchasing.source}. R62 mounted purchase · YELLOW.`],
      ["Stringing and Chaining · common signed occurrence", `TURN ${reading.turn} · TERM ${reading.term} · ${reading.pocket} · ${reading.accounts.stringing}. ${reading.accounts.chaining} · ${custody.chaining.disposition} · ${custody.sourceLetter.cage} · ${custody.origin} → ${custody.reciprocal}. ${custody.physicalRefusal}.`],
      ["Regarding bearing", `${degrees}° · ${reading.bearing_source}. NAV STEP elects a locality.`],
      ["Actual material and fashioned extent", material]
    ]
    if (froms) {
      const signed = froms.charts[chart]
      rows.unshift(["ROOMING Opening Slice", `${froms.rooming} · ${froms.opening_slice} · ${froms.pocket} · ${point(froms.address)}`],
        ["FROM OUT OF Traversaling Seat", `${describe(signed.seat)} · ${signed.seat.source}`],
        ["FROM OUT OF Ground FROM HERE", `${describe(signed.ground)} · ${signed.ground.source}`])
    }
    if (settings) {
      const signed = settings.charts[chart]
      rows.push(
        ["COB–Table reliable reference", `${describe(signed.reliable)} · Mounted purchase held.`],
        ["Table WHERE · outer rim sample 24", `${signed.table[0].source} · Prepared PIVOTING · occupied sliding held.`],
        ...signed.table.map(pose => [`Table ${pose.office} ${pose.tilt}°`,
          `Center ${point(pose.center)} · radius ${extent(pose.radius)} · Successive ${describe(pose.step)} · ` +
          `Accumulated ${point(pose.accumulated.components)} with Return ${point(pose.accumulated.return_components)}.`]),
        ["Pocketing WHERE", `${settings.source} · Opening ${settings.origin} ${point(settings.opening_address)} · ${signed.settings.length} source settings in this ROOMING.`],
        ...signed.settings.map(setting => [`Pocketing ${setting.ordinal} · phase ${setting.phase}`,
          `${setting.source} · Center ${point(setting.center)} · approach ${point(setting.bearing)} · axes ${setting.axes.map(point).join(" / ")} · ` +
          `finite local half spans ${point(setting.half_spans)} · Successive ${describe(setting.step)} · Accumulated ${point(setting.accumulated.components)} ` +
          `with Return ${point(setting.accumulated.return_components)}.`]),
        ["Elected address WHERE", `${settings.receiver} ${point(settings.address)} · local ${point(settings.native_ordinates)} · ` +
          `${signed.elected_address ? describe(signed.elected_address) : "Native correspondence held."} · ` +
          `Regarding ${settings.bearing}° · elected axes ${signed.receiving_axes.map(point).join(" / ")}.`],
        ["Projected Pointing TOWARD WHERE", `${describe(signed.pointing)} · ${reading.head.source} · Tail at receiver ${settings.finite_tail ?? "held"} · Supported Needle held.`])
      if (signed.collar) {
        const fitment = settings.receiving_fitment
        rows.push(["Collar to the elected Needle", `${describe(signed.collar)} · ${fitment.collar_source} · ` +
          `Collar inverse residual ${extent(fitment.collar_residual)} · Needle correspondence residual ${extent(fitment.needle_residual)}.`])
      }
    }
    const wedging = reading.inaugural_wedging
    if (wedging) {
      const signed = wedging.charts[chart]
      const successor = wedging.succeeding_confirmation
      rows.push(
        ["Inaugural WEDGING · signed ancestry", `Inherited HERE triangle ${pair(signed.triangle)} · prism thickness ${extent(wedging.trial.thickness)}. ` +
          `Seat ${point(signed.seat)} · posterior stock edge ${pair(signed.posterior_edge)} · hip references ${pair(signed.hips)}. ` +
          `Sacral PITTONING ${describe(signed.pittoning)} · Gallery threshold ${point(signed.threshold)} · ` +
          `Sounding Cup ${point(signed.cup)}. Mounted ancestry held.`],
        ["Ordered locative confirmation", `First occasion ${wedging.first_confirmation}. ` +
          (successor ? `Successor ${successor.source} ${point(successor.address)} · occasion ${successor.occasion}.` : "Succeeding confirmation held.")])
    }
    const setoff = reading.projectioning_setoff
    rows.push(["Table Projectioning reference", `Faces ${point(setoff.table_interval)} · thickness ${extent(setoff.table_thickness)} · ` +
      `structural rise ${extent(setoff.structural_rise)} · finished rise ${extent(setoff.finished_rise)} · difference ${extent(setoff.rise_difference)} · ` +
      `shortfalls ${point(setoff.shortfalls)} · midpoint ${extent(setoff.midpoint)} · offsets ${point(setoff.offsets)} · ` +
      `intermediate level ${extent(setoff.intermediate_level)}. Mounted centerline held.`])
    const purchases = reading.paired_projectioning
    if (purchases) {
      const signed = purchases.charts[chart]
      const purchase = (label, course) => [label, course ?
        `${describe(course)} · ${course.source} · native heights ${point(course.native_height)} · ` +
        `Table height gap ${extent(course.table_height_gap)} · Valve height gap ${extent(course.valve_height_gap)}.` :
        "Exact terminal segment held."]
      rows.push(
        purchase(".01 HERE · authored Road", signed.here),
        purchase(".01 OVER ACROSS · filed Glass", signed.over_across),
        ["Resolutioning THROUGH .04", `Scalar divisions ${point(purchases.scalar_partition)} · ` +
          `purchase terminal separation ${extent(purchases.terminal_separation)} · total Table-normal extent ${extent(purchases.total_table_normal_extent)} · ` +
          `mounted accommodation held.`],
        ["Valve closure on the filed rail", `${purchases.valve_rail_source.join(" → ")} · ${pair(signed.valve_rail)} · ` +
          `forward ${point(signed.valve_cuts.map(cut => cut.forward))} · ` +
          `Return ${point(signed.valve_cuts.toReversed().map(cut => cut.returning))} · ` +
          `occupied Pan interval ${point(purchases.pan_rail_interval)}.`])
      if (signed.upstanding_to_collar) {
        rows.push(["UPSTANDING sample to elected Collar", `${describe(signed.upstanding_to_collar)} · Occupied Valve exit and Collar entry held.`])
      }
    }
    rows.push(...pretendMissRows(reading.pretend_miss, chart, {point, extent, describe}))
    rows.push(...budgetRows(reading.budget), ...budgetRows(ongoing?.budget))
    this.measurePanel.querySelector("[data-rooming-circuit]")?.remove()
    const circuit = reading.seated_circuit
    if (circuit) {
      const signed = circuit.charts[chart]
      this.measureValues.before(circuitDrawing(signed, chart))
      const crossings = trace => trace.length ? trace.map(hit =>
        `${point(hit.point)} · station ${extent(hit.station)} · Return ${extent(hit.return_station)} · ${hit.finite ? "finite face" : "plane only"}`).join(" / ") : "No transverse segment intersection."
      rows.push(
        ["Seated circuit from Groundward ZERO", `Elected ${circuit.pocket} ${point(circuit.address)} · TURN ${circuit.turn} · ${circuit.bearing_source}.`],
        ...signed.places.map(place => [place.id, `${point(place.point)} · from G ${point(place.offset)} · ${place.source}`]),
        ["Surveyed Gallery bearings", signed.approaches.map(room => `${room.id} ${point(room.bearing)}${room.elected ? " elected" : ""}`).join(" / ")],
        ["Furnished Road SEAM comparison", `${crossings(signed.road_crossings)} · ${circuit.seam_source}`],
        ["Workshop SEAM comparison", crossings(signed.workshop_crossings)],
        ...signed.longhouse_crossings.map(row => [`Archived Longhouse · ${row.face}`, crossings(row.crossings)]),
        ["Longhouse to ROUNDABOUT", `Signed level ${extent(circuit.longhouse.level.fromLonghouse)} · ` +
          `Return ${extent(circuit.longhouse.level.inverse)} · Actual occupied passage held.`])
    }
    this.renderMeasureRows(rows)
    this.drawMeasure()
  }

  renderMeasureRows(rows) {
    this.measureValues.replaceChildren(...rows.flatMap(([label, value]) => {
      const title = document.createElement("dt")
      title.textContent = label
      const item = document.createElement("dd")
      item.textContent = value
      return [title, item]
    }))
  }

  drawMeasure() {
    const {appliance, measureLayer} = this
    discard(measureLayer)
    const points = this.measuring?.charts?.A[this.measureExtent.value]
    if (points && appliance.scene) {
      measureLayer.add(stroke(points, 0xffce8b, {dashed: true}))
      appliance.scene.add(measureLayer)
    }
    appliance.invalidate()
  }

  clearMeasure() {
    this.measuring = this.measureRequest = null
    this.measureValues.replaceChildren()
    this.measurePanel.querySelector("[data-rooming-circuit]")?.remove()
    this.measureStatus.textContent = ""
    this.measureLayer.removeFromParent()
    this.drawMeasure()
  }

  updateControls() {
    const {record, stringRevision} = this.reading || {}
    const live = Boolean(record && !this.inFlight)
    const enabled = {
      one: live, poof: live && !!record.one && this.locality === "one",
      two: live && !!record.two, save: live && !!stringRevision,
      pending: live && this.locality === "two" && !!record.two,
      elect: live && !!record.pending?.headComputation, confirm: live && !!record.election,
      rooming: live, pocketing: live, return: true
    }
    for (const [action, button] of this.controls) button.disabled = !enabled[action]
  }

  close() {
    const focus = this.entry?.focus
    this.reset()
    this.panel.open = false
    focus?.focus({preventScroll:true})
  }

  reset(restore = true) {
    if (restore && this.entry && this.appliance.model) this.appliance.model.view = this.entry.pose
    this.layer.removeFromParent()
    discard(this.layer)
    this.appliance.invalidate()
    this.clearMeasure()
    this.measurePanel.open = false
    for (const control of [this.measureChart, this.measureExtent, this.measureSetting]) control.selectedIndex = 0
    this.reading = this.inFlight = this.packet = this.entry = null
    this.locality = "one"
    this.saved.replaceChildren()
    for (const element of [this.status,this.road,this.scope,this.pending,this.within,this.correspondence]) element.textContent = ""
    this.updateControls()
  }
}
