import {marker, stroke} from "./at-rest-architecture"
import {fountainGaugeGeometry} from "../../docs/architecture/inspectioning/one-working-machine/fountain-geometry.mjs"

const initial = () => ({direction: "down", address: 12, source: false})
const number = n => n == null ? "NIL" : Number(n.toFixed(9))
const signed = n => n > 0 ? "+" + number(n) : String(number(n))
const point = values => values?.map(number).join(", ") ?? "NIL"

export class AtRestAirinessDoll {
  constructor(tuple, panel) {
    this.tuple = tuple
    this.panel = panel
    this.views = {A: initial(), B: initial()}
    this.fields = Object.fromEntries(["direction", "address", "source", "status", "reading", "variation", "antecedent"]
      .map(key => [key, panel.querySelector(`[data-airiness-${key}]`)]))
    tuple.appliance.listen(panel, "toggle", () => tuple.present())
    tuple.appliance.listen(panel, "change", ({target}) => {
      if (!tuple.ready()) return
      const state = this.views[tuple.reading.chart]
      if (target === this.fields.direction) state.direction = target.value
      if (target === this.fields.address) state.address = Number(target.value)
    })
    tuple.appliance.listen(this.fields.source, "click", () => {
      if (!tuple.ready()) return
      const state = this.views[tuple.reading.chart]
      state.source = !state.source
      tuple.present()
    })
    tuple.appliance.listen(panel.querySelector("[data-airiness-reset]"), "click", () => {
      if (!tuple.ready()) return
      this.views[tuple.reading.chart] = initial()
      tuple.present()
    })
  }

  clear() {
    this.views = {A: initial(), B: initial()}
    this.panel.open = false
    for (const field of ["status", "reading", "variation", "antecedent"])
      this.fields[field].textContent = ""
  }

  present(data, occurrence, mark) {
    if (!data || !this.panel.open) return
    const state = this.views[data.chart]
    const f = this.fields
    const gaze = data[state.direction]
    const up = state.direction === "up"
    const address = data.gauge.a04.addresses[state.address]
    const {station, samples, returnInspection, source, center} = fountainGaugeGeometry(0, address.address)
    const {layer} = this.tuple
    const native = p => this.tuple.native(p)
    const frame = this.tuple.reading.frame
    const express = value => frame.origin.map((origin, axis) =>
      frame.axes.reduce((ordinate, basis, i) => ordinate + basis[axis] * value[i], origin))

    f.direction.value = state.direction
    if (!f.address.options.length) this.tuple.options(f.address, data.gauge.a04.addresses
      .map(row => [row.address, `${row.address + 1} of 25 · ${number(row.degrees)}°`]), state.address)
    f.address.value = String(state.address)
    f.source.setAttribute("aria-expanded", String(state.source))
    f.antecedent.hidden = !state.source

    for (const path of gaze.boundary)
      layer.add(stroke(path.map(native), 0x738b97))
    layer.add(stroke(gaze.support.map(native), 0x9b8cc1, {dashed: true}),
      stroke([gaze.from, gaze.toward].map(native), 0xf4bd75),
      stroke(data.seam.map(native), 0x7bcfbe),
      marker(native(data.seat), 0x7bcfbe, .05),
      marker(native(gaze.toward), 0xf4bd75, .064))
    if (up) {
      layer.add(stroke(gaze.direct.map(native), 0xaa9aa1, {dashed: true}))
      if (gaze.direct_cut) layer.add(marker(native(gaze.direct_cut.point), 0xec9f8b, .044))
    }
    const colors = [0xb49bc9, 0x84c8b9, 0xf4bd75]
    samples.forEach((sample, i) => {
      layer.add(stroke(sample.points, colors[i]), marker(sample.points[address.address], colors[i], .035))
    })
    this.tuple.appliance.invalidate()

    f.status.textContent = `Chart ${data.chart} · Regard ${up ? "UP" : "DOWN"} · WHERE WITHIN ${address.address + 1} of 25 · ${data.seventh.phase} · TURN ${data.seventh.turn}.`
    const cut = gaze.direct_cut
    const direct = cut
      ? `Direct Perch-to-Bearinging check at the Doll housing plane: ${cut.between && cut.finite ? "HIT" : "MISS"} · signed t ${signed(cut.parameter)}, point ${point(cut.point)}, edge margin ${signed(cut.margin)} EX-TENTS.`
      : "Direct Perch-to-Bearinging check is parallel to the Doll housing comparison."
    const {seventh} = data
    const phase = seventh.carried
      ? `Filed SEVENTH · ${seventh.fractions.office ?? "same-occurrence read"} · prepared fraction ${number(seventh.fractions.prepared)} · carried fraction ${number(seventh.fractions.carried)} · carried course ${seventh.carried.developed.toFixed(9)} EX-TENTS, FROM ${point(seventh.carried.signed[0])} TOWARD ${point(seventh.carried.signed.at(-1))}.`
      : "SEVENTH carried section awaits the same-occurrence recorded RE-STEP."
    f.reading.textContent = [
      `Principal ${gaze.principal}. OVER ACROSS ${gaze.counterpart}. ALONGSIDE WITH ${gaze.alongside}.`,
      `Fixed Seat ${point(data.seat)} · Perch ${point(data.perch)} · bodily Eye ${point(data.eye)}.`,
      `Signed FROM ${point(gaze.from)} TOWARD ${point(gaze.toward)} · vertical ${signed(gaze.vertical)} EX-TENTS in native World.`,
      up ? `PRETEND relocation of the read origin to the Doll by ${number(gaze.link_residual)} EX-TENTS. ${direct} Mounted transform NIL.`
        : `Groundward support reference ${gaze.support.map(point).join(" → ")}. The aim terminates on the appointed circular center.`,
      `Seated S-E-A-M ${data.seam.map(point).join(" → ")}. ${phase}`,
      `Modeled FOUR-point control at FIVE ${point(data.five.target)}, resolved ${point(data.five.resolved)}. Intermediate finite Screen ${data.five.cuts.map(row => row.result.toUpperCase() + " " + signed(row.margin)).join(" / ")} EX-TENTS.`,
      mark ? `${occurrence.phase} · same authored occurrence ${mark.address} of ${occurrence.addresses.length} · TERM ${occurrence.term} · reciprocal debit ${occurrence.reciprocal_debit ?? "NIL"}.`
        : "No selected authored occurrence in this phase."
    ].join("\n")
    f.variation.textContent = [
      `THREE invariant Table · FOUR Gauge variation · FIVE retains its independent return role.`,
      `A04 address ${address.address} (position ${address.address + 1} of 25), ${number(station.angle)}°. Fixed SIX reference ${point(express(station.reference))} · Table surface center ${point(express(center))}.`,
      ...station.readings.map(row =>
        `${({4: "FOUR", 6: "SIX", 8: "EIGHT"})[row.bearing]} · radius ${number(row.radius)} · signed radial variation ${signed(row.delta)} EX-TENTS · TOWARD ${point(express(row.toward))}.`),
      `Prepared Seat-back finite controls · FROM THERE ${signed(returnInspection.fromThere.edgeMargin)} · FROM TWO ${signed(returnInspection.fromTwo.edgeMargin)} · raised control ${signed(returnInspection.raisedControl.edgeMargin)} EX-TENTS.`,
      "Gauge-to-Road material binding and installed sensing await qualification."
    ].join("\n")
    if (state.source) f.antecedent.textContent = [
      `Regard ${gaze.source} · support ${gaze.support_source}.`,
      `Gauge ${data.gauge.source} · Table plot ${source} · native A04 ${data.gauge.a04.source} (${data.gauge.a04.frame}).`,
      `Native A04 WHERE WITHIN ${address.address}, fixed SIX ${point(address.reference)}; matched FOUR / SIX / EIGHT ${address.samples.map(point).join(" / ")}.`,
      `Table plot signed in chart ${data.chart} by basis ${frame.axes.map(point).join(" / ")}.`
    ].join("\n")
  }
}
