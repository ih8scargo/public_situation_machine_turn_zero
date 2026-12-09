import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {resolve} from "node:path";
import {pathToFileURL} from "node:url";
import {execFileSync} from "node:child_process";

const [checkoutArg, signedDoorWitness] = process.argv.slice(2);
const checkout = resolve(checkoutArg);
const sha = execFileSync("git", ["-C", checkout, "rev-parse", "HEAD"], {encoding: "utf8"}).trim();
assert.equal(sha, "e384826060146fbc6b1d967ba479c1c58e369a52");
const modelDir = "docs/architecture/inspectioning/one-working-machine";
const {fountainGaugeGeometry} = await import(pathToFileURL(resolve(checkout, modelDir, "fountain-geometry.mjs")));
const readJSON = path => JSON.parse(readFileSync(path, "utf8"));
const door = readJSON(signedDoorWitness);
assert.equal(door.candidate, sha);
assert.equal(door.gearing.arrival, null);

const sub = (a, b) => a.map((x, i) => x - b[i]);
const dot = (a, b) => a.reduce((sum, x, i) => sum + x * b[i], 0);
const norm = v => Math.hypot(...v);
const near = (a, b) => assert.ok(Math.abs(a - b) < 1e-10, `${a} differs from ${b}`);
const candidates = door.gearing.a.xt;
const shiftPairs = door.gearing.a.shifts.map(shift => shift.xtStations);
assert.deepEqual(shiftPairs, [[0, 1], [1, 4], [4, 5]]);
const chords = shiftPairs.map(([from, to]) => {
  const first = candidates.find(row => row.station === from);
  const last = candidates.find(row => row.station === to);
  return {from, to, chord: norm(sub(last.point, first.point))};
});
const outerResidual = chords.at(0).chord - chords.at(-1).chord;
assert.ok(outerResidual > 0.00009, "The surveyed Door must not certify exact equality.");
const half = [-0.5, 0, 0.5];

const samples = Array.from({length: 25}, (_, address) => {
  const rest = fountainGaugeGeometry(0, address);
  const returned = fountainGaugeGeometry(90, address);
  const {angle, readings} = rest.station;
  const theta = angle * Math.PI / 180;
  const outward = [Math.cos(theta), 0, -Math.sin(theta)];
  const differences = readings.map(({from, toward}, index) => {
    const difference = dot(sub(toward, from), outward);
    near(difference, half[index]);
    near(difference, returned.station.readings[index].delta);
    return difference;
  });
  assert.deepEqual(rest.reference.points, returned.reference.points);
  assert.equal(rest.thresholds, null);
  assert.equal(rest.mount, null);
  return {address, angle, differences};
});
assert.throws(() => fountainGaugeGeometry(0, 24.5), /A04 angular address/);

const gauge = fountainGaugeGeometry(0, 12);
assert.equal(gauge.returnInspection.fromThere.interior, true);
assert.equal(gauge.returnInspection.fromTwo.interior, true);
assert.equal(gauge.returnInspection.raisedControl.interior, false);
assert.deepEqual(gauge.fixed.center, door.scene.table.structural_table);
assert.deepEqual(gauge.center, door.scene.table.finished_table);
const gaugeToTable = sub(gauge.center, gauge.fixed.center);
assert.deepEqual(gaugeToTable.map(x => Number(x.toFixed(8))), [0, 0.02, 0]);

console.log(JSON.stringify({
  sha, scope: "registered geometry and finite comparison only",
  door: {id: door.gearing.door, shiftChords: chords, outerResidual, equalOuterAuthority: "new Human appointment"},
  gauge: {
    id: gauge.id, structuralDatum: gauge.fixed.center, skinDatum: gauge.center, gaugeToTable,
    exactSourceIds: gauge.office.identifiers.angularSampleIds,
    samples, finiteReturn: gauge.returnInspection, threshold: gauge.thresholds, mount: gauge.mount
  }
}, null, 2));
