import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {readFileSync} from "node:fs"

const read = path => readFileSync(new URL(path,import.meta.url))
const json = path => JSON.parse(read(path))
const digest = value => createHash("sha256").update(value).digest("hex")
const wanted = json("expectations-v11.json")
const round = json("round.json")
const protection = json(wanted.protectionRegister)
const active = json("register.json")
const accounting = json("../inspectioning/one-working-machine/architectural-accounting/architectural-inheritance-ledger.json")
const witness = json("ninth-geometry-witness.json")
const exact = {
  main:"8c3db83a0653e85a90fe7d26ed859003724f224f336f806aa1dd551bbd3b535c",
  correction:"3070a41030b61c9240e6f38d89c762ba891e01b79c68c08277d9182eadad2494",
}

function check(register,authority,correction) {
  assert.equal(digest(authority),exact.main,"exact Eleventh Human Appointmenting")
  assert.equal(digest(correction),exact.correction,"exact Corrective Addendum ONE")
  assert.equal(round.appointment,exact.main)
  assert.equal(round.correctiveAddendum,exact.correction)
  assert.equal(register.predecessor,wanted.inheritedTenthCandidate)
  assert.deepEqual(register.appliance.map(item=>item.ref),wanted.applianceReferences,"all 11 appliance checks")
  assert.equal(active.records.length,145)
  assert.equal(accounting.directedRelationRecords.length,57)
  assert.equal(accounting.thingRecords.length,207)
  for (const row of [...register.appliance,...register.continuing]) {
    for (const field of ["authority","standing","consumer","positive","refusal"])
      assert.ok(row[field]?.length,row.ref+" · "+field)
    assert.ok(row.sources.every(path=>read(path).length>0),row.ref+" · exact source")
    assert.ok(row.gates.every(test=>round.verification.includes(test)),row.ref+" · independent protection")
  }
}

const authority=read(wanted.appointment), corrective=read(wanted.addendum)
check(protection,authority,corrective)
const sidebar=structuredClone(protection)
sidebar.appliance=sidebar.appliance.filter(item=>item.ref!=="APL-11")
assert.throws(()=>check(sidebar,authority,corrective),/all 11 appliance checks/)
assert.throws(()=>check(protection,authority,Buffer.concat([corrective,Buffer.from("A later reinterpretation")])),/exact Corrective/)
const seam=witness.optics.seam
assert.deepEqual([seam.from,seam.midpoint,seam.toward],[[1,2.4,-1],[3,2.4,-1],[5,2.4,-1]])
const pan=witness.handoff.refusals.pan
assert.equal(pan.station,24)
assert.ok(Math.abs(pan.margin+.15)<1e-10)
console.log("Eleventh protection · two exact authorities, 11 appliance requirements, 145 inherited identities, 57 directed records, FOUR SEAM and native Pan preserved.")
