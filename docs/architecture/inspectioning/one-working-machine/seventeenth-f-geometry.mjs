import v15Source from "../../geometry/diagrams/opening-slice-projection-v15-witness.json" with {type:"json"};
import nativeLetters from "../../constitutional-invariants/native-inscription.json" with {type:"json"};
import composition from "./composition.json" with {type:"json"};
import op from "./operating-witness.json" with {type:"json"};
import {architecture as source,authority,frozenMoment,specimens} from "./seventeenth-d-turn.mjs";
import {add,cross,dist,dot,lerp,loop,mean,profiles,scale,sub,tableImage,tableInverse,unit} from "./seventeenth-d-material.mjs";
import {carriedArchitecture,compareRail,defaultElection,doorComparison,needleSuccession,rotate,workshop} from "./seventeenth-e-rail.mjs";
import {projectionCommutes,resolutionBoundary} from "./seventeenth-f-boundary.mjs";

export const predecessor="803e91d461aaf0455c64cd14881d4269dac548d8";
export const sourceDigest="e2e51c976378b7b5d2e3e5e02e8f35c84087220f4ac806f4443c5b1689b020e7";
const X=[1,0,0],Y=[0,1,0],Z=[0,0,1];
const {origins:o,world:w,discrepancies:d,mixing:m,bow}=workshop;
const proper=(point,about,axis,angle)=>add(about,rotate(sub(point,about),axis,angle));
const signed=(a,b)=>sub(a,b);
const clamp=n=>Math.max(0,Math.min(1,n));
const registered=id=>composition.things.find(thing=>thing.id===id);
const length=path=>path.slice(1).reduce((sum,p,i)=>sum+dist(p,path[i]),0);
const epsilon=1e-9;
const deg=(a,b)=>Math.atan2(Math.hypot(...cross(unit(a),unit(b))),dot(unit(a),unit(b)))*180/Math.PI;
const nativeShaft=o.nativeNeedle;
const hip=o.hip;
const project=point=>tableImage(point,w.chart);
const unproject=point=>tableInverse(point,w.chart);
const a=(options={})=>compareRail({...defaultElection,...options});

export function nearest(point,[from,toward]) {
  const direction=sub(toward,from);
  const t=dot(sub(point,from),direction)/dot(direction,direction);
  const axis=add(from,scale(direction,t));
  const finite=lerp(from,toward,clamp(t));
  return {axis,t,finite,signedOffset:signed(point,finite),axisOffset:signed(point,axis),
    distance:dist(point,finite),axisDistance:dist(point,axis)};
}

export function catchUp() {
  const reserve=1;
  const issued=authority.placement.developed;
  const independentStock=specimens.four.length/10;
  const stages=[
    ["Letter through Gallery Door",null,0],
    ["Reservationing",reserve,0],
    ["Indexed issuance",reserve,issued],
    ["Material STAGING",reserve,issued],
    ["Stringing Line follows the reserved interval",reserve,issued+independentStock],
    ["PRETEND closes the reserved interval",reserve,reserve],
  ];
  const token=registered("gallery-door");
  const v15={source:"docs/architecture/geometry/diagrams/opening-slice-projection-v15-witness.json",
    plane:3.60,hole:[.18,.14],thickness:.04,
    sourceProfile:v15Source.new_profiles.find(record=>record.id==="projection:compact-opening"),
    compactToken:v15Source.new_profiles.find(record=>record.id==="projection:opening-slice"),
    sourceLaw:v15Source.law,originalFaces:v15Source.face_provenance,
    tests:{sweep:v15Source.measurements.reservation_sweep_intersections,
      expandedUnitRefused:v15Source.measurements.resolved_unit_would_hit_compact_insert},
  };
  return {identity:{turn:authority.material.turn,term:authority.material.term,road:source.quarter.pocketings.records[0].road,
      material:authority.material.material,head:authority.placement.head,tail:authority.placement.tail,
      developed:issued,interval:[0,issued],anchoredTurningIndex:null,
      indexAntecedent:"Reserved 0 in Milestone One; centered Tuple-Ship-deck Regarding in Human M13 adjudication",
      issuedAddress:authority.pocketing.address,posedCardOrdinal:null,
      missing:"Exact anchored value for this issued interval and its succession rule into the corresponding reservation"},
    letters:nativeLetters.letters.map(({letter,id,index,word,samples})=>({letter,id,index,word,
      sourceInterval:[samples[0].purchase,samples.at(-1).purchase],
      leadingToe:{office:"leading source end · actual Doll purchase remains separately measured",section:samples[0].edges},
      trailingToe:{office:"trailing source end · actual Doll purchase remains separately measured",section:samples.at(-1).edges}})),
    sourceReturn:[18,19],sourceGroups:[3,6,9,7],galleryDoor:{id:token.id,paths:token.paths,...v15},
    stages:stages.map(([office,reserved,developed],comparisonStage)=>({office,comparisonStage,reserved,developed,
      trialStockAdded:comparisonStage===4?independentStock:comparisonStage===5?reserve-issued-independentStock:0,
      difference:reserved===null?null:reserved-developed,actualTime:null,receipt:null,qualifies:false})),
    receiving:{particular:authority.pocketing.id,wall:workshop.wall.id,prospective:authority.beforeStep.prospective,
      recordedFT:authority.afterStep,additionalReceipt:null},rate:null};
}

export function needleControls(order=["YT","XT TOWARD YT"]) {
  const sourcePoints={cup:o.cup,collar:o.collar,shaft:nativeShaft};
  const read=(cup,collar,shaft)=>({cup,collar,shaft,
    cupToNeedle:nearest(cup,shaft),collarToNeedle:nearest(collar,shaft)});
  const baseline=read(o.cup,o.collar,nativeShaft);
  const turn15=point=>proper(point,hip,Y,15);
  const common=read(turn15(o.cup),turn15(o.collar),nativeShaft.map(turn15));
  const carried=read(turn15(o.cup),turn15(o.collar),nativeShaft);
  const from=source.quarter.pocketings.records[0];
  const toward=source.quarter.pocketings.records[1];
  const {purchase}=o;
  const trial=needleSuccession("new-pocketing",{order});
  const [yt,xt]=trial.stages;
  const yaw = point=>proper(point,hip,Y,yt.degrees);
  const corresponding=point=>yaw(point);
  const pivot=yaw(o.collar);
  const axis=rotate(X,Y,yt.degrees);
  const bend=point=>proper(point,pivot,axis,xt.degrees);
  const removeBend=point=>proper(point,pivot,axis,-xt.degrees);
  const unyaw=point=>proper(point,hip,Y,-yt.degrees);
  const shaftYT=nativeShaft.map(yaw);
  const shaft=shaftYT.map(bend);
  const consequent=read(corresponding(o.cup),pivot,shaft);
  return {
    sourcePoints,baseline,common:{...common,delta:common.cupToNeedle.distance-baseline.cupToNeedle.distance},
    carried:{...carried,delta:carried.cupToNeedle.distance-baseline.cupToNeedle.distance},
    continuing:{...baseline,pocketing:from.key,steps:[],bearing:unit(sub(nativeShaft[1],nativeShaft[0])),
      originPurchase:purchase,consequentPurchase:purchase,mountedPurchase:null},
    succession:{
      from:{id:from.key,address:from.center,phaseIndex:from.phaseIndex},
      toward:{id:toward.key,address:toward.center,phaseIndex:toward.phaseIndex},
      signedAddressDifference:sub(toward.center,from.center),addressBearingChange:deg(from.signedRay,toward.signedRay),
      steps:[{office:"YT",axis:Y,pivot:hip,degrees:yt.degrees,...read(yaw(o.cup),pivot,shaftYT)},
        {office:"XT TOWARD YT",axis,pivot,degrees:xt.degrees,...consequent}],
      priorBearing:unit(sub(nativeShaft[1],nativeShaft[0])),bearing:unit(sub(shaft[1],shaft[0])),
      delta:consequent.cupToNeedle.distance-baseline.cupToNeedle.distance,
      beforePurchase:purchase,afterPurchase:{antecedent:purchase,shaftVersusCarriedAxis:xt.degrees,mounted:null},
      return:{shaft:shaft.map(p=>unyaw(removeBend(p))),cup:unyaw(consequent.cup),collar:unyaw(consequent.collar)},
      parameter:"The two prepared addresses share one ray. Need the signed Waist yaw and Needle pitch about a seated chart at each source address, and the mounted Collar pivot. +12°/+18° is a trial.",
      installed:null,receipt:null,
    },
  };
}

function footprint(origin,width,thickness,across,normal) {
  return loop([[-1,-1],[1,-1],[1,1],[-1,1]].map(([u,v])=>
    add(origin,add(scale(across,u*width/2),scale(normal,v*thickness/2)))));
}

function segmentBox(from,toward,[low,high],expand=0) {
  let lo=0, hi=1;
  const delta=sub(toward,from);
  for(const [i,n] of delta.entries()) {
    const left=low[i]-expand,right=high[i]+expand;
    if (Math.abs(n)<epsilon) {
      if(from[i]<left||from[i]>right) return null;
      continue;
    }
    const [enter,leave]=[(left-from[i])/n,(right-from[i])/n].sort((a,b)=>a-b);
    lo=Math.max(lo,enter);hi=Math.min(hi,leave);
    if(lo>hi) return null;
  }
  return [lerp(from,toward,lo),lerp(from,toward,hi)];
}

const chainContacts=(path,bounds,expand)=>path.slice(1).map((end,i)=>segmentBox(path[i],end,bounds,expand)).filter(Boolean);
const finiteSections=(path,profile=profiles)=>path.map((point,i)=>{
  const bearing=unit(sub(path[Math.min(i+1,path.length-1)],path[Math.max(0,i-1)]));
  const across=Math.abs(dot(bearing,Y))>.999?X:unit(cross(Y,bearing));
  return footprint(point,profile.width,profile.thickness,across,unit(cross(bearing,across)));
});
const capSource=source.support.things.axle.bounds;

export function finiteBridge(election=2,profile=profiles) {
  const e=doorComparison(election,true);
  const bent=e.aperture.map(p=>proper(p,m.center,Y,e.rotation));
  const center=mean(bent.slice(0,4));
  const transverse=unit(sub(bent[1],bent[0]));
  const doorWidth=dist(bent[1],bent[0]);
  const doorHeight=dist(bent[2],bent[1]);
  if (!Number.isFinite(profile.width)||!Number.isFinite(profile.thickness)||profile.width<=0||profile.thickness<=0)
    throw new RangeError("The profile must be finite and positive.");
  const probe=Math.hypot(profile.width,profile.thickness);
  const pan=w.panBounds;
  const stages=[center,...e.bridge.path.slice(1),e.staging.at(-1)];
  const radius=probe/2;
  const panContacts=chainContacts(stages,pan,radius);
  const axleContacts=chainContacts(stages,capSource,radius);
  const baseSections=finiteSections(stages,profile);
  baseSections[0]=footprint(center,profile.width,profile.thickness,transverse,Y);
  const wallBearing=unit(sub(...e.staging.toReversed()));
  const seatedOne=o.seat;
  const support={low:[capSource[0][0],capSource[1][1],capSource[0][2]],
    high:[capSource[1][0],pan[0][1],capSource[1][2]],
    pivot:[seatedOne[0],pan[0][1],seatedOne[2]],axis:Y,office:"Axle-top to Pan-underside PRETEND bearing block"};
  const seatCovered=seatedOne[0]>=support.low[0]&&seatedOne[0]<=support.high[0]&&
    seatedOne[2]>=support.low[2]&&seatedOne[2]<=support.high[2];
  return {
    stages,sections:baseSections,profile:{width:profile.width,thickness:profile.thickness},radius,
    bridgeFirst:{ancestor:e.bridge.path,ancestorLength:e.bridge.developed,ancestorPan:e.bridge.panContacts,
      approach:stages.slice(0,3),developed:length(stages),qualifiedPassage:false},
    mount:{support,axleBounds:capSource,panBounds:pan,seatCovered,shimExtent:support.high[1]-support.low[1],
      nativePan:d.pan,relievedPan:op.route.panRelief,installed:null},
    door:{source:w.understage,from:e.opening,aligned:center,nativeRim:e.aperture,trialRim:bent,width:doorWidth,height:doorHeight,
      angle:e.rotation,bearings:{mixing:e.rotation,upOver:e.rotation,assumption:"One common PRETEND input about the retained square axle."},
      clearance:[(doorWidth-probe)/2,(doorHeight-probe)/2]},
    mixing:{center:m.center,radius:m.radius,floor:m.floor,top:m.surveyCeiling,pan:m.panUnderside,gap:m.surveyToPan,
      cylinders:e.paths,lockings:e.lockings,folder:e.sourceFolder,file:e.source},
    supports:{panContacts,axleContacts,clear:panContacts.length===0&&axleContacts.length===0&&probe<Math.min(doorWidth,doorHeight),
      method:"Entire round hull of the swept rectangular sections against conservative expanded AABBs, plus Door incidence and rectangular finite profile; support elsewhere awaits evidence."},
    tuple:{cross:{number:2,reference:source.quarter.squares.cross.id,point:source.quarter.squares.cross.center},
      table:{number:2.5,point:w.table,surface:w.surface},seam:{number:3,path:w.seam}},
    staging:{apron:w.apron,office:"PASSAGING WAY",understage:w.understage,wall:e.staging,bearing:wallBearing,
      nearEnd:e.staging[0],nativeWall:w.reliableWall,upBearing:45},
    receiver:{native:[e.staging[0],add(e.staging[0],scale(wallBearing,.9))],
      comparative:[e.staging[0],add(e.staging[0],wallBearing)],difference:1-.9,constitutionalOffice:null},
    receipt:null,installed:null,
  };
}

function hermite(from,toward,first,last,t) {
  const square=t*t,cube=square*t;
  return add(add(scale(from,2*cube-3*square+1),scale(first,cube-2*square+t)),
    add(scale(toward,-2*cube+3*square),scale(last,cube-square)));
}

export function seamAndWedging() {
  const lip=frozenMoment("standing").lip;
  const [ch0,ch1]=lip.folding.nativeUpperEdge;
  const axis=unit(sub(ch1,ch0));
  const center=mean([ch0,ch1]);
  const degrees=lip.folding.orientationComparisonDegrees;
  const reliable=lip.reliable.corners;
  const open=reliable.map(p=>proper(p,ch0,axis,-degrees));
  const refold=open.map(p=>proper(p,ch0,axis,degrees));
  const from=lip.cob.imageFrom;
  const toward=lip.cob.standing;
  const first=scale(lip.arc.projectedTangent,.5),last=scale(Y,.5);
  const route=Array.from({length:33},(_,i)=>hermite(from,toward,first,last,i/32));
  const profile=finiteSections(route);
  const designedBounds=[from,add(from,scale(first,1/3)),sub(toward,scale(last,1/3)),toward];
  const trim=Math.hypot(profiles.width,profiles.thickness)/2;
  const scene=a({card:4,gathered:4,opened:false,moment:"pair"});
  const [left,right]=scene.material.ribbons.slice(3,5);
  const edge=[left.points.at(-1).corners,right.points[0].corners];
  const max=Math.max(...edge[0].map((p,i)=>dist(p,edge[1][i])));
  return {
    hinge:{id:lip.reliable.id,from:ch0,toward:ch1,axis,center,degrees,oldHinge:lip.folding.hingeCandidate,
      oldMiss:lip.folding.finiteHingeMiss,source:reliable,open,refold,extent:dist(ch0,ch1),
      returnResidual:Math.max(...reliable.map((p,i)=>dist(p,refold[i]))),installed:null},
    receiver:{from,toward,origin:lip.cob.standFrom,comparisonOffset:lip.cob.relative,tangents:[unit(first),Y],route,profile,
      sourceRows:lip.arc.tableCrossings,marginAboveTable:Math.min(...designedBounds.map(p=>p[1]))-w.surface[1]-trim,
      convexHull:designedBounds,physicalContact:null},
    wedging:{ids:[left.id,right.id],edge,edgeResidual:max,profile:scene.material.profile,
      succession:[left.head,left.tail,right.head,right.tail],directions:[left.trailing,right.leading],
      faces:[left.front,left.back,right.front,right.back],developed:[left.developed,right.developed],
      order:scene.material.prefix,controls:workshop.discrepancies.quarterRadii,prepared:scene.state.fold,
      installed:null},
  };
}

export function seatedRegistration() {
  const before=carriedArchitecture(0), afterward=carriedArchitecture(15);
  const trial=needleControls().succession;
  const {hips,kneePaths}=source.anatomy[3];
  return {
    source:{native:a().turned,mapping:"F comparison around signed +Y at registered HIP. ONE ON ONE stands independently at the Seat."},
    worldZero:before.worldZero,groundward:before.groundward,seatedOne:before.pivotOne,sacral:o.pittoning,
    title:"THIS ONE GIMBALIZINGINGINGABLE PITTONINGING PIVOTING ON-ON THING",
    before:before.moved,afterward:afterward.moved,independentOneOnOne:afterward.oneOnOne,
    carriedAlternative:afterward.moved.alternativeZero,carriageReturn:afterward.inverseResidual,
    hip,hips,hipSpacing:afterward.hipSpacing,hipProxy:afterward.hipProxy,
    waist:{electiveAxis:Y,electedDegrees:trial.steps[0].degrees,pivot:hip,actualCoupling:null},
    knees:{native:kneePaths,poses:source.anatomy.slice(3).map(entry=>({
      point:entry.lean.selected.contact,apparent:entry.lean.apparentValue,bearing:entry.id}))},
    support:finiteBridge().mount,installed:null,
  };
}

function bowSupports(points) {
  return [points[0],points.at(-1)].map((center,i)=>{
    const second=i===0?points[1]:points.at(-2);
    const tangent=unit(sub(second,center));
    const across=unit(cross(Y,tangent));
    return {center,tangent,section:footprint(center,profiles.width,profiles.thickness,across,unit(cross(tangent,across))),
      mounted:null,load:null};
  });
}

export function frozenConsequences() {
  const before=a({moment:"before",card:7});
  const immediate=a({moment:"at-step",card:7});
  const next=a({moment:"pair",card:7});
  const start=frozenMoment("rest").seven.corners;
  const half=frozenMoment("pair").seven.corners;
  const end=frozenMoment("standing").seven.corners;
  const {consequence}=authority.afterStep;
  const reliable=workshop.wall;
  const [from,toward]=reliable.path;
  const delta=sub(consequence.toward,consequence.from);
  const localFrom=source.quarter.wall.pins.toward;
  const nativeReceiver=workshop.mixing.wall;
  const wall=[
    {from:"XT",toward:"YT",status:"Measured first Diagonal B",path:[from,toward]},
    {from:"YT",toward:"YT",status:"PRETEND transports the retained first terminal by the recorded signed displacement",path:[toward,add(localFrom,delta)]},
    {from:"YT",toward:"YT",status:"PRETEND last approach parallel to the retained +45° Wall",path:[
      add(localFrom,delta),add(add(localFrom,delta),sub(nativeReceiver[1],nativeReceiver[0]))]},
  ];
  const bob=bow.points;
  const motion=[sub(half[0],start[0]),sub(half[1],start[1])];
  // Compare the effect of separately elected support motion; preserve the source curve.
  const flex=bob.map((point,i)=>add(point,lerp(motion[0],motion[1],i/(bob.length-1))));
  const summarize=points=>({centerline:points,supports:bowSupports(points),chord:dist(points[0],points.at(-1)),developed:length(points)});
  const readbacks=[before,immediate,next].map(resolutionBoundary);
  return {record:{before:authority.beforeStep,at:authority.afterStep,delta,configuredDisplacement:[0,1,1],
    term:authority.material.term,turn:authority.material.turn,head:authority.placement.head,tail:authority.placement.tail,
    heldHistorical:true,writes:false,receipt:null},wall:{id:reliable.id,bearing:reliable.bearing,source:reliable.source,
      term:authority.material.term,turn:authority.material.turn,head:authority.placement.head,tail:authority.placement.tail,
      path:wall,reciprocal:wall.map(leg=>leg.path.map(project)),installed:null},
    bow:{source:bow.source,originatingHead:bow.head,originatingTail:bow.tail,
      sample:bow.sampleLength,endChord:bow.chord,before:summarize(bob),at:summarize(bob),subsequent:summarize(flex),
      subsequentSupportMotion:motion,loaded:null},
    boundary:{readbacks,commutes:projectionCommutes(start,half,end,.5),
      stationarySIX:workshop.world.frame,tableCamera:workshop.world.camera,
      projectionsThroughBothViews:true,physicalStation:null},
  };
}

export function observation(slice=2) {
  const record=workshop.slices.registrations[slice];
  if(!record) throw new RangeError("Choose an inherited Bellows section.");
  const eye=record.observedFrom;
  const at=record.reference;
  const view=unit(sub(at,eye));
  const blocked=record.occlusions[0]?.hit ?? null;
  const z=-1.01;
  const door=add(eye,scale(view,(z-eye[2])/view[2]));
  const side=.18,vertical=.14;
  const opening=footprint(door,side,vertical,X,Y);
  const backing=add(door,scale(view,.02/view[2]));
  const slant=sub(backing,door);
  const strain=[side/2-Math.abs(slant[0]),vertical/2-Math.abs(slant[1])];
  const normal=unit(cross(sub(record.section[1],record.section[0]),sub(record.section[2],record.section[1])));
  const half=.15;
  const material=[sub(at,scale(normal,half)),add(at,scale(normal,half))];
  const sections=finiteSections(material);
  const lineNormal=dot(sub(material[1],material[0]),normal);
  const t=dot(sub(at,material[0]),normal)/lineNormal;
  const eyeSection=lerp(material[0],material[1],t);
  const light=source.common.optics.light;
  return {
    source:{frozen:record.index,angle:record.angle,netting:record.netting.source,light:light.source},
    inherited:{angles:workshop.slices.angles,authoredMisses:workshop.slices.finiteIntersections,
      centerRaysOccluded:workshop.slices.centerRaysOccluded,nativeHit:blocked,actualTime:null},
    section:{point:at,boundary:record.section,normal,basis:record.basis,rayIncidence:dot(view,normal)},
    regarding:{eye,toward:at,line:[eye,at],direction:view},
    light:{id:light.id,line:[light.from,light.toward],independent:true},
    aperture:{from:door,toward:backing,opening,profile:[side,vertical,.02],normal:Z,
      projectedSlant:slant,clearance:strain,rayFits:strain.every(n=>n>0),cutAuthorization:null,
      eyeRayContacts:[door,backing],compareNative:blocked,physicalLeftInPlace:true},
    comparator:{scope:"The uncut native assembly still occludes. This independent finite sample and PRETEND open window meet one elected ray and section.",
      line:material,profile:[profiles.width,profiles.thickness],sections,
      sectionParameter:t,sectionPoint:eyeSection,incidence:dist(eyeSection,at),
      reciprocal:eyeSection && project(eyeSection),inverse:dist(unproject(project(eyeSection)),eyeSection)},
    netting:record.netting,physicalCapture:null,recording:null,receipt:null,
  };
}

export function gauge(address=12) {
  if(!Number.isInteger(address)||address<0||address>24) throw new RangeError("Use one inherited A04 address.");
  const angle=Math.PI*address/48;
  const direction=[Math.cos(angle),0,-Math.sin(angle)];
  const radii=[1,1.5,2];
  return {title:"THIS ONE OSCILLATIONING AIRINESS GAUGE",address,angle:angle*180/Math.PI,
    source:"fourteenth-gauge.md; round-nine-appointmenting.txt §EIGHT",where:"FOUR, signed return FROM THREE relative to FIVE",
    center:w.surface,direction,points:radii.map(r=>add(w.surface,scale(direction,r))),
    chart:{u:X,v:scale(Z,-1),normal:Y},radii,variances:radii.map(r=>r-radii[1]),
    selectedBoundary:"First paired interval",turn:authority.material.turn,
    pressure:null,physicalMeasuringLaw:null,thresholds:null};
}

export function fWitness() {
  return {predecessor,sourceDigest,catchUp:catchUp(),needle:needleControls(),seat:seatedRegistration(),
    bridge:finiteBridge(),boundsControl:finiteBridge(2,{width:.17,thickness:.02}),
    seam:seamAndWedging(),frozen:frozenConsequences(),gauge:gauge(),
    observation:workshop.slices.angles.map((_,i)=>observation(i)),physicalReceipt:null};
}
