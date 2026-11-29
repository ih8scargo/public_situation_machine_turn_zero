const turn = Math.PI / 12
const ninthTilt = Math.PI / 4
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
    half,
    six: [sixLow, sixHigh],
    seat,
    bunting: source.bunting.map(({letter, group, index, point: [, y]}) => ({
      letter,
      position: [((index - 1 + wordSpacing[group]) / 27 - .5) * 8.8, 7.2 + y * .10, -half - .09]
    }))
  }
}

function renderBox(ctx, width, height, model, state) {
  const {half, y, six, seat, bunting} = model
  const {open, yaw, bearing, folded, pull} = state
  const tilt = !open ? Math.PI / 11 : bearing === "seated" ? 0 : ninthTilt
  const a = Math.cos(yaw), b = Math.sin(yaw)
  const project = ([x, y, z]) => {
    const across = x * a - z * b
    const depth = x * b + z * a
    const vertical = (y - 4) * Math.cos(tilt) - depth * Math.sin(tilt)
    const viewDepth = (y - 4) * Math.sin(tilt) + depth * Math.cos(tilt)
    const size = Math.min(width / 15, height / 17) * (open ? 31 / (31 - viewDepth) : 1)
    return [width / 2 + across * size, height * (open ? .535 : .48) - vertical * size]
  }
  const line = drawing(ctx)
  const draw = (points, stroke, fill) => line(points.map(project), stroke, fill)
  const cage = (points, stroke) => {
    for (const [i, j] of segments) draw([points[i], points[j]], stroke)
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

  const behind = Math.cos(yaw) > .12
  const groundVisible = bearing !== "seated" && behind
  if (groundVisible) {
    draw([[-half, 0, 0], [half, 0, 0], [half, 0, half], [-half, 0, half]], "#836f56", "#705f3e44")
  }

  const toward = [[-2, 2.7, -half], [2, 2.7, -half], [2, 6.7, -half], [-2, 6.7, -half]]
  draw(toward, "#9fcfc6", "#578b833c")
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
  draw([near[0], near[1], near[2], near[3]], "#a7d9cd", "#71c1b914")

  const hingeAngle = folded ? Math.PI / 5 : 0
  const floor = z => [-z * Math.sin(hingeAngle), z * Math.cos(hingeAngle)]
  if (groundVisible) {
    const [lift, reach] = floor(half)
    draw([[-2, 0, 0], [2, 0, 0], [2, lift, reach], [-2, lift, reach]], "#ffce8b", "#c195585b")
    const [sx, sy, sz] = seat
    const back = [[sx - .52, sy - 1, sz], [sx + .52, sy - 1, sz], [sx + .52, sy, sz], [sx - .52, sy, sz]]
    draw(back, "#e1cbaf", "#4f6e67")
    draw([[sx, sy, sz], [sx, sy + 1.16, sz + 1.16]], "#f1bc75")
  }

  if (Math.cos(yaw) > .62) {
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
    here: groundVisible ? project([1.35, ...floor(half * .73)]) : null,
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
    const state = {open: false, yaw: .23, bearing: "ninth", folded: false, pull: 0}
    let gesture
    let grab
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
        stage.dataset.floor = anchors.here ? "visible" : "outside-bearing"
        byId("puff-note").style.setProperty("--puff-top", `${byId("puff").style.top}`)
      }
    }

    const open = () => {
      state.open = true
      // +Y and the rear side of the signed monitor division contribute equally.
      state.yaw = 0
      host.dataset.opening = "open"
      byId("pull").hidden = true
      byId("open").hidden = false
      stage.setAttribute("aria-label", "Regarding the Theatre through NINTH")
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

    const readings = {
      ninth: "NINTH · 45° UP OVER from behind the Seat · FOUR THIS SIDE / FOUR OVER ACROSS",
      seated: "Seated · OVER ACROSS through the Flat plane",
      touring: "AROUND ABOUT · the same extent through a changed bearing"
    }
    function readBearing() {
      byId("bearing-readback").textContent = readings[state.bearing]
      byId("bearing").setAttribute("aria-pressed", String(state.bearing === "seated"))
      byId("bearing").textContent = state.bearing === "ninth" ? "Seated Regarding" : "Return to NINTH"
      render()
    }
    const rotate = yaw => {
      const changed = state.bearing !== "touring"
      state.bearing = "touring"
      state.yaw = yaw % (2 * Math.PI)
      if (changed) readBearing()
      else render()
    }
    byId("bearing").addEventListener("click", () => {
      state.bearing = state.bearing === "ninth" ? "seated" : "ninth"
      state.yaw = 0
      readBearing()
    })
    byId("left").addEventListener("click", () => rotate(state.yaw - turn))
    byId("right").addEventListener("click", () => rotate(state.yaw + turn))
    stage.addEventListener("keydown", event => {
      if (!state.open || event.target !== stage || !["ArrowLeft", "ArrowRight"].includes(event.key)) return
      event.preventDefault()
      rotate(state.yaw + (event.key === "ArrowRight" ? turn : -turn))
    })
    stage.addEventListener("pointerdown", event => {
      if (!state.open || !event.isPrimary || event.button !== 0 || event.target.closest("button, a")) return
      grab = {id: event.pointerId, start: event.clientX, yaw: state.yaw}
      stage.setPointerCapture(event.pointerId)
    })
    window.addEventListener("pointermove", event => {
      if (grab?.id !== event.pointerId || Math.abs(event.clientX - grab.start) < 4) return
      rotate(grab.yaw + (event.clientX - grab.start) * 2 * Math.PI / stage.clientWidth)
    }, pointerOptions)
    const releaseStage = event => {
      if (grab?.id === event.pointerId) grab = null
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
