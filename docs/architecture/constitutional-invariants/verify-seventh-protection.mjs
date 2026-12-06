import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {readFileSync} from "node:fs"

const read = path => readFileSync(new URL(path,import.meta.url))
const json = path => JSON.parse(read(path))
const digest = value => createHash("sha256").update(value).digest("hex")
const wanted = json("expectations-v7.json")
const protection = json("seventh-protection-register.json")
const round = json("round.json")
const inventory = json("register.json")
const authority = read(protection.authority)
const rulers = read("../../../giraffe/PSM-MORPHOLOGY-AND-AGENT-RULES.md").toString()
const laws = read(protection.maintainedWording).toString()
const sourceSections = [...authority.toString().matchAll(/^## ([A-Z-]+) — .*\n([\s\S]*?)(?=^## [A-Z-]+ — |$(?![\s\S]))/gm)]
const section = new Map(sourceSections.map(([,id,text],index)=>[id,{text,index}]))
const approvedGates = new Set(round.verification)
const ids = new Set(inventory.records.map(record=>record.id))
const yellow = json("complete-inventory.json").absent.records.map(record=>record.id)
const canonical = [
  "THIS ONE CONSTITUTIONING HUMAN FROM HERE",
  "THIS ONE GIMBALIZINGINGINGABLE PITTONINGING PIVOTING ON-ON THING",
  "THIS ONE RE-STEPPING AND MAY BE RE-STOMPING CONTRAPTIONING THING",
  "THIS ONE STANDINGING LANDINGING FROM HERE",
  "THIS HERE APPROACHING LANDINGING",
  "THIS NEXT APPROACHING LANDINGING",
  "THIS ONE VOICING BOXING THING",
  "THIS ONE QUILLING STITCHING NEEDLE",
  "THIS ONE CO-SITUATIONING DOLL",
  "THIS ONE NEVER-ENDING BOBBINING STRINGING THING",
  "GROUNDING EN-STANDING-MENTING",
  "UP ONE THROUGHBY OUT BY ONE",
]

function verify(value,reading,maintained) {
  assert.equal(value.revision,wanted.revision,"Seventh protection revision")
  assert.equal(value.authoritySHA256,wanted.appointment,"Human appointment pin")
  assert.equal(digest(authority),wanted.appointment,"unmodified Human source")
  assert.equal(value.baseline,wanted.inheritedSixthCandidate)
  assert.equal(value.expectedAuthority,"expectations-v7.json")
  assert.deepEqual(value.inheritedYellow,yellow,"every inherited YELLOW remains independently registered")
  assert.deepEqual(value.requirements.map(row=>row.id),Object.keys(wanted.requiredSections),"incomplete protection chain")
  for (const row of value.requirements) {
    const dependency = row.id+" · "
    assert.equal(row.appointmentingSection,wanted.requiredSections[row.id],dependency+"exact governing section")
    const [first,last=first] = row.appointmentingSection.split("–")
    assert.ok(section.has(first) && section.has(last),dependency+"recognizable authority")
    const excerpt = sourceSections.slice(section.get(first).index,section.get(last).index+1).map(match=>match[2]).join("")
    assert.ok(excerpt.includes(row.authorityWords),dependency+"source words")
    assert.ok(row.invariants.length && row.invariants.every(id=>ids.has(id)),dependency+"stable inherited identities")
    for (const path of row.operativeSources) assert.ok(read(path).length,dependency+"operative source "+path)
    for (const field of ["office","independent","positive","negative","openEvidence"])
      assert.ok(row[field].trim(),dependency+field)
    assert.ok(row.consumers.length && row.consumers.every(item=>item.trim()),dependency+"consuming route")
    assert.ok(row.gates.length && row.gates.every(gate=>approvedGates.has(gate)),dependency+"continuing gate")
    assert.ok(["ESTABLISHED","BOUNDED PRETEND","PROPOSED","YELLOW","HELD","NOT APPLICABLE"].includes(row.disposition),
      dependency+"explicit evidence scope")
  }
  for (const term of canonical) {
    assert.ok(section.get("THREE").text.includes(term),"exact Human morphology · "+term)
    assert.ok(reading.includes(term),"standing morphology · "+term)
    assert.ok(maintained.includes(term),"maintained morphology · "+term)
  }
}

verify(protection,rulers,laws)
const changed = transform => {
  const copy = structuredClone(protection)
  transform(copy)
  return copy
}
assert.throws(()=>verify(changed(copy=>copy.requirements.pop()),rulers,laws),/incomplete protection chain/)
assert.throws(()=>verify(changed(copy=>copy.requirements[0].invariants=["CI-000"]),rulers,laws),/stable inherited identities/)
assert.throws(()=>verify(changed(copy=>copy.requirements[0].authorityWords="invented inscription"),rulers,laws),/source words/)
assert.throws(()=>verify(changed(copy=>copy.requirements[0].gates=["unfurnished"]),rulers,laws),/continuing gate/)
assert.throws(()=>verify(changed(copy=>copy.inheritedYellow.pop()),rulers,laws),/every inherited YELLOW/)
assert.throws(()=>verify(protection,rulers.replaceAll("THIS HERE APPROACHING LANDINGING",""),laws),/standing morphology/)
console.log("Seventh protection verified · 14 authority chains, exact morphology, continuing gates and seven inherited YELLOW offices")
