const $ = id => document.getElementById(id)
const svgNS = "http://www.w3.org/2000/svg"
const storageKey = "cr292-six-seventh-eight-regard"
const initialView = {bearing: -36, tilt: 25, zoom: 1, panX: 0, panY: 0, target: "24"}
const initial = {chart: "A", axis: "radial", degrees: 0, angleText: "0", view: initialView, kept: null}
const size = {roundabout: [700, 455], plan: [300, 250], upright: [300, 250], end: [370, 190]}
const clone = value => structuredClone(value)
const vector = (a, b) => a.map((x, i) => x - b[i])
const add = (a, b) => a.map((x, i) => x + b[i])
const radians = n => n * Math.PI / 180
const chartB = ([x, y, z]) => [x + 3, z + 5.02, .4 - y]
const pointString = p => "(" + p.map(String).join(", ") + ")"
const limit = (value, lower, upper) => Math.max(lower, Math.min(upper, value))

const ledger = await fetch(new URL("./six-seventh-eight-evidence.json", import.meta.url))
  .then(response => {
    if (!response.ok) throw new Error("The signed numeric ledger could not be loaded.")
    return response.json()
  })
  .catch(error => {
    $("announcement").textContent = error.message
    throw error
  })

let state = clone(initial)
try {
  const previous = JSON.parse(sessionStorage.getItem(storageKey))
  if (previous) state = previous
} catch {
  // The comparison remains usable when session storage is unavailable.
}

const persist = () => {
  try { sessionStorage.setItem(storageKey, JSON.stringify(state)) } catch { /* optional */ }
}
const announce = sentence => { $("announcement").textContent = sentence }

function turnVector([x, y, z], angle, axis) {
  const c = angle === 90 ? 0 : Math.cos(radians(angle))
  const s = angle === 90 ? 1 : Math.sin(radians(angle))
  if (axis === "tangent") {
    if (state.chart === "A") return [c * x + s * y, -s * x + c * y, z]
    return [c * x - s * z, y, s * x + c * z]
  }
  return [x, c * y + s * z, -s * y + c * z]
}

function nativePoint(values) {
  return state.chart === "A" ? values : chartB(values)
}

function nativeAxes([x, y, z]) {
  return state.chart === "A" ? [x, y, z] : [x, -z, y]
}

function current() {
  const original = ledger.native[state.chart]
  const hinge = original[24]
  const trialPoint = p => add(hinge, turnVector(vector(p, hinge), state.degrees, state.axis))
  const recorded = state.axis === "radial"
    ? ledger.trial.frames.find(frame => frame.degrees === state.degrees)
    : undefined
  const stations = recorded?.[state.chart] ??
    Object.fromEntries([24, 25, 26, 27, 28].map(i => [i, trialPoint(original[i])]))
  const baseHalf = ledger.trial["halfOriginalDecimal" + state.chart].map(p => p.map(Number))
  const half = recorded?.["half" + state.chart] ?? baseHalf.map(trialPoint)
  return {original, hinge, stations, half, recorded, trialPoint}
}

function projection(id, focus) {
  const [w, h] = size[id]
  if (id !== "roundabout") {
    const fixed = nativePoint([2.4, 3.35, -1.8])
    const plane = {plan: [0, 2], upright: [0, 1], end: [2, 1]}[id]
    const scale = id === "end" ? 53 : 54
    return p => {
      const x = nativeAxes(vector(p, fixed))
      const sign = id === "plan" ? 1 : -1
      return [w / 2 + x[plane[0]] * scale, h / 2 + sign * x[plane[1]] * scale]
    }
  }
  const {bearing, tilt, zoom, panX, panY} = state.view
  const c = Math.cos(radians(bearing)), s = Math.sin(radians(bearing))
  const t = Math.cos(radians(tilt)), u = Math.sin(radians(tilt))
  const scale = 74 * zoom
  return p => {
    const [x, y, z] = nativeAxes(vector(p, focus))
    return [w * .32 + (x * c - z * s) * scale + panX,
            h * .48 - (y * t - (x * s + z * c) * u) * scale + panY]
  }
}

function mark(svg, kind, attributes, label) {
  const element = document.createElementNS(svgNS, kind)
  for (const [key, value] of Object.entries(attributes)) element.setAttribute(key, value)
  if (label !== undefined) element.textContent = label
  svg.append(element)
  return element
}

function trace(svg, project, points, className, width) {
  mark(svg, "polyline", {
    points: points.map(p => project(p).join(",")).join(" "),
    class: className, "stroke-width": width, "stroke-linecap": "round", "stroke-linejoin": "round"
  })
}

function annotate(svg, project, point, label, className, dx = 6, dy = -8) {
  const [x, y] = project(point)
  mark(svg, "circle", {cx: x, cy: y, r: 3.8, class: className})
  if (label) mark(svg, "text", {x: x + dx, y: y + dy, class: "station-label"}, label)
}

const cage = ledger.cage.motorRows.map(row => row.point)
const terminal = ledger.native.section28.slice(0, 8)
const pivotPlate = ledger.native.section24.slice(0, 8)
const span = (record, first, last) =>
  Array.from({length: last - first + 1}, (_, k) => record[first + k])
const close = points => [...points, points[0]]

function draw(id, data) {
  const svg = $(id)
  svg.replaceChildren()
  const fixed = ledger.native["fixed" + state.chart]
  const showAll = id === "roundabout"
  const focus = state.view.target === "cage" ? nativePoint(cage[2]) : data.original[state.view.target]
  const project = projection(id, focus)
  const nativeTrace = (points, classes, width) => trace(svg, project, points.map(nativePoint), classes, width)

  const [w, h] = size[id]
  for (let x = 35; x < w; x += 35) {
    mark(svg, "line", {x1:x, y1:0, x2:x, y2:h, class:"gridline"})
  }
  for (let y = 35; y < h; y += 35) {
    mark(svg, "line", {x1:0, y1:y, x2:w, y2:y, class:"gridline"})
  }
  trace(svg, project, fixed.sixPost, "fixed guide", 1.4)
  if (showAll) trace(svg, project, fixed.returnArc, "muted guide", 1.25)
  trace(svg, project, span(data.original, 20, 24), "fixed", 3)
  trace(svg, project, span(data.original, 24, 28), "fixed guide", 1.5)
  trace(svg, project, span(data.original, 28, 32), "fixed", 3)
  nativeTrace(close(pivotPlate), "fixed", 1.2)
  nativeTrace(close(terminal), "fixed", 1.2)
  const rim = terminal.map(p => data.trialPoint(nativePoint(p)))
  trace(svg, project, close(rim), "trial", 1.4)
  const sweep = Array.from({length: 31}, (_, i) =>
    add(data.hinge, turnVector(vector(data.original[28], data.hinge), i * 3, state.axis)))
  trace(svg, project, sweep, "trial guide", 1.5)
  trace(svg, project, span(data.stations, 24, 28), "trial", 3)
  trace(svg, project, [data.original[28], data.stations[28]], "displacement guide", 1.45)
  nativeTrace(cage, "muted", 1.5)
  if (showAll) {
    annotate(svg, project, nativePoint(cage[0]), "Floor", "marker-fixed")
    annotate(svg, project, nativePoint(cage[1]), "Head", "marker-fixed", 7, 17)
    annotate(svg, project, nativePoint(cage[3]), "Exit", "marker-fixed")
    annotate(svg, project, fixed.eye, "Eye", "marker-fixed")
    annotate(svg, project, fixed.here, "HERE", "marker-fixed")
  }
  annotate(svg, project, data.hinge, "24", "marker-fixed", -14, 18)
  annotate(svg, project, data.stations[26], "26", "marker-trial", -17, -8)
  annotate(svg, project, data.original[28], "28 fixed", "marker-fixed", 7, 17)
  annotate(svg, project, data.stations[28], "28 trial", "marker-trial", 7, -10)
  trace(svg, project, data.half, "displacement", 1.4)
  annotate(svg, project, data.half[1], "P/Q", "marker-trial", 7, -10)
  const axisLabels = state.chart === "A"
    ? {plan:"X → · Z ↓", upright:"X → · Y ↑", end:"Z → · Y ↑"}
    : {plan:"X → · Y ↓", upright:"X → · −Z ↑", end:"Y → · −Z ↑"}
  mark(svg, "text", {x: 10, y: 21, class: "graph-label"},
       showAll ? "Chart " + state.chart + " · ROUNDABOUT" : axisLabels[id])
}

function render() {
  const data = current()
  $("chart").value = state.chart
  $("axis").value = state.axis
  $("angle").value = state.degrees
  $("angle-output").textContent = state.degrees + "°"
  $("target").value = state.view.target
  $("precise").value = state.angleText ?? String(state.degrees)
  const {original, stations, half, recorded} = data
  const sample = ledger.trial.stockSamples[state.degrees]
  const gap = Math.hypot(...vector(original[28], stations[28]))
  let stockReading
  if (state.axis === "tangent") {
    stockReading = "Tangent control only. The recorded finite stock sweep applies to radial X."
  } else if (!state.degrees) {
    stockReading = "At 0°, both 28s coincide on the filed annular section. Mounted support and eligible LOCK remain HELD."
  } else if (!sample) {
    const clear = state.degrees > ledger.trial.continuousEightClearAfterDegrees
    stockReading = "The current decimal comparison is between the native stock samples. " +
      (clear ? "The continuous bound certifies EIGHT clearance. " : "Finite clearance is unresolved at this exact phase. ") +
      "Mounted support remains HELD."
  } else if (sample.eight) {
    stockReading = "Finite stock interference at SIX and EIGHT. The two 28s separate by " + gap + " EX-TENT."
  } else {
    stockReading = "Finite stock interference at SIX. EIGHT clears the measured trial, with the two 28s separated by " + gap + " EX-TENT."
  }
  $("stock-reading").textContent = stockReading
  $("station-rows").replaceChildren(...[24,25,26,27,28].map(i =>
    row([i, pointString(original[i]), pointString(stations[i])])))
  $("pose-reading").textContent = "Chart " + state.chart + " · " + JSON.stringify(state.view)
  const fixed = ledger.native["fixed" + state.chart]
  $("fixed-reading").textContent = [
    "SIX post: " + fixed.sixPost.map(pointString).join(" → "),
    "SIX ring 20–24: " + fixed.ringSix.map(pointString).join(" → "),
    "Seat: " + pointString(fixed.seat) + " · Eye: " + pointString(fixed.eye),
    "HERE: " + pointString(fixed.here) + " · TABLE Camera: " + pointString(fixed.tableCamera),
    "Inherited " + ledger.native.returnArcSource + " · " + fixed.returnArc.length + " filed points"
  ].join("\n")
  const assessed = recorded?.distanceToFiniteAnnulus
  $("half-reading").textContent = [
    "P: " + pointString(half[0]),
    "Q: " + pointString(half[1]),
    "Opposite HALF: " + pointString(half[2]),
    "P − Q: " + pointString(vector(half[0], half[1])),
    "Native UP: " + (state.chart === "A" ? "+Y" : "−Z") + " · Trial raised OUT: " +
      (state.chart === "A" ? "+Z" : "+Y"),
    assessed ? "P to finite moving annulus: " + assessed["moving28Annulus" + (state.chart === "B" ? "B" : "")][0] : "",
    assessed ? "P to finite fixed annulus: " + assessed["fixed28Annulus" + (state.chart === "B" ? "B" : "")][0] : ""
  ].filter(Boolean).join("\n")
  for (const id of Object.keys(size)) draw(id, data)
  persist()
}

function row(values) {
  const tr = document.createElement("tr")
  for (const value of values) {
    const td = document.createElement("td")
    td.textContent = value
    tr.append(td)
  }
  return tr
}

$("scissors-rows").append(...ledger.scissors.ledger.map(value =>
  row([value.station, value.fromHere, value.fromAcross, value.lengthSquared])))
$("cage-reading").textContent = [
  "Head = " + ledger.cage.exactHeadExpression,
  "Transverse Head remainder: " + ledger.cage.decimalModelHeadRemainder,
  "Native stored remainder: " + ledger.cage.nativeComputationHeadRemainder,
  "Extra inclined travel: " + ledger.cage.extraInclinedTravel,
  "Station 26 remainder: " + ledger.scissors.halfExtentRemainder,
  "EYE BAR: 2.00 nominal, 1.99 stock toward Eye. Finite Head miss: " + ledger.cage.eyeBarFiniteMiss,
  "One centered U13 through four readings of SITUATION."
].join("\n")

function setDegrees(degrees, note, angleText = String(degrees)) {
  state.degrees = degrees
  state.angleText = angleText
  $("precise").removeAttribute("aria-invalid")
  render()
  announce(note ?? (angleText + "° PRETEND. " + $("stock-reading").textContent))
}
$("chart").addEventListener("change", e => {
  state.chart = e.target.value
  render()
  announce("Chart " + state.chart + " · native UP " + (state.chart === "A" ? "+Y." : "−Z."))
})
$("axis").addEventListener("change", e => {
  state.axis = e.target.value
  setDegrees(0, e.target.selectedOptions[0].textContent + " control at 0°.")
})
$("angle").addEventListener("input", e => setDegrees(Number(e.target.value)))
function applyPrecise() {
  const entered = $("precise").value.trim()
  const parts = /^(\d{1,2})(?:\.(\d+))?$/.exec(entered)
  if (!parts || Number(parts[1]) > 90 || (Number(parts[1]) === 90 && /[1-9]/.test(parts[2] ?? ""))) {
    $("precise").setAttribute("aria-invalid", "true")
    announce("Enter a trial angle from 0° through 90°.")
    return
  }
  $("precise").removeAttribute("aria-invalid")
  setDegrees(Number(entered), undefined, entered)
}
$("apply-precise").addEventListener("click", applyPrecise)
$("precise").addEventListener("keydown", e => {
  if (e.key === "Enter") applyPrecise()
})
for (const [id, degrees] of [["zero",0],["half",45],["quarter",90]]) {
  $(id).addEventListener("click", () => setDegrees(degrees))
}
$("cancel").addEventListener("click", () => setDegrees(0, "Pivot cancelled. Original stations and current Regard retained."))
$("keep").addEventListener("click", () => {
  state.kept = {chart:state.chart, view:clone(state.view)}
  persist()
  announce("Current Regard kept.")
})
$("return").addEventListener("click", () => {
  const kept = state.kept ?? initial
  state.chart = kept.chart
  state.view = clone(kept.view)
  setDegrees(0, "Returned to the exact kept Regard and original station positions.")
})
$("target").addEventListener("change", e => {
  state.view.target = e.target.value
  render()
  announce("Regarding " + e.target.selectedOptions[0].textContent + ".")
})

function changeView({bearing=0, tilt=0, magnification=1, x=0, y=0}) {
  const view = state.view
  view.bearing = (view.bearing + bearing + 540) % 360 - 180
  view.tilt = limit(view.tilt + tilt,-90,90)
  view.zoom = limit(view.zoom * magnification,.3,5)
  view.panX += x
  view.panY += y
  render()
}

const viewing = {
  left: {bearing:-15}, right: {bearing:15}, above: {tilt:10},
  below: {tilt:-10}, near: {magnification:1.2}, far: {magnification:1/1.2}
}
for (const [id, move] of Object.entries(viewing)) {
  $(id).addEventListener("click", () => {
    changeView(move)
    announce($(id).textContent + ". Regard only.")
  })
}
const stage = $("roundabout")
stage.addEventListener("keydown", e => {
  const commands = {ArrowLeft:"left", ArrowRight:"right", ArrowUp:"above", ArrowDown:"below",
                    "+":"near", "=":"near", "-":"far"}
  const command = commands[e.key]
  if (!command) return
  e.preventDefault()
  $(command).click()
})
stage.addEventListener("wheel", e => {
  e.preventDefault()
  changeView({magnification:Math.exp(-limit(e.deltaY,-150,150)*.002)})
}, {passive:false})

const pointers = new Map()
stage.addEventListener("pointerdown", e => {
  stage.setPointerCapture(e.pointerId)
  pointers.set(e.pointerId,[e.clientX,e.clientY])
})
stage.addEventListener("pointermove", e => {
  if (!pointers.has(e.pointerId)) return
  const last = pointers.get(e.pointerId)
  const next = [e.clientX,e.clientY]
  const companion = [...pointers.entries()].find(([id]) => id !== e.pointerId)?.[1]
  const [dx,dy] = vector(next,last)
  pointers.set(e.pointerId,next)
  if (companion) {
    const before = Math.hypot(...vector(last,companion))
    const after = Math.hypot(...vector(next,companion))
    if (before > 0) changeView({magnification:after/before})
  } else if (e.shiftKey) {
    changeView({x:dx,y:dy})
  } else {
    changeView({bearing:dx*.45,tilt:dy*.45})
  }
})
for (const event of ["lostpointercapture","pointerup","pointercancel"]) {
  stage.addEventListener(event, e => pointers.delete(e.pointerId))
}
render()
announce("Chart " + state.chart + " · " + (state.angleText ?? state.degrees) + "° PRETEND. " + $("stock-reading").textContent)
