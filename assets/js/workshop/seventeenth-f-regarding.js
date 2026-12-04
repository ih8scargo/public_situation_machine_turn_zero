import {makeRoundabout,cameraControls} from "../../../docs/architecture/inspectioning/one-working-machine/roundabout.mjs"
import {tableImage} from "../../../docs/architecture/inspectioning/one-working-machine/seventeenth-d-material.mjs"
import {resolutionBoundary} from "../../../docs/architecture/inspectioning/one-working-machine/seventeenth-f-boundary.mjs"
import {workshop} from "../../../docs/architecture/inspectioning/one-working-machine/seventeenth-e-rail.mjs"
import material from "../../../docs/architecture/inspectioning/one-working-machine/seventeenth-f-viewer.json"

const prefix="seventeenth-f"
const modes=["OFF","HOVER","ALL"]
const toViewer={plan:"plan",elevation:"front",section:"section"}
const fromViewer={plan:"plan",front:"elevation",section:"section"}
const format=n=>String(Number(n.toFixed(6))).replace("-","−")
const tuple=p=>"("+p.map(format).join(", ")+")"
const svgNS="http://www.w3.org/2000/svg"

function button(id,text,action) {
  const node=document.createElement("button")
  node.id=prefix+"-"+id
  node.type="button"
  node.textContent=text
  node.addEventListener("click",action)
  return node
}

function node(type,attrs={}) {
  const item=document.createElement(type)
  for(const [key,value] of Object.entries(attrs)) item.setAttribute(key,value)
  return item
}

function viewers(owner) {
  const tray=node("div",{id:prefix+"-viewing",hidden:"",role:"region","aria-label":"Regarding alongside the ribbon aperture"})
  const local=node("div",{id:prefix+"-near","aria-label":"Operate the visible comparison"})
  const tools=node("div",{id:prefix+"-camera","aria-label":"Independent ROUNDABOUT camera"})
  const labels=node("div",{id:prefix+"-labels","aria-label":"Situated Inscriptionings"})
  const output=node("output",{id:prefix+"-what-for"})
  tray.append(local,tools,labels,output)
  owner.root.after(tray)
  cameraControls(prefix)
  tools.querySelector(".muted").classList.add("sr-only")
  return {tray,local,tools,labels,output}
}

function activeNeedle(scene) {
  return scene.state.needle==="new-pocketing"?material.anatomy.successor:material.anatomy.baseline
}

function situated(scene, owner) {
  const needle=activeNeedle(scene)
  const {card,state}=scene
  const source={
    "reliable-six":"seventeenth-d-turn.mjs / reliable SIX framing",
    table:"seventeenth-e-evidence.json / world.table and world.surface",
    "rear-cup":"seventeenth-b-support.mjs / returnBearing.centers.rear",
    collar:"seventeenth-b-support.mjs / things.collar",
    needle:"seventeenth-b-support.mjs / returnBearing.needle.nativeShaft",
    here:"constitutional:HERE / exact D folded geometry",
    seven:"motor-witness.json / composition.landings",
    bellows:"eighth:bellows-camera-comparison / elected inherited angular section",
    netting:workshop.slices.registrations[state.slice].netting.source,
    "human-bearing":"seventeenth-e-ledger.json / current signed present reference",
    "regarding-ray":"seventeenth-f-ledger.json / signed seated Eye comparison",
    "light-ray":material.observation[state.slice].light.id,
  }
  const p=(id,name,point,meaning)=>({id,name,point,meaning,source:source[id]??card.source.path})
  const ribbon=p(scene.layer,"Ribbon "+scene.layer.split("/").at(-1),scene.material.current.head,
    "Same origin "+scene.layer+" · finite profile .12 × .02 · elected "+card.name+".")
  const fixed=[
    p("reliable-six","SIX",workshop.world.reliableCenter,"Reliable AT REST framing · invariant source and Camera."),
    p("table","RE-Surfacing Table",workshop.world.surface,"World Table surface · constitutional Tuple TWO AND A HALF."),
    p("human-bearing","Human Bearing",scene.out.present.origin,
      "Signed present origin "+tuple(scene.out.present.origin)+" toward Head "+tuple(scene.out.present.bearing[1])+"."),

  ]
  if(card.index<=3 || card.index===9) fixed.push(
    p("rear-cup","Sounding Cup",needle.cup,"Rear Cup · independent finite comparison. Fitted transfer YELLOW."),
    p("collar","Collar",needle.collar,"Signed comparative Collar pivot · mounted Purchase YELLOW."),
    p("needle","Quilling Stitching Needle",needle.shaft[1],"Finite shaft · Groundward Purchase and ordered comparison. Mechanical transmission YELLOW."))
  if(card.index>=8) fixed.push(
    p("bellows","Bellows Camera",workshop.slices.registrations[state.slice].reference,"Inherited angular section · native intersections and occlusions in custody."),
    p("netting","Observationary Netting",workshop.slices.registrations[state.slice].netting.exactSourceSlices[0][0],
      "Independent registered source interval. Temporal relation remains YELLOW."),
    p("regarding-ray","Ray FOR Regarding",material.observation[state.slice].regarding.toward,
      "Seated Eye and elected section. Original casing occlusion remains."),
    p("light-ray","Ray of Light",material.observation[state.slice].light.line[0],
      "Separate signed Light source. It retains its own Ray and receiving locality."))

  if(card.index===4||card.index===7) fixed.push(
    p("here","HERE Square",material.seam.hinge.center,"The lip is the same FOUR HERE Square. Fitted hinge YELLOW."),
    p("seven","Particular SEVEN",scene.out.here.seven[0][0],"Material corner interpolation and independent rigid FOUR." ))
  const transfer=point=>owner.role==="ft"?point:tableImage(point,scene.out.chart)
  return [ribbon,...fixed].map(record=>({...record,point:transfer(record.point)}))
}

export const particularRegarding={
  ensureParticularViewer() {
    if(this.particularViewer) return this.particularViewer
    const furniture=viewers(this)
    const {local,tools,labels,output}=furniture
    const act=(verb,value)=>this.use({fourteenthAction:"seventeenth-b-ribbon-"+verb,value})
    const current=()=>this.ribbonAtlas
    local.append(
      button("needle","New Pocketing",()=>act("needle",current().needle==="refashion"?"new-pocketing":"refashion")),
      button("sheet","Set sheet +15°",()=>act("sheet",current().sheet===15?0:15)),
      button("boundary","Before / at RE-STEP",()=>act("moment",current().moment==="at-step"?"before":"at-step"))
    )
    const redraw=()=>{
      const data=this.ribbonPlot
      if(!data || !this.ribbonAtlas) return
      const flat=fromViewer[camera.offset().projection]
      if(flat) this.reciprocal.view=flat
      const {canvas,...render}=data
      this.drawRibbonAtlas(canvas,render)
    }
    const role=this.role
    const origin=role==="ft"?workshop.origins.pittoning:workshop.world.surface
    const camera=makeRoundabout(this.scene,origin,redraw,prefix,{width:600,height:600,
      starting:{projection:toViewer[this.reciprocal.view]},
      enabled:event=>Boolean(this.ribbonAtlas)&&!event.target.closest?.("[data-ribbon-origin],[data-f-thing]")})
    this.scene.setAttribute("tabindex","0")
    const status={...furniture,camera,mode:"HOVER",picked:null,pinned:new Set(),isolated:false,surface:false,initial:camera.offset()}
    this.particularViewer=status
    tools.append(
      button("focus","Center on selected Thing",()=>{
        const value=status.targets?.find(r=>r.id===status.picked) ?? status.targets?.[0]
        if(value) camera.focus(value.point)
      }),
      button("pan-left","Pan left",()=>camera.pan(-20,0)),
      button("pan-right","Pan right",()=>camera.pan(20,0)),
      button("pan-up","Pan up",()=>camera.pan(0,-20)),
      button("pan-down","Pan down",()=>camera.pan(0,20)),
      button("isolate","Isolate material",()=>{status.isolated=!status.isolated;redraw()}),
      button("surface","Show surfaces",()=>{status.surface=!status.surface;redraw()}),
      button("return","Return Regarding",()=>{status.isolated=false;camera.restore(status.initial)})
    )
    modes.forEach(value=>labels.append(button("label-"+value.toLowerCase(),value,()=>{
      status.mode=value
      redraw()
    })))
    labels.append(
      button("hold-label","Hold label",()=>{
        if(status.picked) status.pinned.add(status.picked)
        redraw()
      }),
      button("dismiss-label","Dismiss label",()=>{
        status.pinned.delete(status.picked)
        status.dismissed=status.picked
        redraw()
      })
    )
    output.setAttribute("aria-live","polite")
    return status
  },

  hideParticularViewer() {
    if(!this.particularViewer) return
    this.particularViewer.tray.hidden=true
    this.root.removeAttribute("data-f-regarding")
    this.scene.removeAttribute("tabindex")
    this.scene.setAttribute("role","img")
  },

  startParticularViewer() {
    if(!this.particularViewer) return
    this.particularViewer.picked=null
    this.particularViewer.mode="HOVER"
    this.particularViewer.pinned.clear()
    this.particularViewer.dismissed=null
    this.particularViewer.isolated=false
    this.particularViewer.surface=false
    const initial={...this.particularViewer.initial,projection:toViewer[this.reciprocal.view]}
    this.particularViewer.initial=initial
    this.particularViewer.camera.restore(initial)
  },

  chooseParticularFlat(view) {
    if(!this.particularViewer||!this.ribbonAtlas) return
    const {camera}=this.particularViewer
    camera.restore({...camera.offset(),projection:toViewer[view]})
  },

  particularProjection(scene,flat) {
    const controls=this.ensureParticularViewer()
    const {camera,tray}=controls
    tray.hidden=false
    this.root.dataset.fRegarding="true"
    this.scene.setAttribute("tabindex","0")
    this.scene.setAttribute("role","group")
    const state=camera.offset()
    return state.projection==="volume"?camera.projection(42):
      p=>{const [x,y]=flat(p);return [300+(x-300)*state.zoom+state.x,300+(y-300)*state.zoom+state.y]}
  },

  particularTraits(group,scene,project,graphic,line) {
    const controls=this.particularViewer
    const {camera,local,mode,labels,output}=controls
    const needle=activeNeedle(scene)
    const transfer=path=>this.role==="ft"?path:path.map(p=>tableImage(p,scene.out.chart))
    const trace=(layer,paths)=>line(group,paths.map(transfer),project,
      {class:"seventeenth-f-trace "+layer,"data-f-trace":layer})
    const card=scene.card.index
    const needleApplicable=card<=3 || card===9
    if(needleApplicable) trace("needle",[needle.shaft,[needle.cup,needle.cupToNeedle.finite],[needle.collar,needle.collarToNeedle.finite]])
    if(card===4 || card===7) trace("hinge",[[material.seam.hinge.from,material.seam.hinge.toward],
      ...material.seam.wedging.faces,material.seam.receiver.route])
    if(card>=8) {
      const observation=material.observation[scene.state.slice]
      trace("observation",[observation.aperture.opening,observation.regarding.line,observation.light.line,
        ...observation.comparator.sections])
    }
    if(card===9) trace("bridge",scene.state.bridge?[...material.bridge.sections,material.bridge.stages]:[])
    const s=scene.state
    const needleControl=local.querySelector("#"+prefix+"-needle")
    needleControl.hidden=!needleApplicable
    needleControl.textContent=s.needle==="refashion"?"New Pocketing":"Retain Needle Bearing"
    local.querySelector("#"+prefix+"-sheet").textContent=s.sheet===15?"Return sheet to 0°":"Set sheet +15°"
    const boundary=local.querySelector("#"+prefix+"-boundary")
    boundary.textContent=s.moment==="at-step"?"B qualified · Compare before":"Compare at RE-STEP"
    boundary.title=scene.comparison.name
    labels.querySelectorAll('button[id^="seventeenth-f-label-"]').forEach((n,i)=>n.setAttribute("aria-pressed",String(modes[i]===mode)))
    group.dataset.isolated=String(controls.isolated)
    group.dataset.surface=String(controls.surface)
    const face=group.querySelector('[data-ribbon-layer="face"]')
    if(face) {
      const points=face.getAttribute("points")?.split(" ")??[]
      if(points.length>2&&points[0]===points.at(-1)) face.dataset.fSurface="true"
    }
    controls.tools.querySelector("#"+prefix+"-isolate").textContent=controls.isolated?"Restore surroundings":"Isolate material"
    controls.tools.querySelector("#"+prefix+"-surface").textContent=controls.surface?"Show wireframe":"Show surfaces"
    const snapshot=camera.offset()
    group.dataset.viewer=JSON.stringify({...snapshot,eye:this.scene.dataset.eye,labelMode:mode})
    group.dataset.fNeedle=JSON.stringify(needle.shaft)
    group.dataset.fIndex="unresolved"
    controls.targets=situated(scene,this)
    const selected=controls.targets.find(r=>r.id===controls.picked)
    output.textContent=selected?selected.meaning+" Source "+selected.source+".":"Select a mark on the geometry to read its office."
    const visible=[]
    for (const record of controls.targets) {
      const at=project(record.point)
      if(!at||Math.hypot(at[0]-300,at[1]-300)>204) continue
      const item=graphic("g",{class:"seventeenth-f-subject","data-f-thing":record.id,tabindex:"0",role:"button",
        "aria-label":record.name, "data-source":record.source,"aria-pressed":String(controls.picked===record.id),"data-label-mode":mode,
        "data-pinned":String(controls.pinned.has(record.id)),"data-dismissed":String(controls.dismissed===record.id)})
      const [x,y]=at
      const ay=Math.min(457,Math.max(144,y+13))
      const placement=[x>365?x-10:x+10,ay]
      while(visible.some(other=>Math.abs(placement[1]-other[1])<16&&Math.abs(placement[0]-other[0])<120))
        placement[1]+=16
      visible.push(placement)
      const circle=graphic("circle",{cx:x,cy:y,r:6,class:"seventeenth-f-mark"})
      const label=graphic("text",{x:placement[0],y:placement[1],class:"seventeenth-f-label",
        "text-anchor":x>365?"end":"start"},record.name)
      const leader=graphic("line",{x1:x,y1:y,x2:placement[0],y2:placement[1],class:"seventeenth-f-leader"})
      item.append(leader,circle,label)
      const select=()=>{
        controls.picked=record.id
        controls.dismissed=null
        group.querySelectorAll("[data-f-thing]").forEach(n=>{
          n.setAttribute("aria-pressed",String(n.dataset.fThing===record.id))
          n.dataset.dismissed="false"
        })
        output.textContent=record.meaning+" Source "+record.source+"."
      }
      item.addEventListener("click",select)
      item.addEventListener("keydown",event=>{
        if(!["Enter"," "].includes(event.key)) return
        event.preventDefault()
        select()
      })
      group.append(item)
    }
  },

  readParticularBoundary(scene,element) {
    const reading=resolutionBoundary(scene)
    const panel=element("details",{id:"seventeenth-f-readback"})
    panel.open=this.particularReadingOpen===true
    panel.addEventListener("toggle",()=>{this.particularReadingOpen=panel.open})
    panel.dataset.boundary=reading.boundary.pose
    panel.dataset.term=reading.term
    panel.dataset.turn=reading.turn
    panel.dataset.revision=reading.revision
    panel.append(element("summary",{},"Resolutioning boundary · signed PRETEND readback"),
      element("p",{},reading.boundary.label+" · "+reading.cage+" · source stations "+
        format(reading.boundary.from)+" → "+format(reading.boundary.toward)+"."),
      element("p",{},"Originating Purchase "+format(reading.bearing.source.angle)+"° · elected comparison "+format(reading.bearing.elected)+"°."),
      element("p",{},"Signed A "+tuple(reading.material.sections[0][0].from)+" · reciprocal B "+tuple(reading.material.sections[0][0].to)+"."),
      element("p",{},"SEVEN side "+format(reading.seven.side[0])+" · rigid "+format(reading.seven.rigidSide[0])+
        " · installing and mounted station correspondence YELLOW."),
      element("p",{},"Anchored turning index remains unresolved for this TERM. Exact source TURN "+material.catchUp.turn+"."))
    return panel
  },
}

export function clipPaths(paths,project) {
  if(!project.clip) return paths
  return paths.flatMap(path=>{
    if(path.length===1) return project(path[0])?[path]:[]
    if(path.every(point=>project(point))) return [path]
    return path.slice(1).map((point,i)=>project.clip(path[i],point)).filter(Boolean)
  })
}
