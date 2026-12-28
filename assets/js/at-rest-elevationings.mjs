const mounted = new WeakMap()
const number = n => Number(n.toFixed(9))
const point = p => p.map(number).join(", ")

function tag(name, text = "") {
  const node = document.createElement(name)
  node.textContent = text
  return node
}

function select(options) {
  const node = tag("select")
  for (const [value, label] of options) node.add(new Option(label, value))
  return node
}

function field(name, control) {
  const node = tag("label", name + " ")
  node.append(control)
  return node
}

function button(text, action) {
  const node = tag("button", text)
  node.type = "button"
  node.onclick = action
  return node
}

function draw(canvas, data, projection, selected) {
  const ctx = canvas.getContext("2d")
  const plan = projection === "plan"
  const transverse = projection === "here" || projection === "across"
  const reverse = projection === "across" ? -1 : 1
  const [width, height] = [canvas.width, canvas.height]
  const native = p => data.chart === "A" ? p : [p[0] - 3, .4 - p[2], p[1] - 5.02]
  const project = ([x, y, z]) => {
    if (plan) return [width / 2 + (x - 3) * 28, height / 2 - z * 19]
    if (transverse) return [width / 2 + reverse * (x - 3) * 28, height - 25 - y * 26]
    return [width / 2 + z * 27, height - 25 - y * 26]
  }

  ctx.fillStyle = "#152c29"
  ctx.fillRect(0, 0, width, height)
  function path(points, color, dashed = false) {
    ctx.strokeStyle = color
    ctx.lineWidth = 1.8
    ctx.setLineDash(dashed ? [4, 4] : [])
    ctx.beginPath()
    points.map(project).forEach(([x, y], i) => i ? ctx.lineTo(x, y) : ctx.moveTo(x, y))
    ctx.stroke()
  }
  function marker(p, label, color) {
    const [x, y] = project(p)
    ctx.fillStyle = color
    ctx.fillRect(x - 2, y - 2, 4, 4)
    ctx.font = "11px system-ui"
    ctx.fillText(label, x + 4, y - 4)
  }
  for (const bounds of [data.sections.native_six_bounds, data.sections.native_eight_bounds]) {
    const [[x, y, z], [a, b, c]] = bounds
    const section = plan ? [[x, y, z], [a, y, z], [a, y, c], [x, y, c]]
      : transverse ? [[x, y, z], [a, y, z], [a, b, z], [x, b, z]]
        : [[x, y, z], [x, y, c], [x, b, c], [x, b, z]]
    path([...section, section[0]], "#4c726a")
  }
  for (const rows of Object.values(data.marked)) {
    const outline = rows.map(row => row.native)
    path([...outline, outline[0]], "#80c8bd")
    for (const row of rows) marker(row.native, row.id, "#daefea")
  }
  for (const leaf of data.hinges.leaves) {
    path([...leaf.native_preview, leaf.native_preview[0]], "#ecc278")
  }
  marker(native(data.fifth), "J", "#f4a396")
  marker(native(data.elevated), "E′", "#dce0a9")
  if (!plan) {
    marker(native(data.eye), "E", "#a6d2e3")
    path(data.relation.horse.map(native), "#a6d2e3")
  }
  for (const [trace, color] of [[selected.a, "#f4a396"], [selected.b, "#d3a1d7"]]) {
    path([native(trace.origin), trace.native_pockets[1]], color, true)
    if (trace.local_four) marker(trace.local_four.native, "/ " + selected.door.slice(-2), color)
  }
}

export function resetElevationings(host) {
  const view = mounted.get(host)
  if (!view) return
  view.clear()
  mounted.delete(host)
}

export function showElevationings(host, occurrence, request) {
  if (mounted.get(host)?.occurrence === occurrence) return
  resetElevationings(host)
  host.open = false
  const box = host.querySelector("[data-elevationings-reading]")
  const opener = host.querySelector("summary")
  const chart = select([["A", "Chart A"], ["B", "Chart B"]])
  const mode = select([["adjoining", "Adjoining edges"], ["within", "Opposing edges within each FOUR"]])
  const door = select(Array.from({length: 8}, (_, i) => ["ROOMING/0" + (i + 1), "ROOMING /0" + (i + 1)]))
  door.value = occurrence.reading.room.id
  const view = select([["plan", "UP OVER · plan"], ["longitudinal", "ALONGSIDE · longitudinal"],
    ["here", "FROM HERE · transverse"], ["across", "OVER ACROSS · transverse"]])
  const hinge = tag("input")
  hinge.type = "range"
  hinge.min = -45
  hinge.max = 45
  hinge.step = 1
  hinge.value = 0
  const status = tag("p")
  status.setAttribute("role", "status")
  status.dataset.elevationsStatus = ""
  const marks = tag("div")
  const detail = tag("div")
  const selectedRay = tag("p")
  selectedRay.dataset.elevationsRay = ""
  const comparisons = tag("details")
  comparisons.append(tag("summary", "Eight finite bearing comparisons"))
  const all = tag("ol")
  comparisons.append(all)
  const canvas = tag("canvas")
  canvas.width = 460
  canvas.height = 320
  canvas.className = "max-w-full"
  canvas.setAttribute("role", "img")
  canvas.setAttribute("aria-label", "1.750 common plane and surveyed rays with native SIX and EIGHT")
  let ticket = 0
  let timer
  let data
  const trim = () => {
    clearTimeout(timer)
    ticket++
  }
  const reset = button("Withhold bending", () => {
    hinge.value = 0
    read("Withheld at the flat 1.750 reference.")
  })
  const back = button("BACK from 1.750 Elevationings", () => {
    trim()
    hinge.value = 0
    data = null
    host.open = false
    opener.focus({preventScroll:true})
  })

  function cut(row) {
    return row ? `${row.faces.join(" / ")} at (${point(row.point)}), depth ${number(row.depth)}` : "NIL"
  }

  function render() {
    if (!data) return
    const active = data.courses.find(row => row.door === door.value)
    const a = active.a
    const b = active.b
    selectedRay.textContent = `${active.door} · ${number(active.bearing)}° from +Z toward +X · Chart ${data.chart}. ` +
      `HERE FOUR ${cut(a.local_four)} · native SIX ${cut(a.native_six)} · native EIGHT ${cut(a.native_eight)}. ` +
      `OVER ACROSS reflected trial FOUR ${cut(b.local_four)} · reflected SIX ${cut(b.reciprocal_six)} · reflected EIGHT ${cut(b.reciprocal_eight)}.`
    draw(canvas, data, view.value, active)
    all.replaceChildren(...data.courses.map(row => tag("li",
      `${row.door} · ${number(row.bearing)}° · HERE ${cut(row.a.local_four)}; OVER ACROSS trial ${cut(row.b.local_four)}.`)))
    marks.replaceChildren(
      tag("p", `E (${point(data.eye)}) · E′ (${point(data.elevated)}) · lift ${number(data.rise)} EX-TENT = 3 × .040. Independent B Eye NIL.`),
      ...Object.entries(data.marked).map(([name, rows]) => tag("p",
        `${name} · ${rows.map(row => `${row.id} (${point(row.point)})`).join(" → ")}.`)),
      tag("p", `J (${point(data.fifth)}) · floor datum (${point(data.floor_datum)}) · plane up (${point(data.plane_up)}) · opposed ceiling normal (${point(data.trial_ceiling_normal)}).`))
    const law = data.relation
    const hingeData = data.hinges
    detail.replaceChildren(
      tag("p", `Elevated Pocket ONE (${point(a.pockets[0])}) → TWO (${point(a.pockets[1])}) · signed edge-to-TWO ${a.edge_to_two == null ? "NIL" : number(a.edge_to_two)}. Inverse ${a.inverse.map(p => `(${point(p)})`).join(" → ")}. First surveyed native stock ${a.native_stock?.stock ?? "NIL"}.`),
      tag("p", `A and B trial seam gaps ${point(hingeData.seam_gaps)} · hinges stay at native 1.750. Mounted receiver NIL.`),
      ...hingeData.leaves.map(leaf => tag("p",
        `${leaf.id} · ${number(leaf.angle)}° about (${point(leaf.axis)}) through ${leaf.hinge.map(p => `(${point(p)})`).join(" → ")}. Developed ${leaf.developed}; free edge travel ${number(leaf.travel)}. First stock in 61 sampled inclinations ${leaf.sampled_first_contact ? `${leaf.sampled_first_contact.stock} at ${number(leaf.sampled_first_contact.inclination)}°` : "NIL"}. Inverse ${leaf.inverse.map(p => `(${point(p)})`).join(" → ")}, residual ${number(leaf.restore_residual)}.`)),
      tag("p", `SIX floor and ceiling native heights ${point(data.sections.stock_six.levels)}; EIGHT ${point(data.sections.stock_eight.levels)}. Centered comparison 6 = 1 + 4 + 1. The Human retains ceiling election.`),
      tag("p", `Horse ends at (${point(law.horse[1])}) · supporting-line extension to 1.750 stays ${number(law.horse_gap)} past Seat and ${number(law.horse_to_j)} from J. ${law.u13.id} at (${point(law.u13.center)}) is ${number(law.u13.above_plane)} above the plane. Owner-bound U13 stitch NIL.`),
      tag("p", `Civic ordinal → displayed boundary · ${law.civic.map(c => `${c.id} ${c.ordinal}→${c.displayed} · ${number(c.center)} · supplied reversal ${number(c.supplied_reversal)}`).join(" / ")}. 12.5/25 = 13/26 = .50.`),
      tag("p", `Prepared helix ${law.helix.map(h => `${h.degrees}° → ${number(h.height)}`).join(" · ")}. 1.750 at pitch ONE gives ${law.helix_angle_trial}° on the helix. Separate 270° and Gallery join held.`))
  }

  function read(message = "Read-only 1.750 comparison. Ceiling election held.") {
    trim()
    const current = ticket
    request({chart:chart.value, mode:mode.value, degrees:hinge.valueAsNumber}, reply => {
      if (current !== ticket) return
      status.textContent = reply.refusal ?? message
      if (!reply.elevationings) return
      data = reply.elevationings
      render()
    })
  }
  for (const control of [chart, mode]) control.onchange = () => read()
  for (const control of [door, view]) control.onchange = render
  hinge.oninput = () => {
    trim()
    timer = setTimeout(() => read(), 70)
  }
  host.ontoggle = () => {
    if (!host.open) return trim()
    if (!data) read()
  }
  box.replaceChildren(field("Signed chart", chart), field("Surveyed bearing", door), field("View", view),
    field("Joint arrangement", mode), field("Signed bending in degrees", hinge),
    reset, back, status, canvas, marks, selectedRay, comparisons, detail)
  mounted.set(host, {occurrence, clear() {
    trim()
    host.open = false
  }})
}
