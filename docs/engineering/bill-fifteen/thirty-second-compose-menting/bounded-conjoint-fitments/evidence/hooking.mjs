import assert from "node:assert/strict";
import {bounds, distance, earlier, fromB, length, native, sub, toB} from "./geometry.mjs";

const old = earlier("fit.json");
const posts = old.cageTrial.posts;
const surfaces = [
  ["Glass", native.stock["cb:glass"]],
  ["Monitor", native.stock["cb:monitor"]],
  ["native Bar", native.instrument.bar.endpoints],
  ...Object.entries(native.stock).filter(([name]) => name.startsWith("ninth:"))
];
function pointToBox(point, [low, high]) {
  return length(point.map((x, i) => Math.max(low[i] - x, x - high[i], 0)));
}

const start = posts.I16.origin;
const stand = posts.I16.half.endpoint;
const half = posts.I16.half.stroke;
const profileRadius = Math.max(...posts.I16.footprint.map(vertex => distance(vertex, start)));
const envelope = half + profileRadius;
const receiving = surfaces.map(([source, box]) => ({
  source, fromI16Start: pointToBox(start, box), fromRetainedTerminal: pointToBox(stand, box)
}));
assert.ok(receiving.every(row => row.fromI16Start > envelope && row.fromRetainedTerminal > envelope));
const fixedSign = old.retainedI16.screen;
const i11Footprint = bounds(posts.I11.footprint);
const i16Footprint = bounds(posts.I16.footprint);
const contactSlopes = posts.I16.halfCageBoundaryInsideCap.map(facet => facet.signedDotAlongUp);
const terminal = native.recursive.xt_toward_yt.points[1];
const screenNormalDot = fixedSign.map(row => row.signedUpIncidence);

console.log(JSON.stringify({
  executable: native.executable,
  office: {inheritedOneAtI11: posts.I11.one.stroke, reciprocalHalfAtI16: half,
    complementaryHookingHalfAtI16: half, appointmentCreatesExtraMaterial: false},
  fixedTrial: {
    heldExistingProfileRadius: profileRadius, envelope, receiving,
    fixedPoseXGapBetweenI11AndI16Profiles: i16Footprint[0][0] - i11Footprint[1][0],
    screenNormalDot,
    cage: {minimumSignedLipSlope: Math.min(...contactSlopes), maximumSignedLipSlope: Math.max(...contactSlopes),
      terminalOccupiedArea: posts.I16.half.terminalOwnCageArea,
      supportedHookFace: null, supportedContactInterval: null}
  },
  succession: {point: terminal, b: toB(terminal), inverseResidual: distance(terminal, fromB(toB(terminal))),
    priorTurn: native.recursive.existing_turn, refusedPurchase: native.recursive.refused_terminus_purchase,
    refusedAdmission: native.recursive.refused_admission, exactNativeReturn: native.recursive.exact_return}
}, null, 2));
