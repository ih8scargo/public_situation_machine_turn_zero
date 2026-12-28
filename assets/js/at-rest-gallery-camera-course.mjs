export function galleryCameraCourse({tag, button, select, labeled, point, number}) {
  const host = tag("details")
  host.dataset.galleryCameraCourses = ""
  const summary = tag("summary", "Bellows Camera and reciprocal Lily Pads")
  const courses = select([
    ["0", "/02 → /04 → /06"],
    ["1", "/08 → /01 → /02"],
    ["2", "Full circuit from /02"]
  ])
  const cameras = select([
    ["eye", "Seated EYE toward Door"], ["eye_table", "Seated EYE toward structural TABLE"],
    ["center_camera", "Common CENTER toward enclosing EIGHT"],
    ["door_camera", "TABLE toward Door"], ["table", "TABLE toward native Pocket TWO"]
  ])
  const slices = select([["0", "Bellows 0"], ["1", "Bellows 1"], ["2", "Bellows 2"], ["3", "YT PRETEND"]])
  courses.setAttribute("aria-label", "Camera course")
  cameras.setAttribute("aria-label", "Compare Camera")
  slices.setAttribute("aria-label", "Bellows slice")
  const station = tag("p")
  station.dataset.cameraCourseStop = ""
  station.setAttribute("role", "status")
  const bearing = tag("p")
  bearing.dataset.cameraCourseBearings = ""
  const aim = tag("p")
  aim.dataset.cameraCourseAim = ""
  const transfer = tag("p")
  transfer.dataset.cameraCourseStep = ""
  const aperture = tag("p")
  const lily = tag("p")
  const bellows = tag("p")
  bellows.dataset.cameraCourseBellows = ""
  const editable = tag("p")
  editable.dataset.cameraCourseEditable = ""
  const ahead = button("Next Camera stop", () => step(1))
  const reverse = button("Previous Camera stop", () => step(-1))
  const regard = button("Regard this Camera", () => {
    if (!course) return
    if (!savedView) savedView = latest.commands.capture()
    const camera = row()[cameras.value].render
    latest.commands.lookCourseCamera(camera)
    station.textContent = `${path()[index]} · ${row()[cameras.value].source} · prepared Camera`
  })
  const back = button("BACK from Camera course", () => {
    close()
    host.open = false
    summary.focus({preventScroll:true})
  })
  const withhold = button("Withhold Camera course", () => {
    restore()
    render()
    station.textContent += " · Camera withheld; entering view restored."
  })
  host.append(summary, labeled("Camera course", courses), ahead, reverse,
    labeled("Compare Camera", cameras), regard, withhold, back, station, bearing, aim,
    transfer, aperture, lily, labeled("Bellows slice", slices), bellows, editable)

  let latest
  let course
  let framing
  let savedView
  let index = 0
  let previous
  let visited = []

  const path = () => course.paths[Number(courses.value)]
  const row = () => course.rows[path()[index]]
  function step(direction) {
    if (!course || !path()[index + direction]) return
    restore()
    previous = path()[index]
    index += direction
    visited.push(path()[index])
    render()
  }

  function restore() {
    const view = savedView
    savedView = null
    if (view) latest.commands.restore(view)
  }

  function close() {
    restore()
    previous = null
    index = 0
    visited = []
  }

  function render() {
    host.hidden = !course
    if (!course || !host.open) return
    const current = row()
    const camera = current[cameras.value]
    const p = current.pivot
    const d = previous && course.steps[previous][current.door]
    const slice = course.bellows[Number(slices.value)]
    const cuts = values => values.map(v => {
      const c = v.incidence
      return `${v.face} ${c?.inside && c.parameter > 0 ? "HIT" : "MISS"} · depth ${number(c?.parameter)} · incidence ${number(c?.signed)} · return ${point(v.return)}`
    }).join(" / ")
    if (!visited.length) visited.push(current.door)
    station.textContent = `${current.door} · stop ${index + 1} of ${path().length} · PRETEND · history ${visited.join(" → ")}`
    const b = current.bearings
    bearing.textContent = `Native A plan · CENTER→Q ${number(b.middle)}° · EYE→Door ${number(b.seated)}° · Door→TABLE ${number(b.door_table)}° · TABLE→Door ${number(b.table_door)}° · TABLE→TWO raw ${number(b.raw)}° · turned LEFT ${number(b.offset)}°. M ${point(current.middle)} · Q ${point(current.shell.point)} · shell ${current.shell.faces.join(" + ")}.`
    aim.textContent = `${camera.id} · ${camera.source} · origin ${point(camera.origin)} · target ${point(camera.target)} · forward ${point(camera.forward)} · RIGHT / UP / back ${camera.axes.map(point).join(" / ")} · pitch ${number(camera.pitch)}° · hand ${number(camera.handedness)} · finite depth ${number(camera.depth)} · ${camera.state} · first stock ${point(camera.obstruction)}.`
    if (camera.structural_table) aim.textContent += ` Structural TABLE ${point(camera.structural_table)} · finished TABLE ${point(camera.finished_table)} · return residual ${number(camera.mount_inverse)}.`
    transfer.textContent = (d
      ? `${previous} → ${current.door} · Δ CENTER ${number(d.middle)}° · Δ EYE ${number(d.seated)}° · Δ TABLE→Door ${number(d.table_door)}° · Δ raw aim ${number(d.raw)}° · Δ LEFT ${number(d.offset)}°. `
      : "") + `TABLE RIGHT ${point(p.right)} · +90° candidate ${point(p.candidate)} · signed dot ${number(p.test)} · elected comparison ${number(p.degrees)}° · LEFT offset ${point(p.offset)}. I ${point(p.center)} · L ${point(p.left)} · XT ${point(p.xt)}. Endpoint after one shift ${p.once.map(point).join(" → ")} · midpoint ${p.midpoint.map(point).join(" → ")} · BACK translation ${p.translated_inverse.map(point).join(" → ")} · BACK right ${point(p.turn_inverse)}. EYE trial at native TWO ${point(current.eye_trial.origin)} · unturned ${point(current.eye_trial.unturned)} · RIGHT ${point(current.eye_trial.right)} · LEFT ${point(current.eye_trial.left)} · XT ${point(current.eye_trial.xt)}.`
    aperture.textContent = `Ordered receiving Square ${current.square.corners.map(point).join(" → ")} · normal ${point(current.square.normal)} · incoming ${point(current.square.incident)} · reciprocal ${point(current.square.reciprocal)}. ${course.first_missing}`
    lily.textContent = `Lily Pads ${course.lily.order.join(" → ")} OVER ACROSS ${course.lily.order.join(" → ")} · signed filed intervals ${course.lily.endpoints.map(pair => pair.map(point).join(" → ")).join(" / ")}. M schedule assignment and mounted next LANDINGING NIL.`
    bellows.textContent = `${slice.office} · ${number(slice.filed_elevation)} · origin ${point(slice.from)} · direction ${point(slice.direction)} · ${cuts(slice.original)}.` +
      (slice.preview ? ` YT +.005 PRETEND · ${cuts(slice.preview)}.` : "") +
      (current.door === "ROOMING/05" ? ` Inherited EYE deflection depths ${point(course.fifth_controls.eye.ordered.map(mark => mark.camera_depth))} · /05 TABLE clipped interval ${number(course.fifth_controls.table.clipped_span)}.` : "")
    const e = framing?.editable_camera
    editable.textContent = e ? `Editable TWO at retained ${e.door} · target ${point(e.target)} · signed dot ${number(e.pivot.test)} · LEFT ${point(e.pivot.offset)}. Original FIRST and File held in this ROOMING.` : ""
    ahead.disabled = index === path().length - 1
    reverse.disabled = index === 0
  }

  courses.onchange = () => { close(); render() }
  cameras.onchange = () => { restore(); render() }
  slices.onchange = render
  host.ontoggle = () => { if (host.open) render(); else close() }

  return {host, close() { close(); host.open = false }, update(current, packet) {
    if (latest && current.door !== latest.door) close()
    latest = current
    course = current.cameraCourse
    framing = packet
    render()
  }}
}
