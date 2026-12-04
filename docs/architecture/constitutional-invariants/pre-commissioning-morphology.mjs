import assert from "node:assert/strict";
import {execFileSync} from "node:child_process";
import {readFileSync} from "node:fs";
import baseline from "./pre-commissioning-morphology.json" with {type:"json"};

const pinned = (revision,path) => execFileSync("git",["show",revision+":"+path],{encoding:"utf8"});
const withdrawn = /CONSTITUTIONINGABLY\s+AND\s+FURNISHMENTING-ABLE\s+RAIL\s+LINE\s+FROM\s+XT/i;
const formalRail = /^\s*(?:#+\s*)?(?:\*\*)?(THE CONSTITUTIONINGABLY[^\n]*RAIL LINE[^\n]*|THIS ONE CURVING[^\n]*RAIL LINE[^\n]*?)(?:\*\*)?\s*$/gm;

export function verifyMorphology(readback,document="") {
  assert.equal(readback.requiredBeforePrinting,true);
  assert.deepEqual(readback.applies,baseline.applies);
  for (const name of ["sources","inscriptions","corrections","unresolved","proposed","obstruction"])
    assert.ok(Array.isArray(readback[name]),"Missing morphology readback field: "+name);
  assert.ok(readback.sources.length>=baseline.sources.length,"The governing sources must be reopened.");
  assert.deepEqual(readback.sources.slice(0,baseline.sources.length),baseline.sources);
  const texts=readback.sources.map(({revision,path})=>{
    assert.match(revision,/^[0-9a-f]{40}$/);
    assert.ok(path && !path.startsWith("/"),"Each source needs a repository path.");
    return pinned(revision,path);
  });
  assert.equal(readback.inscriptions.length,baseline.inscriptions.length,"Retain all three differentiated inscriptions.");
  for (const [index,record] of readback.inscriptions.entries()) {
    const {source,line,exact}=record;
    const text=texts[source]?.split("\n")[line-1];
    assert.equal(text,"**"+exact+"**","Exact historical morphology, punctuation and directional office are required.");
    assert.deepEqual(record,baseline.inscriptions[index]);
  }
  assert.match(texts[0],/For this film, protect \*\*THE Rail Line\*\*\./);
  assert.ok(texts[1].includes("A separately adjudicated single composite formal title was not recovered."),
    "Preserve the recovered classification of the composite title.");
  assert.doesNotMatch(document,withdrawn,"The withdrawn title cannot stand as current morphology.");
  for(const match of document.matchAll(formalRail))
    assert.ok(readback.inscriptions.some(row=>row.exact===match[1].replace(/\*\*$/,"").trim()),
      "Unsupported formal RAIL LINE inscription: "+match[1]);
  return readback;
}

if (import.meta.url===new URL(process.argv[1]??"", "file:").href) {
  const record=process.argv[2]?JSON.parse(readFileSync(process.argv[2],"utf8")):baseline;
  const document=process.argv[3]?readFileSync(process.argv[3],"utf8"):"";
  verifyMorphology(record,document);
  console.log("Pre-commissioning morphology · exact RAIL LINE sources and readback verified.");
}
