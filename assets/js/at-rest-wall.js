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
  const signedHit = incidence(face.map(signed),signed(from),resolve(axes,direction))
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
  const ray = result.ray
  const hit = h=>incidence(h)+(h.uv?" · uv "+xyz(h.uv):"")
  if (ray) {
    reading.push("Centered ray · "+ray.source+" · "+ray.pocket,
      xyz(side==="A"?ray.center:ray.centerB)+" → "+xyz(side==="A"?ray.target:ray.b)+" · inverse A "+xyz(ray.back),
      "From Screen · UP BY "+ray.up.toFixed(5)+" · OUT BY "+ray.out.toFixed(5),
      "Eye / Light origin distances from elected line "+xyz(ray.offsets),
      ...(ray.tunnel?["Tunnel segment "+(ray.tunnel.index+1)+" · forward ray gap "+ray.tunnel.gap.toFixed(5)+" · reference only"]:[]),
      ...ray.hits.map(h=>h.name+" · "+hit(h)),
      ray.cob?"Local COB · TURN "+ray.cob.turn+" · "+ray.cob.phase.office+" · carried "+ray.cob.phase.carried+" · pin A "+xyz(ray.cob.pin):"No acquired COB reference",
      "Provisional Turning Sounding Cups · origin Table / receiving sacral reference only",
      ...(ray.cob?.net?.hit ? ["W → civic COB · prospective receiver "+ray.cob.net.receiver+" · t "+ray.cob.net.hit.parameter.toFixed(6)+" · "+(ray.cob.net.hit.parameter<0?"behind":"compare finite bounds")]:[]),
      "NINTH Card face "+ray.cards[9].charts[side]+" · Facet NEXT held for signed SEAM mapping")
  }
  if (result.mobile) {
    const m = result.mobile
    reading.push("Manual mobile · optical center toward elected point",
      ...m.hits.map((h,i)=>["Phone","Wider Glass","Observationary Net"][i]+" · "+hit(h)),
      "Viewing point through phone · "+hit(m.through),m.verdict,
      m.gesture.down
        ? "Monitor DOWN at this point · phone Δuv "+xyz(m.gesture.down)+
          " per Monitor height · UP "+xyz(m.gesture.up)+" · "+m.gesture.direction+" · view only"
        : "Gesture comparison held · "+m.gesture.reason)
  }
  return reading.concat("Geometric comparison only. Visibility, Light passage and Table hinge unverified.").join("\n")
}

export function readPanel(panel,seat) {
  const fields = Object.fromEntries(Array.from(panel.querySelectorAll("[data-wall]"),
    el=>[el.dataset.wall,el.value]))
  const selection = {table:fields.table,surface:fields.surface,origin:fields.origin,u:number(fields.u),v:number(fields.v)}
  const local = panel.querySelector("input[type=checkbox]").checked
  const result = sweep(seat,selection,local ? fields : null)
  const w = seat.wall
  if (fields.aim) {
    result.ray = roundabout(w,fields,result.target)
    result.ray.source = fields.anchor==="issuing" ? "civic-registration.json#/cross · W" : w.screen_source
    result.ray.cob = w.cob
    result.ray.cards = w.cards
    result.ray.pocket = seat.reference.pocket
  }
  if (local && fields.mobile) {
    if (!result.ray) throw Error("Choose a centered ray for mobile comparison.")
    result.mobile = mobile(w,fields,result.ray.target)
  }
  return result
}

// Native A is the input frame. Project back through the reciprocal chart
// before accepting a target. The signed angle is a choice, never a Motor step.
export function roundabout(w,input,address) {
  const face = w.faces.reliable_four
  const [right,down,forward] = basis(sub(face[1],face[0]),sub(face[3],face[0]))
  const center = input.anchor==="issuing" ? w.seating.issuing : w.screen
  if (norm(sub(at(face,.5,.5),w.screen))>eps) throw Error("Screen registration changed.")
  let target
  if (input.aim==="polar") {
    const angle = (number(input.angle)%360)*Math.PI/180
    const elevation = number(input.elevation)
    const depth = number(input.depth)
    if (depth<=eps || Math.abs(elevation)>90) throw Error("Choose positive depth and elevation within ±90°.")
    const tilt = elevation*Math.PI/180
    const horizontal = add(mul(forward,Math.cos(angle)),mul(right,Math.sin(angle)))
    target = add(center,mul(sub(mul(horizontal,Math.cos(tilt)),mul(down,Math.sin(tilt))),depth))
  } else if (input.aim==="point") target = vector(input.point)
  else if (input.aim==="address") target = address
  else if (input.aim==="two") target = w.seating.eye
  else if (input.aim==="civic") target = w.seating.civic
  else if (input.aim==="pin" && w.cob?.pin) target = w.cob.pin
  else throw Error("No acquired COB pin for this source. Choose a free target.")
  const direction = sub(target,center)
  if (!finite(direction) || norm(direction)<=eps) throw Error("Choose a target distinct from the Screen center.")
  const {origin,axes} = w.reciprocal
  const sign = p=>add(origin,resolve(axes,p))
  const back = add(center,project(axes,resolve(axes,direction)))
  if (!finite(back) || norm(sub(back,target))>eps) throw Error("Roundabout inverse failed.")
  const faces = {...w.faces,crossing:w.crossing.corners,here:w.here,staging:w.staging,...w.tamping}
  for (const p of w.poses) {
    faces["lower "+p.degrees] = p.lower
    faces["upper "+p.degrees] = p.upper
  }
  for (const square of w.seating?.binding.squares ?? []) faces[square.id]=square.original
  if (w.cage) faces.letter_cage = w.cage
  Object.assign(faces,w.doors)
  if (w.cob) faces.seventh = w.cob.reference
  const hits = Object.entries(faces).map(([name,corners])=>{
    const alternate = corners.map(sign)
    const h = incidence(corners,center,direction)
    const other = incidence(alternate,sign(center),resolve(axes,direction))
    // A grazing comparison is local to one face. Preserve the elected ray
    // and all other faces even when this hit is too remote to locate.
    const residual = (f,r)=>norm(sub(at(f,...r.uv),r.point))
    const normal = unit(cross(sub(corners[1],corners[0]),sub(corners[3],corners[0])))
    const conditioning = Math.abs(dot(normal,unit(direction)))
    if (!!h.uv!==!!other.uv || (h.uv && (conditioning<1e-6 ||
        norm(sub(h.uv,other.uv))>eps || Math.abs(h.t-other.t)>eps ||
        residual(corners,h)>eps || residual(alternate,other)>eps ||
        norm(sub(sign(h.point),other.point))>eps)))
      return {name,state:"indeterminate face · grazing or unstable inverse"}
    return {name,...h}
  })
  const {across:x,up:y,out:z} = w.axes
  const det = dot(x,cross(y,z))
  if (Math.abs(det)<=eps) throw Error("No signed OAG basis.")
  const line = unit(direction)
  const offsets = [w.rays.eye,w.rays.light].map(ray=>norm(cross(sub(ray.origin,center),line)))
  const tunnel = w.tunnel && closestCourse(center,line,w.tunnel)
  return {center,target,back,tunnel,b:sign(target),centerB:sign(center),hits,offsets,
    up:dot(direction,cross(z,x))/det,out:dot(direction,cross(x,y))/det}
}

// A separate finite Net, phone and optical center. No sensor or storage.
function rectangle(input,key) {
  const [x,y] = basis(vector(input[key+"X"]),vector(input[key+"Y"]))
  const c = vector(input[key]), width = number(input[key+"W"]), height = number(input[key+"H"])
  if (Math.min(width,height)<=eps) throw Error("Use positive phone and Net dimensions.")
  return [[-1,-1],[1,-1],[1,1],[-1,1]].map(([u,v])=>add(c,add(mul(x,u*width/2),mul(y,v*height/2))))
}

// Differentiate the Eye ray through the elected Monitor point onto the
// held phone. Both rectangles use right/up UV. No swipe is dispatched.
export function gestureBearing(eye,point,glass,phone) {
  const ray = sub(point,eye)
  const monitor = incidence(glass,eye,ray), near = incidence(phone,eye,ray)
  if (monitor.state!=="interior" || near.state!=="interior" ||
      monitor.t>1+eps || near.t>=monitor.t-eps)
    return {reason:"need distinct interior Eye → phone → Monitor → target intersections"}

  const normal = unit(cross(sub(phone[1],phone[0]),sub(phone[3],phone[0])))
  const down = sub(glass[0],glass[3])
  const tangent = sub(down,mul(ray,dot(normal,down)/dot(normal,ray)))
  const delta = [1,3].map(i=>{
    const axis = sub(phone[i],phone[0])
    return near.t/monitor.t * dot(tangent,axis)/dot(axis,axis)
  })
  if (!finite(delta) || Math.hypot(...delta)<=eps) return {reason:"unresolved direction"}
  const [u,v] = delta
  const direction = Math.abs(u)>eps ? "lateral component · no vertical mapping" :
    v<0 ? "phone DOWN" : "phone UP"
  return {down:delta,up:delta.map(x=>-x),direction,phone:near.uv,monitor:monitor.uv}
}

export function mobile(w,input,target) {
  const room = registerRoom(input,w.body.seat)
  const screen = rectangle(input,"phone"), net = rectangle(input,"net")
  const camera = vector(input.optical), point = room.room(target)
  const direction = sub(point,camera)
  if (!finite(direction) || norm(direction)<=eps || norm(sub(room.native(point),target))>eps)
    throw Error("No unique mobile depth. Re-elect pose and target.")
  const eye = vector(input.viewer)
  const hits = [screen,room.edges,net].map(face=>incidence(face,camera,direction))
  const through = incidence(screen,eye,sub(point,eye))
  const within = h=>h.state==="interior" && h.t<=1+eps
  const pin = w.cob?.pin
  let verdict = "Regard only"
  if (input.mobile==="catch") {
    if (!pin || input.aim!=="pin") verdict="Refused · elect an acquired local COB pin"
    else if (norm(sub(pin,target))>eps) verdict="Refused · changed COB target"
    else if (!within(hits[2])) verdict="Refused · outside receiving Net"
    else if (!within(through) || !within(hits[1])) verdict="Refused · check Eye through phone and optical line through Glass"
    else verdict="Registered COB pin reference only · CATCH held for occupied body and optical clearance"
  }
  return {screen:screen.map(room.native),net:net.map(room.native),camera:room.native(camera),
    eye:room.native(eye),through,hits,verdict,gesture:gestureBearing(eye,point,room.edges,screen)}
}

// Minimize over a forward ray and each closed polyline segment. The minimum
// lies at an endpoint, the ray origin, or the interior perpendicular.
export function closestCourse(origin,line,path) {
  const n = unit(line)
  const reject = v=>sub(v,mul(n,dot(n,v)))
  let best
  for(let i=0;i+1<path.length;i++) {
    const a = path[i], v = sub(path[i+1],a), offset = sub(origin,a)
    const normal = reject(v)
    const choices = [0,1]
    if (norm(v)>eps) choices.push(dot(offset,v)/dot(v,v))
    if (norm(normal)>eps) choices.push(dot(reject(offset),normal)/dot(normal,normal))
    for (const s of choices) {
      if (s<0 || s>1) continue
      const point = add(a,mul(v,s))
      const t = Math.max(0,dot(n,sub(point,origin)))
      const foot = add(origin,mul(n,t)), gap = norm(sub(point,foot))
      if (!best || gap<best.gap) best = {point,foot,gap,index:i,t,s}
    }
  }
  return best
}
