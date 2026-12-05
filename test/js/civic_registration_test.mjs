import assert from "node:assert/strict";
import {test} from "node:test";
import {civicRegistration} from "../../docs/architecture/inspectioning/one-working-machine/civic-registration.mjs";
import filed from "../../priv/grounding/eighteenth/civic-registration.json" with {type:"json"};
test("the Civic cut consumes original native identities and all eight sections",()=>{
  assert.equal(JSON.stringify(civicRegistration()),JSON.stringify(filed));
  assert.equal(filed.wedgings.length,8);
  assert.equal(filed.card.address,"toy-box/rail/tunnel/tube");
  assert.equal(filed.card.thing,"tube");
  assert.equal(filed.cup.id,"traversaling-cup");
  assert.equal(filed.soundingCup.id,"cup");
  assert.ok(filed.cup.profile[1][2]<filed.cup.profile[0][2]);
  assert.equal(filed.registration.inscription.letters.map(letter=>letter.letter).join(""),"THEPUBLICSITUATIONMACHINE");
  assert.equal(filed.registration.monitor.perpendicularResidual,0);
});
