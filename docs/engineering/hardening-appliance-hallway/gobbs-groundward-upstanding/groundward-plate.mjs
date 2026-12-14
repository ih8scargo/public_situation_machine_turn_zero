import {readFile, writeFile} from "node:fs/promises"
import {groundwardPlot} from "../../../../assets/js/at-rest-groundward-plate.js"

const data = new URL("./plate.json", import.meta.url)
const plates = JSON.parse(await readFile(data, "utf8"))
const escape = value => String(value).replaceAll("&", "&amp;").replaceAll("<", "&lt;").replaceAll('"', "&quot;")
const tuple = values => `(${values.map(value => Number(value.toFixed(5))).join(", ")})`
const panel = ({chart, paths, points, circle, receiving}, x) => {
  const {xy, scale} = groundwardPlot({chart, paths, points, circle, receiving})
  const [cx, cy] = xy(circle.center)
  const radius = scale * circle.radius
  const wedges = Array.from({length: circle.segments}, (_, index) => {
    const angle = index * 2 * Math.PI / circle.segments
    const point = factor => `${cx + Math.cos(angle) * radius * factor},${cy + Math.sin(angle) * radius * factor}`
    return `<polyline points="${point(.94)} ${point(1.06)}" stroke="#377c79" fill="none"/>`
  }).join("")
  const overlays = paths.map(({points, id, office, source}) => {
    const color = id === "light" ? "#9c421f" : id === "eye" ? "#206784" : "#82622e"
    return `<polyline points="${points.map(xy).map(point => point.join(",")).join(" ")}" stroke="${color}" fill="none" marker-end="url(#arrow)"><title>${escape(office)} · ${escape(source)}</title></polyline>`
  }).join("")
  const landmarks = points.map(({point, id, office, source}, index) => {
    const [x, y] = xy(point)
    const textY = y + (index % 2 ? 13 : -7)
    return `<g><title>${escape(office)} · ${escape(source)} · ${tuple(point)}</title><circle cx="${x}" cy="${y}" r="3.6" fill="#286963"/><text x="${x + 5}" y="${textY}" font-size="11">${escape(id)}</text></g>`
  }).join("")
  return `<g transform="translate(${x} 124)">
  <rect width="560" height="390" rx="8" fill="#fffefa" stroke="#d0d7d0"/>
  <text x="20" y="27" font-size="18" font-weight="650">${chart === "A" ? "World A · X/Z plan" : "View B · X/Y reciprocal plan"}</text>
  <circle cx="${cx}" cy="${cy}" r="${radius}" fill="none" stroke="#377c79" stroke-dasharray="6 5"/>
  ${wedges}
  <polygon points="${receiving.corners.map(xy).map(value => value.join(",")).join(" ")}" fill="#b9cfe64a" stroke="#386d8a"><title>${escape(receiving.source)}</title></polygon>
  ${overlays}${landmarks}
  <text x="20" y="368" fill="#405a53" font-size="12">/01 receiving center ${tuple(receiving.point)} · circle ${tuple(circle.center)} · r ${circle.radius}</text>
  </g>`
}
const a = plates[0]
const sourceRows = [
  ["Groundward", "Foot Restinging → Seat. Sacral PITTONING → Groundward ZERO is the registered comparison."],
  ["Terrestrial Computering", "REAL REAL holds the authorized File. REAL PRETEND supplies the lateral Filing source. PRETEND PRETEND furnishes the receiving cabinet."],
  ["COB and Doll", "COB continues the PINNING and Regarding. The Doll has a separate source housing and the leading and trailing Toe office."],
  ["Signed Regarding", "Blue marks the Eye, red the independent Light. The fixed Table Camera and structural FIVE retain their own addresses."],
  ["Material succession", "XT to XT / XT toward YT / continuing YT / reciprocal YT toward XT · named Calibrationing 0 → 1 → 4 → 5."],
  ["Custody", "The File has no surveyed World point. Mounted Floor, occupied support, Valve–Collar–Horn and finite Glass continuation retain held questions."]
]
const svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 870" width="1200" height="870" role="img" aria-labelledby="title description">
<title id="title">Groundward UPSTANDING conjoint plate</title>
<desc id="description">Two signed plans of the same native source points, directed arrows, circle and receiving face. Each arrow has a source address. Legal and physical connections remain separately qualified.</desc>
<defs><marker id="arrow" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="6" markerHeight="6" orient="auto"><path d="M0 0L10 5L0 10Z" fill="#866532"/></marker></defs>
<rect width="1200" height="870" fill="#f4f5ef"/>
<g font-family="system-ui,sans-serif" fill="#183330">
<text x="30" y="54" font-size="30" font-weight="700">Groundward UPSTANDING · conjoint native plan</text>
<text x="32" y="81" font-size="15" fill="#456359">Glorious Thirty-Third · same registered localities · FROM DOWN UNDER → continuing Regarding</text>
${panels()}
${sourceRows.map(([label,text], i) => `<text x="30" y="${553 + i * 44}" font-size="15" font-weight="650">${escape(label)}</text><text x="228" y="${553 + i * 44}" font-size="13" fill="#36574f">${escape(text)}</text>`).join("")}
<a href="${a.filed_plan}"><text x="30" y="833" font-size="13" fill="#206784">Open Bill’s filed RE-STEPPING plan and Camera Relationings</text></a>
<text x="675" y="833" font-size="12" fill="#456359">Source inventory, native coordinates and receiving frames are in plate.json.</text>
</g></svg>
`
function panels() { return panel(plates[0], 30) + panel(plates[1], 610) }
await writeFile(new URL("./groundward.svg", import.meta.url), svg)
