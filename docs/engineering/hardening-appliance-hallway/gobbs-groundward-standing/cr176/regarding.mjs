const root = location.pathname
const byId = id => document.getElementById(id)
const set = (id,text) => {byId(id).textContent=text}
const value = id => byId(id).value
const listen = (id,event,fn) => byId(id).addEventListener(event,fn)
const press = (id,on) => byId(id).setAttribute("aria-pressed",String(on))
const pressed = id => byId(id).getAttribute("aria-pressed")==="true"
const point = p => "(" + p.map(x=>x.toFixed(5)).join(", ") + ")"
const decimal = n => n.toFixed(9)
const signed = n => (n>0?"+":"") + (Math.abs(n)<1e-9?0:n).toFixed(5)
const svgNS = "http://www.w3.org/2000/svg"
const ink = "#284b43", projection = "#007167", refusal = "#9d4b23", comparison = "#684b77"

async function get(path) {
  const response=await fetch(root+path,{cache:"no-store"})
  if(!response.ok) throw new Error("Served PRETEND reading unavailable")
  return response.json()
}
const source=await get("/station")
let target="", holdingMethod="", controller, lastCurve=null
let releaseComparison=null

function draw(svg,tag,attrs,caption) {
  const el=document.createElementNS(svgNS,tag)
  for(const [name,value] of Object.entries(attrs)) el.setAttribute(name,value)
  if(caption) el.textContent=caption
  svg.append(el)
}
function edge(svg,a,b,color,dash="",width=2) {
  draw(svg,"line",{x1:a[0],y1:a[1],x2:b[0],y2:b[1],stroke:color,"stroke-width":width,"stroke-dasharray":dash})
}
function mark(svg,p,title,color=ink) {
  draw(svg,"circle",{cx:p[0],cy:p[1],r:4,fill:color})
  draw(svg,"text",{x:p[0]+5,y:p[1]-6,fill:color,"font-size":11},title)
}
function option(id,key,label=key) { byId(id).add(new Option(label,key)) }
function hold(id,method) {
  if(target!==id) releaseComparison=null
  target=id
  holdingMethod=method
  byId("bar-target").value=id
  for(const button of byId("doors").children) button.setAttribute("aria-pressed",String(button.dataset.target===target))
  update()
}

set("station", source.audit.occurrence+" · authoritative fixture readback TURN "+source.audit.turn+
  " · sequence "+source.audit.sequence+" · String "+source.audit.string)
set("seat","Seat A "+point(source.seat)+" · fixed TABLE Camera "+point(source.camera)+
  " · original FROM "+source.audit.originalFrom.map(point).join(" → "))
const gallery=byId("gallery")
for(const [i,row] of source.plan.entries()) {
  const heading=(angle,radius)=>[147+Math.sin(angle*Math.PI/180)*radius,123-Math.cos(angle*Math.PI/180)*radius]
  const regular=heading(row.regular,82)
  const survey=heading(row.survey,18*Math.hypot(row.centerA[0]-source.seat[0],row.centerA[2]-source.seat[2]))
  edge(gallery,[147,123],regular,ink)
  edge(gallery,[147,123],survey,refusal,"3 4")
  mark(gallery,regular,String(i+1).padStart(2,"0"))
  const button=document.createElement("button")
  button.type="button"
  button.dataset.target=row.id
  button.textContent=row.id
  button.title="Survey "+row.survey.toFixed(2)+"° · Regular "+row.regular+"°"
  button.setAttribute("aria-pressed","false")
  button.addEventListener("click",()=>hold(row.id,"Finger"))
  byId("doors").append(button)
}
mark(gallery,[147,123],"NINTH")
const here=document.createElement("button")
here.type="button"
here.dataset.target="SEATED/HERE"
here.textContent="Signed HERE"
here.setAttribute("aria-pressed","false")
here.addEventListener("click",()=>hold("SEATED/HERE","Finger"))
byId("doors").append(here)
for(const p of source.parts) option("bar-target",p.id,p.label)
for(const [i,label] of source.localSettings.entries()) option("veil",i,label)
for(const id of ["from","toward"]) for(const name of source.marks) option(id,name,name)
byId("from").value="PARTICULAR"
byId("toward").value="SIX"
byId("veil").value="3"
for(const entry of source.history) {
  const tr=byId("history").insertRow()
  for(const name of ["term","turn","balance","display"]) tr.insertCell().textContent=entry[name]
}

const plan = p => [31+(p[0]+1)*27,135-(p[2]+3)*17]
const side = p => [22+(p[2]+8.5)*29,191-p[1]*47]
function plates(reading) {
  for(const [id,transform] of [["plan",plan],["elevation",side]]) {
    const plate=byId(id)
    plate.replaceChildren()
    mark(plate,transform(source.seat),"Seat")
    const sight=reading.sight
    if(!sight) continue
    const [eye,hit]=[transform(sight.eye),transform(sight.target)]
    const section=sight.corners.map(transform)
    const opening=sight.opening.map(transform)
    if (!sight.obstruction || reading.projected) {
      for(let i=0;i<4;i++) edge(plate,section[i],section[(i+1)%4],projection,"",1.5)
    }
    for(let i=0;i<4;i++) edge(plate,opening[i],opening[(i+1)%4],refusal,"",2)
    const stop=sight.obstruction ? transform(sight.obstruction.point) : hit
    edge(plate,eye,stop,ink)
    mark(plate,eye,"FROM Eye")
    if(sight.obstruction) mark(plate,stop,"Monitor",refusal)
    if(reading.projected) {
      edge(plate,stop,hit,projection,"6 5",2.5)
      mark(plate,hit,"PRETEND",projection)
    } else if (!sight.obstruction) mark(plate,hit,"Section")
    if(reading.gauge) {
      const [a,b]=reading.gauge.pair.map(id=>reading.gauge.marks[id])
      if(a) mark(plate,transform(a.view),"FROM Mark",comparison)
      if(b) mark(plate,transform(b.view),"TOWARD Mark",comparison)
      if(a&&b) edge(plate,transform(a.view),transform(b.view),comparison,"2 3",2)
      mark(plate,transform(reading.gauge.pivotOrigin),"Gauge pivot",comparison)
    }
  }
}

function formatCurve(road) {
  return road.lock.toUpperCase()+" · station "+road.station+" · "+road.degrees+"° · held "+point(road.held)+
    " · developed "+decimal(road.developed)+" · comparison travel "+road.fraction.toFixed(2)+
    " · actual carried fraction NIL · ratio "+decimal(road.comparisonRatio)
}
function render(reading) {
  set("particular", reading.source ? holdingMethod+" · "+reading.source.id+" · "+point(reading.source.coordinates) :
    target ? "Particular unavailable in this Regard" : "Quiet · no Particular held")
  set("view",reading.view)
  set("section-read",reading.sight ? reading.sight.angle+"° section at t=1.000000000, u=v=.5 · common line misses by .590 EX-TENT." : "Select a Particular.")
  const eye=reading.sight
  set("eye-read",eye?.obstruction ? "Monitor first at t="+decimal(eye.obstruction.t)+"." :
    eye ? "Opening plane at t="+decimal(eye.openingPlaneT)+", beyond the endpoint." : "Quiet")
  set("light-read",eye ? "Separate Light FROM "+point(eye.light.origin)+" · original ray/section "+eye.light.section+" · qualified path NIL." : "No emission established.")
  const gauge=reading.gauge
  set("measure", gauge?.components ? "ACROSS "+signed(gauge.components.across)+" · UP BY "+signed(gauge.components.up)+
    " · OUT BY "+signed(gauge.components.out) : gauge?.missing ?? "Elect SEE THROUGH to work the Gauge.")
  set("pinned",gauge ? gauge.pair.join(" → ")+" · "+gauge.chart+
    " · native points held · A04/12 radial "+gauge.radial.map(signed).join(" / ") : "")
  set("stewardship",reading.steering.owner+" · requested "+source.localSettings[reading.steering.requested]+
    " · effective "+source.localSettings[reading.steering.effective]+
    (value("owner")==="peer"?" · host aperture held by receiving owner.":""))
  const hailing=reading.hailing
  set("bell",hailing.disposition==="relevant"?"Relevant · "+hailing.eligible.address:hailing.disposition)
  set("hailing-reading",hailing.disposition==="relevant"?
    hailing.source+" → "+hailing.bug+" → "+hailing.receiver+". The finite Eye-to-Bug comparison hits /02. Actual Light, Bell and receipt NIL.":"")
  set("cup",hailing.disposition==="relevant"?
    "Purchasing FIVE A "+point(hailing.cupCandidates.purchasingFIVE)+" · prepared TWO A "+point(hailing.cupCandidates.preparedTWO)+
    " · separate rear Cup "+signed(hailing.cupCandidates.rearCupAlongRegard)+" along prepared Regard.":"Sounding Cup · silent · RE-SOUNDING PENDING UN-BUTTONING")
  lastCurve=reading.curve
  set("curve",lastCurve?formatCurve(lastCurve):"Choose a Particular.")
  set("comparison",retainedCurve()&&reading.source?"Held comparison · "+formatCurve(retainedCurve()):"")
  plates(reading)
}

async function update() {
  controller?.abort()
  const request=new AbortController()
  controller=request
  const input=new URLSearchParams({
    target, slice:value("slice"), setting:value("veil"), owner:value("owner"), hailing:value("hailing"),
    see:pressed("see")?"1":"0",reverse:pressed("reverse")?"1":"0",from:value("from"),toward:value("toward"),
    pivot:value("pivot"),station:value("pull"),lock:value("lock")
  })
  set("angle",value("pivot")+"°")
  set("step",value("pull"))
  try {
    const reply=await fetch(root+"/read?"+input,{signal:request.signal,cache:"no-store"})
    if(!reply.ok) throw new Error("Unreadable source")
    const reading=await reply.json()
    if(!request.signal.aborted) render(reading)
  } catch(error) {
    if(!request.signal.aborted) set("view","Served PRETEND read unavailable")
  }
}

listen("bar-hold","click",()=>hold(value("bar-target"),"Bar"))
listen("see","click",()=>{press("see",!pressed("see"));update()})
listen("return","click",()=>{press("see",false);update()})
listen("reverse","click",()=>{press("reverse",!pressed("reverse"));update()})
listen("reference","click",()=>{byId("from").value="PARTICULAR";byId("pivot").value=0;press("reverse",false);update()})
listen("withdraw","click",()=>{byId("veil").value="0";press("see",false);update()})
function retainedCurve() {
  if(releaseComparison?.target===target && releaseComparison.occurrence===source.audit.occurrence &&
     value("owner")==="local" && value("veil")!=="0") return releaseComparison.curve
  return null
}
listen("release-pull","click",()=>{
  if(lastCurve) releaseComparison={target,occurrence:source.audit.occurrence,curve:lastCurve}
  byId("pull").value="0"
  update()
})
listen("reference-pull","click",()=>{
  const reference=retainedCurve()
  if(!reference) return
  byId("lock").value=reference.lock
  byId("pull").value=reference.station
  update()
})
for(const id of ["slice","from","toward","veil","hailing","owner","lock"]) listen(id,"change",update)
for(const id of ["pivot","pull"]) listen(id,"input",update)
function displacement() {
  const standing=source.threeSixNine
  const active=pressed("displace")
  const plate=byId("three-six-nine")
  plate.replaceChildren()
  draw(plate,"rect",{x:13,y:15,width:345,height:145,rx:14,fill:"none",stroke:ink,"stroke-width":2})
  draw(plate,"rect",{x:43,y:73,width:121,height:63,rx:8,fill:"none",stroke:comparison})
  draw(plate,"rect",{x:189,y:55,width:146,height:81,rx:8,fill:"none",stroke:projection})
  draw(plate,"text",{x:24,y:34,fill:ink,"font-size":13},"NINE · encompassing")
  mark(plate,[63,115],"THREE · Seat",comparison)
  mark(plate,[275,105],"SIX · Framing",projection)
  edge(plate,[63,115],[275,105],ink,"4 4")
  if(active) {
    mark(plate,[113,94],"OUT BY ONE",refusal)
    edge(plate,[113,94],[275,105],refusal,"4 4")
  }
  set("displaced",(active?"Displaced FROM (+1,0,0)":"Registered FROM")+
    " · comparison +X separation "+(active?standing.displacedOut:standing.originalOut)+
    " · THROUGH-ALONG source and original A coordinates fixed. No mounted coupling inferred.")
}
listen("displace","click",()=>{press("displace",!pressed("displace"));displacement()})
displacement()
update()
