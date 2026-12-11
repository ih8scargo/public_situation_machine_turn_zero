import assert from "node:assert/strict";
import {test} from "node:test";
import {responsiveRegistration} from "../../docs/architecture/inspectioning/one-working-machine/responsive-registration.mjs";
import filed from "../../priv/grounding/eighteenth/responsive-registration.json" with {type:"json"};
test("the responsive witness consumes the actual signed asymmetric registration",()=>{
  assert.equal(JSON.stringify(filed),JSON.stringify(responsiveRegistration()));
  assert.deepEqual(filed.doors.map(d=>d.id),Array.from({length:8},(_,i)=>"ROOMING/0"+(i+1)));
  const lengths=filed.floor.slice(1).map((p,i)=>Math.hypot(...p.map((x,j)=>x-filed.floor[i][j])));
  assert.ok(Math.max(...lengths)-Math.min(...lengths)>0.5);
  assert.equal(filed.pointer.extent,.5);
  assert.equal(filed.mounting,false);
  assert.equal(filed.cylinder.id,"lower-door");
  assert.equal(filed.screens.mounted,null);
});
