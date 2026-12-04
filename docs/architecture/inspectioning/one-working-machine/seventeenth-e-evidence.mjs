import composition from "./composition.json" with {type:"json"};
import motor from "./motor-witness.json" with {type:"json"};
import {architecture as a, authority, events, frozenMoment} from "./seventeenth-d-turn.mjs";
import {registeredTable} from "./seventeenth-d-architecture.mjs";
import {dist, mean, sub, unit} from "./seventeenth-d-material.mjs";

export const predecessor = "2916b5d2aeb5fe956376867b9f5e847ea8648a12";
const atlas = "docs/architecture/inspectioning/one-working-machine/";
const geometry = "docs/architecture/geometry/";
const place = (file, fragment) => ({revision:predecessor,path:atlas+file,fragment});
const historical = (file, fragment) => ({revision:predecessor,path:geometry+file,fragment});
const native = id => composition.things.find(thing => thing.id === id);

const here = [
  ["Originating Needle Purchase", "FROM DOWN UNDER through sacral PITTONING", "Origin retained; fitted departure YELLOW", place("seventeenth-b-support.mjs")],
  ["Seated locality", "ACROSS ONE · UP ONE · ONE ON ONE", "Signed seats and Pan registered; pivot mounting YELLOW", place("seventeenth-c-quarter.mjs")],
  ["Opening to the Projectioning Cross", "FROM TWO toward the particular Pocketing", "Cross and aperture charts retained", place("seventeenth-c-quarter.mjs")],
  ["SEAM TOWARD Fashioning", "FROM TWO TOWARD THREE · Table at TWO AND A HALF", "Tuple address and World Table kept separately", place("seventeenth-d-lip.mjs")],
  ["Intervening reciprocal Relationing", "FROM FIVE THROUGH FOUR TOWARD THREE", "Perpendicular FOURs stay differentiated", place("seventeenth-c-quarter.mjs")],
  ["Reciprocal Regarding", "Recover the material fashioned FROM TWO INTO THREE", "A/B bound readbacks; fitted purchase YELLOW", place("seventeenth-c-passage.mjs")],
  ["Reliable AT REST", "SIX stands throughout the TURN", "Reliable framing remains present", historical("six-extent-framing.md")],
  ["Particular Deformationing", "SEVEN restored THROUGHBY Projectioning", "Exact inherited interpolation; loaded law YELLOW", place("seventeenth-d-material.mjs")],
  ["Bow String", "Curvature, closure and centerline standing THROUGH EIGHT", "Native Closure Bow; loaded transfer YELLOW", place("motor-witness.json")],
  ["NINTH Perch and doorway", "Conjoint Regarding TOWARD the REAL PRETEND TERRESTRIAL COMPUTER", "Read-only resource and NINTH references; mounted Door YELLOW", place("seventeenth-c-passage.md")],
];

const over = [
  ["Groundward ancestry", "Reciprocal signed chart can return the same datum. Independent fitted reverse face YELLOW."],
  ["Seated bearing", "Compare the carried frame and independent ONE ON ONE. Occupied pivot support YELLOW."],
  ["Projectioning Cross", "Retained A/B cross bases supply a reciprocal comparison. Physical plane transfer YELLOW."],
  ["Particular Table readback", "B's prospective and qualified placements retain the same TERM and TURN."],
  ["Transverse reference", "The several FOURs retain separate signed relations. Material interface YELLOW."],
  ["Return THROUGH FOUR", "Exact inherited material address and Bearing survive reciprocal Regarding."],
  ["Reliable AT REST", "SIX and invariant Camera persist through this comparison."],
  ["SEVEN Projectioning", "Same interpolated and rigid corners through the proper Table map."],
  ["Bow String inquiry", "Native curved Closure Bow behind the comparison. Loaded reciprocal Bow YELLOW."],
  ["Perch and resource inquiry", "Native NINTH Flat and read-only resource ancestry. Opposite Door mount YELLOW."],
];

const traces = item => item.paths.map(path => path.map(point => [...point]));
const square = ({id,center,u,v,normal,boundary}) => ({id,center,u,v,normal,boundary});
const bearings = a.support.returnBearing;
const {seatBack,pan,cloth,collar,axle,mixing,soundingCup} = a.support.things;
const {here:hereSquare,toward,ground,seated,monitorFlat,cross,crossTable} = a.quarter.squares;
const {groundward,worldZero,pittoning} = a.ante;
const {hip,table} = a.common;
const {hingeCandidate,finiteHingeMiss} = frozenMoment("standing").lip.folding;
const lip = frozenMoment("standing").lip;
const {bow,head,initialTail,tail,finalTail,varianceInHeldFrame} = motor.composition.closure;
const staging = a.support.staging.stage;
const surveyedWidth = sub(mixing.bounds[1],mixing.bounds[0]);
const wall = a.quarter.wall;
const foot = a.anatomy[0].footRoles.operative;
const nativeRefusal = authority.afterStep.physicalPassage;
const cylinderCenter = [a.common.groundward.purchase[0],mixing.bounds[0][1],a.common.groundward.purchase[2]];

export function registeredEvidence() {
  return {
    predecessor,
    cards:here.map(([name,office,standing,source],index)=>({index,id:"rail-line/"+index,name,office,standing,source,
      reverse:{office:over[index][0],standing:over[index][1]}})),
    origins:{
      worldZero,groundward,seat:a.common.origin.seat,pittoning,hip:hip.origin,hipSpacing:hip.nativeSpacing,
      hipProxy:a.anatomy[0].turningProxy,
      carriedZero:worldZero.map((value,index)=>value+(index===1 ? 1 : 0)),
      carriedAlternative:groundward.map((value,index)=>value+(index===1 ? 1 : 0)),
      groundUp:1,oneFromWorldZero:sub(a.common.origin.seat,worldZero),
      mountingAcquisition:bearings.rail,
      cup:bearings.centers.rear,collar:collar.point,cloth:cloth.rearLowerMidpoint,
      nativeNeedle:bearings.needle.nativeShaft,
      purchase:{angle:bearings.collar.comparison.historicalSignedPurchase,source:bearings.collar.comparison.source,
        status:"Historical signed Purchase · exact commissioned TURN's mounted Purchase YELLOW"},
      needleDirection:unit(sub(...bearings.needle.nativeShaft.toReversed())),
      originalFrom:authority.placement.head,originalToward:authority.placement.tail,
      signedFashioning:authority.origin.bearing,
      supportedMount:null,
    },
    planes:[ground,seated,hereSquare,toward,monitorFlat,crossTable].map(square),
    world:{table:table.center,surface:table.surface,camera:table.camera.origin,tableAtTuple:2.5,here:hereSquare.center,
      chart:registeredTable,eye:a.common.optics.eye.point ?? a.common.optics.eye.origin,
      ninth:monitorFlat.center,reliableCenter:a.quarter.framing.retainedCenter,frame:a.quarter.framing.bounds,apron:a.apron.panels,understage:a.apron.understage,
      paths:[...a.fixedPaths,...traces(axle)],seam:a.apron.seam,body:a.anatomy[0].paths,
      carried:[...traces(seatBack),...traces(cloth),...traces(collar),...traces(soundingCup)],
      pan:traces(pan),panBounds:pan.bounds,cup:traces(soundingCup),reliableWall:traces(native("longhouse-wall"))},
    mixing:{center:cylinderCenter,radius:Math.min(surveyedWidth[0],surveyedWidth[2])/2,
      floor:mixing.bounds[0][1],surveyCeiling:mixing.bounds[1][1],
      panUnderside:pan.bounds[0][1],surveyToPan:pan.bounds[0][1]-mixing.bounds[1][1],
      shape:"PRETEND cylinder circumscribed in native survey plan",nativeBounds:mixing.bounds,source:mixing.source,
      native:traces(mixing),axle:traces(axle),nativeBridge:traces(native("bridge")),
      wall:[staging.from,staging.nativeEnd],stageSource:staging.source,
      folder:authority.folder,file:authority.origin.file,
      lockings:authority.beforeStep.lockings,physicalReceipt:null},
    bow:{source:place("motor-witness.json"),points:bow,from:bow[0],toward:bow.at(-1),head,initialTail,tail,finalTail,
      centerline:bow[Math.floor(bow.length/2)],varianceInHeldFrame,
      sampleLength:bow.slice(1).reduce((sum,p,index)=>sum+dist(p,bow[index]),0),
      chord:dist(bow[0],bow.at(-1)),bearing:unit(sub(bow.at(-1),bow[0])),
      loadedCurvature:null,priorComparison:historical("layering-zero-continuation.md","L13")},
    scales:{cage:1,course:10,framing:6,hereSquare:4,rooming:6,pocketing:4,footingTrial:1.5,
      footing:foot,footingTurn:1/8,framingTurn:1/4,
      halves:Object.fromEntries(["six","four","foot"].map(id=>[id,frozenMoment("rest",id).ribbon.half])),
      receiver:{native:.9,comparison:1,residual:.1,physicalOffice:null}},
    wall:{id:wall.id,bearing:wall.bearing,path:[wall.pins.from,wall.pins.toward],
      legs:wall.legs.map(({from,toward,knownExtent})=>({from,toward,knownExtent})),
      source:wall.source,alignment:null},
    frozen:events.map(({id,stage,seven,name})=>{
      const {seven:geometry,body}=frozenMoment(id);
      return {id,name,stage,recorded:authority[stage],seven,body:body.name,
        comparison:{corners:geometry.corners,rigid:geometry.rigid,excursion:geometry.excursion,
          chordShortfall:geometry.chordShortfall}};
    }),
    material:authority.material,
    slices:{angles:a.slices.frames.map(frame=>frame.angle),
      registrations:a.slices.frames,
      netting:{source:a.slices.netting?.source ?? a.slices.net?.source ?? place("seventeenth-d-architecture.mjs")},
      finiteIntersections:0,centerRaysOccluded:3,mountedTime:null},
    discrepancies:{hingeMiss:finiteHingeMiss,hingeCandidate,hingeNative:mean(lip.folding.nativeUpperEdge),
      cobOffset:lip.cob.relative,cobReference:lip.cob.standing,arcStart:lip.cob.imageFrom,
      cupFinite:bearings.needle.incidences.rearCenter.finiteDistance,
      cupAxis:bearings.needle.incidences.rearCenter.distance,
      collarPlan:.160484203,
      valvePlane:wall.valve.signedReferenceOffset,valvePin:.641864278,
      pan:nativeRefusal,quarterRadii:a.quarter.arcs.radii,
      ceilingLateral:a.quarter.ceiling.finiteLateralGap,ceilingVertical:a.quarter.ceiling.measuredUpperClearance,
      seatedOverlap:.64,wallOverlap:0,support:null},
  };
}
