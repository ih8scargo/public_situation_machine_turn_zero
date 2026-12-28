import {foldedSquareCanvasPoint} from "./continuity-production.js"

const sequence = [0, 1, 2, 1, 0]
const subtract = (a, b) => a.map((value, i) => value - b[i])
const add = (a, b) => a.map((value, i) => value + b[i])
const length = point => Math.hypot(...point)
const distance = (a, b) => length(subtract(a, b))
const fixed = n => n.toFixed(9)
const coords = point => point?.map(fixed).join(", ") ?? "NIL"
const flat = ([a, b]) => [406 + 37 * a + 14 * b, 120 - 27 * b]

function rayToDisplay(from, toward, {left, right, top, bottom}) {
  const [x, y] = from
  if (x < left || x > right || y < top || y > bottom) return {point: null, face: "origin outside the display"}
  const [dx, dy] = subtract(toward, from)
  const edges = [
    [dx > 0 ? (right - x) / dx : (left - x) / dx, dx > 0 ? "right" : "left"],
    [dy > 0 ? (bottom - y) / dy : (top - y) / dy, dy > 0 ? "bottom" : "top"]
  ].filter(([t]) => Number.isFinite(t) && t >= 0 && t < 1)
  const [t, face] = edges.sort(([a], [b]) => a - b)[0] ?? [1, null]
  return {point: [x + t * dx, y + t * dy], face}
}

export function comparePreReference(course, {index = 0, view = "flat", zoom = 1, limit = false, width = 460, height = 170} = {}) {
  const folded = view === "folded"
  const reciprocal = view === "reciprocal"
  const origin = folded ? [2, 2, 0] : [0, 0, 0]
  const sample = course.samples[sequence[index]]
  const tail = folded ? course.folded_tail : course.tail
  const head = folded ? sample.folded_head : sample.head
  const map = folded ? foldedSquareCanvasPoint : flat
  const zero = map(origin)
  const project = p => {
    const [dx, dy] = subtract(map(p), zero)
    return [zero[0] + zoom * (reciprocal ? -dx : dx), zero[1] + zoom * dy]
  }
  const inverse = (p, depth, wrongOrder = false) => {
    if (!(zoom > 0) || !p) return null
    const px = zero[0] + (p[0] - zero[0]) / zoom * (reciprocal ? -1 : 1)
    const py = zero[1] + (p[1] - zero[1]) / zoom
    const b = ((folded ? 174 : 120) - py - (folded ? 140 * depth : 0)) / 27
    const a = (px - (folded ? 304 : 406) - (wrongOrder ? 0 : 14 * b)) / 37
    return [a, b, depth]
  }

  const sourceHead = row => folded ? row.folded_head : row.head
  const initial = project(sourceHead(course.samples[0]))
  const edge = (zero[0] + initial[0]) / 2
  const bounds = {
    left: limit && reciprocal ? edge : 0,
    right: limit && !reciprocal ? edge : width - 1,
    top: 0,
    bottom: height - 1
  }
  const projectedHead = project(head)
  const visible = rayToDisplay(zero, projectedHead, bounds)
  const returned = inverse(projectedHead, head[2])
  const localVisible = inverse(visible.point, head[2])
  const roundVisible = p => rayToDisplay(zero, p, bounds).point?.map(Math.round)
  let cumulative = roundVisible(initial)
  for (let i = 1; i <= index && cumulative; i++) {
    const next = project(sourceHead(course.samples[sequence[i]]))
    const previous = project(sourceHead(course.samples[sequence[i - 1]]))
    cumulative = roundVisible(add(cumulative, subtract(next, previous)))
  }
  const cumulativeLocal = inverse(cumulative, head[2])
  const wrongOrder = inverse(projectedHead, head[2], true)
  const vector = subtract(sample.head, [0, 0, 0])
  const reverse = vector.map(n => -n)

  return {
    sample, origin: zero, head, tail, projectedHead, projectedTail: project(tail), bounds, visible,
    localVisible, returned, bearing: zoom > 0 ? Math.atan2(vector[1], vector[0]) * 180 / Math.PI : null,
    returnBearing: Math.atan2(reverse[1], reverse[0]) * 180 / Math.PI,
    remaining: localVisible && subtract(head, localVisible),
    directError: returned && distance(returned, head),
    cumulativeError: cumulativeLocal && distance(cumulativeLocal, head),
    wrongOrder: wrongOrder && distance(wrongOrder, head),
    originTailPixels: distance(zero, project(tail)),
    gapPixels: distance(project(tail), projectedHead)
  }
}

const element = (tag, text) => Object.assign(document.createElement(tag), text ? {textContent: text} : {})
const button = (text, onClick) => {
  const target = element("button", text)
  target.type = "button"
  target.addEventListener("click", onClick)
  return target
}
const choices = (text, options, onChange) => {
  const label = element("label", text)
  const select = element("select")
  for (const [name, value] of options) select.add(new Option(name, value))
  select.addEventListener("change", () => onChange(select.value))
  label.append(select)
  return label
}

function drawSections(canvas, tail, head, [low, high]) {
  const ink = canvas.getContext("2d")
  if (!ink) return
  ink.fillStyle = "#152930"
  ink.fillRect(0, 0, canvas.width, canvas.height)
  ink.fillStyle = "#d8eee7"
  ink.fillText("Signed plan · Along / Across", 14, 22)
  ink.fillText("Depth section · Along / signed depth", 217, 22)
  const draw = (origin, destination, color) => {
    ink.strokeStyle = color
    ink.fillStyle = color
    ink.beginPath()
    ink.moveTo(...origin)
    ink.lineTo(...destination)
    ink.stroke()
    ink.fillRect(destination[0] - 2, destination[1] - 2, 4, 4)
  }
  for (const [p, z, color] of [[tail, low, "#ffce83"], [head, high, "#98e5d3"]]) {
    draw([22, 63], [22 + 1710 * p[0], 63 - 920 * p[1]], color)
    const y = 96 - 5900 * (z - low)
    draw([225, y], [225 + 2150 * p[0], y], color)
  }
}

export function showPreReference(host, data) {
  if (!host || !data) return
  const state = {index: 0, view: "flat", zoom: 1, limit: false, lastBearing: null, lastReturn: null}
  host.replaceChildren()
  const title = element("h3", "PRE-REFERENCING through FIVE")
  const actionBar = element("div")
  actionBar.className = "flex flex-wrap gap-2"
  const canvas = element("canvas")
  canvas.width = 460
  canvas.height = 170
  canvas.className = "max-w-full pointer-events-none"
  canvas.setAttribute("role", "img")
  const sections = element("canvas")
  sections.width = 460
  sections.height = 125
  sections.className = canvas.className
  sections.setAttribute("role", "img")
  sections.setAttribute("aria-label", "Enlarged local plan and depth section. Amber TAIL and green HEAD use the same selected detent.")
  const reading = element("p")
  reading.className = "whitespace-pre-line text-sm"
  reading.setAttribute("role", "status")
  const plating = element("p")
  plating.className = "whitespace-pre-line text-sm"
  const placement = element("p")
  placement.className = "whitespace-pre-line text-sm"
  const placementControls = element("div")
  placementControls.className = "flex flex-wrap gap-2"
  const mode = {placement: "alongside"}
  const before = button("Before aim", () => { state.index = 0; render() })
  const next = button("Aim next", () => { state.index += 1; render() })
  const back = button("Prior aim", () => { state.index -= 1; render() })
  const limit = button("Test projection limit", () => { state.limit = !state.limit; render() })
  const modeSelect = choices("Eye projection ", [["Flat", "flat"], ["Folded", "folded"], ["Reciprocal", "reciprocal"]],
    value => { state.view = value; render() })
  const scale = choices("View scale ", [["1×", "1"], ["½×", ".5"], ["2×", "2"], ["Singular control", "0"]],
    value => { state.zoom = Number(value); render() })
  const withhold = button("Withhold aim", () => {
    state.index = 0
    state.limit = false
    render("Withheld. Returned to the original intended reference. ")
    next.focus()
  })
  actionBar.append(before, next, back, limit, modeSelect, scale, withhold)
  const alongside = button("Regard ALONGSIDE WITH", () => { mode.placement = "alongside"; renderPlacement() })
  const within = button("Regard FROM WITHIN", () => { mode.placement = "within"; renderPlacement() })
  const other = button("Regard HERE FROM OVER ACROSS", () => {
    modeSelect.querySelector("select").value = "reciprocal"
    state.view = "reciprocal"
    render("Reciprocal view of this occurrence. Other-owner Aperturing requires its own authorization. ")
  })
  const follow = element("button", "Follow the COB")
  follow.type = "button"
  follow.disabled = true
  placementControls.append(button("Regard THIS", () => { state.index = 0; render() }), alongside, within, other, follow)
  host.append(title, actionBar, canvas, sections, reading, plating, element("h3", "What may I do FROM HERE?"), placementControls, placement)
  function render(prefix = "") {
    const m = comparePreReference(data.head_tail, {...state, width: canvas.width, height: canvas.height})
    if (m.bearing !== null) {
      state.lastBearing = m.bearing
      state.lastReturn = m.returnBearing
    }
    const phase = ["Before", "Half aim", "Full aim", "Half return", "Original return"][state.index]
    next.disabled = state.index === 4
    back.disabled = state.index === 0
    limit.setAttribute("aria-pressed", String(state.limit))
    const ink = canvas.getContext("2d")
    const zero = m.origin
    const drawRay = (p, color, mark) => {
      ink.strokeStyle = color
      ink.fillStyle = color
      ink.beginPath()
      ink.moveTo(...zero)
      ink.lineTo(...p)
      ink.stroke()
      ink.fillRect(p[0] - 2, p[1] - 2, 4, 4)
      ink.fillText(mark, p[0] - 49, p[1] - (mark === "HEAD" ? 11 : 27))
    }
    if (ink) {
      ink.fillStyle = "#152930"
      ink.fillRect(0, 0, canvas.width, canvas.height)
      if (state.limit) {
        ink.strokeStyle = "#eea669"
        const x = state.view === "reciprocal" ? m.bounds.left : m.bounds.right
        ink.beginPath()
        ink.moveTo(x, 0)
        ink.lineTo(x, canvas.height)
        ink.stroke()
      }
      drawRay(m.projectedTail, "#ffce83", "TAIL")
      if (m.visible.point) drawRay(m.visible.point, "#98e5d3", m.visible.face ? "EDGE" : "HEAD")
    }
    canvas.setAttribute("aria-label", `Eye projection ${phase}. ${m.visible.face ? `Head meets the ${m.visible.face} boundary` : "Head is in view"}. Tail is retained.`)
    const [tailDepth, headDepth] = data.depths
    const evidence = data.sights
    const T = data.head_tail.tail
    drawSections(sections, T, m.sample.head, data.depths)
    reading.textContent = [
      `${prefix}${phase} · ${state.view} projection · chart ${data.chart} · bisector ${m.sample.bisector.toFixed(6)}°.`,
      `Native P→Q ${fixed(m.sample.separation)} EX-TENT. O→P ${m.originTailPixels.toFixed(6)} px · P→Q ${m.gapPixels.toFixed(6)} intrinsic canvas px. CSS scale ${canvas.clientWidth ? (canvas.clientWidth / canvas.width).toFixed(3) : "held"}.`,
      `Intended plan P (${coords(T)}) · Q (${coords(m.sample.head)}). In the chosen image frame Q (${coords(m.head)}).`,
      `First display limit ${m.visible.face ?? "none"}. Visible endpoint (${coords(m.localVisible)}). Signed remainder (${coords(m.remaining)}). ${m.visible.face ? "Edge witness; continue along the retained bearing." : "Preview within the display."}`,
      `Aim bearing ${state.lastBearing === null ? "NIL" : state.lastBearing.toFixed(6) + "°"} · reciprocal direction ${state.lastReturn === null ? "NIL" : state.lastReturn.toFixed(6) + "°"}. ${m.bearing === null ? "Singular control retains the last valid bearing. " : ""}Direct inverse error ${m.directError === null ? "NIL" : fixed(m.directError)} · rounded cumulative drift ${m.cumulativeError === null ? "NIL" : fixed(m.cumulativeError)} · wrong-order error ${m.wrongOrder === null ? "NIL" : fixed(m.wrongOrder)}.`,
      `Depth section · TAIL ${tailDepth.toFixed(3)} · HEAD ${headDepth.toFixed(3)} · minimum separation of these prepared segments ${fixed(Math.abs(headDepth - tailDepth))} EX-TENT.`
    ].join("\n")
    plating.textContent = [
      "+ (U+002B) · registered Projectioning Crossing role. Turning Bar and fixed EYE BAR for Regarding have separate sources.",
      `I (U+0049) · prepared Ribbon entry (${coords(evidence.ribbon_entry.point)}). O/0 and I/1 retain separate roles. Discrete E remains filed; installed E and actual I pin NIL.`,
      `X · the two projected samples meet at the common origin only. No interior scissor crossing. ${evidence.first_missing}`,
      `File ${data.file.id} · revision ${data.file.revision} · TERM ${data.term ?? "NIL"}. Issuing authorship ${data.issuing_file ? "matches this draft" : "NIL"}. File-to-angle NIL.`
    ].join("\n")
    renderPlacement()
  }

  function renderPlacement() {
    alongside.setAttribute("aria-pressed", String(mode.placement === "alongside"))
    within.setAttribute("aria-pressed", String(mode.placement === "within"))
    const arrangements = data.arrangements
    if (!arrangements) {
      placement.textContent = "Choose a surveyed Door or recover this Holding's confirmed FIRST for the two Pocket arrangements."
      return
    }
    const current = arrangements[mode.placement]
    const pair = arrangements.pair
    const receipt = data.first?.receipt
    const titles = {alongside:"SECOND ALONGSIDE WITH", within:"SECOND FROM WITHIN"}
    const rows = [
      `${titles[mode.placement]} · PRETEND · ${data.door}`,
      `Antecedent FIRST ${current.antecedent ?? "NIL"}. Holding's original FIRST ${receipt?.pocket ?? "NIL"} · original picked point (${coords(data.first?.picked_point)}) · receipt ${receipt?.sequence ?? "NIL"}. Actual spatial parent ${current.parent ?? "NIL"} · trial parent ${current.proposed_parent ?? "NIL"}.`,
      `FROM ${arrangements.addresses[0]} · THROUGH signed comparison ${pair.forward.map(coords).join(" → ")} · TOWARD ${current.target} · inverse ${pair.inverse.map(coords).join(" → ")}.`,
      `Signed lateral (${coords(pair.signed_lateral)}) · magnitude ${fixed(pair.lateral)} · Eye depths ${coords(pair.depth)} · center separation ${fixed(pair.centers)}. Envelope margins ${pair.envelope.map(row => coords([row.lateral, row.bottom, row.top])).join(" / ")}. Finite support NIL. ${pair.viewing}`,
      current.directed_preview ? "The established directed FROM WITHIN preview has an eligible owner-local source. Use the ordinary confirmation path." :
        `First missing operand · ${current.first_missing}`,
      "Follow the COB requires the same-owner material receiver. Withhold and Return recover the view."
    ]
    if (data.successor) rows.push(`Existing SECOND receipt ${data.successor.occasion} · ${data.successor.source}; its original FIRST is retained.`)
    placement.textContent = rows.join("\n")
  }
  render()
}
