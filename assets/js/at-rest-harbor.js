import * as THREE from "three"
import {describeSampledOutline, discard, marker, measureSampledOutline, stroke} from "./at-rest-architecture"

const ink = {sight: 0x83c6d2, light: 0xf4bc77, reference: 0xb0b8d8, blocked: 0xf18c79}
const outline = {closed: true}
const comparison = {dashed: true}

export class HarborRegarding {
  constructor(source) {
    this.source = source
    this.group = new THREE.Group()
    this.section = "five"
    this.side = "A"
    this.station = "clear"
    this.receiver = "both"
    this.hold = "from"
    this.draw()
  }

  control(action, value) {
    if (action === "harbor-panel") this.section = value
    if (action === "side") this.side = this.side === "A" ? "B" : "A"
    if (action === "bellows-hold") this.hold = value
    if (action === "bellows-station" && this.hold !== "through") this.station = value
    if (action === "bellows-receiver" && this.hold !== "toward") this.receiver = value
    this.draw()
  }

  view() {
    if (this.section === "bellows") return [[10, 7, 6], [4.5, 3.4, -1.035]]
    if (this.section === "rail") return [[5.3, 3.3, -4.9], [3, 1.9, -2.2]]
    return this.side === "A" ? [[3.6, 2.5, -4.45], [5, 2.5, -1.8]] : [[8.2, 4, .2], [5.4, 2.6, -2.4]]
  }

  draw() {
    const group = this.group
    discard(group)
    const {harbor, bellows, rail} = this.source
    if (this.section === "bellows") {
      const station = bellows[this.station]
      group.add(stroke(station.sight, ink.sight), stroke(station.section, ink.reference),
        stroke(station.opening, station.nativeOcclusion ? ink.blocked : ink.light))
      if (this.station === "blocked")
        group.add(stroke(bellows.clear.opening, ink.reference, comparison))
      for (const name of this.receiver === "both" ? ["eight","six"] : ["six"])
        group.add(stroke(bellows.sections[name], name === "eight" ? ink.reference : ink.sight, outline))
      if (this.receiver === "six-four") group.add(stroke(harbor.four.face, ink.light, comparison))
      group.add(stroke(bellows.outer_rim.endpoints, ink.light))
      if (station.nativeOcclusion) group.add(marker(station.nativeOcclusion, ink.blocked, .06))
      return
    }

    if (this.section === "rail") {
      group.add(stroke(rail.seat_back, ink.light, outline), stroke(rail.cross, ink.sight),
        stroke(rail.working_seam, ink.reference), stroke(rail.tongue.footing, ink.reference))
      const shaft = rail.tongue.needle.shaft
      if (shaft?.length) group.add(stroke(shaft, ink.light, comparison))
      group.add(stroke(rail.prepared_front, ink.reference, outline), stroke(rail.prepared_back, ink.reference, outline))
      rail.prepared_front.forEach((corner, i) => group.add(stroke([corner, rail.prepared_back[i]], ink.reference)))
      return
    }

    const [from, toward] = harbor.gauge.section
    const [start, end] = harbor.gauge.seat_back
    const incidence = t => from.map((value, axis) => value + t * (toward[axis] - value))
    group.add(stroke(this.side === "A" ? harbor.r59 : harbor.reverse, ink.reference),
      stroke(harbor.four.face, ink.sight, outline), marker(harbor.four.center.point, ink.sight),
      marker(harbor.four.off_face.point, ink.blocked), stroke(harbor.gauge.section, ink.sight),
      stroke([incidence(start), incidence(end)], ink.blocked),
      stroke([harbor.ninth.eye.from, harbor.ninth.eye.toward], ink.sight),
      stroke([harbor.ninth.light.from, harbor.ninth.light.toward], ink.light),
      stroke([harbor.ninth.from, harbor.sacrum], ink.reference, comparison),
      stroke(harbor.hips, ink.reference))
    for (const point of harbor.r59) group.add(marker(point, ink.sight))
  }

  read() {
    const {source, harbor, rail, bellows} = this.source
    const mode = "harbor"
    if (this.section === "bellows") {
      const sample = bellows[this.station]
      const blocked = sample.nativeOcclusion
      const rim = this.side === "A" ? bellows.outer_rim.endpoints : bellows.outer_rim.reciprocal
      const monitor = blocked ? ` Monitor A [${blocked.map(value => value.toFixed(6)).join(", ")}].` : ""
      const referenceMeasure = measureSampledOutline(bellows.clear.opening)
      const electedMeasure = measureSampledOutline(sample.opening)
      return {mode, source, section: this.section, hold: this.hold, station: sample.index,
        from: sample.sight[0], through: sample.reference, receiver: this.receiver,
        angle: sample.angle, side: this.side, clear: !blocked, blocked, rim, outer_rim: bellows.outer_rim, four_join: bellows.four_join,
        opening_comparison: {source: bellows.source, clear: bellows.clear.opening, elected: sample.opening,
          reference_measure: referenceMeasure, elected_measure: electedMeasure},
        status: `Bellows ${sample.angle}° · holding ${this.hold.toUpperCase()} · ` +
          (blocked ? "Monitor refusal. Elected 12° opening (solid) and 0° reference (dashed). " :
            "Clear 0° opening (solid). ") +
          `Elected opening · ${describeSampledOutline(electedMeasure)}. ` +
          (blocked ? `0° reference · ${describeSampledOutline(referenceMeasure)}. ` : "") +
          (this.receiver === "six-four" ? "SIX and the source FOUR comparison retain separate frames. " : "EIGHT/SIX are prepared sections. ") +
          `Filed EIGHT rim · View ${this.side} · ${rim.map(point => `[${point.map(value => value.toFixed(6)).join(", ")}]`).join(" → ")} · ${bellows.outer_rim.source}.${monitor} ` +
          "Outer-rim WEDGING, Bar coupling and SIX/FOUR fit · YELLOW."}
    }
    if (this.section === "rail") {
      return {mode, source, section: this.section, side: this.side, rail,
        order: this.side === "A" ? ["FROM HERE","TOWARD HERE"] : ["TOWARD HERE","FROM HERE"],
        status: "KNOTTING RAIL · inherited Stitching below the Cross · PENDING UN-BUTTONING. " +
          "Seat-back and native Tongue references are available. The mount, occupied passage and exchange remain open."}
    }
    return {mode, source, section: this.section, side: this.side,
      five: this.side === "A" ? harbor.r59 : [...harbor.b].reverse(),
      order: this.side === "A" ? ["FIVE","FOUR","THREE"] : ["THREE","FOUR","FIVE"],
      four: harbor.four, gauge: harbor.gauge, axle_top: harbor.axle_top,
      screen_mount: harbor.screen_mount, direct_five: harbor.ninth.direct_five.through,
      eye: harbor.ninth.eye, light: harbor.ninth.light,
      status: "Harbor · signed FOUR center incidence and transverse miss. Seat-back refuses the Gauge return. " +
        "Mounted NINTH Eye and Light pass independently. Harbor Screen-to-Axle mount remains open."}
  }
}
