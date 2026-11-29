import measurements from "../../../../docs/architecture/inspectioning/machine-atlas/third/measurements.json" with {type: "json"}

const roomings = measurements.reinspection.roomings
const turnStep = Math.PI / 12
const fullTurn = 2 * Math.PI

// This drawing borrows the Atlas bearings. Its dimensions and fold angles are for
// presentation inspection, independent of the retained World and its fit claims.
function cubical(rooming, selected) {
  const [outX, , outZ] = rooming.u
  const point = (side, height, radius) => [
    radius * outX + side * outZ, height, radius * outZ - side * outX
  ]
  const front = 4.05
  const rear = 2.89
  const height = 1.16
  const half = height / 2
  const angle = selected ? Math.PI / 2.5 : Math.PI / 7
  const foot = (side, radius) => point(side, 0, radius)
  const top = (side, radius) => point(side, height, radius)
  const flap = side => point(side, height * Math.cos(angle), front + height * Math.sin(angle))

  return {
    faces: [
      ["floor", [foot(-half, rear), foot(half, rear), foot(half, front), foot(-half, front)]],
      ["back", [foot(-half, rear), foot(half, rear), top(half, rear), top(-half, rear)]],
      ["wall", [foot(-half, rear), foot(-half, front), top(-half, front), top(-half, rear)]],
      ["wall", [foot(half, rear), foot(half, front), top(half, front), top(half, rear)]],
      ["fold", [foot(-half, front), foot(half, front), flap(half), flap(-half)]]
    ],
    hinge: [foot(-half, front), foot(half, front)],
    purchase: point(0, height * .77, front + height * Math.sin(angle) * .65)
  }
}

function drawStage(context, buttons, width, height, yaw, selected) {
  const scale = Math.min((width - 22) / 11.1, (height - 100) / 6.8)
  const cosine = Math.cos(yaw)
  const sine = Math.sin(yaw)
  const project = ([x, y, z]) => {
    const across = x * cosine + z * sine
    const depth = z * cosine - x * sine
    return [width / 2 + across * scale, height * .51 + (depth * .53 - y * .85) * scale, depth]
  }
  const depth = points => points.reduce((total, point) => total + point[2], 0) / points.length
  const path = (points, close = false) => {
    context.beginPath()
    points.forEach(([x, y], index) => index ? context.lineTo(x, y) : context.moveTo(x, y))
    if (close) context.closePath()
  }
  const polygon = (points, fill, stroke) => {
    path(points, true)
    if (fill) {
      context.fillStyle = fill
      context.fill()
    }
    if (stroke) {
      context.strokeStyle = stroke
      context.stroke()
    }
  }
  const ring = (radius, elevation = 0) => Array.from({length: 96}, (_, i) => {
    const angle = i * fullTurn / 96
    return project([radius * Math.cos(angle), elevation, radius * Math.sin(angle)])
  })

  context.clearRect(0, 0, width, height)
  context.lineWidth = 1
  polygon(ring(4.85, -.32), "#0b1719", "#324745")
  polygon(ring(4.85), "#192e2e", "#637470")
  polygon(ring(4.63), null, "#3a5350")
  polygon(ring(2.51), "#102123", "#638077")
  polygon(ring(2.37), null, "#355553")
  polygon(ring(1.23), null, "#355553")
  for (const {u: [x, , z]} of roomings) {
    path([project([x * 1.23, 0, z * 1.23]), project([x * 2.51, 0, z * 2.51])])
    context.strokeStyle = "#365450"
    context.stroke()
  }

  const stage = roomings.map((rooming, index) => {
    const active = index === selected
    const geometry = cubical(rooming, active)
    const points = project(geometry.purchase)
    const button = buttons[index]
    button.style.left = `${points[0]}px`
    button.dataset.readingSide = points[0] > width / 2 ? "left" : "right"
    button.style.top = `${points[1]}px`
    button.setAttribute("aria-pressed", String(active))
    return {...geometry, button, active, index, depth: points[2]}
  }).sort((a, b) => a.depth - b.depth)

  const stock = {floor: "#274746", back: "#294745", wall: "#3c6560d9", fold: "#987548"}
  const litStock = {floor: "#54716a", back: "#395c55", wall: "#689087ef", fold: "#d1a25d"}
  const surfaces = []
  for (const [index, piece] of stage.entries()) {
    piece.button.style.zIndex = index + 1
    const faces = piece.faces.map(([kind, face]) => [kind, face.map(project)])
    faces.sort((a, b) => depth(a[1]) - depth(b[1]))
    for (const [kind, face] of faces) {
      const palette = piece.active ? litStock : stock
      polygon(face, palette[kind], piece.active ? "#ffe0a2" : "#92aaa295")
      surfaces.push({face, index: piece.index})
    }
    path(piece.hinge.map(project))
    context.strokeStyle = piece.active ? "#ffe4a9" : "#e0b983"
    context.stroke()
  }

  const [x, y] = project([0, 0, 0])
  const [, top] = project([0, 1.65, 0])
  context.strokeStyle = "#e2bb7d"
  context.beginPath()
  context.ellipse(x, y, 8, 3, 0, 0, fullTurn)
  context.moveTo(x, y)
  context.lineTo(x, top)
  context.stroke()
  context.fillStyle = "#e2bb7d"
  context.beginPath()
  context.arc(x, top, 2.6, 0, fullTurn)
  context.fill()

  return (x, y) => surfaces.findLast(({face}) => {
    path(face, true)
    const {a, d} = context.getTransform()
    return context.isPointInPath(x * a, y * d)
  })?.index
}

export const ApplianceShell = {
  mounted() {
    const shell = this.el
    const find = id => shell.querySelector("#" + id)
    const stage = find("situationing-stage")
    const canvas = find("appliance-stage-canvas")
    const context = canvas.getContext("2d")
    const buttons = [...shell.querySelectorAll("[data-wedging]")]
    const selection = find("appliance-wedging-reading")
    const effect = find("appliance-wedging-effect")
    const fold = find("appliance-apron-fold")
    const apronReading = find("appliance-apron-reading")
    let yaw = .17
    let selected = -1
    let grab = null
    let folded = false
    let pick
    this.pointerEvents = new AbortController()
    const pointerOptions = {signal: this.pointerEvents.signal}

    const render = () => {
      const {clientWidth: width, clientHeight: height} = stage
      if (!context || !width || !height) return
      const ratio = Math.min(window.devicePixelRatio || 1, 2)
      if (canvas.width !== Math.round(width * ratio) || canvas.height !== Math.round(height * ratio)) {
        canvas.width = Math.round(width * ratio)
        canvas.height = Math.round(height * ratio)
      }
      context.setTransform(ratio, 0, 0, ratio, 0, 0)
      pick = drawStage(context, buttons, width, height, yaw, selected)
      stage.dataset.yaw = String(yaw)
    }

    const rotate = radians => {
      yaw = (yaw + radians) % fullTurn
      render()
    }

    find("appliance-turn-left").addEventListener("click", () => rotate(-turnStep))
    find("appliance-turn-right").addEventListener("click", () => rotate(turnStep))
    stage.addEventListener("keydown", event => {
      if (event.target !== stage || !["ArrowLeft", "ArrowRight"].includes(event.key)) return
      event.preventDefault()
      rotate(event.key === "ArrowLeft" ? -turnStep : turnStep)
    })
    stage.addEventListener("pointerdown", event => {
      if (!event.isPrimary || event.button !== 0 || event.target.closest("button, a")) return
      grab = {id: event.pointerId, start: event.clientX, top: event.clientY, yaw, moved: false}
      stage.setPointerCapture(event.pointerId)
    })
    window.addEventListener("pointermove", event => {
      if (event.pointerId !== grab?.id) return
      const distance = event.clientX - grab.start
      if (!grab.moved && Math.abs(distance) < 5) return
      grab.moved = true
      yaw = (grab.yaw + distance * fullTurn / stage.clientWidth) % fullTurn
      render()
    }, pointerOptions)
    window.addEventListener("pointerup", event => {
      if (event.pointerId !== grab?.id) return
      const completed = grab
      grab = null
      if (completed.moved || Math.abs(event.clientY - completed.top) >= 5) return
      const bounds = stage.getBoundingClientRect()
      const index = pick?.(event.clientX - bounds.left, event.clientY - bounds.top)
      if (index !== undefined) select(index)
    }, pointerOptions)
    window.addEventListener("pointercancel", event => {
      if (event.pointerId === grab?.id) grab = null
    }, pointerOptions)

    function select(index) {
      selected = selected === index ? -1 : index
      selection.textContent = selected < 0
        ? "Eight Snail House CUBICALs · proposed"
        : `Selectioning TOWARD ${roomings[selected].id}`
      effect.textContent = selected < 0
        ? "Select a WEDGING in the stage to regard its fold."
        : "The selected fold opens for Regarding."
      render()
    }

    for (const [index, button] of buttons.entries()) {
      button.addEventListener("click", () => select(index))
    }

    fold.addEventListener("click", () => {
      folded = !folded
      shell.dataset.apron = folded ? "down" : "flat"
      fold.setAttribute("aria-pressed", String(folded))
      find("appliance-apron-action").textContent = folded ? "Return to Flat" : "Preview RE-STEP"
      find("appliance-apron-direction").textContent = folded ? "↑" : "↓"
      apronReading.hidden = !folded
    })

    this.stageSize = new ResizeObserver(render)
    this.stageSize.observe(stage)
    render()
  },

  destroyed() {
    this.stageSize?.disconnect()
    this.pointerEvents?.abort()
  }
}
