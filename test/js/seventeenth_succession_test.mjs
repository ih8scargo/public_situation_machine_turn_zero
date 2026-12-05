import {test} from "node:test";
import assert from "node:assert/strict";
import {readFile} from "node:fs/promises";
import baseline from "../../docs/architecture/inspectioning/one-working-machine/composition.json" with {type:"json"};
import roadSource from "../../docs/architecture/constitutional-invariants/ninth-geometry-witness.json" with {type:"json"};
import r58 from "../../docs/architecture/inspectioning/mixing-chamber-witness.json" with {type:"json"};
import {composeSeventeenthPurchase} from "../../docs/architecture/inspectioning/one-working-machine/seventeenth-purchase.mjs";
import {
  SEVENTEENTH_SUCCESSION_SOURCE, WALL_BEARING, composeSeventeenthSuccession, sectionTriangleOverlaps,
} from "../../docs/architecture/inspectioning/one-working-machine/seventeenth-succession.mjs";

const predecessor="c59efae0b1d03854ef98fb531097f2e4571cab32";
const close=(value,expected,tolerance=1e-9)=>assert.ok(Math.abs(value-expected)<tolerance,
  String(value)+" differs from "+String(expected));
const point=(p,expected)=>{assert.equal(p.length,expected.length);p.forEach((value,i)=>close(value,expected[i]));};
const defaultModel=()=>composeSeventeenthSuccession({embodied:composeSeventeenthPurchase()});
const road=roadSource.road;
const activeTurn="inherited-turn/6";
const term="test/term/1";
const materialId="test/source-material/1";
const source=term+"/authored-string";
const head=[3,2.4,-1];
const tail=[3.2,2.4,-1];
const length=.25;
const material=()=>({
  turn:activeTurn,term,source,material:materialId,revision:2,
  road:{...road,geometry:road.id,id:activeTurn+"/diagonal-B",turn:activeTurn},
  placement:{head,tail},pointer:{head,tail},
  accounts:{stringing:{originatingLine:source,head,terminalTail:tail},chaining:{reservations:[{
    trailingToe:{id:term+"/mark-1/trailing-toe",source:tail,road:road.from.map((n,i)=>n+road.axis[i]*length)},
  }]}},
});
const custody=()=>({
  term,state:"held within Mixing Region",receipt:null,
  pin:{id:"tuple:re-step-wall",turn:activeTurn,material:materialId,revision:2,tail,materialSource:source,line:WALL_BEARING,
    tailAddress:term+"/mark-1/trailing-toe",tailRoad:road.from.map((n,i)=>n+road.axis[i]*length)},
});

test("D01–D05 · appointed Wall consumes the signed inherited line and exact material without merging R62 offices",()=>{
  const m=composeSeventeenthSuccession({material:material(),custody:custody()});
  assert.equal(m.revision,predecessor);
  assert.equal(SEVENTEENTH_SUCCESSION_SOURCE,predecessor);
  const {wall}=m;
  assert.equal(wall.id,"tuple:re-step-wall");
  assert.equal(wall.bearing,WALL_BEARING);
  assert.equal(wall.turn,activeTurn);
  assert.deepEqual(wall.pins.from,road.from);
  assert.deepEqual(wall.pins.toward,road.toward);
  assert.deepEqual(wall.pins.center,road.origin);
  assert.deepEqual(wall.pins.axis,road.axis);
  close(wall.pins.length,4*Math.SQRT2);
  assert.deepEqual(wall.legs.map(leg=>[leg.from,leg.toward]),[["XT","YT"],["YT","YT"],["YT","YT"]]);
  assert.deepEqual(wall.legs.slice(1).map(leg=>leg.geometry),[null,null]);
  assert.deepEqual(wall.offices.map(office=>office.id),[
    "tuple:re-step-wall","tuple:gimbalizing-piton","tuple:purchase-surface-five",
    "toybox:regarding-five","tuple:six-return-reference",
  ]);
  assert.deepEqual(wall.historicFrame,{id:"RE-STEP-Wall-FOUR",center:[0,0,.5],half:[.8,1,.05],intoWorld:null});
  assert.deepEqual(wall.tail.tail,tail);
  close(wall.tail.developed,length);
  assert.match(wall.tail.address,/trailing-toe$/);
  assert.equal(m.holding.computationalStanding.state,"held within Mixing Region");
  close(wall.valve.signedReferenceOffset,+.0022692335295946275);
  point(wall.valve.planeIncidence.point,[3.175,1.1692086330935252,-3.059208633093525]);
  assert.equal(wall.valve.planeIncidence.finite,true);
  assert.equal(wall.valve.throat,null);
});

test("D03 and D07 · stale authorship, reversed PINNING, fabricated reference and switched Tail refuse",()=>{
  const draft=material();
  for(const overrides of [
    {wallIdentity:"cb:seat"}, {wallBearing:"Wall facing feet"}, {from:road.toward,toward:road.from},
    {from:[...road.from].map(n=>n+.01)},
  ]) assert.equal(composeSeventeenthSuccession({...overrides,material:draft}).wall.ok,false);
  for(const change of [
    {...draft,turn:"different-turn"}, {...draft,source:"changed source"},
    {...draft,pointer:{...draft.pointer,tail:[5,2,-1]}},
    {...draft,road:{...draft.road,axis:[0,1,0]}},
  ]) assert.equal(composeSeventeenthSuccession({turn:activeTurn,material:change}).wall.tail.ok,false);
  const unrelated={...custody(),pin:{...custody().pin,tail:[5,2,-1]}};
  assert.equal(composeSeventeenthSuccession({material:draft,custody:unrelated}).holding.computationalStanding,null);
  const noTail=composeSeventeenthSuccession();
  assert.equal(noTail.wall.tail.ok,false);
  assert.equal(noTail.wall.fitted,false);
  assert.equal(noTail.consequent.material,null);
  assert.equal(noTail.consequent.rezippering.securedByThisComparison,false);
});

test("D06–D08 · UP then OUT and reciprocal Regarding restore only the same signed coordinate",()=>{
  const m=composeSeventeenthSuccession({material:material(),custody:custody()});
  const {consequent}=m;
  assert.deepEqual(consequent.path,[[3,0,-3],[3,1,-3],[3,1,-2]]);
  assert.deepEqual(consequent.displacement,[0,1,1]);
  assert.equal(consequent.residual,0);
  const measured=consequent.reciprocal(consequent.translate([4.23,-.72,1.91]));
  point(measured,[4.23,-.72,1.91]);
  assert.equal(consequent.material.source,source);
  assert.equal(consequent.rezippering.actualReceipt,null);
  assert.equal(consequent.acquisitionDelta,0);
  assert.equal(m.authority.qualification,false);
  const furnished={...custody(),state:"furnished to reciprocal B",reference:{anchor:[4,1.25,-2.8]},consequent:{
    from:[4,1.25,-2.8],through:[4,2.25,-2.8],toward:[4,2.25,-1.8],delta:[0,1,1],
    turn:activeTurn,term,material:materialId,
  }};
  const operative=composeSeventeenthSuccession({material:material(),custody:furnished});
  assert.deepEqual(operative.consequent.authoritativeStanding,furnished.consequent);
  assert.deepEqual(operative.consequent.from,furnished.reference.anchor);
  assert.deepEqual(operative.consequent.nativeComparison.from,[3,0,-3]);
  const wrong={...furnished,consequent:{...furnished.consequent,through:[4,2.5,-2.8]}};
  assert.equal(composeSeventeenthSuccession({material:material(),custody:wrong}).consequent.authoritativeStanding,null);
});

test("E01–E04 · finite Needle incidence preserves the exact obstruction and proper quarter-TURN",()=>{
  const {needle}=defaultModel();
  point(needle.nativeResidual,[+.7,+.3125,-.3125]);
  close(needle.magnitude,.827836034);
  const quarter=needle.perpendicular;
  assert.deepEqual(quarter.eighths,[.125,.125]);
  assert.equal(quarter.quarter,.25);
  assert.equal(quarter.dot,0);
  assert.equal(quarter.rotationDegrees,-90);
  close(quarter.rotationResidual,0);
  close(needle.scale,.514654325);
  assert.ok(needle.inverseResidual<1e-12);
  point(needle.hereHereIncidence.point,[2.3,1.775,-1]);
  point(needle.hereHereIncidence.issuanceMiss,[.7,.625,0]);
  assert.equal(needle.hereHereIncidence.withinAperture,true);
  assert.equal(needle.closed,false);
});

test("E05–E08 · finite JANUSITE section refuses loaded purchase and preserves the three terminal controls",()=>{
  const {footing}=defaultModel();
  assert.deepEqual(footing.records.map(item=>item.section),["snail:coil/12","snail:coil/24","snail:coil/36","snail:coil/48"]);
  close(footing.width,.12);
  close(footing.thickness,.02);
  for(const item of footing.records) {
    assert.ok(item.margin>0);
    assert.ok(Math.min(...item.signedDistance)<0);
    assert.ok(Math.max(...item.signedDistance)>0);
    assert.equal(item.purchase,false);
  }
  close(footing.terminal.upright.margin,.008);
  close(footing.terminal.halfTwist.margin,-.016);
  close(footing.terminal.raised.lift,.04);
  close(footing.terminal.raised.envelopeMargin,.007573593128807822);
  assert.equal(footing.terminal.raised.supportedReception,false);
  assert.equal(footing.relinquished,false);
  assert.equal(footing.receipt,null);
});

test("F01–F08 · independent finite survey, stock disjunction and LOCKINGS",()=>{
  const {holding}=defaultModel();
  close(holding.gross,.46720);
  close(holding.selectedFree,.35512);
  close(holding.obstructions.axle.volume,.010512);
  assert.deepEqual(holding.ribbon.contacts,[]);
  assert.deepEqual(holding.ribbon.contacts,holding.ribbon.sourceContacts);
  const span=holding.bounds;
  assert.ok(sectionTriangleOverlaps([[2,0,-3],[4,.3,-3],[3,1,-3]],span));
  assert.equal(sectionTriangleOverlaps([[2,0,-3],[2,.4,-3],[2,1,-3]],span),false);
  assert.equal(sectionTriangleOverlaps([[0,0,0]],span),false);
  assert.equal(holding.cupCollar.basinUpperPlane.finite,false);
  assert.equal(holding.incoming.comparedContact,true);
  assert.notEqual(holding.incoming.id,holding.outgoing.id);
  assert.equal(holding.outgoing.automatic,false);
  assert.equal(holding.outgoing.release,null);
  assert.equal(holding.nativeRefusal.station,24);
  close(holding.nativeRefusal.margin,-.15);
  point(holding.nativeRefusal.hit,[3.18,1.04,-3.02]);
  close(holding.ankleOnlyGap,.105536743);
  assert.equal(holding.physicalSeal,null);
  assert.equal(holding.capacity,null);
});

test("G01–G08 · indivisible R58, two signed bends and Floor and Door refusal retain exact direction and measures",()=>{
  const {onward,gallery}=composeSeventeenthSuccession({embodied:composeSeventeenthPurchase({pocket:{u:.25,v:.25}})});
  assert.deepEqual(onward.sections,r58.r58.section_frames);
  assert.equal(onward.cells.filter(cell=>cell.index===62).length,1);
  close(onward.shared.length,r58.r58.shared.length);
  close(onward.measures.inward,r58.r58.incoming);
  close(onward.measures.outward,r58.r58.onward);
  close(onward.measures.union,r58.r58.union);
  assert.equal(onward.measures.twist,180);
  assert.deepEqual(onward.bends.map(bend=>bend.id),["ONWARD","UPSTANDING"]);
  assert.notDeepEqual(onward.bends[0].outgoing,onward.bends[1].outgoing);
  for(const bend of onward.bends) {
    assert.ok(bend.orientationResidual<1e-12);
    assert.equal(bend.mounted,false);
  }
  close(onward.floorClearance,.4599610946743221);
  assert.deepEqual(onward.floorContacts,[]);
  assert.equal(onward.incidence,false);
  assert.deepEqual(gallery.floor,baseline.things.find(thing=>thing.id==="gallery-floor"));
  assert.deepEqual(gallery.door,baseline.things.find(thing=>thing.id==="gallery-door"));
  assert.notEqual(gallery.lowDoor.id,gallery.door.id);
  point(gallery.floorDatum,[4.50,-.32,-3]);
  point(gallery.doorDatum,[4.34,.62,-3]);
  point(gallery.displacement,[-.16,.94,0]);
  point(gallery.axleRise,[0,1,0]);
  point(gallery.residual,[-.16,-.06,0]);
  close(gallery.gauge.centeredMargin,.24);
  close(gallery.gauge.offsetMargin,-.01);
  assert.equal(gallery.theatre.doors.length,8);
  assert.equal(gallery.theatre.nativeCommonEnvelope,true);
  assert.deepEqual(gallery.theatre.inheritedConflicts,["ROOMING/03","ROOMING/04","ROOMING/05","ROOMING/06"]);
  assert.equal(gallery.occupied,false);
  assert.ok(gallery.pocketing?.incidence);
});

test("accessible source-addressed plates and the executable joint register retain distinct comparisons",async()=>{
  const {stations,joints}=defaultModel();
  assert.ok(joints.length>=6 && joints.every(joint=>joint.standing==="YELLOW" &&
    stations.some(station=>station.id===joint.regard) && joint.next && joint.office && joint.finding));
  for(const letter of ["e","f","g","h","i"]) {
    const file=new URL("../../docs/architecture/inspectioning/one-working-machine/seventeenth-plate-"+letter+".svg",import.meta.url);
    const svg=await readFile(file,"utf8");
    assert.match(svg,/role="img" aria-labelledby="title desc"/);
    assert.match(svg,/<desc id="desc">[^<]+<\/desc>/);
    assert.match(svg,new RegExp(predecessor));
    assert.match(svg,/class="native"/);
    assert.match(svg,/data-constituent=/);
    assert.match(svg,/YELLOW|HELD/);
    assert.doesNotMatch(svg,/NaN|Infinity|undefined/);
  }
});
