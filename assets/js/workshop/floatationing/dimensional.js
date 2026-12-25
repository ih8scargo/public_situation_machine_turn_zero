import {add, dot, look, renderer, subtract} from "./renderer.js"
import {pick} from "./inspection.js"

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

export function mountDimensional(host) {
  const data = JSON.parse(host.dataset.dimensional)
  const get = name => host.querySelector("[data-" + name + "]")
  const buttons = key => [...host.querySelectorAll("button[data-" + key + "]")]
  const canvas = get("world")
  const controller = new AbortController()
  const on = (node, name, callback) => node.addEventListener(name, callback, {signal: controller.signal})
  const datums = new Map(data.datums.map(datum => [datum.id, datum]))
  const through = data.throughing
  const station = get("station")
  for (const row of through.stationings) station.add(new Option(row.id, row.id))
  const signedPath = (row, direction) => direction === "reverse" ? row.reverse : row.forward
  const defaultRef = {from: "seat", toward: "table", chart: "A"}
  let reference = defaultRef
  let previous = null
  let layer = "table", view = "overview", condition = "before"
  let drawing, rendered, renderedState
  let stationReading = null
  const tableCenter = data.table.structural
  const inputs = {from: get("from"), toward: get("toward"), chart: get("chart")}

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
    footings: {title:"Little ROUNDING Footing trials", note:"Shared source frame · two existing bounded trial placements through the Aperture. The newer fold is nearer the floor. Occupied clearance and transfer remain held."}
  }

  function paint() {
    const optical = get("through-subject").value === "optical"
    const pairedView = layer === "throughing"
    const stationPath = layer === "route" ? stationReading?.charts.A.forward : null
    const offsets = {overview: [5, 4, 8], above: [0, 8, 0], across: [4, 1, 4], section: [6, 3, 4], under: [4, -3.5, 5]}
    const centers = {table: view === "overview" ? [4.6, 2.5, -2.4] : tableCenter, route: stationPath?.[0] ?? [4.2, 1.6, -2.5],
      wall: data.wall.origin, footings: data.footings[0].entrance,
      throughing: optical ? data.aperture.monitor.center : tableCenter}
    const target = centers[layer]
    const lens = Math.min(view === "overview" ? 1.9 : 2.2, canvas.clientWidth / canvas.clientHeight * 2.25)
    const camera = look(add(target, offsets[view]), target, lens)
    const section = layer === "table" && view === "section" ? [1, 0, 0, tableCenter[0]] :
      pairedView && !optical && view === "section"
        ? [0, 0, 1, tableCenter[2]] : null
    const from = datums.get(reference.from)
    const toward = datums.get(reference.toward)
    let path = stationPath ?? [from.point, toward.point]
    if (pairedView) {
      // The shared renderer marks the second endpoint. Use that marker at the physical refusal.
      path = optical ? signedPath(through.optical.charts.A, get("through-direction").value)
        : through.obstruction ? [through.line[1], through.obstruction.point] : through.line
    }
    const detail = {layer, section, reference: path}
    renderedState = {camera, dimension: detail}
    if (drawing) rendered = drawing.draw(data, renderedState)
    for (const button of buttons("layer")) button.setAttribute("aria-pressed", String(layer === button.dataset.layer))
    for (const button of buttons("view")) button.setAttribute("aria-pressed", String(view === button.dataset.view))
    host.querySelector("#dimensional-view-title").textContent = groups[layer].title
    get("view-note").textContent = groups[layer].note +
      (section ? " " + (section[0] ? "X" : "Z") + " = " + format(section[3]) +
        " cut shows retained half and the Table/pivot interfaces." : "")
    showPaired()
  }

  function showPaired() {
    const optical = get("through-subject").value === "optical"
    const row = optical ? through.optical.charts[reference.chart] : through.charts[reference.chart]
    const reverse = get("through-direction").value === "reverse"
    const output = get("throughing")
    get("throughing-panel").hidden = layer !== "throughing"
    const points = signedPath(row, reverse ? "reverse" : "forward")
    const block = through.obstruction
    output.textContent = [
      reference.chart + " · (" + point(points[0]) + ") → (" + point(points[1]) + ")",
      "Signed vector (" + point(reverse ? row.reciprocal_delta : row.delta) + ") · inverse " + row.inverse.toExponential(2),
      ...(optical ? [through.optical.source, through.optical.standing] :
        [through.source, "Isolated Table margin ≥ " + format(through.table_bore_margin) + " EX-TENT",
          "Pivot inner apothem " + format(through.pivot_bore_apothem) + " EX-TENT",
          ...(block ? ["First sampled obstruction " + block.source + " · signed point clearance " +
            format(block.signed_clearance) + " EX-TENT · at the detached forward inlet"] : []),
          "Square trial · aligned " + format(through.axle_coupon.aligned) + " · centered 45° " +
            format(through.axle_coupon.forty_five) + " · .020 shifted " + format(through.axle_coupon.shifted),
          through.first_missing, "Mounted maximum unbound. The requested reverse endpoints do not establish a second supported inlet."])
    ].join("\n")

    const chosen = through.stationings.find(entry => entry.id === station.value)
    const stationChart = chosen.charts[reference.chart]
    get("station-reading").textContent = chosen.from + " → " + chosen.toward + " · chart " + reference.chart +
      " · (" + point(stationChart.forward[0]) + ") → (" + point(stationChart.forward[1]) +
      ") · inverse " + stationChart.inverse.toExponential(2) + " · native address comparison"

  }

  function show() {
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
    layer = button.dataset.layer
    view = layer === "throughing" ? "section" : "overview"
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

  try { drawing = renderer(canvas) }
  catch { get("render-error").hidden = false }
  const resize = new ResizeObserver(paint)
  resize.observe(canvas)
  showCondition()
  show()
  return {destroy() {
    controller.abort()
    resize.disconnect()
    drawing?.destroy()
    if (host.querySelector("#return-ninth-diorama")) {
      requestAnimationFrame(() => document.getElementById("regard-ninth-diorama")?.focus())
    }
  }}
}
