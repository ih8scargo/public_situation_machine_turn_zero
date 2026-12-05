import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { test } from "node:test";
import {
  apertureRegistration, pocketingGeometry, nextLocality, shimmerReading, wedgingComparison
} from "../../docs/architecture/inspectioning/one-working-machine/inhabiting-stage.mjs";

const read = path => JSON.parse(readFileSync(new URL(path,import.meta.url)));
const source = read("../../docs/architecture/inspectioning/one-working-machine/composition.json");
const witness = read("../../docs/architecture/constitutional-invariants/ninth-geometry-witness.json");
const records = new Map(source.things.map(item=>[item.id,item]));
const datum = {seam:witness.optics.seam,outbearing:witness.optics.outbearing,measures:witness.measures};

test("the native monitor and FOUR SEAM are independent, with immutable TWO, FOUR and PERCH charts",()=>{
  const aperture = apertureRegistration(source,datum);
  assert.deepEqual(aperture.fullWidth,[[1,2.4,-1],[5,2.4,-1]]);
  assert.deepEqual(aperture.monitorBar,[[1.8,2.4,-1],[4.2,2.4,-1]]);
  assert.deepEqual(aperture.center,[3,2.4,-1]);
  assert.deepEqual(aperture.ninth,[[1.8,1.5,-1],[4.2,1.5,-1],[4.2,3.3,-1],[1.8,3.3,-1],[1.8,1.5,-1]]);
  assert.deepEqual(aperture.cross.slice(0,4),witness.measures.cross.corners);
  assert.deepEqual(aperture.crossing.slice(0,4),witness.measures.crossing.corners);
  assert.deepEqual(aperture.xtTowardsYt,[witness.road.from,witness.road.toward]);
  assert.deepEqual(aperture.perch,[[4.5,8,0],[4.5,6.5,1.5]]);
  assert.equal(apertureRegistration(source,{...datum,seam:null}),null);
  assert.equal(apertureRegistration(source,{...datum,outbearing:{perch:{path:[]}}}),null);
});

test("the COB samples a copy toward HERE without moving the World or mounting a foreign chart",()=>{
  const world = records.get("world");
  const native = JSON.stringify(world);
  const destination = [3,2.4,-1];
  const sample = pocketingGeometry(world,destination,2);
  assert.equal(sample.scale,.25);
  assert.deepEqual(sample.destination,destination);
  assert.deepEqual(sample.source,world.anchor);
  assert.equal(sample.paths[0][1][1]-sample.paths[0][0][1],2);
  assert.equal(JSON.stringify(world),native);
  assert.equal(pocketingGeometry({...world,chart:"separate"},destination,2),null);
});

test("signed one-step Regarding through preceding Footings cannot traverse indefinitely",()=>{
  assert.equal(nextLocality(records,"world",1),"here-approaching");
  assert.equal(nextLocality(records,"world",-1),null);
  assert.equal(nextLocality(records,"standing-footing-1",-1),"here-approaching");
  assert.equal(nextLocality(records,"standing-footing-1",1),"standing-footing-2");
  assert.equal(nextLocality(records,"gallery-floor",1),null);
  assert.equal(nextLocality(records,"world",9),null);
});

test("SHIMMERING comparison is bounded by signed Ray, separate light, seated plane and PIVOTING",()=>{
  const data = {pointing:[0,0,0],target:[1,0,1],eyeRay:[[0,0,0],[0,0,1]],
    lightRay:[[0,0,0],[1,0,0]],seated:[0,0,0],normal:[0,0,1],pivotRate:0};
  assert.deepEqual(shimmerReading(data),
    {available:true,eyeSeparation:45,incidence:45,halfSpace:1,pivotRate:0,cone:82});
  assert.equal(shimmerReading({...data,target:[3,0,1],pivotRate:360}).available,false);
  assert.equal(shimmerReading({...data,normal:[0,0,-1]}).available,false);
  assert.equal(shimmerReading({...data,target:[0,0,0]}),null);
  assert.equal(shimmerReading({...data,pivotRate:900}).pivotRate,360);
});

test("the prospective WEDGING measures its widening only in the inherited TWO Cross chart",()=>{
  const stage=apertureRegistration(source,datum);
  const from=[3,1,0], toward=[3,1,1];
  const [head,tail,...sides]=wedgingComparison(from,toward,stage);
  assert.deepEqual(head[0],head.at(-1));
  assert.deepEqual(tail[0],tail.at(-1));
  assert.deepEqual(sides[0],[head[0],tail[0]]);
  assert.ok(tail[1][0]-tail[0][0] > head[1][0]-head[0][0]);
  const [,reduced]=wedgingComparison(from,toward,stage,54);
  assert.ok(reduced[1][0]-reduced[0][0] < tail[1][0]-tail[0][0]);
});
