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
    this.issuing = aperture.element("two-issuing")
    this.seat = aperture.element("two-seat")
    this.chart = aperture.element("two-chart")
    this.reading = aperture.element("two-reading")
    this.head = aperture.element("two-head")

    aperture.listen(disclosure, "toggle", () => this.refresh())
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
    aperture.listen(this.issuing, "click", () => this.compare("issuing"))
    aperture.listen(this.seat, "click", () => this.compare("seat"))
    aperture.listen(this.chart, "click", () => {
      this.chartOverride = (this.chartOverride ?? (aperture.reciprocalNinth ? "B" : "A")) === "A" ? "B" : "A"
      this.chart.setAttribute("aria-pressed", String(this.chartOverride === "B"))
      this.refresh()
    })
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
    this.center.disabled = this.issuing.disabled = this.seat.disabled = true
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
    const chart = this.chartOverride ?? (aperture.reciprocalNinth ? "B" : "A")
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
        .replaceAll("ZERO,ZERO", "ZERO, ZERO")
      if (office === "succession") {
        this.transfer = reading
        this.head.hidden = false
      }
      if (office === "origins") {
        this.origins = reading
        this.center.disabled = this.issuing.disabled = this.seat.disabled =
          !aperture.renderer || aperture.aperture.dataset.renderer === "fallback"
        if (this.afterRead) {
          const next = this.afterRead
          this.afterRead = null
          this.compare(next)
        }
      }
    })
  }

  describe(office, reading) {
    if (office === "origins") return "Chart " + reading.chart + ". " +
      reading.human.required + " " + reading.machine.required
    if (office === "computering") return reading.real_real.standing + " " + reading.door_assignment.required
    const {archway} = this.aperture.context?.restep?.acquired ?? {}
    return [`Signed terminal through Head in chart ${reading.chart}.`,
      archway?.incoming?.inscription, archway?.incoming?.direction ?? archway?.incoming?.relation,
      archway?.outgoing?.inscription, archway?.outgoing?.direction ?? archway?.outgoing?.relation,
      reading.following_lanterning.required, "Mounted terminal and Landing receipt remain HELD."].filter(Boolean).join(" ")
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

  compare(office) {
    const {aperture, origins} = this
    if (!origins || !aperture.renderer || aperture.contacts.size || aperture.architecture) return
    this.shakeOff(false)
    const view = aperture.model.view
    this.prior = {view: {...view, center: view.center.clone()}, focus: document.activeElement}
    const seat = office === "seat"
    const signed = seat ? origins.seat_taking : origins.issuing_comparison
    const reference = signed.native_comparison
    const lines = seat
      ? [[reference.axle, 0x7eacba], [reference.body, 0xefbb85], [reference.needle, 0xe6d7a2],
        [reference.detached_half, 0xffcf89], ...[...reference.drops, ...reference.horizontal].map(path => [path, 0x83ad98]),
        ...signed.half_offices.map(({from, toward}, i) => [[from.native, toward.native], [0x86bfce, 0xc4a4da][i]])]
      : [[reference.body, 0xefbb85], [reference.prospect, 0xffcf89],
        [reference.aperture_outline, 0x7eacba], [reference.seam, 0x83ad98]]
    this.comparison = lines.map(([path, color]) => stroke(path, color))
    aperture.scene.add(...this.comparison)
    if (seat) view.center.fromArray(signed.axial_zero.native).lerp(
      view.center.clone().fromArray(reference.needle[1]), 0.35)
    else view.center.fromArray(signed.voicing.native).lerp(
      view.center.clone().fromArray(signed.reliable_aperture_center.native), 0.5)
    view.range = seat ? 4.5 : 6
    view.zoom = 1
    this.disclosure.dataset.regard = office
    this.leave.hidden = false
    this.reading.textContent = seat
      ? `${signed.office}. ${signed.occupied ? "Seat taken" : "Seat available"}. Axial ZERO, ZERO and the horizontal Hip and sacral readings retain their own localities. ${signed.half_offices.map(({office, direction}) =>
        `${office} · (${direction.signed.join(", ")})`).join(". ")}. ${signed.required}`
      : `${signed.human_originating_from}. ${signed.fourth_office}. ${signed.aperture_outline_office}. The registered comparison exposes the issuing direction and receiving basis. The actual issuing point, pupil and fitted transformation remain open.`
    aperture.invalidate()
  }

  shakeOff(restoreFocus) {
    if (!this.prior) return
    const {aperture} = this
    aperture.model.view = this.prior.view
    if (this.comparison) {
      aperture.scene.remove(...this.comparison)
      for (const line of this.comparison) discard(line)
      this.comparison = null
    }
    if (this.origins) this.reading.textContent = this.describe("origins", this.origins)
    if (restoreFocus) this.prior.focus?.focus({preventScroll: true})
    this.prior = null
    this.lower.disabled = true
    this.leave.hidden = true
    delete this.disclosure.dataset.regard
    aperture.invalidate()
  }
}
