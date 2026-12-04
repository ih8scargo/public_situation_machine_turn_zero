import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import test from "node:test";
import {
  createFountainGeometry, fountainGaugeGeometry,
} from "../../docs/architecture/inspectioning/one-working-machine/fountain-geometry.mjs";
import office from "../../docs/architecture/inspectioning/one-working-machine/fourteenth-gauge-office.json" with {type: "json"};

const name = "THIS ONE OSCILLATIONING AIRINESS GAUGE";
const root = new URL("../../", import.meta.url);
const original = JSON.parse(readFileSync(new URL("docs/architecture/constitutional-invariants/ninth-geometry-witness.json", root)));
const near = (actual, expected) => assert.ok(Math.abs(actual - expected) < 1e-8, `${actual} differs from ${expected}`);

test("the Gauge's canonical identity and FOUR source govern matched signed readings", () => {
  const [four, six, eight] = original.gauge.references;
  const model = fountainGaugeGeometry(0, 12);
  const {station} = model;
  assert.equal(office.thing, "gauge");
  assert.equal(model.id, name);
  assert.equal(office.canonicalInscriptioning, name);
  assert.deepEqual(model.office, office);
  assert.equal(office.rail.station, office.identifiers.groundingLane);
  assert.deepEqual(model.samples.map(sample => sample.id), office.identifiers.angularSampleIds);
  assert.deepEqual(model.fixed.center, [6, 3, -2]);
  assert.deepEqual(model.center, [6, 3.02, -2]);
  assert.equal(station.address, 12);
  near(station.angle, 45);
  assert.deepEqual(station.reference, six.overlay[12]);
  assert.deepEqual(station.readings.map(reading => reading.toward), [four.overlay[12], six.overlay[12], eight.overlay[12]]);
  assert.ok(station.readings.every(reading => reading.from === station.reference));
  station.readings.forEach((reading, index) => near(reading.delta, [-.5, 0, .5][index]));
  assert.equal(model.mount, null);
  assert.equal(model.thresholds, null);
});

test("the 25 signed readings retain the same native source through reversible UP pivoting", () => {
  for (let index = 0; index <= 24; index += 1) {
    const flat = fountainGaugeGeometry(0, index);
    const pivoted = fountainGaugeGeometry(90, index);
    const {station} = pivoted;
    near(station.angle, 90 * index / 24);
    assert.equal(station.address, index);
    assert.deepEqual(pivoted.reference.points, flat.reference.points);
    for (const [sampleIndex, reading] of station.readings.entries()) {
      const source = flat.station.readings[sampleIndex];
      near(reading.radius, source.radius);
      near(reading.delta, source.delta);
      near(reading.toward[0], source.toward[0]);
      near(reading.toward[1] - flat.center[1], flat.center[2] - source.toward[2]);
      near(reading.toward[2], flat.center[2]);
    }
  }
  assert.throws(() => fountainGaugeGeometry(0, -1), /A04 angular address/);
  assert.throws(() => fountainGaugeGeometry(0, 13.5), /A04 angular address/);
  assert.throws(() => fountainGaugeGeometry(0, 25), /A04 angular address/);
  assert.throws(() => fountainGaugeGeometry(-90, 12), /bounded from 0° to 90°/);
});

test("the opposed seated return intersects the native Seat-back faces, while a raised ray misses", () => {
  const read = path => JSON.parse(readFileSync(new URL(path, root)));
  const original = read("docs/architecture/inspectioning/mixing-chamber-witness.json").gauge;
  const native = read("docs/architecture/inspectioning/machine-atlas/source-world.json").stock["cb:seat-back"];
  const {returnInspection} = fountainGaugeGeometry();
  const {stock, fromThere, fromTwo, raisedControl} = returnInspection;
  assert.deepEqual(stock.bounds, native.bounds);
  assert.equal(stock.revision, native.revision);
  assert.deepEqual(fromThere.from, original.from_there);
  assert.deepEqual(fromTwo.from, original.toward_two);
  for (const [reading, point, topGap] of [
    [fromThere, original.entry_from_there, original.rear_nearest_edge],
    [fromTwo, original.entry_from_two, original.near_nearest_edge],
  ]) {
    assert.equal(reading.interior, true);
    reading.point.forEach((value, index) => near(value, point[index]));
    near(reading.topGap, topGap);
  }
  assert.equal(raisedControl.interior, false);
  assert.ok(raisedControl.edgeMargin < 0);
  assert.deepEqual(fountainGaugeGeometry(90, 4).returnInspection, returnInspection);
});

test("Bellows Sectioning keeps the same material, independent of Gauge angle and physical authority", () => {
  const selected = {id: "local/read/7", output: {value: 9}, resource: {source: "same-origin", revision: "same-revision"}};
  const nearSection = createFountainGeometry({observed: selected, slice: 0});
  const farSection = createFountainGeometry({observed: selected, slice: 3});
  const gauge = fountainGaugeGeometry(64, 18);
  assert.equal(nearSection.bellows.current.angle, 0);
  assert.equal(farSection.bellows.current.angle, 36);
  assert.notDeepEqual(nearSection.bellows.current.center, farSection.bellows.current.center);
  assert.deepEqual(farSection.bellows.current.material, nearSection.bellows.current.material);
  assert.deepEqual(farSection.bellows.current.material, selected);
  assert.notEqual(gauge.station.angle, farSection.bellows.current.angle);
  assert.equal(farSection.actualReceipt, null);
  assert.equal(farSection.actualPassage, false);
});
