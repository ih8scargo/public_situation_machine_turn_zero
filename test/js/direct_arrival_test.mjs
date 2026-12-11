import assert from "node:assert/strict";
import {test} from "node:test";
import {directArrival} from "../../docs/architecture/inspectioning/one-working-machine/direct-arrival.mjs";
import published from "../../priv/grounding/eighteenth/direct-arrival.json" with {type:"json"};

test("the inaugural reference and inscription reproduce from pinned sources",()=>{
  assert.equal(JSON.stringify(directArrival()),JSON.stringify(published));
  assert.equal(published.medium,"medium-up");
  assert.deepEqual(published.seat,[3,1,-3]);
  assert.equal(published.monitor.perpendicularResidual,0);
  assert.equal(published.monitor.seatOffset,1.99);
  assert.equal(published.inscription.letters.length,25);
  assert.equal(published.viewing.turn,null);
  assert.ok(published.viewing.distances[0].horizontalAngle>published.viewing.distances[1].horizontalAngle);
});
