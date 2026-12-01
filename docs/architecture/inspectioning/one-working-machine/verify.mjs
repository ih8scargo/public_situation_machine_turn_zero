const repoRoot = new URL("../../../../", import.meta.url);
import assert from "node:assert/strict";
import { createHash } from "node:crypto";
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { arcPair, arrivalStock, chart, course, cross, custody, distance, dot, embodied,
  initial, planes, valveSection } from "./model.mjs";

import { authority, gallery, issuing, presentation, resolution, roomFor } from "./refinement.mjs";

const options = process.argv.slice(2);
if (options.length && (options.length !== 2 || options[0] !== "--ref")) {
  throw Error("Usage: node verify.mjs [--ref <local Git ref>]");
}
const root = fileURLToPath(repoRoot);
const read = file => JSON.parse(readFileSync(new URL(file, import.meta.url), "utf8"));
const lock = read("sources.json"), register = read("register.json");
const get = path => options.length ?
  execFileSync("git", ["show", options[1] + ":" + path], {cwd: root, stdio: ["ignore", "pipe", "pipe"]}) :
  readFileSync(new URL(path, repoRoot));
const data = {};
const drift = [];
const successors = new Set(Object.values(lock).map(source => source.supersedes).filter(Boolean));
const applicable = Object.entries(lock).filter(([key, source]) =>
  options.length ? !source.supersedes : !successors.has(key));
for (const [key, source] of applicable) {
  try {
    const bytes = get(source.path);
    const hash = createHash("sha256").update(bytes).digest("hex");
    if (hash !== source.sha256) drift.push(source.path);
    if (source.geometry) data[key] = JSON.parse(bytes);
  } catch {
    drift.push(source.path + " · unavailable");
  }
}
if (drift.length) {
  console.error("Atlas source correspondence needs review in " + (options[1] ?? "the worktree") + ":");
  for (const path of drift) console.error("  " + path);
  process.exit(1);
}
const close = (a, b) => assert.ok(Math.abs(a - b) < 1e-10, a + " != " + b);
const near = (a, b) => close(distance(a, b), 0);
const { world, joints, rail, reference } = data;
assert.equal(world.world, joints.world);
assert.equal(world.world, rail.world);
assert.equal(world.world, reference.world);
assert.equal(world.rigid_six, joints.six);
assert.equal(world.frozen, joints.frozen);
assert.equal(world.frozen, reference.frozenPose);
const measure = chart(register, world);
assert.deepEqual([measure.here, measure.toward, measure.six, measure.eight,
  measure.quadrangling, measure.crossing, measure.margin], [4, 4, 6, 8, 4, 2, 1]);
assert.deepEqual(measure.A, [[0, 0], [4, 4]]);
assert.deepEqual(measure.B, [[0, 4], [4, 0]]);
assert.notDeepEqual(measure.B, measure.A.toReversed());
close(measure.referenceChord, 4 * Math.SQRT2);
close(measure.inheritedChord, 6 * Math.SQRT2);
close(measure.bodyElevation, 35.264389682754654);
assert.equal(measure.seatToSeam, null);
assert.equal(measure.seamOrdinate, null);
assert.equal(measure.mountedAxes, null);
assert.deepEqual(register.ninthAddresses, {human:[0, 0], camera:[8, 0], apron:[0, 8]});
assert.deepEqual(register.relations, ["XT TO XT", "XT TOWARD XT", "XT TOWARD YT", "YT TOWARD YT", "YT TOWARD XT"]);
assert.deepEqual([register.dimensions.up, register.dimensions.out, register.dimensions.footingTurn,
  register.dimensions.framingTurn, register.dimensions.cobAboveTable], [1, 1, .125, .25, 1]);

const referencePlanes = planes(data);
close(dot(register.axes.ground, register.axes.nearTrial), 0);
close(referencePlanes.depth, 1.5);
const original = JSON.stringify(data);
const base = embodied(data, initial);
const moved = embodied(data, {...initial, headYaw: 34, headPitch: 13, torso: -12});
near(base.seat, moved.seat);
near(base.contact, moved.contact);
assert.ok(distance(base.ray, moved.ray) > 0.2);
assert.equal(moved.uppermost, null);
assert.equal(moved.headZero, null);
close(dot(moved.ray, moved.right), 0);
close(dot(moved.ray, moved.up), 0);
near(cross(moved.right, moved.up), moved.ray);
assert.deepEqual(embodied(data, initial), base);

const ribbon = course(data, "ribbon"), track = course(data, "rail");
assert.deepEqual([ribbon[0].id, ribbon.at(-1).id, ribbon.length], ["R58 /55", "R58 /88", 34]);
assert.deepEqual([track[0].id, track.at(-1).id, track.length],
  ["flick-to-approach-v2/000", "flick-to-approach-v2/168", 169]);
for (const f of [...ribbon, ...track]) {
  for (const axes of [[f.up, f.normal], [f.width, f.normal], [f.up, f.width]]) close(dot(...axes), 0);
}
for (const f of ribbon) {
  assert.equal(f.vertices.length, 4);
  for (const v of f.vertices) close(dot(v.map((n, i) => n - f.center[i]), f.normal), 0);
}
assert.ok(track.slice(1).every((sample, i) => sample.distance > track[i].distance));
const arc = arcPair(data, register);
near(arc.points[0], arc.trial[0]);
near(arc.points.at(-1), arc.trial.at(-1));
close(arc.delta, reference.accountComparisons.seventh.delta);
assert.equal(JSON.stringify(data), original);

const first = arrivalStock(register, 0), folded = arrivalStock(register, 5);
assert.deepEqual(first.diagonal, folded.diagonal);
assert.deepEqual(first.retained, folded.retained);
assert.notDeepEqual(first.flap, folded.flap);
assert.deepEqual(arrivalStock(register, 0), first);
close(joints.axle.panOverlap[1][1] - joints.axle.panOverlap[0][1], .025);
close(valveSection(1).margin, .025);
close(valveSection(11 / 12).margin, 0);
assert.match(custody("recipient").source, /^Withheld/);
assert.match(custody("revoked").projected, /^Withheld/);
assert.match(custody("return").here, /^Retained/);
assert.ok(["origin", "return", "recipient", "revoked"]
  .every(actor => custody(actor).consequence === "No receipt · no newly acquired Standing"));
assert.deepEqual(register.material.map(([wording]) => wording),
  ["JUST PRETEND FROM HERE", "PRETENDING FOR PRETENDING FROM HERE", "PRETENDINGING FOR REAL FROM HERE"]);
for (const entry of register.evidence) assert.ok(lock[entry.source], entry.id);
assert.equal(new Set(register.evidence.map(({id}) => id)).size, register.evidence.length);

console.log(applicable.length + " source fingerprints agree with " + (options[1] ?? "the worktree") + ".");
console.log("Dimensions, five Relationings, crossed diagonals, fixed planes, embodied separation, 34 R58 and 169 RAIL frames passed.");
console.log("End-fixed arc, retained fold, portal/stock controls, fixture custody and exact material Inscriptionings passed.");

const constitutionLine = resolution(data);
near(constitutionLine.ground, [2.625, 0, -3.80625]);
assert.equal(constitutionLine.monitorInside, false);
assert.equal(constitutionLine.signedMount, null);
assert.ok(distance(constitutionLine.ground, data.world.fixed.zero_one[0]) > .8);
assert.ok(distance(constitutionLine.ground, data.world.fixed.zero_one[1]) > .8);
const seated = embodied(data, initial);
const steered = embodied(data, {...initial, headYaw: 40, headPitch: -15});
assert.ok(distance(seated.ray, steered.ray) > .2);
assert.deepEqual(resolution(data), constitutionLine);

const alongZ = gallery(data, register, "Z", 1);
const alongX = gallery(data, register, "X", 11/12);
near(alongZ.straight.from, [6, 1.5, -3.5]);
near(alongX.straight.from, [4.5, 1.5, -2]);
near(alongX.table, alongZ.table);
close(alongZ.straight.chord, 1.5 * Math.SQRT2);
close(alongZ.residual, 1.37);
close(alongZ.bridgeToMonitor, .5);
assert.deepEqual(alongX.crossing, {center:0, material:[-.5,.5], axis:null});
assert.ok(Math.min(...Object.values(alongX.misses), ...Object.values(alongZ.misses)) > 1.3);
assert.deepEqual([alongZ.quarterDegrees, alongZ.footingDegrees, alongZ.riseDegrees], [90,45,45]);
assert.equal(alongZ.commonLevel, null);
assert.equal(alongZ.threeEndpoints, null);
assert.equal(alongZ.nextLandinging, null);
assert.equal(alongZ.actualCageEntrance, null);
close(alongZ.panOverlap, alongX.panOverlap);
close(alongZ.portal.margin, .025);
close(alongX.portal.margin, 0);
assert.ok(gallery(data, register, "Z", 0).portal.margin < 0);

const issue = issuing(data, register);
assert.equal(issue.id, "R58 /63");
close(issue.widthExtent, .12);
close(issue.thickness, .02);
close(distance(...issue.line), .12);
near(issue.point, issue.line[0].map((v,i) => (v + issue.line[1][i])/2));
close(dot(issue.width, issue.normal), 0);
assert.equal(issue.payout, null);
assert.equal(issue.aperture, null);
assert.equal(issue.receipt, null);
for (const [w,h,pixels] of [[800,400,[500,250]],[300,450,[225,262.5]]]) {
  const display = presentation(measure.here, w,h,pixels);
  assert.equal(display.side, 4);
  assert.deepEqual(display.local, [1,-.5]);
  assert.deepEqual(issuing(data, register), issue);
}

assert.deepEqual(Object.values(register.refinement.postures).map(([name]) => name),
  ["CLASPING","UN-CLASPING","COMMON ONWARD"]);
assert.notEqual(roomFor("ROOMING A").reading, roomFor("ROOMING B").reading);
assert.match(authority("origin","desktop",true,true).device,/unavailable/);
assert.match(authority("revoked","result",true,true).harbor,/withheld/);
assert.equal(authority("origin","result",true,true).acquisition, authority("origin","result",false,false).acquisition);
assert.ok(distance(data.standing.harbor,data.body.hands["grip to Needle storage"].target) > 1);
assert.equal(JSON.stringify(data), original);
console.log("Refurnishmenting checks passed: straight distinct line, Gallery axes and preserved stock, HALF/residual, finite issuing, display inverse and simulated authority.");
