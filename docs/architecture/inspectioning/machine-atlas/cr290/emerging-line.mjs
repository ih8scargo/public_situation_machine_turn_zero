const rounded = (v) => Number(v.toFixed(9))
const point = (p) => `(${p.map(rounded).join(', ')})`
const components = (p, q) => q.map((v,i) => v-p[i])
const signed = ([x,y,z]) => [x+3,z+5.02,.4-y]

export function readingScalars(a, b) {
  const text = [a,b]
  const decimal = /^[+-]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?$/
  const values = text.map((v) => Number(v))
  if (!text.every((v) => decimal.test(v.trim())) || !values.every(Number.isFinite)) return null
  const [x,y] = values
  const difference = Math.abs(x-y)
  const pixels = difference * 56
  const swapped = Math.SQRT2 * difference
  if (!Number.isFinite(swapped) || !Number.isFinite(pixels)) return null
  return {text,values,difference,midpoint:x/2+y/2,swapped,pixels,screen:values.map((x)=>Math.round(x*56))}
}

export function makePlate(witness) {
  const {eyeControl:e,frame:f,divisions,cob} = witness
  const section = ([,y,z]) => [72 + 70*(z+3.2), 334 - 32*y]
  const face = ([x,y]) => [845 + 46*(x-3), 237 - 46*(y-2.4)]
  const titles = ['0°', '+90°', '+180°', '+270°']
  const label = (x,y,text,style='label') => `<text x="${x}" y="${y}" class="${style}">${text}</text>`
  const panel = (x,y,w,h,name) => `<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="8" class="panel"/>${label(x+18,y+28,name,'sub')}`
  const line = ([x,y],[u,v],style) => `<line x1="${x}" y1="${y}" x2="${u}" y2="${v}" class="${style}"/>`
  const mark = ([x,y],words,dx,dy,style='dot') => `<circle cx="${x}" cy="${y}" r="4" class="${style}"/>${label(x+dx,y+dy,words)}`
  const trace = (values,style) => `<polyline points="${values.map((p)=>p.join(',')).join(' ')}" class="${style}"/>`
  const mon = e.stock.map(section)
  const head = section(e.head)
  const level = [section(e.monitor),section(e.chAtEye)]
  const u = face(f.center)
  const routes = f.bearings.map((row,i) => {
    const [x,y] = row.readings.at(-1).point
    const [tx,ty] = face([x,y])
    const dx = i === 0 ? 9 : i === 2 ? -35 : 9
    return trace(row.readings.map((v)=>face(v.point)),`bearing b${i}`) + label(tx+dx,ty+(i===1?-4:7),titles[i])
  }).join('')
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1120 706" role="img" aria-labelledby="title desc">
<title id="title">CR-292 · EYE BAR toward HERE and four readings through U13</title>
<desc id="desc">Left, the signed Eye-level section from the native Monitor face to the CH COB locator, with actual globular stock and the separate prepared Head. Right, four readings of the same SITUATION registration around one common center U13. The lower ledger gives the inscription offices and the independent Toe and receiving gates.</desc>
<style>
  text{font-family:system-ui,sans-serif;fill:#172928}.title{font-size:29px;font-weight:750}.sub{font-size:18px;font-weight:700}.label{font-size:13px}.strong{font-size:14px;font-weight:680}.panel{fill:#fff;stroke:#a9b9b3}.stock,.guide,.axis,.bearing,.ray{fill:none;stroke:#163d39;stroke-width:2}.stock{stroke-width:6}.guide{stroke-dasharray:6 4;stroke:#646f67}.axis{stroke-width:1;stroke:#acb9af}.ray{stroke:#006777;stroke-width:3;marker-end:url(#arrow)}.b0{stroke:#006675}.b1{stroke:#88501d;stroke-dasharray:6 3}.b2{stroke:#1c593f;stroke-dasharray:2 2}.b3{stroke:#5d4b81;stroke-dasharray:8 3 2 3}.dot{fill:#1b3c36}.eye{fill:#006777}.head{fill:#ad6528}.center{fill:#173d32}.orbit{fill:none;stroke:#7b8f87;stroke-width:1.4;stroke-dasharray:4 3}
</style>
<defs><marker id="arrow" viewBox="0 0 8 8" refX="7" refY="4" markerWidth="5" markerHeight="5" orient="auto-start-reverse"><path d="M0 0L8 4L0 8Z" fill="#006777"/></marker></defs>
<rect width="1120" height="706" fill="#edf1ed"/>
${label(27,41,'CR-292 · EYE BAR toward HERE · U13 through the center','title')}
${label(29,65,'Bill Green XXVI · A-first · EX-TENT · positive UP in A Y / negative B Z · AT REST YELLOW')}
${panel(26,82,532,290,'Monitor to CH Machine Piece · Eye-level section')}
${line(section([0,0,-3.1]),section([0,0,2.7]),'axis')}
${line(mon[0],mon[3],'stock')}
${line(level[1],level[0],'ray')}
${line(level[1],section(e.registeredCH),'guide')}
${line(head,section(e.headReceiver),'guide')}
${mark(level[0],'Monitor face',-42,28,'eye')}
${mark(level[1],'CH reference at Eye Y',-40,26,'eye')}
${mark(section(e.registeredCH),'Filed CH center at Y=6.13',-53,-10)}
${mark(section(e.eye),'Seated Eye',-14,-11)}
${mark(head,'Prepared Head',13,5,'head')}
${label(235,253,'2.51 · toward HERE ←','strong')}
${label(45,351,'CH stock starts 4.31 above Eye level. Head shown in side projection.')}
${panel(571,82,523,290,'Four SITUATION readings · one U13')}
${trace([...f.corners,f.corners[0]].map(face),'axis')}
${routes}
${mark(u,'U13',10,-9,'center')}
${label(589,346,'Each bearing returns the same registered word and pivot.')}
${label(589,363,'Signed depth is retained for the inverse.')}
${panel(26,385,532,206,'Head, Interim Interim Tail and Crossing')}
${[
  ['O','LETTER O · Head of String','I11 / I26'],
  ['0','Numeral ZERO FOR the Head','O'],
  ['I','LETTER I · Interim Interim Tail of String','I16 / I27'],
  ['1','Numeral ONE FOR the Tail','I'],
  ['+','PLUS · Projectioning Crossing','Crossing']
].map(([glyph,office,ref],i)=>label(47,444+i*26,glyph,'strong')+label(85,444+i*26,office)+label(459,444+i*26,ref)).join('')}
${panel(571,385,523,206,'The Ribbon and the signed receiving gates')}
${label(589,445,'N18 → M19 centerline · zero separation at all three subdivisions.')}
${label(589,470,`Toe gaps 2 / 4 / 8 · ${divisions.map((r)=>rounded(r.gap)).join(' / ')}`)}
${label(589,495,'COB OUT .01 → world UP +.005 · signed inverse retains structural FIVE.')}
${label(589,524,'EYE BAR needs the same-occurrence upright Ribbon face and Head.')}
${label(589,549,'FIVE needs the signed Door receiving transform and its inverse.')}
${panel(26,606,1068,73,'AT REST YELLOW · TURN ZERO')}
${label(45,657,'Station 26 / I8 sample 42 and placed U13 / sample 72 retain distinct addresses. CAP .39→.38 leaves .01 available.')}
</svg>`
}

async function interactive() {
  const form = document.getElementById('readings')
  const details = document.getElementById('signed-ledger')
  const live = document.getElementById('reading-status')
  const coords = document.getElementById('precision-readout')
  const response = await fetch('emerging-line-evidence.json')
  if (!response.ok) throw new Error('The signed measurements could not be loaded.')
  const data = await response.json()
  const chart = form.elements.chart
  const rotation = form.elements.rotation
  const division = form.elements.division
  const direction = form.elements.direction
  const a = form.elements.a
  const b = form.elements.b
  const controls = [chart,rotation,division,direction,a,b]
  let entry = controls.map((item)=>item.value)
  try {
    const saved = JSON.parse(sessionStorage.getItem('cr292-emerging-line'))
    if (Array.isArray(saved) && saved.length===entry.length
        && saved.slice(0,4).every((value,i)=>Array.from(controls[i].options).some((item)=>item.value===value))
        && saved.slice(4).every((value)=>typeof value==='string')) entry = saved
  } catch {
    // The signed readings still work when session storage is unavailable.
  }
  function row(label,value) {
    const heading = document.createElement('dt')
    const item = document.createElement('dd')
    heading.textContent = label
    item.textContent = value
    details.append(heading,item)
  }
  function render(status) {
    const e = data.eyeControl
    const f = data.frame
    const run = f.bearings[Number(rotation.value)]
    const div = data.divisions.find((r)=>r.divisions===Number(division.value))
    const read = chart.value==='A' ? (p)=>p : signed
    const thereToHere = direction.value==='here'
    const [source,destination] = (thereToHere ? [e.chAtEye,e.monitor] : [e.monitor,e.chAtEye]).map(read)
    const actualU = read(f.center)
    details.replaceChildren()
    row('THIS ONE EYE BAR FOR REGARDING', `${point(source)} → ${point(destination)}. Offset ${point(components(source,destination))}, extent 2.51. This Eye-level comparison projects the filed CH center.`)
    row('Ribbon passagingway and Head', `Prepared Head ${point(read(e.head))}, toward ${point(read(e.headReceiver))}. ${e.firstMissing}`)
    row('U13 · common center', `SITUATION, bearing +${run.angle}°. U13 stays at ${point(actualU)}. ${run.finiteCount} of 9 Letter centers fall inside the projected FOUR boundary; maximum retained normal depth ${rounded(run.normalMax)}.`)
    row('N18 and the exact Return', `${divisionsLine(div,read)}. Unsnapped purchase ${data.original.purchaseText}, segment ${data.original.segment.join('→')}.`)
    row('FIVE, SIX and NINTH', 'Keep the owning Line and datum through the qualified comparisons. The signed Door receiving transform and its inverse remain HELD. The .01 remains available FOR Particularizing.')
    const result = readingScalars(a.value,b.value)
    coords.textContent = result ? `Entered ${result.text.join(' / ')}. Difference ${result.difference}, midpoint ${result.midpoint}, swapped-point distance ${result.swapped}. At 56 px per EX-TENT the shift is ${result.pixels} px, with rounded screen addresses ${result.screen.join(' / ')}.`
      : 'Enter two finite decimal values within the numeric range of this read.'
    live.textContent = status ?? `Chart ${chart.value}, ${thereToHere ? 'toward HERE' : 'reverse offset'}, U13 bearing +${run.angle}°, Ribbon subdivisions ${div.divisions}. Seat retained.`
  }
  function restore() {
    controls.forEach((item,i)=> { item.value=entry[i] })
  }
  restore()
  form.addEventListener('change',()=>render())
  form.addEventListener('submit',(event)=>event.preventDefault())
  document.getElementById('keep').addEventListener('click',()=>{
    entry=controls.map((item)=>item.value)
    try { sessionStorage.setItem('cr292-emerging-line',JSON.stringify(entry)) } catch { /* Retain the local comparison. */ }
    render('Kept the exact entered text and current comparison.')
  })
  document.getElementById('return').addEventListener('click',()=>{
    restore()
    render('Returned to the entering view. Seat retained.')
  })
  render()
}

function divisionsLine(div,read) {
  return `Leading ${point(read(div.leading.point))}, Trailing ${point(read(div.trailing.point))}. Centerline seam ${rounded(div.centerGap)}, Toe gap ${rounded(div.gap)}`
}

if (typeof document!=='undefined') {
  interactive().catch((error)=>{ document.getElementById('reading-status').textContent=error.message })
}
