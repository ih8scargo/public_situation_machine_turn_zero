import {foldedSquareCanvasPoint, showAcquiredRoad, showFileMark, showFileSurfacing, showLine, showRoadPosition, showSourceSection, showWinding} from "./continuity-production.js"
import {showConjoint, showStation} from "./conjoint-regard.js"
import {regard} from "./reciprocal-bearings.js"
import {showAgar} from "./at-rest-agar.js"

const repo = "https://github.com/ih8scargo/public_situation_machine_turn_zero"
const sourceURL = ({path, revision}) => `${repo}/blob/${revision}/${path}`
const point = values => `[${values.map(value => Number(value.toFixed(6))).join(", ")}]`
const extent = value => value.toFixed(9)
const ordinals = ["ZERO", "ONE", "TWO", "THREE", "FOUR", "FIVE", "SIX", "SEVENTH", "EIGHT", "NINTH"]
const measures = ["spatial", "projected", "developed"]
const localControls = {
  "rail": ["#at-rest-choice-rail", "Find the Groundward Rail"],
  "seat": ["#at-rest-choice-seat", "Find the Seat and Stanchion"],
  "projectioning-cross": ["#at-rest-bar-appointment", "Find the Door Cross controls"],
  "working-seam": ["#at-rest-choice-working-seam", "Find the finite S-E-A-M"],
  "here-square": ["#at-rest-choice-here", "Find the HERE Square"],
  "purchase-surface-five": ["#ninth-course-bilateral-five", "Find the two FIVE approaches"],
  "six": ["#at-rest-choice-six", "Find the registered SIX"],
  "particular-deformationing": ["#ninth-course-signed-winding", "Find the winding Return"],
  "bow-string": ["#ninth-course-cage-face", "Find the signed Cage face"],
  "ninth-perch": ["#at-rest-choice-ninth-perch", "Find the NINTH Perch"]
}
const pressTime = 550
const pressTravel = 9

export class EncompassingCards {
  constructor(root, read, {chart, selected, changed, view, scroll, signal, openAgar}) {
    this.root = root
    this.read = read
    this.chart = chart
    this.selected = selected
    this.changed = changed
    this.view = view
    this.scroll = scroll
    this.cards = JSON.parse(root.dataset.ninthCourse)
    this.reference = JSON.parse(root.dataset.cardReference)
    this.token = 0
    this.comparisons = new Map()
    this.item = name => root.querySelector(`#ninth-course-${name}`)
    const on = (name, event, callback) => this.item(name).addEventListener(event, callback, {signal})
    on("agar-file", "click", event => openAgar?.(event.currentTarget, this.reading?.standing_geometry?.agar))
    for (const name of ["square-from", "square-toward"]) {
      on(name, "change", () => this.showSquareRelation(this.reading?.square_office_binding))
    }
    on("square-reverse", "click", () => {
      const from = this.item("square-from")
      const toward = this.item("square-toward")
      const previousFrom = from.value
      from.value = toward.value
      toward.value = previousFrom
      this.showSquareRelation(this.reading?.square_office_binding)
    })
    for (const name of ["head-step", "head-view"]) {
      on(name, "change", () => this.showHeadTail(this.reading?.held_door?.head_tail))
    }
    on("head-tail", "toggle", () => {
      if (this.item("head-tail").open) this.showHeadTail(this.reading?.held_door?.head_tail)
    })
    root.ownerDocument.defaultView.addEventListener("resize", () => {
      const comparison = this.item("head-tail")
      if (comparison.open && !comparison.hidden && comparison.getClientRects().length > 0) {
        this.showHeadTail(this.reading?.held_door?.head_tail)
      }
    }, {signal})
    this.item("card").replaceChildren(...this.cards.map(card =>
      new Option(`${ordinals[card.ordinal]} · ${card.title}`, card.ordinal)))
    for (const line of ["actual","pretend"]) on(line, "click", () => {
      this.bearing = line
      this.elect({}, false, line)
    })
    on("station","input", () => {
      if (this.reading?.bearings) regard(this.item, this.reading, Number(this.item("station").value))
    })
    this.item("door").replaceChildren(...this.reference.doors.map(d=>new Option(d.id,d.index)))
    const compare = (focus, extent = "") => {
      const {id,index,source} = this.reference.doors[Number(this.item("door").value)]
      this.conjoint = {door:id, index, source, extent}
      this.elect({}, false, focus)
    }
    on("door","change",()=>compare("door"))
    on("compare","click",()=>compare("compare"))
    on("gauge","click",()=>compare("gauge",this.item("wedge-extent").value))
    on("halfway","click",()=>{
      const gauge=this.reading?.conjoint?.current?.gauge
      if (gauge) compare("halfway",String(gauge.available/2))
    })
    on("ungauge","click",()=>compare("ungauge"))
    on("release","click",()=>{
      this.resetConjoint()
      this.elect({},false,"compare")
    })
    on("follow", "click", () => {
      this.follow = true
      this.item("section-kind").value = "bellows"
      this.item("section-index").value = "0"
      this.elect({}, false, "follow")
    })
    on("unfollow", "click", () => {
      this.follow = false
      this.roadNav = null
      this.item("winding").value = "0"
      this.elect({}, false, "follow")
    })
    on("line", "toggle", () => {
      if (this.item("line").open) return
      this.roadNav = null
      if (this.follow) {
        this.follow = false
        this.elect()
      }
    })
    on("road-position", "input", () => this.moveRoad(Number(this.item("road-position").value)))
    on("section-kind", "change", () => {
      this.item("section-index").value = "0"
      showSourceSection(this.item, this.reading?.line?.sections)
    })
    on("section-index", "input", () => showSourceSection(this.item, this.reading?.line?.sections))
    on("file-mark", "input", () => {
      const surface = this.reading?.line?.source_line?.surfacing
      const address = Number(this.item("file-mark").value)
      if (!this.roadNav || !this.follow || !this.item("line").open || !Number.isInteger(address) ||
          !surface?.marks[address - 1]) return
      this.roadNav.mark = address
      showFileMark(this.item, surface, address)
    })
    on("road-push", "click", () => this.moveRoad(this.roadNav?.index + 1))
    on("road-pull", "click", () => this.moveRoad(this.roadNav?.index - 1))
    on("road-zero", "click", () => this.moveRoad(0))
    on("winding", "input", () => showWinding(this.item, this.reading?.line))
    on("zero", "click", () => {
      this.item("winding").value = "8"
      showWinding(this.item, this.reading?.line)
    })
    on("helical","input",()=>{
      if (this.reading?.conjoint) showStation(this.item,this.reading.conjoint)
    })
    on("card", "change", () => this.elect({ordinal: Number(this.item("card").value), travel: "direct"}))
    on("stanchion", "toggle", () => {
      const panel = this.item("stanchion")
      if (this.entry && panel.open && !panel.hidden) this.elect()
    })
    on("stanchion-letter", "change", () => this.elect())
    on("local-reading", "click", () => this.focusLocalReading())
    for (const key of ["bilateral-side", "bilateral-target"])
      on(key, "change", () => this.showBilateral(this.reading?.door_bilateral))
    for (const key of ["cage-cell", "cage-normal"]) on(key, "input", () => {
      this.cageRequest = null
      this.showCage(this.reading?.cage_addressing, null)
    })
    on("cage-read", "click", () => this.electCage("selected"))
    on("cage-opposite", "click", () => this.electCage("reciprocal"))
    on("winding-start", "click", () => this.electWinding(0))
    on("winding-dial", "change", () => {
      const value = this.item("winding-dial").value
      if (value !== "") this.electWinding(Number(value))
    })
    on("winding-back", "click", () =>
      this.electWinding(this.reading?.winding_addressing?.signed?.adjacent.prior?.toward))
    on("winding-next", "click", () =>
      this.electWinding(this.reading?.winding_addressing?.signed?.adjacent.next?.toward))
    for (const name of ["prepared-station", "hip-pitch"])
      on(name, "change", () => this.showStations(this.reading?.prepared_stations))
    for (const name of measures) on(name, "click", () => { this.restoreApproach(); this.measure(name) })
    for (const name of ["datum", "fifth", "inquiry"]) on(name, "toggle", () => this.regardReference(name))
    if (view) {
      this.item("approach").hidden = false
      this.item("square").replaceChildren(...this.reference.charts.A.standings.map(row =>
        new Option(row.name, row.id)))
      on("move", "change", () => this.restoreApproach())
      on("square", "change", () => this.restoreApproach())
      on("approach", "toggle", () => { if (!this.item("approach").open) this.restoreApproach() })
      for (const action of ["from", "through", "toward", "material", "reference", "motor", "restore"])
        on(action, "click", () => this.approach(action))
      this.item("center").hidden = false
      on("center", "click", () => { this.restoreApproach(); this.view.center(this.reading.measuring.native.perimeter) })
    }
    on("open", "click", event => this.entry ? this.close() : this.open(event.currentTarget))
    on("back", "click", () => this.elect({ordinal: this.state.ordinal - 1, travel: "down"}))
    on("next", "click", () => this.elect({ordinal: this.state.ordinal + 1, travel: "up"}))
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
    // A read can be superseded while the Card is already on screen.
    // Keep Return available, but retire its old motion and material data.
    const main = root.closest("main")
    const revisions = new MutationObserver(() => {
      if (!this.entry || !this.reading) return
      const signed = JSON.parse(main.dataset.encompassingContext || "null")
      const current = JSON.stringify(signed)
      if (current === this.comparisonScope) return
      const prior = JSON.parse(this.comparisonScope ?? "null")
      const sameReceiver = signed && prior && ["owner_scope", "scope", "geometry_revision",
        "receiver_revision", "turn", "draft_digest", "draft_order"].every(name =>
        JSON.stringify(signed[name]) === JSON.stringify(prior[name]))
      if (sameReceiver && this.reading.door_bilateral?.held) {
        this.elect()
        return
      }
      this.priorCorrection = null
      this.roadNav = null
      this.invalidate()
      this.resetConjoint()
      this.clearReading()
      this.item("status").textContent = "Standing changed. Elect the current Card again."
    })
    revisions.observe(main, {attributes: true, attributeFilter: ["data-encompassing-context"]})
    signal.addEventListener("abort", () => {
      revisions.disconnect()
      this.cancelPress()
    }, {once: true})
  }

  open(opener) {
    this.entry = {opener, top: this.scroll.scrollTop, left: this.scroll.scrollLeft, view: this.view?.capture()}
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
    this.resetConjoint()
    this.item("sign").hidden = true
    this.item("open").setAttribute("aria-expanded", "false")
    this.item("approach").open = false
    this.follow = false
    this.roadNav = null
    this.item("line").open = false
    this.item("winding").value = "0"
    this.item("bearings").open = false
    this.item("conjoint").open = false
    for (const section of ["standing-geometry", "groundward-geometry", "historical-body", "seat-contact", "closing-register", "rooming-witness", "agar"])
      this.item(section).open = false
    this.item("stanchion").open = false
    this.item("stanchion-letter").replaceChildren()
    this.bearing = null
    this.item("source").open = false
    this.item("shared-seat").open = false
    this.item("operative-seam").open = false
    this.item("operative-seam").open = false
    for (const name of ["datum", "fifth", "inquiry"]) this.item(name).open = false
    this.referenceElection = null
    this.cageRequest = null
    this.windingStation = null
    this.priorCorrection = null
    this.correctionChange = null
    this.clearReading()
    const {opener, top, left, view} = this.entry
    if (view) this.view.restore(view)
    this.entry = null
    this.state = null
    const control = opener.isConnected ? opener : this.item("open")
    control.focus({preventScroll: true})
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
    this.resetConjoint()
    this.clearReading()
    this.item("status").textContent = "Connection interrupted. Elect the Thing when it returns."
  }

  restoreApproach() {
    if (!this.view) return
    if (this.beforeApproach) {
      this.view.restore(this.beforeApproach)
      this.beforeApproach = null
      if (this.reading) this.measure(this.electedMeasure)
    }
    this.phase = null
    this.item("approach-status").textContent = ""
  }

  approach(action) {
    const read = this.reading
    if (!read || !this.entry) return
    if (action === "restore") return this.restoreApproach()
    const scope = JSON.parse(this.root.closest("main").dataset.encompassingContext || "null")
    const status = this.item("approach-status")
    if (JSON.stringify(scope) !== this.comparisonScope) {
      this.restoreApproach()
      status.textContent = "Standing changed. Elect the current Card again."
      return
    }
    const {standings, reference, orientation} = this.reference.charts[read.chart]
    const row = standings.find(s => s.id === this.item("square").value)
    if (!row) return
    const {receiver, chart} = read
    const previous = {through: "from", toward: "through"}
    if (previous[action] && previous[action] !== this.phase) {
      status.textContent = "Begin FROM, then THROUGH, then TOWARD. The current view stands."
      return
    }
    if (action === "material" && (!receiver || receiver.chart !== chart ||
        (chart === "B" && receiver.phase !== "acquired") || this.phase !== "through")) {
      status.textContent = "Regard THROUGH first. A requires a prepared or acquired section. B requires its receipt."
      return
    }
    if (this.phase === "motor" || action === "motor") this.restoreApproach()
    this.beforeApproach ??= this.view.capture()
    const label = chart === "A" ? "A · FIVE–SIX–NINE UP THROUGH TENTH" : "B · SIX–FIVE–NINE OUT FROM TENTH"
    const identity = label + " · " + read.card + " · " + row.name + " · TURN " + scope.turn
    if (action === "motor") {
      const move = read.motor.moves[this.item("move").selectedIndex]
      if (!move) return this.restoreApproach()
      this.view.motor(read, move)
      this.view.center(move.focus ? [move.focus] : move.paths.flat())
      status.textContent = label + " · " + read.card + " · TURN " + scope.turn + " · " + read.motor.bearing + " · " + move.label +
        " · first point " + point(move.signed) + ". From rest. Card and material retained."
    } else if (action === "reference") {
      this.measure(this.electedMeasure)
      this.view.center([reference.wedgingCenter])
      status.textContent = identity + " · WEDGING " + point(reference.wedgingChart) + ". Card and material retained."
    } else {
      const result = this.view.regard(row, action, receiver, read)
      status.textContent = identity + " · " + row.source + " · " + row.diagonal.toFixed(6) +
        "° · " + action.toUpperCase() + " · " + point(row.signed[2]) + ". " + result +
        " Near transverse " + orientation.over_across.degrees + "° · " + point(orientation.over_across.bearing) +
        ". Separate terminal roll " + orientation.roll.degrees + "°. No mounted Cloth transfer or RE-STEP."
    }
    this.phase = action
  }

  resetConjoint() {
    this.conjoint = null
    this.item("wedge-extent").value = ""
    this.item("helical").value = "0"
    this.item("door").selectedIndex = 0
  }

  clearReading() {
    this.restoreApproach()
    this.reading = null
    this.showSquareRelation(null)
    delete this.root.dataset.reading
    this.item("renewal").hidden = true
    this.item("unfollow").hidden = true
    this.item("acquired").hidden = true
    this.item("file-surfacing").hidden = true
    this.item("source-sections").hidden = true
    this.item("human-stop").hidden = true
    this.item("seated").hidden = true
    for (const name of ["seated-offsets", "seated-center", "interim", "succession", "file-text", "file-detail", "crossing", "collar", "section-reading"])
      this.item(name).replaceChildren()
    for (const name of ["route","confirmation","recurrence","footings"]) this.item(name).replaceChildren()
    this.item("comparison").hidden = true
    this.item("wedge-extent").value = ""
    for (const key of ["field","opening","cloth","region","accounts","step","variance"]) this.item(key).replaceChildren()
    for (const name of ["plate","bearing","sample","limits"]) this.item(name).replaceChildren()
    for (const line of ["actual","pretend"]) this.item(line).setAttribute("aria-pressed","false")
    this.item("stations").hidden = true
    this.item("reading").hidden = true
    this.showHeldDoor(null)
    this.showDoorReceived(null)
    for (const name of ["shared-approval", "shared-turn", "shared-support", "shared-standing", "shared-course", "operative-roots"]) {
      this.item(name).replaceChildren()
    }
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

  elect(change = {}, underside = false, focusLine = null) {
    if (!this.entry) return
    const state = {...this.state, ...change}
    const station = this.reading?.bearings ? Number(this.item("station").value) : null
    if (!this.item("bearings").open) this.bearing = null
    const card = this.cards[state.ordinal]
    if (!card) return
    if (!this.item("conjoint").open || state.ordinal !== 9) this.resetConjoint()
    if (state.ordinal !== this.state.ordinal) {
      this.item("conjoint").open = false
      this.cageRequest = null
      this.windingStation = null
      for (const name of ["bilateral-five", "cage-face", "signed-winding", "prepared-stations"]) this.item(name).open = false
      for (const name of ["fifth", "inquiry"]) this.item(name).open = false
      if (this.referenceElection !== "datum") this.referenceElection = null
    }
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
      this.roadNav = null
    }
    const token = ++this.token
    const {ordinal, chart, mode} = state
    const signed = {...context, ordinal, chart, mode, source: card.charts[chart], elected: true}
    if (this.item("stanchion").open && [5, 8, 9].includes(ordinal)) {
      signed.stanchion = true
      signed.stanchion_letter = this.item("stanchion-letter").value || null
      this.item("stanchion-standing").textContent = "Reading the signed Horse Stanchion…"
      this.item("stanchion-detent").replaceChildren()
      this.item("stanchion-comparisons").replaceChildren()
    }
    if (this.cageRequest) signed.cage = this.cageRequest
    if (Number.isInteger(this.windingStation)) signed.winding = this.windingStation
    if (!this.item("line").open) this.follow = false
    if (this.follow) signed.line = {from:signed.source, return:card.charts[state.chart === "A" ? "B" : "A"]}
    if (this.conjoint) signed.conjoint = this.conjoint
    if (this.bearing) signed.bearings = {line:this.bearing, from:"computatorium/0/0", table:"table",
      via:"projectioning-crossing", toward:"RE-STEP-Wall-FOUR"}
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
      if (reading.line) {
        showLine(this.item, reading.line)
        this.item("human-stop").hidden = false
        this.readRoad(reading.line)
      }
      if (reading.bearings) {
        regard(this.item, reading, station ?? reading.bearings.gallery.length-1)
        this.item(reading.bearings.line).setAttribute("aria-pressed","true")
      }
      this.item("conjoint").hidden = reading.ordinal !== 9
      if (reading.conjoint) showConjoint(this.item,reading)
      if (focusLine) this.item(focusLine).focus()
      this.setUnderside(underside)
    }
    const request = this.comparisons.has(state.chart) ? {...signed, comparison_chart: state.chart} : signed
    this.read(request, reply => receive(reply, true))
  }

  readRoad(line) {
    const source = line.source_line
    if (!source?.course) {
      this.roadNav = null
      return
    }
    const key = JSON.stringify(source.exact_return)
    if (this.roadNav?.key !== key) this.roadNav = {key, index: 0, mark: 1}
    showAcquiredRoad(this.item, line)
    showFileSurfacing(this.item, source.surfacing, this.roadNav.mark)
    showRoadPosition(this.item, source.course, this.roadNav.index, 0)
  }

  moveRoad(index) {
    const course = this.reading?.line?.source_line?.course
    if (!course || !this.roadNav || !this.follow || !this.item("line").open ||
        !Number.isInteger(index) || index < 0 || index > course.intervals.length) return
    const direction = Math.sign(index - this.roadNav.index)
    if (!direction) return
    this.roadNav.index = index
    showRoadPosition(this.item, course, index, direction)
  }

  showOperativeSeam(seam) {
    this.item("operative-seam").hidden = !seam
    if (!seam) return
    const {mounting, center_and_up: center, optics, road_and_gauge: road, receiving} = seam
    const forward = Object.values(center.pure_up_forward_inside).filter(Boolean).length
    const roots = [
      ["A · Seat and upright Frame", mounting.disposition,
        `Square Axle datum ${point(mounting.axle_origin)} · ${mounting.required}`],
      ["B · Center and UP", center.disposition,
        `Structural Table ${point(center.structural_center)} · finished Table ${point(center.finished_center)} · COB UP ONE ${point(center.cob_up_one)} · finite forward hits in the pure-UP comparison: ${forward} · ${center.required}`],
      ["C · Glass, Eye and following Light", optics.disposition,
        `${optics.local_plane ?? "Local plane unelected"} · ${optics.required}`],
      ["D · Road and OAG", road.disposition,
        `${road.local_road_registered ? "Local Road registration observed" : "Local Road registration unavailable in this read"} · ${road.required}`],
      ["E · Receiving and PINNING", receiving.disposition,
        `${receiving.local_occurrence} · ${receiving.material_action} · ${receiving.required}`]
    ]
    this.item("operative-roots").replaceChildren(...roots.flatMap(([label, disposition, content]) => {
      const term = document.createElement("dt")
      term.textContent = label
      const detail = document.createElement("dd")
      detail.textContent = `${disposition} · ${content}`
      return [term, detail]
    }))
  }

  showStandingGeometry(read) {
    const panel = this.item("standing-geometry")
    panel.hidden = !read
    if (!read) return
    const {body, two, five, tenth, native_stock: stock, groundward_reciprocal: reciprocal} = read
    const course = points => points.map(point).join(" → ")
    this.item("geometry-provenance").textContent =
      `View ${read.chart} · ${read.chart === "A" ? "native A" : "signed B from shared geometry"}. ` +
      `${body.inventory.segments} segments · ${body.inventory.endpoint_instances} endpoint instances · ` +
      `${body.inventory.unique_exact_coordinates} unique coordinates. Historical landmark association unset. ${body.inventory.required}`
    this.localityValues("geometry-body", [
      ...body.points.map(row => `${row.id} · native A ${point(row.native)} · here ${point(row.signed)} · ` +
        `native inverse ${point(row.inverse)} · ${row.source}`),
      `Fixed EYE BAR ${course([body.fixed_eye_bar.origin, body.fixed_eye_bar.tip])} · Light ${point(body.light.origin)} · ` +
        `Camera ${point(five.camera)}. The pitched Eye has its own origin.`,
      ...body.yaw.map(row => `Sacral yaw ${row.degrees}° · axis ${point(row.axis)} · Eye ${point(row.eye.origin)}.`),
      ...body.hip_pitch.map(row => `Hip pitch ${row.pitch}° · axis ${point(row.axis)} · hips and Sacral ` +
        `${course(row.out_reading.after)} · inverse ${course(row.returned)}.`),
      `Native Seat-back ${point(stock.seat_back.dimensions)} and Glass ${point(stock.glass.dimensions)} EX-TENTS. ` +
        `Seat-back front normal ${point(stock.seat_back.faces[1].basis.normal)}. The PRETEND Square has its own appointment.`
    ])
    const {groundward: ground, cap, historical_body: historical} = reciprocal
    this.localityValues("geometry-groundward", [
      `Candidate HERE ${course(ground.here.corners)} · center ${point(ground.here_center)}. NEXT ${course(ground.next.corners)} · center ${point(ground.next_center)}. ${ground.length} overall.`,
      `Common edge ${course(ground.common_edge)} · center ${point(ground.common_center)} · Eye projection ${point(ground.eye_projection)}.`,
      `Common I needs its own fitted axis through this center. Groundward FOUR ${course(ground.four.corners)} · diagonal ${extent(ground.four_diagonal)} · margins ${point(ground.four_margins)}.`,
      `Human circle center ${point(ground.circle.center)} · radius ${ground.circle.radius}. Fixed SIX ${course(ground.native_six)} · EIGHT ${course(ground.native_eight)}.`,
      `Flat SIX ${course(ground.native_flat_six)} · two ONEs ${course(ground.reference_ones.forward)} · inverse ${course(ground.reference_ones.inverse)}.`,
      `Transverse SIX from H ${course(ground.transverse.h)} · overhang ${extent(ground.transverse.h_overhang)}. From M ${course(ground.transverse.m)} · offsets from H ${point(ground.transverse.m_from_h)}. ${ground.transverse.trigger}`,
      `Native CAP ordered top ${course(cap.face.corners)} · normal ${point(cap.face.basis.normal)} · signed UP ${point(reciprocal.up)}.`,
      ...cap.columns.map(row => `${row.id} · ${extent(row.extent)} elevation ${course(row.forward)} · inverse ${course(row.inverse)} · ${row.reciprocal_coordinate_id} is the shared-coordinate comparison.`),
      `Inclined FOUR center ${point(cap.inclined_center)} · corners ${course(cap.inclined_four.corners)} · CAP depth gap ${point(cap.depth_gap)}.`,
      `Appointed extents and independent B filing unset. ${cap.trigger}`
    ])
    this.item("geometry-archive").textContent =
      `${historical.source} · ${historical.count} original IDs. Signed point and signed Seat yaw use the same chart. Active Body and actuarial identities remain unset.`
    this.localityValues("geometry-landmarks", Object.entries(historical.landmarks).sort().map(([id, row]) =>
      `${id} · elevation ${extent(row.groundward_elevation)} · signed ${point(row.signed)} · yaw ${point(row.signed_yaw)} · ` +
      `from Groundward ${point(row.from_groundward)} · from Seat ${point(row.from_seat)} · from Sacral ${point(row.from_sacral)} · ` +
      `left/right Hip offsets ${point(row.from_left_hip)} / ${point(row.from_right_hip)} · native inverse ${point(row.inverse)}.`
    ))
    this.showSeatContact(read.seat_contact)
    this.showClosingRegister(read.closing_register, read.rooming_floor_trials, read.rooming_joins)
    if (read.agar) showAgar(this.item("agar").querySelector("[data-agar-view]"), read.agar)
    this.showRoomingWitness(read.rooming_floor_trials, read.rooming_marks, read.seat_contact.hip_halves)
    this.localityValues("geometry-route", [
      `TWO · Eye to Cross ${course(two.forward)} · Return ${course(two.inverse)} · signed direction ${point(two.direction)}.`,
      ...two.faces.map(face => {
        const hit = face.aimed
        const cut = hit ? `t ${extent(hit.parameter)} · UV ${point(hit.uv)} · ${hit.inside ? "on finite face" : "off finite face"} · ` +
          `${hit.on_segment ? "inside directed segment" : "no interior segment hit"} · normal ${point(face.basis.normal)}` : "parallel"
        return `${face.name} · ${cut} · ${face.source}.`
      }),
      `TWO mounted passage unset. ${two.required}`,
      `FIVE · structural center ${point(five.structural)} · finished center ${point(five.finished)} · ` +
        `Cross → finished ${course(five.cross_to_finished)} · Table radius ${five.radius}, bore radius ${five.bore} EX-TENTS. ` +
        `Supported receiver unset. ${five.source}.`,
      tenth.filed && `TENTH · native ZERO ${point(tenth.filed.zero)} · through ${course(tenth.filed.through)}. ${tenth.source}.`,
      `Fitted TENTH corners unset. ${tenth.required}`
    ])
  }

  showRoomingWitness(floor, marks, hips) {
    const chain = values => values.map(point).join(" → ")
    const occurrence = rows => rows.map(row => row.letter).join("")
    this.localityValues("rooming-witness-values", [
      `Grounded HERE FOUR ${chain(floor.here)}. OVER ACROSS FOUR trial ${chain(floor.over_across_trial)} · reverse ${chain(floor.inverse)}.`,
      `Common joint center ${point(floor.shared_floor_center)} · internal level ${extent(floor.appointed_internal_level)}. Independent B support and ceiling unset.`,
      ...hips.flatMap(row => [
        `${row.side} Hip · archived contact → midpoint → Hip ${chain(row.levels)} · signed rises ${chain(row.ascending)} · descent ${chain(row.descending)}.`,
        `${row.side} civic Hip ${point(row.civic)} · plan residual ${extent(row.civic_plan_residual)} · vertical ${extent(row.civic_vertical)} · length ${extent(row.civic_true_length)}. Owner-local HALF offices unset.`
      ]),
      `Prepared Ribbon receiver ${point(marks.prepared_ribbon_receiver.point)}. Physical I Pin and actual directed entry unset.`,
      `Filed ${occurrence(marks.situation.forward)} · reversed ${occurrence(marks.situation.inverse)}. Four forward and four reciprocal ROOMING joins require their own sources.`,
      "The EYE BAR FOR REGARDING retains its optical office. Installed E and the terminal joined to the next origin remain unset."
    ])
    const rows = [...marks.offices, {glyph:"E", codepoint:"U+0045", office:"LETTER E · E-MERGING-MENTING line"}]
    const fields = rows.flatMap(row => {
      const key = document.createElement("dt")
      key.style.fontSize = "1.5rem"
      key.textContent = row.glyph
      const value = document.createElement("dd")
      value.textContent = `${row.office} · ${row.codepoint}.` +
        (row.glyph === "E" ? ` Filed E IDs ${marks.catalogue_e.map(letter => letter.id).join(", ")}.` : "")
      return [key, value]
    })
    this.item("rooming-glyphs").replaceChildren(...fields)
  }

  showClosingRegister({floor, post, ceiling, measures}, floors, joins) {
    const course = values => values.map(point).join(" → ")
    const eight = floors.computatorium
    this.localityValues("source-join-values", joins.rows.map(row =>
      `${row.sheet} · ${row.id} · ${row.witness}. First missing: ${row.first_missing}.`))
    this.localityValues("closing-values", [
      `Computatorium EIGHT × EIGHT floor ${course(eight.floor)} · ceiling ${course(eight.ceiling)} · signed normals ${point(eight.floor_normal)} / ${point(eight.ceiling_normal)}.`,
      `Two 4 × 8 floor halves ${eight.halves.map(half => course(half.floor)).join(" / ")} · common S-E-A-M ${course(eight.seam)}. Owner-bound support and receiving faces unset.`,
      `Local HERE FOUR overlaps the fixed native SIX by ${extent(floors.fixed_six_overlap_area)} square EX-TENTS; the opposite trial starts ${extent(floors.opposite_trial_beyond_fixed_six)} beyond that face.`,
      `Detached .040 Eye lift · Glass still falls short by ${point(joins.eye_lift_control.remaining_glass_gaps)} EX-TENTS.`,
      `Two candidate SIX CUBICAL frames · shared section ${course(floor.shared_face)} · length ${floor.length}. ` +
        `Four THREE intervals ${course(floor.threes)}. Eight 1.50 intervals ${course(floor.one_and_a_halves)}.`,
      `Fixed native SIX ${course(floor.fixed_six)} · the two reference ONEs ${course(floor.reference_ones.forward)}.`,
      `Native Post ${course(post.forward)} · inverse ${course(post.inverse)} · Stanchion ${course(post.stanchion)} · ${post.source}.`,
      ...floor.candidate_edges.map((edge, index) =>
        `Shared-face edge ${index + 1} · ${course(edge.endpoints)} · inverse ${course(edge.inverse)} · Post fitment unset.`),
      `OVER ACROSS mate and geometric Folder/File origin unset. The active Folder/File stays at ${post.folder_file_source}.`,
      `Proposed Fifth Point ${point(ceiling.proposed_fifth_point)} · direct Eye trace ${course(ceiling.trial_forward)} · ` +
        `coordinate inverse ${course(ceiling.coordinate_inverse)} · native Z slope ${extent(ceiling.slope_from_native_z)}.`,
      ...ceiling.glass.map(row =>
        `Glass at native Z ${extent(row.native_z)} · UV ${point(row.cut.uv)} · t ${extent(row.cut.parameter)} · ` +
        `${row.cut.inside ? "finite incidence" : "finite miss"} · elevation shortfall ${extent(row.shortfall)} EX-TENT.`),
      `At Z −1 · signed cut ${point(ceiling.near_monitor_reference.point)} · shortfall ${extent(ceiling.near_monitor_reference.signed_elevation_shortfall)} EX-TENT.`,
      `Water Table structural ${point(ceiling.water_table.structural)} · finished ${point(ceiling.water_table.finished)} · appointed ONE ${extent(ceiling.appointed_one)}.`,
      `PRETEND CUBICAL Monitor extent ${extent(measures.monitor_cubical.extent)} EX-TENT · Ribbon thickness ${extent(measures.ribbon_thickness)} · Table stock ${extent(measures.table_stock_thickness)}.`,
      `Three Seat intervals of ${extent(measures.seat_three_intervals.length)} · U interval ${point(measures.normalized_u)} in normalized coordinates. Bottom Post pairing unset.`,
      `Mounted receiver and returning Light unset. ${ceiling.required}`
    ])
  }

  showSeatContact(read) {
    const {patches, dimensions, pitch, yaw, prepared, thighs, hands, head, segments} = read
    const course = values => values.map(point).join(" → ")
    this.localityValues("seat-contact-values", [
      `Archived source ${read.source} · signed Pan ${course(read.pan.corners)}. Independent owner-local support, pressure and load unset.`,
      ...Object.entries(patches).map(([side, patch]) => `${side} Seat contact · ${course(patch.corners)} · ` +
        `finite Pan overlap ${patch.finite_contact_area === null ? "unset" : extent(patch.finite_contact_area)} square EX-TENTS · native inverse ${course(patch.native_inverse)}.`),
      `Square side ${extent(dimensions.side)} · centers ${course(dimensions.centers)} · spacing ${extent(dimensions.center_spacing)} · ` +
        `inside gap ${extent(dimensions.inner_gap)} · outer span ${extent(dimensions.outer_span)} · Pan margins ${point(dimensions.pan_lateral_margins)}.`,
      `Sacral to rear ${extent(dimensions.sacral_to_rear)}, to midpoint ${extent(dimensions.sacral_to_midpoint)}. ` +
        `Contact to CAP ${extent(dimensions.cap_above_contact)} · Eye to CAP ${extent(dimensions.cap_above_eye)}.`,
      ...[...pitch, ...yaw].map(row => `${row.source} ${row.degrees}° · YT minus XT ${extent(row.yt_minus_xt)} · ` +
        Object.entries(row.patches).map(([side, patch]) => `${side} ${patch.classification.replaceAll("_", " ")} ${point(patch.corner_pan_heights)}`).join(" · ")),
      `U13 civic 13 · displayed 14 · prepared maximum ${extent(prepared.maximum.elevation)} above ${point(prepared.height_datum)} ` +
        `at ${prepared.maximum.degrees}° · signed point ${point(prepared.maximum.point)} · native inverse ${point(prepared.maximum.inverse)}.`,
      ...prepared.prepared_heights.map(row => `${row.degrees}° · ${extent(row.elevation)} from the prepared course datum · ${point(row.point)}.`),
      ...Object.entries(prepared.lower_corner_trials).flatMap(([side, corners]) => corners.map((row, index) =>
        `${side} lower corner ${index + 1} · ${point(row.corner)} · ` +
        Object.entries(row.landings).map(([face, hit]) =>
          `${face.replaceAll("_", " ")} ${hit ? `UV ${point(hit.uv)} · t ${extent(hit.parameter)} · ${hit.inside ? "within face" : "finite miss"} · ${hit.on_segment ? "on segment" : "outside segment"}` : "parallel"}`).join(" · "))),
      `Fifth Point, fitted TENTH, installed maximum and W/M S-E-A-M support unset. ${prepared.trigger}`
    ])
    this.localityValues("seat-body-values", [
      ...segments.map(row => `${row.id} · ${course(row.endpoints)} · length ${extent(row.length)} · radius ${extent(row.radius)}.`),
      `With civic Hip shifts and archived Knees, trial lengths ${point(thighs.trial)} · difference ${extent(thighs.difference)} · remainder to .04 ${extent(thighs.remainder_to_point_zero_four)}.`,
      ...Object.entries(hands).map(([name, row]) => `${name} · target ${point(row.target)} · reach margin ${extent(row.margin)} · ` +
        `archived posed surface distance ${extent(row.archived_posed_surface_distance)} · contact unset.`),
      ...head.map(row => `${row.role.replaceAll("_", " ")} ${row.degrees}° about ${point(row.neck)} · ` +
        Object.entries(row.references).map(([key, value]) => `${key} ${point(value.signed)}`).join(" · "))
    ])
  }

  showStanchion(read, ordinal) {
    const panel = this.item("stanchion")
    const letter = this.item("stanchion-letter")
    panel.hidden = ![5, 8, 9].includes(ordinal)
    if (panel.hidden) panel.open = false
    if (!read) {
      letter.disabled = true
      this.item("stanchion-standing").textContent =
        "Regard through a recognized owner and the current signed Card."
      this.item("stanchion-detent").replaceChildren()
      this.item("stanchion-comparisons").replaceChildren()
      this.item("u13-values").replaceChildren()
      return
    }

    const rows = (id, entries) => this.item(id).replaceChildren(...entries.flatMap(([title, value]) => {
      const term = document.createElement("dt")
      const detail = document.createElement("dd")
      term.textContent = title
      detail.textContent = value
      return [term, detail]
    }))
    const course = points => points.map(point).join(" → ")
    const extent = value => Number(value).toFixed(9)
    const {detent, numerical, cage, table, projectioning_center: center, owner_local: owner} = read
    const local = detent.local_trial
    const selected = cage.office?.id ?? letter.value
    const addresses = center.comparison?.addresses
    letter.replaceChildren(...read.letters.map(entry => {
      const address = addresses?.[entry.id]
      const displayed = address?.displayed_ordinal ?? entry.index + 1
      return new Option(`${displayed} · ${entry.word} · ${entry.letter} · civic ${entry.index}`, entry.id)
    }))
    if (selected) letter.value = selected
    letter.disabled = false

    const occasion = owner?.prepared?.phase ?? owner?.acquired?.phase ?? "Fixed filed reference"
    this.item("stanchion-standing").textContent =
      `${read.chart} · ${occasion} · Groundward to Seat ${course(read.line)} · signed basis ${course(read.frame.basis)}. ${read.refusal}`
    rows("stanchion-detent", [
      ["E · filed directed span",
        `${detent.source} · ${course(detent.forward.map(row => row.point))} · from Seat ` +
        `${course(detent.forward.map(row => row.coordinates))} · bearing ${course(detent.forward.map(row => row.bearing))} · ` +
        `Return ${course(detent.return.map(row => row.return))}.`],
      ["E · adjoining signed tangents",
        `${course(detent.tangents)} · inverse ${course(detent.inverse_tangents)}. ` +
        (detent.locative ? `Current locative PRETEND · ${detent.locative.qualification}.` :
          "Current locative PRETEND receipt HELD.")],
      ["Centered TWO · fixed B and .01 reserve",
        `Local B ${course(local.diagonal_b)} · E ${point(local.local_e)} · fold ${extent(local.fold_degrees)}° · ` +
        `upper trial ${extent(local.upper_right_trial)} · YT depth ${extent(local.lower_right_depth)} · ` +
        `HALF depth ${extent(local.halfway_depth)} · YT→E ${extent(local.toward_e)} · E→XT at zero depth ` +
        `${extent(local.remaining_at_zero)} EX-TENTS. Signed fold tangents ${course(local.directed_tangents)} · ` +
        `inverse tangents ${course(local.inverse_tangents)} · local inverse ${course(local.local_inverse)}. ` +
        `Original ${numerical.particularizing_reserve.toFixed(2)} FOR Particularizing. Mount HELD.`],
      ["Conditional ONE and Collar comparison",
        `k ${extent(numerical.k)} · scale ${numerical.scale.toFixed(2)} · component ${extent(numerical.projected)} · ` +
        `remainder ${extent(numerical.remainder)} · ratio ${extent(numerical.ratio)} · signed Collar gap ` +
        `${extent(numerical.signed_gap)} · finite gap ${extent(numerical.finite_gap)} · conditional resultant ` +
        `${extent(numerical.conditional_result)} · excess over E ${extent(numerical.difference)} EX-TENTS. ` +
        `Half remainder ${extent(numerical.half_remainder)} · reserve difference ${extent(numerical.difference_from_reserve)} · ` +
        `diagnostic horizontal ${extent(numerical.diagnostic_horizontal)} · magnitude difference ${extent(numerical.diagnostic_difference)}. Common origin HELD.`]
    ])

    const comparisons = []
    if (cage.endpoints) {
      const [from, toward] = cage.endpoints
      const address = addresses?.[cage.office.id]
      if (address) comparisons.push(["Selected occurrence",
        `${cage.office.id} · civic ${address.civic_ordinal} · displayed ${address.displayed_ordinal} · ` +
        `Letter boundaries ${address.letter_boundaries.join(" → ")} · trial Bar ${address.trial_bar_boundaries.join(" → ")}.`])
      comparisons.push(["Directed Letter Cage",
        `${cage.office.source} · addresses ${extent(from.address)} → ${extent(toward.address)} · ` +
        `${course(cage.endpoints.map(row => row.origin.point))} · tangent change ${extent(cage.tangent_change_degrees)}° · ` +
        `inverse tangents ${course(cage.inverse_tangents)} · opposite normal ${point(cage.opposite_normal)} · ` +
        `ordered Toes ${course(cage.toes)} · Return ${course(cage.return)}. Finite carrier and REAL Line correspondence HELD.`])
    } else {
      comparisons.push(["Directed Letter Cage", cage.refusal])
    }
    comparisons.push(["OUT AROUND ABOUT the Table",
      `${table.frame.source} · center ${point(table.frame.center)} · normal ${point(table.frame.basis.at(-1))} · ${table.gauge_source} · ` +
      table.rows.map(row => `${point(row.regard.point)} · azimuth ${extent(row.azimuth)}° · radial ${extent(row.radial)} · ` +
        `depth ${extent(row.table_local[2])} · rim gap ${extent(row.rim_gap)}`).join(" → ") +
      ` · Return ${course(table.return)}. Directed finite Gauge receiver HELD.`])
    rows("stanchion-comparisons", comparisons)
    const trial = center.comparison
    rows("u13-values", trial ? [
      ["Original U13", `${trial.original} · civic 13 · displayed 14 · Letter unit center 12.5/25 = Bar 13/26 = .50.`],
      ["Equal-unit placement trial", `b = s + .5 · inverse s = b − .5 · Letters on Bar ${trial.letter_interval_on_bar.join(" → ")} · ` +
        `U13 interval ${trial.addresses[trial.original].trial_bar_boundaries.join(" → ")} · half bounds ${trial.end_halves.map(pair => pair.join(" → ")).join(" / ")}.`],
      ["Signed comparison", `View ${read.chart} · workshop center ${point(center.center)} · civic Cage center ${point(center.cage_center)} · ` +
        `ZEROETH ${course(center.bearing.line)} · tines ${center.tines.map(tine => course(tine.endpoints)).join(" / ")} · inverse residual ${center.inverse_residual.toExponential(3)}.`],
      ["Five prospective Framing Stations", center.framing.rows.map(row =>
        `${row.station}: ${center.framing.axis} ${row.ordinate.toFixed(3)} · Gauge ${row.gauge_address} · U trial ${row.letter_trial.toFixed(2)}`).join(" / ")],
      ["Four I readings", center.regardings.join(" · ") + " · Common U13 reference; transfer requires the selected occurrence."],
      ["Ordered signed measure", `Unset · ${center.required.source}. ${center.required.trigger} ${center.required.evidence}`],
      ["Mounted Return", `Unset · ${center.actual_return.missing}`]
    ] : [["U13", center.refusal]])
  }

  show(reading) {
    this.reading = reading
    this.root.dataset.reading = JSON.stringify(reading)
    this.item("reading").hidden = false
    this.item("office").textContent = reading.office
    this.item("standing").textContent = reading.standing
    this.showSquareRelation(reading.square_office_binding)
    const nav = reading.nav_regard
    const travel = this.state.travel
    const downward = travel === "down" || (reading.ordinal === 9 && travel !== "up")
    const ordered = values => downward ? values.toReversed() : values
    const movement = travel === "down" ? "DOWN THROUGH" : travel === "up" ? "UP THROUGH" : "Direct Regard"
    this.item("nav-interval").textContent =
      `${movement} · ${reading.chart} · ${ordered(nav.interval).map(value => value.toFixed(2)).join(" → ")}` +
      ` of ${nav.total.toFixed(2)} EX-TENTS · ${ordered(nav.path).map(point).join(" → ")}. ${nav.cob_refusal}`
    const ninth = nav.ninth
    this.item("nav-bearing").textContent =
      `FROM NINTH ${point(ninth.from)} · AWAY FROM TWO ${point(ninth.away)} · TOWARD ZERO ${point(ninth.toward)}` +
      ` · signed sightline ${point(ninth.direction)}. The Card Rail has its own filed endpoints.`
    this.item("nav-bearing").hidden = !downward
    this.showStandingGeometry(reading.standing_geometry)
    this.showStanchion(reading.stanchion, reading.ordinal)
    this.compareDoorMovement(reading)
    this.showBilateral(reading.door_bilateral)
    this.showCage(reading.cage_addressing)
    this.showWindingAddress(reading.winding_addressing, reading.stanchion?.cage?.office?.id)
    this.showStations(reading.prepared_stations)
    const target = this.localReadingTarget()
    this.item("local-reading").hidden = !target
    if (target) this.item("local-reading").textContent = localControls[reading.thing][1]
    const seat = reading.shared_seat
    this.item("shared-seat").hidden = !seat
    if (seat) {
      const approval = seat.approval
      this.item("shared-approval").textContent =
        `${approval.office} within ${approval.locality}. ${approval.cob} ${approval.perch} ${approval.beholding}`
      this.showOperativeSeam(seat.operative_seam)
      const adjacent = (label, card) => card ?
        `${label}: ${card.title} · ${extent(card.endpoint_gap)} u between registered path endpoints` :
        `${label}: end of native order`
      this.item("shared-turn").textContent = `TURN ${seat.turn} · material change from this read: ${seat.material_delta}`
      this.item("shared-support").textContent = `Seat ${point(seat.seat)} · Table ${point(seat.table)} · UP ${point(seat.signed_up)}`
      this.item("shared-standing").textContent = `Perch ${point(seat.perch)} · sacral ${point(seat.sacral)} · hips ${Object.values(seat.hips).map(point).join(" / ")}`
      this.item("shared-course").textContent = [adjacent("Previous", seat.previous), adjacent("Next", seat.next)].join(" · ")
    }
    this.item("inscription").textContent = reading.story.inscription
    this.item("passage").textContent = reading.story.passage
    const half = reading.motor.half
    this.item("cob").textContent = [reading.cob,
      half?.length === 2 && "Card HALF · " + half.map(point).join(" → ") + ".",
      reading.purchase_reading].filter(Boolean).join(" ")
    this.item("identities").textContent = `Thing ${reading.thing} · Card ${reading.card} · ${reading.height_station} · Native return ${reading.native_return_to}`
    this.showHeldDoor(reading.held_door, reading.door_received)
    this.showDoorReceived(reading.door_received)
    const {from, toward, tangent} = reading.direction
    if (this.view) this.item("move").replaceChildren(...reading.motor.moves.map(move =>
      new Option(move.label)))
    this.item("direction").textContent = `Primary Bearing · ${reading.motor.bearing} · ALONG THROUGH · View ${reading.chart} · ${point(from)} → ${point(toward)} · tangent ${point(tangent)}`
    this.item("observations").replaceChildren(...reading.observations.map(({label, source, points, limit}) => {
      const row = document.createElement("li")
      row.textContent = [label, points.map(point).join(" → "), limit, source].filter(Boolean).join(" · ")
      return row
    }))
    const bow = this.item("bow")
    this.item("inquiry").hidden = !reading.bow
    this.item("fifth").hidden = reading.ordinal !== 5
    this.showReferences(reading.chart)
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

  showSquareRelation(binding) {
    const panel = this.item("square-relationing")
    panel.hidden = !binding
    if (!binding) {
      this.item("square-status").textContent = ""
      this.localityValues("square-values", [])
      return
    }

    const {squares, relations} = binding
    for (const [name, initial] of [["square-from", 0], ["square-toward", 1]]) {
      const control = this.item(name)
      const current = control.value
      if (!control.options.length) {
        control.replaceChildren(...squares.map(square => new Option(square.id, square.id)))
        control.value = squares.some(square => square.id === current) ? current : squares[initial].id
      }
    }
    const from = squares.find(square => square.id === this.item("square-from").value)
    const toward = squares.find(square => square.id === this.item("square-toward").value)
    const relation = relations.find(row => row.from === from.id && row.toward === toward.id)
    this.item("square-status").textContent =
      `${this.reading.card} · view ${binding.chart} · ${from.id} → ${toward.id} · ${relations.length} directions. Material movement HELD.`
    this.localityValues("square-values", [
      `${binding.source} · FROM center ${point(from.center)} · TOWARD center ${point(toward.center)}.`,
      ...relation.corners.map((corner, i) =>
        `Corner ${i + 1} · ${point(corner.from)} → ${point(corner.toward)} · signed offset ${point(corner.delta)} · ${corner.extent.toFixed(9)} EX-TENT · inverse ${point(corner.returned)} (residual ${corner.inverse_residual.toExponential(3)}).`),
      `Reverse direction reads ${relation.inverse.from} → ${relation.inverse.toward}. A supported finite receiver, same occurrence and material election remain required.`
    ])
  }

  compareDoorMovement(reading) {
    const door = reading.held_door
    const correction = door?.trial?.toward_held
    this.correctionChange = null
    if (!correction) {
      this.priorCorrection = null
      return
    }
    const key = JSON.stringify([reading.chart, door.door, door.datum, door.occasion, door.point])
    const prior = this.priorCorrection
    if (prior?.key === key && correction.some((value, axis) => value !== prior.correction[axis])) {
      this.correctionChange = correction.map((value, axis) => value - prior.correction[axis])
    }
    this.priorCorrection = {key, correction}
  }

  showBilateral(read) {
    this.item("bilateral-five").hidden = !read
    if (!read) return
    const target = this.item("bilateral-target")
    const choice = target.value
    const selected = read.targets?.find(row => row.id === choice) ?? read.targets?.[0]
    target.replaceChildren(...(read.targets ?? []).map(({id}) => new Option(id.replaceAll("-", " "), id)))
    if (selected) target.value = selected.id
    const side = read.sides?.find(row => row.id === this.item("bilateral-side").value)
    const arm = side?.arms.find(row => row.target === selected?.id)
    if (!arm) {
      this.item("bilateral-status").textContent = "Find your current Door ONE Cross before comparing the two approaches."
      this.localityValues("bilateral-values", [])
      return
    }
    const cut = result => result.status.replaceAll("_", " ")
    const label = this.item("bilateral-side").selectedOptions[0].textContent
    const limit = read.door_limit
    const wrap = read.prepared_wrap
    this.item("bilateral-status").textContent =
      `${label} toward ${selected.id.replaceAll("-", " ")}. Forward ${cut(arm.forward)}. Reciprocal ${cut(arm.reciprocal)}. Your held Door point stays ${point(read.held)}.`
    this.localityValues("bilateral-values", [
      `Origin ${point(side.from)} · ${side.point_source}.`,
      `Face ${side.face.source} · center ${point(side.face.center)} · basis ${side.face.basis.map(point).join(" / ")}.`,
      `Same prepared FIVE CENTER ${point(read.center)} · selected target ${point(selected.point)}.`,
      `Retained FOUR ${read.four.map(point).join(" → ")} · return through ${point(arm.return)}.`,
      this.correctionChange &&
        `Change since the preceding comparable trial ${point(this.correctionChange)} EX-TENT in the signed chart axes.`,
      `Eye ${point(side.original_through_alongs.regarding.from)} · ${cut(side.original_through_alongs.regarding.forward)}. Independent Light ${point(side.original_through_alongs.projectioning.from)} · ${cut(side.original_through_alongs.projectioning.forward)}.`,
      limit && `Prepared Door ray · ${extent(limit.maximum)} EX-TENT for ONE · ${extent(limit.appointed)} held · ${extent(limit.available)} available. Boundary ${point(limit.boundary)}. The authorized Wall limit remains held.`,
      `Last-to-first prepared gap ${extent(wrap.extent)} EX-TENT · signed displacement ${point(wrap.gap)}. The directed TEN wrap has no authorized terminal mate.`,
      `Filed ZERO ${point(read.filed_zero.point)} · ${read.filed_zero.source}. The receiving registration for this Door remains held.`
    ])
  }

  electCage(direction) {
    const census = this.reading?.cage_addressing?.census
    if (!census) return
    const address = this.item("cage-cell").value.trim()
    this.cageRequest = {address, face: address + "/face/" + this.item("cage-normal").value,
      direction, census:census.sourceDigest}
    this.elect()
  }

  localReadingTarget() {
    const target = localControls[this.reading?.thing]?.[0]
    const main = this.root.closest("main")
    if (!target || main.id !== "at-rest") return null
    const element = main.querySelector(target)
    return element && !element.hidden ? element : null
  }

  focusLocalReading() {
    const target = this.localReadingTarget()
    if (!target) return
    const details = target.matches("details") ? target : target.closest("details")
    for (let current = details; current; current = current.parentElement?.closest("details"))
      current.open = true
    const focus = target.matches("details") ? target.querySelector(":scope > summary") : target
    if (focus.tabIndex < 0) focus.tabIndex = -1
    focus.focus()
  }

  showCage(read, selected = read?.registered) {
    this.item("cage-face").hidden = !read
    this.item("cage-opposite").disabled = !selected || !["ok", "boundary"].includes(selected.status)
    if (!read) return
    const counts = read.census
    const census = `${counts.addresses} EIGHT cells · ${counts.localFaces} directed faces · ${counts.interiorInterfaces} interior interfaces · ${counts.boundaryFaces} boundary faces.`
    const valid = selected && ["ok", "boundary"].includes(selected.status)
    this.item("cage-status").textContent = valid ?
      `${selected.face.id} · View ${selected.chart} · origin ${point(selected.signed.origin)}.` +
        (selected.status === "boundary" ? " This exterior face has no neighboring Cage." : "") :
      selected ? "Recover a current native Cage and one of its filed faces." : census
    const letter = read.prepared_letter
    this.localityValues("cage-values", [census,
      `Separate pipe census · ${read.pipe.emitted_boundary_occurrences} registered boundary faces.`,
      ...(valid ? [
        `Signed cell center ${point(selected.signed.center)} · basis ${selected.signed.basis.map(point).join(" / ")}.`,
        `Ordered corners ${selected.signed.corners.map(point).join(" → ")}.`,
        `Native inverse ${point(selected.signed.inverse_origin)} · native corners ${selected.signed.inverse_corners.map(point).join(" → ")}.`,
        selected.face.opposite ? `Reciprocal face ${selected.face.opposite} on ${selected.face.interface}.` : "Exterior Return retains the selected face."
      ] : []),
      letter && `Separate prepared Letter ${letter.occurrence} · ${letter.glyph} in ${letter.word} at position ${letter.index} · ${letter.source} · leading Toe ${point(letter.toes.leading.point)} · trailing Toe ${point(letter.toes.trailing.point)}.`,
      `The native FOR inscription has ${read.inscriptions.for} Letters and the FOUR inscription has ${read.inscriptions.four}. Numeric ZERO and ONE retain their separate addresses.`,
      "The same authored Letter, signed face office, seam, Stitch and receiving Toe still require a common occurrence."
    ])
  }

  electWinding(station) {
    if (!this.reading?.winding_addressing || !Number.isInteger(station)) return
    this.windingStation = station
    this.elect()
  }

  showWindingAddress(read, occurrence) {
    this.item("signed-winding").hidden = !read
    const signed = read?.signed
    this.item("winding-back").disabled = !signed?.adjacent.prior
    this.item("winding-next").disabled = !signed?.adjacent.next
    if (!read) return
    const dial = this.item("winding-dial")
    const [first, last] = read.range
    if (!dial.options.length) {
      dial.replaceChildren(new Option("Choose a prepared bearing", ""), ...Array.from({length:last - first + 1}, (_, i) => {
        const station = first + i
        const degrees = station * read.step_degrees
        return new Option(`${degrees}° · station ${station}`, station)
      }))
    }
    dial.value = signed ? String(signed.station.index) : ""
    this.item("winding-status").textContent = signed ?
      `Station ${signed.station.index} · winding ${signed.station.winding} · sample ${signed.station.sample} · ${signed.station.degrees}° · phase ${signed.station.degrees % 360}° · signed elevation ${extent(signed.signed_elevation)} EX-TENT.` :
      "Regard the filed origin of the two prepared windings."
    if (!signed) return this.localityValues("winding-values", [])
    const {station, adjacent} = signed
    const passage = row => row &&
      `${row.from} → ${row.toward} · step ${row.sample_step} samples · ${row.degrees}° · offset ${point(row.offset)} · inverse ${point(row.inverse)} · residual ${row.residual.toExponential(3)} EX-TENT.`
    this.localityValues("winding-values", [
      occurrence && `Selected Cage ${occurrence} · retained alongside the prepared winding Regard.`,
      `${signed.samples_per_winding} samples · ${signed.steps_per_winding} steps per winding · prepared range ${read.range.join(" through ")}.`,
      `Source ${signed.source} · axis ${point(signed.axis)} · pitch ${point(signed.pitch)} · radius ${extent(signed.radius)} EX-TENT.`,
      `Signed point ${point(station.point.regarded)} · native inverse ${point(station.point.inverse)} · basis ${station.basis.map(point).join(" / ")}.`,
      passage(adjacent.prior), passage(adjacent.next),
      "Transfer of the same authored FIVE through the installed axis, phase, pitch, Gauge and finite receiver remains held."
    ])
  }

  showStations(read) {
    this.item("prepared-stations").hidden = !read
    if (!read) return
    const control = this.item("prepared-station")
    const chosen = read.rows?.find(row => String(row.station) === control.value) ?? read.rows?.[0]
    control.replaceChildren(...(read.rows ?? []).map(row => new Option(`Station ${row.station}`, row.station)))
    if (!chosen) {
      this.item("prepared-station-status").textContent = read.refusal
      this.localityValues("prepared-station-values", [])
      return
    }
    control.value = String(chosen.station)
    const framing = read.prospective_framing
    const appointed = framing?.rows.find(row => row.station === chosen.station)
    const pitch = read.hip_pitches.find(row => row.pitch === Number(this.item("hip-pitch").value))
    this.item("prepared-station-status").textContent =
      `Station ${chosen.station} · prepared UP ${extent(chosen.signed_up)} EX-TENT · hip pitch ${pitch.pitch}°. The registered pipe reference stays fixed.`
    this.localityValues("prepared-station-values", [
      `${chosen.id} · revision ${read.source_revision} · View ${read.chart}.`,
      `Pipe reference ${point(chosen.reference)} · trial ${point(chosen.trial)} · signed UP ${point(read.body.up)}.`,
      appointed && `Prospective Framing ${framing.axis} ${appointed.ordinate.toFixed(3)} EX-TENT · native framing reference ${point(appointed.native)} · ${framing.source}. Committed extent HELD.`,
      `Native inverse ${point(chosen.native_inverse)} · prepared maximum at Station ${read.maximum} · source ${read.trial_source}.`,
      `Left XT ${point(read.body.left_xt)} · sacral ${point(pitch.sacral)} · right YT ${point(read.body.right_yt)} · pitch axis ${point(pitch.axis)}.`,
      `Hip Return ${pitch.returned.map(point).join(" → ")} · Station Return ${read.return_order.join(" → ")}.`,
      read.first_missing + " " + read.w_m_first_missing
    ])
  }

  localityValues(id, rows) {
    this.item(id).replaceChildren(...rows.filter(Boolean).map(value => {
      const row = document.createElement("li")
      row.textContent = value
      return row
    }))
  }

  regardReference(name) {
    this.restoreApproach()
    if (this.item(name).open) {
      this.referenceElection = name
      for (const other of ["datum", "fifth", "inquiry"]) {
        if (other !== name) this.item(other).open = false
      }
    } else if (this.referenceElection === name) {
      this.referenceElection = null
    }
    if (this.reading) this.measure(this.electedMeasure)
  }

  showHeldDoor(held, received) {
    const section = this.item("held-door")
    section.hidden = !held
    const current = held?.state === "held"
    const trial = held?.trial
    const lines = held?.line_comparison
    const across = lines && lines.held - lines.preview
    const correction = !lines ? "" : across === 0 ?
      " The compared edge has zero Across correction." :
      ` Move ${Math.abs(across).toFixed(3)} EX-TENT toward ${across < 0 ? "negative" : "positive"} Across at this edge.`
    this.showHeadTail(held?.head_tail)
    const verified = received?.original ? `The receiving FIVE verified mark ${received.original.mark.address}. ` : ""
    const status = this.item("held-door-status")
    const account = verified + (current ? held.first_missing + correction : held?.first_missing ?? "")
    if (status.textContent !== account) status.textContent = account
    const rows = current ? [
      `${held.source} · ${held.door} · ${held.pocket} · Seat occasion ${held.occasion}.`,
      `Elected in ${held.original_chart} at ${point(held.address)} · View ${held.chart} · point ${point(held.point)} · datum ${held.datum}.`,
      `Line ${held.line.map(point).join(" → ")} · face ${held.face.source} · origin ${point(held.face.origin)} · basis ${held.face.basis.map(point).join(" / ")}.`,
      `Ordered FOUR ${held.face.four.map(point).join(" → ")}.`,
      `FIRST TOUCH · ${held.halves.map(half => `${half.id} ${half.extent}`).join(" / ")}.`,
      `Offset from CENTER ${point(held.offset)} ${held.units} · subtract it to recover ${point(held.inverse)} · residual ${held.residual.toExponential(3)} ${held.units} · tolerance ${held.tolerance.toExponential(0)}.`,
      trial && `Separate Bar ${point(trial.point)} · ${trial.phase} at ${point(trial.address)} · offset from the Cross ${point(trial.offset_from_held)} ${held.units}.`,
      trial && `From the trial toward the Cross ${point(trial.toward_held)} ${held.units} in the signed axes of View ${held.chart}.`,
      trial && !trial.same_position && `Substituting the Bar returns ${extent(trial.wrong_mate_residual)} ${held.units} from the held point. The Cross stays held.`,
      lines && `At ${extent(lines.edge)} Along, the original Line is at ${extent(lines.held)} Across and the trial is at ${extent(lines.preview)} Across, in ${held.units}.`,
      lines && `Bisector ${lines.bisector.toFixed(6)}° · departure from 22.5° ${lines.bisector_from_two.toFixed(6)}° · signed edge correction toward the held Line ${extent(across)} ${held.units} Across.`,
      held.first_missing
    ] : []
    this.item("held-door-values").replaceChildren(...rows.filter(Boolean).map(value => {
      const row = document.createElement("li")
      row.textContent = value
      return row
    }))
  }

  withdrawDoorReceived() {
    if (!this.entry || ![2, 5].includes(this.state.ordinal)) return
    if (!this.reading) {
      this.elect()
      return
    }

    ++this.token
    if (this.reading.door_received) {
      this.item("status").textContent = "Receiving FIVE authorization ended. Your current Card remains open."
    }
    this.reading = {...this.reading, door_received: null}
    this.root.dataset.reading = JSON.stringify(this.reading)
    this.showDoorReceived(null)
  }

  showDoorReceived(received) {
    this.item("door-received").hidden = !received
    const status = this.item("door-received-status")
    const frame = this.item("door-received-frame")
    const original = received?.original
    const placement = received?.placement
    const account = !received ? "" : !original ?
      "The receiving FIVE still needs the authorized original mark and placement datum." :
      `The receiving FIVE verified mark ${original.mark.address}. ` + (received.seat_matches ?
        "The authored point reads in the ordered Door frame. A same-occurrence receiving mate is still needed." :
        "Recover the current Door ONE Cross at this receiving Seat to compare it.")
    if (status.textContent !== account) status.textContent = account
    frame.textContent = original ?
      (original.term ? `TERM ${original.term} · Road ${original.road} · section ${original.section} · extent ${original.source_extent?.join(" → ") ?? "held"}. ` : "") +
      `Authored point in View ${received.chart} (${original.point.join(", ")}) · signed normal (${original.normal.join(", ")}) · ` +
      `datum ${original.datum} · native original (${original.inverse.join(", ")}) · ` +
      `Return to the authorized ${received.source_chart} reading (${original.returned_point.join(", ")}) · ` +
      `residual ${original.residual.toExponential(3)} EX-TENT.` +
      (placement ? ` ${placement.receiver.door} UV ${point(placement.forward.uv)} · signed gap ${extent(placement.forward.signed_gap)} EX-TENT · ` +
        `${placement.finite.replaceAll("_", " ")} · reciprocal residual ${placement.inverse.residual.toExponential(3)} · mounted transform held.` : "") : ""
  }

  showHeadTail(course) {
    this.item("head-tail").hidden = !course
    if (!course) return
    const step = Number(this.item("head-step").value)
    const sample = course.samples[step]
    const folded = this.item("head-view").value === "folded"
    const flatPoint = ([u, v]) => [406 + 37 * u + 14 * v, 120 - 27 * v]
    const [origin, tail, head] = folded ?
      [[2, 2, 0], course.folded_tail, sample.folded_head].map(foldedSquareCanvasPoint) :
      [[0, 0], course.tail, sample.head].map(flatPoint)
    const between = ([a, b], [x, y]) => Math.hypot(x - a, y - b)
    const canvas = this.item("head-plot")
    const localDepth = folded ? sample.folded_head[2] : 0
    const v = ((folded ? 174 : 120) - head[1] - 140 * localDepth) / 27
    const u = (head[0] - (folded ? 304 : 406) - 14 * v) / 37
    const inverse = [u, v, localDepth]
    const pixelGap = between(tail, head)
    const ink = canvas.getContext("2d")
    if (ink) {
      ink.fillStyle = "#152930"
      ink.fillRect(0, 0, canvas.width, canvas.height)
      for (const [[x, y], color, label, dy] of [[tail,"#ffce83","Held Tail",-10], [head,"#98e5d3","Prepared Head",18]]) {
        ink.fillStyle = color
        ink.fillRect(x - 1, y - 1, 2, 2)
        ink.fillText(label, x - 58, y + dy)
      }
    }
    const clipped = [origin, tail, head].some(([x, y]) => x < 0 || y < 0 || x >= canvas.width || y >= canvas.height)
    const viewport = canvas.ownerDocument.defaultView
    const scale = canvas.clientWidth ? ` · display scale ${(canvas.clientWidth / canvas.width).toFixed(3)}` : ""
    const status = this.item("head-status")
    const account =
      `${["ZERO", "HALF", "ONE"][step]} · Tail held · P to Q ${extent(sample.separation)} EX-TENT, ` +
      `${pixelGap.toFixed(6)} canvas px · bisector ${sample.bisector.toFixed(6)}° · Across correction ${extent(sample.edge_correction)} EX-TENT.`
    if (status.textContent !== account) status.textContent = account
    this.item("head-details").textContent =
      `P ${point(course.tail)} · Q ${point(sample.head)} · P − Q ${point(course.tail.map((n,i) => n - sample.head[i]))} EX-TENT. ` +
      `O to P ${between(origin, tail).toFixed(6)} canvas px · viewport ${viewport.innerWidth} × ${viewport.innerHeight} CSS px · ` +
      `${canvas.width} × ${canvas.height} intrinsic canvas px${scale} · ${clipped ? "point clipped" : "all points in view"}. ` +
      (folded ? "The Fold inverse uses the registered depth" : "The flat inverse recovers Across before Along") +
      ` · Q ${point(inverse)} in this image's local frame. ` +
      `Prepared face plane hit: ${course.finite_face.map(read => `${read.label} ${read.inside ? "admitted" : "outside finite face"}`).join(" · ")}. ` +
      "Physical Monitor calibration is held."
  }

  showReferences(chart) {
    const {tenth, fifth, furnishing} = this.reference.charts[chart]
    const {medium, calibration, bar_extent} = this.reference
    const source = this.reference.source
    const world = `World ZERO · ${point(tenth.zero)} · ${source.zero}`
    const human = `Human datum references · Groundward ${point(tenth.human.groundward)} · Seat ONE ${point(tenth.human.seat)} · sacral ${point(tenth.human.sacral)} · Voice ${point(tenth.voice)} · ${source.human}`
    const through = `COB / Table THROUGH comparison · ${tenth.through.map(point).join(" → ")} · ${source.through}`
    const describe = hit => hit ? `${point(hit.point)} · t ${Number(hit.parameter.toFixed(6))} · ${hit.inside ? "within face" : "outside finite face"}` : "No signed incidence"
    const fill = (id, texts) => {
      const list = this.item(id)
      list.replaceChildren(...texts.map(text => {
        const item = document.createElement("li")
        item.textContent = text
        return item
      }))
    }

    const ray = (label, r, ref) => label + " from " + point(r.origin) + " along " + point(r.direction) + " · " + ref
    const time = this.reading.purchase?.continuity?.time
    const rim = this.reading.purchase?.rim
    fill("datum-reading", [
      `View ${chart} · ${this.root.dataset.referenceGeometry}`, world, human, through,
      medium.join(" · ") + " · Bodily COB " + point(furnishing.cob) + " · " + source.cob,
      "Calibrated stations " + calibration.stations.join(" → ") + " · " + calibration.offices.join(" · ") +
        ". Fitted boundaries held. " + calibration.source,
      "THIS ONE VOICING BOXING THING · " + furnishing.voice.map(point).join(" → ") +
        " · Sound Cup " + point(furnishing.cup) + " · c-voice and TraversalingPurchase.medium/0",
      "Sounding · transverse Bar " + furnishing.bar.map(point).join(" → ") + " · " +
        extent(bar_extent) + " source extents · station limit " + this.reference.bar_limit + " · " + source.bar + ". Tone and score require their own election.",
      ray("AT REST Eye", furnishing.eye, source.eye),
      ray("AT REST Projectioning Light", furnishing.light, source.light),
      "Local references for Regarding only. No device or media session. Internal RE-SOUNDING held.",
      ...(rim ? ["First civic rim · VII local corners 0–3 " + rim.corners.map(point).join(" → ") +
        " · edge margin " + extent(rim.clearance) + " · inverse " + rim.inverse.toExponential(3) +
        ". Receiving face unassigned."] : []),
      ...(time ? ["TURN " + time.turn + " · ordered revisions " + (time.ordered_revisions ?? "unavailable") +
        " · Human take-up and relinquishment unrecorded · COB RE-ZIPPERING " + (time.cob.standing ?? "unavailable") + "."] : []),
      "NINTH Perch is the tenth locality counting ZERO. The TENTH datum accompanies each Card."
    ])
    if (this.reading.ordinal === 5) fill("fifth-reading", [
      `View ${chart} · ${chart === "A" ? "originating reference" : "signed reciprocal reading"}`,
      "The Table is Projectioning. Loaded FIVE origin, normal, patch, both limiting contacts and carried axis before and after FIRST remain unverified.",
      `Structural FIVE → FOUR → THREE · ${fifth.structural.map(point).join(" → ")} · ${source.fifth}`,
      `Prepared FOUR Wall center · ${describe(fifth.wall.contact)} · ${source.wall}`,
      `Off-face refusal · ${describe(fifth.wall.outside)}`,
      `Workshop Table bore · centered clearance ${extent(fifth.stringing_joint.centered_margin)}. ${fifth.stringing_joint.lower.receiver} refuses at ${point(fifth.stringing_joint.lower.stop)} · occupation ${extent(fifth.stringing_joint.lower.occupation)}.`,
      `Upper bend misses ${fifth.stringing_joint.upper.office} · signed residual ${point(fifth.stringing_joint.upper.residual)}. Installed continuation · YELLOW.`,
      `Direct FIVE toward NINTH · ${fifth.direct.through ? "finite passage" : "finite passage refused"} · ${fifth.direct.hits.map(describe).join(" / ")}`,
      `Gallery reference · ${point(fifth.gallery)} · ${source.gallery}. SIX retains the calibrated return office.`,
      `FIFTH receiving office · ${source.purchase}. The authored Head and Tail comparison reads through the signed ROOMING and Gauge.`
    ])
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
    const selected = this.referenceElection
    const mode = selected === "inquiry" ? "bow" : selected ?? name
    this.changed(this.reading, mode, this.reference.charts.A)
  }
}
