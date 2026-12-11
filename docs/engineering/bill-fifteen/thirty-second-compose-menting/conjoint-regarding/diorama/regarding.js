const data = window.conjoint
const byId = id => document.getElementById(id)
const canvas = byId("regarding")
const pen = canvas.getContext("2d")
const readback = byId("reading")
const office = byId("office")
const views = [...document.querySelectorAll("[data-view]")]
const palette = ["#c9a978", "#67ccbc", "#adb7ee", "#d290cd"]
const ordinary = () => ({view:"perch", yaw:0, pitch:0, scale:1})
let gaze = ordinary()
let drag = null

const add = (a,b) => a.map((x,i) => x+b[i])
const minus = (a,b) => a.map((x,i) => x-b[i])
const scale = (a,f) => a.map(x => x*f)
const dot = (a,b) => a.reduce((sum,x,i) => sum+x*b[i],0)
const cross = ([x,y,z],[u,v,w]) => [y*w-z*v,z*u-x*w,x*v-y*u]
const unit = v => scale(v,1/Math.hypot(...v))
const display = value => Number.isInteger(value) ? String(value) : String(Number(value.toFixed(6)))
const pointText = value => "[" + value.map(display).join(", ") + "]"

for (const [i,surface] of data.framing.entries()) office.add(new Option(surface.label,i))

function turn([x,y,z], yaw, pitch) {
  const a = x*Math.cos(yaw)+z*Math.sin(yaw)
  const b = z*Math.cos(yaw)-x*Math.sin(yaw)
  return [a,y*Math.cos(pitch)-b*Math.sin(pitch),y*Math.sin(pitch)+b*Math.cos(pitch)]
}

function camera() {
  const origins = {
    perch:[data.perch.camera,[4.5,4.3,-2.2]],
    section:[[16,9,6],[4.5,5.8,-2.5]],
    body:[[5.9,2.6,-.9],[3.05,1.22,-2.75]],
    coil:[[6.3,5.2,5.0],[3,1.5,.73]],
    helix:[[3,1.7,4.1],[0,-1.26,0]]
  }
  const name = gaze.view === "footings" ? byId("coiling").value : gaze.view
  const [start,look] = origins[name]
  const at = name === "perch" ? start : add(look,turn(minus(start,look),gaze.yaw,gaze.pitch))
  const target = name === "perch" ? add(at,turn(minus(look,start),gaze.yaw,gaze.pitch)) : look
  const forward = unit(minus(target,at))
  const across = unit(cross(forward,[0,1,0]))
  return {at,forward,across,up:cross(across,forward)}
}

function draw() {
  const {width,height} = canvas.getBoundingClientRect()
  if (width === 0 || height === 0) return
  const density = Math.min(2,window.devicePixelRatio || 1)
  canvas.width = Math.round(width*density)
  canvas.height = Math.round(height*density)
  pen.setTransform(density,0,0,density,0,0)
  const {at,forward,across,up} = camera()
  const focal = Math.min(width*.89,height*.76)*gaze.scale

  function project(point) {
    const difference = minus(point,at)
    const depth = dot(difference,forward)
    if (depth < .16) return null
    return [width/2+focal*dot(difference,across)/depth,
      height/2-focal*dot(difference,up)/depth, depth]
  }

  function line(points,color,weight=1.15,dashed=false,closed=false,fill) {
    const mapped = points.map(project)
    if (closed && mapped.some(x => x === null)) return
    pen.beginPath()
    let hasPrevious = false
    for (const point of mapped) {
      if (!point) {
        hasPrevious = false
      } else {
        if (hasPrevious) pen.lineTo(point[0],point[1])
        else pen.moveTo(point[0],point[1])
        hasPrevious = true
      }
    }
    if (closed) pen.closePath()
    if (fill) {
      pen.fillStyle = fill
      pen.fill()
    }
    pen.lineWidth = weight
    pen.strokeStyle = color
    pen.setLineDash(dashed ? [5,5] : [])
    pen.stroke()
    pen.setLineDash([])
  }

  function label(point,text,color) {
    const uv = project(point)
    if (!uv) return
    const [x,y] = uv
    if (x < 4 || x > width-8 || y < 10 || y > height-4) return
    pen.beginPath()
    pen.arc(x,y,3.7,0,Math.PI*2)
    pen.fillStyle = color
    pen.fill()
    pen.font = "12px ui-monospace, monospace"
    pen.lineWidth = 3
    pen.strokeStyle = "#101e23"
    pen.strokeText(text,x+8,y+4)
    pen.fillText(text,x+8,y+4)
  }

  function box([[x,y,z],[X,Y,Z]],color) {
    const base = [[x,y,z],[X,y,z],[X,y,Z],[x,y,Z]]
    const lid = [[x,Y,z],[X,Y,z],[X,Y,Z],[x,Y,Z]]
    line(base,color,1,false,true)
    line(lid,color,1,false,true,color+"24")
    for (const [i,corner] of base.entries()) line([corner,lid[i]],color)
  }

  if (gaze.view === "body") {
    const body = data.body
    const pose = body.poses[Number(byId("pose").value)]
    const issued = body.stringing.succession[Number(byId("extent").value)]
    box(body.pan,"#778f95")
    box(body.cushion,"#accd9b")
    body.windbag.paths.forEach(path => line(path,"#6cb9da",1.65))
    line(body.ports,"#6cb9da",2)
    body.voice.forEach(path => line(path,"#aa9feb",1.15,true))
    line(pose.hip_line,"#faf0bd",2)
    line(pose.spine,"#faf0bd",2)
    line(pose.shoulders,"#faf0bd",2)
    line(pose.head,"#faf0bd",2.4)
    line(pose.directing_ray,"#f0e1a6",1,true)
    line(body.stringing.road,"#6c777c",1.5,true)
    line(issued.points,"#77e3c8",3)
    line([body.stringing.head.point,body.stringing.head.toward],"#d9a7ea",1.65)
    label(body.cushion[1],"Seat Cushion","#accd9b")
    label(body.windbag.anchor,"Windbag","#6cb9da")
    label(pose.head[0],"Human Head","#faf0bd")
    label(body.stringing.head.point,"Ribbon Head","#d9a7ea")
    label(body.stringing.tail.point,"Registered Tail","#d9a7ea")
    label(issued.points.at(-1),"Furnished extent","#77e3c8")
  } else if (gaze.view === "footings") {
    if (byId("coiling").value === "helix") {
      const {points} = data.closure.helical_reference
      line(points,"#67ccbc",2.2)
      for (const key of [0,12,24,144]) label(points[key],"/"+key,"#f0e1a6")
    } else {
      for (const [index,coil] of data.closure.trial_coils.entries())
        line(coil.points,palette[index],2.25)
      label(data.closure.trial_coils[0].entrance,"Shared opening · occupied contact","#f29483")
    }
  } else {
    const selected = Number(office.value)
    for (const i of [3,2,1,0]) {
      const square = data.framing[i]
      const active = selected === i
      line(square.corners,palette[i],active ? 2.6 : 1.3,i === 2,true,
        active ? palette[i]+"29" : palette[i]+"09")
      if (i !== 2)
        label(square.corners[i === 1 ? 1 : 0],i === 1 ? "Y 6 · paired faces" : "Y "+square.datum[1],palette[i])
    }
    for (const i of [0,1,2,3]) {
      const base = data.framing[0].corners[i]
      line([base,[base[0],12,base[2]]],"#43636a",.85,true)
    }
    line(data.perch.flat,"#85aaa9",1,true,true)
    line(data.crossing.corners,"#52838b",1.1,true,true)
    if (byId("perch-line").checked) {
      line([data.perch.camera,data.perch.toward_eighth],"#d7e7ee",1.5,true)
      label(data.perch.toward_eighth,"EIGHTH","#d7e7ee")
    }
    for (const [ray,ink] of [[data.eye,"#9cc4f1"],[data.light,"#f2b967"]]) {
      const on = ray === data.eye ? byId("eye").checked : byId("light").checked
      if (!on) continue
      line([ray.origin,add(ray.origin,scale(ray.direction,6.5))],ink,1.8,ray === data.light)
      label(ray.origin,ray === data.eye ? "Living Eye" : "Projectioning Light",ink)
    }
    const prepared = data.prepared_footings.carriers[Number(byId("carrier").value)]
    const [first,second] = prepared.section
    line(first,"#eaac82",1.6,true,true)
    line(second,"#eaac82",1.6,true,true)
    for (const [i,vertex] of first.entries()) line([vertex,second[i]],"#a66f58",1,true)
    label(first[0], "Prepared /"+prepared.address.split("/").at(-1),"#eaac82")
    const cob = data[byId("cob-reference").value]
    label(cob.origin,"COB reference","#f1e5a1")
    label(data.closure.zero,"Groundward ZERO","#e0c599")
  }
}

function showReading() {
  const fields = []
  const framing = data.framing[Number(office.value)]
  const material = data.closure.material
  if (gaze.view === "body") {
    const pose = data.body.poses[Number(byId("pose").value)]
    const extent = data.body.stringing.succession[Number(byId("extent").value)]
    fields.push(["Head / body",pose.yaw+"° body yaw · "+pose.head_pitch+"° head pitch"],
      ["Held Seat",pointText(data.body.seat)],
      ["Road",data.body.stringing.source],
      ["Furnished / remaining",display(extent.issued)+" / "+display(extent.remaining)+" extents"],
      ["Tail",pointText(data.body.stringing.tail.point)],
      ["Seat Cushion / Windbag","Registered section and ports. No measured displacement or transmission."])
  } else if (gaze.view === "footings") {
    fields.push(["Groundward ZERO",pointText(data.closure.zero)],
      ["Native helical developed extent",display(data.closure.helical_reference.developed)],
      ["Woven boundaries",data.closure.woven_turns.intervals.map(t=>display(t.addresses[1])).join(" → ")],
      ["Trial depth",data.closure.trial_coils.map(x=>display(x.depth)).join(" / ")],
      ["Occupied section","The sampled first pair contacts at the common opening."],
      ["THIS ONE TURN","Prepared and displaced closures refuse. No receipt."])
  } else {
    const b = byId("bearing").value === "b"
    fields.push(["Framing",framing.label],
      ["Finite Square",framing.extent.join(" × ")+" extents"],
      ["Registration / normal",pointText(b ? framing.datum_b : framing.datum)+" · "+pointText(b ? framing.normal_b : framing.normal)],
      ["Intervening extents", [data.closure.current_extent,data.closure.acquired_to_approaching,data.closure.ensuing_extent].join(" → ")],
      ...Object.entries(framing.incidence).map(([source,hit])=>[
        {eye:"Seated Eye",light:"Independent Light",perch:"NINTH direction"}[source],
        hit.parameter === undefined ? hit.status : hit.status+" · t "+display(hit.parameter)
      ]),
      ["COB source",data[byId("cob-reference").value].source],
      ["SEVENTH remainder",display(material.remaining)+" extent"],
      ["Mounted receiving authority","Held. Prepared Square incidence only."])
  }
  readback.replaceChildren(...fields.flatMap(([title,value])=>{
    const head = document.createElement("dt")
    const text = document.createElement("dd")
    head.textContent = title
    text.textContent = value
    return [head,text]
  }))
}

function update() {
  const structural = ["perch","section"].includes(gaze.view)
  byId("body-tools").hidden = gaze.view !== "body"
  byId("footing-tools").hidden = gaze.view !== "footings"
  byId("framing-tools").hidden = !structural
  office.disabled = !structural
  byId("bearing").disabled = !structural
  for (const button of views) button.setAttribute("aria-pressed",String(button.dataset.view===gaze.view))
  canvas.dataset.regard = gaze.view
  showReading()
  draw()
}

for (const button of views) button.addEventListener("click",()=>{
  gaze = {...ordinary(),view:button.dataset.view}
  update()
})
for (const field of document.querySelectorAll("input, select")) field.addEventListener("change",update)

const pivot = amount => { gaze.yaw += amount; draw() }
const magnify = factor => { gaze.scale = Math.max(.45,Math.min(2.8,gaze.scale*factor)); draw() }
byId("left").addEventListener("click",()=>pivot(-.15))
byId("right").addEventListener("click",()=>pivot(.15))
byId("near").addEventListener("click",()=>magnify(1.18))
byId("away").addEventListener("click",()=>magnify(1/1.18))
function restore() {
  gaze = ordinary()
  office.value = 0
  byId("bearing").value = "a"
  byId("cob-reference").value = "cob"
  byId("pose").value = 1
  byId("extent").value = 2
  byId("carrier").value = 0
  byId("coiling").value = "coil"
  for (const key of ["eye","light","perch-line"]) byId(key).checked = true
  update()
}
byId("return").addEventListener("click",restore)
canvas.addEventListener("pointerdown",event=>{
  if (!event.isPrimary) return
  drag = [event.clientX,event.clientY]
  canvas.setPointerCapture(event.pointerId)
})
canvas.addEventListener("pointermove",event=>{
  if (!drag || !event.isPrimary) return
  gaze.yaw += (event.clientX-drag[0])*.006
  gaze.pitch = Math.max(-.8,Math.min(.8,gaze.pitch+(event.clientY-drag[1])*.006))
  drag = [event.clientX,event.clientY]
  draw()
})
for (const type of ["pointerup","pointercancel","lostpointercapture"])
  canvas.addEventListener(type,()=>{drag=null})
canvas.addEventListener("keydown",event=>{
  const action = {ArrowLeft:()=>pivot(-.15),ArrowRight:()=>pivot(.15),
    "+":()=>magnify(1.18),"-":()=>magnify(1/1.18),Escape:restore}[event.key]
  if (action) {event.preventDefault(); action()}
})
new ResizeObserver(draw).observe(canvas)
update()
