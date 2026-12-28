// GeometryExploration.coil(1) transferred by LayeringZeroOpening.build.
// All physical comparisons stay in A. Changing charts only changes the reading.
const {sin,cos,PI,hypot,min,max} = Math
const add = (p,v,k=1) => p.map((x,i)=>x+k*v[i])
const dot = (a,b) => a.reduce((s,x,i)=>s+x*b[i],0)
const clamp = (x,r) => max(-r,min(r,x))
const across = [0,Math.SQRT1_2,Math.SQRT1_2]
export const radius = .19
export const pan = [[2.65,1.04,-3.35],[3.35,1.10,-2.65]]
export const back = [[2.65,1.10,-3.40],[3.35,1.75,-3.34]]
export const axle = [[2.94,0,-3.06],[3.06,.94,-2.94]]
export const center = [3,3,-3]
export const toB = ([x,y,z]) => [x+3,z+5.02,.4-y]
export const toA = ([x,y,z]) => [x-3,.4-z,y-5.02]

export function section(index) {
  const a = PI*index/16
  const d = .75*(1-cos(a))
  const origin = [3+.75*sin(a),3-d,-3+d]
  const n = [-2*sin(a),-cos(a),cos(a)]
  const normal = n.map(x=>x/hypot(...n))
  const point = (w,t) => add(add(origin,across,w),normal,t)
  const corners = [[-1,-1],[1,-1],[1,1],[-1,1]].map(([w,t])=>point(.08*w,.02*t))
  const nearest = p => {
    const v = add(p,origin,-1)
    return point(clamp(dot(v,across),.08),clamp(dot(v,normal),.02))
  }
  return {origin,corners,nearest}
}

export const cuts = [section(1),section(31)]
const offset = cuts[0].corners[2][0]-3
// Along the inner edge y-z is constant. Evaluate the actual edge at z=-3.
export const throat = cuts[0].corners[2][1]-cuts[0].corners[2][2]-3
export const critical = Math.atan2(.26,.35)
export const rimDistance = .65-hypot(.35,.26)
export const halfGap = offset
export const seatPoint = t => t<=.5 ? [3,.24+1.2*t,-2.35] :
  [3,.84+.65*sin(PI*(t-.5)),-3+.65*cos(PI*(t-.5))]
export const cutPoint = t => [3,throat+.8*(t-.5),-3]
export function boxDistance(p,[lo,hi]) {
  return hypot(...p.map((x,i)=>max(0,lo[i]-x,x-hi[i])))
}
export const cutDistance = p => min(...cuts.map(face=>hypot(...add(p,face.nearest(p),-1))))
const detachedViews = {
  opening: "Toward the Opening · detached",
  under: "FROM DOWN UNDER · detached"
}

// Distance to each convex cut rectangle on the centered vertical is convex,
// symmetric between sides, and minimized at the inner edge. Bracket both roots.
export function overlap(distance,at,low,high,r) {
  if (distance(at)>r) return null
  return [low,high].map(out=>{
    if (distance(out)<=r) return out
    let inside = at
    for (let i=0;i<54;i++) {
      const mid = (inside+out)/2
      if (distance(mid)<=r) inside=mid
      else out=mid
    }
    return inside
  })
}

export const gapContact = overlap(y=>cutDistance([3,y,-3]),throat,throat-.4,throat+.4,radius)
const fixed = n=>n.toFixed(6)
const signed = n=>(n>=0?"+":"")+fixed(n)
const coord = p=>p.map(fixed).join(", ")
const boxFaces = ([lo,hi])=>{
  const ring = y=>[[lo[0],y,lo[2]],[hi[0],y,lo[2]],[hi[0],y,hi[2]],[lo[0],y,hi[2]]]
  const bottom=ring(lo[1]), top=ring(hi[1])
  return [bottom,top,...top.map((p,i)=>[p,top[(i+1)%4],bottom[(i+1)%4],bottom[i]])]
}

function plate(canvas,gap,t,view,reverse,margin) {
  const ctx=canvas.getContext("2d")
  const path=gap?cutPoint:seatPoint
  const scale=gap?440:232
  const datum=gap?center:[3,1,-3]
  const axes={
    plan:[[1,0,0],[0,0,-1],"X / Z"],
    elevation:[[0,0,1],[0,-1,0],"Z / Y"],
    section:[[1,0,0],[0,-1,0],"X / Y"],
    volume:[[.8,0,-.6],[-.3,-Math.sqrt(.75),-.4],"XYZ"],
    opening:[[1,0,0],[0,-.8,.6],"TOWARD OPENING"],
    under:[[1,0,0],[0,-.6,-.8],"FROM DOWN UNDER"]
  }
  const [u,v,label]=axes[view]
  // B has Y along A Z and Z along negative A Y. Look back from the other side.
  const chart=reverse?toB:p=>p
  const project=p=>{
    const d=add(chart(p),chart(datum),-1)
    const local=reverse?[d[0],-d[2],d[1]]:d
    const across = reverse && !detachedViews[view] ? -1 : 1
    return [320+scale*across*dot(local,u),244+scale*dot(local,v)]
  }
  ctx.fillStyle="#102633"
  ctx.fillRect(0,0,640,500)
  const draw=(pts,color,width=2,fill=null)=>{
    ctx.beginPath()
    for (const p of pts) ctx.lineTo(...project(p))
    if (fill) {
      ctx.closePath()
      ctx.fillStyle=fill
      ctx.fill()
    }
    ctx.strokeStyle=color
    ctx.lineWidth=width
    ctx.stroke()
  }
  ctx.lineCap="round"
  ctx.lineJoin="round"
  if (gap) {
    const rings=Array.from({length:31},(_,i)=>section(i+1).corners)
    for (let i=1;i<rings.length;i++) {
      for (let j=0;j<4;j++) {
        const k=(j+1)%4
        draw([rings[i-1][j],rings[i-1][k],rings[i][k],rings[i][j]],"#7899aa",1,"#54758b44")
      }
    }
    for (const face of cuts) draw(face.corners,"#ffcc76",3,"#ffcc7670")
  } else {
    for (const box of [back,axle,pan])
      for (const face of boxFaces(box)) draw(face,"#abc1ca",2,"#63869a55")
    draw([[3,0,-3.9],[3,0,-2]],"#7899aa")
  }
  const trace=Array.from({length:161},(_,i)=>path(i/160))
  // Orthographic silhouette of the sphere swept along the sampled centerline.
  draw(trace,"#70d9bf36",2*scale*radius)
  draw(trace,"#70d9bf",2)
  if (gap) draw(gapContact.map(y=>[3,y,-3]),"#ff816f",5)
  const [cx,cy]=project(datum)
  ctx.fillStyle="#fff"
  ctx.fillRect(cx-10,cy-1,20,2)
  ctx.fillRect(cx-1,cy-10,2,20)
  const [x,y]=project(path(t))
  ctx.beginPath()
  ctx.arc(x,y,radius*scale,0,2*PI)
  ctx.strokeStyle=margin<=0?"#ff816f":"#71efd5"
  ctx.fillStyle=margin<=0?"#ff816f50":"#71efd550"
  ctx.fill()
  ctx.lineWidth=4
  ctx.stroke()
  ctx.fillStyle="#fff"
  ctx.font="bold 20px sans-serif"
  const axesLabel = reverse && !detachedViews[view] && view !== "volume"
    ? "−" + label.replace(/[YZ]/g, c => c === "Y" ? "−Z" : "Y") : label
  ctx.fillText(`${reverse ? "B ←" : "A →"} ${axesLabel}`,18,30)
  ctx.fillText((gap?"CUT":"PAN")+"  "+signed(margin),391,30)
}

export function mountScoop(root,signal) {
  const find=selector=>root.querySelector(selector)
  const time=find("input")
  const trial=find("[data-trial]")
  const view=find("[data-plane]")
  const side=find("[data-side]")
  const output=find("output")
  const reading=find("[data-reading]")
  const choice = [trial, view, side, time]
  const summary = find("summary")
  const capture = () => choice.map(control => control.value)
  let entering = capture()
  function render(returned = false) {
    if (!root.open) return
    const gap=trial.value==="cut"
    const t=Number(time.value)/1000
    const p=gap?cutPoint(t):seatPoint(t)
    const margin=(gap?cutDistance(p):boxDistance(p,pan))-radius
    const reverse=side.value==="B"
    const chart=reverse?toB:p=>p
    plate(find("canvas"),gap,t,view.value,reverse,margin)
    const viewLabel = detachedViews[view.value] ?? view.selectedOptions[0].textContent
    const firstCondition = gap
      ? "Mounted passage held at the OAG wall registration."
      : "The Seat trial remains detached from the GAP."
    const account = `${side.value} · ${returned ? "Entering trial restored · " : ""}${viewLabel} · ${(100*t).toFixed(1)}% · (${coord(chart(p))}) · ${gap?"cut":"Pan"} margin ${signed(margin)}. ${firstCondition}`
    if (output.textContent !== account) output.textContent = account
    reading.textContent=gap?
      "Layering ZERO · 1 / 31 · center ("+coord(chart(center))+"). Inner width "+fixed(2*halfGap)+
      " · minimum "+signed(halfGap-radius)+" each side. Contact A Y "+gapContact.map(fixed).join(" … ")+
      ". Both cut faces refuse. The virtual ledge and the historical cut await a signed datum bridge. " +
      "Mounted OAG wall orientation and the whole loaded body envelope remain open. +0.10 UP in A reads −0.10 along B Z.":
      "Seat ("+coord(chart([3,1,-3]))+"). Front rise then quarter circle · minimum Pan "+
      signed(rimDistance-radius)+" at "+fixed(critical*180/PI)+"°. Ground +0.050000 at entry, Pan +0.200000 at finish. " +
      "The local sweep has its own Seat datum. The supporting ledge and the joint to the GAP remain held."
  }
  summary.addEventListener("click", () => {
    if (!root.open) entering = capture()
  }, {signal})
  root.addEventListener("toggle", () => {
    if (!root.open) entering = capture()
    render()
  }, {signal})
  root.addEventListener("input", () => render(), {signal})
  find("[data-scoop-return]").addEventListener("click", () => {
    if (!root.open) return
    choice.forEach((control, index) => { control.value = entering[index] })
    render(true)
    summary.focus()
  }, {signal})
  render()
}
