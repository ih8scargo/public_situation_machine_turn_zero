// All elected physical coordinates stay in this panel. Only the registered
// geometry comes from the signed Seat-back read. A is the rendering frame.
const add = (a,b) => a.map((x,i)=>x+b[i])
const sub = (a,b) => a.map((x,i)=>x-b[i])
const mul = (a,k) => a.map(x=>x*k)
const dot = (a,b) => a.reduce((s,x,i)=>s+x*b[i],0)
const cross = ([x,y,z],[u,v,w]) => [y*w-z*v,z*u-x*w,x*v-y*u]
const norm = a => Math.hypot(...a)
const eps = 1e-9
function unit(a) {
  const n = norm(a)
  if (!(n>eps && Number.isFinite(n))) throw Error("Choose a nonzero, finite direction.")
  return mul(a,1/n)
}
function basis(right,up) {
  const x = unit(right), y = unit(up)
  if (Math.abs(dot(x,y))>eps) throw Error("Right and up must be perpendicular.")
  return [x,y,unit(cross(x,y))]
}
const project = (axes,v) => axes.map(a=>dot(a,v))
const resolve = (axes,v) => axes.reduce((p,a,i)=>add(p,mul(a,v[i])),[0,0,0])
const at = ([a,b,,d],u,v) => add(a,add(mul(sub(b,a),u),mul(sub(d,a),v)))
const finite = p => p.every(Number.isFinite)
const number = value => {
  if (typeof value==="string" && value.trim() && Number.isFinite(Number(value))) return Number(value)
  throw Error("Enter a finite number for each measurement.")
}
function vector(value) {
  const parts = value.trim().split(/[ ,]+/)
  if (parts.length!==3) throw Error("Enter three coordinates for each vector.")
  return parts.map(number)
}

// Closed boundary for addressing only. Strict interior remains separate.
export function incidence([a,b,,d],origin,direction) {
  const u = sub(b,a), v = sub(d,a), n = unit(cross(u,v))
  const denom = dot(n,direction)
  if (norm(direction)<=eps) return {state:"zero direction"}
  if (Math.abs(denom)<=eps*norm(direction)) return {state:"parallel"}
  const t = dot(n,sub(a,origin))/denom
  const point = add(origin,mul(direction,t))
  const uv = [u,v].map(axis=>dot(sub(point,a),axis)/dot(axis,axis))
  if (!finite([...point,...uv,t])) throw Error("Unresolvable incidence.")
  const state = t<0 ? "behind" : t===0 ? "at origin" :
    uv.some(x=>x < -eps || x>1+eps) ? "outside" :
    uv.some(x=>x<=eps || x>=1-eps) ? "boundary" : "interior"
  return {state,t,point,uv}
}

export function registerRoom(input,seat) {
  const chair = vector(input.chair), normal = unit(vector(input.normal))
  const center = vector(input.glass), size = [number(input.width),number(input.height)]
  const [right,up,n] = basis(vector(input.right),vector(input.up))
  const axes = basis(vector(input.x),vector(input.y))
  const base = add(chair,vector(input.offset))
  const scale = number(input.six)/6
  if (!["m","ft","yd"].includes(input.unit) || !(scale>eps) || size.some(x=>x<=eps))
    throw Error("Choose a unit, positive SIX length and two positive Glass dimensions.")
  const room = p=>add(base,mul(resolve(axes,sub(p,seat)),scale))
  const native = p=>add(seat,mul(project(axes,sub(p,base)),1/scale))
  const distance = dot(sub(chair,center),n)
  const foot = sub(chair,mul(n,distance))
  const edges = [[-1,-1],[1,-1],[1,1],[-1,1]].map(([i,j])=>
    add(center,add(mul(right,i*size[0]/2),mul(up,j*size[1]/2))))
  const inside = [right,up].every((axis,i)=>Math.abs(dot(sub(foot,center),axis))<=size[i]/2+eps)
  if (![chair,foot,base,...edges].every(p=>finite(p)&&norm(sub(room(native(p)),p))<eps))
    throw Error("Check the dimensions and the room inverse.")
  return {room,native,foot,distance,inside,edges,chair,normal,base,scale,axes,
    seatOffset:dot(sub(base,chair),normal),floorHeight:chair[1],unit:input.unit}
}

// A finite rectangular Glass is enclosed precisely when all its vertices
// are coplanar and bounded. Projection alone cannot establish enclosure.
export function enclosure([a,b,,d],edges) {
  const u = sub(b,a), v = sub(d,a), n = unit(cross(u,v))
  const coordinates = edges.map(p=>{
    const delta = sub(p,a)
    return [dot(delta,unit(u)),dot(delta,unit(v)),dot(delta,n)]
  })
  const coplanar = coordinates.every(p=>Math.abs(p[2])<=eps)
  const within = coordinates.every(([x,y])=>x>=-eps && y>=-eps && x<=norm(u)+eps && y<=norm(v)+eps)
  return {coordinates,coplanar,within,enclosed:coplanar && within}
}

export function sweep(seat,selection,layout) {
  const {wall:w,reference:ref} = seat
  const {surface,origin,u,v} = selection
  if (!finite([u,v]) || [u,v].some(x=>x<0 || x>w.extent)) throw Error("Use Wall addresses from 0 to 4.")
  const pose = w.poses.find(p=>String(p.step)===surface)
  const face = pose?.lower ?? (surface==="crossing" ? w.crossing.corners : w.faces.reliable_four)
  const target = at(face,u/w.extent,v/w.extent)
  const a = ref.charts.A
  const from = {eye:a.eye.origin,camera:a.camera,pocket:a.origin}[origin]
  const direction = sub(target,from)
  const hit = corners=>incidence(corners,from,direction)
  const chosen = hit(face)
  if (!["boundary","interior"].includes(chosen.state)) throw Error("No unique forward address · "+chosen.state)
  const {origin:offset,axes} = w.reciprocal
  const signed = p=>add(offset,resolve(axes,p))
  const inverse = p=>project(axes,sub(p,offset))
  const back = inverse(signed(target))
  if (norm(sub(back,target))>eps || norm(sub(chosen.point,target))>eps) throw Error("Address inverse failed.")
  const {across:x,up:y,out:z}=w.axes
  const det=dot(x,cross(y,z)), delta=sub(target,w.table)
  if (Math.abs(det)<eps) throw Error("The Table frame has no unique inverse.")
  const signedHit = incidence(face.map(signed),signed(from),sub(signed(target),signed(from)))
  const table = w.table_poses[selection.table ?? "current"]
  const inherited = ray=>incidence(w.faces.reliable_four,ray.origin,ray.direction)
  const result = {eye:inherited(w.rays.eye),light:inherited(w.rays.light),table,legs:w.circuits.A.legs,face,target,from,chosen,signedHit,reciprocal:signed(target),back,
    tableUp:dot(delta,cross(z,x))/det,tableOut:dot(delta,cross(x,y))/det,
    wall:hit(w.faces.reliable_four),crossing:hit(w.crossing.corners),
    stock:[hit(w.faces.monitor_near),hit(w.faces.monitor_far)],
    shifted:hit(a.cup_reference.monitor),upper:pose?.upper, pitch:pose?.degrees,
    distances:w.poses.map(p=>norm(sub(at(p.lower,u/w.extent,v/w.extent),a.sacral)))}
  if (layout) {
    const r = registerRoom(layout,w.body.seat)
    const point = r.room(target), start = r.room(from)
    const glass = incidence(r.edges,start,sub(point,start))
    const recovered = r.native(point)
    if (!finite(recovered) || norm(sub(recovered,target))>eps) throw Error("Room return failed.")
    const end = sign=>r.room(add(w.body.seat,mul(unit(direction),sign*3)))
    const edges = r.edges.map(r.native)
    const frame = enclosure(w.faces.reliable_four,edges)
    result.room = {frame,point,glass,foot:r.foot,inside:r.inside,distance:r.distance,
      seatOffset:r.seatOffset,floorHeight:r.floorHeight,unit:r.unit,edges,
      seat:r.base,eye:r.room(a.eye.origin),chair:r.chair,ruler:[end(-1),end(1)],recovered}
  }
  return result
}

const xyz = p => "[" + p.map(x=>x.toFixed(5)).join(", ") + "]"
export function describe(result,side) {
  const r = result.room
  const incidence = hit=>hit.state+(hit.t===undefined ? "" : " t="+hit.t.toFixed(5))
  const bounds = result.distances
  const reading = [
    side+" target "+xyz(side==="A" ? result.target : result.reciprocal)+" · inverse A "+xyz(result.back),
    "Address "+xyz(result.chosen.uv.map(x=>4*x))+" · "+result.chosen.state+
      (result.pitch===undefined ? "" : " · prepared swing "+result.pitch+"°"),
    "Reliable Wall "+incidence(result.wall)+" · Crossing "+incidence(result.crossing),
    "Registered Eye "+incidence(result.eye)+" · independent Light "+incidence(result.light),
    "Native stock near / far "+result.stock.map(incidence).join(" / ")+" · seated datum "+incidence(result.shifted),
    "Crossing · "+result.legs.join(" → "),
    "Table "+result.table.degrees+"° · native pivot "+xyz(result.table.point)+" · axis "+xyz(result.table.axis),
    "From structural Table · UP BY "+result.tableUp.toFixed(5)+" · OUT BY "+result.tableOut.toFixed(5),
    "Same address on lower square · sacral distance across three poses "+
      Math.min(...bounds).toFixed(5)+" to "+Math.max(...bounds).toFixed(5)
  ]
  if (r) {
    const between = ["boundary","interior"].includes(r.glass.state) && r.glass.t<1
    reading.push("Ordinary Glass "+incidence(r.glass)+(between ? " · intervening surface" : ""),
      "Glass relative to FOUR · "+(r.frame.enclosed?"coplanar and enclosed":r.frame.coplanar?"extends outside":"different plane")+
        " · corner depths "+xyz(r.frame.coordinates.map(p=>p[2])),
      "Chair perpendicular foot "+xyz(r.foot)+" · "+(r.inside?"on Glass":"outside Glass")+
      " · signed distance "+r.distance.toFixed(5)+" "+r.unit,
      "Chair height "+r.floorHeight+" · Seat offset along Chair normal "+r.seatOffset.toFixed(5),
      "Registered Seat "+xyz(r.seat)+" · Eye "+xyz(r.eye)+" · room target "+xyz(r.point)+" "+r.unit,
      "SIX through registered Seat, parallel to ray · "+r.ruler.map(xyz).join(" → "))
  } else reading.push("Ordinary Glass unregistered.")
  return reading.concat("Geometric comparison only. Visibility, Light passage and Table hinge unverified.").join("\n")
}

export function readPanel(panel,seat) {
  const fields = Object.fromEntries(Array.from(panel.querySelectorAll("[data-wall]"),
    el=>[el.dataset.wall,el.value]))
  const selection = {table:fields.table,surface:fields.surface,origin:fields.origin,u:number(fields.u),v:number(fields.v)}
  return sweep(seat,selection,panel.querySelector("input[type=checkbox]").checked ? fields : null)
}
