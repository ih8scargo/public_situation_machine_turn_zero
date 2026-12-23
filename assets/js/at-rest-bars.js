// ROOMING identity is native. Regular slice, physical survey and the two
// proposed head positions stay independent of the camera and the motor.
const sub = (p,q) => p.map((x,i)=>x-q[i])
const dot = (a,b) => a.reduce((s,x,i)=>s+x*b[i],0)
const neg = v => v.map(x=>-x)
const point = p => p.map(x=>x.toFixed(6)).join(", ")
export const across = ([x,y,z]) => [x+3,z+5.02,.4-y]
export const inverse = ([x,y,z]) => [x-3,.4-z,y-5.02]
export const vectorB = ([x,y,z]) => [x,z,-y]

export function lantern(row,table,monitor) {
  const theta = row.regular*Math.PI/180
  const offset = [-3*Math.sin(theta),3,3*Math.cos(theta)]
  const head = ([x,,z]) => [x+offset[0],table[1]+offset[1],z+offset[2]]
  return {id:row.door.id+"/BAR/BUG", T:head(table), W:head(monitor),
    surveyOffset:row.survey-row.regular}
}

// Ordered rectangular surface and strictly forward finite incidence.
// Native directions are rays. Proposed FROM → head comparisons stop at 1.
export function incidence({origin,direction},face,limit=Infinity) {
  if (!face) return "unbound"
  const [a,b,,d] = face
  const u=sub(b,a), v=sub(d,a)
  const n=[u[1]*v[2]-u[2]*v[1],u[2]*v[0]-u[0]*v[2],u[0]*v[1]-u[1]*v[0]]
  const denominator=dot(n,direction)
  if (Math.abs(denominator)<1e-9) return "parallel"
  const t=dot(n,sub(a,origin))/denominator
  if (t<=1e-9 || t>limit+1e-9) return "MISS"
  const delta=sub(origin.map((x,i)=>x+t*direction[i]),a)
  const inside=[u,v].every(axis=>{
    const fraction=dot(delta,axis)/dot(axis,axis)
    return fraction>1e-9 && fraction<1-1e-9
  })
  return inside?"HIT":"MISS"
}

export function describeBug(bug,body,monitor,restep,side,ring) {
  const show = side==="A"?p=>p:across
  const vector = side==="A"?p=>p:vectorB
  const target=bug[ring]
  const [x,y,z]=monitor.faces.A.origin
  const [w,h]=monitor.dimensions
  const pane=[[-1,-1],[1,-1],[1,1],[-1,1]].map(([u,v])=>[x+u*w/2,y+v*h/2,z])
  const receiver=restep?.prepared??restep?.acquired
  const surfaces=[...body.quadrangularHeight.squares,pane,receiver?.plane.corners]
  const hits=(ray,limit)=>surfaces.map(face=>incidence(ray,face,limit)).join(" / ")
  const source = name=>{
    const ray=body[name]
    const direction=sub(target,ray.origin)
    const unit=direction.map(v=>v/Math.hypot(...direction))
    return [
      name.toUpperCase()+" FROM "+point(show(ray.origin)),
      "Native direction "+point(vector(ray.direction)),
      "Native "+hits(ray),
      "Toward Bug "+point(vector(unit)),
      "Return "+point(neg(vector(unit))),
      "Segment "+hits({origin:ray.origin,direction},1)
    ].join("\n")
  }
  return [
    side+" · "+bug.id+" · "+ring+" trial",
    "Foot "+point(show([target[0],body.table[1],target[2]])),
    "T head "+point(show(bug.T)), "W head "+point(show(bug.W)),
    "TOWARD "+point(show(target)),
    "Survey minus slice "+bug.surveyOffset.toFixed(6)+"°",
    "Upper / lower / Monitor / "+(restep?.prepared?"prospect":receiver?"filed FOUR":"no FOUR"),
    source("eye"),source("light"),
    "A inverse "+point(inverse(across(target))),
    "Fixed TABLE Camera "+point(show(body.camera)),
    "EmbodiedRegarding · 0° · monitorPlane. The reverse vector reads the same segment. Physical light and mount unverified."
  ].join("\n")
}
