import {fitmentTreadmillStep} from "./elementary_opening_fitment.js"

const fmt = n => Number(n.toFixed(9))
const xyz = p => "(" + p.map(fmt).join(", ") + ")"
const delta = (a,b) => a.map((x,i)=>x-b[i])

export function reference(distance,anchor,spacing) {
  if (!Number.isInteger(anchor) || anchor<0 || anchor>100 || !(spacing>0) ||
      ![distance,spacing].every(Number.isFinite)) throw new RangeError("Invalid scale")
  const local = distance-anchor/100
  return {local,interval:local/spacing,back:anchor/100+local/spacing*spacing}
}

// Only a signed proposal is sampled. A visit index is never a distance.
export function advance(visits,state,command,count,stops=[]) {
  if (!["forward","reverse","rest","brake","stop"].includes(command) ||
      !Number.isInteger(count) || count<1 || count>120) throw new RangeError("Invalid drive")
  const legs = []
  let length = 0
  for (let i=1;i<visits.length;i++) {
    const from = visits[i-1].point
    const v = delta(visits[i].point,from)
    const span = Math.hypot(...v)
    if (!Number.isFinite(span)) throw new RangeError("Invalid segment")
    if (span>0) legs.push({i,from,v,span,start:length})
    length+=span
  }
  if (!legs.length) throw new RangeError("No developed Road")
  if (stops.some(x=>!Number.isFinite(x) || x<0 || x>length)) throw new RangeError("Stop outside course")
  const course = {length,stations:[0,...stops,length]}
  let drive = {distance:state?.distance ?? 0,velocity:state?.velocity ?? 0,reverse:command==="reverse"}
  const crossings = [], spans=[]
  for (let i=0;i<count;i++) {
    const before = drive.distance
    if (command==="stop") drive.velocity=0
    else drive = fitmentTreadmillStep(drive,course,["forward","reverse"].includes(command)?"working":command,1/120)
    const after = drive.distance
    const direction = Math.sign(after-before)
    // Split each increment at bends. A repeated vertex contributes no distance.
    for (const leg of direction<0 ? [...legs].reverse() : legs) {
      const lo=Math.max(leg.start,Math.min(before,after))
      const hi=Math.min(leg.start+leg.span,Math.max(before,after))
      if (hi<=lo) continue
      const amount=direction*(hi-lo)
      if (spans.at(-1)?.leg===leg.i && Math.sign(spans.at(-1).amount)===direction)
        spans.at(-1).amount+=amount
      else spans.push({leg:leg.i,amount})
    }
    const tick = n => direction>0 ? Math.floor(n*100+1e-9) : Math.ceil(n*100-1e-9)
    if (direction) for(let k=tick(before)+direction;direction*(tick(after)-k)>=0;k+=direction) crossings.push(k)
    if (direction && !drive.velocity && course.stations.includes(after)) break
  }
  const d = drive.distance
  const leg = legs.find(l=>d<l.start+l.span) ?? legs.at(-1)
  const pose = leg.from.map((x,i)=>x+leg.v[i]*(d-leg.start)/leg.span)
  const inverse = leg.start+Math.hypot(...delta(pose,leg.from))
  return {...drive,leg:leg.i,pose,inverse,crossings,length,spans}
}

export function wristPanel({tag,button,labeled,select,check}) {
  const host = tag("section")
  const read = tag("p")
  read.dataset.wrist = ""
  read.style.overflowWrap="anywhere"
  const feedback = tag("p")
  feedback.setAttribute("role","status")
  const trial = tag("p"), motion = tag("p"), scale = tag("p")
  const choices = tag("div")
  let held, stage, lastTrial, active, drive, record
  let serial=0, interrupted=false
  const say = message => { feedback.textContent=message }
  const anchor=tag("input"), spacing=tag("input")
  Object.assign(anchor,{type:"number",min:0,max:100,step:1,value:25})
  Object.assign(spacing,{type:"number",min:.001,step:.001,value:.01})
  function showScale() {
    if (!anchor.validity.valid || !spacing.validity.valid || !anchor.value || !spacing.value) {
      scale.textContent="Withheld · Choose boundary 0–100 and positive spacing."
      return
    }
    const a=anchor.valueAsNumber, s=spacing.valueAsNumber
    scale.textContent="ONE · 100 × .01 EX-TENT. Positive along Road. Local ZERO at "+a+
      " · interval "+s+" EX-TENT. "+[0,.25,.5,drive?.distance??0].map((d,i)=>{
        const r=reference(d,a,s)
        return (i===3?"COB":"Tick "+d*100)+" → "+fmt(r.local)+" EX-TENT · "+fmt(r.interval)+" intervals · BACK "+fmt(r.back)
      }).join(" / ")
  }
  anchor.oninput=spacing.oninput=showScale
  function paint() {
    read.textContent=held ? (active?"Held":"Historical · verification required")+" · "+held.label : "No Wrist election. Lift alone selects nothing."
    trial.textContent=stage ? "Pending EM-PLACEMENTING · "+stage+" · Continue or withdraw. Placement authority NIL. Regarding remains free." : lastTrial || "No pending placement."
    if (stage) read.textContent+=" Pending EM-PLACEMENTING · "+stage+" Continue or withdraw in Wrist at FIVE."
    const d=drive
    motion.textContent=d ? "PRETEND COB · signed segment "+d.leg+" "+xyz(d.pose)+" · distance "+fmt(d.distance)+
      " · inverse "+fmt(d.inverse)+" · velocity "+fmt(d.velocity)+" · crossings "+(d.crossings.join(" → ")||"none")+
      " · signed spans "+(d.spans.map(s=>s.leg+" → "+fmt(s.amount)).join(" / ")||"none")+
      " · remainder "+fmt(d.distance-Math.floor(d.distance*100+1e-9)/100)+" EX-TENT. Acquired Road receipt NIL." : "COB parked. No acquired Road receipt."
    showScale()
  }
  function interrupt(reason) {
    serial++
    interrupted=true
    active=false
    if (drive) drive.velocity=0
    say(reason+" · Drive stopped. Recheck the original File and order. No automatic replay.")
    paint()
  }
  function run(fn,conflict=false,elect=false) {
    if (conflict && stage) return say("Pending trial held. Continue staging or explicitly withdraw before changing the Purchase.")
    if (!record || (!elect && !active)) return say("Recover the exact election and measure first. Regarding remains free.")
    const id=++serial, expected=record.key, generation=record.generation
    check(()=>{
      if (id!==serial || expected!==record?.key || (!elect && !active)) return
      if (generation!==record.generation) return say("Generation changed. Binding rechecked. Repeat the command explicitly.")
      say("")
      fn()
      paint()
    },reason=>{if (id===serial) interrupt(reason)})
  }
  const fixed=select([["0","1"],["1","2"],["2","3"],["3","4"]])
  const moving=select([["1","2"],["2","3"],["3","4"],["0","1"]])
  const axis=select([["0","X"],["1","Y"],["2","Z"]])
  const support=select([["fixed","Both fixed"],["travel","Traveling support"]])
  function propose() {
    if (stage) return say("Pending trial retained. Withdraw before another trial.")
    const a=+fixed.value,b=+moving.value,j=+axis.value
    const cloth=record.geometry?.cloth
    if (!cloth || a===b) return say("Select distinct signed Cloth addresses with the U13 comparison present.")
    const start=cloth[a], end=cloth[b], proposed=end.slice()
    proposed[j]+=.1
    const length=Math.hypot(...delta(end,start)), chord=Math.hypot(...delta(proposed,start))
    const back=proposed.slice()
    back[j]-=.1
    const extra=Math.max(0,chord-length)
    stage="Cloth "+(a+1)+" fixed "+xyz(start)+" · "+(b+1)+" original "+xyz(end)+" → trial "+xyz(proposed)+
      " · +.100 "+ "XYZ"[j]+" · inverse −.100 "+xyz(back)+" · original straight length "+fmt(length)+
      " · chord "+fmt(chord)+" · extra length "+fmt(extra)+" · curvature NIL. "+
      (support.value==="fixed"?"Fixed support refuses travel.":extra?"Unstretched span refuses extension.":"Travel mount unverified.")
    lastTrial=""
  }
  function bend() {
    if (stage) return say("Pending trial retained. Withdraw before another trial.")
    const g=record.geometry
    if (!g) return say("U13 Cloth is missing.")
    const span=(points)=>Math.hypot(...delta(points[1],points[0]))
    const length=span(g.cloth), chord=span(g.bent)
    const fixedEnds=support.value==="fixed"
    stage="Four Cloth addresses · original "+g.cloth.map(xyz).join(" / ")+" · moving trial "+g.bent.map(xyz).join(" / ")+
      " · developed "+fmt(length)+" · chord "+fmt(chord)+" · curvature "+fmt(g.curvature)+
      " per EX-TENT · moving extra length 0. "+(fixedEnds?
        "Fixed original chord refuses unstretched bend. Required extra length at that curvature is impossible beyond the diameter.":
        "Moving trial only. Mount and Sacral PITTONING drive unverified.")
  }
  const command=(label,mode,n=60)=>button(label,()=>run(()=>{
    try { drive=advance(record.visits,drive,mode,n) } catch (error) { interrupt(error.message) }
  }))
  host.append(tag("h4","Wrist at FIVE · one original Purchase"),choices,feedback,trial,
    labeled("Fixed Cloth address",fixed),labeled("Traveling Cloth address",moving),labeled("Signed axis",axis),labeled("Supports",support),
    button("Stage displacement",()=>run(propose)),button("Stage bend",()=>run(bend)),
    button("Continue staging",()=>say(stage?"Trial held. Regarding remains free.":"No pending trial.")),
    button("Resolve placement",()=>say(stage?"Refused · No mounted receiver or placement authority. Trial held.":"No pending trial.")),
    button("Withdraw trial",()=>{serial++;if(stage) lastTrial="Withdrawn · "+stage;stage=null;say("No pending trial. Purchase unchanged.");paint()}),
    tag("h4","NAV-STEPPING · PRETEND · finite 1/120 s samples"),
    labeled("Original anchor tick",anchor),labeled("Comparison interval in EX-TENT",spacing),scale,motion,
    command("One working tick","forward",1),command("Drive 60 ticks","forward"),command("Reverse 60 ticks","reverse"),
    command("Coast 60 ticks","rest"),command("Brake 60 ticks","brake"),
    button("Stop immediately",()=>{serial++;if(drive) drive=advance(held.visits,drive,"stop",1);paint()}),
    button("Recheck Wrist",()=>check(()=>say(active?"Same binding verified. No replay.":"Original binding missing."),interrupt)))
  host.addEventListener("focusout",e=>{if(!host.contains(e.relatedTarget)) serial++})
  const blur=()=>interrupt("Focus lost")
  host.onfocusin=()=>window.addEventListener("blur",blur,{once:true})
  host.onfocusout=e=>{if(!host.contains(e.relatedTarget)) window.removeEventListener("blur",blur)}
  paint()
  return {host,read,interrupt,verified(){interrupted=false},get pending(){return !!stage},update(packet,saved,geometry) {
    const file=packet.file, marks=file?.marks, w=marks?.wrist
    const valid=w && saved && marks.road?.registration && marks.binding && file.election && saved?.binding===marks.binding && saved.chart===packet.chart &&
      !file.refusal && !file.order_refusal && marks.road?.visits.length>1
    const key=valid && JSON.stringify([file.election,marks.binding,packet.chart,saved.amount,saved.units,saved.originName])
    if (key!==record?.key) {
      serial++
      choices.replaceChildren()
      if(valid) for(const row of marks.forward.filter(r=>r.mark==="I")) {
        choices.append(button("Hold I at address "+row.address,()=>run(()=>{
          if (held?.key!==key || held.identity!==row.identity) { drive=null; lastTrial="" }
          held={key,identity:row.identity,visits:record.visits}
          record.refresh()
        },true,true)))
      }
    }
    record=valid ? {key,visits:marks.road.visits,generation:file.observed_generation,geometry,refresh} : null
    function refresh() {
      const row=valid && marks.forward.find(r=>r.identity===held?.identity && r.mark==="I")
      const activeBefore=active
      active=!!(!interrupted && held && held.key===key && row)
      if (active && geometry) held.five=geometry.five
      if (active) held.label="I at authored address "+row.address+" · "+row.identity+" · "+saved.last+
        " · "+packet.owner+" · "+packet.door+" · "+w.holding+" · "+w.pocket+" · FIRST "+packet.occasion+
        " · revision "+w.revision+" · parent "+(w.predecessor??"NIL")+" · ancestry "+w.ancestry+
        " · TERM "+marks.term+" · TURN "+packet.nav.material_turn+" · generation "+file.original_generation+" → "+file.observed_generation+
        " · "+saved.originName.toUpperCase()+" "+saved.amount+" "+saved.units+" "+xyz(saved.origin)+" · signed ONE "+saved.chart+" "+xyz(saved.pointer)+" · Purchasing FIVE "+(held.five?xyz(held.five):"NIL")+" · physical I NIL."
      else if(held && activeBefore) interrupt(file?.refusal || file?.order_refusal || "Original election, order or measure missing")
      paint()
    }
    refresh()
  }}
}
