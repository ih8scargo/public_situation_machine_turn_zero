import {discard, stroke} from "./at-rest-architecture"

const [MIN_INDEX, LAST_INDEX] = [0, 144]

export class RoundaboutRegarding {
  constructor(appliance, panel) {
    this.appliance = appliance
    this.panel = panel
    this.speed = panel.querySelector("[data-roundabout-speed]")
    this.status = panel.querySelector("#at-rest-roundabout-status")
    this.condition = panel.querySelector("#at-rest-roundabout-condition")
    this.law = panel.querySelector("#at-rest-roundabout-law")
    this.measures = panel.querySelector("#at-rest-roundabout-measures")
    appliance.listen(panel, "toggle", () => {
      if (!panel.open) this.release()
    })
    appliance.listen(panel, "click", event => {
      const action = event.target.closest("[data-roundabout]")?.dataset.roundabout
      if (action) this.command(action)
    })
    appliance.listen(panel, "keydown", event => {
      if (event.key !== "Escape" || !this.prior) return
      event.preventDefault()
      this.release()
      panel.querySelector("summary").focus()
    })
  }

  command(action) {
    if (action === "elect") return this.elect()
    if (!this.prior) return
    switch (action) {
      case "return": this.release(); return
      case "play": this.frame ? this.pause() : this.play(); break
      case "reverse": this.direction *= -1; break
      case "previous": this.step(-1); break
      case "next": this.step(1); break
      case "landing": this.regardLanding(); break
      case "occupied": this.condition.textContent = this.course.occupation.refusal; break
    }
    this.controls()
  }

  elect() {
    const {appliance} = this
    if (this.request || this.prior || !appliance.scene || !appliance.nativeBasisA) return
    const context = appliance.context
    const chart = appliance.reciprocalNinth ? "B" : "A"
    const request = this.request = Symbol()
    appliance.sendPreference("at-rest-roundabout-read", {
      chart, a: appliance.nativeBasisA, revision: appliance.root.dataset.build,
      source: context.selected.source
    }, ({reading, law, missing, refusal}) => {
      if (this.request !== request) return
      this.request = null
      if (context !== appliance.context || !this.panel.open) return
      if (refusal) {
        this.status.textContent = refusal
        return
      }
      const view = appliance.model.view
      this.prior = {...view, center: view.center.clone()}
      this.course = reading
      this.direction = 1
      this.index = 0
      this.law.textContent = (law.catalogue.inscription ?? law.catalogue.refusal) +
        " · Integrated Projectioning HELD. " + missing.join(" ")
      this.draw()
      this.controls()
    })
  }

  step(direction) {
    this.pause()
    const quarters = this.course.quarters
    const quarter = direction > 0 ? quarters.find(i => i > this.index) :
      quarters.findLast(i => i < this.index)
    if (quarter !== undefined) this.index = quarter
    this.draw()
  }

  play() {
    const start = this.index
    const endpoint = this.direction === 1 ? LAST_INDEX : MIN_INDEX
    if (start === endpoint) return
    let previous = performance.now()
    let carry = 0
    const advance = now => {
      const elapsed = Math.min(now - previous, 100)
      previous = now
      carry += elapsed * Number(this.speed.value) / 1000
      const step = Math.floor(carry)
      if (step > 0) {
        carry -= step
        this.index = Math.max(MIN_INDEX, Math.min(LAST_INDEX, this.index + step * this.direction))
        this.draw()
      }
      if (this.index === (this.direction === 1 ? LAST_INDEX : MIN_INDEX)) {
        this.frame = null
        this.controls()
      } else {
        this.frame = requestAnimationFrame(advance)
      }
    }
    this.frame = requestAnimationFrame(advance)
  }

  pause() {
    if (this.frame) cancelAnimationFrame(this.frame)
    this.frame = null
  }

  draw() {
    const station = this.course.stations[this.index]
    const {appliance, prior} = this
    const radians = station.degrees * Math.PI / 180
    appliance.model.view = {...prior, center: prior.center.clone(), yaw: prior.yaw + radians}
    this.mark(prior.center.toArray(), station.a)
    const name = this.index === 0 ? "ZERO" : String(this.index)
    this.status.textContent = "Placed " + name + " · " + station.degrees.toFixed(2) + "° · View " + this.course.chart
    this.measures.textContent = JSON.stringify({
      placed: station, spatial_source: this.course.spatial_source,
      rail: this.course.rail, junction: this.course.junction
    }, null, 2)
  }

  regardLanding() {
    this.pause()
    const point = this.course.rail.destination?.point
    if (point) this.mark(this.appliance.camera.position.toArray(), point)
    this.condition.textContent = this.course.next_landing.standing + " · " + this.course.next_landing.refusal
  }

  mark(from, toward) {
    this.clearMark()
    this.marking = stroke([from, toward], 0xffcf89)
    this.appliance.scene.add(this.marking)
    this.appliance.invalidate()
  }

  clearMark() {
    if (!this.marking) return
    this.marking.removeFromParent()
    discard(this.marking)
    this.marking = null
  }

  release() {
    this.request = null
    if (!this.prior) return
    this.pause()
    this.clearMark()
    this.appliance.model.view = this.prior
    this.appliance.invalidate()
    this.prior = null
    this.course = null
    this.status.textContent = "Returned to the entering Regard."
    this.condition.textContent = ""
    this.law.textContent = ""
    this.measures.textContent = ""
    this.controls()
  }

  controls() {
    const active = Boolean(this.prior)
    for (const button of this.panel.querySelectorAll("[data-roundabout]")) {
      const action = button.dataset.roundabout
      button.disabled = action === "elect" ? active : !active
      if (action === "play") button.textContent = this.frame ? "Pause course" : "Play course"
      if (action === "reverse") button.setAttribute("aria-pressed", String(active && this.direction < 0))
    }
  }
}
