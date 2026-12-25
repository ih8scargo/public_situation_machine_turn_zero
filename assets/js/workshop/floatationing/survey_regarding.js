import {add, far, look, near, scale} from "./renderer.js"

const num = n => Number(n.toFixed(6))
const point = p => "(" + p.map(num).join(", ") + ")"
const points = values => values.map(point).join(" → ")

export function mountSurveyRegarding(data, get, on, camera) {
  const survey = data.survey
  const field = name => get("survey-" + name)
  const bearing = field("bearing"), chart = field("chart"), tilt = field("tilt")
  const segment = field("segment")
  let reversed = false, illuminated = false, selected = 0

  function ordered() {
    const rows = survey.course.forward
    return reversed ? rows.toReversed().map(row => ({
      ...row, from: row.toward, toward: row.from, entry: row.exit, exit: row.entry
    })) : rows
  }

  function chooseCourse(enabled) {
    illuminated = enabled
    if (enabled) bearing.value = survey.course.id
    selected = 0
    camera.paint()
  }

  for (const control of [bearing, chart, tilt]) on(control, "change", camera.paint)
  on(segment, "change", () => {
    selected = ordered().findIndex(row => row.address === segment.value)
    camera.paint()
  })
  on(field("reverse"), "click", () => {
    selected = ordered().length - 1 - selected
    reversed = !reversed
    camera.paint()
  })
  on(field("course"), "click", () => chooseCourse(!illuminated))
  on(field("leave"), "click", camera.leave)

  return {
    enter(course) { chooseCourse(course) },
    frame(lens) {
      const row = survey.bearings.find(row => row.id === bearing.value)
      const native = reversed ? row.native.toReversed() : row.native
      const [eye] = native
      const radians = Number(tilt.value) * Math.PI / 180
      const direction = scale(row.direction, reversed ? -Math.cos(radians) : Math.cos(radians))
      direction[1] = Math.sin(radians)
      return {
        row, native, direction, camera: look(eye, add(eye, direction), lens),
        course: illuminated ? ordered() : null, selected
      }
    },
    render(frame, optical) {
      field("panel").hidden = !frame
      if (!frame) return
      const {row, native, course} = frame
      const side = chart.value
      const signed = row.signed[side]
      const coursePoints = reversed ? signed.points.toReversed() : signed.points
      const radians = Number(tilt.value) * Math.PI / 180
      const surveyDirection = reversed ? signed.return_direction : signed.direction
      const normal = add(scale(surveyDirection, Math.cos(radians)), scale(signed.up, Math.sin(radians)))
      field("reverse").setAttribute("aria-pressed", String(reversed))
      field("course").setAttribute("aria-pressed", String(illuminated))
      field("course-panel").hidden = !course
      bearing.disabled = illuminated
      tilt.disabled = illuminated
      field("reading").textContent = row.id + " · chart " + side + " · " +
        (course ? "Lattice overview" : "Virtual camera") + " · " +
        (reversed ? "survey Door → threshold → first → Eye" : "Eye → first → threshold → survey Door") +
        " · horizontal survey yaw " + num(row.yaw) + "° · survey pitch " + num(row.pitch) + "°" +
        (course ? "" : " · elected virtual tilt " + tilt.value + "° · " + (optical?.door ?? "Viewport unavailable."))

      field("evidence").textContent =
        survey.source + " · native " + points(native) + " · signed " + points(coursePoints) +
        " · signed survey direction " + point(reversed ? signed.return_direction : signed.direction) +
        (course ? "" : " · signed virtual look " + point(normal)) +
        " · signed Door corners " + points(signed.outline) + " · source cut UV " + point(row.cut.uv) +
        " at " + num(row.cut.parameter) + " EX-TENTS · virtual near/far " + near + "/" + far +
        " · 180° survey trial " + (row.opposite_trial ?? "misses the finite surveyed doors") +
        " · mounted camera and door held. Same-Thing Folder File registration held."

      if (!course) return
      const chosen = course[selected]
      const options = course.map(row => new Option(row.address, row.address))
      if ([...segment.options].some((option, i) => option.value !== options[i]?.value) ||
          segment.options.length !== options.length) segment.replaceChildren(...options)
      segment.value = chosen.address
      const signedEndpoints = chosen.signed[side]
      const entry = chosen.entry?.id ?? "survey endpoint"
      const exit = chosen.exit?.id ?? "survey endpoint"
      field("segment-reading").textContent =
        chosen.address + " · " + points(reversed ? signedEndpoints.toReversed() : signedEndpoints) +
        " · " + num(chosen.extent) + " EX-TENTS · " + entry + " → " + exit +
        " · " + (optical?.segments?.[selected] ?? "Optical view unavailable.") +
        " · occupancy unassessed · qualified opening, Purchase and passage held."
      field("ledger").replaceChildren(...course.map((row, index) => {
        const item = document.createElement("li")
        item.textContent = row.address + " · " + num(row.extent) + " EX-TENTS · " +
          (row.exit?.interface ?? "survey endpoint") + " · " +
          (optical?.segments?.[index] ?? "Optical view unavailable.")
        if (index === selected) item.setAttribute("aria-current", "step")
        return item
      }))
    }
  }
}
