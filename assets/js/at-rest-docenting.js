import {Box3, Vector3} from "three"
import {AtRestEnFurnishing} from "./at-rest-en-furnishing"
import {GroundwardPlate} from "./at-rest-groundward-plate"
import {discard, stroke} from "./at-rest-architecture"
import {showMounting} from "./at-rest-water-table.mjs"
import {showCameraRead} from "./at-rest-glass-return.mjs"

const localities = [
  {id: "groundward-cylinder", title: "Groundward within HERE",
    regard: "Both ZERO, ZERO localities keep their own origin. Elect the signed Folder File to continue with its exact File File.", office: "file"},
  {id: "seat", title: "Seat, Cushion and Pan",
    regard: "FROM DOWN UNDER FROM HERE. Regard the prepared Cushion and Pan beneath the seated contact. Occupied support remains held.", office: "seat"},
  {id: "ninth-perch", title: "HERE/THERE Squares and NINTH",
    regard: "The same native Square can be regarded from HERE and from THERE. Follow the signed originating references and their exact Return.", office: "origins"},
  {id: "projectioning-crossing", title: "Projectioning near Square and Crossing",
    regard: "Regard the receiving face and its separate Cross. A material LOCK needs a current, signed same-Pocketing prospect.", office: "optics"},
  {id: "letter-cage", title: "Slate and CUBICAL Letter Keyboard",
    regard: "The continuing Slate furnishes authored marks in their accepted order. Counted addresses, reserved Road and acquired extent each retain their own measure.", office: "draft"},
  {id: "table", title: "COB, Doll and Standing-UP Table",
    regard: "The COB stands UP BY ONE from the Table. The Doll furnishes the distinct Stitching office. The Table can be regarded both ways.", office: "tables"},
  {id: "gallery-floor", title: "ROUNDABOUT Gallery and ROOMING",
    regard: "The Gallery Floor also furnishes the Mixing Region. Elect a native Door to follow its signed ROOMING and receiver.", office: "rooming"},
  {id: "rail", title: "Little ROUNDING Footings, Needle and Line",
    regard: "The Rail Line furnishes structure. Regard the Wall at the FOUR–FIVE S-E-A-M and the push-off TOWARD FIVE. The existing Footings and Needle retain their signed comparisons.", office: "five"},
  {id: "lanterning-passages", title: "Lanterning, Horn and SOUNDING",
    regard: "The independent Eye and Projectioning Light keep their own signed passages. SOUNDING has a named silent reading and an elected test tone.", office: "sounding"}
]

const stands = ["ninth-perch", "working-seam", "seat", "groundward-cylinder"]
const coordinate = values => `(${values.map(value => Number(value.toFixed(5))).join(", ")})`

const officeLabels = {
  file: "Elect the authorized Groundward File", seat: "Regard Cushion and Pan",
  origins: "Regard the signed origins", optics: "Regard Eye, Glass and Cross",
  draft: "Continue on the signed Slate", tables: "Regard the Standing-UP Table",
  rooming: "Elect the native ROOMING Door", five: "Regard FIVE from FOUR",
  sounding: "Open the existing SOUNDING controls"
}

// This owns only reversible Regarding. The signed context, material Motor and writer remain native.
export class AtRestDocenting {
  constructor(appliance, panel) {
    this.appliance = appliance
    this.panel = panel
    this.furnishing = new AtRestEnFurnishing(appliance, this.element("furnishing"), () => this.openFile())
    const under = panel.closest("details")
    appliance.listen(under, "toggle", () => {
      if (!under.open) {
        this.furnishing.reset("")
        this.element("reclasp-status").textContent = ""
      }
    })
    this.plate = new GroundwardPlate(appliance, panel.querySelector("[data-docent-plate]"),
      target => this.selectThing(target, true))
    this.choices = panel.querySelector('select[aria-label="Storybooking locality"]')
    this.choices.replaceChildren(...localities.map(({id, title}) => new Option(title, id)))
    appliance.listen(this.choices, "change", () => this.renderCourseControls())
    const control = event => event.target.closest("button[data-docent]:not(:disabled)")
    // Return can hide a pressed control before Chromium dispatches its touch click.
    appliance.listen(appliance.root, "pointerdown", () => { this.furnishingTouch = null }, {capture: true})
    const compatibilityTouch = event => {
      const touch = this.furnishingTouch
      return touch && event.detail !== 0 && (event.pointerType === "touch" || event.sourceCapabilities?.firesTouchEvents)
        && Math.hypot(event.clientX - touch.x, event.clientY - touch.y) <= 10
    }
    appliance.listen(appliance.root, "mousedown", event => {
      if (compatibilityTouch(event)) event.preventDefault()
    }, {capture: true})
    appliance.listen(appliance.root, "click", event => {
      if (!compatibilityTouch(event)) return
      const {focus} = this.furnishingTouch
      this.furnishingTouch = null
      event.preventDefault()
      event.stopImmediatePropagation()
      focus?.focus({preventScroll: true})
    }, {capture: true})
    appliance.listen(panel, "pointerdown", event => {
      this.touchHandled = null
      const button = control(event)
      if (event.pointerType === "touch" && event.isPrimary && button) {
        this.touch = {id: event.pointerId, button, x: event.clientX, y: event.clientY}
      } else this.touch = null
    })
    appliance.listen(panel, "pointercancel", () => { this.touch = null })
    appliance.listen(panel, "pointerup", event => {
      const contact = this.touch
      this.touch = null
      if (!contact || contact.id !== event.pointerId || contact.button !== control(event) ||
          Math.hypot(event.clientX - contact.x, event.clientY - contact.y) > 10) return
      const {button} = contact
      this.touchHandled = button
      if (button.dataset.docent.startsWith("furnishing-") || ["glass-return-close", "water-close"].includes(button.dataset.docent))
        this.furnishingTouch = {x: event.clientX, y: event.clientY}
      event.preventDefault()
      button.focus({preventScroll: true})
      this.operate(button.dataset.docent, button)
      if (this.furnishingTouch) this.furnishingTouch.focus = document.activeElement
    })
    appliance.listen(panel, "click", event => {
      const button = control(event)
      if (event.detail !== 0 && button === this.touchHandled) {
        this.touchHandled = null
        return
      }
      if (button) this.operate(button.dataset.docent, button)
    })
    appliance.listen(appliance.root, "keydown", event => {
      if (event.key === "Escape" && this.waterOpener && this.element("water-panel").contains(event.target)) {
        event.preventDefault()
        this.closeWater()
        return
      }
      if (event.key === "Escape" && this.glassPlanOpener && this.element("glass-return-panel").contains(event.target)) {
        event.preventDefault()
        this.closeGlassPlan()
        return
      }
      if (event.key !== "Escape" || !(this.standEntering || this.entering) || !panel.contains(event.target)) return
      event.preventDefault()
      event.stopPropagation()
      if (this.standEntering) this.leaveStand()
      else this.leave()
    }, {capture: true})
    this.render()
  }

  element(name) {
    return this.panel.querySelector(`[data-docent-${name}]`)
  }

  snapshot(focus = document.activeElement) {
    const {model, selected, isolated} = this.appliance
    return {view: {...model.view, center: model.view.center.clone()}, selected,
      source: this.appliance.context?.selected?.source, isolated, focus, index: this.index}
  }

  operate(action, button) {
    if (action === "water-table") return this.openWater(button)
    if (action === "water-close") return this.closeWater()
    if (action === "glass-return-plan") return this.openGlassPlan(button)
    if (action === "glass-return-close") return this.closeGlassPlan()
    if (this.busy) return
    if (action.startsWith("furnishing-")) return this.furnishing.operate(action.slice("furnishing-".length))
    if (action === "return") this.appliance.pulse?.stop()
    if (action === "return") return this.standEntering ? this.leaveStand() : this.leave()
    if (action === "stand-return") return this.leaveStand()
    if (action === "stand-own" || action === "stand-reciprocal") {
      const address = this.element("stand-choice").value
      return this.openStand(address, action === "stand-own" ? "A" : "B", button)
    }
    if (action === "stand-pause") {
      this.standPaused = !this.standPaused
      return this.renderStand()
    }
    if (action === "stand-next" || action === "stand-previous") {
      const {view, stand, stations, station} = this.standReading
      const step = action === "stand-next" ? 1 : -1
      const next = stations[stations.indexOf(station.index) + step]
      if (!this.standPaused && next !== undefined) this.readStand(stand.id, view, next)
      return
    }
    if (this.standEntering) return
    if (action === "back" && this.history?.length) {
      return this.restore(this.history.at(-1), () => {
        this.history.pop()
        this.render()
      })
    }
    const app = this.appliance
    if (action === "file") return this.openFile()
    if (action === "plate") return this.plate.open()
    if (action === "buttoning") return app.nativeAction("restep-accessible")
    if (action === "reclasp-unstaged") {
      app.nativeAction(action)
      this.element("reclasp-status").textContent = app.element("restep-status").textContent
      return
    }
    if (action === "lock" || action === "restep-accessible") {
      this.element("reclasp-status").textContent = ""
      return app.nativeAction(action === "lock" ? "material-lock" : action)
    }
    if (action === "office" && this.index !== undefined) return this.openOffice(localities[this.index].office)
    if (action === "gauge") return this.selectThing("gauge", true)
    if (action === "doll") return this.selectThing("doll-source", true)
    if (action === "glass") return this.regardGlass()
    if (action === "rising") return this.regardRising()
    if (action === "needle") return this.openNeedle()
    const next = this.index === undefined ? 0 : this.index + 1
    const index = action === "elect" ? localities.findIndex(({id}) => id === this.choices.value) : next
    if (!localities[index]) return
    if (!this.entering) {
      this.entering = this.snapshot(button)
      this.history = []
    }
    const prior = this.snapshot()
    this.selectThing(localities[index].id, true, () => {
      this.history.push(prior)
      this.index = index
      this.choices.value = localities[index].id
      this.element("subject").focus({preventScroll: true})
      this.render()
    })
  }

  openWater(button) {
    const request = this.waterRequest = {}
    this.waterOpener = button
    button.setAttribute("aria-expanded", "true")
    const section = this.element("water-panel")
    section.hidden = false
    section.querySelector("button").focus({preventScroll: true})
    section.querySelector("[data-water-section]").replaceChildren()
    const status = section.querySelector("[data-water-status]")
    status.textContent = "Reading the signed mounting section."
    const chart = this.appliance.reciprocalNinth ? "B" : "A"
    this.appliance.sendPreference("at-rest-water-table", {chart}, reply => {
      if (this.waterRequest !== request) return
      status.textContent = reply.refusal ?? ""
      if (reply.water) showMounting(section.querySelector("[data-water-section]"), reply.water)
    })
  }

  closeWater() {
    const opener = this.waterOpener
    this.waterOpener = this.waterRequest = null
    this.element("water-panel").hidden = true
    opener?.setAttribute("aria-expanded", "false")
    opener?.focus({preventScroll: true})
  }

  openGlassPlan(button) {
    this.glassPlanOpener = button
    button.setAttribute("aria-expanded", "true")
    this.element("glass-return-panel").hidden = false
    this.panel.querySelector('[data-docent="glass-return-close"]').focus({preventScroll:true})
    this.readGlassPlan(this.appliance.reciprocalNinth ? "B" : "A")
  }

  readGlassPlan(chart) {
    const request = this.glassPlanRequest = {}
    const status = this.panel.querySelector("[data-glass-status]")
    status.textContent = "Reading the eight signed bearings."
    this.appliance.sendPreference("at-rest-glass-return", {chart}, reply => {
      if (this.glassPlanRequest !== request) return
      status.textContent = reply.refusal ?? ""
      if (reply.plan) showCameraRead(this.panel.querySelector("[data-glass-content]"), reply, next => this.readGlassPlan(next))
    })
  }

  closeGlassPlan() {
    const opener = this.glassPlanOpener
    this.glassPlanOpener = this.glassPlanRequest = null
    this.element("glass-return-panel").hidden = true
    opener?.setAttribute("aria-expanded", "false")
    opener?.focus({preventScroll:true})
  }

  selectThing(id, frame, complete = () => {}) {
    const app = this.appliance
    const thing = app.things.get(id)
    if (!thing) {
      this.element("status").textContent = "This Thing is unavailable in the current Appliance."
      return
    }
    if (app.roomingRegard) {
      this.element("status").textContent = "Return from the interior ROOMING Regard before electing another Thing."
      return
    }
    this.busy = true
    this.electionPending = thing.label
    this.render()
    const finish = (reply = {}) => {
      this.busy = false
      this.electionPending = null
      if (!reply.refusal && app.selected === id && app.context?.selected?.id === id) {
        this.clearGlass()
        if (frame && app.renderer && app.aperture.dataset.renderer === "three") {
          const mesh = app.meshes.get(id)
          const bounds = new Box3().setFromObject(mesh)
          const view = app.model.view
          if (thing.origin) view.center.fromArray(thing.origin)
          else bounds.getCenter(view.center)
          const extent = bounds.getSize(new Vector3()).length()
          const fit = Math.min(1, app.camera.aspect)
          view.range = Math.min(app.model.span, Math.max(4, extent * 2.2 / fit))
          view.zoom = 1
          app.invalidate()
        }
        complete()
      }
      this.render()
      if (reply.refusal || app.context?.selected?.id !== id) {
        this.element("status").textContent = reply.refusal ?? "The signed election did not settle. Try the locality again."
      }
      this.resumeUnderstageReturn()
    }
    if (app.selected === id) finish()
    else app.select(id, false, finish)
  }

  restore(prior, onRestore) {
    const app = this.appliance
    const finish = () => {
      app.model.view = prior.view
      app.isolated = prior.isolated
      if (app.meshes) app.updateSelection()
      app.invalidate()
      this.index = prior.index
      if (this.index !== undefined) this.choices.value = localities[this.index].id
      this.clearGlass()
      this.render()
      if (prior.focus?.isConnected && !prior.focus.disabled) prior.focus.focus({preventScroll: true})
      else this.element("subject").focus({preventScroll: true})
      onRestore?.()
    }
    if (app.roomingRegard) {
      const refusal = "Return from the interior ROOMING Regard before restoring another locality."
      this.element("status").textContent = refusal
      this.returnFeedback(refusal)
      return
    }
    this.busy = true
    this.render()
    this.returnFeedback("Return pending. Recovering the signed entering Regard.")
    const event = prior.selected ? "at-rest-docenting-restore" : "at-rest-docenting-clear"
    const packet = prior.selected ? {address: prior.selected, source: prior.source} : {}
    app.sendPreference(event, packet, reply => {
      this.busy = false
      app.acceptReply(reply)
      if (!reply.refusal && app.selected === prior.selected &&
          app.context?.selected?.source === prior.source) {
        this.returnFeedback("Entering Regard recovered.")
        finish()
      } else {
        this.render()
        const refusal = reply.refusal ?? "The prior signed Regard is still available to retry."
        this.element("status").textContent = refusal
        this.returnFeedback(refusal)
        this.understageReturn = null
      }
      this.resumeUnderstageReturn()
    })
  }

  returnFeedback(message) {
    this.appliance.element("understage-return-status").textContent = message
  }

  queueUnderstageReturn(complete) {
    if (!complete) return
    this.understageReturn = complete
    this.returnFeedback("Return pending. Waiting for the signed restore to finish.")
  }

  resumeUnderstageReturn() {
    if (this.busy || !this.understageReturn) return
    const complete = this.understageReturn
    this.understageReturn = null
    if (this.standEntering) this.leaveStand(complete)
    else if (this.entering) this.leave(complete)
    else complete()
  }

  leave(onReturn) {
    if (!this.entering) return
    if (this.busy) {
      this.queueUnderstageReturn(onReturn)
      return
    }
    this.restore(this.entering, () => {
      this.furnishing.clear()
      this.element("reclasp-status").textContent = ""
      this.entering = this.history = null
      this.render()
      onReturn?.()
    })
  }

  openDisclosure(id) {
    const detail = this.appliance.element(id)
    if (!detail) return
    detail.hidden = false
    detail.open = true
    const target = detail.querySelector("summary, button")
    target?.focus({preventScroll: true})
  }

  openFile() {
    this.selectThing("ninth-perch", false, () => this.appliance.element("groundward-open").click())
  }

  openOffice(office) {
    const app = this.appliance
    switch (office) {
      case "file": return this.openFile()
      case "seat":
        if (!app.twoOrigins) return app.understageAction("seat")
        app.twoOrigins.afterRead = "seat"
        this.openDisclosure("two-origins")
        return app.twoOrigins.refresh()
      case "origins": return this.openDisclosure("two-origins")
      case "draft":
        return this.selectThing("ninth-perch", false, () => {
          app.element("architecture").open = true
          app.architectureAction("open", "framing", "stringing", undefined, () => {
            if (app.architecture?.read().material?.eligible) app.element("draft-edit").click()
            else this.element("status").textContent = "Elect the authorized File and signed Pocketing before furnishing on the Slate."
          })
        })
      case "rooming": {
        const door = this.roomingDoor
        if (!door) return this.openDisclosure("native-iii")
        return this.selectThing(door, true, () => this.openDisclosure("native-iii"))
      }
      case "five": return this.selectThing("reciprocal-five", true)
      case "sounding": return this.openSounding()
      default: return app.understageAction(office)
    }
  }

  openSounding() {
    const app = this.appliance
    const context = app.context
    if (context?.selected?.id !== "lanterning-passages") return
    this.openDisclosure("sounding")
    app.sendPreference("at-rest-docenting-sounding", {source: context.selected.source}, ({reading, refusal}) => {
      if (app.context !== context) return
      const text = this.element("sounding-readiness")
      if (refusal) text.textContent = refusal
      else if (reading) {
        const lantern = reading.lanterning
        const {bar, cloth, twist, continuity, wharf, centered_receiver: receiving, steering_column: column} = reading.readiness
        const tail = continuity?.charts.A
        const receiver = continuity?.eye?.A?.incidence
        const glass = continuity?.glass?.incidence
        const regards = cloth.receiving
        const gauge = receiving.gauge
        const five = receiving.five_comparison
        const fitment = receiving.historical_fitment
        const out = gauge?.intermediate_contacts?.hands[0]
        text.textContent = [
          reading.prepared_locality && `Prepared Lanterning locality · Cross ${coordinate(reading.prepared_locality.crossing)} · separate Eye and Light passages.`,
          lantern ? `${lantern.count} Lanterning Bugs · ${lantern.status} · ${lantern.source}` :
            "Lanterning awaits the signed IF–THEN appointment for the current File.",
          reading.bell.title, reading.bell.cause, reading.bell.refusal,
          reading.incoming.file && `Consented incoming Horn · ${reading.incoming.file}`,
          `PITTONING BAR · What-FOR upon What-FOUR · ${bar.extents.letter_extents} Letter addresses and ${bar.extents.bar_extents} Bar extents · middle ${bar.middle.glyph}${bar.middle.index} · pivot ${coordinate(bar.pivot)} · mounted measure YELLOW.`,
          `Valve → Collar → Sail Cloth · ${cloth.disposition} · four source purchases${regards ? " at " + regards.sailclothSource : ""}. Supported Cup receives only with the signed Cloth, opened Horn and receiver.`,
          `Seat Pan control · signed closure margin ${cloth.seat_pan_margin.toFixed(2)}.`,
          `Cup FROM Seat ${coordinate(wharf.seated.from_seat)} · signed along Regard ${wharf.seated.along_regarding.toFixed(6)} u. ` +
            `Eye ${coordinate(wharf.seated.eye.origin)} · Light ${coordinate(wharf.seated.light.origin)}.`,
          `${wharf.direction} · local Cylinder threshold ${coordinate(wharf.cylinder.threshold)} · ` +
            `E₃ ${wharf.e.developed.toFixed(6)} u in its source frame · common passage held.`,
          `RE-CUPPING AROUND ABOUT FROM BEHIND · ${wharf.receiving.invitation} furnishes invitation · ` +
            `${wharf.receiving.offered_return} furnishes offered Return · ${wharf.receiving.office} is the common Wharf receiving office.`,
          `${twist.own_ship} · ${twist.degrees}° appointed material roll · ${twist.reciprocal} · ${twist.direction}. ` +
            (twist.applied ? "Roll recorded." : "Native mounting and signed handoff held."),
          `Horn through the Steering Column · ${column.source} · mount YELLOW.`,
          `${fitment.comparison} · ${fitment.stock.join(" × ")}. Lower THREE occupied ${fitment.lower_three_occupied.toFixed(2)}. ` +
            `32-sided Table clearance +${fitment.table_margin.toFixed(9)} · Horn interference ${(-fitment.horn_margin).toFixed(9)}. ${fitment.source}`,
          twist.receiving_axis && `Prepared recipient comparison · Tail axis ${coordinate(twist.receiving_axis.a.direction)} · intermediate hands retain their separate directions.`,
          tail && `TURN ${continuity.terminal.turn} Tail ${coordinate(tail.terminal)} → TURN ${continuity.head.turn} FROM ${coordinate(tail.head)}.`,
          receiver && `Preceding Eye · finite successor receiver UV ${coordinate(receiver.uv)}.`,
          glass && `Same Eye ray · finite Glass ${glass.inside ? "contact" : "refusal"} at ${coordinate(glass.point)}.`,
          `${receiving.presentation} · ${receiving.motion} · ${receiving.regarding}. Filed rear Cup ${coordinate(receiving.original_cup)}.`,
          `AT FIVE ${coordinate(receiving.five.a)} · THROUGHBY SEVEN historical candidate ${coordinate(receiving.seventh.a)} · directed Projectioning awaits signed receipt.`,
          five.four && `SEVENTH toward AT FIVE · finite FOUR ${five.four.inside ? "contact" : "refusal"} at UV ${coordinate(five.four.uv)}.`,
          five.glass && `SEVENTH toward AT FIVE · finite Glass ${five.glass.inside ? "contact" : "refusal"}.`,
          gauge ? `Appointed /02 Gauge · opposite-side finite UV ${coordinate(gauge.a.uv)} · signed incidence ${gauge.a.signed.toFixed(6)}. Fixed Gauge normal and rolled material presentation · mounting YELLOW.` :
            "Appointed /02 Gauge · awaits the matching retained receipt.",
          out?.out.within_native_one && out.up.parallel &&
            `CR-046 · OUT crosses both midpoint planes at ${coordinate(out.out.a)} with opposite signed incidence. Table UP is parallel and offset. Bump-to-hand Fitmenting YELLOW.`,
          `PENDING UN-BUTTONING · ${reading.readiness.pending_unbuttoning}`,
          `Internal RE-SOUNDING ${reading.internal_resounding}.`
        ].filter(Boolean).join(" · ")
      }
    })
  }

  openStand(address, view, button) {
    if (!stands.includes(address) || this.appliance.roomingRegard) return
    if (view === "B" && !this.appliance.context?.restep?.acquired) return
    this.standEntering ??= this.snapshot(button)
    this.standPaused = false
    this.selectThing(address, true, () => this.readStand(address, view, this.standReading?.station.index ?? 0))
    this.renderStand()
  }

  readStand(address, view, station) {
    const app = this.appliance
    const selected = app.context?.selected
    if (selected?.id !== address) return
    this.busy = true
    this.render()
    app.sendPreference("at-rest-docenting-stand", {view, station, source: selected.source}, ({reading, refusal}) => {
      this.busy = false
      if (reading && app.context?.selected?.source === reading.stand.source) {
        this.standReading = reading
        this.drawStand()
      }
      this.render()
      if (refusal) this.element("stand-status").textContent = refusal
      this.resumeUnderstageReturn()
    })
  }

  drawStand() {
    const app = this.appliance
    this.clearStandRay()
    if (!app.renderer || app.aperture.dataset.renderer === "fallback") return
    const {fixed_eye, station, string_offices: offices, view} = this.standReading
    const receiver = this.standReading.receiver
    if (receiver) {
      this.standSection = stroke(receiver.native, 0x82cbbf, {closed: true})
      this.standAxis = stroke(receiver.centered, 0xf8b370)
      app.scene.add(this.standSection, this.standAxis)
    }
    this.standRay = stroke([fixed_eye.a, station.point.a], 0x7eacba)
    app.scene.add(this.standRay)
    const tail = offices?.material?.interim_tail
    if (view === "A" && tail?.from && tail?.point) {
      this.standTail = stroke([tail.from, tail.point], 0xffcf89)
      app.scene.add(this.standTail)
    }
    app.invalidate()
  }

  clearStandRay() {
    for (const key of ["standRay", "standTail", "standSection", "standAxis"]) {
      if (!this[key]) continue
      this.appliance.scene.remove(this[key])
      discard(this[key])
      this[key] = null
    }
  }

  leaveStand(onReturn) {
    if (!this.standEntering) return
    if (this.busy) {
      this.queueUnderstageReturn(onReturn)
      return
    }
    this.restore(this.standEntering, () => {
      const app = this.appliance
      this.busy = true
      this.render()
      this.returnFeedback("Return pending. Recovering the signed originating Presentationing.")
      app.sendPreference("at-rest-docenting-stand", {action: "return",
        source: app.context?.selected?.source ?? null}, ({returned, refusal}) => {
        this.busy = false
        if (returned) {
          this.returnFeedback("Entering Regard recovered.")
          this.clearStandRay()
          this.standReading = this.standEntering = null
          this.standPaused = false
          onReturn?.()
        }
        this.render()
        if (refusal) {
          this.understageReturn = null
          this.element("stand-status").textContent = refusal
          this.returnFeedback(refusal)
        }
        this.resumeUnderstageReturn()
      })
    })
  }

  renderStand() {
    const {standReading: reading, standPaused: paused, busy} = this
    const bearing = reading?.bearing
    const material = bearing?.material
    const current = this.appliance.context
    const stage = current?.restep?.prepared
    const acquired = current?.restep?.acquired
    const frozen = Boolean(this.standEntering)
    const currentMaterial = reading?.view === "B" ? acquired : stage
    const historical = material && (material.revision !== currentMaterial?.draft_revision ||
      material.turn !== currentMaterial?.turn || material.pocket !== currentMaterial?.pocket)
    this.element("stand-status").textContent = reading
      ? [`View ${reading.view} · ${bearing.role} · ${bearing.office}`,
        `${bearing.phase} · ${reading.stand.office} · native station ${reading.station.index}`,
        material?.file && `${material.file.label ?? material.file.id} · ${material.revision}`,
        reading.receiver && "SECOND XT toward YT " + coordinate(reading.receiver.axes.yt) +
          " · receipt normal " + coordinate(reading.receiver.axes.receipt_normal),
        historical && "Historical read · current signed occasion has changed.",
        paused && "Paused"
      ].filter(Boolean).join(" · ")
      : "Elect a native Regard. View B reads acquired material through its reciprocal Bearing."
    this.element("stand-reading").textContent = reading ? JSON.stringify(reading, null, 2) : ""
    const offices = reading?.string_offices
    const string = offices?.material
    this.element("stand-string-offices").textContent = reading ? [
      reading.framing.succeeding && "Prepared SEVENTH receiving frame · View B Reservationing",
      reading.reliable_six && "Registered SIX Return · " +
        reading.reliable_six.return_endpoints.charts[reading.view].endpoints.map(point =>
          "[" + point.map(value => value.toFixed(6)).join(", ") + "]").join(" → "),
      reading.view === "A" && "FROM STANDING · reliable reference",
      string?.phase === "STAGING FOR STANDING" && "FOR INTERPOLATIONING · prepared particularization before confirmation",
      string?.phase === "STAGING FOR STANDING" && !acquired && "Acquired material receipt awaits confirmationing",
      string?.head?.source && `Head of String · ${string.head.source}`,
      string?.interim_tail?.point && `INTERIM Tail of String · prepared terminus of the elected IN-Stringing-Mentings ${coordinate(string.interim_tail.point)}`,
      offices?.interim_interim_tail && `INTERIM INTERIM Tail of String · ${offices.interim_interim_tail.source} far reference`,
      string?.terminal?.reciprocal && `Acquired terminal · ${coordinate(string.terminal.reciprocal)}`,
      string?.pointer?.status,
      string?.source && `${string.source} · ${string.revision}`,
      "Signed INTERIM Head reappointment awaits qualification."
    ].filter(Boolean).join(" · ") : ""
    const indices = reading?.stations ?? []
    const i = indices.indexOf(reading?.station.index)
    const unavailable = {"stand-own": !current, "stand-reciprocal": !acquired,
      "stand-return": !frozen, "stand-pause": !reading, "stand-previous": paused || i <= 0,
      "stand-next": paused || i < 0 || i >= indices.length - 1}
    for (const [action, unavailableNow] of Object.entries(unavailable)) {
      const button = this.panel.querySelector(`[data-docent="${action}"]`)
      button.disabled = busy || unavailableNow
      if (action === "stand-pause") button.textContent = paused ? "Resume" : "Pause"
    }
  }

  openNeedle() {
    this.selectThing("ninth-perch", false, () => {
      const panel = this.appliance.element("conjoint")
      this.openDisclosure("conjoint")
      if (panel) panel.querySelector("[data-conjoint-needle]").open = true
    })
  }

  regardRising() {
    const app = this.appliance
    const acquired = app.context?.restep?.acquired
    const corners = acquired?.plane?.corners
    if (!corners || !app.renderer || app.aperture.dataset.renderer === "fallback") return
    this.selectThing("pointingable", false, () => {
      this.glass = [
        stroke([...corners, corners[0]], 0x7eacba),
        stroke([corners[0], corners[3]], 0xffcf89)
      ]
      app.scene.add(...this.glass)
      app.model.view.center.fromArray(acquired.plane.center)
      app.model.view.range = 8
      app.invalidate()
    })
  }

  regardGlass() {
    this.selectThing("projectioning-crossing", false, () => {
      const app = this.appliance
      const glass = app.context?.restep?.acquired?.glass_comparison
      if (!glass || !app.renderer || app.aperture.dataset.renderer === "fallback") return
      const {corners, ray} = glass
      this.glass = [stroke([...corners, corners[0]], 0x7eacba), stroke(ray, 0xffcf89)]
      app.scene.add(...this.glass)
      app.model.view.center.fromArray(glass.center)
      app.model.view.range = Math.max(5, new Vector3(...ray[0]).distanceTo(new Vector3(...ray[1])) * 2)
      app.invalidate()
    })
  }

  clearGlass() {
    if (!this.glass) return
    this.appliance.scene.remove(...this.glass)
    for (const line of this.glass) discard(line)
    this.glass = null
    this.appliance.invalidate()
  }

  renderCourseControls() {
    const control = name => this.panel.querySelector(`[data-docent="${name}"]`)
    const next = localities[(this.index ?? -1) + 1]
    const choice = localities.find(({id}) => id === this.choices.value)
    const prior = this.history?.at(-1)
    const previous = localities[prior?.index]?.title ?? this.appliance.things.get(prior?.selected)?.label
    control("next").textContent = next ? `Accompany the COB to ${next.title}` : "End of the COB course"
    control("elect").textContent = choice ? `Regard ${choice.title}` : "Elect this locality"
    control("back").textContent = previous ? `Back to ${previous}` : "Previous Regard"
    control("return").textContent = "Return to the entering Regard"
  }

  render() {
    const app = this.appliance
    const stop = localities[this.index]
    const {selected, restep, standing, native_iii: native} = app.context ?? {}
    this.furnishing.sync(app.context)
    if (selected?.id?.startsWith("ROOMING/")) this.roomingDoor = selected.id
    this.roomingDoor ??= native?.receipt?.door
    if (selected?.id !== "lanterning-passages") this.element("sounding-readiness").textContent = ""
    this.plate.sync()
    this.renderStand()
    const coursing = restep?.prepared?.groundward ?? restep?.acquired?.groundward
    const pointer = coursing?.pointer
    const receiving = coursing?.receiving
    const handle = restep?.acquired?.groundward?.handle
    this.element("material-source").textContent = pointer?.file
      ? `File File ${pointer.file.label ?? pointer.file.id} · ${pointer.file.source} · ${pointer.file.revision} · ${pointer.term} · ${pointer.cage.length} accepted Cage addresses · Pointer extent ${pointer.preparedSeventh.developed.toFixed(9)}`
      : (pointer?.status ?? "")
    this.element("receiving").textContent = receiving
      ? `${receiving.pocket} · View ${receiving.chart} ${receiving.purpose} · ${receiving.source}`
      : ""
    this.element("handle").textContent = handle ? `${handle.handedness} ${handle.office} TURN ${handle.turn}.` : ""
    this.element("eligible").textContent = restep?.pending_buttoning
      ? "The elected PENDING UN-BUTTONING is bound to this Cross LOCK. ADVANCING-MENTING acts through the existing RE-STEP."
      : "PENDING UN-BUTTONING requires a saved exact election and its material Cross LOCK."
    const stage = restep?.prepared
    const acquired = restep?.acquired
    this.element("subject").textContent = stop?.title ?? "Accompany the COB"
    this.element("status").textContent = this.electionPending
      ? `Recovering the signed Regard for ${this.electionPending}.`
      : stop?.regard ?? ""
    this.element("source").textContent = stop && selected
      ? `COB Regarding toward ${app.things.get(selected.id)?.label ?? selected.id} · ${selected.source}`
      : ""
    const interval = (stage ?? acquired)?.reservation?.interval
    const tail = acquired?.pointingable?.point
    this.element("standing").textContent = [
      acquired ? `Acquired TURN ${acquired.turn} · ${acquired.authored_origin?.descriptor?.label ?? acquired.pocket}` :
        standing ? `AT REST · TURN ${standing.turn}` : "",
      stage && `STAGING FOR STANDING · ${stage.mark_count ?? "—"} counted addresses`,
      interval && `Signed Road interval ${coordinate(interval)}`,
      tail && `Acquired Tail ${coordinate(tail)}`,
      restep?.token && "Cross LOCKED · sweep downward from the top of the Monitor TOWARD HERE"
    ].filter(Boolean).join(" · ")
    const glass = acquired?.glass_comparison
    this.element("ray").hidden = !glass?.incidence
    this.element("geometry").textContent = glass
      ? `Filed Eye at the Glass plane · X = ${glass.incidence.point[0].toFixed(9)} · ${glass.incidence.inside ? "inside finite Glass" : "outside finite Glass stock"}`
      : ""
    const archway = acquired?.archway
    const originating = archway?.from?.point
    this.element("bearinging").textContent = archway
      ? `ZEROETH Bearinging · ${archway.zeroeth}${originating ? ` Signed FROM ${coordinate(originating)}.` : ""} ${[archway.incoming, archway.outgoing].filter(Boolean).map(office => `${office.inscription} · ${office.direction ?? office.relation} · ${office.receipt.bearing}°`).join(" → ")}.`
      : "ZEROETH Bearinging · originating ALONG THROUGH for the Human’s FROM Standing and toward its succeeding standing."
    this.element("pointer").hidden = stop?.office !== "draft"
    this.renderCourseControls()
    const next = this.panel.querySelector('[data-docent="next"]')
    next.disabled = !app.context || this.busy || Boolean(this.standEntering) || this.index === localities.length - 1
    const controls = {
      elect: !app.context, back: !this.history?.length, return: !this.entering, office: !stop,
      lock: !stage || Boolean(restep?.token), "restep-accessible": !restep?.token,
      file: !app.native?.receipt, "reclasp-unstaged": !app.native?.receipt,
      doll: stop?.office !== "tables", plate: !app.context?.selected, buttoning: !restep?.pending_buttoning, gauge: stop?.office !== "five", needle: stop?.office !== "five", glass: !glass, rising: !acquired
    }
    for (const [name, unavailable] of Object.entries(controls)) {
      const control = this.panel.querySelector(`[data-docent="${name}"]`)
      control.disabled = this.busy || unavailable || (name !== "return" && Boolean(this.standEntering))
      if (["gauge", "doll", "needle", "glass", "rising", "office"].includes(name)) control.hidden = unavailable
    }
    if (stop) this.panel.querySelector('[data-docent="office"]').textContent = officeLabels[stop.office]
  }
}
