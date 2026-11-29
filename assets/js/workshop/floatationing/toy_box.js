import {inscribeUnderside, localitiesAt, regardingProjection} from "./toy_box_inscription"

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

const boxFaces = [[0, 1, 2, 3], [4, 5, 6, 7], [0, 1, 5, 4],
  [1, 2, 6, 5], [2, 3, 7, 6], [3, 0, 4, 7]]
const center = points => [0, 1, 2].map(axis => points.reduce((sum, p) => sum + p[axis], 0) / points.length)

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
  const selected = state.selection?.id ?? state.hover?.id
  const localities = []
  let undersideInscribed = false
  const {project, depthAt, eye, distance} = regardingProjection(width, height, pivotY, yaw, tilt,
    open, orbitRadius, state.selection?.target, state.approach)
  const line = drawing(ctx)
  const draw = (points, stroke, fill) => line(points.map(project), stroke, fill)
  const piece = (id, geometry, stroke, fill, title, detail, options = {}) => {
    const {closed = true, interior = true, tolerance = 8, priority = 0, opaque = false} = options
    const points = geometry.map(project)
    if (stroke) {
      const active = selected === id
      ctx.lineWidth = active ? (state.selection ? 3 : 2) : 1.25
      line(closed && !fill ? [...points, points[0]] : points, active ? "#ffedb0" : stroke, fill)
      ctx.lineWidth = 1.25
    }
    localities.push({id, points, closed, interior, tolerance, priority, opaque, title, detail,
      geometry, depths: geometry.map(depthAt), focus: center(geometry)})
  }
  const wire = (id, geometry, stroke, title, detail, options = {}) =>
    piece(id, geometry, stroke, null, title, detail, {closed: false, interior: false, ...options})
  const cage = (id, vertices, stroke, title, detail, cut = false) => {
    const clip = (a, b) => a.map((value, k) => value + (b[k] - value) * a[2] / (a[2] - b[2]))
    for (const face of boxFaces) {
      const polygon = face.map(index => vertices[index])
      const admitted = cut ? polygon.flatMap((p, i) => {
        const q = polygon[(i + 1) % polygon.length]
        const crossing = (p[2] > 0) !== (q[2] > 0)
        return [...(p[2] <= 0 ? [p] : []), ...(crossing ? [clip(p, q)] : [])]
      }) : polygon
      if (admitted.length >= 3) piece(id, admitted, null, null, title, detail, {tolerance: 0, priority: -8})
    }
    for (const [i, j] of segments) {
      const p = vertices[i], q = vertices[j]
      if (cut && p[2] > 0 && q[2] > 0) continue
      const edge = cut ? [p[2] > 0 ? clip(p, q) : p, q[2] > 0 ? clip(q, p) : q] : [p, q]
      wire(id, edge, stroke, title, detail)
    }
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
      "The 8 × 4 HERE half at Y = 0. Its upper face and underside share this floor.")
    if (underside && selected === "ground") undersideInscribed = inscribeUnderside(ctx, project)
  }

  const toward = [[-2, 2.7, -half], [2, 2.7, -half], [2, 6.7, -half], [-2, 6.7, -half]]
  piece("toward", toward, "#9fcfc6", "#578b833c",
    "THIS SQUARE STANDING TOWARD HERE FROM THERE",
    "Provisional OVER ACROSS face at Z = −4. Its dashed seam marks the prospective PUFFING locality. No separate appointed diagonal is drawn.")
  ctx.setLineDash([4, 4])
  wire("puff", [[0, 2.7, -half], [0, 6.7, -half]], "#a9c8ba", "Prospective PUFFING Thing",
    "The dashed center seam is a Shell projection on the standing Square. Camera and aperture localities are YELLOW. Available for Regarding only.",
    {tolerance: 11, priority: 3})
  ctx.setLineDash([])
  const eighth = "Native EIGHT is 8 × 8 × 8 in the common chart. Its depth is divided into two FOUR extents at Z = 0."
  cage("eight-far", far, "#6faba3a8", "EIGHT · OVER ACROSS half", `${eighth} This half spans −4 ≤ Z ≤ 0.`)
  if (bearing !== "seated") {
    cage("eight-here", near, "#c4a67e9c", "EIGHT · HERE half", `${eighth} This half spans 0 ≤ Z ≤ 4.`)
  }
  cage("six", corners(six), "#c4d0c292", "SIX × SIX × SIX CUBICAL",
    "Retained room:SIX. X and Z run from −3 to +3 and Y from 0 to 6. SEVENTH interpolates between this envelope and EIGHTH. The seated cut presents the OVER ACROSS portion.",
    bearing === "seated")
  piece("monitor", near.slice(0, 4), "#a7d9cd", "#71c1b914", "Shell monitor edge · FOUR and FOUR",
    "Transparent Z = 0 comparison. It furnishes one partition witness for THE LAWFUL QUADRANGLING MENTING. The full transverse UPON / ON relation and its signed bends are YELLOW. The inherited monitor is separate.",
    {interior: false})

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
        "The separate 4 × 4 Square. Its fold control previews 36° DOWN. Its visible edges are Shell appointments.")
  }
  const [sx, sy, sz] = seat
  const guideEnd = [sx, sy + 1.16, sz + 1.16]
  if (comparison) {
    const {nativeSeat, nativeMonitor, seatedCircle, one, nativeEye} = model
    const outlines = {interior: false, tolerance: 9, priority: 2}
    const guide = {closed: false, interior: false, tolerance: 9, priority: 3}
    piece("native-monitor", nativeMonitor, "#85c4ed", null, "Inherited monitor",
      `Native near plane at chart Z = ${Number(nativeMonitor[0][2].toFixed(2))}. The Shell division is at Z = 0.`,
      outlines)
    piece("native-seat", nativeSeat, "#91dbc5", null, "Inherited Seat-back",
      `Native corner in the common chart ${coordinates(nativeSeat[0])}. The Shell marker uses ${coordinates(seat)}.`, outlines)
    piece("seated-circle", seatedCircle, "#d8d98e", null, "THIS ONE STANDINGING LANDINGING",
      "Inherited circular Ground-plan witness at Y = 0. The distinct Seat ONE datum stands at Y = 1.",
      outlines)
    const cross = (id, point, color, title, detail) => {
      const [x, y, z] = point
      piece(id, [[x - .14, y, z], [x, y + .14, z], [x + .14, y, z], [x, y - .14, z]],
        color, color, title, detail, {...outlines, interior: true, priority: 22})
    }
    cross("one", one, "#f0ed9e", "Seat ONE", `Fixed native seated locality (World 3, 1, −3). Its Shell projection uses common chart ${coordinates(one)}, above the circular Ground-plan witness.`)
    cross("eye", nativeEye, "#f3b6bd", "Inherited CAB Eye reference",
      `Projected inherited World CAB Eye fixture at chart ${coordinates(nativeEye)}. It stands apart from Seat ONE, the seated preset eye (0, 4, 31), and any fitted Eye-originating ray.`)
    ctx.setLineDash([3, 3])
    piece("ninth-axis", [[0, pivotY, 0], [0, pivotY + 4, 4]], "#d3b4ec", null,
      "NINTH display axis", "Projection of the preset axis from the EIGHT pivot toward the +45° display eye. The view runs back along the axis. The embodied Eye ray and TWO/FIVE Reciprocal Bearinging are separate inquiries.",
      guide)
    piece("seat-offset", [nativeSeat[0], seat], "#91dbc5", null, "Seat-back depth comparison",
      "Common chart Z = +.90. Shell marker Z = +2.39, measured from the native monitor face instead.",
      guide)
    ctx.setLineDash([])
  }
  if (groundVisible || squareVisible) {
    const back = [[sx - .52, sy - 1, sz], [sx + .52, sy - 1, sz], [sx + .52, sy, sz], [sx - .52, sy, sz]]
    piece("seat", back, "#e1cbaf", "#4f6e67", "Seat-back marker · YELLOW",
      "Provisional display marker. Its midpoint uses the native left corner and monitor-relative depth.",
      {opaque: true, priority: 18})
    piece("guide", [seat, guideEnd], "#f1bc75", null, "Provisional 45° guide · YELLOW",
      "Equal rise and HERE depth (+1.16 each). Parallel to the reverse NINTH view at return. Reciprocal identity open.",
      {closed: false, interior: false, tolerance: 9, priority: 5})
  }

  if (Math.cos(yaw) * Math.cos(tilt) > .48) {
    wire("bunting", bunting.map(({position}) => position), "#caa977",
      "Curved inscriptioning OVER ACROSS",
      "THE PUBLIC SITUATION MACHINE. The Shell arranges the 25 inherited Steeling letters along this display projection.",
      {tolerance: 14})
    ctx.fillStyle = "#f0dcb8"
    ctx.font = `600 ${Math.max(8, Math.min(width / 80, 13))}px Georgia`
    ctx.textAlign = "center"
    for (const {letter, position} of bunting) {
      const [x, y] = project(position)
      ctx.fillText(letter, x, y - 7)
    }
  }

  return {
    groundFace, localities, undersideInscribed, distance,
    puff: project([0, 5.9, -half])
  }
}

function cobLocalities(cob, pointing, stage) {
  const {left, top} = stage.getBoundingClientRect()
  const projected = (node, outline, id, title, detail, {closed = true, opaque = false, priority = 24} = {}) => {
    const matrix = node.getScreenCTM()
    const points = outline.map(([x, y]) => {
      const hit = new DOMPoint(x, y).matrixTransform(matrix)
      return [hit.x - left - stage.clientLeft, hit.y - top - stage.clientTop]
    })
    return {id, title, detail, points, closed, interior: closed, tolerance: 9, opaque, priority}
  }
  const body = cob.querySelector(".toy-box__cob-breath path")
  const circumference = body.getTotalLength()
  const outline = Array.from({length: 24}, (_, index) => {
    const {x, y} = body.getPointAtLength(circumference * index / 24)
    return [x, y]
  })
  const pointer = "Historic COB pointer projected in screen space toward the prospective PUFFING locality. Its office is separate from the Human’s Pointing-able Thing, the Seat-back guide and the Eye ray."
  const shaft = pointing.querySelector("path")
  const {x, y} = shaft.getPointAtLength(shaft.getTotalLength())
  const tip = [[145, -52], [164, -61], [151, -41]]
  const points = [...cob.querySelectorAll("[data-point-index]")].map(point => {
    const index = point.dataset.pointIndex
    const {cx, cy, r} = point
    const x = cx.baseVal.value, y = cy.baseVal.value, radius = r.baseVal.value
    const circle = [[x - radius, y], [x, y - radius], [x + radius, y], [x, y + radius]]
    return projected(point, circle, `cob-point-${index}`, `COB indexed point ${index}`,
      "Historic portrait coordinate. This witness inherits the COB’s neutral indexed outline and has no registered World position.",
      {priority: 25})
  })
  return [
    projected(body, outline, "cob", "COB",
      "Historic pulsing portrait and local guidance. Regard the two Squares. The upper seam is a PUFFING candidate held for Inspectioning.",
      {opaque: true, priority: 20}),
    projected(pointing, [[0, 0], [x, y]], "cob-pointer", "COB’s Pointing-able Thing", pointer, {closed: false}),
    projected(pointing, tip, "cob-pointer", "COB’s Pointing-able Thing", pointer),
    ...points
  ]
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
    const cob = byId("cob")
    const pointing = byId("pointing")
    const inspector = byId("inspector")
    const state = {
      open: false, yaw: .23, tilt: Math.PI / 11, bearing: "ninth", folded: false, pull: 0,
      comparison: false, hover: null, selection: null, approach: 0
    }
    let gesture
    let grab
    let localities = []
    let overlaps = []
    let textSize = 1.0625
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
        const [guideX, guideY] = anchors.puff
        const direction = Math.atan2(guideY - height * .55, guideX - width / 2)
        pointing.setAttribute("transform", `rotate(${direction * 180 / Math.PI + 20}) scale(.6)`)
        const active = state.selection?.id ?? state.hover?.id
        cob.dataset.active = active ?? ""
        const portraitScale = state.selection && !state.selection.target ? 1 / (1 - state.approach * .75) : 1
        cob.style.setProperty("--cob-scale", portraitScale)
        for (const point of cob.querySelectorAll("[data-point-index]")) {
          point.toggleAttribute("data-active", active === `cob-point-${point.dataset.pointIndex}`)
        }
        localities = anchors.localities
        stage.dataset.yaw = String(state.yaw)
        stage.dataset.bearing = state.bearing
        stage.dataset.tilt = String(state.tilt)
        stage.dataset.floor = anchors.groundFace === "outside-bearing" ? "outside-bearing" : "visible"
        stage.dataset.floorFace = anchors.groundFace
        stage.dataset.locality = active ?? ""
        stage.dataset.selected = state.selection?.id ?? ""
        stage.dataset.purchase = state.selection?.target ? JSON.stringify(state.selection.target) : ""
        stage.dataset.approach = String(state.approach)
        stage.dataset.eyeDistance = anchors.distance?.toFixed(3) ?? ""
        stage.dataset.surfaceInscription = anchors.undersideInscribed ? "ground-underside" : ""
        readLocality(anchors.distance)
      }
    }

    const visibleLocalities = () => [...localities, ...cobLocalities(cob, pointing, stage)]
    function readLocality(distance) {
      const {selection, hover, approach} = state
      const active = selection ?? hover
      const visible = active && (!active.geometry || localities.some(piece => piece.id === active.id))
      const piece = (visible && localities.find(piece => piece.id === active.id)) || active
      byId("inscription").hidden = !piece
      byId("confirmation").textContent = selection
        ? visible ? "Selection confirmed" : "Selection held · outside this bearing"
        : "Pointing at"
      byId("inscription-title").textContent = piece?.title ?? ""
      const monitorReadback = piece?.id === "monitor"
        ? ` Pivot (0, ${model.pivotY}, 0). Yaw ${signedDegrees(state.yaw)}. Elevation ${signedDegrees(state.tilt)}. Common chart (x − 4.5, y, −2.5 − z).`
        : ""
      byId("inscription-detail").textContent = (piece?.detail ?? "") + monitorReadback
      byId("selection-controls").hidden = !selection
      byId("near").disabled = approach >= .65
      byId("far").disabled = !approach
      byId("distance").textContent = !selection ? "" : selection.target
        ? `Chart purchase ${coordinates(selection.target)} · Display eye distance ${distance?.toFixed(2)} extents`
        : "Portrait purchase · screen-space Regarding"
      byId("here").hidden = selection?.id !== "here" || !visible
      const status = byId("locality-status")
      const reading = selection ? `${byId("confirmation").textContent}. ${piece.title}. ${piece.detail}` : ""
      if (status.textContent !== reading) status.textContent = reading
      const choices = byId("choices")
      const ids = overlaps.map(hit => hit.id).join(" ")
      if (choices.dataset.choices !== ids) {
        choices.dataset.choices = ids
        choices.replaceChildren(...overlaps.map(hit => new Option(hit.title, hit.id)))
      }
      if (selection && choices.value !== selection.id) choices.value = selection.id
      byId("overlap").hidden = overlaps.length < 2
    }

    const open = () => {
      state.open = true
      Object.assign(state, bearings.ninth)
      host.dataset.opening = "open"
      byId("pull").hidden = true
      byId("open").hidden = false
      inspector.hidden = false
      cob.hidden = false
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

    function readBearing() {
      const {bearing, tilt, yaw} = state
      const tour = [yaw && "AROUND ABOUT", tilt > 0 && "UP OVER", tilt < 0 && "DOWN UNDER"].filter(Boolean)
      const inscription = bearing === "ninth"
        ? "FROM NINTH · +45° display bearing"
        : bearing === "seated" ? "FROM ORDINARY SEATED REGARDING"
        : tour.join(" · ") || "LEVEL REGARDING"
      const status = byId("bearing-readback")
      if (status.textContent !== inscription) status.textContent = inscription
      byId("bearing").setAttribute("aria-pressed", String(bearing === "seated"))
      byId("ninth").setAttribute("aria-pressed", String(bearing === "ninth"))
      render()
    }
    const regard = (yaw, tilt) => {
      overlaps = []
      state.bearing = "touring"
      state.hover = null
      state.yaw = snap(Math.atan2(Math.sin(yaw), Math.cos(yaw)))
      state.tilt = snap(Math.max(-tiltLimit, Math.min(tiltLimit, tilt)))
      readBearing()
    }
    for (const [id, bearing] of [["bearing", "seated"], ["ninth", "ninth"]]) {
      byId(id).addEventListener("click", () => {
        overlaps = []
        Object.assign(state, bearings[bearing], {bearing, hover: null, approach: 0})
        readBearing()
      })
    }
    byId("left").addEventListener("click", () => regard(state.yaw - turn, state.tilt))
    byId("right").addEventListener("click", () => regard(state.yaw + turn, state.tilt))
    byId("compare").addEventListener("click", () => {
      state.comparison = !state.comparison
      state.hover = null
      overlaps = []
      byId("compare").setAttribute("aria-pressed", String(state.comparison))
      render()
    })
    const select = (piece, choices = []) => {
      state.selection = piece ?? null
      state.hover = null
      state.approach = 0
      overlaps = choices
      render()
    }
    const approach = amount => {
      if (!state.selection) return
      const next = Math.max(0, Math.min(.65, state.approach + amount))
      if (next === state.approach) return
      overlaps = []
      state.approach = next
      render()
    }
    byId("choices").addEventListener("change", event =>
      select(overlaps.find(hit => hit.id === event.target.value), overlaps))
    byId("release").addEventListener("click", () => {
      select(null)
      stage.focus({preventScroll: true})
    })
    byId("near").addEventListener("click", () => approach(.12))
    byId("far").addEventListener("click", () => approach(-.12))
    for (const [id, step] of [["text-smaller", -.125], ["text-larger", .125]]) {
      byId(id).addEventListener("click", () => {
        textSize = Math.min(1.6875, Math.max(1.0625, textSize + step))
        inspector.style.setProperty("--reading-size", `${textSize}rem`)
      })
    }
    stage.addEventListener("wheel", event => {
      if (!state.selection) return
      event.preventDefault()
      const pixels = event.deltaY * ([1, 16, stage.clientHeight][event.deltaMode] ?? 1)
      approach(-pixels * .001)
    }, {passive: false})
    host.addEventListener("keydown", event => {
      if (!state.open) return
      if (event.key === "Escape" && (state.selection || state.hover)) {
        event.preventDefault()
        select(null)
        stage.focus({preventScroll: true})
      }
      if (event.target !== stage) return
      if (Object.hasOwn(arrowTurns, event.key)) {
        event.preventDefault()
        const [yaw, tilt] = arrowTurns[event.key]
        regard(state.yaw + yaw, state.tilt + tilt)
      } else if (event.key === "Enter") {
        event.preventDefault()
        const material = [...new Map(visibleLocalities().map(piece => [piece.id, piece])).values()]
        const index = material.findIndex(piece => piece.id === state.selection?.id)
        const piece = material[(index + 1) % material.length]
        if (piece) select({...piece, target: piece.focus})
      } else if (event.key === "+" || event.key === "-" || event.key === "=") {
        if (!state.selection) return
        event.preventDefault()
        approach(event.key === "-" ? -.12 : .12)
      }
    })
    const pick = event => {
      const {left, top} = stage.getBoundingClientRect()
      return localitiesAt(visibleLocalities(),
        [event.clientX - left - stage.clientLeft, event.clientY - top - stage.clientTop])
    }
    stage.addEventListener("pointermove", event => {
      if (!state.open || state.selection || grab || event.pointerType === "touch") return
      const [next] = pick(event)
      if (state.hover?.id === next?.id) return
      state.hover = next ?? null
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
      const hits = pick(event)
      select(hits[0], hits)
      stage.focus({preventScroll: true})
    }
    window.addEventListener("pointerup", releaseStage, pointerOptions)
    window.addEventListener("pointercancel", releaseStage, pointerOptions)

    byId("here").addEventListener("click", () => {
      state.folded = !state.folded
      const target = state.selection?.target
      if (target && state.selection.id === "here") {
        const [x, y, z] = target
        const angle = state.folded ? Math.PI / 5 : -Math.PI / 5
        state.selection.target = [x, y * Math.cos(angle) - z * Math.sin(angle),
          y * Math.sin(angle) + z * Math.cos(angle)]
      }
      byId("here").setAttribute("aria-pressed", String(state.folded))
      byId("here").textContent = state.folded ? "DOWN TOWARD HERE · Return ↑" : "Regard the Groundward fold ↓"
      render()
    })

    this.resize = new ResizeObserver(render)
    this.resize.observe(stage)
    render()
  },

  destroyed() {
    this.resize?.disconnect()
    this.pointerEvents?.abort()
  }
}
