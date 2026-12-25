// The same public, source-addressed drawing serves the view and the silent clip.
export const contactTimeline = {fps: 24, frames: 144, contacts: [36, 108]}

const text = (ctx, value, x, y) => ctx.fillText(value, x, y)
const coord = point => point.map(n => n.toFixed(2)).join(", ")

export function drawContacts(canvas, packet, {chart = "A", frame = null, selected = null} = {}) {
  const ctx = canvas.getContext("2d")
  if (!ctx) return false
  const ratio = canvas.width / 1200
  ctx.setTransform(ratio, 0, 0, ratio, 0, 0)
  ctx.fillStyle = "#101c25"
  ctx.fillRect(0, 0, 1200, 675)
  ctx.fillStyle = "#f1f3e9"
  ctx.font = "bold 39px system-ui"
  text(ctx, "Two pivot contacts", 44, 63)
  ctx.font = "19px system-ui"
  text(ctx, "Detached PRETEND approaches · signed chart " + chart + " · shared section scale", 46, 98)
  const {trials, point, table_bore_margin: margin} = packet.throughing
  const pivot = packet.table.pivot, table = packet.table.stock
  if (trials.some(trial => !trial.face)) return false
  for (const [index, trial] of trials.entries()) {
    const row = trial.charts[chart]
    const active = selected === trial.id || (frame !== null && Math.floor(frame / 72) === index)
    const progress = frame === null ? 1 : Math.min(1, Math.max(0, (frame - 72 * index) / 36))
    const x = 44 + index * 570
    const px = native => x + 80 + (native - 5.5) * 500
    const py = native => 398 - (native - 2.80) * 500
    const center = packet.table.structural[0]
    const drawStock = (stock, fill) => {
      const [bottom, top] = stock.height
      ctx.fillStyle = fill
      for (const [left, right] of [
        [center - stock.outer_radius, center - stock.inner_radius],
        [center + stock.inner_radius, center + stock.outer_radius]
      ]) ctx.fillRect(px(left), py(top), (right - left) * 500, (top - bottom) * 500)
    }
    ctx.lineWidth = active ? 3 : 1
    ctx.strokeStyle = active ? "#ffd48d" : "#3d5764"
    ctx.strokeRect(x, 123, 542, 448)
    ctx.fillStyle = "#efeadc"
    ctx.font = "bold 23px system-ui"
    text(ctx, index ? "Upper · XXV reciprocal" : "Lower · XXVI forward", x + 19, 158)
    ctx.font = "16px system-ui"
    text(ctx, "Y " + pivot.height[0].toFixed(2) + " to " + pivot.height[1].toFixed(2) + " · pivot", x + 19, 187)
    ctx.save()
    ctx.beginPath()
    ctx.rect(x + 1, 210, 540, 199)
    ctx.clip()
    drawStock(table, "#a46a4a")
    drawStock(pivot, "#548e86")
    const [start, end] = trial.charts.A.forward
    const y = py(start[1] + progress * (end[1] - start[1]))
    const anchor = px(start[0])
    ctx.strokeStyle = "#ffe0a8"
    ctx.lineWidth = 2
    ctx.beginPath()
    ctx.moveTo(anchor, py(start[1]))
    ctx.lineTo(anchor, y)
    ctx.stroke()
    ctx.fillStyle = "#ffe0a8"
    ctx.beginPath()
    ctx.arc(anchor, y, 6, 0, 2 * Math.PI)
    ctx.fill()
    if (Math.abs(y - py(start[1])) > 12) {
      const sign = Math.sign(y - py(start[1]))
      ctx.beginPath()
      ctx.moveTo(anchor - 6, y - 13 * sign)
      ctx.lineTo(anchor, y)
      ctx.lineTo(anchor + 6, y - 13 * sign)
      ctx.stroke()
    }
    ctx.restore()
    ctx.fillStyle = "#f0eee1"
    ctx.font = "17px monospace"
    text(ctx, "Origin   (" + coord(row.forward[0]) + ")", x + 20, 432)
    text(ctx, "Contact  (" + coord(row.forward[1]) + ")", x + 20, 458)
    text(ctx, trial.face + "  ·  " + trial.extent.toFixed(3) + " EX-TENT", x + 20, 484)
    text(ctx, "Direction (" + coord(trial.direction[chart]) + ")", x + 20, 510)
    ctx.font = "14px monospace"
    text(ctx, trial.source, x + 20, 541)
  }
  ctx.fillStyle = "#a5c5ca"
  ctx.font = "17px system-ui"
  text(ctx, "Brown · Table stock     Teal · pivot stock     Amber · detached approach / stop", 45, 601)
  text(ctx, "Separate interior point (" + coord(point.charts[chart]) + ") · isolated Table margin " +
    margin.toFixed(6) + " · receiving face PRETEND / HELD", 45, 633)
  if (frame !== null) {
    const time = (frame / contactTimeline.fps).toFixed(3)
    text(ctx, "Frame " + frame + "  ·  " + time + " s", 987, 63)
  }
  return true
}
