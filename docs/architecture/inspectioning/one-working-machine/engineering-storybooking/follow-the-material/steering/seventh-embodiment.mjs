import {add,cross,dot,scale,subtract,unit} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"
import {turnAbout} from "../../../../../../../assets/js/workshop/floatationing/aperture.js"
import {registeredTableCamera} from "../../../../../constitutional-invariants/origin-registration.mjs"

const axes=[[1,0,0],[0,1,0],[0,0,1]]
const zero=[0,0,0]
const radians=degrees=>degrees*Math.PI/180
const degrees=angle=>angle*180/Math.PI
const norm=vector=>Math.hypot(...vector)
const distance=(from,toward)=>norm(subtract(toward,from))
const midpoint=(left,right)=>scale(add(left,right),.5)
const close=(a,b)=>distance(a,b)<1e-8
const inverse=(frame,point)=>frame.basis.map(axis=>dot(subtract(point,frame.origin),axis))
const apply=(frame,coordinate)=>frame.basis.reduce((point,axis,i)=>add(point,scale(axis,coordinate[i])),frame.origin)
const sectionFrame=({id,center,u,v,n})=>({id,origin:center,basis:[u,v,n]})
const transfer=(from,toward,point)=>apply(toward,inverse(from,point))

export const bodySourceRegistration=Object.freeze({
  path:"docs/architecture/inspectioning/machine-atlas/third/human/body-witness.json",
  revision:"21eb2f57cf57fb39f92441b6f63052ef894249d2",
  sha256:"c4c32ae9f88a1e82707e33a7b7aed35dd0996366b982df7fc32e66c51cc4cc12",
})

export async function loadSeventhEmbodiment() {
  const url=new URL("../../../../machine-atlas/third/human/body-witness.json",import.meta.url)
  const response=await fetch(url)
  if (!response.ok) throw Error("The registered embodied source could not be read.")
  const bytes=await response.arrayBuffer()
  const digest=[...new Uint8Array(await crypto.subtle.digest("SHA-256",bytes))]
    .map(byte=>byte.toString(16).padStart(2,"0")).join("")
  if (digest!==bodySourceRegistration.sha256) throw Error("Seventh embodies only the exact inherited BODY witness.")
  return JSON.parse(new TextDecoder().decode(bytes))
}

function conjointBody(geometry,origin,source,hip,head) {
  const {landmarks}=source
  if (!close(landmarks.hip,geometry.operating.datum.sacral) ||
      !close(landmarks.eye,geometry.atlas.eye) ||
      !close(landmarks.Lear,geometry.operating.datum.ear[0]) ||
      !close(landmarks.Rear,geometry.operating.datum.ear[1])) {
    throw Error("Seventh requires the native anatomical landmarks and independent seated references.")
  }
  const sacral=origin.sacral
  const bodyTurn=point=>turnAbout(point,sacral,axes[1],radians(hip))
  const basis=axes.map(axis=>turnAbout(axis,zero,axes[1],radians(hip)))
  const neck=bodyTurn(landmarks.neck)
  const transverse=unit(subtract(bodyTurn(landmarks.Lear),bodyTurn(landmarks.Rear)))
  const headTurn=point=>turnAbout(bodyTurn(point),neck,transverse,-radians(head))
  const headNames=new Set(["head","mouth","eye","Leye","Reye","Lear","Rear"])
  const placed=Object.fromEntries(Object.entries(landmarks).map(([key,point])=>[
    key,headNames.has(key)?headTurn(point):bodyTurn(point),
  ]))
  const {Lear,Rear,Lhip,Rhip,eye}=placed
  const headDirection=turnAbout(basis[2],zero,transverse,-radians(head))
  return {
    id:"CI-013/014/015",source:bodySourceRegistration,scope:"seated signed body comparison",
    seat:origin.seat,sacral,basis,hipCenter:placed.hip,hips:{left:Lhip,right:Rhip},
    hipInSacralChart:inverse({origin:sacral,basis},placed.hip),
    hipDistance:distance(Lhip,Rhip),neck,landmarks:placed,
    head:{center:placed.head,bar:[Rear,Lear],forward:headDirection,mouth:placed.mouth,
      eye,origin:"native forward axis carried through transverse Head comparator",measuredNoseBridge:null},
    regarding:{id:"CI-015/038 · Human Regarding Ray",origin:eye,direction:headDirection},
    standingBearing:{origin:sacral,direction:basis[2]},
    legacyPivot:geometry.operating.datum.sacral,
  }
}

function signedCollar(geometry,thing,sacral,retainedTerm) {
  const cloth=thing("sail")
  const purchases=cloth.paths[0].slice(0,4)
  const [first,second,third,fourth]=purchases
  const clothCenter=midpoint(midpoint(first,third),midpoint(second,fourth))
  const u=unit(subtract(second,first)),v=unit(subtract(fourth,first)),n=unit(cross(u,v))
  const direction=unit(subtract(clothCenter,sacral))
  const incidence=dot(direction,n)
  const parameter=dot(subtract(first,sacral),n)/incidence
  const toward=add(sacral,scale(direction,parameter))
  if (!close(toward,clothCenter) || parameter<=0 || incidence>=0) {
    throw Error("Seventh Collar misses the originating purchase or the ordered Cloth plane.")
  }
  const placement=retainedTerm?.secured?.placement
  const impression=retainedTerm?.originatingImpression?.at(-1) ?? retainedTerm?.impressions?.at(-1)
  return {
    id:"CI-023/025 · JANUSITE Collar THROUGH the sacral PITTONING and the Sail Cloth",
    origin:sacral,direction,toward,parameter,incidence,
    pitchDegrees:degrees(Math.asin(direction[1])),
    cloth:{id:"AI:sail",purchases,origin:clothCenter,basis:[u,v,n],scope:cloth.standing},
    previousInkwellCollar:{id:"AI:collar",origin:geometry.joints.needle.inkwell,geometry:thing("collar").paths},
    rearCup:{id:"AI:cup",origin:thing("cup").anchor,retainedPurchase:geometry.motor.composition.voice.retainedPurchase},
    retained:placement?{term:retainedTerm.id,material:retainedTerm.material,source:retainedTerm.source.id,
      revision:retainedTerm.revision,turn:retainedTerm.secured.turn,originatingPurchase:retainedTerm.embodiedOrigin?.from,
      placement,signedPurchase:impression?.collar ?? impression?.transfer?.particularPurchase ?? null}:null,
    scope:"PRETEND center-incidence comparison · finite mounted Collar profile and Cloth load response YELLOW",
  }
}

function inheritedIllumination(geometry,thing,apertureTurn) {
  const sections=geometry.atlas.reinspection.aperture.sections
  const antecedent=sectionFrame(sections[0])
  const target=sections.find(section=>section.angle===apertureTurn)
  if (!target) throw Error("Choose an inherited aperture particularization.")
  const aperture=sectionFrame(target)
  const shoulder=thing("staging-projection")
  const archivedRay=thing("illumination-ray").paths[0]
  const length=distance(...archivedRay)
  // The earlier common-azimuth OUT bearing reads .5/+sqrt(.5)/.5 at 45 degrees.
  const localDirection=[.5,Math.SQRT1_2,.5]
  const rayOrigin=transfer(antecedent,aperture,shoulder.frame.origin)
  const direction=aperture.basis.reduce((sum,axis,i)=>add(sum,scale(axis,localDirection[i])),zero)
  const toward=add(rayOrigin,scale(direction,length))
  return {
    id:"CI-037 · THIS ONE PRETEND PROJECTIONING-ER THING",source:"AI:staging-projection",
    origin:rayOrigin,toward,direction,aperture,antecedent,apertureTurn,
    localDirection,localPosition:inverse(aperture,rayOrigin),
    reciprocalOrigin:transfer(aperture,antecedent,rayOrigin),
    inauguralElevation:degrees(Math.asin(localDirection[1])),cubicElevation:degrees(Math.asin(1/Math.sqrt(3))),
    historicalRay:archivedRay,scope:"aperture-relative OUT Bearing comparison · mounted incidence YELLOW",
  }
}

function authoredReach(geometry,origin,thing,source,term,currentProjection) {
  const motor=geometry.motor.composition
  const {needle,exchange}=geometry.joints
  const voice=thing("voice")
  const floor=thing("gallery-floor")
  const door=thing("gallery-door")
  const extension=[motor.eye,motor.near.origin]
  const point=thing("pointing")
  const placement=term?.secured?.placement ?? currentProjection ?? term?.localProjection
  return {
    id:"CI-072/076 · HERE-side reach",
    seatedFrom:origin.seat,originatingPurchase:origin.sacral,
    pointing:{id:"AI:pointing",witness:point.paths,extent:distance(...extension),from:extension[0],
      toward:extension[1],direction:unit(subtract(extension[1],extension[0])),
      reciprocal:extension.toReversed(),office:"Motor's registered finite pointing extent from the original held reference"},
    perpendicular:{here:origin.here,next:origin.next,slate:door.frame,groundwardFloor:floor.frame,
      signedDot:dot(origin.here.basis[2],origin.next.basis[2])},
    voice:{id:"AI:voice",name:voice.name,paths:voice.paths,origin:voice.anchor,options:motor.voice.capacities,
      mount:null},
    inkwell:{id:"AI:inkwell",origin:needle.inkwell,office:"STAGING FOR STAGING"},
    needle:{id:"AI:needle",geometry:needle.retained,extent:needle.retainedBearing.length,
      commonBoreOffset:needle.hubOffset},
    floor:{id:"AI:gallery-floor",origin:exchange.floor.origin,basis:floor.frame.axes},
    door:{id:"AI:gallery-door",origin:exchange.door.origin,basis:door.frame.axes},
    receivingCage:{id:"AI:cage",origin:motor.tube.receiver.origin},
    material:term?{source:term.source?.id,revision:term.revision,material:term.material,term:term.id,
      input:term.lastInput??null,address:term.extent?.pointer,placedExtent:term.extent?.length,
      projectedChord:placement?.chart?.length??null,developed:placement?.chart?.developed??null}:null,
    bodilyReach:{source:bodySourceRegistration.path,heldNeedle:source.hands["grip to held Needle"],
      storedNeedle:source.hands["grip to Needle storage"],loadedFit:null},
    cobTraversaling:{source:"motor-witness.json#/composition/tube/cob",acquisition:null},
    shelfFit:null,
  }
}

export function seventhEmbodiment(geometry,origin,source,{hip=0,head=0,apertureTurn=0,term=null,retainedTerm=null,projection=null}={}) {
  if (![-10,0,10].includes(hip) || ![-15,0,15].includes(head)) {
    throw Error("Choose a seated or Head Regarding comparison.")
  }
  const thing=id=>geometry.composition.things.find(entry=>entry.id===id)
  const body=conjointBody(geometry,origin,source,hip,head)
  const collar=signedCollar(geometry,thing,body.sacral,retainedTerm??term)
  const illumination=inheritedIllumination(geometry,thing,apertureTurn)
  const reach=authoredReach(geometry,origin,thing,source,term,projection)
  const {tube}=geometry.motor.composition
  const bridge=thing("bridge").paths[0]
  const {aperture}=illumination
  const halfSpan=geometry.atlas.reinspection.aperture.faceHalfSpan
  const apertureOutline=[[-1,-1],[1,-1],[1,1],[-1,1],[-1,-1]]
    .map(([u,v])=>apply(aperture,[u*halfSpan,v*halfSpan,0]))
  const anatomies=source.segments.map(([,from,toward])=>[body.landmarks[from],body.landmarks[toward]])
  const finiteRegard=thing("human-bearing").paths[0]
  const {regarding}=body
  const ray=[regarding.origin,add(regarding.origin,scale(regarding.direction,distance(...finiteRegard)))]
  const paths=[
    ...anatomies.map((points,i)=>({id:"body/"+i,role:"body",points})),
    {id:"hip-bar",role:"body",points:[body.hips.right,body.hips.left]},
    {id:"sacral-purchase",role:"body",points:[body.sacral,body.hipCenter]},
    {id:"head-bar",role:"body",points:body.head.bar},
    {id:"human-regarding",role:"regarding",points:ray},
    {id:"collar-through-cloth",role:"collar",points:[collar.origin,collar.toward]},
    {id:"cloth-purchases",role:"collar",points:[...collar.cloth.purchases,collar.cloth.purchases[0]]},
    {id:"aperture-relative-illumination",role:"illumination",points:[illumination.origin,illumination.toward]},
    {id:"here-side-pointing",role:"reach",points:[reach.pointing.from,reach.pointing.toward]},
    {id:"voicing-boxing",role:"reach",points:reach.voice.paths[0]},
    {id:"quilling-stitching-needle",role:"reach",points:reach.needle.geometry},
    {id:"here-reference-square",role:"aperture",points:[...origin.here.corners,origin.here.corners[0]]},
    {id:"next-reference-square",role:"aperture",points:[...origin.next.corners,origin.next.corners[0]]},
    {id:"inherited-aperture",role:"aperture",points:apertureOutline},
    {id:"bridge-approach",role:"reach",points:bridge},
    {id:"gallery-floor",role:"reach",points:thing("gallery-floor").paths[0]},
    {id:"gallery-door",role:"reach",points:thing("gallery-door").paths[0]},
  ]
  return {
    body,collar,illumination,reach,paths,
    bridgeTube:{id:tube.id,bridge,cage:tube.receiver.origin,gap:distance(bridge[1],tube.receiver.origin),
      projectioningSource:tube.projection,occupiedSections:tube.course.map(section=>section.id),
      directCoMating:false,nativeRefusal:geometry.operating.nativePoses[24].refusal},
    mainProjectioning:{id:"AI:main-projection",origin:thing("main-projection").anchor},
    snailHouseEye:{id:"CI-131",origin:midpoint(...origin.seam.projected)},
    tableCamera:registeredTableCamera(geometry),actualTerrestrialComputer:{id:"CI-093",scope:"ordinary browser Presentationing"},
    authorized:false,receipt:null,actualAcquisitionDelta:0,
  }
}
