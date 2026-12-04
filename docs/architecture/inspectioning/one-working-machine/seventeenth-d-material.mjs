import operating from "./operating-witness.json" with {type:"json"};
import motor from "./motor-witness.json" with {type:"json"};
import {clearance} from "./stock-clearance.mjs";

export const predecessor = "e8d121315138be09cc35c2a4fa30f787cc5b95fc";
export const profiles = Object.freeze({
  width: operating.route.profile.width,
  thickness: operating.route.profile.thickness,
  source: "operating-witness.json#/route/profile",
});
export const specimens = Object.freeze({
  six: {name:"SIX · ROOMING",length:6, datum:0, held:"Head", runs:[1,2,.5,1.5,1], turns:[0,90,0,-90,0]},
  four: {name:"FOUR · Pocketing",length:4, datum:4, held:"Tail", runs:[1,2,1], turns:[0,90,0]},
  foot: {name:"ONE AND A HALF · Footing inquiry",length:1.5, datum:.5, held:"Intermediate Bearing", runs:[.5,.5,.5], turns:[0,45,0]},
});

export const add = (a,b) => a.map((n,i) => n+b[i]);
export const sub = (a,b) => a.map((n,i) => n-b[i]);
export const scale = (v,a) => v.map(x => x*a);
export const dot = (a,b) => a.reduce((v,x,i) => v+x*b[i],0);
export const dist = (a,b) => Math.hypot(...sub(a,b));
export const unit = v => scale(v,1/Math.hypot(...v));
export const cross = ([x,y,z],[u,v,w]) => [y*w-z*v,z*u-x*w,x*v-y*u];
export const lerp = (a,b,t) => add(a,scale(sub(b,a),t));
export const mean = points => scale(points.reduce(add),1/points.length);
export const loop = points => [...points,points[0]];
const round = value => Number(value.toFixed(10));
const up = [0,1,0];
const eps = 1e-9;
const finitePoint = p => Array.isArray(p) && p.length===3 && p.every(Number.isFinite);

function frameAt(station, runs, turns, forward, across) {
  let point=[0,0,0], angle=0, first=0;
  for (const [index,length] of runs.entries()) {
    const used=Math.min(length,Math.max(0,station-first));
    const k=turns[index]*Math.PI/180/length;
    const end=angle+k*used;
    const u=k ? (Math.sin(end)-Math.sin(angle))/k : used*Math.cos(angle);
    const v=k ? (Math.cos(angle)-Math.cos(end))/k : used*Math.sin(angle);
    point=add(point,add(scale(forward,u),scale(up,v)));
    if (station<=first+length+eps || index===runs.length-1) {
      const tangent=add(scale(forward,Math.cos(end)),scale(up,Math.sin(end)));
      const normal=cross(tangent,across);
      return {point,tangent,across,normal,angle:end*180/Math.PI,run:index};
    }
    angle=end;
    first+=length;
  }
  throw Error("A ribbon station must belong to an ordered run.");
}

function pointsAt(frame,position,width=profiles.width,thickness=profiles.thickness) {
  const corners=[[-1,-1],[1,-1],[1,1],[-1,1]];
  return corners.map(([u,v])=>add(position,add(scale(frame.across,u*width/2),scale(frame.normal,v*thickness/2))));
}

function intervals(length) {
  return Array.from({length:2*length},(_,index)=>{
    const counterpart=index%2===0 ? index+1 : index-1;
    return {ordinal:index+1,from:index/2,toward:(index+1)/2,unit:Math.floor(index/2)+1,
      localSigned:[index%2===0?-.5:0,index%2===0?0:.5],
      office:index%2===0?"HERE":"Projectioning",
      corresponding:counterpart<2*length ? counterpart+1 : null,
      standing:"bounded longitudinal address pairing · installed through-bend incidence YELLOW"};
  });
}

export function tableImage(point, chart) {
  return add(chart.table,chart.basis.map((_,axis)=>chart.basis.reduce((n,column,i)=>n+column[axis]*(point[i]-chart.native[i]),0)));
}

export function tableInverse(point,chart) {
  return add(chart.native,chart.basis.map(column=>dot(sub(point,chart.table),column)));
}

export function composeRibbon(id,{head,tail,footing,table,phase}){
  const spec=specimens[id];
  if (!spec || ![head,tail,footing,table?.native,table?.table].every(finitePoint) ||
      !Array.isArray(phase) || phase.length!==2 || phase.some(n=>!Number.isFinite(n)||n<0||n>1)) {
    throw new RangeError("Supply a registered specimen, finite source datums and two bounded bend parameters.");
  }
  const hereDirection=unit([tail[0]-head[0],0,tail[2]-head[2]]);
  const across=cross(up,hereDirection);
  const turnFactors=phase.slice();
  const turns=spec.turns.map(value=>value===0?0:value*turnFactors.shift());
  const chart=(s,directions=turns)=>frameAt(s,spec.runs,directions,hereDirection,across);
  // The choices compare distinct boundary conditions. Only the named datum is constrained.
  const fixed=id==="six"?head:id==="four"?tail:footing;
  const from=positions=>sub(fixed,chart(spec.datum,positions).point);
  const flatTurns=spec.turns.map(()=>0);
  const neutral=from(flatTurns);
  const origin=from(turns);
  const half=intervals(spec.length);
  const steps=[...new Set([...half.map(row=>row.from),spec.length])];
  let joint=0;
  const changes=spec.runs.slice(0,-1).map(length=>joint+=length);
  const samples=[...new Set([...steps,...changes,...Array.from({length:spec.length*8+1},(_,i)=>i/8)])].sort((a,b)=>a-b);
  const at=s=>{
    const f=chart(s), rest=chart(s,flatTurns);
    const point=add(origin,f.point), original=add(neutral,rest.point);
    const vertices=pointsAt(f,point);
    const initial=pointsAt(rest,original);
    const restore=value=>{
      const local=sub(value,point);
      return add(original,add(scale(rest.tangent,dot(local,f.tangent)),
        add(scale(rest.across,dot(local,f.across)),scale(rest.normal,dot(local,f.normal)))));
    };
    const reciprocal=tableImage(point,table);
    return {id:id+"/station/"+s,s,point,original,tangent:f.tangent,normal:f.normal,across:f.across,vertices,
      reciprocal,projectedVertices:vertices.map(p=>tableImage(p,table)),difference:sub(point,original),run:f.run,
      deformationResidual:Math.max(...vertices.map((v,i)=>dist(restore(v),initial[i]))),
      projectionResidual:Math.max(dist(tableInverse(reciprocal,table),point),
        ...vertices.map(v=>dist(tableInverse(tableImage(v,table),table),v)))};
  };
  const stations=steps.map(at);
  const course=samples.map(at);
  const pan=clearance(course,[["cb:seat",operating.route.stock["cb:seat"].bounds]]);
  const bending=spec.runs.map((length,index)=>{
    const station=spec.runs.slice(0,index).reduce((sum,x)=>sum+x,0);
    const start=at(station), end=at(station+length);
    const angle=turns[index]*Math.PI/180;
    return {station,endStation:station+length,start:start.point,toward:end.point,
      scanFrom:start.normal,scanToward:end.normal,
      center:angle ? add(start.point,scale(start.normal,length/angle)) : null,
      pivotAxis:angle ? scale(across,-1) : null,radius:angle ? Math.abs(length/angle):null,
      signedDegrees:turns[index],developed:length,endpointGap:dist(start.point,end.point),
      halves:half.filter(row=>row.from>=station&&row.toward<=station+length).map(row=>row.ordinal)};
  }).filter(run=>run.signedDegrees);
  const atHead=stations[0], atTail=stations.at(-1);
  const displaced=stations.filter(sample=>dist(sample.point,sample.original)>eps).map(sample=>sample.s);
  return {id,...spec,profile:profiles,forward:hereDirection,origin,fixed,datumResidual:dist(at(spec.datum).point,fixed),
    developed:spec.runs.reduce((sum,x)=>sum+x,0),head:atHead.point,tail:atTail.point,
    headTail:dist(atHead.point,atTail.point),
    sampledChordSum:course.slice(1).reduce((sum,point,i)=>sum+dist(point.point,course[i].point),0),
    half,turns,stations,course,bending,displaced,pan,
    deformationResidual:Math.max(...course.map(s=>s.deformationResidual)),
    projectionResidual:Math.max(...course.map(s=>s.projectionResidual)),
    paths:{atRest:course.map(s=>s.original),deformed:course.map(s=>s.point),
      projection:course.map(s=>s.reciprocal),sections:stations.map(s=>loop(s.vertices))},
    occupancy:null,authority:"bounded PRETEND developed-station comparator"};
}

export function sevenAt(fraction){
  if (!Number.isFinite(fraction)||fraction<0||fraction>1) throw new RangeError("Use one bounded SEVEN comparison.");
  const {landings,arc}=motor.composition;
  const rest=landings.rest, toward=landings.particular;
  const sourceCenter=mean(rest), targetCenter=mean(toward);
  const center=lerp(sourceCenter,targetCenter,fraction);
  const angle=landings.turn*Math.PI/180*fraction;
  const rotate=([x,y,z])=>[Math.cos(angle)*x+Math.sin(angle)*z,y,-Math.sin(angle)*x+Math.cos(angle)*z];
  const corners=landings.interpolation.map(([start,end])=>lerp(start,end,fraction));
  const rigid=rest.map(point=>add(center,rotate(sub(point,sourceCenter))));
  const chordEdges=corners.map((p,i)=>dist(p,corners[(i+1)%4]));
  const excursion=arc.points.map((p,i)=>lerp(p,arc.trial[i],fraction));
  const held=arc.points.map((p,i)=>dist(p,excursion[i])<eps?arc.stations[i]:null).filter(v=>v!==null);
  return {fraction,corners,rigid,sourceCenter,targetCenter,center,rest,toward,
    signedCornerChange:corners.map((p,i)=>sub(p,rest[i])),chordEdges,rigidEdges:rigid.map((p,i)=>dist(p,rigid[(i+1)%4])),
    chordShortfall:round(4-Math.min(...chordEdges)),excursion,held,
    referenceArc:arc.points,source:"motor-witness.json#/composition/landings",installedMotion:null};
}
