// All indices are presentation pulses on the elected local clock. A delayed
// callback samples just the current pulse. Never catch up with a burst.
export function scoreAt(plan, tick, repeat) {
  if (!repeat && tick >= plan.ticks) return null
  const index = tick % plan.ticks
  const event = plan.events.find(e => e.tick <= index && index < e.tick + e.span)
  const local = index - event.tick
  return {tick, event, local, text: local < event.words ? event.text : "",
    stroke: plan.choice.pattern[tick % plan.choice.pattern.length]}
}

export class AtRestScore {
  constructor(panel, sound, send, signal, clock, project) {
    this.panel = panel
    this.sound = sound
    this.clock = clock
    this.project = project
    this.field = name => panel.querySelector("[data-score=" + name + "]")
    this.status = this.field("status")
    this.serial = 0
    const stop = () => this.stop("Stopped. No material change.")
    panel.addEventListener("click", e => {
      const action = e.target.closest("button")?.dataset.score
      if (!action || !e.isTrusted) return
      if (action === "stop") return stop()
      if (action === "pause") return this.toggle()
      if (!this.source) return
      const choice = {pulse: Number(this.field("pulse").value),
        pattern: this.field("pattern").value, frames: this.field("frames").value}
      send("score-" + action, {guard: this.source.guard, choice})
    }, {signal})
    panel.addEventListener("input", stop, {signal})
    panel.addEventListener("toggle", () => { if (!panel.open) stop() }, {signal})
    document.addEventListener("visibilitychange", () => { if (document.hidden) stop() }, {signal})
    window.addEventListener("pagehide", stop, {signal})
    window.addEventListener("phx:at-rest:score-guard", ({detail}) => {
      if (this.source && this.source.guard !== detail.guard) {
        this.stop("Score changed in another view. Return and read the current station.")
      }
    }, {signal})
    signal.addEventListener("abort", stop)
    this.clear()
  }

  clear() {
    this.stop("")
    this.source = null
    this.panel.hidden = true
    this.panel.open = false
    this.field("source").textContent = ""
    for (const field of ["frames", "pulse", "pattern"]) this.field(field).value = ""
    for (const field of ["repeat", "percussion", "link"]) this.field(field).checked = false
  }

  read(source, reading) {
    if (!source || !reading || source.station !== reading.station) return this.clear()
    this.panel.hidden = false
    // A reciprocal reading preserves the same author's unfinished score.
    if (this.source?.guard !== source.guard) {
      const choice = source.choice
      this.field("frames").value = choice?.frames ?? ""
      this.field("pulse").value = choice?.pulse ?? ""
      this.field("pattern").value = choice?.pattern ?? ""
    }
    this.source = source
    this.field("source").textContent = "View " + source.chart + " · TURN " + source.turn +
      " · " + (source.term ? "retained TERM " + source.term : "prospective · no acquired TERM") +
      " · station " + source.station + " · " + reading.fold + "° · " +
      (source.elected ? source.hz + " Hz" : "Save a comparison Tone first") +
      " · revision " + source.revision + " · String “" + source.text + "”"
    this.field("save").textContent = source.occupied ? "Replace current score" : "Save score"
    this.field("earlier").disabled = !source.earlier
    this.field("replay").disabled = this.field("clear").disabled = !source.choice
    this.field("preview").disabled = this.field("save").disabled = !source.elected || !source.station
    this.status.textContent = source.choice ? "Saved score " + source.version + " · ready for explicit replay." :
      "No saved score for this source, station and Tone."
  }

  stop(message = "") {
    ++this.serial
    clearTimeout(this.timer)
    this.sound.stopScore()
    if (this.clock?.following === this) this.clock.stop()
    this.plan = null
    this.paused = false
    this.field("pause").textContent = "Pause"
    this.field("pause").disabled = true
    this.field("word").textContent = ""
    this.project?.()
    this.field("clock").textContent = ""
    this.status.textContent = message
  }

  start(plan) {
    if (!this.panel.open || !this.source || document.hidden) return
    this.plan = plan
    this.repeat = this.field("repeat").checked
    this.percussion = this.field("percussion").checked
    this.field("pause").disabled = false
    this.status.textContent = "Presentation only · " + plan.choice.pulse + " ms per pulse · " +
      (this.sound.test.disabled || !plan.level ? "quiet" : "SOUNDING enabled")
    if (this.field("link").checked && this.clock) {
      this.clock.stop()
      this.clock.following = this
      this.clock.ms = plan.choice.pulse
      this.clock.reading.textContent = "Following the signed score. Pause or stop at ON–ON."
    }
    this.origin = performance.now()
    this.last = -1
    this.advance(this.serial)
  }

  toggle() {
    if (!this.plan) return
    if (this.paused) {
      this.paused = false
      this.field("pause").textContent = "Pause"
      this.origin = performance.now() - this.elapsed
      this.advance(this.serial)
    } else {
      ++this.serial
      this.paused = true
      this.field("pause").textContent = "Resume"
      this.elapsed = performance.now() - this.origin
      if (this.clock?.following === this) this.clock.previous = null
      clearTimeout(this.timer)
      this.sound.stopScore()
    }
  }

  advance(serial) {
    if (!this.plan || this.paused || serial !== this.serial) return
    const pulse = this.plan.choice.pulse
    const elapsed = performance.now() - this.origin
    const tick = Math.floor(elapsed / pulse)
    const step = scoreAt(this.plan, tick, this.repeat)
    if (!step) return this.stop("Finished. No material change.")
    if (tick !== this.last) {
      this.last = tick
      const {event, text, stroke, local} = step
      if (this.clock?.following === this)
        this.clock.display.textContent = "Pulse " + (tick + 1) + " · " + stroke + " · ON–ON"
      this.field("word").textContent = text
      this.project?.()
      this.field("clock").textContent = "Operator Clock · pulse " + (tick + 1) + " · " + stroke +
        " · frame " + event.frame + " · marks " + event.marks.join("–") + " · " +
        (local < event.notes ? event.ratio.join("/") + " × 2^" + event.octave +
          " · " + event.hz.toFixed(3) + " Hz" : "rest")
      this.sound.scorePulse(step, this.plan.level, this.percussion, pulse, elapsed - tick * pulse)
    }
    this.timer = setTimeout(() => this.advance(serial), Math.max(1, (tick + 1) * pulse - elapsed))
  }
}

// Local visual reference beside the sole native Pedal. The clock receives
// observations only. A receipt can arrive without this clock ever running.
export class OperatorClock {
  constructor(panel, signal) {
    this.field = key => panel.querySelector("[data-pulse=" + key + "]")
    this.display = this.field("tick")
    this.reading = this.field("reading")
    const stop = () => this.stop()
    panel.addEventListener("input", stop, {signal})
    panel.addEventListener("toggle", () => { if (!panel.open) stop() }, {signal})
    document.addEventListener("visibilitychange", () => { if (document.hidden) stop() }, {signal})
    window.addEventListener("pagehide", stop, {signal})
    signal.addEventListener("abort", stop)
    this.field("stop").addEventListener("click", stop, {signal})
    this.field("start").addEventListener("click", e => {
      if (!e.isTrusted) return
      this.stop()
      const ms = Number(this.field("ms").value)
      const pattern = this.field("pattern").value
      if (!Number.isInteger(ms) || ms < 100 || ms > 4000 || !/^[Xx.]{1,64}$/.test(pattern)) {
        this.reading.textContent = "Elect 100–4000 ms and 1–64 pulses using X, x or ."
        return
      }
      this.ms = ms
      this.pattern = pattern
      this.field("pause").disabled = false
      this.origin = performance.now()
      this.run()
    }, {signal})
    this.field("pause").addEventListener("click", () => {
      if (!this.ms) return
      this.paused = !this.paused
      this.field("pause").textContent = this.paused ? "Resume" : "Pause"
      this.previous = null
      if (this.paused) {
        this.elapsed = performance.now() - this.origin
        clearTimeout(this.timer)
      } else {
        this.origin = performance.now() - this.elapsed
        this.run()
      }
    }, {signal})
  }

  run() {
    if (!this.ms || this.paused) return
    const elapsed = performance.now() - this.origin
    const tick = Math.floor(elapsed / this.ms)
    this.display.textContent = "Pulse " + (tick + 1) + " · " + this.pattern[tick % this.pattern.length]
    this.timer = setTimeout(() => this.run(), Math.max(1, (tick + 1) * this.ms - elapsed))
  }

  observe(before, after) {
    if (!before || before.scope !== after.scope || after.standing?.identity === "return_required") return this.stop()
    const acquired = after.restep?.acquired
    if (!this.ms || this.paused || this.following?.paused || !acquired || acquired.turn !== before.standing?.turn + 1) return
    const now = performance.now()
    const spacing = this.previous == null ? "" :
      " · observed spacing " + ((now - this.previous) / this.ms).toFixed(2) + " pulses"
    this.reading.textContent = "Observed acquired TURN " + acquired.turn + spacing + " · local receipt time only."
    this.previous = now
  }

  stop() {
    clearTimeout(this.timer)
    this.following = null
    this.ms = this.previous = null
    this.paused = false
    this.field("pause").disabled = true
    this.field("pause").textContent = "Pause"
    this.display.textContent = this.reading.textContent = ""
  }
}
