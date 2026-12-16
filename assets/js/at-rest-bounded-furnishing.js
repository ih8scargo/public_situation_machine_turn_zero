import * as THREE from "three"
import {discard, marker, stroke} from "./at-rest-architecture"
import {fountainGaugeGeometry} from "../../docs/architecture/inspectioning/one-working-machine/fountain-geometry.mjs"

const gold = 0xf2cc85
const mint = 0x73b3aa
const stock = 0x889eb4
const blocked = 0xf58f7d
const outlined = {closed: true}
const comparison = {dashed: true}
const coordinates = point => point.map(value => Number(value.toFixed(6))).join(" / ")
const vector = point => new THREE.Vector3(...point)

export function changeGauge(state, action) {
  if (action === "down") state.address = Math.max(0, state.address - 1)
  else if (action === "up") state.address = Math.min(24, state.address + 1)
  else if (action === "pivot-back") state.pivot = Math.max(0, state.pivot - 15)
  else if (action === "pivot") state.pivot = Math.min(90, state.pivot + 15)
  else if (action === "bearing") { state.reciprocal = !state.reciprocal; state.refusal = false }
  else if (action === "refusal") state.refusal = !state.refusal
  else if (action === "return") Object.assign(state, {address: 12, pivot: 0, refusal: false, reciprocal: false})
}

export class BoundedFurnishing {
  constructor(source, priorGauge) {
    this.source = source
    this.group = new THREE.Group()
    this.pivots = {xt: 0, yt: 0}
    this.table = "xt"
    this.side = "A"
    this.tableStation = null
    this.tableUp = false
    if (source.mode === "gauge") {
      this.gauge = {address: 12, pivot: 0, refusal: false, reciprocal: false, fraction: "held", ...priorGauge}
    }
    this.draw()
  }

  view() {
    if (this.offset) {
      const path = this.source.resolution.charts.A
      const target = this.step === 3 ? path.five[0] : this.step === 4 ? path.toward_here[1] :
        path.rail[this.step]?.point ?? this.offset.signed.A.four
      return [[4.5, 15, 1], target]
    }
    if (this.gauge) return [[7.1,4.8,0.2], [3.7,2.4,-2.5]]
    if (this.source.mode === "tables") return [[9,7,8], [3,3,-1.6]]
    return [[6,4.3,2], this.source.rail.station.point]
  }

  pivot(table, direction) {
    this.table = table
    this.pivots[table] = Math.max(-1, Math.min(1, this.pivots[table] + direction))
    this.draw()
  }

  reciprocal() {
    this.side = this.side === "A" ? "B" : "A"
  }

  tableRegard(station, up = false) {
    this.tableStation = station
    this.tableUp = up
    this.draw()
    const course = this.source.course
    if (station === "table") return [up ? course.camera.up_right : course.camera.start, course.camera.pivot]
    const target = {door: course.door.threshold, four: course.xt[1], within: course.pocket.center}[station]
    return target && [vector(target).add(new THREE.Vector3(2, 1.3, 3)).toArray(), target]
  }

  gaugeAction(action) {
    this.notice = ""
    if (["roof", "roof-return", "return"].includes(action)) this.step = undefined
    if (["resolve","five","seven"].includes(action)) {
      const next = (this.step ?? -1) + 1
      if (!this.offset || action !== ["resolve","resolve","resolve","five","seven"][next]) {
        this.notice = "Elect a roof, then EIGHT, SIX, FOUR, FIVE and SEVEN in order. Standing retained. "
        return
      }
      this.step = next
    }
    if (action === "roof") {
      if (!this.offset) this.heldGauge = {...this.gauge}
      const rows = this.source.roof
      this.offset = rows[(rows.indexOf(this.offset) + 1) % rows.length]
    }
    if (action === "roof-return" || action === "return") {
      if (action === "roof-return" && this.heldGauge) Object.assign(this.gauge, this.heldGauge)
      this.heldGauge = undefined
      this.offset = undefined
    }
    if (action === "half" || action === "full") this.gauge.fraction = action
    else changeGauge(this.gauge, action)
    if (action === "return") this.gauge.fraction = "held"
    this.draw()
  }

  gaugeReading() {
    const {address, pivot, refusal, reciprocal, fraction} = this.gauge
    const {station, returnInspection} = fountainGaugeGeometry(pivot, address)
    const finite = refusal ? returnInspection.raisedControl :
      reciprocal ? returnInspection.fromTwo : returnInspection.fromThere
    return {station, finite, variance: this.source.gauge.readings?.[fraction] ?? null}
  }

  monitorStop(regard) {
    const eye = vector(regard.eye)
    const extent = vector(regard.target).sub(eye)
    const ray = new THREE.Ray(eye, extent.clone().normalize())
    const stock = new THREE.Box3(...this.source.monitor.map(vector))
    const hit = ray.intersectBox(stock, new THREE.Vector3())
    if (hit && hit.distanceTo(eye) < extent.length() - 1e-9) return hit.toArray()
    return null
  }

  draw() {
    discard(this.group)
    const {mode, rail, tables, seam, gauge, from_here: origin} = this.source
    this.group.add(marker(origin, gold, .055))
    if (mode === "gauge") {
      if (this.offset) {
        if (this.step !== undefined) {
          const {rail, five, seven, toward_here, held} = this.source.resolution.charts.A
          const stations = rail.map(s => s.point)
          this.group.add(stroke(stations,stock), marker(stations[Math.min(this.step,2)],gold,.085))
          if (this.step >= 3) this.group.add(stroke(five, mint, comparison), marker(five[0],mint,.07))
          if (this.step === 4) this.group.add(stroke(seven, gold), marker(held,gold,.07),
            stroke(toward_here,mint,comparison), marker(toward_here[1],mint,.07))
        }
        for (const row of this.source.roof) {
          const {six, four} = row.signed.A
          const active = row === this.offset
          this.group.add(stroke([six, four], active ? gold : stock),
            marker(four, active ? gold : stock, active ? .09 : .04))
        }
      }
      const {station, finite} = this.gaugeReading()
      this.group.add(stroke([gauge.perch.origin, gauge.perch.eighth_reference], mint, comparison),
        stroke(gauge.perch.readable.corners, mint, outlined),
        stroke(gauge.half.a, stock), stroke([finite.from, finite.point], finite.interior ? mint : blocked),
        marker(finite.point, finite.interior ? mint : blocked, .045))
      for (const reading of station.readings) this.group.add(stroke([reading.from, reading.toward], gold))
      const regarding = gauge.table_regarding
      this.group.add(stroke(regarding.bar.endpoints, gold),
        stroke([regarding.table, regarding.cob_up_upon], mint),
        stroke([regarding.regarding_from_here, regarding.table], mint, comparison))
      for (const position of regarding.transverse_frame.positions)
        this.group.add(marker(position.native, gold, .033))
      for (const section of regarding.eighth_seam.sections)
        this.group.add(stroke(section.path, mint, comparison), marker(section.native, mint, .034))
      if (regarding.out_about)
        this.group.add(stroke([regarding.cob_up_upon, regarding.out_about], mint, comparison))
    } else if (mode === "toy") {
      this.group.add(stroke(rail.sight, mint, comparison), marker(rail.station.point, mint, .065),
        marker(rail.table.point, gold, .055), marker(rail.seat.anchor, gold, .04),
        stroke(rail.seat.half, gold, comparison))
    } else if (mode === "tables") {
      this.group.add(stroke(seam, gold))
      for (const [id, table] of Object.entries(tables)) {
        const optical = table.pivots[this.pivots[id]]
        const ink = id === "xt" ? mint : gold
        const stop = this.monitorStop(optical)
        this.group.add(stroke(table.corners, ink, outlined),
          stroke([optical.eye, stop ?? optical.target], ink, comparison), marker(optical.target, ink, .055))
        if (stop) this.group.add(marker(stop, blocked, .04))
      }
      const {course} = this.source
      if (this.tableStation === "door")
        this.group.add(stroke(course.door.points, mint, outlined), marker(course.door.threshold, gold, .045))
      if (this.tableStation === "four")
        this.group.add(stroke(course.four, mint, outlined), stroke(course.xt, gold))
      if (this.tableStation === "within")
        this.group.add(stroke(course.pocket.corners, mint, outlined), stroke(course.door.tablePath, gold))
      if (this.tableStation === "table") {
        this.group.add(stroke(course.table.corners, mint, outlined), marker(course.table.center, mint, .045),
          marker(course.head.point, gold, .045), stroke([course.tail.from, course.pocket.center], gold, comparison))
        if (this.tableUp) {
          for (const support of course.supports)
            this.group.add(marker(support, gold, .045), stroke([support, [support[0], support[1] - .36, support[2]]], gold, comparison))
          this.group.add(stroke(course.xt, mint))
        }
      }
    }
  }

  marks() {
    const {mode, rail, tables, gauge} = this.source
    // As in draw(), locate the active Rail station in the native A frame.
    // The reciprocal chart is reported separately, never double-transformed.
    if (mode === "gauge" && this.offset && this.step !== undefined) {
      const leg = this.source.resolution.charts.A
      const station = leg.rail[Math.min(this.step, 2)]
      return [[station.point, "WITH THIS ONE RAIL LINE standing up FROM XT TO XT"],
        [gauge.table_regarding.bar.center, "Oscillationing Airiness Gauge"]]
    }
    if (mode === "gauge") return [[gauge.table_regarding.bar.center, "Oscillationing Airiness Gauge"],
      [gauge.section[0], "Prepared Seat-back comparison"]]
    if (mode === "toy") return [[rail.station.point, "RAIL LINE · THREE"], [rail.seat.anchor, rail.seat.inscription]]
    return Object.entries(tables).map(([id, table]) =>
      [table.pivots[this.pivots[id]].target, `XT TOWARD YT · ${table.label}`])
  }

  read() {
    const {mode, held, rail, tables, gauge, angle} = this.source
    if (mode === "gauge") {
      const {station, finite, variance} = this.gaugeReading()
      const signed = this.gauge.reciprocal ? gauge.b : gauge.a
      const number = value => value == null ? "awaits election" : Number(value.toFixed(9))
      const extent = variance ? ` SEVENTH prospective. Chord ${number(variance.three.reliable)}, ` +
        `developed ${number(variance.four.developed)}, furnished ${number(variance.particular)}, ` +
        `remaining ${number(variance.remaining)}.` : " SEVENTH awaits a signed authored Road."
      const regarding = gauge.table_regarding
      const positions = regarding.transverse_frame.positions.map(position =>
        `${position.office} ${coordinates(this.gauge.reciprocal ? position.reciprocal : position.native)}`).join(" · ")
      const sections = regarding.eighth_seam.sections.map(section =>
        `${section.extent} ${coordinates(this.gauge.reciprocal ? section.reciprocal : section.native)}`).join(" · ")
      const optics = regarding.optical_origins
      const elevation = optics.elevation
      const tail = regarding.tail
      const priorEye = tail.prepared_eye_projection
      const tailRead = tail.directed_prospect ?
        `Prepared Tail ${coordinates(tail.directed_prospect.point)} · comparative Point of Purchasing ${tail.point_of_purchasing ? coordinates(tail.point_of_purchasing) : "awaits finite purchase"}. ` +
        `Signed purchase angle ${tail.signed_purchase?.[this.gauge.reciprocal ? "B" : "A"]?.toFixed(6) ?? "awaits a directed comparison"}.` :
        `Held Tail reference ${coordinates(tail.held_tail.center)}.`
      const closing = tail.closing.comparativeEnd ?
        `Prepared YT closing comparison ${coordinates(tail.closing.comparativeEnd)}.` :
        `YT closing ${tail.closing.standing}. ${tail.closing.refusal ?? ""}`
      const recorded = tail.recorded_tail_to_eye ?
        ` Recorded Tail ${coordinates(tail.acquired_pinning)} to prior Eye ${coordinates(tail.recorded_previous_eye)} · difference ${coordinates(tail.recorded_tail_to_eye)}.` : ""
      const row = this.offset
      const offset = row?.signed[this.gauge.reciprocal ? "B" : "A"]
      const roof = row ? `UP OVER · ${row.label} · ${row.face} ↔ ${row.opposite} · ${row.interface}. ` +
        `SIX → FOUR ${coordinates(offset.delta)} · inverse ${coordinates(offset.reverse)}. ` +
        `Lower NINTH ${offset.ninth.map(hit => number(hit.parameter)).join(" / ")} · ` +
        (offset.ninth.every(hit => hit.parameter < 0) ? "behind Eye" : "outside opening") +
        `. Finite Wall miss ${number(offset.forward.parameter)} · reverse ${number(offset.backward.parameter)}. No mounted receiver. ` : ""
      const route = this.source.resolution
      const side = this.gauge.reciprocal ? "B" : "A"
      const leg = route.charts[side]
      let resolution = this.notice || ""
      const step = this.step
      if (step !== undefined) {
        const rail = leg.rail[Math.min(2, step)]
        resolution += side + " · " + rail.id + " · " + coordinates(rail.point) + " · " + rail.office + ". "
        if (step === 3) resolution += "FIVE THROUGH FOUR TOWARD THREE · " + leg.five.map(coordinates).join(" → ") +
          (route.direct ? ". " : ". Direct sightline refused. ")
        if (step === 4) resolution += "SEVEN · FROM held " + coordinates(leg.held) + " · Bar " + route.station +
          " (" + route.degrees + "°) · YT TOWARD YT TOWARD HERE " + leg.toward_here.map(coordinates).join(" → ") +
          (route.bar_contact ? ". ON-ON contact retained. " : ". Prepared comparison without ON-ON purchase. ")
      }
      return {mode, held, gauge, offset: row, step, resolution: step !== undefined ? route : undefined, controls: {...this.gauge}, station, finite, signed, variance,
        status: resolution + roof + `A04 ${station.address + 1}/25 · X pivot ${this.gauge.pivot}°. ` +
          "THREE held Table · FOUR comparison · SIX Reliable Reference. " +
          `${this.gauge.reciprocal ? "B" : "A"} horizontal ${coordinates(signed.horizontal)}, ` +
          `vertical ${coordinates(signed.vertical)}. ` +
          (finite.interior ? "Finite Seat-back incidence in the prepared section." : "Refusal outside the finite Seat-back face.") +
          extent + ` Gimbalizingingable Pivoting ON-ON Bar across the PIT · XT TO XT. ${regarding.what_for} Transverse frame · ${positions}. ` +
          `EIGHTH S-E-A-M ${regarding.eighth_seam.phase}° · ${sections}. ` +
          `Shared .63 · Eye ${coordinates(optics.eye)} · Pointing Purchase ${coordinates(optics.pointing_purchase)} · Main Projectioning ${coordinates(optics.main_projectioning)}. ` +
          `${elevation.prepared}° PRETEND · ${elevation.appointed_seventh}° Resolutioned SEVENTH. ${tailRead} ` +
          closing + recorded + ` Prepared prior Eye in successor chart ${coordinates(priorEye.signed_chart)} · receiver projection ${coordinates(priorEye.projected)}.` +
          " The same-occasion Tail projection to the prior Eye awaits Qualificationing."}
    }
    if (mode === "toy") {
      return {mode, held, rail, status: `RAIL LINE · ${rail.station.ordinal} · ${rail.station.office}. ` +
        `From NINTH through ${coordinates(rail.station.point)} toward the Table at ${coordinates(rail.table.point)}. ` +
        "Traversaling Seat Inscriptioning is on NINTH. The fitted Rail transfer remains open."}
    }
    const table = tables[this.table]
    const regard = table.pivots[this.pivots[this.table]]
    const displayed = this.side === "A" ? regard.target : regard.reciprocal
    const monitorStop = this.monitorStop(regard)
    return {mode, held, tables, angle, pivots: {...this.pivots}, selected: this.table, side: this.side,
      monitorStop, tableStation: this.tableStation, tableUp: this.tableUp, course: this.source.course,
      status: `${table.label} · ${regard.hit?.inside && regard.hit.parameter > 0 ? "finite Eye aim" : "Eye aim refuses"} ` +
        `${this.side} ${coordinates(displayed)}.${this.side === "B" ? " Reciprocal reading of the displayed A geometry." : ""} ` +
        `Independent Light ${table.light?.inside && table.light.parameter > 0 ?
          "meets the comparison face" : "has no forward finite hit"}. ` +
        (monitorStop ? "The Eye comparison stops at the opaque Monitor. " : "") +
        "Both Table charts hold their source geometry."}

  }

  destroy() {
    this.group.removeFromParent()
    discard(this.group)
  }
}
