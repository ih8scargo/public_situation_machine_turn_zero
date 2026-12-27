const round=(v)=>Number(v.toFixed(9))
const format=(p)=>'('+p.map(round).join(', ')+')'
const toB=([x,y,z])=>[x+3,z+5.02,.4-y]
const fromB=([x,y,z])=>[x-3,.4-z,y-5.02]
const halfTurn=([u,v])=>[8-u,4-v]
const stableFace = 'NINTH parent'

export function ruggingPlate(d) {
  const plot=([x,,z])=>[271+35*(x-3),221+35*(z+3)]
  const e=([x,y,z])=>[595+37*(z+3.5)+23*(x-3),311-27*y]
  const face=([x,y])=>[856+29*(x-3),223-29*(y-2.4)]
  const label=(x,y,s,style='small')=>`<text x="${x}" y="${y}" class="${style}">${s}</text>`
  const circle=([x,y],r,style)=>`<circle cx="${x}" cy="${y}" r="${r}" class="${style}"/>`
  const path=(list,style)=>`<polyline points="${list.map((p)=>p.join(',')).join(' ')}" class="${style}"/>`
  const panel=(x,y,w,h,s)=>`<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="8" class="panel"/>${label(x+17,y+28,s,'heading')}`
  const closed=(list)=>[...list,list[0]]
  const g=plot(d.ground.center)
  const flat=d.ninth.flat.corners.map(face)
  const cap=e(d.P)
  const seated=e([d.S[0],d.S[1]+.19,d.S[2]])
  const up=e(d.cob.point)
  const wallInset=d.wall.face.corners.map((p)=>{ const [x,y]=e(p); return [x+242,y] })
  const tableRim=[[6,3.02,-3.5],[6,3.02,-.5]].map(e)
  const eye=e(d.E)
  const [bx,by,bz]=d.cabinet.boundaries
  const box=[[bx[0],by[0],bz[0]],[bx[1],by[0],bz[0]],[bx[1],by[1],bz[1]],[bx[0],by[1],bz[1]]]
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1120 690" role="img" aria-labelledby="title desc">
<title id="title">CR-292 · Groundward Rugging, Seat, TABLE and NINTH Steering Wheel</title>
<desc id="desc">The Groundward Square keeps one reference across two radius contact trials. A separate section places the underlying computer, Seat, prepared COB on the TABLE and the Wheel on the NINTH face. The footer preserves the Eye Bar, U13 and signed receiving limits.</desc>
<style>
  text{font-family:system-ui,sans-serif;fill:#17342d}.title{font-size:27px;font-weight:750}.heading{font-size:17px;font-weight:730}.small{font-size:13px}.panel{stroke:#a9b9b3;fill:#fff}.frame,.guide,.circle,.inside,.ray,.other{fill:none;stroke:#17342d;stroke-width:2}.guide{stroke-dasharray:3 4;stroke:#657870}.circle{stroke:#006774}.inside{stroke:#945821;stroke-dasharray:6 4}.other{stroke:#426051;stroke-dasharray:2 4}.ray{stroke:#006774;marker-end:url(#arrow)}.occupied{fill:#547a69;stroke:#244f40}.trial{fill:#f9f6ec;stroke:#945821}.point{fill:#006774}
</style>
<defs><marker id="arrow" viewBox="0 0 8 8" refX="7" refY="4" markerWidth="5" markerHeight="5" orient="auto"><path d="M0 0L8 4L0 8Z" fill="#006774"/></marker></defs>
<rect width="1120" height="690" fill="#edf1ed"/>
${label(25,39,'CR-292 · Groundward HERE HERE to the Steering Wheel','title')}
${label(27,63,'Bill Green XXVI · A-first · paired signed PRETEND readings · EX-TENT · TURN ZERO')}
${panel(26,81,500,293,'Here is the ground beneath your feet')}
${path(closed(d.corners).map(plot),'frame')}
${circle(g,70,'circle')}${circle(g,70*Math.SQRT2,'guide')}${circle(g,40.25,'inside')}${circle(g,52.5,'other')}
${circle(g,4,'point')}${label(g[0]-22,g[1]+21,'G')}
${d.middles.map((p)=>circle(plot(p),3,'point')).join('')}
${path(d.fore.forward.map(plot),'frame')}
${path([g,[g[0],g[1]+67]],'ray')}
${label(46,343,'Rugging r 1.15 · filed Groundward r 1.5 · r 2 side / r 2√2 corners')}
${label(46,362,'FORE remains its own finite segment. The bearing points toward the Monitor.')}
${panel(540,81,554,293,'Seat, DOWN UNDER, TABLE and one COB')}
${path(closed(box).map(e),'inside')}
${path([e(d.ground.center),e(d.S)],'frame')}
${path(d.bodied.chord.map(e),'frame')}
${circle(seated,7,'trial')}${circle(up,7,'occupied')}
${circle(cap,4,'point')}${circle(eye,3,'point')}
${path(tableRim,'frame')}${path(closed(wallInset),'inside')}
${label(eye[0]+10,eye[1]-7,'Eye')}${label(790,236,'TABLE')}
${label(565,334,'Below · REAL PRETEND computer and its authored source')}
${label(565,356,'Seat · PRETEND one COB here    /    TABLE · same COB UP BY ONE')}
${label(seated[0]+12,seated[1]-5,'Seat')}${label(up[0]+11,up[1]-8,'COB')}
${label(894,249,'Two sides · one Wall')}
${label(565,130,'Signed UP is A +Y / B −Z. Structural TABLE 3.00; finished 3.02.')}
${panel(26,390,500,212,'Same reference · independent Regarding')}
${label(46,443,'Four Seat quarter turns · P radius .175, diameter .35.')}
${label(46,467,'The Eye position stays fixed. Its direction can turn or counter-turn.')}
${label(46,493,'The common Wall reverses U and N and keeps V.')}
${label(46,519,'TENTH plan · (u,v) ↔ (8−u,4−v). Center (4,2) stays.')}
${label(46,545,'EYE BAR toward HERE · nominal 2.00 · stock 1.99.')}
${label(46,576,'The prepared Head misses the finite Eye-level Bar by 1.138165426.')}
${panel(540,390,554,212,'Turn the Wheel to Regard this piece')}
${path(closed(d.ninth.parent).map((p)=>{const [x,y]=face(p);return [x,y+278]}),'frame')}
${path(closed(flat).map(([x,y])=>[x,y+278]),'inside')}
${path(closed(d.ninth.aperture[0]).map((p)=>{const [x,y]=face(p);return [x,y+278]}),'other')}
${circle(face(d.wheel.flatCenter).map((v,i)=>v+(i?278:0)),d.wheel.candidateRadius*29,'circle')}
${circle(face(d.wheel.hubProjection).map((v,i)=>v+(i?278:0)),3,'point')}
${label(558,440,'Native column · bore .04.')}
${label(558,465,'Flat receiver preview · rim .37.')}
${label(558,490,'The front and back apertures')}
${label(558,508,'retain their own roles.')}
${label(929,513,'Parent Square')}
${label(929,540,'Native hub projected')}
${label(929,563,'Actual mount HELD')}
${panel(26,618,1068,52,'Fixed Groundward HERE · same Line · available .01 · AT REST YELLOW')}
</svg>`
}

async function start() {
  const response=await fetch('rugging-wheel-evidence.json')
  if (!response.ok) throw new Error('The signed Groundward register could not be opened.')
  const d=await response.json()
  const f=document.getElementById('groundward-controls')
  const out=document.getElementById('groundward-reading')
  const live=document.getElementById('groundward-status')
  const projection=document.getElementById('steering-read')
  const inputs=[f.elements.chart,f.elements.posture,f.elements.station,f.elements.aim,f.elements.piece,f.elements.target,f.elements.wheelFit]
  for (const door of d.doors) f.elements.target.add(new Option('ROOMING '+door.id.split('/')[1],door.id))
  const defaults=inputs.map((control)=>control.value)
  let kept=defaults
  let away=false
  try {
    const saved=JSON.parse(sessionStorage.getItem('cr292-rugging-wheel'))
    if (Array.isArray(saved)&&saved.length===inputs.length&&saved.every((v,i)=>Array.from(inputs[i].options).some((o)=>o.value===v))) kept=saved
  } catch {
    // The local view remains usable with a fresh entry.
  }
  const restore=()=>inputs.forEach((control,i)=>{control.value=kept[i]})
  const row=(name,value)=>{
    const dt=document.createElement('dt'), dd=document.createElement('dd')
    dt.textContent=name; dd.textContent=value; out.append(dt,dd)
  }
  function render(status) {
    const [chart,posture,station,aim,piece,target,wheelFit]=inputs.map((control)=>control.value)
    const dsign=chart==='A' ? (p)=>p : toB
    const read=(p)=>format(dsign(p))
    const orbit=d.orbit[Number(station)]
    const door=d.doors.find((record)=>record.id===target)
    const center=d.ninth.parent[0]
    out.replaceChildren()
    row('Groundward HERE HERE',read(d.ground.center)+' · ordered FOUR stays registered. Midpoints r 2 and vertices r 2√2.')
    row('Seat and Eye',posture+' · PRETEND Sacral '+read(orbit.point)+'. Eye '+read(orbit.eye)+' stays fixed. '+(aim==='counter'?'Counter-rotation keeps the entering direction.':'Direction follows the quarter turn.'))
    row('THIS ONE REAL PRETEND TERRESTRIAL COMPUTER FROM HERE',read(d.cabinet.point)+' DOWN UNDER the Seat, with the Groundward plane below the cabinet stock.')
    row('TABLE · same COB UP BY ONE',read(d.table.structural_table)+' → '+read(d.cob.point)+'. This is the structural TABLE reference.')
    row('Current Regarding',piece==='wheel' ? target+' · '+round(door.angle)+'° in the native seat-pivot course. '+stableFace+' starts at '+read(center)+'.' : piece+' · ground reference and target retained.')
    const rim=wheelFit==='width'
      ? 'Radius .85. Each vertical extreme overruns by .48; '+ round(d.wheel.widthFit.fraction*100)+'% of the circumference lies on the Flat.'
      : 'Radius .37 lies fully on the readable Flat with .48 horizontal clearance each side.'
    row('Finite Wheel and Wall', rim+' The Cylinder’s installed signed transform is HELD. Reverse U and N for the other face of the same Wall.')
    row('EYE BAR FOR REGARDING',read(d.eye.nominal)+' → '+read(d.eye.eye)+'. Nominal setback 2.00; from filed stock 1.99. Prepared Head exceeds the finite Bar by '+round(d.eye.finiteMiss)+'.')
    row('Same Line and exact Return', 'The prepared view retains the original owner-bound Line. From here HOLDING IN STANDING still needs the exact Door receiving transform and inverse.')
    const echo=chart==='A' ? d.ground.center : fromB(dsign(d.ground.center))
    projection.textContent='Returned native Groundward point '+format(echo)+'. Reversed TENTH corner '+format(halfTurn(d.half.otherFour[0]))+'. Invariant TABLE Camera '+read(d.table.invariant_camera)+'.'
    live.textContent=status??(away ? 'Away with the same saved view.' : chart+' · '+posture+' · '+target+' · TURN ZERO.')
  }
  restore()
  f.addEventListener('change',()=>render())
  document.getElementById('save-groundward').addEventListener('click',()=>{
    kept=inputs.map((item)=>item.value)
    try {sessionStorage.setItem('cr292-rugging-wheel',JSON.stringify(kept))} catch { /* Retain only local comparison state. */ }
    render('Kept the target, bearing, view and exact Groundward reference.')
  })
  document.getElementById('leave-groundward').addEventListener('click',()=>{
    away=true
    render('Away. The kept point and Regarding remain available.')
  })
  document.getElementById('return-groundward').addEventListener('click',()=>{
    restore()
    away=false
    render('Returned to the kept Groundward place, target and Regarding. TURN ZERO.')
  })
  document.getElementById('next-regarding').addEventListener('click',()=>{
    const target=f.elements.target
    target.selectedIndex=(target.selectedIndex+1)%target.options.length
    f.elements.piece.value='wheel'
    away=false
    render()
  })
  render()
}

if (typeof document!=='undefined') {
  start().catch((error)=>{document.getElementById('groundward-status').textContent=error.message})
}
