import composition from "./composition.json" with {type:"json"};
import operating from "./operating-witness.json" with {type:"json"};
import {finiteSection} from "./seventeenth-b-perspectives.mjs";
import {add,dist,loop,mean,scale,sub,tableImage,tableInverse} from "./seventeenth-d-material.mjs";

const native=id=>composition.things.find(thing=>thing.id===id);
const degrees=n=>n*180/Math.PI;
const x=[1,0,0], up=[0,1,0];
const xTurn=([u,v,w],theta)=>[u,v*Math.cos(theta)-w*Math.sin(theta),v*Math.sin(theta)+w*Math.cos(theta)];

export function foldedHere(architecture,table,fraction) {
  if (!Number.isFinite(fraction)||fraction<0||fraction>1) throw new RangeError("Use an elected HERE Square fold comparison.");
  const {seam,nativeBar}=architecture.apron;
  const hinge=mean(seam);
  const here=architecture.quarter.squares.here;
  const angle=Math.atan2(here.v[2],here.v[1]);
  const turn=fraction*angle;
  const rotate=(point,theta)=>add(hinge,xTurn(sub(point,hinge),theta));
  const near=[sub(seam[0],scale(up,4)),sub(seam[1],scale(up,4)),seam[1],seam[0]];
  const folded=near.map(point=>rotate(point,turn));
  const full=near.map(point=>rotate(point,angle));
  const recovered=folded.map(point=>rotate(point,-turn));
  const nativeEdge=here.corners.slice(2).toReversed();
  const mismatch=seam.map((end,index)=>sub(nativeEdge[index],end));
  const apertureCenter=mean(full);
  const towardHere=architecture.quarter.arcs.towardHere;
  const arc=towardHere.points;
  const projected=arc.map(point=>tableImage(point,table));
  const presentedArc=towardHere.samples.filter(station=>station.q<=fraction).map(station=>station.curved);
  const tableSurface=architecture.common.table.surface;
  const cross=finiteSection([projected],{origin:tableSurface,normal:up}).flat();
  const mounted=architecture.slices.frames[0].retainedTerminalCOB;
  const upperReference=native("cob-table-through").anchor;
  const lowerWall=architecture.support.staging.stage.from;
  const upperWall=architecture.support.staging.stage.nativeEnd;
  const tableTangent=sub(tableImage(add(arc[0],towardHere.samples[0].tangent),table),projected[0]);
  const standFrom=[mounted[0],tableSurface[1],mounted[2]];
  const lipUpper=mean(nativeEdge);
  return {
    authority:"Seventeenth D particular Human addendum · THE LIP IS THE HERE SQUARE",
    reliable:{id:here.id,corners:here.corners,normal:here.normal,seam,nativeBar:nativeBar[0]},
    folding:{id:here.id,fraction,near,folded,full,angle:degrees(turn),orientationComparisonDegrees:degrees(angle),
      hingeCandidate:seam,axis:x,hingeInstalled:null,down:scale(xTurn(up,turn),-1),
      nativeUpperEdge:nativeEdge,hingeToNativeSigned:mismatch,finiteHingeMiss:dist(hinge,lipUpper),
      nativeCenterMiss:dist(apertureCenter,here.center),freeEdgeSweepRadius:4,
      inverseResidual:Math.max(...recovered.map((point,index)=>dist(point,near[index]))),
      lengths:folded.map((point,i)=>dist(point,folded[(i+1)%4]))},
    arc:{source:towardHere.id,center:towardHere.chart.center,radius:towardHere.chart.radius,arc,
      presentedArc,bore:operating.route.table.boreRadius,projected,projectedSample:presentedArc.map(point=>tableImage(point,table)),
      scanTangent:towardHere.samples[0].tangent,projectedTangent:tableTangent,
      radiusDifferenceFromLipSweep:4-towardHere.chart.radius,
      tableCrossings:cross.map(point=>{
        const radius=Math.hypot(point[0]-tableSurface[0],point[2]-tableSurface[2]);
        return {point,radius,withinFiniteAnnulus:radius>=operating.route.table.boreRadius&&radius<=architecture.common.table.radius};
      }),
      inverseResidual:Math.max(...projected.map((point,index)=>dist(tableInverse(point,table),arc[index])))},
    cob:{imageFrom:projected[0],standing:mounted,relative:sub(mounted,projected[0]),range:dist(mounted,projected[0]),
      standFrom,upperReference,aboveSurface:mounted[1]-tableSurface[1]},
    passage:{apron:architecture.apron.panels,seam,understage:architecture.apron.understage,
      office:"Stage Apron PASSAGING WAY TOWARD the LONGHOUSE Gallery FROM HERE",
      stagingWall:native("longhouse-wall").paths,furnishedBearing:[lowerWall,upperWall],
      signedUPBearing:45,shapeOffices:[
        {id:"cob",office:"Native globular Traversaling office",point:native("cob").anchor,paths:native("cob").paths},
        {id:"bridge",office:"Inherited signed approach toward LONGHOUSE",point:native("bridge").anchor,paths:native("bridge").paths},
        {id:"cob-trace",office:"Square aperture comparison for particular Fashioning",point:native("cob-trace").anchor,paths:native("cob-trace").paths},
        {id:"cob-table-through",office:"Independent UP ONE and THROUGH comparison",point:upperReference,paths:native("cob-table-through").paths},
      ],formTransition:null,mountedPassage:null},
    paths:{lip:loop(folded),reliable:loop(here.corners),near:loop(near),seam,bar:nativeBar[0],
      arc,projected,table:[standFrom,mounted],towardWall:[lowerWall,upperWall]},
  };
}
