import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import test from "node:test";

import { fountainGaugeGeometry } from "../../../../docs/architecture/inspectioning/one-working-machine/fountain-geometry.mjs";
import { distance, dot, sub } from "../../../../docs/architecture/inspectioning/one-working-machine/model.mjs";
import { makeMotor, motorInitial, readMotor } from "../../../../docs/architecture/inspectioning/one-working-machine/motor.mjs";
import { operate, rotate } from "../../../../docs/architecture/inspectioning/one-working-machine/operating.mjs";
import { issuing } from "../../../../docs/architecture/inspectioning/one-working-machine/refinement.mjs";

const root = new URL("../../../../", import.meta.url);
const machine = new URL("docs/architecture/inspectioning/one-working-machine/", root);
const read = url => JSON.parse(readFileSync(url));
const registers = read(new URL("register.json", machine));
const sources = read(new URL("sources.json", machine));
const inputs = Object.fromEntries(Object.entries(sources).filter(([, entry]) => entry.geometry)
  .map(([id, entry]) => [id, read(new URL(entry.path, root))]));
const { id, widthExtent, thickness } = issuing(inputs, registers);
const prior = operate(inputs, registers, { id, width: widthExtent, thickness });
const motor = makeMotor(inputs, registers, prior);
const raw = readMotor(motor, motorInitial).regard.arc;
const addresses = [24, 25, 26, 27, 28];
const close = (left, right) => assert.ok(Math.abs(left - right) < 1e-9, `${left} ≠ ${right}`);

function peak(samples, order, references, up) {
  assert.deepEqual(samples.map(row => row.station), order, "Station identity and order");
  for (const row of samples) {
    assert.ok(distance(row.reference, references.get(row.station)) < 1e-9, "Station/reference match");
  }
  return samples
    .map(row => ({ station: row.station, signedUp: dot(sub(row.particular, row.reference), up) }))
    .reduce((greatest, row) => Math.abs(row.signedUp) > Math.abs(greatest.signedUp) ? row : greatest);
}

test("the actual Motor emits the two endpoint labels and leaves the peak unnamed", () => {
  assert.deepEqual(raw.map(row => row.station), [24, 28, undefined, undefined, undefined]);
  const largest = raw.reduce((a, b) => Math.hypot(...b.delta) > Math.hypot(...a.delta) ? b : a);
  assert.equal(largest.station, undefined);
  close(largest.delta[1], 0.050);
});

test("the addressed source comparison reports Station 26 and rejects bad joins", () => {
  const prepared = read(new URL("motor-witness.json", machine)).neutral.arc;
  const refs = new Map(prepared.map((row, index) => [addresses[index], row.reference]));
  const samples = prepared.map((row, index) => ({ ...row, station: addresses[index] }));
  for (const [rows, order] of [[samples, addresses], [samples.toReversed(), addresses.toReversed()]]) {
    const greatest = peak(rows, order, refs, [0, 1, 0]);
    assert.equal(greatest.station, 26);
    close(greatest.signedUp, 0.050);
  }
  assert.throws(() => peak(samples.slice(1), addresses, refs, [0, 1, 0]), /Station identity/);
  assert.throws(() => peak([samples[0], samples[0], ...samples.slice(2)], addresses, refs, [0, 1, 0]), /Station identity/);
  assert.throws(() => peak(samples.toReversed(), addresses, refs, [0, 1, 0]), /Station identity/);
  assert.throws(() => peak([samples[0], {...samples[1], reference: samples[2].reference}, ...samples.slice(2)],
    addresses, refs, [0, 1, 0]), /Station\/reference/);
});

test("the 90-degree OAG pivot preserves the SIX Gauge and exactly reverses", () => {
  for (const [index, address] of [0, 3, 6, 9, 12].entries()) {
    const flat = fountainGaugeGeometry(0, address);
    const raised = fountainGaugeGeometry(90, address);
    assert.deepEqual(raised.center, flat.center);
    assert.deepEqual(raised.axis, flat.axis);
    close(raised.station.angle, 11.25 * index);
    close(raised.station.readings.find(row => row.bearing === 6).radius, 1.5);
    const centered = sub(raised.station.reference, raised.center);
    const restored = rotate(centered, raised.axis, -90);
    close(distance(restored, sub(flat.station.reference, flat.center)), 0);
    assert.equal(raised.mount, null);
  }
});
