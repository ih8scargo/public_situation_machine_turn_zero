import assert from "node:assert/strict";

export function protections(register) {
  assert.equal(register.predecessor,"eff574df390b8af1c31dbe432a3658f17ce2b8aa");
  assert.equal(register.governance,"885e34efa6288e259414961ed10263298ea3e01a");
  assert.equal(register.humanAcceptance,"separate and unexecuted","Human Furnishing authority is separate.");
  const expected=Array.from({length:14},(_,index)=>"18-"+String(index+1).padStart(2,"0"));
  assert.deepEqual(register.gates.map(gate=>gate.id),expected,"Every appointed refusal must be registered.");
  assert.ok(register.gates.every(gate=>gate.office?.length&&gate.refusal?.length));
}
