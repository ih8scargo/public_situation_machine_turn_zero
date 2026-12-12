import {readFile} from "node:fs/promises"

const data = JSON.parse(await readFile(new URL("./native.json", import.meta.url)))
const cut = data.transverse.cut_at_a_x3_b_x6
const colors = {here: "#27726f", stage: "#aa4d2d", monitor: "#757d79",
  seated_upper: "#294d76", seated_lower: "#294d76"}
const titles = {here: "HERE", stage: "Stage", monitor: "Monitor", seated_upper: "Seated upper", seated_lower: "Seated lower"}
const number = n => Number(n.toFixed(3))

function section(chart, x) {
  const point = ([, y, z]) => chart === "a" ? [x + 230 + 33 * z, 285 - 33 * y] : [x + 64 + 33 * y, 254 - 33 * z]
  const line = ([a, b]) => "M" + a.map(number).join(",") + " L" + b.map(number).join(",")
  const marker = (vector, color) => {
    const [px, py] = point(vector)
    return '<circle cx="' + number(px) + '" cy="' + number(py) + '" r="3.8" fill="#fffaf3" stroke="' + color + '" stroke-width="1.5"/>'
  }
  const start = chart === "a" ? "A · X = 3" : "B · X = 6"
  const axes = chart === "a" ? "+Z right · +Y up" : "+Y right · +Z up"
  const labels = Object.entries(cut).map(([name, ends]) => {
    const [first, last] = ends.map(end => end[chart])
    const [px, py] = point(last)
    const colour = colors[name]
    const dy = name === "monitor" ? (chart === "a" ? -7 : 16) : name === "here" ? -10 : 4
    const seated = name.startsWith("seated_")
    const dx = name === "here" ? -4 : seated ? -9 : 9
    return '<path d="' + line([point(first), point(last)]) + '" stroke="' + colour + '" stroke-width="3"'
      + (name === "monitor" ? ' stroke-dasharray="6 4"' : "") + '/>'
      + '<text x="' + number(px + dx) + '" y="' + number(py + dy) + '" fill="' + colour + '"'
      + (seated ? ' text-anchor="end"' : "") + '>' + titles[name] + '</text>'
  }).join("\n")
  const seated = cut.seated_upper[0][chart]
  const shared = cut.stage[0][chart]
  const eye = data.rays.seated.eye[chart].origin
  const light = data.rays.seated.light[chart].origin
  const [rx, ry] = point(shared)
  const [sx, sy] = point(seated)
  const [ex, ey] = point(eye)
  const [lx, ly] = point(light)
  return '<text x="' + (x + 35) + '" y="80" font-size="16" font-weight="600">' + start + '</text>'
    + '<text x="' + (x + 35) + '" y="101">' + axes + '</text>\n'
    + labels + "\n" + marker(shared, "#342c25") + marker(seated, "#342c25")
    + marker(eye, "#a77932") + marker(light, "#a77932")
    + '<text x="' + number(rx + 12) + '" y="' + number(ry + (chart === "a" ? 12 : -8)) + '">Shared SEAM</text>'
    + '<text x="' + number(sx + 8) + '" y="' + number(sy + 6) + '">Seated edge</text>'
    + '<text x="' + number(ex - 32) + '" y="' + number(ey - 9) + '" fill="#7b551f">Eye</text>'
    + '<text x="' + number(lx - 9) + '" y="' + number(ly + 4) + '" text-anchor="end" fill="#7b551f">Light</text>'
}

console.log('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 876 465" role="img" aria-labelledby="title description">'
  + '<title id="title">Addressed transverse section in A and its reciprocal B</title>'
  + '<desc id="description">The section cuts the centres of existing source faces. HERE and Stage share the reliable SEAM and the upper and lower references retain a distinct seated edge. Eye and Light retain their originating positions.</desc>'
  + '<rect width="876" height="465" fill="#fffaf3"/>'
  + '<path d="M438 72V410" stroke="#cbbfb3"/>'
  + '<g font-family="system-ui,sans-serif" font-size="12" fill="#342c25">'
  + '<text x="35" y="43" font-size="22" font-weight="600">Actual source faces through the transverse middle</text>'
  + section("a", 0) + section("b", 438)
  + '<text x="35" y="441">HERE → Stage +135° about +X · Upper and lower oppose by 180° · Eye and Light shown at their origins</text>'
  + '</g></svg>')
