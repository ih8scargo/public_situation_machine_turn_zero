import {calibratedSquare} from "./projectioning.mjs"
import {add,dot,near,scale,subtract} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"
import {screenRay} from "../../../../../../../assets/js/workshop/floatationing/inspection.js"
import {apertureIncidence} from "../../../../../../../assets/js/workshop/floatationing/aperture.js"

import {requireOriginUse, squareUse, verifyCameraUse} from "../../../../../constitutional-invariants/origin-registration.mjs"

import {verifyConsumer} from "../../../../../constitutional-invariants/pretend-registration.mjs"

export function hitEmbodied(view, point, project, {press = false} = {}) {
  if (!view) return null
  if (view.complete) {
    const {model,particular,role}=view.complete
    verifyConsumer(model,particular,view.camera,role,"actual Inspectioning picker")
  } else {
    requireOriginUse(view.registration,squareUse(view.origin,"ordinary picker"),"ordinary picker")
    verifyCameraUse(view.camera,view.office,"ordinary picker",view.expectedRole)
  }
  const ray = screenRay(view.camera,point.x,point.y,600,600)
  const candidates=[]
  for (const target of view.targets) {
    if (press && !target.press) continue
    let outline=target.points
    if (target.face) {
      const hit=apertureIncidence(target.face,view.camera.eye,ray)
      if (hit.admitted && (!target.accept || target.accept(hit))) {
        const addressed=target.addressAt ? {...target,netting:target.addressAt(hit.point)} : target
        candidates.push({target:addressed,depth:dot(subtract(hit.point,view.camera.eye),view.camera.forward), rank:0})
        continue
      }
      // A registered WEDGING seen edge-on can still be held by its actual visible edge.
      // This only affords the existing long press and never qualifies material passage.
      if (!press || !target.silhouette ||
          Math.abs(dot(subtract(view.camera.eye,target.face.center),target.face.normal)) >= 1e-8) continue
      outline=[...target.silhouette,target.silhouette[0]]
    }
    let best=null
    const pixels=outline.map(p=>project(p,view.camera,600))
    for (let i=0;i<pixels.length;i++) {
      const a=pixels[i], b=pixels[i+1] ?? a
      if (a.depth<=near || b.depth<=near) continue
      const dx=b.x-a.x,dy=b.y-a.y,length=dx*dx+dy*dy
      const t=length ? Math.min(1,Math.max(0,((point.x-a.x)*dx+(point.y-a.y)*dy)/length)) : 0
      const distance=Math.hypot(point.x-a.x-t*dx,point.y-a.y-t*dy)
      const depth=a.depth+(b.depth-a.depth)*t
      if (distance<=(target.screenPurchase ?? view.tolerance) && (!best || distance<best.rank))
        best={target,depth,rank:distance}
    }
    if (best) candidates.push(best)
  }
  return candidates.sort((a,b)=>Number(Boolean(b.target.screenPurchase))-Number(Boolean(a.target.screenPurchase)) ||
    a.depth-b.depth || a.rank-b.rank)[0]?.target ?? null
}

export function localPull(view,point) {
  const {eye}=view.camera
  const ray = screenRay(view.camera,point.x,point.y,600,600)
  if (Math.abs(ray[2]) < 1e-9) return null
  return add(eye,scale(ray,-eye[2]/ray[2]))
}

export function bindEmbodiedGestures(svg,{view,project,resolve}) {
  const points=new Map()
  let gesture=null
  let timer=null
  function coordinate(event) {
    const transform=svg.getScreenCTM()
    if (!transform || transform.a<=0 || Math.abs(transform.a-transform.d)>1e-8 ||
        Math.abs(transform.b)>1e-8 || Math.abs(transform.c)>1e-8) return null
    const chart=calibratedSquare({left:transform.e,top:transform.f,side:transform.a*600})
    const [u,v]=chart.reciprocal([event.clientX,event.clientY])
    return {x:u*600,y:(1-v)*600}
  }
  function clear() {
    if (timer!==null) clearTimeout(timer)
    timer=null
  }
  function reset() {
    clear()
    points.clear()
    gesture=null
  }
  function gap(a,b) { return Math.hypot(a.x-b.x,a.y-b.y) }
  svg.addEventListener("pointerdown",event=>{
    if (![0,1].includes(event.button)) return
    const at=coordinate(event), frame=view()
    if (!at || !frame) return
    points.set(event.pointerId,at)
    svg.setPointerCapture(event.pointerId)
    if (points.size>1) {
      clear()
      if (gesture) gesture.multiple=true
      return
    }
    const target=hitEmbodied(frame,at,project)
    const purchase=target?.pull ? null : hitEmbodied(frame,at,project,{press:true})
    gesture={pointer:event.pointerId,at,raw:[event.clientX,event.clientY],frame,target,max:0,
      compare:event.shiftKey,pan:event.shiftKey || event.button===1,press:false,multiple:false}
    if (purchase) timer=setTimeout(()=>{
      if (!gesture || gesture.max>=5 || gesture.multiple) return
      gesture.press=true
      gesture.target=purchase
      resolve("hold",{target:purchase})
    },460)
  })
  svg.addEventListener("pointermove",event=>{
    if (!gesture || !points.has(event.pointerId)) return
    const at=coordinate(event),last=points.get(event.pointerId)
    if (!at) return
    points.set(event.pointerId,at)
    const dx=at.x-last.x,dy=at.y-last.y
    gesture.max=Math.max(gesture.max,gap(at,gesture.at))
    if (gesture.max>=5) clear()
    if (points.size===2) {
      const other=[...points].find(([id])=>id!==event.pointerId)[1]
      const before=gap(last,other), after=gap(at,other)
      if (before>4 && after>4) resolve("zoom",{factor:before/after})
    } else if (gesture.target?.pull) {
      const point=localPull(gesture.frame,at), start=localPull(gesture.frame,gesture.at)
      if (point && start) resolve("pull-preview",{displacement:subtract(point,start)})
    } else if (gesture.max>=5 && !gesture.multiple && !gesture.press) resolve("orbit",{dx,dy,pan:gesture.pan})
  })
  svg.addEventListener("pointerup",event=>{
    if (!gesture || !points.has(event.pointerId)) return
    const at=coordinate(event), saved=gesture
    points.delete(event.pointerId)
    if (event.pointerId!==saved.pointer || !at) return
    reset()
    if (saved.multiple) return
    const raw=[event.clientX-saved.raw[0],event.clientY-saved.raw[1]]
    const displacement=[at.x-saved.at.x,at.y-saved.at.y]
    if (saved.target?.pull) {
      const start=localPull(saved.frame,saved.at), end=localPull(saved.frame,at)
      resolve("pull-preview",{displacement:[0,0,0]})
      if (start && end) resolve("pull",{start,end,raw,method:event.pointerType})
    } else if (saved.press && saved.max>=5) {
      resolve("sweep",{target:saved.target,displacement})
    } else if (!saved.press && saved.max<5 && gap(at,saved.at)<5) {
      const target=hitEmbodied(view(),at,project)
      if (target?.id===saved.target?.id && target) resolve("pick",{target,compare:saved.compare})
    } else if (!saved.press && saved.max>=5) resolve("release",{displacement})
  })
  for (const name of ["pointercancel","lostpointercapture"]) svg.addEventListener(name,()=>{
    if (!gesture) return
    reset()
    resolve("cancel",{})
  })
  svg.addEventListener("wheel",event=>{
    if (!event.deltaY || event.ctrlKey || event.metaKey) return
    event.preventDefault()
    resolve("zoom",{factor:Math.exp(Math.min(.55,Math.max(-.55,event.deltaY/550)))})
  },{passive:false})
  svg.addEventListener("keydown",event=>{
    const target=event.target.closest("[data-embodied-key]")
    if (target && ["Enter"," "].includes(event.key)) {
      event.preventDefault()
      resolve("key-target",{key:target.dataset.embodiedKey,hold:event.shiftKey})
      return
    }
    if (event.target!==svg) return
    if (["ArrowLeft","ArrowRight","ArrowUp","ArrowDown","Escape","+","=","-","Home"].includes(event.key)) {
      event.preventDefault()
      resolve("key",{key:event.key,shift:event.shiftKey})
    }
  })
}
