import {registerDoors} from "./at-rest-gallery-plan.mjs"

const xyz = point => "[" + point.map(value => Number(value.toFixed(9))).join(", ") + "]"
const size = value => value.toFixed(9)

export class AtRestEmbodiedCob {
  constructor(host, panel) {
    this.host = host
    this.appliance = host.appliance
    this.panel = panel
    this.epoch = 0
    this.queue = Promise.resolve()
    this.phase = "available"
    const app = this.appliance
    const pad = this.part("pad")

    const gallery = registerDoors(app.things)
    this.part("gallery").replaceChildren(...(gallery ?? []).map(row => {
      const item = document.createElement("li")
      item.textContent = `${row.door.id} · NORMAL ${row.regular}° · survey ${row.survey.toFixed(6)}°`
      return item
    }))

    app.listen(panel, "toggle", () => {
      if (panel.open && !panel.hidden) this.offer("read")
      else this.clear()
    })
    for (const key of ["target", "chart", "side", "pose", "pivot"]) {
      app.listen(this.part(key), "change", () => {
        this.returnTable()
        this.offer("read")
      })
    }
    app.listen(panel, "click", event => {
      const action = event.target.closest("[data-cob-act]")?.dataset.cobAct
      if (action === "receive") {
        if (this.receiving) this.returnTable()
        else {
          this.receiving = true
          this.offer("table")
        }
        this.present()
        host.renderOverlays()
      } else if (action === "cancel") {
        this.clear()
        this.offer("read")
      } else if (action) this.offer(action)
    })
    app.listen(pad, "pointerdown", event => this.down(event))
    for (const type of ["pointerup", "pointercancel", "lostpointercapture"]) {
      app.listen(pad, type, event => this.up(type,event))
    }
  }

  part(key) { return this.panel.querySelector(`[data-cob-${key}]`) }

  parameters() {
    return {target:this.part("target").value, chart:this.part("chart").value,
      side:this.part("side").value, pose:this.part("pose").value,
      pivot:Number(this.part("pivot").value), source:this.host.source}
  }

  offer(action, sweep) {
    const epoch = this.epoch
    this.queue = this.queue.then(() => {
      if (epoch !== this.epoch || !this.panel.open || !this.host.source) return
      if (action === "sweep") return this.sweep(sweep)
      const tableAction = action === "table" || action === "lift-table"
      if (tableAction && !this.receiving) return
      const lift = action === "lift-table" && this.tableReading
        ? {token:this.tableReading.token, point:this.part("vertex").value,
          x:this.part("u").value, y:this.part("v").value, depth:0}
        : {}
      const epochOfTable = this.tableEpoch
      this.started = this.required = true
      return new Promise(resolve => this.appliance.sendPreference("at-rest-embodied-cob", {
        ...this.parameters(), ...lift, action, handoff:this.handoff
      }, reply => {
        if (epoch === this.epoch) {
          if (reply.reading) {
            this.reading = reply.reading
            this.phase = reply.phase
            this.handoff = reply.handoff
            this.crossLocked = reply.cross_locked
          }
          if (tableAction && this.receiving && epochOfTable === this.tableEpoch) {
            if (reply.table_reading) {
              this.tableReading = reply.table_reading
              const vertices = this.tableReading.table.points
              this.part("vertex").replaceChildren(...vertices.map((_, index) =>
                new Option(String(index + 1), String(index))))
            }
            this.tableLift = reply.table_lift ?? null
            this.tableVisualFrom = reply.visual_from ?? null
            this.tableRefusal = reply.refusal
          }
          this.present(tableAction ? undefined : reply.refusal)
          this.host.renderOverlays()
        }
        resolve()
      }))
    })
  }

  returnTable() {
    this.tableEpoch = (this.tableEpoch ?? 0) + 1
    this.receiving = false
    this.tableReading = this.tableLift = this.tableVisualFrom = this.tableRefusal = null
  }

  clear() {
    this.epoch++
    this.returnTable()
    this.queue = Promise.resolve()
    if (this.started && this.host.source) {
      this.appliance.sendPreference("at-rest-embodied-cob", {...this.parameters(), action:"cancel"}, () => {})
    }
    this.started = this.receiving = this.crossLocked = false
    this.phase = "available"
    this.handoff = this.contact = this.reading = null
    this.present()
  }

  down(event) {
    if (this.contact) {
      this.clear()
      this.offer("read")
      return
    }
    if (!event.isPrimary || event.button !== 0 || !this.reading) return
    const pad = this.part("pad")
    const box = pad.getBoundingClientRect()
    const point = event => [600 * (event.clientX - box.left) / box.width, 600 * (event.clientY - box.top) / box.height]
    this.contact = {id:event.pointerId, phase:this.phase, from:point(event), point, started:event.timeStamp}
    pad.setPointerCapture(event.pointerId)
    if (this.phase === "available") this.offer("hold")
  }

  up(type, event) {
    const contact = this.contact
    if (!contact || contact.id !== event.pointerId) return
    this.contact = null
    if (type !== "pointerup") {
      this.clear()
      this.offer("read")
      this.part("status").textContent = "Contact cancelled."
      return
    }
    if (contact.phase === "available") return this.offer("lift")
    const toward = contact.point(event)
    const dx = toward[0] - contact.from[0]
    const dy = toward[1] - contact.from[1]
    if (contact.phase === "lifted" && Math.hypot(dx,dy) <= 48 && event.timeStamp - contact.started < 650)
      return this.offer("tap")
    if (contact.phase === "ready" && contact.from[1] <= 108 && dy >= 32 &&
       dy > Math.abs(dx) && event.timeStamp - contact.started < 650) {
      if (toward[1] > 300) return this.offer("sweep",[contact.from,toward])
      this.part("status").textContent = "Sweep from the upper Pad to strictly below its equator."
      return
    }
    this.clear()
    this.offer("read")
    this.part("status").textContent = "That contact did not qualify. Lift before a fresh deliberate act."
  }

  canSweep() {
    return this.phase === "ready" && Boolean(this.handoff) &&
      Boolean(this.appliance.context?.restep?.token) && this.reading?.chart === "A"
  }

  consumeSweep() {
    if (!this.canSweep()) return null
    const handoff = this.handoff
    this.handoff = null
    this.phase = "available"
    this.present()
    return handoff
  }

  sweep([from,toward]) {
    if (!this.canSweep()) {
      this.part("status").textContent = "The existing Cross LOCK and originating chart are required for a forward sweep."
      return
    }
    this.appliance.nativeAction("restep-sweep",{from,toward})
  }

  present(refusal) {
    const state = this.phase
    const reading = this.reading
    const button = name => this.panel.querySelector(`[data-cob-act="${name}"]`)
    button("hold").disabled = !reading || state !== "available"
    button("lift").disabled = state !== "held"
    button("tap").disabled = state !== "lifted"
    button("receive").disabled = !reading
    button("receive").setAttribute("aria-pressed", Boolean(this.receiving))
    button("receive").textContent = this.receiving ? "Return from own COB receiving" : "Regard own COB receiving"
    this.part("table").hidden = !this.receiving || !this.tableReading
    this.part("target").disabled = state !== "available"
    this.part("status").textContent = refusal ?? (reading ? ({
      available: "Sleeve datum at rest. Choose one PRETEND pointing target.",
      held: "One Finger held. Lift before a second contact.",
      lifted: "Finger withdrawn. Sleeve retained. A fresh tap is available.",
      ready: this.crossLocked ? "Fresh tap recorded. The existing Cross LOCK can guard a separate downward sweep."
        : "Fresh tap recorded. The native Cross LOCK is required for a separate downward sweep."
    })[state] : "")
  }

  draw(desired) {
    const r = this.reading
    const output = this.part("reading")
    output.textContent = ""
    if (!r || !this.panel.open || this.panel.hidden) return
    const {finger, pointer, sleeve, body, wrist, comparison, receiving, outbound} = r
    const table = this.tableReading?.table
    const lift = this.tableLift
    const key = `embodied/${r.chart}/${r.target.id}/${wrist.side}/${wrist.pose}/${wrist.pivot}/${this.phase}`
    const path = (name, points, color) => desired.set(key + "/" + name, {path:points, color})
    path("sleeve", [sleeve.entry, sleeve.exit], 0x8ed0c4)
    path("pointer", [pointer.origin, pointer.tip], 0x90b7ff)
    if (this.phase === "held") path("finger", [finger.origin, finger.tip], 0xffdc82)
    for (const side of ["left","right"]) {
      const hand = body[side]
      path(side,[hand.shoulder,hand.elbow,hand.wrist,side === wrist.side ? wrist.toward : hand.fingers],0xeebc83)
    }
    if (this.receiving) path("incoming", [receiving.from, receiving.via, receiving.toward], 0x90b7ff)
    if (this.receiving && this.tableVisualFrom)
      path("table-to-own-cob-regard", [this.tableVisualFrom, receiving.via, receiving.toward], 0xe7c783)
    path("outbound", [outbound.from, outbound.toward], 0xffdc82)
    const offset = body.seat_to_eye
    output.textContent = [
      `Chart ${r.chart} · active target ${r.target.id} · ${r.target.source}`,
      `Finger ONE ${xyz(finger.origin)} → ${xyz(finger.tip)} · native HALF pointer ${xyz(pointer.origin)} → ${xyz(pointer.tip)}`,
      `Developed ${size(comparison.developed)} · chord ${size(comparison.chord)} · bend ${size(comparison.bend)}° · inverse ${comparison.inverse.toExponential(3)}`,
      `AT REST Sleeve ${sleeve.reference} · ${xyz(sleeve.entry)} → ${xyz(sleeve.exit)} · axis ${xyz(sleeve.axis)} · radius unregistered`,
      `Pointer → Screen ${pointer.seam?.finite ? "finite" : "MISS"}${pointer.seam ? " · parameter " + size(pointer.seam.parameter) : ""}`,
      `Archived joints ${body.source} · Groundward ${xyz(body.groundward)} → ZERO ${xyz(body.zero)} · Seat ${xyz(body.seat)} · sacral ${xyz(body.sacral)}`,
      ...(offset?.offset ? [
        `Seat → Eye · ${offset.standing} · ${xyz(offset.offset)} ${offset.units} along ${offset.parent_axes.join(", ")}`,
        `Chart ${offset.chart} vector ${xyz(offset.chart_vector)} · basis ${offset.basis.map(xyz).join(" / ")} · handedness ${offset.handedness}`,
        `Return ${xyz(offset.inverse)} · residual ${offset.residual.toExponential(3)} ${offset.units} · source ${offset.source_revision}`,
        offset.hold
      ] : []),
      `${wrist.side} Wrist ${xyz(wrist.from)} → ${xyz(wrist.toward)} · ${wrist.pose} · ${wrist.pivot}° · ${wrist.office}`,
      `Archived reach margin ${size(wrist.reach_margin)} · physical Sleeve fit held`,
      `Outbound from COB → FIVE ${xyz(outbound.toward)} · ${outbound.source}`,
      outbound.prepared ? `Prepared ${outbound.prepared.pocket} · TERM ${outbound.prepared.draft_revision} · after TURN ${outbound.prepared.preceding}` : "Prepared Pocketing held.",
      ...(this.receiving && table ? [
        `Signed Table · ${table.source} · ${this.tableReading.referenceRevision}`,
        `Current receiver · ${JSON.stringify(this.tableReading.context)}`,
        `Contour ${table.contourLength.toFixed(9)} EX-TENTS · inverse ${table.inverseResidual.toExponential(3)}`,
        `Signed vertices ${table.points.map(xyz).join(" → ")}`
      ] : []),
      ...(this.receiving && lift ? [
        `Zero-depth lift ${xyz(lift.original)} → ${xyz(lift.towardLocal)} · signed comparison ${xyz(this.tableVisualFrom)}`,
        lift.refusal
      ] : []),
      ...(this.receiving && this.tableRefusal ? [this.tableRefusal] : []),
      ...(this.receiving ? [
        `Own visual COB receiving · ${receiving.source} · ${receiving.target} ${xyz(receiving.from)} → COB ${xyz(receiving.via)} → Eye ${xyz(receiving.toward)}`,
        `Body-local vector ${xyz(receiving.body_vector)} · finite crossing ${receiving.finite?.finite ? "available" : "held"}`
      ] : [])
    ].join("\n")
  }
}
