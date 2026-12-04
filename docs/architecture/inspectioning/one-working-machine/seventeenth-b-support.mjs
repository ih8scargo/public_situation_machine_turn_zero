import atlas from "./composition.json" with {type:"json"};
import world from "../machine-atlas/source-world.json" with {type:"json"};
import joints from "../machine-atlas/third/joints-witness.json" with {type:"json"};
import standing from "../machine-atlas/third/standing-witness.json" with {type:"json"};
import convergence from "../convergence/witness.json" with {type:"json"};
import fountain from "./fountain-geometry-sources.json" with {type:"json"};
import {composeSeventeenthSuccession} from "./seventeenth-succession.mjs";
import {composeSeventeenthBAtRest} from "./seventeenth-b-at-rest.mjs";
import {VAMP_SOURCES} from "./vamp-geometry.mjs";

export const SUPPORT_PREDECESSOR="d97abd638e9f83c5d45fe5e491b0fd50e2e7fcba";
const atlasRoot="docs/architecture/inspectioning/";
const cite=(path,fragment=null)=>({revision:SUPPORT_PREDECESSOR,path,fragment});
const refs=Object.freeze({
  world:cite(atlasRoot+"machine-atlas/source-world.json"),
  material:cite(atlasRoot+"one-working-machine/composition.json"),
  fountain:cite(atlasRoot+"one-working-machine/fountain-geometry-sources.json"),
  holdings:cite(atlasRoot+"mixing-chamber-witness.json"),
  joints:cite(atlasRoot+"machine-atlas/third/joints-witness.json"),
  standing:cite(atlasRoot+"machine-atlas/third/standing-witness.json"),
  cloth:cite(atlasRoot+"convergence/viewer.html","source"),
  namedCloth:cite("docs/architecture/constitutional-operationings/round-seven-appointmenting.txt","L358"),
  succession:cite(atlasRoot+"one-working-machine/seventeenth-succession.mjs"),
  impression:cite(atlasRoot+"one-working-machine/engineering-storybooking/follow-the-material/toward-next/specificationings.md","particular-contour-and-the-retained-occupied-joint"),
  turnCollar:cite(atlasRoot+"one-working-machine/engineering-storybooking/follow-the-material/steering/seventh-embodiment.mjs"),
  turnExample:cite(atlasRoot+"one-working-machine/engineering-storybooking/follow-the-material/toward-next/specificationings.md","from-the-sounding-cup-toward-the-janusite-collar"),
});
const epsilon=1e-9;
const up=[0,1,0];
const point=value=>Array.isArray(value)&&value.length===3&&value.every(Number.isFinite);
const add=(a,b)=>a.map((n,i)=>n+b[i]);
const sub=(a,b)=>a.map((n,i)=>n-b[i]);
const scale=(a,k)=>a.map(n=>n*k);
const dot=(a,b)=>a.reduce((sum,n,i)=>sum+n*b[i],0);
const size=a=>Math.hypot(...a);
const unit=a=>scale(a,1/size(a));
const norm=(a,b)=>size(sub(a,b));
const cross=([x,y,z],[a,b,c])=>[y*c-z*b,z*a-x*c,x*b-y*a];
const same=(a,b)=>point(a)&&point(b)&&norm(a,b)<=epsilon;
const degrees=radians=>radians*180/Math.PI;
const angle=(a,b)=>degrees(Math.acos(Math.max(-1,Math.min(1,dot(a,b)))));
const close=path=>[...path,path[0]];
const midpoint=(a,b)=>scale(add(a,b),.5);
const native=id=>atlas.things.find(item=>item.id===id);
const layer=(id,kind,paths)=>({id,kind,paths});
const boxCenter=([low,high])=>midpoint(low,high);
const boundsPath=([low,high])=>{
  const at=y=>[[low[0],y,low[2]],[high[0],y,low[2]],[high[0],y,high[2]],[low[0],y,high[2]]];
  const lower=at(low[1]), upper=at(high[1]);
  return [close(lower),close(upper),...lower.map((corner,i)=>[corner,upper[i]])];
};
const pointInPlan=(p,[low,high])=>[0,2].every(i=>p[i]>=low[i]-epsilon&&p[i]<=high[i]+epsilon);
const overlapsPlan=(a,b)=>[0,2].reduce((s,i)=>s*Math.max(0,Math.min(a[1][i],b[1][i])-Math.max(a[0][i],b[0][i])),1);
const inherited=composeSeventeenthSuccession();
const held=standing.poses[0];
const retainedAxis=[...held.connector];

/** Reconstruct the independently archived 32-face finited curved Cloth from the four ordered purchases. */
export function retainedSailCloth(purchases=fountain.voice.cloth,cup=fountain.voice.rear) {
  if (!Array.isArray(purchases)||purchases.length!==4||
      purchases.some((p,i)=>!same(p,fountain.voice.cloth[i]))||!same(cup,fountain.voice.rear)) {
    return {ok:false,reason:"Retain the original four ordered Sail Cloth purchases and its separate Sounding Cup."};
  }
  const [a,b,c,d]=purchases;
  const mid=midpoint(a,b);
  const rearDepth=mid[2]-cup[2];
  const halfWidth=norm(a,b)/2;
  const curve=(y)=>Array.from({length:33},(_,i)=>{
    const angle=i*Math.PI/32;
    return [mid[0]-halfWidth*Math.cos(angle),y,mid[2]-rearDepth*Math.sin(angle)];
  });
  const bottom=curve(a[1]),top=curve(d[1]);
  const faces=bottom.slice(0,-1).map((p,i)=>[p,bottom[i+1],top[i+1],top[i]]);
  const chordCenter=midpoint(a,c);
  const chordNormal=unit(cross(sub(b,a),sub(d,a)));
  const sacral=fountain.body.sacral;
  const authorityAxis=unit(sub(chordCenter,sacral));
  const archivedPurchases=convergence.geometry.cloth.four_points.map((point,index)=>({
    id:"Cloth /"+(index+1),point,motorBoundaryIndex:purchases.findIndex(corner=>same(corner,point)),
  }));
  return {
    ok:true,id:"sail",purchases,archivedPurchases,chordCenter,chordNormal,curvedFaces:faces,curves:[bottom,top],
    rearLowerMidpoint:bottom[16],registeredCup:cup,cupResidual:norm(bottom[16],cup),
    width:norm(a,b),height:norm(a,d),rearDepth,
    sourceAxis:{from:sacral,toward:chordCenter,direction:authorityAxis,
      length:norm(chordCenter,sacral),signedIncidence:dot(authorityAxis,chordNormal)},
    independentFlatChord:native("sail").paths[0],
    originalConnector:{points:retainedAxis,length:norm(...retainedAxis),
      source:refs.standing,scope:"Trial connector from high Seat-back to lower Cloth chord; mounting open."},
    source:refs.cloth,canonical:refs.namedCloth,
    supportedMount:null,actualLoad:null,
  };
}

function supportThings(frame,cloth) {
  const bodySeat=frame.body?.seat;
  const {contact,seat,sacral}=fountain.body;
  const byNative=(id,source=refs.material)=>({id,point:native(id).anchor,paths:native(id).paths,source});
  const back=world.stock["cb:seat-back"];
  const pan=world.stock["cb:seat"];
  const axle=world.stock["cb:square-axle"];
  const cushion=joints.axle.cushion;
  const hips=fountain.body.landmarks;
  const traverseProfile=[hips.Rseat,sacral,hips.Lseat];
  const front=standing.cup;
  const inkwell=native("collar");
  return {
    seat:{...byNative("seat",refs.world),datum:point(bodySeat)?bodySeat:seat,back:back.bounds},
    seatBack:{id:"cb:seat-back",point:boxCenter(back.bounds),paths:boundsPath(back.bounds),bounds:back.bounds,source:refs.world},
    seatedPurchase:{id:"seat-contact",point:contact,paths:[[contact,sacral]],source:refs.fountain},
    traversalingCup:{id:"traversaling-cup",point:sacral,paths:[traverseProfile],profile:traverseProfile,
      source:refs.fountain,sourceStanding:"Native contact comparison for represented Traversaling Cup support",loaded:null},
    soundingCup:{...byNative("cup",refs.fountain),sameAsHistorical: same(front,fountain.voice.rear)},
    collar:{...byNative("collar",refs.joints),stagingReference:inherited.holding.cupCollar.toward,
      signedFromCup:sub(inkwell.anchor,cloth.registeredCup),retainedIncidence:inherited.holding.cupCollar,
      earlierDownstream:{signedIncidence:-.182073295,firstAxis:[-4.039585,-3.414511],source:refs.impression},
      mounted:false},
    cushion:{id:"cushioning",point:contact,paths:boundsPath(cushion),bounds:cushion,source:refs.joints,
      planContact:pointInPlan(contact,cushion),signedLowerFace:contact[1]-cushion[0][1],loaded:null},
    cloth:{...cloth,point:cloth.chordCenter,paths:[...cloth.curves,cloth.originalConnector.points,cloth.independentFlatChord]},
    pan:{id:"pan",point:boxCenter(pan.bounds),paths:boundsPath(pan.bounds),bounds:pan.bounds,source:refs.world,
      cushionRegistrationGap:cushion[0][1]-pan.bounds[1][1],nativeRefusal:inherited.holding.nativeRefusal},
    axle:{id:"cb:square-axle",point:boxCenter(axle.bounds),paths:boundsPath(axle.bounds),bounds:axle.bounds,source:refs.world,
      nativeRearFaceGap:convergence.geometry.axle_axis_offset_of_rear_face,panUndersideGap:pan.bounds[0][1]-axle.bounds[1][1]},
    mixing:{...byNative("mixing",refs.holdings),bounds:inherited.holding.bounds,gross:inherited.holding.gross,
      selectedFree:inherited.holding.selectedFree,nativeContacts:inherited.holding.ribbon.contacts,capacity:null,seal:null,
      incoming:inherited.holding.incoming,outgoing:inherited.holding.outgoing},
  };
}

function stagingFor(frame,things) {
  const {seat,stage,transfer}=frame.material;
  const bounds=things.mixing.bounds;
  const stageGeometry=native("staging-segmentation");
  const candidate=joints.exchange.longhouse;
  const toward=stage.toward;
  const center=midpoint(stage.from,toward);
  const nativeOrigin=boxCenter(bounds);
  const correspondence=Object.fromEntries(Object.entries({
    seat:things.seat.datum,unit:frame.volume.origin,upperMaterial:seat.toward,
    cup:things.traversalingCup.point,collar:things.collar.point,cloth:things.cloth.point,
    pan:things.pan.point,axle:things.axle.point,mixing:nativeOrigin,
  }).map(([id,p])=>[id,sub(center,p)]));
  const stageFootprint=stageGeometry.paths[0];
  const stageBounds=[0,1].map(end=>[0,1,2].map(axis=>
    (end===0?Math.min:Math.max)(...stageFootprint.map(p=>p[axis]))));
  const projectedCenter=[toward[0],bounds[1][1],toward[2]];
  return {
    id:"staging-over-mixing",source:refs.joints,seat,stage,transfer,nativeOrigin,center,correspondence,
    unitVolume:frame.volume,stageBounds,stageFootprint,
    recoveredStage:{id:stageGeometry.id,point:stageGeometry.anchor,nativeChartCenter:candidate.origin,source:refs.joints},
    comparison:{basinOpening:bounds[1][1],fromCushion:seat.from,cushionUp:seat.toward,
      upperMaterialLiesOverSurvey:pointInPlan(seat.toward,bounds),
      upOverYGap:seat.toward[1]-bounds[1][1],
      stageLiesOverSurvey:pointInPlan(center,bounds),
      stageProjectedPoint:projectedCenter,footprintIntersectionArea:overlapsPlan(stageBounds,bounds),
      unitSurveyPlanIntersectionArea:overlapsPlan([frame.volume.box.low,frame.volume.box.high],bounds)},
    physicalBasinProfile:null,materialReceipt:null,
  };
}

function wallFor(frame) {
  const earlier=inherited.wall;
  const {from,toward,center,axis,normal}=earlier.pins;
  const measure=p=>{
    const delta=sub(p,from);
    const at=dot(delta,axis);
    const foot=add(from,scale(axis,Math.max(0,Math.min(earlier.pins.length,at))));
    return {point:p,onLine:foot,distance:norm(p,foot),address:at,
      signedPlaneOffset:dot(sub(p,center),normal),withinLine:at>=0&&at<=earlier.pins.length};
  };
  const signedHere=frame.planes.find(entry=>entry.id==="here-square");
  return {
    ...earlier,
    signedLine:[from,center,toward],
    pedalToPin:measure(earlier.valve.planeIncidence.point),
    valveToPin:measure(earlier.valve.reference),
    commonHere:signedHere?.normal?{
      id:signedHere.id,dot:dot(normal,signedHere.normal),signedPinOffset:dot(sub(center,signedHere.origin),signedHere.normal),
    }:null,
    mount:null,wallTransfer:null,
  };
}

function needleFor(frame) {
  const prior=inherited.needle;
  const source=VAMP_SOURCES.cross;
  const camera=frame.table.camera?.origin ?? frame.table.camera?.point ??
    frame.anchors["table-camera"] ?? frame.anchors.camera;
  const table=frame.table.center;
  const surface=point(frame.table.surface)?frame.table.surface:table;
  const cameraNormal=unit(sub(surface,camera));
  const chart=frame.table.basis;
  const coordinates=(p,origin,basis)=>basis.map(axis=>dot(sub(p,origin),axis));
  const place=(origin,basis,coords)=>basis.reduce((p,axis,i)=>add(p,scale(axis,coords[i])),origin);
  const local=coordinates(prior.hereHereIncidence.point,source.center,source.basis);
  const mapped=place(surface,chart,local);
  const inverse=place(source.center,source.basis,coordinates(mapped,surface,chart));
  const [nativeBase,nativeTip]=native("needle").paths[0];
  const needleDirection=unit(sub(nativeTip,nativeBase));
  const lateral=sub(prior.anchor,surface);
  return {
    ...prior,monitor:source.center,camera,surface,table,
    physicalAxis:{needle:needleDirection,tableRay:cameraNormal,dot:dot(needleDirection,cameraNormal),
      perpendicularOffset:size(sub(lateral,scale(cameraNormal,dot(lateral,cameraNormal))))},
    properChartComparison:{local,point:mapped,inverse,tableRadial:norm(mapped,surface),
      determinant:dot(cross(chart[0],chart[1]),chart[2]),inverseResidual:norm(inverse,prior.hereHereIncidence.point),
      physicalProjection:null,qualified:false,reason:"A proper coordinate correspondence of two independent optical charts."},
  };
}

function onwardFor(staging) {
  const {gallery,onward}=inherited;
  return {...onward,gallery,source:refs.joints,stagePoint:staging.stage.toward,
    upOneResidual:sub(gallery.displacement,up),
    stageFromFloor:sub(staging.stage.toward,gallery.floorDatum),
    stageFromDoor:sub(staging.stage.toward,gallery.doorDatum),
    support:null,thresholdFit:null,relinquishment:null};
}

function nearestOnLine(p,from,toward) {
  const axis=sub(toward,from);
  const t=dot(sub(p,from),axis)/dot(axis,axis);
  const location=add(from,scale(axis,t));
  const finite=add(from,scale(axis,Math.max(0,Math.min(1,t))));
  return {location,finite,t,distance:norm(p,location),finiteDistance:norm(p,finite)};
}

function retainedTurn(standing,frame) {
  if (standing?.rezippered !== true || !["turn","term","source","material"].every(key=>
    typeof standing[key] === "string" && standing[key].length) || !Number.isSafeInteger(standing.revision)) return null;
  const appointment=standing.grounding?.appointment;
  const retained=standing.collar?.retained;
  const exact=retained && ["turn","term","source","material","revision"].every(key=>retained[key]===standing[key]);
  const purchase=retained?.signedPurchase?.transfer?.particularPurchase ?? retained?.signedPurchase;
  return {turn:standing.turn,term:standing.term,source:standing.source,material:standing.material,
    revision:standing.revision,predecessor:standing.road?.predecessor ?? null,
    turnAddress:standing.seventeenth?.pin?.turnAddress ?? null,
    originatingPITTONING:appointment?.id ?? null,
    matchesViewingPITTONING:appointment?.id && frame.groundward?.id ? appointment.id===frame.groundward.id : null,
    sourceCollarPose:exact && Number.isFinite(purchase) ? purchase : null,receipt:standing.receipt ?? null};
}

/** Reconstruct one signed RETURN chart without repositioning any native constituent. */
export function measureSeventeenthBReturnBearing(frame,cloth,needle,retainedStanding=null) {
  const marks=cloth.archivedPurchases;
  const exactMarks=marks?.length===4 && marks.every(({id,point},index)=>
    id==="Cloth /"+(index+1) && same(point,convergence.geometry.cloth.four_points[index]));
  if (!exactMarks || !same(cloth.registeredCup,fountain.voice.rear) ||
      !same(frame.origin.sacral,fountain.body.sacral) || !same(needle.issuance,VAMP_SOURCES.cross.center)) {
    throw new RangeError("Retain the authored acquisition order, lower rear center, originating PITTONING and separate optical issuance.");
  }
  const [lowerLeft,upperLeft,lowerRight,upperRight]=marks;
  const a=lowerLeft.point, b=lowerRight.point;
  const origin=cloth.registeredCup;
  const railMidpoint=midpoint(a,b);
  const upperMidpoint=midpoint(upperLeft.point,upperRight.point);
  const u=unit(sub(b,a));
  const depth=sub(railMidpoint,origin);
  const w=unit(sub(depth,scale(u,dot(depth,u))));
  const v=unit(cross(w,u));
  const upper=unit(sub(upperMidpoint,railMidpoint));
  const nativeShaft=native("needle").paths[0];
  const [n0,n1]=nativeShaft;
  const needleAxis=unit(sub(n1,n0));
  const shaftLength=norm(n0,n1);
  const centered=[add(origin,scale(v,-shaftLength/2)),add(origin,scale(v,shaftLength/2))];
  const centerMiss=nearestOnLine(origin,n0,n1);
  const mountingMidpointMiss=nearestOnLine(railMidpoint,n0,n1);
  // For these perpendicular native axes the unique unrestricted approach uses the needle's Y and
  // the rail's X. The two signed parameters also show why this approach lies beyond both segments.
  const railOnShaft=nearestOnLine(railMidpoint,n0,n1);
  const shaftOnRail=nearestOnLine(n0,a,b);
  const skewDistance=norm(railOnShaft.location,shaftOnRail.location);
  const finiteRailDistance=norm(railOnShaft.finite,shaftOnRail.finite);
  const collar=native("collar");
  const [c0,c1]=collar.paths[0];
  const recordedGlyph=unit(sub(c1,c0));
  const signedLocal=(basis,direction)=>basis.map(axis=>dot(axis,direction)||0);
  const restore=(basis,local)=>basis.reduce((p,axis,index)=>add(p,scale(axis,local[index])),[0,0,0]);
  const approachA=[u,v,w];
  const approachB=[scale(u,-1),v,scale(w,-1)];
  const glyphA=signedLocal(approachA,recordedGlyph);
  const glyphB=signedLocal(approachB,recordedGlyph);
  const glyphFromA=restore(approachA,glyphA);
  const glyphFromB=restore(approachB,glyphB);
  const returnGlyph=(basis)=>[c0,c1].map(p=>add(origin,restore(basis,signedLocal(basis,sub(p,origin)))));
  const glyphPointsA=returnGlyph(approachA);
  const glyphPointsB=returnGlyph(approachB);
  const localA=signedLocal(approachA,needleAxis);
  const localB=signedLocal(approachB,needleAxis);
  const fromA=restore(approachA,localA);
  const fromB=restore(approachB,localB);
  const poseTurn=retainedTurn(retainedStanding,frame);
  const rewind=scale(v,-1).map(n=>n||0);
  const reflectedDeterminant=dot(cross(scale(u,-1),v),w);
  const collarFromSacral=cloth.sourceAxis;
  const sourceAngle=degrees(Math.atan2(collarFromSacral.direction[2],collarFromSacral.direction[1]));
  const galleryAngle=degrees(Math.atan2(glyphA[2],glyphA[1]));
  const historicA=10*Math.PI/180;
  const historicalCup=[Math.sin(historicA),0,Math.cos(historicA)];
  const historicalApproach=[Math.SQRT1_2,0,Math.SQRT1_2];
  const uRotation=degrees(Math.atan2(dot(cross(historicalCup,historicalApproach),v),dot(historicalCup,historicalApproach)));
  const opticalCenter=needle.issuance;
  const opticalBearing=collarFromSacral.direction;
  const opticalRayAtNativePlane=(n0[2]-opticalCenter[2])/opticalBearing[2];
  const opticalAtNativePlane=add(opticalCenter,scale(opticalBearing,opticalRayAtNativePlane));
  const opticalCandidate={center:opticalCenter,direction:opticalBearing,
    localA:signedLocal(approachA,opticalBearing),localB:signedLocal(approachB,opticalBearing),
    inferredSpan:[add(opticalCenter,scale(opticalBearing,-shaftLength/2)),add(opticalCenter,scale(opticalBearing,shaftLength/2))],
    nativePlane:{point:opticalAtNativePlane,address:opticalRayAtNativePlane,
      nearestFiniteShaft:nearestOnLine(opticalAtNativePlane,n0,n1).finite,
      finiteMiss:nearestOnLine(opticalAtNativePlane,n0,n1).finiteDistance},
    angleToNative:angle(opticalBearing,needleAxis),
    centeredVerticalAxisMiss:nearestOnLine(opticalCenter,n0,n1).distance,
    scope:"Comparative direction carried to the separate optical issuing center."};
  const causes=[
    layer("rail","native",[[a,railMidpoint,b],[upperLeft.point,upperRight.point]]),
    layer("rear-center","native",[[origin]]),
    layer("rail-to-center","derived",[[railMidpoint,origin]]),
    layer("reciprocal-candidate","comparison",[centered]),
    layer("retained-needle","native",[nativeShaft]),
    layer("native-center-miss","refusal",[[origin,centerMiss.finite]]),
    layer("retained-collar","native",[collar.paths[0]]),
    layer("sacral-through-cloth","comparison",[[collarFromSacral.from,collarFromSacral.toward]]),
    layer("optical-counterpart","comparison",[opticalCandidate.inferredSpan]),
  ];
  return {
    source:refs.cloth,
    authority:"Regarding only · finite analysis and exact readback",
    appointment:"THIS ONE QUILLING STITCHING NEEDLE stands directly THROUGH the center. The Collar registers its particular Purchase angle. The Sail Cloth affords the reciprocal Bearing TOWARD the next TURN.",
    originatingPITTONING:frame.origin.sacral,
    lineage:poseTurn,
    centers:{rear:origin,lowerRailMidpoint:railMidpoint,clothChord:cloth.chordCenter,
      issuing:opticalCenter,table:needle.table,tableSurface:needle.surface,camera:needle.camera,
      issuingFromRear:sub(opticalCenter,origin),issuingDistance:norm(opticalCenter,origin)},
    rail:{id:"sail-cloth:acquisitions/1-to-3",acquisitions:[lowerLeft.id,lowerRight.id],
      upperAcquisitions:[upperLeft.id,upperRight.id],from:a,midpoint:railMidpoint,
      toward:b,direction:u,length:norm(a,b),source:refs.cloth,paths:[[a,railMidpoint,b]]},
    axisOffers:{
      lineOnly:{axis:u,rollFixed:false,rollAlternatives:[w,scale(w,-1).map(n=>n||0)],
        reasoning:"Both signed quarter-turn directions keep the same finite rail and its two acquired endpoints."},
      centerAndLine:{center:origin,upperMidpoint,distance:norm(origin,railMidpoint),rollFixed:true,
        upperCheck:dot(v,upper),candidateNeedle:v,angleToNative:angle(v,needleAxis),
        scope:"Directed rail and off-rail center fix the signed comparison frame. The upper acquisitions independently fix the UP sign."},
      signedReference:{basisA:approachA,basisB:approachB,forward:localA,reciprocal:localB,
        fromForward:fromA,fromReciprocal:fromB,determinant:dot(cross(...approachA.slice(0,2)),w),
        reciprocalDeterminant:dot(cross(...approachB.slice(0,2)),approachB[2]),
        inverseResidual:Math.max(norm(fromA,needleAxis),norm(fromB,needleAxis))},
    },
    needle:{id:needle.id,nativeAxis:needleAxis,nativeShaft,oldResidual:needle.nativeResidual,
      twoPlaneMiss:needle.hereHereIncidence.issuanceMiss,candidateShaft:centered,
      opticalCounterpart:opticalCandidate,incidences:{
        rearCenter:{...centerMiss,nativeLocal:signedLocal(approachA,sub(needle.anchor,origin)),incident:centerMiss.finiteDistance<=epsilon},
        mountingMidpoint:mountingMidpointMiss,
        rail:{skewDistance,finiteDistance:finiteRailDistance,railParameter:shaftOnRail.t,needleParameter:railOnShaft.t,
          angle:angle(u,needleAxis),incident:finiteRailDistance<=epsilon},
      }},
    collar:{
      retainedPose:{native:collar.anchor,shaft:c0,physicalMount:null,explicitPurchaseAngle:poseTurn?.sourceCollarPose ?? null,
        turn:poseTurn,source:refs.turnCollar},
      glyph:{path:[c0,c1],direction:recordedGlyph,localA:glyphA,localB:glyphB,angleToNeedle:angle(recordedGlyph,needleAxis),
        fromA:glyphFromA,fromB:glyphFromB,pointsFromA:glyphPointsA,pointsFromB:glyphPointsB,
        directionInverseResidual:Math.max(norm(glyphFromA,recordedGlyph),norm(glyphFromB,recordedGlyph)),
        pointInverseResidual:Math.max(...[glyphPointsA,glyphPointsB].flatMap(points=>
          points.map((p,i)=>norm(p,collar.paths[0][i])))),
        signedAxialPitch:galleryAngle,locality:signedLocal(approachA,sub(collar.anchor,origin)),source:refs.joints},
      comparison:{sacral:collarFromSacral,projectedSignedPitch:sourceAngle,
        historicalSignedPurchase:uRotation,retainedExample:"AMBER · historical authored comparison",source:refs.turnExample,
        scope:"The historical Collar glyph and earlier signed Purchase have differentiated measured offices."},
    },
    reversal:{
      orderedRailRetained:dot(u,unit(sub(b,a))),
      switchedRailUpperCheck:dot(rewind,upper),
      switchedRailNeedleDirection:rewind,
      reflectedDeterminant,
      connection:null,
    },
    layers:causes,
    standing:"The signed Sail Cloth frame recovers the Needle Bearing. Native Needle stock still misses the identified center, and the retained particular Collar Purchase keeps its own source.",
    receipt:null,
  };
}

const reading=(name,value,unit="extent")=>({name,value,unit});

const station=(id,name,point,source,standing,layers,type)=>({
  id,name,title:name,point,source,standing,layers,paths:layers.flatMap(entry=>entry.paths),type,
});

export function composeSeventeenthBSupport(frame=composeSeventeenthBAtRest(),{retainedStanding=null}={}) {
  const cloth=retainedSailCloth();
  const things=supportThings(frame,cloth);
  const staging=stagingFor(frame,things);
  const wall=wallFor(frame);
  const needle=needleFor(frame);
  const returnBearing=measureSeventeenthBReturnBearing(frame,cloth,needle,retainedStanding);
  const onward=onwardFor(staging);
  const stages=[
    station("seat-cup-collar-sailcloth","Seat, Cup, Collar and Sail Cloth",things.seat.datum,refs.cloth,
      "Four ordered Cloth purchases and the distinct native support charts. Material attachment and loaded purchase remain YELLOW.",[
        ...["seat","seatBack","soundingCup","collar","cushion","cloth","pan","axle"].map(id=>layer(id,"native",things[id].paths)),
        layer("seatCushion","derived",things.seatedPurchase.paths),
        layer("traversalingCup","comparison",things.traversalingCup.paths),
      ],"support"),
    station("staging-over-mixing","STAGING UP OVER the Mixing Region",staging.stage.toward,refs.holdings,
      "Native signed stock and material correspondence. Surveyed free space retains its separate office.",[
        layer("mixing","native",things.mixing.paths),
        layer("unit-volume","comparison",staging.unitVolume.box.edges),
        layer("upper-material","derived",[[staging.seat.from,staging.seat.toward]]),
        layer("staging","comparison",[staging.stageFootprint,[staging.stage.from,staging.stage.toward]]),
        layer("reliableStage","comparison",[[staging.stage.toward,staging.comparison.stageProjectedPoint]]),
      ],"staging"),
    station("wall-valve","Pinned RE-STEP Wall and Valve",wall.pins.center,refs.succession,
      "Finite pedal-plane intersection. The operative Valve and independent outgoing Locking retain their respective authority.",[
        layer("pinned-wall","native",[wall.signedLine]),
        layer("valve-registration","derived",[wall.valve.pedalEndpoints,[wall.valve.reference,wall.valveToPin.onLine]]),
        layer("unfitted-incidence","refusal",[[wall.pedalToPin.point,wall.pedalToPin.onLine]]),
      ],"wall"),
    station("needle-centers","Quilling Stitching Needle and central references",needle.anchor,refs.succession,
      "The proper comparative chart keeps Needle, monitor and invariant Camera axis distinct. Installed receipt remains HELD.",[
        layer("native-needle","native",native("needle").paths),
        layer("table-camera-axis","native",[[needle.camera,needle.surface]]),
        layer("issue","refusal",[[needle.hereHereIncidence.point,needle.issuance]]),
        layer("table-chart","comparison",[[needle.surface,needle.properChartComparison.point]]),
      ],"needle"),
    station("onward-stage","Gallery FLOORING, Door and ONWARD",onward.gallery.doorDatum,refs.joints,
      "Existing signed bends and native Floor and Door preserve their measured offset and refusal.",[
        layer("gallery-floor","native",onward.gallery.floor.paths),
        layer("gallery-door","native",onward.gallery.door.paths),
        layer("longhouse","native",native("longhouse-wall").paths),
        layer("finite-ordered-R58","native",onward.sections.map(record=>close(record.vertices))),
        layer("onward-and-up","comparison",onward.bends.map(record=>record.points)),
        layer("floor-to-door","derived",[[onward.gallery.floorDatum,onward.gallery.doorDatum]]),
      ],"onward"),
  ];
  const joint=(id,subject,things,appointment,measurement,refusal,required)=>({
    id,subject,things,appointment,measurement,refusal,required,standing:"YELLOW",
  });
  const remaining=[
    joint("support-sail-attachment","seat-cup-collar-sailcloth",["cb:seat-back","traversaling-cup","cup","collar","sail"],
      "The Collar stands THROUGH the sacral PITTONING and THROUGH UPON the Sail Cloth.",
      {rearCupResidual:cloth.cupResidual,connectorLength:cloth.originalConnector.length},
      "The curved Cloth offers an exact rear Cup registration. The connector, backing, tension and fitted Collar transfer lack loaded evidence.",
      "Survey the native Cloth and Collar attachment under a bounded known load."),
    joint("support-basin","staging-over-mixing",["cushioning","mixing","longhouse-wall"],
      "STAGING stands UP OVER the Mixing Region in the conjoint material correspondence.",
      staging.comparison,"The upper material is inside the basin plan. The detached Stage lies outside the surveyed footprint.",
      "Confirm the supported transfer between the single upper-material and STAGING references and survey the intended finite Holding region."),
    joint("support-wall-valve","wall-valve",["tuple:re-step-wall","groundward:selectioning-valve","groundward:outgoing-locking"],
      "The Wall retains the turn-pinned XT TOWARD YT TOWARD YT TOWARD YT and the separate incoming and outgoing offices.",
      {valveNormal:wall.valve.signedReferenceOffset,valveToLine:wall.valveToPin.distance,pedalToLine:wall.pedalToPin.distance},
      "Finite plane incidence leaves the Wall profile and Valve throat independently unregistered.",
      "Recover the finite mounting and support profile against the pinned line within the same source TURN."),
    joint("support-needle","needle-centers",["needle","monitor","table-camera","table"],
      "The Needle's issuing correspondence retains the complementary eighths and separate central viewpoints.",
      {native:needle.nativeResidual,two:needle.hereHereIncidence.issuanceMiss,tableRadius:needle.properChartComparison.tableRadial},
      "The proper chart transfer preserves the offset and the native Needle and Camera axes are disjoint.",
      "Appoint or measure the actual optical/receiving transform before changing any physical geometry."),
    joint("support-onward","onward-stage",["room-ribbon:1","gallery-floor","gallery-door","longhouse-wall"],
      "ONWARD and UPSTANDING retain the signed native and supported offices across the distinct Gallery charts.",
      {displacement:onward.gallery.displacement,depthFromFloor:onward.floorClearance,unitRiseResidual:onward.upOneResidual},
      "The finite native cells have no Floor incidence. Neither the local one-extent witness nor the detached gauge establishes the occupied threshold.",
      "Survey the finite stock and supported profile at the actual receiver while retaining the Floor and Door identities."),
  ];
  const discoveries=[
    {id:"rear-cup-coincidence",subject:"seat-cup-collar-sailcloth",source:refs.cloth,
      things:["cup","sail"],value:cloth.cupResidual,statement:"The rear lower midpoint of the curved Sail Cloth recovers the separate Sounding Cup reference."},
    {id:"two-staging-plans",subject:"staging-over-mixing",source:refs.holdings,
      things:["cushioning","staging-segmentation","mixing"],value:staging.comparison,
      statement:"The UP-ONE segment lies over the survey in plan. The LONGHOUSE-side STAGING footprint lies apart."},
    {id:"line-stronger-than-plane",subject:"wall-valve",source:refs.succession,
      things:["tuple:re-step-wall","groundward:selectioning-valve"],value:wall.valveToPin.distance,
      statement:"The Valve reference lies near the signed plane and still away from its finite pinned line."},
    {id:"parallel-optical-axes",subject:"needle-centers",source:refs.succession,
      things:["needle","table-camera"],value:needle.physicalAxis.perpendicularOffset,
      statement:"The Needle and Camera axes share a vertical direction with opposite senses and separate centers."},
    {id:"acquisition-line-and-needle",subject:"needle-centers",source:refs.cloth,
      things:["cup","collar","needle","sail"],value:returnBearing.axisOffers.centerAndLine.candidateNeedle,
      statement:"The directed lower acquisitions and off-rail Sounding Cup recover the Needle Bearing with the independent upper sign."},
  ];
  const measurements = {
    "seat-cup-collar-sailcloth":[
      reading("Sounding Cup and curved Cloth residual",cloth.cupResidual),
      reading("Sail Cloth width, height and rear depth",[cloth.width,cloth.height,cloth.rearDepth]),
      reading("Inherited Seat-back connector",cloth.originalConnector.length),
      reading("Signed Collar-to-Tube comparison",things.collar.earlierDownstream.signedIncidence,""),
      reading("Mounting-line midpoint to lower rear center",returnBearing.axisOffers.centerAndLine.distance),
    ],
    "staging-over-mixing":[
      reading("Cushioning UP-ONE terminal above the survey",staging.comparison.upOverYGap),
      reading("Unit volume and Mixing survey plan overlap",staging.comparison.unitSurveyPlanIntersectionArea,"square extents"),
      reading("STAGING and Mixing survey plan overlap",staging.comparison.footprintIntersectionArea,"square extents"),
      reading("Native receiving shortfall",staging.transfer.wallResidual),
      reading("Survey gross and selected free volumes",[things.mixing.gross,things.mixing.selectedFree],"cubic extents"),
    ],
    "wall-valve":[
      reading("Valve reference to inherited FOUR plane",wall.valve.signedReferenceOffset),
      reading("Valve reference to the finite pinned line",wall.valveToPin.distance),
      reading("Pedal-plane intersection to the finite pinned line",wall.pedalToPin.distance),
    ],
    "needle-centers":[
      reading("Native Needle residual",needle.nativeResidual),
      reading("TWO-plane issuing miss",needle.hereHereIncidence.issuanceMiss),
      reading("Needle and invariant Camera axes separation",needle.physicalAxis.perpendicularOffset),
      reading("Table-chart radial comparison",needle.properChartComparison.tableRadial),
      reading("Native Needle closest finite distance from the lower rear center",returnBearing.needle.incidences.rearCenter.finiteDistance),
      reading("Native Collar glyph angle to the Needle",returnBearing.collar.glyph.angleToNeedle,"degrees"),
    ],
    "onward-stage":[
      reading("Native low Floor-to-Door displacement",onward.gallery.displacement),
      reading("Floor-to-Door residual against ONE rise",onward.upOneResidual),
      reading("Lowest native section above the FLOORING",onward.floorClearance),
      reading("Native Ribbon station 24 margin",things.pan.nativeRefusal.margin),
    ],
  };
  const reciprocalSubjects=["seat-cup-collar-sailcloth","needle-centers"];
  const readable=stages.map(item=>({...item,measurements:measurements[item.id],
    ...(reciprocalSubjects.includes(item.id)?{returnBearing}:{}),
  }));
  return {
    revision:SUPPORT_PREDECESSOR,frame:frame.identity,things,staging,wall,needle,onward,returnBearing,joints:remaining,discoveries,
    stations:readable,paths:readable.map(({id,type,paths})=>({id,type,paths})),
    authority:{regarding:true,fitted:false,acquisition:null,receipt:null},
  };
}
