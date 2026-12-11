export const plus = (a,b) => a.map((x,i)=>x+b[i])
export const minus = (a,b) => a.map((x,i)=>x-b[i])
export const times = (a,k) => a.map(x=>x*k)
export const dot = (a,b) => a.reduce((sum,x,i)=>sum+x*b[i],0)
export const cross = ([x,y,z],[u,v,w]) => [y*w-z*v,z*u-x*w,x*v-y*u]
export const length = v => Math.hypot(...v)
export const unit = v => times(v,1/length(v))
export const radians = angle => angle*Math.PI/180

export function chartPoint(point,chart,side,inverse=false) {
  if (side === "A") return point.slice()
  if (inverse) {
    const offset = minus(point,chart.table)
    return plus(chart.native,chart.basis.map(axis=>dot(axis,offset)))
  }
  const offset = minus(point,chart.native)
  return chart.basis.reduce((out,axis,i)=>plus(out,times(axis,offset[i])),chart.table)
}

export function frameFor(native,card) {
  const center = native.elected[card]
  const towardHere = unit(minus(native.seated_eye,center))
  const xt = native.xt.axis
  const transverse = unit(minus(xt,times(towardHere,dot(xt,towardHere))))
  return {center,towardHere,transverse,normal:cross(towardHere,transverse),xt,radius:native.half}
}

export function atAngle(frame,angle) {
  const theta = radians(angle)
  const radial = plus(times(frame.towardHere,Math.cos(theta)),times(frame.transverse,Math.sin(theta)))
  return {
    point:plus(frame.center,times(radial,frame.radius)),
    radial,
    tangent:plus(times(frame.towardHere,-Math.sin(theta)),times(frame.transverse,Math.cos(theta)))
  }
}

export const opening = () => ({
  card:1, side:"A", materialFace:"front", underside:false, overlay:true,
  held:false, angle:0, direction:1, beyond:.08, developed:0, directed:0, preceding:null
})

export function move(state,angle) {
  if (!state.held || !Number.isFinite(angle) || Math.abs(angle)>180) return state
  const interval = radians(angle-state.angle)*.5
  return {...state,angle,developed:state.developed+Math.abs(interval),directed:state.directed+interval}
}

export function elect(native,state,card) {
  if (card===state.card || !(card in native.elected)) return state
  const frame = frameFor(native,state.card)
  const source = native.cards[state.card][state.side.toLowerCase()].id
  const point = atAngle(frame,state.angle).point
  const preceding = {card:state.card,side:state.side,angle:state.angle,source,center:frame.center,
    point,directed:state.directed,developed:state.developed}
  return {...state,card,preceding,angle:0,held:false,developed:0,directed:0,underside:false}
}

export function signPoint(frame,angle,height) {
  return plus(atAngle(frame,angle).point,times(frame.normal,height))
}

export function sphereClearance(point,radius,[low,high]) {
  const separation = point.map((value,i)=>Math.max(low[i]-value,value-high[i],0))
  return length(separation)-radius
}
