export const CivicGesture={
  mounted(){
    this.input=new AbortController()
    this.key="psm:civic-regarding:"+this.el.dataset.custody
    try{
      const saved=JSON.parse(localStorage.getItem(this.key))
      if(saved&&this.el.dataset.holding) this.pushEvent("civic-restore",saved)
    }catch{}
    const options={signal:this.input.signal}
    this.el.addEventListener("pointerdown",event=>{
      if(event.button!==0||event.target.closest("button")||this.start) return
      const bounds=this.el.getBoundingClientRect()
      this.start={id:event.pointerId,x:event.clientX,y:event.clientY,
        reserved:event.clientX-bounds.left<bounds.width*.22&&event.clientY-bounds.top<bounds.height*.22,
        travel:0}
      this.el.setPointerCapture(event.pointerId)
    },options)
    this.el.addEventListener("pointermove",event=>{
      if(this.start?.id===event.pointerId) this.start.travel=Math.max(this.start.travel,Math.hypot(event.clientX-this.start.x,event.clientY-this.start.y))
    },options)
    this.el.addEventListener("pointerup",event=>{
      const start=this.start
      if(start?.id!==event.pointerId) return
      this.start=null
      const down=event.clientY-start.y
      const across=event.clientX-start.x
      const travel=Math.max(start.travel,Math.hypot(down,across))
      if(start.reserved&&down>30&&Math.abs(across)<down) this.pushEvent("civic-card",{})
      else if(travel<10) this.pushEvent("civic-puff",{})
    },options)
    for(const event of ["pointercancel","lostpointercapture"]){
      this.el.addEventListener(event,()=>{this.start=null},options)
    }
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
