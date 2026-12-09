import {drawOriginatingCharts} from "./originating-theatre"

export const CivicGesture={
  mounted(){
    this.input=new AbortController()
    this.key="psm:civic-regarding:"+this.el.dataset.custody
    try{
      const saved=JSON.parse(localStorage.getItem(this.key))
      if(saved&&this.el.dataset.holding) this.pushEvent("civic-restore",saved)
    }catch{}
    this.handleEvent("shellhouse:groundward",()=>{
      const landing=this.el.closest("#civic-instrument")?.querySelector("#groundward-return")
      landing?.focus()
    })
    const options={signal:this.input.signal}
    this.el.closest("#civic-instrument").addEventListener("toggle",event=>{
      if(event.target.matches("[data-originating-charts][open]")) drawOriginatingCharts(event.target)
    },{...options,capture:true})
    this.el.addEventListener("pointerdown",event=>{
      if(this.el.dataset.inauguralPhase&&!event.target.closest("#shellhouse-here-tab")){
        this.beginInaugural(event)
        return
      }
      if(this.el.dataset.originatingCourse&&event.isPrimary&&event.button===0&&!this.start){
        const stage=event.target.closest("#constitutional-cross")&&this.el.dataset.originatingStageToken
        const room=event.target.closest("[data-originating-rooming-close]")&&this.el.dataset.originatingRooming
        const held=event.target.closest("#responsive-cob,#autonomous-central-cob,#groundward-landinging")
        if(stage||room||held){
          const inverse=this.el.querySelector("#civic-glass").getScreenCTM().inverse()
          const from=this.aperturePoint(event,inverse)
          this.start={id:event.pointerId,originating:true,stage,room,from,inverse,
            started:performance.now(),travel:0,held:!!held,staging:this.el.dataset.originatingStage}
          this.el.setPointerCapture(event.pointerId)
          return
        }
      }
      const pinning=event.target.closest("[data-upstanding-grip]")
      if(event.isPrimary&&event.button===0&&pinning&&!this.start){
        this.start={id:event.pointerId,pinning:pinning.dataset.upstandingGrip,x:event.clientX}
        this.el.setPointerCapture(event.pointerId)
        return
      }
      const bar=event.target.closest("[data-transverse-control]")
      if(event.isPrimary&&event.button===0&&bar&&!this.start){
        const glass=this.el.querySelector("#civic-glass")
        const inverse=glass.getScreenCTM().inverse()
        const [from,toward]=JSON.parse(bar.dataset.seam)
        const [here,inside]=JSON.parse(bar.dataset.here)
        const dx=toward[0]-from[0], dy=toward[1]-from[1]
        const span=Math.hypot(dx,dy)
        if(!span) return
        const across=[dx/span,dy/span]
        const normal=[-across[1],across[0]]
        const inward=Math.sign((inside[0]-here[0])*normal[0]+(inside[1]-here[1])*normal[1])
        const start=new DOMPoint(event.clientX,event.clientY).matrixTransform(inverse)
        this.start={id:event.pointerId,bar:{inverse,start,across,normal,inward,span,
          station:Number(bar.dataset.station),limit:Number(bar.dataset.limit)}}
        this.el.setPointerCapture(event.pointerId)
        return
      }
      const crossGrip=event.target.closest("#prospective-cross-grip")
      if(event.button===0&&crossGrip&&!this.start) {
        this.start={id:event.pointerId,x:event.clientX,y:event.clientY,crossGrip:{...crossGrip.dataset},travel:0}
        this.el.setPointerCapture(event.pointerId)
        return
      }
      if(event.button!==0||event.target.closest("button, a, input, textarea, select, summary, label, [data-diorama-controls], [data-constitutional-control]")||this.start) return
      const grandOpening=this.el.dataset.grandOpening && event.target.closest("#civic-rest-cob")
      const card=event.target.closest("[data-card-thing]")?.dataset.cardThing
      const leaf=event.target.closest("[data-responsive-door]")
      const doorElection=event.target.closest("[data-responsive-elect]")?.dataset.responsiveElect
      const handle=event.target.closest("[data-cross-handle]")
      const cob=event.target.closest("#responsive-cob")
      const tab=event.target.closest("#shellhouse-here-tab")
      const glass=this.el.dataset.shellhouseGrab&&this.el.dataset.responsive&&!leaf&&!card&&!handle&&!cob&&!tab
      const cardRegarding=this.el.dataset.cardActive&&!leaf&&!handle&&!cob
      const bounds=this.el.querySelector("#civic-glass").getBoundingClientRect()
      this.start={id:event.pointerId,x:event.clientX,y:event.clientY,
        reserved:!this.el.dataset.diorama&&event.clientX-bounds.left<bounds.width*.22&&event.clientY-bounds.top<bounds.height*.22,
        travel:0, grandOpening, card, cardRegarding, leaf:leaf?.dataset, doorElection, handle:!!handle, cob:!!cob, tab, glass, sentX:event.clientX, sentY:event.clientY}
      this.el.setPointerCapture(event.pointerId)
      if(card) this.pushEvent("card-purchase",{thing:card})
    },options)
    this.el.addEventListener("pointermove",event=>{
      const start=this.start
      if(start?.originating&&start.id===event.pointerId){
        const point=this.aperturePoint(event,start.inverse)
        start.travel=Math.max(start.travel,Math.hypot(point[0]-start.from[0],point[1]-start.from[1]))
        return
      }
      if(start?.inaugural&&start.id===event.pointerId){
        this.moveInaugural(event,start)
        return
      }
      if(this.el.dataset.grandOpening&&!start&&event.pointerType==="mouse"){
        const glass=this.el.querySelector("#civic-glass").getBoundingClientRect()
        const span=Math.max(0,Math.min(1,(event.clientX-glass.left)/glass.width))
        this.el.style.setProperty("--cage-regarding",`${Math.round(span*100)}%`)
      }
      if(start?.id===event.pointerId&&start.pinning) return
      if(start?.id===event.pointerId&&start.bar){
        this.scanBar(event,start.bar)
      } else if(start?.id===event.pointerId) {
        start.travel=Math.max(start.travel,Math.hypot(event.clientX-start.x,event.clientY-start.y))
        if(this.el.dataset.responsive&&start.travel>10&&!start.reserved&&!start.card&&!start.cardRegarding&&!start.tab&&!start.crossGrip) this.respond(event,start)
      } else if(this.el.dataset.responsive&&event.pointerType==="mouse"&&!this.start&&!event.target.closest("#responsive-cob,[data-cross-handle]")) {
        this.point(event)
      }
    },options)
    window.addEventListener("deviceorientation",event=>{
      if(this.el.dataset.grandOpening&&Number.isFinite(event.gamma)){
        const span=Math.max(0,Math.min(1,(event.gamma+45)/90))
        this.el.style.setProperty("--cage-regarding",`${Math.round(span*100)}%`)
      }
    },options)
    this.el.addEventListener("pointerup",event=>{
      const start=this.start
      if(start?.id!==event.pointerId) return
      this.start=null
      if(start.originating){
        const toward=this.aperturePoint(event,start.inverse)
        const travel=Math.max(start.travel,Math.hypot(toward[0]-start.from[0],toward[1]-start.from[1]))
        if(start.room&&toward[1]-start.from[1]>=32){
          this.pushEvent("originating-rooming-close",{token:start.room,from:start.from,toward})
        }else if(start.stage&&toward[1]-start.from[1]>=32){
          this.pushEvent("originating-stage-sweep",{token:start.stage,staging:start.staging,from:start.from,toward})
        }else if(travel<8&&performance.now()-start.started>=650){
          this.pushEvent("originating-hold",{})
        }else if(!start.stage&&travel<10&&start.held){
          this.attendCob()
        }
        return
      }
      if(start.pinning){
        const delta=Math.max(-90,Math.min(90,180*(event.clientX-start.x)/this.el.clientWidth))
        this.pushEvent("upstanding",{action:"grip",token:start.pinning,delta})
        return
      }
      if(start.inaugural){
        this.finishInaugural(event,start)
        return
      }
      if(start.bar){
        this.scanBar(event,start.bar)
        return
      }
      const down=event.clientY-start.y
      const across=event.clientX-start.x
      const travel=Math.max(start.travel,Math.hypot(down,across))
      if(start.crossGrip) {
        const [u,v]=JSON.parse(start.crossGrip.address)
        const width=this.el.querySelector("#civic-glass").getBoundingClientRect().width
        const along=Math.abs(across)>width/7 ? Math.sign(across) : 0
        const address=along ? [u,v] : [u+across/width,v-down/width]
        this.cross(start.crossGrip,{along,address})
      }
      else if(start.grandOpening&&travel<10) this.pushEvent("ordinary-aboard",{})
      else if(start.tab) {
        if(down>=18) this.pushEvent("shellhouse-opening",{})
      } else if(start.card) {
        const rotation={waist:90,cross:45}[start.card]
        if(rotation&&travel<10) return
        if(start.card==="apron"&&Math.abs(across)>=18) {
          const index=Math.max(0,Math.min(3,Math.round(Math.abs(across)/28)))
          this.pushEvent("card-motor",{operation:"slice",index})
        } else {
          this.pushEvent("card-motor",{operation:start.card,...(rotation?{delta:across>=0?rotation:-rotation}:{})})
        }
      } else if(start.reserved&&down>30&&Math.abs(across)<down) this.pushEvent("civic-card",{})
      else if(start.cardRegarding&&travel>=10){
        const delta=Math.round(Math.max(-90,Math.min(90,180*across/this.el.clientWidth)))
        if(delta) this.pushEvent("card-motor",{operation:"regard",delta})
      }
      else if(this.el.dataset.responsive){
        if(travel<10&&start.doorElection) this.move("elect",{id:start.doorElection})
        else if(travel<10&&start.leaf) this.move(start.leaf.operation,{id:start.leaf.responsiveDoor})
        else if(travel<10&&start.cob){
          if(this.el.dataset.diorama) this.attendCob()
          else this.move("consoles")
        }
        else if(travel<10) this.point(event)
        else this.respond(event,start,true)
      } else if(travel<10||this.el.dataset.diorama) this.pushEvent("civic-puff",{action:travel<10?"touch":"sweep"})
    },options)
    this.el.addEventListener("wheel",event=>{
      if(!event.target.closest("[data-monitor-scroll]")||!event.deltaY) return
      event.preventDefault()
      this.move("monitor-scroll",{direction:Math.sign(event.deltaY)})
    },{...options,passive:false})
    this.el.addEventListener("keydown",event=>{
      if(this.el.dataset.inauguralPhase&&!event.target.closest("#shellhouse-here-tab")){
        this.keyInaugural(event)
        return
      }
      const bar=event.target.closest("[data-transverse-control]")
      if(bar&&["ArrowLeft","ArrowRight","ArrowDown","ArrowUp","Home","End"].includes(event.key)){
        event.preventDefault()
        event.stopPropagation()
        const limit=Number(bar.dataset.limit)
        const current=Number(bar.dataset.station)
        const delta={ArrowLeft:-1,ArrowRight:1,ArrowDown:-1,ArrowUp:1}[event.key]
        const station=event.key==="Home" ? 0 : event.key==="End" ? limit : current+delta
        this.move("bar-regarding",{station:String(Math.max(-limit,Math.min(limit,station)))})
        return
      }
      const pinning=event.target.closest("[data-upstanding-grip]")
      if(pinning&&["Enter"," "].includes(event.key)){
        event.preventDefault()
        this.pushEvent("upstanding",{action:"grip",token:pinning.dataset.upstandingGrip})
        return
      }
      const grip=event.target.closest("#prospective-cross-grip")
      if(grip&&["Enter"," ","ArrowLeft","ArrowRight","ArrowDown","ArrowUp"].includes(event.key)){
        event.preventDefault()
        event.stopPropagation()
        const along={ArrowLeft:-1,ArrowRight:1}[event.key]||0
        const delta={ArrowUp:9,ArrowDown:-9}[event.key]||0
        this.cross(grip.dataset,{along,pivot:Math.max(0,Math.min(90,Number(grip.dataset.pivot)+delta))})
        return
      }
      const door=event.target.closest('[data-responsive-door][data-operation="arrive"]')
      if(event.key===" "&&door&&this.el.dataset.diorama){
        event.preventDefault()
        this.move("elect",{id:door.dataset.responsiveDoor})
        return
      }
      if(event.key==="Enter"&&event.target.closest("#responsive-cob[data-receiving]")) {
        event.preventDefault()
        this.attendCob()
        return
      }
      if(!event.target.closest("[data-cross-handle]")) return
      const delta={ArrowLeft:-18,ArrowRight:18}[event.key]
      if(delta){event.preventDefault();this.move("roundabout",{delta})}
      if(this.el.dataset.seatTaken==="true"&&(event.key==="ArrowDown"||event.key==="ArrowUp")){
        event.preventDefault();this.move("tip-table",{delta:event.key==="ArrowDown"?45:-45})
      }
      if(event.key==="Home"){event.preventDefault();this.move("return")}
    },options)
    for(const event of ["pointercancel","lostpointercapture"]){
      this.el.addEventListener(event,()=>{
        if(this.start?.inaugural&&this.start.phase==="seated") this.inaugural("swirl-finish",{samples:[]})
        this.start=null
      },options)
    }
  },
  inaugural(action,values={}){
    this.pushEvent("inaugural",{action,...values})
  },
  beginInaugural(event){
    if(!event.isPrimary||event.button!==0||this.start) return
    const glass=this.el.querySelector("#civic-glass")
    const inverse=glass.getScreenCTM().inverse()
    const point=this.aperturePoint(event,inverse)
    const target=event.target.closest("[data-inaugural-target]")?.dataset
    const upperRooming=this.el.querySelector("#inaugural-upper-rooming")
    const originating=!!this.el.dataset.originatingCourse
    const swirlOrigin=originating ? JSON.parse(this.el.dataset.swirlOrigin) : null
    let phase=this.el.dataset.inauguralPhase
    if(originating&&phase==="rest"){
      this.inaugural("touch")
      phase="seated"
    }
    this.start={
      inaugural:true,id:event.pointerId,phase,originatingCourse:originating,
      started:performance.now(),travel:0,doorToken:this.el.dataset.doorElection,
      electedDoor:this.el.dataset.electedDoor,roomingToken:this.el.dataset.roomingRevision,
      token:this.el.dataset.inauguralToken,inverse,start:point,last:point,
      swirlOrigin,
      samples:swirlOrigin&&Math.hypot(point[0]-swirlOrigin[0],point[1]-swirlOrigin[1])<24 ? [] : [point],
      target:target?.inauguralTarget || (upperRooming && point[1] <= Number(upperRooming.getAttribute("height")) ? "upper-rooming" : undefined),
      targetId:target?.id,lastSent:0,
    }
    this.el.setPointerCapture(event.pointerId)
  },
  aperturePoint(event,inverse){
    const {x,y}=new DOMPoint(event.clientX,event.clientY).matrixTransform(inverse)
    return [x,y]
  },
  moveInaugural(event,gesture){
    const point=this.aperturePoint(event,gesture.inverse)
    gesture.travel=Math.max(gesture.travel,Math.hypot(point[0]-gesture.start[0],point[1]-gesture.start[1]))
    if(gesture.phase==="seated"){
      const last=gesture.samples.at(-1)
      if(!last&&gesture.swirlOrigin&&Math.hypot(point[0]-gesture.swirlOrigin[0],point[1]-gesture.swirlOrigin[1])<24) return
      if(last&&Math.hypot(point[0]-last[0],point[1]-last[1])<3||gesture.samples.length>=95) return
      gesture.samples.push(point)
      const now=performance.now()
      if(now-gesture.lastSent>=65){
        this.inaugural("swirl",{samples:gesture.samples})
        gesture.lastSent=now
      }
    } else if(!gesture.target&&["within","rooming"].includes(gesture.phase)){
      const delta=point[0]-gesture.last[0]
      if(Math.abs(delta)>=3){
        this.inaugural("roundabout",{delta:Math.max(-90,Math.min(90,delta*.52))})
        gesture.last=point
      }
    }
  },
  finishInaugural(event,gesture){
    const toward=this.aperturePoint(event,gesture.inverse)
    const from=gesture.start
    const travel=Math.hypot(toward[0]-from[0],toward[1]-from[1])
    if(gesture.originatingCourse&&travel<8&&gesture.travel<8&&performance.now()-gesture.started>=650){
      this.pushEvent("originating-hold",{})
    } else if(gesture.phase==="seated"){
      this.inaugural("swirl-finish",{samples:[...gesture.samples,toward]})
    } else if(gesture.target==="upper-rooming"&&gesture.originatingCourse&&travel>=14){
      this.inaugural("close-rooming",{token:gesture.roomingToken,from,toward})
    } else if(gesture.target==="door"&&gesture.originatingCourse&&travel>=14){
      if(gesture.targetId===gesture.electedDoor)
        this.inaugural("open-door",{id:gesture.targetId,token:gesture.doorToken,from,toward})
    } else if(gesture.phase==="rest"&&travel<14){
      this.inaugural("touch")
    } else if(gesture.phase==="locked"&&gesture.target==="cross"&&travel>=14){
      this.inaugural("confirm",{token:gesture.token,from,toward})
    } else if(gesture.target==="there"&&travel>=6){
      this.inaugural("there",{point:toward})
    } else if(gesture.target&&gesture.target!=="upper-rooming"&&travel<14){
      this.inaugural(gesture.target,{id:gesture.targetId,point:toward})
    }
  },
  keyInaugural(event){
    const phase=this.el.dataset.inauguralPhase
    const target=event.target.closest("[data-inaugural-target]")?.dataset
    const activation=["Enter"," "].includes(event.key)

    if(activation&&target){
      this.inaugural(target.inauguralTarget,{id:target.id})
    } else if(activation&&phase==="rest"){
      this.inaugural("touch")
    } else if(activation&&phase==="seated"){
      this.inaugural("swirl-keyboard")
    } else if(event.key==="ArrowUp"&&target?.id===this.el.dataset.electedDoor&&this.el.dataset.doorElection){
      this.inaugural("open-door-keyboard",{id:target.id,token:this.el.dataset.doorElection})
    } else if(event.key==="Escape"&&this.el.dataset.roomingRevision){
      this.inaugural("close-rooming-keyboard",{token:this.el.dataset.roomingRevision})
    } else if(event.key==="ArrowDown"&&phase==="locked"&&target?.inauguralTarget==="cross"){
      this.inaugural("confirm-keyboard",{token:this.el.dataset.inauguralToken})
    } else if(["ArrowLeft","ArrowRight"].includes(event.key)){
      this.inaugural("roundabout",{delta:event.key==="ArrowLeft" ? -24 : 24})
    } else {
      return
    }

    event.preventDefault()
    event.stopPropagation()
  },
  attendCob(){
    const response=this.el.closest("#civic-instrument")?.querySelector("#shellhouse-cylinder #diorama-cob-exchange input, #shellhouse-cylinder #diorama-cob-exchange textarea")
    if(response) response.focus()
    else this.pushEvent("diorama-reading",{office:"surfaces"})
  },
  move(operation,values={}){
    this.pushEvent("responsive",{operation,...values})
  },
  scanBar(event,gesture){
    const point=new DOMPoint(event.clientX,event.clientY).matrixTransform(gesture.inverse)
    const dx=point.x-gesture.start.x, dy=point.y-gesture.start.y
    const across=dx*gesture.across[0]+dy*gesture.across[1]
    const pull=(dx*gesture.normal[0]+dy*gesture.normal[1])*gesture.inward
    if(gesture.direction===undefined&&Math.hypot(dx,dy)<3) return
    gesture.direction ??= Math.abs(pull)>Math.abs(across) ? "pull" : "across"
    const travel=gesture.direction==="pull" ? pull : across
    const offset=Math.round(2*gesture.limit*travel/gesture.span)
    const station=Math.max(-gesture.limit,Math.min(gesture.limit,gesture.station+offset))
    if(station===(gesture.sent ?? gesture.station)) return
    gesture.sent=station
    this.move("bar-regarding",{station:String(station)})
  },
  cross(grip,values){
    this.pushEvent("ordinary-regarding",{action:"point",occasion:grip.occasion,pivot:Number(grip.pivot),...values})
  },
  point(event){
    const now=performance.now()
    if(this.el.dataset.central || event.target.closest?.("[data-diorama-controls]")) return
    if(this.pointed&&now-this.pointed<65) return
    this.pointed=now
    const box=this.el.querySelector("#civic-glass").getBoundingClientRect()
    const bound=n=>Math.max(0,Math.min(600,n))
    this.move("point",{x:bound((event.clientX-box.left)*600/box.width),y:bound((event.clientY-box.top)*600/box.height)})
  },
  respond(event,start,finished=false){
    const dx=event.clientX-start.sentX
    const dy=event.clientY-start.sentY
    if(start.handle&&this.el.dataset.seatTaken==="true") {
      start.axis ??= Math.abs(event.clientY-start.y)>Math.abs(event.clientX-start.x) ? "table" : "sweep"
      if(start.axis==="table") {
        if(Math.abs(dy)>=3||finished&&dy!==0){
          this.move("tip-table",{delta:Math.max(-90,Math.min(90,dy*.8))})
          start.sentY=event.clientY
        }
        return
      }
    }
    if(start.handle||((start.glass||start.cob)&&Math.abs(event.clientX-start.x)>Math.abs(event.clientY-start.y))){
      if(Math.abs(dx)>=3||finished&&dx!==0) {
        this.move("roundabout",{delta:Math.max(-90,Math.min(90,dx*.52))})
        start.sentX=event.clientX
      }
    } else if(start.glass||start.cob){
      if(Math.abs(dy)>=3||finished&&dy!==0) {
        this.move("draw",{delta:Math.max(-1,Math.min(1,dy/240))})
        start.sentY=event.clientY
      }
    } else this.point(event)
  },
  updated(){
    if(!this.el.dataset.holding) return
    try{
      localStorage.setItem(this.key,JSON.stringify({
        election:this.el.dataset.election,inspection:this.el.dataset.inspection==="true"
      }))
    }catch{}
  },
  destroyed(){this.input.abort()},
}
