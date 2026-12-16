import {Gain, Meter, Oscillator, getContext, getDestination, now, start} from "tone"

export class AtRestSounding {
  constructor(root, signal, save) {
    this.root = root
    this.save = save
    this.preferences = {level: 25, muted: false}
    this.epoch = 0
    this.voices = new Map()
    const listen = (element, name, action) => element.addEventListener(name, action, {signal})
    const control = name => root.querySelector(`[data-sound="${name}"]`)
    this.enable = control("enable")
    this.test = control("test")
    this.mute = control("mute")
    this.level = root.querySelector("output")
    this.status = root.querySelector("[role='status']")
    listen(this.enable, "click", event => this.resume(event))
    listen(this.test, "click", event => { if (event.isTrusted) this.sound() })
    listen(this.mute, "click", () => this.change({muted: !this.preferences.muted}))
    listen(control("less"), "click", () => this.change({level: Math.max(0, this.preferences.level - 5)}))
    listen(control("more"), "click", () => this.change({level: Math.min(100, this.preferences.level + 5)}))
    this.render()
  }

  async resume(event) {
    if (!event.isTrusted || this.destroyed) return
    const epoch = ++this.epoch
    try {
      // Begin browser authorization in the trusted gesture, before any server work.
      await start()
      if (epoch !== this.epoch) return
      this.unavailable = false
      if (!this.output) {
        this.context = getContext().rawContext
        this.output = new Gain(0).connect(getDestination())
        this.meter = new Meter({smoothing: 0})
        this.output.connect(this.meter)
        this.onState = () => this.render()
        this.context.addEventListener("statechange", this.onState)
      }
      this.apply(this.preferences)
    } catch {
      if (epoch !== this.epoch) return
      this.unavailable = true
      this.render()
    }
  }

  apply(preferences) {
    Object.assign(this.preferences, preferences)
    const {level, muted} = this.preferences
    this.output?.gain.rampTo(muted ? 0 : level * 0.0015, 0.025)
    if (muted || level === 0) {
      this.stopNative()
      this.stopScore()
    }
    this.render()
  }

  change(preferences) {
    this.apply(preferences)
    this.save(preferences)
  }

  render() {
    const running = this.context?.state === "running"
    this.test.disabled = !running || this.preferences.muted || this.preferences.level === 0
    this.enable.textContent = this.context ? "Resume SOUNDING" : "Enable SOUNDING"
    this.enable.disabled = !!running
    this.mute.setAttribute("aria-pressed", String(this.preferences.muted))
    this.level.value = `${this.preferences.level}%`
    this.status.textContent = this.unavailable ? "SOUNDING unavailable" : running
      ? (this.preferences.muted ? "Muted" : "SOUNDING enabled")
      : this.context ? "SOUNDING suspended" : "SOUNDING off"
  }

  sound() {
    if (this.voices.size) return
    this.play(440, 440, .26)
  }

  receiveScope(scope) {
    if (scope === this.selectionScope) return
    if (this.selectionScope != null) this.release()
    this.selectionScope = scope
    this.selectionSequence = 0
  }

  selection(event) {
    if (event.kind !== "Selectioning" || event.sound !== "THUMP/CLUNK" ||
        event.scope !== this.selectionScope || !Number.isSafeInteger(event.sequence) ||
        event.sequence <= this.selectionSequence) return
    this.selectionSequence = event.sequence
    this.play(120, 46, .17)
  }

  native(measurement) {
    this.stopNative()
    const {ratio, hz, level} = measurement
    if (![hz, ratio, level].every(Number.isFinite) || ratio <= 0 || ratio >= 1 ||
        hz < 80 || hz > 880 || hz * ratio < 80 || level < 0 || level > .10)
      return "Comparison unavailable within 80–880 Hz and 0–10%."
    if (this.destroyed || this.test.disabled || !level) return "SOUNDING is off, muted or at zero output."
    const end = hz * ratio
    // The existing master reaches .15 at full gain. The elected level is an absolute cap.
    this.nativeVoice = this.play(hz, end, .27, level / .15)
    return "Sounding " + hz + " → " + end.toFixed(3) + " Hz."
  }

  scorePulse({event, local, stroke}, level, percussion, pulse, late) {
    this.disposeVoice(this.beat)
    if (local === 0 || local >= event.notes) this.disposeVoice(this.note)
    if (this.destroyed || this.test.disabled || !(level > 0 && level <= .10)) return
    // Split the elected absolute cap between both voices under the one master.
    const gain = level / .15
    if (percussion && stroke !== "." && late < pulse - 50) {
      this.beat = this.play(160, 80, .05, gain * (stroke === "X" ? .35 : .16))
    }
    const remaining = event.notes * pulse - late
    if (local === 0 && event.hz >= 80 && event.hz <= 880 && remaining >= 50)
      this.note = this.play(event.hz, event.hz, remaining / 1000, gain * .65)
  }

  stopScore() {
    this.disposeVoice(this.note)
    this.disposeVoice(this.beat)
    this.note = this.beat = null
  }

  stopNative() {
    this.disposeVoice(this.nativeVoice)
    this.nativeVoice = null
  }

  disposeVoice(oscillator) {
    const envelope = this.voices.get(oscillator)
    if (!envelope) return
    this.voices.delete(oscillator)
    oscillator.dispose()
    envelope.dispose()
  }

  play(from, toward, duration, gain = 1) {
    if (this.test.disabled) return
    const envelope = new Gain(0).connect(this.output)
    const oscillator = new Oscillator(from, "sine").connect(envelope)
    const time = now()
    oscillator.frequency.setValueAtTime(from, time)
    oscillator.frequency.exponentialRampToValueAtTime(toward, time + duration)
    envelope.gain.setValueAtTime(0, time)
    envelope.gain.linearRampToValueAtTime(gain, time + 0.02)
    envelope.gain.linearRampToValueAtTime(0, time + duration - 0.02)
    oscillator.onstop = () => {
      if (!this.voices.delete(oscillator)) return
      oscillator.dispose()
      envelope.dispose()
    }
    this.voices.set(oscillator, envelope)
    oscillator.start(time).stop(time + duration)
    return oscillator
  }

  destroy() {
    this.destroyed = true
    this.release()
  }

  release() {
    ++this.epoch
    this.stopScore()
    this.nativeVoice = null
    this.context?.removeEventListener("statechange", this.onState)
    const voices = [...this.voices]
    this.voices.clear()
    for (const [oscillator, envelope] of voices) {
      oscillator.dispose()
      envelope.dispose()
    }
    this.meter?.dispose()
    this.output?.dispose()
    this.context = this.output = this.meter = this.onState = null
    this.render()
  }
}
