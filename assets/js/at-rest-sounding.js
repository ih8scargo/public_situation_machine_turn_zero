import {Gain, Meter, Oscillator, getContext, getDestination, now, start} from "tone"

export class AtRestSounding {
  constructor(root, signal, save) {
    this.root = root
    this.save = save
    this.preferences = {level: 25, muted: false}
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
    if (!event.isTrusted) return
    try {
      // Begin browser authorization in the trusted gesture, before any server work.
      await start()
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
      this.unavailable = true
      this.render()
    }
  }

  apply(preferences) {
    Object.assign(this.preferences, preferences)
    const {level, muted} = this.preferences
    this.output?.gain.rampTo(muted ? 0 : level * 0.0015, 0.025)
    if (muted || level === 0) this.stopNative()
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
    if (this.test.disabled) return "SOUNDING is off, muted or at zero output."
    const ratio = measurement.ratio
    if (!Number.isFinite(ratio) || ratio <= 0 || ratio > 1) return "The native length ratio refuses."
    this.stopNative()
    const base = Math.min(880, Math.max(80 / ratio, 440))
    if (base * ratio < 80) return "The ratio falls outside the appointed 80–880 Hz range."
    // The existing master tops out at .15. The native preview remains at .10 or lower.
    this.nativeVoice = this.play(base, base * ratio, .27, 2 / 3)
    return "Sounding " + base.toFixed(1) + " → " + (base * ratio).toFixed(1) + " Hz."
  }

  stopNative() {
    const oscillator = this.nativeVoice
    this.nativeVoice = null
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
    this.context?.removeEventListener("statechange", this.onState)
    const voices = [...this.voices]
    this.voices.clear()
    for (const [oscillator, envelope] of voices) {
      oscillator.dispose()
      envelope.dispose()
    }
    this.meter?.dispose()
    this.output?.dispose()
  }
}
