import assert from "node:assert/strict";
import {add, bBasis, det, distance, eps, fromB, length, meet, native, scale, sub, toB, slab} from "./geometry.mjs";

const {table, perch, cylinder, gauge, historical_gauge: arcs, variance, volume, post} = native.registered;
const center = table.finished_table;
const [[minX, , minZ], [maxX, y, maxZ]] = native.stock["cb:table"];
const tableFace = [[minX, y, maxZ], [maxX, y, maxZ], [maxX, y, minZ], [minX, y, minZ]];
const plate = perch.readable;
const eye = native.instrument.eye.origin;
const reflect = point => ({a: point, b: toB(point), returnError: distance(point, fromB(toB(point)))});

const marks = arcs.references.map(row => {
  const point = row.overlay[(row.overlay.length - 1) / 2];
  return {
    bearing: row.bearing, radius: row.radius, mark: reflect(point),
    tableFromPerch: meet(tableFace, perch.origin, sub(point, perch.origin)),
    ninthFromEye: meet(plate.corners, eye, sub(point, eye)),
    lengthAt135: row.radius * 3 * Math.PI / 4
  };
});
const pillar = [post[0][0], center[1], post[0][2]];
const halfFive = 2.5;
const offsets = [[-halfFive, 0, 0], [halfFive, 0, 0], [0, 0, -halfFive], [0, 0, halfFive]];
const fifth = offsets.map(offset => {
  const point = add(pillar, offset);
  return {offset, mark: reflect(point), table: meet(tableFace, perch.origin, sub(point, perch.origin))};
});
const [there, toward] = gauge.section;
const delta = sub(toward, there);
const obstruction = slab(native.stock["cb:seat-back"], there, delta, [eps, 1]);
const atEntry = add(there, scale(delta, obstruction.entry));
const openingThrough = perch.aperture.map(face => meet(face, eye, sub(perch.eighth_reference, eye)));
const projectionHalf = scale(plate.normal, Math.abs(native.registered.half.extent));
const landing = volume.landinging;
const legacy = cylinder.threshold;
const legacyInLanding = length([legacy[0] - landing.base[0], 0, legacy[2] - landing.base[2]]);
const heldFour = native.registered.flats.from.center;
const seven = scale(add(...native.registered.flats.common_edge), 0.5);
const two = native.glass.one.center;
const testedDirections = [
  {office: "SEVEN toward TWO opening", test: meet(native.glass.one.corners, seven, sub(two, seven))},
  {office: "TWO toward Glass", test: meet(native.glass.glass.face, two, sub(seven, two))},
  {office: "FOUR toward finished THREE", test: meet(tableFace, heldFour, sub(center, heldFour))},
  {office: "THREE toward FOUR", test: meet(native.registered.flats.from.corners, center, sub(heldFour, center))},
  {office: "THREE toward Pocketing TWO receiving", test: meet(native.glass.receiver, center, sub(native.glass.two.center, center))}
];
assert.ok(Math.abs(det(plate.basis) - 1) < eps);
assert.ok(Math.abs(det(bBasis) - 1) < eps);
assert.ok(variance.every(row => row.particular === null ||
  Math.abs(row.available - row.particular - row.remaining) < eps));
assert.ok(variance.at(-1).remaining < eps && obstruction.entry > 0);
assert.ok(marks[0].tableFromPerch.inside && marks[1].tableFromPerch.inside &&
  marks[2].tableFromPerch.inside);

console.log(JSON.stringify({
  executable: native.executable,
  ninth: {plate: plate.id, basis: plate.basis, determinant: det(plate.basis),
    origin: reflect(perch.origin), throughHalfInscription: reflect(add(perch.origin, projectionHalf)),
    throughHalfSegment: projectionHalf, openingThrough, mountingOfGaugePlate: null},
  sourceTable: {structural: table.structural_table, finished: reflect(center), tableFace, nativeHalf: native.registered.half},
  five: {office: "FIVE extent centered on retained Pillar dependency, worked comparison",
    pillar: post, center: reflect(pillar), span: [halfFive, halfFive], marks: fifth},
  marks, testedDirections, fixedThree: center, heldSix: native.instrument.six,
  road: variance,
  cylinders: {legacySurvey: {source: cylinder.source, threshold: reflect(legacy),
      width: cylinder.width, height: cylinder.height, frontBearing: cylinder.bearing,
      mounted: cylinder.installed, sectionOnly: true},
    registeredSIX: {source: landing.source, base: reflect(landing.base), top: reflect(landing.top),
      axis: landing.axisA, diameter: landing.diameter, height: landing.height, mounted: landing.mountedGroundwardBinding,
      legacyThresholdRadialDistance: legacyInLanding, radialMarginAtLegacyThreshold: landing.diameter / 2 - legacyInLanding,
      nativePostRadialOffset: landing.postOffset},
    commonMount: null, reciprocalProjectionQualified: false},
  seatBack: {delta, horizontal: [delta[0], 0, delta[2]], vertical: delta[1],
    obstruction, atEntry, A: gauge.section, B: gauge.section.map(toB)},
  dedicatedPlateAndInstalledAirinessMeasurement: null
}, null, 2));
