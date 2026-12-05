import assert from "node:assert/strict";
import {createHash} from "node:crypto";
import {readFileSync, writeFileSync} from "node:fs";

const root = new URL("../../../../", import.meta.url);
const read = path => readFileSync(new URL(path, root), "utf8");
const atlas = "docs/architecture/inspectioning/one-working-machine/";
const files = {
  sweep: "priv/grounding/eighteenth/responsive-registration.json",
  civic: "priv/grounding/eighteenth/civic-registration.json",
  support: atlas + "seventeenth-f-ledger.json",
  bow: atlas + "seventeenth-e-evidence.json",
  fountain:atlas + "fountain-geometry-sources.json",
  reciprocal: "docs/architecture/constitutional-invariants/round-twelve-geometry.md",
  landing: "docs/architecture/geometry/room-inspection-2026-11-16.md",
};
const sources = Object.fromEntries(Object.entries(files).map(([key,path]) => [
  key, {path, sha256:createHash("sha256").update(read(path)).digest("hex")}
]));
const evidence = JSON.parse(read(files.bow));
const {bridge, frozen} = JSON.parse(read(files.support));
const {cylinder, doors, pointer} = JSON.parse(read(files.sweep));
const valveSite = JSON.parse(read(files.fountain)).route.course.find(site => site.id === "Groundward Selectioning Valve");
assert.ok(valveSite);
const {registration} = JSON.parse(read(files.civic));

assert.ok(read(files.reciprocal).includes("PRETEND Seat `[3,1,1]`, Eye `[3,1.63,1]`"));
assert.ok(read(files.reciprocal).includes("[x,y,z] → [x,y,-2-z]"));
assert.ok(read(files.landing).includes("`[3,0,-3]`, radius1.5"));
assert.deepEqual(bridge.door.trialRim.slice(0,4), cylinder.points);
assert.deepEqual(bridge.stages[0], cylinder.threshold);

const registrationing = {
  baseline:"d722abf78618bef60daf5954392a64299ee9b414",
  authority:"Nineteenth §§ TWO–SIX",
  sources,
  planes:evidence.planes.filter(plane => ["grounded-HERE","constitutional:HERE"].includes(plane.id)),
  seats:{A:evidence.origins.seat, B:[3,1,1]},
  eyes:{A:evidence.world.eye, B:[3,1.63,1]},
  seam:bridge.tuple.seam.path,
  cross:bridge.tuple.cross.point,
  landing:{center:evidence.origins.groundward, radius:1.5, receivingSeam:-1},
  bow:evidence.bow,
  mixing:{shape:bridge.mixing.cylinders, axle:evidence.mixing.axle, nativeRim:bridge.door.nativeRim,
    through:bridge.stages, sections:bridge.sections, profiles:bridge.profile, clearance:bridge.door.clearance,
    seatRefusal:bridge.mount.nativePan, installed:bridge.installed, receipt:bridge.receipt,
    valve:{site:valveSite, before:frozen.record.before.lockings, at:frozen.record.at.lockings}},
  doors:[cylinder, doors[0]],
  pointer,
  cob:{point:registration.cob.point, paths:registration.cob.paths},
  material:{...evidence.material, id:evidence.material.material,
    sourceRevision:evidence.predecessor, lineage:frozen.record.before.pin},
};
const target = new URL("priv/grounding/nineteenth-registration.json",root);
const text = JSON.stringify(registrationing) + "\n";
if(process.argv.includes("--write")) writeFileSync(target,text);
else assert.equal(readFileSync(target,"utf8"), text, "Nineteenth registration must retain the exact inherited evidence");
