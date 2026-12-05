import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import test from "node:test";
import { captureThingReturn, planThingApproach, resourceNavigationThing, sampleThingApproach } from
  "../../docs/architecture/inspectioning/one-working-machine/thing-navigation.mjs";
import { add, pitch, yaw } from "../../docs/architecture/inspectioning/one-working-machine/model.mjs";

const atlas = JSON.parse(readFileSync(new URL(
  "../../docs/architecture/inspectioning/one-working-machine/composition.json", import.meta.url)));
const thing = id => atlas.things.find(record => record.id === id);
const defaultCamera = {yaw: -34, pitch: -18, distance: 20, zoom: 1, x: 0, y: 0, center: null, projection: "volume"};
const aperture = {width: 780, height: 780};
const plan = (id, options = {}) => planThingApproach(thing(id), {
  camera: defaultCamera, machineCenter: atlas.center, aperture, ...options,
});
const close = (a, b) => assert.ok(Math.abs(a - b) < 1e-7, `${a} differs from ${b}`);
const point = (a, b) => a.forEach((value, index) => close(value, b[index]));

test("exact native Seat, FOUR CUBICAL and Table retain their centres and receive differentiated approaches", () => {
  const seat = plan("seat");
  const cubical = plan("quadrangling");
  const table = plan("table");
  assert.ok(seat.ok && cubical.ok && table.ok);
  assert.deepEqual(seat.anchor, thing("seat").anchor);
  assert.deepEqual(seat.sourceOrigin, [3, 1, -3]);
  for (const substitute of ["chair", "world", "monitor"]) assert.notDeepEqual(seat.anchor, thing(substitute).anchor);
  assert.deepEqual(cubical.anchor, [4.5, 4, -2.5]);
  assert.deepEqual(cubical.extent.spans, [4, 4, 4]);
  assert.deepEqual(table.anchor, [6, 3.02, -2]);
  assert.deepEqual(table.sourceOrigin, [6, 3, -2]);
  assert.ok(seat.camera.distance < table.camera.distance);
  assert.ok(table.camera.distance < cubical.camera.distance);
  for (const approach of [seat, cubical, table]) {
    const registered = thing(approach.id);
    assert.equal(approach.source, registered.source);
    assert.deepEqual(approach.string.pittoning, registered.anchor);
    assert.deepEqual(approach.camera.center, registered.anchor);
    assert.ok(approach.lettering.headline >= approach.lettering.detail * 1.7);
    assert.ok(approach.footprint.width > aperture.width * .2);
    for (const [x, y] of approach.footprint.projected) {
      assert.ok(Math.abs(x) <= aperture.width * .36 && Math.abs(y) <= aperture.height * .36);
    }
  }
});

test("native perspective fit follows signed Regarding and the available aperture", () => {
  const wide = plan("table");
  const narrow = plan("table", {aperture: {...aperture, usableWidth: 430, usableHeight: 580}});
  const above = plan("table", {camera: {...defaultCamera, projection: "plan"}});
  const opposite = plan("table", {reciprocal: true});
  assert.deepEqual(narrow.anchor, wide.anchor);
  assert.ok(narrow.camera.distance > wide.camera.distance);
  assert.ok(narrow.footprint.width <= 430 * .72);
  assert.equal(above.camera.pitch, 90);
  assert.notDeepEqual(above.footprint.projected, wide.footprint.projected);
  assert.notDeepEqual(opposite.string.toward, wide.string.toward);
  assert.notEqual(opposite.camera.distance, wide.camera.distance);
  const transformed = plan("seat", {transform: ([x, y, z]) => [-x, y, -z]});
  assert.deepEqual(transformed.anchor, thing("seat").anchor);
  point(transformed.camera.center, [-thing("seat").anchor[0], thing("seat").anchor[1], -thing("seat").anchor[2]]);
});

test("the eye travels one measured String and a further election can Return to the exact held locality", () => {
  const camera = {...defaultCamera, yaw: 131, pitch: 25, x: 18, y: -8, projection: "volume"};
  const previous = {camera, selection: "seat", pose: "seated", alternative: 0, section: {axis: "z", offset: -2.5},
    reading: {material: "room-string/19", turn: "TURN/1", revision: 14}};
  const retained = captureThingReturn(previous);
  const approach = plan("table", {camera});
  assert.ok(approach.string.length > 0);
  assert.deepEqual(sampleThingApproach(approach, 0).camera, approach.fromCamera);
  assert.deepEqual(sampleThingApproach(approach, 1).camera, approach.camera);
  for (const progress of [0, .25, .5, .75, 1]) {
    const reading = sampleThingApproach(approach, progress);
    const {center, distance, yaw: bearing, pitch: elevation} = reading.camera;
    point(reading.eye, add(center, yaw(pitch([0, 0, distance], -elevation), -bearing)));
    assert.deepEqual(reading, sampleThingApproach(approach, progress));
  }
  const deeper = plan("quadrangling", {camera: approach.camera});
  assert.deepEqual(deeper.string.from, approach.string.toward);
  assert.deepEqual(retained, previous);
  assert.notEqual(retained.camera, previous.camera);
  retained.camera.yaw = 0;
  assert.equal(previous.camera.yaw, 131);
});

test("an addressed Groundward resource stays attached to its exact source and finite support", () => {
  const resource = {id: "garden-meter", source: "private-garden-data", revision: "signed-revision-17", label: "Garden Meter"};
  const registration = thing("groundward-file");
  const support = thing("gallery-floor");
  const locator = {resource: resource.id, source: resource.source, revision: resource.revision, registration, support};
  const target = resourceNavigationThing(resource, locator);
  assert.equal(target.id, resource.id);
  assert.equal(target.source, resource.source);
  assert.equal(target.revision, resource.revision);
  assert.deepEqual(target.anchor, registration.anchor);
  assert.deepEqual(target.context.paths, support.paths);
  const directed = planThingApproach(target, {machineCenter: atlas.center, aperture, camera: defaultCamera});
  assert.deepEqual(directed.extent.spans, [0, 0, 0]);
  assert.ok(directed.contextExtent.radius > 0);
  assert.deepEqual(directed.camera.center, registration.anchor);
  assert.deepEqual(directed.string.pittoning, registration.anchor);
  assert.ok(directed.camera.distance < defaultCamera.distance);
  assert.equal(resourceNavigationThing(resource, {...locator, revision: "unrelated"}), null);
  assert.equal(resourceNavigationThing(resource, {...locator, support: thing("chair")}), null);
  assert.equal(resourceNavigationThing(resource, {...locator, registration: null}), null);
  assert.equal(plan("foreign").ok, false);
  assert.equal(planThingApproach({...thing("seat"), paths: []}, {machineCenter: atlas.center, aperture}).ok, false);
  assert.equal(plan("seat", {aperture: {width: 0, height: 780}}).ok, false);
  assert.equal(sampleThingApproach(plan("foreign"), .4), null);
});
