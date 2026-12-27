const round = (value) => Number(value.toFixed(9))
const format = (point) => `(${point.map(round).join(', ')})`
const recast = ([x, y, z], chart) => chart === 'B' ? [x + 3, z + 5.02, .4 - y] : [x, y, z]
const delta = (from, to) => to.map((value, index) => value - from[index])
const pair = (a, b, reverse) => reverse ? [b, a] : [a, b]

export function makePlate(data) {
  const {points, hip, trials, stations} = data.charts.A
  const axis = ([, y, z]) => [80 + 142 * (z + 3.4), 298 - 59 * y]
  const ring = ([x, , z]) => [838 + 85 * (x - 3), 211 - 64 * (z + 3)]
  const marker = ([x, y], label, dx, dy, css = 'ink') =>
    `<circle cx="${x}" cy="${y}" r="3.5" class="${css}"/><text x="${x + dx}" y="${y + dy}" class="small">${label}</text>`
  const line = ([x, y], [u, v], css = 'rule') =>
    `<line x1="${x}" y1="${y}" x2="${u}" y2="${v}" class="${css}"/>`
  const label = (x, y, words, css = 'small') => `<text x="${x}" y="${y}" class="${css}">${words}</text>`
  const panel = (x, y, w, h, name) => `<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="8" class="panel"/>${label(x + 20, y + 29, name, 'section')}`
  const dot = (value, words, dx, dy, css) => marker(axis(value), words, dx, dy, css)
  const chain = (items, css) => items.slice(1).map((item, i) => line(items[i], item, css)).join('')
  const pan = [axis(data.seat.rear), axis(data.seat.front)]
  const cap = data.cap.crown.map(axis)
  const projected = data.cap.capProjection.projection
  const u13 = data.charts.A.u13
  const hipsAfter = trials[0].out_reading.after
  const body = (row, y, i) => {
    const from = 58 + i * 155
    const [low, high] = i === 0 ? [-8, .4] : [0, 13]
    const x = (z) => from + 130 * (z - low) / (high - low)
    return line([x(row.here[0]), y], [x(row.here[1]), y], 'arrow') +
      line([x(row.there[0]), y + 21], [x(row.there[1]), y + 21], 'compare-arrow') +
      label(from, y + 45, i === 0 ? 'Overlap 3.6 · union 8.4' : i === 1 ? 'Touch at 6 · extent 12' : 'Gap 1 · outer 13')
  }
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1100 680" role="img" aria-labelledby="title description">
<title id="title">CR-291 · Sacral .175, CAP 1.75 and SEVENTH toward NINTH</title>
<desc id="description">Signed A-first public geometry. The left elevation separates G, Seat, Sacral, torso proxy, CAP, constitutional HERE and three crossing references. Two ordered Hip readings and two six-length courses have separate provenance. The right plan marks thirteen actual station positions with common 26. The lower section shows the signed closure and the NINTH parent boundary.</desc>
<style>
  svg{background:#edf1ed}text{font:14px system-ui,sans-serif;fill:#17292a}.heading{font-size:26px;font-weight:750}.section{font-size:17px;font-weight:750}.small{font-size:13px}.panel{fill:#fff;stroke:#a8b9b0}.rule,.dash,.reference,.arrow,.compare-arrow,.chain,.active{stroke:#163b3a;stroke-width:2;fill:none}.dash{stroke-dasharray:4 4}.reference{stroke:#536e69;stroke-dasharray:6 3}.chain,.arrow{stroke:#007168}.active,.compare-arrow{stroke:#8a4b1b}.arrow,.compare-arrow{marker-end:url(#arrow)}.compare-arrow{stroke-dasharray:5 3}.ink{fill:#163b3a}.key{fill:#a14f1c}.stock{fill:#c5d8cb;stroke:#163b3a}.accent{fill:#f1e4cd;stroke:#8a4b1b}.axis{fill:#edf1ed;stroke:#a8b9b0}
</style>
<defs><marker id="arrow" viewBox="0 0 8 8" refX="7" refY="4" markerWidth="5" markerHeight="5" orient="auto-start-reverse"><path d="M 0 0 L 8 4 L 0 8 z" fill="#294747"/></marker></defs>
<rect width="1100" height="680" fill="#edf1ed"/>
${label(28, 38, 'CR-291 · Sacral .175 · CAP 1.75 · SEVENTH toward NINTH', 'heading')}
${label(30, 60, 'Bill Green XXVI · A-first · lengths in EX-TENT · +Y UP in A / −Z UP in B · AT REST YELLOW')}
${panel(26, 77, 518, 260, 'Seat, Sacral and the registered elevation')}
<rect x="${pan[0][0]}" y="${pan[0][1]}" width="${pan[1][0] - pan[0][0]}" height="7" class="stock"/>
<rect x="${cap[0][0]}" y="${cap[0][1]}" width="${cap[1][0] - cap[0][0]}" height="${pan[0][1] - cap[0][1]}" class="accent"/>
${line(axis(points.g), axis(points.s))}
${line(axis(data.cap.crown[1]), axis(points.here), 'reference')}
${line([80, 300], [425, 300], 'reference')}
${dot(points.g, 'G', 7, -5)}${dot(points.s, 'S', 8, 15)}${dot(points.p, 'P', -10, -13, 'key')}
${dot(points.h, 'H · hip proxy', 22, 2)}${dot(points.eye, 'Eye', 8, -12)}
${dot(data.cap.crown[0], 'CAP 1.75', -23, -11, 'key')}
${dot(points.here, 'inclined HERE 1.75', 8, -4, 'key')}
${dot(data.seat.nearAperture, 'Aperture', 4, 16)}
${dot(data.passage.threeSeam[0], 'THREE SEAM · TWO center', -68, 15)}
${dot(data.passage.table, 'Table 3.02*', 8, 1)}
${label(45, 321, 'Pan .70 · .525 from front · .175 from rear · *Table projected from X = 6')}
${panel(557, 77, 517, 260, 'cb:yt-pipe · two runs through common 26')}
${chain(stations.slice(0, 7).map(({point}) => ring(point)), 'chain')}
${chain(stations.slice(6).map(({point}) => ring(point)), 'active')}
${stations.map(({point, address}, i) => marker(ring(point), address[1], i < 5 ? -25 : i < 8 ? -12 : 6, i < 5 ? 11 : -8, i === 6 ? 'key' : 'ink')).join('')}
${marker(ring([3, 3.6, -3]), 'Axis', 7, 4)}
${label(574, 291, '20–26 and 26–32 · six 11.25° intervals per run · 96 prepared faces')}
${label(574, 316, 'Station 26 · I8 sample 42 · U13 is the separate sample 72 comparison')}
${panel(26, 350, 518, 162, 'Two SIX offices through FOUR')}
${data.twelve.map((row, i) => body(row, 403, i)).join('')}
${label(45, 489, 'First pair uses native B Z, with fixed post and opposing YT TO XT.')}
${panel(557, 350, 517, 162, 'W FROM HERE · M FROM approaching Standing')}
${label(577, 408, `World Y at rest · XT ${round(hip[0][1])} · YT ${round(hip[2][1])}`)}
${label(577, 432, `−45° PRETEND about P · XT ${round(hipsAfter[0][1])} · YT ${round(hipsAfter[2][1])}`)}
${label(577, 455, 'Inclined HERE YT−XT · V +.052168564 · N +.031181211')}
${label(577, 489, 'Retain FT and TF before twist · first physical gate is the five ordered strokes.')}
${panel(26, 525, 1048, 130, 'HOLDING IN STANDING · two signed CAP Returns and the NINTH boundary')}
${label(45, 578, 'Fixed X · +.01 Z in A · +.01 Y in B. Bearing retained · FIVE .012289036; SIX .010879676. Available .01.')}
${label(45, 603, `SIX near · extended FORE EDGE trial → NINTH parent ${format(projected)}; parent edge v=0. Readable Flat starts at Y=3.54.`)}
${label(45, 628, `THIRTEEN HERE / THIRTEEN OVER ACROSS TOWARD NEXT · Bar 13+13 · Civic Letters 12│U13│12 · U13 at ${u13.purchase}.`)}
</svg>`
}

function appendDefinition(list, heading, content) {
  const term = document.createElement('dt')
  const item = document.createElement('dd')
  term.textContent = heading
  item.textContent = content
  list.append(term, item)
}

async function start() {
  const state = document.getElementById('signed-plate-form')
  const out = document.getElementById('signed-detail')
  const live = document.getElementById('signed-update')
  const response = await fetch('sacral-wm-evidence.json')
  if (!response.ok) throw new Error('Signed measurements could not be read.')
  const data = await response.json()
  const chart = state.elements.chart
  const address = state.elements.address
  const bearing = state.elements.bearing
  const target = state.elements.target
  const backward = state.elements.backward
  for (const station of data.charts.A.stations) {
    const value = station.address[1]
    address.add(new Option(value === 26 ? '26 · common' : String(value), value, false, value === 26))
  }
  const readings = [chart, address, bearing, target, backward]
  let entering = readings.map((control) => control.value)
  try {
    const saved = JSON.parse(sessionStorage.getItem('cr291-signed-plate'))
    if (Array.isArray(saved) && saved.length === readings.length &&
        saved.every((value, i) => [...readings[i].options].some((option) => option.value === value))) entering = saved
  } catch {
    // The view can operate with a fresh entry when session storage is unavailable.
  }
  function render(message) {
    const view = data.charts[chart.value]
    const run = view.stations.map((station) => station.address[1])
    const station = view.stations.find((item) => item.address[1] === Number(address.value))
    const row = data.cap.rows[Number(target.value)]
    const reverse = backward.value === 'back'
    const operation = row.operations[bearing.value]
    const signedEndpoints = pair(operation.start, operation.finish, reverse).map((point) => recast(point, chart.value))
    const capTop = data.cap.crown.map((point) => format(recast(point, chart.value)))
    const projection = recast(data.cap.capProjection.projection, chart.value)
    const [origin, destination] = signedEndpoints
    const forward = view.stations[0].azimuth
    const sweep = reverse ? station.azimuth - view.stations.at(-1).azimuth : station.azimuth - forward
    const hipHeights = view.trials[0].out_reading.after.map((point) => chart.value === 'A' ? point[1] : point[2])
    out.replaceChildren()
    appendDefinition(out, 'Groundward / Seat / Sacral', ['g', 's', 'p'].map((key) => format(view.points[key])).join(' / '))
    appendDefinition(out, 'Stock · Pan', '.70 EX-TENT. .525 rearward from front and .175 forward from rear.')
    appendDefinition(out, 'PITTONING and transverse span', `${format(delta(view.points.s, view.points.p))} from Seat. The archived contact half-span is .175.`)
    appendDefinition(out, 'CAP near and rear top', `${capTop[1]} and ${capTop[0]}. Inclined HERE ${format(view.points.here)} shares their elevation.`)
    appendDefinition(out, 'W/M −45° PRETEND', `XT ${round(hipHeights[0])}, YT ${round(hipHeights[2])} in chart ${chart.value}; YT−XT +.042975731 UP. Ordered W/M stroke endpoints and supported receiver remain HELD.`)
    appendDefinition(out, 'SEVENTH address', `${station.id} at ${format(station.point)}. ${round(sweep)}° from comparison start. ${(reverse ? run.reverse() : run).join(' → ')}.`)
    appendDefinition(out, 'U13 and the Bar', `12 civic Letters each side; separate 13+13 Bar offices. Placed U13 ${format(view.u13.point)}, prepared NEXT sample 72. Mount HELD.`)
    appendDefinition(out, 'CAP signed Return', `${format(origin)} → ${format(destination)}. Offset ${format(delta(origin, destination))}, travel ${round(operation.extent)} EX-TENT. The .01 remains available.`)
    appendDefinition(out, 'Consoling Surfacing UP UPON NINTH', `SIX near reaches parent edge at ${format(projection)}. The readable Flat and the receiving transform remain separate. No signed material attach at FIVE.`)
    live.textContent = message ?? `Chart ${chart.value}, station ${address.value}, ${target.selectedOptions[0].text}, ${bearing.selectedOptions[0].text}, ${reverse ? 'inverse' : 'forward'} comparison. Seat retained.`
  }
  function restore() {
    readings.forEach((control, index) => { control.value = entering[index] })
  }
  restore()
  state.addEventListener('change', () => render())
  document.getElementById('plate-keep').addEventListener('click', () => {
    entering = readings.map((control) => control.value)
    try {
      sessionStorage.setItem('cr291-signed-plate', JSON.stringify(entering))
      render('Comparison kept for Back to my entering view and reload.')
    } catch {
      render('Comparison kept for Back to my entering view on this page.')
    }
  })
  document.getElementById('plate-return').addEventListener('click', () => {
    restore()
    render('Returned to the entering comparison. Seat retained.')
  })
  render()
  for (const control of state.elements) control.disabled = false
}

if (typeof document !== 'undefined') {
  start().catch((error) => { document.getElementById('signed-update').textContent = error.message })
}
