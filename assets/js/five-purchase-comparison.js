import {add, cross, dot, scale, subtract, unit} from "./workshop/floatationing/renderer.js"

const distance = (a, b) => Math.hypot(...subtract(a, b))

// The origins and axes come from the filed profile. These are rigid comparison
// transforms on reference points. No material bend or joint constraint is implied.
function rotation(origin, axis, angle) {
  const radians = angle * Math.PI / 180
  const cosine = Math.cos(radians)
  const sine = Math.sin(radians)
  const vector = v => add(add(scale(v, cosine), scale(cross(axis, v), sine)),
    scale(axis, dot(axis, v) * (1 - cosine)))
  return {point: p => add(origin, vector(subtract(p, origin))), vector}
}

export function poseFive(source, central, knuckle, mode) {
  if (![central, knuckle].every(v => Number.isFinite(v) && Math.abs(v) <= 180)) {
    return {refusal: "Enter signed comparison angles between −180° and 180°. Mounted limits remain held."}
  }
  if (!["original", "central", "knuckle", "ordered", "reverse"].includes(mode)) {
    return {refusal: "This comparison order is unavailable."}
  }
  const q1 = ["original", "knuckle"].includes(mode) ? 0 : central
  const q2 = ["original", "central"].includes(mode) ? 0 : knuckle
  const pivot = source.points[0].point
  const p = rotation(source.center, source.basis.normal, q1)
  const r = rotation(pivot, source.basis.u, q2)
  const unp = rotation(source.center, source.basis.normal, -q1)
  const unr = rotation(pivot, source.basis.u, -q2)
  const ordered = point => p.point(r.point(point))
  const reversed = point => r.point(p.point(point))
  const reverse = mode === "reverse"
  const apply = reverse ? reversed : ordered
  const restore = reverse ? point => unp.point(unr.point(point)) : point => unr.point(unp.point(point))
  const original = source.points.map(({point}) => point)
  const points = original.map(apply)
  return {
    q1, q2, points, corners: source.corners.map(apply), center: source.center,
    relativePivot: reverse ? pivot : p.point(pivot),
    relativeAxis: reverse ? source.basis.u : p.vector(source.basis.u),
    chord: distance(...points),
    travel: points.map((point, index) => distance(point, original[index])),
    gapFromOtherOrder: Math.max(...original.map(point => distance(ordered(point), reversed(point)))),
    inverseResidual: Math.max(...original.concat(source.corners).map(point => distance(restore(apply(point)), point)))
  }
}

export function signedFive(source, point, chart, vector = false) {
  if (chart === "A") return point
  if (chart !== "B") throw new RangeError("Unknown signed chart")
  const {native, table, basis} = source.affine
  const local = vector ? point : subtract(point, native)
  const signed = [0,1,2].map(i => basis.reduce((sum, axis, j) => sum + axis[i] * local[j], 0))
  return vector ? signed : add(table, signed)
}

const fixed = n => Number(n.toFixed(6)).toString()
const tuple = p => "(" + p.map(fixed).join(", ") + ")"

function draw(canvas, source, pose) {
  const ctx = canvas.getContext("2d")
  if (!ctx) return
  const {width, height} = canvas
  const ink = "#eaf0e8", original = "#79bcb5", placed = "#fbd092"
  const {center, basis, corners} = source
  const extent = Math.max(...corners.map(p => distance(p, center)),
    ...pose.corners.map(p => distance(p, center)))
  const size = Math.min(85, width / 5) / extent
  ctx.fillStyle = "#111f29"
  ctx.fillRect(0,0,width,height)
  ctx.font = "14px system-ui"
  ctx.fillStyle = ink
  ctx.fillText("Face-on · filed FIVE", 15, 23)
  ctx.fillText("Signed section · same scale", width/2+15, 23)
  const border = (points, project, color) => {
    ctx.beginPath()
    points.forEach((p,i) => ctx[i ? "lineTo" : "moveTo"](...project(p)))
    ctx.closePath()
    ctx.strokeStyle = color
    ctx.stroke()
  }
  const marker = (point, project, color, radius) => {
    ctx.beginPath()
    ctx.arc(...project(point),radius,0,2*Math.PI)
    ctx.fillStyle = color
    ctx.fill()
  }
  const sectionDirection = unit(add(basis.u, basis.v))
  for (const [index, horizontal, vertical] of [[0,basis.u,basis.v],[1,sectionDirection,basis.normal]]) {
    const project = p => {
      const offset = subtract(p,center)
      return [width*(index ? .75 : .25)+size*dot(horizontal,offset),height/2-size*dot(vertical,offset)]
    }
    border(corners,project,original)
    border(pose.corners,project,placed)
    marker(center,project,ink,4)
    source.points.forEach(({point}) => marker(point,project,original,3))
    pose.points.forEach(point => marker(point,project,placed,3))
  }
  ctx.fillStyle = original
  ctx.fillText("Filed profile",15,height-15)
  ctx.fillStyle = placed
  ctx.fillText("PRETEND pose",115,height-15)
  ctx.fillStyle = ink
  ctx.fillText("Fixed CENTER",230,height-15)
}

export function mountFiveComparison(root, source, authorize = (_, reply) => reply(true)) {
  if (!root) return
  root.replaceChildren()
  const title = document.createElement("h3")
  title.textContent = "Independent FIVE purchasing comparison"
  root.append(title)
  if (!source?.points) {
    const held = document.createElement("p")
    held.textContent = source?.refusal ?? "Recover the current eligible filed profile."
    root.append(held)
    return
  }
  const panel = document.createElement("div")
  panel.innerHTML = `
    <p>PRETEND · signed references on the current filed profile</p>
    <div class="diorama-controls">
      <label>Central PITONING angle <input data-central type="number" min="-180" max="180" value="0" step="any"></label>
      <label>Relative Knuckle angle <input data-knuckle type="number" min="-180" max="180" value="0" step="any"></label>
      <label>Signed chart <select data-five-chart><option>A</option><option>B</option></select></label>
    </div>
    <div class="diorama-controls" aria-label="PRETEND comparison order">
      <button type="button" data-pose="central">Central only</button>
      <button type="button" data-pose="knuckle">Knuckle only</button>
      <button type="button" data-pose="ordered">Ordered together</button>
      <button type="button" data-pose="reverse">Reverse-order comparison</button>
      <button type="button" data-five-return>Return to prior FIVE comparison</button>
    </div>
    <canvas width="560" height="240" role="img" aria-label="Filed reference and positioned FIVE in face-on and signed section"></canvas>
    <pre data-five-reading style="white-space:pre-wrap;overflow-wrap:anywhere" aria-live="polite"></pre>
    <fieldset>
      <legend>H35 · conditioned comparison</legend>
      <label>Footholding <select data-footing></select></label>
      <button type="button" data-five-condition-action="adjust">Regard adjustment</button>
      <button type="button" data-five-condition-action="decline">Decline adjustment</button>
      <button type="button" data-five-condition-action="return">Return from conditioning</button>
      <p data-five-condition role="status"></p>
    </fieldset>`
  root.append(panel)
  const select = key => panel.querySelector("[data-" + key + "]")
  const central = select("central"), knuckle = select("knuckle"), chart = select("five-chart")
  const footing = select("footing"), output = select("five-reading")
  const canvas = panel.querySelector("canvas")
  canvas.style.cssText = "width:100%;max-width:560px;height:auto"
  const state = {mode:"original", q1:0, q2:0, chart:source.source_chart, footing:source.lanterning.initial}
  const original = {...state}
  chart.value = state.chart
  for (const [value, condition] of Object.entries(source.lanterning.options)) {
    footing.add(new Option(condition.label, value))
  }
  footing.value = String(state.footing)

  const render = () => {
    const pose = poseFive(source,state.q1,state.q2,state.mode)
    const point = p => tuple(signedFive(source,p,state.chart))
    const vector = p => tuple(signedFive(source,p,state.chart,true))
    const {first, second, developed, source:half} = source.inherited_half
    draw(canvas,source,pose)
    output.textContent = [
      source.scope + " · " + source.source,
      source.face + " · source chart " + source.source_chart + " · reading chart " + state.chart,
      "Ordered four points " + source.corners.map(point).join(" / "),
      "Fixed reliable CENTER " + point(pose.center) + " · filed face center " + point(source.selected_face_center),
      ...source.points.map((mark,i) => "Point " + (i+1) + " · " + mark.face + " · " + point(mark.point) +
        " → " + point(pose.points[i]) + " · comparison travel " + fixed(pose.travel[i])),
      "Central q1 " + fixed(pose.q1) + "° · axis " + vector(source.basis.normal),
      "Relative q2 " + fixed(pose.q2) + "° · axis " + vector(pose.relativeAxis) + " · positioned reference " + point(pose.relativePivot),
      "Reference chord " + fixed(pose.chord) + " · order difference " + fixed(pose.gapFromOtherOrder) +
        " · reciprocal residual " + pose.inverseResidual.toExponential(2),
      "Inherited HALF paths " + point(first[0]) + " → " + point(first[1]) + " / " + point(second[0]) + " → " + point(second[1]),
      "Filed .5 developed each (" + fixed(developed) + ") · joined endpoint chord " + fixed(distance(first[0],second[1])) + " · " + half,
      "Stringing and reciprocal Chaining retain their separate intervals and authority. No appointed numerical equalization.",
      source.refusal
    ].join("\n")
    output.dataset.mode = state.mode
    output.dataset.chart = state.chart
  }
  const conditionRead = () => {
    const condition = source.lanterning.options[state.footing]
    select("five-condition").textContent = (state.footing === original.footing ? "BEFORE / RETURN" : "CONDITIONED comparison") +
      " · " + condition.inscription + " " + (condition.shoe ?? "") + " " + source.lanterning.source +
      " · actual pressure, joint motion, presence and live effects remain separate."
  }
  let request = 0
  const current = action => {
    const serial = ++request
    authorize(chart.value, admitted => {
      if (!panel.isConnected || serial !== request) return
      if (admitted) action()
      else mountFiveComparison(root, {refusal:"This source is no longer available in the current owner scope."})
    })
  }
  for (const button of panel.querySelectorAll("[data-pose]")) button.addEventListener("click", () => current(() => {
    const q1 = central.valueAsNumber, q2 = knuckle.valueAsNumber
    const pose = poseFive(source,q1,q2,button.dataset.pose)
    if (pose.refusal) {
      output.textContent = pose.refusal
      return
    }
    Object.assign(state,{mode:button.dataset.pose,q1,q2})
    render()
  }))
  chart.addEventListener("change", () => current(() => { state.chart = chart.value; render() }))
  select("five-return").addEventListener("click", () => current(() => {
    Object.assign(state,original)
    central.value = knuckle.value = "0"
    chart.value = original.chart
    footing.value = String(original.footing)
    render()
    conditionRead()
    central.focus()
  }))
  for (const button of panel.querySelectorAll("[data-five-condition-action]")) button.addEventListener("click", () => current(() => {
    const value = button.dataset.fiveConditionAction === "adjust" ? footing.value : String(original.footing)
    if (!Object.hasOwn(source.lanterning.options,value)) {
      select("five-condition").textContent = "Condition unavailable in the filed Lanterning."
      return
    }
    state.footing = Number(value)
    footing.value = value
    conditionRead()
  }))
  render()
  conditionRead()
}
