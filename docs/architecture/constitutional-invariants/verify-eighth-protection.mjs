import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {readFileSync} from "node:fs"

const read = path => readFileSync(new URL(path,import.meta.url))
const json = path => JSON.parse(read(path))
const digest = value => createHash("sha256").update(value).digest("hex")
const wanted = json("expectations-v8.json")
const protection = json("eighth-protection-register.json")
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
const canonical = section.get("THREE").text.split("\n").filter(line=>line.startsWith("- "))
  .map(line=>line.slice(2).replace(/\.$/,""))

function verify(value,reading,maintained) {
  assert.equal(value.revision,wanted.revision,"Eighth protection revision")
  assert.equal(value.authoritySHA256,wanted.appointment,"Human appointment pin")
  assert.equal(digest(authority),wanted.appointment,"unmodified Human source")
  assert.equal(value.baseline,wanted.inheritedSeventhCandidate)
  assert.equal(value.expectedAuthority,"expectations-v8.json")
  assert.equal(ids.size,wanted.records)
  assert.deepEqual(value.inheritedYellow,yellow,"every inherited YELLOW stays in custody")
  assert.deepEqual(value.requirements.map(row=>row.id),Object.keys(wanted.requiredSections),"incomplete protection chain")
  for (const row of value.requirements) {
    const context = row.id+" · "
    assert.equal(row.appointmentingSection,wanted.requiredSections[row.id],context+"governing section")
    const [first,last=first] = row.appointmentingSection.split("–")
    assert.ok(section.has(first) && section.has(last),context+"recognizable authority")
    const excerpt = sourceSections.slice(section.get(first).index,section.get(last).index+1).map(match=>match[2]).join("")
    assert.ok(excerpt.includes(row.authorityWords),context+"exact source words")
    assert.ok(row.invariants.length && row.invariants.every(id=>ids.has(id)),context+"stable inherited identities")
    assert.ok(row.operativeSources.length,context+"operative owner")
    for (const path of row.operativeSources) assert.ok(read(path).length,context+"operative source "+path)
    for (const field of ["maintainedInscriptioning","independent","positive","negative","openEvidence"])
      assert.ok(row[field].trim(),context+field)
    assert.ok(row.consumers.length && row.consumers.every(item=>item.trim()),context+"actual consuming surface")
    assert.ok(row.gates.length && row.gates.every(gate=>approvedGates.has(gate)),context+"continuing mandatory Gate")
    assert.ok(["ESTABLISHED","BOUNDED PRETEND","PROPOSED","YELLOW","HELD","NOT APPLICABLE"].includes(row.disposition),
      context+"explicit evidence scope")
  }
  assert.equal(canonical.length,27)
  for (const term of canonical) {
    assert.ok(reading.includes(term),"standing morphology · "+term)
    assert.ok(maintained.includes(term),"maintained morphology · "+term)
  }
  assert.ok(maintained.includes("THE PROJECTIONING CROSS STANDS AT TWO."),"current Cross wording")
}
verify(protection,rulers,laws)
const substitute = transform => {
  const copy = structuredClone(protection)
  transform(copy)
  return copy
}
assert.throws(()=>verify(substitute(copy=>copy.requirements.shift()),rulers,laws),/incomplete protection chain/)
assert.throws(()=>verify(substitute(copy=>copy.requirements[0].invariants=["CI-000"]),rulers,laws),/stable inherited identities/)
assert.throws(()=>verify(substitute(copy=>copy.requirements[0].authorityWords="invented inscription"),rulers,laws),/exact source words/)
assert.throws(()=>verify(substitute(copy=>copy.requirements[0].gates=["not-running"]),rulers,laws),/continuing mandatory Gate/)
assert.throws(()=>verify(substitute(copy=>copy.inheritedYellow.pop()),rulers,laws),/every inherited YELLOW/)
assert.throws(()=>verify(protection,rulers.replaceAll("THIS HERE APPROACHING LANDINGING",""),laws),/standing morphology/)
assert.throws(()=>verify(protection,rulers,laws.replaceAll("THE PROJECTIONING CROSS STANDS AT TWO.","THE PROJECTIONING CROSS STANDS AT FOUR.")),/current Cross wording/)
console.log("Eighth protection verified · 13 authority chains, 27 exact forms, protected continuing Gate and seven inherited YELLOW offices")
