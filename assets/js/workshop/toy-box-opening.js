import atlas from "../../../docs/architecture/inspectioning/one-working-machine/composition.json"
import filing from "../../../priv/grounding/eighteenth/configurationings.json"

import medium from "../../../priv/grounding/eighteenth/direct-arrival.json"

const find=(id)=>atlas.things.find(thing=>thing.id===id)
const cube=find("quadrangling")
const {ninth,zero,seam,bar,cross,seat}=filing.things
const groundwardDrop=ninth.point[1]-zero.point[1]
const gap=groundwardDrop*24
const target=600+gap+58
const point=([x,y,z])=>{
  const [cx,cy,cz]=cube.anchor
  return [300+58*(x-cx)+16*(z-cz),300-58*(y-cy)-16*(z-cz)]
}
const line=(points,style)=>{
  const polyline=document.createElementNS("http://www.w3.org/2000/svg","polyline")
  polyline.setAttribute("points",points.map(p=>p.join(",")).join(" "))
  polyline.setAttribute("class",style)
  return polyline
}

export const ToyBoxOpening={
  mounted(){
    this.el.dataset.medium=medium.id
    this.aperture=this.el.querySelector("#toy-box-aperture")
    this.tab=this.el.querySelector("#toy-box-tab")
    this.region=this.el.querySelector("#toy-box-ground")
    this.passage=this.el.querySelector("#toy-box-passage")
    this.invitation=this.el.querySelector("#toy-box-invitation")
    this.notice=this.el.querySelector("#toy-box-notice")
    this.input=new AbortController()
    this.tab.dataset.world=JSON.stringify(filing.things["here-square"].paths[0])
    this.tab.dataset.seated=JSON.stringify(seat.point)
    this.aperture.dataset.cross=JSON.stringify(cross.point)
    this.el.dataset.receiving=JSON.stringify(zero.point)
    this.el.dataset.gap=String(gap)
    const source=this.el.querySelector("#toy-box-four")
    source.dataset.world=JSON.stringify(cube.paths)
    source.append(...cube.paths.map(path=>line(path.map(point),"toy-box-cubical")))
    const lower=this.el.querySelector("#toy-box-seam")
    for(const edge of [seam,bar]){
      const trace=line(edge.paths[0].map(([x])=>[300+89*(x-seam.point[0]),598]),"toy-box-"+edge.id)
      trace.dataset.world=JSON.stringify(edge.paths[0])
      lower.append(trace)
    }
    this.place(300)
    const listen=(node,event,handler)=>node.addEventListener(event,handler,{signal:this.input.signal})
    listen(this.tab,"pointerdown",event=>{
      if(this.el.dataset.standing==="groundward"||event.button!==0||this.drag) return
      this.drag={id:event.pointerId,y:event.clientY+window.scrollY,clientY:event.clientY,width:this.aperture.getBoundingClientRect().width}
      this.tab.setPointerCapture(event.pointerId)
      this.record("taken",300,300)
      this.el.dataset.standing="drawing"
      this.region.hidden=false
    })
    listen(this.tab,"pointermove",event=>{
      if(this.drag?.id!==event.pointerId) return
      this.drag.clientY=event.clientY
      this.place(this.position(event.clientY))
      if(event.clientY>=window.innerHeight-35&&!this.scrollFrame) this.scrollDrawing()
    })
    listen(this.tab,"pointerup",event=>{
      if(this.drag?.id!==event.pointerId) return
      const reaches=this.position(event.clientY)>=target
      this.drag=null
      this.finish(reaches)
    })
    for(const event of ["pointercancel","lostpointercapture"]){
      listen(this.tab,event,()=>{if(this.drag){this.drag=null;this.finish(false)}})
    }
    listen(this.tab,"click",event=>{
      if(event.detail===0&&this.el.dataset.standing==="closed") this.finish(true)
    })
    listen(this.el,"keydown",event=>{
      if(event.key==="Escape") {
        this.drag=null
        this.finish(false)
        this.tab.focus({preventScroll:true})
      }
    })
    listen(this.el.querySelector("#toy-box-return"),"click",()=>{
      this.finish(false)
      this.tab.focus({preventScroll:true})
    })
  },

  destroyed(){this.input.abort();cancelAnimationFrame(this.scrollFrame)},

  position(clientY){
    return Math.max(300,Math.min(target,300+(clientY+window.scrollY-this.drag.y)*600/this.drag.width))
  },

  scrollDrawing(){
    this.scrollFrame=requestAnimationFrame(()=>{
      this.scrollFrame=null
      const drag=this.drag
      if(!drag||drag.clientY<window.innerHeight-35||this.position(drag.clientY)>=target) return
      const before=window.scrollY
      window.scrollBy(0,9)
      this.place(this.position(drag.clientY))
      if(window.scrollY!==before) this.scrollDrawing()
    })
  },

  place(y){
    this.tab.style.top=(y/6)+"cqw"
    this.tab.dataset.screenY=String(y)
  },

  record(action,from,toward){
    if(this.el.dataset.cardEvents==="true") {
      this.pushEvent("card-toy-regarding",{action,from,toward})
    }
  },

  finish(open){
    const before=Number(this.tab.dataset.screenY)
    this.record(open?"groundward":"return",before,open?target:300)
    this.el.dataset.standing=open?"groundward":"closed"
    this.tab.setAttribute("aria-expanded",String(open))
    this.region.hidden=!open
    this.passage.toggleAttribute("hidden",!open)
    this.invitation.hidden=open
    this.place(open?target:300)
    this.notice.textContent=open?"HERE Square standing Groundward. Introductory Holding.":""
    if(open){
      this.passage.setAttribute("viewBox","0 0 600 "+(target-600))
      this.passage.style.height=((target-600)/6)+"cqw"
      const projection=this.el.querySelector("#toy-box-projection")
      projection.replaceChildren(...[-1,1].map(sign=>
        line([[300+sign*178,0],[300+sign*44,target-600-44]],"toy-box-projection-line")
      ))
    }
  },
}
