import composition from "./composition.json" with {type: "json"};
import fifteenth from "./fifteenth-contraption-authority.json" with {type: "json"};
import fourteenth from "./fourteenth-geometry-authority.json" with {type: "json"};
import joints from "../machine-atlas/third/joints-witness.json" with {type: "json"};
import {FOUNTAIN_GEOMETRY_SOURCES} from "./fountain-geometry.mjs";
import {composeSeventeenthPurchase} from "./seventeenth-purchase.mjs";

export const SEVENTEENTH_B_AT_REST_REVISION = "d97abd638e9f83c5d45fe5e491b0fd50e2e7fcba";
const epsilon = 1e-9;
const X = [1, 0, 0];
const Y = [0, 1, 0];
const Z = [0, 0, 1];
const {body: native} = FOUNTAIN_GEOMETRY_SOURCES;
const {datum: tableCenter, surface: tableSurface, basis: tableBasis, radius, bore} = fifteenth.table;
const rest = composeSeventeenthPurchase();
const thing = id => composition.things.find(record => record.id === id);
const atlasPath = "docs/architecture/inspectioning/machine-atlas/third/";
const jointSource = atlasPath + "joints-witness.json";
const standingSource = "engineering-storybooking/follow-the-material/bodily-standing/specificationings.md";
const wall = joints.exchange.longhouse;

const add = (a, b) => a.map((n, i) => n + b[i]);
const sub = (a, b) => a.map((n, i) => n - b[i]);
const scale = (v, k) => v.map(n => n * k);
const dot = (a, b) => a.reduce((total, n, i) => total + n * b[i], 0);
const cross = (a, b) => [a[1]*b[2] - a[2]*b[1], a[2]*b[0] - a[0]*b[2], a[0]*b[1] - a[1]*b[0]];
const length = v => Math.hypot(...v);
const unit = v => scale(v, 1 / length(v));
const degrees = angle => angle * 180 / Math.PI;
const close = points => [...points, points[0]];
const translate = (point, from, to) => add(to, sub(point, from));
const clamp = n => Math.min(1, Math.max(-1, n));
const rx = (p, sine, cosine) => [p[0], p[1] * cosine - p[2] * sine, p[1] * sine + p[2] * cosine];
const finitePoint = point => Array.isArray(point) && point.length === 3 && point.every(Number.isFinite);
const midpoint = (a, b) => scale(add(a, b), .5);
const axisDistance = (point, anchor, bearing) => {
  const delta = sub(point, anchor);
  return length(sub(delta, scale(bearing, dot(delta, bearing))));
};

function measurement(from, toward) {
  const delta = sub(toward, from);
  const extent = length(delta);
  return {from, toward, delta, extent, bearing: extent > epsilon ? scale(delta, 1 / extent) : null,
    elevation: extent > epsilon ? degrees(Math.atan2(delta[1], Math.hypot(delta[0],delta[2]))) : null};
}

function box(low, high) {
  const vertices = [0,1].flatMap(x => [0,1].flatMap(y => [0,1].map(z =>
    [x,y,z].map((n, axis) => n ? high[axis] : low[axis]))));
  const edges = vertices.flatMap((from, i) => vertices.slice(i+1).filter(toward =>
    from.filter((value, axis) => value !== toward[axis]).length === 1).map(toward => [from,toward]));
  return {low, high, vertices, edges, dimensions:sub(high, low), center:midpoint(low, high)};
}

const corners = (origin, u, v, span) => [ [-1,-1],[1,-1],[1,1],[-1,1] ].map(([a,b]) =>
  add(origin, add(scale(u,a*span[0]/2), scale(v,b*span[1]/2))));

const ring = (origin, u, v, size) => close(Array.from({length:48}, (_, i) => {
  const angle = 2 * Math.PI * i / 48;
  return add(origin, add(scale(u,size*Math.cos(angle)),scale(v,size*Math.sin(angle))));
}));

function plane(id, origin, u, v, extent, source, shape = "rectangle", inner = 0) {
  const normal = unit(cross(u,v));
  const boundary = shape === "annulus" ? ring(origin,u,v,extent[0]/2) : close(corners(origin,u,v,extent));
  return {id, origin, u, v, normal, extent, shape, inner, boundary, source,
    signedDistance:dot(sub(origin,native.sacral),normal), standing:"signed AT REST survey in its native or explicitly named comparison chart"};
}

function intersectInterval(a,b) {
  const low = Math.max(a[0],b[0]);
  const high = Math.min(a[1],b[1]);
  return high >= low-epsilon ? [low,high] : null;
}

function rectLineRange(record, origin, direction) {
  let interval = [-Infinity,Infinity];
  for (const [i,basis] of [record.u,record.v].entries()) {
    const offset = dot(sub(origin, record.origin),basis);
    const slope = dot(direction,basis);
    const half = record.extent[i]/2;
    if (Math.abs(slope) <= epsilon) {
      if (Math.abs(offset) > half+epsilon) return [];
      continue;
    }
    const hits = [(-half-offset)/slope,(half-offset)/slope].sort((a,b)=>a-b);
    interval = intersectInterval(interval,hits);
    if (!interval) return [];
  }
  return [interval];
}

function annulusLineRange(record, origin, direction) {
  const projected = dot(sub(record.origin,origin), direction);
  const distance = axisDistance(record.origin,origin,direction);
  const outer = record.extent[0]/2;
  if (distance > outer+epsilon) return [];
  const reach = Math.sqrt(Math.max(0,outer**2-distance**2));
  if (distance >= record.inner-epsilon) return [[projected-reach,projected+reach]];
  const missing = Math.sqrt(Math.max(0,record.inner**2-distance**2));
  return [[projected-reach,projected-missing],[projected+missing,projected+reach]];
}

function lineRanges(record, point, direction) {
  return record.shape === "annulus" ? annulusLineRange(record,point,direction) :
    rectLineRange(record,point,direction);
}

function contains(record, point) {
  const delta = sub(point,record.origin);
  const projections = [record.u,record.v].map(axis=>dot(delta,axis));
  if (record.shape === "annulus") {
    const radial = Math.hypot(...projections);
    return radial >= record.inner-epsilon && radial <= record.extent[0]/2+epsilon;
  }
  return projections.every((value,i)=>Math.abs(value) <= record.extent[i]/2+epsilon);
}

function containedBy(record, container) {
  if (record.shape !== "rectangle" || !record.boundary.every(p=>contains(container,p))) return false;
  if (container.shape !== "annulus" || container.inner <= epsilon) return true;
  const delta = sub(container.origin,record.origin);
  const nearest = Math.hypot(...[record.u,record.v].map((axis,i)=>
    Math.max(0,Math.abs(dot(delta,axis))-record.extent[i]/2)));
  return nearest >= container.inner-epsilon;
}

function validPlane(record) {
  const axes = [record?.u,record?.v,record?.normal];
  return finitePoint(record?.origin) && axes.every(finitePoint) &&
    axes.every(axis=>Math.abs(length(axis)-1)<=epsilon) &&
    length(sub(cross(record.u,record.v),record.normal))<=epsilon &&
    record.extent?.length===2 && record.extent.every(n=>Number.isFinite(n)&&n>=0);
}

/** Signed plane relation and finite interval incidence in one world chart. */
export function compareSeventeenthBPlanes(first, second) {
  if (!validPlane(first) || !validPlane(second)) {
    throw new RangeError("A signed plane requires its orthonormal basis, origin and finite spans");
  }
  const {normal:a} = first;
  const {normal:b} = second;
  const normalDot = clamp(dot(a,b));
  const angleDegrees = degrees(Math.acos(Math.abs(normalDot)));
  const difference = sub(second.origin,first.origin);
  const signedOffset = dot(difference,a);
  const base = {first:first.id, second:second.id, normalDot, angleDegrees, signedOffset,
    inPlaneOffset:length(sub(difference,scale(a,signedOffset)))};
  const axis = cross(a,b);
  if (length(axis) <= epsilon) {
    const coincident = Math.abs(signedOffset) <= epsilon;
    return {...base, relation:coincident ? "coincident-plane" : "parallel",
      angularResidual:angleDegrees, intersection:null, finite:coincident ? {
        firstContained:containedBy(first,second),
        secondContained:containedBy(second,first),
      } : null};
  }
  const direction = unit(axis);
  const aDistance = dot(a,first.origin);
  const bDistance = dot(b,second.origin);
  const origin = scale(add(scale(cross(b,axis),aDistance),scale(cross(axis,a),bDistance)),1/dot(axis,axis));
  const firstRange = lineRanges(first,origin,direction);
  const secondRange = lineRanges(second,origin,direction);
  const overlaps = firstRange.flatMap(p=>secondRange.map(q=>intersectInterval(p,q)).filter(Boolean));
  const gap = overlaps.length ? 0 : firstRange.length && secondRange.length ?
    Math.min(...firstRange.flatMap(p=>secondRange.map(q=>Math.max(p[0]-q[1],q[0]-p[1],0)))) : null;
  const sections = intervals=>intervals.map(([low,high])=>[add(origin,scale(direction,low)),add(origin,scale(direction,high))]);
  const distances = (points, record)=>points.map(point=>dot(sub(point,record.origin),record.normal));
  const firstDistances = distances(first.boundary,second);
  const secondDistances = distances(second.boundary,first);
  return {...base, relation:Math.abs(normalDot) <= epsilon ? "perpendicular" : "oblique",
    angularResidual:90-angleDegrees,
    intersection:{origin,direction},
    finite:{first:sections(firstRange),second:sections(secondRange),common:sections(overlaps),
      sharedLength:overlaps.reduce((total,[low,high])=>total+Math.max(0,high-low),0),gap,
      signedFirstToSecond:[Math.min(...firstDistances),Math.max(...firstDistances)],
      signedSecondToFirst:[Math.min(...secondDistances),Math.max(...secondDistances)]}};
}

const nativePan = box(...joints.stock["cb:seat"]);
const historicCushion = box([2.66,1.10,-3.34],[3.34,1.28,-2.66]);
const nativeMonitor = box(...joints.stock["cb:monitor"]);
const glassStock = box([2.2,1.75,-1.034],[3.8,3.05,-1.025]);
const apertureCenter = rest.hereHere.center;
const nativeMonitorSurface = z => [nativeMonitor.center[0],nativeMonitor.center[1],z];
const cushion = native.contact;
const hipCenter = rest.body.hipMidpoint;
const stageFrom = midpoint(wall.points[0],wall.points[1]);
const tableOffset = rest.reliable.transfer;
const stageSource = jointSource + "#/exchange/longhouse";

function oneExtent() {
  const extent = 1;
  const delta = [extent/2,0,extent/2];
  const lower = sub(cushion,delta);
  const upper = add(add(cushion,delta),Y);
  const unitBox = box(lower,upper);
  const rooms = fourteenth.enclosure;
  const contains = point=>point.every((v,i)=>v>=lower[i]-epsilon&&v<=upper[i]+epsilon);
  const landmarkTests = Object.fromEntries(Object.entries(native.landmarks).map(([id,p])=>[id,{
    point:p,inside:contains(p), clearance:Math.min(...p.flatMap((v,i)=>[v-lower[i],upper[i]-v])),
  }]));
  const bounds = unitBox.vertices.every(p=>p.every((v,i)=>v>=rooms.low[i] && v<=rooms.high[i]));
  const support = [nativePan.low[0]-lower[0], upper[0]-nativePan.high[0],
    nativePan.low[2]-lower[2], upper[2]-nativePan.high[2]];
  return {id:"unit-volume", origin:cushion, extent, volume:extent**3,
    measuredVolume:unitBox.dimensions.reduce((a,b)=>a*b,1),
    orientation:tableBasis, box:unitBox, landmarkTests,
    rooming:{id:rooms.id,withinEight:bounds,half:"HERE",clearanceToSplit:rooms.splitZ-upper[2]},
    supportOverhang:support, source:"Human 17B § FIVE; native Cushioning contact and signed Seat chart",
    antecedents:{
      humanSquareLift:{source:"giraffe/toykitassemblementing/toy-kit-moving-image#L694",
        office:"Toy movement Twenty-Three raises the Human Square UP ONE CUBIC EXTENT over its Ground."},
      tableCOB:{id:"doorway:cob",source:"docs/architecture/geometry/diagrams/one-cubical-doorway-v13-witness.json",
        low:[5.5,3.02,-4.1],high:[6.5,4.02,-3.1],support:[6,3.02,-3.6],
        office:"R71 finite ONE CUBICAL COB over its separately received Table stock."}
    },
    alternatives:{historicCushionTop:{
      delta:[0,historicCushion.high[1]-cushion[1],0], sacralClearance:native.sacral[1]-historicCushion.high[1],
      source:standingSource + "#the-two-cushion-offices-and-the-collar"
    }},
    placementQualified:false, standing:"ONE cubic extent appointed; Cushioning-contact placement is a signed bounded comparison"};
}

function materialStandings() {
  const from = cushion;
  const toward = add(from,Y);
  const sin = wall.v[2];
  const cos = wall.v[1];
  const move = p=>add(stageFrom,rx(sub(p,from),sin,cos));
  const back = p=>add(from,rx(sub(p,stageFrom),-sin,cos));
  const stageToward = move(toward);
  const candidateLength = length(sub(stageToward,stageFrom));
  const wallEnd = midpoint(wall.points[2],wall.points[3]);
  const available = length(sub(wallEnd,stageFrom));
  const tableStanding = [add(from,tableOffset),add(toward,tableOffset)];
  const material = {
    seat:{id:"material-seat", from, toward, extent:length(sub(toward,from)), source:"sixteenth-approach.json",
      office:"Material standing UP ONE FROM the retained Seat Cushioning"},
    stage:{id:"material-stage", from:stageFrom, toward:stageToward, nativeEnd:wallEnd,
      detachedApron:thing("stage-apron"),
      wall, source:stageSource, extent:candidateLength, office:"STAGING FOR STANDING UP through the LONGHOUSE receiver candidate"},
    table:{id:"material-table", from:tableSurface, toward:add(tableSurface,Y), related:tableStanding,
      projectedSupportGap:tableStanding[0][1]-tableSurface[1], nativeDatum:tableCenter,
      office:"ONE-extent Table Fashioning comparison above its independent World THREE datum"},
    transfer:{sourceOrigin:from, receivingOrigin:stageFrom, translation:sub(stageFrom,from),
      basis:[rx(X,sin,cos),rx(Y,sin,cos),rx(Z,sin,cos)], rotationDegrees:degrees(Math.atan2(sin,cos)),
      inverseResidual:Math.max(...[from,toward].map(p=>length(sub(p,back(move(p)))))),
      wallResidual:candidateLength-available, receiverExtent:available, qualified:false},
  };
  return material;
}

function projectioning() {
  const optic = rest.optics;
  const mouth = thing("voice");
  const needle = thing("needle");
  const candidates = [
    ["seated-one",native.seat],["sacral-pittoning",native.sacral],["hip-reference",hipCenter],
    ["heart-region-proxy",native.landmarks.chest],["voicing-boxing",mouth.anchor],["human-eye",optic.eye.point],
    ["pointing-reach",optic.pointing.point],["needle",needle.anchor],["snail-house-eye",optic.snail.point],
  ];
  const candidateRows = candidates.map(([id,point])=>({...measurement(point,apertureCenter),id,
    signedMonitorDepth:apertureCenter[2]-point[2], lateral:sub(apertureCenter,point).slice(0,2)}));
  const issuing = measurement(mouth.paths[0][1],mouth.anchor);
  const lineToMonitor = measurement(mouth.anchor,apertureCenter);
  const directedContinuation = Math.abs(issuing.bearing[2]) > epsilon
    ? add(mouth.anchor,scale(issuing.bearing,(apertureCenter[2]-mouth.anchor[2])/issuing.bearing[2])) : null;
  const oldRefusal = fourteenth.seam;
  return {...optic, heart:{id:"heart-region-proxy",point:native.landmarks.chest, source:"fountain-geometry-sources.json#/body/landmarks/chest",
    anatomicallyQualified:false},
    voice:mouth, needle, monitor:{id:"monitor",point:apertureCenter,stock:nativeMonitor,
      nativeHereFace:nativeMonitorSurface(nativeMonitor.low[2]),nativeAcrossFace:nativeMonitorSurface(nativeMonitor.high[2]),
      nominalCenter:apertureCenter, nativeThickness:nativeMonitor.dimensions[2]},
    glass:{id:"glass",point:thing("glass").anchor,stock:glassStock,source:"composition.json#/things/id=glass"},
    sourceComparisons:candidateRows,
    issue:{local:issuing, toMonitor:lineToMonitor, continuedPoint:directedContinuation,
      centerResidual:directedContinuation ? length(sub(directedContinuation,apertureCenter)) : null,
      source:"motor-witness.json · native Neck to Mouth chord", mountedPath:false},
    centeredRegard:measurement(optic.eye.point,apertureCenter),
    lightRay:measurement(optic.light.from,optic.light.toward), pointingReach:measurement(optic.pointing.from,optic.pointing.point),
    seam:{id:oldRefusal.id,from:oldRefusal.from,toward:oldRefusal.toward,center:oldRefusal.center},
  };
}

function surveying(volume, material, knee) {
  const {center:h, basis:[u,v]} = rest.here;
  const eight = fourteenth.enclosure;
  const nativeMaterialCenter = midpoint(material.seat.from,material.seat.toward);
  const planeRecords = [
    plane("eight-floor",[(eight.low[0]+eight.high[0])/2,eight.low[1],(eight.low[2]+eight.high[2])/2],
      u,v,[eight.high[0]-eight.low[0],eight.high[2]-eight.low[2]],"fourteenth-geometry-authority.json#/enclosure"),
    plane("here-square",h,u,v,[4,4],"fourteenth-geometry-authority.json#/landing"),
    plane("cushion-contact",[nativePan.center[0],nativePan.high[1],nativePan.center[2]],u,v,
      [nativePan.dimensions[0],nativePan.dimensions[2]],jointSource + "#/stock"),
    plane("historic-cushion-top",[3,historicCushion.high[1],-3],u,v,[.68,.68],standingSource),
    plane("knee-plane",knee.kneeMidpoint,u,v,[knee.kneeSeparation,0],"fountain-geometry-sources.json#/body/landmarks"),
    plane("material-seat",nativeMaterialCenter,X,Y,[volume.extent,volume.extent],"Human 17B § SIX; bounded Cushioning-centered section"),
    plane("table",tableSurface,...tableBasis.slice(0,2),[2*radius,2*radius],"fifteenth-contraption-authority.json#/table","annulus",bore),
    plane("monitor",apertureCenter,X,Y,[nativeMonitor.dimensions[0],nativeMonitor.dimensions[1]],jointSource + "#/stock/cb:monitor"),
    plane("monitor-native-here-face",nativeMonitorSurface(nativeMonitor.low[2]),X,Y,nativeMonitor.dimensions.slice(0,2),
      jointSource + "#/stock/cb:monitor"),
    plane("monitor-native-across-face",nativeMonitorSurface(nativeMonitor.high[2]),X,Y,nativeMonitor.dimensions.slice(0,2),
      jointSource + "#/stock/cb:monitor"),
    plane("glass-here-face",[3,2.4,glassStock.low[2]],X,Y,glassStock.dimensions.slice(0,2),"composition.json#/things/id=glass"),
    plane("glass-across-face",[3,2.4,glassStock.high[2]],X,Y,glassStock.dimensions.slice(0,2),"composition.json#/things/id=glass"),
    plane("here-here",apertureCenter,...rest.hereHere.basis.slice(0,2),[2,2],"vamp-sources.json#/cross"),
    plane("crossing",rest.crossing.center,...rest.crossing.basis.slice(0,2),[4,4],"vamp-sources.json#/crossing"),
    plane("longhouse-wall",wall.origin,wall.u,wall.v,wall.half_spans.map(value=>2*value),stageSource),
  ];
  const byId = id=>planeRecords.find(item=>item.id===id);
  const ids = [["eight-floor","here-square"],["cushion-contact","knee-plane"],["here-square","table"],
    ["material-seat","monitor"],["monitor","glass-here-face"],["glass-here-face","glass-across-face"],
    ["monitor","monitor-native-here-face"],["monitor-native-here-face","monitor-native-across-face"],
    ["table","monitor"],["table","monitor-native-here-face"],["monitor","longhouse-wall"],["glass-across-face","longhouse-wall"],
    ["monitor","here-here"],["here-here","crossing"]];
  return {planes:planeRecords, planePairs:ids.map(([a,b])=>compareSeventeenthBPlanes(byId(a),byId(b)))};
}

function circles(body) {
  const transferredHip = add(hipCenter,tableOffset);
  const reference = ring(hipCenter,tableBasis[0],tableBasis[1],radius);
  return {origin:hipCenter, sacral:body.sacral, radius, axis:Y, basis:tableBasis,
    nativeSpacing:body.hipSeparation, outline:reference, centerUnderTranslation:transferredHip,
    mappedOutline:reference.map(point=>add(point,tableOffset)),
    axisResidual:axisDistance(transferredHip,tableCenter,Y), worldAxisSeparation:axisDistance(hipCenter,tableCenter,Y),
    centerDelta:sub(transferredHip,tableCenter), kneeComparison:rest.table.nativeKnees,
    source:"Human 17B § SEVEN; inherited Table radius and native HIP midpoint",
    mounted:false};
}

const viewing = {
  viewA:{u:X,v:Y,normal:Z}, viewB:{u:scale(X,-1),v:Y,normal:scale(Z,-1)}, worldMoved:false,
  transform:"right-handed presentation reversal about +Y; native geometry and custody remain at the same coordinates",
};

function disclosures(frame) {
  const {hip,material,reliable,comparisons,optics,volume}=frame;
  const tableGap = comparisons.planePairs.find(pair=>pair.first==="table"&&pair.second==="monitor").finite.gap;
  const nativeMonitorGap = comparisons.planePairs.find(pair=>pair.first==="table"&&pair.second==="monitor-native-here-face").finite.gap;
  return [
    {id:"world-zero-offset",title:"The clamp centroid retains World ZERO",
      finding:"The paired Ground-to-Table translation takes World ZERO to exactly +Z ONE from the Camera axis.",
      residual:reliable.centroidOffset, classification:"source-grounded and numerically verified",source:"seventeenth-purchase.md",
      remaining:"Locate one named off-axis anchoring key to establish the mounted correspondence."},
    {id:"hip-axis",title:"The HIP proxy and Table preserve radius with a signed offset",
      finding:"Transporting the native HIP center retains the ONE AND A HALF radius and leaves a 0.09 transverse axis miss.",
      residual:hip.axisResidual,classification:"bounded correspondence",source:"fountain-geometry-sources.json",
      remaining:"Measure the receiving HIP-to-Table key or document the intentional offset."},
    {id:"stage-length",title:"The native +45° LONGHOUSE profile refuses the full ONE",
      finding:"A proper rotation preserves the upright material extent. The finite receiver spans .90 in its directed V, leaving .10 beyond its top.",
      residual:material.transfer.wallResidual,classification:"finite refusal",source:stageSource,
      remaining:"Recover a signed succeeding receiving edge or a specifically appointed alternate support."},
    {id:"finite-table-monitor",title:"The right-angle Table/monitor line is outside both parts' common finite span",
      finding:"The extended planes meet at 90°. The projected chart and native monitor face each have a distinct finite gap to the Table annulus.",
      residual:{projected:tableGap,native:nativeMonitorGap},classification:"finite refusal",source:"fifteenth-contraption-authority.json",
      remaining:"Survey the actual intermediate support or receiving correspondence before qualifying a joint."},
    {id:"issuing-center",title:"The native issuing chord misses the center when extended",
      finding:"An actual Neck-to-Mouth orientation and a sight line to the registered center have distinct endpoints.",
      residual:optics.issue.centerResidual,classification:"bounded source comparison",source:"motor-witness.json",
      remaining:"Recover the intervening FIGURE or approved issuing transform without changing the native support."},
    {id:"volume-support",title:"The appointed ONE does not bind every represented landmark",
      finding:"The grounded unit trial retains the sacral and HIP points and places the native knees below its lower boundary.",
      residual:volume.landmarkTests.Lknee.clearance,classification:"bounded correspondence",source:"fountain-geometry-sources.json",
      remaining:"Establish the cube's finite support or receiver independently of the arbitrary all-landmarks containment test."},
  ];
}

function record(id,name,point,source,paths,type="reference",status="native or explicitly bounded signed source") {
  return {id,name,point,source,paths,type,standing:status};
}

export function composeSeventeenthBAtRest({appointment=null,deformation=null}={}) {
  const current = appointment || deformation ? composeSeventeenthPurchase({...deformation,appointment}) : rest;
  const {origin,body} = current;
  const volume = oneExtent();
  const material = materialStandings();
  const optics = projectioning();
  const hip = circles(body);
  const table = {...current.table, axis:[tableCenter,fifteenth.camera.origin], cameraOffset:sub(fifteenth.camera.origin,tableCenter),
    cameraDistance:length(sub(fifteenth.camera.origin,tableCenter)),
    transportedHip:hip.centerUnderTranslation, uprightMaterial:material.table.related};
  const reliable = {...current.reliable, centroidOffset:sub(current.reliable.centroid,tableCenter),
    worldZeroToGround:sub(origin.ground,origin.zero), worldZeroFromGround:sub(origin.zero,origin.ground),
    cameraAxisOffset:axisDistance(current.reliable.centroid,tableCenter,Y),
    withGroundwardAnchor:translate(origin.zero,origin.ground,tableCenter)};
  const {planes,planePairs} = surveying(volume,material,rest.body);
  const groundward = {appointed:origin.appointed, appointment:origin.appointment, zero:origin.zero, purchase:origin.ground,
    one:origin.one, sacral:origin.sacral, hip:hip.origin, knee:body.kneeMidpoint, axle:body.axle,
    fromBearing:measurement(origin.zero,origin.one), seatedRise:measurement(origin.ground,origin.one),
    custody:appointment ? "Human-issued Groundward Standing readback" : "Prepared geometry"};
  const anchors = {groundward:origin.ground, "seated-pittoning":origin.sacral,cushioning:cushion,
    "hip-reference":hip.origin,"knee-wedging":body.kneeMidpoint,"unit-volume":volume.box.center,
    "material-seat":material.seat.from,"material-stage":material.stage.from,
    "longhouse-wall":wall.origin,"here-square":current.here.center,"here-here":current.hereHere.center,
    issue:optics.voice.anchor,glass:optics.glass.point,table:tableCenter,"table-camera":fifteenth.camera.origin,
    "reliable-points":reliable.centroid, eye:optics.eye.point, monitor:apertureCenter, needle:optics.needle.anchor,
    crossing:current.crossing.center, floor:thing("gallery-floor").anchor, "gallery-door":thing("gallery-door").anchor};
  const readings = {
    groundward:[["World ZERO",origin.zero],["Groundward purchase",origin.ground],
      ["Seated ONE rise",groundward.seatedRise.extent,"extent"],["Diagonal leverage",groundward.fromBearing.extent,"extents"]],
    "seated-pittoning":[["Sacral joint",origin.sacral],["Cushioning purchase",cushion],["HIP midpoint",hip.origin]],
    cushioning:[["Posterior contact",cushion],["Native Pan thickness",nativePan.dimensions[1],"extent"],
      ["Historical Cushioning stock thickness",historicCushion.dimensions[1],"extent"]],
    "hip-reference":[["Constitutional turning radius",hip.radius,"extents"],["Anatomical HIP spacing",hip.nativeSpacing,"extent"],
      ["Transported axis offset",hip.axisResidual,"extent"]],
    "knee-wedging":[["Bilateral opening",current.wedging.openingDegrees,"degrees"],
      ["Lateral separation",current.wedging.lateralOpening,"extent"],["Retained upper-leg length",body.knees.left.nativeLength,"extent"]],
    "unit-volume":[["Volume",volume.volume,"cubic extent"],["Signed low corner",volume.box.low],
      ["Signed high corner",volume.box.high],["Native knee lower-face clearance",volume.landmarkTests.Lknee.clearance,"extent"]],
    "material-seat":[["Origin",material.seat.from],["Upright end",material.seat.toward],["Developed length",material.seat.extent,"extent"]],
    "material-stage":[["Receive bearing",wall.v],["Finite Wall extent",material.transfer.receiverExtent,"extent"],
      ["Last length outside receiver",material.transfer.wallResidual,"extent"],["Related Table support gap",material.table.projectedSupportGap,"extent"]],
    monitor:[["Nominal issuance",apertureCenter],["Native face toward HERE",optics.monitor.nativeHereFace],
      ["Native face OVER ACROSS",optics.monitor.nativeAcrossFace],["Stock thickness",optics.monitor.nativeThickness,"extent"]],
    glass:[["Native Glass center",optics.glass.point],["Thickness",glassStock.dimensions[2],"extent"]],
    issue:[["Neck-to-Mouth length",optics.issue.local.extent,"extent"],["Local Pointing reach",optics.pointingReach.extent,"extent"],
      ["Extended issuing miss",optics.issue.centerResidual,"extent"]],
    table:[["Native datum",tableCenter],["Upper surface",tableSurface],["Radial extent",table.radius,"extents"],
      ["HIP-to-axis residual after transport",hip.axisResidual,"extent"]],
    "table-camera":[["Camera",fifteenth.camera.origin],["UP from Table datum",table.cameraDistance,"extents"]],
    "reliable-points":[["Native World ZERO to Ground",reliable.worldZeroToGround],
      ["Translated center offset",reliable.centroidOffset],["Nearest outer clamp radius",reliable.points[2].tableStock.radialMin,"extents"]],
  };
  const item = (id,name,source,paths,type,standing)=>({
    ...record(id,name,anchors[id],source,paths,type,standing),
    measurements:(readings[id] ?? []).map(([name,value,unit])=>({name,value,unit})),
  });
  const subjects = [
    item("groundward","Originating Groundward registration","sixteenth-approach.json",
      [[origin.zero,origin.ground,origin.one],origin.opening.samples,...body.axle.paths],"ground"),
    item("seated-pittoning","Seated PITTONING","fountain-geometry-sources.json#/body",
      [[origin.one,origin.sacral,cushion,hip.origin],...thing("seat").paths],"embodied"),
    item("cushioning","Posterior and Seat Cushioning",jointSource+"#/stock",
      [...nativePan.edges,...historicCushion.edges,[cushion]],"support","Native Pan and independent historical Cushioning stock comparison"),
    item("hip-reference","ONE AND A HALF HIP turning proxy","fountain-geometry-sources.json#/body/landmarks",
      [hip.outline,[body.knees.left.hip,body.knees.right.hip],hip.mappedOutline],"bearing"),
    item("knee-wedging","Knee WEDGING for the Purchase","seventeenth-purchase.md",
      [current.wedging.left,current.wedging.right,current.wedging.section,...body.kneeTracks],"embodied"),
    item("unit-volume","ONE cubic-extent registration","fountain-geometry-sources.json#/body/contact",
      volume.box.edges,"volume",volume.standing),
    item("material-seat","Material UP ONE from Cushioning","seventeenth-b-at-rest.mjs",
      [[material.seat.from,material.seat.toward]],"material"),
    item("material-stage","STAGING FOR STANDING UP",stageSource,
      [[material.stage.from,material.stage.nativeEnd,material.stage.toward],[material.table.from,material.table.toward],
        material.table.related],"material","Bounded correspondence; finite LONGHOUSE continuation refuses by .10 extent"),
    item("longhouse-wall","LONGHOUSE Gallery Wall",stageSource,[close(wall.points)],"support"),
    item("here-square","Grounded FOUR by FOUR HERE","fourteenth-geometry-authority.json#/landing",
      [close(current.here.corners),current.here.diagonal],"ground"),
    item("here-here","Complementary HERE-HERE Projectioning CROSS","vamp-sources.json#/cross",
      [close(current.hereHere.corners),[current.here.center,apertureCenter]],"cross"),
    item("issue","Issuing, Regarding, and Pointing","motor-witness.json",
      [...optics.voice.paths,[optics.issue.local.toward,optics.issue.continuedPoint],
        [optics.centeredRegard.from,optics.centeredRegard.toward],[optics.pointingReach.from,optics.pointingReach.toward],
        [optics.lightRay.from,optics.lightRay.toward]],"optical"),
    item("glass","Looking THROUGHING THROUGHING Glass","composition.json#/things/id=glass",glassStock.edges,"optical"),
    item("table","RE-Surfacing Table","fifteenth-contraption-authority.json#/table",
      [...thing("table").paths,...thing("table-bore").paths],"table"),
    item("table-camera","Invariant Table Camera","fifteenth-contraption-authority.json#/camera",
      [table.axis],"optical"),
    item("reliable-points","Four finite World ZERO clamps","lib/public_situation_machine_turn_zero/workshop/co_building.ex#L1035",
      reliable.points.flatMap(p=>[...box(p.stock.low,p.stock.high).edges,...box(p.tableStock.low,p.tableStock.high).edges]),"support"),
    item("eye","Embodied Eye","motor-witness.json",[[optics.eye.point]],"optical"),
    item("monitor","Monitor plane and stock",jointSource+"#/stock/cb:monitor",nativeMonitor.edges,"optical"),
    item("needle","Quilling Stitching Needle",jointSource+"#/needle",optics.needle.paths,"needle"),
    item("crossing","Consequential FOUR CROSSING","vamp-sources.json#/crossing",[close(current.crossing.corners)],"cross"),
    item("floor","Gallery FLOORING",jointSource+"#/exchange/floor",thing("gallery-floor").paths,"support"),
    item("gallery-door","Gallery Door",jointSource+"#/exchange/door",thing("gallery-door").paths,"support"),
  ];
  const comparison = deformation ? {subject:"knee-wedging", native:rest.wedging.section,
    transformed:current.wedging.section, retainedHip:rest.body.hipMidpoint, retainedReliable:current.reliable.points,
    still:rest.body.kneeMidpoint, moved:current.body.kneeMidpoint, authority:false} : null;
  const frame = {revision:SEVENTEENTH_B_AT_REST_REVISION,identity:"THE COMMON AT REST REGISTRATIONING",origin,groundward,body,
    hip,volume,material,planes,optics,table,reliable,anchors,subjects,
    comparisons:{viewing,planePairs,particular:comparison,
      extents:[{id:"ground-to-seat",value:groundward.seatedRise.extent},
        {id:"pointing-reach",value:optics.pointingReach.extent},{id:"hip-and-table-radius",value:hip.radius},
        {id:"table-camera-offset",value:table.cameraDistance},{id:"glass-thickness",value:glassStock.dimensions[2]},
        {id:"native-monitor-thickness",value:nativeMonitor.dimensions[2]}]},
    paths:subjects.map(({id,type,paths})=>({id,type,paths})),
    standing:{appointment:origin.appointed, constitutional:"Human-established offices with source and scope retained",
      occupiedSupport:"YELLOW", consequentialAuthority:false, receipt:null}};
  return {...frame,discovery:disclosures(frame)};
}
