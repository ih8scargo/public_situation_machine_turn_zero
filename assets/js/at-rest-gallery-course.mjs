import {galleryFraming} from "./at-rest-gallery-framing.mjs"
import {drawbridgeCourse} from "./at-rest-drawbridge.mjs"

const courses = new WeakMap()
const two = "ROOMING/02"
const five = "ROOMING/05"
const number = n => Number(n.toFixed(9))
const point = p => p.map(number).join(", ")

function tag(name, text = "") {
  const node = document.createElement(name)
  node.textContent = text
  return node
}

function button(text, action) {
  const node = tag("button", text)
  node.type = "button"
  node.onclick = action
  return node
}

export function showGalleryCourse(host, door, chart, commands) {
  let course = courses.get(host)
  if (course?.binding !== commands.binding) {
    course = mount(host, commands.binding)
    courses.set(host, course)
  }
  course.update(door, chart, commands)
}

export function resetGalleryCourse(host) {
  courses.get(host)?.reset()
}

function mount(host, binding) {
  const summary = host.querySelector("summary")
  const box = host.querySelector("[data-gallery-course-reading]")
  const status = tag("p")
  status.dataset.galleryCourseStatus = ""
  status.setAttribute("role", "status")
  const report = tag("div")
  const sample = tag("p")
  sample.dataset.galleryCourseCamera = ""
  const residuals = tag("div")
  const detail = tag("div")
  detail.dataset.galleryCourseFive = ""
  let latest
  let packet
  let request
  let startFromTwo
  let index = -1
  let target
  let finish
  const start = button("Begin course at TWO", () => {
    if (!packet || latest.commands.pending()) return
    index = -1
    startFromTwo = null
    target = 0
    if (latest.door === two) arrived()
    else latest.commands.navigate(two, start)
  })
  const next = button("Next surveyed ROOMING", () => {
    if (index < 0 || index + 1 >= packet.sequence.length || latest.commands.pending()) return
    target = index + 1
    latest.commands.navigate(packet.sequence[target], next)
  })
  const back = button("BACK to original TWO", () => returnTwo(true))
  const withhold = button("Withhold at original TWO", () => returnTwo(false))
  const sampleCamera = button("Read current Camera", () => {
    const view = latest.commands.camera()
    const row = packet.charts.A.tuple[latest.door]
    const expected = view.table
      ? (view.pocket === "0" ? row.table.forward : row.table_pockets[Number(view.pocket) - 1]?.forward)
      : (view.pocket === "0" ? row.eye_target_direction : row.bearing)
    const measured = expected && Math.hypot(...view.forward.map((x, i) => x - expected[i]))
    sample.textContent = `Live A ${view.table ? "Table" : "seated"} Camera · origin (${point(view.position)}) · forward (${point(view.forward)}) · up (${point(view.up)}) · target (${point(view.target)}). ` +
      `Forward vector residual ${measured == null ? "NIL for this target" : number(measured)}. Chart selection keeps this Camera.`
  })
  const controls = [start, next, withhold, back, sampleCamera]
  const roundabout = roundaboutCourse()
  const drawbridge = drawbridgeCourse()
  const framing = galleryFraming(mode => drawbridge.regard(mode))
  host.onwristdisconnect = () => framing.interrupt("Connection lost")
  box.replaceChildren(...controls, status, sample, roundabout.host, framing.wrist, framing.host, drawbridge.host, report, residuals, detail)

  function returnTwo(close) {
    if (latest.commands.pending()) return
    if (!startFromTwo) {
      if (close) {
        host.open = false
        summary.focus({preventScroll: true})
      } else status.textContent = "Withheld at this original ROOMING."
      return
    }
    finish = close ? "back" : "withhold"
    if (latest.door === two) completeReturn()
    else latest.commands.navigate(two, close ? summary : withhold)
  }

  function completeReturn() {
    latest.commands.restore(startFromTwo)
    index = packet.sequence.length - 1
    status.textContent = finish === "withhold" ? "Withheld at original TWO. The entering view is restored." : "Returned to original TWO."
    if (finish === "back") {
      host.open = false
      summary.focus({preventScroll: true})
    }
    finish = null
    target = null
    render()
  }

  function arrived() {
    index = target
    target = null
    if (index === 0) startFromTwo = latest.commands.capture()
    if (index === packet.sequence.length - 1) latest.commands.restore(startFromTwo)
    status.textContent = index === packet.sequence.length - 1
      ? "Returned to original TWO."
      : `${latest.door} · stop ${index + 1} of ${packet.sequence.length}.`
    render()
  }

  function render() {
    for (const control of controls) control.disabled = !packet
    next.disabled = !packet || index < 0 || index >= packet.sequence.length - 1 ||
      packet.sequence[index] !== latest.door
    roundabout.update(packet, latest)
    drawbridge.update(latest, packet != null)
    framing.update({...latest, cameraCourse:packet?.charts[latest.chart]?.camera_courses})
    if (!packet) return
    const scene = packet.charts[latest.chart]
    const row = scene.tuple[latest.door]
    const latestLeg = index > 0 && scene.legs[index - 1]
    const list = tag("ol")
    for (const key of packet.tuple_order) {
      const m = scene.tuple[key]
      list.append(tag("li", `${key} · ${number(m.gallery_degrees)}° from +Z toward +X · native ${number(m.native_degrees)}° from +X toward +Z.`))
    }
    report.replaceChildren(
      tag("p", `Source tuple ${packet.tuple_order.join(" → ")}. Course ${packet.sequence.join(" → ")}.`),
      tag("p", `${latest.chart} · ${row.door} · Eye (${point(row.eye)}), target (${point(row.target)}), Up (${point(row.up)}), Groundward (${point(row.groundward)}), Horse (${point(row.horse[0])}) → (${point(row.horse[1])}).`),
      tag("p", `Pocket ONE ${point(row.pockets[0].point)} at ${number(row.pockets[0].depth)}. Pocket TWO ${point(row.pockets[1].point)} at ${number(row.pockets[1].depth)}. ${packet.constitutional_two}.`),
      tag("p", `Survey forward (${point(row.bearing)}) · Eye to Door target (${point(row.eye_target_direction)}) · angular difference ${number(row.survey_to_eye_degrees)}°. Table Camera origin (${point(row.table.origin)}), forward (${point(row.table.forward)}), target (${point(row.table.target)}).`),
      tag("p", `FROM WITHIN this ROOMING. ${row.local_first ? "Original local FIRST available." : "Own directed FIRST NIL."} Acquired Pocket receiver and transverse ALONGSIDE remain NIL.`),
      list
    )
    residuals.replaceChildren(
      tag("p", latestLeg
        ? `${latestLeg.from} → ${latestLeg.toward} · relative turn ${number(latestLeg.delta_degrees)}°. Pocket ONE → TWO in target frame, then inverse ${latestLeg.inverse.map(p => `(${point(p)})`).join(" → ")}. Composed position and angle residuals ${number(latestLeg.two_residual)}, ${number(latestLeg.angular_residual)}°.`
        : "Begin at TWO to compose successive relative turns."),
      tag("p", `Native TWO closure · position residual ${number(scene.return_two.position_residual)} · angular residual ${number(scene.return_two.angular_residual)}°.`)
    )
    detail.hidden = row.door !== five
    if (detail.hidden) return
    const f = scene.five
    detail.replaceChildren(
      tag("h4", "FIVE · Purchasing Surfacing"),
      tag("p", `FIVE’s Table Camera aims at prepared Pocket TWO from (${point(f.camera.origin)}) through ${f.camera.axes.map(p => `(${point(p)})`).join(" · ")}. First stock obstruction ${f.camera.obstruction ? `(${point(f.camera.obstruction.point)})` : "NIL in the prepared course"}. Camera depth ${f.camera.depth == null ? "NIL" : number(f.camera.depth)}.`),
      tag("p", `Held Purchase origin (${point(f.purchase)}). Endpoint pivot ${f.quarter_degrees}° · left shift (${point(f.signed_left)}) · result ${f.recentered.map(p => `(${point(p)})`).join(" → ")}. Midpoint-pivot result ${f.midpoint.map(p => `(${point(p)})`).join(" → ")}. Inverse ${f.inverse.map(p => `(${point(p)})`).join(" → ")}.`),
      tag("p", `FOUR by FOUR within SIX gives ONE each side. Native rectangle ${point(f.native_screen)}. Prepared depth ${number(f.depth)} exceeds 1.72 by ${number(f.depth_residual)} EX-TENT. Actual receiver and independent OUTSTANDING mark NIL.`),
      tag("p", `FIVE signed gap and boundaries · ${f.boundaries.map(b => `${b.id} camera depth ${number(b.camera_depth)} · Screen edge (${point(b.screen_boundary)}) · backward gap residual ${b.gap_residual == null ? "NIL" : number(b.gap_residual)} · first Monitor obstruction ${b.first_obstruction ? point(b.first_obstruction) : "NIL"}`).join(" · ")}.`),
      tag("p", `Inherited gap through Table control · clipped span ${number(f.clipping.clipped_span)} · two signed boundary residuals (${point(f.clipping.residuals)}). No Camera fit or bearing issued.`),
      tag("p", `Centered PRETEND marks ${scene.marks.map(m => `${m.name} (${point(m.point)})`).join(" · ")}.`)
    )
  }

  function load() {
    if (packet || request || !latest) return
    const active = request = {}
    latest.commands.request(reply => {
      if (request !== active) return
      request = null
      packet = reply.course
      status.textContent = reply.refusal ?? "Idle in this ROOMING. Begin at TWO to compose the course."
      render()
    })
  }

  host.ontoggle = () => {
    if (host.open) load()
    else {
      roundabout.clear()
      drawbridge.reset()
      framing.close()
    }
  }
  function reset() {
    framing.interrupt("Gallery reset")
    packet = request = startFromTwo = target = finish = null
    index = -1
    sample.textContent = ""
    report.replaceChildren()
    residuals.replaceChildren()
    detail.replaceChildren()
    render()
  }
  return {binding, reset, update(door, chart, commands) {
    latest = {door, chart, commands}
    if (finish && door === two) return completeReturn()
    if (target != null && packet.sequence[target] === door) return arrived()
    sample.textContent = ""
    if (host.open) load()
    render()
  }}
}

function select(label, values, onChange) {
  const field = tag("label", label + " ")
  const control = tag("select")
  for (const [id, name] of values) {
    const option = tag("option", name)
    option.value = id
    control.append(option)
  }
  control.onchange = onChange
  field.append(control)
  return {field, control}
}

function roundaboutCourse() {
  const host = tag("details")
  host.dataset.roundaboutGallery = ""
  const reading = tag("p")
  const sight = tag("div")
  const status = tag("p")
  status.setAttribute("role", "status")
  status.tabIndex = -1
  const fold = tag("div")
  const cloth = tag("div")
  const registered = tag("p")
  const letterReading = tag("p")
  const pair = button("Regard opposite ROOMING", () => choosePair(row().opposite, pair))
  const left = button("Regard first 135° flank", () => choosePair(row().flanks[0], left))
  const right = button("Regard second 135° flank", () => choosePair(row().flanks[1], right))
  const camera = select("Comparison Camera", [["seated", "Seated"], ["table", "Table"]], restore)
  const pocket = select("Sightline target", [["0", "Pocket ONE"], ["1", "Pocket TWO"]], restore)
  const station = select("Prepared Station", [24, 25, 26, 27, 28].map(n => [n, `Station ${n}`]), render)
  const letter = select("Civic Letter", [], render)
  const through = button("PRETEND THROUGH", () => {
    projected = true
    paint()
    render()
    status.focus({preventScroll: true})
  })
  const back = button("Restore material sightline", () => {
    restore()
    through.focus({preventScroll: true})
  })
  host.append(tag("summary", "Roundabout Gallery · Valve–Collar and Detents"),
    reading, pair, left, right, camera.field, pocket.field, through, back, status, sight,
    tag("h4", "FOUR–FIVE–SIX fold and transverse comparisons"), fold,
    tag("h4", "Valve–Collar and four ordered Sailcloth Purchases"), cloth,
    station.field, registered, letter.field, letterReading)

  let scene
  let latest
  let projected = false

  function row() {
    return scene.courses[latest.door]
  }

  function choosePair(door, control) {
    if (latest.commands.pending()) return
    restore()
    latest.commands.navigate(door, control)
  }

  function paint() {
    const native = scene && latest.native.courses[latest.door]
    latest.commands.projectRoundabout(projected ? native.courses[pocket.control.value][camera.control.value] : null)
  }

  function restore() {
    projected = false
    if (!scene) return
    paint()
    render()
  }

  function render() {
    if (!scene) return
    const current = row()
    const m = scene.fold
    const collar = scene.collar
    const comparison = collar.comparison
    const finite = comparison.finiteParallel
    const course = current.courses[pocket.control.value]
    const ray = course[camera.control.value]
    const center = ray.samples[0]
    const count = ray.samples.length
    const visibility = ray.visible === count ? "Exposed at all samples" :
      ray.visible === 0 ? "Occluded at all samples" : "Partially occluded across the samples"
    reading.textContent = `${latest.door} · ${current.office}. Centered bearing ${current.centered}° · opposite ${current.opposite} · 135° flanks ${current.flanks.join(" / ")}. Surveyed bearing extends to ${point(current.extended)}.`
    through.disabled = projected || ray.visible === count || !ray.samples.some(sample => sample.cuts.length)
    back.disabled = !projected
    status.textContent = projected
      ? "PRETEND THROUGH · projected sights are drawn across the original stock. Material sightline retained."
      : `${visibility}. ${ray.visible} of ${count} rays clear. ${scene.first_missing}`
    const samples = tag("ol")
    for (const [index, sample] of ray.samples.entries()) {
      const cuts = sample.cuts.map(cut =>
        `${cut.stock.replace("cb:", "")} at ${point(cut.interval)}; ${cut.faces.map(face => `(${point(face.point)})`).join(" → ")}`)
      samples.append(tag("li", `${index === 0 ? "Center" : `Corner ${index}`} depth ${number(sample.depth)} · ${cuts.join(" · ") || (sample.depth <= 0 ? "behind the Camera" : "clear of tested stock")}.`))
    }
    sight.replaceChildren(
      tag("p", `${course.source} · comparison ray (${point(ray.origin)}) → (${point(center.point)}). Aperture depth ${ray.aperture_depth == null ? "NIL" : number(ray.aperture_depth)}, ${ray.inside_aperture ? "inside footprint" : "no inside cut"}.`),
      samples,
      tag("p", `Separate finite Table stock · ${ray.samples.filter(sample => sample.table_stock).length} of ${count} intersect · ${ray.samples.flatMap(sample => sample.table_stock ? [point(sample.table_stock.interval)] : []).join(" / ") || "no interval"}.`),
      tag("p", `Signed depth of Valve exit, Cup, Collar and four transported Cloth corners · ${point(ray.cloth_depths)}.`),
      tag("p", `Prepared COB mark (${point(current.cob.mark)}) · signed Camera-course depth ${number(current.cob.signed_depth)} · lateral residual ${number(current.cob.residual)}. Same-occurrence Netting and Macaroni Tunnel join NIL.`)
    )
    fold.replaceChildren(
      tag("p", `Original ${m.original.map(point).join(" / ")} · folded ${m.folded.map(point).join(" / ")} · inverse ${m.returned.map(point).join(" / ")}.`),
      tag("p", `SIX (${point(m.six_transverse)}) divides ${number(m.width)} into ${point(m.division)}. TWO extended (${point(m.two_extended)}), gap ${number(m.two_gap)}. Pivoting the entire material gives signed depth ${number(m.adverse_depth)} behind the origin.`),
      tag("p", `EIGHT (${point(m.eight_transverse)}) divides the same course into ${point(m.eight_division)}. Signed transverse travel ${number(m.eight_transverse_depth)}. EIGHT depths for FOUR, split and FIVE (${point(m.eight_course_depths)}). Pocket separation X component ${number(m.eight_pockets_x)}.`),
      tag("p", `1.23 through the SIXTH. 1.32 through the SEVENTH, UP OVER ACROSS 1.23. The ${number(m.interval)} interval retains ${m.lower} numerically. The detached ${number(m.rise_trial)} rise is separate from the Wall hinge trial. A physical Wall-to-Floor fit remains open.`)
    )
    const ordered = tag("ol")
    for (const route of collar.ordered) ordered.append(tag("li", route.map(point).join(" → ")))
    cloth.replaceChildren(
      tag("p", `Station 24 section (${point(collar.section)}) · Valve exit (${point(comparison.archivedExit)}) · Cup (${point(collar.cup)}) · Collar (${point(collar.origin)}). Collar elevation equals the arithmetic midpoint ${collar.arithmetic_midpoint}.`),
      tag("p", `${comparison.why} Signed gap ${number(comparison.planeSeparation)}. Detached projection (${point(collar.detached_projection)}) · lateral excess ${number(finite.signedLateralExcess)} · vertical excess ${number(finite.signedVerticalExcess)}. Even redirected, the archived segment is ${number(collar.length_shortfall)} short of the nearest Cloth point. Native Station 24 occupied Pan margin ${number(collar.station_24_pan_margin)}.`),
      ordered
    )
    const filed = scene.stations.find(item => String(item.station) === station.control.value)
    registered.textContent = `Station ${filed.station} · ${filed.id} · sample ${filed.sample}, relative bearing ${filed.bearing}° · filed plan bearing ${filed.plan_bearing}° · helical UP ${filed.helical_up} · trial UP ${number(filed.signed_up)} · filed Letter ${filed.letter}. Reference (${point(filed.reference)}) → trial (${point(filed.trial)}).`
    if (!letter.control.options.length) {
      for (const item of scene.letters) {
        const option = tag("option", [item.id, item.letter || item.glyph].filter(Boolean).join(" · "))
        option.value = item.id
        letter.control.append(option)
      }
    }
    letterReading.textContent = `${letter.control.value}. Existing E Detent in its local frame (${point(scene.existing_e.local_e)}). ${scene.detent_refusal}`
  }

  host.ontoggle = () => {
    if (!host.open) restore()
  }

  return {host, clear: restore, update(packet, current) {
    host.hidden = !packet
    if (!packet) {
      if (latest) restore()
      scene = latest = null
      host.open = false
      return
    }
    const native = packet.charts.A.roundabout
    scene = packet.charts[current.chart].roundabout
    if (current.door !== latest?.door) projected = false
    latest = {...current, native}
    if (host.open) paint()
    render()
  }}
}
