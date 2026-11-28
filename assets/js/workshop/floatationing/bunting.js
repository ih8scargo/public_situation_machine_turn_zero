export function drawBunting(canvas, world, indices = []) {
  const ctx = canvas.getContext("2d")
  const letters = world.bunting.curvature.letters
  const nested = letters.map(letter => letter.samples.map(sample => sample.point))
  const points = nested.flat()
  const chart = ([x, y, z]) => [x - z * .65, -y - z * .32]
  const coords = points.map(chart)
  const x0 = Math.min(...coords.map(p => p[0]))
  const x1 = Math.max(...coords.map(p => p[0]))
  const y0 = Math.min(...coords.map(p => p[1]))
  const y1 = Math.max(...coords.map(p => p[1]))
  const factor = Math.min((canvas.width - 48) / (x1 - x0), (canvas.height - 38) / (y1 - y0))
  const at = p => {
    const [x, y] = chart(p)
    return [24 + (x - x0) * factor, 19 + (y - y0) * factor]
  }
  ctx.clearRect(0, 0, canvas.width, canvas.height)
  ctx.lineWidth = 2
  nested.forEach((path, i) => {
    ctx.beginPath()
    ctx.moveTo(...at(path[0]))
    path.slice(1).forEach(p => ctx.lineTo(...at(p)))
    ctx.strokeStyle = indices.includes(i + 1) ? "#f1bd78" : "#91b0ae"
    ctx.stroke()
  })
  ctx.font = "11px system-ui"
  ctx.fillStyle = "#ebc38e"
  for (const i of new Set([13, 18, 19, ...indices])) {
    const p = at(nested[i - 1][4])
    ctx.beginPath()
    ctx.arc(...p, 3, 0, Math.PI * 2)
    ctx.fill()
    ctx.fillText(letters[i - 1].letter + i, p[0] + 4, p[1] + (i === 19 ? 14 : -5))
  }
}
