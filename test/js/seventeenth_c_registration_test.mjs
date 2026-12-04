import assert from "node:assert/strict";
import {test} from "node:test";
import world from "../../docs/architecture/inspectioning/machine-atlas/source-world.json" with {type:"json"};
import {composeSeventeenthCRegistration as registration} from "../../docs/architecture/inspectioning/one-working-machine/seventeenth-c-registration.mjs";

const near = (value, expected) => assert.ok(Math.abs(value-expected)<1e-9);

test("17C-02–05 · the appointed displacement and footprints retain their independent finite refusals",()=>{
  const result=registration();
  assert.deepEqual(result.frame.reliable.transfer,[3,3,1]);
  assert.deepEqual(result.offset,[0,0,1]);
  assert.deepEqual(result.frame.reliable.centroid,[6,3,-1]);
  assert.deepEqual(result.frame.table.center,[6,3,-2]);
  assert.deepEqual(result.frame.table.camera.origin,[6,6,-2]);
  assert.equal(result.frame.table.radius,1.5);
  assert.deepEqual(result.frame.reliable.points.map(p=>p.tableStock.intersectsAnnulus),[true,true,false,false]);
  result.frame.volume.box.dimensions.forEach(d=>near(d,1));
  near(result.seatOverlap,.64);
  near(result.stageOverlap,0);
  near(result.support.things.mixing.gross,.46720);
  near(result.support.things.mixing.selectedFree,.35512);
  assert.equal(result.support.things.mixing.seal,null);
  assert.equal(result.standing.physicalReceipt,null);
});

test("17C-08–09 · the Banner keeps the archived group order and signed Cloth",()=>{
  const result=registration();
  const {banner,reliableSpan,support}=result;
  assert.deepEqual(banner.counts,[3,6,9,7]);
  assert.deepEqual(banner.dimensions,[5,5]);
  assert.deepEqual([banner.center.letter,banner.center.index,banner.center.column,banner.center.row],["U",13,2,2]);
  assert.deepEqual(banner.returnInterval.map(s=>s.letter+s.index),["N18","M19"]);
  assert.equal(new Set(banner.slots.map(s=>[s.row,s.column].join(","))).size,25);
  assert.equal(banner.worldMount,null);
  near(reliableSpan[0],1.3);
  near(reliableSpan[2],1.3);
  assert.deepEqual(support.things.cloth.rearLowerMidpoint,[3,1.81,-3.69]);
  assert.deepEqual(support.returnBearing.axisOffers.centerAndLine.candidateNeedle,[0,1,0]);
  assert.throws(()=>registration({letters:world.bunting.stations.slice(1)}),/25 ordered Banner/);
  const letters=structuredClone(world.bunting.stations);
  letters[12].id="unrelated-letter-13";
  assert.throws(()=>registration({letters}),/exact source identities/);
});
