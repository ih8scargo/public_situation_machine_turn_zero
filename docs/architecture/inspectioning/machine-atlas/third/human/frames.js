export const fromOffice = Object.freeze({
  A:"Groundward Selectioning toward a WEDGING and Gallery Door. Outer Tunnel edge required. Table THREE OVER ACROSS.",
  B:"Pocketing Selectioning THROUGH the COB and qualified RE-STEP changes consequential FROM. Inner Tunnel edge and Gallery Door behind the Human are required. Table ONE-AND-A-HALF HERE and ONE-AND-A-HALF OVER ACROSS.",
})

export const distance = (a,b) => Math.hypot(...a.map((v,i)=>v-b[i]))
export const radians = degrees => degrees*Math.PI/180
const add = (a,b) => a.map((v,i)=>v+b[i])
const diff = (a,b) => a.map((v,i)=>v-b[i])
const map = (points,fn) => Object.fromEntries(Object.entries(points).map(([k,p])=>[k,fn(p,k)]))

export function yaw([x,y,z], degrees) {
  const a=radians(degrees), c=Math.cos(a), s=Math.sin(a)
  return [c*x+s*z,y,-s*x+c*z]
}
export function pitch([x,y,z], degrees) {
  const a=radians(degrees), c=Math.cos(a), s=Math.sin(a)
  return [x,c*y+s*z,-s*y+c*z]
}
export function around(point,origin,rotation) {
  return add(origin,rotation(diff(point,origin)))
}
const rotatesWithHead = key => /^(head|mouth|eye|[LR](ear|eye))$/i.test(key)

export function apparatus(body,seat,condition,seatedYaw,headYaw,headPitch) {
  // B reverses heading for a comparison at the same proxy datum. Actual relocation is unknown.
  const heading=condition==="B"?180:0
  const bodyTurn = vector => yaw(vector,heading+seatedYaw)
  const headTurn = vector => yaw(pitch(vector,headPitch),headYaw)
  const landmarks=map(body.landmarks,(p,key)=>{
    const local=rotatesWithHead(key)?around(p,body.landmarks.neck,headTurn):p
    return around(local,seat,bodyTurn)
  })
  const ray=bodyTurn(headTurn([0,0,1]))
  const patches=Object.values(body.contactPatches).map(corners=>corners.map(p=>around(p,seat,bodyTurn)))
  return {heading,landmarks,ray,patches,seatedUp:bodyTurn([0,1,0]),seatedOrigin:seat,
    measuredTranslation:null, consequentialActionPerformed:false}
}

export function halfExtent(fourBounds,bridgeTarget,monitorBounds,portalBounds) {
  const z=2
  const center=(fourBounds[0][z]+fourBounds[1][z])/2
  const four=[center-2,center+2], three=[center-1.5,center+1.5]
  const monitor=(monitorBounds[0][z]+monitorBounds[1][z])/2
  const gap=[bridgeTarget[z],monitor]
  const throat=portalBounds.map(point=>point[z])
  return {four,three,bands:[[four[0],three[0]],[three[1],four[1]]],gap,throat,
    gapSize:gap[1]-gap[0],closestZ:gap[0]-throat[1]}
}

export function doorBearing(eye,forward,target) {
  const [x,,z]=diff(target,eye)
  const horizontal=Math.hypot(x,z)
  return horizontal ? (x*forward[0]+z*forward[2])/horizontal : null
}
export const endpoint = (origin,vector,length) => add(origin,vector.map(v=>v*length))
