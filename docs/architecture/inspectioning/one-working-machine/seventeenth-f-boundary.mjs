import {workshop} from "./seventeenth-e-rail.mjs";
import {add, cross, dist, dot, lerp, scale, sub, tableImage, tableInverse} from "./seventeenth-d-material.mjs";

const names={rest:"AT REST",fashion:"Fashioning",before:"Before RE-STEP","at-step":"At RE-STEP",pair:"First paired interval",scan:"Subsequent scan",standing:"Qualified Standing"};
const source="round-five-appointmenting.txt §§TWELVE; opening-slice-recovery-2026-11-17.txt; D frozen TURN and E reciprocal chart";
const readback = point=>tableImage(point,workshop.world.chart);
const restore = point=>tableInverse(point,workshop.world.chart);
const edgeLengths = corners=>corners.map((point,index)=>dist(point,corners[(index+1)%corners.length]));
const residual = (from,toward)=>Math.max(...from.map((point,index)=>dist(point,toward[index])));

// q is retained as a source address. The chart inverse maps the finite section at that q.
export function sectionAt({s,center,tangent,widthAxis,normal},u,v) {
  if (!Number.isFinite(u)||!Number.isFinite(v)||Math.abs(dot(widthAxis,normal))>1e-9||
      Math.abs(dot(tangent,widthAxis))>1e-9||Math.abs(dot(tangent,normal))>1e-9)
    throw new RangeError("Use a finite signed source station and orthogonal section axes.");
  const point=add(center,add(scale(widthAxis,u),scale(normal,v)));
  const to=readback(point);
  const diff=sub(restore(to),center);
  return {address:s,axes:{P:center,T:tangent,B:widthAxis,R:normal},
    offset:[u,v],from:point,to,returned:[dot(diff,widthAxis),dot(diff,normal)],tangency:dot(diff,tangent)};
}

export function resolutionBoundary(scene) {
  const {state,comparison,material,authority,out,identity,revision}=scene;
  const layer=material.current;
  const index=layer.points.length-1;
  const from=layer.points[0];
  const toward=layer.points[index];
  const sections=[from,toward].map(s=>
    [[-layer.width/2,-layer.thickness/2],[layer.width/2,-layer.thickness/2],
      [layer.width/2,layer.thickness/2],[-layer.width/2,layer.thickness/2]].map(([u,v])=>sectionAt(s,u,v)));
  const current=out.here.seven[0].slice(0,4);
  const rigid=out.here.seven[1].slice(0,4);
  const reciprocal=current.map(readback);
  const fixed=workshop.world.frame;
  const inverse=residual(current,reciprocal.map(restore));
  const fraction=comparison.seven;
  const projectedT=readback(add(from.center,from.tangent));
  const projectedB=readback(add(from.center,from.widthAxis));
  const projectedR=readback(add(from.center,from.normal));
  const handed=dot(cross(sub(projectedT,readback(from.center)),sub(projectedB,readback(from.center))),sub(projectedR,readback(from.center)));
  return {
    source,identity,revision,cage:layer.id,term:authority.term,turn:authority.turn,
    boundary:{pose:state.moment,label:names[state.moment],from:from.s,toward:toward.s,
      office:"Finite source section at the elected Resolutioning station",mountedParameter:null},
    bearing:{elected:state.sheet,source:out.purchase,present:out.present},
    reliable:{six:fixed,tableCamera:workshop.world.camera},
    chart:{native:workshop.world.chart.native,table:workshop.world.chart.table,basis:workshop.world.chart.basis,
      handedness:handed,authority:"source-backed proper A/B comparison"},
    material:{head:layer.head,tail:layer.tail,profile:[layer.width,layer.thickness],sections,developed:layer.developed,
      a:out.here.selected,b:out.reciprocal.selected},
    seven:{fraction,from:current,to:reciprocal,rigid,side:edgeLengths(current),rigidSide:edgeLengths(rigid),
      inverse,chordShortfall:comparison.comparison.chordShortfall,
      office:"Linear corner interpolation commutes with the proper chart. The finite-section Projectioning law has its own source-station and transverse axes.",
      required:"Measured mounted map of the resolving material station and support through the particular SEVEN."},
    recorded:authority.recorded,approval:null,receipt:null,consequentialWrite:false,
  };
}

export function projectionCommutes(before,at,after,t) {
  const projectedFrom=before.map(readback);
  const projectedTo=after.map(readback);
  const received=at.map(readback);
  const expected=projectedFrom.map((point,i)=>lerp(point,projectedTo[i],t));
  return residual(received,expected);
}
