import {cameraControls, makeRoundabout} from "../../../docs/architecture/inspectioning/one-working-machine/roundabout.mjs"
import {add, lerp, loop, mean, scale, sub, tableImage} from "../../../docs/architecture/inspectioning/one-working-machine/seventeenth-d-material.mjs"
import {rotate} from "../../../docs/architecture/inspectioning/one-working-machine/seventeenth-e-rail.mjs"

const vertical=[0,1,0]
const selectors={
  svg:"#eighteenth-aperture", model:"#eighteenth-model", flat:"#eighteenth-flat-model",
  theatre:"#eighteenth-furnished", local:"#eighteenth-local", notice:"#eighteenth-notice",
}
const lighting=new Set(["point","approach","return"])
const operations={
  puff:["puff","PRETEND PUFFING"],door:["door","Open / close little Door"],
  cabinet:["cabinet","Open / close cabinet"],"regard-ninth":["ninth","Regard FROM NINTH"],
  unfold:["fold","Fold DOWN",{direction:"down"}],
}
const svgNS="http://www.w3.org/2000/svg"
const n=value=>Number(value.toFixed(3))
const signed=vec=>"("+vec.map(n).join(", ")+")"
const recordID=(course,i)=>"eighteenth:configuration/"+course+"/"+i

function svg(name,attrs={},text) {
  const node=document.createElementNS(svgNS,name)
  for(const [key,value] of Object.entries(attrs)) node.setAttribute(key,value)
  if(text) node.textContent=text
  return node
}

function element(name,attrs={},text) {
  const node=document.createElement(name)
  for(const [key,value] of Object.entries(attrs)) node.setAttribute(key,value)
  if(text) node.textContent=text
  return node
}

function command(text,operation,params={},id=null) {
  const node=element("button",{type:"button","data-stage-operation":operation},text)
  Object.assign(node.dataset,params)
  if(id) node.id=id
  return node
}

function geometryMark(project,world) {
  const point=project(world)
  return point && Math.hypot(point[0]-300,point[1]-296)<=248 ? point : null
}

function visiblePaths(paths,project) {
  if(!project.clip) return paths.filter(path=>path.every(p=>project(p)))
  return paths.flatMap(path=>{
    if(path.every(p=>project(p))) return [path]
    return path.slice(1).map((p,i)=>project.clip(path[i],p)).filter(Boolean)
  })
}

function drawPaths(parent,paths,project,attributes={}) {
  for(const path of visiblePaths(paths,project)){
    if(path.length<2) continue
    parent.append(svg("polyline",{points:path.map(project).map(p=>p.map(n).join(",")).join(" "),...attributes}))
  }
}

function buttonAttributes(id,caption) {
  return {tabindex:"0",role:"button","data-eighteenth-pick":id,"aria-label":caption}
}

const chart = (record,point)=>tableImage(point,record.optical.chart)
const around = (p,center,axis,angle)=>add(center,rotate(sub(p,center),axis,angle))
const payload = dataset=>Object.fromEntries(Object.entries(dataset)
  .filter(([key])=>["id","course","direction","ordinal","index","bearing","locus","angle"].includes(key))
  .map(([key,value])=>[key,["ordinal","index","angle"].includes(key)?Number(value):value]))

export const EighteenthTheatre={
  mounted() {
    this.pack=JSON.parse(this.el.dataset.filing)
    this.state=JSON.parse(this.el.dataset.standing)
    this.side=this.el.dataset.role
    this.labels="HOVER"
    this.isolated=false
    this.pointer=null
    this.electedHover=null
    this.svg=this.el.querySelector(selectors.svg)
    this.model=this.el.querySelector(selectors.model)
    this.flat=this.el.querySelector(selectors.flat)
    this.local=this.el.querySelector(selectors.local)
    this.notice=this.el.querySelector(selectors.notice)
    this.readout=this.el.querySelector("#eighteenth-situated")
    this.perch=this.el.querySelector("#eighteenth-perch")
    this.cobSurface=this.el.querySelector("#eighteenth-cob-surface")
    this.apronFolds=this.el.querySelector("#eighteenth-apron-folds")
    this.cobPresentation="globular"
    this.cameraHost=this.el.querySelector("#eighteenth-camera")
    this.fileByID=new Map(this.pack.materials.map(file=>[file.id,file]))
    this.configurations=new Map(this.pack.configuration.map(cell=>[cell.id,cell]))
    this.registeredRooms=new Map(this.pack.theatre.rooms.map(room=>[room.id,room]))
    this.cameraOrigin=this.pack.optical.center
    cameraControls("eighteenth")
    this.cameraHost.querySelector(".muted").classList.add("sr-only")
    this.home=this.cameraHost.querySelector("#eighteenth-home")
    this.home.textContent="Return Regarding"
    this.el.querySelector("#eighteenth-square").append(this.home)
    this.camera=makeRoundabout(this.svg,this.cameraOrigin,()=>this.opticalChange(),"eighteenth",{
      width:600,height:766,starting:{yaw:0,pitch:0,projection:"front"},
      enabled:event=>!event.target.closest?.("[data-eighteenth-pick],[data-eighteenth-hold]"),
    })
    this.cameraStart=this.camera.offset()
    this.cobSurface.addEventListener("click",()=>this.presentCOB("flat"))
    this.el.querySelector("#eighteenth-globular").addEventListener("click",()=>this.presentCOB("globular"))
    this.home.addEventListener("pointerup",event=>{
      if(event.pointerType==="touch") this.returnRegarding()
    })
    for(const [id,label,action] of [
      ["focus","Center Thing",()=>this.camera.focus(this.visiblePoint())],
      ["isolate","Isolate",()=>{this.isolated=!this.isolated;this.paintGeometry()}],
      ["pan-left","Pan left",()=>this.camera.pan(-24,0)],["pan-right","Pan right",()=>this.camera.pan(24,0)],
      ["pan-up","Pan up",()=>this.camera.pan(0,-24)],["pan-down","Pan down",()=>this.camera.pan(0,24)],
    ]){
      const control=element("button",{id:"eighteenth-"+id,type:"button"},label)
      control.addEventListener("click",action)
      this.cameraHost.append(control)
    }
    this.home.addEventListener("click",()=>this.returnRegarding())
    this.handleEvent("eighteenth_readback",state=>this.receive(state))
    this.bindInput()
    this.el.dataset.cobPresentation=this.cobPresentation
    this.paint()
  },

  presentCOB(form,{focus=true}={}) {
    const isFlat=form==="flat"
    this.cobPresentation=form
    this.el.dataset.cobPresentation=form
    this.perch.hidden=!isFlat
    this.cobSurface.hidden=isFlat
    this.cobSurface.setAttribute("aria-expanded",String(isFlat))
    if(isFlat){
      this.flatBearing=this.camera.offset()
      this.readout.open=false
    }
    if(focus){
      const control=isFlat?this.el.querySelector("#eighteenth-globular"):this.cobSurface
      control.focus({preventScroll:true})
    }
    this.paintGeometry()
  },

  opticalChange() {
    if(this.cobPresentation==="flat"&&this.flatBearing){
      const {yaw,pitch,projection}=this.camera.offset()
      const prior=this.flatBearing
      if(yaw!==prior.yaw||pitch!==prior.pitch||projection!==prior.projection){
        this.presentCOB("globular",{focus:false})
        return
      }
    }
    this.paintGeometry()
  },

  returnRegarding() {
    this.isolated=false
    this.camera.restore(this.cameraStart)
  },

  destroyed() {
    this.input?.abort()
    clearTimeout(this.pointer?.timer)
  },

  currentFile() {return this.fileByID.get(this.state.file)},
  currentConfig() {return this.configurations.get(recordID(this.state.course,this.state.configuration))},
  currentThing() {return this.pack.things[this.state.subject]},
  currentRoom() {return this.registeredRooms.get(this.state.subject)},
  transfer(p) {return this.side==="tf"?chart(this.pack,p):p},
  visiblePoint() {
    if(this.state.subject===this.state.file && this.currentFile()){
      const f=this.currentFile()
      return this.side==="tf"?f.receiving.center:f.plane.center
    }
    return this.currentRoom()?.point ?? this.currentThing()?.point ?? this.cameraOrigin
  },

  send(operation,values={}) {
    this.pushEvent("eighteenth",{operation,...values},reply=>{
      if(reply.state){
        const entering=operation==="puff"&&this.state.stage==="centered"
        const returning=operation==="return"&&!this.state.returnTo
        this.receive(reply.state)
        if(operation==="point") this.readout.open=!this.fileByID.has(reply.state.subject)
        if(operation==="hold") this.readout.open=true
        if(operation==="configuration"||returning) this.readout.open=false
        if(entering) this.camera.restore({...this.cameraStart,projection:"volume",pitch:-28,distance:25})
        if(returning) this.camera.restore(this.cameraStart)
      } else if(reply.error) this.notice.textContent=reply.error
    })
  },

  receive(state) {
    if(state.registration!==this.pack.revision||state.clock<this.state.clock) return
    this.state=state
    this.el.dataset.standing=JSON.stringify(state)
    this.paint()
  },

  bindInput() {
    this.input=new AbortController()
    const {signal}=this.input
    const handler=(target,type,fn)=>target.addEventListener(type,fn,{signal})
    handler(this.el,"click",event=>{
      const mode=event.target.closest("[data-label-mode]")?.dataset.labelMode
      if(mode){
        if(!["OFF","HOVER","ALL"].includes(mode)) return
        this.labels=mode
        this.paintGeometry()
        this.el.querySelectorAll("#eighteenth-labels button").forEach(button=>
          button.setAttribute("aria-pressed",String(button.dataset.labelMode===mode)))
        return
      }
      const control=event.target.closest("[data-stage-operation]")
      if(control){
        if(control.id==="eighteenth-pull"&&this.pullMoved){this.pullMoved=false;return}
        this.send(control.dataset.stageOperation,payload(control.dataset))
        return
      }
      const id=event.target.closest("[data-eighteenth-pick]")?.dataset.eighteenthPick
      if(id&&!event.target.closest("[data-eighteenth-hold]")) this.send("point",{id})
    })
    handler(this.svg,"pointerover",event=>{
      const mark=event.target.closest("[data-eighteenth-pick]")
      if(!mark) return
      mark.classList.add("pointing")
      this.svg.dataset.pointing=mark.dataset.eighteenthPick
      this.notice.textContent=mark.getAttribute("aria-label")
    })
    handler(this.svg,"pointerout",event=>{
      const mark=event.target.closest("[data-eighteenth-pick]")
      if(mark && !mark.contains(event.relatedTarget)){
        mark.classList.remove("pointing")
        delete this.svg.dataset.pointing
      }
    })
    handler(this.svg,"keydown",event=>{
      if(!["Enter"," "].includes(event.key)) return
      const hold=event.target.closest("[data-eighteenth-hold]")
      const select=event.target.closest("[data-eighteenth-pick]")
      if(hold||select){
        event.preventDefault()
        if(hold) this.send("hold",{id:hold.dataset.eighteenthHold,locus:hold.dataset.locus})
        else this.send("point",{id:select.dataset.eighteenthPick})
      }
    })
    handler(this.svg,"pointerdown",event=>{
      const hold=event.target.closest("[data-eighteenth-hold]")
      if(!hold||event.button!==0) return
      event.preventDefault()
      this.svg.setPointerCapture(event.pointerId)
      const election={id:hold.dataset.eighteenthHold,locus:hold.dataset.locus}
      this.pointer={id:event.pointerId,point:[event.clientX,event.clientY],timer:setTimeout(()=>this.send("hold",election),500)}
      this.notice.textContent="Hold TWO THROUGHBY SEVEN to recover this Pocketing."
    })
    handler(this.svg,"pointermove",event=>{
      const p=this.pointer
      if(p?.id===event.pointerId&&Math.hypot(event.clientX-p.point[0],event.clientY-p.point[1])>14){
        clearTimeout(p.timer)
        this.pointer=null
      }
    })
    for(const name of ["pointerup","pointercancel","lostpointercapture"]) handler(this.svg,name,event=>{
      if(this.pointer?.id===event.pointerId){clearTimeout(this.pointer.timer);this.pointer=null}
    })

    const pull=this.el.querySelector("#eighteenth-pull")
    let from=null
    handler(pull,"pointerdown",event=>{
      if(event.button!==0) return
      from={id:event.pointerId,y:event.clientY}
      this.pullMoved=false
      pull.setPointerCapture(event.pointerId)
    })
    handler(pull,"pointerup",event=>{
      if(from?.id===event.pointerId&&event.clientY-from.y>=20){
        this.pullMoved=true
        this.send("fold",{direction:"down"})
      }
      from=null
    })
    handler(pull,"pointercancel",()=>{from=null})
  },

  paint() {
    this.paintGeometry()
    this.paintLocal()
    const {configuration,course,stage,apron,subject}=this.state
    this.el.dataset.stage=stage
    this.el.dataset.apron=apron
    this.el.dataset.selected=subject
    this.el.querySelector("#eighteenth-stage-status").textContent={
      centered:"Centered · NINTH PERCH",within:"PRETEND · Standing FROM WITHIN",pocketing:"PRETEND · particular Pocketing"
    }[stage]
    this.el.querySelector("#eighteenth-flat-address").textContent=
      (course==="here"?"HERE":"OVER ACROSS")+" · "+String(configuration).padStart(2,"0")
    this.el.querySelectorAll("[data-stage-operation=configuration]").forEach(control=>
      control.setAttribute("aria-pressed",String(Number(control.dataset.ordinal)===configuration&&control.dataset.course===course)))
    this.el.querySelectorAll(".eighteenth-file-strip button").forEach(button=>
      button.setAttribute("aria-pressed",String(button.dataset.id===this.state.file)))
    this.notice.textContent=this.currentThing()?.name ?? this.fileByID.get(subject)?.title ??
      this.currentRoom()?.title ?? "The elected geometry remains in its registered Standing."
  },

  paintGeometry() {
    const project=this.camera.projection(58)
    const {things,optical,folding,theatre}=this.pack
    const selected=this.state.subject
    const stage=this.el.querySelector("#eighteenth-square")
    stage.dataset.selected=selected
    this.svg.dataset.presentation=this.state.stage
    this.svg.dataset.state=this.state.apron
    this.svg.dataset.selected=selected
    this.svg.dataset.material=this.state.file??""
    this.svg.dataset.origin=optical.center.join(",")
    this.svg.dataset.filing=this.pack.revision
    this.svg.dataset.qualified="false"
    this.svg.dataset.regarding=JSON.stringify(this.camera.offset())
    this.home.hidden=!this.isolated&&this.svg.dataset.regarding===JSON.stringify(this.cameraStart)
    this.svg.dataset.clasp=optical.clasp.identity
    this.svg.dataset.isolated=String(this.isolated)
    this.el.querySelector("#eighteenth-isolate").textContent=this.isolated?"Restore surroundings":"Isolate"
    const focused=this.model.contains(document.activeElement)?document.activeElement:null
    const focusedThing=focused?.dataset.eighteenthPick
    const focusedHold=focused?.id==="eighteenth-recover-locus"
    this.model.replaceChildren()
    const item=(role,paths,attributes={})=>drawPaths(this.model,paths,project,{class:role,...attributes})
    const pull=this.el.querySelector("#eighteenth-pull")
    const file=this.currentFile()
    const config=this.currentConfig()
    const flat=this.cobPresentation==="flat"
    const holdAt=file&&geometryMark(project,this.transfer(file.recovery.locus))
    const hingeMarks=[.11,.89].map(u=>geometryMark(project,lerp(folding.hinge,folding.toward,u))).filter(Boolean)
    const at=hingeMarks.reduce((best,p)=>!best||(holdAt&&Math.abs(p[0]-holdAt[0])>Math.abs(best[0]-holdAt[0]))?p:best,null)
    pull.style.left=(at?Math.max(21,Math.min(79,at[0]/6)):25)+"%"
    pull.style.top=(at?Math.max(18,Math.min(87,at[1]/6+5)):70)+"%"
    this.apronFolds.style.left=pull.style.left
    this.apronFolds.style.top=pull.style.top
    this.apronFolds.hidden=this.state.apron==="folded"&&this.state.stage==="centered"
    pull.setAttribute("aria-expanded",String(this.state.apron==="down"))
    pull.setAttribute("aria-controls","eighteenth-model")
    const cob=geometryMark(project,optical.currentCob)
    if(!flat){
      const point=cob??geometryMark(project,this.visiblePoint())
      this.cobSurface.hidden=!point
      if(point){
        this.cobSurface.style.left=Math.max(32,Math.min(82,point[0]/6-2.6))+"%"
        this.cobSurface.style.top=Math.max(13,Math.min(82,point[1]/6))+"%"
      }
    }
    const board=this.el.querySelector("#eighteenth-board")
    board.hidden=this.state.stage!=="centered"||!cob
    if(cob){
      board.style.left=Math.max(15,Math.min(62,cob[0]/6+2.6))+"%"
      board.style.top=Math.max(13,Math.min(83,cob[1]/6))+"%"
    }
    const reticle=[[300,43],[300,549]]
    if(this.camera.offset().projection==="front"&&this.camera.offset().x===0&&this.camera.offset().y===0&&this.camera.offset().center===null){
      this.model.append(svg("polyline",{points:reticle.map(p=>p.join(",")).join(" "),class:"eighteenth-axis","data-centered-axis":"XT TOWARD YT"}))
    }

    if(this.state.stage!=="centered"&&!this.isolated){
      item("eighteenth-floor",[theatre.floor],{"data-floor-vertices":"8","data-floor-scale":"1"})
      for(const room of theatre.rooms){
        this.drawThing({...room,name:room.title,tone:"room",paths:[room.path]},project)
      }
    }

    for(const t of Object.values(things)){
      if(!t.visible&&t.id!==selected&&!(t.id==="understage"&&this.state.apron==="down")) continue
      if(this.isolated&&t.id!==selected&&t.id!=="ninth") continue
      if(t.id==="understage"&&this.state.apron!=="down"&&selected!==t.id) continue
      let paths=t.paths
      let point=t.point
      if(t.id==="apron"){
        const corners=this.state.apron==="down"?folding.down:this.state.apron==="up"?
          folding.folded.map(p=>around(p,folding.hinge,folding.axis,folding.degrees)):folding.folded
        paths=[loop(corners),[folding.hinge,folding.toward]]
        point=mean(corners)
      }
      if(t.id==="lower-door"&&this.state.door){
        const pivot=t.paths[0][0]
        paths=t.paths.map(path=>path.map(p=>around(p,pivot,vertical,56)))
        point=mean(paths[0].slice(0,-1))
      }
      this.drawThing({...t,paths,point},project)
    }
    if(!this.isolated){
      const seam=things.seam.point
      const out=add(seam,optical.signedSeam)
      item("eighteenth-up-bearing",[[seam,out],[seam,add(seam,[0,1,0]),out]],{"data-signed-up-bearing":optical.bearing45})
    }
    if(this.state.apron==="down"){
      const start=things.apron.point
      const end=things.understage.point
      item("eighteenth-continuing",[loop([optical.center,start,end,optical.center])],{"data-stage-room":"UNDERSTAGE"})
    }
    this.drawPerch(project,file,config)
    if(file){
      const lifted=file.here.map(path=>path.map(p=>this.transfer(around(p,file.plane.center,file.plane.u,this.state.sheet))))
      const rings=this.side==="tf"?file.projection.ringsOver:file.projection.rings
      const rails=[0,1,2,3].map(i=>rings.map(r=>r[i]))
      const together=svg("g",{"data-file":file.id,"data-groundward":file.filing.path,"data-ancestry":file.bridge.ordered.join(" → "),
        ...buttonAttributes(file.id,file.title),class:"eighteenth-material selected"})
      drawPaths(together,[...rings.map(loop),...rails],project,{class:"eighteenth-wedging"})
      drawPaths(together,lifted,project,{class:"eighteenth-file-form","data-sheet-angle":this.state.sheet})
      const groundMark=geometryMark(project,this.transfer(file.source.center))
      if(groundMark) together.append(svg("circle",{cx:groundMark[0],cy:groundMark[1],r:5,class:"eighteenth-file-mark"}))
      for(const letter of file.cage.letters){
        const onRail=geometryMark(project,this.transfer(letter.point))
        if(onRail) together.append(svg("circle",{cx:onRail[0],cy:onRail[1],r:1.8,class:"eighteenth-rail-letter",
          "data-letter":letter.index,"aria-label":letter.letter}))
      }
      const cage=geometryMark(project,this.transfer(file.plane.center))
      if(cage) together.append(svg("text",{x:cage[0]+10,y:cage[1]-10,class:"eighteenth-file-name"},file.title))
      this.model.append(together)
      const line=file.bridge.centreline.map(p=>this.transfer(p))
      item("eighteenth-through",[line],{"data-bridge":"here-square → rail → cage","data-material-path":file.id})
      const points=[1,3].map(index=>lerp(line[index],line[index+1],.47))
      for(const [i,point] of points.entries()){
        const at=geometryMark(project,point)
        if(at) this.model.append(svg("circle",{cx:at[0],cy:at[1],r:5,class:this.state.lanterns[i]?"eighteenth-lantern on":"eighteenth-lantern",
          "data-lantern":i,"data-lantern-on":String(this.state.lanterns[i])}))
      }
      if(this.state.lanterns.some(Boolean)){
        const lit=this.state.lanterns.flatMap((on,i)=>on?[[line[i*2],points[i],line[i*2+2]]]:[])
        item("eighteenth-lit",lit)
      }
      if(this.state.cabinet){
        const axis=[things["main-projection"].point,file.receiving.center]
        item("eighteenth-projection",[axis,loop(file.receiving.corners)],{"data-cabinet":file.id})
      }
      this.drawHold(file,project)
      if(this.state.recovered?.source===file.id){
        item("eighteenth-return-path",[file.recovery.returnPath.map(p=>this.transfer(p))],{"data-recovered-cob":file.id})
        const end=geometryMark(project,this.transfer(file.recovery.returnPath.at(-1)))
        if(end) this.model.append(svg("circle",{cx:end[0],cy:end[1],r:11,class:"eighteenth-cob-near","data-cob-retained":file.id}))
      }
    } else if(config){
      const paths=this.state.course==="across"?config.across:config.paths
      item("eighteenth-file-form",paths,{"data-configuration":config.id,"data-groundward":config.filing.path})
    }
    this.paintFlat(project,file,config)
    this.placeReading(project,holdAt)
    if(focusedHold) this.model.querySelector("#eighteenth-recover-locus")?.focus({preventScroll:true})
    if(focusedThing) this.model.querySelector('[data-eighteenth-pick="'+CSS.escape(focusedThing)+'"]')?.focus({preventScroll:true})
  },

  drawPerch(project,file,config) {
    if(this.isolated) return
    const inheritance=this.pack.perch
    const flat=this.cobPresentation==="flat"
    const surface=this.pack.things[inheritance.surface].point
    const projectionCross=this.pack.things.cross.point
    const direction=this.state.course==="across"||this.side==="tf"
    const sheetTarget=file?(direction?file.receiving.center:file.plane.center):
      this.currentThing()?.point??projectionCross
    const field=svg("g",{class:"eighteenth-perch-wedging","data-perch-cob":inheritance.cob,"data-perch-ground":inheritance.ground,
      "data-perch-order":inheritance.sequence.join(" → "),"data-perch-form":this.cobPresentation,
      "data-perch-target":JSON.stringify(sheetTarget),"data-perch-ray":JSON.stringify(sub(sheetTarget,surface)),
      "data-perch-mount":"YELLOW"})
    const sections=inheritance.sections.map(loop)
    const ribs=inheritance.sections[0].map((_,i)=>inheritance.sections.map(section=>section[i]))
    drawPaths(field,sections,project,{class:"eighteenth-perch-ring","data-perch-section":"signed"})
    drawPaths(field,ribs,project,{class:"eighteenth-perch-edge","data-perch-edge":"finite"})
    drawPaths(field,[inheritance.stations],project,{class:"eighteenth-perch-course-line","data-perch-zero":"true"})
    const anchor=geometryMark(project,surface)
    const target=geometryMark(project,sheetTarget)
    if(anchor&&target&&(anchor[0]!==target[0]||anchor[1]!==target[1])){
      drawPaths(field,[[surface,sheetTarget]],project,{class:"eighteenth-perch-project","data-perch-projection":"elected"})
    }
    if(flat){
      drawPaths(field,[loop(inheritance.flat)],project,{class:"eighteenth-perch-face","data-perch-flat-plane":"exact FOUR"})
      const x=anchor?.[0]??300
      const goal=target?.[0]??x
      const center=Math.max(258,Math.min(342,x*.83+goal*.17))
      const projected=inheritance.flat.map(project).filter(Boolean)
      const span=projected.length?Math.max(...projected.map(p=>p[0]))-Math.min(...projected.map(p=>p[0])):232
      const width=Math.max(74,Math.min(90,span*.226+27))
      this.perch.style.setProperty("--perch-center",Math.max(width/2+1,Math.min(99-width/2,center/6))+"%")
      this.perch.style.setProperty("--perch-width",width+"%")
      this.perch.dataset.purchase=JSON.stringify(surface)
      this.perch.dataset.source=file?.id??config.id
      this.perch.dataset.cob=inheritance.cob
      this.perch.dataset.zero=inheritance.ground
      const bounds=this.perch.getBoundingClientRect()
      const square=this.svg.getBoundingClientRect()
      const localSheetY=(bounds.top-square.top)*600/square.height
      const localCenter=((bounds.left+bounds.width/2)-square.left)*600/square.width
      const link=[
        [anchor??[x,383],[localCenter-45,localSheetY]],
        [anchor??[x,383],[localCenter+45,localSheetY]],
      ]
      field.append(...link.map(ends=>svg("polyline",{points:ends.map(p=>p.map(n).join(",")).join(" "),
        class:"eighteenth-perch-project","data-perch-situated":"cob → cross → sheet"})))
      const title=file?.title??this.currentThing()?.name??config.title
      this.el.querySelector("#eighteenth-perch-course").textContent=
        "FROM ZERO · THROUGHBY WEDGING · TOWARD "+title+(file?" "+signed(file.address):"")
    }
    this.model.append(field)
  },

  drawThing(thing,project) {
    const active=this.state.subject===thing.id
    const group=svg("g",{class:"eighteenth-thing "+thing.tone+(active?" selected":""),
      ...buttonAttributes(thing.id,thing.name),"data-thing":thing.id,
      "aria-pressed":String(active),"data-registered":JSON.stringify(thing.point),"data-labels":this.labels,
      "data-origin":thing.filing.path})
    drawPaths(group,thing.paths,project,{class:"eighteenth-outline"})
    if(thing.id==="seam"||thing.id==="bar"){
      group.dataset.world=JSON.stringify(thing.paths[0])
      group.dataset.seamOffice=thing.id==="seam"?"FOUR":"native 2.4"
    }
    const mark=thing.id==="seam"?lerp(...thing.paths[0],.08):thing.id==="bar"?lerp(...thing.paths[0],.74):thing.point
    const at=geometryMark(project,mark)
    if(at){
      const [x,y]=at
      const side=x>370?-1:1
      const dy=thing.id==="bar"?-15:thing.id==="seam"?21:-10
      group.append(svg("circle",{cx:x,cy:y,r:active?5:3.5,class:"eighteenth-mark"}))
      group.append(svg("text",{x:x+side*10,y:y+dy,"text-anchor":side===1?"start":"end",class:"eighteenth-label"},thing.id==="understage"?"UNDERSTAGE ROOM":thing.name))
    }
    this.model.append(group)
  },

  drawHold(file,project) {
    const world=this.transfer(file.recovery.locus)
    const at=geometryMark(project,world)
    if(!at) return
    const locus=file.id+"/two-through-seven"
    const hold=svg("g",{id:"eighteenth-recover-locus",tabindex:"0",role:"button",
      "aria-label":"Hold TWO THROUGHBY SEVEN to recover "+file.title,
      "data-eighteenth-hold":file.id,"data-locus":locus,class:"eighteenth-hold",
      "data-locality":JSON.stringify(world)})
    hold.append(svg("circle",{cx:at[0],cy:at[1],r:14}),svg("text",{x:at[0],y:at[1]+4}, "7"))
    this.model.append(hold)
  },

  paintFlat(project,file,config) {
    this.flat.replaceChildren()
    const camera=this.camera.offset()
    const host=this.el.querySelector("#eighteenth-flat-sheet")
    const basis=this.side==="tf"||this.state.course==="across"?"over-across":"here"
    host.dataset.basis=basis
    host.dataset.filing=this.pack.revision
    host.dataset.election=file?.id??config.id
    host.dataset.regarding=[camera.yaw,camera.pitch,camera.distance,camera.zoom].join(",")
    let slab,paths
    if(file){
      slab=basis==="here"?file.source.corners:file.receiving.corners
      paths=basis==="here"?file.ground:file.across
      if(this.state.reading==="transverse"){
        const center=mean(slab)
        const axis=basis==="here"?file.source.u:file.receiving.u
        paths=paths.map(path=>path.map(p=>add(p,scale(axis,file.direction.displayReflection[0]===1?0:
          -2*sub(p,center).reduce((sum,v,i)=>sum+v*axis[i],0)))))
      }
    } else {
      slab=basis==="here"?this.pack.optical.perch.corners:this.pack.optical.perch.corners.map(p=>chart(this.pack,p))
      paths=basis==="here"?config.paths:config.across
    }
    const frame=slab.map(project).filter(Boolean)
    const all=[...frame,...paths.flat().map(project).filter(Boolean)]
    const center=all.length?mean(all):[300,296]
    const span=Math.max(1,...all.map(p=>Math.hypot(p[0]-center[0],p[1]-center[1])))
    const window=p=>{
      const viewed=project(p)
      if(!viewed) return null
      return [170+(viewed[0]-center[0])*59/span,67+(viewed[1]-center[1])*59/span]
    }
    drawPaths(this.flat,[loop(slab)],window,{class:"eighteenth-flat-frame"})
    drawPaths(this.flat,paths,window,{class:"eighteenth-flat-material"})
    this.flat.append(svg("text",{x:14,y:21,class:"eighteenth-flat-type"},basis==="here"?"FROM HERE":"TOWARD LANDINGING"))
    this.flat.append(svg("text",{x:14,y:114,class:"eighteenth-flat-type"},
      file ? file.orientation.toUpperCase()+" · "+(this.state.reading==="transverse"?"transverse reading":"registered reading") : "XT TOWARD YT"))
    this.el.querySelector("#eighteenth-flat-bearing").textContent=
      (camera.projection==="volume"?"ROUNDABOUT "+n(camera.yaw)+"° · elevation "+n(camera.pitch)+"°":"Centered / "+camera.projection)+
      " · "+(file ? "HERE HERE "+signed(file.address) : "boundary "+config.boundary.join(" → "))
  },

  placeReading(project,holdAt) {
    const subject=this.state.subject
    const world=this.visiblePoint()
    const reading=this.readout
    const point=geometryMark(project,world)
    const [x,y]=point??[300,510]
    const nearbyHold=holdAt&&Math.abs(holdAt[1]-y)<90
    const left=nearbyHold?holdAt[0]>x:x>=314
    const dockX=Math.max(82,Math.min(518,x+(left?-17:17)))
    const square=this.svg.getBoundingClientRect()
    const sheetTop=(this.perch.getBoundingClientRect().top-square.top)*600/square.height
    const yLimit=this.cobPresentation==="flat"?Math.min(564,sheetTop-41):564
    const dockY=Math.max(34,Math.min(yLimit,y+14))
    reading.style.setProperty("--reading-x",dockX/6+"%")
    reading.style.setProperty("--reading-y",dockY/6+"%")
    reading.dataset.readingSide=left?"left":"right"
    reading.dataset.readingUp=String(this.cobPresentation==="flat"||dockY>216)
    reading.dataset.origin=subject
    reading.dataset.locality=JSON.stringify(world)
    if(point){
      this.model.append(svg("polyline",{
        points:[point,[dockX,dockY]].map(p=>p.map(n).join(",")).join(" "),
        class:"eighteenth-tether","data-reading-origin":subject
      }))
    }
  },

  paintLocal() {
    const f=this.fileByID.get(this.state.subject)
    const elected=this.currentFile()
    const t=this.currentThing()
    const r=this.currentRoom()
    const cell=this.currentConfig()
    const title=t?.name??f?.title??r?.title??cell.title
    const summary=this.el.querySelector("#eighteenth-local-title")
    summary.textContent=title
    summary.setAttribute("aria-label","OUT-Reading-Menting at "+title)
    this.local.replaceChildren()
    const intro=element("p",{},t?.office??f?.inscription??(r?"Registered ROOMING and its WEDGING.":cell.office))
    const facts=element("dl",{class:"eighteenth-facts"})
    const fields=[
      ["Standing",t?.standing??f?.standing??"Exact read-only registered locality"],
      ["Locality",signed(t?.point??f?.anchor??r?.point??this.pack.optical.center)],
      ["Bearing",signed(t?.bearing??f?.direction.from??[0,1,1])],
      ["Source",t?.filing.path??f?.filing.path??r?.filing.path??cell.source.path],
      ["Revision",(t?.filing.revision??f?.filing.revision??r?.filing.revision??cell.source.revision)],
    ]
    if(f) fields.push(["HERE HERE",signed(f.address)],["Groundward Square",f.source.corners.map(signed).join(" · ")],
      ["Projectioning",signed(f.plane.normal)+" → "+signed(f.receiving.normal)],
      ["Reading variance",f.orientation.toUpperCase()+" · signed display axis "+signed(f.direction.displayReflection)],
      ["XT TO XT",f.cage.letters.length+" registered letters · "+f.cage.letters.map(l=>l.letter).join("")])
    if(t?.id==="seam"||t?.id==="bar") fields.push(["SEAM Bearing","UP ONE THROUGHBY OUT BY ONE · 45°"],["Native bar → FOUR",this.pack.optical.barLength+" → "+this.pack.optical.seamLength],["Fold datum offset",signed(this.pack.optical.compareFold)])
    if(t?.id==="pp-computer") fields.push(["Fixed Table Camera",signed(this.pack.optical.tableCamera)])
    if(t?.id==="understage") fields.push(["Standing","PRETENDING FOR PRETENDING · STAGING FOR STANDING"]);
    if(t?.id==="cob") fields.push(["COB CLASP","FT ↔ TF · shared signed reference "+signed(this.pack.optical.clasp.anchor)])
    for(const [term,value] of fields) facts.append(element("dt",{},term),element("dd",{},value))
    const controls=element("div",{class:"eighteenth-local-actions"})
    for(const affordment of t?.affordments??[]){
      if(lighting.has(affordment)||!operations[affordment]) continue
      const [operation,label,data]=operations[affordment]
      if(operation==="puff"&&this.state.stage!=="centered") continue
      controls.append(command(label,operation,data))
    }
    if(r&&this.state.stage==="within") controls.append(command("PRETEND POOFING", "poof"))
    if(f) controls.append(command("Readable transverse","reading",{bearing:"transverse"}),command("Registered Bearing","reading",{bearing:"registered"}),
      command("Tilt sheet toward HERE","sheet",{angle:-15}),command("Return sheet","sheet",{angle:0}),command("Tilt sheet OVER ACROSS","sheet",{angle:15}))
    const relations=element("div",{class:"eighteenth-relations","aria-label":"Adjoining registered Things"})
    for(const id of t?.related??f?.related??[]) {
      const target=this.pack.things[id]
      if(target) relations.append(command(target.name,"point",{id}))
    }
    this.local.append(intro,facts,controls,relations)

    const next=this.el.querySelector(selectors.theatre)
    next.hidden=false
    next.replaceChildren()
    if(elected){
      const lamps=element("div",{class:"eighteenth-lamps","aria-label":"TWO independent Lanterning Bugs"})
      this.state.lanterns.forEach((on,index)=>{
        const lamp=command("Lantern "+(index+1), "lantern",{index}, "eighteenth-lamp-"+(index+1))
        lamp.setAttribute("aria-pressed",String(on))
        lamps.append(lamp)
      })
      next.append(lamps)
    }
    if(this.state.door){
      const office=element("div",{id:"eighteenth-grounding-open",class:"eighteenth-open-office"})
      office.append(element("h3",{},"GROUNDING EN-STANDING-MENTING"),
        element("p",{},"Gallery Floor → Gallery Door → Folder File FROM HERE → File File TOWARD the elected Square."))
      for(const material of this.pack.materials) office.append(command(material.title,"point",{id:material.id}))
      next.append(office)
    }
    if(this.state.cabinet){
      const office=element("div",{id:"eighteenth-cabinet-open",class:"eighteenth-open-office"})
      office.append(element("h3",{},"PRETEND PRETEND TERRESTRIAL COMPUTER"),
        element("p",{},elected?
          "Same source "+elected.title+" · originating Plane "+signed(elected.plane.normal)+" · reciprocal "+signed(elected.receiving.normal)+".":
          "Elect a Groundward File to Regard its signed reciprocal WEDGING."))
      next.append(office)
    }
    if(this.state.recovered){
      const read=this.state.recovered
      const recovery=element("div",{id:"eighteenth-recovered",class:"eighteenth-open-office","data-term":read.term,"data-source":read.source,
        "data-ancestry":read.lastRezippering})
      recovery.append(element("h3",{},"Retained Pocketing"),
        element("p",{},this.fileByID.get(read.source).title+" · HERE HERE "+signed(read.hereHere)),
        element("p",{},"PRETEND recovery · exact originating TERM and last RE-ZIPPERING correspondence retained."),
        command("Return through the same Bearing","return"))
      next.append(recovery)
    }
    next.hidden=next.childElementCount===0
  },
}
