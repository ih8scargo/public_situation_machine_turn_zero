import {Group} from "three"
import {describeSampledOutline, discard, measureSampledOutline, stroke} from "./at-rest-architecture"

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
    this.cameraReading = panel.querySelector("#at-rest-roundabout-camera")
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
      const passage = reading.prepared_passage
      const clear = passage.central_corridor_clear
        ? "The prepared Ribbon clears the central sightline."
        : "The prepared Ribbon contacts the central sightline corridor."
      this.law.textContent = (law.catalogue.inscription ?? law.catalogue.refusal) +
        " · Plump Croissant Pair Regarding compares the archived Glass surfaces and the current pane. " +
        `ROUNDABOUT PRETEND · YT outward, AROUND ABOUT the Seat, XT return through ${passage.door}. ` +
        clear + " Integrated Projectioning HELD. " + missing.join(" ")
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
      rail: this.course.rail, junction: this.course.junction,
      prepared_passage: this.course.prepared_passage, glass: this.course.glass
    }, null, 2)
  }

  readCamera(view, camera) {
    if (!this.prior || !this.cameraReading) return
    const format = value => value.map(n => Number(n.toFixed(6))).join(", ")
    const direction = camera.getWorldDirection(camera.position.clone()).toArray()
    const identity = this.appliance.context.standing.identity
    const scope = identity === "recognized" ? "Authenticated local session" : "Current local session"
    this.cameraReading.textContent = `${scope} · rendered scene Eye (${format(view.eye)}) · target (${format(view.center)}) · ` +
      `direction (${format(direction)}) · reference UP (${format(camera.up.toArray())}) · yaw ${(view.yaw * 180 / Math.PI).toFixed(2)}°`
    this.cameraReading.hidden = false
  }

  regardLanding() {
    this.pause()
    const point = this.course.rail.destination?.point
    if (point) this.mark(this.appliance.camera.position.toArray(), point)
    const {junction, next_landing: landing} = this.course
    const placement = junction ?
      "ALONGSIDE WITH · STANDING FROM HERE OVER ACROSS TOWARD NEXT · Bearinging FOR Bearinging FOR Regarding. " :
      ""
    this.condition.textContent = placement + landing.standing + " · " + landing.refusal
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
    if (this.cameraReading) {
      this.cameraReading.hidden = true
      this.cameraReading.textContent = ""
    }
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

export class AtRestTamping {
  constructor(app, panel) {
    this.app = app
    this.panel = panel
    this.output = panel.querySelector("output")
    this.measures = panel.querySelector("pre")
    this.hands = panel.querySelector("#at-rest-tamping-hands")
    this.handTarget = panel.querySelector("#at-rest-tamping-hand-target")
    this.handInputs = Array.from(this.hands.querySelectorAll("[data-hand]"))
    for (const input of this.handInputs) app.listen(input, "click", () => {
      if (!this.token || !this.bilateral) return
      input.value = input.value === "filed" ? "forearm" : "filed"
      this.paintHand(input)
    })
    app.listen(panel, "click", event => {
      const action = event.target.closest("[data-tamping]")?.dataset.tamping
      if (action) this.request(action)
    })
    app.listen(panel, "toggle", () => {
      if (!panel.open && this.token) this.request("return")
    })
    app.listen(panel, "keydown", event => {
      if (event.key === "Escape" && this.token) {
        event.preventDefault()
        this.request("return")
        panel.querySelector("summary").focus()
      }
    })
  }

  synchronize(id) {
    this.clear()
    this.panel.open = false
    this.panel.hidden = id !== "pointingable"
  }

  request(action) {
    if (this.pending || this.app.selected !== "pointingable") return
    if (action !== "elect" && !this.token) return
    const context = this.app.context
    const request = this.pending = Symbol()
    this.app.sendPreference("at-rest-tamping", {
      revision:this.app.root.dataset.build, source:context.selected.source, action, token:this.token
    }, ({token,reading,returned,refusal}) => {
      if (request !== this.pending) return
      this.pending = null
      if (this.app.context !== context) return
      if (refusal) {
        this.output.textContent = refusal
        return
      }
      if (returned || !this.panel.open) {
        this.clear()
        this.output.textContent = "Returned to the entering reliable-center Regard."
        return
      }
      this.token = token
      this.paint(reading)
    })
  }

  paint(reading) {
    this.clearMark()
    const prepared = reading.position === "tamp"
    this.marking = new Group()
    this.marking.add(stroke(reading.native_reference_boundary, 0x83dfd3, {closed: true}))
    if (prepared) {
      const boundary = reading.native_boundary
      this.marking.add(stroke([...boundary, boundary[0]], 0xffce8b, {dashed: true}))
    }
    this.app.scene.add(this.marking)
    this.app.invalidate()
    this.panel.dataset.position = reading.position
    this.panel.dataset.chart = reading.chart
    this.bilateral = reading.bilateral
    this.hands.hidden = !this.bilateral
    if (this.bilateral) {
      this.handTarget.textContent = `Shared TAMPING target ${this.handPoint(this.bilateral.target)}. Archived synthetic Body comparison. Individual Index geometry and installed wrist support are unregistered.`
      for (const input of this.handInputs) this.paintHand(input)
    }
    const reference = measureSampledOutline(reading.native_reference_boundary)
    const elected = measureSampledOutline(reading.native_boundary)
    this.measures.textContent = JSON.stringify({...reading, outline_measures: {reference, elected}}, null, 2)
    const position = prepared ? "Held Square (solid) · prepared TAMP OUT (dashed)" : "Held Square (solid)"
    const assembly = reading.material_section?.seventh_assembly
    const issuing = assembly?.furnishing_tip
    const preparedIssuing = issuing?.prepared_through?.wall
    const cage = assembly?.needle_cage_comparison
    const pinning = assembly?.pinning_course
    const intersection = cage?.intersection
    const region = cage?.region === "pretending" ?
      ` Region FOR PRETENDING · shaft ${cage.shaft_length.toFixed(3)} u · short of the plane by ${intersection.signed_distance_from_tip.toFixed(6)} u.` : ""
    const contact = intersection && !intersection.in_shaft ?
      `ZEROETH Needle → CAGE · finite shaft misses the plane · root t=${intersection.parameter.toFixed(6)}, edge margin ${intersection.edge_margin.toFixed(6)} u.` :
      intersection && !intersection.inside ?
        `ZEROETH Needle → CAGE · outside the finite opening · edge margin ${intersection.edge_margin.toFixed(6)} u.` :
        cage ? "ZEROETH Needle → CAGE · supported contact unavailable." : ""
    this.output.textContent = "View " + reading.chart + " · " + position +
      ` · Held Square · ${describeSampledOutline(reference)}.` +
      (prepared ? ` Prepared TAMP OUT · ${describeSampledOutline(elected)}.` : "") +
      " Independent finite Ray meeting remains held. Cutting requires signed material and complementary volume operands." +
      (preparedIssuing ? ` YT TOWARD YT · prepared FOUR at t=${Number(preparedIssuing.parameter.toFixed(6))}. Fitted issuing and receiving joint unavailable.` : "") +
      (pinning ? ` File ${pinning.toward.file_id} · TURN ${pinning.toward.turn} from filed TURN ${pinning.from.turn} · Needle occasion ${pinning.needle.occasion}. Same installed PINNING opening held.` : "") +
      (contact ? " " + contact : "") + region
    this.panel.querySelector('[data-tamping="elect"]').disabled = true
    for (const button of this.panel.querySelectorAll("[data-tamping-move]")) button.disabled = false
  }

  clearMark() {
    if (!this.marking) return
    this.marking.removeFromParent()
    discard(this.marking)
    this.marking = null
    this.app.invalidate()
  }

  handPoint(point) {
    return "[" + point.map(n => Number(n.toFixed(6))).join(", ") + "]"
  }

  paintHand(input) {
    const side = input.dataset.hand
    input.setAttribute("aria-pressed", String(input.value === "forearm"))
    const hand = this.bilateral?.[side]
    const pose = hand?.poses[input.value]
    const output = this.panel.querySelector(`#at-rest-tamping-${side}-reading`)
    if (!pose) {
      output.replaceChildren()
      return
    }
    const cut = pose.cut
    const incidence = cut?.finite ? "Finite comparison meets plane." :
      cut ? "Finite hand interval misses the plane opening." : "Hand direction is parallel to the plane."
    output.textContent = `Wrist ${this.handPoint(pose.origin)} · signed direction ${this.handPoint(pose.direction)} · ` +
      `aggregate extent ${pose.extent.toFixed(6)} · archived shoulder reach margin ${hand.reach_margin.toFixed(6)}. ${incidence}`
  }

  clear() {
    this.pending = null
    this.token = null
    this.clearMark()
    delete this.panel.dataset.position
    delete this.panel.dataset.chart
    this.output.textContent = ""
    this.measures.textContent = ""
    this.bilateral = null
    this.hands.hidden = true
    this.handTarget.replaceChildren()
    for (const input of this.handInputs) {
      input.value = "filed"
      this.paintHand(input)
    }
    this.panel.querySelector('[data-tamping="elect"]').disabled = false
    for (const button of this.panel.querySelectorAll("[data-tamping-move]")) button.disabled = true
  }
}
