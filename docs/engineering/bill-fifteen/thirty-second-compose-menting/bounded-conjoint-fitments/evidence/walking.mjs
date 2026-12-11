import assert from "node:assert/strict";
import {add, det, distance, dot, eps, fromB, length, native, scale, slab, sub, toB, unit} from "./geometry.mjs";

const walking = native.walking;
const pad = walking.native_pedal.appointedContact;
const marks = walking.body_landmarks;
const axle = native.stock["cb:square-axle"];
const yAxis = [0, 1, 0];
const transverse = unit(sub(marks.Lhip, marks.Rhip));
const padBox = [sub(pad.toward, pad.halfProfile), add(pad.toward, pad.halfProfile)];
const [padLow, padHigh] = padBox;
const planar = point => [0, point[1], point[2]];
const maxRadius = (center, box) => Math.max(...[box[0][1], box[1][1]].flatMap(y =>
  [box[0][2], box[1][2]].map(z => distance(planar(center), [0, y, z]))));
const xyz = point => ({point, b: toB(point), residual: distance(point, fromB(toB(point)))});

function swing(side) {
  const [knee, ankle, toe] = ["knee", "ankle", "toe"].map(name => marks[side + name]);
  const foot = sub(planar(toe), planar(ankle));
  const closest = Math.max(0, Math.min(1, dot(sub(planar(knee), planar(ankle)), foot) / dot(foot, foot)));
  const minShoeRadius = distance(planar(knee), add(planar(ankle), scale(foot, closest)));
  // Accept a deliberately generous finite envelope from the existing pedal comparison.
  const remainder = Math.hypot(pad.halfProfile[1], pad.halfProfile[2]);
  const minBound = minShoeRadius - remainder;
  const maxPad = maxRadius(knee, padBox);
  const nearestX = side === "L" ? ankle[0] - pad.halfProfile[0] - axle[1][0] :
    axle[0][0] - (ankle[0] + pad.halfProfile[0]);
  return {
    side, knee: xyz(knee), ankle: xyz(ankle), toe: xyz(toe),
    minimumShoeCenterlineRadius: minShoeRadius, conservativeFootRadiusMin: minBound,
    heldPedalRadiusMax: maxPad, allAnglePadRadialMargin: minBound - maxPad,
    allAngleSquareAxleLateralMargin: nearestX
  };
}

const feet = [swing("L"), swing("R")];
assert.ok(feet.every(row => row.allAnglePadRadialMargin > eps &&
  row.allAngleSquareAxleLateralMargin > eps));
const axial = native.registered.volume.axial;
const centerAxle = axle[0].map((x, i) => (x + axle[1][i]) / 2);
const fromBelow = [centerAxle[0], axle[0][1] - 0.5, centerAxle[2]];
const fromAbove = [centerAxle[0], axle[1][1] + 0.5, centerAxle[2]];
const coupon = walking.axle_coupon;
const couponHits = (origin, direction) =>
  coupon.floor.map(stock => slab(stock, origin, direction));
const floorUp = couponHits(fromBelow, yAxis);
const floorDown = couponHits(fromAbove, scale(yAxis, -1));
const offAxisFloor = couponHits(add(fromBelow, [coupon.bore * 0.6, 0, 0]), yAxis);
assert.ok(floorUp.every(hit => !hit) && floorDown.every(hit => !hit));
assert.ok(offAxisFloor.some(Boolean));
const materialAxle = {
  source: "cb:square-axle", stock: axle, axialDirection: yAxis,
  up: slab(axle, fromBelow, yAxis), down: slab(axle, fromAbove, scale(yAxis, -1)),
  alongAxialOfficeFromBelow: xyz(fromBelow), towardHereFromAbove: xyz(fromAbove),
  comparisonTableBoreRay: axial.ray, comparisonTableBorePositive: axial.referenceRayThroughBore,
  alongTableBoreReversedFromSameOrigin: axial.reverseParameter,
  actualAxleToBoreLateralOffset: axial.centreToStock.lateral,
  coupon: {source: coupon.source, frame: coupon.basis, determinant: det(coupon.basis),
    interval: coupon.axial_interval, width: coupon.width, bore: coupon.bore,
    clearancePerSide: (coupon.bore - coupon.width) / 2,
    floorOnlyAxialUp: floorUp, floorOnlyAxialDown: floorDown, offAxisFloor,
    reciprocalResidual: coupon.inverse_residual},
  mountedSharedSource: axial.commonMount
};
assert.ok(Math.abs(materialAxle.up.entry - 0.5) < eps);
assert.ok(Math.abs(materialAxle.down.entry - 0.5) < eps);
const road = walking.road_under;
const draft = walking.draft_road;
const underToCrossing = sub(road.lowCrossing, road.under);
const upFromCrossing = sub(road.departure, road.lowCrossing);
const projectionHandedness = det(road.projection.axes);
const receiverHandedness = det(road.receiver.axes);
assert.ok(Math.abs(Math.abs(projectionHandedness) - 1) < eps);
assert.ok(Math.abs(Math.abs(receiverHandedness) - 1) < eps);

console.log(JSON.stringify({
  executable: native.executable,
  fixedPedal: {id: pad.pedal, pan: pad.target, hold: xyz(pad.toward),
    contact: xyz(pad.point), panHeight: walking.pan.high[1], heldPadBounds: [padLow, padHigh],
    boundaryContactArea: 4 * pad.halfProfile[0] * pad.halfProfile[2],
    panInteriorOverlap: Math.max(0, walking.pan.high[1] - padLow[1]),
    opposedBearingRefusal: walking.opposite_bearing, historicalPedalStroke: pad.travel,
    historicalStartSeparation: pad.separation, contextualPretendReturn: walking.exact_pretend_return},
  swingingFoot: {comparisonAxis: transverse, installedPivot: null, feet},
  road: {source: road.id, profile: road.profile, underToCrossing, upFromCrossing,
    atUnder: xyz(road.under), atCrossing: xyz(road.lowCrossing), atDeparture: xyz(road.departure),
    signedDirectionTowardReceiver: unit(sub(road.receiver.origin, road.under)),
    signedComparisonProjection: {...road.projection, determinant: projectionHandedness},
    receivingFrame: {...road.receiver, determinant: receiverHandedness},
    heldDraft: {developed: draft.developed, chord: draft.chord, source: draft.source,
      first: draft.path[0], last: draft.path.at(-1)},
    protectedOccupiedRefusal: walking.retained_refusal,
    attachedFootToRoad: null, tractionReceipt: null},
  materialAxle,
  componentReturn: {exact: walking.exact_pretend_return, newTurn: native.recursive.existing_turn}
}, null, 2));
