const point = values => values?.map(n => Number(n.toFixed(7))).join(", ") ?? "NIL"
const measure = value => typeof value === "number" ? value.toFixed(7) : "NIL"
const escape = value => String(value).replace(/[&<>"']/g, char => ({"&":"&amp;", "<":"&lt;", ">":"&gt;", '"':"&quot;", "'":"&#39;"})[char])
const coord = p => p.map(n => n.toFixed(2)).join(",")
const line = (a, b, color, extra = "") =>
  `<line x1="${a[0]}" y1="${a[1]}" x2="${b[0]}" y2="${b[1]}" stroke="${color}" stroke-width="1.6" ${extra}/>`
const label = (p, text, extra = "") =>
  `<text x="${p[0]}" y="${p[1]}" ${extra}>${escape(text)}</text>`
const dot = (p, color, radius = 3) => `<circle cx="${p[0]}" cy="${p[1]}" r="${radius}" fill="${color}"/>`
const polygon = (points, fill, stroke) => `<polygon points="${points.map(coord).join(" ")}" fill="${fill}" stroke="${stroke}"/>`

function fit(points, [horizontal, vertical], box) {
  const [x, y, width, height] = box
  const values = index => [Math.min(...points.map(p => p[index])), Math.max(...points.map(p => p[index]))]
  const [x0, x1] = values(horizontal)
  const [y0, y1] = values(vertical)
  const scale = Math.min(width / Math.max(x1 - x0, .1), height / Math.max(y1 - y0, .1))
  return p => [
    x + width / 2 + (p[horizontal] - (x1 + x0) / 2) * scale,
    y + height / 2 - (p[vertical] - (y1 + y0) / 2) * scale
  ]
}

function cameraStrokes(row, project, split, active) {
  const a = project(row.origin)
  const b = project(row.target)
  const color = active ? "#e6b65f" : "#80b8ae"
  if (!split) return line(a, b, color)
  const dx = b[0] - a[0]
  const dy = b[1] - a[1]
  const length = Math.hypot(dx, dy)
  const along = [dx / length, dy / length]
  const across = [-along[1], along[0]]
  const near = Math.max(.12, Math.min(.88, row.corner.depth / row.depth))
  const halfGap = Math.min(6, .10 * length)
  const at = (distance, offset) => a.map((v, i) => v + distance * along[i] + offset * across[i])
  const doubled = [-2, 2].map(offset =>
    line(at(0, offset), at(near * length - halfGap, offset), color) +
    line(at(near * length + halfGap, offset), at(length, offset), color)).join("")
  return doubled + (active ? line(a, b, "#e6b65f", 'stroke-dasharray="2 4" opacity=".55"') : "")
}

export function renderCameraPlate(plan, selected = "ROOMING/01", split = true) {
  const portrait = plan.chart === "A" ? [0, 2] : [0, 1]
  const vertical = plan.chart === "A" ? 1 : 2
  const row = plan.cameras.find(value => value.id === selected) ?? plan.cameras[0]
  const lattice = plan.squares.flatMap(cell => cell.boundary)
  const roomPoints = plan.cameras.flatMap(camera => [camera.origin, camera.target]).concat(lattice, [plan.horse.origin])
  const overview = fit(roomPoints, portrait, [32, 58, 550, 305])
  const inset = fit(lattice, portrait, [615, 73, 355, 256])
  const palette = {accent:"#e6b65f", frame:"#406661", stock:"#a9d6c8", quiet:"#506c6a"}

  const cameras = plan.cameras.map(c => {
    const selected = c === row
    const target = overview(c.target)
    return cameraStrokes(c, overview, split, selected) +
      dot(target, selected ? palette.accent : palette.stock) +
      label([target[0] + 6, target[1] - 6], c.id.slice(-3))
  }).join("")
  const squareMarks = plan.squares.map(cell => {
    const active = row.corner.cells.includes(cell.id)
    const center = inset(cell.center)
    return polygon(cell.boundary.map(inset), active ? "#514c39" : "#203a38", active ? palette.accent : palette.frame) +
      label([center[0] - 7, center[1] + 4], cell.number, `data-square="${escape(cell.id)}"`)
  }).join("")
  const corner = inset(row.corner.point)
  const horse = inset(plan.horse.candidate_cut?.point ?? plan.horse.origin)
  const at = (depth, p) => [63 + 850 * depth / row.depth,
    562 - 17 * (plan.chart === "A" ? p[vertical] : -p[vertical])]
  const projectedCorner = at(row.corner.depth, row.corner.point)
  const lens = at(0, row.origin)
  const screen = at(row.depth, row.target)
  const solid = row.first_solid && at(row.first_solid.depth, row.first_solid.point)

  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1000 600" width="1000" height="600" style="max-width:100%;height:auto" role="img" aria-label="Chart ${escape(plan.chart)} signed Camera plan, sixteen squares and separate depth section">
    <title>Eight Table Camera bearings · Chart ${escape(plan.chart)}</title>
    <desc>Original registered centerlines and a symmetric display split. The corner and depth comparisons do not create an aperture.</desc>
    <rect width="1000" height="600" rx="12" fill="#142a2a"/>
    <g font-family="system-ui,sans-serif" font-size="13" fill="#def1ea">
      ${label([24, 29], `EIGHT CAMERA BEARINGS · CHART ${plan.chart} · ${split ? "4 SVG px display split" : "zero-gap originals"}`, 'font-size="17"')}
      ${label([619, 52], "CONSTITUTIONAL HERE · SIXTEEN SQUARES", 'font-size="14"')}
      ${polygon(plan.squares[0].boundary.map(overview), "none", palette.quiet)}
      ${cameras}
      ${dot(overview(row.origin), palette.stock, 4)}
      ${squareMarks}
      ${dot(corner, palette.accent, 5)}
      ${dot(horse, "#e08e95", 4)}
      ${label([615, 350], `Amber ${row.corner.id} · rose Horse-axis plane comparison`)}
      ${label([615, 370], "FOUR comparison level 1.750 · physical mount NIL")}
      ${line([24, 392], [976, 392], palette.frame)}
      ${label([24, 423], `DEPTH SECTION · ${row.id} · camera distance along the original bearing`, 'font-size="16"')}
      ${line([63, 563], [935, 563], palette.frame)}
      ${line(lens, screen, palette.accent)}
      ${dot(lens, palette.stock, 4)} ${label([lens[0]+8,lens[1]-6], "Camera")}
      ${dot(screen, palette.stock, 4)} ${label([screen[0]-49,screen[1]-9], "Door")}
      ${dot(projectedCorner, palette.accent, 5)}
      ${label([projectedCorner[0]+7,projectedCorner[1]+18], "Corner at its own height")}
      ${solid ? dot(solid, "#e08e95", 4) + label([solid[0]+7,solid[1]-8], row.first_solid.id) : ""}
      ${label([26, 584], "A plan crossing or broken stroke supplies neither common depth nor an aperture.")}
    </g>
  </svg>`
}

export function placementPreview(data, mode) {
  const actual = data.actual_parent.id
  const candidates = {
    within: {trial: `new Pocketing Folder through ${actual}`},
    alongside: {trial: `separate Folder alongside the File in ${actual}`},
    cyclic: {trial: data.file.id}
  }
  const trial = candidates[mode]?.trial ?? null
  const blocked = mode === "cyclic" && (trial === data.file.id || data.ancestors.includes(trial))
  return {
    actual, trial, blocked,
    available: !blocked && mode === "within" && data.actual_folder_office.eligible,
    outcome: blocked ? "Cyclic placement refused. A File cannot be its own projected parent." :
      mode === "alongside" ? "PRETEND projection only. A distinct Folder and directed owner-local relation are missing." :
      trial ? data.actual_folder_office.eligible ?
        "Existing Filing can issue a new Folder and inaugural File File after separate confirmation." :
        `File remains readable. ${data.actual_folder_office.first_missing}` :
        "Withheld. The actual Folder and File remain in their original Standing."
  }
}

export function pinchPreview(state, action) {
  if (action === "withhold") return {...state, phase:"before", travel:0, status:"Withheld. Restored the original appearance."}
  if (action === "release") return {...state, phase:"before", status:"Released the detached pinch."}
  if (action === "clip" && state.phase === "before")
    return state.limit > 0 ? {...state, phase:"clipped", status:"Clipped to the prepared face."} :
      {...state, status:"No forward finite Screen receiver for this comparison."}
  if (action === "pinch" && state.phase === "clipped")
    return {...state, phase:"pinched", status:"Pinch held in PRETEND. Loaded Hand support is NIL."}
  if (action !== "move" || state.phase !== "pinched")
    return {...state, status:"First forbidden motion. Clip and pinch on the prepared side first."}
  const toward = state.travel + state.limit / 2
  if (toward > state.limit + 1e-8)
    return {...state, status:"Finite Screen guard. A move THROUGH its receiving plane is refused."}
  return {...state, travel:toward, status:"Detached movement on the near side of the Screen."}
}

function node(tag, text) {
  const value = document.createElement(tag)
  if (text) value.textContent = text
  return value
}
function button(text, action) {
  const b = node("button", text)
  b.type = "button"
  b.addEventListener("click", action)
  return b
}
function choose(text, entries, change) {
  const label = node("label", text)
  const select = node("select")
  for (const [caption, id] of entries) select.append(new Option(caption, id))
  select.addEventListener("change", () => change(select.value))
  label.append(select)
  return label
}
function textBlock() {
  const p = node("p")
  p.className = "whitespace-pre-line text-sm"
  return p
}

export function showGlassCourse(container, data) {
  let index = 0
  const readout = textBlock()
  const illustration = node("div")
  const select = choose("Incident course ", data.courses.map((c, i) => [c.name, i]), value => {
    index = Number(value)
    show()
  })
  container.replaceChildren(node("h3", "EYE BAR FOR REGARDING · Glass Return"), select, illustration, readout)
  show()
  function show() {
    const course = data.courses[index]
    const result = course.result
    const monitor = course.monitor?.point ?? data.monitor.corners[0]
    const [h, v] = data.chart === "A" ? [2, 1] : [1, 2]
    const centers = data.receivers.map(r => r.center)
    const continuation = result && Math.max(...result.appointed.receivers.map(r => r.depth), 0)
    const along = (u, t) => monitor.map((n, i) => n + u[i] * t)
    const appointed = result ? along(result.appointed.direction, continuation) : monitor
    const mirror = result ? along(result.mirror.direction, continuation) : monitor
    const project = fit([course.origin, ...data.monitor.corners, ...centers, appointed, mirror], [h, v], [43, 20, 354, 150])
    const returns = result ? centers.map(r => dot(project(r), "#e0b274")).join("") +
      line(project(monitor), project(appointed), "#e6b65f") +
      line(project(monitor), project(mirror), "#a6b0de", 'stroke-dasharray="5 4"') +
      centers.slice(1).map((to, i) => line(project(centers[i]), project(to), "#e08e95", 'stroke-dasharray="2 3"')).join("")
      : ""
    illustration.innerHTML = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 440 190" role="img" aria-label="Signed Glass longitudinal section. The amber line is the appointed comparison to Sacral CENTER."><rect width="440" height="190" rx="7" fill="#142a2a"/><g fill="#def1ea" font-size="12">${polygon(data.monitor.corners.map(project), "none", "#86b9ae")}${line(project(course.origin), project(monitor), "#86b9ae")}${dot(project(course.origin), "#def1ea")}${label([9, 16], `Chart ${data.chart} · native depth and signed height`)}${returns}</g></svg>`
    const report = [
      `Filed Eye ${point(course.origin)} · unit incident ray ${point(course.direction)} · EYE BAR length ${measure(data.eye_bar.length)}.`,
      course.first ? `First forward finite hit ${course.first.face} at ${point(course.first.point)} · normal ${point(course.first.normal)} · depth ${measure(course.first.parameter)}.` : "First forward finite hit NIL.",
      course.monitor ? `Monitor hit ${point(course.monitor.point)} · depth ${measure(course.monitor.parameter)}.` : "Monitor finite receiver missed.",
      ...course.hits.map(hit => `${hit.face} at t ${measure(hit.parameter)} · face UV ${point(hit.uv)}.`)
    ]
    if (result) {
      report.push("Amber shows the uninterrupted appointed direction, violet dashes the mirror control, and rose dots the separately required center-to-center redirections.")
      report.push(`Mirror / appointed-to-Sacral angular difference ${measure(result.angular_difference)}° · incoming inverse ${measure(result.incoming_inverse_residual)} · mirror inverse ${measure(result.mirror_inverse_residual)}.`)
      for (const [name, trace] of [["Detached mirror", result.mirror], ["Appointed uninterrupted direction", result.appointed]]) {
        report.push(`${name} · ${point(trace.direction)}`)
        for (const receiver of trace.receivers)
          report.push(`${receiver.name}: depth ${measure(receiver.depth)} · signed miss (${point(receiver.signed_miss)}) · magnitude ${measure(receiver.miss)} · finite cut ${point(receiver.finite?.point)} · obstruction ${receiver.obstruction ? receiver.obstruction.id + " at " + measure(receiver.obstruction.depth) : "NIL"}.`)
      }
    }
    report.push(
      `First missing · ${course.first_missing}`,
      "Actual returning Light · NIL. Camera read, executive instruction and documentary Return retain separate offices.",
      `Eye wedge ${measure(data.wedges.eye.degrees)}° and Seat wedge ${measure(data.wedges.seat.degrees)}°; their arms end at the same CENTER and Mark.`,
      `Eye vertex ${point(data.wedges.eye.vertex)} · normal ${point(data.wedges.eye.normal)} · arm depths ${point(data.wedges.eye.depths)} · inverse ${data.wedges.eye.inverse.map(point).join(" → ")}.`,
      `Seat vertex ${point(data.wedges.seat.vertex)} · normal ${point(data.wedges.seat.normal)} · arm depths ${point(data.wedges.seat.depths)} · inverse ${data.wedges.seat.inverse.map(point).join(" → ")}.`,
      `HALF FOR HERE → HALF FOR OVER ACROSS · ${data.wedges.half_paths.map(arm => arm.map(point).join(" → ")).join(" / ")} · developed ONE, chord √.5, right angle. Actual Finger and loaded joint NIL.`,
      `Eye above Seat ${measure(data.wedges.eye_above_seat)}. Independent .770/TWO slope ${measure(data.wedges.separate_slope.degrees)}°; scale and correspondence remain open. TWO appointed ONEs have separate offices.`,
      `.009 stock ${measure(data.glass.stock)} · four .020 control magnitudes, developed .080, signed net zero · prior direct misses ${point(data.glass.prior_direct_misses)}.`)
    readout.textContent = report.join("\n")
  }
}

export function showCameraRead(host, packet, chartChange) {
  const {plan, glass} = packet
  let door = plan.cameras[0].id
  let split = true
  const view = node("div")
  const status = textBlock()
  const other = node("div")
  const control = button("Show zero-gap centerlines", () => {
    split = !split
    draw()
    control.textContent = split ? "Show zero-gap centerlines" : "Split bearings by 4 SVG pixels"
    control.setAttribute("aria-pressed", String(split))
  })
  control.setAttribute("aria-pressed", "true")
  const download = node("a", "Download signed SVG")
  download.download = `cr293-camera-bearing-${plan.chart}.svg`
  const chart = choose("Signed chart ", [["A","A"],["B","B"]], chartChange)
  chart.querySelector("select").value = plan.chart
  const rooms = choose("Camera bearing ", plan.cameras.map(row => [row.id, row.id]), next => { door = next; draw() })
  host.replaceChildren(chart, rooms, control, download, view, status, other)
  showGlassCourse(other, glass)
  draw()
  function draw() {
    const row = plan.cameras.find(c => c.id === door)
    const svg = renderCameraPlate(plan, door, split)
    view.innerHTML = svg
    download.href = "data:image/svg+xml;charset=utf-8," + encodeURIComponent(svg)
    const horse = plan.horse
    status.textContent = [
      `${door} · original camera bearing ${measure(row.bearing)}° · signed axis (${point(row.axis)}) · ${row.owner}.`,
      `Origin (${point(row.origin)}) to Door (${point(row.target)}) · depth ${measure(row.depth)} · inverse residual ${measure(row.inverse_residual)}.`,
      `Nearest numbered corner ${row.corner.id} · touching cells ${row.corner.cells.join(", ")} · signed corner (${point(row.corner.point)}) · clearance ${measure(row.corner.clearance)} · along depth ${measure(row.corner.depth)}.`,
      `First finite solid ${row.first_solid?.id ?? "NIL"} · depth ${measure(row.first_solid?.depth)}. Candidate FOUR cut ${point(row.square_cut?.point)} · depth ${measure(row.square_cut?.parameter)} · ${row.square_before_target ? "before Door" : "outside the finite path to the Door"}.`,
      `Native Horse starts (${point(horse.origin)}), ends at Seat (${point(horse.end_at_seat)}). Extended axis reaches (${point(horse.candidate_cut?.point)}) at ${measure(horse.candidate_cut?.parameter)}. ${horse.reaches_finite_face ? "Finite trial reaches the comparison plane." : "The one-high Horse stops before the trial plane."} Mounted through-clearance NIL.`,
      "Two strokes share each registered Camera bearing. The split is four SVG display pixels with a local break. Zero-gap restores the original centerlines."
    ].join("\n")
  }
}

export function showPittoning(container, data) {
  if (!container || !data) return
  const placement = textBlock()
  placement.setAttribute("role", "status")
  const motion = textBlock()
  motion.setAttribute("role", "status")
  const raw = node("div")
  const glass = node("div")
  const fixed = data.glass.courses.find(c => c.name === data.glass.fixed_control)
  const limit = fixed.monitor?.parameter ?? null
  let state = {phase:"before", travel:0, limit}
  let angle = 0
  const marks = choose("Detached angle ", [0,45,90,135,180].map(v => [v + "°", v]), value => {
    angle = Number(value)
    renderCrisp()
  })
  const restore = button("Restore CRISP from original", () => {
    angle = 0
    marks.querySelector("select").value = "0"
    renderCrisp()
  })
  const modes = [
    ["Preview restomp FROM WITHIN","within"],
    ["Preview Folder ALONGSIDE WITH","alongside"],
    ["Test cyclic placement","cyclic"],
    ["Withhold placement",null]
  ].map(([label, mode]) => button(label, () => readPlacement(mode)))
  const movements = [
    ["Clip on","clip"], ["Pinch","pinch"], ["Move toward Screen","move"], ["Release","release"], ["Withhold pinch","withhold"]
  ].map(([label, action]) => button(label, () => {
    state = pinchPreview(state, action)
    motion.textContent = `${state.status} Signed traveled distance ${measure(state.travel)} · detached EYE BAR Screen limit ${measure(state.limit)}.`
  }))
  container.replaceChildren(node("h3", data.appointment), ...modes, placement, ...movements, motion, marks, restore, raw, glass)
  readPlacement(null)
  motion.textContent = "PRETEND. Clip on, Pinch, Move, Release or Withhold. No actual Hand or Screen penetration."
  renderCrisp()
  showGlassCourse(glass, data.glass)

  function readPlacement(mode) {
    const view = placementPreview(data, mode)
    placement.textContent = [
      `Issuing File ${data.file.id} · signed revision ${data.file.revision} · owner ${data.owner ?? "NIL"} · TERM ${data.term ?? "NIL"}.`,
      `Actual parent ${view.actual} · projected placement ${view.trial ?? "NIL"}.`,
      `Pointer ${data.pointer?.source ?? "NIL"} · File-to-angle NIL.`,
      view.outcome,
      "UPSTANDING belongs to the reciprocal Pocketing office. A detached placement grants no authority."
    ].join("\n")
  }

  function renderCrisp() {
    const e = data.glass.crisp.E
    const j = data.glass.crisp.J
    if (e?.points?.length > 1) {
      const origin = e.points[0]
      const theta = angle * Math.PI / 180
      const axes = data.glass.chart === "A" ? [0, 2] : [0, 1]
      const vertical = data.glass.chart === "A" ? 1 : 2
      const points = e.points.map(p => {
        const [x, z] = axes.map(axis => p[axis] - origin[axis])
        const rotated = [...p]
        rotated[axes[0]] = origin[axes[0]] + x * Math.cos(theta) - z * Math.sin(theta)
        rotated[axes[1]] = origin[axes[1]] + x * Math.sin(theta) + z * Math.cos(theta)
        return rotated
      })
      const views = [axes, [axes[0], vertical]].map((plane, index) => {
        const map = fit(e.points.concat(points), plane, [18 + index * 210, 24, 174, 76])
        return `<polyline points="${e.points.map(map).map(coord).join(" ")}" fill="none" stroke="#80b8ae" stroke-width="2"/><polyline points="${points.map(map).map(coord).join(" ")}" fill="none" stroke="#e6b65f" stroke-width="2" stroke-dasharray="4 3"/>`
      }).join("")
      raw.innerHTML = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 420 125" role="img" aria-label="Filed E original and detached appearance at ${angle} degrees in plan and elevation"><rect width="420" height="125" fill="#142a2a"/><g font-size="11" fill="#def1ea">${label([14, 16], "Plan")}${label([222, 16], "Perpendicular elevation")}</g>${views}</svg>`
    } else raw.replaceChildren()
    raw.append(node("p", `E occurrence ${e?.occurrence.id ?? "NIL"} · original ordered source samples and ${angle}° detached appearance across the perpendicular viewing planes. Prepared E-MERGING-MENTING position ${point(e?.emerging_line?.point)} · source interval ${point(e?.emerging_line?.interval)}. Suspended J occurrence ${j?.occurrence.id ?? "NIL · requires a signed ordered stroke source"}. File and TERM retained.`))
  }
}
