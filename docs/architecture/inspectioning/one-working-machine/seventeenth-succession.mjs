import atlas from "./composition.json" with {type:"json"};
import historical from "../../geometry/diagrams/tuple-excursion-inheritance-v1.json" with {type:"json"};
import v12 from "../../geometry/diagrams/room-from-here-v12-witness.json" with {type:"json"};
import mixing from "../mixing-chamber-witness.json" with {type:"json"};
import native from "../machine-atlas/source-world.json" with {type:"json"};
import joints from "../machine-atlas/third/joints-witness.json" with {type:"json"};
import roadAuthority from "../../constitutional-invariants/ninth-geometry-witness.json" with {type:"json"};
import operating from "./operating-witness.json" with {type:"json"};
import {composeSixteenthGeometry, sixteenthPlaneIncidence} from "./sixteenth-geometry.mjs";
import {composeFifteenthContraption} from "./fifteenth-contraption.mjs";
import {VAMP_SOURCES} from "./vamp-geometry.mjs";
import {createFountainGeometry} from "./fountain-geometry.mjs";
import {evaluateSeventeenthPocketing} from "./seventeenth-purchase.mjs";

export const SEVENTEENTH_SUCCESSION_SOURCE = "c59efae0b1d03854ef98fb531097f2e4571cab32";
export const WALL_BEARING = "XT TOWARD YT TOWARD YT TOWARD YT";
const base = "docs/architecture/";
const source = (path,fragment) => ({revision:SEVENTEENTH_SUCCESSION_SOURCE,path:base+path,fragment});
const refs = Object.freeze({
  road: source("constitutional-invariants/ninth-geometry-witness.json"),
  tail: {revision:SEVENTEENTH_SUCCESSION_SOURCE,path:"lib/public_situation_machine_turn_zero/architecture/tenth_material/authorship.ex"},
  wall: source("geometry/re-step-wall-canonical-inheritance-2026-11-16.md"),
  offices: source("geometry/diagrams/tuple-excursion-inheritance-v1.json"),
  underSeat: source("inspectioning/mixing-chamber-witness.json"),
  world: source("inspectioning/machine-atlas/source-world.json"),
  joints: source("inspectioning/machine-atlas/third/joints-witness.json"),
  geometry: source("inspectioning/one-working-machine/sixteenth-geometry.mjs"),
  bend: source("geometry/diagrams/room-from-here-v12-witness.json"),
  twist: source("inspectioning/one-working-machine/fountain-geometry.mjs"),
  impression: source("inspectioning/one-working-machine/engineering-storybooking/follow-the-material/toward-next/specificationings.md","particular-contour-and-the-retained-occupied-joint"),
  articulation: source("constitutional-operationings/prepositioning-register.md"),
});

const epsilon = 1e-9;
const axes = [[1,0,0],[0,1,0],[0,0,1]];
const up = axes[1];
const add = (a,b) => a.map((n,i)=>n+b[i]);
const sub = (a,b) => a.map((n,i)=>n-b[i]);
const scale = (v,n) => v.map(x=>x*n);
const dot = (a,b) => a.reduce((total,n,i)=>total+n*b[i],0);
const cross = ([ax,ay,az],[bx,by,bz]) => [ay*bz-az*by,az*bx-ax*bz,ax*by-ay*bx];
const size = p => Math.hypot(...p);
const unit = p => scale(p,1/size(p));
const near = (a,b) => Math.abs(a-b) <= epsilon;
const point = p => Array.isArray(p) && p.length === 3 && p.every(Number.isFinite);
const same = (a,b) => point(a) && point(b) && size(sub(a,b)) <= epsilon;
const close = path => [...path,path[0]];
const chord = p => sub(p[1],p[0]);
const angle = (a,b) => Math.acos(Math.max(-1,Math.min(1,dot(unit(a),unit(b)))))*180/Math.PI;
const thing = id => atlas.things.find(item=>item.id===id);
const inherited = composeSixteenthGeometry();
const fifth = composeFifteenthContraption({phase:"under"});
const sweep = createFountainGeometry().joint;
const road = roadAuthority.road;
const r58 = mixing.r58;

/** A square across two selected signed axes. Its position and basis retain their source independently. */
function closedSection(center,[width,thickness],half) {
  return close([[-1,-1],[1,-1],[1,1],[-1,1]].map(([s,t]) =>
    add(center,add(scale(width,s*half[0]),scale(thickness,t*half[1])))));
}

function boundsLines([low,high]) {
  const face = y => [[low[0],y,low[2]],[high[0],y,low[2]],[high[0],y,high[2]],[low[0],y,high[2]]];
  const lower = face(low[1]);
  const upper = face(high[1]);
  return [close(lower),close(upper),...lower.map((p,i)=>[p,upper[i]])];
}

function wallTail(material,turn) {
  if (!material) return {ok:false,reason:"The exact particular TERM has not furnished a Tail."};
  const {road:active,accounts,source:line,term,revision} = material;
  const stringing = accounts?.stringing;
  const tail = stringing?.terminalTail;
  const reservation = accounts?.chaining?.reservations?.at(-1);
  const toe = reservation?.trailingToe;
  if (typeof turn !== "string" || material.turn !== turn || active?.turn !== turn ||
      typeof term !== "string" || !term.length || typeof line !== "string" || !line.length ||
      !(Number.isSafeInteger(revision) && revision > 0) || typeof material.material !== "string" ||
      active.geometry !== road.id || active.revision !== road.revision || active.frame !== road.frame ||
      !same(active.from,road.from) || !same(active.toward,road.toward) || !same(active.origin,road.origin) ||
      !near(active.length,road.length) || !same(active.axis,road.axis) ||
      stringing?.originatingLine !== line || !same(tail,material.placement?.tail) || !same(tail,material.pointer?.tail) ||
      !same(stringing.head,material.placement?.head) || !same(stringing.head,material.pointer?.head)) {
    return {ok:false,reason:"The exact TURN, signed Road and authored Line, Head and Tail must agree."};
  }
  if (typeof toe?.id !== "string" || !same(toe.source,tail) || !point(toe.road)) {
    return {ok:false,reason:"The signed developed endpoint requires the last reservation and its Trailing Toe."};
  }
  const developed = dot(sub(toe.road,road.from),road.axis);
  if (developed < 0 || developed > road.length+epsilon || !same(toe.road,add(road.from,scale(road.axis,developed)))) {
    return {ok:false,reason:"The particular Trailing Toe falls outside the finite signed Road."};
  }
  const path=material.placement.path;
  const geometry=Array.isArray(path) && path.every(point) &&
    same(path[0],stringing.head) && same(path.at(-1),tail) ? [path] : [[stringing.head],[tail]];
  return {
    ok:true,turn,line,term,revision,material:material.material,
    head:stringing.head,tail,developed,address:toe.id,onRoad:toe.road,geometry,
    previous:active.predecessor ?? null,
  };
}

function pinnedWall({material,turn,wallIdentity,wallBearing,from, toward}) {
  if (wallIdentity !== "tuple:re-step-wall" || wallBearing !== WALL_BEARING ||
      !same(from,road.from) || !same(toward,road.toward)) {
    return {ok:false,reason:"The constituted Wall must retain its appointed PINNING, forward Bearing and signed Diagonal B."};
  }
  const normal = VAMP_SOURCES.crossing.basis[2];
  const tail = wallTail(material,turn);
  const pan = fifth.pedal;
  const measured = sixteenthPlaneIncidence({
    from:pan.rest,toward:pan.terminal,origin:road.origin,normal,
  });
  const valveReference = fifth.nativeRefusal.toward;
  const offset = dot(sub(valveReference,road.origin),normal);
  return {
    ok:true,id:wallIdentity,bearing:WALL_BEARING,turn:tail.ok ? turn : null,
    source:refs.wall,ancestry:refs.offices,offices:historical.entries,
    pins:{center:road.origin,from:road.from,toward:road.toward,axis:road.axis,normal,
      corners:VAMP_SOURCES.crossing.corners,length:road.length,source:refs.road},
    tail,
    legs:[
      {from:"XT",toward:"YT",knownExtent:road.length,geometry:[road.from,road.toward],office:"bounded installed-independent Diagonal B"},
      {from:"YT",toward:"YT",knownExtent:null,geometry:null,office:"separately appointed continuation · YELLOW"},
      {from:"YT",toward:"YT",knownExtent:null,geometry:null,office:"continuing Tail correspondence · YELLOW"},
    ],
    historicFrame:{id:"RE-STEP-Wall-FOUR",center:[0,0,.5],half:[.8,1,.05],intoWorld:null},
    valve:{id:fifth.valve.id,reference:valveReference,pedalEndpoints:[pan.rest,pan.terminal],
      comparisonPlane:VAMP_SOURCES.crossing.id,planeIncidence:measured,signedReferenceOffset:offset,
      basisScope:"Originating FOUR signed plane comparison. The Wall's finite profile and Valve mount await evidence.",
      mounted:false,throat:null,closingFace:null},
    fitted:false,receipt:null,
  };
}

function consequentFor(model,wall,material,retained) {
  const displacement = [0,operating.appointments.up,operating.appointments.out];
  const nativeFrom=model.anchors.here;
  const nativeToward=model.anchors.next;
  const held=retained?.consequent;
  const isComputed=retained?.state === "furnished to reciprocal B" &&
    same(held?.from,retained.reference?.anchor) && same(held.delta,displacement) &&
    same(held.through,add(held.from,[0,displacement[1],0])) &&
    same(held.toward,add(held.from,displacement)) &&
    held.turn === wall.tail.turn && held.term === wall.tail.term && held.material === wall.tail.material;
  const from = isComputed ? held.from : nativeFrom;
  const through = add(from,[0,displacement[1],0]);
  const toward = add(from,displacement);
  const translate = p => add(p,displacement);
  const reciprocal = p => sub(p,displacement);
  return {
    id:"seventeenth:up-one-throughby-out-by-one",name:"UP ONE, THROUGHBY, OUT BY ONE",
    from,through,toward,displacement,
    residual:size(sub(add(nativeFrom,displacement),nativeToward)),source:refs.articulation,
    nativeComparison:{from:nativeFrom,toward:nativeToward,scope:"Inherited World comparison"},
    path:[from,through,toward],translate,reciprocal,roundTrip:size(sub(reciprocal(translate(from)),from)),
    pinnedWall:wall.id ?? null,term:wall.tail?.ok ? wall.tail.term : null,
    material:wall.tail?.ok ? {id:wall.tail.material,source:wall.tail.line,turn:wall.tail.turn,revision:wall.tail.revision} : null,
    restep:wall.tail?.ok ? material.contraption ?? null : null,
    authoritativeStanding:isComputed ? held : null,
    rezippering:{office:"COB RE-ZIPPERING",tail:wall.tail?.ok ? wall.tail.address : null,
      securedByThisComparison:false,actualReceipt:null},
    mounted:false,acquisitionDelta:0,receipt:null,
  };
}

/** Finite triangle/box overlap by the complete separating-axis set. */
export function sectionTriangleOverlaps(triangle,bounds) {
  if (!Array.isArray(triangle) || triangle.length !== 3 || !triangle.every(point) ||
      !Array.isArray(bounds) || bounds.length !== 2 || !bounds.every(point) ||
      bounds[0].some((low,i)=>low > bounds[1][i])) return false;
  const center = scale(add(...bounds),.5);
  const half = scale(sub(bounds[1],bounds[0]),.5);
  const vertices = triangle.map(p=>sub(p,center));
  const edges = vertices.map((p,i)=>sub(vertices[(i+1)%3],p));
  const candidates = [...axes,cross(edges[0],edges[1]),...edges.flatMap(edge=>axes.map(axis=>cross(edge,axis)))];
  return candidates.filter(axis=>size(axis)>epsilon).every(axis=>{
    const normal=unit(axis);
    const projection=vertices.map(p=>dot(p,normal));
    const radius=dot(half,normal.map(Math.abs));
    return Math.min(...projection)<=radius+epsilon && Math.max(...projection)>=-radius-epsilon;
  });
}

function ribbonCells(sections) {
  return sections.slice(0,-1).map((section,i)=>{
    const next=sections[i+1], from=section.vertices, toward=next.vertices;
    const triangles=from.flatMap((v,j)=>{
      const k=(j+1)%from.length;
      return [[v,from[k],toward[k]],[v,toward[k],toward[j]]];
    });
    return {id:"room-ribbon:1/"+section.station,index:section.station,from:section,toward:next,
      length:size(sub(next.center,section.center)),triangles};
  });
}

const cells = ribbonCells(r58.section_frames);
const routeSections = r58.section_frames.map(record=>close(record.vertices));
const routeCenters = r58.section_frames.map(section=>section.center);
const basinContacts = cells.filter(cell=>cell.triangles.some(triangle=>
  sectionTriangleOverlaps(triangle,mixing.basin.envelope))).map(cell=>cell.index);

function holdingFor(model,retained) {
  const bounds = mixing.basin.envelope;
  const boxVolume = sub(bounds[1],bounds[0]).reduce((product,width)=>product*width,1);
  const pan = native.stock["cb:seat"];
  const axle = native.stock["cb:square-axle"];
  const axleOverlap = axes.map((_,i)=>Math.max(0,Math.min(bounds[1][i],axle.bounds[1][i])-Math.max(bounds[0][i],axle.bounds[0][i])));
  const collar = thing("collar");
  const cup = thing("cup");
  const collarTrial = sixteenthPlaneIncidence({
    from:cup.anchor,toward:collar.anchor,origin:bounds[1],normal:up,
  });
  const support = [
    {id:"sacropelvic-pittoning",point:model.origin.sacral,paths:[[model.origin.ground,model.origin.one,model.origin.sacral]]},
    {id:cup.id,point:cup.anchor,paths:cup.paths},
    {id:collar.id,point:collar.anchor,paths:collar.paths},
    {id:"seat-contact",point:model.body.cushioning.point,paths:[model.body.cushioning.hips]},
    {id:"cb:seat",point:scale(add(...pan.bounds),.5),paths:boundsLines(pan.bounds)},
    {id:"cb:square-axle",point:scale(add(...axle.bounds),.5),paths:boundsLines(axle.bounds)},
  ];
  return {
    id:"seventeenth:intermediate-holding",source:refs.underSeat,
    bounds,sections:boundsLines(bounds),gross:boxVolume,selectedFree:boxVolume-mixing.basin.selected_union_occupied,
    support,obstructions:{axle:{bounds:axle.bounds,revision:axle.revision,overlap:axleOverlap,
      volume:axleOverlap.reduce((product,width)=>product*width,1)},pan,selectedCabinetAndShaftUnion:mixing.basin.selected_union_occupied,
      gapToCabinetTop:mixing.basin.pan_underside_minus_cabinet_top,shape:"Inherited survey union"},
    cupCollar:{from:cup.anchor,toward:collar.anchor,bearing:unit(sub(collar.anchor,cup.anchor)),basinUpperPlane:collarTrial,
      mounted:false,source:refs.underSeat,earlierSignedComparison:refs.impression},
    ribbon:{contacts:basinContacts,sourceContacts:r58.cells_with_face_contact_on_survey_box,source:refs.underSeat},
    incoming:{id:fifth.valve.id,comparedContact:fifth.pedal.contact,finiteSeatPanPoint:fifth.pedal.contactPoint,
      physicalClosure:null,sourceAppointmentRequired:true,scope:"Fifteenth positive bounded computational PRETEND"},
    outgoing:{id:"groundward:outgoing-locking",separate:true,automatic:false,physicalClosure:null,throat:null,release:null},
    computationalStanding:retained,
    nativeRefusal:fifth.nativeRefusal,ankleOnlyGap:model.walking.ankleOnlyGap,
    physicalSeal:null,capacity:null,receipt:null,
  };
}

function needleFor(model,wall,wedging,embodied) {
  const {aperture}=model;
  const {needle}=aperture;
  const hereHere=embodied?.hereHere ?? null;
  const locality=point(hereHere?.center) ? hereHere.center : aperture.cross.center;
  const wedge=wedging?.cross?.id === VAMP_SOURCES.cross.id && point(wedging.anchor) ? wedging.anchor : null;
  const upAxis=aperture.perpendicular.up;
  const from=wedge ?? locality;
  const delta=sub(aperture.center,from);
  const projection=add(from,scale(upAxis,dot(delta,upAxis)));
  const plane=hereHere ?? aperture.cross;
  const hereHereIncidence=sixteenthPlaneIncidence({
    from:needle.anchor,toward:needle.nearestOnComplementaryBearing,origin:locality,normal:plane.basis[2],
  });
  const localOffset=hereHereIncidence.point ? sub(hereHereIncidence.point,locality) : null;
  const localAddresses=localOffset ? plane.basis.slice(0,2).map(axis=>dot(localOffset,axis)) : null;
  return {
    id:needle.id,source:refs.geometry,anchor:needle.anchor,issuance:aperture.center,
    nativeResidual:needle.residualVector,magnitude:needle.residual,nativeProjection:needle.nearestOnComplementaryBearing,
    perpendicular:aperture.perpendicular,scale:aperture.complementaryCandidate.extent,
    inverseResidual:aperture.complementaryCandidate.inverseResidual,
    hereHere:{point:locality,scope:hereHere ? "Seventeenth particular HERE-HERE" : "Inherited complementary TWO CROSS comparison"},
    wedge,wall:wall.pins?.center ?? null,comparativeProjection:projection,comparativeResidual:sub(aperture.center,projection),
    hereHereIncidence:{...hereHereIncidence,address:localAddresses,
      withinAperture:localAddresses?.every(n=>Math.abs(n)<=plane.width/2+epsilon) ?? false,
      issuanceMiss:hereHereIncidence.point ? sub(aperture.center,hereHereIncidence.point) : null},
    fitted:false,closed:false,receipt:null,
  };
}

function footingFor(model,embodied) {
  const widths=[operating.route.profile.width/2,operating.route.profile.thickness/2];
  const section=r58.section_frames.find(entry=>entry.station===63);
  const retained=embodied?.footings ?? VAMP_SOURCES.coil.footings;
  const records=retained.map(entry=>{
    const [a,b,c]=entry.platform;
    const x=unit(sub(b,a));
    const y=unit(sub(c,b));
    const candidate=unit(cross(x,y));
    const n=dot(candidate,up) < 0 ? scale(candidate,-1) : candidate;
    const plate=entry.platform.map(p=>[dot(sub(p,a),x),dot(sub(p,a),y)]);
    const pen=section.vertices.map(p=>sub(p,section.center)).map(p=>add(entry.contact,p));
    const signed=pen.map(p=>dot(sub(p,a),n));
    const projected=pen.map(p=>[dot(sub(p,a),x),dot(sub(p,a),y)]);
    const extent=plate[2];
    const margin=Math.min(...projected.flatMap(([u,v])=>[u,extent[0]-u,v,extent[1]-v]));
    return {id:entry.id,section:entry.section,contact:entry.contact,platform:entry.platform,normal:n,
      nativeFrame:[x,y,n],margin,signedDistance:signed,placedEnvelope:pen,
      purchase:margin >= -epsilon && signed.every(distance=>distance>=-epsilon) &&
        signed.some(distance=>Math.abs(distance)<=epsilon),mounted:false};
  });
  return {
    id:records[0].id,source:refs.geometry,records,width:widths[0]*2,thickness:widths[1]*2,
    inheritedAddresses:r58.roll.twist_interval,support:false,receipt:null,relinquished:false,
    succession:model.walking.succession,
    terminal:{upright:sweep.upright,halfTwist:sweep.halfTwist,raised:sweep.alternative,source:refs.twist},
  };
}

function galleryFor(model,embodied,wedging) {
  const measured=mixing.floor;
  const from=measured.rim_center;
  const toward=measured.door_center;
  const shift=sub(toward,from);
  const [ground,seat]=v12.zero_one.axle_height_interval;
  const vertical=sub(seat,ground);
  const residual=sub(shift,vertical);
  const floorChart=measured.inlet_trial.floor_chart_corners;
  const doorChart=measured.inlet_trial.door_chart_corners;
  const appointed=wedging?.purchase;
  const elected=appointed?.address ? evaluateSeventeenthPocketing({
    u:appointed.address[0],v:appointed.address[1],half:appointed.footprintHalf,sourceId:appointed.hereHere,
    sourceRevision:appointed.sourceRevision,
  }) : null;
  const validElected=elected?.ok && same(elected.sourcePoint,appointed.anchor);
  const pocket=validElected ? elected : !appointed ? embodied?.pocketing : null;
  const pocketPoint=pocket?.sourcePoint;
  const receivingPoint=pocket?.receivingPoint;
  const doorCorners=model.gallery.nativeDoor.paths[0];
  const [face,faceAcross,faceUp]=[doorCorners[0],unit(sub(doorCorners[1],doorCorners[0])),
    unit(sub(doorCorners[2],doorCorners[1]))];
  let pocketing=null;
  if (pocket?.ok && point(pocketPoint) && point(receivingPoint) && !same(pocketPoint,receivingPoint)) {
    const normal=unit(cross(faceAcross,faceUp));
    const spans=[size(sub(doorCorners[1],doorCorners[0])),size(sub(doorCorners[2],doorCorners[1]))];
    const check=(from,toward)=>{
      const incidence=sixteenthPlaneIncidence({from,toward,origin:face,normal});
      const address=incidence.point ? [dot(sub(incidence.point,face),faceAcross),dot(sub(incidence.point,face),faceUp)] : null;
      return {incidence,address,inOpening:incidence.finite && address.every((n,i)=>n>=-epsilon && n<=spans[i]+epsilon)};
    };
    const corners=pocket.sourceFootprint.map((from,i)=>check(from,pocket.receivingFootprint[i]));
    pocketing={origin:pocketPoint,toward:receivingPoint,
      ...check(pocketPoint,receivingPoint),spans,corners,profileInOpening:corners.every(corner=>corner.inOpening),
      scope:"Signed finite elected TWO-to-FOUR footprint against the native Door. Jamb and loaded support remain YELLOW."};
  }
  return {
    id:"seventeenth:gallery-succession",source:refs.underSeat,
    floor:model.gallery.nativeFloor,door:model.gallery.nativeDoor,lowDoor:thing("lower-door"),
    floorDatum:from,doorDatum:toward,displacement:shift,axleRise:vertical,residual,riseDifference:shift[1]-vertical[1],
    gauge:{floorChart,doorChart,centeredMargin:measured.inlet_trial.centered_margin,
      offsetMargin:measured.inlet_trial.offset_plus_width_025_margin,inverseResidual:measured.inlet_trial.residual},
    theatre:model.gallery.theatre,retainedPassages:r58.passage,pocketing,
    jambMounted:false,pocketingMounted:false,occupied:false,actualReceipt:null,
  };
}

function onwardFor(gallery) {
  const samples=joints.mix.course;
  const compare=(id,index)=>{
    const picked=samples.slice(index-1,index+2);
    const incoming=unit(chord(picked.slice(0,2))), outgoing=unit(chord(picked.slice(1)));
    const normal=unit(cross(incoming,outgoing));
    const reference=ids=>ids.map(axis=>dot(axis,normal));
    return {
      id,points:picked,incoming,outgoing,angle:angle(incoming,outgoing),sectionBasis:[unit(cross(normal,outgoing)),normal],
      sectionNormal:outgoing,orientationResidual:Math.max(...reference([incoming,outgoing]).map(Math.abs)),
      chart:joints.authority,source:refs.joints,geometry:"Inherited detached basin-to-Gallery trial",mounted:false,
    };
  };
  const bends=[compare("ONWARD",2),compare("UPSTANDING",3)];
  const floorY=gallery.floorDatum[1];
  const onwardSections=r58.section_frames.filter(section=>section.station>=63);
  const lowY=Math.min(...onwardSections.flatMap(section=>section.vertices.map(p=>p[1])));
  const floorContacts=cells.filter(cell=>cell.index>=63).filter(cell=>cell.triangles.some(triangle=>
    Math.min(...triangle.map(p=>p[1])) <= floorY && Math.max(...triangle.map(p=>p[1])) >= floorY)).map(cell=>cell.index);
  const inward=cells.filter(cell=>cell.index<=62).reduce((sum,cell)=>sum+cell.length,0);
  const outward=cells.filter(cell=>cell.index>=62).reduce((sum,cell)=>sum+cell.length,0);
  return {
    id:"seventeenth:onward-and-upstanding",source:refs.bend,materialId:"room-ribbon:1",
    profile:{width:r58.roll.width,thickness:r58.roll.thickness},
    sections:r58.section_frames,cells,shared:cells.find(cell=>cell.index===62),
    measures:{inward,outward,union:cells.reduce((sum,cell)=>sum+cell.length,0),twist:r58.roll.twist_degrees},
    bends,comparison:samples,lowY,floorY,floorClearance:lowY-floorY,floorContacts,incidence:floorContacts.length > 0,
    physicalSupport:null,release:null,receipt:null,
  };
}

const station = (id,name,point,source,standing,paths,type)=>({id,name,point,source,standing,paths,type});

/** The inherited material, the new constitutional appointment, and bounded physics share one signed World chart. */
export function composeSeventeenthSuccession({turn=null,material=null,custody=null,wedging=material?.wedging ?? null,
    embodied=null,wallIdentity="tuple:re-step-wall",wallBearing=WALL_BEARING,from=road.from,toward=road.toward}={}) {
  const model=inherited;
  const turnId=typeof turn === "string" ? turn : turn?.turn ?? material?.turn;
  const wall=pinnedWall({material,turn:turnId,wallIdentity,wallBearing,from,toward});
  const pin=custody?.pin;
  const retained=wall.tail?.ok && pin?.id === wall.id && custody.term === wall.tail.term && pin.turn === wall.tail.turn &&
    pin.material === wall.tail.material && pin.revision === wall.tail.revision && pin.materialSource === wall.tail.line &&
    pin.line === WALL_BEARING && pin.tailAddress === wall.tail.address &&
    same(pin.tail,wall.tail.tail) && same(pin.tailRoad,wall.tail.onRoad) ? custody : null;
  const consequent=consequentFor(model,wall,material,retained);
  const needle=needleFor(model,wall,wedging,embodied);
  const footing=footingFor(model,embodied);
  const holding=holdingFor(model,retained);
  const gallery=galleryFor(model,embodied,wedging);
  const onward=onwardFor(gallery);
  const stations=[
    station("pinned-wall","Pinned RE-STEP Wall",road.origin,refs.wall,
      "Current TURN Diagonal B and registered Tail office. Finite Wall, PITON and Valve mount YELLOW.",
      wall.ok ? [[wall.pins.from,wall.pins.toward],[wall.valve.reference],wall.valve.pedalEndpoints,
        ...(wall.tail.ok ? [...wall.tail.geometry,[wall.tail.onRoad]] : [])] : [],"wall"),
    station("consequent-standing","UP ONE, THROUGHBY, OUT BY ONE",consequent.through,refs.articulation,
      "Signed articulation and reciprocal Regarding. Physical purchase and receipt remain HELD.",[consequent.path],"consequent"),
    station("needle-obstruction","Needle obstruction",needle.anchor,refs.geometry,
      "Native residual retained. The HERE-HERE and particular WEDGING comparisons leave the physical incidence YELLOW.",
      [[needle.anchor,needle.nativeProjection,needle.issuance],[needle.hereHere.point,needle.comparativeProjection],
        ...(needle.hereHereIncidence.point ? [[needle.hereHereIncidence.point,needle.issuance]] : []),
        ...(needle.wedge ? [[needle.wedge]] : [])],"needle"),
    station("finite-footing","Finite JANUSITE and Little ROUNDING Footing",footing.records[0].contact,refs.geometry,
      "Signed initial margin and native stock retained. Loaded support, twist and relinquishment YELLOW.",
      footing.records.flatMap(record=>[close(record.platform),close(record.placedEnvelope)]),"footing"),
    station("intermediate-holding","Mixing Region and the two LOCKINGS",thing("mixing").anchor,refs.underSeat,
      "Surveyed envelope and obstruction. Separate incoming and outgoing Lockings, with installed seal YELLOW.",
      [...holding.sections,...holding.support.flatMap(record=>record.paths),[holding.incoming.finiteSeatPanPoint]],"holding"),
    station("onward-bends","ONWARD and UPSTANDING",onward.shared.toward.center,refs.bend,
      "Ordered R58 and separate inherited course. Fitted transfer to the Floor YELLOW.",
      [routeCenters,...routeSections,...onward.bends.flatMap(bend=>[bend.points,
        closedSection(bend.points[1],bend.sectionBasis,[onward.profile.width/2,onward.profile.thickness/2])])],"onward"),
    station("gallery-succession","Gallery FLOORING and Door",gallery.doorDatum,refs.underSeat,
      "Distinct native Floor and Door charts. Finite detached gauge, eight signed bearings and occupied passage YELLOW.",
      [...gallery.floor.paths,...gallery.door.paths,[gallery.floorDatum,gallery.doorDatum],
        ...(gallery.pocketing ? [[gallery.pocketing.origin,gallery.pocketing.toward]] : []),
        close(gallery.gauge.floorChart),close(gallery.gauge.doorChart)],"gallery"),
  ];
  const joint = (id,things,office,signed,comparison,finding,next,regard)=>
    ({id,things,office,signed,comparison,finding,next,regard,standing:"YELLOW"});
  const remaining=[
    joint("wall-piton-five",historical.entries.map(entry=>entry.id),"FOUR calibration, departure THROUGH PITON, FIVE purchase, SIX Return",
      {pin:road.origin,bearing:road.axis,historical:wall.historicFrame},"Retained diagonal and source Tail with native R62 chart",
      "Native mapping, receiving profile and downstream Tail extent are open","Survey the finite Wall, PITON profile and ordered receiving section","pinned-wall"),
    joint("wall-valve",[wall.id ?? "tuple:re-step-wall",holding.incoming.id,"cb:seat"],"Independent conditional incoming closure",
      wall.valve ?? null,"Signed FOUR plane and finite pedal travel","No demonstrated closing face or throat",
      "Fit and survey an independent load-bearing Valve throat against the appointed PINNING","pinned-wall"),
    joint("needle-here-here",[needle.id,VAMP_SOURCES.cross.id],"Complementary eighths through the issuing Point",
      {needle:needle.anchor,issuance:needle.issuance,delta:needle.nativeResidual},"Signed proper quarter TURN and inverse",
      "The native residual is retained","Recover a fitted signed receiving extent through the elected HERE-HERE","needle-obstruction"),
    joint("footing-twist",[footing.id,onward.materialId],"Receive finite material prior to relinquishment",
      {support:footing.records[0].contact,terminal:footing.terminal},"Placed finite section and raised terminal comparison",
      "A loaded path and receipt remain open","Obtain supporting path through the twist and actual transfer","finite-footing"),
    joint("sealed-holding",["cup","collar","cb:square-axle","cb:seat",holding.incoming.id,holding.outgoing.id],
      "Groundward support and independent intermediate Holding",{bounds:holding.bounds,collar:holding.cupCollar},
      "Inherited survey and finite R58 surface contact test","No native R58 surface contacts, fitted basin or closing-face survey",
      "Survey the basin profile and both independent closure faces","intermediate-holding"),
    joint("onward-floor-door",[onward.materialId,"gallery-floor","gallery-door"],"Onward and UPSTANDING supporting succession",
      {outwardLow: onward.lowY,floor:gallery.floorDatum,door:gallery.doorDatum,bearings:gallery.theatre.doors.map(door=>door.bearing)},
      "Signed finite R58 sections, detached ordered gauge and native Door carriers",
      "Floor incidence, occupied jamb passage and actual outward release remain unproved",
      "Measure exact supported receiver and actual threshold installation","gallery-succession"),
  ];
  return {
    revision:SEVENTEENTH_SUCCESSION_SOURCE,wall,consequent,needle,footing,holding,onward,gallery,
    joints:remaining,stations,paths:stations.map(({id,type,paths})=>({id,type,paths})),
    authority:{regarding:true,qualification:false,actualReceipt:null,acquisitionDelta:0},
  };
}
