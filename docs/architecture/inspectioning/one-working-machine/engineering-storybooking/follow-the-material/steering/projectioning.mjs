import {add,cross,dot,scale,subtract,unit} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"

const quarter=Math.PI/4
const epsilon=1e-9
const point=value=>Array.isArray(value) && value.length===3 && value.every(Number.isFinite)
const magnitude=value=>Math.hypot(...value)
const close=(a,b)=>Math.abs(a-b)<=epsilon
const admitted=(value,limit)=>Number.isFinite(value) && Math.abs(value)<=limit+epsilon

export const projectioningLaw="CI-139 · directed quarter-circle/1"

export function quarterProjection(head,tail,transverse,sign=1) {
  if (![head,tail,transverse].every(point) || ![-1,1].includes(sign)) throw Error("CI-139 · invalid directed chart")
  const chord=subtract(tail,head)
  const length=magnitude(chord)
  if (length<=epsilon) return null
  const axis=scale(chord,1/length)
  if (!close(magnitude(transverse),1) || !close(dot(axis,transverse),0))
    throw Error("CI-139 · transverse basis must be unit and perpendicular")
  const across=scale(transverse,sign)
  const binormal=cross(axis,across)
  const radius=length/Math.SQRT2
  const halfway=add(head,scale(chord,.5))
  const center=add(halfway,scale(across,-length/2))
  return {law:projectioningLaw,head,tail,axis,across,binormal,center,halfway,length,radius,
    sweep:2*quarter,developed:radius*2*quarter,deviation:sign*length/2*Math.tan(Math.PI/8),sign}
}

function address(q) {
  if (!Number.isFinite(q) || q<0 || q>1) throw Error("CI-139 · address outside ZERO TO ONE")
  return quarter*(1-2*q)
}

export function projectAddress(chart,q) {
  const beta=address(q)
  const x=chart.radius*(Math.sin(quarter)-Math.sin(beta))
  const y=chart.radius*(Math.cos(beta)-Math.cos(quarter))
  const straight=add(chart.head,scale(subtract(chart.tail,chart.head),q))
  const curved=q===0 ? chart.head : q===1 ? chart.tail : add(chart.head,add(scale(chart.axis,x),scale(chart.across,y)))
  return {q,straight,curved,difference:subtract(curved,straight),
    tangent:add(scale(chart.axis,Math.cos(beta)),scale(chart.across,Math.sin(beta))),
    radial:add(scale(chart.axis,-Math.sin(beta)),scale(chart.across,Math.cos(beta))),binormal:chart.binormal}
}

export function finiteSection(chart,profile,q,u,v) {
  // A section extending to the circle center has a non-injective inward radial chart.
  if (profile[1]>=chart.radius-epsilon || !admitted(u,profile[0]) || !admitted(v,profile[1])) return null
  const {curved,binormal,radial}=projectAddress(chart,q)
  return add(curved,add(scale(binormal,u),scale(radial,v)))
}

export function recoverSection(chart,profile,world) {
  if (!point(world) || profile[1]>=chart.radius-epsilon) return null
  const offset=subtract(world,chart.center)
  const x=dot(offset,chart.axis), y=dot(offset,chart.across)
  const radius=magnitude([x,y])
  if (radius<=epsilon) return null
  const q=(quarter-Math.atan2(-x,y))/(2*quarter)
  const u=dot(offset,chart.binormal),v=radius-chart.radius
  if (q < -epsilon || q > 1+epsilon || !admitted(u,profile[0]) || !admitted(v,profile[1])) return null
  return {q:Math.max(0,Math.min(1,q)),u,v}
}

export function signedTransverse(head,tail,up) {
  const axis=unit(subtract(tail,head))
  return unit(subtract(up,scale(axis,dot(up,axis))))
}

export function calibratedSquare({left,top,side,ux=[1,0],uy=[0,-1]}) {
  if (![left,top,side].every(Number.isFinite) || side<=0 || ux.join()!=="1,0" || uy.join()!=="0,-1")
    throw Error("CI-142 · unauthorized display basis or reversed direction")
  return {
    forward:([u,v])=>[left+side*u,top+side*(1-v)],
    reciprocal:([x,y])=>[(x-left)/side,1-(y-top)/side],
    origin:[left,top+side],side,ux,uy,
  }
}
