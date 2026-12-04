import medium from "../../../priv/grounding/eighteenth/direct-arrival.json"
import filing from "../../../priv/grounding/eighteenth/configurationings.json"

const ns="http://www.w3.org/2000/svg"
const files=new Map(filing.materials.map(file=>[file.id,file]))
const svg=(name,attrs)=>{
  const node=document.createElementNS(ns,name)
  for(const [key,value] of Object.entries(attrs)) node.setAttribute(key,value)
  return node
}
const path=(samples,kind)=>svg("polyline",{points:samples.map(point=>point.join(",")).join(" "),class:kind})
const fmt=point=>point.map(value=>Number(value.toFixed(3))).join(", ")

export function arrivalGesture(points){
  if(points.length<2) return null
  const first=points[0], last=points.at(-1)
  if(points.every(([x,y])=>Math.hypot(x-first[0],y-first[1])<=11)) return "puff"
  if(points.length<9) return null
  const xs=points.map(p=>p[0]),ys=points.map(p=>p[1])
  const left=Math.min(...xs),right=Math.max(...xs),top=Math.min(...ys),bottom=Math.max(...ys)
  const width=right-left,height=bottom-top
  const extent=Math.max(width,height)
  if(Math.min(width,height)<70||Math.min(width,height)/extent<.58||
     Math.hypot(last[0]-first[0],last[1]-first[1])>extent*.29) return null
  const cx=(left+right)/2,cy=(top+bottom)/2
  const relative=points.map(([x,y])=>[(x-cx)/(width/2),(y-cy)/(height/2)])
  if(relative.some(([x,y])=>Math.hypot(x,y)<.55||Math.hypot(x,y)>1.45)) return null
  let turn=0,travel=0
  for(let i=1;i<relative.length;i++){
    const [x,y]=relative[i-1],[u,v]=relative[i]
    const angle=Math.atan2(x*v-y*u,x*u+y*v)
    if(Math.abs(angle)>.9) return null
    turn+=angle
    travel+=Math.abs(angle)
  }
  return Math.abs(turn)>=5.4&&Math.abs(turn)<=7.3&&travel-Math.abs(turn)<.8?"within":null
}

function fit(paths,cx,cy,width,height,chart){
  const projected=paths.map(samples=>samples.map(chart))
  const points=projected.flat()
  const xs=points.map(point=>point[0]),ys=points.map(point=>point[1])
  const x0=Math.min(...xs),x1=Math.max(...xs),y0=Math.min(...ys),y1=Math.max(...ys)
  const scale=Math.min(width/Math.max(x1-x0,1e-9),height/Math.max(y1-y0,1e-9))
  return projected.map(samples=>samples.map(([x,y])=>[cx+(x-(x0+x1)/2)*scale,cy+(y-(y0+y1)/2)*scale]))
}

export const DirectArrival={
  mounted(){
    this.glass=this.el.querySelector("#arrival-glass")
    this.reading=this.el.querySelector("#arrival-bearing")
    this.trace=this.el.querySelector("#arrival-trace")
    this.output=this.el.querySelector("#arrival-projection")
    this.holding=this.el.querySelector("#arrival-holding")
    this.key="psm:direct-arrival:"+this.el.dataset.key
    this.state=this.restore()
    this.input=new AbortController()
    const listen=(node,name,callback)=>node.addEventListener(name,callback,{signal:this.input.signal})
    this.theatre=this.el.querySelector("#arrival-theatre")
    this.theatre.append(...fit([filing.theatre.floor],300,405,430,200,([x,,z])=>[x,-z*.43])
      .map(points=>path(points,"arrival-floor")))
    this.drawAtRest()
    this.registerMedium()
    this.paint()
    listen(this.glass,"pointerdown",event=>{
      if(event.button!==0||this.stroke) return
      this.glass.setPointerCapture(event.pointerId)
      this.stroke={id:event.pointerId,points:[this.point(event)]}
    })
    listen(this.glass,"pointermove",event=>{
      if(this.stroke?.id===event.pointerId){
        this.stroke.points.push(this.point(event))
        this.trace.setAttribute("points",this.stroke.points.join(" "))
      }
    })
    listen(this.glass,"pointerup",event=>{
      if(this.stroke?.id!==event.pointerId) return
      const gesture=arrivalGesture([...this.stroke.points,this.point(event)])
      this.cancel()
      if(gesture==="puff") this.puff()
      if(gesture==="within") this.within()
    })
    for(const event of ["pointercancel","lostpointercapture"]) listen(this.glass,event,()=>this.cancel())
    listen(this.el,"click",event=>{
      const button=event.target.closest("button")
      if(!button) return
      if(button.id==="arrival-puff") this.puff()
      if(button.id==="arrival-within") this.within()
      if(button.dataset.arrivalFile&&this.state.within&&files.has(button.dataset.arrivalFile)){
        this.appoint({file:button.dataset.arrivalFile})
      }
      if(button.id==="arrival-reciprocal"&&this.state.file) this.appoint({bearing:this.state.bearing==="here"?"reciprocal":"here"})
    })
  },

  destroyed(){this.input.abort()},

  restore(){
    const first={within:false,file:null,bearing:"here",folder:null}
    try{
      const saved=JSON.parse(localStorage.getItem(this.key))
      if(saved?.registration!==filing.revision) return first
      const file=files.get(saved.file)
      const retained=file&&saved.term===file.term&&saved.turn===file.turn&&saved.source===file.filing.revision
      this.el.dataset.arrival="returning"
      return {within:saved.within===true,file:saved.within&&retained?file.id:null,
        bearing:saved.bearing==="reciprocal"?"reciprocal":"here",folder:null}
    }catch{return first}
  },

  appoint(patch){
    this.state={...this.state,...patch}
    const file=files.get(this.state.file)
    try{
      localStorage.setItem(this.key,JSON.stringify({
        within:this.state.within,file:file?.id,term:file?.term,turn:file?.turn,
        source:file?.filing.revision,bearing:this.state.bearing,registration:filing.revision
      }))
    }catch{
      this.el.dataset.custody="this occasion"
    }
    this.paint()
  },

  puff(){
    if(this.puffing) return
    this.puffing=true
    this.pushEvent("arrival-puff",{},result=>{
      this.puffing=false
      if(result.folder) this.appoint({folder:result.folder})
      else this.reading.textContent=result.error??"The introductory Holding is unavailable."
    })
  },

  within(){this.appoint({within:true})},

  point(event){
    const bounds=this.glass.getBoundingClientRect()
    return [(event.clientX-bounds.left)*600/bounds.width,(event.clientY-bounds.top)*600/bounds.height]
  },

  cancel(){
    this.stroke=null
    this.trace.setAttribute("points","")
  },

  drawAtRest(){
    const insignia=this.el.querySelector("#arrival-insignia")
    const strokes=medium.inscription.letters.map(letter=>letter.samples.map(sample=>sample.point))
    insignia.append(...fit(strokes,300,157,320,158,([x,y,z])=>[x-z*.65,-y-z*.32])
      .map(points=>path(points,"arrival-letter")))
    insignia.dataset.source=medium.inscription.version
    const cob=this.el.querySelector("#arrival-cob")
    cob.append(...fit(medium.cob.paths,300,328,160,160,([x,y,z])=>[x+.24*z,-y-.21*z])
      .map(points=>path(points,"arrival-meridian")))
    cob.dataset.source=medium.cob.id
  },

  registerMedium(){
    this.el.dataset.medium=medium.id
    this.el.dataset.registration=filing.revision
    const fields=[
      ["Sacral PITTONING",fmt(medium.sacral)],["HIP localities",fmt(medium.hips.left)+" / "+fmt(medium.hips.right)],
      ["Traversaling Seat · ONE",fmt(medium.seat)],["Eye · TWO",fmt(medium.eye)],
      ["Back Plane reference",fmt(medium.backComparison.normal)],
      ["Native Monitor",medium.monitor.stock.map(x=>x.toFixed(2)).join(" × ")+" extents"],
      ["Seat to native Monitor face",medium.monitor.seatOffset.toFixed(3)+" extents · perpendicular comparison"],
      ["NINTH from Standinging Landinging",fmt(medium.perch)+" / "+fmt(medium.landinging)],
      ...medium.viewing.distances.map(item=>[item.feet+" ft Regarding",item.horizontalAngle.toFixed(2)+"° · same illustrative 2 ft screen"]),
    ]
    const dl=this.el.querySelector("#arrival-registration-reading")
    for(const [label,value] of fields){
      const dt=document.createElement("dt"),dd=document.createElement("dd")
      dt.textContent=label;dd.textContent=value
      dl.append(dt,dd)
    }
  },

  paint(){
    const {within,bearing,folder}=this.state
    const file=files.get(this.state.file)
    this.el.dataset.arrival??="inaugural"
    this.el.dataset.standing=within?"within":"at-rest"
    this.el.dataset.holding=folder??""
    this.el.dataset.bearing=bearing
    this.output.replaceChildren()
    this.theatre.toggleAttribute("hidden",!within)
    this.holding.hidden=!folder
    this.holding.textContent=folder?"GROUNDING EN-STANDING-MENTING · introductory Holding":""
    this.el.querySelector("#arrival-particular").hidden=!within
    this.el.querySelector("#arrival-reciprocal").disabled=!file
    this.el.querySelectorAll("[data-arrival-file]").forEach(button=>{
      button.setAttribute("aria-pressed",String(button.dataset.arrivalFile===file?.id))
    })
    this.reading.textContent=within?"Standing FROM WITHIN":"STEADY + STEADY · COB AT REST"
    if(!file) return
    const reciprocal=bearing==="reciprocal"
    const forms=reciprocal?file.across:file.here
    const rings=reciprocal?file.projection.ringsOver:file.projection.rings
    const drawn=[...rings.map(ring=>[...ring,ring[0]]),...forms]
    const target=reciprocal?file.receiving.center:file.plane.center
    const chart=([x,y,z])=>[x-target[0]+.48*(z-target[2]),target[1]-y-.28*(z-target[2])]
    this.output.append(...fit(drawn,300,330,340,240,chart)
      .map((points,i)=>path(points,i<rings.length?"arrival-wedging":"arrival-stringing")))
    this.output.dataset.file=file.id
    this.output.dataset.source=file.filing.revision
    this.output.dataset.term=file.term
    this.output.dataset.turn=file.turn
    this.output.dataset.locality=JSON.stringify(target)
    this.output.dataset.ancestry=file.bridge.ordered.join(" → ")
    this.reading.textContent=(reciprocal?"YT TOWARD YT FOR HERE":"FROM HERE")+" · "+file.title
  },
}
