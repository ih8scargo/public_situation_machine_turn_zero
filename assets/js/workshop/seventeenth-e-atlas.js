import {boundedElection,cages,compareRail,defaultElection,foldedModes,railElection,scaleNames,workshop} from "../../../docs/architecture/inspectioning/one-working-machine/seventeenth-e-rail.mjs"
import {tableImage} from "../../../docs/architecture/inspectioning/one-working-machine/seventeenth-d-material.mjs"
import {clipPaths,particularRegarding} from "./seventeenth-f-regarding.js"
import {composePerspective,views} from "../../../docs/architecture/inspectioning/one-working-machine/seventeenth-b-perspectives.mjs"

const subject="material-throughing"
const preference="17e"
const sessionPreference="17e-session"
const plotId="seventeenth-e-aperture"
const titles={plan:"Plan",elevation:"Elevation",section:"Perpendicular Sectioning"}
const number=n=>String(Number(n.toFixed(6))).replace("-","−")
const point=values=>"("+values.map(number).join(", ")+")"
const exact="https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/"

function releasePreference() {
  const url=new URL(location.href)
  url.searchParams.delete(preference)
  url.searchParams.delete(sessionPreference)
  history.replaceState(history.state,"",url)
}

function selectedURL(counterpart,state,channel) {
  const url=new URL(counterpart,location.href)
  url.searchParams.set(preference,JSON.stringify(state))
  if (channel) url.searchParams.set(sessionPreference,channel)
  return url.pathname+url.search
}

function current(owner) {
  if (owner.ribbonScene?.state!==owner.ribbonAtlas) {
    const state=owner.ribbonAtlas
    owner.ribbonScene={state,value:compareRail(state)}
  }
  return owner.ribbonScene.value
}

function manifest(plot,scene,owner) {
  const p=plot.dataset
  p.revision=scene.revision
  p.identity=scene.identity
  p.reference=owner.reciprocal.registration.address
  p.standing=scene.card.id
  p.layer=scene.layer
  p.point=JSON.stringify(scene.material.current.head)
  p.bearing=JSON.stringify(scene.out.here.selected[1])
  p.counterpart=JSON.stringify(scene.out.reciprocal.selected[1])
  p.purchase=scene.out.purchase.angle
  p.moment=scene.state.moment
  p.role=owner.role
  p.bQualified=String(scene.authority.recorded.hasQualifiedB)
  p.gathered=scene.material.prefix.join(",")
  p.authority=String(scene.authority.recorded.revision)
}

function cagePlan(ribbon,scene,course=scene.state.course) {
  const NS="http://www.w3.org/2000/svg"
  const svg=document.createElementNS(NS,"svg")
  svg.setAttribute("aria-hidden","true")
  svg.setAttribute("viewBox","0 0 80 22")
  const opposite=course==="across"
  const transform=opposite ? point=>tableImage(point,scene.out.chart) : point=>point
  const from=transform(ribbon.head)
  const render=path=>path.map(raw=>{
    const point=transform(raw)
    return [39+(point[0]-from[0])*24,11-(point[2]-from[2])*24].join(",")
  }).join(" ")
  const outline=document.createElementNS(NS,"polyline")
  outline.setAttribute("points",render(opposite?ribbon.back:ribbon.front))
  const axis=document.createElementNS(NS,"polyline")
  axis.setAttribute("points",render(ribbon.paths[0]))
  axis.setAttribute("class","mini-centerline")
  svg.append(outline,axis)
  return svg
}

export const ribbonRegarding = {
  ...particularRegarding,
  closeRibbonPair() {
    this.ribbonChannel?.close()
    this.ribbonChannel=null
    this.ribbonPair=null
  },

  attachRibbonPair(token) {
    this.closeRibbonPair()
    if (!/^[a-f0-9-]{36}$/.test(token) || !globalThis.BroadcastChannel) return
    this.ribbonPair=token
    const sender=crypto.randomUUID()
    this.ribbonOrder={count:0,sender:""}
    this.ribbonSender=sender
    this.ribbonChannel=new BroadcastChannel("psm.17e:"+token)
    this.ribbonChannel.onmessage=({data})=>{
      if (!this.ribbonAtlas || data?.address!==this.reciprocal?.registration.address) return
      try {
        const proposed=boundedElection(data.state)
        const stamp=data.stamp
        if (!Number.isSafeInteger(stamp?.count) || stamp.count<1 || !/^[a-f0-9-]{36}$/.test(stamp.sender)) return
        const current=this.ribbonOrder
        const newer=stamp.count>current.count || (stamp.count===current.count && stamp.sender>current.sender)
        const gathered=Math.max(proposed.gathered,this.ribbonAtlas.gathered)
        if (!newer && gathered===this.ribbonAtlas.gathered) return
        this.ribbonOrder=newer?stamp:current
        this.ribbonAtlas={...(newer?proposed:this.ribbonAtlas),gathered}
        this.ribbonRefusal=null
        this.paint()
      } catch {
        // A peer can only offer a valid read-only election for this signed address.
      }
    }
  },

  publishRibbonPair() {
    if (!this.ribbonChannel) return
    this.ribbonOrder={count:this.ribbonOrder.count+1,sender:this.ribbonSender}
    this.ribbonChannel.postMessage({address:this.reciprocal.registration.address,state:this.ribbonAtlas,stamp:this.ribbonOrder})
  },

  selectRibbonFromURL(registration) {
    this.closeRibbonPair()
    this.ribbonAtlas=null
    this.ribbonRefusal=null
    if (registration.subject!==subject) return
    const params=new URL(location.href).searchParams
    const address=params.get(preference)
    if (address===null) return
    try {
      this.ribbonAtlas=boundedElection(JSON.parse(address))
      this.attachRibbonPair(params.get(sessionPreference) ?? "")
    } catch {
      this.ribbonRefusal="The ribbon election is unavailable at this address."
      releasePreference()
    }
  },

  useRibbonAtlas(action) {
    if (this.reciprocal?.registration.subject!==subject || !action.fourteenthAction.startsWith("seventeenth-b-ribbon-")) return false
    const verb=action.fourteenthAction.slice("seventeenth-b-ribbon-".length)
    if (verb==="open") {
      this.ribbonAtlas={...defaultElection}
      this.ribbonRefusal=null
      this.startParticularViewer()
      if (globalThis.crypto?.randomUUID) this.attachRibbonPair(crypto.randomUUID())
      return true
    }
    if (verb==="leave") {
      this.closeRibbonPair()
      this.ribbonAtlas=null
      this.ribbonRefusal=null
      releasePreference()
      return true
    }
    if (!this.ribbonAtlas) return true
    const value=["card","sheet","door","slice"].includes(verb)?Number(action.value):action.value
    try {
      this.ribbonAtlas=railElection(this.ribbonAtlas,verb,value)
      this.ribbonRefusal=null
      this.publishRibbonPair()
    } catch (error) {
      this.ribbonRefusal=error.message
    }
    return true
  },

  drawRibbonAtlas(canvas,{graphic,line,ellipseProjection}) {
    const scene=current(this)
    const role=this.role
    const context=[...workshop.world.paths,...workshop.world.reliableWall]
    const reading=role==="ft"?scene.out.here:scene.out.reciprocal
    const center=role==="ft"?workshop.origins.pittoning:workshop.world.surface
    const active=[...reading.selected,...reading.joins,...reading.seven,...reading.related,...reading.bow]
    const perspective=composePerspective({view:this.reciprocal.view,role,origin:center,registered:active})
    const coordinates=this.particularProjection(scene,ellipseProjection(perspective,context,false))
    const clipped=(layer,paths,project,attributes)=>line(layer,clipPaths(paths,project),project,attributes)
    const group=graphic("g",{id:plotId,"clip-path":"url(#fourteenth-circle)",role:"group",
      "aria-label":"Registered Snail House context and particular ribbon in View "+(role==="ft"?"A":"B")})
    manifest(group,scene,this)
    group.append(graphic("circle",{cx:300,cy:300,r:219,class:"seventeenth-b-field"}))
    function trace(name,paths) {
      clipped(group,paths,coordinates,{class:"seventeenth-e-trace "+name,"data-ribbon-layer":name})
    }
    trace("context",context)
    trace("planes",reading.related)
    trace("seven",reading.seven)
    trace("bow",reading.bow)
    trace("gathered",reading.joins)
    trace("face",reading.selected)
    trace("bearing",[role==="ft"?scene.out.present.bearing:scene.out.present.reciprocal])
    if (scene.state.card>=8) {
      const bellows=[scene.slice.section,[scene.slice.observedFrom,scene.slice.reference],...scene.slice.netting.exactSourceSlices]
      trace("bellows",role==="ft"?bellows:bellows.map(path=>path.map(point=>tableImage(point,scene.out.chart))))
    }
    for (const ribbon of scene.material.ribbons.filter(r=>r.index<=scene.state.gathered)) {
      const path=role==="ft"?ribbon.paths[0]:ribbon.paths[0].map(point=>tableImage(point,scene.out.chart))
      const prior=group.lastElementChild
      clipped(group,[path],coordinates,{class:"seventeenth-e-pick","data-fourteenth-action":"seventeenth-b-ribbon-card",
        "data-value":ribbon.index,"data-focus":"seventeenth-e-card-"+ribbon.index,"data-ribbon-origin":ribbon.id,
        role:"button",tabindex:"0","aria-label":"Regard folded ribbon "+ribbon.index+" at its originating cage"})
      if(group.lastElementChild===prior) continue
      group.lastElementChild.addEventListener("keydown",event=>{
        if (!["Enter"," "].includes(event.key)) return
        event.preventDefault()
        this.use(group.querySelector('[data-ribbon-origin="'+ribbon.id+'"]').dataset)
      })
    }
    if (role==="ft") {
      trace("carried",[[workshop.origins.worldZero,scene.turned.moved.zero,scene.turned.moved.pittoning],
        ...scene.turned.oneOnOne.pan,...scene.turned.rear])
      if (scene.state.card===9) trace("bridge",[...scene.door.paths,scene.door.aperture,...(scene.door.bridge?[scene.door.bridge.path]:[])])
    }
    group.append(graphic("text",{x:300,y:456,class:"seventeenth-b-caption"},
      "RAIL LINE "+scene.card.index+" · "+(role==="ft"?"A":"B")+" · "+titles[this.reciprocal.view]))
    this.particularTraits(group,scene,coordinates,graphic,clipped)
    canvas.querySelector("#"+plotId)?.remove()
    canvas.append(group)
    this.ribbonPlot={canvas,graphic,line,ellipseProjection}
  },

  bindSheetGrip(grip,output) {
    let drag=null
    const changed=event=>{
      if (drag?.id!==event.pointerId || !this.ribbonAtlas) return
      const angle=Math.max(-45,Math.min(45,drag.angle+Math.round((event.clientX-drag.from)/3)))
      if (angle===this.ribbonAtlas.sheet) return
      this.ribbonAtlas=railElection(this.ribbonAtlas,"sheet",angle)
      this.publishRibbonPair()
      const {canvas,...render}=this.ribbonPlot
      this.drawRibbonAtlas(canvas,render)
      const scene=current(this)
      output.textContent=number(angle)+"° · Head "+point(scene.material.current.head)+" · B "+point(scene.out.reciprocal.selected[1][0])
    }
    grip.addEventListener("pointerdown",event=>{
      if (event.button!==0 || drag) return
      drag={id:event.pointerId,from:event.clientX,angle:this.ribbonAtlas.sheet}
      grip.dataset.held="true"
      grip.setPointerCapture(event.pointerId)
    })
    grip.addEventListener("pointermove",changed)
    const finish=event=>{
      if (drag?.id!==event.pointerId) return
      if (event.type==="pointerup") changed(event)
      drag=null
      this.paint()
      this.readback.querySelector("#seventeenth-e-grip")?.focus({preventScroll:true})
    }
    grip.addEventListener("pointerup",finish)
    grip.addEventListener("pointercancel",finish)
  },

  readRibbonAtlas(children,{heading,notice,source,button,element},counterpart) {
    const scene=current(this)
    const {state,card,material,turned,needle}=scene
    const id=key=>"seventeenth-e-"+key
    const group=(label,items)=> {
      const controls=element("nav",{class:"seventeenth-e-controls","aria-label":label})
      controls.append(...items)
      return controls
    }
    const command=(verb,label,key=verb,attrs={})=>{
      const control=button("seventeenth-b-ribbon-"+verb,label,{id:id(key),"data-focus":id(key),...attrs})
      let from=null
      control.addEventListener("touchstart",event=>{
        const touch=event.touches[0]
        from=event.touches.length===1 ? [touch.clientX,touch.clientY] : null
      },{passive:true})
      control.addEventListener("touchend",event=>{
        const touch=event.changedTouches[0]
        if (!from || event.touches.length || Math.hypot(touch.clientX-from[0],touch.clientY-from[1])>10) return
        event.preventDefault()
        this.use(control.dataset)
      },{passive:false})
      return control
    }
    const select=(verb,label,key,value,on)=>command(verb,label,key,{"data-value":value,"aria-pressed":String(on)})
    heading("RAIL LINE ribbon Atlas")
    const atlas=element("section",{id:id("atlas"),"aria-label":"Equal originating Segmentationing cages"})
    const courses=group("Complementary courses",[
      select("course","FOR HERE","course-here","here",state.course==="here"),
      select("course","OVER ACROSS TOWARD LANDINGING","course-across","across",state.course==="across"),
    ])
    const grid=element("div",{id:id("cages"),class:"seventeenth-e-cages"})
    const complement=state.course==="here"?"across":"here"
    const mates=element("div",{id:id("mates"),class:"seventeenth-e-mates","aria-label":
      complement==="here"?"Related FOR HERE cages":"Related OVER ACROSS TOWARD LANDINGING cages"})
    for (const cage of cages) {
      const row=workshop.cards[cage.from]
      const election=select("card",String(row.index),"card-"+row.index,row.index,row.index===card.index)
      election.setAttribute("aria-label",row.index+" · "+row.name)
      election.dataset.origin=cage.id
      election.dataset.boundary=cage.from+" → "+cage.toward
      election.append(cagePlan(material.ribbons[row.index],scene),
        element("span",{},state.course==="here"?row.name:row.reverse.office))
      grid.append(election)
      const mate=select("card",String(row.index),"mate-"+row.index,row.index,row.index===card.index)
      mate.setAttribute("aria-label","Related "+row.index+" · "+(complement==="here"?row.name:row.reverse.office))
      mate.dataset.origin=cage.id
      mate.append(cagePlan(material.ribbons[row.index],scene,complement))
      mates.append(mate)
    }
    atlas.append(courses,grid,element("p",{class:"seventeenth-e-boundary"},"Table at TWO AND A HALF · last boundary TEN"),
      element("p",{class:"seventeenth-e-boundary"},complement==="here"?"Related course FOR HERE":"Related course OVER ACROSS TOWARD LANDINGING"),mates)
    children.push(atlas)
    const elected=element("section",{id:id("sheet"),class:"seventeenth-e-sheet","aria-label":"Particular ribbon"})
    const description=state.face==="front"?card.office:card.reverse.standing
    elected.append(element("h3",{},card.index+" · "+(state.face==="front"?card.name:card.reverse.office)),
      element("p",{},description),
      element("p",{class:"seventeenth-e-dimensions"},
        "RIBBON "+number(material.current.developed)+" × "+number(material.profile.width)+" × "+number(material.profile.thickness)+
          " · Head "+point(material.current.head)+" · Tail "+point(material.current.tail)),
      group("Particular sheet",[
        command("turn",state.face==="front"?"Turn OVER":"Turn to HERE face"),
        command("stand","Regard FROM "+card.index),
        select("layer","Particular sheet","layer-card","card",state.layer==="card"),
        ...(material.adjacent?[select("layer","Preceding gathered edge","layer-gathered","gathered",state.layer==="gathered")]:[]),
      ]))
    const grip=element("div",{id:id("grip"),class:"seventeenth-e-grip",tabindex:"0",
      "aria-label":"Drag the particular sheet to turn it. Use the left and right arrow keys for the same inspection."})
    const output=element("output",{id:id("bearing"),class:"seventeenth-e-dimensions"},
      number(state.sheet)+"° · Head "+point(material.current.head)+" · B "+point(scene.out.reciprocal.selected[1][0]))
    grip.append(element("span",{},"Drag sheet left or right"),output)
    grip.addEventListener("keydown",event=>{
      if (!["ArrowLeft","ArrowRight"].includes(event.key)) return
      event.preventDefault()
      const angle=Math.max(-45,Math.min(45,state.sheet+(event.key==="ArrowLeft"?-3:3)))
      this.useRibbonAtlas({fourteenthAction:"seventeenth-b-ribbon-sheet",value:angle})
      this.paint()
      this.readback.querySelector("#"+id("grip"))?.focus({preventScroll:true})
    })
    this.bindSheetGrip(grip,output)
    elected.append(grip,group("Signed turn comparison",[-15,0,15].map(value=>
      select("sheet",number(value)+"°","sheet-"+value,value,state.sheet===value))))
    children.push(elected)
    notice("Origin "+scene.out.originTuple+" · Purchase "+number(scene.out.purchase.angle)+"° · present Regarding Tuple "+state.perch+".")
    notice("FIELDSIDE FROM Groundward "+point(scene.out.fieldside[0])+" · carried ZERO "+point(turned.moved.zero)+" · World ZERO "+point(turned.worldZero)+".")
    notice("From the present comparative reference "+point(scene.out.present.origin)+" toward the sheet's Head "+point(scene.out.present.head)+".")
    notice(card.standing+".")
    if (state.layer==="gathered" && !material.adjacent) notice("This cage has no adjoining gathered ribbon for Regarding.")
    if (this.ribbonRefusal) notice(this.ribbonRefusal)
    children.push(group("Ordered Gathering",[
      ...Object.entries(foldedModes).map(([key,name])=>select("fold",name,"fold-"+key,key,state.fold===key)),
      command("gather","Gather THROUGH "+card.index),command("unfold","UN-FOLD"),command("refold","RE-FOLD"),
    ]))
    notice(material.prefix.length ? "Gathered in order "+material.prefix.map(ref=>ref.split("/").at(-1)).join(" → ")+
      (state.opened?" · UN-FOLDED for Regarding.":" · RE-FOLDED comparison.") : "Elect a cage to gather its ordered run.")
    children.push(group("Developed probes",Object.entries(scaleNames).map(([key,name])=>
      select("scale",name,"scale-"+key,key,state.scale===key))))
    const inheritedHalves=workshop.scales.halves[state.scale]
    notice("Inherited "+inheritedHalves.length+" signed HALF intervals"+(inheritedHalves.at(-1).corresponding===null?" · final HALF unpaired.":"."))
    const moments=group("Frozen moments",workshop.frozen.map(({id,name})=>select("moment",name,"moment-"+id,id,state.moment===id)))
    children.push(moments,this.readParticularBoundary(scene,element))
    notice("Recorded material revision "+scene.authority.recorded.revision+" · "+(scene.authority.recorded.hasQualifiedB?"qualified View B":"B prepared or prospective")+".")
    notice("SIX remains reliable. SEVEN comparison fraction "+number(scene.comparison.seven)+
      " · native Bow String developed samples "+number(scene.bow.sampleLength)+" · finite installation YELLOW.")
    if (card.index>=8) {
      children.push(group("Bellows Camera and Observationary Netting",workshop.slices.angles.map((angle,i)=>
        select("slice",angle+"° Bellows","slice-"+i,i,state.slice===i))))
      notice("Bellows "+scene.slice.angle+"° · "+scene.slice.authoredPlaneIntersections.length+" finite authored intersections · "+
        (scene.slice.occlusions.length?"center ray occluded.":"center ray clear in this sample.")+
        " Netting interval "+scene.slice.netting.interval.join(" → ")+" · fitted temporal index YELLOW.")
    }
    if (card.index===9) {
      const {door}=scene
      notice(door.sourceFolder.label+" · "+door.source.label+" · retained File File through a PRETEND lateral Door.")
      children.push(group("NINTH lateral resource and Bridge",[...Array.from({length:4},(_,i)=>
        select("door","Bearing "+String(i+1),"door-"+i,i,state.door===i)),command("bridge","Make the comparison Bridge")]))
      notice(door.bridge?"Bridge route "+number(door.bridge.developed)+" extent · "+door.bridge.panContacts.length+" centerline Pan intersections. Passage and receipt HELD.":
        "Elected alignment "+number(door.rotation)+"° · make the Bridge first.")
    }
    if ([0,1,2,3,9].includes(card.index)) {
      children.push(group("Needle succession",[
        select("needle","Continue this Pocketing","needle-retain","refashion",state.needle==="refashion"),
        select("needle","Compare a new Pocketing","needle-new","new-pocketing",state.needle==="new-pocketing"),
      ]))
      notice(needle.stages.length?"YT first · XT TOWARD YT follows · "+point(needle.bearing)+".":"Retained Needle Bearing "+point(needle.inherited)+".")
    }
    const bearing=group("Independent reciprocal Regarding",views.map(view=>button("seventeenth-b-view",titles[view],{
      id:"seventeenth-b-"+view,"data-view":view,"data-focus":"seventeenth-b-"+view,"aria-pressed":String(view===this.reciprocal.view)})))
    bearing.append(element("a",{id:"seventeenth-b-match",href:selectedURL(counterpart,state,this.ribbonPair),
      "data-fourteenth-action":"seventeenth-b-match"},"Regard this sheet in View "+(this.role==="ft"?"B":"A")))
    children.push(bearing)
    source(exact+card.source.revision+"/"+card.source.path,"Exact source for this cage")
    children.push(command("return","Return to the originating Atlas","return",{"data-focus":id("card-0")}),command("leave","Return to the retained passage","leave"))
  },
}
