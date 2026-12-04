import authority from "./seventeenth-purchase-authority.json" with {type: "json"};
import atlas from "./composition.json" with {type: "json"};
import fifteenth from "./fifteenth-contraption-authority.json" with {type: "json"};
import {FOUNTAIN_GEOMETRY_SOURCES} from "./fountain-geometry.mjs";
import {composeFourteenthGeometry, hereSupportPoint, hereFacePoint} from "./fourteenth-geometry.mjs";
import {evaluateFifteenthPedal} from "./fifteenth-contraption.mjs";
import {composeSixteenthGeometry, evaluateSixteenthGroundPurchase} from "./sixteenth-geometry.mjs";
import {VAMP_SOURCES} from "./vamp-geometry.mjs";

const epsilon = 1e-9;
const add = (a, b) => a.map((n, i) => n + b[i]);
const sub = (a, b) => a.map((n, i) => n - b[i]);
const scale = (a, k) => a.map(n => n * k);
const dot = (a, b) => a.reduce((sum, n, i) => sum + n * b[i], 0);
const length = v => Math.hypot(...v);
const unit = v => scale(v, 1 / length(v));
const mix = (a, b, t) => add(a, scale(sub(b, a), t));
const degrees = n => n * 180 / Math.PI;
const close = points => [...points, points[0]];
const signed = n => Number.isFinite(n) && Math.abs(n) <= 1;
const freeze = record => {
  for (const value of Object.values(record)) {
    if(value && typeof value === "object" && !Object.isFrozen(value)) freeze(value);
  }
  return Object.freeze(record);
};
const aperture = VAMP_SOURCES.cross;
const crossing = VAMP_SOURCES.crossing;
const feetSource = "giraffe/toykitassemblementing/toy-kit-moving-image";
const to2D = (point, center, basis) => basis.map(axis => dot(sub(point, center), axis));
const place = (center, basis, amount) => basis.reduce((point, axis, i) => add(point, scale(axis, amount[i])), center);
const world = id => atlas.things.find(thing => thing.id === id);
const rest = composeFourteenthGeometry();
const inherited = composeSixteenthGeometry();
const native = FOUNTAIN_GEOMETRY_SOURCES.body;
const {table: inheritedTable, camera} = fifteenth;
const {datum: tableCenter, surface: tableSurface, radius: rimRadius, basis: tableBasis} = inheritedTable;
const stagingRadius = 2 * rimRadius;
const footingInventory = VAMP_SOURCES.coil.footings;
const comparisonTravel = evaluateSixteenthGroundPurchase();
const left = inherited.body.legs.left;
const hipHalf = native.hipSpacing / 2;
const legDepth = Math.abs(left.knee[2] - left.hip[2]);
const angularLimit = Math.asin(hipHalf / legDepth);
const atTable = p => add(tableCenter, sub(p, native.ground));
const atBody = p => add(native.ground, sub(p, tableCenter));
const chart = p => to2D(p, tableCenter, tableBasis);
const plan = p => [p[0], tableSurface[1], p[2]];
const ring = (center, radius) => close(Array.from({length:64}, (_, index) => {
  const angle = 2 * Math.PI * index / 64;
  return add(center, [radius * Math.cos(angle), 0, radius * Math.sin(angle)]);
}));

const footAssembly = [
  "THIS ONE GREAT BIG RE-STEP FOOT",
  "THIS ONE RE-STEP ANKLE JOINT",
  "THIS ONE RE-STEP FOOT CIRCLING ARM",
  "THIS ONE RE-STEP FOOT TURNING HUB",
  "THIS ONE FREE FOOT RESTINGING THING",
];
const footCycle = ["READY", "DOWN", "STEP THROUGH", "ANKLE FOLDS", "AROUND / UP", "ANKLE RETURNS", "READY"];

function kneeFor(leg, angle) {
  const [x, y, z] = sub(leg.knee, leg.hip);
  const rotated = [x * Math.cos(angle) + z * Math.sin(angle), y, -x * Math.sin(angle) + z * Math.cos(angle)];
  return {hip: leg.hip, nativeKnee: leg.knee, knee: add(leg.hip, rotated),
    upperLegLength: length(rotated), nativeLength: length(sub(leg.knee, leg.hip)),
    descentDegrees: degrees(Math.atan2(y, Math.hypot(rotated[0], rotated[2]))),
    bearing: unit(rotated), yawDegrees: degrees(angle)};
}

function embodied(scissor, bias) {
  const angle = angularLimit * scissor;
  // The differentiated trial attenuates one side, preserving both finite knee bounds.
  const l = kneeFor(left, angle * (1 - Math.max(0, -bias)));
  const r = kneeFor(inherited.body.legs.right, -angle * (1 - Math.max(0, bias)));
  const kneeMidpoint = mix(l.knee, r.knee, 0.5);
  const hipMidpoint = mix(l.hip, r.hip, 0.5);
  return {sacral: native.sacral, cushion: native.contact, seat: native.seat, hipMidpoint, kneeMidpoint,
    hipSeparation: native.hipSpacing, kneeSeparation: length(sub(l.knee, r.knee)),
    kneeHeight: l.knee[1], knees: {left:l,right:r}, axle: world("axle"), scissor, bias,
    kneeSweepRadius:legDepth, kneeSweepCurvature:1/legDepth,
    kneeTracks:[[left,l],[inherited.body.legs.right,r]].map(([leg,pose])=>
      Array.from({length:13},(_,i)=>kneeFor(leg,pose.yawDegrees*Math.PI/180*i/12).knee)),
    envelopeDegrees: degrees(angularLimit), physicalAnatomy: false};
}

function footOffices(operativeFoot) {
  const restingFoot = operativeFoot === "left" ? "right" : "left";
  const operative = inherited.body.legs[operativeFoot];
  const resting = inherited.body.legs[restingFoot];
  const lateral = operative.ankle[0] - left.ankle[0];
  const floor = evaluateSixteenthGroundPurchase({from:add(comparisonTravel.from, [lateral, 0, 0])});
  const pan = evaluateFifteenthPedal({part:1, offset:[lateral,0,0]});
  return {operativeFoot, restingFoot, operative, resting, floor, pan,
    countOfExecutionPedals: 1, pedalId: pan.id, cycle: footCycle,
    rest: {id:"giraffe:free-foot-restinging-thing", names: ["THIS ONE FOOT RESTINGING THING", footAssembly.at(-1)],
      toe: resting.toe, ankle: resting.ankle, whatFor:"hospitality toward the seated Constitutioning Human",
      nativeMount: null},
    assembly: footAssembly, source: feetSource, nativeRibbonRefusal:fifteenth.nativeRefusal,
    qualified: false, receipt: null};
}

function testOuterSection(from, toward) {
  const delta = sub(toward, from);
  const xz = point => [point[0] - tableCenter[0], point[2] - tableCenter[2]];
  const p = xz(from);
  const q = [delta[0], delta[2]];
  const a = dot(q,q);
  if(a <= epsilon) return [];
  const b = dot(p,q);
  const c = dot(p,p) - stagingRadius ** 2;
  const discriminant = b*b-a*c;
  if(discriminant < 0) return [];
  const root = Math.sqrt(discriminant);
  return [...new Set([(-b-root)/a,(-b+root)/a])].filter(t => t >= 0 && t <= 1).map(t => {
    const source = mix(from,toward,t);
    return {source, point:plan(source), t, residual:Math.abs(radial(source)-stagingRadius)};
  });
}

function radial(point) {
  return Math.hypot(point[0]-tableCenter[0], point[2]-tableCenter[2]);
}

function radialReading(source) {
  const radius = radial(source);
  return {source, point:plan(source), chart:chart(source), radius, residual:radius-stagingRadius};
}

function clampTableContact(low,high) {
  const distances = [0,2].map(i=>{
    const p = low[i]-tableCenter[i];
    const q = high[i]-tableCenter[i];
    return [Math.max(p,-q,0), Math.max(Math.abs(p),Math.abs(q))];
  });
  const radialMin = Math.hypot(...distances.map(([min])=>min));
  const radialMax = Math.hypot(...distances.map(([,max])=>max));
  const verticalOverlap = Math.min(high[1],tableSurface[1])-Math.max(low[1],inheritedTable.underside);
  return {low,high,radialMin,radialMax, rimClearance:rimRadius-radialMax,
    verticalOverlap, intersectsAnnulus:verticalOverlap>epsilon && radialMin<rimRadius && radialMax>inheritedTable.bore};
}

const reliable = freeze((() => {
  const points = authority.quadranglement.offsets.map((offset,i) => {
    const source=add(native.worldZero,offset);
    const comparison=atTable(source);
    const low=add(source,authority.quadranglement.stockLow);
    const high=add(source,authority.quadranglement.stockHigh);
    return {id:"cb:quadranglement-"+(i+1), source, point:comparison, chart:chart(comparison),
      rimResidual:radial(comparison)-rimRadius, inverseResidual:length(sub(atBody(comparison),source)),
      stock:{low,high}, tableStock:clampTableContact(atTable(low),atTable(high))};
  });
  const pairs = [[3,1],[0,2]].map(([i,j])=>unit(sub(points[j].chart,points[i].chart)));
  const centroid = atTable(native.worldZero);
  return {points, pairs, source:authority.quadranglement.source, chartCenter:tableCenter, centroid,
    sourceCenter:native.worldZero, sourceCircle:authority.quadranglement.cylinderRadii,
    leverage:[native.worldZero,native.seat], transfer:sub(tableCenter,native.ground),
    alternative:{centroid:tableCenter, translation:sub(tableCenter,native.worldZero),
      difference:sub(atTable(native.worldZero),tableCenter), appointed:false},
    tableMount:false};
})());

function tableAndWedging(body) {
  const {left:l,right:r}=body.knees;
  const kneeSection=[r.knee,l.knee];
  const nativeSection=[r.nativeKnee,l.nativeKnee];
  const incidences=testOuterSection(...kneeSection);
  const axis = unit(sub(body.kneeMidpoint,body.hipMidpoint));
  const bodyToChart = p => chart(atTable(p));
  const chartToBody = p => atBody(place(tableCenter,tableBasis,p));
  return {
    table: {center:tableCenter, surface:tableSurface, radius:rimRadius, camera, basis:tableBasis,
      outer:{radius:stagingRadius, interval:rimRadius, curvature:1/stagingRadius,
        ring:ring(tableSurface,stagingRadius), incidences},
      rim:world("table").paths[0], knees:{left:radialReading(l.knee),right:radialReading(r.knee),
        midpoint:radialReading(body.kneeMidpoint)},
      nativeKnees:{left:radialReading(l.nativeKnee),right:radialReading(r.nativeKnee),
        midpoint:radialReading(mix(...nativeSection,.5))},
      stagedSection:kneeSection.map(atTable), supportedInheritancing:[native.seat,world("cob-table-through").anchor],
      source:"fifteenth-contraption-authority.json#/table"},
    wedging:{left:[l.hip,l.knee],right:[r.hip,r.knee],section:kneeSection, midpoint:body.kneeMidpoint,
      openingDegrees:degrees(Math.acos(Math.max(-1,Math.min(1,dot(l.bearing,r.bearing))))),
      lateralOpening:l.knee[0]-r.knee[0], direction:axis, tableBearing:tableBasis.map(v=>dot(axis,v)),
      tableWedge:[[l.hip,l.knee].map(atTable),[r.hip,r.knee].map(atTable)],
      transform:{translation:sub(tableCenter,native.ground), basis:tableBasis,
        inverseResidual:Math.max(...kneeSection.map(p=>length(sub(p,chartToBody(bodyToChart(p))))))},
      prospectivePurchase:incidences.length === 1 ? incidences[0] : null,
      tuple:{position:4, office:"FEELINGING / FOOTHOLDINGING · Posture FOR the Purchase",
        xtToXt:[native.worldZero,native.ground], consequentialPosition:5, qualified:false},
      consequence:null}
  };
}

export function evaluateSeventeenthPocketing({u,v,half=authority.pocketing.stockHalf,sourceId=aperture.id,
    sourceRevision=aperture.revision} = {}) {
  const {addressHalf,stockHalf}=authority.pocketing;
  const authorityMatches = authority.pocketing.sourceId === aperture.id &&
    authority.pocketing.sourceRevision === aperture.revision && authority.pocketing.receivingId === crossing.id;
  const base={sourceId,sourceRevision,receivingId:crossing.id, scope:"finite prospective POINTING reservation",
    acquired:false, physicalCarrierQualified:false, receipt:null};
  if (!authorityMatches || sourceId!==aperture.id || sourceRevision!==aperture.revision || !Number.isFinite(u) || !Number.isFinite(v)
      || !Array.isArray(half) || half.length!==2 || !half.every((value,i)=>value===stockHalf[i])) {
    return {...base, ok:false, reason:"Exact HERE-HERE chart, revision, address and finite POINTING stock required"};
  }
  const offsets=[[-1,-1],[1,-1],[1,1],[-1,1]].map(([x,y])=>[u+x*half[0],v+y*half[1],0]);
  const margin=Math.min(...offsets.flatMap(([x,y])=>[addressHalf-Math.abs(x),addressHalf-Math.abs(y)]));
  const inRoom=offsets.every(([x,y])=>Math.max(Math.abs(x),Math.abs(y))<=crossing.half);
  const point=(record,[x,y,z])=>place(record.center,record.basis,[x,y,z]);
  const ok=margin>=-epsilon&&inRoom;
  return {...base, ok, reason:ok?null:"Finite POINTING footprint exceeds its admitted WEDGING or receiving chart",
    address:[u,v], half, margin, sourcePoint:point(aperture,[u,v,0]), receivingPoint:point(crossing,[u,v,0]),
    sourceFootprint:offsets.map(offset=>point(aperture,offset)), receivingFootprint:offsets.map(offset=>point(crossing,offset))};
}

function lanterning(selection,mode) {
  const ids=Array.isArray(selection)?selection:[selection??authority.footing.default];
  if (!ids.length || new Set(ids).size!==ids.length) throw new RangeError("Choose distinct native Lanterning Footings");
  const stations=ids.map(id=>footingInventory.find(footing=>footing.id===id));
  if(stations.some(footing=>!footing)) throw new RangeError("Choose a native Lanterning Footing");
  const center=aperture.center;
  const eye=inherited.optics.eye.point;
  const sightDistance=length(sub(center,eye));
  const mean=scale(stations.map(({contact})=>contact).reduce(add,[0,0,0]),1/stations.length);
  const [u,v,normal]=to2D(mean,center,aperture.basis);
  const axes=reliable.pairs.map(([x,y])=>[x,y,0]);
  // Directional comparison of the light locality in the two retained clamp-pair directions.
  const readings=axes.map(axis=>degrees(Math.atan2(dot([u,v,0],axis),sightDistance)));
  const values={steady:0,xt:readings[0],yt:readings[1]};
  const visible=mode==="steady"?center:place(center,aperture.basis,scale(axes[["xt","yt"].indexOf(mode)],
    sightDistance*Math.tan(values[mode]*Math.PI/180)));
  return {selected:stations[0], appointments:stations, inventoryCount:footingInventory.length, appointmentCount:stations.length,
    lightsPerFooting:authority.footing.lightsPerFooting, historicalInauguralAppointments:authority.footing.historicalInauguralAppointments,
    lightLocality:mean, center, normal, sightDistance, values, mode, apparentValue:values[mode], visible,
    cob:world("cob"), traversaler:world("seat"), physicalRoll:0, mount:false};
}

const path=(id,type,paths)=>({id,type,paths});
const heldSquare=rest.here;
const apertureCast=aperture.corners.map(p=>hereSupportPoint(heldSquare,p));
export function composeSeventeenthPurchase({appointment=null,scissor=0,bias=0,operativeFoot="left",
    footing=null,mode="steady",pocket=null}={}) {
  if(!signed(scissor)||!signed(bias)||!["left","right"].includes(operativeFoot)||!["steady","xt","yt"].includes(mode)) {
    throw new RangeError("Choose a bounded scissoring, an operative foot and a registered Regarding mode");
  }
  const origin=appointment?composeSixteenthGeometry({appointment}).origin:inherited.origin;
  const body=embodied(scissor,bias);
  const feet=footOffices(operativeFoot);
  const {table,wedging}=tableAndWedging(body);
  const hereHere={...aperture, exactOffice:"HERE-HERE of the Little ROUNDING Footing",
    support:apertureCast, inverseResidual:Math.max(...apertureCast.map((p,i)=>length(sub(hereFacePoint(heldSquare,p),aperture.corners[i])))),
    displacement:sub(aperture.center,heldSquare.center), occupied:false};
  const chosen=lanterning(footing,mode);
  const pocketing=pocket===null?null:evaluateSeventeenthPocketing(pocket);
  const optics={...inherited.optics, centered:{eye:inherited.optics.eye.point, center:aperture.center,
    fixedReference:reliable.centroid, lamps:chosen.appointments.map(({contact})=>contact), bearing:chosen.visible}};
  const paths=[
    path("retained-purchase","origin",[[origin.zero,origin.ground,origin.one,origin.sacral],...body.axle.paths,
      [body.knees.left.hip,body.knees.right.hip],[feet.rest.ankle,feet.rest.toe],[feet.operative.ankle,feet.operative.toe]]),
    path("knee-scissoring","embodied",[wedging.left,wedging.right,wedging.section,[body.hipMidpoint,body.kneeMidpoint],
      ...body.kneeTracks]),
    path("table-staging","table",[table.rim,table.outer.ring,table.stagedSection,...wedging.tableWedge,
      [table.knees.left.point,table.knees.right.point], [tableSurface,table.knees.midpoint.point]]),
    path("reliable-points","support",[close(reliable.points.map(p=>p.source)), ...reliable.points.map(p=>[tableCenter,p.point])]),
    path("here-square","here",[close(heldSquare.corners),close(apertureCast),[heldSquare.center,body.kneeMidpoint]]),
    path("here-here","crossing",[close(aperture.corners), [heldSquare.center,aperture.center],
      [optics.centered.eye,optics.centered.center], close(crossing.corners)]),
    path("pocketing","pocketing",pocketing?.sourceFootprint?
      [close(pocketing.sourceFootprint),close(pocketing.receivingFootprint),[pocketing.sourcePoint,pocketing.receivingPoint]]:[]),
    path("lanterning","light",[...chosen.cob.paths,[chosen.center,chosen.visible],...chosen.appointments.map(foot=>[chosen.center,foot.contact]),
      ...footingInventory.map(foot=>close(foot.platform))]),
  ];
  return {revision:authority.predecessor, identity:"THE PARTICULAR WEDGING FOR THE PURCHASE",
    origin, body, feet, table, reliable, wedging, here:heldSquare, hereHere, crossing,
    footings:footingInventory, lanterning:chosen, pocketing, optics, paths,
    standing:{geometry:"prepared source geometry and bounded prospective comparison", appointed:origin.appointed,
      occupiedSupport:"YELLOW", consequentialAuthority:false, receipt:null}};
}
