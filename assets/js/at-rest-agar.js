const mounted = new WeakMap()

const signed = point => point.map(value => Number(value.toFixed(6))).join(", ")
const axes = {
  A: [[0, 2], [0, 1], [2, 1]],
  B: [[0, 1], [0, 2], [1, 2]]
}

function draw(canvas, chart, view, lines) {
  const ctx = canvas.getContext("2d")
  const [u, v] = axes[chart][view % 3]
  const vertical = axes[chart][1][1]
  const project = p => view === 3 ? [p[0] + p[v] * .42, p[vertical] - p[v] * .28] : [p[u], p[v]]
  const positions = lines.map(({points}) => points.map(project))
  const all = positions.flat()
  const extent = index => [Math.min(...all.map(p => p[index])), Math.max(...all.map(p => p[index]))]
  const [x0, x1] = extent(0)
  const [y0, y1] = extent(1)
  const scale = Math.min((canvas.width - 44) / Math.max(x1 - x0, .2), (canvas.height - 42) / Math.max(y1 - y0, .2))
  const spot = ([x, y]) => [canvas.width / 2 + scale * (x - (x0 + x1) / 2),
    canvas.height / 2 - scale * (y - (y0 + y1) / 2)]

  ctx.fillStyle = "#142620"
  ctx.fillRect(0, 0, canvas.width, canvas.height)
  lines.forEach(({stroke = "#d8eee7", closed, dashed, mark}, index) => {
    ctx.strokeStyle = stroke
    ctx.fillStyle = stroke
    ctx.lineWidth = dashed ? 1.5 : 2
    ctx.setLineDash(dashed ? [5, 4] : [])
    ctx.beginPath()
    const path = positions[index].map(spot)
    path.forEach(([x, y], i) => i ? ctx.lineTo(x, y) : ctx.moveTo(x, y))
    if (closed) ctx.closePath()
    ctx.stroke()
    if (mark) {
      const [x, y] = path[0]
      ctx.fillRect(x - 3, y - 3, 6, 6)
      ctx.font = "13px system-ui"
      ctx.fillText(mark, x + 5, y - 6)
    }
  })
  ctx.setLineDash([])
}

function node(tag, text) {
  const el = document.createElement(tag)
  if (text) el.textContent = text
  return el
}

export function showAgar(host, geometry, cob) {
  if (!host) return
  let view = mounted.get(host)
  if (!view) {
    const orientation = node("select")
    for (const name of ["Plan", "Elevation", "Longitudinal", "Oblique"]) {
      orientation.add(new Option(name, String(orientation.options.length)))
    }
    const label = node("label", "Cutaway view ")
    label.append(orientation)
    const assembly = node("canvas")
    const trial = node("canvas")
    for (const canvas of [assembly, trial]) {
      canvas.width = 420
      canvas.height = 208
      canvas.className = "max-w-full pointer-events-none"
      canvas.setAttribute("role", "img")
    }
    const legend = node("p", "Light lines show filed geometry. Dashed lines show prepared comparisons. The plots depict separate frames.")
    const evidence = node("p")
    evidence.className = "whitespace-pre-line text-sm"
    const trialLabel = node("p", "Detached XT trial · original and proposed Diagonal A")
    const next = node("button", "Preview next XT detent")
    const back = node("button", "Return XT detent")
    const withhold = node("button", "Withhold detent")
    for (const button of [next, back, withhold]) button.type = "button"
    const status = node("p")
    status.className = "whitespace-pre-line text-sm"
    status.setAttribute("role", "status")
    host.append(label, legend, assembly, evidence, trialLabel, next, back, withhold, trial, status)
    view = {assembly, trial, evidence, status, next, back, withhold, orientation, phase: "rest"}
    next.addEventListener("click", () => { view.phase = "next"; render(view) })
    back.addEventListener("click", () => { view.phase = "rest"; render(view); next.focus() })
    withhold.addEventListener("click", () => { view.phase = "withheld"; render(view); next.focus() })
    orientation.addEventListener("change", () => render(view))
    mounted.set(host, view)
  }
  view.phase = "rest"
  view.geometry = geometry
  view.cob = cob
  render(view)
}

function render(view) {
  const {geometry: g, phase, orientation, assembly, trial} = view
  const d = g.detent
  const advanced = phase === "next"
  view.next.disabled = advanced
  view.back.disabled = !advanced
  const direction = advanced ? d.fixed_outlet.turned_direction : d.fixed_outlet.direction
  const outlet = advanced ? d.eccentric_outlet.turned_origin : d.eccentric_outlet.origin
  const center = d.fixed_outlet.origin
  const axisTip = center.map((n, i) => n + direction[i] * d.radius / 2)
  const chosen = Number(orientation.value)

  assembly.setAttribute("aria-label", `Chart ${g.chart} ${orientation.selectedOptions[0].text} of the Seat, Hip triangle, Horse, stock Axle, Monitor, Glass, Groundward, RE-STEPPING frame and prepared Ribbon`)
  draw(assembly, g.chart, chosen, [
    {points: g.body.triangle, closed: true, stroke: "#ebbd82"},
    {points: [g.body.eye], mark: "Eye"},
    {points: g.horse, stroke: "#ebbd82", mark: "Horse"},
    {points: g.post, stroke: "#ab98d2"},
    {points: g.axle.native_stock, stroke: "#ece4f1", mark: "Axle stock"},
    {points: g.pan, closed: true},
    {points: g.monitor, closed: true, stroke: "#a4d5bd"},
    ...g.glass.map(points => ({points, closed: true, stroke: "#8bb8d1"})),
    {points: g.ground, closed: true},
    {points: g.restep, closed: true, dashed: true, stroke: "#ab98d2"},
    {points: g.ribbon.e, dashed: true, stroke: "#ebbd82", mark: "E"}
  ])
  const hips = g.trial_hip_axes
  const [seatMonitor, groundRestep] = [g.perpendiculars.seat_monitor, g.perpendiculars.ground_restep]
  view.evidence.textContent = [
    `Chart ${g.chart} · XT Hip, Sacral P, YT Hip: ${g.body.triangle.map(signed).join(" / ")} · normal ${signed(g.body.normal)}. ${g.body.first_missing}`,
    `Horse ${g.horse.map(signed).join(" → ")}. Seat → Groundward ${signed(g.offset.forward)} · return ${signed(g.offset.inverse)}. Mounted axis, shared aperture and physical pinnings: NIL.`,
    `Proposed Hip-centered XT ${signed(hips.xt.direction)} and YT ${signed(hips.yt.direction)} · shortest axis separation ${hips.separation.toFixed(6)} · radii NIL.`,
    `Pan/Monitor and Groundward/RE-STEPPING plane normals: ${seatMonitor.degrees}° and ${groundRestep.degrees}° · residual ${seatMonitor.right_angle_residual}°/${groundRestep.right_angle_residual}°. Plane intersections at ${signed(seatMonitor.plane_intersection)} and ${signed(groundRestep.plane_intersection)}. Finite common support NIL.`,
    `FOUR · FOUR · FOUR · SIX · candidate whole 4/5/6, half 2/2.5/3. Three-role assignment remains NIL among ${g.band.offices.join(", ")}.`,
    `Glass .02 trial: ${g.glass_trial.order.join(" → ")} · absolute .080, reversible signed control net 0. Face-origin ${g.glass_trial.face_origin.join(" → ")} · centered ${g.glass_trial.centered.join(" → ")}. Measured Glass stock ${g.glass_trial.stock_thickness.toFixed(3)} · fitted returning receiver NIL.`,
    `Ribbon E prepared. Actual Ribbon-to-COB pin NIL.${view.cob ? " The current COB source mark remains in the Gallery comparison." : ""}`
  ].join("\n")

  trial.setAttribute("aria-label", `Detached ${d.frame} cutaway. Original Diagonal A, proposed Diagonal A, fixed center and eccentric outlet at ${advanced ? d.angular_addresses[1] : 0} degrees`)
  draw(trial, g.chart, chosen, [
    {points: d.original_b, stroke: "#ab98d2"},
    {points: d.original_a, stroke: "#d8eee7"},
    {points: d.turned_a, stroke: "#ebbd82", dashed: true},
    {points: [center, axisTip], stroke: "#a4d5bd", mark: "Center"},
    {points: [outlet], stroke: "#ebbd82", mark: "Outlet"}
  ])
  const order = d.ordered_comparison
  view.status.textContent = [
    phase === "withheld" ? "Withheld. Returned to the original detent." : `Detached XT detent ${advanced ? 1 : 0} · ${advanced ? d.angular_addresses[1] : 0}°.`,
    `Face basis ${d.basis.map(signed).join(" / ")} · unit normal ${signed(d.normal)}. Center ${signed(center)} · radius ${d.radius.toFixed(6)}. Plane/radius residuals ${d.plane_residual.toFixed(9)}/${d.radius_residual.toFixed(9)}.`,
    `Axial YT direction ${signed(direction)} from retained center. Eccentric outlet ${signed(outlet)}. Detached B terminal ${signed(advanced ? d.turned_terminal : d.original_terminal)}. At the next detent, B terminal to center is ${signed(d.terminal_to_center)}. Authorized continuation and phase NIL.`,
    `A lower-left → upper-right, reciprocal upper-right → lower-left. B carries the current trial length ${d.b_length.toFixed(6)}. Inverse residual ${d.inverse_residual.toFixed(9)}. Detached signed seat translation after turn: inverse residual ${order.inverse_residual.toFixed(9)}, wrong order ${order.wrong_order_residual.toFixed(9)}.`
  ].join("\n")
}
