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
  box.replaceChildren(...controls, status, sample, report, residuals, detail)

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

  host.ontoggle = () => { if (host.open) load() }
  function reset() {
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
