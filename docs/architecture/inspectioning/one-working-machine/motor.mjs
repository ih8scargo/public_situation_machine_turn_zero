import { add, arcPair, center, cross, distance, dot, length, norm, sub, times } from "./model.mjs";
import { boxOf, clearance, rotate, sections, separation } from "./operating.mjs";

const X=[1,0,0], Y=[0,1,0], Z=[0,0,1];
const EPS=1e-8;
const addScaled=(p,a,n)=>add(p,times(a,n));
const mix=(a,b,t)=>addScaled(a,sub(b,a),t);
const angle=(a,b)=>Math.acos(Math.max(-1,Math.min(1,dot(a,b))))*180/Math.PI;
const node=(id,point,axis)=>({id,point,axis});
const quad=([a,b,c,d])=>[[a,b,c],[a,c,d]];
const xy=[[-1,-1],[1,-1],[1,1],[-1,1]];
const square=(c,u,v,w)=>xy.map(([s,t])=>add(addScaled(c,u,s*w/2),times(v,t*w/2)));
const basis=n=>{
  const u=norm(cross(Math.abs(dot(n,Y))>.999 ? Z : Y,n));
  return [u,cross(n,u),n];
};
const frame=(origin,normal)=>({origin,axes:basis(normal)});
export const local=(f,p)=>f.axes.map(a=>dot(a,sub(p,f.origin)));
export const world=(f,p)=>f.axes.reduce((v,a,i)=>addScaled(v,a,p[i]),f.origin);
export const transfer=(p,a,b)=>world(b,local(a,p));

function transport(normal,toward) {
  const crossAxis=cross(normal,toward), magnitude=Math.hypot(...crossAxis);
  const axis=magnitude>EPS ? times(crossAxis,1/magnitude) : basis(normal)[0];
  const turn=angle(normal,toward);
  return {axis,turn,inverse:-turn,axes:basis(normal).map(a=>rotate(a,axis,turn))};
}

function finiteCarrier(section, profile, point=section.point, turn=0) {
  const u=rotate(section.width,section.normal,turn), v=cross(section.normal,u);
  return {...section,point,width:u,up:v,vertices:[
    ...square(addScaled(point,section.normal,-profile.depth/2),u,v,profile.width),
    ...square(addScaled(point,section.normal,profile.depth/2),u,v,profile.width)
  ]};
}

function closeString(eye,near,first) {
  const head=add(first.xt[0],Y);
  const initialTail=addScaled(near.origin,Z,.12);
  const bend=mix(eye,near.origin,.82);
  const tail=near.origin;
  const selected=norm(sub(tail,bend));
  const issuing=norm(sub(initialTail,bend));
  const measured=add(addScaled(tail,near.axes[2],.65),times(near.axes[0],.12));
  const delta=sub(measured,tail), longitudinal=dot(delta,near.axes[2]);
  const transverse=sub(delta,times(near.axes[2],longitudinal));
  const bow=Array.from({length:17},(_,i)=>{
    const t=i/16;
    return add(mix(bend,measured,t),times(transverse,4*t*(1-t)));
  });
  return {head,initialTail,bend,tail,finalTail:null,subsequentPINNING:null,selected,issuing,eye,measured,bow,
    longitudinal,transverse,bearing:norm(sub(bend,eye)),varianceInHeldFrame:local(near,measured),
    boundary:{origin:bend,terminal:measured,endTangents:[sub(bow[1],bow[0]),sub(bow.at(-1),bow.at(-2))],
      missing:["authored force and length balance","loaded boundary tangents","curvature and material twist law"]},
    circuit:["XT TO XT","XT TOWARD YT","Closure","YT TOWARD YT","YT TO XT"],
    rolls:{derived:null,retainedFittingChoice:-90}};
}

function boundsFor(stock, relief) {
  return Object.entries(stock).filter(([id])=>id!=="cb:table" && (!relief || id!=="cb:seat"))
    .map(([id,item])=>[id,item.bounds]).concat(relief?.map((b,i)=>["Relieved pan "+i,b]) ?? []);
}

function curvature(a,b,c) {
  const u=sub(b,a), v=sub(c,b), area=Math.hypot(...cross(u,v));
  return area>EPS ? distance(a,b)*distance(b,c)*distance(a,c)/(2*area) : null;
}

function softened(nodes) {
  return nodes.flatMap((p,i)=>{
    // Keep mount/gate sections exact. Trim only unmounted turns.
    if (!i || i===nodes.length-1 || p.axis || !p.free) return [p];
    const a=mix(p.point,nodes[i-1].point,.18), b=mix(p.point,nodes[i+1].point,.18);
    return Array.from({length:7},(_,j)=>{
      const t=j/6;
      return node(p.id+" /"+j,mix(mix(a,p.point,t),mix(p.point,b,t),t));
    });
  });
}

function pocketing(route,monitor,closure,framing) {
  const screen=monitor.bounds;
  const bottom=[center(screen)[0],screen[0][1],center(screen)[2]];
  const forward=norm(sub(route.cage,bottom));
  const source=frame(bottom,forward);
  const gate=route.gates[2];
  const receiver={origin:gate.origin,axes:[gate.width,gate.up,gate.axis]};
  const projection=transport(forward,receiver.axes[2]);
  const under=[bottom[0],bottom[1]-route.profile.width,bottom[2]+.12];
  const floor=route.ribbon.findIndex(s=>s.id==="Gallery Floor");
  const fromFloor=route.ribbon.slice(floor);
  const free=(id,p)=>({...node(id,p),free:true});
  const socket=route.ribbon[0], approach=route.ribbon[1];
  const aft=bottom[2]-.32;
  const lowCrossing=[under[0],under[1],bottom[2]];
  const terminal=route.ribbon.at(-1);
  const corridor=route.ribbon.find(s=>s.id==="Gallery descent").point[0];
  const stem=[
    socket,approach,free("Appointed Stringing · near side",[closure.bend[0],approach.point[1],approach.point[2]-.36]),
    free("Slate DOWN UNDER",[under[0],under[1],aft]),
    node("Lower Crossing plane",lowCrossing,Z),node("Lower monitor outlet",under,Z)
  ];
  const direct=sections([
    ...stem,node("Direct Cage center alignment",route.cage,receiver.axes[2]),...fromFloor.slice(3)
  ],route.profile).map((s,i)=>i===0 ? socket : (fromFloor.find(p=>p.id===s.id) ?? s));
  const variants=[
    [free("Lower monitor · over across",[corridor,under[1],under[2]]),
      free("Below monitor · Gallery descent",[corridor,route.floor[1],under[2]])],
    [free("Lower monitor · port corridor",[corridor,under[1],aft]),
      free("Gallery descent · lower shoulder",[corridor,route.floor[1],aft])],
    [free("Lower monitor · west corridor",[screen[0][0]-.20,under[1],aft]),
      free("Gallery descent · west shoulder",[screen[0][0]-.20,route.floor[1],aft])]
  ].map((lead,i)=>{
    const prefix=[...stem,...lead,free("Floor approach · sewn lead",[lead[1].point[0],route.floor[1],route.floor[2]])];
    const sampled=i===1 ? softened([...prefix,fromFloor[0]]).slice(0,-1) : prefix;
    const spine=sections([...sampled,fromFloor[0]],route.profile);
    return [socket,...spine.slice(1,-1),...fromFloor];
  });
  const stock=boundsFor(route.stock,route.panRelief);
  const attempts=[direct,...variants].map((ribbon,i)=>{
    const native=clearance(ribbon,boundsFor(route.stock,null)), relieved=clearance(ribbon,stock);
    const neighboring=ribbon.slice(1,-1).map((p,i)=>{
      const before=ribbon[i], after=ribbon[i+2];
      return {id:p.id,turn:angle(norm(sub(p.point,before.point)),norm(sub(after.point,p.point))),
        radius:curvature(before.point,p.point,after.point)};
    });
    const combined=separation([...framing,...ribbon.slice(1)],route.profile);
    return {id:["Direct signed Ray","East corridor","East corridor · softened","West corridor"][i],
      ribbon,native,relieved,neighboring,nonlocal:{nearest:combined.nearest,conflicts:combined.conflicts,
        excludedShortPairs:combined.skipped.length},developed:length(ribbon.map(s=>s.point))};
  });
  const successful=attempts.find(a=>a.relieved.clear && !a.nonlocal.conflicts.length);
  const selected=successful ?? attempts.slice(1).sort((a,b)=>
    a.relieved.refusals.length-b.relieved.refusals.length || a.nonlocal.conflicts.length-b.nonlocal.conflicts.length)[0];
  const inheritedNearest=route.combined.nearest;
  const all=[...framing,...route.ribbon.slice(1)];
  const tight=inheritedNearest.cells.map(id=>all.find(s=>s.id===id));
  const loopAngle=(s,i)=>i>=selected.ribbon.length-2 ? 180 : 0;
  const probes=[1,.25,.09,.06].map(size=>{
    const footprint={width:size,thickness:size,depth:size};
    const profile=selected.ribbon.slice(0,-2).map((s,i)=>finiteCarrier(s,footprint,s.point,loopAngle(s,i)));
    return {size,cageMargin:.15-size/2,
      valveMargin:.15-size/2,envelope:clearance(profile,stock)};
  });
  const carrier=selected.ribbon.map((s,i)=>finiteCarrier(s,{width:.06,depth:.06},s.point,loopAngle(s,i)));
  const sample=carrier.find(s=>s.id===route.ribbon[floor+2].id);
  const materialFrame={origin:sample.point,axes:[sample.width,sample.up,sample.normal]};
  const receivedFrame={origin:terminal.point,axes:[terminal.width,terminal.up,terminal.normal]};
  const atCage=world(materialFrame,[.012,.012,0]);
  const atTable=transfer(atCage,materialFrame,receivedFrame);
  const turnedAtTable=add(terminal.point,rotate(sub(atTable,terminal.point),terminal.normal,180));
  const marking={address:"renewal:DEMO-R/mark",sourceID:"specimen:R:1",profile:"Bounded representative .06 envelope",
    atCage,atTable,turnedAtTable,
    uprightContact:atTable[1]-.014-route.support.top,
    halfTwistedContact:turnedAtTable[1]-.014-route.support.top,leading:addScaled(atCage,materialFrame.axes[2],.03),
    trailing:addScaled(atCage,materialFrame.axes[2],-.03),
    radius:.014,upperLoop:[[-.020,.021,-.018],[0,.025,0],[.020,.021,.018]].map(p=>world(materialFrame,p)),
    axle:terminal.normal,halfTwist:180,untwist:-180,materialFrame,receivedFrame};
  return {id:"renewal:pocketing/interval-R",source,receiver,projection,departure:bottom,under,lowCrossing,selected:selected.id,
    bendToLead:{from:closure.bend,to:stem[2].point,offset:sub(stem[2].point,closure.bend),inverse:sub(closure.bend,stem[2].point)},
    course:selected.ribbon,successful:successful?.id ?? null,attempts,priorStock:route.installed.minimumSeparatingMargin,
    limitingInher: {...inheritedNearest,centers:tight.map(s=>s.point),vertices:tight.map(s=>s.vertices)},
    probes,carrier,marking,curveScope:"Neighboring cells share an edge by construction. Three-point radii and explicit extended envelopes are sampled bounds. Continuous curvature, between-sample twist, compression and installed supports are YELLOW.",
    table:route.support,cob:route.cobAtTable};
}

function regardingAt(m,yaw,pitch) {
  const u=rotate(X,Y,yaw);
  const n=rotate(rotate(Z,Y,yaw),u,pitch), v=cross(n,u);
  const eyeAt=(right,a,b)=>add(m.voice.neck,rotate(rotate(sub(m.eye,m.voice.neck),Y,a),right,b));
  const eye=eyeAt(u,yaw,pitch);
  const c=addScaled(eye,n,m.reach);
  const corners=square(c,u,v,m.side);
  const steps=Math.max(1,Math.ceil(Math.max(Math.abs(yaw),Math.abs(pitch))/5));
  const breadth=Array.from({length:steps+1},(_,i)=>{
    const t=i/steps, right=rotate(X,Y,yaw*t);
    const forward=rotate(rotate(Z,Y,yaw*t),right,pitch*t);
    return square(addScaled(eyeAt(right,yaw*t,pitch*t),forward,m.reach),right,cross(forward,right),m.side);
  });
  const wedges=breadth.slice(1).flatMap((b,i)=>{
    const a=breadth[i];
    return xy.flatMap((_,j)=>{const k=(j+1)%4;return quad([a[j],a[k],b[k],b[j]]);});
  });
  const arc=m.arc.rows.map(({station,reference:point,particular:actual,displacement,signedUp,magnitude})=>{
    const first=local({origin:c,axes:[u,v,n]},point), second=local({origin:c,axes:[u,v,n]},actual);
    return {station,reference:point,particular:actual,signedUp,magnitude,
      localReference:first,localParticular:second,delta:[u,v,n].map(a=>dot(displacement,a)),
      inside:second.slice(0,2).every(value=>Math.abs(value)<=m.side/2)};
  });
  return {angles:[yaw,pitch],c,n,u,v,corners,breadth,wedges,arc,arcMaximum:arc.find(row=>row.station===m.arc.maximum?.station) ?? null,
    arcRefusal:m.arc.refusal,ray:[eye,c],pivot:m.voice.neck,
    caps:[breadth[0],corners],
    projections:{along:n,face:[m.side,m.side],edgeDirection:u,edge:[m.side,0],centerlineEndOn:[0,0]}};
}

export function makeMotor(data,register,inherited) {
  const {route,datum,assembly,joint}=inherited;
  const monitor=data.world.stock["cb:monitor"];
  const eye=data.body.landmarks.eye;
  const apertureZ=data.world.partitions.primary_Z;
  const near=frame([eye[0],eye[1],apertureZ],Z);
  const fore=center(monitor.bounds);
  const seat=datum.seat, ground=datum.axleFoot;
  const pan=data.world.stock["cb:seat"].bounds;
  const sacral=[fore[0],datum.contact[1],mix(pan[0],pan[1],.25)[2]];
  const points=[ground,seat,sacral,datum.neck,datum.head,eye,fore,joint.forward.at(-1)];
  const ray=points.slice(1).map((p,i)=>frame(p,norm(sub(p,points[i]))));
  const alignment=ray.slice(1).map((p,i)=>{
    const previous=ray[i], rotation=transport(previous.axes[2],p.axes[2]);
    return {from:previous,to:p,displacement:sub(p.origin,previous.origin),rotation};
  });
  const first=assembly.frames[0], advance=assembly.transitions[0];
  const lift=mix(first.origin,advance.receiver,1);
  const landingAtRest=square(first.origin,first.basis[0],first.basis[1],register.dimensions.here);
  const upOne=add(first.origin,advance.displacement);
  const landingParticular=square(lift,assembly.frames[1].basis[0],assembly.frames[1].basis[1],register.dimensions.here);
  const interpolation=landingAtRest.map((p,i)=>[p,landingParticular[i],sub(landingParticular[i],p)]);
  const closure=closeString(eye,near,first);
  const rear=data.standing.cup;
  const rim=[[2.52,1.81,-3.49],[3.48,1.81,-3.49],[3.48,2.03,-3.49],[2.52,2.03,-3.49]];
  const voice={mouth:data.body.landmarks.mouth,neck:datum.neck,rear,cloth:rim,hook:data.standing.hook,
    budget:data.standing.hookBudget,slate:[fore[0],monitor.bounds[0][1],fore[2]],capacities:["typing","Human-confirmed voicing","Stage Apron"],
    cupTrial:rim.map((p,i)=>addScaled(p,Z,-.12*Math.sin(Math.PI*(i+.5)/4))),
    retainedPurchase:[rear,center(rim)],resounding:"Separate appointed Hook and retained purchase. Acoustic/actuation law YELLOW."};
  const tube=pocketing(route,monitor,closure,assembly.ribbon);
  return {revision:"atlas-renewal/motor-v1@d6a3246847829635923ca05b5c81b0a37fdab11a",
    direction:inherited.direction,relations:register.relations,eye,near,monitor:frame(fore,Z),
    reach:distance(eye,near.origin),side:Math.min(...[0,1].map(i=>monitor.bounds[1][i]-monitor.bounds[0][i])),
    arc:arcPair(data,register),ground,seat,sacral,contact:datum.contact,hip:datum.sacral,
    seatOffset:sub(sacral,datum.sacral),worldZERO:datum.worldZero,points,alignment,oldJoint:joint,
    six:data.world.six,landings:{rest:landingAtRest,particular:landingParticular,upOne,interpolation,
      ancestry:advance.id,turn:advance.angle},closure,voice,tube,table:route.table,

    authored:Object.freeze({id:"renewal:authored/R/1",sourceID:"specimen:R:1",address:"WEDGING · interval R",revision:1}),
    standing:Object.freeze({id:"renewal:previously-standing/1",ancestry:"inherited comparison",
      ordered:[route.securing.Head,route.securing.Tail],receipt:null}),
    poses:inherited.poses,baseline:inherited.baseline};
}

export const motorInitial=Object.freeze({stage:"rest",yaw:0,pitch:0,regard:"forward",stock:"native",
  phase:0,held:false,closed:false,elected:false,setting:"ONE Machine"});

export const motorStages=[
  ["rest","AT REST"],["regard","Particular Regarding"],["voice","Voicing and Slate"],["appoint","Prospective Appointmenting"],
  ["closure","Closure and Bowstring"],["seven","SEVEN · DEFORMATIONING"],["withhold","Withhold RE-STEP"],
  ["passage","Tube · finite trial"],["alongside","Standing ALONGSIDE WITH"],["secure","COB receiving and securing"],["round","ROUNDABOUT"]
];

export function motorEvent(state,event) {
  switch (event) {
    case "return": return {...motorInitial};
    case "appoint": return {...state,held:true,stage:"appoint"};
    case "close": return state.held ? {...state,closed:true,stage:"closure"} : state;
    case "withhold": return {...state,elected:false,stage:"withhold",phase:0};
    case "elect": return state.held && state.closed ? {...state,elected:true,stage:"passage",phase:0} : state;
    default: return state;
  }
}

export function readMotor(m,state) {
  const regard=regardingAt(m,state.yaw,state.pitch);
  const attempt=m.tube.attempts.find(a=>a.id===m.tube.selected);
  const accepted=state.held && state.closed && state.elected;
  const solved=accepted && state.stock==="relieved" && !!m.tube.successful && m.tube.probes.at(-1).envelope.clear;
  const stock=state.stock==="native" ? attempt.native : attempt.relieved;
  const refusal=stock.refusals[0] ?? stock.uncertain[0] ?? null;
  const index=state.stage==="alongside" || state.stage==="secure" || state.stage==="round" ? attempt.ribbon.length-1 : state.phase;
  const blocked=refusal ? attempt.ribbon.findIndex(p=>p.id===refusal.interval[1]) : -1;
  const i=accepted && blocked>=0 ? Math.min(index,blocked) : index;
  const status=!accepted ? state.held ? "Held · consequence withheld" : "Prior Standing retained" :
    solved ? "Representative finite trial · no receipt" :
    refusal ? "REFUSED · "+refusal.solid : "WITHHELD · finite clearance or mechanical conditions open";
  const [, , , , f,g]=m.alignment;
  const chart=state.regard==="forward" ? [f.from,f.to,g.to] : [g.to,f.to,f.from];
  return {revision:m.revision,regard,chart,
    direction:state.regard==="forward" ? m.points : m.points.toReversed(),
    inherited:m.standing,held:state.held ? m.authored : null,closure:state.closed ? m.closure : null,
    receipt:null,payout:null,acquired:false,eligible:accepted,solved,status,section:attempt.ribbon[i],
    index:i,available:attempt.ribbon.length,refusal,previewStage:state.stage,withheld:!accepted};
}
