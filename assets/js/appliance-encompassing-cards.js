const repo = "https://github.com/ih8scargo/public_situation_machine_turn_zero"
const sourceURL = ({path, revision}) => `${repo}/blob/${revision}/${path}`
const point = values => `[${values.map(value => Number(value.toFixed(6))).join(", ")}]`
const pressTime = 550
const pressTravel = 9

export class EncompassingCards {
  constructor(root, read, {chart, selected, changed, scroll, signal}) {
    this.root = root
    this.read = read
    this.chart = chart
    this.selected = selected
    this.changed = changed
    this.scroll = scroll
    this.cards = JSON.parse(root.dataset.ninthCourse)
    this.token = 0
    this.item = name => root.querySelector(`#ninth-course-${name}`)
    const on = (name, event, callback) => this.item(name).addEventListener(event, callback, {signal})
    on("open", "pointerdown", () => { this.focusBeforeOpen = document.activeElement })
    on("open", "click", () => this.entry ? this.close() : this.open())
    on("back", "click", () => this.elect({ordinal: this.state.ordinal - 1}))
    on("next", "click", () => this.elect({ordinal: this.state.ordinal + 1}))
    on("mode", "click", () => this.elect({mode: this.state.mode === "thing" ? "pretending" : "thing"}))
    on("reciprocal", "click", () => this.elect({chart: this.state.chart === "A" ? "B" : "A"}))
    on("under", "click", () => this.underside())
    on("return", "click", () => this.close())
    on("thing", "click", event => {
      if (event.detail !== 0 && (this.suppressClick || performance.now() < (this.suppressUntil ?? 0))) return
      this.elect({}, false)
    })
    on("thing", "pointerdown", event => this.beginPress(event))
    on("thing", "pointermove", event => {
      const press = this.press
      if (press?.id === event.pointerId &&
        Math.hypot(event.clientX - press.x, event.clientY - press.y) > pressTravel) {
        this.suppressClick = true
        this.cancelPress()
      }
    })
    on("thing", "pointercancel", () => { this.suppressClick = true })
    for (const event of ["pointerup", "pointercancel", "lostpointercapture"]) {
      on("thing", event, () => this.cancelPress())
    }
    on("thing", "contextmenu", event => { if (this.press) event.preventDefault() })
    root.addEventListener("keydown", event => {
      if (event.key === "Escape" && this.entry) {
        event.preventDefault()
        event.stopPropagation()
        this.close()
      }
    }, {signal, capture: true})
    signal.addEventListener("abort", () => this.cancelPress(), {once: true})
  }

  open() {
    const focus = this.focusBeforeOpen || document.activeElement
    this.focusBeforeOpen = null
    this.entry = {focus, top: this.scroll.scrollTop, left: this.scroll.scrollLeft}
    const ordinal = Number(this.selected())
    this.state = {ordinal: this.cards[ordinal] ? ordinal : 0, chart: this.chart(), mode: this.root.dataset.startMode}
    this.item("sign").hidden = false
    this.item("open").setAttribute("aria-expanded", "true")
    this.elect()
    this.item("thing").focus()
  }

  close() {
    this.invalidate()
    this.item("sign").hidden = true
    this.item("open").setAttribute("aria-expanded", "false")
    this.item("source").open = false
    this.clearReading()
    const {focus, top, left} = this.entry
    this.entry = null
    this.state = null
    if (focus?.isConnected && focus !== document.body) focus.focus({preventScroll: true})
    else this.item("open").focus({preventScroll: true})
    this.scroll.scrollTop = top
    this.scroll.scrollLeft = left
  }

  beginPress(event) {
    if (!event.isPrimary || event.button !== 0) return
    this.cancelPress()
    this.suppressClick = false
    this.suppressUntil = 0
    this.press = {id: event.pointerId, x: event.clientX, y: event.clientY, timer: setTimeout(() => {
      this.suppressClick = true
      this.suppressUntil = performance.now() + 1000
      this.underside(true)
    }, pressTime)}
    event.currentTarget.setPointerCapture(event.pointerId)
  }

  cancelPress() {
    if (this.press) clearTimeout(this.press.timer)
    this.press = null
  }

  invalidate() {
    this.cancelPress()
    this.token++
  }

  disconnected() {
    if (!this.entry) return
    this.invalidate()
    this.item("status").textContent = "Connection interrupted. Elect the Thing when it returns."
  }

  clearReading() {
    this.reading = null
    delete this.root.dataset.reading
    this.item("reading").hidden = true
    this.setUnderside(false)
    this.changed()
  }

  underside(force = false) {
    const open = force || this.item("story").hidden
    if (!this.reading) this.elect({}, open)
    else this.setUnderside(open)
  }

  setUnderside(open) {
    this.item("story").hidden = !open
    this.item("under").setAttribute("aria-expanded", String(open))
    if (open) this.item("story").focus({preventScroll: true})
  }

  elect(change = {}, underside = false) {
    if (!this.entry) return
    const state = {...this.state, ...change}
    const card = this.cards[state.ordinal]
    if (!card) return
    this.state = state
    this.clearReading()
    this.item("thing").textContent = card.title
    this.item("thing").setAttribute("aria-label", `Regard ${card.title}. Hold for the UNDERSIDE.`)
    this.item("back").disabled = state.ordinal === 0
    this.item("next").disabled = state.ordinal === this.cards.length - 1
    this.item("mode").textContent = state.mode === "thing" ? "Read its PRETENDING Card" : "Read the native Thing"
    this.item("reciprocal").textContent = state.chart === "A" ? "Regard OVER ACROSS · B" : "Regard FROM HERE · A"
    const context = JSON.parse(this.root.closest("main").dataset.encompassingContext || "null")
    if (!context) return
    const token = ++this.token
    this.item("status").textContent = "Reading the native source…"
    this.read({...context, ...state, source: card.charts[state.chart], elected: true}, reply => {
      if (token !== this.token) return
      this.item("status").textContent = reply.reading ?
        (state.mode === "pretending" ? "PRETENDING FOR PRETENDING" : "Native Thing · UP UPON NINTH") :
        `Source election refused · ${reply.refusal}`
      if (reply.reading) {
        this.show(reply.reading)
        this.setUnderside(underside)
      }
    })
  }

  show(reading) {
    this.reading = reading
    this.root.dataset.reading = JSON.stringify(reading)
    this.item("reading").hidden = false
    this.item("office").textContent = reading.office
    this.item("standing").textContent = reading.standing
    this.item("inscription").textContent = reading.story.inscription
    this.item("passage").textContent = reading.story.passage
    this.item("cob").textContent = reading.cob
    this.item("identities").textContent = `Thing ${reading.thing} · Card ${reading.card} · ${reading.height_station} · Native return ${reading.native_return_to}`
    const {from, toward, tangent} = reading.direction
    this.item("direction").textContent = `${reading.chart} · ${point(from)} → ${point(toward)} · tangent ${point(tangent)}`
    this.item("observations").replaceChildren(...reading.observations.map(({label, source, points, limit}) => {
      const row = document.createElement("li")
      row.textContent = [label, points.map(point).join(" → "), limit, source].filter(Boolean).join(" · ")
      return row
    }))
    const bow = this.item("bow")
    bow.hidden = !reading.bow
    bow.textContent = reading.bow ?
      `${reading.bow.points.length} Bow samples · developed ${reading.bow.developed.toFixed(9)} · chord ${reading.bow.chord.toFixed(9)} · remainder ${reading.bow.remainder.toFixed(9)} · ${reading.bow.source}` : ""
    this.item("rail-link").href = sourceURL(reading.rail_source)
    this.item("story-link").href = sourceURL(reading.story_source)
    this.item("correction-link").href = sourceURL(reading.correction)
    this.changed()
  }
}
