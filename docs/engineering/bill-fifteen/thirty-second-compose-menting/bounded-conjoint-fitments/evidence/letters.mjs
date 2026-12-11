import assert from "node:assert/strict";
import {bBasis, chart, cross, det, distance, earlier, eps, fromB, meet, native, scale, stockHits, sub, toB, unit} from "./geometry.mjs";

const prior = earlier("native.json");
const oldFinite = earlier("fit.json");
const rows = prior.letterCages.slice(10, 16);
const [left, held, right] = [rows[0], rows[2], rows[5]];
const summed = sequence => sequence.reduce((total, row) => total + row.developed, 0);
const developed = [summed(rows.slice(0, 2)), summed(rows.slice(2, 5))];
const chord = [distance(left.nativeLeadingToe, held.nativeLeadingToe), distance(held.nativeLeadingToe, right.nativeLeadingToe)];
const [u, v] = native.glass.two.basis;
const pocket = native.glass.two.center;
const aperture = native.glass.receiver;
const finite = [distance(aperture[1], aperture[0]), distance(aperture[3], aperture[0])];
const reciprocal = face => face.map(toB);
const glass = native.glass.glass;
const relays = native.glass.addresses.map(row => {
  const direct = sub(row.two, row.glass);
  const returnA = meet(glass.face, row.two, scale(direct, -1));
  const returnB = meet(reciprocal(glass.face), toB(row.two), sub(toB(row.glass), toB(row.two)));
  return {
    address: row.address, incoming: row.one, onGlass: row.glass, target: row.two,
    receivingA: row.receiving, receivingB: row.b.receiving, returnA, returnB,
    reverseResidual: distance(returnA.point, fromB(returnB.point)),
    stock: stockHits(row.glass, direct, [eps, 1]), nativePhysical: row.physical
  };
});

const eye = native.instrument.eye.origin;
const normal = unit(cross(u, v));
const twoDirections = [left, right].map(row => {
  const end = row.glassLeadingToe;
  const d = unit(sub(end, glass.head));
  return {
    letter: row.index, toeInReceiverChart: chart(end, pocket, [u, v, normal]),
    eyeDirectionalImage: meet(glass.face, eye, d),
    reverseDirectionalImage: meet(glass.face, eye, scale(d, -1)),
    toeOpticalAimAtScreen: meet(glass.face, end, sub(glass.head, end)),
    toeAimInterveningStock: stockHits(end, sub(glass.head, end), [eps, 1])
  };
});

const remainder = Math.SQRT2 - developed.reduce((a, b) => a + b);
assert.ok(remainder > 0);
assert.ok(Math.abs(det(bBasis) - 1) < eps);
assert.ok(relays.every(row => row.reverseResidual < eps));
assert.deepEqual(relays.map(row => row.receivingA.inside), [true, true, false, false]);
assert.ok(relays.every(row => !row.nativePhysical));
assert.ok(oldFinite.machineOverlay.one.every(row => row.residual > eps));
console.log(JSON.stringify({
  exactExecutable: native.executable,
  basis: {aToB: bBasis, determinant: det(bBasis),
    lettersToGlass: det(prior.glassCageTransport.basis) / det(prior.glassCageTransport.sourceBasis)},
  letters: rows.map(row => ({source: row.id, index: row.index, letter: row.letter, toe: row.nativeLeadingToe, heldGlass: row.glassLeadingToe})),
  sideLengths: {developed, chord, chordWhole: distance(left.nativeLeadingToe, right.nativeLeadingToe),
    totalDeficitComparedWithSqrtTwo: remainder, symmetricArithmeticAllocation: remainder / 2},
  aperture: {registeredOneWidth: native.glass.one.extent, pocketOpening: finite, finiteCorners: aperture,
    nativeZeroClosureWithApertureHeld: false},
  centers: {glass: glass.head, receiver: pocket, heldHere: native.instrument.from_here},
  relays, twoDirections,
  survivingControls: {I11: oldFinite.cageTrial.posts.I11.half.terminalOwnCageArea,
    I16: oldFinite.cageTrial.posts.I16.half.terminalOwnCageArea,
    startingAreas: [oldFinite.cageTrial.posts.I11.startOwnCageArea, oldFinite.cageTrial.posts.I16.startOwnCageArea],
    unreachableScreen: !oldFinite.retainedI16.finiteScreenReachForAnyFixedPivot,
    machine: oldFinite.machineOverlay.one.map(({source, residual}) => ({source, residual}))}
}, null, 2));
