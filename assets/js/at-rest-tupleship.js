import {ArrowHelper, Group, Vector3} from "three"
import {discard, marker, stroke} from "./at-rest-architecture"
import {AtRestAirinessDoll} from "./at-rest-airiness-doll"
import {AtRestFourPoints} from "./at-rest-four-points"
import {AtRestStagePlate} from "./at-rest-stage-plate"
import {AtRestToeCurvature} from "./at-rest-toe-curvature"
import {AtRestGroundwardGallery} from "./at-rest-groundward-gallery"
import {AtRestCurvedLeaves} from "./at-rest-manifold"
import {drawBunting} from "./workshop/floatationing/bunting"

export class AtRestTupleship {
  constructor(regard, panel) {
    this.regard = regard
    this.appliance = regard.appliance
    this.panel = panel
    this.layer = new Group()
    this.card = panel.querySelector("[data-tuple-card]")
    this.move = panel.querySelector("[data-tuple-move]")
    this.door = panel.querySelector("[data-tuple-door]")
    this.glyph = panel.querySelector("[data-tuple-glyph]")
    this.address = panel.querySelector("[data-tuple-address]")
    this.ribbon = panel.querySelector("[data-tuple-ribbon]")
    this.prepared = panel.querySelector("[data-tuple-prepared]")
    this.centerStation = panel.querySelector("[data-tuple-center-station]")
    this.bunting = panel.querySelector("[data-tuple-bunting]")
    this.cubeAxis = panel.querySelector("[data-tuple-cubical-axis]")
    this.plane = panel.querySelector("[data-tuple-plane]")
    this.corner = panel.querySelector("[data-tuple-corner]")
    this.crossingView = panel.querySelector("[data-tuple-crossing-view]")
    this.crossingTarget = panel.querySelector("[data-tuple-crossing-target]")
    this.crossingDetails = panel.querySelector("[data-tuple-crossing-details]")
    this.reseatingDetails = panel.querySelector("[data-tuple-reseating-details]")
    this.galleryPlan = panel.querySelector("[data-tuple-survey-plan]")
    this.galleryDoor = panel.querySelector("[data-tuple-survey-door]")
    this.galleryView = panel.querySelector("[data-tuple-survey-view]")
    this.galleryDetails = panel.querySelector("[data-tuple-survey-details]")
    this.addressReading = panel.querySelector("[data-tuple-address-reading]")
    this.addressPhase = panel.querySelector("[data-tuple-address-phase]")
    this.authoredAddress = panel.querySelector("[data-tuple-authored-address]")
    this.addressStatus = panel.querySelector("[data-tuple-address-status]")
    this.addressRows = panel.querySelector("[data-tuple-address-rows]")
    this.addressPrevious = panel.querySelector('[data-tuple-action="address-previous"]')
    this.addressNext = panel.querySelector('[data-tuple-action="address-next"]')
    this.materialDetails = panel.querySelector("[data-tuple-material-details]")
    this.materialDirection = panel.querySelector("[data-tuple-material-direction]")
    this.materialCourse = panel.querySelector("[data-tuple-material-course]")
    this.curvedLeaves = new AtRestCurvedLeaves(this, panel.querySelector("[data-tuple-curved-leaves]"))
    this.groundwardGallery = new AtRestGroundwardGallery(this, panel.querySelector("[data-tuple-groundward-gallery]"))
    this.stagePlate = new AtRestStagePlate(this, panel.querySelector("[data-tuple-stage-plate]"))
    this.toeCurvature = new AtRestToeCurvature(this, panel.querySelector("[data-tuple-toe-curvature]"))
    this.airinessDoll = new AtRestAirinessDoll(this, panel.querySelector("[data-tuple-airiness-doll]"))
    this.fourPoints = new AtRestFourPoints(this, panel.querySelector("[data-tuple-four-points]"))
    this.planeDetail = panel.querySelector("[data-tuple-plane-detail]")
    this.state = panel.querySelector("[data-tuple-state]")
    this.output = panel.querySelector("[data-tuple-reading]")
    this.controls = panel.querySelector("[data-tuple-controls]")
    this.appliance.listen(panel, "toggle", () => {
      if (panel.open) this.update(this.regard.measurement?.tupleship)
      else this.clear(true)
    })
    this.appliance.listen(panel, "click", event => {
      const button = event.target.closest("[data-tuple-action]")
      if (button && this.ready()) this.choose(button.dataset.tupleAction)
    })
    this.appliance.listen(panel, "change", event => {
      if (!this.ready()) return
      const field = event.target
      if (field === this.card) {
        this.mode = "card"
        this.cardMoves()
      } else if (field === this.move) {
        this.mode = "card"
      } else if (field === this.address) {
        this.mode = "elevator"
      } else if (field === this.glyph) {
        this.mode = "glyph"
      } else if (field === this.door) {
        this.mode = "gallery"
      } else if (field === this.prepared) {
        this.mode = "prepared"
      } else if (field === this.plane) {
        this.mode = "plane-register"
      } else if (field === this.corner) {
        this.mode = "rail-corners"
      } else if (field === this.crossingView || field === this.crossingTarget) {
        this.mode = "ninth-crossing"
      } else if (field === this.addressPhase || field === this.authoredAddress || field === this.materialDirection) {
        this.mode = "authored-addresses"
      } else if (field === this.galleryDoor || field === this.galleryView) {
        if (this.mode !== "reciprocal-gallery") {
          this.mode = "survey"
          this.surveyOffice = "out"
        }
      } else if (field === this.cubeAxis) {
        this.mode = "cubical"
      } else if (field === this.centerStation) {
        this.mode = "center"
      } else if (field === this.ribbon) {
        if (this.mode !== "transverse" || !this.transverseOffice.startsWith("through")) this.mode = "ribbon"
      }
      this.present()
    })
  }

  ready() {
    const {regard, appliance, reading} = this
    return Boolean(this.panel.open && reading && regard.token && !regard.request &&
      regard.chart === reading.chart && regard.bound === appliance.context &&
      reading.state.build === appliance.root.dataset.build)
  }

  update(reading) {
    this.reading = reading
    if (!this.panel.open) return
    this.controls.disabled = !this.ready()
    if (!this.ready()) {
      this.output.textContent = "Recover the current signed NINTH source before previewing."
      this.clearLayer()
      return
    }

    const {state, chart, caging, elevator, ribbon, center} = reading
    const card = this.card.options.length ? this.card.value : state.card
    const station = this.address.options.length ? this.address.value : elevator.signed_quarters[4]
    const section = this.ribbon.options.length ? this.ribbon.value : ribbon.sections[0].id
    this.options(this.card, reading.cards.map(row => [row.ordinal, row.name]), card)
    this.cardMoves()
    this.options(this.glyph, caging.glyphs.map(row => [row.id, `${row.index} · ${row.letter} · ${row.word}`]), this.glyph.value)
    this.options(this.door, reading.gallery.surveyed_doors.map(row => [row.id, row.id]), this.door.value)
    this.options(this.galleryDoor, reading.gallery_handle.gallery.surveyed.map(row => [row.id, row.id]), this.galleryDoor.value)
    const quarters = new Set(elevator.signed_quarters)
    this.options(this.address, elevator.stations
      .map(row => [row.index, `Station ${row.index}${quarters.has(row.index) ? " · quarter" : ""}`]), station)
    this.options(this.ribbon, ribbon.sections.map(row => [row.id, row.id]), section)
    this.options(this.prepared, elevator.fixed_eye.stations.map(row =>
      [row.index, `Regard ${row.index} · source station ${row.sample}`]), this.prepared.value || 0)
    this.options(this.centerStation, center.paired.stations.map(row =>
      [row.index, `Regard ${row.index} · source station ${row.native_sample}`]), this.centerStation.value || 1)
    this.options(this.cubeAxis, reading.cubical.comparisons.map(row => [row.axis, row.axis]), this.cubeAxis.value || "NORMAL")
    this.options(this.plane, reading.planes.rows.map(row => [row.id, `${row.group} · ${row.id}`]),
      this.plane.value || "grounded-HERE")
    this.options(this.corner, reading.planes.rail.candidates.map(row => [row.id, row.interval.join(" → ")]),
      this.corner.value)
    this.railReverse ??= false
    this.cubeSide ??= "forward"
    this.centerSide ??= "over"
    this.mode ??= "elevator"
    this.side ??= "outside"
    this.state.textContent = `Own TupleShip · View ${chart} · TURN ${state.turn} · elected Card ` +
      `${reading.cards[state.card].name} · ${state.draft.status} · ${caging.glyph_intervals} filed Cage intervals.`
    this.present()
  }

  options(select, entries, selected) {
    select.replaceChildren(...entries.map(([value, label]) => new Option(label, value)))
    if (entries.some(([value]) => String(value) === String(selected))) select.value = selected
  }

  cardMoves() {
    const selected = this.move.value
    const row = this.reading.cards[Number(this.card.value)]
    this.options(this.move, [["", "Filed face"], ...row.controls.map((entry, i) => [i, entry.label])], selected)
  }

  choose(action) {
    if (action === "stage-plate") {
      if (this.mode !== "authored-addresses") this.choose("authored-addresses")
      this.stagePlate.panel.open = true
      this.stagePlate.panel.querySelector("summary").focus()
      return
    }
    if (action === "toe-curvature") {
      if (this.mode !== "authored-addresses") this.choose("authored-addresses")
      this.toeCurvature.panel.open = true
      this.toeCurvature.panel.querySelector("summary").focus()
      return
    }
    if (action === "airiness-doll") {
      if (this.mode !== "authored-addresses") this.choose("authored-addresses")
      this.airinessDoll.panel.open = true
      this.airinessDoll.panel.querySelector("summary").focus()
      return
    }
    if (action === "four-points") {
      if (this.mode !== "authored-addresses") this.choose("authored-addresses")
      this.fourPoints.panel.open = true
      this.fourPoints.panel.querySelector("summary").focus()
      return
    }
    if (action === "address-previous" || action === "address-next") {
      const previous = action === "address-previous"
      if ((previous ? this.addressPrevious : this.addressNext).disabled) return
      this.authoredAddress.selectedIndex += previous ? -1 : 1
      this.present()
      return
    }

    if (action === "preview-return") {
      this.restore()
      if (this.mode !== "cubical") this.mode = "elevator"
      this.present()
      return
    }

    if (action === "zeros" || action === "cages" || action === "pathway" || action === "author") {
      this.openOwnOffice(action)
      return
    }

    if (["up", "down", "roundabout", "approach", "elevator"].includes(action)) {
      this.mode = "elevator"
      const index = Number(this.address.value)
      const {stations, signed_quarters: quarters} = this.reading.elevator
      const last = stations.length - 1

      if (action === "up" || action === "down") {
        const descends = stations[0].a[1] > stations[last].a[1]
        const step = (action === "up" ? -1 : 1) * (descends ? 1 : -1)
        this.address.value = Math.max(0, Math.min(last, index + step))
      } else if (action === "roundabout") {
        this.address.value = quarters.find(quarter => quarter > index) ?? index
      } else if (action === "approach") {
        this.approach(stations[index].a)
      }
    } else if (action === "five-seven" || action === "authored-addresses") {
      this.mode = action
      if (action === "authored-addresses")
        this.addressPhase.value = this.reading.five_seven.authored.retained ? "retained" : "current_draft"
    } else if (action === "reciprocal-return") {
      this.galleryPosition = null
      this.mode = "elevator"
      this.present()
      this.output.textContent = "Returned to your own HERE. The Gallery, TURN and receipt stand."
      return
    } else if (action.startsWith("reciprocal-")) {
      const [, originator, viewer] = action.split("-")
      this.galleryPosition = this.reading.reciprocal_gallery.viewing_positions.find(position =>
        position.originator === originator && position.viewer === viewer)
      this.mode = "reciprocal-gallery"
    } else if (action.startsWith("survey-")) {
      this.mode = "survey"
      this.surveyOffice = action.slice("survey-".length)
    } else if (action.startsWith("reseating-")) {
      this.mode = "reseating"
      this.reseatingOffice = action.slice("reseating-".length)
      if (this.reseatingOffice === "harbor") {
        const harbor = this.appliance.root.querySelector("[data-en-harbor]")
        for (let parent = harbor; parent && parent !== this.appliance.root; parent = parent.parentElement) {
          if (parent.tagName === "DETAILS") parent.open = true
        }
        harbor?.querySelector(":scope > summary")?.focus()
      }
    } else if (action.startsWith("ninth-")) {
      this.mode = "ninth-crossing"
      const operation = action.slice("ninth-".length)
      if (operation === "pivot") {
        const target = this.ninthTarget()
        if (target) this.approach(this.native(target))
      } else if (operation === "fashioning") {
        const section = this.appliance.root.querySelector("#at-rest-native-iii")
        if (section) {
          for (let parent = section; parent && parent !== this.appliance.root; parent = parent.parentElement) {
            if (parent.tagName === "DETAILS") parent.open = true
          }
          const lock = section.querySelector('[data-native-iii="material-lock"]:not([hidden])')
          if (lock) lock.focus()
          else {
            this.output.textContent = "Fashioning held. Recover the signed authored File and current Pocketing."
            return
          }
        }
      } else if (operation === "return") {
        this.crossingElection = "return"
        this.restore()
      } else {
        this.crossingElection = operation
      }
    } else if (action.startsWith("transverse-")) {
      this.mode = "transverse"
      this.transverseOffice = action.slice("transverse-".length)
    } else if (action.startsWith("akimbo-")) {
      const operation = action.slice("akimbo-".length)
      this.mode = "akimbo"
      if (operation === "left" || operation === "right") {
        this.akimboElection = operation
        this.akimboReverse = false
      } else if (operation === "reverse") {
        this.akimboReverse = !this.akimboReverse
      } else {
        this.akimboElection = null
        this.akimboReverse = false
      }
    } else if (action === "rail-out" || action === "rail-back") {
      this.mode = "rail-corners"
      this.railReverse = action === "rail-back"
    } else if (action.startsWith("cubical-")) {
      this.mode = "cubical"
      if (action !== "cubical-close-view") this.cubeSide = action === "cubical-reverse" ? "reverse" : "forward"
      if (action === "cubical-close-view") this.approach(this.native(this.reading.cubical.center))
    } else if (action === "center-over" || action === "center-under") {
      this.mode = "center"
      this.centerSide = action === "center-over" ? "over" : "under"
    } else if (action === "approach-door") {
      this.mode = "gallery"
      const corners = this.surveyedDoor().points.map(point => this.native(point))
      const center = new Vector3()
      for (const point of corners) center.add(new Vector3(...point))
      this.approach(center.multiplyScalar(1 / corners.length).toArray())
    } else if (action === "inside" || action === "outside") {
      this.mode = "ribbon"
      this.side = action
    } else {
      this.mode = action
    }

    this.present()
  }

  openOwnOffice(action) {
    const {regard, appliance} = this
    this.restore()
    if (action === "zeros" || action === "cages") {
      regard.zeros.open = true
      if (action === "zeros") {
        regard.showZeroes()
        appliance.aperture.querySelector("#at-rest-canvas")?.focus()
      } else {
        regard.localities.open = true
        regard.cages.open = true
        regard.cages.querySelector(":scope > summary").focus()
      }
      return
    }

    const trigger = action === "pathway"
      ? appliance.root.querySelector("[data-docent='furnishing-pathway-receive']")
      : appliance.root.querySelector("#at-rest-draft-edit")
    if (!trigger) return
    for (let parent = trigger.parentElement; parent && parent !== appliance.root; parent = parent.parentElement) {
      if (parent.tagName === "DETAILS") parent.open = true
    }
    if (!trigger.checkVisibility()) {
      this.output.textContent = action === "pathway"
        ? "Pathway is held here. Recover your eligible working ROOMING to proceed."
        : "The signed editor is held here. Recover your own authoring entrance."
      return
    }
    if (action === "author") trigger.click()
    else trigger.focus()
  }

  approach(target) {
    const {appliance, regard} = this
    this.entry ??= {...appliance.model.view, center: appliance.model.view.center.clone()}
    const point = new Vector3(...target)
    const eye = new Vector3(...this.native(regard.measurement.conjoint_zero.upper.native_eye))
    const direction = eye.sub(point)
    if (direction.lengthSq() < 1e-12) return
    // Move the camera along the existing preview line. It never moves material or the seated ZERO.
    appliance.viewFrom(point.clone().addScaledVector(direction.normalize(), 0.65).toArray(), point.toArray())
  }

  presentAkimbo() {
    const {body, holding, tamping, seam, correspondence, elections, advancement} = this.reading.akimbo
    const elected = elections[this.akimboElection]
    const course = this.akimboReverse ? correspondence.reciprocal : correspondence.forward
    const bar = this.akimboReverse ? seam.bar_course.pull : seam.bar_course.push
    const signed = points => points.map(point => this.native(point))
    const direction = this.akimboReverse ? "PULL · reciprocal Regard" : "PUSH · outward Regard"

    this.layer.add(stroke(signed(body.points), 0xd4b4ff, {closed: true}))
    this.layer.add(stroke(signed(seam.seat_line), 0xd4b4ff))
    this.layer.add(stroke(signed(seam.w_seam), 0x8ddfcc))
    this.layer.add(stroke(signed(holding.bar), 0x8ddfcc))
    this.layer.add(stroke(signed([course.from, course.toward]), 0xf7c776))
    this.layer.add(stroke(signed(bar.path), 0x83d8ba))
    if (elected) {
      this.layer.add(stroke(signed(elected.restored), 0x8ddfcc, {closed: true, dashed: true}))
      this.layer.add(stroke(signed(elected.corners), 0xf7c776, {closed: true}))
    }
    this.output.textContent = elected
      ? `${this.akimboElection === "left" ? "XT" : "YT"} prepared Pointing · ${elected.stations.join(" / ")} · ${direction} · no finite Cross`
      : `AKIMBO XT → Sacral → YT · ${direction} · both flaps withheld · U13 remains the appointed CENTER.`
    const {sweep, ...single} = elected ?? {}
    const signedSweep = this.akimboReverse ? sweep?.slice().reverse() : sweep
    const orderedTamping = this.akimboReverse
      ? {...tamping, before: tamping.after, after: tamping.before, axis: tamping.axis.map(value => -value)}
      : tamping
    this.planeDetail.textContent = JSON.stringify({
      body, seam, holding, tamping: orderedTamping, course, bar, elected: elected ? single : null, sweep: signedSweep, advancement
    }, null, 2)
  }

  presentTransverse() {
    const {across, rotary, through, upstanding} = this.reading.transverse
    const office = this.transverseOffice
    const signed = points => points.map(point => this.native(point))
    const returned = office === "return" || office === "through-back"
    const course = returned ? across.reciprocal : across.outward
    this.layer.add(stroke(signed(course.points), 0x8ddfcc))
    this.layer.add(stroke(signed([across.elected_half.from, across.elected_half.toward]), 0xf7c776))
    let reading = {course, elected: across.elected_half, opposite: across.opposite_half,
      monitor: across.monitor, oag: across.oag, upstanding}
    let output = `${course.office} · ${across.elected_half.radius.toFixed(2)} radius · ${across.span.toFixed(2)} span`

    if (office === "left" || office === "right") {
      const side = rotary.sides[office]
      this.layer.add(stroke(signed(side.entering), 0x8ddfcc, {closed: true, dashed: true}))
      this.layer.add(stroke(signed(side.rim), 0xf7c776, {closed: true}))
      reading = {course, rooming: rotary.rooming, rotarySource: rotary.source, prepared: side,
        installed: rotary.mounted_axes_and_degrees_of_freedom}
      output = `Prepared ${rotary.rooming} ${office.toUpperCase()} · ${side.angle}° · Table rim`
    } else if (office.startsWith("through")) {
      const section = through.sections.find(item => item.id === this.ribbon.value)
      if (!section) return
      const face = returned ? section.inside : section.outside
      this.layer.add(stroke(signed(section.ordered_section), 0xf7c776, {closed: true}))
      this.layer.add(stroke(signed(face.corners), 0xd4b4ff, {closed: true}))
      const {source, shortfall, archived_opening, compared_stock_thickness, historical_seventh_cut,
        seventh_receiver, required} = through
      reading = {course, source, section, face, archived_opening, compared_stock_thickness, shortfall,
        order: returned ? through.reciprocal : through.forward, historical_seventh_cut,
        seventh_receiver, required}
      output = `${returned ? "Reciprocal THROUGH" : "THROUGH"} · ${section.id} · ${shortfall.toFixed(3)} EX-TENT opening shortfall`
    }
    this.output.textContent = output
    this.planeDetail.textContent = JSON.stringify(reading, null, 2)
  }

  presentNinthCrossing() {
    const {chart, pinning, one, allocations, aperture, where, retained, reference_lines, body} =
      this.reading.ninth_crossing
    if (!pinning) {
      this.output.textContent = "COB PINNING held. The signed XT toward YT source is unavailable."
      this.crossingDetails.textContent = ""
      return
    }
    const choice = this.crossingElection ?? "return"
    const pretend = choice === "coincide"
    const continuation = pretend ? pinning.pretend_continuation : pinning.native_continuation
    const line = choice === "return" ? pinning.return : pinning.standing_from
    const coordinates = point => point.map(value => Number(value.toFixed(6))).join(", ")
    const signed = points => points.map(point => this.native(point))
    const axes = {
      plan: chart === "A" ? [0, 2] : [0, 1],
      elevation: chart === "A" ? [0, 1] : [0, 2],
      transverse: chart === "A" ? [2, 1] : [1, 2]
    }[this.crossingView.value]
    const view = point => coordinates(axes.map(axis => point[axis]))
    const local = point => body.akimbo.basis.map(axis =>
      axis.reduce((sum, value, index) => sum + value * (point[index] - body.akimbo.origin[index]), 0))
    this.layer.add(stroke(signed([line.from, line.toward]), 0x8ddfcc))
    this.layer.add(stroke(signed([continuation.from, continuation.toward]), 0xf7c776))
    this.layer.add(stroke(signed(aperture.near), 0xd4b4ff, {closed: true}))
    this.output.textContent = pretend
      ? `PRETEND coincidence at P, ${coordinates(pinning.p)}. Native terminal is ${pinning.native_endpoint_residual.toFixed(6)} EX-TENTS from P.`
      : choice === "return"
        ? "Returned to the actual HERE and OVER ACROSS references. No TURN from Regarding."
        : choice === "miss"
          ? "PRETEND COB miss. Read the independent finite Eye and Light outcomes below."
          : "Actual HERE and OVER ACROSS references shown separately. No TURN from Regarding."

    const miss = where?.pretend_miss?.rays
    const rayResult = (name, ray) => {
      const hit = ray?.hit ?? ray?.finite
      if (!hit) return `${name} has no registered finite intersection.`
      return `${name} ${hit.inside ? "inside" : "outside"} the face at signed parameter ${hit.parameter.toFixed(6)}.`
    }
    const lines = [
      `Chart ${chart}, ${this.crossingView.value}. P ${coordinates(pinning.p)}. Projected reading ${view(pinning.p)}.`,
      `Line from ${coordinates(line.from)} toward ${coordinates(line.toward)}. Length ${line.length.toFixed(6)} EX-TENTS. UP BY ${line.oag.up_by.toFixed(6)}. OUT BY ${line.oag.out_by.toFixed(6)}.`,
      `Continuation from ${coordinates(continuation.from)} toward ${coordinates(continuation.toward)}. P in Hip–Sacral coordinates ${coordinates(local(pinning.p))}.`,
      `Appointed ONE goes from ${coordinates(one.groundward)} toward ${coordinates(one.monitor_projected)}.`,
      `1.50 FOR HERE from ${coordinates(allocations.here.from)} toward ${coordinates(allocations.here.toward)}. 1.50 FOR OVER ACROSS toward ${coordinates(allocations.over_across.toward)}.`,
      `Near Aperture area ${aperture.area.toFixed(6)} square EX-TENTS. Ordered corners ${aperture.near.map(coordinates).join(" through ")}.`,
      rayResult("Eye", miss?.eye ?? reference_lines.regarding),
      rayResult("Independent Light", miss?.light ?? reference_lines.projectioning)
    ]
    const target = this.ninthTarget()
    if (target) lines.splice(1, 0, `Selected reference ${this.crossingTarget.selectedOptions[0].textContent}. Signed WHERE ${coordinates(target)}. Projected reading ${view(target)}.`)
    else lines.splice(1, 0, "Selected WHERE is held pending the authorized current authored source.")
    if (where) {
      this.layer.add(stroke(signed(where.corners), 0x8ddfcc, {closed: true, dashed: true}))
      const basis = where.basis.map(coordinates).join(" then ")
      const whereOffset = where.sacral_to_where.oag
      lines.push(`Prepared WHERE ${where.source_address}, address ${where.address?.join(", ") ?? "unregistered"}. Center ${coordinates(where.center)}. From the sacral comparison, UP BY ${whereOffset.up_by.toFixed(6)} and OUT BY ${whereOffset.out_by.toFixed(6)}. Orientation ${basis}. Body-relative ordered corners ${where.corners.map(point => coordinates(local(point))).join(" through ")}.`)
    }
    if (retained) {
      const writing = retained.writing ? coordinates(retained.writing) : "unregistered"
      lines.push(`Retained TURN ${retained.turn}. Filed Square corners ${retained.corners.map(coordinates).join(" through ")}. Writing origin ${writing}. Authored addresses ${retained.mark_count ?? "unregistered"}. Mounted receipt held.`)
    }
    this.crossingDetails.textContent = lines.join("\n")
  }

  ninthTarget() {
    const crossing = this.reading.ninth_crossing
    return this.crossingTarget.value === "fashioning" ? crossing.where?.center : crossing.pinning?.p
  }

  presentReseating() {
    const {prepared, acquired, clasped_purchase: clasped, body, correspondence, holding} =
      this.reading.reseating_purchase
    const office = this.reseatingOffice
    const filed = office === "purchase" || office === "reciprocal"
    const current = filed ? acquired : prepared
    const reciprocal = office === "reciprocal"
    if (filed && clasped) {
      const angle = reciprocal ? clasped.reverse_degrees : clasped.chart.signedDegrees
      const [from, toward] = [clasped.chart.fromHERE, clasped.chart.toward]
      const order = reciprocal ? [toward, from] : [from, toward]
      this.layer.add(stroke(order.map(point => this.native(point)), 0xf7c776))
      this.output.textContent = `${reciprocal ? "Reciprocal Regard of" : "Filed"} TURN ${clasped.turn}. Clasped Purchasing Angle ${Number(angle.toFixed(6))} degrees.`
      this.reseatingDetails.textContent =
        `${clasped.standing}. Signed origin ${from.join(", ")}. Axis ${clasped.chart.axis.join(", ")}. ` +
        `Ordered Table Toes ${clasped.ordered_toe_addresses.join(" then ")}. ` +
        "Mounted support and physical material receipt remain held. Reciprocal Regard adds no expenditure."
      return
    }
    if (!current) {
      this.output.textContent = "Purchasing is held. This Standing has no filed RE-STEP receipt."
      this.reseatingDetails.textContent = correspondence.required
      return
    }

    const format = value => Array.isArray(value)
      ? value.map(component => Number(component.toFixed(6))).join(", ")
      : "unregistered"
    const section = current.section
    const points = section.receiver.corners.map(point => this.native(point))
    const held = !filed && Boolean(this.appliance.context?.restep?.token)
    if (office !== "return") {
      this.layer.add(stroke(points, 0xf7c776, {closed: true}))
      if (section.toes.length === 2) this.layer.add(stroke(section.toes.map(point => this.native(point)), 0x8ddfcc))
      if (section.tail?.from && section.tail?.point) {
        const order = reciprocal ? [section.tail.point, section.tail.from] : [section.tail.from, section.tail.point]
        this.layer.add(stroke(order.map(point => this.native(point)), 0xd4b4ff))
      }
    }
    this.output.textContent = office === "return"
      ? "Returned to your own HERE. Receipt, budget and TURN remained in place."
      : filed
        ? `${reciprocal ? "Reciprocal Regard of" : "Filed"} TURN ${current.turn}. Ordinary Road Tail comparison. Clasped Purchase is unregistered here.`
        : `${held ? "Held" : "Prepared"} RE-SEATING affords Regard. Purchase awaits an eligible forward RE-STEP.`
    const angle = reciprocal ? section.reversed_degrees : section.signed_degrees
    const budget = held ? current.held_budget : current.budget
    const funded = budget?.stringing
    const reserve = budget?.chaining
    this.reseatingDetails.textContent = [
      `Own chart ${this.reading.chart}. Pocket ${current.pocket}. Address ${current.address?.join(", ") ?? "unregistered"}.`,
      `Holding from ${holding.rooming ?? "unregistered ROOMING"} toward Table ${format(holding.table)}. Both Pointings remain available for Regard.`,
      `Body-local Screen offset ${format(body.local_screen_offset)}. The opposed body position has an appointed 180° comparison. ${body.required}`,
      `Prepared Eye origin ${format(prepared.origin)}, direction ${format(prepared.direction)}. Prepared bearing ${prepared.bearing ?? "unregistered"} degrees. Exact physical Head viewpoint is held.`,
      `Head ${format(section.head.point)}. Tail ${format(section.tail?.point)}. Leading and trailing native marks ${section.toes.map(format).join(" through ") || "unregistered"}.`,
      `${filed ? "Filed" : "Prospective"} Tail-to-receiver angle ${angle == null ? "unregistered" : Number(angle.toFixed(6)) + " degrees"}. Axis ${format(section.receiver.axis)}. Receiver ${format(section.receiver.pivot)}. Physical connection held.`,
      `Stringing appointment ${funded?.appointment?.extent ?? "unregistered"} EX-TENTS. Developed Road ${funded?.road?.developed ?? "unregistered"}. Chord ${funded?.road?.chord ?? "unregistered"}. Physical issue, payout, gather and balance remain unregistered.`,
      `Chaining ${reserve?.reservation?.disposition ?? "unregistered"}. Physical allocation, use and securing remain unregistered. Reciprocal Regard adds no expenditure.`,
      `${correspondence.approaching_role}. ${correspondence.receiving_role}. ${correspondence.local_authorization}`
    ].join("\n")
  }

  presentSurvey() {
    const {chart, bodies, gallery, handle, rays, dispositions} = this.reading.gallery_handle
    const door = gallery.surveyed.find(row => row.id === this.galleryDoor.value)
    if (!door) return
    const office = this.surveyOffice
    const returned = office === "back" || office === "return"
    const path = returned ? door.reciprocal : door.outward
    const points = values => values.map(value => this.native(value))
    const format = point => point.map(n => Number(n.toFixed(6))).join(", ")
    const edge = [handle.ordered_line.from, handle.ordered_line.toward]
    const supplement = this.reading.cage_ray
    const rayCourse = supplement.ray.courses.find(row => row.address === door.id)
    const overlays = []

    if (office !== "return") {
      this.layer.add(stroke(points(path), 0xd4b4ff))
      this.layer.add(stroke(points(door.opening), 0x8ddfcc, {closed: true}))
      if (office === "cage") {
        overlays.push([supplement.cage.slate.corners, 0xd38ed8, true],
          [supplement.cage.aperture.corners, 0xf7c776, true],
          [supplement.longhouse.wall.corners, 0x8ddfcc, true],
          [supplement.longhouse.literal_near.corners, 0x9fc1ef, true])
      }
      if (office === "ray" || office === "back") {
        const direction = office === "back" ? rayCourse.toward_here : rayCourse.from_here
        overlays.push([direction, 0xd38ed8, false], [supplement.ray.seam, 0xf7c776, false])
      }
      for (const [line, color, closed] of overlays) this.layer.add(stroke(points(line), color, {closed}))
      if (office === "handle") {
        this.layer.add(stroke(points(edge), 0xf7c776))
        this.layer.add(stroke(points([handle.issuing_yt.from, handle.issuing_yt.toward]), 0xf7c776, {dashed: true}))
      }
    }
    this.drawSurvey(gallery, bodies, handle, chart, door, path, overlays)
    this.output.textContent = office === "return"
      ? "Returned to your own HERE. No TURN or material change."
      : office === "handle"
        ? "PRETEND Handle and issuing YT TOWARD YT. The retained terminal stays separate."
        : office === "ray"
          ? "Architectural TWO is the machine-side seam reference. The Human-directed Light return was withdrawn."
          : office === "cage"
            ? "Letter Cage through Slate and Longhouse AS Near Aperture. Mounted passage held."
            : `${door.id} · ${returned ? "Reciprocal toward HERE" : "From HERE toward the surveyed Door"} · ${door.angle_deg.toFixed(3)}° native bearing`
    const finite = rays.numerical_two.front.forward
    this.galleryDetails.textContent = [
      `Chart ${chart}, ${this.galleryView.value} view. ${door.id}. Ordered points ${path.map(format).join(" through ")}.`,
      `First point ${door.eye_to_first.toFixed(6)} and threshold ${door.eye_to_threshold.toFixed(6)} EX-TENTS from the seated Eye. Native inverse residual ${door.native_inverse_residual.toFixed(9)}.`,
      `Closest opposite survey ${door.nearest_opposite.id}. Bearing gap ${door.nearest_opposite.mismatch_degrees.toFixed(6)}°. Earlier flat-plan wedge ${door.nearest_legacy_wedge.index} is an angular comparison.`,
      `Both bodies have their own HERE and retain L → S → R, ZERO, Eye, Seat and Screen. Entering body-relative Screen ${format(bodies.a.screen_local)}. Opposed comparison ${format(bodies.b.screen_opposed)}.`,
      `Handle from ${format(handle.ordered_line.from)} toward ${format(handle.ordered_line.toward)}. Length ${handle.ordered_line.length.toFixed(6)} EX-TENTS. Appointed continuation from ${format(handle.issuing_yt.from)} toward ${format(handle.issuing_yt.toward)}.`,
      `Crossing toward Table placement at ${format(handle.placement.at_1_50)}, exactly 1.50 EX-TENTS from ${format(handle.placement.origin)}. The independent projected Footing purchase is ${format(handle.placement.distinct_footing_purchase)}.`,
      `Ray: “${rays.appointment}”. Architectural TWO retains its own finite face. Numeric two reaches ${format(rays.numerical_two.eye_at_two)}${finite ? `, ${finite.inside ? "inside" : "outside"} the named Near Aperture` : ""}. Architectural TWO retains the machine-side seam scope. The Human-directed Light return was withdrawn.`,
      ...this.describeCageRay(supplement, rayCourse, office, format),
      gallery.current_authorization, dispositions.unregistered, dispositions.purposeful
    ].join("\n")
  }

  describeCageRay({cage, longhouse, road, ray}, course, office, format) {
    if (office === "cage") {
      const filedOrder = road.order.join(", ")
      return [
        cage.relation,
        `Slate ${format(cage.slate.center)}. Cage opening ${format(cage.aperture.center)}, width ${cage.aperture.width.toFixed(4)}, height ${cage.aperture.height.toFixed(4)}. Grounded CENTER ${format(cage.machine_center)}, upright ${format(cage.upright)}. ${cage.required}`,
        `${longhouse.office}. Native Wall center ${format(longhouse.wall.center)}. Literal Near center ${format(longhouse.literal_near.center)}. NINTH Near center ${format(longhouse.ninth_near.center)}. ${longhouse.required}`,
        `Road ${road.phase}, TURN ${road.turn}. ${cage.retained_letter_count} civic Letter addresses and ${cage.curvature_intervals} reference curvature intervals. ${filedOrder ? `Authored addresses ${filedOrder}.` : "Awaiting an eligible authored Road receipt."}`
      ]
    }
    if (office !== "ray" && office !== "back") return []
    const returning = office === "back"
    const direction = returning ? course.toward_here : course.from_here
    const bearing = returning ? course.geometric_return_bearing : course.outward_bearing
    const order = returning ? ray.optical_order.reciprocal : ray.optical_order.from_here
    const hit = course.trial_two
    return [
      `${course.address} finite regarded Door. ${returning ? "Geometric return" : "Outgoing comparison"} ${direction.map(format).join(" toward ")}. Bearing ${format(bearing)}.`,
      `The return ${course.trial_two_on_return ? "reaches the finite TWO face" : "does not reach the finite TWO face"}${hit ? ` at signed parameter ${hit.parameter.toFixed(6)}` : ""}. Neutral Eye-to-SEAM distance ${ray.neutral_seam_distance?.toFixed(6) ?? "unregistered"} EX-TENTS.`,
      `${order.join(" then ")}. Independent Light origin ${format(ray.independent_light.origin)}. ${ray.required} Human-directed Light return ${ray.human_directed_light_return}.`
    ]
  }

  galleryDrawing() {
    const svg = (tag, attrs, label) => {
      const node = document.createElementNS("http://www.w3.org/2000/svg", tag)
      for (const [key, value] of Object.entries(attrs)) node.setAttribute(key, value)
      if (label) node.textContent = label
      this.galleryPlan.append(node)
    }
    const fitted = (values, axes, panel) => {
      const [x, y, direction] = axes
      const valuesX = values.map(point => point[x])
      const valuesY = values.map(point => point[y] * direction)
      const [left, right] = [Math.min(...valuesX), Math.max(...valuesX)]
      const [top, bottom] = [Math.min(...valuesY), Math.max(...valuesY)]
      const scale = Math.min((panel.width - 48) / Math.max(0.25, right - left),
        188 / Math.max(0.25, bottom - top))
      return point => [panel.left + panel.width / 2 + (point[x] - (left + right) / 2) * scale,
        136 + (point[y] * direction - (top + bottom) / 2) * scale]
    }
    const line = (values, project, color, closed = false) => svg(closed ? "polygon" : "polyline",
      {points: values.map(point => project(point).join(",")).join(" "), fill: "none", stroke: color, "stroke-width": 1.8})
    return {svg, fitted, line}
  }

  presentReciprocalGallery() {
    const {views, letter, local, relationship_terms: terms, order} = this.reading.reciprocal_gallery
    const {originator, viewer, role} = this.galleryPosition
    const destination = originator === "B" ? "A" : "B"
    const door = views[viewer].doors.find(row => row.id === this.galleryDoor.value)
    const section = letter.charts[viewer]
    const position = role === "originating" ? "from own HERE" : "regarding from the receiving HERE"
    const format = point => point?.map(value => Number(value.toFixed(6))).join(", ") ?? "unregistered"
    const head = views[viewer].prepared_head
    const tail = local.filed_tail
    const course = role === "originating" ? door.from_here : door.toward_here

    this.output.textContent = `Tuple Ship ${originator} toward ${destination} · Tuple Ship ${viewer} ${position} · ${door.id} · TURN ${local.turn}`
    this.galleryDetails.textContent = [
      `${views.A.label}. ${views.B.label}. The two plans share the fixed survey, jambs, Table, Crossing, Handle and filed receiver references.`,
      `${door.id} · ${door.source}. Ordered points ${course.map(format).join(" through ")}. The measured Door lies at ${door.extent_order[3].toFixed(2)} EX-TENTS from HERE.`,
      `ROUNDABOUT Regard pivots at ${format(door.roundabout.pivot)} on ${format(door.roundabout.axis)} through ${door.roundabout.signed_degrees.toFixed(6)}° and returns through ${door.roundabout.return_degrees.toFixed(6)}°. The surveyed jamb holds.`,
      `Registered locative prospects ${door.reception.native_prospects.join(", ") || "none"}. ${door.reception.reason}`,
      `Same Letter ${letter.glyph} · ${letter.id} · ${letter.interval.join(" through ")}. Marked edge ${section.marked_edge.map(format).join(" toward ")}. Signed handedness ${section.handedness.toFixed(6)}.`,
      `Near transverse Bearinging ${views[viewer].orientation.over_across.degrees}°. Separate outgoing material roll comparison ${views[viewer].orientation.roll.degrees}°. Both signed intermediate hands remain PRETEND. Fitted receiving face held.`,
      `RE-SEATING Head comparison for this owner's authored occasion, Eye ${format(head.origin)} toward ${format(head.target)}, bearing ${head.bearing ?? "unregistered"}°. ${tail ? `Filed Tail in current chart ${this.reading.chart} at ${format(tail.section.tail.point)} ALONGSIDE WITH. Purchasing Angle ${tail.section.signed_degrees.toFixed(9)}° at TURN ${tail.turn}.` : "Tail and Purchasing Angle await the separately guarded forward RE-STEP."}`,
      `${terms.join(" and ")} remain open for inquiry. Each owner uses the same ordinary native forward control in its own authenticated Holding.`
    ].join("\n")

    this.galleryPlan.replaceChildren()
    const {svg, fitted, line} = this.galleryDrawing()
    for (const [index, key] of order.entries()) {
      const view = views[key]
      const selected = view.doors.find(row => row.id === door.id)
      const axes = key === "A" ? [0, 2, 1] : [0, 1, 1]
      const left = index * 445
      const project = fitted(view.doors.flatMap(row => row.jamb).concat(
        [view.here.eye, view.fixed.table, view.fixed.crossing], view.fixed.handle),
      axes, {width: 445, left})
      svg("text", {x: left + 16, y: 22, fill: "#f0eadf"}, `Tuple Ship ${key} · own HERE`)
      svg("text", {x: left + 16, y: 42, fill: "#91beb0", "font-size": 13}, view.label)
      svg("line", {x1: left, y1: 0, x2: left, y2: 255, stroke: "#567d80"})
      for (const row of view.doors) {
        line(row.floor, project, "#567d80")
        line(row.jamb, project, "#91beb0", true)
        const [x, y] = project(row.from_here[2])
        svg("text", {x, y, fill: "#f0eadf", "font-size": 11}, row.id.slice(-2))
      }
      const fromHere = key === originator
      const signedPath = fromHere ? selected.from_here : selected.toward_here
      const highlight = key === viewer ? "#d4b4ff" : "#91beb0"
      line(signedPath, project, highlight)
      line(selected.roundabout.prepared_sightline_arc, project, "#f7c776")
      for (const receiver of view.fixed.receivers) line(receiver.corners, project, "#7098af", true)
      const marks = [[view.here.eye, "HERE"], [view.fixed.table, "Table"],
        [view.fixed.crossing, "Crossing"], [view.fixed.handle[0], "Handle"]]
      for (const [point, label] of marks) {
        const [x, y] = project(point)
        svg("circle", {cx: x, cy: y, r: 2.5, fill: "#f7c776"})
        svg("text", {x: x + 5, y: y - 4, fill: "#f7c776", "font-size": 10}, label)
      }
      const [endX, endY] = project(signedPath.at(-1))
      const [priorX, priorY] = project(signedPath.at(-2))
      const angle = Math.atan2(endY - priorY, endX - priorX) * 180 / Math.PI
      svg("path", {d: "M0 0L-8 -4L-8 4Z", transform: `translate(${endX} ${endY}) rotate(${angle})`, fill: highlight})
      const material = letter.charts[key]
      const [, right, up] = material.basis
      const uv = point => {
        const offset = point.map((value, axis) => value - material.origin[axis])
        const dot = basis => offset.reduce((sum, value, axis) => sum + value * basis[axis], 0)
        return [dot(right), dot(up)]
      }
      const original = material.face.map(uv)
      const reversed = material.detached_rolls["180"].face.map(uv)
      const extent = Math.max(0.01, ...original.concat(reversed).flat().map(Math.abs))
      const drawSection = ([x, y]) => [left + 401 + 24 * x / extent, 220 - 24 * y / extent]
      svg("rect", {x: left + 365, y: 180, width: 70, height: 70, rx: 4, fill: "#152c30", stroke: "#567d80"})
      svg("text", {x: left + 373, y: 193, fill: "#f0eadf", "font-size": 11}, `Letter ${letter.glyph}`)
      line(reversed, drawSection, "#7098af", true)
      line(original, drawSection, "#91beb0", true)
      line(material.marked_edge.map(uv), drawSection, "#f7c776")
      line(material.detached_rolls["180"].marked_edge.map(uv), drawSection, "#d4b4ff")
    }
    this.galleryPlan.setAttribute("aria-label", `Fixed Gallery plans for both HEREs. ${this.output.textContent}`)
  }

  drawSurvey(gallery, bodies, handle, chart, selected, path, overlays) {
    const perspective = this.galleryView.value
    const chartAxes = {
      A: {plan: [0,2,1], elevation: [0,1,-1], transverse: [2,1,-1]},
      B: {plan: [0,1,1], elevation: [0,2,1], transverse: [1,2,1]}
    }[chart][perspective]
    const bodyAxes = {plan: [0,2,1], elevation: [0,1,-1], transverse: [2,1,-1]}[perspective]
    const {svg, fitted, line} = this.galleryDrawing()
    this.galleryPlan.replaceChildren()
    this.galleryPlan.setAttribute("aria-label", "Signed surveyed Gallery and two separately rooted body comparisons")
    const geometry = gallery.surveyed.flatMap(row => [...row.floor, ...row.opening])
    const handleLine = [handle.ordered_line.from, handle.ordered_line.toward]
    const project = fitted([...geometry, ...handleLine, gallery.source_eye, ...overlays.flatMap(([line]) => line)], chartAxes, {left: 0, width: 430})
    svg("text", {x: 18, y: 24, fill: "#f0eadf"}, `Surveyed Gallery · ${perspective} · Chart ${chart}`)
    for (const [points, color, closed] of overlays) line(points, project, `#${color.toString(16)}`, closed)
    for (const row of gallery.surveyed) {
      line(row.floor, project, row.id === selected.id ? "#d4b4ff" : "#567d80")
      line(row.opening, project, "#91beb0", true)
      const [x, y] = project(row.threshold)
      svg("text", {x, y, fill: "#f0eadf", "font-size": 11}, row.id.slice(-2))
    }
    line(path, project, "#d4b4ff")
    line(handleLine, project, "#f7c776")
    for (const [name, model, left] of [["A", bodies.a, 430], ["B", bodies.b, 660]]) {
      const body = model.presented_landmarks
      const toBody = fitted(Object.values(body), bodyAxes, {left, width: 230})
      svg("text", {x: left + 20, y: 24, fill: "#f0eadf"}, `Tuple Ship ${name} · own HERE`)
      for (const [, a, b] of model.segments) {
        if (body[a] && body[b]) line([body[a], body[b]], toBody, "#91beb0")
      }
      const [x, y] = toBody(body.eye)
      svg("circle", {cx: x, cy: y, r: 3, fill: "#f7c776"})
    }
  }

  presentTerritories() {
    const {diameter, territories: {five, seven}, oag, chart} = this.reading.five_seven
    const format = point => point.map(value => Number(value.toFixed(6))).join(", ")
    const shown = diameter.both_views[chart]
    const interpretation = point => point.finite ? format(point.finite) : "ideal direction at infinity"

    this.output.textContent = `FIVE and SEVEN · Chart ${chart} · ordered Table diameter and invariant Crossing`
    this.galleryDetails.textContent = [
      `Table diameter ${format(diameter.from)} toward ${format(diameter.toward)}, return in the opposite order. Length ${diameter.length.toFixed(6)} EX-TENTS.`,
      `Vanishing from ${format(shown.vanishing_from.homogeneous)}, ${interpretation(shown.vanishing_from)}. Vanishing toward ${format(shown.vanishing_toward.homogeneous)}, ${interpretation(shown.vanishing_toward)}.`,
      `FIVE from Table ${format(five.from_table)} through TWO ${format(five.through_two)} and THREE ${format(five.through_three)}. Subsequent FOUR ${format(five.subsequent_four)}. SEVEN signed UP from THREE toward FOUR ${seven.three_toward_four.up.toFixed(6)} and from FOUR toward THREE ${seven.four_toward_three.up.toFixed(6)}.`,
      `Invariant FOR HERE ${oag.here.invariant.toFixed(2)} and FOR OVER ACROSS ${oag.over_across.invariant.toFixed(2)} EX-TENTS. Apparent from their shifted local references ${oag.here.trials.map(row => row.apparent.toFixed(2)).join(", ")} and ${oag.over_across.trials.map(row => row.apparent.toFixed(2)).join(", ")}.`,
      `The deliberate displaced reference returns a ${oag.displaced_control.wrong_fixed_origin_residual.toFixed(6)} EX-TENT mismatch when read as the fixed origin. Matching inverse residual ${oag.displaced_control.matching_origin_residual.toFixed(9)}.`
    ].join("\n")

    this.galleryPlan.replaceChildren()
    const {svg} = this.galleryDrawing()
    for (const [index, key] of ["B", "A"].entries()) {
      const view = diameter.both_views[key]
      const left = 445 * index
      const endpoints = view.endpoints.map(format)
      svg("text", {x: left + 20, y: 28, fill: "#f0eadf"}, `Tuple Ship ${key} · Table diameter`)
      svg("line", {x1: left + 52, y1: 94, x2: left + 393, y2: 94, stroke: "#8ddfcc", "stroke-width": 3})
      svg("path", {d: `M${left + 52} 94l11 -6v12zM${left + 393} 94l-11 -6v12z`, fill: "#8ddfcc"})
      svg("text", {x: left + 20, y: 118, fill: "#f0eadf", "font-size": 13}, endpoints[0])
      svg("text", {x: left + 296, y: 118, fill: "#f0eadf", "font-size": 13}, endpoints[1])
      svg("text", {x: left + 20, y: 153, fill: "#f7c776", "font-size": 13},
        `Ideal from ${format(view.vanishing_from.direction)} · toward ${format(view.vanishing_toward.direction)}`)
      svg("text", {x: left + 20, y: 201, fill: "#f0eadf", "font-size": 13},
        `FOR HERE ${oag.here.invariant.toFixed(2)} · FOR OVER ACROSS ${oag.over_across.invariant.toFixed(2)}`)
      svg("text", {x: left + 20, y: 225, fill: "#91beb0", "font-size": 13},
        `Apparent ${oag.here.trials.map(row => row.apparent.toFixed(2)).join(" · ")} EX-TENTS`)
    }
    this.galleryPlan.setAttribute("aria-label", "Table diameter in both views and apparent versus invariant Crossing extents")
  }

  presentAddresses() {
    const {authored, chart} = this.reading.five_seven
    const occurrence = authored[this.addressPhase.value]
    const addresses = occurrence?.addresses ?? []
    const option = this.authoredAddress.value
    this.options(this.authoredAddress, addresses.map(row => [row.address, `${row.address} · ${JSON.stringify(row.glyph)}`]), option)
    const selected = addresses.find(row => row.address === Number(this.authoredAddress.value))
    const status = this.appliance.context.restep
    const exactLock = status?.token && status.prepared?.draft_revision === occurrence?.term
    const format = point => point?.map(value => Number(value.toFixed(6))).join(", ") ?? "unregistered"

    this.addressPrevious.disabled = !selected?.predecessor
    this.addressNext.disabled = !selected?.successor
    this.output.textContent = `Authored addresses · Chart ${chart} · current TURN ${authored.turn}`
    this.addressStatus.textContent = selected
      ? `${occurrence.phase}, ${addresses.length} addresses. Previous ${selected.predecessor ?? "start"}. Address ${selected.address}. Next ${selected.successor ?? "end"}. ${selected.authored_head ? "Filed authored Head" : "Individual spatial point unregistered"}${selected.position ? " at " + format(selected.position) : ""}. Letter ${JSON.stringify(selected.glyph)}.`
      : "No addressed authored occurrence in this selected phase."
    this.galleryDetails.textContent = [
      authored.phase_reference,
      `File ${occurrence?.file?.label ?? "owner-local"} · ${occurrence?.file?.id ?? "unregistered"}. TERM ${occurrence?.term ?? "NIL"}. ${addresses.length} addresses / ${occurrence?.adjacency_count ?? 0} adjacencies. Current Cross ${exactLock ? "LOCKED" : "unlocked"}.`,
      occurrence?.head_view ? `Prepared Head Eye ${format(occurrence.head_view.origin)} toward ${format(occurrence.head_view.eye_target)}. Filed Tail and Purchase await the forward guard.` : "",
      occurrence?.tail ? `Retained TURN ${occurrence.turn}. Head ${format(occurrence.head.point)}. Separate terminal Tail ${format(occurrence.tail.point)}. Purchasing Angle ${occurrence.signed_angle.toFixed(9)}°.` : "",
      occurrence?.road?.shape ? `Developed Road ${occurrence.road.shape.developed.toFixed(9)}. Endpoint chord ${occurrence.road.shape.end_chord.toFixed(9)}. Reciprocal debit ${occurrence.reciprocal_debit}.` : ""
    ].filter(Boolean).join("\n")
    this.presentMaterialCourse(occurrence, selected, format)
    this.addressRows.replaceChildren(...addresses.map(row => {
      const tr = document.createElement("tr")
      if (row === selected) {
        tr.setAttribute("aria-current", "true")
        tr.classList.add("font-semibold")
      }
      for (const value of [row.predecessor ?? "start", row.address, row.successor ?? "end",
        row.authored_head ? "Filed Head" : "Authored order"]) {
        const cell = document.createElement("td")
        cell.textContent = value
        tr.append(cell)
      }
      return tr
    }))
  }

  presentMaterialCourse(occurrence, mark, format) {
    this.groundwardGallery.present(this.reading.groundward_gallery, occurrence, mark)
    this.curvedLeaves.present(this.reading.curved_leaves, occurrence, mark)
    this.fourPoints.present(this.reading.four_points, occurrence, mark)
    this.airinessDoll.present(this.reading.airiness_doll, occurrence, mark)
    this.toeCurvature.present(this.reading.toe_curvature, occurrence, mark)
    this.stagePlate.present(this.reading.stage_plate, occurrence, mark)
    this.materialCourse.replaceChildren()
    if (!mark) return
    const {chart, cage_ray: {cage, longhouse, ray}, reciprocal_gallery: gallery,
      gallery_handle: {handle}, five_seven: territory, reseating_purchase: {correspondence}} = this.reading
    const reverse = this.materialDirection.value === "reverse"
    const trial = reverse ? cage.center_reverse_trial : cage.center_upright_trial
    const loading = this.regard.loading
    // A matching glyph is insufficient. Never join a retained receipt to a
    // different draft revision or reuse a Cage reading signed in the other view.
    const elected = loading?.chart === chart && loading.mark?.identity === mark.identity &&
      loading.authored_revision === occurrence.term && loading.source_file.id === occurrence.file?.id &&
      loading.source_file.revision === occurrence.file?.revision ? loading : null
    const cageFace = elected && this.regard.cageReading.find(face => face.id === elected.cage_face)
    const section = elected?.shaft_comparison
    const interval = section?.interval
    const faceRows = [
      ["Slate", cage.slate, trial.slate],
      ["Upright Cage opening", cage.aperture, trial.cage],
      ["Screen", cage.screen_reference, trial.screen]
    ].map(([label, face, cut]) => `${label} · ${face.source} · ordered corners ${face.corners.map(format).join(" through ")} · signed normal ${format(face.normal)} · ` +
      (cut ? `finite ${cut.inside ? "interior" : "miss"} at UV ${format(cut.uv)} · signed parameter ${cut.parameter.toFixed(6)}.` :
        "no unique incidence on this signed line."))
    const stock = cage.clearance
    const [leaving, arriving] = reverse ? ["toward", "from"] : ["from", "toward"]
    const {five, seven} = territory.territories
    const push = reverse ? seven.four_toward_three : seven.three_toward_four
    const sight = reverse ? territory.diameter.both_views[chart].vanishing_from : territory.diameter.both_views[chart].vanishing_toward
    const ret = occurrence.tail
    const door = gallery.views[chart].doors.find(candidate => candidate.id === this.galleryDoor.value)
    const tail = ret ? `Head ${format(occurrence.head.point)} toward ${format(occurrence.head.toward)}; terminal Tail ${format(ret.point)} ALONGSIDE WITH at TURN ${occurrence.turn}; ${reverse ? "reversed " : ""}Purchasing Angle ${(reverse ? occurrence.return_angle : occurrence.signed_angle).toFixed(9)}° · ${occurrence.angle_source}. Filed receiver pivot ${format(occurrence.receiving.pivot)} and axis ${format(occurrence.receiving.axis)}.` :
      "Prepared Head is a separate comparison. Tail and Purchase are NIL until guarded RE-STEP."
    const rows = [
      ["Authored identity", `Chart ${chart} · address ${mark.address} · Letter ${JSON.stringify(mark.glyph)} · occurrence ${mark.identity}. ${occurrence.pocket ?? "Pocket unregistered"}.`],
      ["CUBICAL Letter Cage", cageFace
        ? `Selected occurrence matches ordered face ${elected.cage_face}, index ${elected.cage_index} · signed anchor ${format(cageFace.signed.anchor)} · tangent / transverse / normal ${cageFace.signed.basis.map(format).join(" / ")} · ${cageFace.source} · ${interval?.separated_by != null ? interval.separated_by.toFixed(9) + " EX-TENTS normal separation" : "finite contact unqualified"}. ${elected.refusal_detail}`
        : "First unsupported physical joint · this exact occurrence has no registered ordered Cage face and transverse frame in the selected phase. Use the native Cage Loading election when the source is eligible."],
      ["Slate → upright passage → Screen", `${reverse ? [...faceRows].reverse().join(" ") : faceRows.join(" ")} CENTER ${format(cage.machine_center)} along ${format(reverse ? cage.upright.map(value => -value) : cage.upright)}. A ${stock.ribbon_thickness.toFixed(3)} Ribbon in the ${stock.open_axial.toFixed(3)} comparison opening is short by ${stock.full_edge_excess.toFixed(3)} EX-TENT. This comparison supplies no mounted entry, exit or Screen contact for the Letter.`],
      ["Road and RE-SEATING", mark.position
        ? `This occurrence binds the filed computational Head at ${format(mark.position)} · ${mark.position_source}. Transverse Letter orientation is unregistered. ${tail}`
        : `This occurrence retains its authored order. A signed spatial binding and transverse frame for this address are unregistered. ${tail}`],
      ["FIVE, SEVEN and ONE Projectioning Crossing", `Table diameter ${territory.diameter.length.toFixed(2)} · ${format(territory.diameter[leaving])} → ${format(territory.diameter[arriving])} · ideal Vanishing direction ${format(sight.direction)}. FOR HERE ${territory.oag.here.invariant.toFixed(2)} and FOR OVER ACROSS ${territory.oag.over_across.invariant.toFixed(2)}. Prepared Table ${format(five.from_table)} · TWO ${format(five.through_two)} · THREE ${format(five.through_three)}. Signed THREE ↔ FOUR ${format(push.from)} → ${format(push.toward)}, UP ${push.up.toFixed(2)}. Loaded support remains unregistered.`],
      ["ONE Handle and Gallery Plan Door", door
        ? `Chart ${chart} · ${door.id} · signed ordered survey ${(reverse ? door.toward_here : door.from_here).map(format).join(" through ")}. Handle ${format(handle.ordered_line[leaving])} → ${format(handle.ordered_line[arriving])}; issuing YT ${format(handle.issuing_yt[leaving])} → ${format(handle.issuing_yt[arriving])}; retained terminal ${handle.retained_yt_offset.toFixed(9)} EX-TENTS from P. Prepared FIFTH ${format(five.prospective_five)}. Crossing→Table trial ${format(handle.placement.at_1_50)} and Footing ${format(handle.placement.distinct_footing_purchase)} have separate starts. ${door.reception.reason} The surveyed approach does not register this Letter’s transverse hand or load.`
        : "No signed Gallery Door selected."],
      ["Longhouse, SEVENTH S-E-A-M and reception", `Finite Longhouse Wall ${format(longhouse.wall.center)} and literal Near ${format(longhouse.literal_near.center)}. ${longhouse.required} ${ray.required} ${reverse ? correspondence.receiving_role : correspondence.approaching_role}. ${correspondence.required} ${reverse ? "First reverse obstruction · the selected Letter has no supported receiver-to-Longhouse fit." : "A common loaded section, supported Leading Toe Loops and mechanical RE-CLASPING remain unqualified."}`]
    ]
    if (reverse) rows.reverse()
    this.materialCourse.replaceChildren(...rows.map(([title, detail]) => {
      const item = document.createElement("li")
      const name = document.createElement("strong")
      name.textContent = title
      item.append(name, document.createTextNode(" · " + detail))
      return item
    }))
    if (mark.position) this.layer.add(marker(this.native(mark.position), 0xf7c776, 0.053))
  }

  present() {
    if (!this.ready()) return
    const {gallery, elevator, ribbon} = this.reading
    this.clearLayer()
    this.bunting.hidden = !["center", "groundward-course"].includes(this.mode)
    this.planeDetail.hidden = !["plane-register", "rail-corners", "circle-square", "akimbo", "transverse"].includes(this.mode)
    this.crossingDetails.hidden = this.mode !== "ninth-crossing"
    this.reseatingDetails.hidden = this.mode !== "reseating"
    const reciprocal = this.mode === "reciprocal-gallery"
    const territories = this.mode === "five-seven"
    const addresses = this.mode === "authored-addresses"
    this.galleryPlan.style.display = reciprocal || territories || this.mode === "survey" ? "" : "none"
    this.galleryDetails.hidden = !reciprocal && !territories && !addresses && this.mode !== "survey"
    this.addressReading.hidden = !addresses
    for (const button of this.panel.querySelectorAll('[data-tuple-action^="reciprocal-"][aria-pressed]')) {
      button.setAttribute("aria-pressed", reciprocal &&
        button.dataset.tupleAction === `reciprocal-${this.galleryPosition.originator}-${this.galleryPosition.viewer}`)
    }
    if (territories) {
      this.presentTerritories()
    } else if (addresses) {
      this.presentAddresses()
    } else if (reciprocal) {
      this.presentReciprocalGallery()
    } else if (this.mode === "survey") {
      this.presentSurvey()
    } else if (this.mode === "reseating") {
      this.presentReseating()
    } else if (this.mode === "ninth-crossing") {
      this.presentNinthCrossing()
    } else if (this.mode === "transverse") {
      this.presentTransverse()
    } else if (this.mode === "akimbo") {
      this.presentAkimbo()
    } else if (this.mode === "plane-register") {
      this.presentPlane()
    } else if (this.mode === "rail-corners") {
      this.presentRail()
    } else if (this.mode === "circle-square") {
      this.presentCircle()
    } else if (this.mode === "cubical") {
      this.presentCubical()
    } else if (this.mode === "groundward-course") {
      this.presentGroundwardCourse()
    } else if (this.mode === "center") {
      this.presentCenter()
    } else if (this.mode === "card") {
      const row = this.reading.cards[Number(this.card.value)]
      const move = this.move.value === "" ? null : row.controls[Number(this.move.value)]
      const paths = move?.paths ?? row.paths
      for (const path of paths) if (path.length > 1) this.layer.add(stroke(path, 0x8ddfcc))
      this.output.textContent = `Card ${row.name} · ${row.face.id || row.face.object} · ${row.face.course}` +
        ` · ${move?.label ?? "Filed face"} · opposite ${row.counterpart.id || row.counterpart.object}. ` +
        `Elected Card stays ${this.reading.cards[this.reading.state.card].name}.`
    } else if (this.mode === "glyph") {
      const glyph = this.reading.caging.glyphs.find(row => row.id === this.glyph.value)
      this.layer.add(stroke(glyph.boundary, 0xd4b4ff, {closed: true}))
      const interval = glyph.interval.map(value => value.toFixed(3)).join(" → ")
      this.output.textContent = `Filed Cage ${glyph.index} · ${glyph.letter} · ${glyph.word} · interval ${interval}. ` +
        "This prepared Cage carries no elected authored mark or Loading receipt."
    } else if (this.mode === "ribbon") {
      const selected = ribbon.sections.find(row => row.id === this.ribbon.value)
      const unmap = point => this.native(point)
      const order = ribbon.side_order[this.side]
      const strip = selected.open_strip
      const points = order.map(index => unmap(strip.vertices[index]))
      const normal = this.side === "inside" ? strip.inverse_normal : strip.normal
      const center = strip.vertices[0].map((_, i) => strip.vertices.reduce((sum, point) => sum + point[i], 0) / 4)
      const end = unmap(center.map((value, i) => value + normal[i] * 0.18))
      this.layer.add(stroke(points, 0xf5b0bf, {closed: true}))
      this.layer.add(stroke([unmap(center), end], 0xf5b0bf, {dashed: true}))
      this.output.textContent = `${strip.along.join(" → ")} · ${this.side} · ordered corners ${order.join(" → ")}. ` +
        `${ribbon.copper.standing}. The Crystal Ball envelope and exact Copper PIN plate remain held.`
    } else if (this.mode === "gallery") {
      const {flats} = gallery
      const door = this.surveyedDoor()
      this.layer.add(stroke(door.points.map(point => this.native(point)), 0xf3c583, {closed: true}))
      this.layer.add(stroke(flats.retained.native, 0x8ddfcc, {closed: true}))
      this.layer.add(stroke(flats.quarter_turn.native, 0x92b8f4, {closed: true}))
      this.layer.add(stroke(flats.prepared.native, 0xe4a9ee, {closed: true, dashed: true}))
      const dimensions = flats.retained.dimensions.map(value => value.toFixed(3)).join(" × ")
      const chords = flats.prepared.edge_chords.map(value => value.toFixed(3)).join(", ")
      this.output.textContent = `${door.id} · retained Flat ${dimensions} EX-TENT · prepared edge chords [${chords}]. ` +
        "The source corners retain order. A fitted Elevator-to-Door transfer and authored content mapping remain held."
    } else if (this.mode === "prepared") {
      const station = elevator.fixed_eye.stations[Number(this.prepared.value)]
      this.layer.add(stroke([this.native(elevator.fixed_eye.eye.regarded), this.native(station.point.regarded)], 0xa4c9ff))
      this.output.textContent = `Fixed Eye Regard ${station.index} · source station ${station.sample} · ` +
        `${station.degrees}° in the prepared order. The dense centerline retains its own addresses.`
    } else {
      const station = elevator.stations[Number(this.address.value)]
      this.layer.add(stroke(elevator.stations.map(row => row.a), 0xa4c9ff))
      this.layer.add(marker(station.a, 0xffdba5, 0.041))
      this.output.textContent = `Station ${station.index} · UP ${station.axial_a.toFixed(3)} · ` +
        `signed [${station.regarded.map(value => value.toFixed(3)).join(", ")}] · ` +
        `native developed ${station.developed.toFixed(3)} · placed chord ${station.chord.toFixed(3)}. ` +
        "Approach previews the viewpoint. Physical Elevator travel remains held."
    }
    const at = Number(this.address.value)
    const last = elevator.stations.length - 1
    const descends = elevator.stations[0].a[1] > elevator.stations[last].a[1]
    this.panel.querySelector("[data-tuple-action='up']").disabled = at === (descends ? 0 : last)
    this.panel.querySelector("[data-tuple-action='down']").disabled = at === (descends ? last : 0)
    this.panel.querySelector("[data-tuple-action='roundabout']").disabled =
      !elevator.signed_quarters.some(index => index > at)
    this.panel.dataset.mode = this.mode
    this.appliance.invalidate()
  }

  presentPlane() {
    const register = this.reading.planes
    const row = register.rows.find(item => item.id === this.plane.value)
    if (!row) return
    const native = point => this.native(point)
    if (row.corners.length > 1) this.layer.add(stroke(row.corners.map(native), 0x96d8cc, {closed: row.corners.length > 2}))
    if (row.origin) {
      const origin = native(row.origin)
      this.layer.add(marker(origin, 0xffdba5, 0.045))
      this.layer.add(stroke([native(register.frame.seated_comparator.origin), origin], 0xf8c180, {dashed: true}))
      if (row.normal) {
        const tip = native(row.origin.map((value, i) => value + row.normal[i] * 0.25))
        this.layer.add(stroke([origin, tip], 0xa4c9ff))
      }
    }
    const offset = row.relative_to_body?.translation.map(value => value.toFixed(3)).join(", ") ?? "unresolved"
    this.output.textContent = `${row.id} · ${row.standing} · seated comparison offset [${offset}] EX-TENTS. ` +
      `${row.corners.length} filed corners or bounds. ${row.exception.missing}`
    const grounding = register.grounding_registration
    const reference = {
      "grounded-HERE": "grounded_here",
      "constitutional:HERE": "inclined_reference"
    }[row.id]
    if (grounding && reference) {
      this.output.textContent += " Registered through the authenticated Groundward Folder."
      this.planeDetail.textContent = JSON.stringify({plane: row, grounding, reference}, null, 2)
    } else {
      this.planeDetail.textContent = JSON.stringify(row, null, 2)
    }
  }

  presentRail() {
    const rail = this.reading.planes.rail
    const candidate = rail.candidates.find(row => row.id === this.corner.value)
    const native = point => this.native(point)
    const path = this.railReverse ? [...candidate.path].reverse() : candidate.path
    const addresses = this.railReverse ? [...candidate.interval].reverse() : candidate.interval
    this.layer.add(stroke(rail.full.path.map(native), 0x596f85, {dashed: true}))
    this.layer.add(stroke(path.map(native), 0xa4c9ff))
    this.layer.add(marker(native(path.at(-1)), 0xffdba5, 0.045))
    for (const [corner, comparator] of [
      [candidate.candidate_corner, candidate.ground_corner_gap],
      [candidate.crossing_corner, candidate.crossing_corner_gap]
    ]) this.layer.add(stroke([native(corner), native(comparator.nearest)], 0xf4a8b8, {dashed: true}))
    this.output.textContent = `${addresses.join(" → ")} · Groundward plan gap ${candidate.ground_corner_gap.gap.toFixed(3)} · ` +
      `Crossing spatial gap ${candidate.crossing_corner_gap.gap.toFixed(3)} EX-TENTS. ` +
      "Signed comparison only. Occupied corner sweep remains held."
    this.planeDetail.textContent = JSON.stringify({
      direction: this.railReverse ? "reciprocal" : "forward",
      from: this.railReverse ? candidate.last : candidate.first,
      toward: this.railReverse ? candidate.first : candidate.last,
      candidate,
      remainder: rail.remainder,
      full_return: {height: rail.full.height_change, plan: rail.full.plan_return, closed: rail.full.reference_closed},
      missing: rail.required
    }, null, 2)
  }

  presentCircle() {
    const report = this.reading.planes
    const ground = report.rows.find(row => row.id === "grounded-HERE")
    const circle = report.interpolation
    const native = point => this.native(point)
    this.layer.add(stroke(ground.corners.map(native), 0x8ddfcc, {closed: true}))
    this.layer.add(stroke(circle.circle.map(native), 0xa4c9ff))
    for (const corner of ground.corners) this.layer.add(stroke([native(circle.center), native(corner)], 0xffdba5, {dashed: true}))
    this.output.textContent = `Groundward FOUR BY FOUR · filed circle radius ${circle.radius.toFixed(2)} · ` +
      `corner radius ${circle.corner_radius.toFixed(3)} EX-TENTS. ` +
      "2.00 is a comparison at the side centers. The existing helix repeats plan with a change in height."
    this.planeDetail.textContent = JSON.stringify(circle, null, 2)
  }

  presentCubical() {
    const {cubical: study} = this.reading
    const solid = study.cubical
    const axes = study.comparisons.find(item => item.axis === this.cubeAxis.value)
    const test = axes[this.cubeSide]
    const faceOrder = this.cubeSide === "reverse"
      ? [axes.toward_face, axes.from_face] : [axes.from_face, axes.toward_face]
    const native = point => this.native(point)

    for (const face of solid.faces) {
      const color = face.id === faceOrder[0] ? 0x8ddfcc : face.id === faceOrder[1] ? 0xffdba5 : 0xa4c9ff
      this.layer.add(stroke(face.corners.map(native), color, {closed: true}))
    }

    const from = new Vector3(...native(test.origin))
    const vector = new Vector3(...native(test.last.point)).sub(from)
    this.layer.add(new ArrowHelper(vector.clone().normalize(), from, vector.length(), 0xffdba5, 0.010, 0.006))
    this.output.textContent = `PRETEND ${solid.edge.toFixed(2)} EX-TENT through ${test.span.toFixed(2)} · ` +
      `${axes.axis} comparison · face ${faceOrder[0]} → ${faceOrder[1]} · ${solid.faces.length} faces, ` +
      `${solid.vertices.length} corners, ${solid.edge_count} edges. ` +
      `Centered: ${test.through ? "finite" : "refused"}. Off-center and swapped order: refused. ` +
      `Stock exceeds the axial opening by ${study.stock.full_edge_excess.toFixed(3)} EX-TENT. ` +
      "Installed axis, Hourglass waist and supported passage remain held."
  }

  presentGroundwardCourse() {
    const {cubical: study, center} = this.reading
    const native = points => points.map(point => this.native(point))
    this.layer.add(stroke(native(center.frames.machine.boundary), 0x8ddfcc, {closed: true, dashed: true}))
    this.layer.add(stroke(native([study.center, study.seated_datum]), 0xa4c9ff))
    this.layer.add(stroke(native(study.crossing.signed_circuit), 0xd4b4ff))

    for (const points of [study.collar.from_purchases, study.collar.toward_purchases]) {
      if (points) this.layer.add(stroke(native(points), 0xffdba5, {closed: true}))
    }
    for (const points of Object.values(study.collar.ordered_courses ?? {})) {
      this.layer.add(stroke(native(points), 0xf5b0bf, {dashed: true}))
    }
    drawBunting(this.bunting, {bunting: {curvature: {letters: center.bunting.letters}}}, [13, 18, 19])

    const {groundward, crossing, segmentationing} = study
    const folder = groundward.folder?.label || "no authorized Folder in this standing"
    const file = groundward.file?.label || "no current authorized File"
    this.output.textContent = `FROM DOWN UNDER · ${folder} · ${file}. ` +
      `Cup and Collar source faces · ${crossing.squares.length} Square offices · ` +
      `${crossing.intervals} intervals / ${crossing.positions.length} positions · ` +
      `${segmentationing.glyph_intervals} Cage glyphs toward Bunting. ` +
      "The recorded Folder supplies no spatial point. The common waist and authored material course remain held."
  }

  presentCenter() {
    const {center, chart} = this.reading
    const {frames, controls, paired, coil, bunting} = center
    const station = paired.stations[Number(this.centerStation.value)]
    const native = point => this.native(point)
    const path = station[this.centerSide].map(native)
    const centerline = new Vector3(...path[1]).sub(new Vector3(...path[0]))
    const endLine = new Vector3(...path[2]).sub(new Vector3(...path[1]))

    this.layer.add(stroke(frames.machine.boundary.map(native), 0x8ddfcc, {closed: true, dashed: true}))
    this.layer.add(stroke(station.offset_path.map(native), 0xf6be89, {dashed: true}))
    this.layer.add(marker(native(frames.machine.origin), 0x8ddfcc, 0.045))
    this.layer.add(marker(native(frames.seated.origin), 0xa4c9ff, 0.040))
    this.layer.add(new ArrowHelper(centerline.clone().normalize(), new Vector3(...path[0]), centerline.length(),
      0x8ddfcc, 0.11, 0.055))
    this.layer.add(new ArrowHelper(endLine.clone().normalize(), new Vector3(...path[1]), endLine.length(),
      0xa4c9ff, 0.11, 0.055))

    const selected = this.reading.caging.glyphs.find(row => row.id === this.glyph.value)?.index
    drawBunting(this.bunting, {bunting: {curvature: {letters: bunting.letters}}}, selected ? [selected] : [])
    const name = this.centerSide === "over" ? "UP OVER · OVER ACROSS" : "FROM DOWN UNDER · FROM HERE"
    const eye = frames.seated.origin.map(value => value.toFixed(3)).join(", ")
    const machine = frames.machine.origin.map(value => value.toFixed(3)).join(", ")
    this.output.textContent = `${name} · View ${chart} · seated (0,0) [${eye}] · Groundward (0,0) [${machine}]. ` +
      `Seated datum ${frames.seated_height.toFixed(3)} EX-TENT UP. ` +
      `Source station ${station.native_sample} · placed curvature ${coil.placed_curvature.toFixed(6)} · ` +
      `plan comparison ${coil.projected_curvature.toFixed(6)} EX-TENT⁻¹. ` +
      `${bunting.letters.length} ordered Bunting glyphs. ` +
      `Center comparison ${controls.center.forward_finite ? "inside" : "held"}, ` +
      `off-center comparison ${controls.off_center.forward_finite ? "inside" : "outside"}. ` +
      "The Human’s exact frame election, mounted relation and authored Bunting binding remain held."
  }

  surveyedDoor() {
    return this.reading.gallery.surveyed_doors.find(row => row.id === this.door.value)
  }

  native(point) {
    if (this.reading.chart === "A") return point
    // Use the same inverse carried by the source packet rather than moving the scene into Chart B.
    const basis = this.reading.frame
    const offset = point.map((value, i) => value - basis.origin[i])
    return basis.axes.map(axis => axis.reduce((sum, value, i) => sum + value * offset[i], 0))
  }

  restore() {
    if (this.entry) {
      this.appliance.model.view = this.entry
      this.entry = null
      this.appliance.invalidate()
    }
  }

  clearLayer() {
    discard(this.layer)
  }

  suspend(restore) {
    if (restore) this.restore()
    this.entry = this.reading = null
    this.clearLayer()
    this.controls.disabled = true
    this.bunting.hidden = true
    this.planeDetail.hidden = true
    this.crossingDetails.hidden = true
    this.reseatingDetails.hidden = true
    this.addressReading.hidden = true
    this.galleryPlan.style.display = "none"
    this.galleryDetails.hidden = true
    this.galleryPlan.style.display = "none"
    this.galleryDetails.hidden = true
    this.appliance.invalidate()
  }

  clear(restore) {
    this.suspend(restore)
    this.mode = this.side = this.centerSide = this.cubeSide = this.railReverse = null
    this.crossingElection = null
    this.authoredAddress.replaceChildren()
    this.addressRows.replaceChildren()
    this.materialCourse.replaceChildren()
    this.materialDirection.value = "forward"
    this.materialDetails.open = false
    this.curvedLeaves.clear()
    this.groundwardGallery.clear()
    this.fourPoints.clear()
    this.airinessDoll.clear()
    this.toeCurvature.clear()
    this.stagePlate.clear()
    this.addressStatus.textContent = ""
    for (const select of [this.card, this.move, this.door, this.address, this.ribbon, this.prepared, this.glyph, this.centerStation, this.cubeAxis, this.plane, this.corner]) select.replaceChildren()
    delete this.panel.dataset.mode
    this.state.textContent = this.output.textContent = this.planeDetail.textContent = ""
    this.crossingDetails.textContent = ""
    this.reseatingDetails.textContent = ""
    this.galleryDetails.textContent = ""
    this.galleryPlan.replaceChildren()
    this.galleryDetails.textContent = ""
  }
}
