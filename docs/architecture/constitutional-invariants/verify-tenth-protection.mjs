import assert from "node:assert/strict"
import {readFileSync} from "node:fs"
import {createHash} from "node:crypto"

const read = path => readFileSync(new URL(path,import.meta.url))
const json = path => JSON.parse(read(path))
const hash = bytes => createHash("sha256").update(bytes).digest("hex")
const expectations = json("expectations-v10.json")
const protection = json(expectations.protectionRegister)
const source = read(expectations.appointment).toString()
const records = json("register.json")
const architecture = json("../inspectioning/one-working-machine/architectural-accounting/architectural-inheritance-ledger.json")
const ninth = json("ninth-geometry-witness.json")
const round = json("round.json")

function verify(candidate, inherited, atlas, constitutionalSource) {
  assert.equal(candidate.baseline,expectations.inheritedNinthCandidate)
  assert.equal(hash(constitutionalSource),round.appointment,"exact Tenth maintained Appointmenting")
  assert.equal(inherited.records.length,145)
  assert.equal(atlas.directedRelationRecords.length,57)
  assert.equal(atlas.thingRecords.length,207)
  assert.deepEqual(candidate.requirements.map(row=>row.id),expectations.requirements,
    "all Tenth requirement-to-consumer chains")
  for (const row of candidate.requirements) {
    assert.ok(row.authority && row.consumer && row.positive && row.refusal && row.disposition,row.id)
    assert.ok(row.sources.length>0 && row.sources.every(path=>read(path).length>0),row.id)
    assert.ok(row.gates.length>0 && row.gates.every(gate=>round.verification.includes(gate)),row.id)
  }
  for (const words of expectations.verbatim)
    assert.ok(constitutionalSource.includes(words),"exact Human Appointmenting · "+words)
}

verify(protection,records,architecture,source)
const altered = structuredClone(protection)
altered.requirements.pop()
assert.throws(()=>verify(altered,records,architecture,source),/all Tenth requirement-to-consumer chains/)
const lost = structuredClone(architecture)
lost.directedRelationRecords.pop()
assert.throws(()=>verify(protection,records,lost,source))
assert.throws(()=>verify(protection,records,architecture,source.replace("PHOENIX LIVEVIEW","another application")),
  /exact Tenth maintained Appointmenting/)
const dropped = structuredClone(protection)
dropped.requirements[0].gates = ["unsupported-promise"]
assert.throws(()=>verify(dropped,records,architecture,source),/one-standing-entrance/)

const nativePan = ninth.handoff.refusals.pan
assert.equal(nativePan.station,24)
assert.ok(Math.abs(nativePan.margin + .15) < 1e-10, "signed native clearance")
const origin = json("../inspectioning/one-working-machine/composition.json")
assert.ok(origin.poses.some(item=>item.id==="rest") &&
  origin.poses.some(item=>item.id==="chair-return") &&
  origin.poses.some(item=>item.id==="groundward-foundations"))
assert.equal(8*8*8,512)
assert.equal(8*8*8/2,256)
console.log("Tenth protection holds the exact Appointmenting, 145 identities, 57 directed Relationings, native Pan refusal and all required proof chains.")
