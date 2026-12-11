import ninth from "../../constitutional-invariants/ninth-geometry-witness.json" with {type:"json"};
import origin from "../../constitutional-invariants/expectations.json" with {type:"json"};
import atlas from "../machine-atlas/third/measurements.json" with {type:"json"};
import composition from "./composition.json" with {type:"json"};
import seamRegistration from "./fourteenth-geometry-authority.json" with {type:"json"};
import {composeSeventeenthBAtRest} from "./seventeenth-b-at-rest.mjs";
import {composeSeventeenthBSupport} from "./seventeenth-b-support.mjs";
import {composeSeventeenthSuccession} from "./seventeenth-succession.mjs";
import {evaluateSeventeenthPocketing} from "./seventeenth-purchase.mjs";
import {composeSeventeenthCQuarter} from "./seventeenth-c-quarter.mjs";

export const SEVENTEENTH_C_PASSAGE_PREDECESSOR = "5d34439084a15e2b5db13210a8967f3d01388377";
const base = "docs/architecture/inspectioning/one-working-machine/";
const revision = SEVENTEENTH_C_PASSAGE_PREDECESSOR;
const cite = (path,fragment=null) => ({revision,path,fragment});
const sources = {
  chart:cite("docs/architecture/constitutional-invariants/ninth-geometry-witness.json"),
  localMoment:cite("docs/architecture/constitutional-invariants/expectations.json"),
  authorship:cite("lib/public_situation_machine_turn_zero/architecture/tenth_material/authorship.ex"),
  reference:cite("lib/public_situation_machine_turn_zero/grounding/seventeenth_reference.ex"),
  turn:cite("lib/public_situation_machine_turn_zero/architecture/tenth_material/seventeenth_turn.ex"),
  backPlane:cite("lib/public_situation_machine_turn_zero/architecture/tenth_material/passage.ex"),
  computers:cite(base+"engineering-storybooking/follow-the-material/README.md"),
  needle:cite(base+"seventeenth-b-support.md","quilling-stitching-needle-collar-and-the-return-bearing"),
  holding:cite(base+"seventeenth-succession.md","holding-and-the-two-lockings"),
  longhouse:cite("docs/architecture/inspectioning/machine-atlas/third/joints-witness.json"),
};
const add = (a,b) => a.map((n,i)=>n+b[i]);
const sub = (a,b) => a.map((n,i)=>n-b[i]);
const scale = (a,k) => a.map(n=>n*k);
const dot = (a,b) => a.reduce((sum,n,i)=>sum+n*b[i],0);
const length = a => Math.hypot(...a);
const distance = (a,b) => length(sub(a,b));
const unit = a => scale(a,1/length(a));
const point = value => Array.isArray(value)&&value.length===3&&value.every(Number.isFinite);
const near = (a,b) => point(a)&&point(b)&&distance(a,b)<1e-9;
const clean = a => a.map(n=>Math.abs(n)<1e-12 ? 0 : n);
const flatten = a => [a[0],0,a[2]];
const extent = (name,value,unit="extent") => ({name,value,unit});
const chartPoint = (chart,[u,v,w=0]) => add(chart.center,add(scale(chart.basis[0],u),
  add(scale(chart.basis[1],v),scale(chart.basis[2],w))));
const chartCoordinates = (chart,p) => chart.basis.map(axis=>dot(sub(p,chart.center),axis));
const chartReadback = (p,from,toward) => chartPoint(toward,chartCoordinates(from,p));
const station = (id,name,p,paths,measurements,standing,source) => ({
  id,name,point:p,paths,measurements,standing,source,type:"passage",
});

const frame = composeSeventeenthBAtRest();
const support = composeSeventeenthBSupport(frame);
const native = composeSeventeenthSuccession();
const quarter = composeSeventeenthCQuarter();
const rooming = atlas.reinspection.roomings[0];
const cross = ninth.measures.cross;
const here = ninth.measures.crossing;
const roomingOffice = "rooming:pretend/01";
const requiredPocketing = roomingOffice+"/pocketing/01";
const requiredHead = rooming.first;
const wallSource = native.wall.source;
const computer = composition.things.find(thing=>thing.id==="computer");
const groundwardComputer = composition.things.find(thing=>thing.id==="rp-computer");
const reciprocalComputer = composition.things.find(thing=>thing.id==="pp-computer");
const cloth = support.returnBearing;
const physicalStop = native.holding.nativeRefusal;

function retainedReference(value) {
  if (!value || typeof value.id!=="string" || !value.id.startsWith("here-here:") ||
      typeof value.pittoning!=="string" || !value.file || !value.segmentation?.startsWith(requiredPocketing+"/") ||
      value.receipt!==null || !Array.isArray(value.address) || value.address.length!==2) return null;
  const [u,v] = value.address;
  const registered = evaluateSeventeenthPocketing({u,v,sourceId:value.hereHere ?? "",
    sourceRevision:value.sourceRevision ?? ""});
  return registered.ok && near(value.anchor,registered.sourcePoint) ? value : null;
}

function relativeFlat(reference) {
  const [u,v] = reference?.address ?? [0,0];
  const placement = evaluateSeventeenthPocketing({u,v});
  const corners = placement.sourceFootprint;
  return {id:reference?.id ?? "prepared-relative-flat",anchor:reference?.anchor ?? cross.center,
    relativeHead:[0,0],head:corners[0],corners,receivingCorners:placement.receivingFootprint,
    source:sources.chart,
    classification:reference ? "registered finite WEDGING projection" : "prepared constitutional projection",
    physicalMonitorCalibration:null};
}

function headFor(material,reference) {
  const flat = relativeFlat(reference);
  const from = origin.squares.comparisonHere;
  const toward = origin.squares.comparisonNext;
  const zeroeth = {id:origin.squares.zeroeth,from,toward,direction:unit(sub(toward,from)),
    registered:material?.zeroeth?.id===origin.squares.zeroeth && near(material.zeroeth.from,from) &&
      near(material.zeroeth.toward,toward) && near(material.zeroeth.direction,unit(sub(toward,from))),
    source:sources.localMoment};
  const projected = flat.head;
  const hereHead = chartReadback(projected,cross,here);
  const inverse = chartReadback(hereHead,here,cross);
  const road = {from:ninth.road.from,toward:ninth.road.toward,direction:unit(sub(ninth.road.toward,ninth.road.from))};
  const nativeHead = near(material?.pointer?.head,requiredHead) ? material.pointer.head : requiredHead;
  const roomingDirection = rooming.u;
  const angle = (a,b) => Math.acos(Math.max(-1,Math.min(1,dot(a,b))))*180/Math.PI;
  return {flat,zeroeth,road,roomingDirection,nativeHead,
    nativeTail:point(material?.pointer?.tail) ? material.pointer.tail : null,
    headToNativeDelta:clean(sub(nativeHead,projected)),headToNativeDistance:distance(nativeHead,projected),
    hereHead,inverse,inverseResidual:distance(projected,inverse),
    roadDotZeroeth:dot(zeroeth.direction,road.direction),
    roadAngleZeroeth:angle(zeroeth.direction,road.direction),
    projectedAngleZeroeth:angle(zeroeth.direction,roomingDirection),
    nativeCorrespondence:null};
}

function needleFor(head) {
  const vertical = cloth.needle.nativeShaft;
  const collar = cloth.collar.retainedPose.native;
  const plan = clean(flatten(sub(vertical[0],collar)));
  const inclinedHit = native.needle.hereHereIncidence.point;
  const depth = [Math.abs(cloth.centers.rear[2]-support.staging.seat.from[2]),
    Math.abs(support.staging.seat.from[2]-cross.center[2]), -Math.abs(vertical[0][2]-cross.center[2])];
  const signedRearDifference = clean(sub(cloth.centers.rear,cloth.needle.incidences.rearCenter.finite));
  return {
    rear:cloth.centers.rear,vertical,collar,
    planFromCollar:plan,planOffset:length(plan),
    collarWithinVerticalInterval:collar[1]>=vertical[0][1]&&collar[1]<=vertical[1][1],
    reciprocal:cloth.axisOffers.signedReference,lowerRail:cloth.rail,
    rearAxisDistance:cloth.needle.incidences.rearCenter.distance,
    rearFiniteDistance:cloth.needle.incidences.rearCenter.finiteDistance,
    signedRearDifference,absoluteRearDifference:signedRearDifference.map(Math.abs),
    depthParticulars:depth,summedDepth:depth.reduce((a,b)=>a+b,0),
    earlierInclined:{hit:inclinedHit,angle:native.needle.perpendicular.rotationDegrees,
      eighths:native.needle.perpendicular.eighths,inverseResidual:native.needle.inverseResidual,
      reportedResidual:native.needle.nativeResidual,reportedTwoMiss:native.needle.hereHereIncidence.issuanceMiss,
      projectedHeadResidual:clean(sub(head.flat.head,inclinedHit))},
    verticalPlaneDistance:Math.abs(vertical[0][2]-cross.center[2]),
    reversalEndpointCheck:cloth.reversal.switchedRailUpperCheck,
    source:sources.needle,mounted:false,completeInverse:null,
  };
}

function holdingFor(materialState,grounding,selected,custody) {
  const active = selected===materialState?.draft && custody!==null;
  const supplied = selected?.rezippered===true && custody!==null;
  const lockings = grounding?.lockings;
  const closure = selected?.contraption?.valveClosure;
  const retainedClosure = supplied && closure?.term===selected.term && closure?.source===selected.source &&
    closure?.incomingAfter===false && closure?.receipt===null ? closure : null;
  return {
    surveyBounds:native.holding.bounds,gross:native.holding.gross,free:native.holding.selectedFree,
    seatPlanOverlap:support.staging.comparison.unitSurveyPlanIntersectionArea,
    longhousePlanOverlap:support.staging.comparison.footprintIntersectionArea,
    surveyContacts:native.holding.ribbon.contacts,anchor:support.things.mixing.point,
    lockings:{
      incoming:{...native.holding.incoming,open:lockings?.incoming ?? null,
        normalResidual:support.wall.valve.signedReferenceOffset,
        finitePinDistance:support.wall.valveToPin.distance,closedForTerm:retainedClosure!==null,retainedClosure},
      outgoing:{...native.holding.outgoing,open:lockings?.outgoing ?? null},
    },
    disposition:active ? "Intermediate computational Holding for this TERM" :
      supplied ? "Retained prior Mixing Region account for this furnished TERM" :
        "Surveyed Mixing Region and native refusals",
    originalBearing:custody ? {pocketing:retainedReference(custody.reference)?.id ?? null,
      rooming:selected.room,origin:custody.origin?.id ?? null,source:custody.source,
      anchor:custody.reference?.anchor ?? null,bearing:selected.wedging?.bearing ?? null,
      chart:custody.reference?.hereHere ?? null} : null,
    availableForMaterial:active,
    nativeRefusal:physicalStop,boundaryProfile:null,physicalSeal:null,receipt:null,
  };
}

function distinctPocketings(grounding,viewing) {
  const records = [...(grounding?.earlierReferences ?? []),grounding?.particularReference]
    .map(retainedReference).filter(Boolean);
  const selected = records.find(record=>record.id===viewing?.id && near(record.anchor,viewing.anchor));
  const origin = selected?.pittoning ?? grounding?.pittoning?.id;
  const lane = records.filter(record=>record.pittoning===origin);
  const latest = selected ?? lane.at(-1);
  if (!latest) return [];
  const counterpart = lane.findLast(record=>record.id!==latest.id &&
    record.segmentation===latest.segmentation && !near(record.anchor,latest.anchor));
  return [counterpart,latest].filter(Boolean).sort((a,b)=>records.indexOf(a)-records.indexOf(b)).map(reference=>({
    reference,flat:relativeFlat(reference),
    phase:reference.id===grounding?.particularReference?.id ? "current" : "retained earlier",
    operativePocketing:requiredPocketing,
  }));
}

function placementFor(selected,custody,materialState,grounding) {
  const reference = retainedReference(custody?.reference);
  const frameTransition = native.consequent.displacement;
  const predicted = reference ? add(reference.anchor,frameTransition) : null;
  const qualified = custody?.consequent;
  const preserved = Boolean(selected?.rezippered===true && qualified?.receipt===null &&
    qualified.occupied===false && qualified.term===selected.term && qualified.material===selected.material &&
    qualified.turn===selected.turn && near(predicted,qualified.toward) && near(reference?.anchor,qualified.from));
  const retained = (materialState?.earlier ?? []).filter(item=>item?.rezippered===true &&
    item.room===selected?.room && typeof item.term==="string" && item.term!==selected?.term);
  const mounted = support.staging.stage.wall;
  const chosen = preserved ? qualified.toward : predicted;
  const signedWallNormal = chosen ? dot(sub(chosen,mounted.origin),mounted.n) : null;
  const nearestWall = p => {
    const relative = sub(p,mounted.origin);
    const [u,v] = [mounted.u,mounted.v].map((axis,index)=>{
      const half = mounted.half_spans[index];
      return Math.max(-half,Math.min(half,dot(relative,axis)));
    });
    return add(mounted.origin,add(scale(mounted.u,u),scale(mounted.v,v)));
  };
  const tableProspect = reference ? add(seamRegistration.table.receiver,
    [reference.address[0]*.25,0,-reference.address[1]*.25]) : null;
  const tableResult = selected?.passage?.backPlane;
  const tableMatched = Boolean(preserved && selected.passage?.term===selected.term &&
    selected.passage?.origination===selected.source && selected.passage?.draftRevision===selected.revision &&
    selected.passage?.occupiedReceipt===null && near(tableProspect,tableResult?.origin) &&
    near(reference.anchor,tableResult.source));
  const priorHere = grounding?.particularReference?.id ?? null;
  return {
    selected:reference?.id ?? null,
    duringView:priorHere,prospective:predicted,consequent:preserved ? qualified.toward : null,matched:preserved,
    table:{prospective:tableProspect,consequent:tableMatched ? tableResult.origin : null,matched:tableMatched,
      receiver:seamRegistration.table.receiverId,source:sources.backPlane,
      finiteLONGHOUSEMiss:tableProspect ? distance(tableProspect,nearestWall(tableProspect)) : null},
    computationalEarlier:retained.map(item=>({term:item.term,turn:item.turn,material:item.material,
      reference:item.seventeenth?.reference?.id ?? null,toward:item.seventeenth?.consequent?.toward ?? null,
      table:item.passage?.backPlane?.origin ?? null})),
    return:preserved ? qualified.return : null,
    wall:{point:mounted.origin,normal:mounted.n,finite:mounted.points,
      normalResidual:signedWallNormal,finiteMiss:chosen ? distance(chosen,nearestWall(chosen)) : null,
      excess:support.staging.stage.extent-2*mounted.half_spans[1]},
    physicallyAlongside:null,occupied:false,receipt:null,source:sources.turn,
  };
}

function quarterFor(material) {
  const authoredPath = material?.placement?.path;
  const anchored = authoredPath?.length===9 && authoredPath.every(point) &&
    near(authoredPath[0],material.pointer?.head) && near(authoredPath.at(-1),material.pointer?.tail);

  function compare(sample,receiver) {
    if (!sample) return null;
    const relative = sub(sample,receiver.point);
    const offsets = receiver.basis.map(axis=>dot(axis,relative));
    const excess = offsets.map((offset,index)=>Math.max(0,Math.abs(offset)-receiver.profile[index]/2));
    const normalResidual = dot(relative,receiver.bearing);
    return {normalResidual,sectionCoordinates:offsets,finiteMiss:Math.hypot(normalResidual,...excess)};
  }

  return quarter.sections.map(({q,towardHere,overAcross,centerSeparation})=>{
    const sample = anchored ? authoredPath[Math.round(q*8)] : null;
    return {
      fraction:q,sourcePoint:sample,centerSeparation,
      towardHere:{...towardHere,authoredComparison:compare(sample,towardHere)},
      overAcross:{...overAcross,authoredComparison:compare(sample,overAcross)},
      developedAddress:anchored ? q*material.placement.developed : null,
      hold:"Matching normalized parameters supply a measured comparison. A material join requires its own occupied evidence.",
      occupied:false,receipt:null
    };
  });
}

function traceFor(material,head,holding,placement,succession,custody) {
  const chosen = material ? {
    term:material.term,turn:material.turn,material:material.material,source:material.source,text:material.text,
    revision:material.revision,rooming:material.room,pocketing:material.pocket,
    turnAddress:custody?.pin?.turnAddress ?? null,tailAddress:succession.wall.tail?.address ?? null,
    head:material.pointer?.head ?? null,tail:material.pointer?.tail ?? null,
    chord:material.placement?.projected ?? null,developed:material.placement?.developed ?? null,
    reservations:material.accounts?.chaining?.reservations ?? [],
  } : null;
  const item = (id,name,from,bearing,toward,source,condition,paths=[])=>({
    id,name,from,bearing,toward,source,condition,paths,
    material:chosen?.material ?? null,term:chosen?.term ?? null,
    head:chosen?.head ?? null,tail:chosen?.tail ?? null,extent:chosen?.developed ?? null,
    receipt:null,reciprocalLocality:toward ?? from,
  });
  const ray = frame.optics.centeredRegard;
  const light = frame.optics.lightRay;
  const optical = {ray,light,sameOrigin:near(ray.from,light.from),lineIsMaterial:false,
    regardSource:frame.optics.regarding.source,lightSource:frame.optics.light.source};
  return {material:chosen,optical,quarter:quarterFor(material),stopsAt:physicalStop.id,
    sections:[
      item("registered-seat","Originating seated PITTONING",frame.origin.ground,[0,1,0],frame.origin.sacral,
        sources.computers,"The Real Real Computer retains authorship; the Real Pretend Cabinet gives a survey source.",
        [[frame.origin.ground,frame.origin.one,frame.origin.sacral],[computer.anchor],[groundwardComputer.anchor]]),
      item("authored-curve","IN-Stringing, COB tracing and Doll Stitching",head.nativeHead,head.roomingDirection,head.nativeTail,
        sources.authorship,"Authored Head and Tail, directed quarter-circle and ordered Toe reservations. Physical Stitching is YELLOW.",
        succession.wall.tail?.geometry ?? []),
      item("head-projecting","Flat HERE-HERE to the FOUR chart",head.flat.head,head.road.direction,head.hereHead,
        sources.chart,"Exact readback of local coordinates. Finite issuing join is YELLOW.",
        [[...head.flat.corners,head.flat.corners[0]],[head.hereHead]]),
      item("bounded-region","Conjoint quarter-turn and DOWN UNDER approach",frame.origin.sacral,
        unit(sub(physicalStop.hit,physicalStop.from)),physicalStop.hit,sources.holding,
        "Independent native Ribbon profile refuses at Seat Pan station 24 (−.15 extent). Every following geometrical office is separately inspected.",
        [[physicalStop.from,physicalStop.hit]]),
      item("holding","NINTH Mixing Region and the two LOCKINGS",support.things.mixing.point,null,null,
        sources.holding,holding.disposition,native.holding.sections),
      item("pin","Particular RE-STEP Wall and exact Tail",native.wall.pins.center,head.road.direction,
        succession.wall.tail?.onRoad ?? null,wallSource,"Directed Wall pin retains the matching Trailing Toe. Fitted continuation YELLOW.",
        [support.wall.signedLine]),
      item("qualified-placement","Prospective and qualified OVER ACROSS",holding.originalBearing?.anchor ?? null,
        placement.prospective&&holding.originalBearing ? unit(sub(placement.prospective,holding.originalBearing.anchor)) : null,
        placement.consequent ?? placement.prospective,sources.turn,
        placement.matched ? "Explicit RE-STEP and COB RE-ZIPPERING preserve the bound Placementing." :
          "Prospective comparison. An explicit qualified RE-STEP has its own authority.",
        placement.return ? [placement.return] : []),
      item("table-receiver","Prospective Table STAGING and retained B Surface",holding.originalBearing?.anchor ?? null,
        null,placement.table.consequent ?? placement.table.prospective,sources.backPlane,
        placement.table.matched ? "The qualified B Surface retains the exact prospective Table address." :
          "Bounded Table-side prospect from the signed WEDGING.",
        placement.table.prospective ? [[placement.table.prospective]] : []),
      item("onward","FROM DOWN UNDER and LONGHOUSE-side STAGING",native.gallery.floorDatum,null,
        support.staging.stage.nativeEnd,sources.longhouse,
        "Separate finite receivers, ONWARD and UPSTANDING segments. Loaded passage and physical ALONGSIDE remain YELLOW.",
        [[native.gallery.floorDatum,native.gallery.doorDatum],support.staging.stage.wall.points]),
    ],
  };
}

export function composeSeventeenthCPassage({materialState=null,grounding=null,reference=null}={}) {
  const selectedReference = retainedReference(reference);
  const candidates = [materialState?.draft,materialState?.standing,...(materialState?.earlier ?? []).toReversed()].filter(Boolean);
  const selected = selectedReference
    ? candidates.find(item=>item.wedging?.purchase?.id===selectedReference.id) ?? null
    : candidates[0] ?? null;
  const held = selected===materialState?.draft ? materialState?.seventeenthHolding : selected?.seventeenth;
  const proposed = held?.reference ?? selected?.wedging?.purchase;
  const current = retainedReference(grounding?.particularReference);
  const active = current?.pittoning===grounding?.pittoning?.id ? current : null;
  const exactReference = selectedReference ?? retainedReference(proposed) ?? active;
  const succession = composeSeventeenthSuccession({material:selected,custody:held});
  const custody = selected && held?.pin?.turnAddress === selected.term + "/TURN" &&
    retainedReference(held.reference) && held.reference.id === selected.wedging?.purchase?.id && held.receipt===null
    ? succession.holding.computationalStanding : null;
  const head = headFor(selected,exactReference);
  const needle = needleFor(head);
  const holding = holdingFor(materialState,grounding,selected,custody);
  const placement = placementFor(selected,custody,materialState,grounding);
  const course = traceFor(selected,head,holding,placement,succession,custody);
  const midQuarter = course.quarter.find(section=>section.fraction===.5);
  const pocketings = distinctPocketings(grounding,exactReference);
  const stations = [
    station("head-zeroeth","Head of String and ZEROETH Bearing",head.flat.head,
      [[...head.flat.corners,head.flat.corners[0]],[head.hereHead],[head.nativeHead],
        [head.zeroeth.from,head.zeroeth.toward],[head.road.from,head.road.toward]],
      [extent("Relative lower-left",head.flat.relativeHead,"local"),extent("Projected Head",head.flat.head,"World"),
        extent("Native authorship Head",head.nativeHead,"World"),extent("Projected-to-native Head distance",head.headToNativeDistance),
        extent("ZEROETH to Road B direction",head.roadAngleZeroeth,"degrees"),extent("Signed chart-return residual",head.inverseResidual)],
      "The particular Flat lower-left and originating signed Bearing stand together. The native mounting correspondence is YELLOW.",sources.chart),
    station("needle-correspondence","Forward Needle and retained Sounding Cup",needle.collar,
      [needle.vertical,[needle.rear],[needle.collar],cloth.rail.paths[0],[needle.earlierInclined.hit],[head.flat.head],
        [needle.collar,add(needle.collar,needle.planFromCollar)]],
      [extent("Rear center to native finite Needle",needle.rearFiniteDistance),
        extent("Rear center to native Needle axis",needle.rearAxisDistance),
        extent("Forward Collar-to-Needle plan offset",needle.planOffset),
        extent("Signed +Y return Bearing",needle.reciprocal.fromForward,"World"),
        extent("Projected Head to inclined issuing hit",needle.earlierInclined.projectedHeadResidual,"World")],
      "The retained +Y Bearing returns. The particular forward center and occupied incidence require a measured connection.",sources.needle),
    station("material-throughing","Particular material THROUGHING",frame.origin.sacral,
      [...course.sections.flatMap(section=>section.paths),midQuarter.towardHere.path,midQuarter.overAcross.path],
      [extent("Authored projected extent",course.material?.chord ?? null),extent("Authored developed extent",course.material?.developed ?? null),
        extent("Mid-quarter authored point to TOWARD HERE finite section",midQuarter.towardHere.authoredComparison?.finiteMiss ?? null),
        extent("Mid-quarter authored point to OVER ACROSS finite section",midQuarter.overAcross.authoredComparison?.finiteMiss ?? null),
        extent("Native material station",physicalStop.station,"index"),extent("Seat Pan signed refusal",physicalStop.margin)],
      "The same authored reserve is regarded across bounded charts. The native occupied trial stops at the Seat Pan.",sources.authorship),
    station("mixing-lockings","Mixing Region and differentiated LOCKINGS",holding.anchor,
      [...native.holding.sections,...native.holding.support.flatMap(record=>record.paths),
        support.wall.signedLine,[support.wall.valve.reference]],
      [extent("Selected free volume",holding.free,"cubic extent"),extent("Seated plan overlap",holding.seatPlanOverlap,"square extent"),
        extent("LONGHOUSE plan overlap",holding.longhousePlanOverlap,"square extent"),
        extent("Valve-to-pin distance",holding.lockings.incoming.finitePinDistance),
        extent("Valve-side normal comparison",holding.lockings.incoming.normalResidual)],
      holding.disposition+". Native mounting, paired closing faces and bounded occupied Holding remain YELLOW.",sources.holding),
    station("retained-placement","Prospective Placementing and qualified Standing",
      placement.consequent ?? placement.prospective ?? support.staging.stage.from,
      [placement.wall.finite,[support.staging.stage.from,support.staging.stage.toward],
        ...(placement.return ? [placement.return] : placement.prospective ? [[placement.prospective]] : []),
        ...(placement.table.prospective ? [[placement.table.prospective]] : [])],
      [extent("Prospective UP AND OUT",placement.prospective,"World"),extent("Qualified UP AND OUT",placement.consequent,"World"),
        extent("Prospective Table B Surface",placement.table.prospective,"World"),extent("Qualified Table B Surface",placement.table.consequent,"World"),
        extent("Finite LONGHOUSE Wall miss",placement.wall.finiteMiss)],
      placement.matched && placement.table.matched ? "The exact computational Placementing survives RE-STEP and COB RE-ZIPPERING. Physical ALONGSIDE remains YELLOW." :
        "Prospective and mounted offices stand separately. The authorized operation must furnish a consequence.",sources.turn),
    station("two-pocketings","Two particular references within one ROOMING",pocketings.at(-1)?.reference.anchor ?? cross.center,
      pocketings.length ? pocketings.map(({flat})=>[...flat.corners,flat.corners[0]]) : [[...cross.corners,cross.corners[0]]],
      pocketings.map(({reference,phase})=>extent(phase+" World reference",reference.anchor,"World")),
      pocketings.length===2 ? "Two retained finite placements under the same ROOMING and seated PITTONING. Each can be regarded at its own address." :
        "Appoint two distinct finite HERE-HERE references to compare them through the one inherited ROOMING.",sources.reference),
  ];
  return {head,needle,holding,placement,pocketings,course,stations,
    material:course.material,computers:{realReal:computer,realPretend:groundwardComputer,pretendPretend:reciprocalComputer},
    authority:{regarding:true,receipt:null,actualAcquisitionDelta:0},revision};
}
