import assert from "node:assert/strict";
import {
  add, bounds, cross, det, distance, dot, eps, length, load, meet, scale, slab, sub, unit
} from "../../bounded-conjoint-fitments/evidence/geometry.mjs";

const native = load(new URL("./native.json", import.meta.url));
const aToB = native.world.chartBUnitPoints.map(position => sub(position, native.world.chartBOrigin));
const b = a => aToB.reduce((p, axis, i) => add(p, scale(axis, a[i])), native.world.chartBOrigin);
const a = p => aToB.map(axis => dot(axis, sub(p, native.world.chartBOrigin)));
const traceLength = path => path.slice(1).reduce((total, p, i) => total + distance(p, path[i]), 0);
const minDistance = (point, [lo, hi]) => length(point.map((x, i) => Math.max(lo[i] - x, x - hi[i], 0)));
const segments = (path, solid) => path.slice(1).flatMap((point, i) => {
  const origin = path[i], direction = sub(point, origin);
  if (length(direction) < eps) return [];
  const hit = slab(solid, origin, direction, [0, 1]);
  return hit ? [{i, ...hit, at: add(origin, scale(direction, hit.entry))}] : [];
});

function segmentClearance(from, toward, [lo, hi]) {
  const d = sub(toward, from);
  const breaks = [0, 1];
  for (const limits of [lo, hi]) {
    limits.forEach((value, i) => {
      const t = (value - from[i]) / d[i];
      if (Number.isFinite(t) && t > 0 && t < 1) breaks.push(t);
    });
  }
  breaks.sort((u, v) => u - v);
  const extrema = [...breaks];
  for (let j = 1; j < breaks.length; j++) {
    const mid = add(from, scale(d, (breaks[j] + breaks[j - 1]) / 2));
    const active = mid.flatMap((value, i) => value < lo[i] ? [[i, lo[i]]] :
      value > hi[i] ? [[i, hi[i]]] : []);
    const denominator = active.reduce((total, [i]) => total + d[i] ** 2, 0);
    if (denominator > eps) {
      const t = active.reduce((total, [i, face]) => total + (face - from[i]) * d[i], 0) / denominator;
      if (t > breaks[j - 1] && t < breaks[j]) extrema.push(t);
    }
  }
  return extrema.map(t => add(from, scale(d, t))).map(point => ({
    point, clearance: minDistance(point, [lo, hi])
  })).reduce((first, second) => second.clearance < first.clearance ? second : first);
}

assert.ok(Math.abs(det(aToB) - 1) < eps);
const {groundward: g, curvature: c, comparison: r} = native;
const six = g.sixReturns.map(record => {
  const path = record.path;
  const lift = path.reduce((min, p) => p[1] < min[1] ? p : min);
  const stock = native.world.axle;
  const separation = lift[1] - stock[1][1];
  const closest = path.slice(1).map((p, i) => segmentClearance(path[i], p, stock))
    .reduce((first, second) => second.clearance < first.clearance ? second : first);
  assert.ok(separation > 0);
  assert.ok(closest.clearance >= separation - eps);
  assert.ok(!segments(path, stock).length);
  return {
    consumer: record.consumer, from: path[0], toward: path.at(-1), developed: record.developed,
    minimumYAt: lift, verticalSeparationBound: separation, closest, stockIntersection: [],
    aBInverseMax: Math.max(...path.map((p, i) => distance(p, a(record.pathB[i]))))
  };
});
const xt = g.xtGroundward.points;
const axleXT = segments(xt, native.world.axle);
assert.ok(axleXT.length === 1 && axleXT[0].entry > 0 && axleXT[0].exit === 1);
const pointers = ["outComparison", "reciprocalComparison"].map(key => ({
  office: key, line: g.pointing[key], ontoAxle: segments(g.pointing[key], native.world.axle)
}));

// Existing THE PUBLIC ordering. No new curve is fitted here.
const relation = c.relations.find(row => row.id === "the-public-bend");
assert.deepEqual(relation.words, ["THE", "PUBLIC"]);
const [e3, p4, c9] = [3, 4, 9].map(n => c.samples.find(row => row.source.index === n));
assert.ok(distance(e3.trial[1].point, p4.trial[0].point) < eps);
const firstNine = c.originalSourceFirstNine;
assert.equal(firstNine.length, 9);
const [firstNative, lastNative] = [firstNine[0].from.origin, firstNine.at(-1).toward.origin];
const prefix = firstNine.flatMap(section => section.centerline);
const boundary3 = firstNine[2].toward.origin;
const tangentEnd = row => row.trial.at(-1).tangent;
const sourceSamples = c.trialFirstNine;
assert.equal(sourceSamples.length, prefix.length);
const sampleResidual = Math.max(...sourceSamples.map((row, index) => distance(row.point, prefix[index])));
assert.ok(sampleResidual < eps);
const [centerRay, innerRay, outsideRay] = c.opening.addresses;
assert.deepEqual([centerRay, innerRay, outsideRay].map(row => row.address), [[0, 0], [0.1, -0.05], [0.2, 0]]);
assert.ok([centerRay, innerRay].every(row => row.computational && row.reciprocal_error < eps && row.stock_hit && !row.physical));
assert.ok(!outsideRay.computational && !outsideRay.receiving.inside);
const ordered = {
  relation, first: firstNative, shared3: boundary3, end9: lastNative,
  nativeE3Entrance: e3.native.from.origin, nativeE3Exit: e3.native.toward.origin,
  end3Direction: tangentEnd(e3), end9Direction: tangentEnd(c9),
  sampledLengths: [traceLength(firstNine.slice(0, 3).flatMap(x => x.centerline)),
    traceLength(firstNine.slice(3).flatMap(x => x.centerline)), traceLength(prefix)],
  maxTrialToCanonicalDistance: sampleResidual, orderedCages: c.assignments.map(row => row.id),
  mountedOpeningMap: null
};

// Each record carries one separately based tangent frame, not a serial rotation.
const historical = c.history.A;
const closureFrame = historical.positive.sections.at(-1);
const oldFrame = historical.reference.sections.at(-1);
const oldTangent = unit(oldFrame.tangent);
const oldTransverse = unit(oldFrame.across);
const oldNormal = unit(cross(oldTangent, oldTransverse));
const historyMax = ((r1, r2) => Math.max(...r1.marker.map((p, i) => distance(p, r2.marker[i]))))
  (historical.positive, historical.negative);
assert.ok(distance(closureFrame.across, scale(oldFrame.across, -1)) < eps);
assert.ok(historical.reference.endToes.every((p, i) => distance(p, historical.positive.endToes[i]) < eps));
const elections = [false, true].flatMap(first => [false, true].map(second => {
  const modes = [first, second];
  const values = modes.map((elected, i) => {
    const sign = elected ? -1 : 1;
    const basis = [oldTangent, scale(oldTransverse, sign), scale(oldNormal, sign)];
    const directed = i === 0 ? basis : basis.map(v => sub(b(v), b([0, 0, 0])));
    const inverse = i === 0 ? directed : directed.map(v => sub(a(v), a([0, 0, 0])));
    assert.ok(Math.abs(det(directed) - 1) < eps);
    return {chart: i === 0 ? "A" : "B", elected, endpoint: directed,
      order: "Head towards Tail in its originating chart", inverseResidual: Math.max(...basis.map((v, j) => distance(v, inverse[j])))};
  });
  return {modes, directionCount: modes.filter(Boolean).length, independentlyMutual: first && second,
    parts: values, receipt: null};
}));

const [rv0, rv1, , rv3] = c.opening.receiver;
const halfReceiver = [distance(rv0, rv1) / 2, distance(rv0, rv3) / 2];
// A centered orthogonal planar cross-section at the already registered mouth.
// The thickness is the historical comparator, and the radial bound includes between samples.
const profiles = [0.12, 0.36].map(width => {
  const thickness = 0.02;
  const rows = [0, 45, 90, 135, 180].map(degrees => {
    const radians = degrees * Math.PI / 180;
    const cs = Math.abs(Math.cos(radians)), sn = Math.abs(Math.sin(radians));
    const hx = (width * cs + thickness * sn) / 2;
    const hy = (width * sn + thickness * cs) / 2;
    return {degrees, halfMargins: [halfReceiver[0] - hx, halfReceiver[1] - hy]};
  });
  return {width, thickness, rows, continuousMinimumMarginBound: Math.min(...halfReceiver) - Math.hypot(width / 2, thickness / 2)};
});
assert.ok(profiles[0].continuousMinimumMarginBound > 0);
assert.ok(profiles[1].rows.slice(0, 3).every(row => Math.min(...row.halfMargins) < 0));

// Historic seating test for the existing key only.
const stock = Object.fromEntries(native.cartridge.map(item => [item.id.split(":")[1], bounds(item.faces.flat())]));
const key = stock["string-key"];
function volume(a, b) {
  return a[0].map((x, i) => Math.max(0, Math.min(a[1][i], b[1][i]) - Math.max(x, b[0][i])))
    .reduce((all, axis) => all * axis, 1);
}
const contact = {
  key, guideClearance: [key[0][2] - stock["cartridge-left"][1][2], stock["cartridge-right"][0][2] - key[1][2]],
  floorClearance: key[0][1] - stock["cartridge-floor"][1][1],
  terminalContact: stock["cartridge-stop"][0][0] - key[1][0],
  occupied: Object.fromEntries(Object.entries(stock).filter(([id]) => id !== "string-key")
    .map(([id, receive]) => [id, volume(key, receive)])),
  shiftedAcrossOverlap: volume(key.map(p => add(p, [0, 0, 0.02])), stock["cartridge-right"])
};
assert.ok(Object.values(contact.occupied).every(v => v < eps) && contact.shiftedAcrossOverlap > 0);

const {eyeRay, layers} = r.snail;
const eye = eyeRay[0];
const near = layers.find(p => p.id === "inner-aperture").points;
const far = layers.find(p => p.id === "ordinary-flat-monitor").points;
const mid = points => scale(points.reduce(add, [0, 0, 0]), 1 / points.length);
const nearCenter = mid(near), farCenter = mid(far);
const between = scale(add(nearCenter, farCenter), 0.5);
const layerRead = (name, target) => ({name, target,
  near: meet(near, eye, sub(target, eye)), far: meet(far, eye, sub(target, eye))});
const optics = [layerRead("between near and far", between),
  layerRead("beyond both boundaries", add(farCenter, [0, 0, 0.2])),
  layerRead("outside finite near opening", add(between, [0.33, 0, 0])),
  layerRead("behind the Eye", add(eye, [0, 0, -0.2]))];
assert.ok(optics[0].near.forward && optics[0].near.inside && optics[0].near.parameter < 1 && optics[0].far.parameter > 1);
assert.ok(!optics[2].near.inside && !optics[3].near.forward);
const proj = point => [point[0] - eye[0], point[1] - eye[1], point[2] - eye[2]];
const local = proj(between);
const uv = scale(local.slice(0, 2), 1 / local[2]);
const back = add(eye, [uv[0] * local[2], uv[1] * local[2], local[2]]);

const returned = native.received;
assert.equal(returned.handed.receipt, null);
assert.equal(returned.exactReturn, true);
assert.equal(returned.handed.file.reference, returned.pivoted.file.reference);
console.log(JSON.stringify({
  executable: native.executable, reciprocalDeterminant: det(aToB),
  groundward: {six, xtAxleIncidence: axleXT, xtInB: xt.map(b), pointers,
    half: g.halfRead.half, translatedHalf: g.halfRead.translated, halfInverse: g.halfRead.inverse_residual,
    projectionVariance: g.charts.map(row => ({factor: row.seven.humanFraction, weight: row.weight, sum: row.presented, remainder: row.seven.remaining}))},
  conjointOpening: ordered,
  engagingmenting: {elections, historyMarkerDistanceAtSignedMid: historyMax,
    n18ClaspedTransportedAngle: c.n18Orientation.clasping.transportedSectionAngle,
    installedAxialTurn: c.n18Orientation.clasping.installedAxialTurn, profiles, appointedMaterialMount: null},
  cartridge: contact,
  receiving: {exactReturn: returned.exactReturn, visible: returned.handed.points.filter(v => v.visible).length,
    pivotChangesProjection: JSON.stringify(returned.handed.points.map(v => v.local)) !== JSON.stringify(returned.pivoted.points.map(v => v.local)),
    inverseResidual: Math.max(...returned.handed.points.map(v => v.inverseResidual)),
    refused: {wrongAudience: returned.wrongAudience, missingFrame: returned.missingFrame, staleGrant: returned.staleGrant, noHorn: returned.noHorn}, receipt: null},
  opticalLayers: {eye, nearCenter, farCenter, between, depth: local[2], recomputedInverseResidual: distance(between, back), optics}
}, null, 2));
