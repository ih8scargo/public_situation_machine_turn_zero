import assert from "node:assert/strict";
import {spawnSync} from "node:child_process";
import {mkdtempSync,readFileSync,rmSync} from "node:fs";
import {tmpdir} from "node:os";
import {join} from "node:path";
import {fileURLToPath} from "node:url";

const root=fileURLToPath(new URL("../../../",import.meta.url));
const invariants="docs/architecture/constitutional-invariants";
const atlas="docs/architecture/inspectioning/one-working-machine";
const predecessor="e8d121315138be09cc35c2a4fa30f787cc5b95fc";
const governance="885e34efa6288e259414961ed10263298ea3e01a";
const mode=process.argv[2]??"preflight";
const target=process.argv[3]??governance;
const read=path=>JSON.parse(readFileSync(join(root,path),"utf8"));

function run(program,args,{cwd=root,env=process.env,capture=false}={}) {
  const result=spawnSync(program,args,{cwd,env,stdio:capture?"pipe":"inherit",encoding:"utf8"});
  if (result.error) throw result.error;
  assert.equal(result.status,0,result.stderr||program+" "+args.join(" "));
  return result.stdout;
}

function validate(register) {
  assert.equal(register.predecessor,predecessor);
  assert.equal(register.governance,governance);
  assert.equal(register.humanAcceptance,"HELD","Human acceptance needs its own Appointmenting");
  const ids=Array.from({length:24},(_,index)=>"17D-"+String(index+1).padStart(2,"0"));
  assert.deepEqual(register.gates.map(row=>row.id),ids);
  for (const row of register.gates) {
    for (const key of ["appointment","mathematics","implementation","occupiedSupport","authority","evidence","remaining"])
      assert.ok(typeof row[key]==="string" && row[key].trim(),row.id+": "+key);
    assert.ok(["witnessed-in-scope","bounded-partial","unfurnished"].includes(row.disposition),row.id);
  }
}

assert.ok(["preflight","local","postflight","phoenix"].includes(mode));
assert.equal(target,governance);
const register=read(invariants+"/seventeenth-d-protection-register.json");
validate(register);
assert.throws(()=>validate({...register,gates:register.gates.slice(1)}),/deep-equal/);
assert.throws(()=>validate({...register,humanAcceptance:"accepted by Engineering"}),/own Appointmenting/);
run("git",["merge-base","--is-ancestor",predecessor,"HEAD"]);
run("git",["merge-base","--is-ancestor",governance,"HEAD"]);
run("git",["diff","--exit-code",predecessor,"--","AGENTS.md",
  "giraffe/PSM-MORPHOLOGY-AND-AGENT-RULES.md",
  invariants+"/round-seventeen-c.md",invariants+"/seventeenth-c-conformity.mjs",
  invariants+"/seventeenth-c-protection-register.json",invariants+"/seventeenth-b-protection-register.json",
  invariants+"/seventeenth-protection-register.json",invariants+"/expectations.json",
  atlas+"/seventeenth-c-passage.mjs",atlas+"/seventeenth-c-quarter.mjs",atlas+"/composition.json",
  atlas+"/seventeenth-c-discoveries.md",atlas+"/seventeenth-b-at-rest.mjs",atlas+"/seventeenth-b-support.mjs",
  "assets/js/workshop/fourteenth_machine.js","test/browser/fourteenth_machine.mjs",
  "lib/public_situation_machine_turn_zero/architecture/tenth_material/seventeenth_turn.ex",
  "lib/public_situation_machine_turn_zero/grounding/seventeenth_reference.ex"]);

const changes=read(invariants+"/seventeenth-d-changed-sources.json");
assert.equal(changes.comparison,predecessor);
const actual=run("git",["diff","--name-status","--no-renames",predecessor,"--"],{capture:true}).trim().split("\n").sort();
assert.deepEqual(actual,changes.sources,"Exact Seventeenth D changed-source inventory differs");
const sources=read(atlas+"/seventeenth-d-sources.json");
for (const entry of sources) {
  const blob=run("git",["rev-parse",entry.revision+":"+entry.path],{capture:true}).trim();
  assert.equal(blob,entry.blob,entry.path);
}

if (mode==="local"||mode==="postflight") {
  const scratch=mkdtempSync(join(tmpdir(),"psm-seventeenth-d-inherited-"));
  try {
    run("git",["clone","--quiet","--no-local","--no-checkout",root,scratch]);
    run("git",["checkout","--quiet","--detach",predecessor],{cwd:scratch});
    run(process.execPath,[invariants+"/seventeenth-c-conformity.mjs",mode,governance],{cwd:scratch});
  } finally {
    rmSync(scratch,{recursive:true,force:true});
  }
}

if (mode==="postflight") {
  run(process.execPath,[atlas+"/seventeenth-d-plates.mjs","--check"]);
  run(process.execPath,["--test","test/js/seventeenth_d_turn_test.mjs"]);
}

if (mode==="phoenix") {
  const {SEVENTEENTH_D_MACHINE_URL:machine,SEVENTEENTH_D_EXPECT_BUILD:build}=process.env;
  assert.ok(machine,"Supply the exact disposable Seventeenth D URL");
  assert.equal(new URL(machine).port,"4332");
  assert.match(build,/^[a-f0-9]{40}$/,"Exact candidate required");
  const env={...process.env,SEVENTEENTH_C_SUCCESSOR_PORT:"4332"};
  for (const round of ["FOURTEENTH","FIFTEENTH","SIXTEENTH","SEVENTEENTH","SEVENTEENTH_B","SEVENTEENTH_C","SEVENTEENTH_D"]) {
    env[round+"_MACHINE_URL"]=machine;
    env[round+"_EXPECT_BUILD"]=build;
    if (process.env.SEVENTEENTH_D_CHROMIUM_NO_SANDBOX)
      env[round+"_CHROMIUM_NO_SANDBOX"]=process.env.SEVENTEENTH_D_CHROMIUM_NO_SANDBOX;
  }
  for (const round of ["fourteenth","fifteenth","sixteenth","seventeenth","seventeenth_b","seventeenth_c","seventeenth_d"])
    run(process.execPath,["test/browser/"+round+"_machine.mjs"],{env});
}

console.log("Seventeenth D conformity · "+mode+" evidence. Human acceptance remains HELD.");
