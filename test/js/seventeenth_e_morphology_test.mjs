import assert from "node:assert/strict";
import {test} from "node:test";
import baseline from "../../docs/architecture/constitutional-invariants/pre-commissioning-morphology.json" with {type:"json"};
import {verifyMorphology} from "../../docs/architecture/constitutional-invariants/pre-commissioning-morphology.mjs";

test("the exact historical RAIL LINE source and two directions govern before printing",()=>{
  const exact=baseline.inscriptions.map(row=>"**"+row.exact+"**").join("\n");
  assert.deepEqual(verifyMorphology(baseline,exact),baseline);
  assert.throws(()=>verifyMorphology(baseline,exact.replace("ROAD THROUGHING","ROAD")),"Doubled THROUGHING is protected.");
  assert.throws(()=>verifyMorphology(baseline,exact.replace("TOWARD YT","TO YT")),"The preposition is protected.");
  assert.throws(()=>verifyMorphology(baseline,"THE CONSTITUTIONINGABLY AND FURNISHMENTING-ABLE RAIL LINE FROM XT"),/withdrawn title/);
  const drift=structuredClone(baseline);
  drift.inscriptions[0].exact=drift.inscriptions[0].exact.replace("RE-LINING","RELINING");
  assert.throws(()=>verifyMorphology(drift),/Exact historical morphology/);
  const omission=structuredClone(baseline);
  omission.sources.pop();
  assert.throws(()=>verifyMorphology(omission),/sources must be reopened/);
  assert.throws(()=>verifyMorphology({...baseline,requiredBeforePrinting:false}));
});
