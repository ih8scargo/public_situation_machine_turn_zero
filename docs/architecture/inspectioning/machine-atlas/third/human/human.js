import {apparatus, distance, doorBearing, endpoint, fromOffice, halfExtent, yaw} from "./frames.js"
import {assemble, box, sources, valveSection} from "../conjoint/assembly.js"

const get=id=>document.getElementById(id)
const SVG="http://www.w3.org/2000/svg"
const colors={world:"#88d9c5",body:"#f1ede3",head:"#91bbec",yellow:"#f0cb82",refusal:"#ff9cae",grid:"#37515a"}
const groups=[
  [],["wheel","axle","pan"],
  ["cushion","membrane","portal","pan-refusal","valve-joint"],
  ["floor","door","slate","longhouse","staging-door","cage-office","cage","cage-joint","glass","monitor","table"],
]
const attachmentInfo={
  cylinder:["ZERO Cylinder","World ZERO keeps its independent reference. The actual supported approach to the Caterpillar Tunnel edges is YELLOW."],
  post:["Central post","The post gives the +Y axis used by seated PIVOTING. Its Groundward foot and structural coordinates remain fixed."],
  pan:["Traversaling Seat","Seat ONE is the axis datum. The hypothetical contact patches turn with the body. Which stock above the support turns with them is YELLOW."],
  wheel:["Hamster Wheel","Retained hub and cap comparator. No transmission or shared seat attachment is established."],
  axle:["Square axle","Retained stock and finite axle edge in World. Drive, upper joint and carriage with the seated support remain YELLOW."],
  cushion:["Seat Cushion and mixing region","Two retained envelopes. The Cushion’s seat attachment and the mixing region’s under-Seat supports and seals need separate evidence."],
  membrane:["Corresponding Exchange Membrane","Related to the Floor and both authorized material inputs. A mounted common mechanical frame is YELLOW."],
  portal:["Valve","Detached portal retains its own World comparison anchor in A and B. Actual moving shutter, installed position, String clearance and seat/pan dependency remain YELLOW."],
  floor:["Gallery Floor and Door","Keep the same Groundward Floor and Door charts through both Regardings. The door relation to the new FROM requires the signed embodied pose."],
  longhouse:["LONGHOUSE and Situationing Staging Door","Existing Gallery reference and entrance office remain distinct from the moving Human."],
  "cage-office":["CUBICAL Letter Cage","Appointed at the LONGHOUSE entrance. Finite Cage trial stays at its source; fitted entrance join remains YELLOW."],
  table:["RE-Surfacing Table","Retain native THREE and the reciprocal readings. The current seated yaw furnishes no Table transform."],
  glass:["Looking THROUGHING THROUGHING Glass","Native pane held independently. No Head or Seat rotation changes its intrinsic chart or assigned registration."],
}
let data, pieces, body, standing="A"

function drawNode(parent,tag,attrs,content) {
  const node=document.createElementNS(SVG,tag)
  for (const [key,value] of Object.entries(attrs)) node.setAttribute(key,value)
  if (content!==undefined) node.textContent=content
  parent.append(node)
  return node
}

function text(surface,x,y,content,color=colors.world,size=13) {
  drawNode(surface,"text",{x,y,fill:color,"font-size":size,"font-family":"system-ui, sans-serif"},content)
}
function trace(surface,project,points,color,width=1,dash="",opacity=1) {
  drawNode(surface,"polyline",{points:points.map(project).map(p=>p.join(",")).join(" "),fill:"none",stroke:color,
    "stroke-width":width,"stroke-linecap":"round","stroke-linejoin":"round","stroke-dasharray":dash,opacity})
}
function mark(surface,project,point,color,label="",offset=[7,-7],radius=3) {
  const [x,y]=project(point)
  drawNode(surface,"circle",{cx:x,cy:y,r:radius,fill:color})
  if (label && x>5 && x<390 && y>10 && y<295) text(surface,x+offset[0],y+offset[1],label,color,11)
}

function cylinder(zero) {
  return [-.12,.12].flatMap(h=>[.45,.58].map(radius=>Array.from({length:65},(_,i)=>{
    const a=i*Math.PI/32
    return [zero[0]+radius*Math.cos(a),zero[1]+h,zero[2]+radius*Math.sin(a)]
  })))
}
function projection(name,level) {
  const scale=[123,88,74,38][level]
  const origin=level===3?[4.5,1.65,-2.35]:[3,.92,-2.83]
  return p=>{
    const [x,y,z]=p.map((v,i)=>v-origin[i])
    if(name==="front") return [200+x*scale,157-y*scale]
    if(name==="side") return [200+z*scale,157-y*scale]
    return [200+x*scale,145-z*scale]
  }
}
const coordinates=(point,n=3)=>point.map(v=>Number(v.toFixed(n))).join(", ")
const bodyAngles=()=>["seat","head","pitch"].map(id=>get(id).valueAsNumber)

function equip(surface,project,level,selected,name) {
  const {joints:j,world:w}=data
  const [zero,foot,seat]=w.fixed.zero_one
  if (level>=1) {
    for (const ring of cylinder(zero)) trace(surface,project,ring,colors.world,1,"",.7)
    trace(surface,project,j.post,colors.world,1,"",.45)
    mark(surface,project,zero,colors.world,name==="front"?"":"ZERO Cylinder",[8,15])
  }
  for (const id of groups.slice(1,level+1).flat()) {
    const piece=pieces.get(id)
    const color=piece.status==="REFUSED"?colors.refusal:piece.status==="YELLOW"?colors.yellow:colors.world
    for (const points of piece.paths) trace(surface,project,points,color,selected===id?2.3:1.1,piece.status==="YELLOW"?"5 4":"",selected===id?1:.73)
    if (!piece.paths.length || selected===id) mark(surface,project,piece.anchor,color,selected===id?"Selected frame":"")
  }
  for (const points of box(j.stock["cb:seat"])) trace(surface,project,points,colors.world,.9,"",.65)
  trace(surface,project,[zero,foot,seat],colors.world,1.5,"",.9)
  trace(surface,project,[foot,[foot[0],2.04,foot[2]]],colors.world,1.2,"4 3")
  if (name==="plan") mark(surface,project,seat,colors.world,"Post foot / Seat ONE",[-104,24])
  else {
    mark(surface,project,foot,colors.world,"Foot",[8,13])
    mark(surface,project,seat,colors.world,"Seat ONE",[-55,14])
  }
}

function diagram(name,level,model,reach) {
  const surface=get(name), project=projection(name,level)
  surface.replaceChildren()
  const X=name==="side"?"+Z →":"+X →"
  text(surface,11,19,X,colors.world,12)
  text(surface,357,19,name==="plan"?"+Z ↑":"+Y ↑",colors.world,12)
  if (name==="plan") {
    for (const v of [2,3,4]) {
      trace(surface,project,[[v,0,-4],[v,0,-1.8]],colors.grid)
      trace(surface,project,[[1.8,0,-v],[4.4,0,-v]],colors.grid)
    }
  } else {
    trace(surface,project,name==="front"?[[.5,0,-3],[8.5,0,-3]]:[[3,0,-6.5],[3,0,1.5]],colors.grid,1.6)
    text(surface,11,project([3,0,-3])[1]-6,"Ground · Y=0",colors.world,11)
  }
  if (level===3) for (const points of box(data.world.eight)) trace(surface,project,points,colors.grid,1,"",.55)
  equip(surface,project,level,get("attachment").value,name)

  const p=model.landmarks
  for (const patch of model.patches) trace(surface,project,[...patch,patch[0]],colors.yellow,1.1,"3 4")
  for (const [,a,b,radius] of body.segments) trace(surface,project,[p[a],p[b]],
    a==="neck"?colors.head:colors.body,Math.max(1.8,radius*[35,30,25,20][level]),"",.88)
  for (const side of ["L","R"]) {
    trace(surface,project,[p[side+"hip"],p.hip],colors.body,2)
    trace(surface,project,[p[side+"shoulder"],p.chest],colors.body,2)
    mark(surface,project,p[side+"fingers"],colors.body)
  }
  mark(surface,project,p.eye,colors.head,"Eye",name==="plan"?[10,-9]:[7,-7])
  mark(surface,project,p.mouth,colors.head,name==="plan" || level===3?"":"Mouth",[8,14])
  mark(surface,project,p.head,colors.head)
  trace(surface,project,[p.eye,endpoint(p.eye,model.ray,.72)],colors.head,2,"8 3")
  const forward=yaw([0,0,1],model.heading+get("seat").valueAsNumber)
  if (name==="plan") trace(surface,project,[model.seatedOrigin,endpoint(model.seatedOrigin,forward,.52)],colors.body,1.6,"2 3")
  if (reach) {
    trace(surface,project,[p[reach.side+"shoulder"],reach.target],colors.yellow,1.2,"4 3")
    mark(surface,project,reach.target,colors.yellow,"Reach target")
  }
}

function drawHalf() {
  const {joints:j,perch:p,standing:s}=data
  const h=halfExtent(s.fourTrial,p.bearings.priorBridge.toward,j.stock["cb:monitor"],j.axle.portal)
  const surface=get("half"), X=z=>116+(z+4.7)*126
  const bar=(pair,y,color,width=7)=>drawNode(surface,"line",{x1:X(pair[0]),x2:X(pair[1]),y1:y,y2:y,stroke:color,"stroke-width":width})
  const rows=[[h.four,34,"FOUR",colors.world],[h.three,67,"THREE",colors.head],[h.gap,103,"Bridge gap",colors.yellow],
    [h.throat,138,"Valve portal",colors.refusal]]
  for (const [interval,y,label,color] of rows) {text(surface,12,y+4,label,color,13);bar(interval,y,color)}
  for (const band of h.bands) bar(band,34,colors.yellow)
  for (const z of [-4.5,-4,-3,-2,-1.5,-1,-.5]) {
    bar([z,z],164,colors.grid,1)
    text(surface,X(z)-11,174,String(z),colors.world,12)
  }
  get("half-reading").textContent="The interval −1.50 to −1.00 is .50 in World Z. At the retained FOUR placement, the centered end bands are −4.50…−4.00 and −1.00…−.50. The portal depth stops 1.37 extents before the measured bridge gap in this chart. Equal lengths leave the mechanical joint YELLOW."
}

function valveRead() {
  const state=get("valve").value.trim()
  const q=state==="OPEN"?1:state==="CLOSED"?0:get("slide").valueAsNumber
  get("slide-label").hidden=state!=="TRANSITION"
  const result=valveSection(q,data.measurements.reinspection.staging.reservationPortalWidth,data.measurements.reinspection.staging.cageSide)
  const reading={
    CLOSED:"Native pan refuses the .25 CUBICAL onset by .025 in Y. Retained in both Standing comparisons.",
    OPEN:"The detached .30 portal admits the centered .25 CUBICAL with +.025 per side. The mounted passage is still YELLOW.",
    TRANSITION:`Detached exposed width ${result.end.toFixed(3)}. Minimum margin ${result.margin.toFixed(3)}. Closure needs finite clearance for material and String already THROUGH, or qualified relinquishment.`,
  }
  const portal=pieces.get("portal").anchor
  const fromSeat=portal.map((value,i)=>value-data.joints.seat[i])
  get("valve-reading").textContent=reading[state]+" · "+standing+
    " keeps the same trial Seat-to-portal offset ("+coordinates(fromSeat)+") in World. The actual post-RE-STEP body-to-Valve transform remains YELLOW."
}

function render() {
  const [seatAngle,headAngle,pitchAngle]=bodyAngles()
  for (const [id,angle] of [["seat",seatAngle],["head",headAngle],["pitch",pitchAngle]]) get(id+"-value").value=`${angle}°`
  const model=apparatus(body,data.joints.seat,standing,seatAngle,headAngle,pitchAngle)
  get("instrument").dataset.standing=standing
  get("instrument").dataset.origin=coordinates(model.seatedOrigin)
  get("instrument").dataset.up=coordinates(model.seatedUp)
  get("instrument").dataset.eye=coordinates(model.landmarks.eye,6)
  get("instrument").dataset.hip=coordinates(model.landmarks.hip,6)
  get("instrument").dataset.ray=coordinates(model.ray,6)
  for (const button of document.querySelectorAll("[data-standing]")) button.setAttribute("aria-pressed",String(button.dataset.standing===standing))
  get("standing").textContent=fromOffice[standing]
  const forward=yaw([0,0,1],model.heading+seatAngle)
  const slate=doorBearing(data.joints.eye,forward,data.joints.exchange.door.origin)
  const lower=doorBearing(data.joints.eye,forward,data.joints.mix.course[4])
  const facing=value=>Math.abs(value)<1e-10?"transverse":value>0?"ahead":"behind"
  get("readback").textContent=`Proxy Seat ONE stays (${coordinates(model.seatedOrigin)}). Seated UP stays +Y. Slate reads ${facing(slate)}; the lower Door reads ${facing(lower)}. A/B uses a reciprocal heading trial at the same proxy. Actual RE-STEP displacement and Caterpillar Tunnel edges remain YELLOW.`
  const target=get("reach").value
  const reach=target ? {...body.hands[target],side:target==="grip to Wheel"?"L":"R"} : null
  get("reach-result").textContent=reach
    ? `Archive reach margin ${reach.margin.toFixed(6)} extent. Current ${reach.side==="L"?"left":"right"} shoulder to fixed target ${distance(model.landmarks[reach.side+"shoulder"],reach.target).toFixed(3)} extents. Reach envelope ${reach.outer_reach.toFixed(3)} in the archive. Joint limits and contact remain unverified.`
    : "Reach never moves the Seat. Select an archived comparison to inspect the hand-to-target registration."
  get("attachment-result").textContent=attachmentInfo[get("attachment").value][1]
  for (const name of ["front","side","plan"]) diagram(name,Number(get("reveal").value),model,reach)
  valveRead()
}

async function start() {
  const paths=Object.fromEntries(Object.entries(sources).map(([key,url])=>[key,`../conjoint/${url}`]))
  paths.body="./body-witness.json"
  const entries=await Promise.all(Object.entries(paths).map(async ([key,url])=>{
    const response=await fetch(url)
    if(!response.ok) throw Error("Could not read "+url)
    return [key,await response.json()]
  }))
  data=Object.fromEntries(entries)
  body=data.body
  pieces=new Map(assemble(data).items.map(item=>[item.id,item]))
  for (const key of Object.keys(body.hands).filter(name=>name.startsWith("grip"))) {
    get("reach").add(new Option(key[0].toUpperCase()+key.slice(1),key))
  }
  for (const [id,[label]] of Object.entries(attachmentInfo)) get("attachment").add(new Option(label,id))
  get("attachment").value="post"
  for (const button of document.querySelectorAll("[data-standing]")) button.addEventListener("click",()=>{
    standing=button.dataset.standing
    for (const id of ["seat","head","pitch"]) get(id).value=0
    render()
  })
  for (const id of ["seat","head","pitch","reveal","reach","attachment","valve","slide"]) get(id).addEventListener("input",render)
  get("reset").addEventListener("click",()=>{
    standing="A"
    for (const id of ["seat","head","pitch","reveal"]) get(id).value=0
    get("reach").value=""
    get("attachment").value="post"
    get("valve").selectedIndex=0
    get("slide").value=.5
    render()
  })
  drawHalf()
  render()
  get("instrument").dataset.frozen=data.world.frozen
  get("loading").hidden=true
  get("instrument").hidden=false
}
start().catch(error=>{get("loading").textContent=error.message+" · Serve the docs directory over loopback."})
