import assert from "node:assert/strict";
import test from "node:test";
import approach from "../../docs/architecture/inspectioning/one-working-machine/sixteenth-approach.json" with {type: "json"};
import {VAMP_SOURCES} from "../../docs/architecture/inspectioning/one-working-machine/vamp-geometry.mjs";
import {
  composeSixteenthGeometry, evaluateSixteenthGroundPurchase, sixteenthPlaneIncidence,
} from "../../docs/architecture/inspectioning/one-working-machine/sixteenth-geometry.mjs";

const h = 1e-9;
const near = (value, expected) => assert.ok(Math.abs(value - expected) < h, `${value} ≠ ${expected}`);
const distance = ([x, y, z], [u, v, w]) => Math.hypot(x - u, y - v, z - w);
const get = phase => composeSixteenthGeometry({phase});
const home = get("rest");
const operated = get("exercised");

test("preparation registers native ZERO, Ground, ONE, sacral PITTONING and canonical T–H–E conjointly", () => {
  assert.equal(home.origin.appointed, false);
  assert.deepEqual(home.origin.zero, [3, 0, -2]);
  assert.deepEqual(home.origin.ground, [3, 0, -3]);
  assert.deepEqual(home.origin.one, [3, 1, -3]);
  assert.deepEqual(home.origin.sacral, [3, 1.0999999999999999, -3.175]);
  assert.equal(home.origin.canonicalLetterCount, 25);
  assert.deepEqual(home.origin.opening.letters.map(({id, letter, point}) => [id, letter, point]), [
    ["inscription-letter-1", "T", [3, 0, -2]], ["inscription-letter-2", "H", [3, .25, -2.75]],
    ["inscription-letter-3", "E", [3, 1, -3]],
  ]);
  assert.equal(home.origin.opening.samples[0][1], 0);
  assert.deepEqual(home.origin.opening.samples[24], home.origin.one);
  assert.deepEqual(home.origin.opening.fromBearing, [0, 0, -1]);
  assert.deepEqual(home.origin.opening.towardBearing, [0, 1, 0]);
  assert.notDeepEqual(home.origin.opening.active, operated.origin.opening.active);
  assert.equal(operated.standing.executiveAuthority, false);
});

test("an appointed record preserves signed ancestry, while missing or substituted origin is refused", () => {
  const issued = {id: "pittoning:test", revision: 5, scope: "private", folder: {id: "folder:test"}, file: {id: "file:test"},
    bearing: "XT TOWARD YT", approach};
  const model = composeSixteenthGeometry({appointment: issued, phase: "walking"});
  assert.equal(model.origin.appointed, true);
  assert.deepEqual(model.origin.ground, home.origin.ground);
  assert.equal(model.origin.appointment.file.id, "file:test");
  assert.equal(model.standing.receipt, null);
  assert.throws(() => composeSixteenthGeometry({appointment: {...issued, file: null}}), /conjoint PITTONING/);
  assert.throws(() => composeSixteenthGeometry({appointment: {...issued, approach: {...approach, zero: approach.ground}}}),
    /conjoint PITTONING/);
  assert.throws(() => composeSixteenthGeometry({phase: "installed", turn: 4}), /registered Sixteenth/);
});

test("HIP, upper leg, knee and ankle stay fixed while the bounded foot rotates about the retained ankle", () => {
  const before = home.body.legs.left;
  const after = operated.body.legs.left;
  for (const key of ["hip", "knee", "ankle", "toe"]) assert.deepEqual(before[key], after[key]);
  assert.notDeepEqual(before.activeToe, after.activeToe);
  near(distance(after.ankle, after.activeToe), Math.hypot(.035, .135));
  near(operated.body.hipKneeInclinationDegrees, Math.atan2(-.3946246529878875, .3386316335698566) * 180 / Math.PI);
  near(operated.body.hereDescentInclinationDegrees, Math.atan2(-.55, 2.14) * 180 / Math.PI);
  assert.notEqual(operated.body.hipKneeInclinationDegrees, operated.body.hereDescentInclinationDegrees);
  assert.equal(home.body.cup.mounted, false);
  assert.notEqual(home.body.cup.id, home.body.cup.soundingCup.id);
  assert.deepEqual(home.body.cushioning.point, [3.0000000000000004, 1.0999999999999999, -3.0900000000000003]);
  assert.deepEqual(get("rest").body, home.body);
});

test("ankle alone clears the floor; a finite inherited comparison reaches native EIGHT inside the HERE Square", () => {
  const ankle = get("ankle");
  const down = get("walking");
  const floor = down.walking.contact;
  const bareGap = .245 - Math.hypot(.035, .135);
  near(ankle.walking.ankleOnlyGap, bareGap);
  assert.equal(ankle.walking.contact.contact, false);
  assert.equal(floor.contact, true);
  near(floor.incidence.t, bareGap / .1248528137423857);
  near(floor.incidence.point[1], 0);
  near(floor.incidence.point[2], -2.57 + bareGap);
  assert.equal(floor.vertices.length, 4);
  assert.ok(floor.vertices.every(([x, y, z]) => x >= .5 && x <= 8.5 && y === 0 && z >= -6.5 && z <= 1.5));
  assert.ok(floor.hereFootprintMargin > 0);
  assert.ok(down.walking.beforeThree.signedDepth < 0);
  assert.equal(floor.supportQualified, false);
  assert.equal(down.walking.seatPan.contact, false);
  assert.equal(operated.walking.seatPan.contact, true);
  assert.equal(operated.walking.seatPan.footprintMargin > 0, true);
  assert.equal(operated.walking.valve.receivedContact, true);
  assert.equal(operated.walking.nativeRefusal.station, 24);
  assert.equal(operated.walking.nativeRefusal.margin, -.15);
  assert.equal(operated.walking.physicalReceipt, null);
});

test("the floor control refuses a missing, reversed or differently located bearer and the Table substitute", () => {
  const direction = evaluateSixteenthGroundPurchase().end.map((value, i) =>
    value - evaluateSixteenthGroundPurchase().from[i]);
  assert.equal(evaluateSixteenthGroundPurchase({support: "AI:table"}).contact, false);
  assert.equal(evaluateSixteenthGroundPurchase({displacement: [0, 0, 0]}).contact, false);
  assert.equal(evaluateSixteenthGroundPurchase({displacement: direction.map(v => -v)}).contact, false);
  assert.equal(evaluateSixteenthGroundPurchase({from: [8.49, .1, -2]}).contact, false);
  assert.equal(evaluateSixteenthGroundPurchase({from: [.75, .1, -2]}).contact, false);
});

test("the monitor contains the transverse SEAM and admits one finite axial center with a signed Needle miss", () => {
  const {aperture} = home;
  assert.equal(aperture.seamIncidence.kind, "contained");
  assert.equal(aperture.seamIncidence.point, null);
  assert.equal(aperture.centerIncidence.finite, true);
  assert.deepEqual(aperture.centerIncidence.point, [3, 2.4, -1]);
  near(aperture.centerIncidence.t, .5);
  near(aperture.centerIncidence.residual, 0);
  near(aperture.centralResidual, 0);
  assert.equal(aperture.perpendicular.rotationDegrees, -90);
  near(aperture.perpendicular.down.reduce((sum, value, index) => sum + value * aperture.perpendicular.up[index], 0), 0);
  near(aperture.perpendicular.rotationResidual, 0);
  near(aperture.perpendicular.eighths.reduce((sum, value) => sum + value, 0), .25);
  near(aperture.needle.residual, Math.hypot(.7, (.4 - 1.025) / Math.SQRT2));
  assert.equal(aperture.needle.installed, false);
  near(aperture.complementaryCandidate.inverseResidual, 0);
  assert.equal(aperture.complementaryCandidate.qualified, false);
  assert.notEqual(aperture.cross.id, aperture.crossing.id);
  assert.equal(get("walking").aperture.operated.through, true);
  const plane = {origin: [3, 2.4, -1], normal: [0, 0, 1]};
  assert.equal(sixteenthPlaneIncidence({...plane, from: [1, 2.4, -2], toward: [5, 2.4, -2]}).kind, "parallel");
  assert.equal(sixteenthPlaneIncidence({...plane, from: [3, 2.4, -3], toward: [3, 2.4, -2]}).finite, false);
});

test("the Footing, unequal Gallery bearings, four old misses and independent optics retain their exact entities", () => {
  const {gallery, walking, optics} = operated;
  assert.equal(walking.succession.sourceFooting, "Little ROUNDING Footing /12");
  assert.ok(walking.succession.floorMargin > 0);
  assert.equal(walking.succession.load, false);
  assert.equal(walking.succession.relinquishment, null);
  assert.equal(gallery.theatre.inheritedConflicts.length, 4);
  assert.equal(gallery.theatre.doors.length, 8);
  assert.equal(new Set(gallery.theatre.doors.map(door => door.angle)).size, 8);
  assert.equal(gallery.theatre.nativeCommonEnvelope, true);
  assert.equal(gallery.theatre.fittedJambs, false);
  assert.equal(gallery.relation.occupied, false);
  near(gallery.relation.floorVsEight, -.32);
  near(gallery.relation.inverseResidual, 0);
  assert.deepEqual(optics.table.point, [6, 6, -2]);
  assert.deepEqual(home.optics.table.point, optics.table.point);
  assert.deepEqual(optics.eye.point, [3, 1.63, -3]);
  assert.notDeepEqual(optics.regarding.from, optics.light.from);
  assert.notDeepEqual(optics.nativePointing.point, optics.issuance.centerHere);
  assert.equal(gallery.halves.splitZ, -2.5);
  assert.equal(gallery.halves.glassZ, -1);
  assert.equal(home.gauge.source, operated.gauge.source);
  assert.notEqual(home.gauge.compared.padHeight, operated.gauge.compared.padHeight);
});

test("a changed Back Plane and local Cup comparison retain the earlier B, HIP and invariant Camera", () => {
  function material(u, v, revision) {
    const chart = subject => ({id: subject.id, revision: subject.revision, anchor: subject.center.map((value, axis) =>
      value + u * subject.basis[0][axis] + v * subject.basis[1][axis])});
    const cross = chart(VAMP_SOURCES.cross);
    return {revision, term: "same TERM", turn: "retained TURN", source: "fixture", sourceRevision: "trusted fixture",
      phase: "staging", text: "fixture", material: "retained matter", placement: {u, v},
      wedging: {cross, crossing: chart(VAMP_SOURCES.crossing), anchor: cross.anchor, choice: "measured"}};
  }
  const held = material(-.5, -.25, "B");
  const next = material(.5, .25, "A");
  const witness = composeSixteenthGeometry({phase: "exercised", material: next, held});
  const {frozen, exercised} = witness.body.backPlane;
  assert.deepEqual(exercised.constituted, frozen.constituted);
  assert.deepEqual(exercised.prospective.center, [6.875, 3.02, -2.0625]);
  assert.deepEqual(exercised.constituted.center, [6.625, 3.02, -1.9375]);
  assert.equal(witness.optics.reciprocal.held.revision, "B");
  const atRest = composeSixteenthGeometry({material: next, held});
  assert.deepEqual(atRest.optics.reciprocal.staging[1], exercised.constituted.center);
  assert.deepEqual(witness.optics.reciprocal.staging[1], exercised.prospective.center);
  assert.notDeepEqual(witness.optics.cupPivotTrial.source, witness.optics.cupPivotTrial.current);
  near(witness.optics.cupPivotTrial.inverseResidual, 0);
  assert.deepEqual(witness.body.legs.left.hip, home.body.legs.left.hip);
  assert.deepEqual(witness.optics.table.point, home.optics.table.point);
  const dislocated = structuredClone(next);
  dislocated.wedging.crossing.anchor[2] += .1;
  assert.throws(() => composeSixteenthGeometry({material: dislocated, held}), /outside its matching signed appointment/);
});

test("all nine ordinary stations carry independently sourced finite paths through every supported pose", () => {
  for (const phase of ["rest", "ankle", "walking", "exercised"]) {
    const model = get(phase);
    assert.equal(model.stations.length, 9);
    assert.equal(new Set(model.paths.map(path => path.id)).size, 9);
    for (const station of model.stations) {
      assert.ok(station.source.length);
      assert.ok(station.point.every(Number.isFinite));
      assert.ok(station.paths.flat().every(point => point.length === 3 && point.every(Number.isFinite)));
      const rendered = model.paths.find(path => path.id === station.id);
      assert.ok(rendered.paths.some(path => path.length > 1));
    }
  }
});
