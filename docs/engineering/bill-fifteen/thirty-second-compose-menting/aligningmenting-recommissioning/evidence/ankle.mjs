import assert from "node:assert/strict";
import {execFileSync} from "node:child_process";
import {resolve} from "node:path";
import {pathToFileURL} from "node:url";
import {
  add, cross, distance, dot, eps, fromB, length, meet, native,
  rotateX, scale, stockHits, sub, toB, unit
} from "../../bounded-conjoint-fitments/evidence/geometry.mjs";

const checkout = process.argv[2];
if (!checkout) throw new Error("Pass the pinned Gobbs checkout.");
const executable = execFileSync("git", ["-C", checkout, "rev-parse", "HEAD"], {encoding: "utf8"}).trim();
const source = "docs/architecture/inspectioning/one-working-machine/sixteenth-geometry.mjs";
const {composeSixteenthGeometry} = await import(pathToFileURL(resolve(checkout, source)));
const historical = composeSixteenthGeometry({phase: "ankle"}).walking;
const historicalWithStroke = composeSixteenthGeometry({phase: "walking"}).walking;
const body = native.walking.body_landmarks;
const pad = native.walking.native_pedal.appointedContact;
const [padLow, padHigh] = [sub(pad.toward, pad.halfProfile), add(pad.toward, pad.halfProfile)];
const sagittalProfileAllowance = Math.hypot(pad.halfProfile[1], pad.halfProfile[2]);
const axis = unit(sub(body.Lhip, body.Rhip));
const axle = native.stock["cb:square-axle"];

const measureBoxDistance = (point, [low, high]) =>
  length(point.map((coordinate, i) => Math.max(low[i] - coordinate, coordinate - high[i], 0)));
const ray = native.instrument.eye;
const glassFace = native.glass.glass.face;
const opposite = d => scale(d, -1);
const bVector = d => sub(toB(d), toB([0, 0, 0]));

const legs = ["L", "R"].map(side => {
  const [knee, ankle, toe] = ["knee", "ankle", "toe"].map(joint => body[side + joint]);
  const bend = sub(ankle, knee);
  const foot = sub(toe, ankle);
  const relativeAngle = Math.acos(dot(unit(opposite(bend)), unit(foot))) * 180 / Math.PI;
  const toeRadius = length(foot);
  const rotation = historical.ankleEnvelopeDegrees * Math.PI / 180;
  const advancedToe = add(ankle, rotateX(foot, rotation));
  const restoredToe = add(ankle, rotateX(sub(fromB(toB(advancedToe)), ankle), -rotation));
  const totalFootRadius = toeRadius + sagittalProfileAllowance;
  const nearPad = measureBoxDistance(ankle, [padLow, padHigh]);
  return {
    side, knee, ankle, ankleB: toB(ankle), toe, bend, foot, relativeAngle,
    bendNormal: unit(cross(bend, foot)), toeRadius, historicalExtremeToe: advancedToe,
    inverseToeResidual: distance(toe, restoredToe), conservativeEnvelopeRadius: totalFootRadius,
    padDistance: nearPad, allAnglePadGapAtLeast: nearPad - totalFootRadius,
    allAngleAxleLateralMargin: measureBoxDistance([ankle[0], 0.5, -3], axle) - pad.halfProfile[0],
    kneeAnkleLength: length(bend),
    hypotheticalConjointReachAboutKnee: [length(bend) - totalFootRadius, length(bend) + totalFootRadius]
  };
});

const optical = [-5, 0, 5].map(degrees => {
  const theta = degrees * Math.PI / 180;
  const direction = rotateX(ray.direction, theta);
  return {
    degrees, origin: ray.origin, direction,
    glass: meet(glassFace, ray.origin, direction),
    crossing: meet(native.instrument.crossing.corners, ray.origin, direction),
    stock: stockHits(ray.origin, direction),
    inverseDirectionResidual: distance(ray.direction, rotateX(direction, -theta))
  };
});

assert.ok(legs.every(leg => leg.inverseToeResidual < eps && leg.allAnglePadGapAtLeast > eps));
assert.ok(legs.every(leg => leg.allAngleAxleLateralMargin > eps));
assert.ok(Math.abs(legs[0].historicalExtremeToe[1] - historical.ankleOnlyGap) < eps);
assert.ok(optical[0].glass.forward && optical[0].glass.inside);
assert.ok(!optical[1].glass.inside && !optical[2].glass.inside);

console.log(JSON.stringify({
  executable, source,
  pickedSourceFrame: {axisA: axis, axisB: bVector(axis), normalAgreement: dot(axis, legs[0].bendNormal)},
  joints: legs,
  inheritedWitness: {
    ankleExtremumDegrees: historical.ankleEnvelopeDegrees, ankleOnlyGroundGap: historical.ankleOnlyGap,
    historicalSeparateStroke: historicalWithStroke.fraction, groundPoint: historicalWithStroke.pad,
    mounted: historical.support, receipt: historical.physicalReceipt
  },
  opticalComparison: {mode: "Fixed seated Eye; trial direction only. Light retained separately.", directions: optical},
  heldSeparately: {pedal: pad.toward, squareAxle: axle, light: native.instrument.light},
  actualPinReceiver: null, installedOperatingInterval: null, coupledTransmission: null
}, null, 2));
