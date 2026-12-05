import assert from "node:assert/strict";
import {createHash} from "node:crypto";
import {test} from "node:test";
import {assemble,validate} from "../../docs/architecture/inspectioning/one-working-machine/eighteenth-filing.mjs";
import filed from "../../priv/grounding/eighteenth/configurationings.json" with {type:"json"};
import register from "../../docs/architecture/constitutional-invariants/eighteenth-protection-register.json" with {type:"json"};
import {protections} from "../../docs/architecture/constitutional-invariants/eighteenth-registration.mjs";

const reseal=mutate=>{
  const {revision,...model}=structuredClone(filed);
  mutate(model);
  const hash=createHash("sha256").update(JSON.stringify(model)).digest("hex");
  return {...model,revision:"sha256:"+hash};
};
const refuses=(mutate,message)=>assert.throws(()=>validate(reseal(mutate)),message);

test("both courses reproduce the actual checked-in Groundward filing and shared revision",()=>{
  assert.equal(validate(assemble()).revision,filed.revision);
  validate(filed);
  assert.equal(filed.configuration.length,20);
  assert.deepEqual(new Set(filed.materials.map(file=>file.turn)).size,2);
  assert.deepEqual(new Set(filed.materials.map(file=>file.term)).size,2);
  assert.deepEqual(new Set(filed.materials.map(file=>file.address.join(","))).size,2);
  assert.equal(filed.theatre.supportScale,1);
  assert.equal(filed.theatre.floor.length,9);
  assert.ok(filed.optical.seamLength>filed.optical.barLength);
  assert.ok(filed.optical.compareFold.some(value=>value!==0));
});

test("18-01 rejects an independently resealed material without its real file",()=>{
  refuses(p=>p.sourceFiles.pop(),/Groundward Filing required/);
});

test("18-02 refuses bypass of the HERE Square Bridge or native Letter Cage",()=>{
  refuses(p=>p.materials[0].bridge.ordered.splice(2,1),/Bridge and native rail ancestry/);
  refuses(p=>p.materials[0].cage.letters.reverse(),/inherited 25-letter Cage/);
});

test("18-04 refuses a bare outline offered without its constitutional office",()=>{
  refuses(p=>delete p.things.ninth.office,/Thing furnishes its own/);
  refuses(p=>delete p.things.human,/bounded reference exception/);
});

test("18-08 rejects two independent terminal pictures offered in place of WEDGING",()=>{
  refuses(p=>p.materials[0].projection.rings[0].reverse(),/starts from its filed Groundward Square/);
  refuses(p=>p.materials[1].projection.rings.splice(-1),/terminates at its particular registered Plane/);
  refuses(p=>p.materials[1].receiving.corners[0][0]+=1,/Reciprocal direction/);
});

test("18-09 refuses an unrelated authorized Pocketing used for recovery",()=>{
  refuses(p=>p.materials[1].recovery.retained.source=p.materials[0].id,/strictly equal/);
  refuses(p=>p.materials[1].recovery.retained.hereHere=p.materials[0].address,/deep-equal/);
});

test("18-10 and 18-11 decline any current authority to alter qualified material",()=>{
  refuses(p=>p.fixing.readOnly.writes=true,/deep-equal/);
  refuses(p=>p.materials[0].recovery.retained.receipt="invented physical receipt",/strictly equal/);
});

test("18-12 catches oblique relocation and a compressed replacement for the native Octagon",()=>{
  refuses(p=>p.optical.center[1]+=1,/centered NINTH/);
  refuses(p=>p.theatre.floor[0][0]*=.4,/native octagon/);
});

test("18-13 refuses inconsistent material under a shared identity",()=>{
  const altered=structuredClone(filed);
  altered.materials[0].ground[0][0][0]+=1;
  assert.throws(()=>validate(altered),/same exact constituent record/);
});

test("18-14 catches quiet removal or automatic Human acceptance",()=>{
  protections(register);
  assert.throws(()=>protections({...register,gates:register.gates.slice(1)}),/Every appointed refusal/);
  assert.throws(()=>protections({...register,humanAcceptance:"granted by Engineering"}),/authority is separate/);
});

test("the Perch refuses substitution of a detached control surface or unrelated Groundward purchase",()=>{
  refuses(pack=>pack.perch.sequence.splice(1,1),/COB must furnish the Perch/);
  refuses(pack=>pack.perch.stations[0]=[0,0,0],/COB must furnish the Perch/);
  refuses(pack=>pack.perch.sections.splice(1,2),/COB must furnish the Perch/);
  refuses(pack=>pack.perch.finiteMount="installed",/COB must furnish the Perch/);
});
