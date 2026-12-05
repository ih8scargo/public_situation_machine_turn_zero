import assert from "node:assert/strict";
import { createHash } from "node:crypto";
import { readFileSync } from "node:fs";
import test from "node:test";
import { createFountainGeometry, fountainGaugeGeometry, fountainReadback, verifyFountainGeometry, FOUNTAIN_GEOMETRY_SOURCES } from
  "../../docs/architecture/inspectioning/one-working-machine/fountain-geometry.mjs";
import { VAMP_SOURCES } from "../../docs/architecture/inspectioning/one-working-machine/vamp-geometry.mjs";

const root = new URL("../../", import.meta.url);
const bytes = name => readFileSync(new URL(FOUNTAIN_GEOMETRY_SOURCES.sources[name].path, root));
const evidence = name => JSON.parse(bytes(name));
const close = (got, expected) => assert.ok(Math.abs(got - expected) < 1e-8, `${got} differs from ${expected}`);
const near = (got, expected) => got.forEach((value, index) => close(value, expected[index]));
const distance = (from, toward) => Math.hypot(...from.map((value, i) => value - toward[i]));

function appointment(choice, [u, v], revision, phase) {
  const source = {file: "private:test-source", revision: "exact-authored-source"};
  const chart = original => ({id: original.id, revision: original.revision,
    anchor: original.center.map((value, i) => value + u * original.basis[0][i] + v * original.basis[1][i])});
  const cross = chart(VAMP_SOURCES.cross);
  return {term: "TERM-" + revision, turn: "TURN-1", source, sourceRevision: source.revision, material: "material-one",
    revision, text: "Same retained Chair", phase, placement: {path: [[1, 2, 3], [4, 5, 6]]},
    wedging: {choice, cross, anchor: cross.anchor, crossing: chart(VAMP_SOURCES.crossing)}};
}

const prior = appointment("center", [0, 0], 1, "qualified");
const next = appointment("above", [0, .5], 2, "staging");

test("raw predecessor records are exact and keep independent native references", () => {
  for (const [id, {sha256}] of Object.entries(FOUNTAIN_GEOMETRY_SOURCES.sources)) {
    assert.equal(createHash("sha256").update(bytes(id)).digest("hex"), sha256, id);
  }
  const model = createFountainGeometry();
  const motor = evidence("motor").composition;
  const native = evidence("operating").nativePoses[24];
  assert.deepEqual(model.body.seat, motor.seat);
  assert.deepEqual(model.body.sacral, motor.sacral);
  assert.deepEqual(model.table.path, evidence("ninth").measures.table.path);
  assert.deepEqual(model.landmarks.harbor.perch, evidence("perch").perchTrial.ray);
  assert.deepEqual(model.landmarks.five.stand, evidence("tuple").correspondences[1].stand);
  assert.notEqual(model.landmarks.five.stand.id, model.landmarks.five.purchase.id);
  assert.deepEqual(model.landmarks.five.upOut, [0, 1, 1]);
  assert.deepEqual(model.landmarks.ground.fromOneThroughZero, [motor.seat, motor.ground]);
  assert.notDeepEqual(model.landmarks.ground.zero, model.landmarks.ground.worldZero);
  assert.deepEqual(model.landmarks.ceiling.crossing, [3, 6.75, -2.3]);
  assert.equal(model.landmarks.ceiling.roof, "HELD");
  assert.deepEqual(model.joint.nativeRefusal, {station: 24, ...native.refusal});
  close(model.joint.nativeRefusal.margin, -.15);
  assert.deepEqual(verifyFountainGeometry(model), []);
});

test("independent waist Reach and Regarding carry a COB bearing at the fixed Seat", () => {
  const baseline = createFountainGeometry({prospective: next, standing: prior});
  const waist = createFountainGeometry({prospective: next, standing: prior, waist: 30});
  const regarding = createFountainGeometry({prospective: next, standing: prior, regarding: {yaw: -45, pitch: 20}});
  const hipSpan = evidence("seventh").hipSpacing;
  for (const geometry of [baseline, waist, regarding]) {
    assert.deepEqual(geometry.body.seat, [3, 1, -3]);
    assert.deepEqual(geometry.body.sacral, baseline.body.sacral);
    assert.deepEqual(geometry.body.seatGeometry, baseline.body.seatGeometry);
    assert.deepEqual(geometry.A.seat, geometry.B.seat);
    assert.deepEqual(geometry.A.eye, geometry.B.eye);
    assert.ok(geometry.A.bearing[1] > 0);
    assert.ok(geometry.B.bearing[1] < 0);
    assert.deepEqual(geometry.table.eye, [6, 6, -2]);
    close(distance(geometry.body.hips.left, geometry.body.hips.right), hipSpan);
    close(distance(geometry.body.reach.from, geometry.body.reach.toward), .5);
    assert.deepEqual(geometry.backPlane, baseline.backPlane);
    assert.deepEqual(verifyFountainGeometry(geometry, {prospective: next, standing: prior}), []);
  }
  assert.notDeepEqual(waist.body.hips, baseline.body.hips);
  assert.notDeepEqual(waist.body.reach.region, baseline.body.reach.region);
  assert.deepEqual(regarding.body.reach, baseline.body.reach);
  assert.deepEqual(regarding.body.hips, baseline.body.hips);
  assert.notDeepEqual(regarding.body.regarding.direction, baseline.body.regarding.direction);
  assert.notEqual(waist.body.cob.angle, baseline.body.cob.angle);
  assert.notEqual(regarding.body.cob.angle, baseline.body.cob.angle);
});

test("each materially different signed WEDGING recalculates the staged Table plane independently of exact B custody", () => {
  const prospective = createFountainGeometry({prospective: prior});
  const before = JSON.stringify(prior);
  const concurrent = createFountainGeometry({prospective: next, standing: prior});
  const qualified = createFountainGeometry({standing: next});
  assert.equal(JSON.stringify(prior), before);
  assert.equal(prospective.B.material, null);
  assert.equal(prospective.backPlane.overAcross, null);
  assert.equal(prospective.B.prospectivePlane, prospective.backPlane.prospective);
  assert.equal(concurrent.B.material.term, prior.term);
  assert.deepEqual(concurrent.B.material.source, prior.source);
  assert.deepEqual(concurrent.B.material.placement, prior.placement);
  assert.equal(concurrent.A.material.term, next.term);
  assert.notDeepEqual(concurrent.backPlane.prospective.corners, concurrent.backPlane.constituted.corners);
  assert.deepEqual(concurrent.backPlane.constituted.corners, prospective.backPlane.prospective.corners);
  assert.deepEqual(qualified.backPlane.constituted.corners, concurrent.backPlane.prospective.corners);
  assert.deepEqual(qualified.backPlane.overAcross, qualified.backPlane.constituted.outline);
  assert.deepEqual(concurrent.backPlane.prospective.from, next.wedging.anchor);
  assert.deepEqual(concurrent.backPlane.prospective.route[1], next.wedging.crossing.anchor);
  assert.deepEqual(concurrent.B.mappedRay[0], evidence("motor").composition.tube.under);
  assert.deepEqual(concurrent.B.mappedRay[1], concurrent.backPlane.constituted.center);
  for (const plane of [concurrent.backPlane.prospective, concurrent.backPlane.constituted]) {
    for (const corner of plane.corners) close(corner[1], 3.02);
    assert.ok(plane.support.bore > 0 && plane.support.rim > 0);
    close(distance(plane.corners[0], plane.corners[1]), .25);
  }
  const unknown = structuredClone(next);
  unknown.wedging.cross.revision = "another-chart";
  assert.throws(() => createFountainGeometry({prospective: unknown}), /inherited signed TWO Cross/);
  const displaced = structuredClone(next);
  displaced.wedging.crossing.anchor[2] += .1;
  assert.throws(() => createFountainGeometry({prospective: displaced}), /outside its matching signed appointment/);
});

test("native Bellows succession conducts the same computational record and Gauge Pivot UP is independent", () => {
  const observed = {id: "local-observation-3", result: {total: 12.4}, source: {fixture: "private-Fountain", revision: "rev-3"}};
  const geometry = [0, 1, 2, 3].map(slice => createFountainGeometry({observed, slice, standing: prior}));
  const native = evidence("ninth").optics.eyes.bellows;
  assert.deepEqual(geometry.map(model => model.bellows.current.angle), [0, 12, 24, 36]);
  geometry.forEach(({bellows, B}, index) => {
    assert.deepEqual(bellows.current.material, observed);
    assert.deepEqual(bellows.current.center, native.sections[index].center);
    assert.deepEqual(bellows.current.basis, native.sections[index].basis);
    close(distance(bellows.current.corners[0], bellows.current.corners[1]), .62);
    close(distance(bellows.current.materialSection[0], bellows.current.materialSection[1]), .06);
    assert.equal(bellows.mount, null);
    assert.equal(B.material.term, prior.term);
  });
  assert.deepEqual(fountainReadback(geometry[3]).bellows.basis, native.sections[3].basis);
  const resting = fountainGaugeGeometry();
  const pivot = fountainGaugeGeometry(90);
  assert.deepEqual(resting.samples.map(({points}) => points), evidence("ninth").gauge.references.map(({overlay}) => overlay));
  assert.deepEqual(pivot.reference.points, resting.reference.points);
  assert.equal(pivot.reference.radius, 1.5);
  assert.equal(pivot.reference.pivoted.length, 25);
  assert.ok(pivot.reference.pivoted.every(value => Math.abs(value[2] - pivot.center[2]) < 1e-8));
  pivot.reference.pivoted.forEach((value, index) => close(distance(value, pivot.center), distance(pivot.reference.points[index], pivot.center)));
});

test("the model reproduces signed Table contact, both inherited controls and the bounded elevated alternative", () => {
  const source = evidence("motor").composition.tube;
  const upright = createFountainGeometry({standing: prior});
  const twisted = createFountainGeometry({standing: prior, transfer: "half-twist"});
  const elevated = createFountainGeometry({standing: prior, transfer: "raised-half-twist"});
  close(upright.joint.support.ribbonLowY, 3.02);
  close(upright.joint.support.radialMargin.bore, source.table.marginFromBore);
  close(upright.joint.support.radialMargin.rim, source.table.marginAtRim);
  close(upright.joint.current.margin, .008);
  close(twisted.joint.current.margin, -.016);
  near(upright.joint.current.point, source.marking.atTable);
  near(twisted.joint.current.point, source.marking.turnedAtTable);
  assert.deepEqual(elevated.joint.representative.leading, source.marking.leading);
  assert.deepEqual(elevated.joint.representative.trailing, source.marking.trailing);
  assert.deepEqual(elevated.joint.representative.loop, source.marking.upperLoop);
  assert.deepEqual(elevated.joint.ribbon, source.course.map(section => section.point));
  assert.equal(elevated.joint.current.angle, 180);
  close(elevated.joint.current.margin, .024);
  close(elevated.joint.alternative.envelopeMargin, .05 - Math.hypot(.03, .03));
  close(elevated.joint.alternative.returnedTwistedMargin, -.016);
  assert.equal(elevated.joint.alternative.supportedReception, false);
  assert.equal(elevated.joint.current.markingReceipt, null);
  assert.equal(elevated.joint.current.relinquished, false);
  const clearance = Array.from({length: 101}, (_, index) => {
    const {current} = createFountainGeometry({transfer: "raised-half-twist", transferProgress: index / 100}).joint;
    const angle = current.angle * Math.PI / 180;
    const extent = .03 * (Math.abs(Math.sin(angle)) + Math.abs(Math.cos(angle)));
    return current.frame.origin[1] + current.lift - extent - 3.02;
  });
  assert.ok(Math.min(...clearance) >= elevated.joint.alternative.envelopeMargin - 1e-8);
  assert.equal(createFountainGeometry({transferProgress: 0}).joint.current.contact, false);
  assert.equal(createFountainGeometry({transferProgress: .4}).joint.current.contact, true);
  assert.equal(elevated.actualPassage, false);
});

test("independent omissions and substitutions refuse", () => {
  const withBoth = {prospective: next, standing: prior};
  const original = createFountainGeometry(withBoth);
  const controls = [
    [model => {model.body.seatGeometry[0][0][0] += .1}, /fixed Traversaling Seat/],
    [model => {model.body.hips.left[0] += .1}, /HIP placement/],
    [model => {model.B.seat = [3, 1, 1]}, /fixed Traversaling Seat/],
    [model => {model.B.bearing = model.A.bearing}, /seated A\/B Regarding/],
    [model => {model.table.eye = model.A.eye}, /invariant Table Camera/],
    [model => {model.backPlane.prospective = model.backPlane.constituted}, /unchanged following/],
    [model => {model.backPlane.overAcross = null}, /retained material/],
    [model => {model.B.material = model.A.material}, /B source altered/],
    [model => {model.bellows.sections.splice(1, 1)}, /Bellows planes/],
    [model => {model.bellows.sections.reverse()}, /Bellows planes/],
    [model => {model.joint.halfTwist.margin = .016}, /twist comparison/],
    [model => {model.joint.alternative.supportedReception = true}, /independent receipt/],
    [model => {model.joint.actualReceipt = "unearned"}, /independent receipt/],
    [model => {model.joint.nativeRefusal.margin = 0}, /native Pan refusal/],
    [model => {model.landmarks.ceiling = model.landmarks.harbor}, /ceiling, Harbor/],
    [model => {model.landmarks.five.stand = model.landmarks.five.purchase}, /FIVE witnesses/],
  ];
  for (const [alter, reason] of controls) {
    const altered = structuredClone(original);
    alter(altered);
    assert.match(verifyFountainGeometry(altered, withBoth).join(". "), reason);
  }
});
