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
    this.support = false
    this.pressed = false
    this.pedalStatus = null
    if (source.mode === "gauge") {
      this.gauge = {address: 12, pivot: 0, refusal: false, reciprocal: false, fraction: "held", ...priorGauge}
    }
    this.draw()
  }

  view() {
    if (this.gauge) return [[7.1,4.8,0.2], [3.7,2.4,-2.5]]
    if (this.source.mode === "tables") return [[9,7,8], [3,3,-1.6]]
    if (this.source.mode === "toy") return [[6,4.3,2], this.source.rail.station.point]
    return [[4.1,1.8,-1.8], this.source.pedal.contact.point]
  }

  pivot(table, direction) {
    this.table = table
    this.pivots[table] = Math.max(-1, Math.min(1, this.pivots[table] + direction))
    this.draw()
  }

  reciprocal() {
    this.side = this.side === "A" ? "B" : "A"
  }

  gaugeAction(action) {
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

  appointSupport() {
    this.support = !this.support
    this.pedal("cancel")
  }

  pedal(action) {
    if (action === "press") {
      this.pressed = this.support
      this.pedalStatus = this.support ? "PRETEND Pedal at its finite Seat Pan contact." :
        "Elect the opposite Foot support comparison before pressing the PRETEND Pedal."
    } else {
      this.pressed = false
      this.pedalStatus = action === "release" ? "Pedal released to its exact prior point." : null
    }
    this.draw()
  }

  draw() {
    discard(this.group)
    const {mode, rail, tables, seam, pedal, gauge, from_here: origin} = this.source
    this.group.add(marker(origin, gold, .055))
    if (mode === "gauge") {
      const {station, finite} = this.gaugeReading()
      this.group.add(stroke([gauge.perch.origin, gauge.perch.eighth_reference], mint, comparison),
        stroke(gauge.perch.readable.corners, mint, outlined),
        stroke(gauge.half.a, stock), stroke([finite.from, finite.point], finite.interior ? mint : blocked),
        marker(finite.point, finite.interior ? mint : blocked, .045))
      for (const reading of station.readings) this.group.add(stroke([reading.from, reading.toward], gold))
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
    } else {
      const {from, toward, point} = pedal.contact
      this.group.add(stroke([from, toward], gold, comparison), marker(point, blocked, .025),
        marker(this.pressed ? toward : from, gold, .045),
        new THREE.Box3Helper(new THREE.Box3(...pedal.opposite_support.bounds.map(p => new THREE.Vector3(...p))),
          this.support ? mint : stock))
    }
  }

  marks() {
    const {mode, rail, tables, pedal, gauge} = this.source
    if (mode === "gauge") return [[gauge.section[0], "Oscillationing Airiness Gauge"],
      [gauge.perch.origin, "NINTH · EIGHTH reciprocal Bearing"]]
    if (mode === "toy") return [[rail.station.point, "RAIL LINE · THREE"], [rail.seat.anchor, rail.seat.inscription]]
    if (mode === "tables") return Object.entries(tables).map(([id, table]) =>
      [table.pivots[this.pivots[id]].target, `XT TOWARD YT · ${table.label}`])
    const bounds = pedal.opposite_support.bounds
    const axle = bounds[0].map((value,i) => (value + bounds[1][i]) / 2)
    return [[this.pressed ? pedal.contact.toward : pedal.contact.from, "RE-STEPPING Pedal · PRETEND"],
      [axle, pedal.opposite_support.label]]
  }

  read() {
    const {mode, held, rail, tables, pedal, gauge, angle} = this.source
    if (mode === "gauge") {
      const {station, finite, variance} = this.gaugeReading()
      const signed = this.gauge.reciprocal ? gauge.b : gauge.a
      const number = value => value == null ? "awaits election" : Number(value.toFixed(9))
      const extent = variance ? ` SEVENTH prospective. Chord ${number(variance.three.reliable)}, ` +
        `developed ${number(variance.four.developed)}, furnished ${number(variance.particular)}, ` +
        `remaining ${number(variance.remaining)}.` : " SEVENTH awaits a signed authored Road."
      return {mode, held, gauge, controls: {...this.gauge}, station, finite, signed, variance,
        status: `A04 ${station.address + 1}/25 · X pivot ${this.gauge.pivot}°. ` +
          "THREE held Table · FOUR comparison · SIX Reliable Reference. " +
          `${this.gauge.reciprocal ? "B" : "A"} horizontal ${coordinates(signed.horizontal)}, ` +
          `vertical ${coordinates(signed.vertical)}. ` +
          (finite.interior ? "Finite Seat-back incidence in the prepared section." : "Refusal outside the finite Seat-back face.") +
          extent}
    }
    if (mode === "toy") {
      return {mode, held, rail, status: `RAIL LINE · ${rail.station.ordinal} · ${rail.station.office}. ` +
        `From NINTH through ${coordinates(rail.station.point)} toward the Table at ${coordinates(rail.table.point)}. ` +
        "Traversaling Seat Inscriptioning is on NINTH. The fitted Rail transfer remains open."}
    }
    if (mode === "tables") {
      const table = tables[this.table]
      const regard = table.pivots[this.pivots[this.table]]
      const displayed = this.side === "A" ? regard.target : regard.reciprocal
      const monitorStop = this.monitorStop(regard)
      return {mode, held, tables, angle, pivots: {...this.pivots}, selected: this.table, side: this.side,
        monitorStop,
        status: `${table.label} · ${regard.hit?.inside && regard.hit.parameter > 0 ? "finite Eye aim" : "Eye aim refuses"} ` +
          `${this.side} ${coordinates(displayed)}.${this.side === "B" ? " Reciprocal reading of the displayed A geometry." : ""} ` +
          `Independent Light ${table.light?.inside && table.light.parameter > 0 ?
            "meets the comparison face" : "has no forward finite hit"}. ` +
          (monitorStop ? "The Eye comparison stops at the opaque Monitor. " : "") +
          "Both Table charts hold their source geometry."}
    }
    return {mode, held, pedal, support: this.support, pressed: this.pressed,
      point: this.pressed ? pedal.contact.toward : pedal.contact.from,
      status: `${this.pedalStatus ?? "PRETEND RE-STEPPING Pedal."} Opposite Foot rest at the Square Axle is a support comparison. ` +
        "Mounted Foot contact and consequential receipt remain open."}
  }

  destroy() {
    this.group.removeFromParent()
    discard(this.group)
  }
}
