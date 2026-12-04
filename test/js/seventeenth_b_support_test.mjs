import test from "node:test";
import assert from "node:assert/strict";
import {readFile} from "node:fs/promises";
import nativeWorld from "../../docs/architecture/inspectioning/machine-atlas/source-world.json" with {type:"json"};
import originalSurvey from "../../docs/architecture/inspectioning/mixing-chamber-witness.json" with {type:"json"};
import joints from "../../docs/architecture/inspectioning/machine-atlas/third/joints-witness.json" with {type:"json"};
import {composeSeventeenthBAtRest} from "../../docs/architecture/inspectioning/one-working-machine/seventeenth-b-at-rest.mjs";
import {
  composeSeventeenthBSupport,measureSeventeenthBReturnBearing,retainedSailCloth,SUPPORT_PREDECESSOR,
} from "../../docs/architecture/inspectioning/one-working-machine/seventeenth-b-support.mjs";

const abs=(found,expected,tolerance=1e-9)=>assert.ok(Math.abs(found-expected)<tolerance,
  String(found)+" differs from "+String(expected));
const point=(found,expected)=>{assert.equal(found.length,expected.length);found.forEach((n,i)=>abs(n,expected[i]));};
const model=composeSeventeenthBSupport();

test("17B-14 · archive proves all ordered finite Cloth faces and the newly reconsidered Sounding Cup purchase",async()=>{
  const archived=await readFile(new URL("../../docs/architecture/inspectioning/convergence/viewer.html",import.meta.url),"utf8");
  const [,raw]=archived.match(/<script id="source" type="application\/json">([^<]+)<\/script>/);
  const source=JSON.parse(raw);
  assert.equal(source.digest,"10149fc7730477355d5f4204ba32797697531db10880b5346abd5d24688d63b6");
  const cloth=model.things.cloth;
  assert.equal(cloth.curvedFaces.length,32);
  for(const [index,face] of cloth.curvedFaces.entries()) {
    for(const [vertex,found] of face.entries()) point(found,source.layers.sail.faces[index][vertex]);
  }
  assert.deepEqual(cloth.archivedPurchases.map(p=>p.motorBoundaryIndex),[0,3,1,2]);
  for(const [index,found] of cloth.archivedPurchases.entries()) {
    const [id,corner]=source.layers.sail.marks[index];
    assert.equal(found.id,id);
    point(found.point,corner);
    point(found.point,cloth.purchases[found.motorBoundaryIndex]);
  }
  point(cloth.chordCenter,[3,1.92,-3.49]);
  point(cloth.rearLowerMidpoint,[3,1.81,-3.69]);
  point(model.things.soundingCup.point,[3,1.81,-3.69]);
  abs(cloth.cupResidual,0);
  abs(cloth.width,.96);
  abs(cloth.height,.22);
  abs(cloth.rearDepth,.20);
  abs(cloth.originalConnector.length,.10816653826391959);
  abs(cloth.sourceAxis.signedIncidence,-.358597625,1e-8);
  assert.equal(cloth.supportedMount,null);
  const reversed=[...cloth.purchases].reverse();
  assert.equal(retainedSailCloth(reversed).ok,false);
  assert.equal(retainedSailCloth(cloth.purchases,cloth.chordCenter).ok,false);
});

test("17B-14 · Seat, Traversaling Cup, Sounding Cup, Cushion, Pan and axle keep separate native supports",()=>{
  const {seat,traversalingCup,soundingCup,collar,cushion,pan,axle,mixing}=model.things;
  point(seat.datum,[3,1,-3]);
  point(traversalingCup.point,[3,1.1,-3.175]);
  assert.notDeepEqual(traversalingCup.point,soundingCup.point);
  assert.notDeepEqual(collar.point,soundingCup.point);
  assert.deepEqual(cushion.bounds,joints.axle.cushion);
  assert.deepEqual(pan.bounds,nativeWorld.stock["cb:seat"].bounds);
  assert.deepEqual(axle.bounds,nativeWorld.stock["cb:square-axle"].bounds);
  assert.equal(cushion.planContact,true);
  abs(cushion.signedLowerFace,0);
  abs(pan.cushionRegistrationGap,0);
  abs(axle.panUndersideGap,.10);
  abs(axle.nativeRearFaceGap,.06);
  assert.notEqual(mixing.incoming.id,mixing.outgoing.id);
  assert.equal(mixing.capacity,null);
  assert.equal(mixing.seal,null);
});

test("17B-14 and 19 · UP-ONE correspondence leaves separate Stage and survey footprints and keeps physical capacity YELLOW",()=>{
  const {comparison,seat,stage,transfer,unitVolume,correspondence}=model.staging;
  abs(seat.extent,1);
  abs(stage.extent,1);
  abs(unitVolume.volume,1);
  abs(transfer.receiverExtent,.90);
  abs(transfer.wallResidual,.10);
  assert.ok(transfer.inverseResidual<1e-12);
  assert.equal(transfer.qualified,false);
  assert.equal(comparison.upperMaterialLiesOverSurvey,true);
  assert.equal(comparison.stageLiesOverSurvey,false);
  abs(comparison.upOverYGap,1.25);
  abs(comparison.footprintIntersectionArea,0);
  abs(comparison.unitSurveyPlanIntersectionArea,.64);
  assert.deepEqual(model.things.mixing.bounds,originalSurvey.basin.envelope);
  abs(model.things.mixing.gross,.46720);
  abs(model.things.mixing.selectedFree,.35512);
  assert.deepEqual(model.things.mixing.nativeContacts,[]);
  assert.ok(correspondence.pan.every(Number.isFinite));
  assert.equal(model.staging.materialReceipt,null);
});

test("17B-15 and 19 · footprint-scale PINNING distance remains distinct from the plane comparison",()=>{
  const {wall}=model;
  assert.equal(wall.id,"tuple:re-step-wall");
  assert.equal(wall.bearing,"XT TOWARD YT TOWARD YT TOWARD YT");
  abs(wall.valve.signedReferenceOffset,.0022692335295946275);
  abs(wall.valveToPin.distance,.6418642775868308);
  abs(wall.pedalToPin.distance,.6767362566705689);
  assert.equal(wall.valveToPin.withinLine,true);
  assert.equal(wall.valve.planeIncidence.finite,true);
  point(wall.pedalToPin.point,[3.175,1.1692086330935252,-3.059208633093525]);
  abs(wall.commonHere.signedPinOffset,1.75);
  abs(wall.commonHere.dot,-.8583622481510413);
  assert.deepEqual(wall.legs.slice(1).map(leg=>leg.geometry),[null,null]);
  assert.equal(wall.valve.closingFace,null);
  assert.equal(wall.valve.throat,null);
  assert.equal(wall.mount,null);
});

test("17B-15 · antiparallel Needle and Camera axes and proper Table chart preserve both native residuals",()=>{
  const {needle}=model;
  point(needle.nativeResidual,[.7,.3125,-.3125]);
  point(needle.hereHereIncidence.issuanceMiss,[.7,.625,0]);
  assert.deepEqual(needle.perpendicular.eighths,[.125,.125]);
  assert.equal(needle.perpendicular.rotationDegrees,-90);
  point(needle.table,[6,3,-2]);
  point(needle.surface,[6,3.02,-2]);
  point(needle.camera,[6,6,-2]);
  abs(needle.physicalAxis.dot,-1);
  abs(needle.physicalAxis.perpendicularOffset,3.748332962798263);
  abs(needle.properChartComparison.determinant,1);
  abs(needle.properChartComparison.tableRadial,.9384162189561731);
  point(needle.properChartComparison.point,[5.3,3.02,-1.375]);
  assert.ok(needle.properChartComparison.inverseResidual<1e-12);
  assert.equal(needle.properChartComparison.physicalProjection,null);
});

test("17B-14 and 15 · native Pan and onward material retain the stock and both physical refusals",()=>{
  const {onward,things}=model;
  point(onward.gallery.displacement,[-.16,.94,0]);
  point(onward.upOneResidual,[-.16,-.06,0]);
  abs(onward.floorClearance,.4599610946743221);
  assert.deepEqual(onward.floorContacts,[]);
  assert.deepEqual(onward.bends.map(bend=>bend.id),["ONWARD","UPSTANDING"]);
  assert.equal(onward.gallery.theatre.doors.length,8);
  assert.equal(onward.gallery.occupied,false);
  assert.equal(onward.thresholdFit,null);
  assert.equal(things.pan.nativeRefusal.station,24);
  abs(things.pan.nativeRefusal.margin,-.15);
  point(things.pan.nativeRefusal.hit,[3.18,1.04,-3.02]);
  assert.deepEqual(things.collar.earlierDownstream.firstAxis,[-4.039585,-3.414511]);
});

test("17B-18 and 19 · singular prospective deformation leaves the native support and custody in place",()=>{
  const deformed=composeSeventeenthBSupport(composeSeventeenthBAtRest({deformation:{scissor:.6}}));
  for(const id of ["seat","soundingCup","collar","cushion","cloth","pan","axle","mixing"])
    assert.deepEqual(deformed.things[id],model.things[id]);
  assert.deepEqual(deformed.needle,model.needle);
  const ids=model.stations.map(station=>station.id);
  assert.ok(model.joints.every(joint=>joint.standing==="YELLOW"&&ids.includes(joint.subject)&&joint.required));
  assert.ok(model.discoveries.every(discovery=>ids.includes(discovery.subject)&&discovery.source.revision===SUPPORT_PREDECESSOR));
  assert.equal(model.authority.receipt,null);
  assert.equal(model.authority.acquisition,null);
});

test("17B-14 · Plate E carries accessible signed source geometry and measured limits",async()=>{
  const plate=await readFile(new URL("../../docs/architecture/inspectioning/one-working-machine/seventeenth-b-plate-e.svg",import.meta.url),"utf8");
  assert.match(plate,/role="img" aria-labelledby="title desc"/);
  assert.match(plate,/archived curved Sail Cloth has 32 faces/);
  assert.match(plate,/View A · lower rail and reciprocal Bearing/);
  assert.match(plate,/View B · same signed references/);
  assert.match(plate,/2.408671833 extents/);
  assert.match(plate,/YELLOW/);
  assert.match(plate,new RegExp(SUPPORT_PREDECESSOR));
  assert.doesNotMatch(plate,/undefined|NaN|Infinity/);
});

test("17B Needle and Cloth · the numbered mounting rail leaves roll free but the counterpart fixes its UP sign",()=>{
  const {rail,axisOffers,reversal,centers}=model.returnBearing;
  assert.deepEqual(rail.acquisitions,["Cloth /1","Cloth /3"]);
  assert.deepEqual(rail.upperAcquisitions,["Cloth /2","Cloth /4"]);
  point(rail.from,[2.52,1.81,-3.49]);
  point(rail.midpoint,[3,1.81,-3.49]);
  point(rail.toward,[3.48,1.81,-3.49]);
  point(rail.direction,[1,0,0]);
  abs(rail.length,.96);
  assert.equal(axisOffers.lineOnly.rollFixed,false);
  assert.deepEqual(axisOffers.lineOnly.rollAlternatives,[[0,0,1],[0,0,-1]]);
  point(centers.rear,[3,1.81,-3.69]);
  point(axisOffers.centerAndLine.upperMidpoint,[3,2.03,-3.49]);
  abs(axisOffers.centerAndLine.distance,.20);
  assert.equal(axisOffers.centerAndLine.rollFixed,true);
  assert.equal(axisOffers.centerAndLine.upperCheck,1);
  assert.deepEqual(axisOffers.centerAndLine.candidateNeedle,[0,1,0]);
  assert.equal(reversal.switchedRailUpperCheck,-1);
  assert.equal(reversal.reflectedDeterminant,-1);
  const frame=composeSeventeenthBAtRest();
  const cloth=model.things.cloth;
  assert.throws(()=>measureSeventeenthBReturnBearing(frame,{...cloth,archivedPurchases:[...cloth.archivedPurchases].reverse()},model.needle),
    /acquisition order/);
  assert.throws(()=>measureSeventeenthBReturnBearing(frame,{...cloth,registeredCup:centers.lowerRailMidpoint},model.needle),
    /lower rear center/);
  assert.throws(()=>measureSeventeenthBReturnBearing(frame,cloth,{...model.needle,issuance:centers.rear}),
    /separate optical issuance/);
});

test("17B Needle and Cloth · center-bearing recovers direction and retains both old and new native physical misses",()=>{
  const {needle,axisOffers,centers}=model.returnBearing;
  point(needle.nativeAxis,[0,1,0]);
  abs(axisOffers.centerAndLine.angleToNative,0);
  abs(axisOffers.signedReference.inverseResidual,0);
  assert.equal(axisOffers.signedReference.determinant,1);
  assert.equal(axisOffers.signedReference.reciprocalDeterminant,1);
  assert.deepEqual(needle.nativeShaft,[[2.3,1.2,-1.4],[2.3,1.55,-1.4]]);
  point(needle.incidences.rearCenter.finite,[2.3,1.55,-1.4]);
  abs(needle.incidences.rearCenter.distance,2.3945980873624704);
  abs(needle.incidences.rearCenter.finiteDistance,2.4086718331894033);
  assert.equal(needle.incidences.rearCenter.incident,false);
  abs(needle.incidences.rail.angle,90);
  abs(needle.incidences.rail.skewDistance,2.09);
  abs(needle.incidences.rail.finiteDistance,2.117569361319718);
  assert.ok(needle.incidences.rail.railParameter<0 && needle.incidences.rail.needleParameter>1);
  point(needle.oldResidual,[.7,.3125,-.3125]);
  point(needle.twoPlaneMiss,[.7,.625,0]);
  point(centers.issuing,[3,2.4,-1]);
  point(centers.issuingFromRear,[0,.59,2.69]);
  abs(centers.issuingDistance,2.753942628);
  point(centers.table,[6,3,-2]);
  point(centers.camera,[6,6,-2]);
  abs(needle.opticalCounterpart.angleToNative,21.014096323205454);
  abs(needle.opticalCounterpart.centeredVerticalAxisMiss,.806225774829855);
  point(needle.opticalCounterpart.nativePlane.point,[3,3.441269841269841,-1.4]);
});

test("17B Needle and Cloth · the exact Collar glyph returns independently through both signed charts",()=>{
  const record=model.returnBearing;
  const {glyph,retainedPose,comparison}=record.collar;
  point(glyph.localA,[-.5345224838248479,.8017837257372732,-.2672612419124259]);
  point(glyph.localB,[.5345224838248479,.8017837257372732,.2672612419124259]);
  point(glyph.fromA,glyph.direction);
  point(glyph.fromB,glyph.direction);
  glyph.path.forEach((p,i)=>{point(glyph.pointsFromA[i],p);point(glyph.pointsFromB[i],p);});
  assert.ok(glyph.directionInverseResidual<1e-12 && glyph.pointInverseResidual<1e-12);
  abs(glyph.signedAxialPitch,-18.43494882292211);
  abs(glyph.angleToNeedle,36.69922520048988);
  abs(comparison.projectedSignedPitch,-21.014096323205454);
  abs(comparison.historicalSignedPurchase,35);
  assert.equal(retainedPose.explicitPurchaseAngle,null);
  assert.equal(record.receipt,null);
  assert.deepEqual(record.originatingPITTONING,model.things.traversalingCup.point);
  const qualified={
    term:"source-term/7",material:"material/7",source:"authored-string/7",turn:"particular-turn/2",revision:3,rezippered:true,
    road:{predecessor:"source-term/6"},grounding:{appointment:{id:"appointed-origin/2"}},
  };
  const exactPose={...qualified,signedPurchase:{transfer:{particularPurchase:-12}}};
  const retained=composeSeventeenthBSupport(undefined,{retainedStanding:{...qualified,collar:{retained:exactPose}}}).returnBearing;
  assert.equal(retained.lineage.turn,"particular-turn/2");
  assert.equal(retained.lineage.predecessor,"source-term/6");
  assert.equal(retained.lineage.originatingPITTONING,"appointed-origin/2");
  assert.equal(retained.collar.retainedPose.explicitPurchaseAngle,-12);
  const otherTurn=composeSeventeenthBSupport(undefined,{retainedStanding:{...qualified,collar:{
    retained:{...exactPose,turn:"elsewhere"},
  }}}).returnBearing;
  assert.equal(otherTurn.collar.retainedPose.explicitPurchaseAngle,null);
  assert.equal(composeSeventeenthBSupport(undefined,{retainedStanding:{...qualified,rezippered:false}}).returnBearing.lineage,null);
});
