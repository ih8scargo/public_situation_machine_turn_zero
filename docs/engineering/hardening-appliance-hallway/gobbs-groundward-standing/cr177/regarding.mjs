const root=location.pathname
const id=name=>document.getElementById(name)
const text=(name,value)=>{id(name).textContent=value}
const input=name=>id(name).value
const listen=(name,event,callback)=>id(name).addEventListener(event,callback)
const option=(name,value,label=value)=>id(name).add(new Option(label,value))
const press=(name,on)=>id(name).setAttribute("aria-pressed",String(on))
const pressed=name=>id(name).getAttribute("aria-pressed")==="true"
const fixed=(x,d=4)=>x.toFixed(d)
const xyz=p=>"("+p.map(x=>fixed(x,3)).join(", ")+")"
const delta=x=>(x>0?"+":"")+fixed(x)
const svgNS="http://www.w3.org/2000/svg"
const ink="#294e42",accent="#006552",warning="#984820",muted="#677975",plum="#655078"
const marks=["HERE","OPPOSITE","NEAR MARK","FAR MARK","THIRD MEASURE"]

async function get(path,query={}) {
  const result=await fetch(root+path+(Object.keys(query).length?"?"+new URLSearchParams(query):""),{cache:"no-store"})
  if(!result.ok) throw new Error("That source read is unavailable.")
  return result.json()
}
const data=await get("/station")
let mark="NEAR MARK",method="Seated Regard", enteringMark,cardRead
let markRevision=0,cupRevision=0,cardRevision=0
let orderReversed=false
const apertures={
  human:{grant:3,request:3,withdrawn:false},
  gobbs:{grant:2,request:3,withdrawn:false}
}

function shape(svg,tag,attrs,content) {
  const element=document.createElementNS(svgNS,tag)
  for(const [key,value] of Object.entries(attrs)) element.setAttribute(key,value)
  if(content) element.textContent=content
  svg.append(element)
}
function point(svg,where,label,color=accent,shift=[8,-6]) {
  shape(svg,"circle",{cx:where[0],cy:where[1],r:4,fill:color})
  if(label) shape(svg,"text",{x:where[0]+shift[0],y:where[1]+shift[1],
    fill:color,"font-size":11},label)
}
function line(svg,from,to,color=ink,dash="") {
  shape(svg,"line",{x1:from[0],y1:from[1],x2:to[0],y2:to[1],stroke:color,"stroke-width":1.7,"stroke-dasharray":dash})
}
function paths(svg,values,transform,color=ink) {
  values.slice(1).forEach((p,i)=>line(svg,transform(values[i]),transform(p),color))
}
function note(svg,where,label,color=ink) {
  shape(svg,"text",{x:where[0],y:where[1],fill:color,"font-size":11},label)
}

text("standing","Isolated PRETEND · /02 native readback TURN "+data.road.turn+" · Motor sequence "+data.road.after.sequence)
text("fixed","Seat "+xyz(data.surfacing.seat)+" · original Eye "+xyz(data.surfacing.eye)+" · fixed TABLE Camera "+
  xyz(data.surfacing.camera)+" · Monitor front Z −1.010, rear Z −.990, underside Y 1.500. Horse Stanchion retained; an independent signed mount remains unverified.")
text("optical","Original Eye first encounters the Monitor at t="+fixed(data.bellows.obstruction.t,9)+
  ". The section center still reads t="+fixed(data.bellows.sectionHit.t,0)+". The independent Light ray misses that section.")
text("five","Office FIVE → finite compared plane: UV ("+data.five.uv.map(x=>fixed(x,6)).join(", ")+
  "), separation +"+fixed(data.five.separation,6)+" EX-TENTS. Outside the finite receiver. The five Cupping points and installed intervening receiver remain unbound.")
text("road","Native "+data.road.prepared.pocket+" [0,0] · prepared Road "+fixed(data.road.prepared.reservation.developed,9)+
  " EX-TENTS · TURN 0 and Motor sequence 7 before and after. Gauge begin refused: “"+
  data.road.browser.observations[0].firstRefusal+"” No new ticket, receipt, or EX-TENT.")
text("controls","PITTONING and pulling TOWARD HERE is Selectioning toward RE-SEATING. Native begin requires an acquired Road, then issues the current ticket. The first effective tick begins the read. Station arrival remains unbound. The detached VII comparison uses equal opposite ticks and refuses a scrub, stopped tick, and substituted receiver.")
text("pan","Separate Pan "+data.seven.pan.station+" at "+xyz(data.seven.pan.point)+
  " · margin "+fixed(data.seven.pan.margin,2)+". It is a different source from VII station 24.")
text("unbound",data.localities.filter(x=>!x.cards.length).map(x=>x.id+" · "+x.shared).join(" | "))
for(const name of marks){
  option("bar",name)
  option("from",name)
  option("toward",name)
  const button=document.createElement("button")
  button.type="button"
  button.textContent=name
  button.dataset.mark=name
  button.addEventListener("click",()=>hold(name,"Finger"))
  id("finger").append(button)
}
id("bar").value=mark
id("from").value="NEAR MARK"
id("toward").value="FAR MARK"
for(const [n,level] of data.levels.entries()){option("grant",n,level);option("request",n,level)}
for(const row of data.gallery){
  const line=document.createElement("li")
  line.textContent=row.id+" · regular "+fixed(row.regular,0)+"° · survey "+fixed(row.survey,3)+"° · A "+xyz(row.centerA)
  id("gallery").append(line)
}
option("lattice","","No Lanterning election")
for(const node of data.lattice) option("lattice",node.address)
for(const winding of data.helix.points) option("winding",winding.index,"Helical "+winding.index)
for(const locality of data.localities) option("locality",locality.id)
for(const row of data.cards){
  const tr=id("inventory").insertRow()
  for(const val of [row.ordinal+" · "+row.chart,row.occupying,row.reciprocalReturn,row.relation]) tr.insertCell().textContent=val
}

function hold(name,way){enteringMark??=name;mark=name;method=way;id("bar").value=name;updateMark()}
function modelPlate(result) {
  const origin=data.surfacing.origin
  const plan=p=>[33+(p[0]-origin[0])*41,190-(p[2]-origin[2])*38]
  const side=p=>[38+(p[2]-origin[2])*58,190-p[1]*24]
  const screen=p=>[33+p[0]*41,187-p[1]*42]
  const shapeCorners=[[0,0,-3],[6,0,-3],[6,0,1],[0,0,1],[0,0,-3]]
  for(const name of ["plan","side","screen"]) id(name).replaceChildren()
  paths(id("plan"),shapeCorners,plan)
  note(id("plan"),[30,211],"HERE    +X · SIX")
  note(id("plan"),[206,35],"Opposite")
  note(id("plan"),[37,30],"+Z · FOUR")
  paths(id("side"),[[0,0,-3],[0,0,1],[0,+input("depth"),1],[0,+input("depth"),-3],[0,0,-3]],side)
  paths(id("side"),data.surfacing.fixedPost,side,muted)
  point(id("side"),side(data.surfacing.eye),"Eye / fixed Post")
  point(id("side"),side(data.surfacing.camera),"TABLE Camera",plum)
  const [low,high]=data.monitor.bounds
  paths(id("side"),[low,[low[0],high[1],low[2]],high,[high[0],low[1],high[2]],low],side,warning)
  note(id("side"),[side(low)[0]+4,side(low)[1]+15],"Monitor underside")
  line(id("side"),side([0,0,1.25]),side([0,4,1.25]),accent)
  note(id("side"),[230,67],"Billboard")
  point(id("side"),side(result.selected.point),"Mark",plum)
  for(const m of result.all) point(id("plan"),plan(m.point),m.id===mark?"Selected":null,m.id===mark?plum:muted)
  const board=[[0,0],[6,0],[6,4],[0,4],[0,0]]
  paths(id("screen"),board,screen)
  note(id("screen"),[32,213],"Billboard faces seated HERE along −Z")
  if(pressed("throw")){
    point(id("screen"),screen(result.selected.uv),"Held Mark",plum)
    line(id("side"),side(result.selected.point),side([result.selected.point[0],result.selected.point[1],1.25]),plum,"4 4")
  } else note(id("screen"),[65,116],"Elect Throw THROUGH")
}
async function updateMark() {
  const revision=++markRevision
  const result=await get("/mark",{depth:input("depth"),mark,from:input("from"),toward:input("toward")})
  if(revision!==markRevision) return
  for(const button of id("finger").children) button.setAttribute("aria-pressed",String(button.dataset.mark===mark))
  text("held",method+" · "+mark+" · A "+xyz(result.selected.point))
  text("depth-reading",fixed(+input("depth"),2)+" EX-TENT")
  text("flat-facts","Area "+result.area+" · diagonal "+fixed(result.diagonal,5)+" · model volume "+fixed(result.volume,2)+". Plan alone loses +Y.")
  text("inverse",pressed("throw")?
    "Billboard UV ("+result.selected.uv.map(x=>fixed(x)).join(", ")+") · signed depth "+fixed(result.selected.signedDepth)+
    " · inverse "+xyz(result.restored)+". Screen position alone has no inverse.":"Projected view awaits election.")
  text("ambiguity",result.ambiguity.length>1?
    result.ambiguity.map(m=>m.id+" · depth "+fixed(m.signedDepth)).join(" | ")+". First in the +Z comparison: "+result.first+".":
    "One source Mark at this tested screen position.")
  const m=result.measure
  text("measure",m.from+" → "+m.toward+" · ACROSS "+delta(m.across)+" · UP BY "+delta(m.up)+" · OUT BY "+delta(m.out))
  modelPlate(result)
}

function updateOffset(){
  const svg=id("coil")
  svg.replaceChildren()
  const stations=data.helix.points.map(item=>item.point)
  const plan=p=>[72+(p[0]-3)*16,122-(p[2]+3)*16]
  const elevation=p=>[242+(p[2]+3)*28,134-p[1]*49]
  note(svg,[17,24],"Plan")
  note(svg,[187,24],"Elevation")
  paths(svg,stations,plan,muted)
  paths(svg,stations,elevation,ink)
  const chosen=data.helix.points[+input("winding")]
  point(svg,plan(chosen.point),String(chosen.index),plum)
  point(svg,elevation(chosen.point),String(chosen.index),plum)
  const pair=data.helix.samePlan
  text("coil-reading","Helical "+chosen.index+" · "+xyz(chosen.point)+". Stations "+
    pair.map(x=>x.index+" "+xyz(x.point)).join(" and ")+" share plan position.")
  const node=data.lattice.find(item=>item.address===input("lattice"))
  if(node){
    const offset=node.pointA.map((value,i)=>value-node.anchorA[i])
    line(svg,plan(node.anchorA),plan(node.pointA),warning,"4 3")
    point(svg,plan(node.pointA),node.address,warning,[6,14])
    text("lattice-reading",node.address+" · A "+xyz(node.pointA)+" relative offset "+xyz(offset)+
      " · archived Eye "+node.eye+" · Light "+node.light+" · actual emission held.")
  }else text("lattice-reading","All sixteen T/W positions remain latent. Elect one address for comparison.")
}

async function updateCup(){
  const revision=++cupRevision,direction=input("cup"),setting=apertures[direction]
  const r=await get("/cups",{direction,grant:setting.grant,request:setting.request,withdrawn:setting.withdrawn?1:0})
  if(revision!==cupRevision) return
  text("cup-state",r.from+" → "+r.toward+" · "+r.cup+" · originating "+data.levels[r.grant]+
    " · requested "+data.levels[r.request]+" · effective "+data.levels[r.effective])
  id("lines").replaceChildren()
  for(const entry of r.lines){
    const li=document.createElement("li")
    li.textContent=[entry.label,entry.author,entry.file,entry.revision.slice(0,8),entry.term,entry.mark??"authored Mark unavailable",entry.scope].join(" · ")
    id("lines").append(li)
  }
  if(r.frame){
    const li=document.createElement("li");li.textContent="Preceding "+r.preceding+" · receiving frame "+r.frame;id("lines").append(li)
  }
  const svg=id("cups-plate")
  svg.replaceChildren()
  const left=[47,126],right=[293,126],middle=[170,68]
  point(svg,left,"Human HERE")
  point(svg,right,"Gobbs HERE",ink,[-67,-6])
  point(svg,middle,"FIVE · S-E-A-M",warning)
  note(svg,[147,25],"SIX → SEVEN")
  if(r.effective){
    const from=direction==="human"?left:right,to=direction==="human"?right:left
    line(svg,from,middle,accent)
    line(svg,middle,to,accent,"4 4")
    note(svg,[direction==="human"?20:219,158],r.cup)
    note(svg,[direction==="human"?24:223,108],"FROM DOWN UNDER")
    note(svg,[direction==="human"?227:23,86],"UP OVER")
  }
}

function fillCards(ordinal){
  id("card").replaceChildren()
  for(const row of data.cards.filter(row=>row.chart===input("chart"))) option("card",row.id,row.ordinal+" · "+row.title)
  id("card").selectedIndex=ordinal
}
async function updateCard(fromLocal=false){
  const revision=++cardRevision,chart=input("chart")
  const locality=data.localities.find(l=>l.id===input("locality"))
  const chosen=fromLocal?locality.cards.find(row=>row.chart===chart):data.cards.find(row=>row.id===input("card"))
  if(!chosen){
    cardRead=null
    id("previous").disabled=id("next").disabled=true
    for(const name of ["addressing","law","consumers"]) text(name,"")
    id("card-plate").replaceChildren()
    text("card-read",locality.id+" · "+locality.binding)
    return
  }
  const full=data.cards.find(row=>row.id===chosen.id)
  const r=await get("/card",{id:full.id,chart,ordinal:full.ordinal,locality:full.occupying})
  if(revision!==cardRevision) return
  cardRead=r
  id("card").value=r.id
  id("locality").value=r.occupying
  id("previous").disabled=r.previous===null
  id("next").disabled=r.next===null
  text("card-read",r.id+" · "+r.title+" → "+r.occupying)
  text("addressing","Entry "+r.indexedInterval[0]+" → "+r.indexedInterval[1]+" · previous "+(r.previous??"start")+
    " · next "+(r.next??"terminal")+". Reciprocal Return "+r.reciprocalReturn+".")
  text("law",r.law.obligations.join(" / ")+" · source "+r.law.authority.slice(0,8)+
    " · installed receiver unbound · signed inverse residual "+r.geometry.inverseResidual.toExponential(2)+".")
  text("consumers",r.consumers.card+" → "+r.consumers.geometry+" → "+r.consumers.threshold+
    " · "+r.consumers.signedReturn+". Native threshold not ready in this read. Source: "+r.authoredSource.path+".")
  const svg=id("card-plate")
  svg.replaceChildren()
  const center=r.geometry.rail[0]
  const plot=p=>[150+(p[0]-center[0])*23,120-(p[2]-center[2])*20]
  paths(svg,r.geometry.rail,plot,accent)
  if(r.geometry.subjectBoundary) paths(svg,r.geometry.subjectBoundary,plot,warning)
  if(r.geometry.anchor) point(svg,plot(r.geometry.anchor),"Native subject",warning)
  point(svg,plot(center),"Card entry")
}
function stations(){
  const course=orderReversed?data.seven.reverse:data.seven.forward
  const edges=orderReversed?data.seven.reverseEdges:data.seven.edges
  text("stations",course.map(s=>s.station).join(" → ")+" · "+course[0].chart+" · "+
    course[0].source+" · "+fixed(data.seven.straightLength,9)+" EX-TENT sampled. Signed steps "+
    edges.map(e=>xyz(e.signed)).join(" / ")+".")
}
listen("hold","click",()=>hold(input("bar"),"Bar"))
listen("depth","input",updateMark)
listen("flat","click",()=>{id("depth").value=0;updateMark()})
listen("throw","click",()=>{press("throw",!pressed("throw"));updateMark()})
for(const name of ["from","toward"]) listen(name,"change",updateMark)
listen("reverse","click",()=>{const a=input("from"),b=input("toward");id("from").value=b;id("toward").value=a;updateMark()})
listen("reference","click",()=>{
  const original=enteringMark??"NEAR MARK"
  id("from").value=original;id("toward").value=original==="FAR MARK"?"NEAR MARK":"FAR MARK"
  press("throw",false);hold(original,"Re-referenced")
})
for(const name of ["lattice","winding"]) listen(name,"change",updateOffset)
function populateCup(){const s=apertures[input("cup")];id("grant").value=s.grant;id("request").value=s.request;updateCup()}
listen("cup","change",populateCup)
for(const key of ["grant","request"]) listen(key,"change",()=>{
  const s=apertures[input("cup")];s[key]=+input(key);if(key==="grant") s.withdrawn=false;updateCup()
})
listen("withdraw","click",()=>{const s=apertures[input("cup")];s.withdrawn=true;updateCup()})
listen("chart","change",()=>{const n=cardRead?.ordinal??0;fillCards(n);updateCard()})
listen("card","change",()=>updateCard())
listen("locality","change",()=>updateCard(true))
listen("previous","click",()=>{id("card").value=cardRead.previous;updateCard()})
listen("next","click",()=>{id("card").value=cardRead.next;updateCard()})
listen("reverse-stations","click",()=>{orderReversed=!orderReversed;press("reverse-stations",orderReversed);stations()})

fillCards(0)
await Promise.all([updateMark(),updateCard()])
populateCup()
updateOffset()
stations()
