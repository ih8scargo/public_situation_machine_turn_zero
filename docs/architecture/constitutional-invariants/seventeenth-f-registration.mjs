import assert from "node:assert/strict";
import original from "../constitutional-operationings/seventeenth-f-registrationings.json" with {type:"json"};

const predecessor="803e91d461aaf0455c64cd14881d4269dac548d8";
const recognized={
  "bounded-origin-enforcement":{standing:"accepted-in-scope",
    evidence:"round-two.md · opening Circumambulationing and authority-succession.json",
    scope:"Exact bounded enforcement predecessor"},
  "ribbon-atlas-usefulness":{standing:"recognized-in-use",
    evidence:"Seventeenth F Human commissioning at SHA-256 e2e51c976378b7b5d2e3e5e02e8f35c84087220f4ac806f4443c5b1689b020e7 §ZERO",
    scope:"Usefulness of the participatory Atlas only"},
};
const awaiting={standing:"awaiting-particular-approval",evidence:null,scope:null};

export function checkRegistration(rows) {
  assert.deepEqual(rows.map(row=>row.id),original.map(row=>row.id),"Keep each particular Registrationing.");
  for(const [index,row] of rows.entries()) {
    const {id,appointment,pretend,humanApproval,physical}=row;
    assert.ok(["inherited","appointed"].includes(appointment.standing),
      "An unresolved fit cannot demote an established Appointmenting.");
    assert.equal(appointment.standing,original[index].appointment.standing);
    assert.equal(appointment.predecessor,predecessor);
    assert.ok(appointment.law && appointment.authority && pretend.witness && physical.remaining,id);
    assert.equal(pretend.standing,"bounded-executable",id);
    assert.deepEqual(humanApproval,recognized[id]??awaiting,"An invented Human approval is refused.");
    assert.ok(!("receipt" in physical) && ["YELLOW","HELD"].includes(physical.standing),
      "A PRETEND fitting supplies no physical receipt.");
    assert.equal(physical.standing,original[index].physical.standing);
  }
  return rows;
}
