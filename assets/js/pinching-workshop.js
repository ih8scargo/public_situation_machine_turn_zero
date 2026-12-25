import {add, cross, dot, scale, subtract} from "./workshop/floatationing/renderer.js"

const epsilon = 1e-9
const norm = value => Math.hypot(...value)
const finitePoint = value => Array.isArray(value) && value.length === 3 && value.every(Number.isFinite)
const unitAxis = value => finitePoint(value) && Math.abs(norm(value) - 1) < epsilon
const extent = (from, toward) => norm(subtract(toward, from))

export function rotation(origin, axis, angle) {
  const radians = angle * Math.PI / 180
  const cosine = Math.cos(radians)
  const sine = Math.sin(radians)
  const vector = v => add(add(scale(v, cosine), scale(cross(axis, v), sine)),
    scale(axis, dot(axis, v) * (1 - cosine)))
  return {point: p => add(origin, vector(subtract(p, origin))), vector}
}

export function regardPinching(source, settings) {
  const {workshop, center} = source
  const {first, second, central, knuckle, order} = settings
  const lines = workshop?.lines
  if (lines?.length !== 2 || lines[0].id === lines[1].id || !lines.every(line =>
    finitePoint(line.from) && finitePoint(line.toward) && extent(line.from, line.toward) > epsilon &&
    line.parameter?.[0] === 0 && line.parameter?.[1] === 1)) {
    return {refusal: "Recover two distinct ordered finite filed Line sources."}
  }
  if (!finitePoint(center) || !finitePoint(workshop.relative_pivot) ||
      !unitAxis(workshop.central_axis) || !unitAxis(workshop.relative_axis)) {
    return {refusal: "The filed comparison axes or fixed reference are unavailable."}
  }
  if (![first, second].every(value => Number.isFinite(value) && value >= 0 && value <= 1)) {
    return {refusal: "Enter a parameter from 0 to 1 for each filed Line."}
  }
  if (![central, knuckle].every(angle => Number.isFinite(angle) && Math.abs(angle) <= 180) ||
      !["ordered", "reverse"].includes(order)) {
    return {refusal: "Use a signed comparison angle from −180° to 180° and a filed order."}
  }

  const parent = rotation(center, workshop.central_axis, central)
  const relative = rotation(workshop.relative_pivot, workshop.relative_axis, knuckle)
  const undoParent = rotation(center, workshop.central_axis, -central)
  const undoRelative = rotation(workshop.relative_pivot, workshop.relative_axis, -knuckle)
  const ordered = point => parent.point(relative.point(point))
  const reversed = point => relative.point(parent.point(point))
  const applyChild = order === "ordered" ? ordered : reversed
  const restoreChild = order === "ordered"
    ? point => undoRelative.point(undoParent.point(point))
    : point => undoParent.point(undoRelative.point(point))

  const readings = lines.map((line, index) => {
    const parameter = index === 0 ? first : second
    const original = add(line.from, scale(subtract(line.toward, line.from), parameter))
    const apply = index === 0 ? parent.point : applyChild
    const restore = index === 0 ? undoParent.point : restoreChild
    const transformed = apply(original)
    return {
      line, parameter, original, transformed,
      transformedLine: [apply(line.from), apply(line.toward)],
      inverseResidual: extent(original, restore(transformed))
    }
  })
  const [from, toward] = readings.map(row => row.transformed)
  const displacement = subtract(toward, from)
  const chord = norm(displacement)
  const childPoint = readings[1].original
  return {
    readings, from, toward, displacement, chord,
    direction: chord > epsilon ? scale(displacement, 1 / chord) : null,
    orderGap: extent(ordered(childPoint), reversed(childPoint)),
    inverseResidual: Math.max(...readings.map(row => row.inverseResidual))
  }
}

const fixed = n => Number(n.toFixed(6)).toString()
const pretty = p => "(" + p.map(fixed).join(", ") + ")"

function drawLines(canvas, result, center, signed) {
  const ink = canvas.getContext("2d")
  if (!ink) return
  const view = native => {
    const [x, y, z] = signed(native)
    return [x + .55*z, -y - .38*z]
  }
  const paths = result.readings.flatMap(row => [
    {points:[row.line.from,row.line.toward],color:"#72b0bb"},
    {points:row.transformedLine,color:"#d7c18d"}
  ])
  paths.push({points:[result.from,result.toward],color:"#ff995f"})
  const bounds = paths.flatMap(path => path.points).concat([center]).map(view)
  const min = [0,1].map(axis => Math.min(...bounds.map(point => point[axis])))
  const max = [0,1].map(axis => Math.max(...bounds.map(point => point[axis])))
  const scale = Math.min(...[canvas.width,canvas.height].map((size,axis) =>
    (size - 44) / Math.max(.15,max[axis] - min[axis])))
  const plot = native => view(native).map((value,axis) =>
    ([canvas.width,canvas.height][axis] / 2) + scale*(value - (min[axis]+max[axis])/2))
  ink.fillStyle = "#14232c"
  ink.fillRect(0,0,canvas.width,canvas.height)
  for (const {points,color} of paths) {
    ink.strokeStyle = color
    ink.lineWidth = 2
    ink.beginPath()
    ink.moveTo(...plot(points[0]))
    ink.lineTo(...plot(points[1]))
    ink.stroke()
  }
  for (const [mark,color] of [[center,"#eee8dc"],[result.from,"#ff995f"],[result.toward,"#ff995f"]]) {
    const [x,y] = plot(mark)
    ink.fillStyle = color
    ink.fillRect(x-3,y-3,6,6)
  }
}

export function mountPinchingWorkshop(panel, source, authorize, signedFive) {
  const {workshop} = source
  const detail = document.createElement("details")
  detail.dataset.pinching = ""
  detail.innerHTML = `
    <summary>PINCHING Workshop · PRETEND</summary>
    <div class="diorama-controls">
      <label>Parent Line parameter <input data-pinching-first type="number" min="0" max="1" value="0.5" step="any"></label>
      <label>Child Line parameter <input data-pinching-second type="number" min="0" max="1" value="0.5" step="any"></label>
      <label>Central PITTONING angle <input data-pinching-central type="number" min="-180" max="180" value="0" step="any"></label>
      <label>Relative Knuckle angle <input data-pinching-knuckle type="number" min="-180" max="180" value="0" step="any"></label>
      <label>Signed chart <select data-pinching-chart><option>A</option><option>B</option></select></label>
    </div>
    <div class="diorama-controls">
      <button type="button" data-pinching-action="ordered">Regard directed Line</button>
      <button type="button" data-pinching-action="reverse">Regard reverse order</button>
      <button type="button" data-pinching-action="decline">Decline edits</button>
      <button type="button" data-pinching-action="return">Return to initial Workshop regard</button>
    </div>
    <canvas data-pinching-scene width="560" height="210" role="img"
      aria-label="Fixed CENTER, original and moved member lines, and emitted FROM to TOWARD line"
      style="width:100%;max-width:560px;height:auto"></canvas>
    <p data-pinching-status role="status"></p>
    <pre data-pinching-reading style="white-space:pre-wrap;overflow-wrap:anywhere" aria-live="polite"></pre>`
  panel.append(detail)
  const field = key => detail.querySelector("[data-pinching-" + key + "]")
  const keys = ["first", "second", "central", "knuckle"]
  const initial = {first:.5, second:.5, central:0, knuckle:0, order:"ordered", chart:source.source_chart}
  let state = initial
  let request = 0
  const controls = () => {
    for (const key of keys) field(key).value = state[key]
    field("chart").value = state.chart
  }
  const render = result => {
    const output = field("reading")
    if (result.refusal) {
      field("status").textContent = result.refusal
      return
    }
    const point = p => pretty(signedFive(source, p, state.chart))
    const vector = p => pretty(signedFive(source, p, state.chart, true))
    const occurrence = workshop.occurrence
    const file = occurrence.file?.id ?? occurrence.file ?? "unavailable"
    drawLines(field("scene"), result, source.center, native => signedFive(source,native,state.chart))
    output.dataset.chart = state.chart
    output.dataset.order = state.order
    output.textContent = [
      workshop.phase + " · " + source.source + " · " + workshop.revision,
      occurrence.role + " · " + occurrence.reference + " · TURN " + occurrence.turn,
      "File " + file + (occurrence.file?.revision ? " · revision " + occurrence.file.revision : "") +
        " · TERM " + (occurrence.term ?? "unavailable"),
      workshop.relation,
      "Fixed reliable CENTER " + point(source.center) + " · selected Card face CENTER " + point(source.selected_face_center),
      ...source.points.map(hit => "Constructed finite hit · " + hit.face + " · " + point(hit.point)),
      "Appointed FIVE point · held. " + workshop.first_missing,
      "Central PITTONING " + fixed(state.central) + "° · axis " + vector(workshop.central_axis),
      "Relative Knuckle " + fixed(state.knuckle) + "° · axis " + vector(workshop.relative_axis) +
        " · parent-local pivot " + point(workshop.relative_pivot),
      ...result.readings.flatMap(({line, parameter, original, transformed, transformedLine}, i) => [
        (i === 0 ? "Parent" : "Child") + " · " + line.id + " · parameter " + fixed(parameter) + " in [0, 1]",
        "Filed FROM " + point(line.from) + " TOWARD " + point(line.toward) + " · direction " + vector(line.direction),
        "Transformed Line FROM " + point(transformedLine[0]) + " TOWARD " + point(transformedLine[1]),
        "Selected point " + point(original) + " → " + point(transformed)
      ]),
      "Emitted FROM " + point(result.from) + " TOWARD " + point(result.toward),
      "Displacement " + vector(result.displacement) + " · chord " + fixed(result.chord),
      result.direction ? "Direction " + vector(result.direction) : "Coincident at comparison tolerance · direction unavailable.",
      "Developed path held · " + state.order + " order · alternate child point difference " + fixed(result.orderGap),
      "Inverse residual " + result.inverseResidual.toExponential(2)
    ].join("\n")
  }
  const apply = (next, message) => {
    const serial = ++request
    authorize(next.chart, admitted => {
      if (serial !== request || !detail.isConnected) return
      if (!admitted) {
        field("reading").replaceChildren()
        for (const control of detail.querySelectorAll("input, select, button")) control.disabled = true
        field("status").textContent = "The Workshop source is no longer current in this owner scope."
        return
      }
      const result = regardPinching(source, next)
      if (result.refusal) {
        field("status").textContent = result.refusal
        return
      }
      state = next
      controls()
      render(result)
      field("status").textContent = message
    })
  }
  for (const button of detail.querySelectorAll("[data-pinching-action]")) {
    button.addEventListener("click", () => {
      const order = button.dataset.pinchingAction
      if (order === "return") return apply(initial, "Initial Workshop regard restored.")
      if (order === "decline") return apply(state, "Edits declined. Prior regard retained.")
      const settings = Object.fromEntries(keys.map(key => [key, field(key).valueAsNumber]))
      apply({...settings, order, chart:field("chart").value}, "PRETEND Line regarded.")
    })
  }
  field("chart").addEventListener("change", () => {
    apply({...state, chart:field("chart").value}, "Same Workshop source in the selected chart.")
  })
  controls()
  render(regardPinching(source, state))
}
