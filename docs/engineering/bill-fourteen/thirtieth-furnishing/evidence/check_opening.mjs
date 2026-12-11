import assert from "node:assert/strict";
import {readFile} from "node:fs/promises";

const evidence=JSON.parse(await readFile(new URL("./inspection.json",import.meta.url),"utf8"));
const native="d6e37b6b165f369da9bcdaa40cbe79e14483495f";

function openings(record) {
  const refused=[];
  const {glass, view, counts, cob}=record;
  if (counts["civic-aperture"]!==1 || counts["civic-glass"]!==1) refused.push("single-aperture");
  if (!glass || Math.abs(glass.w-glass.h)>0.5) refused.push("square");
  if (glass && (Math.max(glass.w,glass.h)>Math.min(view.width,view.height)+0.5 ||
    glass.y<0 || glass.y+glass.h>view.height+0.5)) refused.push("short-dimension");
  if (cob.morphology!=="globular" || !cob.rect || cob.rect.w<=0) refused.push("central-cob");
  return refused;
}

assert.equal(evidence.isolated.revision,native);
assert.notEqual(evidence.installed_read_only.revision,native);
const observations=evidence.isolated.results.map(record=>({
  profile:record.name, refused:openings(record.atRest)
}));
assert.ok(observations.find(row=>row.profile==="desktop").refused.includes("short-dimension"));
assert.ok(observations.find(row=>row.profile==="landscape").refused.includes("short-dimension"));
const portrait=evidence.isolated.results.find(row=>row.name==="portrait");
assert.deepEqual(openings(portrait.atRest),[]);
assert.equal(portrait.atRest.holding,false);
assert.equal(portrait.seated.holding,true);
assert.equal(portrait.seated.turn,"0");
assert.equal(portrait.seated.cob.bobbing,"false");

const negatives=[
  ["missing or duplicated aperture",copy=>{copy.counts["civic-aperture"]=2;},"single-aperture"],
  ["non-square aperture",copy=>{copy.glass.h-=6;},"square"],
  ["nondominant short-dimension breach",copy=>{copy.glass.w=430;copy.glass.h=430;},"short-dimension"],
  ["missing central COB",copy=>{copy.cob.rect=null;},"central-cob"],
];
for(const [name,change,refusal] of negatives) {
  const synthetic=structuredClone(portrait.atRest);
  change(synthetic);
  assert.ok(openings(synthetic).includes(refusal),name);
}
const attempts=Object.entries(evidence.native_replays).filter(([name])=>name.startsWith("connected-390-"));
const states=attempts.map(([attempt,rows])=>({
  attempt,
  ...rows.find(row=>row.name.startsWith("post-profile-seat"))
}));
assert.equal(states.length,3);
const stalled=states.filter(row=>row.name==="post-profile-seat-stalled");
assert.equal(stalled.length,1);
assert.equal(stalled[0].down,"ordinary-seat");
assert.equal(stalled[0].click,null);
const ready=states.filter(row=>row.name==="post-profile-seat-qualified");
assert.equal(ready.length,2);
assert.ok(ready.every(row=>row.click==="ordinary-seat"));
console.log(JSON.stringify({native,observations,negativeControls:negatives.map(([name])=>name),
  freshPortrait:{passed:ready.length,stalled:stalled.length},
  evidenceScope:"Saved source-bound browser data and disposable data mutations. Not a full interactive gate."},null,2));
