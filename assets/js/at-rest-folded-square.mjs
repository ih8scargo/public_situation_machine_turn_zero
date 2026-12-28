const mounted = new WeakMap()
const decimal = n => Number(n.toFixed(9))
const point = p => p.map(decimal).join(", ")

function label(tag, text = "") {
  const node = document.createElement(tag)
  node.textContent = text
  return node
}

function choice(text, action) {
  const node = label("button", text)
  node.type = "button"
  node.addEventListener("click", action)
  return node
}

function field(copy, control) {
  const caption = label("label", copy + " ")
  caption.append(control)
  return caption
}

function draw(canvas, square) {
  const ctx = canvas.getContext("2d")
  ctx.fillStyle = "#142b27"
  ctx.fillRect(0, 0, canvas.width, canvas.height)
  const center = [canvas.width / 2, canvas.height / 2]
  const source = [...square.display, square.display_five, square.display_tip]
  const extent = Math.max(2, ...source.map(p => Math.hypot(...p)))
  const scale = (canvas.height / 2 - 21) / extent
  const spot = ([x, y]) => [center[0] + x * scale, center[1] - y * scale]
  function stroke(points, color, dashed = false) {
    ctx.strokeStyle = color
    ctx.lineWidth = 2
    ctx.setLineDash(dashed ? [4, 4] : [])
    ctx.beginPath()
    points.map(spot).forEach(([x, y], i) => i ? ctx.lineTo(x, y) : ctx.moveTo(x, y))
    ctx.stroke()
  }
  stroke([...square.display, square.display[0]], "#92dccc")
  stroke([square.display[1], square.display[3]], "#e9be74")
  stroke([square.display_tip, square.display_five], "#f2abac", true)
  for (const [p, name] of [[[0, 0], "CENTER"], [square.display_tip, "Tip"], [square.display_five, "FIVE"]]) {
    const [x, y] = spot(p)
    ctx.fillStyle = "#f2e5d7"
    ctx.fillRect(x - 2, y - 2, 4, 4)
    ctx.font = "12px system-ui"
    ctx.fillText(name, x + 5, y - 4)
  }
}

export function showFoldedSquare(host, occurrence, request) {
  if (mounted.get(host) === occurrence) return
  mounted.set(host, occurrence)
  const reading = host.querySelector("[data-folded-square-reading]")
  const summary = host.querySelector("summary")
  host.open = false
  let pending = 0
  let timer
  let active = false
  let packet = null
  const slider = label("input")
  slider.type = "range"
  slider.min = -360
  slider.max = 360
  slider.step = 1
  slider.value = 0
  slider.disabled = true
  const status = label("p")
  status.dataset.foldedStatus = ""
  status.setAttribute("role", "status")
  const canvas = label("canvas")
  canvas.width = 430
  canvas.height = 250
  canvas.className = "max-w-full"
  canvas.setAttribute("role", "img")
  canvas.setAttribute("aria-label", "Folded Square at the common Screen CENTER with crease, tip and FIVE")
  const hold = choice("Take hold of folded Square", () => {
    active = true
    slider.disabled = false
    status.textContent = "Square held FOR Regarding. ROUNDABOUT moves both signed reads."
  })
  const release = choice("Release folded Square", () => {
    active = false
    slider.disabled = true
    slider.value = packet?.degrees ?? 0
    clearTimeout(timer)
    pending++
    status.textContent = "Released at the last read pose. Separate SQUEEZE and Issuing stay held."
  })
  const reset = withhold => {
    active = false
    slider.disabled = true
    clearTimeout(timer)
    slider.value = 0
    read(0, withhold ? "Withheld at the entering fold." : "Returned to the entering fold.")
    if (!withhold) {
      host.open = false
      summary.focus({preventScroll: true})
    }
  }
  const a = label("p")
  const b = label("p")
  a.dataset.foldedChart = "A"
  b.dataset.foldedChart = "B"
  const arithmetic = label("p")
  const relation = label("select")
  const card = label("select")
  const evidence = label("div")
  const heading = label("p")
  const owner = label("p")
  heading.dataset.foldedDegrees = ""
  const i = label("input")
  i.step = "any"
  i.type = "number"
  i.setAttribute("aria-describedby", "at-rest-folded-i-status")
  const restraint = label("p")
  restraint.id = "at-rest-folded-i-status"
  const iStop = () => {
    if (!packet) return
    const value = i.valueAsNumber
    const limit = packet.i_restraint
    restraint.textContent = !Number.isFinite(value) || Math.abs(value) > limit
      ? `I overtravel refused. The appointed restraint is ${limit}°.`
      : `I restraint ${limit}°. Its owning axis, origin and signed placement remain NIL. 270° and 32° remain separate.`
  }
  i.addEventListener("input", iStop)

  function updateEvidence() {
    if (!packet) return
    const index = Number(relation.value)
    const item = packet.motor_cards[Number(card.value)]
    const source = packet.relations.A[index]
    const reciprocal = packet.relations.B[index]
    if (!item || !source || !reciprocal) return
    const row = (entry, chart) => label("p", `${chart} ${entry.from} → ${entry.toward}. ` +
      entry.corners.map(c => `(${point(c.from)}) → (${point(c.toward)}), extent ${decimal(c.extent)}, inverse (${point(c.returned)})`).join(" · "))
    const adjacent = packet.motor_cards[item.ordinal === 9 ? 8 : item.ordinal + 1]
    evidence.replaceChildren(row(source, "A"), row(reciprocal, "B"),
      label("p", `Motor Card ${item.ordinal} · ${item.title} · A ${item.charts.A} / B ${item.charts.B}. Admission held. Adjacent Card ${adjacent.ordinal} refused. Finite receiver and signed owning occurrence NIL.`))
  }
  relation.addEventListener("change", updateEvidence)
  card.addEventListener("change", updateEvidence)

  function read(degrees, message) {
    const ticket = ++pending
    request(degrees, reply => {
      if (mounted.get(host) !== occurrence || ticket !== pending) return
      if (!reply.square) {
        status.textContent = reply.refusal ?? "The signed folded Square is unavailable."
        return
      }
      packet = reply.square
      const p = packet
      slider.min = p.bounds[0]
      slider.max = p.bounds[1]
      if (!i.value) i.value = p.i_restraint
      iStop()
      heading.textContent = `${decimal(p.degrees)}° ROUNDABOUT · entered fold ${decimal(p.fold_degrees)}° · inverse residual ${decimal(p.inverse_residual)} EX-TENT.`
      draw(canvas, p)
      for (const [chart, node] of [["A", a], ["B", b]]) {
        const d = p.charts[chart]
        const obstruction = d.first_stock ? `${d.first_stock.id} at ${decimal(d.first_stock.depth)}` : "NIL"
        node.textContent = `${chart} chart · Screen CENTER (${point(d.screen_center)}) · fixed fold CENTER (${point(d.pivot)}) · ordered corners ${d.ordered.map(c => `(${point(c)})`).join(" → ")} · tip (${point(d.tip)}) · FIVE (${point(d.five)}) · finite stock comparison ${obstruction} · fitted receiving face NIL.`
      }
      const n = p.control
      arithmetic.textContent = `THREE² + FOUR² = ${n.three}² + ${n.four}² = ${n.sum_of_squares}. √25 = ${n.five}. Square diagonal √2 = ${decimal(n.square_diagonal)}. Adjacent TWO/THREE control √13 = ${decimal(n.neighbor_2_3)}.`
      owner.textContent = `${p.door} · ${p.refused} A and B are paired reads of the same occurrence. Both Tails, eligible directed RE-STEP and actual directed HEAD remain NIL.`
      if (!relation.options.length) {
        for (const [index, item] of p.relations.A.entries()) relation.add(new Option(`${item.from} → ${item.toward}`, index))
        for (const item of p.motor_cards) card.add(new Option(`${item.ordinal} · ${item.title}`, item.ordinal))
      }
      updateEvidence()
      status.textContent = message
    })
  }

  slider.addEventListener("input", () => {
    if (!active) return
    clearTimeout(timer)
    timer = setTimeout(() => {
      if (mounted.get(host) === occurrence && active) read(slider.valueAsNumber, "Both signed views updated. Issuing held.")
    }, 70)
  })
  host.ontoggle = () => {
    if (host.open && !packet) read(0, "Idle HERE. Take hold for ROUNDABOUT.")
    if (!host.open && active) {
      active = false
      slider.disabled = true
      clearTimeout(timer)
      pending++
    }
  }
  reading.replaceChildren(hold, field("ROUNDABOUT folded Square", slider), release,
    choice("Withhold folded Square", () => reset(true)), choice("BACK from folded Square", () => reset(false)),
    status, heading, canvas, a, b, arithmetic, owner, field("Directed square Relationing", relation),
    field("Motor Card addressed", card), evidence, field("Detached I restraint comparison", i), restraint)
}
