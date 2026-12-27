import {mountGalleryFlooring} from "./gallery_flooring.js"
import {mountFivePocketing} from "./five_pocketing.js"
import {mountFiveBend} from "./five_bend.js"
import {mountSurveyRegarding} from "./survey_regarding.js"
import {mountCageRegarding} from "./cage_regarding.js"
import {renderRestepFraming} from "../../restep-framing.js"
import {mountFiveComparison} from "../../five-purchase-comparison.js"
import {add, dot, look, scale, subtract} from "./renderer.js"
import {dimensionalRenderer} from "./dimensional_renderer.js"
import {contactTimeline, drawContacts} from "./pivot_contacts.js"
import {pick} from "./inspection.js"
import {turnAbout} from "./aperture.js"
import {renderZeroI} from "../../zero-i.js"

const format = value => Number(value.toFixed(6)).toString()
const point = vector => vector.map(format).join(", ")
const fx = value => Number(value.toFixed(6))

function affine(frame, chart, source) {
  if (chart === "A") return {signed: source, residual: 0}
  const delta = subtract(source, frame.native)
  const signed = add(frame.table, frame.table.map((_, i) =>
    frame.basis.reduce((sum, axis, j) => sum + axis[i] * delta[j], 0)))
  const coordinates = frame.basis.map(axis => dot(axis, subtract(signed, frame.table)))
  return {signed, residual: Math.hypot(...subtract(source, add(frame.native, coordinates)))}
}

export function mountDimensional(host, request) {
  const data = JSON.parse(host.dataset.dimensional)
  const get = name => host.querySelector("[data-" + name + "]")
  const buttons = key => [...host.querySelectorAll("button[data-" + key + "]")]
  const canvas = get("world")
  const controller = new AbortController()
  const on = (node, name, callback) => node.addEventListener(name, callback, {signal: controller.signal})
  if (data.quadrangling) mountQuadrangling(data.quadrangling, data.conjoint_local, get, on)
  const datums = new Map(data.datums.map(datum => [datum.id, datum]))
  const through = data.throughing
  if (data.five_comparison) mountFiveComparison(get("five-comparison"), data.five_comparison, (chart, reply) => {
    request({...data.access, action:"five-comparison", chart, face: data.five_comparison.face, revision: data.digest,
      comparison_revision: data.five_comparison.workshop.revision},
      result => reply(result?.admitted === true))
  })
  const findTrial = id => through.trials.find(trial => trial.id === id)
  const contactCanvas = get("contacts")
  const contactReturn = get("contact-return")
  const contactStatus = get("contact-status")
  let priorContact = null
  let selectedContact = null
  let animation = null
  let previewFrame = null
  let contactRequest = 0
  const station = get("station")
  for (const row of through.stationings) station.add(new Option(row.id, row.id))
  const signedPath = (row, direction) => direction === "reverse" ? row.reverse : row.forward
  const defaultRef = {from: "seat", toward: "table", chart: "A"}
  let reference = defaultRef
  let previous = null
  let layer = "table", view = "overview", condition = "before"
  let drawing, rendered, renderedState
  let stationReading = null
  const sceneReturns = new Map()
  let sceneFrame = null
  let compareFrame = false
  const openingPivot = {angle:0, bearing:0, distance:3, section:false}
  let pivot = openingPivot
  let pivotLexeme = {angle:"0", bearing:"0"}
  let pivotFocus = null
  const write = (node, text) => { if (node.textContent !== text) node.textContent = text }
  let facetLocked = false
  let pivotRequest = 0
  const eighth = data.eighth?.facets.find(facet => facet.id === data.eighth.reference)
  const tableCenter = data.table.structural
  const inputs = {from: get("from"), toward: get("toward"), chart: get("chart")}

  let beforeCage = null
  const cage = mountCageRegarding(data, get, on, request, {
    paint,
    view: () => view,
    change(nextView) {
      view = nextView
      paint()
    },
    leave() {
      if (!beforeCage) return
      ;({layer, view} = beforeCage)
      beforeCage = null
      paint()
      host.querySelector(`button[data-layer="${layer}"]`)?.focus()
    }
  })

  let beforeSurvey = null
  const survey = mountSurveyRegarding(data, get, on, {
    paint,
    leave() {
      if (!beforeSurvey) return
      const previousRegard = beforeSurvey
      layer = previousRegard.layer
      view = previousRegard.view
      beforeSurvey = null
      paint()
      previousRegard.focus.focus()
    }
  })

  function enterSurvey(focus, course = false) {
    if (layer !== "survey") {
      beforeSurvey = {layer, view, focus}
      layer = "survey"
      view = "overview"
      survey.enter(course)
    }
    get(course ? "survey-segment" : "survey-bearing").focus()
  }
  on(get("survey-from-cage"), "click", event => enterSurvey(event.currentTarget, true))

  const glass = data.glass_incidence
  const glassChart = get("glass-chart")
  let beforeGlass = null
  let glassTrial = false, glassReverse = false, furnishingRequest = 0
  const glassField = name => get("glass-" + name)
  const bend = mountFiveBend(glass, glassField, on, glassChart, paint)
  const fivePocketing = mountFivePocketing(data, get, on, request, glassChart)

  function enterGlass(focus) {
    if (layer !== "glass") {
      beforeGlass = {layer, view, focus}
      bend.reset()
      layer = "glass"
      view = "overview"
      paint()
    }
    glassChart.focus()
  }

  on(glassField("leave"), "click", () => {
    const prior = beforeGlass
    furnishingRequest++
    fivePocketing.reset()
    beforeGlass = null
    if (!prior) return
    layer = prior.layer
    view = prior.view
    paint()
    prior.focus.focus()
  })
  on(glassField("trial"), "click", () => { glassTrial = !glassTrial; paint() })
  on(glassField("reverse"), "click", () => { glassReverse = !glassReverse; paint() })
  on(glassChart, "change", () => {
    furnishingRequest++
    get("furnishing-reading")?.replaceChildren()
    fivePocketing.changeChart()
    paint()
  })

  const readFurnishing = get("furnishing-read")
  if (readFurnishing) on(readFurnishing, "click", () => {
    const id = ++furnishingRequest
    const output = get("furnishing-reading")
    output.textContent = "Reading current authorized Furnishing…"
    request({...data.access, action: "furnishing-regard", revision: data.digest, chart: glassChart.value},
      ({cage: reading} = {}) => {
        if (id !== furnishingRequest || layer !== "glass") return
        if (reading?.status !== "ok") {
          output.textContent = "Recover the current authorized NINTH."
          return
        }
        const {here, staged} = reading
        const corners = square => square?.corners?.map(point).join(" → ") ?? "Held"
        const file = source => source?.status === "registered" ? source.revision : "Held"
        const rows = [
          ["Own Groundward HERE", corners(here) + " · TURN " + (reading.turn ?? "held")],
          ["ONE · supplier’s HERE", corners(staged?.supplied_here)],
          ["A’s TOWARD File", file(staged?.toward_file)],
          ["B’s independent Groundward HERE", corners(staged?.receiving_here)],
          ["B’s saved TWO", file(staged?.saved_two)],
          ["TWO · WEDGE OVER ACROSS", "Held · supplier’s projected HERE requires its appointed transverse Bearing."],
          ["THREE · prospective THERE", staged ? corners({corners: staged.there.ordered_receiver}) : "Held · authorized CENTER stage required."],
          ["FOUR · COB Placementing", "Held · finite placement region and support required."],
          ["Signed Return", staged ? point(staged.there.return_displacement) + " · " + staged.phase
            : "Held · two independent current source frames and authorized Crossing required."]
        ]
        output.replaceChildren(...rows.flatMap(([label, value]) => {
          const term = document.createElement("dt"), detail = document.createElement("dd")
          term.textContent = label
          detail.textContent = value
          return [term, detail]
        }))
      })
  })

  function showGlass(active) {
    glassField("panel").hidden = !active
    if (!active) return
    const side = glass.charts[glassChart.value]
    const aimed = glassTrial || glassField("course").value === "aimed"
    glassField("trial").setAttribute("aria-pressed", String(glassTrial))
    glassField("reverse").setAttribute("aria-pressed", String(glassReverse))
    glassField("reading").textContent =
      glass.face + " · chart " + glassChart.value + " · " + glass.source +
      " · G (" + point(side.return) + ") · " +
      (aimed ? "The separately aimed PRETEND Ray FOR Regarding reaches the finite comparison point."
        : "The separately aimed PRETEND Ray FOR Regarding awaits election.") + " Opaque Monitor stops the retained Light · no receiving patch."
    const reading = arm => point(glassReverse ? arm.reverse : arm.direction)
    glassField("evidence").textContent =
      "Ordered Glass corners " + side.face.map(point).join(" → ") + " · signed basis " +
      side.basis.map(point).join(" / ") + " · Projectioning origin " + point(side.projectioning.origin) +
      " · direction " + reading(side.projectioning) + " · t " + format(glass.projectioning.cut.parameter) +
      " · UV (" + point(glass.projectioning.cut.uv) + ") · " + format(glass.projectioning.extent) +
      " EX-TENTS · stop " + glass.stop.id + " at t " + format(glass.stop.t) +
      " · EYE BAR source " + glass.eye_bar.source + " · signed endpoints " +
      (glassReverse ? side.eye_bar.toReversed() : side.eye_bar).map(point).join(" → ") +
      " · mounted Bar held · filed Ray FOR Regarding " + glass.filed_eye.source +
      " · origin " + point(side.filed_eye.origin) + " · direction " + point(side.filed_eye.direction) +
      (glass.filed_eye.finite_glass_hit ? " · finite Glass hit" : " · finite Glass miss") +
      " · native meeting held" +
      (aimed ? " · Separately aimed PRETEND Ray origin " + point(side.aimed_i.origin) + " · direction " + reading(side.aimed_i) +
       " · t " + format(glass.aimed_i.cut.parameter) + " · " + format(glass.aimed_i.extent) +
       " EX-TENTS · parallel control misses · shared point residual " + format(glass.trial_residual) : "")
    bend.render(glassReverse)
  }

  let beforeGallery = null
  const gallery = mountGalleryFlooring(data, get, on, request, {
    paint,
    leave() {
      const prior = beforeGallery
      beforeGallery = null
      if (!prior) return
      layer = prior.layer
      view = prior.view
      paint()
      prior.focus.focus()
    }
  })

  function enterGallery(focus) {
    if (layer !== "gallery") {
      beforeGallery = {layer, view, focus}
      layer = "gallery"
      view = "overview"
      gallery.enter()
      paint()
    }
    get("gallery-level").focus()
  }

  for (const node of [inputs.from, inputs.toward]) {
    for (const datum of data.datums) node.add(new Option(datum.label, datum.id))
  }
  const [lower, upper] = data.table.stock.height
  const facts = {
    radius: format(data.table.stock.outer_radius) + " EX-TENT",
    bore: format(data.table.stock.inner_radius) + " EX-TENT",
    thickness: format(upper - lower) + " EX-TENT",
    limits: "Y " + format(lower) + " → " + format(upper)
  }
  for (const [key, value] of Object.entries(facts)) {
    host.querySelector('[data-table="' + key + '"]').textContent = value
  }
  const {monitor} = data.aperture
  const stock = new Map(data.stock.map(piece => [piece.id,piece]))
  get("aperture").textContent =
    "Registered Monitor center (" + point(monitor.center) + ") · normal (" + point(monitor.basis[2]) +
    ") · ordered corners " + monitor.corners.map(corner => "(" + point(corner) + ")").join(" → ") +
    ". Native stock Z intervals · Glass " + point(stock.get("cb:glass").depth) +
    " · Monitor " + point(stock.get("cb:monitor").depth) +
    ". Retained ordinary Workshop adverse: the expected Glass-face hit selected Monitor face 0."


  const groups = {
    table: {title:"Resurfacing Table", note:"Native annular stock, pivot, Seat and registered Aperture. The Roundabout rim shares the finished Surfacing level. The Gallery floor is a separate source outline."},
    route: {title:"COB and coiling course", note:"The filed helical reference is shown in World coordinates. The first missing joint is the signed receiving attachment from the RE-STEPPING Wall frame."},
    wall: {title:"RE-STEPPING Wall stock", note:"Local recovery frame · FOUR Wall stock 1.6 × 2.0 × .10 EX-TENTS. Wall → PITON → FIVE Purchase Surface → FIVE Regarding Stand → SIX return reference remains a held sequence."},
    throughing: {title:"Paired Throughing section", note:"Detached material inlet and finite optical diagonal are separate readings. The pivot obstruction stays visible. No mounted receiver or lawful material extent is established."},
    footings: {title:"Little ROUNDING Footing trials", note:"Shared source frame · two existing bounded trial placements through the Aperture. The newer fold is nearer the floor. Occupied clearance and transfer remain held."},
    gallery: {title:"ROUNDABOUT Gallery", note:"The surveyed floor and fixed Seat retain their native registration. The helical station and source Flooring have distinct offices."},
    glass: {title:"Glass incidence", note:"The amber Projectioning line and cyan EYE BAR FOR REGARDING have distinct sources. The separately aimed PRETEND Ray is a Glass comparison."},
    survey: {title:"Surveyed ROOMING Regard", note:"The surveyed Eye, finite Door and illuminated native course share the existing Diorama. Virtual Regard retains the fixed Seat and acquires zero TURN."},
    cage: {title:"EIGHT · Native Cage Regard", note:"Native enclosure and fixed Post. The highlighted face is a geometric reference. Regard and Return preserve the source and acquire no TURN."},
    framing: {title:"Owner-local RE-STEPPING Framing", note:"The selected native frame stands at its filed position, with fixed Seat, HERE and Table."},
    eighth: {title:"EIGHTH · signed camera PIVOTING", note:"The addressed stock stays opaque. The highlighted facet is an authorized EIGHTH reference."},
    "zero-i": {title:"O and I through the WHAT FOR UPON WHAT FOR Bar",
      note:"Letter O and Letter I endpoints, finite Bar and separate Near/Far bounds. The same-occurrence passage and refusal link are held."}
  }

  function paint() {
    const subject = get("through-subject").value
    const optical = subject === "optical"
    const trial = findTrial(subject)
    const pairedView = layer === "throughing"
    const stationPath = layer === "route" ? stationReading?.charts.A.forward : null
    const offsets = {overview: [5, 4, 8], above: [0, 8, 0], across: [4, 1, 4], section: [6, 3, 4], under: [4, -3.5, 5]}
    const bounds = data.caging.enclosure.bounds
    const enclosureCenter = scale(add(...bounds), .5)
    const centers = {gallery: enclosureCenter, glass: glass.projectioning.cut.point, survey: enclosureCenter, cage: cage.reading?.face.origin ?? enclosureCenter, table: view === "overview" ? [4.6, 2.5, -2.4] : tableCenter, route: stationPath?.[0] ?? [4.2, 1.6, -2.5],
      wall: data.wall.origin, footings: data.footings[0].entrance,
      throughing: optical ? data.aperture.monitor.center : tableCenter,
      framing: sceneFrame?.frame.A.origin, eighth: eighth?.frame.origin, "zero-i":data.aperture.monitor.center}
    const target = centers[layer]
    const lens = Math.min(view === "overview" ? 1.9 : 2.2, canvas.clientWidth / canvas.clientHeight * 2.25)
    const cageUnderside = layer === "cage" && view === "under"
    const baseEye = cageUnderside ? [target[0] + 4, bounds[0][1] - 2, target[2] + 5]
      : layer === "eighth" ? add(target, scale(eighth.frame.normal,pivot.distance))
      : add(target, offsets[view])
    const eye = layer === "eighth"
      ? turnAbout(baseEye, target, eighth.frame.u, pivot.angle * Math.PI / 180)
      : baseEye
    const initialCamera = look(baseEye, target, lens)
    const rotate = (vector, axis, degrees) => turnAbout(vector, [0,0,0], axis, degrees * Math.PI / 180)
    const orient = (camera,axis,degrees) => ({
      ...camera,
      forward:rotate(camera.forward,axis,degrees),
      right:rotate(camera.right,axis,degrees),
      up:rotate(camera.up,axis,degrees)
    })
    const orbitCamera = layer === "eighth"
      ? {...orient(initialCamera,eighth.frame.u,pivot.angle),eye}
      : initialCamera
    const surveyFrame = layer === "survey" ? survey.frame(lens) : null
    const camera = surveyFrame && !surveyFrame.course ? surveyFrame.camera :
      layer === "eighth" ? orient(orbitCamera,eighth.frame.v,pivot.bearing) : orbitCamera
    const section = layer === "table" && view === "section" ? [1, 0, 0, tableCenter[0]] :
      pairedView && !optical && view === "section"
        ? [0, 0, 1, tableCenter[2]] : null
    const from = datums.get(reference.from)
    const toward = datums.get(reference.toward)
    let path = stationPath ?? [from.point, toward.point]
    let marker = path[1]
    if (pairedView) {
      path = optical ? signedPath(through.optical.charts.A, get("through-direction").value)
        : trial?.charts.A.forward ?? null
      marker = path?.[1] ?? through.point.native
    }
    const detail = {layer, section, reference: path, marker}
    if (layer === "gallery") detail.gallery = gallery.frame()
    if (layer === "glass") detail.glass = {reading: glass, trial: glassTrial, reverse: glassReverse, ...bend.geometry()}
    if (surveyFrame) detail.survey = surveyFrame
    if (layer === "cage") detail.cage = cage.reading
    if (layer === "framing") {
      const current = data.restep_framing.current
      detail.framing = {
        selected:sceneFrame.frame.A, current:compareFrame ? current.frame?.A : null,
        fixed:[data.restep_framing.datums.A.here, data.restep_framing.datums.A.seat, tableCenter],
        successive:sceneFrame.successive_pin_tail?.charts.A,
        road:sceneFrame.course?.A.ordered_road,
        departure:compareFrame ? sceneFrame.departure_frame?.A : null,
        halfReferences:sceneFrame.continuity?.lines.map(line => line.charts.A) ?? []
      }
    }
    if (layer === "eighth") {
      detail.eighth = eighth
      if (pivot.section) detail.eighthSection = [...eighth.frame.u, dot(eighth.frame.origin,eighth.frame.u)]
    }
    if (layer === "zero-i") {
      detail.zeroI = {...data.zero_i.charts.A, offices: data.zero_i.offices}
    }
    renderedState = {camera, dimension: detail}
    if (drawing) rendered = drawing.draw(data, renderedState)
    for (const button of buttons("layer")) button.setAttribute("aria-pressed", String(layer === button.dataset.layer))
    for (const button of buttons("view")) {
      button.setAttribute("aria-pressed", String(view === button.dataset.view))
      button.disabled = layer === "survey" || (layer === "cage" && cage.ground)
    }
    cage.render(layer === "cage", drawing ? rendered?.cageVisibility : "")
    get("survey-from-cage").disabled = cage.ground
    survey.render(surveyFrame, drawing ? rendered?.surveyOptical : null)
    showGlass(layer === "glass")
    gallery.render(layer === "gallery")
    host.querySelector('button[data-layer="gallery"]').disabled = cage.ground
    host.querySelector('button[data-layer="glass"]').disabled = cage.ground
    host.querySelector("#dimensional-view-title").textContent = groups[layer].title
    canvas.dataset.scene = layer
    canvas.dataset.framingTurn = layer === "framing" ? sceneFrame.turn : ""
    canvas.dataset.bearing = layer === "eighth" ? String(pivot.angle) : ""
    canvas.dataset.aim = layer === "eighth" ? String(pivot.bearing) : ""
    canvas.dataset.section = String(layer === "eighth" && pivot.section)
    if (layer === "eighth") showEighth(baseEye, eye, orbitCamera.forward, camera.forward)
    get("view-note").textContent = groups[layer].note +
      (section ? " " + (section[0] ? "X" : "Z") + " = " + format(section[3]) +
        " cut shows retained half and the Table/pivot interfaces." : "")
    showPaired()
  }

  function showEighth(original, elected, orbitalAim, directedAim) {
    const origin = eighth.frame.origin
    const chart = reference.chart
    const signed = p => "(" + point(affine(data.chart,chart,p).signed) + ")"
    const vector = v => "(" + point(subtract(affine(data.chart,chart,add(origin,v)).signed,
      affine(data.chart,chart,origin).signed)) + ")"
    const restored = turnAbout(elected, origin, eighth.frame.u, -pivot.angle * Math.PI / 180)
    const restoredAim = turnAbout(directedAim, [0,0,0], eighth.frame.v, -pivot.bearing * Math.PI / 180)
    write(get("eighth-reading"), [
      eighth.id + " · " + eighth.material + " · revision " + eighth.revision,
      data.eighth.facets.length + " outer facets · stations " + eighth.stations.join(" → ") +
        " · sectors " + eighth.sectors.join(" → ") + " · chart " + chart,
      "Ordered boundary " + eighth.face.map(signed).join(" → "),
      "LOCKED origin " + signed(origin) + " · orbit axis " + vector(eighth.frame.u) +
        " · outward " + vector(eighth.frame.normal),
      "Original Eye " + signed(original) + " · detached orbit Eye " + signed(elected) +
        " · apparent approach " + format(pivot.distance),
      "Orbit " + pivotLexeme.angle + "° · reciprocal " + (-pivot.angle) +
        "° · inverse residual " + Math.hypot(...subtract(original,restored)).toExponential(2),
      "Fixed-Eye Bearing " + vector(orbitalAim) + " → " + vector(directedAim) +
        " · axis " + vector(eighth.frame.v),
      "Bearing turn " + pivotLexeme.bearing + "° · reciprocal " + (-pivot.bearing) +
        "° · inverse residual " + Math.hypot(...subtract(orbitalAim,restoredAim)).toExponential(2),
      pivot.section ? "Section · visual cut; stock and authority retained." : "Open · opaque stock retained.",
      "Fixed Seat " + signed(datums.get("seat").point),
      data.eighth.refusal
    ].join("\n"))
    write(get("eighth-status"), `EIGHTH ${eighth.id} · chart ${chart} · orbit ${pivotLexeme.angle}° · bearing ${pivotLexeme.bearing}° · apparent approach ${pivot.distance} · ${pivot.section ? "section" : "open"}`)
  }

  function showPaired() {
    const subject = get("through-subject").value
    const optical = subject === "optical"
    const trial = findTrial(subject)
    const row = (optical ? through.optical : trial)?.charts[reference.chart]
    const reverse = optical && get("through-direction").value === "reverse"
    const output = get("throughing")
    get("throughing-panel").hidden = layer !== "throughing"
    get("contact-proof").hidden = layer !== "throughing"
    get("through-direction").disabled = !optical
    const points = row && signedPath(row, reverse ? "reverse" : "forward")
    const block = through.obstruction
    const subjectReading = row ? [
      reference.chart + " · (" + point(points[0]) + ") → (" + point(points[1]) + ")",
      "Signed vector (" + point(reverse ? row.reciprocal_delta : row.delta) + ") · inverse " + row.inverse.toExponential(2),
      ...(optical ? [through.optical.source, through.optical.standing] : [
        trial.standing + " · " + (trial.face ?? "native face unavailable"),
        "Direction (" + point(trial.direction[reference.chart]) + ") · normal (" +
          point(trial.normal[reference.chart]) + ") · " + format(trial.extent) + " EX-TENT",
        "Source " + trial.source + " · stock " + trial.stock_hash,
        "Next receiving face PRETEND / HELD."
      ])
    ] : [
      "One interior point · chart " + reference.chart + " (" + point(through.point.charts[reference.chart]) + ")",
      "A/B inverse " + through.point.inverse.toExponential(2) + " · " + through.point.legacy.rejected
    ]
    output.textContent = [...subjectReading,
      "Isolated Table margin ≥ " + format(through.table_bore_margin) + " EX-TENT",
      ...(block ? ["Parameter-zero occupancy " + block.source + " · signed point clearance " +
        format(block.signed_clearance) + " EX-TENT"] : []),
      "Square trial · aligned " + format(through.axle_coupon.aligned) + " · centered 45° " +
        format(through.axle_coupon.forty_five) + " · .020 shifted " + format(through.axle_coupon.shifted),
      through.first_missing, "Mounted maximum unbound."
    ].join("\n")
    if (layer === "throughing") drawContacts(contactCanvas, data,
      {chart: reference.chart, frame: previewFrame, selected: selectedContact?.id})

    const chosen = through.stationings.find(entry => entry.id === station.value)
    const stationChart = chosen.charts[reference.chart]
    get("station-reading").textContent = chosen.from + " → " + chosen.toward + " · chart " + reference.chart +
      " · (" + point(stationChart.forward[0]) + ") → (" + point(stationChart.forward[1]) +
      ") · inverse " + stationChart.inverse.toExponential(2) + " · native address comparison"

  }

  function show() {
    if (data.restep_framing) renderRestepFraming(get("restep-framing"), data.restep_framing, reference.chart)
    if (data.zero_i) renderZeroI(get("zero-i-reading"), data.zero_i, reference.chart)

    const from = datums.get(reference.from)
    const toward = datums.get(reference.toward)
    const a = affine(data.chart, reference.chart, from.point)
    const b = affine(data.chart, reference.chart, toward.point)
    const native = subtract(toward.point, from.point)
    const delta = subtract(b.signed, a.signed)
    const run = Math.hypot(native[0], native[2])
    const bearing = run > 1e-12 ? " · AROUND " + format(Math.atan2(native[2], native[0])*180/Math.PI) + "° from +X toward +Z" : " · AROUND unbound on vertical"
    const root = get("signed")
    root.dataset.from = from.id
    root.dataset.toward = toward.id
    root.dataset.chart = reference.chart
    root.dataset.delta = JSON.stringify(delta.map(fx))
    const readings = [
      reference.chart + " · (" + point(a.signed) + ") → (" + point(b.signed) + ")",
      "Chart vector (" + point(delta) + ")",
      "Native UP " + format(native[1]) + " · OUT " + format(run) + bearing,
      "Chord " + format(Math.hypot(...native)) + " EX-TENT · inverse " + Math.max(a.residual,b.residual).toExponential(2),
      "Source: " + from.source + " → " + toward.source,
      "Lawful maximum, occupied passage and Clippered owner/classification require their own binding."
    ]
    root.textContent = readings.join("\n")
    get("return").disabled = !previous
    for (const [name,node] of Object.entries(inputs)) node.value = reference[name]
    paint()
  }

  function elect(next) {
    if (!datums.has(next.from) || !datums.has(next.toward) || !["A","B"].includes(next.chart)) return
    if (Object.keys(next).every(key => reference[key] === next[key])) return
    previous = {reference, layer, view}
    reference = next
    show()
  }

  for (const button of buttons("layer")) on(button, "click", () => {
    if (button.dataset.layer !== "throughing") {
      contactRequest++
      stopPreview()
    }
    const next = button.dataset.layer
    if (next === "survey") return enterSurvey(button)
    if (next === "glass") return enterGlass(button)
    if (next === "gallery") return enterGallery(button)
    beforeGallery = null
    furnishingRequest++
    fivePocketing.reset()
    beforeGlass = null
    if (layer === "cage" && next === "cage") return
    beforeSurvey = null
    beforeCage = next === "cage" ? {layer, view} : null
    layer = next
    view = layer === "throughing" ? "section" : "overview"
    if (layer === "cage") cage.enter()
    paint()
  })
  for (const button of buttons("view")) on(button, "click", () => {
    view = button.dataset.view
    paint()
  })
  for (const key of ["through-direction", "through-subject"]) on(get(key), "change", paint)
  on(station, "change", () => {
    stationReading = through.stationings.find(row => row.id === station.value)
    layer = "route"
    view = "overview"
    paint()
  })
  on(get("reference"), "click", () => elect(Object.fromEntries(Object.entries(inputs).map(([key,node]) => [key,node.value]))))
  on(get("return"), "click", () => {
    if (!previous) return
    reference = previous.reference
    layer = previous.layer
    view = previous.view
    previous = null
    show()
    get("reference").focus()
  })
  if (data.restep_framing) {
    const remember = scene => {
      if (!sceneReturns.has(scene)) sceneReturns.set(scene,{reference, previous, layer, view})
    }
    const leave = scene => {
      const saved = sceneReturns.get(scene)
      if (!saved) return
      reference = saved.reference
      previous = saved.previous
      layer = saved.layer
      view = saved.view
      sceneReturns.delete(scene)
      show()
    }
    if (data.zero_i) {
      on(get("zero-i-regard"), "click", () => {
        remember("zero-i")
        layer = "zero-i"
        view = "overview"
        paint()
      })
      on(get("zero-i-return"), "click", () => {
        if (layer === "zero-i") leave("zero-i")
      })
    }
    for (const button of buttons("framing-regard")) on(button, "click", () => {
      const selected = data.restep_framing.cells[Number(button.dataset.framingRegard)]
      if (!selected?.frame) return
      remember("framing")
      sceneFrame = selected
      layer = "framing"
      view = "overview"
      paint()
    })
    on(get("framing-compare"), "click", () => {
      if (layer !== "framing") return
      compareFrame = !compareFrame
      get("framing-compare").setAttribute("aria-pressed", String(compareFrame))
      paint()
    })
    on(get("framing-return"), "click", () => {
      if (layer !== "framing") return
      compareFrame = false
      get("framing-compare").setAttribute("aria-pressed","false")
      leave("framing")
    })
    if (eighth) {
      const angle = get("eighth-angle")
      const bearing = get("eighth-aim")
      const section = get("eighth-section")
      const output = get("eighth-reading")
      output.textContent = data.eighth.refusal
      const setControls = () => {
        for (const key of ["regard","near","far","section","reciprocal","return","angle","aim"]) {
          get("eighth-" + key).disabled = !facetLocked
        }
        get("eighth-lock").disabled = facetLocked
      }
      const clear = () => {
        if (layer === "eighth") leave("eighth")
        else sceneReturns.delete("eighth")
        pivot = openingPivot
        pivotLexeme = {angle:"0", bearing:"0"}
        facetLocked = false
        angle.value = bearing.value = "0"
        section.setAttribute("aria-pressed","false")
        section.textContent = "Section"
        setControls()
      }
      const authorizePivot = (action, settings, admitted) => {
        if (![settings.angle,settings.bearing].every(value => Number.isFinite(value) && Math.abs(value) <= 90)) {
          write(get("eighth-status"), "Enter a signed view angle between −90° and 90°.")
          return
        }
        const serial = ++pivotRequest
        request({...data.access, action, chart:reference.chart, revision:data.digest, face:eighth.id,
          facet_revision:eighth.revision, ...settings}, result => {
          if (serial !== pivotRequest || controller.signal.aborted) return
          if (result?.admitted) admitted()
          else {
            clear()
            write(get("eighth-status"), "EIGHTH reference unavailable in the current owner scope.")
            if (pivotFocus?.isConnected) pivotFocus.focus({preventScroll:true})
            pivotFocus = null
          }
        })
      }
      const showPivot = (settings, raw) => {
        remember("eighth")
        pivot = settings
        pivotLexeme = raw
        angle.value = raw.angle
        bearing.value = raw.bearing
        section.setAttribute("aria-pressed",String(pivot.section))
        section.textContent = pivot.section ? "Open" : "Section"
        layer = "eighth"
        view = "overview"
        paint()
      }
      const regard = (settings, raw = pivotLexeme) =>
        authorizePivot("eighth-regard",settings,() => showPivot(settings, raw))
      on(get("eighth-lock"), "click", event => {
        pivotFocus = event.currentTarget
        authorizePivot("eighth-lock",openingPivot,() => {
          facetLocked = true
          setControls()
          showPivot(openingPivot, {angle:"0", bearing:"0"})
          get("eighth-regard").focus({preventScroll:true})
        })
      })
      on(get("eighth-regard"), "click", () => regard(
        {...pivot,angle:angle.valueAsNumber,bearing:bearing.valueAsNumber},
        {angle:angle.value,bearing:bearing.value}
      ))
      on(get("eighth-near"), "click", () => regard({...pivot,distance:Math.max(2,pivot.distance-.25)}))
      on(get("eighth-far"), "click", () => regard({...pivot,distance:Math.min(4,pivot.distance+.25)}))
      on(section, "click", () => regard({...pivot,section:!pivot.section}))
      on(get("eighth-reciprocal"), "click", () => regard({...pivot,angle:-pivot.angle,bearing:-pivot.bearing}, {
        angle:pivotLexeme.angle.startsWith("-") ? pivotLexeme.angle.slice(1) : "-" + pivotLexeme.angle.replace(/^\+/, ""),
        bearing:pivotLexeme.bearing.startsWith("-") ? pivotLexeme.bearing.slice(1) : "-" + pivotLexeme.bearing.replace(/^\+/, "")
      }))
      const returnPivot = () => {
        if (facetLocked) authorizePivot("eighth-return",pivot,() => {
          clear()
          write(output, data.eighth.refusal)
          write(get("eighth-status"), "Returned to the entering Regard. The EIGHTH facet and original Eye remain in place.")
          if (pivotFocus?.isConnected) pivotFocus.focus({preventScroll:true})
          pivotFocus = null
        })
      }
      on(get("eighth-return"), "click", returnPivot)
      on(get("eighth-panel"), "keydown", event => {
        if (event.key !== "Escape" || !facetLocked) return
        event.preventDefault()
        event.stopPropagation()
        returnPivot()
      })
      setControls()
    }
  }
  on(canvas, "click", event => {
    if (!rendered || !["route","table"].includes(layer)) return
    const box = canvas.getBoundingClientRect()
    const ids = new Set(pick(rendered, renderedState, event.clientX-box.left, event.clientY-box.top)
      .map(hit => [["cb:table/","table"],["cb:pivot-three/","table"],["cb:seat/","seat"],["cb:monitor/","monitor"]]
        .find(([prefix]) => hit.id?.startsWith(prefix))?.[1]).filter(Boolean))
    if (ids.size === 1) elect({...reference,toward:[...ids][0]})
    if (ids.size > 1) {
      get("signed").textContent += "\nOverlapping sources · choose a TOWARD datum from the list."
      inputs.toward.focus()
    }
  })

  function allowContact(trial, action, admitted, refused = () => {}) {
    const serial = ++contactRequest
    const report = result => {
      if (controller.signal.aborted || serial !== contactRequest) return
      if (result?.admitted) admitted()
      else {
        stopPreview()
        refused()
        contactStatus.textContent = "Contact reference unavailable in the current source scope."
      }
    }
    if (!trial?.face || layer !== "throughing") return report(null)
    if (!data.access) return report({admitted: true})
    request({...data.access, action, revision: data.digest, chart: reference.chart, trial: trial.id, face: trial.face}, report)
  }

  function stopPreview() {
    if (animation !== null) cancelAnimationFrame(animation)
    animation = null
    get("contact-stop").disabled = true
    get("contact-play").disabled = false
  }

  for (const button of buttons("contact-frame")) on(button, "click", () => {
    const trial = findTrial(button.dataset.contactFrame)
    allowContact(trial, "regard", () => {
      const priorFrame = previewFrame
      stopPreview()
      priorContact ??= {reference, previous, layer, view, condition, stationReading, station: station.value,
        subject: get("through-subject").value, direction: get("through-direction").value, frame: priorFrame,
        focus: button}
      previewFrame = null
      selectedContact = trial
      get("through-subject").value = trial.id
      view = "section"
      contactReturn.disabled = false
      contactStatus.textContent = trial.face + " · signed source reference · PRETEND first contact."
      paint()
    })
  })
  on(contactReturn, "click", () => {
    if (!priorContact) return
    allowContact(selectedContact, "return", () => {
      stopPreview()
      const saved = priorContact
      ;({reference, previous, layer, view, condition, stationReading} = saved)
      station.value = saved.station
      get("through-subject").value = saved.subject
      get("through-direction").value = saved.direction
      previewFrame = saved.frame
      priorContact = null
      selectedContact = null
      contactReturn.disabled = true
      contactStatus.textContent = "Exact prior view restored."
      showCondition()
      show()
      saved.focus.focus()
    }, () => {
      priorContact = null
      selectedContact = null
      previewFrame = null
      contactReturn.disabled = true
      paint()
    })
  })
  on(get("contact-play"), "click", () => {
    const trial = findTrial("lower")
    allowContact(trial, "preview", () => {
      stopPreview()
      get("contact-play").disabled = true
      get("contact-stop").disabled = false
      contactStatus.textContent = "Playing silent PRETEND preview."
      const start = performance.now()
      const tick = now => {
        previewFrame = Math.min(contactTimeline.frames - 1, Math.floor((now - start) / 1000 * contactTimeline.fps))
        drawContacts(contactCanvas, data, {chart: reference.chart, frame: previewFrame})
        if (previewFrame < contactTimeline.frames - 1) animation = requestAnimationFrame(tick)
        else {
          stopPreview()
          contactStatus.textContent = "Preview ended at first contact. No passage was drawn."
        }
      }
      animation = requestAnimationFrame(tick)
    })
  })
  on(get("contact-stop"), "click", () => {
    stopPreview()
    contactStatus.textContent = "Preview paused. Choose a contact frame to re-reference it."
  })

  function showCondition() {
    const lights = host.querySelector(".dimensional-lights")
    lights.dataset.phase = condition
    for (const button of buttons("condition")) {
      if (button.dataset.condition === "return") button.disabled = condition !== "conditioned"
      else button.setAttribute("aria-pressed", String(button.dataset.condition === condition))
    }
    get("condition-status").textContent =
      (condition === "conditioned" ? "Conditioned · prepared dimming only" : "Original prepared appearance") +
      " · " + data.lanterning.presence + " registered Footing lights · Bell indication retained."
  }
  for (const button of buttons("condition")) on(button, "click", () => {
    condition = button.dataset.condition === "conditioned" ? "conditioned" : "before"
    showCondition()
  })

  try { drawing = dimensionalRenderer(canvas) }
  catch { get("render-error").hidden = false }
  const resize = new ResizeObserver(paint)
  resize.observe(canvas)
  showCondition()
  show()
  return {destroy() {
    controller.abort()
    stopPreview()
    resize.disconnect()
    drawing?.destroy()
    if (host.querySelector("#return-ninth-diorama")) {
      requestAnimationFrame(() => document.getElementById("regard-ninth-diorama")?.focus())
    }
  }}
}

function mountQuadrangling(data, local, get, on) {
  const view = get("quadrangling-view")
  const chart = get("quadrangling-chart")
  const corner = get("quadrangling-corner")
  const back = get("quadrangling-return")
  const owner = get("conjoint-owner")
  const optical = get("conjoint-point")
  const detail = get("conjoint-detail")
  const toes = get("conjoint-toes")
  const output = get("quadrangling-read")
  const ctx = get("quadrangling-diagram").getContext("2d")
  let prior = null

  for (const row of data.A.regard.choices) {
    corner.add(new Option(`${row.address} · ${row.source} · corner ${row.corner}`, row.address))
  }

  function draw(geometry, conjoint, purchasing, opticalAddress) {
    if (!ctx) return
    const [origin, right, , upper] = geometry.flat
    const u = scale(subtract(right, origin), 0.25)
    const v = scale(subtract(upper, origin), 0.25)
    const up = scale(subtract(geometry.two_cube[4], origin), 0.5)
    const oblique = p => {
      const local = subtract(p, origin)
      return [dot(local, u) + 0.36 * dot(local, v), 0.45 * dot(local, v) + 0.72 * dot(local, up)]
    }
    const joined = view.value === "conjoint"
    const domain = joined
      ? [...geometry.circuit, ...geometry.two_cube, ...conjoint.crossing.corners,
        ...(purchasing ? [...purchasing.corners, ...(purchasing.seat ? [purchasing.seat] : [])] : []),
        ...(opticalAddress ? [opticalAddress.crossing.from] : [])]
      : []
    const points = domain.map(oblique)
    const bounds = axis => [Math.min(...points.map(p => p[axis])), Math.max(...points.map(p => p[axis]))]
    const [x0, x1] = bounds(0)
    const [y0, y1] = bounds(1)
    const zoom = Math.min((ctx.canvas.width - 32) / (x1 - x0), (ctx.canvas.height - 32) / (y1 - y0))
    const project = p => {
      const [x, y] = oblique(p)
      return joined ? [16 + (x - x0) * zoom, ctx.canvas.height - 16 - (y - y0) * zoom]
        : [24 + 36 * x, 123 - 36 * y]
    }
    const line = (points, color, width) => {
      ctx.strokeStyle = color
      ctx.lineWidth = width
      ctx.beginPath()
      ctx.moveTo(...project(points[0]))
      for (const p of points.slice(1)) ctx.lineTo(...project(p))
      ctx.stroke()
    }
    ctx.clearRect(0, 0, ctx.canvas.width, ctx.canvas.height)
    line(geometry.circuit, "#607480", 2)
    if (view.value === "cube" || joined) {
      const [a, b, c, d, e, f, g, h] = geometry.two_cube
      for (const path of [[a,b,c,d,a], [e,f,g,h,e], [a,e], [b,f], [c,g], [d,h]]) {
        line(path, "#287754", 2)
      }
    } else {
      const [first, second] = geometry.ascending_b
      const [other, rest] = geometry.descending_a
      line([other.from, other.toward, rest.toward], "#826095", 2)
      line([first.from, first.toward, second.toward], "#237092", 2)
      if (view.value === "raised") line(geometry.raised_b.endpoints, "#b84c29", 3)
    }
    if (joined) {
      const [first, second] = geometry.ascending_b
      const [other, rest] = geometry.descending_a
      line([first.from, first.toward, second.toward], "#237092", 2)
      line([other.from, other.toward, rest.toward], "#826095", 2)
      const crossing = conjoint.crossing.corners
      line([...crossing, crossing[0]], "#465769", 2)
      if (purchasing) {
        line([...purchasing.corners, purchasing.corners[0]], "#236b85", 2)
        if (opticalAddress) {
          ctx.setLineDash([4, 3])
          line([opticalAddress.crossing.from, opticalAddress.point], "#b84c29", 2)
          ctx.setLineDash([])
        }
        for (const [mark, color] of [[purchasing.center, "#236b85"], [purchasing.seat, "#574782"], [opticalAddress?.point, "#b84c29"]]) {
          if (!mark) continue
          ctx.beginPath()
          ctx.fillStyle = color
          ctx.arc(...project(mark), 3.5, 0, 2 * Math.PI)
          ctx.fill()
        }
      }
    }
  }

  function read() {
    const {geometry, regard, ground, conjoint} = data[chart.value]
    const choice = corner.value === "" ? null : regard.choices[Number(corner.value)]
    const raised = geometry.raised_b
    const measure = cut => cut.point
      ? `${cut.status} · t=${format(cut.parameter)} · (${point(cut.point)}) · ${cut.margins ? "margins " + point(cut.margins) : "UV " + point(cut.uv)}`
      : cut.status
    const joined = view.value === "conjoint"
    const scoped = local?.[chart.value]
    const receiving = owner.value === "receiving"
    const purchasing = receiving ? scoped?.purchasing : null
    const selectedTarget = purchasing?.targets.find(target => target.id === optical.value)
    const visibleOwner = conjoint.owners.find(ship => ship.role === owner.value)
    const choices = purchasing?.targets ?? []
    if (optical.options.length !== choices.length + 1) {
      optical.replaceChildren(new Option("Choose an address", ""),
        ...choices.map(target => new Option(target.id === "center" ? "CENTER" : target.id, target.id)))
    }
    optical.disabled = !purchasing
    for (const field of ["conjoint-owner-field", "conjoint-point-field", "conjoint-read"]) get(field).hidden = !joined
    toes.replaceChildren(...conjoint.owners.flatMap(ship => ship.toes.map(toe => {
      const item = document.createElement("li")
      item.textContent = (ship.role === "receiving" ? "Receiving owner" : "Reciprocal owner") +
        " · " + toe.office + " · HELD"
      return item
    })))
    detail.textContent = [
      "One Crossing · " + conjoint.crossing.source + " · opposite receiver HELD",
      ...conjoint.square_offices,
      "Native squares · " + conjoint.native_squares.map(square => square.id).join(" / "),
      conjoint.folding.office + " · " + conjoint.folding.source + " · mounted support HELD",
      "FOUR OVER ACROSS THREE · THREE OVER ACROSS FOUR",
      conjoint.transverse.offices.join(" / "),
      "Middle U · 135° + 45° = 180° · issuing FROM and returning TOWARD Sacral PITTONING through Sail Cloth",
      "45° PRETENDING · actual U13 mount and finite Return HELD",
      ...conjoint.transverse.phases,
      "Retained cage comparison · " + conjoint.retained_cage.source + " · leading (" +
        point(conjoint.retained_cage.leading) + ") · trailing (" + point(conjoint.retained_cage.trailing) + ")",
      visibleOwner.toes[0].first_missing,
      ...visibleOwner.halves.map(line => line.office + " · HELD · " + line.first_missing),
      receiving && scoped?.acquired && scoped.acquired.source + " · " + scoped.acquired.disposition +
        " · endpoints " + scoped.acquired.endpoints.map(point).join(" → "),
      receiving && scoped?.acquired?.retained_toes &&
        scoped.acquired.retained_toes.source + " · " +
        scoped.acquired.retained_toes.ordered.map(toe => toe.office + " (" + point(toe.reference) + ")").join(" / ") +
        " · supported Stitchings HELD",
      purchasing ? "Existing receiving B58 · " + purchasing.receipt + " · Screen " + purchasing.provenance.screen
        : receiving ? "Receiving B58 unavailable here. Recover the existing receipt in the ordinary Harbor."
          : "Reciprocal owner · open from that owner's own authenticated Harbor and existing B58.",
      purchasing && "Retained FOUR and Observationing FIVE · " + purchasing.source + " · CENTER (" +
        point(purchasing.center) + ") · inverse " + purchasing.inverse.toExponential(2),
      purchasing?.seat && "Authenticated Seat occurrence " + purchasing.seat_occasion + " · (" + point(purchasing.seat) + ")",
      selectedTarget && "Observationing address " + selectedTarget.id + " · (" + point(selectedTarget.point) + ")",
      selectedTarget && "Optical COB Pointing · Crossing " + measure(selectedTarget.crossing.forward) +
        " · reciprocal " + measure(selectedTarget.crossing.reciprocal),
      purchasing && "Material appointment HELD · " + purchasing.first_missing,
      purchasing && "Same B58 requires " + purchasing.material_contract.requirements.map(item => item.evidence).join(" / "),
      "E · " + conjoint.e.source + " · native span (" + point(conjoint.e.span[0]) + ") → (" +
        point(conjoint.e.span[1]) + ") · same-E pivot and Common E receiver HELD",
      "FOLD · .10 OUT then .10 UP · reverse UP then OUT · loaded handover HELD",
      "Detached handover · .45 OUT ends / .55 UP starts · gap " + format(conjoint.fold_support.adverse.gap),
      "Purchasing correspondence through Crossing · HELD · both actual material points and the qualified receiver required"
    ].filter(Boolean).join("\n")
    const half = h => `${h.office} · (${point(h.from)}) → (${point(h.toward)})`
    const lines = [
      `${geometry.founding} · ${geometry.straight_sixth.office} · SIX EX-TENTS`,
      `FOUR plan · ${geometry.legs.join(" → ")} · PINNING origin ${geometry.pinning_origin}`,
      `Human ascending B · ${geometry.ascending_b.map(half).join(" / ")}`,
      `Human descending A · ${geometry.descending_a.map(half).join(" / ")}`,
      "Axis halves 2 + 2 · flat diagonal halves 2√2 · acquired HALF lines held",
      view.value === "raised" && `Straight comparison · run ${format(raised.plan_extent)} · rise ${format(raised.rise)} · chord ${format(raised.chord)} · plan ${format(raised.plan_degrees)}° · elevation ${format(raised.elevation_degrees)}° · a developed SIX bounds the rise to TWO`,
      view.value === "cube" && "TWO cube · 2 × 2 × 2 · FOUR Seam and FOUR Regarding Aperture are distinct",
      choice && `Address ${choice.address} · ${choice.source_path} · ${choice.source} · ordered corner ${choice.corner}`,
      choice && `Own HERE (${point(choice.origin)}) → corner (${point(choice.point)}) · ${ground} · inverse ${choice.inverse.toExponential(2)}`,
      choice && `NINTH · ${regard.target.id} · ${regard.target.source} · CENTER (${point(regard.target.center)}) · normal (${point(regard.target.normal)})`,
      choice && `Approach · ${measure(choice.ninth.approach)}`,
      choice && `Reciprocal · ${measure(choice.ninth.reciprocal)}`
    ]
    output.textContent = lines.filter(Boolean).join("\n")
    back.disabled = !prior
    draw(geometry, conjoint, purchasing, selectedTarget)
  }

  const elect = () => {
    if ((corner.value !== "" || optical.value !== "") && !prior) {
      prior = {chart: chart.value, view: view.value, owner: owner.value}
    }
    if (corner.value === "" && optical.value === "" && prior) restore()
    else read()
  }
  on(corner, "change", elect)
  on(optical, "change", elect)
  on(owner, "change", read)
  on(chart, "change", read)
  on(view, "change", read)
  function restore() {
    chart.value = prior.chart
    view.value = prior.view
    owner.value = prior.owner
    optical.value = ""
    prior = null
    corner.value = ""
    read()
    corner.focus()
  }
  on(back, "click", restore)
  read()
}
