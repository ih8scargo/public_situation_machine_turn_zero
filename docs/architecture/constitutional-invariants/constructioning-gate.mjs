import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {mkdtempSync,readFileSync,rmSync} from "node:fs"
import {tmpdir} from "node:os"
import {join,posix} from "node:path"
import {spawn, spawnSync} from "node:child_process"
import {once} from "node:events"
import {createInterface} from "node:readline"
import {fileURLToPath} from "node:url"
import {expectation, revision} from "./origin-registration.mjs"
import {pretendRevision} from "./pretend-registration.mjs"

// The adopted register uses current round receipts. Earlier checkouts retain their
// appointed historical entry point and witness code.
if (process.argv[3] !== "885e34efa6288e259414961ed10263298ea3e01a") {
  const {activeGate} = await import("./engineering-round.mjs")
  activeGate()
  process.exit(0)
}

const directory = "docs/architecture/constitutional-invariants/"
const atlas = "docs/architecture/inspectioning/one-working-machine/"
const steering = atlas + "engineering-storybooking/follow-the-material/steering/"
const cwd = fileURLToPath(new URL("../../../", import.meta.url))
const originalAudit = "f1d27a773471343bde78ad93faa342ae1ee287ec"
const originalExpectation = "1fdf152a8668f1a959206d2a98631b84a5e0ec9b0bd5660fe86169ccaa700afc"
const roundOneCheckpoint = "d56e75a2ca4cc4c9f365345055cd023e2435a9d5"
const secondHumanAppointment = "492cb7e7fbef61ec5e3a70481c9047a969c7fc96aed824f974beda9ad2836f51"
const secondReceipt = "cc82a3a316123b913d1452560fb44798d4bf8dcd821d1de6d15b026793dac858"
const roundTwoCheckpoint = "f337c85c1d1baeb7ea92b20c27a4dc103782259b"
const thirdRevision = "originating-relationings/3"
const thirdHumanAppointment = "b3a0f04edea282c29e0d6b963155eda3a94afa600847891068fad63991600363"
const thirdReceipt = "59626e61ca67ce576bb40bd97bb98f7f5825842f15dc594bd129298fa213b3c1"
const roundThreeCheckpoint = "885e34efa6288e259414961ed10263298ea3e01a"
const fourthRevision = "originating-relationings/4"
const fourthHumanAppointment = "a592591615b672ec55d3053b65bdf1973102c33e3f86b4f984063d88fe3c7c32"
const fourthReceipt = "ee4826ddca4101840d890b1ee7a12076e19f0647b5f8cec556a89682f88daf0b"
const fourthCandidate = "71027f19581b098c8e5f230976de9ceb93b031ab"
const fifthRevision = "originating-relationings/5"
const fifthReceipt = "561465ad72954fd9754cfceb5cd15659fdafdf1e4ab7bcb487ef92666118706e"
const fifthCandidate = "e235b004e9b5cbeac9932f1a6ee9f113282413f8"
const sixthRevision = "originating-relationings/6"
const sixthHumanAppointment = "f14e80a233daa801f99582e58dc7150d35c3ccce45cc37d8345e4d15b9b12c5b"
const sixthReceipt = "ce93299fa224eef51c86c28e8543aa460054d511117ac6c48a60f319325abc69"
const sixthCandidate = "565fa88419a94bfb15edb2111db9f97b54c1f3f1"
const seventhRevision = "originating-relationings/7"
const seventhHumanAppointment = "e880b544530ebe80be7a91062f0f24412abd800e221d84f959bd510bd25ae371"
const seventhReceipt = "473f9fe703da1f0ba6a363b8032bf9a26e3f4124ccc7506f9c772e6125ef7959"
const seventhCandidate = "f4913fae2b40c9b8b720b500b359734053bee7d3"
const eighthRevision = "originating-relationings/8"
const eighthHumanAppointment = "68f006cd63ee23155d62756cb6f0cd224422381b48b34788e969629aa69242f3"
const eighthReceipt = "ea887b1af8aef6b3e0d534603e22dc1dcf7ae238eb1fc9cf887af54743e7f276"
const eighthCandidate = "4d0738317bdd3875db2c9468a7b8a1238442677a"
const ninthRevision = "originating-relationings/9"
const ninthHumanAppointment = "efcc4d3ac565fee508fe476032a17cf787c6fbe81c71e14f222e21dbcc429d22"
const ninthReceipt = "8738b8eda02591c19d4b488715f5717b5aebf50dbac2c4624e9a7724cc2c98fc"
const ninthCandidate = "b60ecd085ee24e704ce25ad5482bafcc2cb7a4f3"
const tenthRevision = "originating-relationings/10"
const tenthReceipt = "83b65720745c21bcfd5b296f7a2b0fe71b179258cf5b6947126f5e023f6fe1b7"
const tenthCandidate = "fcbdeb70a81486c3ab4114d2e4eb767c571323a4"
const eleventhRevision = "originating-relationings/11"
const eleventhReceipt = "070c697162a81f5de4d7e9ed7c52da24a113441f923c46ee61584d879f1c3a93"
const eleventhCandidate = "25650d7375841c7dc54010e89cdffdff72828cb6"
const twelfthRevision = "originating-relationings/12"
const twelfthReceipt = "2dd7d659e8dd8e4590c728280ad24a25f515e11ad59486dc48cf7766fbf75e37"
const twelfthHumanAppointment = "1dd3bd2d3a21ec9843db7e266cc63b65c8f6b70066324de59ddb5e09520770e5"
const twelfthCandidate = "787be856957804af74a3c8da7da05d545326a966"
const thirteenthRevision = "originating-relationings/13"
const thirteenthReceipt = "42c62b61916e9b4e14468d1de8d435c161ad4308bc0cc657b75f78b7a6f7f45e"
const thirteenthAuthorities = [
  "726d923948300605f43f218bb179bc0ba732b48e4c499c9e20a9c219ddf8fb62",
  "da096228bbbf5388bce715b95ae139eb2333f4cdee0b5d5200263c459e23076f",
  "efebb56791be7d947a3233e569843e36eb221a423e5b260a70dc489c7f2127e7",
  "df1e64a85bdc3a8e2ae8f8b13f4831ca7de02c132eefe58e47f720f2fae4bfd0",
  "31483e1f6447008640a05463f92a81d3b35cf082f3617b6a89023e29b457107e",
]
const read = path => readFileSync(new URL(path,import.meta.url))
const json = path => JSON.parse(read(path))

function run(program, args, options = {}) {
  const result = spawnSync(program,args,{cwd,encoding:"utf8",...options})
  if (result.error) throw result.error
  return result
}
function git(...args) {
  const result = run("git",args)
  assert.equal(result.status,0,result.stderr)
  return result.stdout
}
const digest = input => createHash("sha256").update(input).digest("hex")
const round = json("round.json")
const mode = process.argv[2] ?? "preflight"
const requestedBase = process.argv[3] ?? round.governingMachineCheckpoint
const fountainSuccession = round.appointedRegister === thirteenthRevision
const vampSuccession = fountainSuccession || round.appointedRegister === twelfthRevision
const stagingSuccession = vampSuccession || round.appointedRegister === eleventhRevision
const applianceSuccession = stagingSuccession || round.appointedRegister === tenthRevision
const conjointSuccession = applianceSuccession || round.appointedRegister === ninthRevision
const fieldsideSuccession = conjointSuccession || round.appointedRegister === eighthRevision
const embodiedSuccession = fieldsideSuccession || round.appointedRegister === seventhRevision
const localSuccession = embodiedSuccession || round.appointedRegister === sixthRevision
const continuity = localSuccession || round.appointedRegister === fifthRevision
const ordinaryFurnishmenting = continuity || round.appointedRegister === fourthRevision
const governingLaws = ordinaryFurnishmenting || round.appointedRegister === thirdRevision
const successor = governingLaws || round.appointedRegister === pretendRevision
const protectedLegacy = ["expectations.json","verify-constitution.mjs","browser-constitution.mjs"]
const protectedSuccessor = ["expectations-v2.json","authority-succession.json","native-inscription.json","verify-pretend.mjs","browser-pretend.mjs","constructioning-gate.mjs"]

function samePrior(path) {
  assert.equal(git("diff","--name-only",requestedBase,"--",path),"","protected assurance mechanism changed: "+path)
}

function authoritativeRecords() {
  const priorAudit = JSON.parse(git("show",originalAudit+":"+directory+"register.json"))
  const current = json("register.json")
  const prior = run("git",["show",requestedBase+":"+directory+"expectations.json"])
  assert.equal(digest(read("expectations.json")),originalExpectation,"first independent expectation changed")
  if (prior.status !== 0) {
    assert.equal(requestedBase,originalAudit,"missing prior independent expectation")
    assert.equal(round.appointment,expectation.appointment,"bootstrap Human appointment mismatch")
    assert.equal(round.appointedRegister,revision)
    return priorAudit
  }
  for (const path of protectedLegacy) samePrior(directory+path)
  assert.ok(successor,"retain the appointed successor revision")
  const receipt=json("authority-succession.json")
  assert.equal(receipt.checkpoint,roundOneCheckpoint,"invalid appointing predecessor")
  assert.equal(receipt.authority,secondHumanAppointment,"unknown Human Appointmenting")
  assert.equal(digest(read("authority-succession.json")),secondReceipt,"independent succession receipt changed")
  assert.equal(digest(read("expectations-v2.json")),receipt.expectedSHA256["expectations-v2.json"],
    "independent successor expectation changed without Human appointment")
  assert.equal(digest(read("native-inscription.json")),receipt.expectedSHA256["native-inscription.json"],
    "independent native 25-letter registration changed")
  assert.equal(receipt.predecessor,revision)
  assert.equal(receipt.successor,pretendRevision)
  const recorded=JSON.parse(git("show",requestedBase+":"+directory+"register.json"))
  assert.deepEqual(current.records.slice(0,recorded.records.length),recorded.records,"inherited constitutional records changed")
  if (requestedBase===roundOneCheckpoint) {
    assert.equal(round.appointment,receipt.authority,"first successor requires its pinned exact Human appointment")
    assert.equal(current.records.length,138,"all 12 appointed successor laws must stand")
  } else if (governingLaws) {
    const appointment = json("authority-operationing-succession.json")
    assert.equal(digest(read("authority-operationing-succession.json")),thirdReceipt,"independent Operationing succession receipt changed")
    assert.equal(appointment.checkpoint,roundTwoCheckpoint)
    assert.equal(appointment.authority,thirdHumanAppointment)
    assert.equal(appointment.predecessor,pretendRevision)
    assert.equal(appointment.successor,thirdRevision)
    for (const [path,expected] of Object.entries(appointment.expectedSHA256))
      assert.equal(digest(read(path)),expected,"independent Operationing source or expectation changed: "+path)
    samePrior(".github/workflows/constitutional-gate.yml")
    for (const path of protectedSuccessor.filter(path=>!appointment.authorizedAssuranceEdits.includes(path)))
      samePrior(directory+path)
    if (requestedBase === roundTwoCheckpoint) {
      assert.equal(round.appointment,thirdHumanAppointment,"governing laws require their pinned exact Human Appointmenting")
      assert.deepEqual(current.records.slice(recorded.records.length).map(item=>item.id),json("expectations-v3.json").protectedRecords)
    } else if (ordinaryFurnishmenting) {
      const receipt = json("authority-furnishmenting-succession.json")
      assert.equal(digest(read("authority-furnishmenting-succession.json")),fourthReceipt,"independent Furnishmenting succession receipt changed")
      assert.equal(receipt.checkpoint,roundThreeCheckpoint)
      assert.equal(receipt.authority,fourthHumanAppointment)
      assert.equal(receipt.predecessor,thirdRevision)
      assert.equal(receipt.successor,fourthRevision)
      for (const [path,expected] of Object.entries(receipt.expectedSHA256))
        assert.equal(digest(read(path)),expected,"independent Furnishmenting source or expectation changed: "+path)
      for (const path of ["authority-operationing-succession.json","expectations-v3.json","verify-operationing.mjs","browser-ordinary-regarding.mjs"])
        samePrior(directory+path)
      if (continuity) {
        verifyContinuity(current)
      } else if (requestedBase===roundThreeCheckpoint) {
        assert.equal(round.appointment,receipt.authority,"Furnishmenting requires its pinned exact Human Appointmenting")
        assert.deepEqual(current.records.slice(recorded.records.length).map(item=>item.id),json("expectations-v4.json").newRecords)
      } else {
        for (const path of [...receipt.authorizedAssuranceEdits,"authority-furnishmenting-succession.json","expectations-v4.json",
          "verify-furnishmenting.mjs","browser-coming-aboard.mjs"]) samePrior(directory+path)
        assert.equal(current.records.length,recorded.records.length,"new constitutional demands require an authorized succession")
      }
    } else {
      for (const path of [...appointment.authorizedAssuranceEdits,"authority-operationing-succession.json","expectations-v3.json",
        "verify-operationing.mjs","browser-ordinary-regarding.mjs"]) samePrior(directory+path)
      assert.equal(current.records.length,recorded.records.length,"new constitutional demands require an authorized succession")
    }
  } else {
    for (const path of protectedSuccessor) samePrior(directory+path)
    samePrior(".github/workflows/constitutional-gate.yml")
    assert.equal(current.records.length,recorded.records.length,"new constitutional demands require an authorized succession")
  }
  return current
}

function verifyContinuity(current) {
  const receipt=json("authority-continuity-succession.json")
  const wanted=json("expectations-v5.json")
  assert.equal(digest(read("authority-continuity-succession.json")),fifthReceipt,"independent Fifth succession receipt changed")
  assert.equal(receipt.governing,roundThreeCheckpoint)
  assert.equal(requestedBase,receipt.governing,"reconcile any newly admitted Engineering predecessor")
  assert.equal(receipt.inheritedCandidate,fourthCandidate)
  assert.equal(round.inheritedCandidate,fourthCandidate)
  assert.equal(receipt.predecessor,fourthRevision)
  assert.equal(receipt.successor,fifthRevision)
  if (!localSuccession) assert.equal(round.appointment,receipt.authority)
  assert.equal(wanted.appointment,receipt.authority)
  git("merge-base","--is-ancestor",fourthCandidate,"HEAD")
  for (const [path,expected] of Object.entries(receipt.expectedSHA256))
    assert.equal(digest(read(path)),expected,"independent Fifth source or expectation changed: "+path)
  const prior=JSON.parse(git("show",fourthCandidate+":"+directory+"register.json"))
  assert.deepEqual(current.records,prior.records,"inherited Fourth records and stable identities changed")
  assert.deepEqual(current.roundFiveCoverage.authorizedDependencyAdditions,wanted.refinements)
  for (const file of ["browser-coming-aboard.mjs","verify-furnishmenting.mjs"])
    assert.equal(git("diff","--name-only",fourthCandidate,"--",directory+file),"","protected Fourth witness changed: "+file)
  if (localSuccession) verifyLocalSuccession(current)
}

function verifyLocalSuccession(current) {
  const receipt = json("authority-local-succession.json")
  const wanted = json("expectations-v6.json")
  assert.equal(digest(read("authority-local-succession.json")),sixthReceipt,"independent Sixth succession receipt changed")
  assert.equal(requestedBase,receipt.governing,"reconcile any newly admitted Engineering predecessor")
  assert.equal(round.inheritedFifthCandidate,fifthCandidate)
  assert.equal(receipt.inheritedFifthCandidate,fifthCandidate)
  assert.equal(wanted.inheritedFifthCandidate,fifthCandidate)
  assert.equal(receipt.predecessor,fifthRevision)
  assert.equal(receipt.successor,sixthRevision)
  assert.equal(wanted.revision,sixthRevision)
  if (!embodiedSuccession) assert.equal(round.appointment,sixthHumanAppointment)
  assert.equal(receipt.authority,sixthHumanAppointment)
  assert.equal(wanted.appointment,sixthHumanAppointment)
  git("merge-base","--is-ancestor",fifthCandidate,"HEAD")
  for (const [path,expected] of Object.entries(receipt.expectedSHA256))
    assert.equal(digest(read(path)),expected,"independent Sixth source or expectation changed: "+path)
  const prior = JSON.parse(git("show",fifthCandidate+":"+directory+"register.json"))
  const priorRound = JSON.parse(git("show",fifthCandidate+":"+directory+"round.json"))
  const {roundSixCoverage,roundSevenCoverage,roundEightCoverage,roundNineCoverage,roundTenCoverage,roundElevenCoverage,roundTwelveCoverage,roundThirteenCoverage,...inherited} = current
  assert.deepEqual(inherited,prior,"inherited Fifth register, records or stable identities changed")
  if (!embodiedSuccession) {
    assert.equal(roundSevenCoverage,undefined,"unexpected successor coverage without Human authority")
    assert.equal(roundEightCoverage,undefined,"unexpected Fieldside coverage without Human authority")
    assert.equal(roundNineCoverage,undefined,"unexpected conjoint coverage without Human authority")
    assert.deepEqual(round.allowedPaths,priorRound.allowedPaths,"candidate publication path scope changed")
  }
  assert.equal(inherited.records.length,wanted.records)
  assert.equal(roundSixCoverage.register,sixthRevision)
  assert.equal(receipt.expectedSHA256[roundSixCoverage.appointment],sixthHumanAppointment)
  assert.deepEqual(roundSixCoverage.authorizedDependencyAdditions,wanted.refinements)
  assert.deepEqual(roundSixCoverage.scopedSuccessor,wanted.scopedSuccessor)
  assert.ok(read(wanted.scopedSuccessor.historicalFile).includes(wanted.scopedSuccessor.historicalAssertion),
    "historical TERM-only Footing assertion missing")
  assert.deepEqual(roundSixCoverage.engineeringWitnesses,wanted.mandatoryWitnesses)
  if (!embodiedSuccession) assert.deepEqual(round.affectedInvariants,Object.keys(wanted.refinements))
  for (const witness of wanted.mandatoryWitnesses)
    assert.ok(round.verification.includes(witness),"mandatory Sixth witness removed: "+witness)
  if (embodiedSuccession) verifyEmbodiedSuccession(current,roundSevenCoverage)
}

function verifyEmbodiedSuccession(current,coverage) {
  const receipt = json("authority-embodied-succession.json")
  const wanted = json("expectations-v7.json")
  assert.equal(digest(read("authority-embodied-succession.json")),seventhReceipt,"independent Seventh succession receipt changed")
  assert.equal(requestedBase,receipt.governing,"reconcile any newly admitted Engineering predecessor")
  assert.equal(round.inheritedSixthCandidate,sixthCandidate)
  assert.equal(receipt.inheritedSixthCandidate,sixthCandidate)
  assert.equal(wanted.inheritedSixthCandidate,sixthCandidate)
  assert.equal(receipt.predecessor,sixthRevision)
  assert.equal(receipt.successor,seventhRevision)
  assert.equal(wanted.revision,seventhRevision)
  if (!fieldsideSuccession) assert.equal(round.appointment,seventhHumanAppointment)
  assert.equal(receipt.authority,seventhHumanAppointment)
  assert.equal(wanted.appointment,seventhHumanAppointment)
  git("merge-base","--is-ancestor",sixthCandidate,"HEAD")
  for (const [path,expected] of Object.entries(receipt.expectedSHA256))
    assert.equal(digest(read(path)),expected,"independent Seventh source or expectation changed: "+path)
  const prior = JSON.parse(git("show",sixthCandidate+":"+directory+"register.json"))
  const {roundSevenCoverage,roundEightCoverage,roundNineCoverage,roundTenCoverage,roundElevenCoverage,roundTwelveCoverage,roundThirteenCoverage,...inherited} = current
  assert.deepEqual(inherited,prior,"inherited Sixth register, records and stable identities changed")
  const priorRound = JSON.parse(git("show",sixthCandidate+":"+directory+"round.json"))
  if (!fieldsideSuccession) {
    assert.equal(roundEightCoverage,undefined,"unexpected Fieldside coverage without Human authority")
    assert.equal(roundNineCoverage,undefined,"unexpected conjoint coverage without Human authority")
    assert.deepEqual(round.allowedPaths,[...priorRound.allowedPaths,...wanted.authorizedAdditionalPaths],
      "candidate publication path scope changed")
    assert.deepEqual(round.affectedInvariants,Object.keys(wanted.refinements))
  }
  assert.equal(git("rev-parse",sixthCandidate+":test/public_situation_machine_turn_zero/coming_aboard_appliance_test.exs").trim(),
    "4c2008dea7cc676c3f05497e18eb7282449ac080","historical inaugural ONE witness must remain retrievable")
  assert.equal(current.records.length,wanted.records)
  assert.equal(coverage.register,seventhRevision)
  assert.equal(receipt.expectedSHA256[coverage.appointment],seventhHumanAppointment)
  assert.ok(receipt.expectedSHA256[coverage.protectionRegister],"unregistered Seventh Protection Register")
  assert.deepEqual(coverage.authorizedDependencyAdditions,wanted.refinements)
  assert.deepEqual(coverage.authorizedCorrections,wanted.authorizedCorrections)
  assert.deepEqual(coverage.engineeringWitnesses,wanted.mandatoryWitnesses)
  for (const witness of wanted.mandatoryWitnesses)
    assert.ok(round.verification.includes(witness),"mandatory Seventh witness removed: "+witness)
  if (fieldsideSuccession) verifyFieldsideSuccession(current,roundEightCoverage)
}

function verifyFieldsideSuccession(current,coverage) {
  const receipt = json("authority-fieldside-succession.json")
  const wanted = json("expectations-v8.json")
  assert.equal(digest(read("authority-fieldside-succession.json")),eighthReceipt,"independent Eighth succession receipt changed")
  assert.equal(requestedBase,receipt.governing,"reconcile any newly admitted Engineering predecessor")
  assert.equal(round.inheritedSeventhCandidate,seventhCandidate)
  assert.equal(receipt.inheritedSeventhCandidate,seventhCandidate)
  assert.equal(wanted.inheritedSeventhCandidate,seventhCandidate)
  assert.equal(receipt.predecessor,seventhRevision)
  assert.equal(receipt.successor,eighthRevision)
  assert.equal(wanted.revision,eighthRevision)
  if (!conjointSuccession) assert.equal(round.appointment,eighthHumanAppointment)
  assert.equal(receipt.authority,eighthHumanAppointment)
  assert.equal(wanted.appointment,eighthHumanAppointment)
  git("merge-base","--is-ancestor",seventhCandidate,"HEAD")
  for (const [path,expected] of Object.entries(receipt.expectedSHA256))
    assert.equal(digest(read(path)),expected,"independent Eighth source or expectation changed: "+path)
  const prior = JSON.parse(git("show",seventhCandidate+":"+directory+"register.json"))
  const {roundEightCoverage,roundNineCoverage,roundTenCoverage,roundElevenCoverage,roundTwelveCoverage,roundThirteenCoverage,...inherited} = current
  assert.deepEqual(inherited,prior,"inherited Seventh register, records and stable identities changed")
  const priorRound = JSON.parse(git("show",seventhCandidate+":"+directory+"round.json"))
  if (!conjointSuccession) {
    assert.equal(roundNineCoverage,undefined,"unexpected conjoint coverage without Human authority")
    assert.deepEqual(round.allowedPaths,[...priorRound.allowedPaths,...wanted.authorizedAdditionalPaths],
      "candidate publication path scope changed")
    assert.deepEqual(round.affectedInvariants,Object.keys(wanted.refinements))
  }
  verifySourceInventory("eighth-changed-sources.json",seventhCandidate,conjointSuccession ? eighthCandidate : null)
  assert.equal(current.records.length,wanted.records)
  assert.equal(coverage.register,eighthRevision)
  assert.equal(receipt.expectedSHA256[coverage.appointment],eighthHumanAppointment)
  assert.ok(receipt.expectedSHA256[coverage.protectionRegister],"unregistered Eighth Protection Register")
  assert.deepEqual(coverage.authorizedDependencyAdditions,wanted.refinements)
  assert.deepEqual(coverage.authorizedCorrections,wanted.authorizedCorrections)
  assert.deepEqual(coverage.engineeringWitnesses,wanted.mandatoryWitnesses)
  for (const witness of wanted.mandatoryWitnesses)
    assert.ok(round.verification.includes(witness),"mandatory Eighth witness removed: "+witness)
  if (conjointSuccession) verifyConjointSuccession(current,roundNineCoverage)
}

function verifySourceInventory(file,comparison,target = null) {
  const sourceInventory = json(file)
  assert.equal(sourceInventory.comparison,comparison)
  const references = target ? [comparison,target] : [comparison]
  const priorDiff = git("diff","--name-status","--no-renames",...references,"--").trim().split("\n").filter(Boolean)
  const newPaths = target ? [] : git("ls-files","--others","--exclude-standard").trim().split("\n").filter(Boolean)
  assert.deepEqual([...priorDiff,...newPaths.map(path=>"A\t"+path)].sort(),
    sourceInventory.sources.map(({status,path})=>status+"\t"+path).sort(),"changed-source inventory differs from the candidate: "+file)
}

function verifyConjointSuccession(current,coverage) {
  const receipt = json("authority-conjoint-succession.json")
  const wanted = json("expectations-v9.json")
  assert.equal(digest(read("authority-conjoint-succession.json")),ninthReceipt,"independent Ninth succession receipt changed")
  assert.equal(requestedBase,receipt.governing,"reconcile any newly admitted Engineering predecessor")
  assert.equal(round.inheritedEighthCandidate,eighthCandidate)
  assert.equal(receipt.inheritedEighthCandidate,eighthCandidate)
  assert.equal(wanted.inheritedEighthCandidate,eighthCandidate)
  assert.equal(receipt.predecessor,eighthRevision)
  assert.equal(receipt.successor,ninthRevision)
  assert.equal(wanted.revision,ninthRevision)
  if (!applianceSuccession) assert.equal(round.appointment,ninthHumanAppointment)
  assert.equal(receipt.authority,ninthHumanAppointment)
  assert.equal(wanted.appointment,ninthHumanAppointment)
  git("merge-base","--is-ancestor",eighthCandidate,"HEAD")
  for (const [path,expected] of Object.entries(receipt.expectedSHA256))
    assert.equal(digest(read(path)),expected,"independent Ninth source or expectation changed: "+path)
  const prior = JSON.parse(git("show",eighthCandidate+":"+directory+"register.json"))
  const {roundNineCoverage,roundTenCoverage,roundElevenCoverage,roundTwelveCoverage,roundThirteenCoverage,...inherited} = current
  assert.deepEqual(inherited,prior,"inherited Eighth register, records and stable identities changed")
  const priorRound = JSON.parse(git("show",eighthCandidate+":"+directory+"round.json"))
  if (!applianceSuccession) {
    assert.equal(roundTenCoverage,undefined,"unexpected appliance coverage without Human authority")
    assert.deepEqual(round.allowedPaths,[...priorRound.allowedPaths,...wanted.authorizedAdditionalPaths],
      "candidate publication path scope changed")
    assert.deepEqual(round.affectedInvariants,Object.keys(wanted.refinements))
  }
  verifySourceInventory("ninth-changed-sources.json",eighthCandidate,applianceSuccession ? ninthCandidate : null)
  assert.equal(current.records.length,wanted.records)
  assert.equal(coverage.register,ninthRevision)
  assert.equal(receipt.expectedSHA256[coverage.appointment],ninthHumanAppointment)
  assert.ok(receipt.expectedSHA256[coverage.protectionRegister],"unregistered Ninth Protection Register")
  assert.ok(receipt.expectedSHA256[coverage.directedReview],"unregistered Ninth directed review")
  assert.deepEqual(coverage.authorizedDependencyAdditions,wanted.refinements)
  assert.deepEqual(coverage.authorizedCorrections,wanted.authorizedCorrections)
  assert.deepEqual(coverage.engineeringWitnesses,wanted.mandatoryWitnesses)
  for (const witness of wanted.mandatoryWitnesses)
    assert.ok(round.verification.includes(witness),"mandatory Ninth witness removed: "+witness)
  if (applianceSuccession) verifyApplianceSuccession(current,roundTenCoverage)
}

function verifyApplianceSuccession(current,coverage) {
  const receipt = json("authority-appliance-succession.json")
  const wanted = json("expectations-v10.json")
  assert.equal(digest(read("authority-appliance-succession.json")),tenthReceipt,"independent Tenth succession receipt changed")
  assert.equal(requestedBase,receipt.governing,"reconcile any newly admitted Engineering predecessor")
  assert.equal(round.inheritedNinthCandidate,ninthCandidate)
  assert.equal(receipt.inheritedNinthCandidate,ninthCandidate)
  assert.equal(wanted.inheritedNinthCandidate,ninthCandidate)
  assert.equal(receipt.predecessor,ninthRevision)
  assert.equal(receipt.successor,tenthRevision)
  assert.equal(wanted.revision,tenthRevision)
  if (!stagingSuccession) assert.equal(round.appointment,receipt.expectedSHA256[wanted.appointment])
  git("merge-base","--is-ancestor",ninthCandidate,"HEAD")
  for (const [path,expected] of Object.entries(receipt.expectedSHA256)) {
    const bytes = stagingSuccession ? gitBytes(tenthCandidate,posix.normalize(directory+path)) : read(path)
    assert.equal(digest(bytes),expected,"independent Tenth source or expectation changed: "+path)
  }
  const prior = JSON.parse(git("show",ninthCandidate+":"+directory+"register.json"))
  const {roundTenCoverage,roundElevenCoverage,roundTwelveCoverage,roundThirteenCoverage,...inherited} = current
  assert.deepEqual(inherited,prior,"inherited Ninth register, records and stable identities changed")
  assert.equal(current.records.length,wanted.records)
  assert.equal(coverage.register,tenthRevision)
  assert.equal(coverage.appointment,wanted.appointment)
  assert.equal(coverage.protectionRegister,wanted.protectionRegister)
  assert.deepEqual(coverage.engineeringWitnesses,wanted.mandatoryWitnesses)
  const priorRound = JSON.parse(git("show",ninthCandidate+":"+directory+"round.json"))
  if (!stagingSuccession) {
    assert.equal(roundElevenCoverage,undefined,"unexpected Staging coverage without Human authority")
    assert.deepEqual(round.allowedPaths,[...priorRound.allowedPaths,...wanted.authorizedAdditionalPaths],
      "Tenth publication path scope changed")
  }
  assert.deepEqual(round.affectedInvariants,priorRound.affectedInvariants,"inherited dependency closure changed")
  for (const witness of wanted.mandatoryWitnesses)
    assert.ok(round.verification.includes(witness),"mandatory Tenth witness removed: "+witness)
  verifySourceInventory("tenth-changed-sources.json",ninthCandidate,stagingSuccession ? tenthCandidate : null)
  if (stagingSuccession) verifyStagingSuccession(current,roundElevenCoverage)
}

function gitBytes(commit,path) {
  const result = run("git",["show",commit+":"+path],{encoding:null,maxBuffer:32*1024*1024})
  assert.equal(result.status,0,String(result.stderr))
  return result.stdout
}

function verifyStagingSuccession(current,coverage) {
  const receipt = json("authority-staging-succession.json")
  const wanted = json("expectations-v11.json")
  assert.equal(digest(read("authority-staging-succession.json")),eleventhReceipt,"independent Eleventh succession receipt changed")
  assert.equal(receipt.governing,requestedBase,"exact governing comparison")
  assert.equal(receipt.inheritedTenthCandidate,tenthCandidate)
  assert.equal(round.inheritedTenthCandidate,tenthCandidate)
  assert.equal(wanted.inheritedTenthCandidate,tenthCandidate)
  assert.equal(receipt.predecessor,tenthRevision)
  assert.equal(receipt.successor,eleventhRevision)
  assert.equal(wanted.revision,eleventhRevision)
  const eleventhRound = vampSuccession ? jsonAt(eleventhCandidate,"round.json") : round
  assert.equal(eleventhRound.appointment,receipt.expectedSHA256[wanted.appointment])
  assert.equal(eleventhRound.correctiveAddendum,receipt.expectedSHA256[wanted.addendum])
  git("merge-base","--is-ancestor",tenthCandidate,"HEAD")
  for (const [path,expected] of Object.entries(receipt.expectedSHA256)) {
    const bytes = vampSuccession ? gitBytes(eleventhCandidate,posix.normalize(directory+path)) : read(path)
    assert.equal(digest(bytes),expected,"independent Eleventh source or expectation changed: "+path)
  }

  const prior = JSON.parse(git("show",tenthCandidate+":"+directory+"register.json"))
  const {roundElevenCoverage,roundTwelveCoverage,roundThirteenCoverage,...inherited} = current
  assert.deepEqual(inherited,prior,"inherited register, records and stable identities changed")
  assert.equal(current.records.length,wanted.records)
  assert.equal(coverage.register,eleventhRevision)
  assert.equal(coverage.appointment,wanted.appointment)
  assert.equal(coverage.addendum,wanted.addendum)
  assert.equal(coverage.protectionRegister,wanted.protectionRegister)
  assert.deepEqual(coverage.engineeringWitnesses,wanted.mandatoryWitnesses)
  assert.deepEqual(coverage.applianceReferences,wanted.applianceReferences)
  const priorRound = JSON.parse(git("show",tenthCandidate+":"+directory+"round.json"))
  assert.deepEqual(eleventhRound.allowedPaths,[...priorRound.allowedPaths,...wanted.authorizedAdditionalPaths],
    "Eleventh publication path scope changed")
  for (const witness of wanted.mandatoryWitnesses)
    assert.ok(round.verification.includes(witness),"mandatory Eleventh witness removed: "+witness)
  verifySourceInventory("eleventh-changed-sources.json",tenthCandidate,vampSuccession ? eleventhCandidate : null)
  if (vampSuccession) verifyVampSuccession(current,roundTwelveCoverage)
}

function jsonAt(commit,file) {
  return JSON.parse(gitBytes(commit,directory+file))
}

function verifyVampSuccession(current,coverage) {
  const receipt = json("authority-vamp-succession.json")
  const wanted = json("expectations-v12.json")
  assert.equal(digest(read("authority-vamp-succession.json")),twelfthReceipt,"independent Twelfth receipt changed")
  assert.equal(receipt.governing,requestedBase,"exact governing comparison")
  assert.equal(receipt.inheritedEleventhCandidate,eleventhCandidate)
  assert.equal(round.inheritedEleventhCandidate,eleventhCandidate)
  assert.equal(wanted.inheritedEleventhCandidate,eleventhCandidate)
  assert.equal(receipt.predecessor,eleventhRevision)
  assert.equal(receipt.successor,twelfthRevision)
  assert.equal(wanted.revision,twelfthRevision)
  const twelfthRound = fountainSuccession ? jsonAt(twelfthCandidate,"round.json") : round
  assert.equal(twelfthRound.appointment,twelfthHumanAppointment)
  assert.equal(receipt.expectedSHA256[wanted.appointment],twelfthHumanAppointment)
  git("merge-base","--is-ancestor",eleventhCandidate,"HEAD")
  for (const [path,expected] of Object.entries(receipt.expectedSHA256)) {
    const bytes = fountainSuccession ? gitBytes(twelfthCandidate,posix.normalize(directory+path)) : read(path)
    assert.equal(digest(bytes),expected,"independent Twelfth source or expectation changed: "+path)
  }

  const {roundTwelveCoverage,roundThirteenCoverage,...inherited} = current
  assert.deepEqual(inherited,jsonAt(eleventhCandidate,"register.json"),"inherited Eleventh records and identities changed")
  assert.equal(current.records.length,wanted.records)
  assert.deepEqual(coverage,{
    register:twelfthRevision,
    appointment:wanted.appointment,
    protectionRegister:wanted.protectionRegister,
    references:wanted.references,
    engineeringWitnesses:wanted.mandatoryWitnesses,
  })
  const previous = jsonAt(eleventhCandidate,"round.json")
  assert.deepEqual(round.affectedInvariants,previous.affectedInvariants,"inherited dependency closure changed")
  assert.deepEqual(twelfthRound.allowedPaths,[...previous.allowedPaths,...wanted.authorizedAdditionalPaths],
    "Twelfth publication path scope changed")
  for (const witness of wanted.mandatoryWitnesses)
    assert.ok(round.verification.includes(witness),"mandatory Twelfth witness removed: "+witness)
  verifySourceInventory("twelfth-changed-sources.json",eleventhCandidate,fountainSuccession ? twelfthCandidate : null)
  if (fountainSuccession) verifyFountainSuccession(current,roundThirteenCoverage)
}

function verifyFountainSuccession(current,coverage) {
  const receipt = json("authority-fountain-succession.json")
  const wanted = json("expectations-v13.json")
  assert.equal(digest(read("authority-fountain-succession.json")),thirteenthReceipt,"independent Thirteenth receipt changed")
  assert.equal(receipt.governing,requestedBase,"exact governing comparison")
  assert.equal(receipt.inheritedTwelfthCandidate,twelfthCandidate)
  assert.equal(round.inheritedTwelfthCandidate,twelfthCandidate)
  assert.equal(wanted.inheritedTwelfthCandidate,twelfthCandidate)
  assert.equal(receipt.predecessor,twelfthRevision)
  assert.equal(receipt.successor,thirteenthRevision)
  assert.equal(wanted.revision,thirteenthRevision)
  assert.deepEqual([round.appointment,...round.thirteenthAddenda],thirteenthAuthorities)
  assert.deepEqual(wanted.authorities.map(path=>receipt.expectedSHA256[path]),thirteenthAuthorities)
  git("merge-base","--is-ancestor",twelfthCandidate,"HEAD")
  for (const [path,expected] of Object.entries(receipt.expectedSHA256))
    assert.equal(digest(read(path)),expected,"independent Thirteenth source or expectation changed: "+path)

  const {roundThirteenCoverage,...inherited} = current
  assert.deepEqual(inherited,jsonAt(twelfthCandidate,"register.json"),"inherited Twelfth records and identities changed")
  assert.equal(current.records.length,wanted.records)
  assert.deepEqual(coverage,{
    register:thirteenthRevision,
    authorities:wanted.authorities,
    protectionRegister:wanted.protectionRegister,
    references:wanted.references,
    engineeringWitnesses:wanted.mandatoryWitnesses,
  })
  const previous = jsonAt(twelfthCandidate,"round.json")
  assert.deepEqual(round.affectedInvariants,previous.affectedInvariants,"inherited dependency closure changed")
  assert.deepEqual(round.allowedPaths,[...previous.allowedPaths,...wanted.authorizedAdditionalPaths],
    "Thirteenth publication path scope changed")
  for (const witness of wanted.mandatoryWitnesses)
    assert.ok(round.verification.includes(witness),"mandatory Thirteenth witness removed: "+witness)
  verifySourceInventory("thirteenth-changed-sources.json",twelfthCandidate)
}

function preflight() {
  assert.ok(["preflight","local","browser","phoenix","postflight"].includes(mode),"Choose the applicable Constructioning gate")
  assert.match(requestedBase,/^[a-f0-9]{40}$/,"an exact governing Machine checkpoint is required")
  assert.equal(requestedBase,round.governingMachineCheckpoint,"the pre-Round declaration must identify the actual governing Machine checkpoint")
  git("merge-base","--is-ancestor",requestedBase,"HEAD")
  if (run("git",["merge-base","--is-ancestor",fifthCandidate,"HEAD"]).status === 0)
    assert.ok(localSuccession,"retain the appointed Sixth successor revision")
  if (run("git",["merge-base","--is-ancestor",sixthCandidate,"HEAD"]).status === 0)
    assert.ok(embodiedSuccession,"retain the appointed Seventh successor revision")
  if (run("git",["merge-base","--is-ancestor",seventhCandidate,"HEAD"]).status === 0)
    assert.ok(fieldsideSuccession,"retain the appointed Eighth successor revision")
  if (run("git",["merge-base","--is-ancestor",eighthCandidate,"HEAD"]).status === 0)
    assert.ok(conjointSuccession,"retain the appointed Ninth successor revision")
  if (run("git",["merge-base","--is-ancestor",ninthCandidate,"HEAD"]).status === 0)
    assert.ok(applianceSuccession,"retain the appointed Tenth successor revision")
  if (run("git",["merge-base","--is-ancestor",tenthCandidate,"HEAD"]).status === 0)
    assert.ok(stagingSuccession,"retain the appointed Eleventh successor revision")
  if (run("git",["merge-base","--is-ancestor",eleventhCandidate,"HEAD"]).status === 0)
    assert.ok(vampSuccession,"retain the appointed Twelfth successor revision")
  if (run("git",["merge-base","--is-ancestor",twelfthCandidate,"HEAD"]).status === 0)
    assert.ok(fountainSuccession,"retain the appointed Thirteenth successor revision")
  assert.match(round.appointment,/^[a-f0-9]{64}$/,"pinned Human authority required")
  assert.equal(expectation.predecessor,originalAudit,"appointing predecessor must be retained")
  const recorded=authoritativeRecords()
  const invariant = new Map(recorded.records.map(item=>[item.id,item]))
  const frontier = [...round.affectedInvariants]
  assert.ok(frontier.length > 0,"affected CI identities required")
  const closure = new Set()
  while (frontier.length) {
    const id = frontier.pop()
    const item = invariant.get(id)
    assert.ok(item,"unregistered originating dependency "+id)
    if (closure.has(id)) continue
    closure.add(id)
    frontier.push(...item.supportingThings)
    if (continuity) frontier.push(...(recorded.roundFiveCoverage.authorizedDependencyAdditions[id] ?? []))
    if (localSuccession) frontier.push(...(recorded.roundSixCoverage.authorizedDependencyAdditions[id] ?? []))
    if (embodiedSuccession) frontier.push(...(recorded.roundSevenCoverage.authorizedDependencyAdditions[id] ?? []))
    if (fieldsideSuccession) frontier.push(...(recorded.roundEightCoverage.authorizedDependencyAdditions[id] ?? []))
    if (conjointSuccession) frontier.push(...(recorded.roundNineCoverage.authorizedDependencyAdditions[id] ?? []))
  }
  assert.deepEqual([...closure].sort(),round.dependencyClosure,"missing inherited dependency closure")
  const movements = new Set(JSON.parse(git("show",originalAudit+":"+directory+"movements.json")).movements.map(item=>item.id))
  assert.ok(round.movementLaws.length && round.movementLaws.every(id=>movements.has(id)),"unaccounted architectural movement")
  for (const key of ["earlierIdentities","consumingRoutes","fitments"]) assert.ok(round[key].length,"missing "+key)
  assert.ok(round.scope.trim() && Array.isArray(round.departures) && round.departures.length === 0,
    "declared departure requires separately registered Human Appointmenting")
  for (const test of ["preflight","numerical","ordinary-desktop-touch","consumer-mutations","inherited-material","postflight"]) {
    assert.ok(round.verification.includes(test),"mandatory witness removed: "+test)
  }
  if (successor) {
    for (const witness of ["pretend-composition","pretend-actual-consumer"]) {
      assert.ok(round.verification.includes(witness),"mandatory successor witness removed: "+witness)
    }
  }
  if (governingLaws) {
    for (const witness of ["operationing-laws","ordinary-regarding-refusals"]) {
      assert.ok(round.verification.includes(witness),"mandatory governing law witness removed: "+witness)
    }
  }
  if (ordinaryFurnishmenting) {
    for (const witness of ["furnishmenting-laws","ordinary-coming-aboard"])
      assert.ok(round.verification.includes(witness),"mandatory Furnishmenting witness removed: "+witness)
  }
  if (continuity)
    for (const witness of ["fifth-signed-assembly-and-material","fifth-ordinary-continuity"])
      assert.ok(round.verification.includes(witness),"mandatory Fifth witness removed: "+witness)
  for (const when of ["before","after"]) {
    const [file,anchor] = round.circumambulationing[when].split("#")
    const heading = when === "before" ? "Pre-Round Circumambulationing" : "Post-Round Circumambulationing"
    assert.ok(anchor && read(file).includes(heading),"missing "+heading)
  }
  const paths = [...git("diff","--name-only",requestedBase,"--").split("\n"),
    ...git("ls-files","--others","--exclude-standard").split("\n")].filter(Boolean)
  assert.ok(paths.every(path=>round.allowedPaths.some(rule=>rule.endsWith("/") ? path.startsWith(rule) : path===rule)),
    "changed path outside declared round: "+paths.filter(path=>!round.allowedPaths.some(rule=>rule.endsWith("/") ? path.startsWith(rule) : path===rule)).join(", "))
  console.log("Constructioning preflight passed · "+round.id+" · "+closure.size+" originating dependencies")
}
function check(path,...args) {
  const result = run(process.execPath,[path,...args],{stdio:"inherit"})
  assert.equal(result.status,0,"applicable check failed: "+path)
}
async function browserChecks() {
  const server = spawn("python3",[steering+"serve.py","--port","0"],{cwd,stdio:["ignore","pipe","ignore"]})
  try {
    const lines = createInterface({input:server.stdout})
    const [line] = await Promise.race([once(lines,"line"),once(server,"exit").then(([code])=>{
      throw Error("ordinary browser server exited "+code)
    })])
    const url = line.split(" at ").at(-1)
    assert.match(url,/^http:\/\/127\.0\.0\.1:\d+\/$/)
    process.env.STEERING_URL=url
    check(directory+"browser-constitution.mjs")
    check(steering+"browser-embodied.mjs")
    if (successor) check(directory+"browser-pretend.mjs")
    if (governingLaws) check(directory+"browser-ordinary-regarding.mjs")
    if (ordinaryFurnishmenting) check(directory+"browser-coming-aboard.mjs")
    if (continuity) check(directory+"browser-continuity.mjs")
    if (localSuccession) {
      check(steering+"browser-sixth-ordinary.mjs")
      check(steering+"browser-custody-sixth.mjs")
    }
    if (embodiedSuccession) {
      check(steering+"browser-seventh-embodiment.mjs")
      check(steering+"browser-seventh-ordinary.mjs")
      check(steering+"browser-seventh-lanterning.mjs")
    }
    if (fieldsideSuccession) {
      check(steering+"browser-eighth-ordinary.mjs")
      check(steering+"browser-eighth-glass.mjs")
      check(steering+"browser-eighth-custody.mjs")
    }
    if (conjointSuccession) check(steering+"browser-ninth-ordinary.mjs")
  } finally {
    server.kill()
  }
}

preflight()
if (mode === "local" || mode === "postflight") {
  for (const path of [directory+"verify-constitution.mjs",steering+"verify-embodied.mjs",
    steering+"verify-harbor.mjs",atlas+"verify-architecture.mjs",atlas+"verify-architecture-refusals.mjs"]) check(path)
  if (successor) check(directory+"verify-pretend.mjs")
  if (governingLaws) {
    check(directory+"verify-operationing.mjs")
    for (const path of [atlas+"verify-motor.mjs",atlas+"verify-operating.mjs",steering+"verify-restep.mjs",steering+"verify-computation.mjs"])
      check(path)
  }
}
if (ordinaryFurnishmenting && ["local","postflight"].includes(mode)) check(directory+"verify-furnishmenting.mjs")
if (continuity && ["local","postflight"].includes(mode)) check(directory+"verify-continuity.mjs")
if (localSuccession && ["local","postflight"].includes(mode)) check(directory+"verify-sixth-geometry.mjs")
if (embodiedSuccession && ["local","postflight"].includes(mode)) {
  check(steering+"verify-particular.mjs")
  for (const path of ["verify-seventh-protection.mjs","verify-seventh-embodiment.mjs","verify-seventh-lanterning.mjs",
    "verify-seventh-resounding.mjs"]) check(directory+path)
}
if (fieldsideSuccession && ["local","postflight"].includes(mode)) {
  check(directory+"verify-eighth-protection.mjs")
  check(directory+"verify-eighth-geometry.mjs")
}
if (conjointSuccession && ["local","postflight"].includes(mode)) {
  for (const witness of ["verify-ninth-protection.mjs","verify-ninth-geometry.mjs","verify-ninth-material.mjs"])
    check(directory+witness)
}
function historicProtection(checkpoint,number,name,items,extra = []) {
  const baseline = mkdtempSync(join(tmpdir(),"psm-"+name+"-protection-"))
  try {
    const script = directory+"verify-"+name+"-protection.mjs"
    const expectations = "expectations-v"+number+".json"
    const files = new Set([
      script,directory+expectations,directory+name+"-protection-register.json",directory+"round.json",
      directory+"register.json",directory+"ninth-geometry-witness.json",
      atlas+"architectural-accounting/architectural-inheritance-ledger.json",atlas+"composition.json",...extra,
    ])
    const authority = jsonAt(checkpoint,expectations)
    for (const source of [authority.appointment,authority.addendum].filter(Boolean))
      files.add(posix.normalize(directory+source))
    const historical = jsonAt(checkpoint,name+"-protection-register.json")
    for (const row of items(historical))
      for (const source of row.sources) files.add(posix.normalize(directory+source))
    const archive = run("git",["archive",checkpoint,...files],{encoding:null,maxBuffer:32*1024*1024})
    assert.equal(archive.status,0,String(archive.stderr))
    const unpack = run("tar",["-x","-C",baseline],{input:archive.stdout})
    assert.equal(unpack.status,0,unpack.stderr)
    const result=run(process.execPath,[script],{cwd:baseline,stdio:"inherit"})
    assert.equal(result.status,0,"exact historical "+name+" protection gate")
  } finally {
    rmSync(baseline,{recursive:true,force:true})
  }
}

if (applianceSuccession && ["local","postflight"].includes(mode)) {
  if (stagingSuccession) {
    historicProtection(tenthCandidate,10,"tenth",retained=>retained.requirements)
    if (vampSuccession) {
      historicProtection(eleventhCandidate,11,"eleventh",retained=>[...retained.appliance,...retained.continuing])
      if (fountainSuccession) {
        historicProtection(twelfthCandidate,12,"twelfth",retained=>retained.requirements,
          ["docs/architecture/constitutional-operationings/round-eleven-appointmenting.txt"])
        check(directory+"verify-thirteenth-protection.mjs")
        check("test/js/fountain_geometry_test.mjs")
        check("test/js/thing_navigation_test.mjs")
        check("test/js/inscription_placement_test.mjs")
      } else check(directory+"verify-twelfth-protection.mjs")
      check("test/js/vamp_geometry_test.mjs")
      check("test/js/vamp_motor_test.mjs")
    } else check(directory+"verify-eleventh-protection.mjs")
  } else check(directory+"verify-tenth-protection.mjs")
}
if (mode === "phoenix") {
  assert.ok(embodiedSuccession && process.env.SEVENTH_PHOENIX_URL,"start the private Seventh Phoenix route and set SEVENTH_PHOENIX_URL")
  check(steering+"browser-seventh-lanterning.mjs","--phoenix")
  if (conjointSuccession) {
    assert.ok(process.env.NINTH_CONJOINT_URL,"start the private Ninth conjoint Phoenix route and set NINTH_CONJOINT_URL")
    check(steering+"browser-ninth-conjoint.mjs")
  }
  if (stagingSuccession) {
    if (fountainSuccession) {
      assert.ok(process.env.THIRTEENTH_MACHINE_URL,"start the standing private Thirteenth Machine")
      process.env.TWELFTH_MACHINE_URL=process.env.THIRTEENTH_MACHINE_URL
      if (process.env.THIRTEENTH_EXPECT_BUILD)
        process.env.TWELFTH_EXPECT_BUILD=process.env.THIRTEENTH_EXPECT_BUILD
    }
    if (vampSuccession) {
      assert.ok(process.env.TWELFTH_MACHINE_URL,"start the standing private Twelfth Machine")
      process.env.ELEVENTH_MACHINE_URL=process.env.TWELFTH_MACHINE_URL
      if (process.env.TWELFTH_EXPECT_BUILD)
        process.env.ELEVENTH_EXPECT_BUILD=process.env.TWELFTH_EXPECT_BUILD
    }
    assert.ok(process.env.ELEVENTH_MACHINE_URL,"start the standing private Eleventh Machine")
    check("test/browser/eleventh_appliance.mjs")
    process.env.TENTH_MACHINE_URL=process.env.ELEVENTH_MACHINE_URL
    check("test/browser/tenth_material.mjs")
    check("test/browser/eleventh_gallery.mjs")
    check("test/browser/eleventh_morphology.mjs")
    if (vampSuccession) {
      check("test/browser/twelfth_material.mjs")
      check("test/browser/twelfth_vamp.mjs")
      if (fountainSuccession) {
        check("test/browser/thirteenth_fountain.mjs")
        check("test/browser/thirteenth_navigation.mjs")
      }
    }
  } else if (applianceSuccession) {
    assert.ok(process.env.TENTH_MACHINE_URL,"start the standing private Tenth Machine")
    check("test/browser/tenth_machine.mjs")
    check("test/browser/tenth_material.mjs")
    check("test/browser/tenth_inspectioning.mjs")
  }
}
if (mode === "browser" || mode === "postflight") await browserChecks()
