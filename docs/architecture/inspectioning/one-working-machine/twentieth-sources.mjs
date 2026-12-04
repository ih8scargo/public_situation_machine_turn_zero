import assert from "node:assert/strict";
import {createHash} from "node:crypto";
import {readFileSync, writeFileSync} from "node:fs";

const root=new URL("../../../../",import.meta.url);
const atlas="docs/architecture/inspectioning/one-working-machine/";
const files={
  composition:atlas+"composition.json",
  ribbon:atlas+"seventeenth-e-evidence.json",
  operating:atlas+"operating-witness.json",
  toy:atlas+"toy-box.json",
  filing:"priv/grounding/eighteenth/configurationings.json",
  civic:"priv/grounding/eighteenth/civic-registration.json",
  reciprocal:"priv/grounding/nineteenth-registration.json",
};
const read=path=>readFileSync(new URL(path,root),"utf8");
const records=Object.fromEntries(Object.entries(files).map(([key,path])=>[key,JSON.parse(read(path))]));
const sources=Object.fromEntries(Object.entries(files).map(([key,path])=>[
  key,{path,sha256:createHash("sha256").update(read(path)).digest("hex")}
]));
const {composition,ribbon,operating,filing,civic,reciprocal}=records;
const volume=composition.things.find(t=>t.id==="quadrangling");
assert.deepEqual([0,1,2].map(axis=>Math.max(...volume.paths.flat().map(p=>p[axis]))-Math.min(...volume.paths.flat().map(p=>p[axis]))),[4,4,4]);
assert.equal(volume.paths.length,6);
const computatorium=composition.things.find(t=>t.id==="world");
assert.equal(computatorium.paths.length,6);
assert.deepEqual([0,1,2].map(axis=>{
  const coords=computatorium.paths.flat().map(p=>p[axis]);
  return [Math.min(...coords),Math.max(...coords)];
}),[[0.5,8.5],[0,8],[-6.5,1.5]]);

assert.equal(filing.configuration.length,20);
assert.deepEqual(filing.configuration.map(x=>x.span),Array(20).fill(1));
const ids=new Set(filing.configuration.map(c=>c.id));
for(const card of filing.configuration){
  const reciprocal=filing.configuration.find(c=>c.id===card.returnTo);
  assert.equal(reciprocal.returnTo,card.id);
  assert.equal(reciprocal.ordinal,card.ordinal);
}
assert.equal(ids.size,20);
const letters=civic.registration.inscription.letters;
assert.equal(letters.map(l=>l.letter).join(""),"THEPUBLICSITUATIONMACHINE");
const cages=letters.map(l=>l.samples[0].point);
const census=[
  {source:files.composition, office:"Retained Motor and Diorama poses",ids:composition.poses.map(p=>p.id)},
  {source:files.ribbon,office:"Authored immutable comparison occasions",ids:ribbon.frozen.map(p=>p.id)},
  {source:files.filing,office:"Operative Card faces",ids:filing.configuration.map(p=>p.id)},
];
const evidence={
  predecessor:"f3df7897a526339fccbb3492983ded620df7125c", sources, volume, computatorium, census, cages,
  frame:operating.assembly.frames[0], bow:ribbon.bow,
  slice:ribbon.slices.registrations.map(({index,angle,reference,section,basis,occlusions})=>({index,angle,reference,section,basis,occlusions})),
  wall:ribbon.wall, pairedEyes:reciprocal.eyes, pairedSeats:reciprocal.seats,
  sectionRefusal:reciprocal.mixing.seatRefusal, provenance:filing.revision,
};
const target=new URL("priv/grounding/twentieth/card-sources.json",root);
const expected=JSON.stringify(evidence)+"\n";
if(process.argv.includes("--write")) writeFileSync(target,expected);
else assert.equal(readFileSync(target,"utf8"),expected,"The Card Motor reconstructs the exact inherited sources");
