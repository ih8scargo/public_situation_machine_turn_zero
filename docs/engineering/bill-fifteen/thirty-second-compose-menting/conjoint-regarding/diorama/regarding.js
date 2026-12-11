const data = window.conjoint
const pre = window.preintegration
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
let tablePrior = null
let ceilingProspect = ""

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
    table:tablePrior ? [pre.table.camera.up_right,pre.table.camera.pivot] :
      Number(byId("table-standing").value) === 4 ? [pre.table.camera.start,pre.table.camera.pivot] :
        [[9.7,5.3,4.8],[5.15,2.15,-1.1]],
    facets:[[4.9,3.2,.65],[4.7,1.57,-1.55]],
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
  canvas.dataset.camera = JSON.stringify({at,forward,scale:gaze.scale})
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

  function arrow(from,toward,ink) {
    line([from,toward],ink,2.6)
    const a = project(from)
    const b = project(toward)
    if (!a || !b) return
    const angle = Math.atan2(b[1]-a[1],b[0]-a[0])
    pen.beginPath()
    pen.moveTo(b[0]+10*Math.cos(angle+2.6),b[1]+10*Math.sin(angle+2.6))
    pen.lineTo(b[0],b[1])
    pen.lineTo(b[0]+10*Math.cos(angle-2.6),b[1]+10*Math.sin(angle-2.6))
    pen.strokeStyle = ink
    pen.stroke()
  }

  if (gaze.view === "table") {
    const t = pre.table
    const stage = Number(byId("table-standing").value)
    t.table.paths.slice(0,2).forEach(path => line(path,"#79cebf",2))
    line(t.door.points,"#d5aa7c",2,false,true)
    label(t.door.threshold,"ROOMING Door","#d5aa7c")
    if (stage === 1) {
      box(t.eight,"#46626a")
      label(t.zero,"EIGHT / World ZERO","#d5aa7c")
      line([t.groundward,t.seated], "#aac5c6",1.4,true)
      label(t.eye,"Seated Eye","#aac5c6")
    }
    if (stage === 2 || tablePrior) {
      line(t.four.corners,"#acbaf1",1.7,true,true)
      arrow(t.entrance_arrow.from,t.entrance_arrow.toward,"#eeb977")
      label(t.entrance_arrow.toward,"XT · Regarding THROUGH FOUR","#eeb977")
    }
    if (stage >= 3) {
      line(t.door.floor,"#5f8890",1,true)
      line(t.door.tablePath,"#758ba5",1.2,true)
      line(t.pocket.footprint,"#e0a9dd",1.7,false,true)
      label(t.pocket.center,"Elected Pocketing","#e0a9dd")
    }
    if (stage === 4 || tablePrior) {
      line(t.table_two.corners,"#dcc583",2,false,true,"#dcc58312")
      line(t.pocket_two.face,"#e0a9dd",1.45,true,true)
      line([t.stringing.head.point,t.stringing.head.toward],"#e6a2db",2)
      line(t.stringing.toward_center,"#a9d4cb",1,true)
      label(t.stringing.head.point,"Prepared Head","#e6a2db")
      label(t.stringing.tail.from,"Tail toward CENTER","#a9d4cb")
      label(t.table_two.corners[0],"TWO on Table","#dcc583")
      arrow(t.pocket_two.purchase,t.pocket_two.center,"#dba3cb")
      label(t.pocket_two.purchase,"XT WEDGING","#dba3cb")
    }
    if (tablePrior) {
      for (const [index,mark] of t.supports.entries()) {
        const shadow = [mark[0],0,mark[2]]
        line([shadow,mark],"#d7b79b",1.2,true)
        label(mark,String(index+1),"#d7b79b")
      }
    }
  } else if (gaze.view === "facets") {
    const f = pre.facets
    line(f.first.footprint,"#567887",1,true,true)
    line(f.second.footprint,"#567887",1,true,true)
    if (byId("facet-order").value !== "native") {
      const directions = byId("facet-order").value === "45" ? f.toward_135 : f.toward_45
      line(f.first_preview,"#70d3bf",2,false,true,"#70d3bf1e")
      line(f.second_preview,"#e7b881",2,false,true,"#e7b8811e")
      line(f.coincident_incidence,"#f6f2db",2.8)
      arrow(add(f.pivot,scale(directions[0],.28)),add(f.pivot,scale(directions[1],.28)),"#f6f2db")
      label(f.pivot,"Elected common line","#f6f2db")
    } else {
      label(f.first.center,"Pocketing 1","#a8c9cf")
      label(f.second.center,"Pocketing 2","#a8c9cf")
    }
  } else if (gaze.view === "body") {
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
    const choice = Number(byId("carrier").value)
    const prepared = pre.closure.carriers[choice === 0 ? "first" : "second"]
    const mouth = pre.closure.boundary.shared.trial_mouth.a
    line(mouth,"#7bd9c9",1.4,false,true)
    label(add(mouth[2],[0,.22,.10]),"Shared mouth · entry held","#7bd9c9")
    if (selected === 3 && ceilingProspect) label(pre.closure.surveyed_next_ceiling,ceilingProspect,"#f3dfae")
    const [first,second] = prepared.section
    line(first,"#eaac82",1.6,true,true)
    line(second,"#eaac82",1.6,true,true)
    for (const [i,vertex] of first.entries()) line([vertex,second[i]],"#a66f58",1,true)
    label(first[0], "Projectioning /"+prepared.address.split("/").at(-1),"#eaac82")
    const cob = data[byId("cob-reference").value]
    label(cob.origin,"COB reference","#f1e5a1")
    label(data.closure.zero,"Groundward ZERO","#e0c599")
  }
}

function showReading() {
  const fields = []
  const framing = data.framing[Number(office.value)]
  const material = data.closure.material
  if (gaze.view === "table") {
    const stage = Number(byId("table-standing").value)
    const available = ["Door and distinct World ZERO","Lower-left XT arrow THROUGH FOUR",
      "Surveyed working Table and elected Pocketing","TWO at its retained Table reference"][stage-1]
    fields.push(["Available FOR Regarding",available],
      ["Table center",pointText(pre.table.table_two.center)],
      ["Seat and World ZERO",pointText(pre.table.seated)+" · "+pointText(pre.table.zero)])
    if (stage === 2) fields.push(["XT arrow",display(pre.table.entrance_arrow.extent)+" extent · Regarding sign"])
    if (stage === 4 || tablePrior) fields.push(["Pocketing TWO diagonal",
      display(Math.hypot(...minus(pre.table.pocket_two.center,pre.table.pocket_two.purchase)))+" extent"])
    if (tablePrior) fields.push(["Four supports", "Four native underside markers and their inspection guides."],
      ["Held fitment","Mounted contact and load path remain open. The Table, body and Stringing retain their positions."],
      ["Upbearing","45° · "+pointText(pre.table.camera.up_right)])
    else if (stage === 4) fields.push(["Held camera","45° right plan reference. Select Upbearing to see the four underside marks and XT WEDGING."])
    else fields.push(["Seated approach","Distinct Door, Working Table and optical localities. No camera travel is appointed."])
  } else if (gaze.view === "facets") {
    const order = byId("facet-order").value
    fields.push(["Available FOR Regarding",order === "native" ? "Two separately registered Pocketings" :
        (order === "45" ? "45° TOWARD 135°" : "135° TOWARD 45°")+" at the elected preview pivot"],
      ["Native separation",display(pre.facets.native_separation)+" extents"],
      ["Finite facet",pre.facets.native_extent.join(" × ")+" extents"],
      ["Directed consequence","Consequential RE-STEP stays FROM SIXTH TOWARD SEVENTH. Projectioning returns TOWARD HERE."],
      ["Held fitment","The elected facet intersection furnishes a Regarding aperture. Occupied stock requires its own tested passage."])
  } else if (gaze.view === "body") {
    const pose = data.body.poses[Number(byId("pose").value)]
    const extent = data.body.stringing.succession[Number(byId("extent").value)]
    fields.push(["Head / body",pose.yaw+"° body yaw · "+pose.head_pitch+"° head pitch"],
      ["Held Seat",pointText(data.body.seat)],
      ["Road",data.body.stringing.source],
      ["Furnished / remaining",display(extent.issued)+" / "+display(extent.remaining)+" extents"],
      ["Tail",pointText(data.body.stringing.tail.point)],
      ["Seat Cushion / Windbag","Registered section and ports. No measured displacement or transmission."])
  } else if (gaze.view === "footings") {
    fields.push(["Available FOR Regarding","One selected finite Footing comparison or the native helical reference"],
      ["Groundward ZERO",pointText(data.closure.zero)],
      ["Native helical developed extent",display(data.closure.helical_reference.developed)],
      ["Woven boundaries",data.closure.woven_turns.intervals.map(t=>display(t.addresses[1])).join(" → ")],
      ["Trial depth",data.closure.trial_coils.map(x=>display(x.depth)).join(" / ")],
      ["Occupied section","The sampled first pair contacts at the common opening."],
      ["THIS ONE TURN","Prepared and displaced closures refuse. No receipt."])
  } else {
    const b = byId("bearing").value === "b"
    fields.push(["Available FOR Regarding",framing.label],
      ["Finite Square",framing.extent.join(" × ")+" extents"],
      ["Registration / normal",pointText(b ? framing.datum_b : framing.datum)+" · "+pointText(b ? framing.normal_b : framing.normal)],
      ["Intervening extents", [data.closure.current_extent,data.closure.acquired_to_approaching,data.closure.ensuing_extent].join(" → ")],
      ...Object.entries(framing.incidence).map(([source,hit])=>[
        {eye:"Seated Eye",light:"Independent Light",perch:"NINTH direction"}[source],
        hit.parameter === undefined ? hit.status : hit.status+" · t "+display(hit.parameter)
      ]),
      ["COB source",data[byId("cob-reference").value].source],
      ["SEVENTH remainder",display(material.remaining)+" extent"],
      ["ONE Standing / ONE Projectioning",byId("carrier").value === "0" ?
        "Standing /24 · Projectioning /12" : "Standing /12 · Projectioning /24"],
      ["Reserved HALF and HALF",pre.closure.reservation.here.map(display).join(" → ")+" FOR HERE · "+
        pre.closure.reservation.projection_toward_here.map(display).join(" → ")+" TOWARD HERE"],
      ["Shared mouth","The centered section can be Regarded. Mounted entry is held. Independent Light meets the plane behind its origin."])
    if (Number(office.value) === 3 && ceilingProspect) fields.push(["Prospective Stringing",ceilingProspect],
      ["Closure","Prepared at the registered Ceiling address. Actual extent and TURN remain held."])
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
  byId("table-tools").hidden = gaze.view !== "table"
  byId("facet-tools").hidden = gaze.view !== "facets"
  byId("ceiling-tools").hidden = !(structural && Number(office.value) === 3)
  byId("table-lift").hidden = Number(byId("table-standing").value) !== 4 && !tablePrior
  byId("table-lift").setAttribute("aria-pressed",String(tablePrior !== null))
  byId("table-lift").textContent = tablePrior ? "Return from 45° Upbearing" : "45° UP TOWARD right"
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
  tablePrior = null
  gaze = {...ordinary(),view:button.dataset.view}
  update()
})
for (const field of document.querySelectorAll("input, select")) field.addEventListener("change",update)

byId("table-lift").addEventListener("click",()=>{
  if (tablePrior) {
    gaze = tablePrior
    tablePrior = null
  } else {
    tablePrior = {...gaze}
    gaze = {...ordinary(),view:"table"}
  }
  update()
})
byId("ceiling-prospect").addEventListener("submit",event=>{
  event.preventDefault()
  ceilingProspect = byId("ceiling-string").value.trim()
  update()
})
byId("ceiling-cancel").addEventListener("click",()=>{
  ceilingProspect = ""
  byId("ceiling-string").value = ""
  update()
})

const pivot = amount => { gaze.yaw += amount; draw() }
const magnify = factor => { gaze.scale = Math.max(.45,Math.min(2.8,gaze.scale*factor)); draw() }
byId("left").addEventListener("click",()=>pivot(-.15))
byId("right").addEventListener("click",()=>pivot(.15))
byId("near").addEventListener("click",()=>magnify(1.18))
byId("away").addEventListener("click",()=>magnify(1/1.18))
function restore() {
  gaze = ordinary()
  tablePrior = null
  ceilingProspect = ""
  byId("ceiling-string").value = ""
  byId("table-standing").value = 1
  byId("facet-order").value = "native"
  office.value = 0
  byId("bearing").value = "a"
  byId("cob-reference").value = "cob"
  byId("pose").value = 1
  byId("extent").value = 2
  byId("carrier").value = 1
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
