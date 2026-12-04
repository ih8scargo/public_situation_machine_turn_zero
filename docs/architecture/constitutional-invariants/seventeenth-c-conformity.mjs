import assert from "node:assert/strict";
import {spawnSync} from "node:child_process";
import {mkdtempSync, readFileSync, rmSync} from "node:fs";
import {tmpdir} from "node:os";
import {join} from "node:path";
import {fileURLToPath} from "node:url";

const root = fileURLToPath(new URL("../../../", import.meta.url));
const invariants = "docs/architecture/constitutional-invariants";
const atlas = "docs/architecture/inspectioning/one-working-machine";
const predecessor = "5d34439084a15e2b5db13210a8967f3d01388377";
const governance = "885e34efa6288e259414961ed10263298ea3e01a";
const mode = process.argv[2] ?? "preflight";
const target = process.argv[3] ?? governance;
const read = name => JSON.parse(readFileSync(new URL(`./${name}.json`, import.meta.url)));

function run(program,args,{cwd=root,env=process.env,capture=false}={}) {
  const result = spawnSync(program,args,{cwd,env,stdio:capture ? "pipe" : "inherit",encoding:"utf8"});
  if (result.error) throw result.error;
  assert.equal(result.status,0,result.stderr || `${program} ${args.join(" ")}`);
  return result.stdout;
}

function validate(register) {
  assert.equal(register.predecessor,predecessor);
  assert.equal(register.governance,governance);
  assert.equal(register.humanAcceptance,"HELD","Human acceptance requires its own appointment");
  const ids=Array.from({length:28},(_,index)=>`17C-${String(index+1).padStart(2,"0")}`);
  assert.deepEqual(register.gates.map(row=>row.id),ids);
  for (const row of register.gates) {
    for (const key of ["appointment","mathematics","implementation","occupiedSupport","authority","evidence","remaining"])
      assert.ok(typeof row[key]==="string" && row[key].trim(),`${row.id}: ${key}`);
    assert.ok(["witnessed-in-scope","bounded-partial","unfurnished"].includes(row.disposition),row.id);
  }
}

assert.ok(["preflight","local","postflight","phoenix"].includes(mode));
assert.equal(target,governance,"Exact governing comparison required");
const register=read("seventeenth-c-protection-register");
validate(register);
assert.throws(()=>validate({...register,gates:register.gates.slice(1)}),/deep-equal/);
assert.throws(()=>validate({...register,humanAcceptance:"passed by Engineering"}),/own appointment/);

run("git",["merge-base","--is-ancestor",predecessor,"HEAD"]);
run("git",["merge-base","--is-ancestor",governance,"HEAD"]);
run("git",["diff","--exit-code",predecessor,"--","AGENTS.md",
  `${invariants}/round-seventeen-b.md`,`${invariants}/seventeenth-b-protection-register.json`,
  `${invariants}/seventeenth-b-changed-sources.json`,`${invariants}/seventeenth-b-conformity.mjs`,
  `${invariants}/seventeenth-protection-register.json`,`${invariants}/expectations.json`,
  `${atlas}/seventeenth-b-at-rest.mjs`,`${atlas}/seventeenth-b-regarding-sources.json`,
  `${atlas}/seventeenth-b-perspectives.mjs`,`${atlas}/seventeenth-b-discoveries.md`,
  `${atlas}/seventeenth-b-support.mjs`,`${atlas}/seventeenth-b-support.md`,`${atlas}/seventeenth-succession.mjs`,
  `${atlas}/composition.json`,`${atlas}/fourteenth-geometry-authority.json`,
  `${atlas}/fifteenth-contraption-authority.json`,
  "lib/public_situation_machine_turn_zero/architecture/tenth_material/seventeenth_turn.ex",
  "lib/public_situation_machine_turn_zero/grounding/seventeenth_reference.ex",
  "test/browser/seventeenth_b_machine.mjs"]);

const changes=read("seventeenth-c-changed-sources");
assert.equal(changes.comparison,predecessor);
const actual=run("git",["diff","--name-status","--no-renames",predecessor,"--"],{capture:true}).trim().split("\n").sort();
assert.deepEqual(actual,changes.sources,"Exact Seventeenth C changed-source inventory differs");

if (mode==="local" || mode==="postflight") {
  const scratch=mkdtempSync(join(tmpdir(),"psm-seventeenth-c-inherited-"));
  try {
    run("git",["clone","--quiet","--no-local","--no-checkout",root,scratch]);
    run("git",["checkout","--quiet","--detach",predecessor],{cwd:scratch});
    run(process.execPath,[`${invariants}/seventeenth-b-conformity.mjs`,mode,governance],{cwd:scratch});
  } finally {
    rmSync(scratch,{recursive:true,force:true});
  }
}

if (mode==="postflight") {
  run(process.execPath,[`${atlas}/seventeenth-c-plates.mjs`,"--check"]);
  run(process.execPath,["--test","test/js/seventeenth_c_registration_test.mjs",
    "test/js/seventeenth_c_quarter_test.mjs","test/js/seventeenth_c_passage_test.mjs"]);
}

if (mode==="phoenix") {
  const {SEVENTEENTH_C_MACHINE_URL:machine,SEVENTEENTH_C_EXPECT_BUILD:build}=process.env;
  assert.ok(machine,"Supply the exact disposable Seventeenth C URL");
  assert.match(build,/^[a-f0-9]{40}$/,"Exact candidate required");
  const env={...process.env};
  for (const round of ["FOURTEENTH","FIFTEENTH","SIXTEENTH","SEVENTEENTH","SEVENTEENTH_B","SEVENTEENTH_C"]) {
    env[`${round}_MACHINE_URL`]=machine;
    env[`${round}_EXPECT_BUILD`]=build;
    env[`${round}_CHROMIUM_NO_SANDBOX`]=process.env.SEVENTEENTH_C_CHROMIUM_NO_SANDBOX;
  }
  for (const round of ["fourteenth","fifteenth","sixteenth","seventeenth","seventeenth_b","seventeenth_c"]) {
    run(process.execPath,[`test/browser/${round}_machine.mjs`],{env});
  }
}

console.log(`Seventeenth C conformity · ${mode} evidence. Human acceptance remains HELD.`);
