import assert from "node:assert/strict";
import {resolve} from "node:path";
import {pathToFileURL} from "node:url";
import {add, cross, det, distance, earlier, eps, fromB, load, meet, native, rotateX, scale, slab, sub, toB, unit} from "./geometry.mjs";

const checkout = process.argv[2];
if (!checkout) throw new Error("Pass the exact compiled Gobbs checkout.");
const {default: setup} = await import(pathToFileURL(resolve(checkout, "assets/manifold-service/node_modules/manifold-3d/manifold.js")));
const instance = await setup();
instance.setup();
const {Manifold} = instance;
const chart = native.instrument;
const axis = unit(sub(chart.bar.endpoints[1], chart.bar.endpoints[0]));
const up = [0, 1, 0];
const far = cross(axis, up);
const center = chart.bar.center;
const glass = native.glass.glass;
const protectedStock = Object.fromEntries(Object.entries(native.stock).map(([name, [low, high]]) => {
  const cube = Manifold.cube(sub(high, low));
  const placed = cube.translate(low);
  cube.delete();
  return [name, placed];
}));
const {profile} = load(resolve(checkout, "docs/architecture/inspectioning/one-working-machine/fifteenth-contraption-authority.json"));
const borrowedProfile = [profile.width, profile.thickness];
// Two transverse unit legs compare the appointment in the existing short-Bar frame.
// Sections for interference are the historical fifteenth R58 .12 × .02 comparison.
function candidate(station, toward) {
  const angle = station * Math.PI / 20;
  const grip = add(center, scale(axis, 0.4 * station));
  const direction = scale(far, toward);
  const local = [[0, 0, 0], up, add(up, direction)];
  const place = p => add(grip, rotateX(p, angle));
  const points = local.map(place);
  function stockForLeg(a, b) {
    const n = cross(unit(sub(b, a)), axis);
    const section = [a, b].flatMap(end => [-1, 1].flatMap(u =>
      [-1, 1].map(v => place(add(end, add(scale(axis, u * borrowedProfile[0] / 2),
        scale(n, v * borrowedProfile[1] / 2)))))));
    const leg = Manifold.hull(section);
    assert.equal(leg.status(), "NoError");
    return leg;
  }
  const first = stockForLeg(local[0], local[1]);
  const second = stockForLeg(local[1], local[2]);
  const occupied = Manifold.union([first, second]);
  first.delete();
  second.delete();
  const overlaps = {};
  for (const [name, stock] of Object.entries(protectedStock)) {
    const shared = occupied.intersect(stock);
    const volume = shared.volume();
    if (volume > eps) overlaps[name] = volume;
    shared.delete();
  }
  occupied.delete();
  const inverse = points.map(point => rotateX(sub(fromB(toB(point)), grip), -angle));
  return {station, degrees: station * 9, points, offsets: [distance(points[0], points[2]), distance(points[0], points[1]), distance(points[1], points[2])],
    overlaps, inverseResidual: Math.max(...local.map((p, i) => distance(p, inverse[i])))};
}

const courses = {};
try {
  for (const toward of [1, -1]) {
    const sweep = Array.from({length: 101}, (_, i) => candidate((i - 50) / 10, toward));
    const occupied = sweep.filter(row => Object.keys(row.overlaps).length > 0);
    courses[toward === 1 ? "outward" : "inward"] = {
      determinant: det([axis, up, scale(far, toward)]),
      sampledRange: [-5, 5], samples: sweep.length, clearSamples: sweep.length - occupied.length,
      firstOccupiedInIncreasingOrder: occupied[0], lastOccupiedInIncreasingOrder: occupied.at(-1),
      registeredStations: sweep.filter(row => Number.isInteger(row.station)),
      maxInverseResidual: Math.max(...sweep.map(row => row.inverseResidual))
    };
    assert.ok(sweep.every(row => Math.abs(row.offsets[0] - Math.SQRT2) < eps));
    assert.ok(occupied.some(row => row.station === 0));
  }
} finally {
  Object.values(protectedStock).forEach(solid => solid.delete());
}

const wedgingDirection = add(scale(axis, -Math.SQRT1_2), scale(up, Math.SQRT1_2));
const maxGrip = add(center, scale(axis, 2));
const reverse = sub(chart.from_here, maxGrip);
const priorOverlay = earlier("fit.json").machineOverlay.half;
assert.ok(priorOverlay.every(row => row.residual > eps));
const monitorAtSeam = scale(add(...native.registered.flats.common_edge), 0.5);
assert.ok(distance(monitorAtSeam, center) > 1);
const [from, terminus] = native.recursive.xt_toward_yt.points;
const report = {
  exactExecutable: native.executable, bar: {native: chart.bar, axis, stationLimit: chart.limit,
    glassCenter: glass.head, monitorSeam: monitorAtSeam,
    centerToGlass: sub(glass.head, center), centerToMonitorSeam: sub(monitorAtSeam, center),
    onGlass: slab(glass.bounds, center, [0, 0, 0], [0, 1]) !== null},
  mount: chart.piton, borrowedProfile, courses,
  initialPurchase: {angle135Direction: wedgingDirection, opticalFromEye: meet(glass.face, chart.eye.origin, wedgingDirection),
    reciprocalFromEye: meet(glass.face, chart.eye.origin, scale(wedgingDirection, -1))},
  forFashioning: {angle: 135, reference: "Proposed ordered comparison in the held XT–UP frame",
    endpoints: [add(chart.from_here, axis), chart.from_here, add(chart.from_here, wedgingDirection)]},
  maxReciprocal: {from: maxGrip, toward: chart.from_here,
    glass: slab(glass.bounds, maxGrip, reverse, [eps, 1]),
    workingReceiver: meet(chart.crossing.corners, maxGrip, reverse)},
  signedNative: native.on_on, recursive: {
    xtTowardYt: native.recursive.xt_toward_yt,
    terminusB: toB(terminus), terminusInverseResidual: distance(fromB(toB(terminus)), terminus),
    readbackLength: distance(from, terminus),
    prospective: native.recursive.alignment, exactReturn: native.recursive.exact_return,
    mounted: native.recursive.fit.mounted,
    refusedMount: native.recursive.refused_mount, refusedNativeCeiling: native.recursive.refused_ceiling,
    refusedQualifiedEntry: native.recursive.refused_admission, acquiredPiece: native.recursive.acquired_piece,
    existingTurn: native.recursive.existing_turn
  }
};
console.log(JSON.stringify(report, null, 2));
