const key = "psm.rugging-regard.v1"
const xyz = point => `(${point.join(", ")})`
const add = (a, b) => a.map((n, i) => n + b[i])

function viewOf(view) {
  const {center, yaw, elevation, range, zoom} = view
  return {center: center.toArray(), yaw, elevation, range, zoom}
}

function writeStatus(element, message) {
  if (element.textContent !== message) element.textContent = message
}

export class RuggingSteering {
  constructor(appliance, ground, wheel) {
    this.appliance = appliance
    this.ground = ground
    this.wheel = wheel
    this.wheelChart = wheel.closest("[data-en-purchasing]").querySelector("[data-en-purchasing-chart]")
    this.reference = JSON.parse(ground.dataset.reference)
    this.target = this.reference.targets[0].id
    this.pose = null
    this.entering = new Map()
    const target = this.field(wheel, "target")
    target.replaceChildren(...this.reference.targets.map(row => new Option(row.label, row.id)))
    appliance.listen(target, "change", () => this.steer(target.value, target))
    appliance.listen(this.field(ground, "chart"), "change", () => this.render())
    appliance.listen(this.wheelChart, "change", () => this.render())
    for (const name of ["quarter", "counter"]) {
      appliance.listen(this.field(ground, name), "change", event => this.regardPose("seated", event.currentTarget))
    }
    for (const region of [ground, wheel]) {
      appliance.listen(region, "toggle", () => this.render())
      appliance.listen(region, "click", event => {
        const control = event.target.closest("button")
        const {rsPose, rsSteer, rsAction} = control?.dataset ?? {}
        if (rsPose) this.regardPose(rsPose, control)
        if (rsSteer) this.step(rsSteer === "next" ? 1 : -1, control)
        if (rsAction) this.operate(rsAction, region, control)
      })
    }
    this.render()
  }

  field(region, name) {
    return region.querySelector(`[data-rs-${name}]`)
  }

  chart() {
    return this.field(this.ground, "chart").value
  }

  binding() {
    const context = this.appliance.context
    return context && JSON.stringify([context.scope, context.geometry_revision, context.receiver_revision])
  }

  snapshot() {
    return {...viewOf(this.appliance.model.view), chart: this.chart(),
      wheel_chart: this.wheelChart.value,
      target: this.target, pose: this.pose, quarter: this.field(this.ground, "quarter").value,
      counter: this.field(this.ground, "counter").checked}
  }

  begin(region, focus = null) {
    const binding = this.binding()
    if (!binding) return false
    if (this.entering.get(region)?.binding !== binding)
      this.entering.set(region, {binding, view: this.snapshot(), focus})
    return true
  }

  match(record, region) {
    if (record && record.binding === this.binding()) return true
    this.note(region, "The saved view requires its current owner, source and occasion.")
    return false
  }

  apply(view) {
    const {center, chart, wheel_chart, target, pose, quarter, counter, ...camera} = view
    const active = this.appliance.model.view
    active.center.set(...center)
    Object.assign(active, camera)
    this.field(this.ground, "chart").value = chart
    this.wheelChart.value = wheel_chart
    this.field(this.ground, "quarter").value = quarter
    this.field(this.ground, "counter").checked = counter
    this.field(this.wheel, "target").value = this.target = target
    this.pose = pose
    this.appliance.invalidate()
    this.render()
  }

  note(region, message) {
    writeStatus(this.field(region, region === this.ground ? "ground-status" : "wheel-status"), message)
  }

  regardPose(pose, focus) {
    if (this.appliance.roomingRegard || !this.begin(this.ground, focus)) return
    const {ground, seat, table_up: table, eye} = this.reference.body
    const [x, y, z] = this.reference.wheel.projected.map((value, i) => value - eye[i])
    const quarter = Number(this.field(this.ground, "quarter").value)
    const angle = this.field(this.ground, "counter").checked ? 0 : (quarter % 4) * Math.PI / 2
    const aim = add(eye, [x * Math.cos(angle) + z * Math.sin(angle), y,
      z * Math.cos(angle) - x * Math.sin(angle)])
    const views = {
      standing: [add(ground, [2.8, 3.7, 4.2]), ground],
      seated: [eye, aim],
      table: [eye, table],
      underside: [add(ground, [1.3, -0.55, 2.4]), this.reference.computer.offices.real_pretend?.point.native ?? seat]
    }
    this.pose = pose
    this.appliance.viewFrom(...views[pose])
    this.appliance.invalidate()
    this.render()
  }

  steer(id, focus) {
    const row = this.reference.targets.find(row => row.id === id)
    if (!row || this.appliance.roomingRegard || !this.begin(this.wheel, focus)) return
    this.pose = null
    this.target = id
    this.field(this.wheel, "target").value = id
    this.appliance.viewFrom(this.reference.wheel.eye, row.target)
    this.appliance.invalidate()
    this.render()
  }

  step(offset, focus) {
    const targets = this.reference.targets
    const index = targets.findIndex(row => row.id === this.target)
    this.steer(targets[(index + offset + targets.length) % targets.length].id, focus)
  }

  operate(action, region, focus) {
    if (this.appliance.roomingRegard) return
    const entering = this.entering.get(region)
    if (action === "return" && this.match(entering, region)) {
      this.apply(entering.view)
      this.entering.delete(region)
      if (entering.focus?.isConnected) entering.focus.focus({preventScroll:true})
      if (region === this.ground) this.away = null
      this.note(region, "The entering target and camera are recovered.")
    } else if (action === "away" && this.match(entering, region)) {
      this.away = {binding: this.binding(), view: this.snapshot()}
      this.apply(entering.view)
      this.note(region, "This Regard is set aside. Resume recovers its target and camera.")
    } else if (action === "resume" && this.match(this.away, region)) {
      this.apply(this.away.view)
    } else if (action === "keep" || action === "recall") {
      this.bookmark(action, region, focus)
    }
  }

  bookmark(action, region, focus) {
    const binding = this.binding()
    if (!binding) return
    const payload = action === "keep" ? {view: this.snapshot()} : {bookmark: sessionStorage.getItem(key)}
    if (action === "recall" && !payload.bookmark) {
      this.note(region, "There is no saved Regard in this tab.")
      return
    }
    this.appliance.sendPreference("at-rest-rugging-bookmark", {action, ...payload}, reply => {
      if (binding !== this.binding()) return
      if (reply.refusal) {
        this.note(region, reply.refusal)
      } else if (reply.bookmark) {
        sessionStorage.setItem(key, reply.bookmark)
        this.note(region, "This owner’s target and camera are saved for Return in this tab.")
      } else if (reply.view) {
        this.begin(region, focus)
        this.apply(reply.view)
        this.note(region, "The saved target and camera are recovered.")
      }
    })
  }

  render() {
    if (this.ground.open) this.drawGround()
    if (this.wheel.open) this.drawWheel()
  }

  drawGround() {
    const {ground, upright, body, charts, computer, wall, eye_bar: bar} = this.reference
    const chart = this.chart()
    const frame = charts[chart]
    const quarter = Number(this.field(this.ground, "quarter").value)
    const selected = body.orbit[quarter]
    const canvas = this.field(this.ground, "ground")
    const pen = this.canvas(canvas)
    if (pen) {
      const [x, , z] = ground.center
      const plot = ([a, , b]) => [160 + (a - x) * 34, 120 - (b - z) * 34]
      this.path(pen, [...ground.four, ground.four[0]].map(plot), "#b6dfd5")
      this.path(pen, ground.fore_edge.map(plot), "#f8cb8a")
      this.path(pen, [ground.unrolling.start, ground.unrolling.monitor_plane, ground.unrolling.floor_trial].map(plot), "#dba7f7")
      for (const radius of [ground.radius, ground.corner_radius]) {
        pen.setLineDash(radius === ground.radius ? [] : [3, 4])
        this.circle(pen, 160, 120, radius * 34, "#7bbce9")
      }
      pen.setLineDash([])
      this.circle(pen, 160, 120, ground.foot_circle.radius * 34, "#b6dfd5")
      for (const point of [...ground.midpoints, ...ground.corners]) this.circle(pen, ...plot(point), 3, "#f8cb8a")
      if (this.pose === "seated") this.circle(pen, ...plot(selected.point), 5, "#ffb18b")
    }
    const title = this.pose === "seated" ? "Here you may PRETEND your COB stands seated within the Machine FROM HERE." :
      this.pose === "table" ? "Here your COB stands UP BY ONE from the TABLE." : this.pose === "underside" ?
        "FROM DOWN UNDER · THIS ONE REAL PRETEND TERRESTRIAL COMPUTER FROM HERE." : "Groundward HERE HERE · registered place for Regarding."
    const poseRead = this.pose === "seated" ? ` Quarter ${quarter} · sacral ${xyz(selected.point)} in A.` : ""
    this.note(this.ground, `${title}${poseRead} View ${chart} · TURN ${this.appliance.context?.standing.turn ?? "held"}.`)
    this.field(this.ground, "ground-reading").textContent = [
      `View ${chart} · G ${xyz(frame.ground)} · ordered FOUR ${frame.four.map(xyz).join(" → ")} · UP ${xyz(frame.up)}.`,
      `The filed Groundward circle has radius ${ground.foot_circle.radius} EX-TENTS at G. Circle comparisons reach side middles at ${ground.radius} and corners in the extended trial at ${ground.corner_radius} EX-TENTS. FORE EDGE ${ground.fore_edge.map(xyz).join(" → ")} in A.`,
      `Upright comparison center ${xyz(upright.center)} · returned planar residual ${upright.inverse_residual} EX-TENT. Rigid folding preserves the filed radius. An upright radius of ${upright.radius} would require separate projection authority or scale ${upright.foot_to_upright_scale}. Groundward-to-upright mounting held. The opening rehearsal has its own radius ${ground.opening_circle.radius} and pivot ${xyz(ground.opening_circle.pivot)}.`,
      `Unrolling A ${[ground.unrolling.start, ground.unrolling.monitor_plane, ground.unrolling.floor_trial].map(xyz).join(" → ")}. The Floor trial crosses the registered plane below the physical Monitor. Mounted passage through the opening remains held. Rugging furnishes the prepared substration; the Road retains its own source and re-rolling.`,
      `Seat ${xyz(frame.seat)} · eye ${xyz(frame.eye)} · sacral ${xyz(frame.sacral)}. PRETEND sacral orbit radius ${body.radius}, diameter ${body.diameter} EX-TENT. ${body.orbit.map(row => `Q${row.quarter} ${xyz(row.point)} · ${row.stock.join(", ") || "clear stock"}`).join(" / ")}.`,
      `COB UP BY ONE from the structural TABLE datum ${xyz(body.table)} to ${xyz(body.table_up)} in A. Finished TABLE ${xyz(body.finished_table)}. The calibrated FIVE .01 OUT has its separate signed bearing.`,
      bar ? `Eye Bar ${bar.ordered_bar.map(xyz).join(" → ")} · nominal Monitor offset ${xyz(bar.offset)} and stock offset ${xyz(bar.stock_offset)} in A. The prepared Head misses the finite Bar by ${bar.finite_head_miss} EX-TENTS. The Ribbon joint is held.` : "The filed Eye Bar is unavailable.",
      `One LONGHOUSE Wall, center ${xyz(wall.center)} · gallery N ${xyz(wall.gallery[2])} · RE-STEP N ${xyz(wall.restep[2])}.`,
      computer.offices.real_pretend ? `${computer.offices.real_pretend.office} ${xyz(computer.offices.real_pretend.point.native)} · its own stock underside at Y ${computer.real_pretend_underside?.lowest_y ?? "unavailable"}.` : computer.offices.refusal,
      computer.real_pretend_underside ? `The Groundward rim clears this computer’s projected stock by ${computer.real_pretend_underside.rim_clearance} EX-TENT. Its registered FORE join remains held.` : "",
      `The filed Groundward circle touches the separate general cabinet FOUR at ${computer.rugging_contacts.map(hit => xyz(hit.point)).join(" and ")} in A. The side-middle trial cuts at ${computer.side_middle_trial.map(hit => xyz(hit.point)).join(" and ")}. Screen-down follows the selected camera. Native underside is at Y ${computer.native_underside[1]}.`,
      "THE COB STANDS UP OVER ACROSS FROM THERE TOWARD HERE, FROM MY REGARDING FROM HERE OVER ACROSS TOWARD THERE."
    ].join("\n")
  }

  drawWheel() {
    const {wheel, targets, charts, upright} = this.reference
    const row = targets.find(row => row.id === this.target)
    const chart = this.wheelChart.value
    const canvas = this.field(this.wheel, "dial")
    const pen = this.canvas(canvas)
    if (pen) {
      this.circle(pen, 90, 90, 65, "#7bbce9")
      this.circle(pen, 90, 90, 4, "#b6dfd5")
      const angle = row.bearing.degrees * Math.PI / 180
      this.path(pen, [[90, 90], [90 + 64 * Math.sin(angle), 90 - 64 * Math.cos(angle)]], "#f8cb8a")
    }
    this.note(this.wheel, `${row.label} · bearing ${row.bearing.degrees}° from the seated Eye · TURN ${this.appliance.context?.standing.turn ?? "held"}.`)
    this.field(this.wheel, "wheel-reading").textContent = [
      `View ${chart} · Cylinder projection ${xyz(charts[chart].wheel)} · native bore radius ${wheel.radius} EX-TENT. The dial enlarges the rim for Regarding.`,
      `NINTH parent Square ${wheel.parent_hit.inside ? "receives the projection" : "miss"} · readable Flat ${wheel.readable.hit.inside ? "hit" : "miss"}. Two separate aperture hits ${wheel.openings.map(face => face.hit.inside ? "inside" : "outside").join(" / ")}.`,
      `Rim samples inside · parent ${wheel.parent_rim_hits}/32 · readable Flat ${wheel.readable.rim_hits}/32 · aperture front and back ${wheel.openings.map(face => `${face.rim_hits}/32`).join(" / ")}.`,
      `The separate upright circle meets the lower parent edge at ${upright.parent_clipping.parent_lower_hits.map(xyz).join(" and ")} in A. Its upper edge stops ${upright.parent_clipping.below_flat} EX-TENT below the readable Flat.`,
      `Native Wheel inverse ${xyz(wheel.inverse)}. Current target ${xyz(row.target)} in A. Viewing holds the invariant TABLE Camera and both ZEROETH bearings separately.`,
      "The finite parent comparison is available. The Cylinder mounting, actual INPUT and OUTPUT assignments and outgoing course remain held."
    ].join("\n")
  }

  canvas(canvas) {
    const pen = canvas.getContext("2d")
    if (pen) {
      pen.fillStyle = "#14272d"
      pen.fillRect(0, 0, canvas.width, canvas.height)
      pen.lineWidth = 2
    }
    return pen
  }

  path(pen, [first, ...remaining], color) {
    pen.beginPath()
    pen.moveTo(...first)
    for (const point of remaining) pen.lineTo(...point)
    pen.strokeStyle = color
    pen.stroke()
  }

  circle(pen, x, y, radius, color) {
    pen.beginPath()
    pen.arc(x, y, radius, 0, Math.PI * 2)
    pen.strokeStyle = color
    pen.stroke()
  }
}
