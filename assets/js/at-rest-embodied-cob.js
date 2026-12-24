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
      app.listen(this.part(key), "change", () => this.offer("read"))
    }
    app.listen(panel, "click", event => {
      const action = event.target.closest("[data-cob-act]")?.dataset.cobAct
      if (action === "receive") {
        this.receiving = !this.receiving
        this.present()
        host.renderOverlays()
      } else if (action === "sweep") {
        this.offer("sweep", [[300, 0], [300, 54]])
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
      this.started = true
      return new Promise(resolve => this.appliance.sendPreference("at-rest-embodied-cob", {
        ...this.parameters(), action, handoff:this.handoff
      }, reply => {
        if (epoch === this.epoch) {
          if (reply.reading) {
            this.reading = reply.reading
            this.phase = reply.phase
            this.handoff = reply.handoff
            this.crossLocked = reply.cross_locked
          }
          this.present(reply.refusal)
          this.host.renderOverlays()
        }
        resolve()
      }))
    })
  }

  clear() {
    this.epoch++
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
       dy > Math.abs(dx) && event.timeStamp - contact.started < 650)
      return this.offer("sweep",[contact.from,toward])
    this.part("status").textContent = "That contact did not qualify. Lift before a fresh deliberate act."
  }

  sweep([from,toward]) {
    if (this.phase !== "ready" || !this.handoff || !this.crossLocked || this.reading.chart !== "A") {
      this.part("status").textContent = "The existing Cross LOCK and originating chart are required for a forward sweep."
      return
    }
    const handoff = this.handoff
    this.handoff = null
    this.phase = "available"
    this.present()
    this.appliance.nativeAction("restep-sweep",{from,toward,embodied_contact:handoff})
  }

  present(refusal) {
    const state = this.phase
    const reading = this.reading
    const button = name => this.panel.querySelector(`[data-cob-act="${name}"]`)
    button("hold").disabled = !reading || state !== "available"
    button("lift").disabled = state !== "held"
    button("tap").disabled = state !== "lifted"
    button("sweep").disabled = state !== "ready" || !this.crossLocked || reading?.chart !== "A"
    button("receive").disabled = !reading
    button("receive").setAttribute("aria-pressed", Boolean(this.receiving))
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
    path("outbound", [outbound.from, outbound.toward], 0xffdc82)
    output.textContent = [
      `Chart ${r.chart} · active target ${r.target.id} · ${r.target.source}`,
      `Finger ONE ${xyz(finger.origin)} → ${xyz(finger.tip)} · native HALF pointer ${xyz(pointer.origin)} → ${xyz(pointer.tip)}`,
      `Developed ${size(comparison.developed)} · chord ${size(comparison.chord)} · bend ${size(comparison.bend)}° · inverse ${comparison.inverse.toExponential(3)}`,
      `AT REST Sleeve ${sleeve.reference} · ${xyz(sleeve.entry)} → ${xyz(sleeve.exit)} · axis ${xyz(sleeve.axis)} · radius unregistered`,
      `Pointer → Screen ${pointer.seam?.finite ? "finite" : "MISS"}${pointer.seam ? " · parameter " + size(pointer.seam.parameter) : ""}`,
      `Archived joints ${body.source} · Groundward ${xyz(body.groundward)} → ZERO ${xyz(body.zero)} · Seat ${xyz(body.seat)} · sacral ${xyz(body.sacral)}`,
      `${wrist.side} Wrist ${xyz(wrist.from)} → ${xyz(wrist.toward)} · ${wrist.pose} · ${wrist.pivot}° · ${wrist.office}`,
      `Archived reach margin ${size(wrist.reach_margin)} · physical Sleeve fit held`,
      `Outbound from COB → FIVE ${xyz(outbound.toward)} · ${outbound.source}`,
      outbound.prepared ? `Prepared ${outbound.prepared.pocket} · TERM ${outbound.prepared.draft_revision} · after TURN ${outbound.prepared.preceding}` : "Prepared Pocketing held.",
      ...(this.receiving ? [
        `Own visual COB receiving · ${receiving.source} · ${receiving.target} ${xyz(receiving.from)} → COB ${xyz(receiving.via)} → Eye ${xyz(receiving.toward)}`,
        `Body-local vector ${xyz(receiving.body_vector)} · finite crossing ${receiving.finite?.finite ? "available" : "held"}`
      ] : [])
    ].join("\n")
  }
}
