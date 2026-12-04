import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import test from "node:test";
import approach from "../../docs/architecture/inspectioning/one-working-machine/sixteenth-approach.json" with {type:"json"};
import {
  compareSeventeenthBPlanes, composeSeventeenthBAtRest,
} from "../../docs/architecture/inspectioning/one-working-machine/seventeenth-b-at-rest.mjs";

const atRest = composeSeventeenthBAtRest();
const near = (given,expected) => assert.ok(Math.abs(given-expected)<1e-9,`${given} differs from ${expected}`);
const point = (given,expected) => given.forEach((n,i)=>near(n,expected[i]));
const plane = id => atRest.planes.find(item=>item.id===id);
const paired = (first,second) => atRest.comparisons.planePairs.find(item=>item.first===first&&item.second===second);

test("Groundward preparation retains direct native origins and recognizes only the inherited issued record", () => {
  assert.equal(atRest.revision,"d97abd638e9f83c5d45fe5e491b0fd50e2e7fcba");
  assert.equal(atRest.groundward.appointed,false);
  assert.equal(atRest.groundward.appointment,null);
  const source={id:"pittoning:example", revision:5, scope:"private teaching fixture",folder:{id:"folder:example"},
    file:{id:"file:example"}, bearing:"XT TOWARD YT",approach};
  const received=composeSeventeenthBAtRest({appointment:source});
  assert.equal(received.groundward.appointed,true);
  assert.equal(received.groundward.appointment.file.id,"file:example");
  assert.throws(()=>composeSeventeenthBAtRest({appointment:{...source,file:null}}),/conjoint PITTONING/);
  assert.throws(()=>composeSeventeenthBAtRest({appointment:{...source,approach:{...approach,ground:approach.zero}}}),
    /conjoint PITTONING/);
  assert.deepEqual(received.groundward.zero,[3,0,-2]);
  assert.deepEqual(received.groundward.purchase,[3,0,-3]);
  assert.deepEqual(received.groundward.one,[3,1,-3]);
  point(received.groundward.sacral,[3,1.10,-3.175]);
  point(atRest.anchors.cushioning,[3,1.10,-3.09]);
  point(atRest.hip.origin,[3,1.18,-3.09]);
  near(received.groundward.fromBearing.extent,Math.SQRT2);
  near(received.groundward.seatedRise.extent,1);
  assert.equal(received.groundward.axle.id,"axle");
  assert.equal(received.standing.consequentialAuthority,false);
});

test("the Cushioning-centered unit volume stays finite in HERE and preserves real landmark exclusions", () => {
  const {volume}=atRest;
  assert.equal(volume.volume,1);
  assert.equal(volume.extent,1);
  near(volume.measuredVolume,1);
  point(volume.box.low,[2.5,1.1,-3.59]);
  point(volume.box.high,[3.5,2.1,-2.59]);
  assert.equal(volume.box.vertices.length,8);
  assert.equal(volume.box.edges.length,12);
  for(const [a,b] of volume.box.edges) near(Math.hypot(...a.map((n,i)=>n-b[i])),1);
  point(volume.supportOverhang,[.15,.15,.24,.06]);
  assert.equal(volume.rooming.withinEight,true);
  near(volume.rooming.clearanceToSplit,.09);
  assert.equal(volume.landmarkTests.Lhip.inside,true);
  assert.equal(volume.landmarkTests.Lknee.inside,false);
  assert.equal(volume.landmarkTests.Lfingers.inside,false);
  near(volume.landmarkTests.Lknee.clearance,.7853753470121125-1.1);
  near(volume.alternatives.historicCushionTop.sacralClearance,-.18);
  const prior = volume.antecedents.tableCOB;
  const historic = JSON.parse(readFileSync(new URL("../../"+prior.source,import.meta.url))).parts.find(item=>item.id===prior.id);
  assert.deepEqual(prior.low,historic.standing_locality.bounds.map(span=>span[0]));
  assert.deepEqual(prior.high,historic.standing_locality.bounds.map(span=>span[1]));
  assert.deepEqual(prior.support,historic.evidence.bottom);
  assert.notDeepEqual(prior.low,volume.box.low);
  assert.equal(volume.placementQualified,false);
});

test("ONE material maintains its length and inverse while the actual LONGHOUSE Wall refuses the last .10", () => {
  const {seat,stage,table,transfer}=atRest.material;
  point(seat.from,[3,1.10,-3.09]);
  point(seat.toward,[3,2.10,-3.09]);
  point(stage.from,[3,3.3,-1]);
  const angle=Math.SQRT1_2;
  point(stage.toward,[3,3.3+angle,-1+angle]);
  point(stage.nativeEnd,[3,3.3+.9*angle,-1+.9*angle]);
  near(transfer.wallResidual,.1);
  near(transfer.receiverExtent,.9);
  near(transfer.rotationDegrees,45);
  near(transfer.inverseResidual,0);
  near(seat.extent,stage.extent);
  assert.equal(transfer.qualified,false);
  point(table.related[0],[6,4.10,-2.09]);
  point(table.related[1],[6,5.10,-2.09]);
  near(table.projectedSupportGap,1.08);
  assert.equal(stage.detachedApron.chart,"Detached Coming Aboard chart");
});

test("the HIP turning proxy retains .35 anatomical spacing and a separately measured miss to the fixed axis", () => {
  const {hip,table,reliable} = atRest;
  near(hip.radius,1.5);
  near(hip.nativeSpacing,.35);
  near(hip.worldAxisSeparation,Math.hypot(3,1.09));
  point(hip.centerUnderTranslation,[6,4.18,-2.09]);
  near(hip.axisResidual,.09);
  assert.equal(hip.mounted,false);
  point(table.camera.origin,[6,6,-2]);
  point(table.camera.toward,[6,3.02,-2]);
  point(table.cameraOffset,[0,3,0]);
  near(table.cameraDistance,3);
  point(reliable.withGroundwardAnchor,reliable.centroid);
  point(reliable.centroidOffset,[0,0,1]);
  point(reliable.worldZeroToGround,[0,0,-1]);
  point(reliable.worldZeroFromGround,[0,0,1]);
  near(reliable.points[2].tableStock.radialMin,Math.hypot(.585,1.585));
  assert.deepEqual(reliable.points.map(p=>p.tableStock.intersectsAnnulus),[true,true,false,false]);
});

test("measured plane comparisons distinguish finite crossing, contained limits, and extended-only intersections", () => {
  const ground=paired("eight-floor","here-square");
  assert.equal(ground.relation,"coincident-plane");
  assert.equal(ground.finite.secondContained,true);
  assert.equal(ground.finite.firstContained,false);
  const level=paired("here-square","table");
  assert.equal(level.relation,"parallel");
  near(level.signedOffset,3.02);
  const right=paired("table","monitor");
  assert.equal(right.relation,"perpendicular");
  assert.equal(right.finite.common.length,0);
  near(right.finite.gap,6-Math.sqrt(1.5**2-1)-4.2);
  point(right.intersection.origin,[0,3.02,-1]);
  const nativeFace=paired("table","monitor-native-here-face");
  point(nativeFace.intersection.origin,[0,3.02,-1.01]);
  near(nativeFace.finite.gap,6-Math.sqrt(1.5**2-.99**2)-4.2);
  near(paired("monitor","monitor-native-here-face").signedOffset,-.01);
  near(paired("monitor-native-here-face","monitor-native-across-face").signedOffset,.02);
  const edge=paired("monitor","longhouse-wall");
  assert.equal(edge.relation,"oblique");
  near(edge.angleDegrees,45);
  near(edge.finite.sharedLength,.9);
  assert.equal(edge.finite.common.length,1);
  const detached=paired("glass-across-face","longhouse-wall");
  near(detached.finite.signedSecondToFirst[0],.025);
  assert.equal(detached.finite.common.length,0);
  near(paired("glass-here-face","glass-across-face").signedOffset,.009);
  assert.equal(paired("monitor","here-here").relation,"coincident-plane");
  assert.throws(()=>compareSeventeenthBPlanes(plane("table"),{...plane("monitor"),normal:[0,0,2]}),/orthonormal/);
  const reversed=compareSeventeenthBPlanes(plane("monitor"),plane("table"));
  near(reversed.finite.gap,right.finite.gap);
  assert.notDeepEqual(reversed.intersection.direction,right.intersection.direction);
});

test("the native locals, Neck to Mouth issuing orientation, Eye, light, Pointing and camera stay distinguished", () => {
  const {optics}=atRest;
  const lookup=id=>optics.sourceComparisons.find(item=>item.id===id);
  near(lookup("sacral-pittoning").signedMonitorDepth,2.175);
  near(lookup("hip-reference").signedMonitorDepth,2.09);
  near(lookup("human-eye").extent,Math.hypot(2,.77));
  near(lookup("heart-region-proxy").signedMonitorDepth,1.96);
  near(lookup("pointing-reach").extent,Math.hypot(1.5,.77));
  assert.equal(optics.heart.anatomicallyQualified,false);
  near(optics.pointingReach.extent,.5);
  assert.notDeepEqual(optics.lightRay.from,optics.centeredRegard.from);
  assert.notDeepEqual(optics.issue.local.from,optics.pointingReach.from);
  assert.notDeepEqual(optics.issue.continuedPoint,optics.issue.toMonitor.toward);
  const projectedY=1.568+1.957*(.068/.098);
  near(optics.issue.continuedPoint[1],projectedY);
  near(optics.issue.centerResidual,Math.abs(projectedY-2.4));
  assert.notDeepEqual(optics.glass.point,optics.monitor.point);
  assert.equal(optics.issue.mountedPath,false);
});

test("one particular WEDGING changes only the addressed comparison while both views share the same world", () => {
  const comparison=composeSeventeenthBAtRest({deformation:{scissor:.8,bias:.35,operativeFoot:"right"}});
  assert.deepEqual(comparison.origin,atRest.origin);
  assert.deepEqual(comparison.volume,atRest.volume);
  assert.deepEqual(comparison.material,atRest.material);
  assert.deepEqual(comparison.planes,atRest.planes);
  assert.deepEqual(comparison.optics,atRest.optics);
  assert.deepEqual(comparison.table.camera,atRest.table.camera);
  assert.deepEqual(comparison.reliable.points,atRest.reliable.points);
  assert.notDeepEqual(comparison.comparisons.particular.native,comparison.comparisons.particular.transformed);
  assert.equal(comparison.comparisons.particular.authority,false);
  assert.equal(comparison.standing.receipt,null);
  assert.deepEqual(comparison.comparisons.viewing.viewA,{u:[1,0,0],v:[0,1,0],normal:[0,0,1]});
  for(const axis of ["u","normal"]) point(comparison.comparisons.viewing.viewB[axis],
    comparison.comparisons.viewing.viewA[axis].map(n=>-n));
  assert.notDeepEqual(comparison.anchors["knee-wedging"],atRest.anchors["knee-wedging"]);
  assert.deepEqual(composeSeventeenthBAtRest(),atRest);
});

test("matched subjects have stable source addresses and finite geometric paths", () => {
  assert.equal(atRest.subjects.length,22);
  assert.equal(new Set(atRest.subjects.map(item=>item.id)).size,22);
  for(const subject of atRest.subjects) {
    assert.ok(subject.source.length);
    assert.deepEqual(subject.point,atRest.anchors[subject.id]);
    const draw=atRest.paths.find(item=>item.id===subject.id);
    assert.deepEqual(draw.paths,subject.paths);
    assert.ok(draw.paths.flat().every(p=>p?.length===3&&p.every(Number.isFinite)));
  }
  assert.ok(atRest.discovery.some(item=>item.id==="world-zero-offset"));
  assert.ok(atRest.discovery.some(item=>item.classification==="finite refusal"));
});
