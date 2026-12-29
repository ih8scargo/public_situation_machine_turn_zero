import {wristPanel} from "./at-rest-wrist.mjs"
export function ytPinning({tag, button, select, labeled, point}) {
  const host = tag("details")
  host.dataset.ytPinning = ""
  const summary = tag("summary", "U13 · YT TOWARD YT and Netting")
  const address = tag("input")
  Object.assign(address, {type:"number", min:"1.170", max:"1.320", step:"0.001", value:"1.260"})
  const approach = select([["here", "TOWARD HERE"], ["across", "OVER ACROSS"]])
  const windowPick = select([["0","0° baseline"], ["12","12° tight upper edge"], ["24","24° high MISS"], ["36","36° high and left MISS"]])
  const trial = tag("input")
  trial.type = "checkbox"
  const measure = tag("input")
  Object.assign(measure, {type:"text", inputMode:"decimal", maxLength:24})
  const originPick = select([["seat", "seated HERE"], ["table", "structural TABLE"]])
  const unit = tag("input")
  Object.assign(unit, {type:"text", maxLength:24})
  windowPick.setAttribute("aria-label", "Bellows window for held point")
  approach.setAttribute("aria-label", "Netting approach")
  originPick.setAttribute("aria-label", "Measure origin")
  address.setAttribute("aria-label", "Groundward address")
  measure.setAttribute("aria-label", "Appointed measure")
  unit.setAttribute("aria-label", "Measure unit")
  const status = tag("p")
  status.setAttribute("role", "status")
  status.dataset.ytStatus = ""
  const ledger = tag("p")
  ledger.dataset.ytLedger = ""
  const direction = tag("p")
  direction.dataset.ytAddress = ""
  const geometry = tag("p")
  const mark = tag("p")
  const reading = tag("p")
  reading.dataset.ytWindow = ""
  const answer = tag("p")
  answer.dataset.ytMeasure = ""
  const frame = tag("div")
  Object.assign(frame.style, {position:"relative", width:"min(100%, 12rem)", border:"1px solid currentColor", marginBlock:"0.625rem"})
  frame.setAttribute("aria-hidden","true")
  const ring = marker("#e9b753", "50%")
  const displaced = marker("#79c9d9", "0")
  frame.append(ring, displaced)
  const preview = button("Preview Netting", () => previewAt())
  const hold = button("Withhold Netting", () => {
    resetSection()
    setPhase(0)
    address.value = "1.260"
    windowPick.value = "0"
    approach.value = "here"
    trial.checked = false
    previewAt("Netting withheld · original 0° point recovered.")
  })
  const back = button("BACK from U13 Netting", () => {
    host.open = false
    summary.focus({preventScroll:true})
  })
  const retain = button("Retain PRETEND measure", () => {
    const amount = measure.value.trim()
    const units = unit.value.trim()
    if (!current?.file?.placement || !/^\d+(?:\.\d+)?$/.test(amount) || !(Number(amount) > 0) ||
        !Number.isFinite(Number(amount)) || !units) {
      status.textContent = "Elect the exact File and enter a positive measure with its unit."
      return
    }
    const appointed = measures.get(key)
    if (appointed?.binding) {
      status.textContent = appointed.amount === amount && appointed.units === units && appointed.originName === originPick.value
        ? "Original appointment retained. Road visit unchanged."
        : "This election retains its original appointment. BACK to appointed measure restores the fields."
      restoreFields()
      renderMeasure()
      return
    }
    const origin = result?.original[originPick.value]
    if (!origin) {
      status.textContent = "Recover the original signed origin before retaining the measure."
      return
    }
    measures.set(key, {binding:current.file.marks?.binding, amount, units, origin, originName: originPick.value, pointer:current.first.center, bearing:current.bearing, chart:current.chart})
    reference = "originating reference"
    renderMeasure()
  })
  const reReference = button("Try Square Axle reference", () => {
    if (!measures.has(key)) return
    reference = "Square Axle PRETEND · conversion NIL"
    renderMeasure()
  })
  function restoreFields() {
    const saved = measures.get(key)
    measure.value = saved?.amount ?? ""
    unit.value = saved?.units ?? ""
    originPick.value = saved?.originName ?? "seat"
  }
  const returnMeasure = button("BACK to appointed measure", () => {
    restoreFields()
    reference = "originating reference"
    renderMeasure()
  })
  const section = tag("details")
  section.dataset.head45 = ""
  const title = tag("summary", "ZEROETH HEAD 45° · Bar and both knees")
  const sample = select(["Origin", ".550", "Pan contact", ".650", "HERE boundary", ".750", "1.300"].map((s,i)=>[String(i),s]))
  sample.value = "3"
  const ray = select([["0","Seated EYE"],["1","PRETEND HEAD"]])
  const regard = select([["up","UP behind"],["down","DOWN forward"],["parallel","Horizontal"],["projection","Separate vertical projection"]])
  regard.setAttribute("aria-label", "Regard")
  ray.setAttribute("aria-label", "Ray origin")
  sample.setAttribute("aria-label", "Bar distance")
  const opaque = tag("input")
  opaque.type = "checkbox"
  const purchase = tag("p")
  const sight = tag("p")
  const wedge = tag("p")
  const bearings = tag("p")
  const scope = select([["near","Bar and knees"],["six","SIX · full Rail and Table"]])
  const rail = tag("input")
  Object.assign(rail,{type:"range",min:"0",step:"1",value:"0"})
  rail.setAttribute("aria-label","Rail visit")
  rail.oninput = () => drawSection()
  const sweep = tag("p")
  const plate = tag("canvas")
  plate.width = 900
  plate.height = 490
  plate.style.width = "100%"
  plate.setAttribute("aria-label","Native A plan and elevation of the Bar, both knees, HEAD, inclined HERE and Monitor")
  const resetSection = () => {
    sample.value = "3"
    ray.value = "0"
    regard.value = "up"
    opaque.checked = false
    rail.value = "0"
    scope.value = "near"
    drawSection()
  }
  section.append(title,purchase,labeled("Ray origin",ray),labeled("Regard",regard),sight,
    labeled("Bar distance",sample),labeled("Treat HERE as opaque",opaque),labeled("Plate extent",scope),labeled("Rail visit",rail),plate,sweep,wedge,bearings,
    button("Withhold HEAD trial",resetSection),button("BACK to receiving Square",()=>{
      resetSection()
      section.open = false
      title.focus()
    }))
  for (const input of [sample,ray,regard,opaque,scope]) input.onchange = drawSection

  function drawSection() {
    const h = result?.head_trial
    if (!h || !current) return
    section.hidden = false
    const r = h.rays[Number(ray.value)]
    const g = r[regard.value]
    const s = h.samples[Number(sample.value)]
    const f = n => n.toFixed(9)
    const corners = current.native_receiver.map(point).join(" → ")
    purchase.textContent = `FIRST ${current.occasion} · ${h.chart} receiving FOUR ${corners}. ONE ${point(current.first.center)} · Purchasing FIVE and flat authored I registration NIL. EYE ${point(h.eye)} → PRETEND HEAD ${point(h.head)} · BACK vector ${point(h.back)}. Archived HEAD ${point(h.archived)}. 1.600 + .150 = 1.750 · local rise and rear depth each ${h.rise.toFixed(3)}. The archived .045 depth is separate.`
    sight.textContent = `${r.id} Ground · ${g.status} ${g.point ? "t " + f(g.t) + " at " + point(g.point) : "· no intercept"}. UP requires a bend or separate projection. To Monitor front center ${r.center_elevation.toFixed(5)}°. Toward fixed Bar target ${r.elevation.toFixed(5)}° · Glass ${point(r.glass.point)} → ${point(r.glass.exit)} · Monitor ${point(r.monitor.point)}. No mounted HEAD receipt.`
    const lines = s.knees.map(k=>{
      const hits = [...Object.entries(k.stock).map(([name,b])=>({name,t:b.first})),...k.body]
      if (opaque.checked && k.here) hits.push({name:"HERE",t:k.here.t})
      hits.sort((a,b)=>a.t-b.t)
      const first = hits[0]
      const cross = k.here ? `${point(k.here.point)} at ${f(k.here.t)} · inverse ${f(k.here.back)}` : "MISS"
      return `${k.id} ${point(k.point)} · HERE ${cross}. Stock ${Object.keys(k.stock).join(", ") || "clear"}. First contact ${first?.name ?? "none"} · visible ${(100*(first?.t ?? 1)).toFixed(3)}% by length. Body ${k.body.map(b=>b.name+" "+f(b.t)).join(", ") || "clear"}.`
    })
    wedge.textContent = `Bar ${f(s.distance)} at ${point(s.bar)} · open interval ${h.limits.map(f).join(" … ")} · width ${f(h.width)} · short of .130 by ${f(.13-h.width)}. ${lines.join(" ")}`
    bearings.textContent = "From Bar · " + Object.entries(s.bearings).map(([k,v])=>k+" "+point(v)).join(" · ") + ". Cup, independent arm registration, ear-to-Sailcloth and loaded passage NIL."
    rail.max = String(h.rail.length-1)
    const visit = h.rail[Number(rail.value)]
    sweep.textContent = `Signed Rail ${visit.id} · ${Number(rail.value)+1}/${h.rail.length} · source ${point(visit.source)} → ${point(visit.point)} · BACK ${point(visit.back)} · distance ${f(visit.distance)}. Square Axle opposite corners ${h.axle.map(point).join(" → ")}. FOUR and ONE remain fixed during this comparison. COB-to-Doll physical joint, Handle and visual Detent NIL.`
    drawPlate(plate,h,s.distance,Number(ray.value),regard.value,scope.value==="six",visit.native)
  }

  const cloth = tag("details")
  const clothTitle = tag("summary","Waistband and Road · FOUR Cloth purchases")
  const phase = tag("input")
  Object.assign(phase,{type:"range",min:"0",max:"1",step:"any",value:"0"})
  phase.setAttribute("aria-label","PRETEND Cloth travel")
  const fixed = tag("input")
  fixed.type = "checkbox"
  fixed.checked = true
  const centers = tag("p")
  const comparison = tag("p")
  comparison.setAttribute("role","status")
  const picture = tag("canvas")
  Object.assign(picture,{width:900,height:390})
  picture.style.width = "100%"
  picture.setAttribute("aria-label","Cloth plan and elevation with both trial ears")
  function showCloth() {
    const h = result?.head_trial
    if (!h?.waistband) return
    const w = h.waistband
    const t = Number(phase.value)
    const state = clothTrial(h,t,fixed.checked)
    const f = v=>v.toFixed(9)
    centers.textContent = `6 × 12 × 6 · native s = z + 6, BACK z = s − 6. Signed ${h.chart} THREE → SIX → NINE: ${w.origins.map(point).join(" → ")}. Working Waistband FIVE ${point(w.center)} · axis ${w.axis.map(point).join(" → ")} · from SIX ${point(w.offset)} · BACK ${point(w.inverse)}. Installed Wobbling center NIL. Rigid +X swing MISS at every angle · minimum radial gap ${f(state.rigidGap)}. Lateral display x + 3 is separate. Letter address p/25 · BACK ×25, retain the letter at shared edges. No scale from the count.`
    const rows = state.ears.map(e=>{
      const detail = e.hit ? `s ${f(e.s)}, v ${f(e.v)}, outward ${f(e.distance)} at ${point(e.hit)} · inverse residual ${e.inverseError.toExponential(2)}` :
        e.below>1e-9 ? `below ${f(e.below)}` : `depth shortfall ${f(Math.max(0,e.short))}`
      return `${e.id} archived ${point(e.archive)} · below ${f(e.archiveMiss)} at +${f(e.archiveGap)}. Trial ${point(e.ear)} · ${e.status} · ${state.blocked ? "no bend" : detail}.`
    })
    comparison.textContent = `${t===0?"BEFORE":t===1?"AFTER":"THROUGH"} t=${f(t)} · ${state.blocked?"No unstretched bend with endpoints .960 apart. BEFORE retained.":"PRETEND only."} Purchases 1–4 ${state.purchases.map(point).join(" → ")}. Trial BEFORE separation +.370. ${rows.join(" ")} Mount, travel and Resounding NIL.`
    clothPlate(picture,state.blocked?clothTrial(h,0):state)
  }
  const setPhase = t=>{phase.value=String(t);showCloth()}
  phase.oninput=showCloth
  fixed.onchange=showCloth
  cloth.append(clothTitle,centers,labeled("Hold all four purchases fixed",fixed),
    labeled("PRETEND Cloth travel",phase),button("BEFORE",()=>setPhase(0)),
    button("Half travel",()=>setPhase(.5)),button("First edge",()=>setPhase(.686143407)),
    button("AFTER",()=>setPhase(1)),button("BACK to BEFORE",()=>setPhase(0)),picture,comparison)
  const road = tag("details")
  const roadTitle = tag("summary","Road · Unscrolling and RE-Rolling")
  const roadRead = tag("p")
  roadRead.setAttribute("role","status")
  const heldI = tag("output")
  heldI.dataset.roadOccurrence = ""
  heldI.style.overflowWrap = "anywhere"
  let roadKey
  let obscured = false

  const wrist = wristPanel({tag,button,labeled,select,check(accept,reject) {
    if (!commands) return reject("Gallery unavailable")
    commands({address:1260,direction:"here",angle:0},packet=>{
      result=packet.yt
      accept()
    },reject)
  }})
  function traverse(step, home = false) {
    readVisit(step,home)
    const h=current.yt?.head_trial ?? result?.head_trial
    wrist.update(current,measures.get(key),h ? {
      cloth:clothTrial(h,0).purchases,bent:clothTrial(h,1).purchases,
      curvature:1/.240,five:h.waistband.center
    } : null)
  }
  function readVisit(step, home) {
    const file = current?.file
    const marks = file?.marks
    const path = marks?.road?.visits
    const saved = measures.get(key)
    const stop = file?.refusal || file?.order_refusal ||
      (!marks && "No matching authored draft at ONE.") ||
      (!path?.length && "No authorized proposed Road for this TURN and Pocketing.") ||
      (!saved && "Retain the signed measure and unit.") ||
      (saved.chart !== current.chart && "Return to the original signed chart.") ||
      (saved.binding !== marks.binding && "The measure belongs to a different authored occurrence.")
    heldI.textContent = ""
    if (stop) {
      roadRead.textContent = withheldRoad(stop, saved)
      return
    }
    const visit = Math.min(path.length-1,Math.max(-1,(home ? -1 : saved.visit ?? -1)+step))
    const v = path[visit]
    saved.visit = visit
    saved.last = v ? `Visit ${v.visit}/${path.length}` : "ONE"
    saved.obscured = obscured
    const occurrences = marks.forward.filter(row => row.mark === "I")
    heldI.textContent = !occurrences.length ? "Authored I absent from this TERM." : obscured
      ? "I out of sight in this display trial. The ledger is retained."
      : occurrences.map(i => `Authored I · address ${i.address} · identity ${i.identity}`).join(" / ")
    roadRead.textContent = (v ? `Visit ${v.visit}/${path.length} · ${point(v.point)} · inverse residual ${v.inverse_error.toExponential(3)}` : "BACK at ONE") +
      ` · ${current.door} · FIRST ${current.occasion} · TURN ${current.nav.material_turn} · generation ${file.original_generation} → ${file.observed_generation} · TERM ${marks.term} · ${saved.amount} ${saved.units} from ${saved.originName} ${saved.chart} ${point(saved.origin)} · ONE ${point(saved.pointer)}. Proposed path only. Mark positions, fitted YT Axle and debit NIL.`
  }

  // Every move reads the current registration again. No deferred step can
  // transfer from a stale binding to a newly selected File.
  function roadAction(step, hide = obscured, home = false) {
    const expected = roadKey
    const measureAtRequest = measures.get(key)
    commands({address:result?.netting.address ?? 1260, direction:result?.netting.approach ?? "here", angle:result?.window.angle ?? 0},
      packet => {
        if (expected !== roadKey || measureAtRequest !== measures.get(key)) return
        result = packet.yt
        obscured = hide
        traverse(step, home)
      }, refusal => {
        if (expected !== roadKey || measureAtRequest !== measures.get(key)) return
        heldI.textContent = ""
        wrist.interrupt(refusal)
        roadRead.textContent = withheldRoad(refusal, measureAtRequest)
      })
  }
  road.append(roadTitle,
    button("Unscroll one visit",()=>roadAction(1)),button("RE-Roll one visit",()=>roadAction(-1)),
    button("Withhold I from sight",()=>roadAction(0,true)),
    button("Regard the retained I",()=>roadAction(0,false)),
    button("BACK to original ONE",()=>roadAction(0,false,true)),heldI,roadRead,wrist.host)
  host.append(summary,
    labeled("Groundward address", address), labeled("Netting approach", approach), preview, hold, back,
    status, ledger, direction, geometry, mark,
    labeled("Bellows window for held point", windowPick), labeled("Show .045 Monitor-plane trial", trial),
    frame, reading,
    tag("p", "How far away is this Line FROM HERE FOR you?"),
    labeled("Measure origin", originPick), labeled("Appointed measure", measure), labeled("Measure unit", unit), retain, reReference, returnMeasure, answer, section, cloth, road)

  let current
  let commands
  let key
  let result
  let reference = "originating reference"
  const measures = new Map()

  function marker(color, radius) {
    const element = tag("span")
    Object.assign(element.style, {
      display:"block", position:"absolute", transform:"translate(-50%, -50%)",
      width:"0.875rem", height:"0.875rem", border:`2px solid ${color}`, borderRadius:radius
    })
    return element
  }

  function setMarker(element, p) {
    element.hidden = p.margin < 0
    element.style.display = p.margin < 0 ? "none" : "block"
    element.style.left = `${p.uv[0] * 100}%`
    element.style.top = `${(1 - p.uv[1]) * 100}%`
  }

  const format = n => (n / 1000).toFixed(3)
  const span = limits => limits.map(format).join(" → ")
  const margin = n => n.toFixed(9)
  const describe = p => p.misses.length ? `MISS ${p.misses.join(" and ")}` :
    p.margin === 0 ? "edge contact" : "HIT"

  function previewAt(feedback = "") {
    if (!current || !commands) return
    const value = address.valueAsNumber
    if (!Number.isFinite(value) || !address.validity.valid) {
      status.textContent = "Elect an address from TRUE Line 1.170 through 1.320 at one-thousandth precision."
      return
    }
    commands({address: Math.round(value * 1000), direction:approach.value, angle:Number(windowPick.value)}, packet => {
      result = packet.yt
      status.textContent = feedback || result.first_missing
      render()
    }, refusal => { status.textContent = refusal })
  }

  function render() {
    if (!result) return
    drawSection()
    cloth.hidden = false
    showCloth()
    const l = result.ledger
    const p = result.netting
    const w = result.window
    const u = result.u13
    const c = result.collar
    ledger.textContent = `Common .010 ${span(l.common)} · HERE and OVER ACROSS halves ${l.halves.map(span).join(" / ")} · TWO .015 flanks ${l.flanks.map(span).join(" / ")} · center steps ${l.steps.map(format).join(" → ")} · BACK ${l.reverse.map(format).join(" → ")}. YT₁ references XT₂ at 1.245. YT₂ references XT₃ at U13 1.260. Collar .010 ${span(l.collar_common)}. FOUR .020 source faces ${l.four_faces.join(" → ")} · same-occurrence transfer NIL.`
    direction.textContent = `PRETEND ${format(p.address)} · ${p.approach === "here" ? "TOWARD HERE" : "OVER ACROSS"} · from TRUE Line ${format(p.from_terminal)} · from 1.320 ${format(p.from_upper)} · signed from U13 ${format(p.signed_from_u13)}. World conversion and actual Netting NIL.`
    geometry.textContent = u
      ? `Filed ${u.id} · CENTER ${point(u.center)} · ZEROETH ${point(u.zeroeth.direction)} · tines ${u.tines.map(t => t.endpoints.map(point).join(" → ")).join(" / ")}. Valve ${point(c.from)} → Collar ${point(c.toward)} · signed offset ${point(c.vector)} · inverse ${point(c.inverse)} · Valve Y minus TRUE Line scalar ${margin(c.true_line_difference)} · Station 24 rise ${margin(c.station_rise)} · Valve–Collar elevation difference ${margin(c.elevation_change)}. HEAD/TAIL cylinder and Pan transform NIL.`
      : "Filed U13 geometry unavailable. HEAD/TAIL cylinder NIL."
    mark.textContent = `Original ONE ${point(result.original.point)} · prepared COB ${point(result.marks.prepared)} · actual ${point(result.marks.actual)} · authored TERM ${result.original.authored_term ?? "NIL"} · ordered marks ${result.original.authored_order?.length ?? "NIL"}.`
    frame.style.aspectRatio = String(w.width / w.height)
    setMarker(ring, w.held)
    setMarker(displaced, w.lowered)
    if (!trial.checked) displaced.style.display = "none"
    reading.textContent = `${w.angle}° · held point ${point(w.held.point)} · ${describe(w.held)} · margin ${margin(w.held.margin)} · left/right/lower/upper ${point(w.held.edges)}. ` +
      (trial.checked ? `.045 Monitor-plane trial ${describe(w.lowered)} · margin ${margin(w.lowered.margin)}. ` : "") +
      `Native Glass NEAR/REAR ${w.native_depths.map(d => `t ${margin(d.parameter)} ${d.finite ? "inside segment" : "beyond segment"}`).join(" / ")}. Trial .010 rim margin ${margin(w.lowered.margin - .010)}. Current Regard disk, physical rim calibration, silhouette and fold passage NIL in this comparison.`
    renderMeasure()
  }

  function renderMeasure() {
    traverse(0)
    const saved = measures.get(key)
    answer.textContent = saved
      ? `${saved.amount} ${saved.units} · ${reference} · source ${saved.originName === "table" ? "TABLE" : "Seat"} ${saved.chart} ${point(saved.origin)} · bearing ${saved.bearing}° · retained ONE pointer ${point(saved.pointer)}.`
      : ""
  }

  windowPick.onchange = () => previewAt()
  trial.onchange = render
  host.ontoggle = () => { if (host.open && !result) previewAt() }

  return {
    host,wrist,
    axis() {
      const h=current?.yt?.head_trial ?? result?.head_trial
      if (!h) return null
      const [a,b]=h.axle
      const center=a.map((x,i)=>(x+b[i])/2-h.waistband.zero[i])
      return h.waistband.basis.map(v=>v.reduce((sum,x,i)=>sum+x*center[i],0))
    },
    close() { host.open = false },
    update(packet, request) {
      const identity = JSON.stringify([packet.occasion, packet.door, packet.draft.first, packet.file?.election, packet.file?.placement?.source ?? null])
      if (key !== identity || packet.chart !== current?.chart) {
        const reopen = host.open
        result = null
        status.textContent = ledger.textContent = direction.textContent = geometry.textContent = mark.textContent = reading.textContent = ""
        ring.style.display = displaced.style.display = "none"
        reference = "originating reference"
        key = identity
        restoreFields()
        if (reopen) queueMicrotask(() => { if (!result && host.open) previewAt() })
      }
      current = packet
      if (result && !packet.yt && result.original.authored_term !== (packet.file?.marks?.term ?? null)) {
        result = null
        mark.textContent = ""
        if (host.open) queueMicrotask(()=>{if (!result && host.open) previewAt()})
      }
      const nextRoad = JSON.stringify([key,packet.chart,packet.file?.marks?.binding])
      if (nextRoad !== roadKey) {
        roadKey = nextRoad
        obscured = measures.get(key)?.obscured ?? false
      }
      renderMeasure()
      cloth.hidden = !result
      section.hidden = !packet.yt && !result
      drawSection()
      commands = request
    }
  }
}

// Both views use equal World scales and the same native operands.
function drawPlate(canvas,h,d,origin,mode,wide,visit) {
  const c = canvas.getContext("2d")
  const p = h.section
  const bar = [3,1.63,-3+d]
  c.fillStyle = "#112434"
  c.fillRect(0,0,900,490)
  c.font = "19px sans-serif"
  for (const plan of [true,false]) {
    const left = plan ? 0 : 450
    const xy = ([x,y,z])=>wide
      ? [left+25+((plan ? x : z)-(plan ? h.six[0][0] : h.six[0][2]))*64,438-((plan ? z : y)-(plan ? h.six[0][2] : h.six[0][1]))*64]
      : [left+225+(plan ? x-3 : z+2.3)*132,438-(plan ? z+3.8 : y)*132]
    function line(points,color,width=3) {
      c.strokeStyle=color
      c.lineWidth=width
      c.beginPath()
      points.forEach((q,i)=>i ? c.lineTo(...xy(q)) : c.moveTo(...xy(q)))
      c.stroke()
    }
    c.save()
    c.beginPath()
    c.rect(left+6,42,438,435)
    c.clip()
    for (const k of Object.keys(h.stock)) {
      const [a,b] = h.stock[k].map(xy)
      c.strokeStyle = "#92acbe"
      c.lineWidth = 2
      c.strokeRect(...a,b[0]-a[0],b[1]-a[1])
    }
    line(h.rail.map(v=>v.native),"#a798ff",2)
    c.fillStyle="#a798ff"
    c.beginPath()
    c.arc(...xy(visit),6,0,Math.PI*2)
    c.fill()
    line([...h.square,h.square[0]],"#4a9aab",2)
    line([p.Lknee,bar,p.Rknee],"#ffbd5b",4)
    line([p.Leye,p.Reye],"#fff",5)
    line([p.eye,p.trial],"#f68eb8",5)
    const a = origin ? p.trial : p.eye
    const v = {up:[0,1,-1],down:[0,-1,1],parallel:[0,0,1],projection:[0,-1,0]}[mode]
    line([a,a.map((n,i)=>n+v[i]*(v[1]<0?a[1]:2))],"#a5eca2")
    line([a,[3,2.4,-1]],"#eee",2)
    for (const q of [bar,p.Lknee,p.Rknee,p.head,p.trial,p.eye]) {
      c.fillStyle = q===p.head ? "#f68eb8" : "#fff"
      c.beginPath()
      c.arc(...xy(q),4,0,Math.PI*2)
      c.fill()
    }
    c.restore()
    c.fillStyle="#fff"
    c.fillText(plan?"A · PLAN   +Z ↑":"A · ELEVATION   +Y ↑   +Z →",left+16,28)
  }
  c.fillStyle="#fff"
  c.fillText("Gold · knees      Blue · HERE      Green · Regard      Pink · HEAD",18,478)
}

// Station 26's detached bend keeps the material addresses and both trial ears fixed.
// The center of this comparison is not an installed Waistband pivot.
export function clothTrial(h, t, fixed = false) {
  if (!Number.isFinite(t) || t < 0 || t > 1) throw new RangeError("Outside PRETEND travel")
  const w = h.waistband
  const [a,b,c] = w.cloth
  const half = (b[0]-a[0])/2
  const height = c[1]-b[1]
  const center = a[0]+half
  const signed = p => w.zero.map((x,i)=>x+p.reduce((n,v,j)=>n+v*w.basis[j][i],0))
  const k = t / .240
  const bottom = a[1]-.170*t
  const rear = a[2]+.130*t
  const position = (s,v) => [
    center+(k ? Math.sin(k*s)/k : s),
    bottom+v*height,
    rear+(k ? 2*Math.sin(k*s/2)**2/k : 0)
  ]
  const corners = [[-half,0],[half,0],[half,1],[-half,1]].map(([s,v])=>position(s,v))
  const [,wy,wz] = w.native_center
  const radial = ([,y,z])=>Math.hypot(y-wy,z-wz)
  const rigidGap = radial(a)-radial(h.section.trial)
  const blocked = fixed && t>0
  const ears = ["Lear","Rear"].map((id,i)=>{
    const archive = h.section[id]
    const p = archive.map((n,j)=>n+h.section.trial[j]-h.section.head[j])
    const gap = p[2]-rear
    const v = (p[1]-bottom)/height
    const short = p[2]-corners[0][2]
    const base = {id, archive:signed(archive), ear:signed(p), native:p, gap, v, short,
      archiveMiss:a[1]-archive[1], archiveGap:archive[2]-a[2], below:bottom-p[1]}
    if (blocked) return {...base,status:"WITHHELD · fixed endpoints"}
    if (v < -1e-9 || v > 1+1e-9) return {...base,status:"MISS · outside height"}
    if (!k || short > 1e-9) return {...base,status:"MISS · short of ear depth"}
    const s = (i ? -1 : 1)*Math.min(half,Math.acos(1-k*gap)/k)
    const hit = position(s,v)
    const distance = (i ? -1 : 1)*(hit[0]-p[0])
    if (distance < 0) return {...base,status:"MISS · backward"}
    const recovered = Math.atan2(k*(hit[0]-center),1-k*(hit[2]-rear))/k
    const vertical = (hit[1]-bottom)/height
    const check = position(recovered,vertical)
    const inverseError = Math.hypot(...check.map((n,j)=>n-hit[j]),recovered-s,vertical-v)
    if (Math.abs(recovered)>half+1e-9 || vertical<0 || vertical>1 || inverseError>1e-9)
      return {...base,status:"WITHHELD · inverse outside Cloth"}
    return {...base,inverseError,status:Math.abs(short)<1e-9 ? "EDGE" : "PRETEND interior",
      s,distance,hit:signed(hit)}
  })
  return {ears,blocked,rigidGap,purchases:blocked ? w.cloth.map(signed) : corners.map(signed),
    curve:Array.from({length:49},(_,i)=>position(half*(i/24-1),0)),height}
}

function clothPlate(canvas,trial) {
  const ctx = canvas.getContext("2d")
  ctx.fillStyle="#112434"
  ctx.fillRect(0,0,900,390)
  for (const plan of [true,false]) {
    const x = plan ? 225 : 675
    const xy = p => [x+385*(p[0]-3),340-385*(plan?p[2]+3.55:p[1]-1.35)]
    ctx.strokeStyle="#6bd4db"
    ctx.lineWidth=4
    for (const offset of plan?[0]:[0,trial.height]) {
      ctx.beginPath()
      trial.curve.forEach(([a,b,c],i)=>{
        const q=xy([a,b+offset,c])
        if (i) ctx.lineTo(...q)
        else ctx.moveTo(...q)
      })
      ctx.stroke()
    }
    for (const ear of trial.ears) {
      ctx.fillStyle="#ffbd5b"
      ctx.beginPath()
      ctx.arc(...xy(ear.native),7,0,Math.PI*2)
      ctx.fill()
    }
    ctx.font="20px sans-serif"
    ctx.fillStyle="#fff"
    ctx.fillText(plan?"PLAN   +Z ↑":"ELEVATION   +Y ↑",x-192,30)
  }
  ctx.fillText("Native A    ·    Gold  trial ears    ·    Blue  Cloth edges",36,378)
}


export function withheldRoad(reason, saved) {
  const last = saved?.last
    ? "Last qualified reference held at " + saved.last + ". No movement or relinquishment inferred."
    : "No qualified visit for this election."
  return `Withheld · ${reason} ${last} Road–Gauge MISS. Mark positions NIL.`
}
