import {discard, stroke} from "./at-rest-architecture"

export function localAzimuth(direction, zero) {
  return ((direction - zero) % 360 + 360) % 360
}

const vector = xyz => xyz.map(value => Number(value.toFixed(6))).join(", ")
const wrap = angle => localAzimuth(angle, 0)

export class AtRestEnFurnishing {
  constructor(appliance, panel, openFile) {
    this.appliance = appliance
    this.panel = panel
    this.openFile = openFile
    this.drawn = new Map()
    this.active = new Set()
  }

  element(key) {
    return this.panel.querySelector(`[data-en-${key}]`)
  }

  sync(source) {
    const entering = source?.id === "ninth-perch" ? source.source : null
    if (this.source === entering && entering) return
    if (this.source) this.clear()
    this.source = entering
    this.panel.hidden = !entering
  }

  operate(action) {
    switch (action) {
      case "ask": return this.ask()
      case "no": return this.reset("Confirmation declined. The originating Regard continues.")
      case "yes":
        if (!this.reading) return
        this.element("intent").hidden = true
        this.element("controls").hidden = false
        this.element("zero").focus({preventScroll: true})
        return this.status("Configure a private reference or elect an overlay.")
      case "continue":
        if (!this.reading) return
        this.element("intent").hidden = false
        return this.status(this.question())
      case "return":
        this.reset("Returned to the entering Guide and overlay selection.")
        return this.panel.querySelector('[data-docent="furnishing-ask"]').focus({preventScroll: true})
      case "reference": return this.reference()
      case "placement": return this.placement()
      case "cartridge": return this.select("cartridge")
      case "origin":
        this.element("zero").value = "0"
        return this.reference()
      case "guide": return this.select("guide")
      case "wedging": return this.select("wedging")
      case "partial":
        this.partial = !this.partial
        return this.renderOverlays()
      case "subtract":
        this.active.delete(this.element("subtract").value)
        return this.renderOverlays()
      case "file":
        this.reset("")
        return this.openFile()
    }
  }

  ask() {
    if (!this.source) return
    const source = this.source
    const {view} = this.appliance.model
    this.entering ??= {...view, center: view.center.clone()}
    const occasion = {}
    this.request = occasion
    this.appliance.sendPreference("at-rest-en-furnishing", {source}, ({reading, refusal}) => {
      if (this.request !== occasion || this.source !== source) return
      if (!reading) return this.reset(refusal || "The signed NINTH office is unavailable.")
      this.reading = reading
      this.element("intent").hidden = false
      this.status(this.question())
      this.element("confirm").focus({preventScroll: true})
      this.element("folder").textContent = reading.folder
      this.element("celestial").textContent = reading.celestial.title
      this.element("groundward").textContent = `${reading.groundward.alongside} · ${reading.groundward.through}`
      this.element("ephemeris").textContent =
        "Celestial ephemeris unavailable. A source, version, observation time and frame are required for Sun, Moon, planets or stars."
      this.element("resources").textContent = reading.resources
        .map(resource => `${resource.id} ${resource.version} · ${resource.office} · ${resource.license}`).join(" / ")
      this.element("cartridge").textContent =
        `Situation Cartridge · ${reading.cartridge.parts.join(", ")}. Filed in the ${reading.cartridge.frame}; mounting YELLOW.`
      this.element("cards").replaceChildren(...reading.cards.map(card => {
        const row = document.createElement("li")
        row.textContent = `${card.title} · ${card.status} · A ${card.charts.A} · B ${card.charts.B}`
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
      `Elected local zero ${wrap(zero)}°. Relative azimuth ${localAzimuth(direction, zero)}°. ${convention}`
    this.localZero = wrap(zero)
    this.renderOverlays()
  }

  placement() {
    const inputs = [this.element("latitude"), this.element("longitude")]
    if (inputs.some(input => input.value === "" || !input.validity.valid))
      return this.status("Enter a valid latitude and longitude to Regard FROM WITHIN.")
    this.element("placement").textContent =
      `FROM WITHIN the Snail House · ${inputs[0].valueAsNumber}° latitude, ${inputs[1].valueAsNumber}° longitude. Private to this Regard.`
  }

  select(id) {
    if (!this.reading || this.element("controls").hidden) return
    this.active.add(id)
    this.renderOverlays()
  }

  renderOverlays() {
    if (!this.reading || this.element("controls").hidden) return
    const desired = new Map()
    for (const layer of this.reading.overlays) {
      if (!this.active.has(layer.id)) continue
      const paths = this.partial ? layer.paths.slice(0, 1) : layer.paths
      paths.forEach((path, index) => desired.set(`${layer.id}/${index}`, {path, color: layer.id === "guide" ? 0x7eacba : 0xffcf89}))
    }
    if (this.localZero !== undefined && this.localZero !== 0) {
      const [x, y, z] = this.reading.guide.u_pivot.a
      const radians = this.localZero * Math.PI / 180
      desired.set(`local/${this.localZero}`, {path:[[x,y,z], [x + Math.cos(radians),y,z - Math.sin(radians)]], color:0xeebc83})
    }
    for (const [key, mesh] of this.drawn) {
      if (desired.has(key)) continue
      this.appliance.scene.remove(mesh)
      discard(mesh)
      this.drawn.delete(key)
    }
    if (this.appliance.renderer && this.appliance.aperture.dataset.renderer === "three") {
      for (const [key, {path, color}] of desired) {
        if (this.drawn.has(key)) continue
        const mesh = stroke(path, color)
        this.appliance.scene.add(mesh)
        this.drawn.set(key, mesh)
      }
      this.appliance.invalidate()
    }
    const cartridge = this.active.has("cartridge")
      ? ` · Cartridge (its own filed chart): ${this.partial ? this.reading.cartridge.parts[0] : this.reading.cartridge.parts.join(", ")}.` : ""
    this.element("overlay-status").textContent = this.active.size
      ? `${this.partial ? "Partial" : "Full"} Regarding · ${[...this.active].join(" + ")} · ${desired.size} displayed paths${cartridge}`
      : "Overlay Bank at its entering selection."
  }

  reset(message) {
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
    this.request = this.reading = this.entering = null
    for (const mesh of this.drawn.values()) {
      this.appliance.scene.remove(mesh)
      discard(mesh)
    }
    if (this.drawn.size) this.appliance.invalidate()
    this.drawn.clear()
    this.active.clear()
    this.partial = false
    this.localZero = undefined
    for (const key of ["latitude", "longitude"]) this.element(key).value = ""
    for (const key of ["zero", "direction"]) this.element(key).value = "0"
    for (const key of ["overlay-status", "reference", "placement", "status"]) this.element(key).textContent = ""
    this.element("controls").hidden = this.element("intent").hidden = true
  }
}
