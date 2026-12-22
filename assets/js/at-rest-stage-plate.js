import {marker, stroke} from "./at-rest-architecture"

const initial = () => ({
  plate: "plan", door: "ROOMING/01", pocket: "", course: "vertical", role: "teacher",
  regarding: "", extent: "1", turn: "", gaugeMark: false, pretendingBar: false
})
const number = n => n == null ? "NIL" : Number(n.toFixed(9))
const point = p => p?.map(number).join(", ") ?? "NIL"
const path = p => p.map(point).join(" → ")
const compare = value => value ? "HIT" : "MISS"
const lengths = mark => `chord ${number(mark?.chord)} · developed ${number(mark?.developed)} · entered ${number(mark?.entered)} EX-TENTS · ratio ${number(mark?.ratio)} · inverse entered ${number(mark?.inverse_entered)}`

export class AtRestStagePlate {
  constructor(tuple, panel) {
    this.tuple = tuple
    this.panel = panel
    this.views = {A: initial(), B: initial()}
    this.fields = Object.fromEntries(["plate", "door", "pocket", "course", "role", "regarding", "extent", "turn", "status", "reading", "diagram"]
      .map(key => [key, panel.querySelector(`[data-stage-${key}]`)]))
    tuple.appliance.listen(panel, "toggle", () => tuple.present())
    tuple.appliance.listen(panel, "change", ({target}) => {
      const key = target.dataset.stageChoice
      if (!key || !tuple.ready()) return
      const view = this.views[tuple.reading.chart]
      view[key] = target.value
      if (key === "door") view.pocket = ""
    })
    tuple.appliance.listen(panel, "click", event => {
      if (!tuple.ready()) return
      const action = event.target.closest("[data-stage-jump]")?.dataset.stageJump
      if (action) this.jump(action)
    })
    for (const [key, selector] of [["gaugeMark", "gauge-mark"], ["pretendingBar", "pretending-bar"]]) {
      const control = panel.querySelector(`[data-stage-${selector}]`)
      this.fields[key] = control
      tuple.appliance.listen(control, "click", () => {
        if (!tuple.ready()) return
        const view = this.views[tuple.reading.chart]
        view[key] = !view[key]
        tuple.present()
      })
    }
    tuple.appliance.listen(panel.querySelector("[data-stage-reset]"), "click", () => {
      if (!tuple.ready()) return
      this.views[tuple.reading.chart] = initial()
      tuple.present()
    })
  }

  clear() {
    this.views = {A: initial(), B: initial()}
    this.panel.open = false
    for (const field of ["status", "reading", "diagram"]) this.fields[field].replaceChildren()
  }

  jump(action) {
    const root = this.tuple.appliance.root
    const target = {
      rooming: "#at-rest-native-iii",
      near: "#at-rest-aperture",
      lock: "#at-rest-native-iii",
      apron: "#at-rest-understage",
      lesson: "[data-en-harbor]",
      gauge: "[data-tuple-airiness-doll]"
    }[action]
    const section = root.querySelector(target)
    if (!section || section.hidden) return
    for (let element = section; element && element !== root; element = element.parentElement)
      if (element.tagName === "DETAILS") element.open = true
    const focus = action === "near" ? section.querySelector("canvas") :
      action === "lock" ? section.querySelector('[data-native-iii="material-lock"]:not([hidden]),[data-native-iii="restep-accessible"]:not([hidden])') :
      null
    const destination = focus ?? section.querySelector(":scope > summary") ?? section
    destination.focus()
  }

  present(data, occurrence, mark) {
    if (!this.panel.open || !data) return
    const state = this.views[data.chart]
    const f = this.fields
    const {tuple} = this
    const {context, native} = tuple.appliance
    const door = data.stage.doors.find(item => item.id === state.door)
    const prospect = door?.prospects.find(pocket => pocket.id === state.pocket) ?? door?.prospects[0]
    const {prepared, elected_line: locked, acquired, pending_buttoning: pending} = context?.restep ?? {}
    const date = [locked?.pocket, locked?.draft_revision].filter(Boolean).join(" · ")
    if (!f.door.options.length)
      tuple.options(f.door, [["", "Withhold ROOMING comparison"], ...data.stage.doors.map(item => [item.id, item.id])], state.door)
    for (const key of ["door", "plate", "course", "role"]) f[key].value = state[key]
    const candidates = door?.prospects.map(item => [item.id, item.id]) ?? []
    const doorAddress = door?.id ?? "ROOMING withheld"
    if (f.pocket.dataset.rooming !== doorAddress) {
      tuple.options(f.pocket, candidates.length ? candidates : [["", "No signed native Pocketing"]], prospect?.id ?? "")
      f.pocket.dataset.rooming = doorAddress
    }
    f.pocket.value = prospect?.id ?? ""
    f.pocket.disabled = !prospect
    const guard = locked ? pending ? "LOCKED · confirmation pending" : "LOCKED · deliberate sweep available through native guard" :
      prepared ? "Prepared source · LOCK available through native guard" : "LOCK refused · no current prepared material source"
    const phase = JSON.stringify(acquired?.seventh_phase ?? null)
    f.status.textContent = `Chart ${data.chart} · ${doorAddress} · ${prospect?.id ?? (door ? "Pocketing refused" : "none selected")} · ${guard} · TURN ${data.turn}.`
    const selected = mark ? `Authenticated same source · File ${occurrence.file?.id ?? "NIL"} · revision ${occurrence.file?.revision ?? "NIL"} · TERM ${occurrence.term} · address ${mark.address} of ${occurrence.addresses.length} · reciprocal debit ${occurrence.reciprocal_debit ?? "NIL"}.` :
      "Owner-local File and occurrence await selection."
    const plan = [
      `Fixed Groundward hub ${point(data.stage.hub)} · NINTH ${point(data.ninth)} · Floor ${point(data.stage.floor.ground)} · roof ${point(data.stage.roof)}.`,
      `Seat ${point(data.seat)}, Sacral PITTONING ${point(data.sacral)}, ordered hips ${path(data.hips)}, bodily Eye ${point(data.eye)}. Camera controls retain a separate regard.`,
      `Surveyed ROOMING bearings ${data.stage.doors.map(row => row.id + " " + number(row.bearing_degrees) + "°").join(" · ")}.`,
      door ? `${door.id} · neighboring bearings ${number(door.sector.previous_spacing)}° / ${number(door.sector.next_spacing)}° · comparative sector ${number(door.sector.span)}°. ${door.sector.scope}.` : "ROOMING comparison withheld. No native election.",
      `Inherited elbows right ${point(data.elbows.right)}, left ${point(data.elbows.left)}. Right A / left B and U13 retain their own fitment inquiry. Signed transverse line ${path(data.fixed_reference)}.`,
      door && `Through Gallery Door ${path(door.from_here)} · finite comparison ${compare(door.finite?.inside)}. ${prospect ? `Pocketing ${prospect.id} UPON Situationing Stage · prepared signed center ${point(prospect.center)}.` : door.reception.reason}`,
      `The Roundabout Gallery supplies Door and Floor references. The particular Pocketing carries the Stage prospect. Mounted Stage transfer NIL. ${door?.source ?? ""}.`
    ]
    const documents = data.documents
    const computing = [
      "THIS ONE REAL REAL TERRESTRIAL COMPUTER FROM HERE · the device in current use. Native World point NIL.",
      `THIS ONE REAL PRETEND TERRESTRIAL COMPUTER FROM HERE · DOWN UNDER · filed mark ${point(data.computers.real_pretend?.point?.signed)}. Square Chair, Axle, Cylinder, Cushion and Mixing Region retain the Hamburger and RE-CLASPING office.`,
      `THIS ONE PRETEND PRETEND TERRESTRIAL COMPUTER FROM HERE · UP OVER ACROSS · filed mark ${point(data.computers.pretend_pretend?.point?.signed)}. Main Projectioning Thing furnishes WEDGING TOWARD HERE.`,
      `Grounding EN-Standing-Menting Folder · ${documents.folder?.label ?? "owner-local reference unavailable"}. Groundward EN-STANDING-MENTING Folder File carries antecedent registration.`,
      `TOWARD Standing Folder File carries the applicable ROOMING appointment. File File is the particular authorized resource revision. ${selected}`,
      `Grounded HERE ${point(data.frame.origin)} · Square, signed axes ${data.frame.axes.map(point).join(" / ")}. Appointed PRETEND ${number(data.cubical.edge)} CUBICAL ${point(data.cubical.center)}. The Folder and actual device receive no placement in that Square. Mounted PINNING NIL.`
    ]
    const near = [
      `${data.opening.source} · area ${number(data.opening.area)} EX-TENT² · Near ${path(data.opening.near)} · Far ${path(data.opening.far)}.`,
      `Eye finite Near ${compare(data.opening.eye?.finite?.inside)} · signed t ${number(data.opening.eye?.finite?.parameter)} · UV ${point(data.opening.eye?.finite?.uv)}. Human-directed Light closure stays withdrawn.`,
      `Preview ${doorAddress} / ${prospect?.id ?? "NIL"}. Actual elected source ${locked?.pocket ?? prepared?.pocket ?? native?.receipt?.pocket ?? "NIL"} · signed address ${point(locked?.address ?? prepared?.address)}. ${guard}. ${date}`,
      `Acquired receipt TURN ${acquired?.turn ?? "NIL"}. Recorded SEVENTH phase ${phase}. A structured phase stands apart from the voluntary Hailing Marble and its permission.`,
      `RE-CLASPING-able Hamburger · PRETEND and Hold → explicit LOCK → deliberate downward sweep or native equivalent → guarded confirmation. Misplaced, stale and ineligible attempts refuse; ordinary source selection is reversible.`,
      `RE-SOUNDING Cup · ${data.cup.locality} · invitation ${data.cup.invitation}, offered return ${data.cup.offered_return}, material receiving ${data.cup.material_receiving}. Actual placement, Rod custody and PENDING UN-BUTTONING retain their own qualifications.`
    ]
    const guidance = [
      `Whole guiding relation · standing UP ${path([data.guide.standing_up.from, data.guide.standing_up.toward])} · independent Eye ${point(data.eye)}.`,
      `Groundward plane normal ${point(data.guide.floor_normal)} · Near normal ${point(data.guide.near_normal)} · axis ${point(data.guide.candidate_axis)} · angle ${number(data.guide.unsigned_normal_angle)}°.`,
      `Historical local guide normal ${point(data.guide.historical_normal)}, angle to Near normal ${number(data.guide.historical_comparison_angle)}° in the detached comparison. Same-occurrence whole guide mounting NIL.`,
      `Two ordered Toes allow roll about their chord. A detached 90° roll moves the crown ${number(data.guide.toe_roll)} EX-TENTS. Direct Doll MISS ${number(data.guide.existing_doll_miss.margin)} EX-TENTS.`,
      "Inaugural PUFF furnishes possibility extent and a COB already standing ALONGSIDE WITH. XTI/YTI LOCK, exact Eye referent and Voicing binding await a signed source."
    ]
    const course = data.courses[state.course]
    const courses = [
      `Selected ${state.course === "vertical" ? "vertical helical" : "lateral Table-level image"} from one indexed Ring · ${course.source}.`,
      `Developed ${number(course.length)} EX-TENTS · ${course.crossings.length} tested finite face crossings in sampled segments. ${course.crossings.map(hit => hit.office + " " + hit.result.toUpperCase()).join(" · ") || "No segment-to-plane cut"}.`,
      `Other course ${number(data.courses[state.course === "vertical" ? "lateral" : "vertical"].length)} EX-TENTS in the same signed chart. Actual occupied over-head/side return and mounted RE-CLASPING NIL.`
    ]
    const l = data.reciprocal
    const lily = [
      "FOUR TOWARD THREE TOWARD THREE TOWARD FOUR — OVER ACROSS — FOUR TOWARD THREE TOWARD THREE TOWARD FOUR.",
      `Same-direction Lily dot ${number(l.directions_dot)} · opposed control ${number(l.opposed_dot)}. Paired historical sample addresses ${l.historical.map(row => row.addresses.join("→")).join(" / ")}. Workshop endpoint gap ${number(l.gap)} in its source units. Placed Pad pointing ${l.pads.map(pad => point(pad.pointing)).join(" / ")}.`,
      `Bar ${path(l.bar)} · signed FROM ${point(l.bar_direction)}, reverse ${point(l.bar_reverse)}. Paired .28 / .28, TWO .14 and SEVEN / TWO retain developing offices. Sqrt(8) ${number(l.distinct_diagonal)} stands separately.`,
      `${l.phrase}. Filed paired texts ${l.filed_for} and ${l.filed_four}. Their Letter order is distinct. Sixteen centered intervals retain 17 addresses. Physical face-local and Bar-to-letter Resolutioning NIL.`,
      `XXV synthetic common Screen line ${l.separate_screen_line.extent} EX-TENTS, area ${l.separate_screen_line.area}, normals ${number(l.separate_screen_line.normals_degrees)}° apart. Rail, R29 YT append and FOR/FOUR retain their sources.`
    ]
    const lesson = [
      state.role === "teacher" ? "Furnishing Traversaling · Teacher fashions and appoints a Lesson from own HERE." :
        "Traversaling Furnishing · Student voluntarily regards an appointed Lesson from own HERE.",
      selected,
      `Current comparison chart ${data.chart}, Door ${doorAddress}, prospective Pocketing ${prospect?.id ?? "NIL"}. Either authenticated Tuple Ship may hold either office. A signed chart has no authority over another owner.`,
      "The existing Observationing Harbor and private Hailing can furnish an authorized source. RE-SEATING, Billboard Regarding, Taking, Receiving and return have separate authorities. The preview records no offer, acquisition or debit."
    ]

    const study = data.pretending
    const marks = study.marks
    const centers = study.centers
    const purchasing = study.purchases.find(item => item.door === door?.id)
    const cut = purchasing?.finite_extrapolation
    const five = study.five.courses.find(item => item.door === door?.id)
    const monitor = study.monitor_reference
    const regarding = monitor.regardings.find(row => String(row.address) === state.regarding)
    const radial = regarding?.extents.find(row => String(row.length) === state.extent)
    const turns = data.turn_references
    const retained = turns.find(row => String(row.turn) === state.turn)
    const withhold = ["", "Withhold comparison"]
    if (!f.regarding.options.length)
      tuple.options(f.regarding, [withhold, ...monitor.regardings.map(row => [row.address, `Monitor ${row.address}`])], state.regarding)
    const turnChoices = [withhold, ...turns.map(row => [row.turn, `TURN ${row.turn} · ${row.file.id}`])]
    if (turnChoices.map(([, label]) => label).join("\n") !== Array.from(f.turn.options, option => option.text).join("\n"))
      tuple.options(f.turn, turnChoices, state.turn)
    for (const key of ["regarding", "extent", "turn"]) {
      f[key].closest("label").hidden = state.plate !== (key === "turn" ? "lesson" : "pretending")
      f[key].value = key === "turn" ? String(retained?.turn ?? "") : state[key]
    }
    f.extent.disabled = !regarding
    lesson.push(retained
      ? `Own verified TURN ${retained.turn} FROM ${retained.predecessor} · File ${retained.file.id} · revision ${retained.file.revision} · TERM ${retained.term} · signed RE-STEP ${retained.occurrence} · owner-local Tail (${point(retained.tail)}).`
      : `Own filed RE-STEP comparison withheld. ${turns.length} signed owner-local reference(s) available.`)
    for (const key of ["gaugeMark", "pretendingBar"]) {
      f[key].hidden = state.plate !== "pretending"
      f[key].setAttribute("aria-pressed", String(state[key]))
    }
    const gaugeMark = state.gaugeMark ? study.gauge.section[0] : null
    const references = [
      `Seated Groundward G (${point(centers.seat_ground)}) · Monitor W (${point(centers.monitor)}) · W projected Groundward (${point(centers.monitor_ground)}). Separation ${number(centers.separation)} EX-TENTS.`,
      `Eight regular PRETEND Ring points at radius ${centers.ring_radius}, distinct from eight surveyed ROOMINGS. Ring distances to projected W ${centers.ring.map(row => number(row.monitor_distance)).join(" / ")} EX-TENTS.`,
      `Independent Bar center (${point(centers.bar_center)}) · radius ${centers.bar_radius} · plane axes ${centers.bar_axes.map(point).join(" / ")}. Native Seating and NINTH S-E-A-M stay fixed.`,
      purchasing && `${doorAddress} · signed Post foot (${point(purchasing.post)}) · nearest regular Ring ${String(purchasing.nearest_ring).padStart(2, "0")} at ${number(purchasing.nearest_gap)} EX-TENTS. Post radius ${number(purchasing.ground_distance)}. O2→O3 mounting held.`
    ]
    const pretending = [
      ...references,
      `Eight Regardings CENTER at Monitor W. Bodily Eye (${point(monitor.eye)}) · rise ${number(monitor.elevation)} EX-TENT · seated elevation ${number(monitor.degrees)}°. The live first-touch OFFSET retains its own finite face and UV.`,
      radial ? `Monitor ${regarding.address} · ${radial.length} EX-TENT radial reference · centerward (${point(radial.toward)}) → W (${point(monitor.center)}) → outward (${point(radial.out)}). Exact inverse reverses those three addresses.` :
        "Monitor radial comparison withheld.",
      regarding && `Separate finite civic face comparison · point (${point(regarding.screen.point)}) · UV (${point(regarding.screen.uv)}) · ${compare(regarding.screen.inside)}.`,
      five && `${doorAddress} · Post through structural FIVE (${point(study.five.center)}) · plan bearing ${number(five.plan.bearing)}° and run ${number(five.plan.run)} · Groundward pin R${five.pin} through Door toward Center HERE: ${path(five.forward)}. Door toward pin ${number(five.groundward.elevation)}° · pin toward Door ${number(five.upper.elevation)}°. Straight pin–HERE finite Door ${compare(five.straight.inside && five.straight.parameter > 0 && five.straight.parameter < 1)}. Mounted support held.`,
      `Proposed Detent order · furnishing ${study.detent_reference.furnishing.join(" → ")} · traversaling ${study.detent_reference.traversaling.join(" → ")}. Calibration stations ${study.detent_reference.stations.join(" → ")}. Native Hailing still requires its own elected source and RE-STEP.`,
      `Same seated NINTH S-E-A-M ${path(study.fixed_seam)}. Doll housing (${point(study.doll.from)}) retains its own source ${study.doll.support_source}. Mounted Doll transfer NIL.`,
      `OAG · ${study.gauge.source} · signed filed section ${path(study.gauge.section)}. ${study.gauge.fixed}. Prepared FIVE Screen controls ${study.gauge_control.map(row => row.result.toUpperCase() + " " + number(row.margin)).join(" / ")} EX-TENTS.`,
      `PRETENDING FOR PRETENDING · ${gaugeMark ? "offered reference mark (" + point(gaugeMark) + ")" : "Gauge mark withheld"}. ${selected} Actual same-occurrence OAG mark and residual unavailable.`,
      `Standing COB Mark · tip (${point(marks.cob.tip)}) from (${point(marks.cob.point)}) · ${marks.cob.pointer_elected ? "elected pointing" : "native standing reference"} · ${marks.cob.source}. The filed Gauge endpoint and the entered acquired reading have their own sources.`,
      `Human Bar Mark · ${state.pretendingBar ? "comparison elected" : "comparison withheld"} · grip (${point(marks.bar.grip)}) · signed station ${number(marks.bar.station)} · ${marks.bar.lock} lock · TURN ${marks.bar.preceding} · ${lengths(marks.bar.measure)}.`,
      marks.acquired
        ? `Acquired Gauge · TURN ${marks.acquired.identity.turn} · receipt terminal (${point(marks.acquired.terminal)}) · ${lengths(marks.acquired.measure ?? marks.acquired)}. Gauge entered extent belongs to its separate native election. Same-occurrence Bar/Gauge join held.`
        : "Acquired Gauge awaits a qualified owner-local TURN. Same-occurrence Bar/Gauge join held.",
      purchasing && (cut
        ? `Detached CR-170 Tail extension · finite forward Door cut at t ${number(cut.parameter)}, (${point(cut.entry)}). Pointer to Post ${number(cut.pointer_length)} EX-TENTS · down ${number(cut.down)}, horizontal ${number(cut.horizontal)} · ${number(cut.from_down_degrees)}° from down · departure ${number(cut.departure_from_45)}° · turn to up ${number(cut.turn_to_upward_post)}°. Mounted RODDING held.`
        : `${doorAddress} · finite forward Tail extrapolation refused in the same detached specimen.`),
      `Station 24 native Pan refuses occupied passage at signed margin ${number(study.station_24.margin)}. Separate fixed-SIX ${study.bar.source} and authored addresses retain distinct sources.`,
      `TWO prepared Groundward HALVES ${path(study.two_halves.points)} · developed ${number(study.two_halves.developed)} EX-TENT · endpoint chord ${number(study.two_halves.chord)}. An actual first-touch join to the SEVENTH remains held.`,
      state.pretendingBar
        ? `27 TO 24 · PRETEND Bar ${study.bar.return.join(" → ")} · ${path(study.bar.points.slice().reverse())}. Three sampled chords ${number(study.bar.sampled_length)} EX-TENTS · circular measure ${number(study.bar.circular_length)} EX-TENTS. The ONE interpolationing appointment and same-occurrence Bar carrying remain unbound.`
        : "27 TO 24 · PRETENDING Bar withheld.",
      `Native interpolation · current prepared ${number(prepared?.prepared_fraction)} · retained receipt election ${number(acquired?.seventh_phase?.prepared)} · actual carried ${number(acquired?.seventh_phase?.carried)}. These phase fields carry no exact Bar binding.`,
      `Gauge Seat-back ${number(study.remainders.seat_back?.length)} EX-TENT · signed entry/exit ${point(study.remainders.seat_back?.forward)}, inverse ${point(study.remainders.seat_back?.inverse)} · extended Table plane t ${number(study.remainders.table_plane_parameter)}. SEVENTH departure ${number(study.remainders.seventh_departure)}° from 45°.`,
      `SEVENTH · paired Detent witnesses unavailable. First receipt NIL · second receipt NIL · same-occurrence closure NIL · Tone unavailable. PRETENDING FOR REAL goes through the existing qualified RE-STEP guard.`
    ]
    const assets = {plan: [...plan, ...references], computing, near, guide: guidance, courses, lily, lesson, pretending}
    f.reading.textContent = assets[state.plate].filter(Boolean).join("\n")
    this.draw(state, data, door, prospect, course, regarding, radial, five)
  }

  draw(state, data, door, prospect, course, regarding, radial, five) {
    const {layer, appliance} = this.tuple
    const native = p => this.tuple.native(p)
    const line = (points, color, options) => layer.add(stroke(points.map(native), color, options))
    const dot = (at, color) => layer.add(marker(native(at), color, .06))
    if (["plan", "pretending"].includes(state.plate)) {
      for (const row of data.stage.doors) {
        line(row.floor, 0x718f98, {closed: true})
        line([data.stage.hub, row.from_here[2]], row === door ? 0xefbd79 : 0x678886)
      }
      if (door) line(door.jamb, 0xebc28c, {closed: true})
      if (prospect) line(prospect.corners, 0x83d8ba, {closed: true})
      this.plan(data, door, prospect, native, state.plate === "pretending" ? {radial, five} : {})
    } else this.fields.diagram.replaceChildren()
    this.fields.diagram.style.display = ["plan", "pretending"].includes(state.plate) ? "" : "none"
    if (state.plate === "computing") {
      for (const key of ["real_pretend", "pretend_pretend"]) {
        const entry = data.computers[key]?.point?.signed
        if (entry) dot(entry, 0xedbc82)
      }
      line(data.frame.boundary, 0x83d8ba, {closed: true})
    }
    if (["near", "guide", "courses"].includes(state.plate)) {
      for (const face of [data.opening.near, data.opening.far]) line(face, 0x83d8ba, {closed: true})
      if (data.opening.eye?.finite) dot(data.opening.eye.finite.point, 0xf39a89)
    }
    if (state.plate === "guide") {
      line(data.frame.boundary, 0xa798d3, {closed: true})
      line([data.guide.standing_up.from, data.guide.standing_up.toward], 0xefbd79)
    }
    if (state.plate === "courses") line(course.path, 0xefbd79, {dashed: true})
    if (state.plate === "lily") {
      for (const pad of data.reciprocal.pads) {
        dot(pad.point, 0xefbd79)
        const toward = pad.point.map((value, i) => value + .35 * pad.pointing[i])
        line([pad.point, toward], 0xefbd79)
      }
      line(data.reciprocal.bar, 0x83d8ba)
    }
    if (state.plate === "pretending") {
      if (radial) line([radial.toward, data.pretending.monitor_reference.center, radial.out], 0x83d8ba)
      if (regarding) dot(regarding.screen.point, 0x83d8ba)
      if (five) line(five.forward, 0xefbd79, {dashed: true})
      line(data.pretending.fixed_seam, 0x83d8ba)
      line(data.pretending.two_halves.points, 0xc3a9e4, {dashed: true})
      if (state.pretendingBar) {
        const ordered = data.pretending.bar.points.slice().reverse()
        line(ordered, 0xf3c68b)
        dot(ordered[0], 0xf3c68b)
      }
      line(data.pretending.gauge.section, 0x95bcde, {dashed: true})
      if (state.gaugeMark) dot(data.pretending.gauge.section[0], 0x95bcde)
      dot(data.pretending.marks.cob.tip, 0xf3c68b)
      if (state.pretendingBar) dot(data.pretending.marks.bar.grip, 0x95bcde)
      const purchase = data.pretending.purchases.find(item => item.door === door?.id)
      if (purchase?.finite_extrapolation) line([purchase.finite_extrapolation.entry, purchase.post], 0xefbd79, {dashed: true})
    }
    if (state.plate === "lesson" && door) line(state.role === "teacher" ? door.from_here : door.toward_here, 0x95bcde)
    for (const at of [data.seat, data.sacral, ...data.hips]) dot(at, 0xc3a9e4)
    appliance.invalidate()
  }

  plan(data, door, prospect, native, {radial, five}) {
    const svg = this.fields.diagram
    const rows = data.stage.doors.flatMap(row => row.floor.map(native))
    const dimensions = [0, 2].map(axis => {
      const values = rows.map(row => row[axis])
      return [Math.min(...values) - .5, Math.max(...values) + .5]
    })
    const scale = Math.min(510 / (dimensions[0][1] - dimensions[0][0]), 250 / (dimensions[1][1] - dimensions[1][0]))
    const layoutCenter = dimensions.map(([low, high]) => (low + high) / 2)
    const view = p => {
      const [x, , z] = native(p)
      return [280 + scale * (x - layoutCenter[0]), 145 + scale * (z - layoutCenter[1])]
    }
    const shape = (name, attrs) => {
      const node = document.createElementNS("http://www.w3.org/2000/svg", name)
      for (const [key, value] of Object.entries(attrs)) node.setAttribute(key, value)
      svg.append(node)
      return node
    }
    svg.replaceChildren()
    const hub = view(data.stage.hub)
    for (const row of data.stage.doors) {
      const hit = row === door
      const at = view(row.from_here[2])
      const color = hit ? "#f3c68b" : "#84adad"
      shape("polygon", {points: row.floor.map(p => view(p).join(",")).join(" "),
        fill: hit ? "#425a55" : "#23373c", stroke: color, "stroke-width": 1.2})
      shape("line", {x1: hub[0], y1: hub[1], x2: at[0], y2: at[1], stroke: color})
      shape("text", {x: at[0], y: at[1] - 6, fill: color, "font-size": 12,
        "text-anchor": "middle"}).textContent = row.id.slice(-2)
    }
    const centers = data.pretending.centers
    const orientedRing = centers.ring.map(row => view(row.point).join(",")).join(" ")
    shape("polygon", {points: orientedRing, fill: "none", stroke: "#c3a9e4", "stroke-dasharray": "3 4"})
    for (const row of centers.ring) {
      const [x, y] = view(row.point)
      shape("text", {x: x + 5, y: y - 5, fill: "#d5c3ec", "font-size": 10}).textContent = `R${row.address}`
    }
    for (const [label, at] of [["G", centers.seat_ground], ["W↓", centers.monitor_ground]]) {
      const [x, y] = view(at)
      shape("circle", {cx: x, cy: y, r: 5, fill: "#c3a9e4"})
      shape("text", {x: x + 7, y: y + 10, fill: "#d5c3ec", "font-size": 12}).textContent = label
    }
    if (radial) {
      shape("polyline", {points: [radial.toward, centers.monitor, radial.out].map(p => view(p).join(",")).join(" "),
        fill: "none", stroke: "#86e5c4", "stroke-width": 2, "data-monitor-radial": radial.length})
    }
    if (five) {
      shape("line", {x1: view(five.post)[0], y1: view(five.post)[1],
        x2: view(data.pretending.five.center)[0], y2: view(data.pretending.five.center)[1],
        stroke: "#f3c68b", "stroke-dasharray": "4 3"})
      const [x, y] = view(five.forward[0])
      shape("circle", {cx: x, cy: y, r: 4, fill: "#f3c68b", "data-groundward-pin": five.pin})
    }
    if (prospect) {
      shape("polygon", {points: prospect.corners.map(p => view(p).join(",")).join(" "),
        fill: "none", stroke: "#86e5c4", "stroke-width": 2})
    }
    for (const [at, color] of [[data.stage.hub, "#8adfcb"], [data.seat, "#c3a9e4"], [data.ninth, "#f3c68b"]]) {
      const [x, y] = view(at)
      shape("circle", {cx: x, cy: y, r: 4, fill: color})
    }
  }
}
