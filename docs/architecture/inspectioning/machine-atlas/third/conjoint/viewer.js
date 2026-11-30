import {assemble, scenes, sources, valveSection} from "./assembly.js"

const get = id => document.getElementById(id)
const drawing = get("drawing"), geometry = get("geometry"), register = get("things")
const SVG = "http://www.w3.org/2000/svg"
const colors = {inherited:"#88d9c5",developed:"#91bbec",yellow:"#f0cb82",refused:"#ff9cae"}
const overviewPins = new Set(["world","post","wheel","road","footing-one","footing-two","ninth","seam",
  "main-projectioning","cushion","valve-joint","cage-office","longhouse","roundabout","table","harbor"])
const course = ["cushion","bends","onward-joint","floor","door","membrane","valve-joint","upstanding-joint","globular","needle","staging-door","cage-office","cage-joint","rail-joint","longhouse","table-joint"]
let assembly, scene, view, selection, valve, drag, projection, visible

function svg(parent, name, attributes, label) {
  const node = document.createElementNS(SVG,name)
  for (const [key,value] of Object.entries(attributes)) node.setAttribute(key,value)
  if (label !== undefined) node.textContent = label
  parent.append(node)
  return node
}

function button(parent, name, action) {
  const node = document.createElement("button")
  node.type = "button"
  node.textContent = name
  node.addEventListener("click",action)
  parent.append(node)
  return node
}

function xyz(point) {
  return point.map(v=>Number(v.toFixed(4))).join(", ")
}

function path(paths) {
  return paths.map(points => points.map((point,i) => {
    const [x,y]=projection(point)
    return (i ? "L" : "M")+x.toFixed(1)+" "+y.toFixed(1)
  }).join(" ")).join(" ")
}

function draw() {
  const {center,scale,yaw,pitch} = view
  const mode = get("view-type").value
  const a = mode === "side" ? -Math.PI/2 : mode === "orbit" ? yaw : 0
  const b = mode === "plan" ? Math.PI/2 : mode === "orbit" ? pitch : 0
  projection = p => {
    const [x,y,z] = p.map((value,i)=>value-center[i])
    const u = Math.cos(a)*x-Math.sin(a)*z
    const depth = Math.sin(a)*x+Math.cos(a)*z
    return [400+u*scale, 306-(Math.cos(b)*y-Math.sin(b)*depth)*scale]
  }
  geometry.dataset.view = [scene,mode,view.yaw,view.pitch,view.scale].join(":")
  drawing.replaceChildren()
  const shown = get("toward").checked ? visible : visible.filter(item=>!["seam","coil-joint"].includes(item.id))
  const ordered = [...shown.filter(item=>item.id!==selection),...shown.filter(item=>item.id===selection)]
  for (const item of ordered) {
    if (!item.paths.length) continue
    svg(drawing,"path",{d:path(item.paths),class:
      "trace "+item.status.toLowerCase()+(item.id===selection?" selected":"")+
      (["world","six","four","rail","post","monitor"].includes(item.id)?" context":""),"data-trace":item.id})
  }
  for (const item of ordered) {
    if (scene==="all" && item.id!==selection && !overviewPins.has(item.id)) continue
    const [x,y] = projection(item.anchor)
    if (x<12 || x>788 || y<12 || y>598) continue
    const pin = svg(drawing,"g",{class:"pin "+item.status.toLowerCase()+(item.id===selection?" selected":""),
      "data-pin":item.id,transform:`translate(${x} ${y})`,role:"button",tabindex:0,"aria-label":item.label})
    svg(pin,"circle",{r:item.id===selection?10:8})
    svg(pin,"text",{"text-anchor":"middle",y:3.5},visible.indexOf(item)+1)
    svg(pin,"title",{},item.label)
  }
}

function select(id, focusPin = false) {
  const item=visible.find(value=>value.id===id)
  if (!item) return
  selection=id
  register.value=id
  get("status").textContent=item.status
  get("status").className=item.status.toLowerCase()
  get("name").textContent=item.label
  get("office").textContent=item.office
  get("coordinates").textContent="World anchor ("+xyz(item.anchor)+")"
  get("measurement").textContent=item.detail
  get("next").textContent=item.next
  const source=get("source")
  source.textContent="Source and registration"
  source.href=item.source
  draw()
  if (focusPin) drawing.querySelector(`[data-pin="${id}"]`)?.focus()
}

function chooseScene(id) {
  scene=id
  view={...scenes[id]}
  get("view-type").value="orbit"
  visible=assembly.items.filter(item=>item.views.includes(scene))
  const nav=get("scenes")
  for (const node of nav.children) node.setAttribute("aria-pressed",String(node.dataset.scene===id))
  register.replaceChildren(...visible.map((item,i)=>new Option(`${i+1} · ${item.label}`,item.id)))
  get("toward").checked=true
  get("toward-label").hidden=id!=="ninth"
  get("valve").hidden=id!=="valve"
  get("succession").hidden=id!=="course"
  get("station").value=course[0]
  if (id==="valve") showValve("closed")
  const defaults={all:"road",coil:"wedging",ninth:"seam",valve:"portal",course:"cushion",table:"harbor"}
  select(defaults[id])
}

function showValve(state) {
  valve=state
  const fraction=state==="open"?1:state==="closed"?0:get("travel").valueAsNumber
  const section=valveSection(fraction,assembly.valve.width,assembly.valve.cube)
  for (const button of get("valve-controls").children) button.setAttribute("aria-pressed",String(button.dataset.valve===valve))
  get("travel").hidden=get("travel-label").hidden=state!=="transition"
  const surface=get("valve-section")
  surface.replaceChildren()
  const x=v=>20+v/section.width*280
  svg(surface,"rect",{x:20,y:17,width:280,height:51,fill:"#20323a",stroke:"#809291"})
  svg(surface,"rect",{x:x(section.end),y:17,width:300-x(section.end),height:51,fill:colors.yellow,opacity:.37})
  svg(surface,"rect",{x:x(section.left),y:28,width:x(section.right)-x(section.left),height:29,fill:"none",
    stroke:section.margin<0?colors.refused:colors.inherited,"stroke-width":2,"stroke-dasharray":"5 4"})
  svg(surface,"line",{x1:x(.15),x2:x(.15),y1:10,y2:74,stroke:"#e7eee0","stroke-width":1.5})
  svg(surface,"circle",{cx:x(.15),cy:43,r:3.4,fill:"#e7eee0"})
  get("valve-reading").textContent = {
    closed:"Native stock remains in the World view. At rise, the .25 CUBICAL overlaps the solid pan by .025 in Y.",
    open:"The detached .30 opening admits the centered .25 section with +.025 each side. Native pan and mounting refusal remain.",
    transition:`Detached exposed width ${section.end.toFixed(3)}. Minimum side margin ${section.margin.toFixed(3)}. The String witness lies on the centerline. Closure across occupied material or String requires a verified clearance or a lawful relinquishment.`,
  }[valve]
  surface.dataset.condition=state
  surface.dataset.margin=section.margin.toFixed(4)
}

function rotate(dx, dy=0) {
  get("view-type").value="orbit"
  view.yaw+=dx
  view.pitch=Math.max(-1.45, Math.min(1.45,view.pitch+dy))
  draw()
}
function zoom(factor) {
  view.scale=Math.max(25,Math.min(470,view.scale*factor))
  draw()
}

async function start() {
  const entries=await Promise.all(Object.entries(sources).map(async ([key,url])=>{
    const response=await fetch(url)
    if (!response.ok) throw new Error("Missing geometry witness "+url)
    return [key,await response.json()]
  }))
  assembly=assemble(Object.fromEntries(entries))
  const nav=get("scenes")
  for (const [id, spec] of Object.entries(scenes)) button(nav,spec.label,()=>chooseScene(id)).dataset.scene=id
  for (const id of course) get("station").append(new Option(assembly.items.find(v=>v.id===id).label,id))
  get("station").addEventListener("change",event=>select(event.target.value))
  get("view-type").addEventListener("change",draw)
  get("toward").addEventListener("change",event=>{
    if (!event.target.checked && selection==="seam") select("slate")
    else draw()
  })
  register.addEventListener("change",()=>select(register.value))
  get("reset").addEventListener("click",()=>chooseScene("all"))
  get("turn-left").addEventListener("click",()=>rotate(-.17))
  get("turn-right").addEventListener("click",()=>rotate(.17))
  get("zoom-out").addEventListener("click",()=>zoom(.84))
  get("zoom-in").addEventListener("click",()=>zoom(1.19))
  get("travel").addEventListener("input",()=>showValve("transition"))
  for (const node of get("valve-controls").children) node.addEventListener("click",()=>showValve(node.dataset.valve))
  drawing.addEventListener("click",event=>{
    const pin=event.target.closest("[data-pin]")
    if (pin) select(pin.dataset.pin)
  })
  drawing.addEventListener("keydown",event=>{
    const pin=event.target.closest("[data-pin]")
    if (pin && (event.key==="Enter"||event.key===" ")) {
      event.preventDefault()
      select(pin.dataset.pin,true)
    }
  })
  geometry.addEventListener("pointerdown",event=>{
    if (event.target.closest("[data-pin]") || event.button!==0) return
    drag={id:event.pointerId,x:event.clientX,y:event.clientY}
    geometry.setPointerCapture(event.pointerId)
  })
  geometry.addEventListener("pointermove",event=>{
    if (!drag || drag.id!==event.pointerId) return
    rotate((event.clientX-drag.x)*.008,(event.clientY-drag.y)*.006)
    drag={id:event.pointerId,x:event.clientX,y:event.clientY}
  })
  geometry.addEventListener("lostpointercapture",()=>{drag=null})
  chooseScene("all")
  get("load-state").hidden=true
  get("instrument").hidden=false
  get("instrument").dataset.world=assembly.world
  get("instrument").dataset.pose=assembly.frozen
}

start().catch(error=>{get("load-state").textContent=error.message+" Serve the docs directory over loopback to load the retained sources."})
