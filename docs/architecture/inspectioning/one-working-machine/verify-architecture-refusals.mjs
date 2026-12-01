import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { fileURLToPath } from "node:url";

const pristine=readFileSync(new URL("composition.json",import.meta.url),"utf8");
const verify=fileURLToPath(new URL("verify-architecture.mjs",import.meta.url));
const thing=(doc,id)=>doc.things.find(record=>record.id===id);
const cases=[
  ["missing-Groundward-circle",doc=>{doc.things=doc.things.filter(t=>t.id!=="landinging");},"missing circular THIS ONE STANDINGING LANDINGING"],
  ["HERE-substituted-for-Landinging",doc=>{thing(doc,"landinging").paths=thing(doc,"here-square").paths;},
    "Groundward Landinging requires its independent circular geometry"],
  ["Table-rim-substituted-for-Landinging",doc=>{thing(doc,"landinging").paths=thing(doc,"table").paths;},
    "Groundward Landinging requires its independent circular geometry"],
  ["lost-THREE-SIX-WEDGING",doc=>{delete doc.architectureRelations["AR-15"];},"AR-15 required signed Relationing witness"],
  ["missing-THREE",doc=>{doc.things=doc.things.filter(t=>t.id!=="pp-computer");},"pp-computer missing required Thing"],
  ["point-THREE",doc=>{thing(doc,"pp-computer").paths=[[[6,1.5,-2]]];},"pp-computer required six-faced CUBICAL volume"],
  ["wrong-THREE-extent",doc=>{thing(doc,"pp-computer").paths.flat().forEach(p=>{p[0]*=2;});},"pp-computer appointed extent 3"],
  ["missing-FOUR",doc=>{doc.things=doc.things.filter(t=>t.id!=="quadrangling");},"quadrangling missing required Thing"],
  ["wrong-Table-diameter",doc=>thing(doc,"table").paths[0].forEach(p=>{p[0]=(p[0]-6)*.9+6;p[2]=(p[2]+2)*.9-2;}),
    "Table appointed THREE diameter"],
  ["lost-independent-support",doc=>{thing(doc,"table-supports").paths.pop();},"Table independent four-point support"],
  ["merged-camera-and-projection",doc=>{thing(doc,"main-projection").anchor=thing(doc,"table-camera").anchor;},
    "Camera and Main Projectioning Thing conflated"],
  ["lost-staging-relation",doc=>{doc.architectureRelations["AR-05"].paths=[];},"AR-05 required signed Relationing witness"],
  ["lost-corner-to-circle",doc=>{delete doc.architectureRelations["AR-10"];},"AR-10 required signed Relationing witness"],
  ["Camera-advances-with-Regarding",doc=>{doc.poses.find(p=>p.id==="un-clasping").overrides["table-camera"]={anchor:[6,5,-2]};},
    "Camera moved during embodied Regarding"]
];
const root=mkdtempSync(join(tmpdir(),"psm-architectural-refusals-"));
const run=file=>spawnSync(process.execPath,[verify,file],{encoding:"utf8",timeout:10000});
try {
  const intact=join(root,"intact.json"); writeFileSync(intact,pristine);
  assert.equal(run(intact).status,0);
  const trials=cases.map(([id,mutate,diagnostic])=>{
    const edited=JSON.parse(pristine);
    mutate(edited);
    const file=join(root,id+".json");
    writeFileSync(file,JSON.stringify(edited));
    const result=run(file);
    assert.ok(result.status===1&&result.stderr.includes(diagnostic),id+"\n"+result.stderr);
    console.log(id+" · expected refusal · "+diagnostic);
    return {id,diagnostic,exitCode:result.status};
  });
  assert.equal(run(intact).status,0);
  assert.equal(readFileSync(new URL("composition.json",import.meta.url),"utf8"),pristine);
  if (process.argv[2]) writeFileSync(process.argv[2],JSON.stringify({intactPre:"PASSED",intactPost:"PASSED",trials},null,2)+"\n");
} finally { rmSync(root,{recursive:true,force:true}); }
