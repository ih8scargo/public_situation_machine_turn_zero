import evidence from "./seventeenth-e-evidence.json" with {type:"json"};
import {add, cross, dist, dot, loop, mean, profiles, scale, specimens, sub, tableImage, tableInverse, unit} from "./seventeenth-d-material.mjs";

const eps = 1e-9;
const rad = Math.PI/180;
const up = [0,1,0];
const xt = [1,0,0];
export const workshop = evidence;
export const foldedModes = {here:"HERE SEAM comparison", toward:"Perpendicular WEDGING comparison"};
export const scaleNames = Object.fromEntries(Object.entries(specimens).map(([id,{name}])=>[id,name]));
export const cageCount = evidence.scales.course;
export const boundaries = Array.from({length:cageCount+1},(_,i)=>i*evidence.scales.cage);
const ordinals = boundaries.slice(0,-1);
export const defaultElection = Object.freeze({card:0,course:"here",face:"front",scale:"six",layer:"card",moment:"rest",
  perch:9,slice:0,fold:"here",opened:true,sheet:0,gathered:-1,door:0,bridge:false,needle:"refashion"});
const stateRules = {
  card:value=>ordinals.includes(value),course:value=>["here","across"].includes(value),
  face:value=>["front","back"].includes(value),scale:value=>Object.hasOwn(scaleNames,value),
  layer:value=>["card","gathered"].includes(value),moment:value=>evidence.frozen.some(row=>row.id===value),
  perch:value=>ordinals.includes(value),slice:value=>[0,1,2,3].includes(value),fold:value=>Object.hasOwn(foldedModes,value),opened:value=>typeof value==="boolean",
  sheet:value=>Number.isInteger(value)&&Math.abs(value)<=45,
  gathered:value=>Number.isInteger(value)&&value>=-1&&value<cageCount,
  door:value=>[0,1,2,3].includes(value),bridge:value=>typeof value==="boolean",
  needle:value=>["refashion","new-pocketing"].includes(value),
};

export function boundedElection(candidate) {
  const keys = Object.keys(defaultElection);
  if (!candidate || Object.keys(candidate).length !== keys.length ||
      keys.some(key=>!stateRules[key](candidate[key]))) throw new RangeError("Elect a registered ribbon investigation.");
  return Object.fromEntries(keys.map(key=>[key,candidate[key]]));
}

export function railElection(previous, action, value) {
  const current = boundedElection(previous);
  const replace = fields => boundedElection({...current,...fields});
  switch (action) {
    case "gather":
      if (current.card<=current.gathered) return current;
      return replace({gathered:current.card,opened:false});
    case "unfold": return replace({opened:true});
    case "refold":
      if (current.gathered<0) throw new RangeError("Gather an ordered run before RE-FOLDING.");
      return replace({opened:false});
    case "turn": return replace({face:current.face==="front"?"back":"front"});
    case "stand": return replace({perch:current.card});
    case "door": return replace({door:value,bridge:false});
    case "bridge": return replace({bridge:true});
    case "return":
      return {...defaultElection,scale:current.scale,moment:current.moment,
        gathered:current.gathered,fold:current.fold};
    default:
      if (!["card","course","scale","layer","moment","slice","fold","sheet","needle"].includes(action))
        throw new RangeError("That action belongs to a different office.");
      return replace({[action]:value});
  }
}

export function rotate(vector, axis, degrees) {
  const k = unit(axis);
  const angle = degrees*rad;
  const fixed = scale(k,dot(k,vector)*(1-Math.cos(angle)));
  return add(add(scale(vector,Math.cos(angle)),scale(cross(k,vector),Math.sin(angle))),fixed);
}

const about = (point,pivot,axis,degrees) => add(pivot,rotate(sub(point,pivot),axis,degrees));
const mapPath = (paths,transform) => paths.map(path=>path.map(transform));
const {chart} = evidence.world;
const project = point => tableImage(point,chart);
const restore = point => tableInverse(point,chart);
const measure = path => path.slice(1).reduce((sum,p,index)=>sum+dist(p,path[index]),0);

function boxPassage(from,toward,[low,high]) {
  let start=0, end=1;
  for (const [i,direction] of sub(toward,from).entries()) {
    if (Math.abs(direction)<eps) {
      if (from[i]<low[i]||from[i]>high[i]) return null;
      continue;
    }
    const [a,b]=[(low[i]-from[i])/direction,(high[i]-from[i])/direction].sort((x,y)=>x-y);
    start=Math.max(start,a);
    end=Math.min(end,b);
    if (start>end) return null;
  }
  return [start,end].map(t=>add(from,scale(sub(toward,from),t)));
}

export function needleSuccession(mode,{yaw=12,bend=18,order=["YT","XT TOWARD YT"]}={}) {
  if (!stateRules.needle(mode) || ![yaw,bend].every(value=>Number.isFinite(value)&&Math.abs(value)<=45))
    throw new RangeError("Use a bounded Needle succession.");
  const {purchase,needleDirection,groundward} = evidence.origins;
  const inherited = rotate(needleDirection,xt,purchase.angle);
  if (mode==="refashion") return {id:mode,purchase,from:groundward,inherited,stages:[],bearing:inherited,mounted:null};
  if (order.join(">")!=="YT>XT TOWARD YT") throw new RangeError("YT TURNS FIRST. XT TOWARD YT FOLLOWS.");
  const turned = rotate(inherited,up,yaw);
  const bearing = rotate(turned,xt,bend);
  return {id:mode,purchase,from:groundward,inherited,stages:[
    {office:"YT",degrees:yaw,bearing:turned},{office:"XT TOWARD YT",degrees:bend,bearing},
  ],bearing,mounted:null};
}

export function carriedArchitecture(degrees) {
  if (!stateRules.sheet(degrees)) throw new RangeError("Choose a signed HIP comparison up to 45 degrees.");
  const o = evidence.origins;
  const turn = point=>about(point,o.hip,up,degrees);
  const panTurn = point=>about(point,o.seat,up,degrees);
  const restoreTurn = point=>about(point,o.hip,up,-degrees);
  const moved = {zero:turn(o.carriedZero),alternativeZero:turn(o.carriedAlternative),one:turn(o.seat),
    pittoning:turn(o.pittoning),cup:turn(o.cup),collar:turn(o.collar),cloth:turn(o.cloth),
    acquisitionLine:mapPath(o.mountingAcquisition.paths,turn)};
  const zeroToOne=sub(o.seat,o.carriedZero);
  const relative=sub(moved.one,moved.zero);
  return {degrees,axis:up,hip:o.hip,hipSpacing:o.hipSpacing,hipProxy:o.hipProxy,
    sourceZero:o.carriedZero,worldZero:o.worldZero,groundward:o.groundward,pivotOne:o.seat,
    oneOnOne:{point:o.seat,axis:up,pan:mapPath(evidence.world.pan,panTurn),mount:null},
    moved,zeroToOne,relative,offsetResidual:dist(relative,rotate(zeroToOne,up,degrees)),
    inverseResidual:dist(restoreTurn(moved.zero),o.carriedZero),
    anatomy:mapPath(evidence.world.body,turn),rear:mapPath(evidence.world.carried,turn),
    purchaseResidual:dist(o.cup,o.cloth),seatedRise:moved.zero[1]-o.groundward[1]};
}

function ribbonAt(length,s,origin,forward,foldAxis,degrees) {
  const normal=unit(cross(foldAxis,forward));
  const k=degrees*rad/length;
  const angle=k*s;
  const center=k
    ? add(origin,add(scale(forward,Math.sin(angle)/k),scale(normal,(1-Math.cos(angle))/k)))
    : add(origin,scale(forward,s));
  const tangent=add(scale(forward,Math.cos(angle)),scale(normal,Math.sin(angle)));
  const gauge=unit(cross(tangent,foldAxis));
  const corners=[[-1,-1],[1,-1],[1,1],[-1,1]].map(([u,v])=>
    add(center,add(scale(foldAxis,u*profiles.width/2),scale(gauge,v*profiles.thickness/2))));
  return {s,center,tangent,widthAxis:foldAxis,normal:gauge,corners};
}

function cardRibbon(id,length,origin,forward,axis,degrees) {
  const points=Array.from({length:9},(_,j)=>ribbonAt(length,length*(id+j/8)/cageCount,origin,forward,axis,degrees));
  const paths=[points.map(p=>p.center),...Array.from({length:4},(_,i)=>points.map(p=>p.corners[i])),
    loop(points[0].corners),loop(points.at(-1).corners)];
  const face=(u,v)=>loop([...points.map(p=>p.corners[u]),...points.toReversed().map(p=>p.corners[v])]);
  const [first,last]=[points[0],points.at(-1)];
  return {index:id,id:evidence.cards[id].id,originatingTuple:"PRETEND Tuple TWO",source:evidence.origins.purchase,
    station:[first.s,last.s],developed:last.s-first.s,head:first.center,tail:last.center,leading:first.tangent,
    trailing:last.tangent,width:profiles.width,thickness:profiles.thickness,points,paths,
    front:face(3,2),back:face(0,1),installed:null};
}

function finitePlanes(sheet,turned) {
  const source=sheet.points[0];
  const planePath=(origin,u,v)=>{
    const [a,b]=[scale(u,.5),scale(v,.5)];
    return loop([sub(sub(origin,a),b),add(sub(origin,b),a),add(add(origin,a),b),add(sub(origin,a),b)]);
  };
  return [
    {id:"sheet-plane",normal:source.normal,path:planePath(source.center,source.widthAxis,source.tangent)},
    {id:"sheet-perpendicular",normal:source.tangent,path:planePath(source.center,source.widthAxis,source.normal)},
    {id:"sheet-parallel",normal:source.normal,path:planePath(add(source.center,scale(source.normal,.15)),source.widthAxis,source.tangent)},
    {id:"carried-back-reference",normal:rotate([0,0,1],up,turned.degrees),path:turned.rear[0]},
  ];
}

export function doorComparison(index, requested) {
  if (!stateRules.door(index) || typeof requested!=="boolean") throw new RangeError("Elect a surveyed lateral position.");
  const m=evidence.mixing;
  const rotation=(index-1)*90;
  const chartPoint=(angle,height)=>add(m.center,[m.radius*Math.cos(angle),height,m.radius*Math.sin(angle)]);
  const span=m.surveyCeiling-m.floor;
  const angle=index*Math.PI/2;
  const opening=chartPoint(angle,span*.55);
  const aligned=about(opening,m.center,up,rotation);
  const aperture=loop([chartPoint(angle-.21,span*.35),chartPoint(angle+.21,span*.35),
    chartPoint(angle+.21,span*.75),chartPoint(angle-.21,span*.75)]);
  const mouth=meanSeam();
  const course=requested ? [aligned,mouth,m.wall[0]] : null;
  const rings=[0,span].map(height=>Array.from({length:33},(_,i)=>chartPoint(i*Math.PI/16,height)));
  const uprights=[0,8,16,24].map(i=>rings.map(ring=>ring[i]));
  const pan=evidence.world.panBounds;
  const halfPan=(pan[1][0]-pan[0][0])/2;
  const cap=m.radius**2*Math.acos(halfPan/m.radius)-halfPan*Math.sqrt(m.radius**2-halfPan**2);
  const planObstruction=Math.PI*m.radius**2-4*cap;
  const bridge=course ? {path:course,developed:measure(course),
    panContacts:course.slice(1).map((end,i)=>boxPassage(course[i],end,pan)).filter(Boolean),
    physicalPassage:null,receipt:null} : null;
  return {index,rotation,opening,aligned,aperture,bridge,paths:[...rings,...uprights],
    source:m.file,sourceFolder:m.folder,openingOffice:"Trial angular reading of the same retained resource",
    staging:m.wall,panClearance:m.surveyToPan,planObstruction,apertureCoupling:null,lockings:m.lockings,
    availablePassage:false,receipt:null};
}

function meanSeam() {return scale(add(...evidence.world.seam),.5);}

export function compareRail(election=defaultElection) {
  const state=boundedElection(election);
  const {card,perch,scale:scaleID,opened,gathered,fold,sheet:degrees,moment}=state;
  const momentRecord=evidence.frozen.find(row=>row.id===moment);
  const turned=carriedArchitecture(degrees);
  const base=sub(evidence.origins.originalToward,evidence.origins.originalFrom);
  const sourceWidth=unit(cross(base,up));
  const sourceForward=unit(rotate(base,sourceWidth,evidence.origins.purchase.angle));
  const forward=rotate(sourceForward,up,degrees);
  const referenceAxis=fold==="here" ? evidence.planes[2].u : evidence.planes[3].normal;
  const axis=unit(sub(referenceAxis,scale(forward,dot(referenceAxis,forward))));
  const extent=specimens[scaleID].length;
  const sweep=opened ? 0 : fold==="here" ? 60 : -45;
  const ribbons=ordinals.map(id=>cardRibbon(id,extent,turned.moved.pittoning,forward,axis,sweep));
  const selected=ribbons[card];
  const adjacent=card>0 && gathered>=card-1 ? ribbons[card-1] : null;
  const face=state.face==="front"?"front":"back";
  const layer=state.layer==="gathered" && adjacent ? adjacent : selected;
  const court=finitePlanes(layer,turned);
  const traced=loop(momentRecord.comparison.corners.map(point=>about(point,evidence.origins.hip,up,degrees)));
  const rigid=loop(momentRecord.comparison.rigid.map(point=>about(point,evidence.origins.hip,up,degrees)));
  const bow=evidence.bow.points.map(point=>about(point,evidence.origins.hip,up,degrees));
  const supported=ordinals.filter(i=>i<=gathered);
  const prefix=supported.map(i=>ribbons[i].id);
  const seats=[evidence.origins.pittoning,evidence.origins.seat,evidence.planes[4].center,meanSeam(),
    evidence.world.here,evidence.wall.path[0],evidence.world.reliableCenter,mean(momentRecord.comparison.corners),
    evidence.bow.centerline,evidence.world.ninth];
  const present=seats[perch];
  const sight=[present,layer.head];
  const common={
    selected:[layer[face],...layer.paths],flipped:[layer[face==="front"?"back":"front"]],
    joins:ribbons.filter(r=>supported.includes(r.index)).flatMap(r=>r.paths),
    related:court.map(plane=>plane.path),seven:[traced,rigid],bow:[bow],
  };
  const reciprocity=Object.fromEntries(Object.entries(common).map(([key,paths])=>[key,mapPath(paths,project)]));
  const pathPoints=Object.values(common).flat(2);
  const roundTrip=Math.max(...pathPoints.map(point=>dist(point,restore(project(point)))));
  const stockGap=Math.max(...ribbons.slice(1).map((ribbon,i)=>dist(ribbons[i].tail,ribbon.head)));
  return {state,card:evidence.cards[card],layer:layer.id,
    identity:[evidence.predecessor,evidence.material.turn,evidence.material.term].join(":"),
    revision:JSON.stringify(state),comparison:momentRecord,
    authority:{term:evidence.material.term,turn:evidence.material.turn,recorded:momentRecord.recorded,
      acquired:false,receipt:null,canWrite:false},
    material:{source:scaleID,developed:extent,stockGap,profile:profiles,ribbons,prefix,
      heading:forward,axis,sweep,radius:sweep ? extent/Math.abs(sweep*rad) : null,
      current:layer,adjacent:adjacent?.id??null,preceding:prefix.filter(id=>Number(id.split("/").at(-1))<card)},
    out:{
      original:layer.points.map(p=>add(evidence.origins.pittoning,scale(sourceForward,p.s))),here:common,reciprocal:reciprocity,
      fieldside:layer.points.map(p=>sub(p.center,evidence.origins.groundward)),
      present:{origin:present,head:sub(layer.head,present),bearing:sight,reciprocal:sight.map(project)},
      chart,roundTrip,purchase:evidence.origins.purchase,originTuple:layer.originatingTuple,presentTuple:perch,
    },
    planes:court,turned,slice:evidence.slices.registrations[state.slice],bow:{from:bow[0],toward:bow.at(-1),sampleLength:measure(bow),chord:dist(bow[0],bow.at(-1)),
      original:evidence.bow,loaded:null},
    needle:needleSuccession(state.needle),door:doorComparison(state.door,state.bridge),
  };
}

export function assertComparison(scene) {
  const lawful=compareRail(scene.state);
  const same=(a,b)=>JSON.stringify(a)===JSON.stringify(b);
  if (!same(scene.out.purchase,lawful.out.purchase)) throw Error("The originating Needle Purchase is retained.");
  if (!same(scene.material.ribbons,lawful.material.ribbons)) throw Error("Finite ribbon dimensions or originating number changed.");
  if (!same(scene.material.prefix,lawful.material.prefix)) throw Error("The inherited Gathering prefix must continue.");
  if (!same(scene.out.reciprocal,lawful.out.reciprocal)) throw Error("Reciprocal surfaces must consume their shared signed source.");
  if (!same(scene.authority,lawful.authority)) throw Error("Investigative Regarding affords no authoritative write or receipt.");
  if (!same(scene.turned,lawful.turned)) throw Error("Carried ZERO and World ZERO have separate references.");
  return scene;
}

export function assertCages(course) {
  if (course.length!==cageCount ||
      course.some((c,i)=>c.id!==evidence.cards[i].id||c.from!==boundaries[i]||c.toward!==boundaries[i+1]||
        Math.abs(c.span-evidence.scales.cage)>eps))
    throw Error("The equal originating cages and their ten identities are protected.");
  return course;
}

export const cages=Object.freeze(assertCages(evidence.cards.map(({id},i)=>
  Object.freeze({id,from:boundaries[i],toward:boundaries[i+1],span:evidence.scales.cage}))));
