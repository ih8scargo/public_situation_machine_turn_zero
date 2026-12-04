import assert from "node:assert/strict";
import {createHash} from "node:crypto";
import {readFileSync} from "node:fs";

const read = path => readFileSync(new URL(path, import.meta.url));
const json = path => JSON.parse(read(path));
const exact = "1dd3bd2d3a21ec9843db7e266cc63b65c8f6b70066324de59ddb5e09520770e5";
const want = json("expectations-v12.json");
const round = json("round.json");
const active = json("register.json");
const accounting = json("../inspectioning/one-working-machine/architectural-accounting/architectural-inheritance-ledger.json");
const ninth = json("ninth-geometry-witness.json");

function verify(register, appointment) {
  assert.equal(createHash("sha256").update(appointment).digest("hex"), exact, "exact Twelfth Human Appointmenting");
  assert.equal(round.appointment, exact);
  assert.equal(register.predecessor, want.inheritedEleventhCandidate);
  assert.deepEqual(register.requirements.map(row => row.ref), want.references, "complete Twelfth reference sequence");
  assert.equal(active.records.length, 145);
  assert.equal(accounting.directedRelationRecords.length, 57);
  assert.equal(accounting.thingRecords.length, 207);
  assert.equal(ninth.handoff.refusals.pan.station, 24);
  assert.ok(Math.abs(ninth.handoff.refusals.pan.margin + .15) < 1e-10);
  for (const row of register.requirements) {
    for (const field of ["authority", "standing", "consumer", "positive", "refusal", "disposition"])
      assert.ok(row[field]?.trim(), row.ref + " · " + field);
    assert.ok(row.sources.length && row.sources.every(path => read(path).length), row.ref + " · retrievable source");
    assert.ok(row.gates.length && row.gates.every(witness => round.verification.includes(witness)),
      row.ref + " · independent witness");
  }
}

const register = json(want.protectionRegister);
const appointment = read(want.appointment);
verify(register, appointment);
const omission = structuredClone(register);
omission.requirements = omission.requirements.filter(row => row.ref !== "VAMP-06");
assert.throws(() => verify(omission, appointment), /complete Twelfth reference sequence/);
assert.throws(() => verify(register, read("../constitutional-operationings/round-eleven-appointmenting.txt")), /exact Twelfth Human Appointmenting/);
console.log("Twelfth protection · exact Appointmenting, eight registered requirements, 145 identities, 57 directed Relationings and signed Pan refusal.");
