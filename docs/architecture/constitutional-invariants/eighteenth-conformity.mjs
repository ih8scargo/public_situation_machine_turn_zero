import assert from "node:assert/strict";
import {spawnSync} from "node:child_process";
import {mkdtempSync,readFileSync,rmSync} from "node:fs";
import {tmpdir} from "node:os";
import {join} from "node:path";
import {fileURLToPath} from "node:url";
import {protections} from "./eighteenth-registration.mjs";

const root=fileURLToPath(new URL("../../../",import.meta.url));
const invariants="docs/architecture/constitutional-invariants";
const atlas="docs/architecture/inspectioning/one-working-machine";
const predecessor="eff574df390b8af1c31dbe432a3658f17ce2b8aa";
const governance="885e34efa6288e259414961ed10263298ea3e01a";
const mode=process.argv[2]??"preflight";
assert.ok(["preflight","local","postflight","phoenix"].includes(mode));
assert.equal(process.argv[3]??governance,governance);
const read=path=>JSON.parse(readFileSync(join(root,path),"utf8"));

function run(program,args,{cwd=root,capture=false}={}) {
  const result=spawnSync(program,args,{cwd,stdio:capture?"pipe":"inherit",encoding:"utf8"});
  if(result.error) throw result.error;
  assert.equal(result.status,0,result.stderr||[program,...args].join(" "));
  return result.stdout;
}

run("git",["merge-base","--is-ancestor",predecessor,"HEAD"]);
run("git",["merge-base","--is-ancestor",governance,"HEAD"]);
protections(read(invariants+"/eighteenth-protection-register.json"));
const inventory=read(invariants+"/eighteenth-changed-sources.json");
assert.equal(inventory.comparison,predecessor);
const actual=run("git",["diff","--name-status","--no-renames",predecessor,"--"],{capture:true}).trim().split("\n").sort();
assert.deepEqual(actual,inventory.sources,"The changed sources must match the registered comparison.");
const preserve=read(atlas+"/eighteenth-sources.json");
const historical=preserve.filter(record=>record.path!=="AGENTS.md");
for(const record of preserve){
  const blob=run("git",["rev-parse","--verify",record.revision+":"+record.path],{capture:true}).trim();
  assert.equal(blob,record.blob,record.path);
}
run("git",["diff","--exit-code",predecessor,"--",...historical.map(record=>record.path),
  invariants+"/expectations.json",invariants+"/seventeenth-f-protection-register.json",
  invariants+"/seventeenth-f-conformity.mjs",atlas+"/seventeenth-f-ledger.json",atlas+"/seventeenth-f-viewer.json"]);
run(process.execPath,[atlas+"/eighteenth-filing.mjs","--check"]);

if(mode==="local"||mode==="postflight"){
  const scratch=mkdtempSync(join(tmpdir(),"psm-eighteenth-inherited-"));
  try{
    run("git",["clone","--quiet","--shared","--no-checkout",root,scratch]);
    run("git",["checkout","--quiet","--detach",predecessor],{cwd:scratch});
    run(process.execPath,[invariants+"/seventeenth-f-conformity.mjs",mode,governance],{cwd:scratch});
  }finally{
    rmSync(scratch,{recursive:true,force:true});
  }
  run(process.execPath,["--test","test/js/eighteenth_filing_test.mjs"]);
}
if(mode==="phoenix") run(process.execPath,["test/browser/eighteenth_machine.mjs"]);
console.log("Eighteenth conformity · "+mode+" evidence. Human Furnishing acceptance is separate.");
