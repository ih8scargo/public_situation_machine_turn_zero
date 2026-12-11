import assert from "node:assert/strict";
import {add, distance, earlier, eps, fromB, meet, native, scale, stockHits, sub, toB, unit} from "./geometry.mjs";

const prior = earlier("native.json");
const trial = earlier("fit.json");
const [firstI, u, secondI] = [11, 13, 16].map(index => prior.letterCages[index - 1]);
const startI16 = secondI.glassLeadingToe;
const throughU = unit(sub(u.glassLeadingToe, startI16));
const towardGlass = unit(sub(native.glass.glass.head, startI16));
const vectors = [
  ["throughHeldU", throughU],
  ["aimAtGlassCenter", towardGlass]
];
const half = vectors.map(([office, direction]) => {
  const endpoint = add(startI16, scale(direction, 0.5));
  return {
    office, start: startI16, direction, endpoint, endpointB: toB(endpoint),
    returnResidual: distance(fromB(toB(endpoint)), endpoint),
    distanceStillToHeldU: distance(endpoint, u.glassLeadingToe),
    halfStock: stockHits(startI16, direction, [eps, 0.5]),
    glassContinuing: meet(native.glass.glass.face, startI16, direction)
  };
});
const [_, terminal] = native.recursive.xt_toward_yt.points;
const one = trial.cageTrial.posts.I11.one;
const halfOccupied = trial.cageTrial.posts.I16.half;
assert.ok(half.every(row => Math.abs(distance(row.start, row.endpoint) - 0.5) < eps));
assert.ok(half.every(row => row.returnResidual < eps));
assert.ok(half.every(row => !row.glassContinuing.forward || row.glassContinuing.parameter > 0.5));
assert.equal(native.recursive.existing_turn, null);
assert.match(native.recursive.refused_terminus_purchase, /same finite Bar contact/);
console.log(JSON.stringify({
  executable: native.executable,
  I11: {role: "UP by ONE, inherited Purchase antecedent PRETEND", start: firstI.glassLeadingToe,
    end: one.endpoint, startArea: trial.cageTrial.posts.I11.startOwnCageArea, terminalArea: one.terminalOwnCageArea,
    signedMargin: one.signedAxialMarginPastOwnCage, occupiedSweep: one.sweptOwnCage},
  U13: {held: u.glassLeadingToe, address: u.id},
  I16: {role: "THROUGH by HALF, optical comparisons", half,
    separateOccupiedUpControl: {startArea: trial.cageTrial.posts.I16.startOwnCageArea,
      terminalArea: halfOccupied.terminalOwnCageArea, signedMargin: halfOccupied.signedAxialMarginPastOwnCage}},
  terminus: {a: terminal, b: toB(terminal), returnResidual: distance(fromB(toB(terminal)), terminal),
    currentBarDistance: distance(terminal, native.instrument.bar.center),
    guard: native.recursive.refused_terminus_purchase, prior: native.recursive.existing_turn,
    nativeAdmission: native.recursive.refused_admission, exactReturn: native.recursive.exact_return}
}, null, 2));
