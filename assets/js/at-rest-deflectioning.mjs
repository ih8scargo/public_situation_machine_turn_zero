const mounted = new WeakMap()
const value = x => Number(x.toFixed(9))
const point = p => p.map(value).join(", ")
function tag(name, text = "") {
  const node = document.createElement(name)
  node.textContent = text
  return node
}

function draw(canvas, rows, size, direction, split) {
  const ctx = canvas.getContext("2d")
  const margin = 32
  const width = canvas.width - margin * 2
  const height = canvas.height - margin * 2
  ctx.fillStyle = "#142b27"
  ctx.fillRect(0, 0, canvas.width, canvas.height)
  ctx.strokeStyle = "#83c9ba"
  ctx.strokeRect(margin, margin, width, height)
  ctx.strokeStyle = "#496c64"
  ctx.beginPath()
  ctx.moveTo(canvas.width / 2, margin)
  ctx.lineTo(canvas.width / 2, margin + height)
  ctx.stroke()
  ctx.save()
  ctx.beginPath()
  ctx.rect(0, 0, canvas.width, canvas.height)
  ctx.clip()
  for (const row of rows) {
    const x = margin + (0.5 + direction * row.u / size[0]) * width
    const y = margin + (0.5 - row.v / size[1]) * height
    ctx.strokeStyle = row.blocker ? "#eeb080" : "#9cd9ca"
    ctx.fillStyle = ctx.strokeStyle
    ctx.lineWidth = 1.5
    ctx.beginPath()
    if (split) {
      ctx.moveTo(x - 8, y)
      ctx.lineTo(x - 2, y)
      ctx.moveTo(x + 2, y)
      ctx.lineTo(x + 8, y)
    } else {
      ctx.moveTo(x - 8, y)
      ctx.lineTo(x + 8, y)
    }
    ctx.stroke()
    ctx.font = "12px system-ui"
    ctx.fillText(row.label, Math.max(5, Math.min(canvas.width - 50, x + 5)), y - 7)
  }
  ctx.restore()
}

export function showDeflectioning(host, packet, camera) {
  if (!host || mounted.get(host) === packet) return
  mounted.set(host, packet)
  host.open = false
  const container = host.querySelector("[data-deflectioning-view]")
  const choose = tag("select")
  choose.add(new Option(packet.views.here.name, "here"))
  choose.add(new Option(packet.views.table.name, "table"))
  const cameraLabel = tag("label", "Fixed Camera comparison ")
  cameraLabel.append(choose)
  const reverse = tag("button", "Regard from the other end")
  reverse.type = "button"
  reverse.setAttribute("aria-pressed", "false")
  const pause = tag("button", "Pause Regarding")
  pause.type = "button"
  pause.setAttribute("aria-pressed", "false")
  const back = tag("button", "BACK from Deflectioning")
  back.type = "button"
  const split = tag("input")
  split.type = "checkbox"
  split.checked = true
  const splitLabel = tag("label", " Four-pixel display split")
  splitLabel.prepend(split)
  const canvas = tag("canvas")
  canvas.width = 416
  canvas.height = 328
  canvas.className = "max-w-full"
  canvas.setAttribute("role", "img")
  canvas.setAttribute("aria-label", "Fixed Screen rectangle and identical L, CENTER and R registrations")
  const projection = tag("p")
  const summary = tag("p")
  summary.setAttribute("role", "status")
  const a = tag("div")
  const b = tag("div")
  a.dataset.deflectionChart = "A"
  b.dataset.deflectionChart = "B"
  const marks = tag("div")
  const controls = tag("div")
  let opposite = false
  let paused = false

  function render() {
    const view = packet.views[choose.value]
    const inverse = opposite ? -1 : 1
    const reference = view.charts.A
    draw(canvas, reference.ordered, packet.screen_size, inverse, split.checked)
    const order = opposite ? reference.reciprocal_order : reference.forward_order
    const clip = reference.ordered.some(row => !row.in_bounds || row.blocker)
    summary.textContent = `${view.name} · ${opposite ? "inverse from Screen" : "forward through the candidate gap"} · edge order ${order.join(" → ")} · whole width held. ${clip ? "Finite clipping or obstruction occurs." : "Both Screen bounds still require qualification."}`
    projection.textContent = `Finite Screen rectangle ${point(packet.screen_size)} EX-TENT. Existing render fov ${camera.fov}°, near ${camera.near}, far ${value(camera.far)}, aspect ${value(camera.aspect)}. Optical calibration NIL.`
    for (const [chart, host] of [["A", a], ["B", b]]) {
      const data = view.charts[chart]
      const width = value(data.horizontal_span)
      host.replaceChildren(
        tag("p", `${chart} · Camera origin (${point(data.origin)}) · fixed right, up, forward ${data.axes.map(p => `(${point(p)})`).join(" · ")}.`),
        tag("p", `Candidate span / Screen width ${width} · rectangle-clipped ratio ${value(data.clipped_span)} · signed boundary residuals (${point(data.residuals)}) EX-TENT. Same registered Screen corners ${data.screen.map(p => `(${point(p)})`).join(" → ")}.`),
        ...data.ordered.map(row => {
          const near = row.glass[0]
          const rear = row.glass[1]
          const signed = opposite ? -row.forward_depth : row.forward_depth
          return tag("p", `${row.label} · Screen u,v (${value(row.u)}, ${value(row.v)}) · signed depth ${value(signed)} · gap (${point(row.edge)}) · inverse gap (${point(row.inverse_gap)}) · inverse origin (${point(row.inverse_origin)}). ` +
            `NEAR depth ${near.depth == null ? "NIL" : value(near.depth)} · NEAR reverse normal (${point(near.reverse_normal)}) · REAR depth ${rear.depth == null ? "NIL" : value(rear.depth)} · ${row.blocker ? `Monitor obstruction at ${value(row.blocker.depth)}` : "Monitor obstruction NIL"}.`)
        })
      )
    }
  }

  choose.addEventListener("change", render)
  split.addEventListener("change", render)
  reverse.addEventListener("click", () => {
    opposite = !opposite
    reverse.setAttribute("aria-pressed", String(opposite))
    render()
  })
  pause.addEventListener("click", () => {
    paused = !paused
    pause.setAttribute("aria-pressed", String(paused))
    choose.disabled = reverse.disabled = split.disabled = paused
    pause.textContent = paused ? "Resume Regarding" : "Pause Regarding"
  })
  back.addEventListener("click", () => {
    host.open = false
    host.querySelector("summary").focus({preventScroll: true})
  })
  host.ontoggle = () => {
    if (host.open) return render()
    choose.value = "here"
    opposite = paused = false
    split.checked = true
    choose.disabled = reverse.disabled = split.disabled = false
    reverse.setAttribute("aria-pressed", "false")
    pause.setAttribute("aria-pressed", "false")
    pause.textContent = "Pause Regarding"
  }

  const ratios = packet.controls
  marks.append(tag("h4", "THREE reliable marks"), tag("p", packet.heights.source))
  for (const chart of ["A", "B"]) {
    marks.append(tag("p", `${chart} · ${packet.heights.charts[chart].map(m =>
      `${m.name} (${point(m.pretend)}), filed height ${value(m.filed_height)}, PRETEND height ${value(m.pretend_height)}`).join(" · ")}.`))
  }
  controls.append(
    tag("p", `45° from Groundward HERE · if SIX is straight, UP and OUT ${value(ratios.six_straight.up)} each. If SIX marks a leg, UP and OUT 6 each and developed ${value(ratios.six_leg.developed)}. Prepared ONE and ONE develop ${value(ratios.one.developed)}. Supplied SIX measure unresolved.`),
    tag("p", `THREE–SIX–NINE .003 → .006 → .009 and .001 to .010. FIVE .005 and the second .005 keep their original offices. Stock incidence .009625, remainder .000375. Ribbon .020 each side, separate .20 arms and gap. Sign of the folded comparison remains ±${value(ratios.folded_depths[0])} EX-TENT.`),
    tag("p", "Actual installed gap and reciprocal Camera pair, NEAR other-side issuing face, directed HEAD and returning Light remain NIL.")
  )
  container.replaceChildren(cameraLabel, reverse, pause, splitLabel, back, summary, canvas, projection,
    tag("p", packet.source + ". Glass stock and the seated Human remain fixed."),
    a, b, marks, controls)
  render()
}
