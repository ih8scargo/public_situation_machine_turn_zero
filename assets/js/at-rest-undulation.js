export class AtRestUndulation {
  constructor(app, control) {
    this.app = app
    this.control = control
    this.rest = JSON.parse(control.dataset.restPhase || "null")
    this.motion = matchMedia("(prefers-reduced-motion: reduce)")
    app.listen(control, "click", () => {
      this.stilled = Boolean(this.phase)
      if (this.stilled) this.finish()
      else this.start()
    })
    this.motion.addEventListener("change", () => {
      if (this.phase) this.run()
    }, {signal:app.abort.signal})
  }

  synchronize(id) {
    const prepared = !id && this.app.context?.native_iii?.phase === "rest" && this.rest
    this.finish()
    this.control.hidden = !prepared && !["cob","bodily-cob"].includes(id)
    if (prepared && !this.stilled) this.present(this.rest)
  }

  start() {
    if (this.pending || !this.app.meshes) return
    const context = this.app.context
    if (!context?.selected) {
      if (this.rest && context?.native_iii?.phase === "rest") this.present(this.rest)
      return
    }
    const token = this.pending = Symbol()
    this.app.sendPreference("at-rest-sensory", {
      source:context.selected.source, action:"phase", revision:this.app.root.dataset.build
    }, ({reading}) => {
      if (token !== this.pending) return
      this.pending = null
      if (!reading || context !== this.app.context) return
      this.present(reading)
    })
  }

  present(reading) {
    const globe = this.app.meshes?.get("cob")?.children.find(part => part.geometry?.type === "SphereGeometry")
    if (!globe) return
    this.globe = globe
    this.prior = globe.material.emissiveIntensity
    this.phase = reading
    this.control.textContent = "Still COB"
    this.control.setAttribute("aria-pressed","true")
    this.run()
  }

  sample(milliseconds) {
    const {faces,periodMs} = this.phase
    // Average the exact six inherited interface values on the existing globe.
    const level = faces.reduce((sum,face) => sum + .45 + .30 *
      Math.cos(2*Math.PI*(milliseconds/periodMs+face.phase)),0)/faces.length
    this.globe.material.emissiveIntensity = level
    this.control.dataset.level = String(level)
    this.control.dataset.seed = this.phase.seed
    this.app.invalidate()
  }

  run() {
    cancelAnimationFrame(this.frame)
    this.frame = null
    this.sample(0)
    this.control.dataset.motion = this.motion.matches ? "still" : "running"
    if (this.motion.matches) return
    const start = performance.now()
    const tick = now => {
      if (!this.phase) return
      this.sample(now-start)
      this.frame = requestAnimationFrame(tick)
    }
    this.frame = requestAnimationFrame(tick)
  }

  finish() {
    this.pending = null
    cancelAnimationFrame(this.frame)
    this.frame = null
    if (this.phase) {
      this.globe.material.emissiveIntensity = this.prior
      this.phase = null
      this.app.invalidate()
    }
    delete this.control.dataset.level
    delete this.control.dataset.seed
    delete this.control.dataset.motion
    this.control.textContent = "Regard COB UNDULATIONING"
    this.control.setAttribute("aria-pressed","false")
  }
}
