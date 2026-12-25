const sub = (a, b) => a.map((value, i) => value - b[i])
const dot = (a, b) => a.reduce((sum, value, i) => sum + value * b[i], 0)
const fix = value => value.toFixed(6)
const triplet = point => point.map(fix).join(", ")
const margin = 3
const inPlane = ([x,,z]) => [x, 0, z]

export function signedPoint(point, frame, chart) {
  if (chart === "A") return {point, residual: 0}
  const offset = sub(point, frame.native)
  const image = frame.table.map((value, i) =>
    value + frame.basis.reduce((sum, axis, j) => sum + axis[i] * offset[j], 0))
  const inverse = frame.basis.map((axis, i) => frame.native[i] + dot(axis, sub(image, frame.table)))
  return {point: image, residual: Math.hypot(...sub(inverse, point))}
}

function planPoint(canvas, event, plan) {
  const bounds = canvas.getBoundingClientRect()
  const half = canvas.width / 2
  const normalize = (position, size) => (canvas.width * position / size - half) / (half - margin)
  const u = normalize(event.clientX - bounds.left, bounds.width)
  const v = normalize(event.clientY - bounds.top, bounds.height)
  if (Math.hypot(u, v) > 1) return null
  const [x,y,z] = plan.center
  return [x + u * plan.pad, y, z - v * plan.pad]
}

export class RoundaboutTracking {
  constructor(app, panel, chart) {
    this.source = JSON.parse(panel.dataset.tracking)
    this.canvas = panel.querySelector("[data-tracking-pad]")
    this.out = panel.querySelector("[data-tracking-readout]")
    this.chart = chart
    this.reference = this.source.center
    this.cursor = this.reference
    const canvas = this.canvas
    app.listen(canvas, "pointerdown", event => {
      if (!event.isPrimary || event.button !== 0 || !this.move(planPoint(canvas, event, this.source))) return
      this.pointer = event.pointerId
      canvas.setPointerCapture(event.pointerId)
    })
    app.listen(canvas, "pointermove", event => {
      if (event.pointerId === this.pointer && !this.move(planPoint(canvas, event, this.source))) this.cancel()
    })
    app.listen(canvas, "pointerup", event => {
      if (event.pointerId !== this.pointer) return
      if (!this.move(planPoint(canvas, event, this.source))) this.cancel()
      this.pointer = null
    })
    for (const kind of ["pointercancel", "lostpointercapture"])
      app.listen(canvas, kind, event => {
        if (event.pointerId === this.pointer) this.cancel()
      })
    app.listen(canvas, "blur", () => this.cancel())
    app.listen(canvas, "keydown", event => {
      const direction = {ArrowLeft: [-1,0], ArrowRight: [1,0], ArrowUp: [0,1], ArrowDown: [0,-1]}[event.key]
      if (event.key === "Escape") {
        event.preventDefault()
        event.stopPropagation()
        this.returnToCenter()
      } else if (direction) {
        event.preventDefault()
        const [x,y,z] = this.cursor
        const step = this.source.pad / (event.shiftKey ? 100 : 20)
        this.move([x + direction[0] * step, y, z + direction[1] * step])
      }
    })
    for (const button of panel.querySelectorAll("[data-tracking-purchase]")) {
      app.listen(button, "click", () => {
        this.cancel()
        const [x,,z] = this.source.purchasing[Number(button.dataset.trackingPurchase)]
        this.reference = [x, this.source.center[1], z]
        this.move(this.reference)
      })
    }
    app.listen(panel.querySelector("[data-tracking-return]"), "click", () => this.returnToCenter())
  }

  cancel() {
    if (this.pointer === null || this.pointer === undefined) return
    const id = this.pointer
    this.pointer = null
    if (this.canvas.hasPointerCapture(id)) this.canvas.releasePointerCapture(id)
    this.move(this.reference)
  }

  returnToCenter() {
    this.cancel()
    this.reference = this.source.center
    this.move(this.reference)
  }

  move(point) {
    if (!point || Math.hypot(...inPlane(sub(point, this.source.center))) > this.source.pad + 1e-10) return false
    this.cursor = point
    this.draw()
    return true
  }

  draw() {
    const {center, courses, rim, radius, pad, across, forward, purchasing, chart} = this.source
    const side = this.chart.value
    const cursor = signedPoint(this.cursor, chart, side)
    const offset = inPlane(sub(this.cursor, center))
    const transverse = dot(offset, across)
    const reference = inPlane(sub(this.reference, center))
    const referenceSide = dot(reference, across)
    const crossing = referenceSide * transverse < -1e-10
    const along = dot(offset, inPlane(forward)) / Math.hypot(...inPlane(forward))
    const forwardScale = Math.hypot(...inPlane(forward))
    const bottom = dot(inPlane(sub(purchasing[0], center)), inPlane(forward)) / forwardScale
    const referenceAlong = dot(reference, inPlane(forward)) / forwardScale
    const equatorCoordinate = crossing ?
      referenceAlong + (along - referenceAlong) * referenceSide / (referenceSide - transverse) : null
    const comparison = equatorCoordinate === null ? "" :
      " · reference vector crosses equator at " + fix(equatorCoordinate) +
        " · offset from bottom of Outer U " + fix(equatorCoordinate - bottom)
    this.out.textContent = [
      side + " · " + triplet(cursor.point) + " · inverse " + cursor.residual.toExponential(2),
      "Reference " + triplet(signedPoint(this.reference, chart, side).point),
      "Plan across " + fix(transverse) + " · along " + fix(along) +
        comparison,
      "Table radius " + fix(radius) + " · comparison reach " + fix(pad)
    ].join("\n")
    const g = this.canvas.getContext("2d")
    const half = this.canvas.width / 2
    const scale = (half - margin) / pad
    const xy = ([x,,z]) => [half + (x-center[0]) * scale, half - (z-center[2]) * scale]
    const line = (points, color) => {
      g.beginPath()
      for (const [i, point] of points.entries()) g[i ? "lineTo" : "moveTo"](...xy(point))
      g.strokeStyle = color
      g.stroke()
    }
    const mark = (point, color, r) => {
      g.beginPath()
      g.arc(...xy(point), r, 0, 2 * Math.PI)
      g.fillStyle = color
      g.fill()
    }
    g.clearRect(0, 0, 2 * half, 2 * half)
    g.lineWidth = 2
    line(rim, "#f5c77d")
    courses.forEach(({points}, i) => line(points, ["#85e4c6", "#8ecaed", "#dfb3ff"][i]))
    const reach = pad / Math.hypot(...inPlane(forward))
    g.setLineDash([3, 5])
    line([-reach, reach].map(k => center.map((value, i) => value + k * forward[i])), "#b6c9d5")
    g.setLineDash([])
    mark(center, "#f5c77d", 3)
    purchasing.forEach(point => mark(point, "#85e4c6", 4))
    mark(this.reference, "#a3aeb7", 6)
    mark(this.cursor, "#fff", 4)
  }
}
