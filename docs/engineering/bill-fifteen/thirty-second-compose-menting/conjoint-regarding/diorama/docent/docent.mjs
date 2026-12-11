import {atAngle,chartPoint,cross,dot,elect,frameFor,length,minus,move,opening,plus,radians,signPoint,sphereClearance,times,unit} from "./model.mjs"

const native = globalThis.docentNative
const bow = globalThis.docentBow
const byId = id => document.getElementById(id)
const canvas = byId("scene")
const pen = canvas.getContext("2d")
const order = ["ZERO","ONE","TWO","THREE","FOUR","FIVE","SIX","SEVEN","EIGHT","NINE"]
const cards = {
  1:{title:"Traversaling Seat",word:"SEAT",invite:"Look around the Seat toward its support and the Table, then come back to the same Seat.",
    under:"The seated Eye and the Seat-back receiver retain separate sources. Follow the registered support from the seated locality.",
    scene:"seat",lights:{seat:1,table:1,here:.31}},
  3:{title:"Table and S-E-A-M",word:"TABLE",invite:"Follow the Crossing to the Table’s edge, then return to the edge you took.",
    under:"Compare the prepared Reading at the S-E-A-M, the Table’s underside and the fixed Table camera.",
    scene:"table",lights:{table:1,"working-seam":1,"projectioning-cross":.62,here:.52}},
  6:{title:"Reliable AT REST",word:"SIX",invite:"Hold the reliable reference while looking toward what varies.",
    under:"Hold SIX through reciprocal Regarding. The elected SEVENTH and EIGHT Bow keep their own sources.",
    scene:"six",lights:{six:1,"reciprocal-five":.64,seven:.64,here:.31,bow:.31}}
}
const labels = {seat:"ONE · Seat",table:"THREE · Table",here:"FOUR","reciprocal-five":"FIVE",
  six:"SIX · reliable",seven:"SEVEN",bow:"EIGHT · Bow","working-seam":"Working S-E-A-M","projectioning-cross":"Cross"}
const ink = {seat:"#9be0c4",table:"#e8be85",here:"#83acd2","reciprocal-five":"#b4cfec",
  six:"#96d9bf",seven:"#deace1",bow:"#d8a6e0","working-seam":"#f5c78a","projectioning-cross":"#acc4e9"}
const compiled = {...native.geometry,bow:{origin:bow.points[0],source:bow.source.path,shapes:[{kind:"line",points:bow.points}]}}
const readNum = n => Number(n.toFixed(6))
const coords = v => "["+v.map(readNum).join(", ")+"]"
const reduced = matchMedia("(prefers-reduced-motion: reduce)")
const fullTurn = 360
let state = opening()
let story = null
let releasing = false
let handleHit = null
let longPress = null
let consumedPress = false

function chart(point,side=state.side) {
  return chartPoint(point,native.chart,side)
}
function direction(vector) {
  return minus(chart(vector),chart([0,0,0]))
}
function makeProjection(frame,width,height) {
  const turn = radians((story?.angle ?? 0) % fullTurn)
  const fixed = [.65,.43,1]
  const bearing = [fixed[0]*Math.cos(turn)+fixed[2]*Math.sin(turn),fixed[1],
    fixed[2]*Math.cos(turn)-fixed[0]*Math.sin(turn)]
  const forward = unit(direction(bearing))
  const horizontal = unit(cross(direction([0,1,0]),forward))
  const vertical = cross(forward,horizontal)
  const scale = Math.min(width/5.6,height/3.6)*(state.card===1 ? 1.28 : state.card===6 ? .69 : .83)
  const project = point => {
    const delta = minus(chart(point),chart(frame.center))
    return [width*.49+dot(delta,horizontal)*scale,height*.48-dot(delta,vertical)*scale]
  }
  return {project,scale}
}

function draw() {
  const rect = canvas.getBoundingClientRect()
  const width = rect.width, height = rect.height
  const ratio = Math.min(devicePixelRatio,2)
  if (!width || !height) return
  canvas.width = Math.round(width*ratio)
  canvas.height = Math.round(height*ratio)
  pen.setTransform(ratio,0,0,ratio,0,0)
  const frame = frameFor(native,state.card)
  const {project,scale} = makeProjection(frame,width,height)
  handleHit = null

  function line(points,color,weight=1,dash=[],alpha=1) {
    pen.save()
    pen.globalAlpha = alpha
    pen.strokeStyle = color
    pen.lineWidth = weight
    pen.lineJoin = "round"
    pen.setLineDash(dash)
    pen.beginPath()
    points.map(project).forEach(([x,y],i)=>i ? pen.lineTo(x,y) : pen.moveTo(x,y))
    pen.stroke()
    pen.restore()
  }
  function label(point,text,color,dx=7,dy=-7) {
    const [x,y] = project(point)
    if (x<10 || x>width-8 || y<14 || y>height-32) return
    pen.font = "12px system-ui"
    const offset = x+dx+pen.measureText(text).width>width-6 ? -pen.measureText(text).width-7 : dx
    pen.lineWidth = 4
    pen.strokeStyle = "#101e24"
    pen.strokeText(text,x+offset,y+dy)
    pen.fillStyle = color
    pen.fillText(text,x+offset,y+dy)
  }
  function mark(point,color,size=3) {
    pen.beginPath()
    pen.arc(...project(point),size,0,2*Math.PI)
    pen.fillStyle = color
    pen.fill()
  }
  function box([[x0,y0,z0],[x1,y1,z1]],color,weight,alpha) {
    const ring = y=>[[x0,y,z0],[x1,y,z0],[x1,y,z1],[x0,y,z1],[x0,y,z0]]
    line(ring(y0),color,weight,[],alpha)
    line(ring(y1),color,weight,[],alpha)
    ring(y0).slice(0,4).forEach((point,i)=>line([point,ring(y1)[i]],color,weight,[],alpha))
  }

  const grid = frame.center.map((v,i)=>i===1 ? 0 : Math.floor(v))
  for(let i=-5;i<=5;i++) {
    line([plus(grid,[i,0,-6]),plus(grid,[i,0,6])],"#263a40",.8)
    line([plus(grid,[-6,0,i]),plus(grid,[6,0,i])],"#263a40",.8)
  }
  const info = cards[state.card]
  for (const [name,item] of Object.entries(compiled)) {
    const alpha = info.lights[name] ?? .16
    for (const shape of item.shapes) {
      const w = alpha>.6 ? 1.7 : 1
      if (shape.kind==="box") box(shape.points,ink[name],w,alpha)
      else if (shape.kind==="face") line([...shape.points,shape.points[0]],ink[name],w,[],alpha)
      else line(shape.points,ink[name],w,[],alpha)
    }
    if (alpha>=.3 && name!==info.scene) label(item.origin,labels[name],ink[name],5,13)
  }
  if (state.card===6) {
    const {base,top,diameter} = native.six_bounds
    for(const [x,z] of [[1,0],[-1,0],[0,1],[0,-1]]) {
      const offset = times([x,0,z],diameter/2)
      line([plus(base,offset),plus(top,offset)],ink.six,1,[4,5],.69)
    }
  }

  const active = atAngle(frame,state.angle)
  const path = (start,end,samples=52) => Array.from({length:samples+1},(_,i)=>atAngle(frame,start+(end-start)*i/samples).point)
  if (story) {
    line(path(0,360),"#b392cd",2,[5,5],.85)
    mark(atAngle(frame,story.angle % fullTurn).point,"#d5adea",6)
  } else {
    line(path(-180,180),"#698788",1,[3,5],.64)
    if (state.angle) line(path(0,state.angle),"#90d8c2",2,[],.75)
  }

  line([frame.center,native.seated_eye],"#d4b782",1,[4,5],.75)
  mark(native.seated_eye,"#edd3a5")
  label(native.seated_eye,"Seated Eye","#f0d4aa")
  mark(native.groundward_zero,"#80999d")
  label(native.groundward_zero,"Groundward ZERO","#a9bfc1",7,15)
  mark(frame.center,"#d0ede5",4)
  label(frame.center,"CENTER","#e1f5ed",7,20)
  line([frame.center,active.point],"#8bdbbf",1.2)

  const [cx,cy] = project(active.point)
  const [hx,hy] = project(plus(active.point,times(frame.xt,native.globe.radius+state.beyond)))
  const orb = native.globe.radius*scale
  if (!story && !releasing && !state.held) {
    pen.beginPath()
    pen.moveTo(cx,cy)
    pen.lineTo(hx,hy)
    pen.lineWidth = 2.3
    pen.strokeStyle = "#ffd292"
    pen.stroke()
    pen.beginPath()
    pen.arc(hx,hy,4.5,0,2*Math.PI)
    pen.fillStyle = "#ffd292"
    pen.fill()
    handleHit = [hx,hy]
    label(plus(active.point,times(frame.xt,native.globe.radius+state.beyond)),"XT Purchase trial","#ffd292",7,13)
  }

  pen.beginPath()
  pen.arc(cx,cy,state.held ? Math.max(6,orb*.45) : orb,0,2*Math.PI)
  const globe = pen.createRadialGradient(cx-orb*.28,cy-orb*.27,1,cx,cy,orb)
  globe.addColorStop(0,"#e1fff3")
  globe.addColorStop(.56,"#8bd2b8")
  globe.addColorStop(1,"#3a775f")
  pen.fillStyle = globe
  pen.fill()
  pen.beginPath()
  pen.ellipse(cx,cy+1,state.held ? orb*.45 : orb*.94,orb*.30,-.2,0,2*Math.PI)
  pen.strokeStyle = "#1a674e"
  pen.lineWidth = 1.1
  pen.stroke()

  if (state.overlay && !story) {
    const halfWidth = Math.max(28,info.word.length*6.8)
    const around = state.materialFace==="front" ? 1 : -1
    const arc = Array.from({length:23},(_,i)=>state.angle+around*(2*i/22-1)*halfWidth)
    const heightSign = state.underside ? -.23 : .23
    const edge = (height) => arc.map(angle=>signPoint(frame,angle,height))
    const band = [...edge(heightSign+.10),...edge(heightSign-.09).reverse()]
    pen.beginPath()
    band.map(project).forEach(([x,y],i)=>i ? pen.lineTo(x,y) : pen.moveTo(x,y))
    pen.closePath()
    pen.fillStyle = state.materialFace==="front" ? "#37725dcf" : "#473e65cb"
    pen.fill()
    pen.strokeStyle = "#b4e4cf"
    pen.lineWidth = .95
    pen.stroke()

    const chars = [...info.word]
    const terminal = project(signPoint(frame,arc.at(-1),heightSign))
    const first = project(signPoint(frame,arc[0],heightSign))
    const flip = terminal[0]<first[0] ? -1 : 1
    for(const [i,char] of chars.entries()) {
      const angle = state.angle+flip*around*((i+.5)*2/chars.length-1)*halfWidth
      const [x,y] = project(signPoint(frame,angle,heightSign))
      const [nx,ny] = project(signPoint(frame,angle+1,heightSign))
      let slope = Math.atan2(ny-y,nx-x)
      if (slope>Math.PI/2 || slope< -Math.PI/2) slope+=Math.PI
      pen.save()
      pen.translate(x,y)
      pen.rotate(slope)
      pen.fillStyle = "#f0fff6"
      pen.font = "bold 10px system-ui"
      pen.textAlign = "center"
      pen.textBaseline = "middle"
      pen.fillText(char,0,0)
      pen.restore()
    }
  }
}

function list(id,entries) {
  const row = (tag,text) => Object.assign(document.createElement(tag),{textContent:text})
  byId(id).replaceChildren(...entries.flatMap(([name,value])=>[row("dt",name),row("dd",value)]))
}
function render() {
  const info = cards[state.card]
  const frame = frameFor(native,state.card)
  const current = atAngle(frame,state.angle)
  const registration = native.cards[state.card][state.side.toLowerCase()]
  const retained = state.preceding
  const measured = chart(current.point)
  const returned = chartPoint(chartPoint(current.point,native.chart,"B"),native.chart,"B",true)
  const eyeGap = length(minus(current.point,native.seated_eye))-native.globe.radius
  const axleGap = sphereClearance(current.point,native.globe.radius,compiled.seat.shapes[2].points)
  byId("reading-title").textContent = info.title
  byId("invitation").textContent = info.invite
  byId("invitation").hidden = !state.overlay
  byId("pose").value = story ? "Tunnel · "+story.angle+"°" : releasing ? "ROUNDABOUT TOWARD CENTER" :
    state.held ? (Math.abs(state.angle)===180 ? "Opposite · "+state.angle+"°" : "Held · "+readNum(state.angle)+"°") :
      "CENTER · Globular"
  byId("arc").value = state.angle
  byId("chart").value = state.side
  byId("face").value = state.materialFace
  byId("handle").value = String(state.beyond).replace(/^0/,"")
  byId("overlay").checked = state.overlay
  byId("tunnel-range").value = story?.angle ?? 0
  byId("controls").hidden = Boolean(story)
  byId("tunnel-controls").hidden = !story
  byId("take").disabled = state.held || releasing
  for (const id of ["left","right","opposite","release","arc"]) byId(id).disabled = !state.held || releasing
  for (const id of ["chart","face","handle","overlay","underside"]) byId(id).disabled = Boolean(story) || releasing
  byId("underside").setAttribute("aria-pressed",state.underside)
  byId("tunnel").hidden = !state.underside || !!story
  byId("tunnel").disabled = releasing
  byId("story-text").hidden = !state.underside
  byId("story-text").textContent = story ? "STANDING UP FROM HERE, UP, FROM UNDER THE UNDERSIDE.\nSTANDING UP FROM HERE, UP, FROM UNDER THE UNDERSIDE." : info.under
  for (const button of document.querySelectorAll("[data-card]")) {
    button.setAttribute("aria-pressed",Number(button.dataset.card)===state.card)
    button.disabled = Boolean(story) || releasing
  }
  const readback = [
    ["CENTER",coords(chart(frame.center))],
    ["COB · HALF",coords(measured)],
    ["Seated Eye",coords(chart(native.seated_eye))],
    ["Arc Chaining",readNum(state.developed)+" developed · "+readNum(state.directed)+" directed"],
    ["Preceding Regard",retained ? order[retained.card]+" / "+retained.side+" · "+readNum(length(minus(frame.center,retained.center)))+" center chord" : "Inaugural Regard"],
    ["Regional Regard",state.card===1 ? "ONE and THREE illuminated · FOUR dim" :
      state.card===6 ? "SIX brightest · FIVE / SEVEN secondary · FOUR / EIGHT dim" : "Table and S-E-A-M · EARLINE’s trial"]
  ]
  if (state.card===1 && eyeGap<0) readback.push(["Eye comparison",readNum(eyeGap)+" · Globe encloses the Eye point"])
  if (state.card===1 && axleGap<0) readback.push(["Axle comparison",readNum(axleGap)+" · Occupied stock overlap"])
  if (story) readback.push(["Held entry",order[state.card]+" / "+state.side+" · "+readNum(state.angle)+"°"])
  list("readback",readback)
  list("sources",[
    ["Constitutional", "Seventeenth E · "+order[state.card]],
    ["Native Card",registration.id],
    ["Height Rail",native.stations[state.card].id+" · Y "+readNum(native.stations[state.card].elevation)],
    ["Thing source",compiled[info.scene].source],
    ["Filed HALF",coords(chart(native.cards[state.card].native_half[1]))],
    ["XT bearing",coords(direction(frame.xt))],
    ["Arc normal",coords(direction(frame.normal))],
    ["A/B/A residual",length(minus(current.point,returned)).toExponential(2)],
    ["Handle",readNum(native.globe.radius)+" native globe radius + "+state.beyond+" trial extent"]
  ])
  const anchors = {1:"one--traversaling-seat",3:"three--re-surfacing-table-and-seam",6:"six--reliable-at-rest"}
  byId("earline").href = "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/780f6b50ec04e5fd812e19b17d0d9acebc84d8b8/docs/architecture/inspectioning/earline-ten-primary-cards/cards.md#"+anchors[state.card]
  canvas.dataset.regarding = JSON.stringify(state)
  canvas.dataset.native = JSON.stringify({build:native.build,eye:native.seated_eye,zero:native.groundward_zero,
    center:frame.center,point:current.point,half:length(minus(current.point,frame.center)),residual:length(minus(current.point,returned)),
    eyeGap,axleGap,materialTurn:null,receipt:null,operatorClock:null})
  draw()
}

const announce = text => byId("announcement").textContent = text
function take() {
  if (!story && !state.held && !releasing) {
    state = {...state,held:true}
    render()
    announce("COB held. Elect either 45-degree Standing or the opposite Bearing.")
  }
}
function go(angle) {
  if (!story && !releasing) {
    state = move(state,angle)
    if (angle) state = {...state,direction:Math.sign(angle)}
    render()
  }
}
function release() {
  if (!state.held || story || releasing) return
  releasing = true
  const held = state
  const from = held.angle
  const finish = () => {
    state = {...move(held,0),held:false}
    releasing = false
    render()
    byId("take").focus({preventScroll:true})
    announce("Returned ROUNDABOUT to the exact CENTER reference. Globular Standing restored.")
  }
  if (reduced.matches || from===0) {
    finish()
    return
  }
  const start = performance.now()
  function step(now) {
    const phase = Math.min(1,(now-start)/500)
    if (phase===1) finish()
    else {
      state = move(held,from*(1-phase))
      render()
      requestAnimationFrame(step)
    }
  }
  requestAnimationFrame(step)
}

for (const button of document.querySelectorAll("[data-card]")) button.addEventListener("click",()=>{
  if (!story && !releasing) {
    state = elect(native,state,Number(button.dataset.card))
    render()
  }
})
byId("take").addEventListener("click",take)
byId("left").addEventListener("click",()=>go(-45))
byId("right").addEventListener("click",()=>go(45))
byId("opposite").addEventListener("click",()=>go(state.direction*180))
byId("arc").addEventListener("input",event=>go(Number(event.target.value)))
byId("release").addEventListener("click",release)
for (const [id,key,value] of [["chart","side",e=>e.target.value],["face","materialFace",e=>e.target.value],
  ["handle","beyond",e=>Number(e.target.value)],["overlay","overlay",e=>e.target.checked]]) {
  byId(id).addEventListener("change",event=>{
    state = {...state,[key]:value(event)}
    render()
  })
}

function underside() {
  if (story || releasing) return
  state = {...state,underside:!state.underside}
  render()
}
const undersideButton = byId("underside")
function stopPress() {
  if (longPress) clearTimeout(longPress.timer)
  longPress = null
}
undersideButton.addEventListener("pointerdown",event=>{
  if (!event.isPrimary || event.button!==0) return
  consumedPress = false
  const timer = setTimeout(()=>{
    consumedPress = true
    underside()
  },550)
  longPress = {timer,x:event.clientX,y:event.clientY}
})
undersideButton.addEventListener("pointermove",event=>{
  if (longPress && Math.hypot(event.clientX-longPress.x,event.clientY-longPress.y)>8) {
    consumedPress = true
    stopPress()
  }
})
for(const kind of ["pointerup","pointercancel","pointerleave"]) undersideButton.addEventListener(kind,stopPress)
undersideButton.addEventListener("click",event=>{
  const pointerAlreadyHandled = consumedPress && event.detail > 0
  consumedPress = false
  if (!pointerAlreadyHandled) underside()
})
byId("tunnel").addEventListener("click",()=>{
  if (!state.underside || story || releasing) return
  story = {entry:structuredClone(state),angle:0,focus:document.activeElement}
  render()
  byId("tunnel-range").focus()
})
byId("tunnel-range").addEventListener("input",event=>{
  if (!story) return
  story.angle = Number(event.target.value)
  render()
})
function returnStory() {
  if (!story) return
  const focus = story.focus
  state = story.entry
  story = null
  render()
  focus?.focus({preventScroll:true})
  announce("Returned to the exact entering Regard.")
}
byId("return").addEventListener("click",returnStory)
document.addEventListener("keydown",event=>{
  if (event.key==="Escape" && story) {
    event.preventDefault()
    returnStory()
  }
})
canvas.addEventListener("click",event=>{
  if (!handleHit) return
  const rect = canvas.getBoundingClientRect()
  if (Math.hypot(event.clientX-rect.left-handleHit[0],event.clientY-rect.top-handleHit[1])<=18) take()
})
new ResizeObserver(draw).observe(canvas)
render()
