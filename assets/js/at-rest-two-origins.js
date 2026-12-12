// The existing NINTH disclosure borrows the ordinary camera for a reversible comparison.
import {discard, stroke} from "./at-rest-architecture"

export class TwoOriginsRegarding {
  constructor(aperture, disclosure) {
    this.aperture = aperture
    this.disclosure = disclosure
    this.pending = new Map()
    this.center = aperture.element("two-center")
    this.lower = aperture.element("two-lower")
    this.leave = aperture.element("two-return")
    this.reading = aperture.element("two-reading")
    this.head = aperture.element("two-head")

    aperture.listen(disclosure, "toggle", () => {
      if (disclosure.open) this.refresh()
      else this.refresh()
    })
    for (const office of ["computering", "succession"]) {
      const section = aperture.element("two-" + office)
      aperture.listen(section, "toggle", () => {
        if (disclosure.open && section.open) this.read(office)
        else if (office === "succession") this.releaseBearing()
      })
    }
    aperture.listen(this.center, "click", () => this.elect("center"))
    aperture.listen(this.lower, "click", () => this.elect("lower_left"))
    aperture.listen(this.leave, "click", () => this.shakeOff(true))
    aperture.listen(this.head, "click", () => this.electBearing())

    aperture.listen(aperture.root, "pointerdown", event => {
      if (!disclosure.contains(event.target)) this.shakeOff(false)
    }, {capture: true})
    aperture.listen(aperture.root, "keydown", event => {
      if (event.key === "Escape" && this.prior) {
        this.shakeOff(disclosure.contains(event.target))
        event.preventDefault()
        event.stopPropagation()
      } else if (!disclosure.contains(event.target)) this.shakeOff(false)
    }, {capture: true})
  }

  refresh() {
    this.shakeOff(false)
    this.pending.clear()
    this.releaseBearing()
    this.origins = null
    this.center.disabled = true
    this.lower.disabled = true
    if (!this.disclosure.open) return
    this.read("origins")
    for (const office of ["computering", "succession"]) {
      if (this.aperture.element("two-" + office).open) this.read(office)
    }
  }

  read(office) {
    const {aperture} = this
    if (!aperture.context) return
    const chart = aperture.reciprocalNinth ? "B" : "A"
    const source = aperture.things.get("ninth-perch").source
    const request = Symbol()
    this.pending.set(office, request)
    const status = office === "origins" ? this.reading : aperture.element("two-" + office + "-standing")
    const measures = aperture.element("two-" + (office === "origins" ? "" : office + "-") + "measures")
    status.textContent = "Reading the signed source…"
    measures.textContent = ""
    aperture.sendPreference("at-rest-two-zero-read", {
      office, chart, revision: aperture.root.dataset.build, source
    }, ({reading, refusal}) => {
      if (this.pending.get(office) !== request || !this.disclosure.open) return
      this.pending.delete(office)
      status.textContent = refusal ?? this.describe(office, reading)
      if (!reading) return
      measures.textContent = JSON.stringify(reading, null, 2)
      if (office === "succession") {
        this.transfer = reading
        this.head.hidden = false
      }
      if (office === "origins") {
        this.origins = reading
        this.center.disabled = !aperture.renderer || aperture.aperture.dataset.renderer === "fallback"
      }
    })
  }

  describe(office, reading) {
    if (office === "origins") return "Chart " + reading.chart + ". " +
      reading.human.required + " " + reading.machine.required
    if (office === "computering") return reading.real_real.standing + " " + reading.door_assignment.required
    return "Signed terminal through Head in chart " + reading.chart +
      ". " + reading.following_lanterning.required + " Mounted terminal and Landing receipt remain HELD."
  }

  electBearing() {
    const {aperture, transfer} = this
    if (this.bearing) {
      this.removeBearing()
      return
    }
    if (!transfer || !aperture.renderer || aperture.aperture.dataset.renderer === "fallback") return

    this.bearing = stroke(transfer.elected_axis.head, 0xffcf89)
    aperture.scene.add(this.bearing)
    this.head.setAttribute("aria-pressed", "true")
    this.head.textContent = "Shake off Head Bearing"
    aperture.invalidate()
  }

  removeBearing() {
    if (!this.bearing) return
    this.aperture.scene.remove(this.bearing)
    discard(this.bearing)
    this.bearing = null
    this.head.setAttribute("aria-pressed", "false")
    this.head.textContent = "Regard elected Head Bearing"
    this.aperture.invalidate()
  }

  releaseBearing() {
    this.removeBearing()
    this.transfer = null
    this.head.hidden = true
  }

  elect(locality) {
    const {aperture, origins} = this
    if (!origins || !aperture.renderer || aperture.aperture.dataset.renderer === "fallback" ||
        aperture.contacts.size || aperture.ninthDrag || aperture.ninthDraftPrior ||
        aperture.architecture || aperture.ribbonPreview || aperture.groundwardBrowse ||
        (locality === "lower_left" && this.disclosure.dataset.regard !== "center")) return

    const view = aperture.model.view
    if (!this.prior) {
      this.prior = {view: {...view, center: view.center.clone()}, focus: document.activeElement}
    }
    // The ordinary renderer is in native A, including during reciprocal B Regarding.
    view.center.fromArray(origins.transverse.monitor[locality].native)
    this.disclosure.dataset.regard = locality
    this.lower.disabled = locality !== "center"
    this.leave.hidden = false
    aperture.invalidate()
    if (locality === "lower_left") this.leave.focus({preventScroll: true})
  }

  shakeOff(restoreFocus) {
    if (!this.prior) return
    const {aperture} = this
    aperture.model.view = this.prior.view
    if (restoreFocus) this.prior.focus?.focus({preventScroll: true})
    this.prior = null
    this.lower.disabled = true
    this.leave.hidden = true
    delete this.disclosure.dataset.regard
    aperture.invalidate()
  }
}
