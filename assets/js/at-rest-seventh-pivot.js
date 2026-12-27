const coordinate = point => `(${point.join(", ")})`

function write(element, text) {
  if (element.textContent !== text) element.textContent = text
}

function coefficient(text) {
  const m = /^([+-]?)(\d*)(?:\.(\d*))?$/.exec(text)
  if (!m || !(m[2] || m[3])) return null
  const fraction = m[3] || ""
  return {digits: BigInt(`${m[1]}${m[2] || "0"}${fraction}`), length: fraction.length}
}

function exactRemainder(text) {
  const value = coefficient(text)
  if (!value) return null
  const scale = Math.max(value.length, 3)
  const current = value.digits * 10n ** BigInt(scale - value.length)
  const difference = current - 1275n * 10n ** BigInt(scale - 3)
  const magnitude = (difference < 0n ? -difference : difference).toString().padStart(scale + 1, "0")
  return `${difference < 0n ? "−" : ""}${magnitude.slice(0, -scale)}.${magnitude.slice(-scale)}`
}

export class SeventhPivot {
  constructor(appliance, element, cardsButton) {
    this.appliance = appliance
    this.element = element
    this.reference = JSON.parse(element.dataset.reference)
    this.step = 0
    this.chart = this.field("chart")
    this.route = this.field("route")
    this.register = this.reference.stationing
    this.route.replaceChildren(...this.register.charts.A.map(row =>
      new Option(row.index === 0 ? "ZERO · origin" : row.index === 32 ? "32 · Return endpoint" : String(row.index), String(row.index))))
    this.route.value = "24"
    const {documentary, spans, relations, tail, independent_clearance: clearance} = this.register
    write(this.field("documentary"), [
      ...documentary.map(row => `${row.id} · ${row.role} · ${row.relation}${row.reciprocal ? ` · reciprocal ${row.reciprocal}` : ""}.`),
      "",
      ...spans.map(span => `${span.from} → ${span.toward} · ${span.intervals} intervals · ${span.degrees}° · ideal arc ${span.ideal_arc} · native chord chain ${span.native_chord} · signed residual ${span.chord_residual} EX-TENT.`),
      `Separate inherited Return · ${tail.source} · approach ${tail.approach.map(coordinate).join(" → ")} · exit ${tail.exit.map(coordinate).join(" → ")}.`,
      `${relations.computatorium.source}. The vertical rail retains ${relations.computatorium.rail.length} independent addresses.`,
      `Appointed Cage ${relations.cage.elected_grid.join(" × ")} · ${relations.cage.cells} cells from ${relations.cage.endpoints.join(" through ")}. Its correspondence to the ring requires a signed mapping.`,
      `TEN Motor Cards carry ${relations.cards.length} registered cards, with separate A/B facings. The Wheel Cylinder and NINTH Flat keep their respective sources. NINE Facetings need a signed crosswalk.`,
      `Independent EIGHT slice comparison · ${clearance.scope}: above ${clearance.degrees}°. ${clearance.source}.`,
      ...relations.inscription_offices.map(row => `${row.id} · ${row.office} · ${row.glyph}.`),
      `FIFTH ${relations.fifth.available} EX-TENT and the original mark retain their existing authority. The same-occurrence Door receiver and recipient rolling stay held.`
    ].join("\n"))
    this.selectFocus = null
    const opener = element.querySelector(":scope > summary")

    appliance.listen(element, "toggle", () => { if (element.open) this.render() })
    appliance.listen(this.chart, "change", () => this.render())
    appliance.listen(this.route, "change", () => this.showRoute())
    appliance.listen(element, "keydown", event => {
      if (event.key !== "Escape" || !(this.entering || this.step)) return
      event.preventDefault()
      event.stopPropagation()
      this.cancel()
    })
    appliance.listen(this.field("decimal"), "input", () => this.readDecimal())
    appliance.listen(element, "click", event => {
      if (opener.contains(event.target) && !element.open) this.selectFocus = opener
      const control = event.target.closest("[data-sp-action]")
      const action = control?.dataset.spAction
      if (action === "six") {
        this.selectFocus ??= control
        return this.regardSix()
      }
      if (action === "route-regard" || action === "route-next" || action === "route-previous") {
        return this.regardRoute(action, control)
      }
      if (action === "cancel") return this.cancel()
      if (action === "advance" || action === "reverse") {
        this.selectFocus ??= control
        const increment = action === "advance" ? 1 : -1
        const limit = this.reference.comparison_angles.length - 1
        this.step = Math.max(0, Math.min(this.step + increment, limit))
        this.render()
      }
    })
    if (cardsButton) appliance.listen(cardsButton, "click", () => {
      this.selectFocus = cardsButton
      for (let detail = element.parentElement.closest("details"); detail; detail = detail.parentElement.closest("details")) {
        detail.open = true
      }
      element.open = true
      element.querySelector("summary").focus()
    })
  }

  field(name) {
    return this.element.querySelector(`[data-sp-${name}]`)
  }

  source() {
    const c = this.appliance.context
    return c && JSON.stringify([c.scope, c.geometry_revision, c.receiver_revision])
  }

  startRegard(control) {
    const source = this.source()
    if (this.appliance.roomingRegard || !source) return false
    if (this.entering && this.entering.source !== source) {
      write(this.field("status"), "Cancel and recover the original owner and source before starting another Regard.")
      return false
    }
    const view = this.appliance.model.view
    this.entering ??= {source, view: {...view, center: view.center.clone()},
      route: this.route.value, chart: this.chart.value}
    this.selectFocus ??= control
    return true
  }

  viewAt(point) {
    this.appliance.viewFrom(this.reference.charts.A.eye, point)
    this.appliance.invalidate()
  }

  regardSix() {
    if (!this.startRegard()) return
    this.viewAt(this.reference.charts.A.six[2].point)
    write(this.field("status"), "Regarding the fixed SIX. Cancel returns to the entering camera.")
  }

  regardRoute(action, control) {
    if (!this.startRegard(control)) return
    const index = Number(this.route.value)
    const next = action === "route-regard" ? index
      : Math.min(32, Math.max(24, index + (action === "route-next" ? 1 : -1)))
    this.route.value = String(next)
    this.viewAt(this.register.charts.A[next].point)
    this.showRoute()
  }

  showRoute() {
    const chart = this.chart.value
    const index = Number(this.route.value)
    const row = this.register.charts[chart][index]
    const q = row.quarter === null ? "outside the working quarter" : `${index} → ${row.quarter} → ${index}`
    const s = row.scissors === null ? "outside the scalar scissors" : `${index} → ${row.scissors} → ${index}`
    const scope = index === 24 ? "Fixed SIX interferes at the tested positive angles. The original .01 remains available for Particularizing."
      : index === 32 ? "Original Return endpoint 32. ZERO has a separate source occurrence."
      : "An addressed source for Regarding. The fitted receiver remains held."
    this.field("route-next").disabled = index < 24 || index >= 32
    this.field("route-previous").disabled = index <= 24
    write(this.field("route-status"), `${row.id} · chart ${chart} · unwrapped ${row.degrees}° · ${row.phase} · ${scope}`)
    write(this.field("route-detail"), [
      `Signed point ${coordinate(row.point)} · native ${coordinate(row.native)}`,
      `Ideal ${coordinate(row.ideal)} · native residual ${row.native_residual} EX-TENT · chart inverse residual ${row.inverse_residual} EX-TENT.`,
      `Scissors correspondence ${s} · working quarter correspondence ${q}. These are address comparisons.`
    ].join("\n"))
  }

  cancel() {
    const entering = this.entering
    const eligible = !entering || entering.source === this.source()
    if (entering && eligible) {
      const view = this.appliance.model.view
      const {center, ...camera} = entering.view
      view.center.copy(center)
      Object.assign(view, camera)
      this.chart.value = entering.chart
      this.route.value = entering.route
      this.appliance.invalidate()
    }
    this.entering = null
    this.step = 0
    this.render()
    write(this.field("status"), eligible
      ? "Trial canceled. SEVENTH returned to 0°. SIX, EIGHT and the entering Regard are retained."
      : "Trial canceled. Recover the originating owner and source before returning the camera.")
    if (this.selectFocus?.isConnected) this.selectFocus.focus({preventScroll:true})
    this.selectFocus = null
  }

  render() {
    this.showRoute()
    const chart = this.chart.value
    const reading = this.reference.charts[chart]
    const frame = reading.frames[this.step]
    const positions = frame.stations
    const x28 = positions.at(-1)
    const stock = this.reference.ring_stock_trials.find(row => row.angle === frame.angle)
    write(this.field("status"), `Chart ${chart} · SEVENTH ${frame.angle}° · Station 28 separation ${frame.endpoint_28_separation} EX-TENTS. SIX and original EIGHT stay fixed. ${stock?.six_interference ? "Fixed SIX interferes at 24. " : ""}Mounted receiver held.`)
    write(this.field("stations"), [
      `Radial hinge ${coordinate(reading.hinge)}. Tangent ${coordinate(reading.axes.tangent)}. Native UP ${coordinate(reading.axes.up)}.`,
      `Fixed post ${reading.post.map(coordinate).join(" → ")}. Eye ${coordinate(reading.eye)}. Invariant TABLE Camera ${coordinate(reading.table_camera)}.`,
      `SIX ${reading.six.map(row => coordinate(row.point)).join(" → ")}`,
      ...positions.map(row => `Station ${row.address[1]} · ${coordinate(row.original)} → ${coordinate(row.raised)} · inverse ${coordinate(row.returned)} · inverse error ${row.closure} · chart commutation error ${row.commute}`),
      `Station 24 retains its point. Tangent departure ${frame.tangent_departure}. Station 26 rise ${frame.rise_26.value}, .50 remainder ${frame.rise_26.remainder}.`,
      `Station 28 tangents · fixed ${coordinate(frame.tangent_28.fixed)}, raised ${coordinate(frame.tangent_28.raised)}. No common mounted face is evidenced.`,
      `Station 28 original ${coordinate(x28.original)}, raised ${coordinate(x28.raised)}, tangent-axis trial ${coordinate(frame.tangent_control_28)}, swept arc ${frame.sweep_28_arc_length} EX-TENTS.`,
      `P ${coordinate(frame.half.trial)}, Q ${coordinate(frame.half.reference)}, opposite HALF ${coordinate(frame.half.opposite)}. Signed P−Q ${coordinate(frame.half.vector)}, total separation ${frame.half.separation}. The authored .01 remains available separately.`,
      `Closest fixed EIGHT face ${frame.fixed_slice.address} at ${coordinate(frame.fixed_slice.point)}, distance ${frame.fixed_slice.distance} EX-TENTS. Moving SEVENTH ${frame.moving_slice.address}, distance ${frame.moving_slice.distance}. The fitted receiver and LOCK are held.`,
      ...this.reference.ring_stock_trials.map(row => `${row.angle}° pipe stock · SIX ${row.six_interference ? "interferes" : "clear"} · EIGHT ${row.eight_interference ? "interferes" : "clear"}.`),
      ...this.reference.swept_stock.local_bounds.map(row => `${row.stock} · ${row.result} · swept envelope signed axis clearance ${row.signed_axis_clearance}`)
    ].join("\n"))
    const source = this.reference.remainders
    write(this.field("ledger"), [
      `Floor ${coordinate(source.floor)}, Cage ${coordinate(source.cage)}. A course vector ${coordinate(source.delta)}, signed B ${coordinate(source.reciprocal_delta)}.`,
      `Prepared Head ${coordinate(source.head)} at ${source.precision} Decimal digits. Native Head ${coordinate(source.stored_head)}, residual ${source.head_residual}. Mouth ${coordinate(source.mouth)}, exit ${coordinate(source.exit)}, midpoint residual ${source.midpoint_residual}.`,
      `Transverse remainder ${source.head_x_remainder}; travel along the inclined course ${source.projected_travel_remainder}. Collar midpoint ${source.collar_midpoint}.`,
      ...Object.values(this.reference.expressions),
      ...source.scissors.map(row => `Station ${row.station} ↔ ${row.reciprocal} · ${row.from_here} / ${row.from_across} · straight trial length ${row.length}`)
    ].join("\n"))
    this.draw(reading, frame, chart)
  }

  readDecimal() {
    const text = this.field("decimal").value
    const result = exactRemainder(text)
    write(this.field("remainder"), result === null
      ? (text ? "Enter a signed decimal FOR comparison." : "")
      : `${text} − 1.275 = ${result} EX-TENT. This local comparison leaves the authored TERM in place.`)
  }

  draw(reading, frame, chart) {
    const canvas = this.field("view")
    const pen = canvas.getContext("2d")
    if (!pen) return
    const relativeUp = p => chart === "A" ? p[1] : -p[2]
    const hinge = reading.hinge
    const plot = p => [146 + (p[0] - hinge[0]) * 130, 150 - (relativeUp(p) - relativeUp(hinge)) * 130]
    const path = (points, color) => {
      pen.strokeStyle = color
      pen.beginPath()
      points.map(plot).forEach(([x, y], i) => i === 0 ? pen.moveTo(x, y) : pen.lineTo(x, y))
      pen.stroke()
    }
    pen.fillStyle = "#14272d"
    pen.fillRect(0, 0, canvas.width, canvas.height)
    pen.lineWidth = 3
    path(reading.six.map(row => row.point), "#b6dfd5")
    path(frame.stations.map(row => row.original), "#729c99")
    path(reading.eight.map(row => row.point), "#88a9e2")
    path(frame.stations.map(row => row.raised), "#f8cb8a")
    const label = (words, point, height, color) => {
      const [x, y] = plot(point)
      pen.fillStyle = color
      pen.fillRect(x - 2, y - 2, 4, 4)
      pen.fillText(words, x + 4, y + height)
    }
    pen.font = "13px sans-serif"
    label("SIX · 24", hinge, 19, "#b6dfd5")
    label("EIGHT · fixed 28", reading.eight[0].point, 36, "#bccff6")
    label("SEVENTH · trial 28", frame.stations.at(-1).raised, -8, "#f8cb8a")
  }
}
