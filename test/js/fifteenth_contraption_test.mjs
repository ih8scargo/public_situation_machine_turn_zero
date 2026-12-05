import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {test} from "node:test";
import {
  composeFifteenthContraption,
  evaluateFifteenthPedal,
  measureFifteenthSweep,
  projectFifteenthCross,
  returnFifteenthCross,
} from "../../docs/architecture/inspectioning/one-working-machine/fifteenth-contraption.mjs";

const root = new URL("../../docs/architecture/", import.meta.url);
const json = path => JSON.parse(readFileSync(new URL(path, root)));
const atlas = "inspectioning/one-working-machine/";
const assembly = json(atlas + "composition.json");
const native = id => assembly.things.find(thing => thing.id === id);
const ninth = json("constitutional-invariants/ninth-geometry-witness.json");
const source = json(atlas + "operating-witness.json");
const closeTo = (actual, expected) => assert.ok(Math.abs(actual - expected) < 1e-8, `${actual} vs. ${expected}`);
const pointsEqual = (actual, expected) => {
  assert.equal(actual.length, expected.length);
  actual.forEach((value, axis) => closeTo(value, expected[axis]));
};
const material = {id: "FT:Retained_TERM", term: "TERM:17", source: "exact-A-source", placement: [0.25, -0.5]};

test("gates 1–2 and 22: the inherited TWO fits the Table's ordered basis, retaining FOUR and its exact inverse", () => {
  const {cross, table} = composeFifteenthContraption();
  const measuredTable = native("table");
  assert.deepEqual(table.datum, measuredTable.frame.origin);
  assert.deepEqual(table.basis, measuredTable.frame.axes);
  assert.deepEqual(table.surface, [6, Math.max(...measuredTable.paths.flat().map(p => p[1])), -2]);
  assert.deepEqual(cross.center, table.surface);
  assert.equal(cross.side, 2);
  assert.equal(cross.native.id, ninth.measures.cross.id);
  assert.equal(cross.retainedHere.id, ninth.measures.crossing.id);
  assert.deepEqual(cross.retainedHere.center, ninth.measures.crossing.center);
  assert.deepEqual(cross.corners, [[5, 3.02, -1], [7, 3.02, -1], [7, 3.02, -3], [5, 3.02, -3]]);
  for (const point of ninth.measures.cross.corners) pointsEqual(returnFifteenthCross(projectFifteenthCross(point)), point);
  assert.deepEqual(cross.basis, [[1, 0, 0], [0, 0, -1], [0, 1, 0]]);
  assert.notDeepEqual(cross.basis, [[1, 0, 0], [0, 0, 1], [0, -1, 0]]);
  const {line} = composeFifteenthContraption({phase: "crossing"});
  const lower = [0, -1 / Math.SQRT2, 1 / Math.SQRT2];
  const upper = [0, 1 / Math.SQRT2, 1 / Math.SQRT2];
  pointsEqual(line.bearing, lower);
  pointsEqual(line.receivingBearing, upper);
  closeTo(lower.reduce((dot, value, axis) => dot + value * upper[axis], 0), 0);
  const rotated = cross.basis.reduce(
    (vector, column, axis) => vector.map((value, row) => value + column[row] * lower[axis]),
    [0, 0, 0],
  );
  pointsEqual(rotated, upper);
});

test("gates 3–6, 11 and 27: one physical-section comparison has real intersection, below-slab receipt scope and exact term", () => {
  const rest = composeFifteenthContraption({material});
  const pivot = composeFifteenthContraption({phase: "pivoting", material});
  const through = composeFifteenthContraption({phase: "crossing", material});
  const under = composeFifteenthContraption({phase: "under", material});
  assert.ok(rest.line.stock.every(point => point[1] >= rest.table.surface[1]));
  assert.ok(pivot.line.upstandingExtent > rest.line.upstandingExtent);
  assert.ok(through.line.stock.some(point => point[1] > through.table.surface[1]));
  assert.ok(through.line.stock.some(point => point[1] < through.table.surface[1]));
  assert.ok(through.crossing.through);
  assert.ok(through.crossing.section.length >= 4);
  through.crossing.section.forEach(p => closeTo(p[1], through.table.surface[1]));
  assert.ok(under.line.stock.every(p => p[1] <= under.table.underside + 1e-8));
  assert.ok(under.line.under);
  assert.equal(under.line.upstandingExtent, 0);
  assert.equal(under.cob.id, rest.cob.id);
  for (const pose of [pivot, through, under]) {
    assert.deepEqual(pose.cross, rest.cross);
    assert.deepEqual(pose.crossing.material, material);
    assert.equal(pose.crossing.retainedId, material.id);
    assert.equal(pose.crossing.qualifiedOccupiedPassage, false);
  }
  assert.throws(() => composeFifteenthContraption({phase: "rest", progress: 1}), /posture/);
  assert.throws(() => composeFifteenthContraption({phase: "crossing", progress: 1}), /posture/);
  assert.throws(() => composeFifteenthContraption({phase: "metadata-only"}), /posture/);
});

test("gates 7–12: native cameras remain distinct and the Table Camera cannot follow the descending carrier", () => {
  const rest = composeFifteenthContraption();
  const under = composeFifteenthContraption({phase: "under"});
  const regard = composeFifteenthContraption({phase: "under", regarding: "upstanding"});
  const proof = (candidate, expected) => {
    assert.deepEqual(candidate.origin, expected.origin);
    assert.deepEqual(candidate.toward, expected.toward);
    assert.deepEqual(candidate.direction, [0, -1, 0]);
  };
  proof(rest.camera, {origin: native("table-camera").frame.origin, toward: rest.gap.center});
  proof(under.camera, rest.camera);
  assert.throws(() => proof({...rest.camera, origin: under.line.center}, rest.camera));
  assert.deepEqual(regard.line.stock, under.line.stock);
  assert.equal(regard.pedal.contact, true);
  assert.notDeepEqual(rest.optics.snail.point, rest.camera.origin);
  assert.notDeepEqual(rest.optics.humanRay.from, rest.optics.illumination.from);
  assert.notEqual(rest.optics.pretendPretend.id, rest.optics.pretend.id);
  assert.notEqual(rest.optics.pretendPretend.id, rest.optics.main.id);
  assert.notEqual(rest.optics.glass.id, rest.optics.snail.id);
  assert.equal(rest.optics.pretendPretend.exactInstalledLight, null);
});

test("gates 13–18 and 21: the coupled DOWN stroke first contacts the finite upper Seat Pan and closes only the scoped Valve", () => {
  const rest = composeFifteenthContraption();
  const through = composeFifteenthContraption({phase: "crossing"});
  const under = composeFifteenthContraption({phase: "under"});
  assert.equal(rest.pedal.stock.length, 8);
  closeTo(rest.pedal.separation, 0.04 + 0.12 / Math.SQRT2);
  assert.ok(through.pedal.separation > 0);
  assert.ok(rest.pedal.separation > through.pedal.separation);
  assert.equal(through.valve.closed, false);
  closeTo(under.pedal.travel, rest.pedal.separation * Math.SQRT2);
  pointsEqual(under.pedal.contactPoint, [3.175, 1.10, -3]);
  assert.ok(under.pedal.footprintMargin > 0);
  assert.equal(under.pedal.contact, true);
  assert.equal(under.valve.receivedContact, true);
  assert.equal(under.valve.closed, true);
  assert.equal(under.valve.cause, under.pedal.id);
  assert.equal(under.valve.issued, false);
  assert.equal(under.valve.receipt, null);
  assert.equal(composeFifteenthContraption({valveClosed: true}).valve.closed, true);
  assert.equal(evaluateFifteenthPedal({part: .99}).contact, false);
  assert.equal(evaluateFifteenthPedal({part: 1.02}).refused, true);
  assert.equal(evaluateFifteenthPedal({part: 1, bearing: [0, 1, -1]}).refused, true);
  assert.equal(evaluateFifteenthPedal({part: 1, offset: [.16, 0, 0]}).refused, true);
  assert.equal(evaluateFifteenthPedal({part: 1, offset: [0, .01, 0]}).refused, true);
  assert.equal(evaluateFifteenthPedal({part: 1, id: "Ribbon"}).refused, true);
});

test("gates 19–20 and 24–25: station 24 stays negative; center/endpoint-only and inherited lift do not prove support", () => {
  const step = composeFifteenthContraption({phase: "under"});
  const old = source.nativePoses[24];
  assert.equal(step.nativeRefusal.station, old.index);
  closeTo(step.nativeRefusal.margin, old.refusal.margin);
  pointsEqual(step.nativeRefusal.hit, old.refusal.hit);
  closeTo(step.nativeRefusal.replay.signedTravel, -0.15);
  assert.equal(step.nativeRefusal.replay.admitted, false);
  assert.ok(step.gap.sweep.clear);
  closeTo(step.gap.sweep.margin, 0.11640710751749624);
  const bigger = measureFifteenthSweep({
    from: [6, 3.02, -2], toward: [6, 2.97, -1.76], half: [0.1, 0.1, 0.1],
  });
  assert.equal(bigger.clear, false, "Clear centerline endpoints cannot admit a finite profile.");
  assert.ok(step.footing.footprintMargin > 0);
  assert.equal(step.footing.relinquished, false);
  assert.equal(step.footing.mounted, false);
  assert.ok(step.footing.elevatedHandoff.envelopeMargin > 0);
  assert.equal(step.footing.elevatedHandoff.supportedReception, false);
});

test("gates 23 and 26: Shoe Cases keep their signed sources and the elected Gauge material and Bellows remain separate", () => {
  const rest = composeFifteenthContraption({material});
  const section = composeFifteenthContraption({phase: "crossing", material, gaugeAddress: 7, bellowsSlice: 2});
  assert.equal(section.shoeCases.length, 4);
  assert.deepEqual(section.shoeCases[0].steady, rest.table.datum);
  assert.deepEqual(section.shoeCases[0].alongside, rest.camera.origin);
  assert.equal(section.gauge.id, "THIS ONE OSCILLATIONING AIRINESS GAUGE");
  assert.equal(section.gauge.station.address, 7);
  assert.deepEqual(section.gauge.reference, rest.gauge.reference);
  assert.deepEqual(section.gauge.posture.material, material);
  assert.deepEqual(section.gauge.posture.registeredBellows.material, material);
  assert.equal(section.gauge.posture.registeredBellows.slice, 2);
  assert.notDeepEqual(section.gauge.posture.actual, section.gauge.posture.projected);
  assert.equal(section.gauge.posture.section.length, section.crossing.section.length);
});
