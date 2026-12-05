import assert from "node:assert/strict";
import {spawnSync} from "node:child_process";
import {mkdtempSync,readFileSync,rmSync} from "node:fs";
import {tmpdir} from "node:os";
import {join} from "node:path";
import {fileURLToPath} from "node:url";
import {checkRegistration} from "./seventeenth-f-registration.mjs";
import {verifyMorphology} from "./pre-commissioning-morphology.mjs";

const root=fileURLToPath(new URL("../../../",import.meta.url));
const inv="docs/architecture/constitutional-invariants";
const atlas="docs/architecture/inspectioning/one-working-machine";
const predecessor="803e91d461aaf0455c64cd14881d4269dac548d8";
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
  const ids=Array.from({length:46},(_,i)=>"17F-"+String(i+1).padStart(2,"0"));
  assert.deepEqual(register.gates.map(row=>row.id),ids);
  for(const row of register.gates){
    for(const key of ["office","verification"])
      assert.ok(typeof row[key]==="string"&&row[key].trim(),row.id+" "+key);
    assert.ok(["witnessed-in-scope","bounded-with-open-physical-or-registration-parameter"].includes(row.disposition),row.id);
  }
}

const register=read(inv+"/seventeenth-f-protection-register.json");
protections(register);
assert.throws(()=>protections({...register,gates:register.gates.slice(0,45)}),/deep-equal/);
assert.throws(()=>protections({...register,humanAcceptance:"accepted by Engineering"}),/Only the Human/);
run("git",["merge-base","--is-ancestor",predecessor,"HEAD"]);
run("git",["merge-base","--is-ancestor",governance,"HEAD"]);
run("git",["diff","--exit-code",predecessor,"--",
  "giraffe/PSM-MORPHOLOGY-AND-AGENT-RULES.md","giraffe/REGISTER-OF-RECOGNIZABLE-DEFORMATIONINGS.md",
  "giraffe/toykitassemblementing/toy-kit-moving-image",
  "lib/public_situation_machine_turn_zero_web/live/human_appliance_live.html.heex",
  inv+"/seventeenth-e-protection-register.json",inv+"/seventeenth-e-conformity.mjs",
  atlas+"/seventeenth-e-evidence.json",atlas+"/seventeenth-e-rail.mjs",
  inv+"/pre-commissioning-morphology.json", inv+"/pre-commissioning-morphology.mjs",
  inv+"/round-seventeen-d.md",inv+"/seventeenth-d-conformity.mjs",inv+"/seventeenth-d-protection-register.json",
  inv+"/seventeenth-c-protection-register.json",inv+"/seventeenth-b-protection-register.json",
  inv+"/seventeenth-protection-register.json",inv+"/expectations.json",
  atlas+"/seventeenth-d-authority.json",atlas+"/seventeenth-d-frozen-ledger.json",atlas+"/seventeenth-d-turn.mjs",
  atlas+"/seventeenth-c-passage.mjs",atlas+"/seventeenth-c-quarter.mjs",atlas+"/composition.json",
  "assets/js/workshop/seventeenth-d-frozen.js",
  "lib/public_situation_machine_turn_zero/architecture/tenth_material/seventeenth_turn.ex",
  "lib/public_situation_machine_turn_zero/grounding/seventeenth_reference.ex"]);

const inventory=read(inv+"/seventeenth-f-changed-sources.json");
assert.equal(inventory.comparison,predecessor);
const actual=run("git",["diff","--name-status","--no-renames",predecessor,"--"],{capture:true}).trim().split("\n").sort();
assert.deepEqual(actual,inventory.sources,"Exact Seventeenth F changed-source inventory differs.");
checkRegistration(read("docs/architecture/constitutional-operationings/seventeenth-f-registrationings.json"));
verifyMorphology(read(inv+"/seventeenth-f-morphology.json"),
  readFileSync(join(root,"docs/architecture/constitutional-operationings/pre-commissioning-morphology.md"),"utf8"));
for(const record of read(atlas+"/seventeenth-f-sources.json")){
  const blob=run("git",["rev-parse","--verify",record.revision+":"+record.path],{capture:true}).trim();
  assert.equal(blob,record.blob,record.path);
}
if (mode==="local"||mode==="postflight") {
  const scratch=mkdtempSync(join(tmpdir(),"psm-seventeenth-f-inherited-"));
  try {
    run("git",["clone","--quiet","--no-local","--no-checkout",root,scratch]);
    run("git",["checkout","--quiet","--detach",predecessor],{cwd:scratch});
    run(process.execPath,[inv+"/seventeenth-e-conformity.mjs",mode,governance],{cwd:scratch});
  } finally {
    rmSync(scratch,{recursive:true,force:true});
  }
  check([atlas+"/seventeenth-f-plates.mjs","--check"]);
  check(["--test","test/js/seventeenth_f_geometry_test.mjs"]);
}
if(mode==="phoenix"){
  const {SEVENTEENTH_F_MACHINE_URL:machine,SEVENTEENTH_F_EXPECT_BUILD:build}=process.env;
  assert.equal(machine,"http://127.0.0.1:4335/machine");
  assert.match(build,/^[0-9a-f]{40}$/,"Exact candidate required.");
  const env={...process.env,SEVENTEENTH_C_SUCCESSOR_PORT:"4335",SEVENTEENTH_D_SUCCESSOR_PORT:"4335",SEVENTEENTH_E_SUCCESSOR_PORT:"4335"};
  const rounds=["fourteenth","fifteenth","sixteenth","seventeenth","seventeenth_b","seventeenth_c","seventeenth_d","seventeenth_e","seventeenth_f"];
  for(const round of rounds){
    const key=round.toUpperCase();
    env[key+"_MACHINE_URL"]=machine;
    env[key+"_EXPECT_BUILD"]=build;
    if(process.env.SEVENTEENTH_F_CHROMIUM_NO_SANDBOX)
      env[key+"_CHROMIUM_NO_SANDBOX"]=process.env.SEVENTEENTH_F_CHROMIUM_NO_SANDBOX;
    run(process.execPath,["test/browser/"+round+"_machine.mjs"],{env});
  }
}
console.log("Seventeenth F conformity · "+mode+" evidence. Human acceptance remains HELD.");
