import assert from "node:assert/strict";
import {spawnSync} from "node:child_process";
import {mkdtempSync,readFileSync,rmSync} from "node:fs";
import {tmpdir} from "node:os";
import {join} from "node:path";
import {fileURLToPath} from "node:url";
import {verifyMorphology} from "./pre-commissioning-morphology.mjs";

const root=fileURLToPath(new URL("../../../",import.meta.url));
const inv="docs/architecture/constitutional-invariants";
const atlas="docs/architecture/inspectioning/one-working-machine";
const predecessor="2916b5d2aeb5fe956376867b9f5e847ea8648a12";
const governance="885e34efa6288e259414961ed10263298ea3e01a";
const mode=process.argv[2]??"preflight";
assert.ok(["preflight","local","postflight","phoenix"].includes(mode));
assert.equal(process.argv[3]??governance,governance);
const check=nodeArgs=>run(process.execPath,nodeArgs);
const read=path=>JSON.parse(readFileSync(join(root,path),"utf8"));

function run(program,args,{cwd=root,env=process.env,capture=false}={}) {
  const result=spawnSync(program,args,{cwd,env,stdio:capture?"pipe":"inherit",encoding:"utf8"});
  if (result.error) throw result.error;
  assert.equal(result.status,0,result.stderr||[program,...args].join(" "));
  return result.stdout;
}

function protections(register) {
  assert.equal(register.predecessor,predecessor);
  assert.equal(register.governance,governance);
  assert.equal(register.humanAcceptance,"HELD","Only the Human may grant acceptance.");
  const ids=Array.from({length:40},(_,i)=>"17E-"+String(i+1).padStart(2,"0"));
  assert.deepEqual(register.gates.map(row=>row.id),ids);
  for(const row of register.gates){
    for(const key of ["appointment","evidence","occupied","consequentialAuthority"])
      assert.ok(typeof row[key]==="string"&&row[key].trim(),row.id+" "+key);
    assert.ok(["witnessed-in-scope","bounded-partial","unresolved","refused"].includes(row.disposition),row.id);
  }
}

const register=read(inv+"/seventeenth-e-protection-register.json");
protections(register);
assert.throws(()=>protections({...register,gates:register.gates.slice(0,39)}),/deep-equal/);
assert.throws(()=>protections({...register,humanAcceptance:"accepted by Engineering"}),/Only the Human/);
run("git",["merge-base","--is-ancestor",predecessor,"HEAD"]);
run("git",["merge-base","--is-ancestor",governance,"HEAD"]);
run("git",["diff","--exit-code",predecessor,"--",
  "giraffe/PSM-MORPHOLOGY-AND-AGENT-RULES.md","giraffe/toykitassemblementing/toy-kit-moving-image",
  inv+"/round-seventeen-d.md",inv+"/seventeenth-d-conformity.mjs",inv+"/seventeenth-d-protection-register.json",
  inv+"/seventeenth-c-protection-register.json",inv+"/seventeenth-b-protection-register.json",
  inv+"/seventeenth-protection-register.json",inv+"/expectations.json",
  atlas+"/seventeenth-d-authority.json",atlas+"/seventeenth-d-frozen-ledger.json",atlas+"/seventeenth-d-turn.mjs",
  atlas+"/seventeenth-c-passage.mjs",atlas+"/seventeenth-c-quarter.mjs",atlas+"/composition.json",
  "assets/js/workshop/seventeenth-d-frozen.js",
  "lib/public_situation_machine_turn_zero/architecture/tenth_material/seventeenth_turn.ex",
  "lib/public_situation_machine_turn_zero/grounding/seventeenth_reference.ex"]);

const inventory=read(inv+"/seventeenth-e-changed-sources.json");
assert.equal(inventory.comparison,predecessor);
const actual=run("git",["diff","--name-status","--no-renames",predecessor,"--"],{capture:true}).trim().split("\n").sort();
assert.deepEqual(actual,inventory.sources,"Exact Seventeenth E changed-source inventory differs.");
verifyMorphology(read(inv+"/pre-commissioning-morphology.json"),
  readFileSync(join(root,"docs/architecture/constitutional-operationings/pre-commissioning-morphology.md"),"utf8"));
for(const record of read(atlas+"/seventeenth-e-sources.json")){
  const blob=run("git",["rev-parse","--verify",record.revision+":"+record.path],{capture:true}).trim();
  assert.equal(blob,record.blob,record.path);
}
if (mode==="local"||mode==="postflight") {
  const scratch=mkdtempSync(join(tmpdir(),"psm-seventeenth-e-inherited-"));
  try {
    run("git",["clone","--quiet","--no-local","--no-checkout",root,scratch]);
    run("git",["checkout","--quiet","--detach",predecessor],{cwd:scratch});
    run(process.execPath,[inv+"/seventeenth-d-conformity.mjs",mode,governance],{cwd:scratch});
  } finally {
    rmSync(scratch,{recursive:true,force:true});
  }
  check([atlas+"/seventeenth-e-plates.mjs","--check"]);
  check(["--test","test/js/seventeenth_e_rail_test.mjs","test/js/seventeenth_e_morphology_test.mjs"]);
}
if(mode==="phoenix"){
  const {SEVENTEENTH_E_MACHINE_URL:machine,SEVENTEENTH_E_EXPECT_BUILD:build}=process.env;
  assert.equal(machine,"http://127.0.0.1:4334/machine");
  assert.match(build,/^[0-9a-f]{40}$/,"Exact candidate required.");
  const env={...process.env,SEVENTEENTH_C_SUCCESSOR_PORT:"4334",SEVENTEENTH_D_SUCCESSOR_PORT:"4334"};
  const rounds=["fourteenth","fifteenth","sixteenth","seventeenth","seventeenth_b","seventeenth_c","seventeenth_d","seventeenth_e"];
  for(const round of rounds){
    const key=round.toUpperCase();
    env[key+"_MACHINE_URL"]=machine;
    env[key+"_EXPECT_BUILD"]=build;
    if(process.env.SEVENTEENTH_E_CHROMIUM_NO_SANDBOX)
      env[key+"_CHROMIUM_NO_SANDBOX"]=process.env.SEVENTEENTH_E_CHROMIUM_NO_SANDBOX;
    run(process.execPath,["test/browser/"+round+"_machine.mjs"],{env});
  }
}
console.log("Seventeenth E conformity · "+mode+" evidence. Human acceptance remains HELD.");
