import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import test from "node:test";
import {
  composeSeventeenthPurchase, evaluateSeventeenthPocketing,
} from "../../docs/architecture/inspectioning/one-working-machine/seventeenth-purchase.mjs";

const source = path => readFileSync(new URL("../../"+path, import.meta.url), "utf8");
const near = (a,b,epsilon=1e-9) => assert.ok(Math.abs(a-b)<epsilon,`${a} ≠ ${b}`);
const point = (a,b) => a.forEach((n,i)=>near(n,b[i]));
const native = composeSeventeenthPurchase();

test("the inaugural Approach, seat and square axle retain their native revisions and independent localities", () => {
  assert.equal(native.revision,"c59efae0b1d03854ef98fb531097f2e4571cab32");
  assert.equal(native.origin.appointed,false);
  assert.deepEqual(native.origin.zero,[3,0,-2]);
  assert.deepEqual(native.origin.ground,[3,0,-3]);
  assert.deepEqual(native.origin.one,[3,1,-3]);
  point(native.body.sacral,[3,1.10,-3.175]);
  assert.deepEqual(native.origin.segmentation,["T","H","E"]);
  assert.equal(native.body.axle.id,"axle");
  assert.deepEqual(native.body.axle.paths[0][0],[2.94,0,-3.06]);
  assert.notDeepEqual(native.body.hipMidpoint,native.body.sacral);
  assert.notDeepEqual(native.body.cushion,native.body.sacral);
});

test("symmetric and differentiated scissoring preserves native hips, thigh length and sectional inclination", () => {
  const widened = composeSeventeenthPurchase({scissor:1});
  const oneSide = composeSeventeenthPurchase({scissor:1,bias:1});
  const contracted = composeSeventeenthPurchase({scissor:-.5});
  const length = Math.hypot(.3946246529878875,.3386316335698566);
  point(native.body.knees.left.hip,[3.175,1.18,-3.09]);
  point(native.body.knees.right.hip,[2.825,1.18,-3.09]);
  for(const comparison of [widened,oneSide,contracted]) {
    for (const side of ["left","right"]) {
      assert.deepEqual(comparison.body.knees[side].hip,native.body.knees[side].hip);
      near(comparison.body.knees[side].upperLegLength,length);
      near(comparison.body.knees[side].descentDegrees, -49.36675374044554);
      near(comparison.body.knees[side].knee[1],native.body.knees[side].knee[1]);
    }
    assert.deepEqual(comparison.body.sacral,native.body.sacral);
    near(comparison.wedging.transform.inverseResidual,0);
    assert.equal(comparison.wedging.consequence,null);
  }
  near(widened.body.knees.left.knee[0],3.35);
  near(widened.body.knees.right.knee[0],2.65);
  near(widened.body.kneeSeparation,.70);
  near(oneSide.wedging.lateralOpening,.525);
  const nativeDepth=.3386316335698566;
  near(oneSide.body.kneeSeparation,Math.hypot(.525,nativeDepth-Math.sqrt(nativeDepth**2-.175**2)));
  assert.deepEqual(oneSide.body.knees.right.knee,native.body.knees.right.knee);
  assert.ok(contracted.wedging.lateralOpening<native.wedging.lateralOpening);
  assert.throws(()=>composeSeventeenthPurchase({scissor:1.01}),/bounded scissoring/);
  assert.throws(()=>composeSeventeenthPurchase({bias:Infinity}),/bounded scissoring/);
});

test("FOUR preserves Feelinging and XT TO XT while the operative foot may change without a second pedal", () => {
  const mirrored = composeSeventeenthPurchase({operativeFoot:"right",scissor:.8});
  assert.equal(mirrored.wedging.tuple.position,4);
  assert.equal(mirrored.wedging.tuple.consequentialPosition,5);
  assert.deepEqual(mirrored.wedging.tuple.xtToXt,[[3,0,-2],[3,0,-3]]);
  assert.equal(mirrored.wedging.tuple.qualified,false);
  assert.equal(native.feet.restingFoot,"right");
  assert.equal(mirrored.feet.restingFoot,"left");
  assert.equal(mirrored.feet.rest.id,native.feet.rest.id);
  assert.equal(mirrored.feet.rest.whatFor,"hospitality toward the seated Constitutioning Human");
  assert.equal(mirrored.feet.pedalId,native.feet.pedalId);
  assert.equal(mirrored.feet.countOfExecutionPedals,1);
  assert.deepEqual(mirrored.feet.cycle,["READY","DOWN","STEP THROUGH","ANKLE FOLDS","AROUND / UP","ANKLE RETURNS","READY"]);
  for(const name of mirrored.feet.assembly) assert.ok(source(mirrored.feet.source).includes(name));
  near(mirrored.feet.floor.incidence.point[0],2.825);
  assert.equal(mirrored.feet.floor.contact,true);
  assert.equal(mirrored.feet.pan.contact,true);
  assert.equal(mirrored.feet.pan.receiver,"cb:seat");
  assert.equal(mirrored.feet.nativeRibbonRefusal.margin,-.15);
  assert.equal(mirrored.feet.receipt,null);
});

test("the inherited knee section straddles the radial THREE line; fixed Table and signed staging remain differentiated", () => {
  const t = native.table;
  assert.deepEqual(t.center,[6,3,-2]);
  assert.deepEqual(t.surface,[6,3.02,-2]);
  assert.deepEqual(t.camera.origin,[6,6,-2]);
  assert.deepEqual(t.basis,[[1,0,0],[0,0,-1],[0,1,0]]);
  assert.equal(t.radius,1.5);
  near(t.outer.interval,1.5);
  near(t.outer.curvature,1/3);
  for(const [side,result] of [["left",2.92321388578939],["midpoint",3.092661381734493],["right",3.2626951163220723]]) {
    near(t.nativeKnees[side].radius,result);
    near(t.nativeKnees[side].residual,result-3);
  }
  assert.equal(t.outer.incidences.length,1);
  const crossing=t.outer.incidences[0];
  near(crossing.source[0],6-Math.sqrt(9-.7513683664301434**2));
  near(crossing.source[1],native.body.kneeHeight);
  near(crossing.point[1],3.02);
  near(crossing.residual,0);
  point(t.stagedSection[0],[5.825,3.7853753470121125,-1.7513683664301434]);
});

test("four precisely recovered finite clamps retain their identities and expose a nontrivial Table placement conflict", () => {
  const {reliable}=native;
  assert.deepEqual(reliable.points.map(p=>p.id),
    ["cb:quadranglement-1","cb:quadranglement-2","cb:quadranglement-3","cb:quadranglement-4"]);
  assert.deepEqual(reliable.points.map(p=>p.source),[[2.35,0,-2.65],[3.65,0,-2.65],[3.65,0,-1.35],[2.35,0,-1.35]]);
  assert.ok(source(reliable.source).includes("{-0.65, -0.65}, {0.65, -0.65}, {0.65, 0.65}, {-0.65, 0.65}"));
  assert.ok(source(reliable.source).includes("[-0.065, -0.18, -0.065]"));
  reliable.points.forEach(p=> {
    p.stock.high.forEach((n,i)=>near(n-p.stock.low[i],[.13,.2,.13][i]));
    near(p.inverseResidual,0);
  });
  assert.deepEqual(reliable.transfer,[3,3,1]);
  assert.deepEqual(reliable.centroid,[6,3,-1]);
  assert.deepEqual(reliable.alternative.difference,[0,0,1]);
  assert.deepEqual(reliable.points.map(p=>Math.sign(p.rimResidual)),[-1,-1,1,1]);
  assert.deepEqual(reliable.points.map(p=>p.tableStock.intersectsAnnulus),[true,true,false,false]);
  near(reliable.points[0].tableStock.radialMin,Math.hypot(.585,.285));
  near(reliable.points[0].tableStock.verticalOverlap,.04);
  assert.ok(reliable.points[2].tableStock.radialMin>1.5);
  assert.equal(reliable.tableMount,false);
  assert.deepEqual(composeSeventeenthPurchase({scissor:.75,bias:-1}).reliable,reliable);
  assert.throws(()=>{reliable.points[0].source[0]=0},TypeError);
});

test("CENTERED Regarding arranges Footing and light while all apparent modes preserve fixed actors", () => {
  const leanXt=composeSeventeenthPurchase({mode:"xt"});
  const leanYt=composeSeventeenthPurchase({mode:"yt"});
  const alternate=composeSeventeenthPurchase({footing:"Little ROUNDING Footing /36",mode:"xt",operativeFoot:"right"});
  const double=composeSeventeenthPurchase({footing:["Little ROUNDING Footing /12","Little ROUNDING Footing /48"]});
  assert.equal(native.lanterning.apparentValue,0);
  assert.ok(leanXt.lanterning.apparentValue>0);
  assert.ok(leanYt.lanterning.apparentValue>leanXt.lanterning.apparentValue);
  assert.notEqual(alternate.lanterning.apparentValue,leanXt.lanterning.apparentValue);
  assert.deepEqual(leanYt.optics.centered.center,[3,2.4,-1]);
  assert.notDeepEqual(leanXt.optics.regarding.from,leanXt.optics.light.from);
  for(const comparison of [leanXt,leanYt,alternate,double]) {
    assert.equal(comparison.lanterning.physicalRoll,0);
    assert.deepEqual(comparison.lanterning.cob,native.lanterning.cob);
    assert.deepEqual(comparison.lanterning.traversaler,native.lanterning.traversaler);
    assert.equal(comparison.lanterning.inventoryCount,4);
  }
  assert.equal(native.lanterning.appointmentCount,1);
  assert.equal(double.lanterning.appointmentCount,2);
  assert.equal(native.lanterning.lightsPerFooting,2);
  assert.throws(()=>composeSeventeenthPurchase({footing:"screen"}),/native Lanterning Footing/);
  assert.throws(()=>composeSeventeenthPurchase({footing:["Little ROUNDING Footing /12","Little ROUNDING Footing /12"]}),/distinct/);
});

test("HERE acts through its original four-extent support toward the exact complementary TWO Cross", () => {
  assert.deepEqual(native.here.center,[3,0,-3]);
  assert.equal(native.here.side,4);
  assert.ok(native.here.corners.every(([x,y,z])=>y<native.body.kneeHeight));
  assert.equal(native.hereHere.id,"eighth:TWO-projectioning-cross");
  assert.equal(native.hereHere.width,2);
  assert.deepEqual(native.hereHere.center,[3,2.4,-1]);
  assert.deepEqual(native.hereHere.displacement,[0,2.4,2]);
  assert.notDeepEqual(native.hereHere.center,native.feet.floor.incidence.point);
  assert.notDeepEqual(native.hereHere.center,native.crossing.center);
  assert.notDeepEqual(native.hereHere.id,native.crossing.id);
  near(native.hereHere.inverseResidual,0);
  assert.equal(native.hereHere.occupied,false);
});

test("finite POINTING rejects the center-only, undersized, stale and substituted cases", () => {
  const admitted=evaluateSeventeenthPocketing({u:.47,v:-.47});
  assert.equal(admitted.ok,true);
  near(admitted.margin,0);
  point(admitted.sourcePoint,[3.47,1.93,-1]);
  assert.equal(admitted.sourceFootprint.length,4);
  assert.equal(admitted.receivingFootprint.length,4);
  assert.equal(admitted.receivingId,"constitutional:HERE");
  assert.equal(admitted.physicalCarrierQualified,false);
  assert.equal(admitted.acquired,false);
  assert.equal(admitted.receipt,null);
  for(const contrary of [
    {u:.471,v:0},{u:0,v:.49},{u:0,v:0,half:[0,0]},
    {u:0,v:0,sourceRevision:"stale"}, {u:0,v:0,sourceId:"constitutional:HERE"}, {u:NaN,v:0},
  ]) assert.equal(evaluateSeventeenthPocketing(contrary).ok,false);
  const selected=composeSeventeenthPurchase({pocket:{u:.2,v:-.3}});
  assert.deepEqual(selected.hereHere.center,native.hereHere.center);
  assert.deepEqual(selected.origin.ground,native.origin.ground);
  assert.deepEqual(selected.reliable,native.reliable);
  assert.equal(selected.standing.consequentialAuthority,false);
  assert.equal(selected.paths.find(p=>p.id==="pocketing").paths.length,3);
});
