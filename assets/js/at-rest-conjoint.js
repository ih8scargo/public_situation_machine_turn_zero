import {Group} from "three"
import {discard, marker, stroke} from "./at-rest-architecture"

const colors = [0xffd18b, 0xf2ac79, 0xe3a3a3, 0xb6d9ff, 0x91e1d1, 0xd1b7fc, 0xffc9a6, 0x97c6f5, 0xffdf9a, 0xfff0cb]
const copyView = view => ({...view, center: view.center.clone()})

export class AtRestConjoint {
  constructor(appliance, panel) {
    this.appliance = appliance
    this.panel = panel
    this.group = new Group()
    this.status = panel.querySelector("[data-conjoint-status]")
    this.inscription = panel.querySelector("[data-conjoint-inscription]")
    this.offices = panel.querySelector("[data-conjoint-offices]")
    this.computering = panel.querySelector("[data-conjoint-computering]")
    this.held = panel.querySelector("[data-conjoint-held]")
    this.history = panel.querySelector("[data-conjoint-history]")
    this.historyStatus = panel.querySelector("[data-conjoint-history-status]")
    appliance.listen(this.history, "toggle", event => {
      if (event.target === this.history) this.drawWorkshop()
    })
    this.measures = panel.querySelector("[data-conjoint-measures]")
    appliance.listen(panel, "toggle", event => {
      if (event.target !== panel) return
      if (panel.open && !this.token && !this.request) {
        if (appliance.ninthDraftPrior) this.status.textContent = "Return from the draft editor to regard from NINTH."
        else this.read("elect")
      }
      if (!panel.open) this.release()
    })
    appliance.listen(panel, "click", event => {
      const button = event.target.closest("[data-conjoint-action]")
      if (!button) return
      if (button.dataset.conjointAction === "return") {
        this.close()
        panel.querySelector("summary").focus()
      } else {
        this.read(button.dataset.conjointAction)
      }
    })
    const escape = event => {
      if (event.key !== "Escape" || !panel.open) return
      event.preventDefault()
      event.stopImmediatePropagation()
      this.close()
      panel.querySelector("summary").focus()
    }
    appliance.listen(panel, "keydown", escape)
    appliance.listen(appliance.canvas, "keydown", escape, {capture: true})
  }

  synchronize(context) {
    const available = context.selected?.id === "ninth-perch"
    this.panel.hidden = !available
    if (!available || (this.bound && this.bound !== context)) {
      this.release(false)
      this.panel.open = false
    }
  }

  read(action) {
    const {appliance, panel} = this
    const context = appliance.context
    if (!context?.selected || context.selected.id !== "ninth-perch" || !appliance.scene ||
        this.request || appliance.ninthDraftPrior) return
    const request = this.request = Symbol()
    this.bound = context
    this.controls()
    appliance.sendPreference("at-rest-conjoint", {
      action, token: this.token, source: context.selected.source, revision: appliance.root.dataset.build
    }, ({reading, token, refusal}) => {
      if (this.request !== request) return
      this.request = null
      if (context !== appliance.context || !panel.open) return
      if (refusal) {
        this.release(false)
        this.status.textContent = refusal
        return
      }
      if (!this.token) {
        this.entered = copyView(appliance.model.view)
        appliance.scene.add(this.group)
      }
      if (reading.chart === "B" && this.chart !== "B") {
        this.fromA = copyView(appliance.model.view)
        appliance.viewFrom(reading.regarding.reciprocal_from, reading.regarding.reciprocal_toward)
      } else if (reading.chart === "A" && this.fromA) {
        appliance.model.view = this.fromA
        this.fromA = null
      }
      this.chart = reading.chart
      this.token = token
      this.draw(reading)
      this.controls()
    })
  }

  draw(reading) {
    this.workshop = reading.workshop
    this.historyLayer = null
    discard(this.group)
    const officeRows = reading.sections.map(({name, source, geometry}, index) => {
      const color = colors[index]
      for (const {points, kind} of geometry) {
        if (kind === "point") this.group.add(marker(points[0], color, 0.045))
        else if (points.length > 1) this.group.add(stroke(points, color, {closed: kind === "face"}))
      }
      const row = document.createElement("li")
      row.style.setProperty("--regard-ink", "#" + color.toString(16))
      row.textContent = name
      row.title = source
      return row
    })
    const heldRows = reading.held.map(({office, required}) => {
      const row = document.createElement("li")
      const title = document.createElement("strong")
      title.textContent = office
      row.append(title, " · ", required)
      return row
    })
    const {file, acquired_file: acquiredFile, folder} = reading.groundward
    const origin = acquiredFile?.descriptor.label || file?.descriptor.label || folder?.label
    const furnished = [
      [reading.computing.real_real, origin || reading.groundward.standing],
      [reading.computing.real_pretend, "Mixing Region"],
      [reading.computing.pretend_pretend, "Main Projectioning-er"]
    ]
    this.computering.replaceChildren(...furnished.flatMap(([entry, locality]) => {
      if (!entry) return []
      const term = document.createElement("dt")
      term.textContent = entry.office
      const description = document.createElement("dd")
      description.textContent = locality
      return [term, description]
    }))
    this.offices.replaceChildren(...officeRows)
    this.held.replaceChildren(...heldRows)
    this.panel.dataset.chart = reading.chart
    this.status.textContent = [
      "View " + reading.chart, reading.material.standing
    ].join(" · ")
    this.inscription.textContent = reading.material.inscription || ""
    this.inscription.hidden = !reading.material.inscription
    this.measures.textContent = JSON.stringify(reading, null, 2)
    this.drawWorkshop()
  }

  drawWorkshop() {
    if (this.historyLayer) {
      this.historyLayer.removeFromParent()
      discard(this.historyLayer)
      this.historyLayer = null
    }
    this.historyStatus.textContent = ""
    if (this.history.open && this.workshop) {
      const {geometry, course, offset, passage} = this.workshop
      const layer = this.historyLayer = new Group()
      const ink = {course: 0xffae78, offset: 0xc7a9ff, projection: 0xf3d58b}
      for (const {points, kind, office} of geometry) {
        const color = ink[office] || 0xa1d7ef
        layer.add(kind === "point" ? marker(points[0], color, 0.028) :
          stroke(points, color, {dashed: true}))
      }
      this.group.add(layer)
      const [four, three] = offset.events
      this.historyStatus.textContent = [
        `FOUR ${four.parameter_degrees}° → THREE ${three.parameter_degrees}° · recurring FOUR HELD.`,
        `One Door · ${passage.quadranglementing.measured_count} measured boundary samples across both passes.`,
        course.loop_collision ? "Upper loop meets occupied departure stock." : ""
      ].join(" ")
    }
    if (this.token) this.appliance.invalidate()
  }

  controls() {
    for (const button of this.panel.querySelectorAll("[data-conjoint-action]")) {
      const action = button.dataset.conjointAction
      button.disabled = Boolean(this.request) || (action !== "elect" && (!this.token || action === this.chart))
      if (action === "elect") button.hidden = Boolean(this.token)
    }
  }

  close() {
    this.release()
    this.panel.open = false
  }

  release(notify = true) {
    const {appliance} = this
    this.request = null
    if (notify && this.token && this.bound === appliance.context) {
      appliance.sendPreference("at-rest-conjoint", {
        action: "return", token: this.token, source: this.bound.selected.source,
        revision: appliance.root.dataset.build
      }, () => {})
    }
    this.group.removeFromParent()
    discard(this.group)
    this.workshop = this.historyLayer = null
    this.history.open = false
    this.historyStatus.textContent = ""
    if (this.entered) {
      appliance.model.view = this.entered
      appliance.invalidate()
    }
    this.entered = this.fromA = this.chart = this.token = this.bound = null
    delete this.panel.dataset.chart
    this.inscription.textContent = this.measures.textContent = this.status.textContent = ""
    this.inscription.hidden = true
    this.computering.replaceChildren()
    this.offices.replaceChildren()
    this.held.replaceChildren()
    this.controls()
  }
}
