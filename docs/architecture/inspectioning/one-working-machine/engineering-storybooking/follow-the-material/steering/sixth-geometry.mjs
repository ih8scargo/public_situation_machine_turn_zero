import {add, cross, dot, scale, subtract, unit} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"
import {turnAbout} from "../../../../../../../assets/js/workshop/floatationing/aperture.js"
import {projectAddress} from "./projectioning.mjs"
import {transverseRibbon} from "./reciprocal.mjs"

const tolerance=1e-9
const magnitude=vector=>Math.hypot(...vector)
const samePoint=(left,right)=>left && right && magnitude(subtract(left,right))<=tolerance

export const orderedRelations=Object.freeze([
  "XT TO XT", "XT TOWARD XT", "XT TOWARD YT", "YT TOWARD YT", "YT TOWARD XT",
])

export function r59Stands(geometry) {
  const two=geometry.operating.route.targets[0]
  const three=geometry.operating.route.table.center
  const forward=unit(subtract(three,two))
  const four=add(three,forward)
  const five=add(three,scale(forward,1.5))
  return {
    source:"R59 · diagrams/toybox-movement-4.json#/evidence/stands",
    seat:geometry.operating.datum.seat,
    TWO:{office:"TWO",relation:orderedRelations[2],from:two,toward:three,direction:forward},
    THREE:{office:"Table standing reference",point:three},
    FOUR:{office:"WHERE WITHIN · Oscillationing Airiness Gauge",point:four,measurementLaw:null},
    FIVE:{office:"FIVE",relation:orderedRelations[4],from:five,through:four,toward:three,direction:scale(forward,-1)},
    relations:geometry.operating.orderedRelations,
  }
}

export function upOnePair(geometry) {
  const {datum,route}=geometry.operating
  const table=route.table.center
  const up=subtract(datum.seat,datum.axleFoot)
  const cob=add(table,up)
  const translation=subtract(table,datum.axleFoot)
  return {
    scope:"Computational reciprocal translation of local offices",
    human:{from:datum.axleFoot,toward:datum.seat,up},
    cob:{from:table,toward:cob,up:subtract(cob,table),office:"FOR the next particular UPSTANDING"},
    translation, inverse:scale(translation,-1),
    tableReceiver:{from:route.tableRim,toward:route.cobAtTable},
  }
}

export function tunnelingReadings(projection,term,target,nozzle,turn) {
  if (!projection?.chart) return null
  const {head,tail,chart}=projection
  if (!samePoint(head.point,chart.head) || !samePoint(tail.point,chart.tail) || head.q!==0 || tail.q!==1 ||
      (term && (projection.term!==term.id || projection.material!==term.material || projection.revision!==term.revision)) ||
      (target && projection.pocketing!==target.key)) {
    throw new Error("Sixth Tunneling · changed material, revision, Pocketing or directed addresses")
  }
  const pin=term?.embodiedOrigin ?? nozzle
  const reading=(office,relation,reverse)=>{
    const sign=reverse ? -1 : 1
    const start=reverse ? tail : head
    const end=reverse ? head : tail
    const samples=[0,.25,.5,.75,1].map(q=>{
      const at=projectAddress(chart,reverse ? 1-q : q)
      return {...at,q,sourceQ:at.q,tangent:scale(at.tangent,sign),binormal:scale(at.binormal,sign),
        phase:(q===0 || q===1) ? "vanishing" : (reverse ? "returning" : "visible")}
    })
    return {office,relation,from:start.point,toward:end.point,direction:scale(chart.axis,sign),start,end,samples}
  }
  return {
    material:projection.material,revision:projection.revision,source:projection.source,
    turn:term?.secured?.turn ?? turn ?? target?.turn ?? null,pocketing:projection.pocketing,chart,head,tail,
    purchase:pin?.from ?? null,purchaseReference:pin?.pin ?? null,
    bend:{center:chart.center,point:projectAddress(chart,.5).curved,normal:chart.binormal,law:chart.law},
    terminal:tail,relations:orderedRelations,
    TWO:reading("TWO",orderedRelations[2],false),
    FIVE:reading("FIVE",orderedRelations[4],true),
    scope:"Directed Projectioning of one addressed chart. Mouth visibility landmarks represent Regarding only.",
  }
}

function sectionAtHeight(vertices,height) {
  return vertices.flatMap((from,index)=>{
    const toward=vertices[(index+1)%vertices.length]
    if ((from[1]<height)===(toward[1]<height)) return []
    const t=(height-from[1])/(toward[1]-from[1])
    return [add(from,scale(subtract(toward,from),t))]
  })
}

function radialSeparation(vertices,height,center,radius) {
  const segment=sectionAtHeight(vertices,height)
  if (segment.length!==2) throw Error("Sixth Fold · the finite Square must cut the checked Table elevation")
  const [from,toward]=segment
  const delta=subtract(toward,from)
  const t=Math.min(1,Math.max(0,dot(subtract(center,from),delta)/dot(delta,delta)))
  const nearest=add(from,scale(delta,t))
  return {height,segment,nearest,margin:Math.hypot(nearest[0]-center[0],nearest[2]-center[2])-radius}
}

function idealFold(geometry,origin,model) {
  const {seam}=model
  const vertices=angle=>origin.here.corners.map(point=>turnAbout(point,seam.eye,seam.axis,angle*Math.PI/180))
  const {route,nativePoses}=geometry.operating
  const pan=route.stock["cb:seat"]
  const panVertices=vertices(-15)
  const normal=unit(cross(subtract(panVertices[1],panVertices[0]),subtract(panVertices[3],panVertices[0])))
  const [lo,hi]=pan.bounds
  const distances=[lo[0],hi[0]].flatMap(x=>[lo[1],hi[1]].flatMap(y=>
    [lo[2],hi[2]].map(z=>dot(subtract([x,y,z],panVertices[0]),normal))))
  const signedPlaneRange=[Math.min(...distances),Math.max(...distances)]
  const tableVertices=vertices(-45)
  const {center,radius,top}=route.table
  const bottom=route.stock["cb:table"].bounds[0][1]
  const slices=[bottom,center[1],top].map(height=>radialSeparation(tableVertices,height,center,radius))
  // In the registered transverse chart, each horizontal section spans the same X interval.
  // The nearest X stays fixed while the section Z varies affinely through the stock height.
  const transverse=slices.every(({segment:[a,b]})=>
    Math.abs(a[0]-slices[0].segment[0][0])<=tolerance &&
    Math.abs(b[0]-slices[0].segment[1][0])<=tolerance &&
    Math.abs(a[2]-b[2])<=tolerance)
  if (!transverse) throw Error("Sixth Fold · Table comparison requires the transverse section chart")
  const slope=(slices[2].nearest[2]-slices[0].nearest[2])/(top-bottom)
  const zAlignedHeight=Math.abs(slope)>tolerance ? bottom+(center[2]-slices[0].nearest[2])/slope : null
  const height=zAlignedHeight===null ? bottom : Math.max(bottom,Math.min(top,zAlignedHeight))
  const closest=radialSeparation(tableVertices,height,center,radius)
  const station=nativePoses[24]
  return {
    seam,eye:model.snail.eye,
    here:origin.here,
    pan:{angle:-15,vertices:panVertices,stock:pan,normal,signedPlaneRange,
      separated:signedPlaneRange[0]>0 || signedPlaneRange[1]<0},
    table:{angle:-45,vertices:tableVertices,center,radius,slices,closest,zAlignedHeight,
      radialSeparationAcrossThickness:closest.margin},
    native:{station:station.index,...station.refusal,profile:route.profile},
    scope:"Two ideal HERE orientations. Table margins are radial in horizontal sections.",
  }
}

function bridgeAndTube(geometry) {
  const things=new Map(geometry.composition.things.map(thing=>[thing.id,thing]))
  const {tube}=geometry.motor.composition
  const {route}=geometry.operating
  const [bridgeFrom,bridgeToward]=things.get("bridge").paths[0]
  const bridgeDelta=subtract(bridgeToward,bridgeFrom)
  const cage=tube.receiver.origin
  const sections=tube.course.map(({id,station,point,axis,width,up,vertices})=>({id,station,point,axis,width,up,vertices}))
  const named=(names)=>sections.filter(section=>names.includes(section.id))
  const offices=[
    {name:"Projectioning Crossing", from:tube.source.origin, point:tube.lowCrossing},
    {name:"Gallery Floor",point:route.floor},
    {name:"Gallery Door",point:cage, aperture:things.get("lower-door").paths, scope:"Staging Door with finite mouth, jamb and exit"},
    {name:"CUBICAL Letter Cage",point:cage, basis:tube.receiver.axes, mouth:route.cageMouth,exit:route.cageExit},
    {name:"Mixing Chamber",sections:named(["Mixing · ONWARD","Groundward Selectioning Valve","Mixing · UPSTANDING"])},
    {name:"ONWARD",sections:named(["Mixing · ONWARD","Groundward Selectioning Valve"])},
    {name:"UPSTANDING",sections:named(["Mixing · UPSTANDING"])},
    {name:"RAIL",sections:sections.filter(section=>section.id.startsWith("flick-to-approach-v2/")), ports:route.railJoin},
    {name:"LONGHOUSE",sections:named(["LONGHOUSE receiver"])},
    {name:"Table",from:route.securing.leadingToe,tail:route.securing.trailingToe},
  ]
  return {
    bridge:{from:bridgeFrom,toward:bridgeToward,delta:bridgeDelta,up:bridgeDelta[1],out:bridgeDelta[2]},
    tube:{id:tube.id,source:tube.source,receiver:tube.receiver,projection:tube.projection,
      profile:route.profile,sections,offices,actualCourseAuthorized:route.actualCourseAuthorized,receipt:route.receipt},
    separation:magnitude(subtract(cage,bridgeToward)),
    disposition:"Direct Bridge-to-Cage mating has no governing appointment. Occupied receiving remains YELLOW.",
  }
}

export function inspectSixthGeometry(geometry,origin,theatre,model) {
  const swing=transverseRibbon(geometry)
  const {bar}=origin.references
  const line=point=>[-model.seam.span/2,model.seam.span/2].map(offset=>add(point,scale(bar.axis,offset)))
  return {
    stands:r59Stands(geometry), upOne:upOnePair(geometry), fold:idealFold(geometry,origin,model),
    support:{id:"bar",axis:bar.axis,lower:{center:bar.trial,endpoints:line(bar.trial)},
      upper:{center:bar.alternate,endpoints:line(bar.alternate)},mount:bar.mount,
      deltaToEye:subtract(model.seam.eye,bar.trial), swing,
      stage:theatre.stage.panels, aperture:theatre.stage.aperture,
      office:"Transverse supporting bar · appointed Fold support. Installed hinge and load path YELLOW."},
    passage:bridgeAndTube(geometry),
  }
}
