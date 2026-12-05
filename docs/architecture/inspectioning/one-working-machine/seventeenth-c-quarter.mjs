import atlas from "./composition.json" with {type:"json"};
import authority from "./fourteenth-geometry-authority.json" with {type:"json"};
import doorway from "../../geometry/diagrams/one-cubical-doorway-v13-witness.json" with {type:"json"};
import fixedPlanes from "../../constitutional-invariants/expectations.json" with {type:"json"};
import roomAtlas from "../machine-atlas/third/measurements.json" with {type:"json"};
import joints from "../machine-atlas/third/joints-witness.json" with {type:"json"};
import motor from "./motor-witness.json" with {type:"json"};
import operating from "./operating-witness.json" with {type:"json"};
import roadSource from "../../constitutional-invariants/ninth-geometry-witness.json" with {type:"json"};
import {add, cross, distance, dot, norm, sub, times} from "./model.mjs";
import {composeFourteenthGeometry, FOURTEENTH_PERPENDICULAR} from "./fourteenth-geometry.mjs";
import {projectFifteenthCross, returnFifteenthCross} from "./fifteenth-contraption.mjs";
import {composeSeventeenthSuccession, sectionTriangleOverlaps, WALL_BEARING} from "./seventeenth-succession.mjs";
import {evaluateSeventeenthPocketing} from "./seventeenth-purchase.mjs";
import {compareSeventeenthBPlanes, composeSeventeenthBAtRest} from "./seventeenth-b-at-rest.mjs";
import {composeSeventeenthBSupport} from "./seventeenth-b-support.mjs";
import {originate} from "./engineering-storybooking/follow-the-material/steering/embodied-geometry.mjs";
import {pocket, prepare, targetVertices} from "./engineering-storybooking/follow-the-material/steering/model.mjs";
import {finiteSection, projectAddress, quarterProjection, recoverSection, signedTransverse} from "./engineering-storybooking/follow-the-material/steering/projectioning.mjs";
import {VAMP_SOURCES} from "./vamp-geometry.mjs";

export const SEVENTEENTH_C_QUARTER_PREDECESSOR = "5d34439084a15e2b5db13210a8967f3d01388377";
const root = "docs/architecture/";
const here = root + "inspectioning/one-working-machine/";
const source = (path,fragment=null) => ({revision:SEVENTEENTH_C_QUARTER_PREDECESSOR,path,fragment});
const refs = {
  frame:source(root+"geometry/six-extent-framing.md"),
  apertures:source(root+"constitutional-operationings/aperture-and-seam.md"),
  embodied:source(here+"engineering-storybooking/follow-the-material/dollhouse/embodied-relationings.md"),
  law:source(root+"constitutional-operationings/round-five-appointmenting.txt","L257"),
  room:source(here+"engineering-storybooking/follow-the-material/composed-at-rest/specificationings.md"),
  wall:source(root+"geometry/re-step-wall-canonical-inheritance-2026-11-16.md"),
  table:source(root+"geometry/one-cubical-doorway-v13-2026-11-17.md","table-alternatives--locality-and-dimensions-measured-separately"),
  stock:source(root+"geometry/diagrams/one-cubical-doorway-v13-witness.json"),
  bar:source(here+"fourteenth-geometry.md"),
  cross:source(here+"fifteenth-contraption.mjs","L158"),
  course:source(here+"seventeenth-succession.mjs"),
  support:source(here+"seventeenth-b-support.md","quilling-stitching-needle-collar-and-the-return-bearing"),
  zeroeth:source(root+"constitutional-operationings/ninth-constitutional-succession.md","zeroeth-and-the-current-local-moment"),
};
const epsilon = 1e-9;
const X = [1,0,0], Y = [0,1,0], Z = [0,0,1];
const quarterAddresses = [0,.25,.5,.75,1];
const close = path => [...path,path[0]];
const size = vector => Math.hypot(...vector);
const vectorAt = (origin,basis,components) =>
  components.reduce((point,value,i)=>add(point,times(basis[i],value)),origin);
const between = (from,toward,q) => add(from,times(sub(toward,from),q));
const degrees = n => n*180/Math.PI;
const angle = (a,b) => degrees(Math.acos(Math.max(-1,Math.min(1,dot(a,b)))));
const stock = name => atlas.things.find(item=>item.id===name);
const steerer = prepare({atlas:roomAtlas,joints,operating,motor,composition:atlas});
const embodied = originate(steerer);
const grounded = composeFourteenthGeometry();
const baseline = composeSeventeenthBAtRest();
const baselineSupport = composeSeventeenthBSupport(baseline);
const {ground,seat,sacral} = baseline.origin;
const scope = "Signed Regarding comparison in the inherited World. Fitted occupied passage remains YELLOW.";

function plane(id,origin,basis,spans,which) {
  const [u,v,normal] = basis;
  const corners = [[-1,-1],[1,-1],[1,1],[-1,1]].map(([a,b])=>
    vectorAt(origin,basis,[a*spans[0]/2,b*spans[1]/2]));
  return {id,point:origin,center:origin,origin,basis,u,v,normal,extent:spans,corners,boundary:close(corners),
    signedSacral:dot(sub(sacral,origin),normal),source:which};
}

function boxPaths([low,high]) {
  const base = (v) => [[low[0],v,low[2]],[high[0],v,low[2]],[high[0],v,high[2]],[low[0],v,high[2]]];
  const bottom = base(low[1]), top = base(high[1]);
  return [close(bottom),close(top),...bottom.map((point,i)=>[point,top[i]])];
}

function line(id,from,toward,which,standing) {
  return {id,from,toward,midpoint:between(from,toward,.5),direction:norm(sub(toward,from)),length:distance(from,toward),
    source:which,standing,paths:[[from,toward]]};
}

function closest(point, from, toward) {
  const axis=sub(toward,from);
  const q=dot(sub(point,from),axis)/dot(axis,axis);
  const onAxis=between(from,toward,q);
  const finite=between(from,toward,Math.max(0,Math.min(1,q)));
  return {q,onAxis,finite,finiteDistance:distance(point,finite),axisDistance:distance(point,onAxis),delta:sub(point,finite)};
}

const centered = (frame,name,span) => plane(name,frame.center,frame.basis,span,refs.embodied);

function composePlanes() {
  const four = [fixedPlanes.squares.extent,fixedPlanes.squares.extent];
  const two = [VAMP_SOURCES.cross.width,VAMP_SOURCES.cross.width];
  const hereSquare=centered(embodied.here,"constitutional:HERE",four);
  const towardSquare=centered(embodied.next,"constitutional:NEXT",four);
  const groundPlane=plane("grounded-HERE",grounded.here.center,grounded.here.basis,four,refs.apertures);
  const groundNext=plane("groundward-NEXT",grounded.next.center,grounded.next.basis,four,refs.apertures);
  const seatedPlane=plane("seated-perpendicular-comparison",seat,[X,Y,Z],four,refs.embodied);
  const monitorFlat=plane("monitor-FOUR-projected-HERE",grounded.here.receivingFace.origin,
    grounded.here.receivingFace.basis,four,refs.apertures);
  const {cross:nativeCross} = VAMP_SOURCES;
  const cross=plane(nativeCross.id,nativeCross.center,nativeCross.basis,two,refs.cross);
  const crossTable=plane("fifteenth:TWO-cross-at-table",projectFifteenthCross(cross.center),
    FOURTEENTH_PERPENDICULAR.rotation,two,refs.cross);
  const crossUp=plane("seventeenth-c:TWO-cross-upstanding",add(crossTable.center,Y),crossTable.basis,two,refs.cross);
  const inverseResidual=Math.max(...cross.corners.map((point,i)=>distance(point,returnFifteenthCross(sub(crossUp.corners[i],Y)))));
  const pairs=[[groundPlane,groundNext],[groundPlane,seatedPlane],[groundPlane,hereSquare],[seatedPlane,hereSquare],
    [seatedPlane,cross],[groundNext,cross],[hereSquare,towardSquare],[cross,hereSquare],[cross,towardSquare],[crossTable,crossUp]];
  const folded=grounded.here.receivingFace;
  const foldingInversion=Math.max(...grounded.here.corners.map((point,i)=>
    distance(point,vectorAt(grounded.here.center,grounded.here.basis,
      folded.basis.map(axis=>dot(sub(monitorFlat.corners[i],folded.origin),axis))))));
  const zeroeth={...embodied.zeroeth,source:refs.zeroeth,localMoment:"FROM WITHIN THIS OUR CURRENT LOCAL MOMENT"};
  return {
    here:hereSquare,toward:towardSquare,ground:groundPlane,groundNext,seated:seatedPlane,monitorFlat,
    cross,crossTable,crossUp,zeroeth,
    pairs:pairs.map(([a,b])=>compareSeventeenthBPlanes(a,b)),
    fold:{direction:"monitor DOWN TOWARD the seated reference",axis:X,comparisonInverseResidual:foldingInversion,
      installedHinge:null,preparedCenterLine:[monitorFlat.center,hereSquare.center,sacral]},
    crossCorrespondence:{bearing:"YT TOWARD YT",rotationDegrees:-90,upstanding:distance(crossTable.center,crossUp.center),
      inverseResidual,towardCandidatePlane:compareSeventeenthBPlanes(towardSquare,crossUp),mounted:null},
  };
}

const squares = composePlanes();

function permanentFraming() {
  const points=baseline.reliable.points;
  return {id:"reliable-re-stepping-framing",bounds:VAMP_SOURCES.world.six,table:baseline.table,
    translation:baseline.reliable.transfer,retainedCenter:baseline.reliable.centroid,
    ground:baseline.origin.ground,worldZero:baseline.origin.zero,seat,originatingPITTONING:sacral,
    pointDisplacement:sub(baseline.reliable.centroid,baseline.table.center),
    matesOnAnnulus:points.filter(p=>p.tableStock.intersectsAnnulus).length,
    paths:[...stock("six").paths,close(points.map(p=>p.point)),[baseline.table.center,baseline.reliable.centroid],
      [baseline.origin.ground,seat,sacral]],source:refs.frame};
}

const framing = permanentFraming();
const {TWO:seatedTwo} = doorway.correspondence;
const registrations={
  zero:{id:"World ZERO",point:baseline.origin.zero}, ground:{id:"Groundward axle foot",point:ground},
  one:{id:"Seat ONE",point:seat}, two:{id:"TWO seated Eye/APERTURE reference",point:seatedTwo},
  three:{id:"THREE Table datum",point:baseline.table.center},
  twoCross:{id:squares.cross.id,point:squares.cross.center}, threeSeam:{id:"THREE SEAM",point:authority.seam.center},
  sixCeiling:{id:"full SIX ceiling",point:[seat[0],VAMP_SOURCES.world.six[1][1],seat[2]]},
  source:refs.stock,
};

function barring() {
  const {from,toward} = authority.barring;
  const native = line("seam:native-transverse-bar",from,toward,refs.bar,"Seated NINTH finite transverse bar");
  const whole = line("AI:seam/constitutional-FOUR",authority.seam.from,authority.seam.toward,refs.apertures,"Distinct FOUR-wide SEAM");
  const nativeCross = line("native:TWO-cross-medial-X",add(squares.cross.center,times(X,-1)),
    add(squares.cross.center,X),refs.cross,"Native TWO-bound medial line");
  const upstanding = line("upstanding:TWO-cross-medial-X",add(projectFifteenthCross(nativeCross.from),Y),
    add(projectFifteenthCross(nativeCross.toward),Y),refs.cross,"ONE UP Table-side proper image");
  const nativeTrial = stock("transverse-support").paths[0];
  const rear = line("native:seated-support",...nativeTrial,refs.embodied,"Independent behind-Seat bounded support trial");
  const tableStock = doorway.parts.find(part=>part.id==="doorway:transverse-u");
  const separation = closest(upstanding.midpoint,native.from,native.toward);
  const tableNearest = closest(separation.finite,upstanding.from,upstanding.toward).finite;
  const onSquare = (record,chart)=>record.paths[0].map(p=>dot(sub(p,chart.center),chart.normal));
  return {native,upstanding,whole,nativeCross,rear,tableStock:{id:tableStock.id,bounds:tableStock.standing_locality.bounds},
    directionAgreement:dot(native.direction,upstanding.direction), signedMidpointDelta:sub(upstanding.midpoint,native.midpoint),
    lengthDifference:upstanding.length-native.length,
    finiteNearest:{native:separation.finite,upstanding:tableNearest,distance:distance(separation.finite,tableNearest)},
    incidence:{nativeCross:onSquare(native,squares.cross),upstandingCross:onSquare(upstanding,squares.crossUp),
      nativeCrossOverhangEach:(native.length-squares.cross.extent[0])/2,
      upstandingCrossOverhangEach:(upstanding.length-squares.crossUp.extent[0])/2,
      nativeToward:onSquare(native,squares.toward),upstandingToward:onSquare(upstanding,squares.toward)},
    physicalJoining:null};
}

const bars = barring();

function arcRecord(id,from,toward,sign,endpoints,tableImage=false) {
  const chart=quarterProjection(from,toward,signedTransverse(from,toward,Y),sign);
  const samples=Array.from({length:33},(_,i)=>projectAddress(chart,i/32));
  const map = point => add(projectFifteenthCross(point),Y);
  const inverse = point => returnFifteenthCross(sub(point,Y));
  const table = tableImage ? {path:samples.map(({curved})=>map(curved)),centroid:map(chart.center),
    inverseResidual:Math.max(...samples.map(({curved})=>distance(curved,inverse(map(curved)))))} : null;
  return {id,chart,endpoints,samples,points:samples.map(p=>p.curved),table,
    source:refs.law,scope:"CI-139 applied to measured source endpoints in the comparison chart. No mounted arc asserted."};
}

function finiteArcSlice(arc,q) {
  const profile=[baselineSupport.onward.profile.width/2,baselineSupport.onward.profile.thickness/2];
  const sample=projectAddress(arc.chart,q);
  const offsets=[[-1,-1],[1,-1],[1,1],[-1,1]].map(([x,y])=>[x*profile[0],y*profile[1]]);
  const vertices=offsets.map(([u,v])=>finiteSection(arc.chart,profile,q,u,v));
  const triangles=[[0,1,2],[0,2,3]].map(ids=>ids.map(id=>vertices[id]));
  const stockContacts=Object.entries({"monitor":joints.stock["cb:monitor"],"seat-pan":joints.stock["cb:seat"]})
    .filter(([,bounds])=>triangles.some(triangle=>sectionTriangleOverlaps(triangle,bounds))).map(([name])=>name);
  const inverseResidual=Math.max(...vertices.map((p,i)=>{
    const inverse=recoverSection(arc.chart,profile,p);
    return inverse ? size([inverse.q-q,inverse.u-offsets[i][0],inverse.v-offsets[i][1]]) : Infinity;
  }));
  return {q,point:sample.curved,bearing:sample.tangent,basis:[sample.binormal,sample.radial],vertices,
    radialEdges:[-1,1].map(side=>finiteSection(arc.chart,profile,q,0,side*profile[1])),
    path:close(vertices),profile:times(profile,2),corridorDepth:vertices.map(p=>p[2]),
    inverseResidual,stockContacts,qualifiedOccupiedPassage:false};
}

// Both slice rectangles share their X interval. Their exact Euclidean gap is therefore the
// gap between the two finite radial segments in the common Y/Z chart.
function finiteSliceGap(first,second) {
  const a=sub(first[1],first[0]), b=sub(second[1],second[0]), delta=sub(second[0],first[0]);
  const determinant=cross(a,b)[0];
  if (Math.abs(determinant)>epsilon) {
    const q=cross(delta,b)[0]/determinant, r=cross(delta,a)[0]/determinant;
    if (q>=0 && q<=1 && r>=0 && r<=1) return 0;
  }
  return Math.min(...first.map(p=>closest(p,...second).finiteDistance),...second.map(p=>closest(p,...first).finiteDistance));
}

function quarterRegion() {
  const down=arcRecord("toward-here",squares.cross.center,sacral,-1,
    [squares.cross.id,"originating-sacral-PITTONING"]);
  const over=arcRecord("over-across",squares.cross.center,squares.toward.center,1,
    [squares.cross.id,squares.toward.id],true);
  const sections=quarterAddresses.map(q=>{
    const towardHere=finiteArcSlice(down,q),overAcross=finiteArcSlice(over,q);
    return {q,towardHere,overAcross,signedSeparation:sub(overAcross.point,towardHere.point),
      centerSeparation:distance(overAcross.point,towardHere.point),span:[towardHere.point,overAcross.point],
      finiteGap:finiteSliceGap(towardHere.radialEdges,overAcross.radialEdges)};
  });
  return {towardHere:down,overAcross:over,sections,
    law:refs.law,centerOffset:sub(over.chart.center,down.chart.center),centerDistance:distance(down.chart.center,over.chart.center),
    radii:[down.chart.radius,over.chart.radius],commonDisplayedEndpoint:squares.cross.center,
    radiiDiffer:Math.abs(down.chart.radius-over.chart.radius)>epsilon,
    bellows:{...baseline.optics.bellows,scope:"Earlier .62 Flat sections and .90 bearing radius keep their own measured office."},
    groundwardOpening:baseline.origin.opening,voice:baseline.optics.voice,
    sights:{human:baseline.optics.centeredRegard,light:baseline.optics.lightRay,pretend:baseline.optics.pretend},
    physicalReceivingConnection:null,computedOccupancy:"prepared finite local comparisons and sampled refusals"};
}

const arcs=quarterRegion();

function localCeiling() {
  const cob = doorway.parts.find(part=>part.id==="doorway:cob");
  const bounds = [0,1].map(limit=>cob.standing_locality.bounds.map(axis=>axis[limit]));
  const ceilingOrigin=between(bounds[0],bounds[1],.5);
  ceilingOrigin[1]=bounds[1][1];
  const top=plane("table-cob:corresponding-ceiling",ceilingOrigin,baseline.table.basis,[1,1],refs.stock);
  const samples=arcs.sections.flatMap(section=>[section.towardHere,section.overAcross]).flatMap(section=>section.vertices);
  const yReach=Math.max(...samples.map(p=>p[1]));
  const lateral=top.corners.map(p=>p[0]);
  const finiteGap=Math.min(...lateral)-Math.max(...samples.map(p=>p[0]));
  return {id:"seventeenth-c:contraption-ceiling",top,tableUp:squares.crossUp.center,box:bounds,
    inheritedPart:cob.id,finiteCeilingSupport:"R71 rear comparison stock",
    surface:baseline.table.surface,unitUp:sub(ceilingOrigin,[ceilingOrigin[0],bounds[0][1],ceilingOrigin[2]]),
    transportedCushion:baseline.table.uprightMaterial[0],
    transportedCushionResidual:baseline.table.uprightMaterial[0][1]-squares.crossUp.center[1],
    measuredQuarterStockHeight:yReach,measuredUpperClearance:top.center[1]-yReach,finiteLateralGap:finiteGap,
    mountedQuarterBoundary:null,wholeRoomCeiling:registrations.sixCeiling.point[1],source:refs.table};
}

const ceiling = localCeiling();

function twoPocketings(appointment) {
  const first=pocket(steerer,0);
  // The source rehearsal measures ROOM's Tail before constructing its adjacent candidate.
  const firstTail=first.distance+Math.hypot(.18,.14);
  const second=pocket(steerer,0,{room:first.room,tail:firstTail,pocketOrdinal:first.ordinal});
  const particular=Array.isArray(appointment?.address) ?
    evaluateSeventeenthPocketing({u:appointment.address[0],v:appointment.address[1]}) : null;
  return {room:first.room,frame:framing.id,originatingPITTONING:appointment?.pittoning ?? null,source:refs.room,
    retainedPITTONING:sacral,reference:appointment?.id ?? null,firstTail,particular,
    records:[first,second].map(target=>({...target,footprint:targetVertices(target),consequential:false,receipt:null})),
    sourceScope:"The inherited Pocketing constructor gives one origin and two distinct prospective addresses."};
}

function particularNeedle(pocketings, material) {
  const {needle,centers,collar,rail}=baselineSupport.returnBearing;
  const flatCorners=pocketings.records.map(record=>({pocket:record.key,relative:[0,0],world:record.footprint[0],
    bearing:"HERE-HERE FROM HERE",chartNormal:record.signedRay}));
  const active=pocketings.particular?.ok ? {relative:[0,0],world:pocketings.particular.sourceFootprint[0],
    receiving:pocketings.particular.receivingFootprint[0],basis:pocketings.particular.address,reference:pocketings.reference,
    pittoning:pocketings.originatingPITTONING} : null;
  const road=roadSource.road;
  const candidates=[
    {id:"projected-secondary-TWO-center",point:squares.cross.center},
    {id:"shared-Cup-Sailcloth-center",point:centers.rear},
    {id:"native-Inkwell-reference",point:collar.retainedPose.shaft},
    {id:"native-Collar-registration",point:collar.retainedPose.native},
    {id:"prospective-HERE-Flat-lower-left",point:flatCorners[0].world},
    ...(active?[{id:"particular-HERE-HERE-lower-left",point:active.world}]:[]),
  ].map(candidate=>({...candidate,comparison:closest(candidate.point,...needle.nativeShaft)}));
  const chart = squares.cross;
  const map = point => add(projectFifteenthCross(point),Y);
  const inverse = point => returnFifteenthCross(sub(point,Y));
  const tableChoice=map(candidates[0].point), returned=inverse(tableChoice);
  const calibratedTransfer=active ? {from:active.world,projected:map(active.world),
    returned:inverse(map(active.world)),inverseResidual:distance(active.world,inverse(map(active.world))),
    retainedReceivingHere:active.receiving,
    towardPlaneResidual:dot(sub(active.receiving,squares.toward.center),squares.toward.normal),
    towardQualified:false,source:refs.cross}:null;
  return {source:refs.support,flatCorners,active,
    custodyHead:material?.placement?.head ?? null,custodyTerm:material?.term ?? null,custodyTurn:material?.turn ?? null,
    zeroeth:squares.zeroeth,materialBearing:{name:road.bearing,from:road.from,toward:road.toward,axis:road.axis,
      angleAgainstZeroeth:angle(road.axis,squares.zeroeth.direction),angleAgainstOriginBar:angle(road.axis,bars.native.direction)},
    inheritedShaft:needle.nativeShaft,legacyIssuing:needle.opticalCounterpart,oldResidual:needle.oldResidual,
    twoPlaneMiss:needle.twoPlaneMiss,rail,centers,candidates,
    rearComponents:sub(centers.rear,needle.incidences.rearCenter.finite),calibratedTransfer,
    nativeHeadInverse:{from:tableChoice,returned,residual:distance(returned,chart.center),
      sameAsNativeNeedleAxis:closest(returned,...needle.nativeShaft).axisDistance<=epsilon,commonOpticalMount:null},
    correspondence:null,receipt:null};
}

const measurement = (name,value,unit="extent")=>({name,value,unit});
const station = (id,name,point,paths,source,measurements,standing=scope) =>
  ({id,name,title:name,point,paths,source,measurements,standing,type:"seventeenth-c-quarter"});

export function composeSeventeenthCQuarter({material=null,custody=null,appointment=null}={}) {
  const inherited=composeSeventeenthSuccession({material,custody});
  const wall={...inherited.wall,appointment:"THIS NEXT APPROACHING LANDINGING FROM HERE",bearing:WALL_BEARING,
    prospective:squares.toward,frame:framing.id,installedAttachment:null,
    consequential:inherited.consequent.authoritativeStanding};
  const pocketings=twoPocketings(appointment);
  const needle=particularNeedle(pocketings,material);
  const stations=[
    station("c-reliable-framing","Reliable RE-STEPPING framing",framing.retainedCenter,framing.paths,refs.frame,[
      measurement("Ground-to-Table signed translation",framing.translation),
      measurement("Reliable Point displacement",framing.pointDisplacement),
      measurement("Whole frame",sub(framing.bounds[1],framing.bounds[0])),
    ],"The ONE displacement is appointed. The unchanged four finite attachments have separate dispositions."),
    station("c-local-ceiling","Table UNIT and contraption ceiling",ceiling.top.center,
      [...boxPaths(ceiling.box),ceiling.top.boundary,[ceiling.surface,ceiling.tableUp],
        [ceiling.tableUp,ceiling.transportedCushion]],refs.table,[
        measurement("Table-side ONE UP",ceiling.tableUp),
        measurement("Transported Cushioning residual",ceiling.transportedCushionResidual),
        measurement("Finite ceiling to sampled quarter lateral gap",ceiling.finiteLateralGap),
      ]),
    station("c-particular-wall","THIS NEXT APPROACHING LANDINGING FROM HERE",wall.pins.center,
      [close(wall.pins.corners),[wall.pins.from,wall.pins.toward],squares.toward.boundary,
        ...(wall.tail.ok?wall.tail.geometry:[])],refs.wall,[
        measurement("Signed Diagonal B pin",wall.pins.axis,""),measurement("Finite pin length",wall.pins.length),
      ],"XT TOWARD YT TOWARD YT TOWARD YT. The selected prospective Footing, the consequential pin and the whole framing have separate custody."),
    station("c-two-pocketings","Two Pocketings within one ROOMING",pocketings.records[0].center,
      [...pocketings.records.map(record=>close(record.footprint)),pocketings.records.map(record=>record.center),
        [ground,seat,sacral]],refs.room,[
        measurement("First Pocketing",pocketings.records[0].center),
        measurement("Adjacent Pocketing",pocketings.records[1].center),
      ],"The bounded preceding ROOM rehearsal supplies two separately addressable prospective footprints in one ROOMING."),
    station("c-three-squares","HERE and TOWARD FOURs, transverse TWO CROSS",squares.here.center,
      [squares.here.boundary,squares.toward.boundary,squares.ground.boundary,squares.cross.boundary,squares.crossUp.boundary,
        [squares.zeroeth.from,squares.zeroeth.toward]],refs.apertures,[
        measurement("HERE center",squares.here.center),measurement("TOWARD center",squares.toward.center),
        measurement("Native TWO CROSS center",squares.cross.center),measurement("ONE UP TWO CROSS center",squares.crossUp.center),
        measurement("Proper reciprocal residual",squares.crossCorrespondence.inverseResidual),
      ]),
    station("c-transverse-barring","Originating and ONE UP transverse bars",bars.native.midpoint,
      [...bars.native.paths,...bars.upstanding.paths,...bars.whole.paths,...bars.rear.paths,[bars.native.midpoint,bars.upstanding.midpoint]],
      refs.bar,[measurement("Originating finite bar",bars.native.length),measurement("Table-side medial bar",bars.upstanding.length),
        measurement("Signed midpoint difference",bars.signedMidpointDelta)],"The bars retain two source localities and the independent FOUR-wide SEAM."),
    station("c-quarter-region","Conjoint quarter-turn Sectionings",sacral,
      [squares.ground.boundary,squares.seated.boundary,arcs.towardHere.points,arcs.overAcross.points,arcs.groundwardOpening.samples,
        ...arcs.sections.flatMap(section=>[section.towardHere.path,section.overAcross.path]),[ground,seat,sacral]],refs.law,[
        measurement("Compared circles' center offset",arcs.centerOffset),measurement("TOWARD HERE and OVER ACROSS radii",arcs.radii),
        measurement("Paired halfway separation",arcs.sections[2].centerSeparation),
        measurement("Finite material Sectioning gap halfway",arcs.sections[2].finiteGap),
      ],"The two finite signed CI-139 comparisons retain their endpoints. The mounted transition is YELLOW."),
    station("c-needle-centers","Lower-left Head, ZEROETH and Needle",needle.inheritedShaft[0],
      [needle.inheritedShaft,[needle.materialBearing.from,needle.materialBearing.toward],[squares.zeroeth.from,squares.zeroeth.toward],
        ...needle.flatCorners.map(head=>[head.world]),...needle.candidates.map(candidate=>[candidate.point,candidate.comparison.finite])],
      refs.support,[measurement("Lower-left relative Flat address",[0,0],""),
        measurement("Finite Needle-to-rear center distance",needle.candidates[1].comparison.finiteDistance),
        measurement("Material Bearing to inherited comparison ZEROETH",needle.materialBearing.angleAgainstZeroeth,"degrees"),
      ],"A lower-left Flat address and a reversible signed comparison are measured. The corresponding fitted Needle center is YELLOW."),
  ];
  return {revision:SEVENTEENTH_C_QUARTER_PREDECESSOR,framing,ceiling,wall,pocketings,squares,bars,
    planes:squares.pairs,registrations,arcs,sections:arcs.sections,needle,stations,
    standing:{regarding:true,computedOnward:false,physicalReceipt:null,installed:false}};
}
