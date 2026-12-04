import {add,dot,scale,subtract,unit} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"
import {footingTable} from "./registration.mjs"

const worldUp=[0,1,0]
const bounds=[[-1,-1],[1,-1],[1,1],[-1,1]]
const length=vector=>Math.hypot(...vector)
const mix=(a,b,t)=>add(a,scale(subtract(b,a),t))
const coordinates=(point,center,basis)=>basis.map(axis=>dot(subtract(point,center),axis))
const pointAt=(center,basis,address)=>basis.reduce((point,axis,index)=>add(point,scale(axis,address[index] ?? 0)),center)
const corners=(center,basis,half)=>bounds.map(([u,v])=>pointAt(center,basis,[u*half,v*half]))
const close=path=>[...path,path[0]]

function square(id,source,revision,center,basis,width,office) {
  return {id,source,revision,center,basis,width,corners:corners(center,basis,width/2),office}
}

function floor(id,source,center,basis,path,common) {
  return {id,source,center,basis,path,sharedOrigin:common.center,tableAddress:coordinates(center,common.center,common.basis)}
}

function nativeThing(geometry,reference) {
  const shape=geometry.composition.things.find(thing=>thing.id==="chair")
  const {anchor,paths}=shape
  const lower=anchor.map((_,i)=>Math.min(...paths.flat().map(point=>point[i])))
  const upper=anchor.map((_,i)=>Math.max(...paths.flat().map(point=>point[i])))
  const center=mix(lower,upper,.5)
  const y=geometry.operating.datum.nativeGroundY
  return {id:shape.id,name:"C-H-A-I-R",source:"composition.json#/things/id=chair",
    revision:geometry.composition.revision,anchor,center,paths,lower,upper,orientation:[[1,0,0],worldUp,[0,0,1]],
    support:{id:reference.id,fromZERO:reference.from,datum:[anchor[0],y,anchor[2]],
      local:coordinates(anchor,reference.from,reference.basis),
      source:"operative Groundward relation of the unchanged source · installed support YELLOW"}}
}

function seamAddress({string},chartZ) {
  const distance=[0]
  for (let index=1;index<string.length;index++)
    distance.push(distance[index-1]+length(subtract(string[index],string[index-1])))
  const index=string.findIndex((a,i)=>i<string.length-1 && (a[2]-chartZ)*(string[i+1][2]-chartZ)<0)
  if (index===-1) throw Error("Missing inherited signed SEAM crossing")
  const a=string[index],b=string[index+1]
  const fraction=(chartZ-a[2])/(b[2]-a[2])
  const prefix=distance[index]+fraction*(distance[index+1]-distance[index])
  const total=distance.at(-1)
  return {source:"joints-witness.json#/seam/string",path:string,chartZ,index,fraction,point:mix(a,b,fraction),prefix,
    remaining:total-prefix,total}
}

export function eighthGeometry(geometry,origin,theatre) {
  const {composition,operating,motor,joints,room}=geometry
  const native=id=>composition.things.find(thing=>thing.id===id)
  const human=motor.composition
  const common={id:"AI:table",center:human.table.center,basis:native("table").frame.axes,
    source:"motor-witness.json#/composition/table; composition.json#/things/id=table"}
  const rooted=frame=>({...frame,sharedOrigin:common.center,tableAddress:coordinates(frame.center,common.center,common.basis)})
  const outer=rooted({...origin.here,source:"Seventh embodied originate(geometry) · constitutional:HERE",
    revision:origin.revision,width:operating.appointments.here,office:"FOUR · HERE Square framing and Gauge"})
  const seamCenter=mix(...origin.seam.projected,.5)
  const inner=rooted(square("eighth:TWO-projectioning-cross","operating-witness.json#/appointments/crossing; constitutional SEAM",
    origin.revision,seamCenter,origin.monitor.basis,operating.appointments.crossing,"TWO · Projectioning Cross"))
  const floorSource=joints.exchange.floor
  const ground={id:"eighth:ZERO-groundward",from:operating.datum.worldZero,basis:[[1,0,0],[0,0,1],[0,-1,0]],
    source:"operating-witness.json#/datum/worldZero"}
  const hereFloor=floor("eighth:HERE-floor","operating-witness.json#/datum/worldZero",
    ground.from,ground.basis,corners(ground.from,ground.basis,outer.width/2),common)
  const littleFloor=floor("AI:gallery-floor","joints-witness.json#/exchange/floor",
    floorSource.origin,[floorSource.u,floorSource.v,floorSource.n],floorSource.points,common)
  const lightRay=native("illumination-ray").paths[0]
  const door=joints.exchange.door
  const nativePan=operating.nativePoses[24].refusal
  const body={seat:origin.seat,sacral:origin.sacral,
    eye:human.eye,nearPoint:human.near.origin,eyes:{human:human.eye,snail:seamCenter,table:native("table-camera").anchor,
      main:native("main-projection").anchor,pretend:native("staging-projection").anchor}}
  const {rings}=footingTable(geometry)
  return {
    thing:nativeThing(geometry,ground),frames:{outer,inner},ground,floors:{here:hereFloor,little:littleFloor},body,
    origins:{common,zero:ground.from,pin:origin.zeroeth,tableCamera:body.eyes.table,seam:{id:origin.seam.id,
      center:seamCenter,points:origin.seam.projected,office:"THREE · working Locationing"},
      frameAxis:origin.monitor.basis[2],trialStep:operating.appointments.out,
      tableRingDiameters:rings.map(ring=>ring.diameter),tableRings:rings.map(ring=>ring.points),
      representedTableRadius:human.table.radius,bridge:native("bridge").paths[0],apron:theatre.stage,
      littleFooting:operating.assembly.footings[0],pan:{station:24,...nativePan}},
    commonOnward:{id:"COMMON ONWARD",office:"NINTH · Bearing TOWARD the Gallery Door",from:human.eye,
      toward:door.origin,direction:unit(subtract(door.origin,human.eye)),plane:{origin:door.origin,basis:[door.u,door.v,door.n]},
      source:"joints-witness.json#/exchange/door · separate registered NINTH address",scope:"PRETEND Gallery Door readback"},
    light:{id:"AI:illumination-ray",from:lightRay[0],toward:lightRay[1],
      direction:unit(subtract(lightRay[1],lightRay[0])),source:"composition.json#/things/id=illumination-ray"},
    bellows:theatre.bellows,
    bellowsCamera:{id:"eighth:bellows-camera-comparison",office:"Macaroni Tunnel Bellows Camera · successive Flat sections",
      aperture:theatre.bellows[0].center,sectionAngles:theatre.bellows.map(section=>section.angle),
      source:"theatre.mjs#/furnishTheatre · inherited signed U/V/N sections",eye:null,mount:null},
    seamAddress:seamAddress(joints.seam,origin.monitor.origin[2]),
    ancestry:{bellows:"theatre.mjs#/furnishTheatre · signed inherited sections 0/12/24/36",
      snail:{contract:room.contract,law:room.law.id,authority:room.law.authority,length:room.law.length,source:room.law.source},
      letterAllocation:["THE","PUBLIC","SITUATION","MACHINE"].map(word=>[word,composition.returnLetters.filter(letter=>letter.word===word).length]),
      return:{letters:composition.returnLetters.slice(17,19),twist:composition.returnTwist}},
  }
}

function slicePaths(thing,bellows) {
  // Adjacent samples share the boundary source vertex, and preserve the full source when concatenated.
  return bellows.map((section,i)=>{
    const pieces=thing.paths.map((path,ordinal)=>{
      const edges=path.length-1
      const start=Math.floor(edges*i/bellows.length)
      const end=Math.floor(edges*(i+1)/bellows.length)
      const world=path.slice(start,end+1)
      const chart=world.map(point=>coordinates(point,section.center,section.basis))
      return {ordinal,start,end,world,chart,recovered:chart.map(address=>pointAt(section.center,section.basis,address))}
    })
    return {id:"eighth:source-slice/"+i,index:i,source:thing.source,thing:thing.id,revision:thing.revision,
      angle:section.angle,center:section.center,basis:section.basis,section:close(section.vertices),
      pieces,path:pieces[0].world,world:pieces.map(piece=>piece.world),
      interval:[i/bellows.length,(i+1)/bellows.length],
      boundary:{from:i===0 ? "vanishing" : "adjacent",toward:i===bellows.length-1 ? "vanishing" : "adjacent"},
      incidence:"addressed PRETEND resolution · no physical optical transfer"}
  })
}

function sourceRegion(thing,provenance,selection) {
  const half=scale(subtract(thing.upper,thing.lower),.5)
  const [u,v]=selection
  const world=pointAt(thing.center,thing.orientation,[u*half[0],v*half[1]])
  return {id:thing.id+"/selection",source:thing.source,revision:thing.revision,address:[...selection],
    cross:pointAt(provenance.center,provenance.basis,selection),
    world,groundward:thing.support.local,lower:thing.lower,upper:thing.upper,
    corners:[[thing.lower[0],thing.lower[1],world[2]],[thing.upper[0],thing.lower[1],world[2]],
      [thing.upper[0],thing.upper[1],world[2]],[thing.lower[0],thing.upper[1],world[2]]],
    office:"registered TWO selection address resolved into the preserved source region"}
}

export function eighthParticular(registered,{held="outer",variation=0,selection=[0,0]}={}) {
  if (!["outer","inner"].includes(held) || ![-1,0,1].includes(variation) ||
      !Array.isArray(selection) || selection.length!==2 || !selection.every(value=>Number.isFinite(value) && Math.abs(value)<=1))
    throw Error("Eighth comparison refuses an unregistered frame, simultaneous change or selection outside TWO")
  const {frames:original,thing,origins,body}=registered
  const moved=held==="outer" ? "inner" : "outer"
  const displacement=scale(origins.frameAxis,variation*origins.trialStep)
  const changed=original[moved]
  const center=add(changed.center,displacement)
  const frames={...original,[moved]:{...changed,center,
    tableAddress:coordinates(center,origins.common.center,origins.common.basis),
    corners:changed.corners.map(point=>add(point,displacement))}}
  const span=dot(subtract(frames.inner.center,frames.outer.center),origins.frameAxis)
  const railPairs=frames.outer.corners.map((from,i)=>[from,frames.inner.corners[i]])
  const layout=registered.bellows.map(({sample},i)=>{
    const fraction=i/(registered.bellows.length-1)
    const points=railPairs.map(([a,b])=>mix(a,b,fraction))
    return {sample,fraction,corners:points}
  })
  const region=sourceRegion(thing,frames.inner,selection)
  const rayDirection=unit(subtract(region.world,body.eye))
  const reachDirection=unit(subtract(region.world,body.nearPoint))
  const extent=length(subtract(body.nearPoint,body.eye))
  const reach={id:"AI:pointing",from:body.nearPoint,toward:region.world,direction:reachDirection,extent,
    finiteToward:add(body.nearPoint,scale(reachDirection,extent)),originating:body.sacral,
    target:region.id,offset:subtract(body.nearPoint,body.eye),ancestry:[body.eye,body.nearPoint]}
  const ray={id:"CI-038 · Human ray FOR Regarding",from:body.eye,toward:region.world,
    direction:rayDirection,target:region.id}
  const slices=slicePaths(thing,registered.bellows)
  return {held,moved,variation,displacement,original,frames,thing,region,reach,ray,light:registered.light,slices,
    wedging:{id:"eighth:particular-wedging",source:"ordered two-frame corner correspondence and inherited Bellows section addresses",
      axis:origins.frameAxis,span,offset:subtract(frames.inner.center,frames.outer.center),railPairs,
      paths:[close(frames.outer.corners),close(frames.inner.corners),...railPairs],sections:layout,
      nested:{center:[0,0],outer:[-2,2],inner:[-1,1],eachSide:1},
      scope:"linear PRETEND interpolation of named boundary correspondences · finite join YELLOW"},
    reciprocal:{office:"FIVE · resolved same-source Regarding",direction:"Tail TOWARD Head",
      source:thing.source,revision:thing.revision,path:thing.paths,
      signedOrder:slices.toReversed().map(slice=>slice.id),boundaries:["vanishing","returning","vanishing"],
      sourceRotation:0,chartReflectionAppliedToThing:false},
    receipt:null,actualAcquisitionDelta:0}
}
