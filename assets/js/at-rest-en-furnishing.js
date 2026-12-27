import {storyLines, storyPath, storyLabel, receiptLabel} from "./at-rest-storybooking"
import {reference as screenReference, describeRegion} from "./at-rest-reciprocal-wedging"
import {AtRestEmbodiedCob} from "./at-rest-embodied-cob"
import {DirectedHarbor} from "./at-rest-directed-harbor"
import {SameMaterial} from "./at-rest-same-material"
import {Vector3} from "three"
import {discard, marker, stroke} from "./at-rest-architecture"

export function drawClosureScreen(canvas, square, row) {
  const coordinates = row?.ninth.parent_uv
  const key = JSON.stringify(coordinates ?? null)
  if (canvas.dataset.point === key) return
  canvas.dataset.point = key
  const ctx = canvas.getContext("2d")
  if (!ctx) return
  const edge = 16
  const side = canvas.width - 2 * edge
  const x = u => edge + u * side
  const y = v => edge + (1 - v) * side
  ctx.clearRect(0, 0, canvas.width, canvas.height)
  if (!coordinates) return
  ctx.fillStyle = "#14272d"
  ctx.fillRect(0, 0, canvas.width, canvas.height)
  ctx.strokeStyle = "#b6d8cc"
  ctx.lineWidth = 2
  ctx.strokeRect(edge, edge, side, side)
  const [[lowerU, lowerV], [upperU, upperV]] = square.readable_outline
  ctx.setLineDash([4, 4])
  ctx.strokeStyle = "#8ab8cb"
  ctx.strokeRect(x(lowerU), y(upperV), (upperU - lowerU) * side, (upperV - lowerV) * side)
  ctx.setLineDash([])
  ctx.beginPath()
  ctx.arc(x(coordinates[0]), y(coordinates[1]), 5, 0, 2 * Math.PI)
  ctx.fillStyle = "#ffcf89"
  ctx.fill()
}

export function localAzimuth(direction, zero) {
  return ((direction - zero) % 360 + 360) % 360
}

const vector = xyz => xyz.map(value => Number(value.toFixed(6))).join(", ")
const wrap = angle => localAzimuth(angle, 0)
const signedAzimuth = (direction, zero) => localAzimuth(direction + 180, zero) - 180

export class AtRestEnFurnishing {
  constructor(appliance, panel, openFile) {
    this.appliance = appliance
    this.panel = panel
    this.openFile = openFile
    this.material = new SameMaterial(this,stroke,discard)
    this.exchange = new DirectedHarbor(this,stroke,discard)
    this.embodied = new AtRestEmbodiedCob(this, this.element("embodied"))
    this.drawn = new Map()
    this.active = new Set()
    for (const field of ["purchasing-chart", "purchasing-relation"]) {
      appliance.listen(this.element(field), "change", () => this.renderOverlays())
    }
    appliance.listen(this.element("purchasing"), "toggle", () => this.renderOverlays())
    appliance.listen(this.element("purchasing-closure"), "toggle", () => this.renderOverlays())
    appliance.listen(this.element("emerging-line"), "toggle", () => this.renderOverlays())
    for (const name of ["emerging-letter", "emerging-divisions"]) {
      appliance.listen(this.element(name), "change", () => this.renderOverlays())
    }
    for (const name of ["emerging-a", "emerging-b"]) {
      appliance.listen(this.element(name), "input", () => this.emergingPrecision())
    }
    const netting = this.element("netting")
    const hold = this.element("netting-hold")
    const endPress = () => {
      clearTimeout(this.nettingPress?.timer)
      this.nettingPress = null
    }
    appliance.listen(hold, "pointerdown", event => {
      if (event.pointerType !== "touch" || !event.isPrimary) return
      endPress()
      this.nettingLongPress = false
      this.nettingPress = {
        x: event.clientX, y: event.clientY, timer: setTimeout(() => {
          this.nettingLongPress = true
          this.readNetting("hold")
        }, 500)
      }
    })
    appliance.listen(hold, "pointermove", event => {
      const press = this.nettingPress
      if (press && Math.hypot(press.x - event.clientX, press.y - event.clientY) > 12) endPress()
    })
    appliance.listen(hold, "pointerup", endPress)
    appliance.listen(hold, "pointercancel", () => {
      endPress()
      this.nettingLongPress = false
      if (this.netting) this.element("netting-status").textContent = "Gesture cancelled. Held reference retained."
    })
    appliance.listen(hold, "click", () => {
      if (!this.nettingLongPress) this.readNetting("hold")
      this.nettingLongPress = false
    })
    appliance.listen(netting, "toggle", () => {
      if (!netting.open) {
        endPress()
        if (this.netting || this.nettingRequest) this.readNetting("release")
      }
    })
    appliance.listen(netting, "click", event => {
      const move = event.target.closest("[data-en-net-move]")?.dataset.enNetMove
      if (move) this.readNetting("regard", move)
    })
    for (const field of ["netting-chart", "netting-table", "netting-order"]) {
      appliance.listen(this.element(field), "change", () => this.readNetting("regard"))
    }
    const sweep = this.element("netting-sweep-input")
    const sweepKeys = ["ArrowUp", "ArrowRight", "ArrowLeft", "ArrowDown", "Home", "End", "PageUp", "PageDown"]
    const beginSweep = input => {
      if (this.nettingSweep || !this.netting?.grounding_registration?.sweep?.finite) return
      sweep.value = "0"
      this.nettingSweep = input
      this.sendNettingMotion("begin-down")
    }
    const endSweep = () => {
      if (!this.nettingSweep) return
      this.sendNettingMotion("end-down")
      this.nettingSweep = null
      this.nettingFraming = null
      sweep.value = "0"
      this.renderOverlays()
    }
    const moveSweep = () => {
      if (this.nettingSweep?.moved) this.sendNettingMotion("sample-down", Number(sweep.value))
    }
    appliance.listen(sweep, "pointerdown", event => {
      if (event.isPrimary && event.button === 0)
        beginSweep({pointer: event.pointerId, x: event.clientX, y: event.clientY})
    })
    appliance.listen(sweep, "pointermove", event => {
      const active = this.nettingSweep
      if (active?.pointer === event.pointerId &&
          (active.x !== event.clientX || active.y !== event.clientY)) {
        active.moved = true
        moveSweep()
      }
    })
    appliance.listen(sweep, "pointerup", endSweep)
    appliance.listen(sweep, "pointercancel", endSweep)
    appliance.listen(sweep, "blur", endSweep)
    appliance.listen(sweep, "keydown", event => {
      if (sweepKeys.includes(event.key)) beginSweep({moved: true})
    })
    appliance.listen(sweep, "keyup", event => {
      if (sweepKeys.includes(event.key)) endSweep()
    })
    appliance.listen(sweep, "input", moveSweep)
    appliance.listen(this.element("netting-release"), "click", () => this.readNetting("release"))
    appliance.listen(this.element("cornering"), "toggle", () => this.renderOverlays())
    const dependencies = this.element("dependencies")
    appliance.listen(dependencies, "toggle", () => {
      if (!dependencies.open) this.leaveDependencies(true)
    })
    appliance.listen(this.element("purpose"), "change", () => this.leaveDependencies())
    const harbor = this.element("harbor")
    appliance.listen(harbor, "toggle", () => {
      if (!harbor.open) this.clearHarbor()
    })
    for (const field of ["harbor-source", "harbor-chart"]) {
      appliance.listen(this.element(field), "change", () => {
        this.exchange.clear(false,true)
        this.harborRequest = null
        this.removeHarborDrawing()
        this.element("harbor-read").disabled = !this.element("harbor-source").value
        this.element("harbor-result").textContent = this.element("harbor-screens").textContent = ""
        this.element("harbor-status").textContent = "Read this election in the current signed ROOMING."
      })
    }
    const conditioning = this.element("conditioning")
    appliance.listen(conditioning, "toggle", () => {
      if (!conditioning.open) this.clearConditioning(true)
    })
    appliance.listen(this.element("helmet-path"), "change", () => this.withdrawArc())
    const helmet = this.element("helmet")
    appliance.listen(helmet, "toggle", () => {
      if (!helmet.open) this.clearHelmet()
    })
    for (const name of ["reference", "face"]) {
      appliance.listen(this.element(`helmet-${name}`), "input", () => this.clearHelmet())
    }
    for (const name of ["pupil", "invitation", "acquired", "paired", "callable", "threshold", "motor-direction"]) {
      appliance.listen(this.element(`conditioning-${name}`), "input", () => this.clearConditioning())
    }
    appliance.listen(this.element("four-a-action"), "change", () => this.updateFourAChoice())
  }

  element(key) {
    return this.panel.querySelector(`[data-en-${key}]`)
  }

  sync(context) {
    const source = context?.selected?.id === "ninth-perch" ? context.selected.source : null
    const occasion = source ? JSON.stringify([source, context.scope, context.receiver_revision]) : null
    if (this.occasion === occasion) return
    if (source && this.source === source && this.embodied.phase === "ready" &&
        !this.embodied.crossLocked && context.restep?.token && context.embodied_ready) {
      this.occasion = occasion
      this.embodied.crossLocked = true
      this.embodied.present()
      return
    }
    this.clear()
    this.occasion = occasion
    this.source = source
    this.panel.hidden = !source
  }

  operate(action) {
    if (action.startsWith("ex-")) return this.exchange.operate(action.slice(3))
    switch (action) {
      case "prepare": return this.dependencies("prepare")
      case "measure": return this.dependencies("confirm")
      case "leave":
        this.leaveDependencies(true)
        return this.element("dependencies").querySelector("summary").focus()
      case "ask": return this.ask()
      case "harbor-list": return this.harbor(false)
      case "harbor-read": return this.harbor(true)
      case "harbor-hailing": {
        const conditioning = this.element("conditioning")
        this.conditioningEntry = this.panel.querySelector('[data-docent="furnishing-harbor-hailing"]')
        conditioning.open = true
        return conditioning.querySelector("summary").focus()
      }
      case "helmet-bind": return this.material.bind()
      case "helmet-seat":
      case "helmet-over":
      case "helmet-around-about":
      case "helmet-head": return this.material.advance(action === "helmet-around-about" ? "around" : action.slice(7))
      case "helmet-back": return this.material.withdraw(true)
      case "helmet-request": return this.helmetArcs(this.arcSource?.lock)
      case "helmet-arcs": return this.helmetArcs()
      case "helmet-point":
      case "helmet-earlier":
      case "helmet-later":
      case "helmet-around": return this.pointArc(action)
      case "helmet-withdraw": return this.withdrawArc()
      case "helmet-preview": return this.helmet("preview")
      case "helmet-regard": return this.helmet("regard", 0)
      case "helmet-left": return this.helmet("regard", -24)
      case "helmet-right": return this.helmet("regard", 24)
      case "helmet-return": {
        const helmet = this.element("helmet")
        this.clearHelmet()
        helmet.open = false
        return helmet.querySelector("summary").focus({preventScroll: true})
      }
      case "conditioning-region": return this.conditioning("region")
      case "conditioning-six-a": return this.conditioning("region", {ordinal: 6, chart: "A"})
      case "conditioning-six-b": return this.conditioning("region", {ordinal: 6, chart: "B"})
      case "conditioning-preview": return this.conditioning("preview")
      case "conditioning-offer": return this.confirmConditioning()
      case "conditioning-regard": return this.conditioning("regard")
      case "conditioning-gallery": return this.conditioning("gallery-regard")
      case "conditioning-return": {
        const conditioning = this.element("conditioning")
        const entering = this.conditioningEntry || conditioning.querySelector("summary")
        this.clearConditioning(true)
        conditioning.open = false
        return entering.focus({preventScroll: true})
      }
      case "harbor-return":
        this.clearHarbor()
        this.element("harbor").open = false
        return this.element("harbor").querySelector("summary").focus({preventScroll: true})
      case "no": return this.reset("Confirmation declined. The originating Regard continues.")
      case "yes":
        if (!this.reading) return
        this.element("intent").hidden = true
        this.element("controls").hidden = false
        this.element("zero").focus({preventScroll: true})
        return this.status("Configure a private reference or elect an overlay.")
      case "purchasing": {
        if (!this.reading?.purchasing_surfacing) return
        this.element("intent").hidden = true
        this.element("controls").hidden = false
        const plate = this.element("purchasing")
        plate.open = true
        this.renderOverlays()
        this.element("purchasing-relation").focus({preventScroll: true})
        return
      }
      case "continue":
        if (!this.reading) return
        this.element("intent").hidden = false
        return this.status(this.question())
      case "return":
        this.reset("Returned to the entering Guide and overlay selection.")
        return this.panel.querySelector('[data-docent="furnishing-ask"]').focus({preventScroll: true})
      case "reference": return this.reference()
      case "placement": return this.placement()
      case "celestial": return this.observe()
      case "inquiry": return this.inquire(false)
      case "inquiry-next": return this.inquire(true)
      case "undertaking-start": return this.undertake("start")
      case "undertaking-elect": return this.undertake("elect-next")
      case "undertaking-clear": return this.undertake("clear-next")
      case "undertaking-next": return this.undertake("next")
      case "undertaking-cancel": return this.cancelUndertaking(true)
      case "pathway-receive": return this.pathway("receive")
      case "pathway-revoke": return this.pathway("revoke")
      case "pathway-read": return this.readPathwayChoice()
      case "cartridge": return this.select("cartridge")
      case "origin":
        this.element("zero").value = "0"
        return this.reference()
      case "guide": return this.select("guide")
      case "wedging": return this.select("wedging")
      case "partial":
        this.partial = !this.partial
        return this.renderOverlays()
      case "subtract": {
        const layer = this.element("subtract").value
        if (layer === "local") {
          this.localZero = undefined
          this.element("zero").value = this.element("direction").value = "0"
          this.element("reference").textContent = ""
          this.clearCelestial()
        } else this.active.delete(layer)
        return this.renderOverlays()
      }
      case "file":
        this.reset("")
        return this.openFile()
    }
  }

  harbor(read) {
    if (!this.source || !this.element("harbor").open || this.harborRequest) return
    const input = this.element("harbor-source")
    if (read && !input.value) return
    this.exchange.clear(false,true)

    const request = {}
    this.harborRequest = request
    const receive = this.element("harbor-read")
    const status = this.element("harbor-status")
    const screens = this.element("harbor-screens")
    const result = this.element("harbor-result")
    receive.disabled = true
    status.textContent = "Checking the signed ROOMING and File."
    const packet = {source: this.source, chart: this.element("harbor-chart").value}
    if (read) packet.reference = input.value
    this.appliance.sendPreference("at-rest-harbor-observation", packet, reply => {
      if (this.harborRequest !== request) return
      this.harborRequest = null
      this.removeHarborDrawing()

      if (reply.refusal) {
        result.textContent = screens.textContent = ""
        status.textContent = reply.refusal
      } else if (reply.observations) {
        input.replaceChildren(...reply.observations.map(entry =>
          new Option(`TURN ${entry.turn} · occasion ${entry.occasion}`, entry.reference)))
        const current = reply.current
        status.textContent = reply.observations.length
          ? `Current signed TURN ${reply.currentTurn}. Elect an appointed File for Regarding.`
          : `Current signed TURN ${reply.currentTurn}. No verified local observations in this ROOMING.`
        const states = [current.prepared, current.acquired].filter(Boolean)
        screens.textContent = states.length ? states.map(state =>
          `${state.phase} · chart ${current.chart}. SECOND XT · finite Pocketing polygon. SECOND YT · ${state.secondYT}`
        ).join(" · ") : "No prepared or acquired Screen is available."
        result.textContent = JSON.stringify(current, null, 2)
      } else if (reply.reading) {
        const data = reply.reading
        status.textContent = `${data.phase} · TURN ${data.observedTurn} · current TURN ${data.currentTurn} · chart ${data.frame.chart} · ${data.office}. ${data.outerEncounter.limit}`
        screens.textContent = `SECOND XT · ${data.secondXT.source}. SECOND YT · ${data.secondYT.status} Filed outer EIGHTH reference · ${data.outerPhase}.`
        result.textContent = JSON.stringify(data, null, 2)
        const course = data.outerCourse
        const net = course.comparison
        status.textContent += " " + course.visibility + " " +
          (course.attention ? "Jacket attention recorded. " : "No matched Jacket attention. ") + course.bellLimit
        const corners = data.secondXT.nativeCorners
        const app = this.appliance
        if (corners.length && app.renderer && app.aperture.dataset.renderer === "three") {
          this.harborDrawing = stroke([...corners, corners[0]], 0x7eacba)
          if (net) {
            this.harborDrawing.add(stroke(net.nativeCorners, 0xe7ba72, {closed:true}))
            for (const ray of net.nativePaths)
              this.harborDrawing.add(stroke(ray, 0xe7ba72, {dashed:true}))
          }
          app.scene.add(this.harborDrawing)
          app.invalidate()
        }
      }

      receive.disabled = !input.value
    })
  }

  removeHarborDrawing() {
    if (!this.harborDrawing) return
    this.appliance.scene.remove(this.harborDrawing)
    discard(this.harborDrawing)
    this.harborDrawing = null
    this.appliance.invalidate()
  }

  clearHarbor() {
    this.exchange.clear(true)
    this.element("exchange").open = false
    if (this.conditioningEntry) {
      this.clearConditioning(true)
      this.element("conditioning").open = false
    }
    this.harborRequest = null
    this.removeHarborDrawing()
    this.element("harbor-source").replaceChildren()
    this.element("harbor-chart").value = "A"
    this.element("harbor-read").disabled = true
    for (const key of ["harbor-status", "harbor-screens", "harbor-result"]) this.element(key).textContent = ""
  }

  leaveDependencies(close = false) {
    if (this.dependencyRequest || this.dependencyTicket) {
      this.appliance.sendPreference("ninth-dependencies", {action: "return"}, () => {})
    }
    this.dependencyRequest = this.dependencyTicket = null
    this.element("packages").replaceChildren()
    this.element("dependency-status").textContent = ""
    this.element("measure").hidden = true
    if (close) {
      this.element("dependencies").open = false
      this.element("purpose").value = "solid"
    }
  }

  dependencies(action) {
    const panel = this.element("dependencies")
    if (!panel.open || !this.source) return
    const purpose = this.element("purpose").value
    const status = this.element("dependency-status")
    const ticket = this.dependencyTicket
    const source = this.source
    if (action === "prepare") this.leaveDependencies()
    if (action === "confirm" && !ticket) return
    this.dependencyTicket = null
    const request = this.dependencyRequest = {}
    const current = () => this.dependencyRequest === request && panel.open &&
      this.source === source && this.element("purpose").value === purpose
    this.element("measure").hidden = true
    status.textContent = "Checking this signed NINTH election…"
    const app = this.appliance
    app.sendPreference("ninth-dependencies", {source, purpose, action, ticket}, async reply => {
      if (!current()) return
      if (reply.refusal) {
        this.element("packages").replaceChildren()
        status.textContent = reply.refusal
        return
      }
      if (reply.plate) {
        const {packages, effect, state} = reply.plate
        this.element("packages").replaceChildren(...packages.map(row => {
          const item = document.createElement("li")
          item.textContent = `${row.name} ${row.version} · ${row.license} · ${row.consumer} · ${row.source}/package.json (lock ${row.locked})`
          return item
        }))
        this.dependencyTicket = reply.ticket
        this.element("measure").hidden = !reply.ticket
        status.textContent = (state === "prepare" ? "Prepared for this ROOMING only. " :
          state === "optional" ? "Independent election. " : "Refused. ") + effect
      } else if (reply.approved) {
        status.textContent = "Confirmed. Checking the local section adapter and WASM…"
        try {
          const {readNinthPerch} = await import("../manifold-service/read-axle-section")
          if (!current()) return
          const result = await readNinthPerch(app.context.selected.registration.perch)
          if (current()) status.textContent = result.qualified ?
            `Measured here · ${result.components} connected solid · ${result.supportContacts.length} Groundward contacts. Occupied passage remains blocked.` :
            "The adapter ran. The finite solid failed its mounting check. Regard the source section."
        } catch {
          if (current()) status.textContent = "Section unavailable. Check the local Paper.js adapter and matching Manifold WASM. Signed surfaces remain available."
        }
      }
    })
  }

  ask() {
    if (!this.source) return
    const source = this.source
    const {view} = this.appliance.model
    this.entering ??= {...view, center: view.center.clone()}
    const occasion = {}
    this.request = occasion
    const chart = this.element("harbor-chart")?.value || "A"
    this.appliance.sendPreference("at-rest-en-furnishing", {source, chart}, ({reading, refusal}) => {
      if (this.request !== occasion || this.source !== source) return
      if (!reading) return this.reset(refusal || "The signed NINTH office is unavailable.")
      this.reading = reading
      const readiness = this.element("readiness")
      readiness.hidden = !reading.readiness
      if (reading.readiness) {
        const local = reading.readiness
        const turns = local.turns.map(turn => `TURN ${turn.index} ${turn.standing}`).join(" · ")
        const stance = local.ready_to_regard ? "Owner-local TURNs ready to regard" : "Groundward source unavailable"
        readiness.textContent = `${stance} · own chart ${local.chart} · ${turns} · RE-STEP eligibility has a separate guard.`
        if (local.stanchion) {
          const line = local.stanchion.acquired || local.stanchion.prepared
          const detail = line
            ? `${line.phase} · XT ${line.forward[0].join(", ")} → YT ${line.forward[1].join(", ")} · local aperture ${line.local_incidence.disposition.replaceAll("_", " ")}`
            : "XT→YT awaiting the exact owner-local opening"
          readiness.textContent += ` ${local.stanchion.apparatus} · ${detail} · mounted pivot and shared Aperture held.`
        }
      } else readiness.textContent = ""
      this.element("intent").hidden = false
      this.status(this.question())
      this.element(reading.purchasing_surfacing ? "purchasing-open" : "confirm").focus({preventScroll: true})
      this.element("folder").textContent = reading.folder
      const purchasing = reading.purchasing_surfacing
      this.element("embodied").hidden = this.element("netting").hidden = this.element("purchasing").hidden = this.element("purchasing-open").hidden = !purchasing
      this.element("purchasing-relation").replaceChildren(...(purchasing?.charts.A.relations ?? [])
        .map((relation, index) => new Option(relation.name, String(index))))
      this.element("celestial").textContent = reading.celestial.title
      this.element("groundward").textContent = `${reading.groundward.alongside} · ${reading.groundward.through}`
      this.element("terrestrial-computer").textContent = reading.terrestrial_computer
      this.element("ephemeris").textContent = Object.values(reading.celestial.ephemeris).join(" · ")
      this.element("offices").replaceChildren(...reading.offices.map(({label, office}) => {
        const item = document.createElement("li")
        item.textContent = `${label} · ${office}`
        return item
      }))
      this.element("question").replaceChildren(...reading.inquiry.map(({id, question}) => new Option(question, id)))
      this.element("resources").textContent = reading.resources
        .map(resource => `${resource.id} ${resource.version} · ${resource.office} · ${resource.license}`).join(" / ")
      this.element("cartridge").textContent =
        `Situation Cartridge · ${reading.cartridge.parts.join(", ")}. Filed in the ${reading.cartridge.frame}; mounting YELLOW.`
      this.element("cards").replaceChildren(...reading.cards.map(card => {
        const row = document.createElement("li")
        row.textContent = `${card.title} · ${card.status} · A ${card.charts.A} · B ${card.charts.B}`
        if (card.ordinal === 9 && reading.purchase_reading)
          row.textContent += " · View A · " + reading.purchase_reading
        return row
      }))
    })
  }

  question() {
    const u = this.reading.guide.u
    return `Configure Guide Meridian RE-Referencing through ${u.glyph}${u.index}? The native zero stands until you elect a local reference.`
  }

  status(text) {
    this.element("status").textContent = text
  }

  reference() {
    if (this.element("controls").hidden) return
    const inputs = [this.element("zero"), this.element("direction")]
    if (inputs.some(input => input.value === "" || !input.validity.valid || !Number.isFinite(input.valueAsNumber)))
      return this.status("Enter finite local angles within the displayed range.")
    const [zero, direction] = inputs.map(input => input.valueAsNumber)
    const {a, b, u, u_pivot: pivot, convention} = this.reading.guide
    this.element("reference").textContent =
      `${u.glyph}${u.index} at A [${vector(pivot.a)}] · originating ZERO A [${vector(a.from)}] and B [${vector(b.from)}]. ` +
      `Elected local zero ${wrap(zero)}°. Relative azimuth ${signedAzimuth(direction, zero)}°. ${convention}`
    if (this.localZero !== wrap(zero)) this.clearCelestial()
    this.localZero = wrap(zero)
    this.renderOverlays()
  }

  placement() {
    const inputs = [this.element("latitude"), this.element("longitude")]
    if (inputs.some(input => input.value === "" || !input.validity.valid))
      return this.status("Enter a valid latitude and longitude to Regard FROM WITHIN.")
    this.clearCelestial()
    this.placementReading = {latitude: inputs[0].valueAsNumber, longitude: inputs[1].valueAsNumber}
    this.element("placement").textContent =
      `FROM WITHIN the Snail House · ${inputs[0].valueAsNumber}° latitude, ${inputs[1].valueAsNumber}° longitude. Private to this Regard.`
  }

  observe() {
    if (this.element("controls").hidden || !this.placementReading || this.localZero === undefined)
      return this.status("Elect a private placement and Guide reference first.")
    const utc = this.element("observation-time").value
    const alignment = this.element("horizon-alignment")
    if (!utc || (alignment.value && !alignment.validity.valid))
      return this.status("Elect a UTC minute and a valid horizon bearing.")
    const horizon = alignment.value === "" ? undefined : alignment.valueAsNumber + this.localZero
    this.stopCelestial()
    this.element("positions").textContent = "Calculating the elected local horizon."
    const worker = new Worker("/assets/js/celestial-engine.js")
    this.worker = worker
    worker.onmessage = ({data}) => {
      if (this.worker !== worker) return
      this.stopCelestial()
      const electedFrame = `UTC ${utc.replace("T", " ")} · geometric topocentric horizon`
      const positions = data.positions?.map(position => {
        const offset = horizon === undefined ? "" :
          ` · U/V bearing ${signedAzimuth(position.azimuth, horizon).toFixed(2)}°`
        return `${position.body} ${position.altitude.toFixed(2)}° altitude, ${position.azimuth.toFixed(2)}° horizon azimuth${offset}`
      }).join(" / ")
      this.element("positions").textContent = data.refusal || `${electedFrame} · ${positions}`
    }
    worker.onerror = () => {
      if (this.worker !== worker) return
      this.stopCelestial()
      this.element("positions").textContent = "Celestial calculation unavailable."
    }
    worker.postMessage({...this.placementReading, utc})
  }

  clearCelestial() {
    this.stopCelestial()
    this.element("positions").textContent = ""
  }

  stopCelestial() {
    this.worker?.terminate()
    this.worker = null
  }

  inquire(next) {
    const question = this.element("question")
    const course = this.reading?.inquiry ?? []
    const index = question.selectedIndex + Number(next)
    if (!course[index]) return this.status("End of this inquiry. Elect a question to revisit it.")
    question.selectedIndex = index
    this.status(course[index].answer)
  }

  undertake(action) {
    if (!this.reading || this.element("controls").hidden || this.undertakingRequest) return
    const ticket = this.undertakingTicket
    if (action === "next" && !ticket) return

    const request = {}
    this.undertakingRequest = request
    this.undertakingControls()
    this.element("undertaking-status").textContent = "Checking the signed source chain."
    const packet = action === "next" ? {ticket} : {limit: Number(this.element("undertaking-limit").value)}
    if (action === "elect-next" || action === "clear-next") {
      packet.guard = this.nextGuard
      packet.start = this.element("undertaking-first").valueAsNumber
      packet.count = this.element("undertaking-count").valueAsNumber
    }
    this.appliance.sendPreference("at-rest-undertaking", {source: this.source, action, ...packet}, reply => {
      if (this.undertakingRequest !== request) return
      this.undertakingRequest = null
      this.undertakingTicket = reply.ticket
      this.undertakingControls()
      if (reply.refusal) {
        this.element("undertaking-result").textContent = ""
        this.hideNext()
        this.element("undertaking-status").textContent = reply.refusal
        return
      }

      const {step} = reply
      const item = document.createElement("li")
      item.textContent = [step.operation, step.result, step.id, step.revision, step.source, step.text]
        .filter(Boolean).join(" · ")
      if (action !== "next") {
        this.element("undertaking-result").replaceChildren()
        this.nextGuard = step.guard
        this.element("undertaking-choice").hidden = false
        this.element("undertaking-clear").hidden = !step.next
        const [first,last] = step.next?.extent ?? [1,1]
        this.element("undertaking-first").value = first
        this.element("undertaking-count").value = last-first+1
        this.element("undertaking-excerpt").textContent =
          step.file.id+" · File revision "+step.file.revision+" · "+
          (step.next ? "NEXT · marks "+first+"–"+last+" · "+step.next.text :
            "No NEXT elected for this saved String. Choose marks above or author and save the String at TWO.")
      }
      this.element("undertaking-result").append(item)
      this.element("undertaking-status").textContent = [
        `TURN ${reply.turn} · ${reply.holding} · signed ROOMING ${reply.frame}`,
        `Step ${reply.progress} of at most ${reply.limit}`,
        reply.stopping || "Continue to the addressed source, or relinquish this inquiry."
      ].join(" · ")
    })
  }

  undertakingControls() {
    this.element("undertaking-next").disabled = !this.undertakingTicket || Boolean(this.undertakingRequest)
    this.element("undertaking-cancel").disabled = !(this.undertakingTicket || this.undertakingRequest)
  }

  hideNext() {
    this.nextGuard = null
    this.element("undertaking-choice").hidden = true
    this.element("undertaking-excerpt").textContent = ""
    this.element("undertaking-first").value = this.element("undertaking-count").value = 1
  }

  cancelUndertaking(elected = false) {
    this.hideNext()
    const active = this.undertakingTicket || this.undertakingRequest
    this.undertakingRequest = this.undertakingTicket = null
    this.element("undertaking-result").replaceChildren()
    this.element("undertaking-status").textContent = elected ? "The inquiry was relinquished." : ""
    this.undertakingControls()
    if (active && elected) this.abandonUndertaking()
  }

  abandonUndertaking() {
    this.appliance.sendPreference("at-rest-undertaking", {source: this.source, action: "cancel"}, () => {})
  }

  helmetArcs(resounding) {
    if (!this.source || !this.element("helmet").open) return
    this.clearHelmet()
    const app = this.appliance
    const request = this.helmetArcRequest = {}
    const status = this.element("helmet-arcs-status")
    const face = this.element("helmet-face").value
    status.textContent = "Recovering the registered Glass arcs and current Road."
    const reference = this.element("helmet-reference").value.trim()
    const visit = reference.startsWith("visit/") ? reference.slice(6) : undefined
    app.sendPreference("at-rest-reciprocal-helmet", {source: this.source, action: "arcs", face, visit, resounding}, reply => {
      if (request !== this.helmetArcRequest) return
      this.helmetArcRequest = null
      if (!reply.arcs) {
        status.textContent = reply.refusal || "The paired arcs are unavailable in this ROOMING."
        return
      }
      const {chart, reference, excursion, acquired, framing, limits} = reply.arcs
      status.textContent = `Chart ${chart} · invariant reference and retained Traversaling comparison. ${acquired
        ? `Acquired Road · TURN ${acquired.turn}.` : "Acquired Traversaling is unavailable in this Standing."} ${limits.region} ${limits.receiving_pan}`
      const local = reply.arcs.local_frame
      if (local) status.textContent += " Local Seat → sacral " + vector(local.seat) + " → " + vector(local.sacral) +
        " · TURN " + local.turn + " · leading Cage and Toes. Mounted thickness remains held."
      const perch = app.context.selected.registration.perch
      const {eye, aimed_light, reciprocal_eye} = perch.optics
      const passage = ray => ray.through ? "clear" : "limited"
      status.textContent += ` Eye ${passage(eye)} · aimed Light ${passage(aimed_light)} · reverse Eye ${passage(reciprocal_eye)}. These reference rays share one mounting. Physical support for the Tail remains open.`
      this.element("helmet-arc-evidence").hidden = false
      this.element("helmet-arc-reading").textContent = JSON.stringify({...reply.arcs, mount: reply.mount, story: reply.story, condition: reply.condition,
        mounting: {source: perch.source, eye, aimed_light, reciprocal_eye,
          seat: perch.groundward.seat, eighth: perch.eighth_reference}
      }, null, 2)
      this.showHelmetFraming(framing)
      if (app.renderer && app.aperture.dataset.renderer === "three") {
        const arcs = [
          stroke(reference.native, 0x76c9c6),
          stroke(excursion.native, 0xa1b4d3, {dashed: true})
        ]
        if (acquired) arcs.push(stroke(acquired.native, 0xf3ca83))
        if (local) {
          arcs.push(stroke(local.native.body,0x97c6f5))
          for (const path of local.native.paths) arcs.push(stroke(path,0xf3ca83,{closed:path.length > 2}))
        }
        const {story} = reply
        if (story) {
          this.element("helmet-story").textContent = storyLabel(story)
          const own = reply.condition
          if (own) {
            this.element("helmet-request").hidden = own.requested
            this.element("helmet-condition").textContent = own.disposition +
              (own.buttoned ? " · PENDING UN-BUTTONING" : " · No Buttoning") +
              (own.twist ? " · " + own.twist.degrees + "° once, preview only" : "") + ". Internal action held."
          }
          if (story.optics.wedging) {
            const back = story.optics.wedging.offices.eye.sight?.reverse
            if (back) this.element("helmet-story").textContent += " Return cuts · " + back.join(" → ") + "."
            const screen = this.element("helmet-screen")
            app.readStoryScreen = () => {
              const reading = screenReference(story,app.canvas,point => new Vector3(...point).project(app.camera))
              if (!reading) return
              screen.dataset.reference = JSON.stringify(reading)
              const size = pair => pair.map(Math.round).join(" × ")
              const [a,b] = reading.near
              screen.textContent = "Screen " + size(reading.screen) + " · Aperture " + size(reading.aperture) +
                " px · seated near cut left to right " + Math.round(a[0]) + " → " + Math.round(b[0]) +
                " px · " + reading.projected.filter(Boolean).length + " Screen corners in the camera frame."
            }
            app.readStoryScreen()
          }
          this.element("helmet-path").querySelector('[value="story"]').disabled = false
          arcs.push(...storyLines(story, stroke))
        }
        this.addHelmetDrawing(arcs)
        this.arcSource = {lock: reply.condition && app.context.restep.token, packet: reply.arcs, eye: eye.from, occasion: this.occasion, story}
        this.material.open(reply)
        this.element("helmet-curvature").hidden = false
        const {pocketing} = reply.arcs
        status.textContent += " Side-side Pocketing · Pointer through the COB tip " + pocketing.reservations.here +
          " alongside Traversaling arc " + pocketing.reservations.over_across +
          ". Finite fold and sleeve held."
      }
    })
  }

  showHelmetFraming(framing, bearing) {
    this.element("helmet-inscription").textContent = framing.inscription
    this.element("helmet-framing-source").textContent = `${framing.locality} · chart ${framing.chart}`
    this.element("helmet-framing").hidden = false
    const app = this.appliance
    if (app.renderer && app.aperture.dataset.renderer === "three") {
      const lines = [stroke(framing.native_boundary, 0x76c9c6, {closed: true})]
      if (bearing) lines.push(stroke(bearing, 0xf3ca83))
      this.addHelmetDrawing(lines)
    }
  }

  addHelmetDrawing(lines) {
    this.helmetDrawing ??= []
    this.helmetDrawing.push(...lines)
    this.appliance.scene.add(...lines)
    this.appliance.invalidate()
  }

  helmet(action, yaw) {
    if (!this.source || !this.element("helmet").open) return
    this.clearHelmet(action === "preview")
    const request = {}
    this.helmetRequest = request
    const part = key => this.element(`helmet-${key}`)
    part("status").textContent = "Checking the exact File and receiving frame."
    const packet = {source: this.source, action}
    if (action === "preview") {
      packet.reference = part("reference").value.trim()
      packet.face = part("face").value
    } else {
      packet.yaw = yaw
      packet.election = this.helmetPrepared
    }
    this.appliance.sendPreference("at-rest-reciprocal-helmet", packet, reply => {
      if (request !== this.helmetRequest) return
      this.helmetRequest = null
      const read = reply.prepared || reply.reading
      if (!read) {
        this.clearHelmet()
        part("status").textContent = reply.refusal || "The appointed receiver is unavailable."
        return
      }
      if (reply.prepared) this.helmetPrepared = reply.election
      part("controls").hidden = false
      part("result").hidden = false
      const {file, revision, receiverFrame, bearing, framing, nativeBearing} = read
      const source = `File ${file.reference} · TURN ${file.turn} · revision ${revision} · receiving frame ${receiverFrame.source}`
      part("source").textContent = bearing
        ? `${source}. ${bearing.office} · [${vector(bearing.from)}] → [${vector(bearing.toward)}].`
        : source
      part("status").textContent = reply.prepared
        ? "The authorized receiver is prepared for Regarding."
        : "Read of the acquired section from the elected receiver."
      if (framing) this.showHelmetFraming(framing, nativeBearing)
      part("points").replaceChildren(...(read.points || []).map((point, index) => {
        const item = document.createElement("li")
        const office = ["Face corner 1", "Face corner 2", "Face corner 3", "Face corner 4", "Leading Toe", "Trailing Toe"][index]
        item.textContent = point.projection
          ? `${office} · projected [${point.projection.map(n => n.toFixed(3)).join(", ")}]`
          : `${office} · ${point.limitation}`
        return item
      }))
    })
  }

  pointArc(action) {
    this.material.withdraw()
    const app = this.appliance
    const source = this.arcSource
    if (!source || source.occasion !== this.occasion || !this.element("helmet").open) return
    const {packet, story} = source
    const name = this.element("helmet-path").value
    const helical = name === "helical"
    const target = name === "story" && story ? storyPath(story) : packet[name]
    const eye = name === "story" && story ? story.optics.rays.eye.native[0] : source.eye
    const path = helical ? packet.pocketing.stations.map(row => row.point.a) : target?.native
    const status = this.element("helmet-position")
    if (!path) {
      status.textContent = "No acquired Road for this TURN."
      return
    }
    const entry = this.arcEntry
    if (!entry && action !== "helmet-point") {
      status.textContent = "Point OUT before moving along the elected course."
      return
    }
    const index = action === "helmet-point" ? 0 :
      entry.index + (action === "helmet-earlier" ? -1 : action === "helmet-later" ? 1 : 0)
    if (!path[index]) {
      status.textContent = "End of the ordered samples. The last station stands."
      return
    }
    const point = path[index]
    const view = app.model.view
    this.arcEntry ??= {view: {...view,center:view.center.clone()}}
    const around = action === "helmet-around" && !entry?.around
    const origin = new Vector3(...eye)
    const anchor = new Vector3(...point)
    if (around) origin.sub(anchor).applyAxisAngle(new Vector3(0,1,0),Math.PI*24/180).add(anchor)
    app.viewFrom(origin.toArray(), point)
    this.arcEntry.index = index
    this.arcEntry.around = around
    if (!this.arcMarker) {
      this.arcMarker = marker(point, 0xf3ca83, .027)
      app.scene.add(this.arcMarker)
    }
    this.arcMarker.position.copy(anchor)
    const signed = helical ? packet.pocketing.stations[index].point.regarded : target.points[index]
    const sample = packet.pocketing.samples[index]
    status.textContent = packet.chart + " · " + name + " · station " + (index+1) + "/" + path.length +
      " · [" + vector(signed) + "] · " + (around ? "AROUND ABOUT 24°" : "Point OUT") +
      (sample && ["reference","excursion"].includes(name) ? " · paired gap " + sample.gap.toFixed(6) : "") +
      (name === "story" ? " · " + story.phase + " TURN " + story.turn :
        packet.acquired ? " · retained TURN " + packet.acquired.turn : " · prospective only") +
      ". Comparative Regarding only."
    app.invalidate()
  }

  withdrawArc() {
    this.material.withdraw()
    if (this.arcEntry) {
      this.appliance.model.view = this.arcEntry.view
      this.arcEntry = null
      this.arcMarker.removeFromParent()
      discard(this.arcMarker)
      this.arcMarker = null
      this.appliance.invalidate()
    }
    this.element("helmet-position").textContent = ""
  }

  clearHelmet(cancel = true) {
    this.withdrawArc()
    this.material.close()
    this.arcSource = null
    this.element("helmet-curvature").hidden = true
    this.element("helmet-path").value = "reference"
    if (cancel && this.source && (this.helmetRequest || this.helmetPrepared)) {
      this.appliance.sendPreference("at-rest-reciprocal-helmet", {
        source: this.source, action: "return"
      }, () => {})
      this.helmetPrepared = false
    }
    this.helmetRequest = null
    this.helmetArcRequest = null
    if (this.helmetDrawing) {
      for (const line of this.helmetDrawing) {
        this.appliance.scene.remove(line)
        discard(line)
      }
      this.helmetDrawing = null
      this.appliance.invalidate()
    }
    this.appliance.readStoryScreen = null
    this.element("helmet-screen").textContent = ""
    delete this.element("helmet-screen").dataset.reference
    this.element("helmet-condition").textContent = ""
    this.element("helmet-request").hidden = true
    this.element("helmet-story").textContent = ""
    this.element("helmet-path").querySelector('[value="story"]').disabled = true
    this.element("helmet-arcs-status").textContent = ""
    this.element("helmet-arc-evidence").hidden = true
    this.element("helmet-arc-evidence").open = false
    this.element("helmet-arc-reading").textContent = ""
    this.element("helmet-framing").hidden = true
    this.element("helmet-inscription").textContent = ""
    this.element("helmet-framing-source").textContent = ""
    this.element("helmet-controls").hidden = true
    this.element("helmet-result").hidden = true
    this.element("helmet-source").textContent = ""
    this.element("helmet-status").textContent = ""
    this.element("helmet-points").replaceChildren()
  }

  conditioning(action, motor = null) {
    if (!this.source || !this.element("conditioning").open) return
    this.clearConditioning()
    const request = {}
    this.conditioningRequest = request
    const part = key => this.element(`conditioning-${key}`)
    const status = part("status")
    status.textContent = "Checking the authenticated ROOMING and File."
    const packet = {source: this.source, action}
    if (action === "preview") {
      packet.purpose = "situation-pathway"
      packet.pupil = part("pupil").value
      packet.acquired = part("acquired").checked
      packet.paired = part("paired").checked
      packet.gallery = part("gallery").value
      const callable = part("callable").value
      if (callable) {
        const threshold = part("threshold")
        if (packet.acquired || !threshold.value || !threshold.checkValidity()) {
          this.conditioningRequest = null
          status.textContent = "Use a filed authored String and a whole threshold from −100 to 100 for FOUR A."
          threshold.focus()
          return
        }
        packet.condition = {resource: callable, threshold: threshold.valueAsNumber}
      }
      if (packet.paired && !packet.acquired) {
        this.conditioningRequest = null
        status.textContent = "Select the acquired /02 String to include a shared region."
        return
      }
    } else if (action === "region") {
      packet.purpose = "paired-eighth"
      packet.pupil = part("pupil").value
      if (motor) packet.motor = {...motor, direction: part("motor-direction").value}
    } else {
      packet.invitation = part("invitation").value
    }
    this.appliance.sendPreference("at-rest-situation-pathway", packet, reply => {
      if (request !== this.conditioningRequest) return
      this.conditioningRequest = null
      if (action === "region") {
        status.textContent = reply.region ? describeRegion(reply.region) :
          "No current shared region. Each Human must separately offer and receive a paired acquired String."
        if (reply.motor) {
          const direction = reply.motor.direction === "outward" ? "Outgoing" : "Approaching"
          status.textContent = reply.motor.resolution?.law ?
            `Motor SIX · ${direction} · chart ${reply.motor.chart} · finite Rail contact FOR Regarding.` :
            reply.motor.resolution?.refusal || reply.motor.refusal
        }
        if (reply.region) {
          part("reading").hidden = false
          part("reading").querySelector("dl").hidden = true
          part("derivative").hidden = true
          part("result").textContent = JSON.stringify(reply,null,2)
        }
        return
      }
      if (action === "gallery-regard" && reply.gallery) {
        const gallery = reply.gallery
        const reading = part("gallery-reading")
        const rows = [
          [gallery.office, `${gallery.direction} · TURN ${gallery.turn}`],
          ["Offered furnishing", gallery.label],
          ["WHAT-FOR", gallery.what_for],
          ["Offered extent", `${gallery.extent.count} ${gallery.extent.unit}`]
        ]
        for (const [name, value] of rows) {
          const label = document.createElement("dt")
          const description = document.createElement("dd")
          label.textContent = name
          description.textContent = value
          reading.append(label, description)
        }
        reading.hidden = false
        status.textContent = gallery.standing
        return
      }
      const reading = reply.conditioning || reply.hailing
      if (!reading) {
        status.textContent = reply.refusal || "This source is unavailable."
        return
      }
      this.preparedPathway = reply.preview
      part("offer").hidden = !this.preparedPathway
      part("reading").hidden = false
      part("reading").querySelector("dl").hidden = false
      part("purpose").textContent = reading.purpose
      part("source").textContent = `${reading.source.label || reading.source.id} · revision ${reading.source.revision} · TERM ${reading.term}`
      part("audience").textContent = `${reading.audience || "Your authenticated receiving ROOMING"} · ${reading.scope} · TURN ${reading.receiving.turn}`
      part("authority").textContent = `${reading.permission} ${reading.withdrawal}`
      part("excluded").textContent = reading.excluded.join(", ")
      const condition = reading.condition
      part("condition-label").hidden = part("condition").hidden = !condition
      part("condition").textContent = condition
        ? `${condition.resource} · value at or above ${condition.threshold} · revision ${condition.revision}`
        : ""
      part("derivative").hidden = !reading.derivative
      part("string").textContent = reading.derivative?.text || ""
      part("result").textContent = JSON.stringify(reading, null, 2)
      status.textContent = [reading.state, reading.response, reading.disclosure].filter(Boolean).join(". ")
    })
  }

  confirmConditioning() {
    if (!this.preparedPathway || !this.element("conditioning").open) return
    const preview = this.preparedPathway
    const request = {}
    this.preparedPathway = null
    this.conditioningRequest = request
    this.element("conditioning-offer").hidden = true
    const status = this.element("conditioning-status")
    status.textContent = "Checking the prepared offer."
    this.appliance.sendPreference("at-rest-situation-pathway", {
      source: this.source, action: "offer", purpose: "situation-pathway", preview
    }, reply => {
      if (this.conditioningRequest !== request) return
      this.conditioningRequest = null
      if (!reply.invitation) {
        this.clearConditioning()
        status.textContent = reply.refusal || "Read what would be furnished again before offering."
        this.element("conditioning-preview").focus({preventScroll: true})
        return
      }
      this.element("conditioning-invitation").value = reply.invitation
      this.element("invitation").value = reply.invitation
      this.element("conditioning-invitation").focus({preventScroll: true})
      status.textContent = "Invitation ready to give to the elected profile."
    })
  }

  clearConditioning(clearInputs = false) {
    if (this.source && (this.preparedPathway || this.conditioningRequest)) {
      this.appliance.sendPreference("at-rest-situation-pathway", {
        source: this.source, action: "cancel-preview"
      }, () => {})
    }
    this.preparedPathway = null
    this.conditioningRequest = null
    this.element("conditioning-offer").hidden = true
    this.element("conditioning-reading").hidden = true
    const gallery = this.element("conditioning-gallery-reading")
    gallery.hidden = true
    gallery.replaceChildren()
    for (const key of ["status", "purpose", "source", "audience", "authority", "excluded", "string", "result"]) {
      this.element(`conditioning-${key}`).textContent = ""
    }
    if (clearInputs) {
      this.conditioningEntry = null
      this.element("conditioning-paired").checked = false
      this.element("conditioning-acquired").checked = false
      this.element("conditioning-pupil").value = ""
      this.element("conditioning-gallery").value = ""
      this.element("conditioning-invitation").value = ""
      this.element("conditioning-callable").value = ""
      this.element("conditioning-threshold").value = ""
    }
    this.element("conditioning-threshold-field").hidden = !this.element("conditioning-callable").value
  }

  readPathwayChoice() {
    const part = key => this.element(`four-a-${key}`)
    const action = part("action").value
    if (action === "read") return this.pathway("read", {four_a_controls: true})

    const choice = this.fourAChoices(action).find(item => item.id === part("choice").value)
    if (!choice) {
      part("status").textContent = "Read the current Pathways, then select the exact exercise, result or grant."
      return part("choice").focus()
    }
    if (action === "four-a-read") return this.pathway(action, {id: choice.id})
    if (action === "four-a-elect") {
      if (!part("steps").reportValidity()) return
      return this.pathway(action, {occurrence: choice.id, condition: choice.condition, steps: part("steps").valueAsNumber})
    }

    const pupil = part("origin").value.trim()
    if (!pupil) {
      part("status").textContent = "Name the originating profile TOWARD which you are acting."
      return part("origin").focus()
    }
    const fields = {pupil, occurrence: choice.occurrence}
    return this.pathway(action, action === "four-a-furnish" ? {...fields, result: choice.id} : {...fields, id: choice.id})
  }

  fourAChoices(action) {
    const {exercises = [], results = [], grants = [], incoming = []} = this.fourA || {}
    return {"four-a-elect": exercises, "four-a-furnish": results, "four-a-read": incoming, "four-a-withdraw": grants}[action] || []
  }

  updateFourAChoice() {
    const part = key => this.element(`four-a-${key}`)
    const action = part("action").value
    const labels = {
      read: "Read received Pathways",
      "four-a-elect": "Elect this local computation",
      "four-a-furnish": "Furnish this result TOWARD the origin",
      "four-a-read": "Read this authorized result",
      "four-a-withdraw": "Withdraw this result grant"
    }
    const label = item => {
      if (item.condition) return `${item.file} · TERM ${item.term.slice(0, 12)} · ${item.condition.resource} ≥ ${item.condition.threshold}`
      if (item.result && action !== "four-a-read") return `Step ${item.result.turn} · ${item.result.value} ${item.result.unit} · occurrence ${item.occurrence.slice(0, 12)}`
      return `Occurrence ${item.occurrence.slice(0, 12)} · result ${item.id.slice(0, 12)}`
    }
    part("choice").replaceChildren(new Option("Select an exact record", ""),
      ...this.fourAChoices(action).map(item => new Option(label(item), item.id)))
    part("choice-field").hidden = action === "read"
    part("steps-field").hidden = action !== "four-a-elect"
    part("origin-field").hidden = !["four-a-furnish", "four-a-withdraw"].includes(action)
    part("apply").textContent = labels[action]
    part("output").textContent = ""
  }

  pathway(action, fields = {}) {
    const {source, reading} = this
    if (!reading || this.element("controls").hidden) return
    const invitation = this.element("invitation")
    const packet = {source, action, ...fields}
    if (action === "receive" || action === "revoke") packet.invitation = invitation.value
    this.appliance.sendPreference("at-rest-situation-pathway", packet, reply => {
      if (reading !== this.reading) return
      const fourStatus = this.element("four-a-status")
      if (action.startsWith("four-a-")) {
        const output = this.element("four-a-output")
        output.textContent = ""
        if (reply.refusal) {
          fourStatus.textContent = action === "four-a-withdraw"
            ? "Withdrawal refused. The grant remains unchanged. Retry with both Humans in the addressed ROOMINGs."
            : reply.refusal
          return
        }
        if (reply.four_a) {
          const {result, term, conditionRevision, sourceRevision} = reply.four_a
          output.textContent = `Result TOWARD my HERE · ${result.value} ${result.unit} · step ${result.turn} · TERM ${term} · condition ${conditionRevision} · File revision ${sourceRevision}`
          fourStatus.textContent = "Exact authorized result read."
        } else if (reply.occurrence) {
          fourStatus.textContent = "Local computation elected. Read received Pathways again to select the retained result."
        } else if (reply.result) {
          fourStatus.textContent = "Result furnished TOWARD the named origin."
        } else if (reply.withdrawn) {
          fourStatus.textContent = "Result access withdrawn. The retained result remains in its originating custody."
        }
        return
      }
      if (reply.refusal) return this.status(reply.refusal)
      if (reply.received) this.element("received").textContent =
        "Received in this ROOMING · " + receiptLabel(reply.received)
      if (reply.receipts) {
        this.fourA = {...reply.four_a_controls, incoming: reply.four_a_results || []}
        this.updateFourAChoice()
        this.element("received").textContent = reply.receipts.map(receiptLabel).join(" / ")
        fourStatus.textContent = "Current Pathways and available FOUR A records read."
        return this.status(reply.receipts.length ? "Signed Pathways in this ROOMING." : "This ROOMING has no received Pathways.")
      }
      if (reply.revoked || reply.received) {
        invitation.value = ""
        this.element("conditioning-invitation").value = ""
      }
      this.status(reply.received ? "The signed Pathway is in your ROOMING." :
        "The Pathway offer is withdrawn.")
    })
  }

  select(id) {
    if (!this.reading || this.element("controls").hidden) return
    this.active.add(id)
    this.renderOverlays()
  }

  renderOverlays() {
    if (!this.reading || this.element("controls").hidden) return
    const desired = new Map()
    const selections = this.reading.overlays.filter(layer => this.active.has(layer.id))
      .map(({id, label}) => [id, label])
    for (const layer of this.reading.overlays) {
      if (!this.active.has(layer.id)) continue
      const paths = this.partial ? layer.paths.slice(0, 1) : layer.paths
      paths.forEach((path, index) => desired.set(`${layer.id}/${index}`, {path, color: layer.id === "guide" ? 0x7eacba : 0xffcf89}))
    }
    if (this.localZero !== undefined && this.localZero !== 0) {
      selections.push(["local", "Private reference line"])
      const [x, y, z] = this.reading.guide.u_pivot.a
      const radians = this.localZero * Math.PI / 180
      desired.set(`local/${this.localZero}`, {path:[[x,y,z], [x + Math.cos(radians),y,z - Math.sin(radians)]], color:0xeebc83})
    }
    this.renderPurchasing(desired)
    this.renderNetting(desired)
    this.embodied.draw(desired)
    for (const [key, mesh] of this.drawn) {
      if (desired.has(key)) continue
      this.appliance.scene.remove(mesh)
      discard(mesh)
      this.drawn.delete(key)
    }
    if (this.appliance.renderer && this.appliance.aperture.dataset.renderer === "three") {
      for (const [key, {path, color}] of desired) {
        if (this.drawn.has(key)) continue
        const mesh = path.length === 1 ? marker(path[0], color, 0.007) : stroke(path, color)
        this.appliance.scene.add(mesh)
        this.drawn.set(key, mesh)
      }
      this.appliance.invalidate()
    }
    const cartridge = this.active.has("cartridge")
      ? ` · Cartridge (its own filed chart): ${this.partial ? this.reading.cartridge.parts[0] : this.reading.cartridge.parts.join(", ")}.` : ""
    if (this.active.has("cartridge")) selections.push(["cartridge", "Situation Cartridge"])
    const subtract = this.element("subtract")
    const prior = subtract.value
    subtract.replaceChildren(...selections.map(([id, label]) => new Option(label, id)))
    if (selections.some(([id]) => id === prior)) subtract.value = prior
    this.element("withdraw").disabled = !selections.length
    this.element("overlay-status").textContent = selections.length
      ? `${this.partial ? "Partial" : "Full"} Regarding · ${selections.map(([id]) => id).join(" + ")} · ${desired.size} displayed paths${cartridge}`
      : "Overlay Bank at its entering selection."
  }

  readNetting(action, move = this.nettingMove ?? "center") {
    if (!this.source || !this.reading?.purchasing_surfacing ||
        (this.nettingRequest && action !== "release")) return
    const request = this.nettingRequest = {}
    const status = this.element("netting-status")
    if (action === "release") {
      this.clearNetting()
      this.element("netting-target").disabled = this.element("netting-hold").disabled = true
    }
    this.appliance.sendPreference("at-rest-observationary-regard", {
      action, source: this.source,
      target: this.element("netting-target").value,
      chart: this.element("netting-chart").value,
      table: Number(this.element("netting-table").value),
      order: this.element("netting-order").value,
      reference: this.netting?.reference,
      move
    }, reply => {
      if (this.nettingRequest !== request) return
      this.nettingRequest = null
      if (reply.refusal) {
        this.clearNetting()
        status.textContent = reply.refusal
      } else if (reply.reading) {
        this.netting = reply.reading
        this.element("cornering").hidden = false
        this.nettingMove = action === "hold" ? "center" : move
        status.textContent = "PRETEND reference held. Existing material lock carries separately."
      } else {
        status.textContent = "Returned from the PRETEND Crossing."
      }
      this.element("netting-target").disabled = this.element("netting-hold").disabled = !!this.netting
      this.element("netting-motion").hidden = !this.netting
      this.renderOverlays()
    })
  }

  sendNettingMotion(action, progress) {
    if (!this.netting) return
    const reading = this.netting
    const gesture = this.nettingSweep
    this.appliance.sendPreference("at-rest-observationary-regard", {
      action, progress, source: this.source, reference: reading.reference, chart: reading.chart
    }, reply => {
      if (this.netting !== reading) return
      const registration = reading.grounding_registration
      if (reply.receipt) {
        registration.disposition.appointed_netting = reply.receipt
        registration.disposition.locative_detent = reply.locative_detent
      }
      if (reply.detent) this.element("netting-status").textContent =
        "PRETEND Detent · last edge cleared. Netting registered in this TURN."
      else if (reply.refusal && this.nettingSweep === gesture) {
        this.nettingSweep = null
        this.nettingFraming = null
        this.element("netting-sweep-input").value = "0"
        this.element("netting-status").textContent = reply.refusal
      }
      if (reply.framing && this.nettingSweep === gesture) this.nettingFraming = reply.framing
      this.renderOverlays()
    })
  }

  clearNetting() {
    clearTimeout(this.nettingPress?.timer)
    this.nettingSweep = this.nettingFraming = null
    this.element("netting-sweep-input").value = "0"
    this.element("netting-sweep").hidden = true
    this.nettingPress = this.netting = null
    this.nettingMove = "center"
    this.element("netting-target").disabled = this.element("netting-hold").disabled = false
    this.element("netting-motion").hidden = true
    this.element("netting-order").value = "forward"
    this.element("cornering").open = false
    this.element("cornering").hidden = true
    this.element("cornering-reading").textContent = ""
    this.element("netting-reading").textContent = ""
    this.element("netting-status").textContent = ""
  }

  renderNetting(desired) {
    const read = this.netting
    if (!read || !this.element("netting").open) return
    const point = p => "[" + vector(p) + "]"
    const result = cut => cut ? `${cut.finite ? "finite" : "MISS"} · parameter ${cut.parameter.toFixed(8)}` : "parallel"
    const table = read.table
    const registration = read.grounding_registration
    const receipt = registration?.disposition.appointed_netting
    const placed = registration?.centered
    const faces = placed?.opposite_face_correspondence
    const sharedE = registration?.disposition.shared_e_receiver
    const detent = registration?.disposition.locative_detent
    const filed = receipt?.selection?.pointing
    const extent = pointing => pointing.finite
      ? `${pointing.pointed_extent.toFixed(8)} EX-TENT`
      : "MISS"
    this.element("netting-sweep").hidden = !registration?.sweep?.finite
    const study = [
      `Held ${read.target.id} · ${read.reference} · ${read.chart}`,
      `${read.target.source} · fixed target ${point(read.target.point)}`,
      `Eye ${point(read.origin)} · displacement ${point(read.origin_displacement)}`,
      `Tunneling chord reference ${point(read.tunneling.direction)} · extent ${read.tunneling.span.toFixed(8)}`,
      `FOUR ${result(read.crossing.cut)}`,
      ...(registration ? [
        `Own Groundward Folder · TURN ${registration.grounding.turn}`,
        ...(registration.elected_cross ? ["Authored File and current Cross LOCK recovered."] : []),
        registration.disposition.next,
        `Appointed OVER ACROSS ${registration.disposition.threshold.endpoints.map(point).join(" → ")}`,
        `${registration.axle.points.length} filed ROOMING thresholds · EYE on the signed axle`,
        ...(placed ? [
          `Seated ↔ Regarding · ${point(placed.seated_to_regarding.from)} ↔ ${point(placed.seated_to_regarding.toward)}`,
          `Crossing FOUR and LOCK FOUR · ${placed.ordered_face_references} ordered references · normal dot ${placed.signed_normal_dot.toFixed(6)}`
        ] : []),
        ...(faces ? [
          `Near ${point(faces.near.center)} ↔ Rear ${point(faces.rear.center)} · 180° opposite Regard · ordered boundary inverse · mounted common boundary held`
        ] : []),
        ...(sharedE ? [
          `E · filed addresses ${sharedE.addresses.join(", ")} · ${sharedE.forward.map(point).join(" → ")} · reverse ${sharedE.inverse.map(point).join(" → ")} · mounted receiving held`,
          `SEAM ${sharedE.appointed_seam_reference.developed.toFixed(9)} developed · ${sharedE.appointed_seam_reference.remaining_at_zero.toFixed(9)} at ZERO`
        ] : []),
        ...(detent ? [
          `Locative PRETEND Detent · authorized TURN ${detent.source.turn} · ${detent.receipt}`,
          ...(detent.authored_e ? [`Same authored E · address ${detent.authored_e.address} · TERM ${detent.source.term}`] : [])
        ] : []),
        ...(receipt ? [`Appointed PRETEND Netting · TURN ${receipt.identity.turn} · ${receipt.reference}`] : []),
        ...(filed ? [
          `Filed Pointed EX-TENT · native A · ${extent(filed)} · ${point(filed.from)} → ${point(filed.toward)}`,
          `Same signed Pointing on moved framing · ${extent(receipt.moved_pointing)}`
        ] : [])
      ] : []),
      `Groundward ${point(read.groundward)} · Seat ${point(read.seat)} · sacral ${point(read.pittoning.sacral)}`,
      `Left hip ${point(read.pittoning.hips.left)} · right hip ${point(read.pittoning.hips.right)}`,
      `HALF FOR HERE · ${point(read.half.from)} → ${point(read.half.toward)} · ${read.half.extent.toFixed(2)} EX-TENT`,
      `Table THREE ${point(table.displacement)} · stand ${point(table.center)} · tabletop ${table.degrees}° bearing ${point(table.bearing)}`,
      read.seventh ? `SEVENTH ${result(read.seventh.cut)} · ${read.seventh.source}` : "Exact prepared SEVENTH held",
      ...(read.seventh?.segments ?? []).map((segment, index) =>
        `Segment ${index + 1} · ${point(segment.from)} → ${point(segment.toward)} · bearing ${point(segment.bearing)} · origin offset ${point(segment.origin_offset)} · along ${segment.tunneling_along.toFixed(8)}`),
      ...(read.bar_candidate ? [
        `Bar candidate · ${result(read.bar_candidate.cut)} · station ${read.bar_candidate.station} · inverse ${read.bar_candidate.inverse.toExponential(3)}`,
        ...read.bar_candidate.segments.map((edge, index) =>
          `Candidate edge ${index + 1} · bearing ${point(edge.bearing)} · endpoint displacements ${edge.displacement.map(point).join(" / ")}`)
      ] : []),
      read.curvature ? `Native Bar station ${read.curvature.station} · rotation ${read.curvature.degrees.toFixed(8)}° · ${read.curvature.source}`
        : "Curvature awaits a prepared native course",
      read.input,
      "PRETEND only. Observationary Netting requires a separately elected native RE-STEP."
    ]
    this.element("netting-reading").textContent = study.join("\n")

    const key = `netting/${read.reference}/${read.chart}/${this.nettingMove}/${table.degrees}`
    this.renderCornering(read.cornering, desired, key)
    desired.set(key + "/tunneling", {path: [read.origin, read.target.point], color: 0xffcf89})
    const crossing = read.crossing.corners
    desired.set(key + "/crossing", {path: [...crossing, crossing[0]], color: 0x8ed0c4})
    if (this.nettingFraming) {
      const moved = this.nettingFraming
      desired.set(key + "/moved-framing", {path: [...moved, moved[0]], color: 0xf3ca83})
    }
    if (registration)
      desired.set(key + "/threshold", {path: registration.disposition.threshold.endpoints, color: 0xffcf89})
    desired.set(key + "/pittoning", {
      path: [read.pittoning.hips.left, read.pittoning.sacral, read.pittoning.hips.right, read.pittoning.hips.left],
      color: 0x8ed0c4
    })
    desired.set(key + "/half", {path: [read.half.from, read.half.toward], color: 0x8ed0c4})
    desired.set(key + "/table", {path: [table.from, table.center], color: 0x90b7ff})
    desired.set(key + "/tabletop", {
      path: [table.center, table.center.map((value, index) => value + table.bearing[index] * table.radius)],
      color: 0x90b7ff
    })
    if (read.curvature && !this.element("cornering").open)
      desired.set(key + "/curve", {path: read.curvature.approaching, color: 0xeebc83})
    read.seventh?.segments.forEach(({from, toward}, index) =>
      desired.set(key + "/seventh/" + index, {path: [from, toward], color: 0xf3ca83}))
    read.bar_candidate?.segments.forEach(({from, toward}, index) =>
      desired.set(key + "/candidate/" + index, {path: [from, toward], color: 0xeebc83}))
  }

  renderCornering(study, desired, key) {
    const panel = this.element("cornering")
    if (!study || !panel.open) return
    const output = this.element("cornering-reading")
    const {table, bend, detent, motors, letters, marks, u13, stationing, resounding} = study
    const point = p => "[" + vector(p) + "]"
    const length = number => number.toFixed(9)
    output.textContent = [
      `Water Table · ${table.source.path}#${table.source.entry}`,
      `Structural ${point(table.structural)} · finished ${point(table.finished)} · signed normal ${point(table.normal)}`,
      `Upper ${point(table.upper.plane)} · lower ${point(table.lower.plane)} · thickness ${length(table.thickness)} · flatness ${length(table.flatness)}`,
      `Finite rim and bore · fixed support ${table.support.source}`,
      ...(bend ? [
        `${bend.order === "forward" ? "Forward" : "Reverse"} PRETEND · ${bend.source} · fixed endpoint ${point(bend.held)}`,
        `Developed Road ${length(bend.developed)} · chord ${length(bend.chord)} · inverse ${bend.inverse.toExponential(3)}`,
        `Entrance ${point(bend.path[0])} → departure ${point(bend.path.at(-1))}`,
        ...bend.corners.map(corner => `Corner ${corner.index} ${point(corner.point)} · in ${point(corner.entrance)} · out ${point(corner.departure)} · developed address ${length(corner.distance)} · turn ${length(corner.turn_degrees)}°${corner.bend_axis ? " · axis " + point(corner.bend_axis) : ""}`),
        ...(bend.cuts.length ? bend.cuts.map(cut =>
          `Road segment ${cut.segment} · ${cut.face} ${cut.direction} · ${cut.finite ? "finite annulus" : "MISS"} · parameter ${length(cut.parameter)}`)
          : [`No upper or lower intersection. Highest signed offsets ${length(bend.topmost_relative_to_planes.upper)} / ${length(bend.topmost_relative_to_planes.lower)} EX-TENT.`])
      ] : ["Prepared bend needs the exact current source."]),
      ...motors.map(motor => `${motor.office} · ${point(motor.points[0])} → ${point(motor.points.at(-1))}`),
      `Filed Bump calibration ${detent.stations.join(" → ")} · boundaries ${detent.boundaries.join(" / ")}`,
      `Furnishing ${detent.furnishing.join(" → ")} · Traversaling ${detent.traversaling.join(" → ")} · receipt detent separately guarded`,
      `${letters.length} native Letters · ${letters.map(letter => letter.id).join(" · ")}`,
      `U13 · ${u13.id} · ${point(u13.line[0])} → ${point(u13.line[1])} · Station 24–26 junction held`,
      `Station 24 native Pan margin ${stationing.native_24.margin} EX-TENT · 25/26 same-occurrence binding held`,
      marks ? `${marks.count} retained Mark reservations · next address ${marks.next_address} · ${marks.condition}` : "Exact /02 Mark reservation unavailable",
      resounding.presentation,
      resounding.regarding,
      `CUP locality ${point(resounding.original_cup)} · Regarding ${resounding.regarding_degrees}° · Projectioning ${resounding.projectioning_degrees}°`,
      "Common pivot, mounted CUP/HORN receiver and operative Sounding held."
    ].join("\n")

    const plate = key + "/water"
    desired.set(plate + "/top", {path: table.upper.rim, color: 0x8ed0c4})
    desired.set(plate + "/bore", {path: table.upper.bore, color: 0x8ed0c4})
    desired.set(plate + "/lower", {path: table.lower.rim, color: 0x90b7ff})
    desired.set(plate + "/lower-bore", {path: table.lower.bore, color: 0x90b7ff})
    desired.set(plate + "/support", {path: table.support.points, color: 0x90b7ff})
    if (bend) {
      desired.set(plate + "/" + bend.order, {path: bend.path, color: 0xffcf89})
      bend.corners.forEach(corner => desired.set(plate + "/" + bend.order + "/" + corner.index,
        {path: [corner.point], color: 0xffcf89}))
    }
  }

  emergingPrecision() {
    const a = this.element("emerging-a").value
    const b = this.element("emerging-b").value
    const left = Number(a)
    const right = Number(b)
    const difference = Math.abs(left - right)
    const distance = Math.SQRT2 * difference
    const result = this.element("emerging-precision")
    result.textContent = a.trim() && b.trim() && Number.isFinite(distance) ?
      `Trial (${a}, ${b}) → (${b}, ${a}) · midpoint ${left / 2 + right / 2} · scalar difference ${difference} · swapped distance ${distance} · ${56 * difference} px at 224 px per FOUR. Calculation uses binary64.` :
      "Enter two finite decimal coordinates within the comparison range."
  }

  renderEmergingLine(chart) {
    const source = this.reading.emerging_line
    const panel = this.element("emerging-line")
    panel.hidden = !source
    if (!source || !panel.open) return
    const reading = source.charts[chart]
    const divisions = this.element("emerging-divisions").value
    const ordinal = Number(this.element("emerging-letter").value)
    const row = reading.rows[divisions].find(letter => letter.ordinal === ordinal)
    const address = `${row.letter}${row.ordinal}`
    const coordinate = values => `(${values.join(", ")})`
    const status = this.element("emerging-status")
    const account = `${address} · View ${chart} · ${divisions} subdivisions · point ${coordinate(row.point)}.`
    if (status.textContent !== account) status.textContent = account
    const four = reading.four_i
    const ring = reading.ring
    const u = reading.u13
    this.element("emerging-reading").textContent = [
      `${source.count} Letter positions · ${source.sit} once at 10–18 · source ${source.source}.`,
      `${address} · normalized interval ${row.interval.join(" → ")} · address ${row.address} · developed ${row.developed_address} EX-TENTS.`,
      `Basis tangent, across, normal ${row.basis.map(coordinate).join(" / ")} · inverse ${coordinate(row.inverse)} · residual ${row.residual} EX-TENT.`,
      `Ordered face ${row.face.id} · ${row.face.ordered_four.map(coordinate).join(" → ")} · ${row.face.refusal ?? `normal ${coordinate(row.face.normal)}`}.`,
      `Leading Toe ${coordinate(row.toes.leading.point)} at ${row.toes.leading.material_address} · Trailing Toe ${coordinate(row.toes.trailing.point)} at ${row.toes.trailing.material_address}.`,
      `Placed coil ${reading.stations} chords · developed ${source.developed} EX-TENTS · radius ${reading.radius} · pitch ${coordinate(reading.pitch)}.`,
      `Four I occurrences 8 → 11 → 16 → 23 · common-plane departure ${four.departure} EX-TENT · ${four.coplanar ? "plane comparison" : "common FOUR refused"}.`,
      `U13 at ${u.purchase} · civic ${coordinate(u.original_civic.point)} · historic ${coordinate(u.historical_trial.point)} · placed ${coordinate(u.point)} · prepared sample ${u.prepared_next.dense_sample}.`,
      `Ring ${ring.forward.map(station => station.address[1]).join(" → ")} / ${ring.reciprocal.map(station => station.address[1]).join(" → ")} · ${ring.interval_degrees}° per interval · common 26.`,
      ...reading.cob.map(row => `COB OUT ${row.extent} EX-TENT · signed offset ${coordinate(row.delta)} · UP ${row.up} · TABLE top difference ${row.table_face.height} · ${row.table_face.finite ? "inside finite TABLE annulus" : "outside finite TABLE annulus"} · Return ${coordinate(row.returned)}.`),
      `TEN trial 4 → 6 / 6 → 4 · shared extent ${source.shared_course.overlap_extent} · signed accommodation held. TENTH Letter center ${source.tenth.letter_ten_center} · normalized-to-EX-TENTS transform held.`,
      "The authored material-to-coil and receiving transform remains held. The placed Letter reference and this local precision trial are available for Regarding."
    ].join("\n")
    this.emergingPrecision()
  }

  renderPurchasing(desired) {
    const output = this.element("purchasing-reading")
    output.textContent = ""
    const purchase = this.reading.purchasing_surfacing
    if (!purchase || !this.element("purchasing").open) return
    const chart = this.element("purchasing-chart").value
    this.renderEmergingLine(chart)
    const frame = purchase.charts[chart]
    const closure = this.reading.cap_closure_ninth
    const closurePanel = this.element("purchasing-closure")
    closurePanel.hidden = !closure
    if (closure && closurePanel.open) {
      const row = closure.reference.comparisons.bearing.toward
      const original = closure.reference.comparisons.bearing.from.charts[chart].original
      const record = row.charts[chart]
      const point = value => value.map(n => n.toFixed(9)).join(", ")
      const details = this.element("purchasing-closure-reading")
      details.textContent = [
        "YT TOWARD YT TOWARD HERE · PRETEND view of the registered SIX comparison.",
        `Chart ${chart} · .39 saved comparison point ${point(original)} · .38 proposed point ${point(record.original)} · raised point ${point(record.raised)}.`,
        `NINTH parent Square ${point(record.ninth)} · parent UV ${point(row.ninth.parent_uv)} · readable Flat UV ${point(row.ninth.readable_uv)}.`,
        `Native A Standing Landinging ${point(closure.landing.center)} · radius ${closure.landing.radius} EX-TENTS · bodily pivot ${point(closure.landing.sacral)}.`,
        `Inverse to the saved comparison point ${point(record.inverse)}. The final .01 EX-TENT is available. TURN ZERO.`,
        "The owner’s elected Purchasing view is available here. The CAP attachment is held pending a signed Door receiving transform and inverse."
      ].join("\n")
      drawClosureScreen(this.element("purchasing-closure-screen"), closure.reference.screen, row)
    }
    const index = this.element("purchasing-relation").value
    const relation = frame?.relations[index]
    if (!relation) return
    const {resolution, horizons} = purchase
    const point = p => "[" + p.map(value => Number(value.toFixed(9))).join(", ") + "]"
    const next = horizons.next
    const finite = relation.finite
    const first = relation.paths[0][0]
    const last = relation.paths.at(-1).at(-1)
    const shaped = frame.involuming
    const registeredCrossing = frame.crossing_registration
    const prepared = shaped?.purchasing_references
    const advances = shaped?.staged_advance
    const angles = shaped?.elevations
    const bilateral = shaped?.bilateral_purchasing
    const reading = ray => [
      `${ray.source} · ${ray.elevation.toFixed(6)}° · ${ray.cut?.finite ? "finite reference cut" : "MISS"}`,
      `${point(ray.from)} → ${point(ray.toward)} · bearing ${point(ray.bearing)}`
    ]
    output.textContent = [
      purchase.route.join(" → ") + " · " + chart,
      purchase.standing.join(" · "),
      `${resolution.source} · ${resolution.origin_address} → COB OUT ${resolution.extent.toFixed(2)} EX-TENT`,
      `${point(frame.from)} → ${point(frame.toward)}`,
      `Signed OUT ${point(frame.direction)} · displacement ${point(frame.displacement)} · return ${point(frame.returned)}`,
      `A→B→A residual ${resolution.inverse_residual.toExponential(3)}`,
      `${relation.name} · ${relation.phase} · ${relation.source}`,
      `Own Seat ${point(frame.seat)} · source offset ${point(relation.seat_offset)}`,
      first === last ? `Source point ${point(first)}` : `Ordered endpoints ${point(first)} → ${point(last)} · developed ${relation.extent.toFixed(9)} u`,
      ...(relation.axis ? [`Signed axis or normal ${point(relation.axis)}`] : []),
      ...(relation.signed_side !== undefined ? [`Signed side ${relation.signed_side >= 0 ? "+" : ""}${relation.signed_side.toFixed(2)}`] : []),
      ...(finite ? [`Receiving parameter ${finite.parameter.toFixed(9)} · ${finite.finite ? "finite encounter" : "MISS"}`] : []),
      ...(relation.pan ? [`Native Pan margin ${relation.pan.margin.toFixed(2)} · ${relation.pan.occupiedPassageAvailable ? "passage available" : "occupied passage refused"}`] : []),
      ...(registeredCrossing ? [
        `Registered prepared Crossing · ${registeredCrossing.chart} · TURN ${registeredCrossing.binding.turn}`,
        `Ordered FOUR ${registeredCrossing.ordered_four.map(point).join(" → ")} · CENTER ${point(registeredCrossing.center)}`,
        ...Object.values(registeredCrossing.diagonals).flatMap(diagonal =>
          diagonal.halves.map(half => `${half.office} · ${point(half.from)} → ${point(half.toward)}`)),
        `Prepared Road ${registeredCrossing.binding.prepared_road} · reciprocal residual ${registeredCrossing.inverse_residual.toExponential(3)}`
      ] : []),
      horizons.current,
      next ? `Prepared TURN ${next.preceding + 1} · ${next.pocket} · TERM ${next.draft_revision}` : "Next TURN preparation held",
      horizons.following,
      ...(shaped ? [
        `Own Groundward · ${shaped.phase} · TURN ${shaped.turn} · ${shaped.pocket} · TERM ${shaped.term}`,
        `Held Seat ${point(shaped.body.seat)} · hip THREE ${shaped.body.hip_three.map(point).join(" → ")}`,
        `Carried SEVENTH Center ${point(shaped.prepared.seventh.center)} · ordered FOUR ${shaped.prepared.ordered_four.map(point).join(" → ")}`,
        `SEVENTH basis ${shaped.prepared.seventh.basis.map(point).join(" / ")}`,
        ...shaped.halves.map(half => `${half.office} · ${half.points.map(point).join(" → ")}`),
        ...Object.entries(shaped.crossing_diagonals ?? {}).flatMap(([id, diagonal]) =>
          diagonal.halves.map(half =>
            `Crossing diagonal ${id.toUpperCase()} · ${half.office} · ${point(half.from)} → ${point(half.toward)} · ${half.extent.toFixed(6)} EX-TENTS`)),
        ...(angles ? [
          `Elevation axis ${point(angles.reference_up)}`,
          ...reading(angles.pretend),
          ...reading(angles.resolved)
        ] : []),
        ...(bilateral ? [
          `Bilateral UN-VANISHING · Voice → Cage / Cage → Voice · trial residual ${bilateral.un_vanishing.reciprocal_residual.toExponential(3)} EX-TENT`,
          `26 OVER 25 · N13│E14 crossing · U17 lexical reserve · signed measure HELD`,
          `U13 Workshop CENTER ${point(bilateral.u13.center)} · seated finite Return HELD`,
          ...bilateral.oag.pretend_returns.map(course =>
            `N18│M19 at .72 → U13 · OAG PRETEND ${point(course.from)} → ${point(course.toward)}`),
          ...(bilateral.groundward ? [
            `Carried SEVENTH CENTER → own Groundward · ${bilateral.groundward.finite_endpoint ? "finite prepared endpoint" : "MISS"}`,
            `${point(bilateral.groundward.from)} → ${point(bilateral.groundward.toward)}`
          ] : [])
        ] : []),
        ...(prepared ? [
          `EN-VOLUMING · two .01 structural endpoints · signed separation ${prepared.structural_five.magnitude.toFixed(12)} EX-TENT`,
          `UP BY ONE · signed reference ${point(prepared.up_one.direction)} · elected FIVE held`,
          `Machine Wrist · square axle ${prepared.machine_wrist.square_axle.map(point).join(" → ")} · supported Cylinder held`,
          `Cushion Hip THREE trial margin ${prepared.cushion.margin.toFixed(9)} EX-TENT`,
          `Upper Sail Cloth rail ${prepared.upper_rail.axis_points.map(point).join(" → ")} · held in trial`
        ] : []),
        ...(advances ? [
          `PRETEND advances · ${advances.stages.map(stage => stage.reference_height.toFixed(2)).join(" → ")} EX-TENT · signed UP ${point(advances.axis)}`,
          `Held Tail reference ${advances.reference_tail.endpoints.map(point).join(" → ")} · Return ${advances.return_order.join(" → ")}`,
          `THIRTEEN FOR HERE 0–13 · THIRTEEN OVER ACROSS 13–26 · finite NEXT held`,
          `Helical UP ONE ${point(advances.helix.pitch)} · ${advances.helix.stations.length - 1} intervals · terminal join held`
        ] : []),
        "Operative FIFTH and actual Purchasing election HELD.",
        shaped.next.first_missing
      ] : []),
      "Regarding only. Material election requires the native seated guard."
    ].join("\n")

    desired.set(`purchase/${chart}/out`, {path: [frame.from, frame.toward], color: 0xffcf89})
    relation.paths.forEach((path, n) =>
      desired.set(`purchase/${chart}/${index}/${n}`, {path, color: 0x8ed0c4}))
    if (shaped) {
      const corners = shaped.prepared.ordered_four
      desired.set(`purchase/${chart}/seventh`, {path: [...corners, corners[0]], color: 0x8ed0c4})
      if (angles) {
        for (const [key, color] of [["pretend", 0xffcf89], ["resolved", 0xaf9ddb]]) {
          const {from, toward} = angles[key]
          desired.set(`purchase/${chart}/elevation/${key}`, {path: [from, toward], color})
        }
      }
    }
  }

  reset(message) {
    if (this.undertakingTicket || this.undertakingRequest) this.abandonUndertaking()
    const entering = this.entering
    this.clear()
    const app = this.appliance
    if (entering && app.context?.selected?.source === this.source) {
      app.model.view = entering
      app.invalidate()
    }
    this.status(message)
  }

  clear() {
    const readiness = this.element("readiness")
    readiness.hidden = true
    readiness.textContent = ""
    this.embodied.clear()
    this.element("embodied").open = false
    this.element("embodied").hidden = true
    if (this.netting || this.nettingRequest) this.readNetting("release")
    this.nettingRequest = null
    this.clearNetting()
    this.leaveDependencies(true)
    this.clearHelmet()
    this.element("helmet").open = false
    this.element("helmet-reference").value = ""
    this.element("helmet-face").value = "A"
    this.clearHarbor()
    this.element("harbor").open = false
    this.clearConditioning(true)
    this.element("conditioning").open = false
    this.cancelUndertaking()
    this.request = this.reading = this.entering = this.placementReading = null
    this.fourA = null
    this.element("four-a-action").value = "read"
    this.element("four-a-origin").value = ""
    this.element("four-a-steps").value = "1"
    this.element("four-a-status").textContent = ""
    this.updateFourAChoice()
    this.stopCelestial()
    for (const mesh of this.drawn.values()) {
      this.appliance.scene.remove(mesh)
      discard(mesh)
    }
    if (this.drawn.size) this.appliance.invalidate()
    this.drawn.clear()
    this.active.clear()
    this.partial = false
    this.localZero = undefined
    for (const key of ["latitude", "longitude", "observation-time", "horizon-alignment", "invitation"]) this.element(key).value = ""
    for (const key of ["zero", "direction"]) this.element(key).value = "0"
    for (const key of ["overlay-status", "reference", "placement", "positions", "received", "status"]) this.element(key).textContent = ""
    this.element("subtract").replaceChildren()
    this.element("withdraw").disabled = true
    this.element("netting").open = false
    this.element("netting").hidden = true
    this.element("purchasing").open = false
    this.element("purchasing").hidden = this.element("purchasing-open").hidden = true
    this.element("purchasing-chart").value = "A"
    this.element("purchasing-reading").textContent = ""
    this.element("purchasing-relation").replaceChildren()
    this.element("controls").hidden = this.element("intent").hidden = true
  }
}
