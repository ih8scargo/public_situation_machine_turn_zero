import assert from "node:assert/strict";
import {test} from "node:test";
import sourceRoad from "../../docs/architecture/constitutional-invariants/ninth-geometry-witness.json" with {type:"json"};
import doorway from "../../docs/architecture/geometry/diagrams/one-cubical-doorway-v13-witness.json" with {type:"json"};
import old from "../../docs/architecture/inspectioning/one-working-machine/fourteenth-geometry-authority.json" with {type:"json"};
import {composeSeventeenthCQuarter} from "../../docs/architecture/inspectioning/one-working-machine/seventeenth-c-quarter.mjs";
import {compareSeventeenthBPlanes} from "../../docs/architecture/inspectioning/one-working-machine/seventeenth-b-at-rest.mjs";

const near = (found,expected,error=1e-9) => assert.ok(Math.abs(found-expected)<error, `${found} ≠ ${expected}`);
const point = (found,expected) => {
  assert.equal(found.length,expected.length);
  found.forEach((value,i)=>near(value,expected[i]));
};
const scene = composeSeventeenthCQuarter();

test("17C reliable framing and ceiling retain independent signed references and finite limits",()=>{
  const {framing,ceiling,registrations}=scene;
  point(framing.translation,[3,3,1]);
  point(framing.retainedCenter,[6,3,-1]);
  point(framing.pointDisplacement,[0,0,1]);
  assert.equal(framing.matesOnAnnulus,2);
  assert.deepEqual(framing.bounds,[[1.5,0,-5.5],[7.5,6,.5]]);
  assert.deepEqual(ceiling.box,[[5.5,3.02,-4.1],[6.5,4.02,-3.1]]);
  point(ceiling.top.center,[6,4.02,-3.6]);
  point(ceiling.top.normal,[0,1,0]);
  point(ceiling.unitUp,[0,1,0]);
  point(ceiling.tableUp,[6,4.02,-2]);
  assert.ok(ceiling.top.corners.every(p=>p[1]===4.02));
  near(ceiling.transportedCushionResidual,.08);
  near(ceiling.finiteLateralGap,2.44);
  assert.equal(ceiling.mountedQuarterBoundary,null);
  assert.equal(ceiling.wholeRoomCeiling,6);
  point(registrations.zero.point,doorway.correspondence.ZERO_ONE.root);
  point(registrations.one.point,doorway.correspondence.ZERO_ONE.seat);
  point(registrations.two.point,doorway.correspondence.TWO);
  point(registrations.three.point,doorway.correspondence.THREE);
  assert.notDeepEqual(registrations.ground.point,registrations.zero.point);
  assert.notEqual(registrations.twoCross.id,registrations.threeSeam.id);
});

test("17C Wall keeps the actual inherited ordered pin while prospective Pocketings remain separate",()=>{
  const {wall,pocketings,squares}=scene;
  assert.equal(wall.appointment,"THIS NEXT APPROACHING LANDINGING FROM HERE");
  assert.equal(wall.bearing,"XT TOWARD YT TOWARD YT TOWARD YT");
  assert.equal(wall.id,"tuple:re-step-wall");
  assert.deepEqual(wall.pins.from,sourceRoad.road.from);
  assert.deepEqual(wall.pins.toward,sourceRoad.road.toward);
  assert.notDeepEqual(wall.prospective.center,wall.pins.center);
  assert.deepEqual(wall.prospective.center,squares.toward.center);
  assert.equal(wall.consequential,null);
  assert.equal(wall.installedAttachment,null);
  assert.deepEqual(pocketings.records.map(p=>p.key),["rooming:pretend/01/pocketing/01","rooming:pretend/01/pocketing/02"]);
  assert.ok(pocketings.records.every(p=>p.room===pocketings.room && !p.consequential && p.receipt===null));
  assert.notDeepEqual(pocketings.records[0].footprint,pocketings.records[1].footprint);
  near(pocketings.records[1].distance-pocketings.firstTail,1.5);
  const substitute=composeSeventeenthCQuarter({appointment:{id:"held",address:[.5,.1]}});
  assert.equal(substitute.pocketings.particular.ok,false);
  assert.equal(substitute.wall.consequential,null);
});

test("17C differentiated squares and actual transverse planes refuse a reflected basis",()=>{
  const {squares,bars}=scene;
  assert.deepEqual([squares.here.id,squares.toward.id,squares.cross.id],
    ["constitutional:HERE","constitutional:NEXT","eighth:TWO-projectioning-cross"]);
  assert.deepEqual([squares.here.extent,squares.toward.extent,squares.cross.extent],[[4,4],[4,4],[2,2]]);
  point(squares.here.center,[3,1.75,-2.0875]);
  point(squares.toward.center,[3,2.75,-1.0875]);
  point(squares.ground.center,[3,0,-3]);
  point(squares.cross.center,[3,2.4,-1]);
  point(squares.crossUp.center,[6,4.02,-2]);
  assert.deepEqual(squares.crossUp.basis,[[1,0,0],[0,0,-1],[0,1,0]]);
  assert.equal(squares.crossCorrespondence.bearing,"YT TOWARD YT");
  near(squares.crossCorrespondence.upstanding,1);
  near(squares.fold.comparisonInverseResidual,0);
  near(squares.crossCorrespondence.inverseResidual,0);
  const finite=(first,second)=>squares.pairs.find(pair=>pair.first===first&&pair.second===second);
  const perpendicular=finite(squares.ground.id,squares.seated.id);
  assert.equal(perpendicular.angleDegrees,90);
  near(perpendicular.finite.sharedLength,4);
  near(finite(squares.here.id,squares.toward.id).finite.sharedLength,4);
  near(finite(squares.cross.id,squares.here.id).angleDegrees,59.13319054886293);
  assert.throws(()=>compareSeventeenthBPlanes({...squares.crossUp,normal:[0,-1,0]},squares.toward),/orthonormal basis/);
  assert.deepEqual(bars.native.from,old.barring.from);
  assert.deepEqual(bars.native.toward,old.barring.toward);
  point(bars.upstanding.from,[5,4.02,-2]);
  point(bars.upstanding.toward,[7,4.02,-2]);
  near(bars.native.length,2.4);
  near(bars.upstanding.length,2);
  near(bars.whole.length,4);
  near(bars.incidence.nativeCrossOverhangEach,.2);
  near(bars.finiteNearest.distance,2.065042372446628);
  assert.notEqual(bars.incidence.nativeToward[0],0);
  assert.notEqual(bars.incidence.upstandingToward[0],0);
});

test("17C common display endpoint, non-concentric CI-139 arcs and finite material refusals",()=>{
  const {arcs,sections}=scene;
  const a=arcs.towardHere.chart,b=arcs.overAcross.chart;
  near(a.sweep,Math.PI/2);
  near(b.sweep,Math.PI/2);
  near(a.radius,a.length/Math.SQRT2);
  near(b.radius,b.length/Math.SQRT2);
  point(a.head,[3,2.4,-1]);
  point(b.head,a.head);
  point(a.tail,[3,1.1,-3.175]);
  point(b.tail,[3,2.75,-1.0875]);
  point(arcs.centerOffset,[0,-.30625,1.51875]);
  assert.ok(arcs.radiiDiffer);
  near(arcs.overAcross.table.inverseResidual,0);
  assert.deepEqual(sections.map(p=>p.q),[0,.25,.5,.75,1]);
  assert.deepEqual(sections[0].towardHere.stockContacts,["monitor"]);
  assert.deepEqual(sections[0].overAcross.stockContacts,["monitor"]);
  assert.deepEqual(sections[3].overAcross.stockContacts,["monitor"]);
  assert.deepEqual(sections[4].towardHere.stockContacts,["seat-pan"]);
  near(sections[2].centerSeparation,1.5462061393690034);
  near(sections[2].finiteGap,1.5344935040010887);
  for(const station of sections)for(const section of [station.towardHere,station.overAcross]){
    point(section.profile,[.12,.02]);
    near(section.inverseResidual,0);
    assert.equal(section.qualifiedOccupiedPassage,false);
  }
  assert.equal(arcs.physicalReceivingConnection,null);
  assert.notEqual(arcs.bellows.sectionAngles.length,sections.length);
});

test("17C lower-left address is relative and each attempted Needle center keeps its own residual",()=>{
  const {needle}=composeSeventeenthCQuarter({appointment:{id:"retained-reference",pittoning:"retained-PITTONING",address:[.12,-.19]}});
  assert.ok(needle.flatCorners.every(corner=>corner.relative[0]===0&&corner.relative[1]===0));
  assert.notDeepEqual(needle.flatCorners[0].world,needle.flatCorners[1].world);
  assert.equal(needle.active.reference,"retained-reference");
  assert.equal(needle.active.pittoning,"retained-PITTONING");
  point(needle.active.relative,[0,0]);
  near(needle.calibratedTransfer.inverseResidual,0);
  assert.ok(needle.calibratedTransfer.towardPlaneResidual>1.5);
  assert.equal(needle.calibratedTransfer.towardQualified,false);
  near(needle.materialBearing.angleAgainstOriginBar,45);
  near(needle.materialBearing.angleAgainstZeroeth,133.29093301732846);
  assert.deepEqual(needle.inheritedShaft,[[2.3,1.2,-1.4],[2.3,1.55,-1.4]]);
  point(needle.rearComponents,[.7,.26,-2.29]);
  point(needle.oldResidual,[.7,.3125,-.3125]);
  point(needle.twoPlaneMiss,[.7,.625,0]);
  near(needle.candidates[1].comparison.finiteDistance,2.4086718331894033);
  near(needle.candidates[1].comparison.axisDistance,2.3945980873624704);
  near(needle.candidates[2].comparison.finiteDistance,.055901699437494644);
  near(needle.candidates[3].comparison.finiteDistance,.16048420275425426);
  assert.equal(needle.nativeHeadInverse.sameAsNativeNeedleAxis,false);
  assert.equal(needle.nativeHeadInverse.commonOpticalMount,null);
  assert.equal(needle.correspondence,null);
});

test("17C ordinary Regarding consumes real station paths and exact predecessor source references",()=>{
  assert.equal(scene.stations.length,8);
  for (const {id,point:anchor,paths,source} of scene.stations){
    assert.ok(id.startsWith("c-"));
    assert.equal(source.revision,"5d34439084a15e2b5db13210a8967f3d01388377");
    assert.ok(source.path.startsWith("docs/architecture/"));
    assert.ok([anchor,...paths.flat()].every(p=>p?.length===3&&p.every(Number.isFinite)));
  }
});
