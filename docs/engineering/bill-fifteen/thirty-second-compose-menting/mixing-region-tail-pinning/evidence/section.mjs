import assert from "node:assert/strict";
import {
  add, det, distance, dot, eps, length, load, scale, slab, sub, unit
} from "../../bounded-conjoint-fitments/evidence/geometry.mjs";

const native = load(new URL("./native.json", import.meta.url));
const {world, body, valve, prepared, pinning, needle, medium} = native;
const axes = native.b_unit_points.map(p => sub(p, native.b_origin));
const inverse = p => axes.map(axis => dot(axis, sub(p, native.b_origin)));
const vector = p => axes.reduce((out, axis, i) => add(out, scale(axis, p[i])), [0, 0, 0]);
const b = p => add(native.b_origin, vector(p));
const tolerance = 1e-9;

const [lo, hi] = world.axle;
const seat = medium.seat;
const eye = body.a.eye;
const top = [seat[0], hi[1], seat[2]];
const upperEdge = [seat[0], hi[1], hi[2]];
const trace = native.six.threshold.path;
assert.deepEqual(trace, native.six.harbor.path);
assert.ok(trace.every(p => Math.abs(p[0] - seat[0]) < eps && p[1] > hi[1] && p[2] > lo[2]));
assert.ok(distance(trace.at(-1), seat) < eps);

function closestAxleSection(first, last) {
  const delta = sub(last, first);
  const change = (hi[2] - first[2]) / delta[2];
  const cuts = [0, ...(change > 0 && change < 1 ? [change] : []), 1];
  return cuts.slice(1).map((end, i) => {
    const start = cuts[i];
    const along = add(first, scale(delta, (start + end) / 2));
    const dimensions = along[2] > hi[2] ? [1, 2] : [1];
    const denom = dimensions.reduce((sum, j) => sum + delta[j] ** 2, 0);
    const unconstrained = denom === 0 ? start :
      dimensions.reduce((sum, j) => sum + (hi[j] - first[j]) * delta[j], 0) / denom;
    const point = add(first, scale(delta, Math.max(start, Math.min(end, unconstrained))));
    const edge = [point[0], hi[1], Math.min(hi[2], point[2])];
    return {point, edge, distance: distance(point, edge)};
  });
}

const closest = trace.slice(1).flatMap((p, i) => closestAxleSection(trace[i], p))
  .reduce((first, next) => next.distance < first.distance ? next : first);
assert.ok(Math.abs(closest.distance - 0.055515732368649) < tolerance);
assert.ok(distance(closest.edge, upperEdge) < tolerance);

function contacts(from, direction, interval = [0, 1]) {
  return Object.entries({pan: world.seat, back: world.seat_back, axle: world.axle})
    .flatMap(([id, stock]) => {
      const hit = slab(stock, from, direction, interval);
      return hit ? [{stock: id, ...hit, point: add(from, scale(direction, hit.entry))}] : [];
    }).sort((first, next) => first.entry - next.entry);
}
function ray(from, toward) {
  return {from, toward, contacts: contacts(from, sub(toward, from))};
}

const axleFan = [top, upperEdge, ...[lo[0], hi[0]].flatMap(x => [lo[2], hi[2]].map(z => [x, hi[1], z]))]
  .map(p => ray(eye.origin, p));
assert.ok(axleFan.every(row => row.contacts[0]?.stock === "pan"));
const panFootprintContainsEyeAndTop = [eye.origin, ...axleFan.map(row => row.toward)]
  .every(p => [0, 2].every(i => p[i] > world.seat[0][i] && p[i] < world.seat[1][i]));
assert.ok(panFootprintContainsEyeAndTop);
const localBoundary = ray(closest.point, closest.edge);
assert.deepEqual(localBoundary.contacts.map(event => event.stock), ["axle"]);
assert.ok(Math.abs(localBoundary.contacts[0].entry - 1) < tolerance);
const canonical = contacts(eye.origin, eye.direction, [0, Number.POSITIVE_INFINITY]);
assert.equal(canonical.length, 0);

const localValve = ray(valve.route.origin, valve.route.toward);
assert.equal(localValve.contacts[0].stock, "pan");
assert.ok(distance(localValve.contacts[0].point, valve.references["Station 24"]) < tolerance);
const fromFlap = ray(valve.flap.site, valve.route.origin);
assert.equal(fromFlap.contacts[0].stock, "pan");
const collar = medium.machinePiece.fittings.collar[0][0];
const turn = sub(collar, valve.route.toward);
const directCollarAngle = Math.acos(dot(unit(turn), valve.route.direction)) * 180 / Math.PI;
const table = native.table_route;
const tableDirect = [valve.route.toward[0], table.top, valve.route.toward[2]];
const tablePlanRadius = Math.hypot(tableDirect[0] - table.center[0], tableDirect[2] - table.center[2]);
assert.ok(tablePlanRadius > table.radius);

const tail = prepared.head_tail.tail;
const mountedReceiver = prepared.head_tail.receiving;
assert.equal(mountedReceiver.finite.standing, "finite comparative contact");
assert.ok(distance(tail.point, closest.point) > 1);
assert.ok(distance(tail.point, seat) > 1);
assert.equal(prepared.active.landing_receipt, null);
assert.equal(needle.installedFlip, null);
assert.equal(prepared.native_letters.length, 25);
assert.deepEqual(prepared.active.relations.receiving.a, [...prepared.active.relations.excursion.a].reverse());
assert.deepEqual(prepared.active.relations.receiving.b, [...prepared.active.relations.excursion.b].reverse());
assert.ok(Math.abs(det(axes) - 1) < tolerance);

const landmarks = {eye: eye.origin, seat, axle_top: top, axle_edge: upperEdge, nearest_six: closest.point,
  station_24: valve.references["Station 24"], valve: valve.flap.site, pinning_half: pinning.half[1],
  tail: tail.point, needle_tip: needle.shaft[1], table: table.center,
  regardable_un_vanishing: native.unvanishing.civic.point, embodied_chest: native.unvanishing.embodied.chestLandmark.a};

const sectionPoints = Object.fromEntries(Object.entries(landmarks).map(([id, p]) => [id, {a: p, b: b(p)}]));
const allInverse = [...trace, ...Object.values(landmarks), ...pinning.translated];
const pinningSeparation = {
  roadTailToNearestSix: distance(tail.point, closest.point),
  roadTailToSeatOne: distance(tail.point, seat),
  preparedNeedleTipToNearestSix: distance(needle.shaft[1], closest.point),
  preparedHeadToNearestSix: distance(prepared.head_tail.head.projected.point, closest.point),
  candidateToSeatHalfAxis: Math.abs(closest.point[1] - seat[1]),
  candidateToValveAxis: Math.hypot(closest.point[0] - valve.flap.site[0], closest.point[2] - valve.flap.site[2])
};

console.log(JSON.stringify({
  executable: native.executable,
  datum: sectionPoints,
  inverseMax: Math.max(...allInverse.map(p => distance(p, inverse(b(p))))),
  orientation: {aB: axes, determinant: det(axes), up: vector([0, 1, 0]), out: vector([0, 0, 1])},
  mixing: {
    nativeAxleToSeat: seat[1] - top[1], panClosure: valve.interval,
    panThickness: world.seat[1][1] - world.seat[0][1], tongueDeveloped: native.six.threshold.developed,
    nearest: {...closest, fromEdge: sub(closest.point, closest.edge), fromSeat: sub(closest.point, seat)},
    betweenRay: localBoundary, seatedAims: axleFan, canonicalEyeContacts: canonical,
    noStraightEyeToTopThroughIntactPan: panFootprintContainsEyeAndTop
  },
  valve: {forward: localValve, reverse: fromFlap,
    directCollar: {from: valve.route.toward, toward: collar, distance: length(turn), angle: directCollarAngle},
    upwardTable: {point: tableDirect, radialDistance: tablePlanRadius, radius: table.radius,
      excess: tablePlanRadius - table.radius}},
  pinningSeparation
}, null, 2));
