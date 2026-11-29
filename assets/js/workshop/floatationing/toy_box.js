import {inscribeUnderside, localityAt} from "./toy_box_inscription"

const turn = Math.PI / 12
const ninthTilt = Math.PI / 4
const tiltLimit = 85 * Math.PI / 180
const orbitRadius = 31
const bearings = {
  ninth: {yaw: 0, tilt: ninthTilt},
  seated: {yaw: 0, tilt: 0}
}
const arrowTurns = {
  ArrowLeft: [-turn, 0], ArrowRight: [turn, 0],
  ArrowUp: [0, -turn], ArrowDown: [0, turn]
}
const coordinates = point => `(${point.map(value => Number(value.toFixed(3))).join(", ")})`
const degrees = radians => radians * 180 / Math.PI
const signedDegrees = radians => {
  const value = Math.round(degrees(radians) * 10) / 10
  return `${value > 0 ? "+" : ""}${value.toFixed(1)}°`
}
const snap = value => Math.abs(value) < 1e-4 ? 0 : value
const segments = [
  [0, 1], [1, 2], [2, 3], [3, 0], [4, 5], [5, 6], [6, 7], [7, 4],
  [0, 4], [1, 5], [2, 6], [3, 7]
]

function corners([[l, b, n], [r, t, f]]) {
  return [[l, b, n], [r, b, n], [r, t, n], [l, t, n], [l, b, f], [r, b, f], [r, t, f], [l, t, f]]
}

function drawing(ctx) {
  return (points, stroke, fill) => {
    ctx.beginPath()
    for (const [i, [x, y]] of points.entries()) {
      if (i) ctx.lineTo(x, y)
      else ctx.moveTo(x, y)
    }
    if (fill) {
      ctx.closePath()
      ctx.fillStyle = fill
      ctx.fill()
    }
    ctx.strokeStyle = stroke
    ctx.stroke()
  }
}

function chart(source) {
  const [[x0, y0, z0], [x1, y1, z1]] = source.eight.bounds
  const centerX = (x0 + x1) / 2
  const middle = (z0 + z1) / 2
  const [monitorCorner] = source.monitor.faces[0]
  const [seatCorner] = source.seat.faces[0]
  const half = (z1 - z0) / 2
  const local = ([x, y, z]) => [x - centerX, y - y0, middle - z]
  const [sixLow, sixHigh] = source.six.bounds.map(local)
  // The Seat is compared against the native monitor face. The centred 4 + 4
  // chart carries the native envelopes without claiming a fitted monitor mount.
  const seat = [seatCorner[0] - centerX, seatCorner[1] - y0, monitorCorner[2] - seatCorner[2]]
  const wordSpacing = {THE: 0, PUBLIC: 1, SITUATION: 2, MACHINE: 3}
  return {
    y: y1 - y0,
    pivotY: (y1 - y0) / 2,
    half,
    six: [sixLow, sixHigh],
    seat,
    nativeSeat: source.seat.faces[0].map(local),
    nativeMonitor: source.monitor.faces[0].map(local),
    seatedCircle: source.seated_circle.map(local),
    one: local(source.one),
    nativeEye: local(source.eye),
    bunting: source.bunting.map(({letter, group, index, point: [, y]}) => ({
      letter,
      position: [((index - 1 + wordSpacing[group]) / 27 - .5) * 8.8, 7.2 + y * .10, -half - .09]
    }))
  }
}

function renderBox(ctx, width, height, model, state) {
  const {half, y, pivotY, six, seat, bunting} = model
  const {open, yaw, tilt, bearing, folded, pull, comparison} = state
  const selected = state.hover ?? state.held
  const localities = []
  let undersideInscribed = false
  const a = Math.cos(yaw), b = Math.sin(yaw)
  const up = Math.sin(tilt), rear = Math.cos(tilt)
  const eye = [orbitRadius * b * rear, pivotY + orbitRadius * up, orbitRadius * a * rear]
  const project = ([x, y, z]) => {
    const across = x * a - z * b
    const depth = x * b + z * a
    const vertical = (y - pivotY) * rear - depth * up
    const viewDepth = (y - pivotY) * up + depth * rear
    const size = Math.min(width / 15, height / 17) * (open ? orbitRadius / (orbitRadius - viewDepth) : 1)
    return [width / 2 + across * size, height * (open ? .535 : .48) - vertical * size]
  }
  const line = drawing(ctx)
  const draw = (points, stroke, fill) => line(points.map(project), stroke, fill)
  const cage = (points, stroke) => {
    for (const [i, j] of segments) draw([points[i], points[j]], stroke)
  }
  const piece = (id, geometry, stroke, fill, title, detail, options = {}) => {
    const {closed = true, interior = true, tolerance = 5, anchor = geometry[0]} = options
    const points = geometry.map(project)
    const active = selected === id
    ctx.lineWidth = active ? 2.5 : 1.25
    line(closed && !fill ? [...points, points[0]] : points, active ? "#ffe4ae" : stroke, fill)
    ctx.lineWidth = 1.25
    localities.push({id, points, closed, interior, tolerance, title, detail, anchor: project(anchor)})
  }
  ctx.clearRect(0, 0, width, height)
  ctx.lineWidth = 1.25
  const far = corners([[-half, 0, -half], [half, y, 0]])
  const near = corners([[-half, 0, 0], [half, y, half]])
  if (!open) {
    const box = corners([[-half, 1, -2.6], [half, 6.3, 2.6 + pull * .009]])
    for (const face of [[0, 1, 2, 3], [0, 3, 7, 4], [3, 2, 6, 7], [4, 5, 6, 7]]) {
      draw(face.map(i => box[i]), "#9f8865", "#39423c")
    }
    const z = box[4][2]
    draw([[-half, 3, z], [half, 3, z]], "#c6a774")
    draw([[-half, 3.22, z], [half, 3.22, z]], "#746b56")
    return {tab: project([0, 2.65, z])}
  }

  // Use the eye side of the candidate monitor and the Groundward surface.
  // The seated cut conceals HERE, and the tour keeps the same two-sided floor.
  const eyeOnHereSide = eye[2] > 0.01
  const groundVisible = bearing !== "seated" && eyeOnHereSide && Math.abs(eye[1]) > 0.01
  const groundFace = groundVisible ? eye[1] < 0 ? "underside" : "upper" : "outside-bearing"
  if (groundVisible) {
    const underside = groundFace === "underside"
    piece("ground", [[-half, 0, 0], [half, 0, 0], [half, 0, half], [-half, 0, half]],
      underside ? "#c7aa81" : "#836f56", underside ? "#4c6174b3" : "#705f3e44",
      underside ? "Groundward underside" : "Groundward floor",
      "The 8 × 4 HERE half at Y = 0.", {anchor: [3.15, 0, 3.4]})
    if (underside && selected === "ground") undersideInscribed = inscribeUnderside(ctx, project)
  }

  const toward = [[-2, 2.7, -half], [2, 2.7, -half], [2, 6.7, -half], [-2, 6.7, -half]]
  piece("toward", toward, "#9fcfc6", "#578b833c",
    "THIS SQUARE STANDING TOWARD HERE FROM THERE",
    "Provisional OVER ACROSS face. The dashed seam is a prospective PUFFING locality.",
    {anchor: [2, 4.7, -half]})
  ctx.setLineDash([4, 4])
  draw([[0, 2.7, -half], [0, 6.7, -half]], "#a9c8ba")
  ctx.setLineDash([])
  cage(far, "#6faba3a8")
  if (bearing !== "seated") cage(near, "#c4a67e9c")
  const rigid = corners(six)
  for (const [i, j] of segments) {
    const p = rigid[i], q = rigid[j]
    if (bearing === "seated" && p[2] > 0 && q[2] > 0) continue
    const clip = (a, b) => a.map((v, k) => v + (b[k] - v) * a[2] / (a[2] - b[2]))
    const points = bearing === "seated" ? [p[2] > 0 ? clip(p, q) : p, q[2] > 0 ? clip(q, p) : q] : [p, q]
    draw(points, "#c4d0c292")
  }
  piece("monitor", near.slice(0, 4), "#a7d9cd", "#71c1b914", "Shell monitor edge",
    "Transparent FOUR and FOUR division at Z = 0. Its common registration with the native monitor is YELLOW.",
    {interior: false, anchor: [half, 4.3, 0]})

  const hingeAngle = folded ? Math.PI / 5 : 0
  const floor = z => [-z * Math.sin(hingeAngle), z * Math.cos(hingeAngle)]
  const squareIncidence = eye[1] * Math.cos(hingeAngle) + eye[2] * Math.sin(hingeAngle)
  const squareVisible = bearing !== "seated" && eyeOnHereSide && Math.abs(squareIncidence) > 0.01
  if (squareVisible) {
    const [lift, reach] = floor(half)
    const square = [[-2, 0, 0], [2, 0, 0], [2, lift, reach], [-2, lift, reach]]
    piece("here", square, "#ffce8b", squareIncidence < 0 ? "#7a9db589" : "#c195585b",
      "THIS HERE SQUARE FROM HERE",
      folded ? "Fold preview at 36° DOWN. Use the separate control to return." :
        "The separate 4 × 4 Square. Its fold control previews 36° DOWN.",
      {anchor: [-1.75, ...floor(half * .82)]})
  }
  const [sx, sy, sz] = seat
  const guideEnd = [sx, sy + 1.16, sz + 1.16]
  if (comparison) {
    const {nativeSeat, nativeMonitor, seatedCircle, one, nativeEye} = model
    const outlines = {interior: false, tolerance: 7}
    const guide = {closed: false, interior: false, tolerance: 7}
    piece("native-monitor", nativeMonitor, "#85c4ed", null, "Inherited monitor",
      `Native near plane at chart Z = ${Number(nativeMonitor[0][2].toFixed(2))}. The Shell division is at Z = 0.`,
      {...outlines, anchor: nativeMonitor[2]})
    piece("native-seat", nativeSeat, "#91dbc5", null, "Inherited Seat-back",
      `Native corner in the common chart ${coordinates(nativeSeat[0])}. The Shell marker uses ${coordinates(seat)}.`, outlines)
    piece("seated-circle", seatedCircle, "#d8d98e", null, "THIS ONE STANDINGING LANDINGING",
      "Inherited circular Ground-plan witness at Y = 0. The distinct Seat ONE datum stands at Y = 1.",
      {...outlines, anchor: seatedCircle[0]})
    const cross = (id, point, color, title, detail) => {
      const [x, y, z] = point
      piece(id, [[x - .14, y, z], [x, y + .14, z], [x + .14, y, z], [x, y - .14, z]],
        color, color, title, detail, {...outlines, interior: true, anchor: point})
    }
    cross("one", one, "#f0ed9e", "Seat ONE", `Fixed seated datum in the common chart ${coordinates(one)}.`)
    cross("eye", nativeEye, "#f3b6bd", "Inherited CAB Eye reference",
      `Chart ${coordinates(nativeEye)}. Seated Regarding uses the display eye (0, 4, 31).`)
    ctx.setLineDash([3, 3])
    piece("ninth-axis", [[0, pivotY, 0], [0, pivotY + 4, 4]], "#d3b4ec", null,
      "NINTH display axis", "From the EIGHT pivot toward the preset eye. The viewing direction runs back toward the pivot.",
      {...guide, anchor: [0, pivotY + 3, 3]})
    piece("seat-offset", [nativeSeat[0], seat], "#91dbc5", null, "Seat-back depth comparison",
      "Common chart Z = +.90. Shell marker Z = +2.39, measured from the native monitor face instead.",
      {...guide, anchor: seat})
    ctx.setLineDash([])
  }
  if (groundVisible || squareVisible) {
    const back = [[sx - .52, sy - 1, sz], [sx + .52, sy - 1, sz], [sx + .52, sy, sz], [sx - .52, sy, sz]]
    piece("seat", back, "#e1cbaf", "#4f6e67", "Seat-back marker · YELLOW",
      "Provisional display marker. Its midpoint uses the native left corner and monitor-relative depth.",
      {anchor: back[2]})
    piece("guide", [seat, guideEnd], "#f1bc75", null, "Provisional 45° guide · YELLOW",
      "Equal rise and HERE depth (+1.16 each). Parallel to the reverse NINTH view at return. Reciprocal identity open.",
      {closed: false, interior: false, tolerance: 4, anchor: guideEnd})
  }

  if (a * rear > .48) {
    draw(bunting.map(({position}) => position), "#caa977")
    ctx.fillStyle = "#f0dcb8"
    ctx.font = `600 ${Math.max(8, Math.min(width / 80, 13))}px Georgia`
    ctx.textAlign = "center"
    for (const {letter, position} of bunting) {
      const [x, y] = project(position)
      ctx.fillText(letter, x, y - 7)
    }
  }

  return {
    here: squareVisible ? project([1.35, ...floor(half * .73)]) : null,
    groundFace,
    localities,
    undersideInscribed,
    eyeSide: eyeOnHereSide ? "HERE" : "OVER ACROSS",
    toward: project([-2, 5.7, -half]),
    puff: project([0, 5.9, -half]),
    seam: project([half, 3.2, 0])
  }
}

export const ToyBox = {
  mounted() {
    const host = this.el
    const byId = id => host.querySelector("#toy-box-" + id)
    const model = chart(JSON.parse(host.dataset.source))
    const stage = byId("regarding")
    const canvas = byId("drawing")
    const ctx = canvas.getContext("2d")
    const tab = byId("tab")
    const state = {
      open: false, yaw: .23, tilt: Math.PI / 11, bearing: "ninth", folded: false, pull: 0,
      comparison: false, hover: null, held: null
    }
    let gesture
    let grab
    let localities = []
    let keyboardPull = false
    this.pointerEvents = new AbortController()
    const pointerOptions = {signal: this.pointerEvents.signal}

    const render = () => {
      const {clientWidth: width, clientHeight: height} = stage
      if (!ctx || !width || !height) return
      const ratio = Math.min(devicePixelRatio || 1, 2)
      if (canvas.width !== Math.round(width * ratio) || canvas.height !== Math.round(height * ratio)) {
        canvas.width = Math.round(width * ratio)
        canvas.height = Math.round(height * ratio)
      }
      ctx.setTransform(ratio, 0, 0, ratio, 0, 0)
      const anchors = renderBox(ctx, width, height, model, state)
      const pin = (node, point) => {
        node.hidden = !point
        if (!point) return
        node.style.left = `${Math.max(68, Math.min(width - 68, point[0]))}px`
        node.style.top = `${Math.max(120, Math.min(height - 95, point[1]))}px`
      }
      if (!state.open) pin(byId("pull"), anchors.tab)
      else {
        pin(byId("here"), anchors.here)
        pin(byId("toward"), anchors.toward)
        pin(byId("puff"), anchors.puff)
        pin(byId("seam"), anchors.seam)
        const [guideX, guideY] = anchors.puff
        const direction = Math.atan2(guideY - height * .55, guideX - width / 2)
        byId("pointing").setAttribute("transform", `rotate(${direction * 180 / Math.PI + 20}) scale(.6)`)
        stage.dataset.yaw = String(state.yaw)
        stage.dataset.bearing = state.bearing
        stage.dataset.tilt = String(state.tilt)
        stage.dataset.floor = anchors.groundFace === "outside-bearing" ? "outside-bearing" : "visible"
        stage.dataset.floorFace = anchors.groundFace
        localities = anchors.localities
        const selection = localities.find(piece => piece.id === (state.hover ?? state.held))
        stage.dataset.locality = selection?.id ?? ""
        stage.dataset.surfaceInscription = anchors.undersideInscribed ? "ground-underside" : ""
        const note = byId("inscription")
        note.hidden = !selection || anchors.undersideInscribed
        if (!note.hidden) {
          const [x, y] = selection.anchor
          const noteWidth = note.offsetWidth
          const side = x < width / 2 ? x - noteWidth - 10 : x + 10
          note.style.left = `${Math.max(8, Math.min(width - noteWidth - 8, side))}px`
          note.style.top = `${Math.max(125, Math.min(height - 112, y - 12))}px`
        }
        const reading = selection ? `${selection.title}. ${selection.detail}` : ""
        const status = byId("locality-status")
        if (status.textContent !== reading) status.textContent = reading
        byId("inscription-title").textContent = selection?.title ?? ""
        byId("inscription-detail").textContent = selection?.detail ?? ""
        if (!byId("seam-note").hidden) readGeometry(anchors)
        byId("puff-note").style.setProperty("--puff-top", `${byId("puff").style.top}`)
      }
    }

    const open = () => {
      state.open = true
      Object.assign(state, bearings.ninth)
      host.dataset.opening = "open"
      byId("pull").hidden = true
      byId("open").hidden = false
      stage.setAttribute("aria-label", "Regarding the Theatre")
      stage.tabIndex = 0
      readBearing()
      stage.focus({preventScroll: true})
    }
    const drawPull = distance => {
      state.pull = Math.max(0, Math.min(distance, 90))
      tab.style.translate = `0 ${state.pull}px`
      render()
    }
    const release = distance => {
      drawPull(0)
      if (distance >= 12) open()
    }
    tab.addEventListener("pointerdown", event => {
      if (!event.isPrimary || event.button !== 0) return
      gesture = {id: event.pointerId, y: event.clientY}
      tab.setPointerCapture(event.pointerId)
    })
    window.addEventListener("pointermove", event => {
      if (gesture?.id === event.pointerId) drawPull(event.clientY - gesture.y)
    }, pointerOptions)
    window.addEventListener("pointerup", event => {
      if (gesture?.id !== event.pointerId) return
      const distance = event.clientY - gesture.y
      gesture = null
      release(distance)
    }, pointerOptions)
    const abandonPull = event => {
      if (gesture?.id !== event.pointerId) return
      gesture = null
      drawPull(0)
    }
    window.addEventListener("pointercancel", abandonPull, pointerOptions)
    tab.addEventListener("keydown", event => {
      if (![" ", "Enter", "ArrowDown", "Escape"].includes(event.key) || event.repeat) return
      event.preventDefault()
      if (event.key === "Escape") {
        keyboardPull = false
        drawPull(0)
      } else if (event.key === "ArrowDown") {
        if (keyboardPull) drawPull(state.pull + 18)
      } else if (keyboardPull) {
        keyboardPull = false
        release(state.pull)
      } else {
        keyboardPull = true
        tab.focus()
      }
    })
    tab.addEventListener("blur", () => {
      keyboardPull = false
      drawPull(0)
    })

    function readGeometry({groundFace, eyeSide}) {
      const yaw = state.yaw
      const pitchAxis = [-Math.cos(yaw), 0, Math.sin(yaw)].map(value => snap(value).toFixed(3))
      byId("orbit-readback").textContent =
        `AROUND ABOUT ${signedDegrees(yaw)} · Elevation ${signedDegrees(state.tilt)}. ` +
        `Pivot (0, ${model.pivotY}, 0) in the EIGHTH comparison. AROUND ABOUT axis +Y. ` +
        `Elevation axis (${pitchAxis.join(", ")}), positive toward UP OVER.`
      const comparison = byId("chart-readback")
      comparison.hidden = !state.comparison
      if (state.comparison) {
        comparison.textContent = "Common EIGHT chart (x − 4.5, y, −2.5 − z). " +
          "SIX center (0, 3, 0). Stage Apron is fixed in Flat Presentationing. " +
          "Its mounted plane beyond EIGHTH is YELLOW."
      }
      byId("floor-readback").textContent = groundFace === "outside-bearing"
        ? `Eye on the ${eyeSide} side. Groundward floor lies outside this bearing’s admission.`
        : `Eye on the ${eyeSide} side. Groundward floor presents its ${groundFace} face.`
    }
    function readBearing() {
      const {bearing, tilt, yaw} = state
      const tour = [yaw && "AROUND ABOUT", tilt > 0 && "UP OVER", tilt < 0 && "DOWN UNDER"].filter(Boolean)
      const inscription = bearing === "ninth"
        ? "FROM NINTH · 45° diagonal candidate behind the Seat · FOUR THIS SIDE / FOUR OVER ACROSS"
        : bearing === "seated" ? "FROM ORDINARY SEATED REGARDING · OVER ACROSS through the Flat plane"
        : tour.join(" · ") || "LEVEL REGARDING"
      const status = byId("bearing-readback")
      if (status.textContent !== inscription) status.textContent = inscription
      byId("bearing").setAttribute("aria-pressed", String(bearing === "seated"))
      byId("ninth").setAttribute("aria-pressed", String(bearing === "ninth"))
      render()
    }
    const regard = (yaw, tilt) => {
      state.bearing = "touring"
      state.hover = null
      state.yaw = snap(Math.atan2(Math.sin(yaw), Math.cos(yaw)))
      state.tilt = snap(Math.max(-tiltLimit, Math.min(tiltLimit, tilt)))
      readBearing()
    }
    for (const [id, bearing] of [["bearing", "seated"], ["ninth", "ninth"]]) {
      byId(id).addEventListener("click", () => {
        Object.assign(state, bearings[bearing], {bearing, hover: null})
        readBearing()
      })
    }
    byId("left").addEventListener("click", () => regard(state.yaw - turn, state.tilt))
    byId("right").addEventListener("click", () => regard(state.yaw + turn, state.tilt))
    byId("compare").addEventListener("click", () => {
      state.comparison = !state.comparison
      state.hover = null
      state.held = state.comparison ? "native-seat" : null
      byId("compare").setAttribute("aria-pressed", String(state.comparison))
      render()
    })
    stage.addEventListener("keydown", event => {
      if (!state.open || event.target !== stage) return
      if (Object.hasOwn(arrowTurns, event.key)) {
        event.preventDefault()
        const [yaw, tilt] = arrowTurns[event.key]
        regard(state.yaw + yaw, state.tilt + tilt)
      } else if (event.key === "Enter" || event.key === "Escape") {
        event.preventDefault()
        state.hover = null
        const index = localities.findIndex(piece => piece.id === state.held)
        state.held = event.key === "Escape" ? null : localities[(index + 1) % localities.length]?.id
        render()
      }
    })
    const pick = event => {
      const {left, top} = stage.getBoundingClientRect()
      return localityAt(localities, [event.clientX - left, event.clientY - top])
    }
    stage.addEventListener("pointermove", event => {
      if (!state.open || grab || event.pointerType === "touch") return
      const next = event.target.closest("button, a") ? null : pick(event)
      if (state.hover === next) return
      state.hover = next
      render()
    })
    stage.addEventListener("pointerleave", () => {
      if (!state.hover) return
      state.hover = null
      render()
    })
    stage.addEventListener("pointerdown", event => {
      if (!state.open || !event.isPrimary || event.button !== 0 || event.target.closest("button, a")) return
      grab = {id: event.pointerId, x: event.clientX, y: event.clientY, yaw: state.yaw, tilt: state.tilt}
      stage.setPointerCapture(event.pointerId)
    })
    window.addEventListener("pointermove", event => {
      if (grab?.id !== event.pointerId) return
      const dx = event.clientX - grab.x, dy = event.clientY - grab.y
      if (!grab.moved && Math.hypot(dx, dy) < 4) return
      grab.moved = true
      // A lift brings the near floor up into view by moving the eye below.
      regard(grab.yaw + dx * 2 * Math.PI / stage.clientWidth,
        grab.tilt + dy * Math.PI / Math.min(stage.clientHeight, 600))
    }, pointerOptions)
    const releaseStage = event => {
      if (grab?.id !== event.pointerId) return
      const moved = grab.moved || Math.hypot(event.clientX - grab.x, event.clientY - grab.y) >= 4
      grab = null
      if (moved || event.type !== "pointerup") return
      state.hover = null
      const next = pick(event)
      state.held = state.held === next ? null : next
      render()
    }
    window.addEventListener("pointerup", releaseStage, pointerOptions)
    window.addEventListener("pointercancel", releaseStage, pointerOptions)

    byId("here").addEventListener("click", () => {
      state.folded = !state.folded
      byId("here").setAttribute("aria-pressed", String(state.folded))
      byId("here-action").textContent = state.folded ? "DOWN TOWARD HERE · Return ↑" : "Regard the Groundward fold ↓"
      render()
    })
    for (const [trigger, note] of [["cob", "guidance"], ["puff", "puff-note"], ["seam", "seam-note"]]) {
      byId(trigger).addEventListener("click", () => {
        const reading = byId(note)
        reading.hidden = !reading.hidden
        byId(trigger).setAttribute("aria-expanded", String(!reading.hidden))
        if (trigger === "seam" && !reading.hidden) render()
      })
    }

    this.resize = new ResizeObserver(render)
    this.resize.observe(stage)
    render()
  },

  destroyed() {
    this.resize?.disconnect()
    this.pointerEvents?.abort()
  }
}
