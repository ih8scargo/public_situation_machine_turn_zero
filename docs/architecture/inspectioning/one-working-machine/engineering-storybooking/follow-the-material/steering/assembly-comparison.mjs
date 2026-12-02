import {add,cross,dot,scale,subtract,unit} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"
import {turnAbout} from "../../../../../../../assets/js/workshop/floatationing/aperture.js"
import {boxOf,clearance} from "../../../stock-clearance.mjs"
import {embodied,collarTransfer} from "./impression.mjs"
import {gaugeReadback} from "./reciprocal.mjs"

const X=[1,0,0], Y=[0,1,0], Z=[0,0,1]
const magnitude=value=>Math.hypot(...value)
const rightHanded=(origin,basis)=>({origin,basis})
const asDegrees=value=>value*180/Math.PI
const elevation=direction=>Math.atan2(direction[1],Math.hypot(direction[0],direction[2]))
export const successorRelation="UP ONE THROUGHBY OUT BY ONE"
export const humanOffice="THIS ONE GIMBALIZINGINGINGABLE PITTONINGING PIVOTING ON-ON THING"
export const contraption="THIS ONE RE-STEPPING AND MAY BE RE-STOMPING CONTRAPTIONING THING"

export function roadToPhase(s,origin,sign) {
  if (!Number.isFinite(s) || s<0 || s>6 || !Number.isFinite(origin) || ![-1,1].includes(sign)) return null
  return origin+sign*Math.PI*s/12
}
export function phaseToRoad(phase,origin,sign) {
  const s=(phase-origin)*12/(sign*Math.PI)
  return [-1,1].includes(sign) && s>=-1e-9 && s<=6+1e-9 ? Math.min(6,Math.max(0,s)) : null
}

export function embodiedAddress(origin,target,term) {
  if (!target || !term) return null
  const recorded=term.originatingImpression?.at(-1)
  return {office:humanOffice,hereHere:target.center,pocketing:target.key,bearing:recorded?.bearing ?? target.signedRay,
    purchase:origin.sacral,collar:recorded?.collar ?? null,material:term.material,revision:term.revision,
    address:term.extent?.pointer ?? null,frame:origin.here.basis,scope:"existing Collar registration · mounted load pending"}
}

export function assemblyComparison(geometry,origin,theatre,model) {
  const body=embodied(geometry,{hip:0,head:0})
  const {route,assembly,nativePoses}=geometry.operating
  const A=unit([1,1,0]),B=unit([1,-1,0])
  const movement=assembly.transitions[0]
  const bearing45=[.5,Math.SQRT1_2,.5], cubic=unit([1,1,1]), axis=unit([1,0,-1])
  const variance=elevation(bearing45)-elevation(cubic)
  const turning=turnAbout(bearing45,[0,0,0],axis,variance)
  const nativeSpan=route.ribbon.slice(19,26)
  const selected=nativeSpan[0]
  const bodyTrial=collarTransfer(geometry,body,selected.axis,true).transfer
  const {aperture}=theatre.stage
  const seamWidth=model.seam.span
  const xtPoint=model.seam.endpoints[1]
  const readSeam=point=>.5-dot(subtract(point,model.seam.eye),model.seam.axis)/seamWidth
  const worldSeam=u=>add(model.seam.eye,scale(model.seam.axis,(.5-u)*seamWidth))
  const panels=theatre.stage.panels
  const stockBounds=Object.entries(route.stock).map(([id,{bounds}])=>[id,bounds])
  const fold=Array.from({length:19},(_,i)=>{
    const angle=-i*Math.PI/36
    const vertices=origin.here.corners.map(point=>turnAbout(point,model.seam.eye,model.seam.axis,angle))
    const  bounds=boxOf(vertices)
    const stock=stockBounds.map(([id,[lo,hi]])=>[id,Math.max(...bounds[0].map((p,j)=>Math.max(lo[j]-bounds[1][j],p-hi[j])))])
    const inverseError=Math.max(...vertices.map((point,j)=>magnitude(subtract(
      turnAbout(point,model.seam.eye,model.seam.axis,-angle),origin.here.corners[j]))))
    return {angle:asDegrees(angle),vertices,bounds,inverseError,nonseparated:stock.filter(([,margin])=>margin<=0)}
  })
  const sweeps=clearance(route.ribbon,stockBounds)
  return {
    embodied:{office:humanOffice, monitor:rightHanded(origin.monitor.origin,origin.monitor.basis),
      mainProjectioning:geometry.composition.things.find(item=>item.id==="main-projection").anchor,
      reference:origin.here, origin:origin.sacral, cup:body.cup, collar:bodyTrial,
      bearings:{A,B,transverse:asDegrees(Math.acos(dot(A,B))),sources:[[0,0,0],[6,6,0],[0,6,0],[6,0,0]]}},
    coiling:{contraption, standing:origin.standing, rigidSix:geometry.motor.composition.six, road:6,
      quarterArc:2*Math.PI,quarterChord:4*Math.SQRT2,
      sourceHelix:{id:"snail-radial-arc-v1",radius:.85,windings:1.5, axial:-1.5,
        length:Math.hypot(.85*3*Math.PI,1.5)},layeringZero:{radius:1.5,authority:"separate rigid comparison from its own source",
        source:"geometry/layering-zero-round-one.md"},
      previous:movement.predecessor,next:movement.successor,
      predecessorBasis:movement.predecessorBasis,successorBasis:movement.successorBasis,
      mountedSweep:movement.interval, movement:successorRelation, offset:movement.displacement,
      footing:geometry.operating.appointments.footingTurn,opening:geometry.operating.appointments.framingTurn,
      phases:[0,1.5,3,4.5,6].map(s=>({s,q:s/6,phase:roadToPhase(s,0,1)}))},
    cloth:{nativeSection:selected, sectionProfile:route.profile, source:route.ribbon.slice(19,26).map(part=>part.id),
      collar:bodyTrial, cloth:geometry.composition.things.find(item=>item.id==="sail"),
      glass:{id:"glass",cob:"AI:cob",way:geometry.composition.things.find(item=>item.id==="glass").paths,
        samples:nativeSpan.map(section=>({address:section.id,section:section.vertices,tangent:section.axis})),
        scope:"addressed Glass reading through native Tunneling Way; Glass-to-section mount and time law unappointed"},
      signedVariance:{angle:asDegrees(variance),axis,bearing45,cubic,turning,
        inverse:turnAbout(turning,[0,0,0],axis,-variance)},
      receiving:geometry.motor.composition.tube.receiver,securing:route.securing, gauge:gaugeReadback(geometry),
      fit:null, loadedLaw:null, scope:"source sections and reciprocal transfer; physical opening, Toe and RETURN twist remain open"},
    seam:{seam:model.seam,here:origin.here,stage:panels,bar:origin.references.bar,aperture,
      xt:{point:xtPoint,read:readSeam(xtPoint),return:worldSeam(readSeam(xtPoint)),axis:scale(model.seam.axis,-1),
        center:.5,placement:"PRETEND reflected reading · installed cursor transfer YELLOW"},
      nozzle:model.nozzle,table:model.table,camera:model.snail,fold,
      nativeBoundary:{station:nativePoses[24].index,...nativePoses[24].refusal},
      sweptStock:{minimum:sweeps.minimumSeparatingMargin,refusals:sweeps.refusals,uncertain:sweeps.uncertain},
      bridgeGap:model.nozzle.bridgeGap, fit:null}
  }
}
