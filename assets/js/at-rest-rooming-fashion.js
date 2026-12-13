import {Group, Vector3} from "three"
import {discard, marker, stroke} from "./at-rest-architecture"

const view = camera => ({...camera, center: camera.center.clone()})
const packetKey = context => JSON.stringify([
  context?.scope, context?.geometry_revision, context?.receiver_revision, context?.selected?.source
])
const geometryKey = context => JSON.stringify([
  context?.scope, context?.geometry_revision, context?.receiver_revision?.[0], context?.selected?.source
])

export class AtRestRoomingFashion {
  constructor(appliance, panel) {
    this.appliance = appliance
    this.panel = panel
    this.layer = new Group()
    this.locality = "one"
    this.status = panel.querySelector("[data-rooming-fashion-status]")
    this.saved = panel.querySelector("[data-rooming-fashion-saved]")
    this.road = panel.querySelector("[data-rooming-fashion-road]")
    this.scope = panel.querySelector("[data-rooming-fashion-scope]")
    this.pending = panel.querySelector("[data-rooming-fashion-pending]")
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
      this.request("read")
    }
  }

  refreshDraft() {
    if (!this.panel.open) return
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
    const {frame, record, road, standing, regarding} = this.reading
    this.road.textContent = road.text
    this.road.title = road.placement
    this.scope.textContent = `${road.wall} · ${road.purchasing} · ${road.reciprocal}. ${standing.office} · ${regarding.office}.`
    this.pending.textContent = record.election?.tailComputation ?
      "Elected at TWO · separate Head and Tail comparisons closed · material Qualificationing held." :
      record.election ? "Elected at TWO · material Qualificationing held." :
      record.pending?.headComputation ? "TWO retains a closed Head comparison and prospective Tail address." :
      record.pending ? "TWO retains the pending String and prospective Tail address." : "Elect a saved String at TWO."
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

  updateControls() {
    const {record, stringRevision} = this.reading || {}
    const live = Boolean(record && !this.inFlight)
    const enabled = {
      one: live, poof: live && !!record.one && this.locality === "one",
      two: live && !!record.two, save: live && !!stringRevision,
      pending: live && this.locality === "two" && !!record.two,
      elect: live && !!record.pending, confirm: live && !!record.election,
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
    this.reading = this.inFlight = this.packet = this.entry = null
    this.locality = "one"
    this.saved.replaceChildren()
    for (const element of [this.status,this.road,this.scope,this.pending,this.correspondence]) element.textContent = ""
    this.updateControls()
  }
}
