import {Group} from "three"
import {discard, marker} from "./at-rest-architecture"

const step = 0.05
const previewTick = 2
const coordinates = point => point.map(value => value.toFixed(6)).join(", ")
const distance = tick => tick === 0 ? "0.00" : (tick > 0 ? "+" : "") + (tick * step).toFixed(2)

// The prospective line belongs to the selected Door and the entering owner-local
// Standing. It is separate from the native receiver, authored marks and LOCK.
export class AtRestDoorRegard {
  constructor(appliance, panel) {
    this.appliance = appliance
    this.panel = panel
    this.detail = panel.querySelector("[data-door-particular]")
    this.reading = panel.querySelector("[data-door-reading]")
    this.status = panel.querySelector("[data-door-status]")
    this.trace = panel.querySelector("[data-door-corrections]")
    this.review = panel.querySelector("[data-door-review]")
    this.records = panel.querySelector("[data-door-records]")
    this.history = new Map()
    appliance.listen(this.review, "toggle", () => this.renderReview())
    this.markers = new Group()
    this.controls = new Map([...panel.querySelectorAll("[data-door-correction]")]
      .map(control => [control.dataset.doorCorrection, control]))
    appliance.listen(panel, "click", event => {
      const door = event.target.closest("[data-direct-door]")
      if (door) this.enter(door)
      const correction = event.target.closest("[data-door-correction]")
      if (correction) this.change(correction.dataset.doorCorrection)
    })
    appliance.listen(panel, "toggle", () => this.render())
  }

  available() {
    const {context, reciprocalNinth, roomingRegard, renderer, aperture} = this.appliance
    return context?.standing.identity === "recognized" && Boolean(context.selected) &&
      !reciprocalNinth && !roomingRegard && Boolean(renderer) && aperture.dataset.renderer === "three"
  }

  sameStanding(context, entering) {
    return context && context.scope === entering.scope && context.geometry_revision === entering.geometry_revision &&
      context.standing.turn === entering.standing.turn &&
      entering.receiver_revision.slice(0, 3).every((value, index) => value === context.receiver_revision[index])
  }

  // The fourth receiver field is the current selection, which BACK restores.
  // Regard generation orders observations but does not identify a material TURN.
  particular(context, door) {
    const {standing, selected, native_iii: native} = context
    const acquired = context.restep.acquired
    return JSON.stringify([context.scope, context.geometry_revision, context.receiver_revision.slice(0, 3),
      standing.revision, standing.turn, standing.sequence, native.phase, native.gallery?.prepared?.pocket,
      acquired?.authored_origin, acquired?.marks, acquired?.draft_revision, acquired?.pocket, acquired?.tail, acquired?.prior_eye_to_tail,
      door.id, door.source, door.origin, door.shapes[0].points, selected.door_receiver, selected.standing_cob])
  }

  record(entry, outcome) {
    const events = this.history.get(entry.key) ?? []
    events.push({generation: this.appliance.context.generation, outcome})
    this.history.set(entry.key, events)
  }

  renderReview() {
    const {entry, review, records} = this
    records.replaceChildren()
    if (!entry || !review.open || this.detail.hidden || this.panel.hidden) return
    const events = this.history.get(entry.key) ?? []
    const {standing, selected, native_iii: native} = entry.original
    const cob = selected.standing_cob
    review.querySelector("[data-door-origin]").textContent = [
      entry.door.id, entry.door.source, selected.door_receiver, "A · " + native.phase,
      "Standing revision " + standing.revision, "geometry " + entry.original.geometry_revision,
      "TURN " + standing.turn, "sequence " + standing.sequence,
      "Original " + coordinates(entry.door.origin), "edge " + coordinates(entry.axis),
      cob ? "COB " + coordinates(cob.point) + " · TIP " + coordinates(cob.tip) : "COB UNKNOWN",
      events.length ? "Ordered changes" : "No recorded changes here",
      entry.held ? "Current PRETEND held" : "No current PRETEND hold"
    ].join(" · ")
    for (const event of events) {
      const row = document.createElement("li")
      row.textContent = "Regard " + event.generation + " · " + event.outcome
      records.append(row)
    }
  }

  enter(button) {
    const app = this.appliance
    if (this.pending || !this.available()) return
    if (this.entry) {
      this.status.textContent = "Use BACK before electing another Door."
      return
    }

    const door = app.things.get(button.dataset.directDoor)
    if (!door || door.shapes[0]?.points.length !== 4) return
    const [from, toward] = door.shapes[0].points
    const edge = toward.map((value, index) => value - from[index])
    const width = Math.hypot(...edge)
    if (!Number.isFinite(width) || width < 2 * previewTick * step) return
    const entering = app.context
    const view = {...app.model.view, center: app.model.view.center.clone()}
    this.pending = true
    app.select(door.id, false, () => {
      this.pending = false
      if (!this.sameStanding(app.context, entering) || app.context.selected?.source !== door.source) {
        this.status.textContent = "The entering Standing changed. Elect the current Door again."
        return
      }
      this.review.open = false
      this.entry = {
        key: this.particular(app.context, door), original: app.context,
        door, entering, view, button, axis: edge.map(value => value / width), limit: Math.floor(width / (2 * step)),
        ticks: [], log: [], held: false
      }
      app.act("center")
      this.status.textContent = "Door centered for PRETEND."
      this.render()
      this.controls.get("hold").focus({preventScroll: true})
    })
  }

  change(action) {
    const app = this.appliance
    const entry = this.entry
    if (!entry || this.pending || !this.available() || this.controls.get(action)?.disabled) return
    if (!this.sameStanding(app.context, entry.entering) || app.context.selected?.source !== entry.door.source ||
        this.particular(app.context, entry.door) !== entry.key) return
    const before = entry.ticks.at(-1) ?? 0
    switch (action) {
      case "hold":
        entry.held = true
        this.status.textContent = "Center held for PRETEND."
        break
      case "preview":
        entry.ticks.push(previewTick)
        break
      case "push":
      case "pull":
        entry.ticks.push(before + (action === "push" ? 1 : -1))
        break
      case "inverse":
        entry.ticks.pop()
        break
      case "reset":
        entry.ticks.length = 0
        break
      case "withhold":
        this.status.textContent = "Withheld. The center and current proposal remain available."
        break
      case "withdraw":
        entry.held = false
        this.status.textContent = "Election withdrawn. The Door, original Mark and proposal remain available."
        break
      case "back":
        this.pending = true
        app.select(entry.entering.selected.id, false, () => {
          this.pending = false
          if (app.selected !== entry.entering.selected.id || !this.sameStanding(app.context, entry.entering)) {
            this.render()
            this.status.textContent = "BACK could not restore the entering Standing."
            return
          }
          this.record(entry, "BACK · proposal ended at " + distance(before) + " EX-TENT")
          this.entry = null
          app.model.view = entry.view
          app.invalidate()
          this.render()
          this.status.textContent = "BACK restored the entering view and selection. The Regard revision is recorded separately."
          entry.button.focus({preventScroll: true})
        })
        return
    }
    if (["preview", "push", "pull", "inverse", "reset"].includes(action)) {
      const after = entry.ticks.at(-1) ?? 0
      const label = {preview: "Preview", push: "PUSH", pull: "PULL", inverse: "Inverse", reset: "Reset proposal"}[action]
      entry.log.push(label + " " + distance(before) + " → " + distance(after) + " EX-TENT")
      this.status.textContent = entry.log.at(-1)
      this.record(entry, entry.log.at(-1))
    } else {
      const label = {hold: "Hold", withhold: "Withhold", withdraw: "Withdraw election"}[action]
      this.record(entry, label + " · " + distance(before) + " EX-TENT")
    }
    this.render()
  }

  render() {
    const app = this.appliance
    const {context} = app
    this.panel.hidden = !this.available()
    if (this.scope !== context?.scope || context?.standing.identity !== "recognized") {
      this.history.clear()
      this.entry = null
      this.trace.replaceChildren()
      this.status.textContent = ""
      this.scope = context?.scope
    }
    if (this.entry && !this.pending && (!this.sameStanding(context, this.entry.entering) ||
        (context.selected?.source === this.entry.door.source &&
          this.particular(context, this.entry.door) !== this.entry.key))) {
      this.entry = null
      this.status.textContent = "The owner-local Standing changed. The previous proposal is closed."
    }
    const entry = this.entry
    const currentDoor = entry && context?.selected?.source === entry.door.source
    this.detail.hidden = !currentDoor
    if (!currentDoor || this.panel.hidden) this.review.open = false
    this.renderReview()
    if (!currentDoor || this.panel.hidden || !this.panel.open) {
      this.clearMarkers()
      return
    }
    const tick = entry.ticks.at(-1) ?? 0
    const proposal = entry.door.origin.map((value, index) => value + tick * step * entry.axis[index])
    const cob = context.selected?.standing_cob
    const fields = {
      door: entry.door.id,
      source: entry.door.source,
      center: coordinates(entry.door.origin),
      axis: coordinates(entry.axis),
      proposal: coordinates(proposal) + " · " + distance(tick) + " EX-TENT along the ordered Door edge",
      cob: cob ? coordinates(cob.point) + " · TIP " + coordinates(cob.tip) : "UNKNOWN",
      custody: "Current owner-local Standing · TURN " + context.standing.turn +
        (context.restep.acquired ? " · retained material" : " · material receipt empty"),
      readiness: (entry.held ? "Center held for PRETEND" : "Center prepared") +
        " · " + (context.native_iii.token || context.restep.token ? "Native LOCK present" : "Native LOCK absent") +
        " · " + (app.element("detent").textContent ? "Detent receipt present" : "Loaded Detent UNKNOWN")
    }
    for (const [name, value] of Object.entries(fields)) this.reading.querySelector(`[data-door-field="${name}"]`).textContent = value
    this.trace.replaceChildren(...entry.log.map(item => {
      const row = document.createElement("li")
      row.textContent = item
      return row
    }))
    for (const [name, disabled] of Object.entries({
      hold: entry.held, preview: !entry.held || entry.ticks.length > 0,
      push: !entry.held || !entry.ticks.length || tick >= entry.limit,
      pull: !entry.held || !entry.ticks.length || tick <= -entry.limit,
      inverse: !entry.held || !entry.ticks.length,
      reset: !entry.ticks.length, withdraw: !entry.held
    })) this.controls.get(name).disabled = disabled
    this.clearMarkers()
    this.markers.add(marker(entry.door.origin, 0xf3ca83, .028))
    if (tick) this.markers.add(marker(proposal, 0x76c9c6, .028))
    if (cob) this.markers.add(marker(cob.point, 0xa9c5e7, .032))
    app.scene.add(this.markers)
    app.invalidate()
  }

  clearMarkers() {
    if (!this.markers.parent) return
    this.markers.removeFromParent()
    discard(this.markers)
    this.appliance.invalidate()
  }
}
