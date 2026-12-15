const repo = "https://github.com/ih8scargo/public_situation_machine_turn_zero"
const sourceURL = ({path, revision}) => `${repo}/blob/${revision}/${path}`
const point = values => `[${values.map(value => Number(value.toFixed(6))).join(", ")}]`
const extent = value => value.toFixed(9)
const ordinals = ["ZERO", "ONE", "TWO", "THREE", "FOUR", "FIVE", "SIX", "SEVENTH", "EIGHT", "NINTH"]
const measures = ["spatial", "projected", "developed"]
const pressTime = 550
const pressTravel = 9

export class EncompassingCards {
  constructor(root, read, {chart, selected, changed, view, scroll, signal}) {
    this.root = root
    this.read = read
    this.chart = chart
    this.selected = selected
    this.changed = changed
    this.view = view
    this.scroll = scroll
    this.cards = JSON.parse(root.dataset.ninthCourse)
    this.token = 0
    this.comparisons = new Map()
    this.item = name => root.querySelector(`#ninth-course-${name}`)
    const on = (name, event, callback) => this.item(name).addEventListener(event, callback, {signal})
    this.item("card").replaceChildren(...this.cards.map(card =>
      new Option(`${ordinals[card.ordinal]} · ${card.title}`, card.ordinal)))
    on("card", "change", () => this.elect({ordinal: Number(this.item("card").value)}))
    for (const name of measures) on(name, "click", () => this.measure(name))
    on("inquiry", "toggle", () => {
      if (this.reading?.bow) this.measure(this.electedMeasure)
    })
    if (view) {
      this.item("center").hidden = false
      on("center", "click", () => this.view.center(this.reading.measuring.native.perimeter))
    }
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
    this.entry = {focus, top: this.scroll.scrollTop, left: this.scroll.scrollLeft, view: this.view?.capture()}
    const ordinal = Number(this.selected())
    this.state = {ordinal: this.cards[ordinal] ? ordinal : 0, chart: this.chart(), mode: this.root.dataset.startMode}
    this.electedMeasure = "developed"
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
    this.item("inquiry").open = false
    this.clearReading()
    const {focus, top, left, view} = this.entry
    if (view) this.view.restore(view)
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
    this.comparisons.clear()
    this.comparisonScope = null
    if (!this.entry) return
    this.invalidate()
    this.clearReading()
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
    if (state.ordinal !== this.state.ordinal) this.item("inquiry").open = false
    this.state = state
    this.clearReading()
    this.item("thing").textContent = card.title
    this.item("card").value = String(state.ordinal)
    this.item("thing").setAttribute("aria-label", `Regard ${card.title}. Hold for the UNDERSIDE.`)
    this.item("back").disabled = state.ordinal === 0
    this.item("next").disabled = state.ordinal === this.cards.length - 1
    this.item("mode").textContent = state.mode === "thing" ? "Read its PRETENDING Card" : "Read the native Thing"
    this.item("reciprocal").textContent = state.chart === "A" ? "Regard OVER ACROSS · B" : "Regard FROM HERE · A"
    const context = JSON.parse(this.root.closest("main").dataset.encompassingContext || "null")
    if (!context) return
    const scope = JSON.stringify(context)
    if (scope !== this.comparisonScope) {
      this.comparisonScope = scope
      this.comparisons.clear()
    }
    const token = ++this.token
    const signed = {...context, ...state, source: card.charts[state.chart], elected: true}
    this.item("status").textContent = "Reading the native source…"
    const receive = (reply, retry) => {
      if (token !== this.token) return
      const current = this.root.closest("main").dataset.encompassingContext
      if (JSON.stringify(JSON.parse(current || "null")) !== scope) {
        this.item("status").textContent = "The signed context changed. Elect the current Thing."
        return
      }
      const reading = reply.reading
      if (!reading) {
        this.item("status").textContent = `Source election refused · ${reply.refusal}`
        return
      }
      const measure = reading.measuring
      if (measure.comparison) this.comparisons.set(reading.chart, measure.comparison)
      else if (measure.comparison_ref === reading.chart && this.comparisons.has(reading.chart)) {
        measure.comparison = this.comparisons.get(reading.chart)
        delete measure.comparison_ref
      } else if (retry) {
        this.read(signed, response => receive(response, false))
        return
      } else {
        this.item("status").textContent = "The signed chart comparison is unavailable. Elect the Thing again."
        return
      }
      this.item("status").textContent =
        state.mode === "pretending" ? "PRETENDING FOR PRETENDING" : "Native Thing · " + reading.title
      this.show(reading)
      this.setUnderside(underside)
    }
    const request = this.comparisons.has(state.chart) ? {...signed, comparison_chart: state.chart} : signed
    this.read(request, reply => receive(reply, true))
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
    this.item("direction").textContent = `ALONG THROUGH · View ${reading.chart} · ${point(from)} → ${point(toward)} · tangent ${point(tangent)}`
    this.item("observations").replaceChildren(...reading.observations.map(({label, source, points, limit}) => {
      const row = document.createElement("li")
      row.textContent = [label, points.map(point).join(" → "), limit, source].filter(Boolean).join(" · ")
      return row
    }))
    const bow = this.item("bow")
    this.item("inquiry").hidden = !reading.bow
    this.item("inquiry").open &&= Boolean(reading.bow)
    bow.hidden = !reading.bow
    bow.textContent = reading.bow ?
      `View ${reading.chart} · ${reading.bow.points.length} ordered Bow samples · ${point(reading.bow.points[0])} → ${point(reading.bow.points.at(-1))} · developed ${extent(reading.bow.developed)} · spatial chord ${extent(reading.bow.chord)} · comparative remainder ${extent(reading.bow.remainder)} source extents · ${reading.bow.source} @ ${reading.bow.revision}` : ""
    this.item("rail-link").href = sourceURL(reading.rail_source)
    this.item("story-link").href = sourceURL(reading.story_source)
    this.item("correction-link").href = sourceURL(reading.correction)
    const {comparison, native} = reading.measuring
    this.item("extent").textContent = `${native.perimeter.length} filed perimeter points · ${reading.measuring.samples} ordered Bearing samples. Card Regarding carries no reserved or fashioned extent.`
    const {plan, out, rail, world_edge: edge, relative_to_ten: relative} = comparison
    this.item("comparisons").replaceChildren(...[
      `World EIGHT X/Z diagonal · ${extent(plan.extent)} spatial extents · ${point(plan.from)} → ${point(plan.toward)} · ${plan.source}.`,
      `Signed OUT comparison · ${extent(out.extent)} directional extents · vector ${point(out.vector)} · ${out.source}.`,
      `Archived Rail remainder · ${extent(rail.developed)} developed extents along ordered samples · ${rail.interval.join(" → ")} · ${point(rail.from)} → ${point(rail.toward)} · ${rail.source}.`,
      `World +X edge · ${extent(edge.extent)} spatial extents · ${point(edge.from)} → ${point(edge.toward)} · ${edge.source}. Rail endpoint chord ${extent(rail.spatial_chord)}, projected chord ${extent(rail.projected_chord)}. Scalar difference ${extent(edge.difference_from_rail_chord)} · bodily attachment refused.`,
      `Relative to TEN · plan ${extent(relative.plan)} · Rail ${extent(relative.rail)} · comparative difference ${extent(relative.difference)}. These comparisons leave the material partition open.`
    ].map(text => {
      const row = document.createElement("li")
      row.textContent = text
      return row
    }))
    this.measure(this.electedMeasure)
  }

  measure(name) {
    if (!this.reading) return
    this.electedMeasure = name
    for (const measure of measures) this.item(measure).setAttribute("aria-pressed", String(measure === name))
    const {measuring, direction, chart, rail_source: source} = this.reading
    const [from, toward] = name === "projected" ? measuring.plan : [direction.from, direction.toward]
    const kind = {spatial: "Spatial chord", projected: `Plan projection · ${measuring.plane}`,
      developed: `Sampled polyline · ${measuring.samples} ordered points`}[name]
    this.item("measurement").textContent =
      `${kind} · ${extent(measuring[name])} ${measuring.unit} · View ${chart} · ${point(from)} → ${point(toward)} · ${source.path} · ${source.entry}.`
    this.changed(this.reading, this.item("inquiry").open ? "bow" : name)
  }
}
