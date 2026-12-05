import assert from "node:assert/strict";
import {createHash} from "node:crypto";
import {readFileSync} from "node:fs";

const read = path => readFileSync(new URL(path, import.meta.url));
const json = path => JSON.parse(read(path));
const want = json("expectations-v13.json");
const round = json("round.json");
const active = json("register.json");
const accounting = json("../inspectioning/one-working-machine/architectural-accounting/architectural-inheritance-ledger.json");
const ninth = json("ninth-geometry-witness.json");
const authorities = [
  "726d923948300605f43f218bb179bc0ba732b48e4c499c9e20a9c219ddf8fb62",
  "da096228bbbf5388bce715b95ae139eb2333f4cdee0b5d5200263c459e23076f",
  "efebb56791be7d947a3233e569843e36eb221a423e5b260a70dc489c7f2127e7",
  "df1e64a85bdc3a8e2ae8f8b13f4831ca7de02c132eefe58e47f720f2fae4bfd0",
  "31483e1f6447008640a05463f92a81d3b35cf082f3617b6a89023e29b457107e",
];

function verify(register, sources) {
  assert.deepEqual(sources.map(source=>createHash("sha256").update(source).digest("hex")),authorities,
    "Human Appointmenting and all four addenda retain exact published authority");
  assert.deepEqual([round.appointment,...round.thirteenthAddenda],authorities);
  const main = sources[0].toString();
  assert.match(main,/THE GROUNDWARD SELECTIONING VALVE AND THE LOCKINGS/);
  assert.doesNotMatch(main,/\bLOX\b/,"corrected morphology throughout the commissioning");
  assert.equal(register.predecessor,want.inheritedTwelfthCandidate);
  assert.deepEqual(register.requirements.map(row=>row.ref),want.references,"complete Thirteenth requirements");
  assert.equal(active.records.length,145);
  assert.equal(accounting.directedRelationRecords.length,57);
  assert.equal(accounting.thingRecords.length,207);
  assert.equal(ninth.handoff.refusals.pan.station,24);
  assert.ok(Math.abs(ninth.handoff.refusals.pan.margin+.15)<1e-10);
  for (const row of register.requirements) {
    for (const field of ["authority","standing","consumer","positive","refusal","disposition"])
      assert.ok(row[field]?.trim(),row.ref+" · "+field);
    assert.ok(row.sources.length && row.sources.every(path=>read(path).length),row.ref+" · retrievable source");
    assert.ok(row.gates.length && row.gates.every(witness=>round.verification.includes(witness)),
      row.ref+" · independent witness");
  }
}

const register=json(want.protectionRegister);
const sources=want.authorities.map(read);
verify(register,sources);
const omission=structuredClone(register);
omission.requirements=omission.requirements.filter(row=>row.ref!=="FOUNTAIN-03");
assert.throws(()=>verify(omission,sources),/complete Thirteenth requirements/);
assert.throws(()=>verify(register,[sources[0],sources[1],sources[2],sources[3],sources[1]]),/all four addenda/);
console.log("Thirteenth protection · exact commissioning and four addenda, twelve registered obligations, 145 identities, 57 directed Relationings and native Pan refusal.");
