import assert from "node:assert/strict"
import {readFileSync} from "node:fs"
import {createHash} from "node:crypto"

const read = path=>readFileSync(new URL(path,import.meta.url))
const json = path=>JSON.parse(read(path))
const digest = bytes=>createHash("sha256").update(bytes).digest("hex")
const wanted = json("expectations-v9.json")
const protection = json("ninth-protection-register.json")
const review = json("ninth-relationing-review.json")
const current = json("register.json")
const gates = new Set(json("round.json").verification)
const inheritedYellow = json("complete-inventory.json").absent.records.map(record=>record.id)
const governing = read(protection.authority)
const laws = read(protection.maintainedWording).toString()
const historical = read("../constitutional-operationings/developmental-inscriptionings.md").toString()
const sections = [...governing.toString().matchAll(/^## ([A-Z-]+) — .*\n([\s\S]*?)(?=^## [A-Z-]+ — |$(?![\s\S]))/gm)]
const sectionIndex = new Map(sections.map(([,id],i)=>[id,i]))
const identities = new Set(current.records.map(record=>record.id))
const firstWording = [
  "Standing up HERE,","OVER ACROSS FROM THERE,","FROM WITHIN HERE.",
  "Standing OVER ACROSS FROM HERE TOWARD THERE,","by way of the ZEROETH Bearinging,",
  "standing UP OVER ACROSS,","by way of standing up Habitationing.","FROM WITHIN THIS OUR CURRENT LOCAL MOMENT,",
].join("\n\n")
const secondWording = [
  "Now standing TOWARD some other discrete piece of Time,","where THERE now stands TOWARD HERE,",
  "FROM OVER ACROSS,","FROM WITHIN HERE,",
].join("\n\n")

function verifyProtectedRecord(value) {
  assert.equal(value.revision,wanted.revision)
  assert.equal(value.baseline,wanted.inheritedEighthCandidate)
  assert.equal(value.authoritySHA256,wanted.appointment)
  assert.equal(digest(governing),wanted.appointment,"exact Human authority")
  assert.equal(identities.size,wanted.records)
  assert.deepEqual(value.inheritedYellow,inheritedYellow,"all seven inherited YELLOW offices")
  assert.deepEqual(value.requirements.map(item=>item.id),Object.keys(wanted.requiredSections),"complete Ninth protection chain")
  for (const row of value.requirements) {
    const id = row.id+" · "
    assert.equal(row.appointmentingSection,wanted.requiredSections[row.id],id+"governing section")
    const [first,last=first] = row.appointmentingSection.split("–")
    const section = sections.slice(sectionIndex.get(first),sectionIndex.get(last)+1).map(parts=>parts[2]).join("")
    assert.ok(section.includes(row.authorityWords),id+"authority words")
    assert.ok(row.invariants.length && row.invariants.every(key=>identities.has(key)),id+"stable inherited identities")
    assert.ok(row.operativeSources.length && row.operativeSources.every(path=>read(path).length),id+"operative source")
    for (const key of ["maintainedInscriptioning","independent","positive","negative","openEvidence"])
      assert.ok(row[key].trim(),id+key)
    assert.ok(row.consumers.length && row.consumers.every(consumer=>consumer.trim()),id+"actual consuming route")
    assert.ok(row.gates.length && row.gates.every(gate=>gates.has(gate)),id+"continuing mandatory Gate")
    assert.ok(["ESTABLISHED","BOUNDED PRETEND","PROPOSED","YELLOW","HELD","NOT APPLICABLE"].includes(row.disposition),id+"evidence disposition")
  }
}
function verifyDirectedReview(value) {
  assert.equal(value.baseline,wanted.inheritedEighthCandidate)
  for (const [path,expected] of Object.entries(value.sourceSHA256))
    assert.equal(digest(read(path)),expected,"inherited directed source "+path)
  const source = json(value.ledger)
  assert.equal(source.thingRecords.length,207)
  const directed = source.directedRelationRecords.map(row=>row.id).sort()
  assert.equal(directed.length,value.sourceCount)
  assert.equal(value.sourceCount,57)
  const covered = value.families.flatMap(group=>group.ids).sort()
  assert.deepEqual(covered,directed,"every directed relation requires one scoped disposition")
  for (const family of value.families)
    for (const key of ["office","consumer","standing","openEvidence"]) assert.ok(family[key].trim(),family.id+" · "+key)
}
function verifyInscriptionings(source,currentLaws) {
  for (const text of [firstWording,secondWording]) {
    assert.ok(source.includes(text),"preserve the exact originating ZEROETH Inscriptioning")
    const quoted = text.split("\n").map(line=>line ? "> "+line : ">").join("\n")
    assert.ok(currentLaws.includes(quoted),"maintained ZEROETH Inscriptioning")
  }
  for (const phrase of ["THE PROJECTIONING CROSS STANDS AT TWO.","THE POCKETING IS THE TUBE.","THE TUBE IS THE POCKETING.",
    "THE ROAD MATERIAL STANDING DOWN FOR THIS ONE DISCRETE TURN IS DIAGONAL B.","THIS ONE NEVER-ENDING BOBBINING STRINGING THING IS THE COB."])
    assert.ok(currentLaws.includes(phrase),phrase)
}
verifyProtectedRecord(protection)
verifyDirectedReview(review)
verifyInscriptionings(historical,laws)
let candidate = structuredClone(protection)
candidate.requirements.pop()
assert.throws(()=>verifyProtectedRecord(candidate),/complete Ninth protection chain/)
candidate = structuredClone(protection)
candidate.requirements[0].invariants = ["CI-000"]
assert.throws(()=>verifyProtectedRecord(candidate),/stable inherited identities/)
candidate = structuredClone(protection)
candidate.requirements[0].gates = ["unqualified"]
assert.throws(()=>verifyProtectedRecord(candidate),/continuing mandatory Gate/)
candidate = structuredClone(review)
candidate.families[0].ids.pop()
assert.throws(()=>verifyDirectedReview(candidate),/every directed relation/)
assert.throws(()=>verifyInscriptionings(historical.replace("by way of the ZEROETH Bearinging,","by way of the ZEROth Bearinging,"),laws),/exact originating ZEROETH/)
console.log("Ninth protection verified · 12 authority chains, exact ZEROETH wording and all 57 directed records accounted with individual source custody")
