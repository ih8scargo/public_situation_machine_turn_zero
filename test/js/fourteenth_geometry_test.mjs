import assert from "node:assert/strict";
import test from "node:test";
import nativeSnapshot from "../../docs/architecture/inspectioning/one-working-machine/composition.json" with {type: "json"};
import witness from "../../docs/architecture/inspectioning/one-working-machine/operating-witness.json" with {type: "json"};
import {VAMP_SOURCES} from "../../docs/architecture/inspectioning/one-working-machine/vamp-geometry.mjs";
import {
  backPlaneCoordinates, backPlanePoint, centeredFourteenthPoint, composeFourteenthGeometry,
  examineFourteenthBearing, examineFourteenthCornerCard, hereFacePoint, hereSupportPoint, sweepFourteenthStock,
} from "../../docs/architecture/inspectioning/one-working-machine/fourteenth-geometry.mjs";

const close = (actual, expected, tolerance = 1e-8) =>
  assert.ok(Math.abs(actual - expected) <= tolerance, `${actual} differs from ${expected}`);
const point = (actual, expected) => {
  assert.equal(actual?.length, expected.length);
  for (const [index, value] of expected.entries()) close(actual[index], value);
};
const difference = (a, b) => a.map((value, i) => value - b[i]);
const dist = (a, b) => Math.hypot(...difference(a, b));
const dot = (a, b) => a.reduce((sum, value, i) => sum + value * b[i], 0);
const length = point => Math.hypot(...point);
const normalize = point => point.map(value => value / length(point));
const multiply = (basis, vector) =>
  [0, 1, 2].map(index => basis.reduce((sum, axis, k) => sum + vector[k] * axis[index], 0));
const ordinary = () => composeFourteenthGeometry({snapshot: nativeSnapshot});

test("Addendum Two gates 1–3: proper signed perpendicular inheritance and refused substitutions", () => {
  const model = ordinary();
  const {down, up, transverse, rotation, inverse} = model.bearings;
  const root = Math.sqrt(.5);
  point(down, [0, -root, root]);
  point(up, [0, root, root]);
  point(transverse, [1, 0, 0]);
  close(length(down), 1);
  close(length(up), 1);
  close(dot(down, up), 0);
  point(multiply(rotation, down), up);
  point(multiply(rotation, transverse), transverse);
  point(multiply(inverse, up), down);
  assert.equal(examineFourteenthBearing(rotation).determinant, 1);
  assert.equal(examineFourteenthBearing(inverse).ok, false);
  assert.match(examineFourteenthBearing([[1, 0, 0], [0, -1, 0], [0, 0, 1]]).reason, /Reflected/);
  point(model.next.basis[1], multiply(rotation, model.here.basis[1]));
  const {incoming, outgoing, appointed} = model.ribbon;
  assert.equal(incoming.id, "string-here");
  assert.equal(outgoing.id, "string-across");
  point(incoming.points.at(-1), appointed.joint);
  point(outgoing.points[0], appointed.joint);
  const incomingTangent = normalize(difference(incoming.controls[3], incoming.controls[2]));
  const outgoingTangent = normalize(difference(outgoing.controls[1], outgoing.controls[0]));
  point(incomingTangent, down);
  point(outgoingTangent, up);
  point(multiply(rotation, incomingTangent), outgoingTangent);
});

test("gates 4–5 and 10: distinct time addresses, canonical circle, fixed support and exact UP ONE", () => {
  const model = composeFourteenthGeometry({time: 19, snapshot: nativeSnapshot});
  const {here, next, landing, embodied} = model;
  assert.equal(landing.id, "AI:landinging");
  assert.deepEqual([here.time, next.time], ["piece-of-time:19", "piece-of-time:20"]);
  assert.notEqual(here.id, next.id);
  assert.notDeepEqual(here.center, next.center);
  assert.deepEqual({from: landing.from, toward: landing.toward}, {from: here.id, toward: next.id});
  assert.equal(landing.zeroeth.id, "zeroeth:xt-toward-yt");
  point(landing.zeroeth.from, here.center);
  point(landing.zeroeth.toward, next.center);
  point(landing.zeroeth.invariantPurchase, [3, 0, -3]);
  assert.equal(landing.nativeRadius, 1.5);
  assert.ok(landing.path.every(p => Math.abs(dist(p, landing.center) - 4) < 1e-8));
  assert.equal(model.paths.some(x => x.id === "landinging"), false, "the older trial circle must not overwrite the composed circle");
  for (const square of [here, next]) {
    square.corners.forEach((p, i) => close(dist(p, square.corners[(i + 1) % 4]), 4));
  }
  assert.equal(next.received, false);
  point(embodied.upOne.from, here.topFace.support);
  point(difference(embodied.seat, here.topFace.support), [0, 1, 0]);
  for (const p of here.topFace.corners) point([p[1]], [0]);
  assert.throws(() => composeFourteenthGeometry({time: -1}), /consecutive exact pieces/);
});

test("gates 6–9: a selected signed ROOMING opens toward the native Eye and carries the same HERE to MY SIDE", () => {
  const rest = ordinary();
  const waiting = composeFourteenthGeometry({phase: "within"});
  const selected = composeFourteenthGeometry({phase: "selected", selection: "door-1"});
  assert.equal(rest.opening.open, false);
  assert.equal(waiting.opening.open, false, "being WITHIN alone does not elect a WEDGING");
  assert.equal(selected.opening.open, true);
  assert.equal(selected.opening.room, "ROOMING/01");
  assert.equal(selected.opening.camera.id, "snail-house:ceiling-camera");
  point(selected.opening.eyeLine.at(-1), [3, 2.4, -1]);
  assert.equal(selected.opening.consequentialEffect, null);
  const face = selected.barring.hereFace;
  assert.equal(face.text, "HERE");
  point(face.normal, [0, 0, -1]);
  assert.equal(face.polygon.length, 4);
  face.inscription.forEach(m => close(m[2], face.polygon[0][2]));
  assert.notEqual(selected.barring.id, selected.seam.id);
  assert.ok(dist(...selected.barring.line) < dist(selected.seam.from, selected.seam.toward));
  assert.equal(selected.here.id, rest.here.id);
  assert.equal(selected.here.receivingFace.id, rest.here.topFace.id);
  assert.ok(selected.here.origin[2] < rest.here.origin[2]);
  assert.ok(selected.here.receivingFace.depthFromGlass > 0);
  assert.deepEqual(selected.here.topFace.support, rest.here.topFace.support);
  assert.deepEqual(selected.embodied.seat, rest.embodied.seat);
  selected.here.topFace.corners.forEach((corner, i) => {
    const received = hereFacePoint(selected.here, corner);
    point(received, selected.here.receivingFace.corners[i]);
    point(hereSupportPoint(selected.here, received), corner);
  });
  const top = selected.here.receivingFace.diagonal.map(value => centeredFourteenthPoint(value, selected.here));
  close(top[0][0], 0);
  close(top[1][0], 0);
  close(top[0][1], -Math.sqrt(8));
  close(top[1][1], Math.sqrt(8));
  assert.throws(() => composeFourteenthGeometry({phase: "selected", selection: "door-9"}), /Unknown signed ROOMING WEDGING/);
});

test("gates 11–13: exact monitor center, succeeding bend and independent Human bearings", () => {
  const original = ordinary();
  const changed = composeFourteenthGeometry({waist: 20, regarding: {yaw: 15, pitch: -10}});
  const {ribbon, embodied} = original;
  const monitor = nativeSnapshot.things.find(thing => thing.id === "monitor").frame.origin;
  point(ribbon.origin, monitor);
  assert.ok(ribbon.course.some(p => dist(p, monitor) < 1e-8));
  assert.ok(ribbon.bend[0][2] > monitor[2]);
  assert.ok(ribbon.bend.at(-1)[2] < monitor[2]);
  point(ribbon.course.at(-1), [6.75, 3.02, -2]);
  assert.notDeepEqual(ribbon.head, ribbon.tail);
  assert.equal(ribbon.actualPassage, false);
  assert.equal(ribbon.receipt, null);
  point(embodied.issue.cup, [3, 1.81, -3.69]);
  assert.deepEqual(changed.embodied.seat, embodied.seat);
  assert.deepEqual(changed.embodied.sacral, embodied.sacral);
  close(dist(changed.embodied.hips.left, changed.embodied.hips.right), .35);
  close(dist(changed.embodied.pointable.from, changed.embodied.pointable.toward), .5);
  assert.notDeepEqual(changed.embodied.shoulders, embodied.shoulders);
  assert.notDeepEqual(changed.embodied.regarding.direction, embodied.regarding.direction);
  assert.deepEqual(changed.embodied.rays.light, embodied.rays.light);
  assert.deepEqual(changed.posture.commonOnward, original.posture.commonOnward);
});

test("gate 14: the held medium uses the native signed section and exposes a side-offset loss", () => {
  const {shoe, here, next} = ordinary();
  assert.equal(shoe.lanterning, 2);
  assert.equal(shoe.shoe.section, "snail:coil/12");
  close(shoe.medium.measure, 2.533895223);
  close(shoe.shoe.centeredMargin, .01);
  close(shoe.shoe.liftedComparison, -.008);
  point(shoe.shoe.worldDisplacement, [.017870259228840973, 0, .002157274923143524]);
  assert.ok(shoe.cases.some(item => item.from === here.id && item.toward === next.id));
  assert.equal(shoe.shoe.loaded, false);
});

test("gates 15–16: signed complementary volumes derive from the actual A origin, not the mirror or glass", () => {
  const model = ordinary();
  const {here, across, splitZ, glassZ, seats, receiver, correspondence} = model.halves;
  assert.equal(here.volume, 256);
  assert.equal(across.volume, 256);
  close(here.depth, 4);
  close(across.depth, 4);
  close(splitZ, -2.5);
  close(glassZ, -1);
  assert.equal(seats.A.half, "HERE");
  assert.equal(seats.A.glass, "MY SIDE");
  assert.equal(seats.B.half, "OVER ACROSS");
  assert.equal(receiver.half, "OVER ACROSS");
  assert.equal(receiver.glass, "MY SIDE");
  assert.equal(correspondence.reflectZ, glassZ);
  close(correspondence.B.seat[2], 2 * glassZ - correspondence.A.seat[2]);
  point(correspondence.A.cross.center, [3, 2.4, -1]);
  assert.notDeepEqual(correspondence.A.cross.basis, correspondence.A.crossing.basis);
  assert.equal(correspondence.B.inherits, "A");
  assert.equal(correspondence.materialTransform, "separately qualified");
});

function material([u, v], revision, phase) {
  const chart = native => ({id: native.id, revision: native.revision,
    anchor: native.center.map((value, i) => value + u * native.basis[0][i] + v * native.basis[1][i])});
  const cross = chart(VAMP_SOURCES.cross);
  const crossing = chart(VAMP_SOURCES.crossing);
  return {term: "same-authored-TERM", turn: "protected-TURN", source: "source-chair",
    sourceRevision: "native-chair-revision", revision, phase, material: "held-Chair",
    text: "exact Chair words", placement: {section: "native-chair-surface", u, v},
    wedging: {choice: "independent test case", cross, crossing, anchor: cross.anchor}};
}

test("gates 17–18: signed Back Plane recalculation, exact inverse and protected earlier B", () => {
  const standing = material([-.5, -.25], "held-B", "qualified");
  const appointment = material([.5, .25], "new-A", "staging");
  const held = composeFourteenthGeometry({standing, appointment: standing}).backPlane.constituted;
  const {backPlane, ribbon} = composeFourteenthGeometry({phase: "clasped", appointment, standing});
  assert.deepEqual(backPlane.constituted, held);
  assert.equal(backPlane.constituted.material.revision, "held-B");
  assert.equal(backPlane.prospective.material.revision, "new-A");
  point(backPlane.prospective.center, [6.875, 3.02, -2.0625]);
  point(backPlane.constituted.center, [6.625, 3.02, -1.9375]);
  point(backPlane.prospective.normal, [0, 1, 0]);
  close(dot(backPlane.prospective.normal, backPlane.prospective.tangent), 0);
  point(backPlaneCoordinates(backPlane.prospective, backPlanePoint(backPlane.prospective, [.09, -.08, 0])), [.09, -.08, 0]);
  point(ribbon.receiver.position, backPlane.prospective.center);
  const dislocated = structuredClone(appointment);
  dislocated.wedging.crossing.anchor[2] += .1;
  assert.throws(() => composeFourteenthGeometry({appointment: dislocated, standing}), /outside its matching signed appointment/);
});

test("gate 19: clear vertices cannot qualify intervening card edges", () => {
  const clear = [[1.64, 1.52], [1.92, 1.52], [1.92, 1.85], [1.64, 1.85]];
  const clips = [[1.73, .56], [1.89, .56], [.56, 1.89], [.56, 1.73]];
  assert.ok(clips.every(v => Math.hypot(...v) > 1.8));
  assert.equal(examineFourteenthCornerCard(clear).ok, true);
  assert.equal(examineFourteenthCornerCard(clips).ok, false);
  assert.match(examineFourteenthCornerCard(clips).reason, /intervening card edge/);
  assert.equal(examineFourteenthCornerCard([clear[1], clear[3], clear[0], clear[2]]).ok, false);
});

test("gates 20–21: continuous finite controls, source Bellows and refusal at unchanged native station 24", () => {
  const low = [-.2, -.02, -.04];
  const high = [.2, .02, .04];
  const crossing = sweepFourteenthStock([-1, 0, 0], [1, 0, 0], .06, low, high);
  const clears = sweepFourteenthStock([-1, .1, 0], [1, .1, 0], .06, low, high);
  assert.equal(crossing.open, false);
  close(crossing.margin, -.06);
  assert.ok(crossing.t > 0 && crossing.t < 1);
  close(clears.margin, .02);
  const model = composeFourteenthGeometry({slice: 3, transfer: "raised-half-twist"});
  const native = witness.nativePoses[24].refusal;
  assert.deepEqual(model.nativeRefusal.hit, native.hit);
  assert.equal(model.nativeRefusal.station, 24);
  close(model.nativeRefusal.margin, -.15);
  assert.equal(model.nativeRefusal.receipt, null);
  assert.deepEqual(model.finite.bellows.sections.map(s => s.angle), [0, 12, 24, 36]);
  assert.ok(model.finite.footings.some(footing => footing.station === 12 && footing.turn === 1 / 8));
  close(model.ribbon.terminal.upright.margin, .008);
  close(model.ribbon.terminal.halfTwist.margin, -.016);
  close(model.ribbon.terminal.elevated.envelopeMargin, .00757359312880715);
  assert.equal(model.ribbon.terminal.elevated.supportedReception, false);
});

test("gates 23–24: inherited postures and the bounded SIX-to-SEVEN inhabited receiving comparison", () => {
  const rest = ordinary();
  assert.equal(rest.posture.id, "AT REST");
  assert.equal(rest.posture.computerPrepared, true);
  assert.ok(rest.paths.length > 170);
  assert.equal(rest.theatre.doors.length, 8);
  assert.ok(rest.theatre.doors.every(({angle}) => !Number.isInteger(angle / 45)));
  assert.equal(rest.theatre.flooring.length, 9);
  assert.equal(rest.theatre.fittedJambs, false);
  assert.equal(rest.posture.reciprocal.retained, null);
  for (const [phase, expected] of [["pulled", "READying-Menting"], ["clasped", "CLASPING"],
    ["unclasped", "UN-CLASPING"], ["common-onward", "COMMON ONWARD"]]) {
    const posed = composeFourteenthGeometry({phase, standing: material([0, 0], "kept-B", "qualified")});
    assert.equal(posed.posture.id, expected);
    assert.deepEqual(posed.posture.commonOnward, rest.posture.commonOnward);
    assert.equal(posed.posture.reciprocal.retained.revision, "kept-B");
    assert.equal(Boolean(posed.posture.reciprocal.held), phase === "clasped");
    assert.equal(posed.nativeRefusal.issued, false);
    assert.equal(posed.standing.consequentialAuthority, "held");
  }
});
