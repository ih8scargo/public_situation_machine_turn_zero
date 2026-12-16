import assert from "node:assert/strict";
import source from "../../../../priv/grounding/twentieth/lawful-relationings.json" with { type: "json" };
import continuing from "../../../../priv/grounding/twentieth/continuing-relationings.json" with { type: "json" };
import { add, cross, distance, dot, sub, times } from "../../../architecture/inspectioning/one-working-machine/model.mjs";
import { composeSeventeenthCQuarter } from "../../../architecture/inspectioning/one-working-machine/seventeenth-c-quarter.mjs";

const { arcs, squares } = composeSeventeenthCQuarter();
const { native, table, basis } = source.chart;
const rotate = vector => basis.reduce((sum, axis, index) => add(sum, times(axis, vector[index])), [0, 0, 0]);
const reciprocal = point => add(table, rotate(sub(point, native)));
const inverse = point => add(native, basis.map(axis => dot(axis, sub(point, table))));
const norm = vector => Math.hypot(...vector);
const unit = vector => times(vector, 1 / norm(vector));
const near = (actual, expected) => assert.ok(Math.abs(actual - expected) < 1e-9, `${actual} differs from ${expected}`);
const samePoint = (actual, expected) => near(distance(actual, expected), 0);
const signedTurn = (from, toward) => Math.atan2(cross(from, toward)[0], dot(from, toward)) * 180 / Math.PI;

near(dot(cross(basis[0], basis[1]), basis[2]), 1);
samePoint(arcs.commonDisplayedEndpoint, native);
samePoint(reciprocal(native), table);

function inspectBranch(branch, sections, upSign) {
  const head = branch.points[0];
  const tail = branch.points.at(-1);
  const chord = sub(tail, head);
  const length = norm(chord);
  const axis = unit(chord);
  const vertical = [0, 1, 0];
  const across = times(unit(sub(vertical, times(axis, dot(vertical, axis)))), upSign);
  const center = sub(add(head, times(chord, .5)), times(across, length / 2));
  const radius = length / Math.SQRT2;
  const startRadial = sub(head, center);
  const endRadial = sub(tail, center);
  const turnAxis = unit(cross(startRadial, endRadial));
  const headTangent = unit(cross(turnAxis, startRadial));
  const tailTangent = unit(cross(turnAxis, endRadial));
  const developed = Math.PI * radius / 2;
  const polyline = branch.points.slice(1).reduce((sum, point, index) => sum + distance(point, branch.points[index]), 0);
  samePoint(center, branch.chart.center);
  samePoint(headTangent, sections[0].bearing);
  samePoint(tailTangent, sections.at(-1).bearing);
  near(radius, branch.chart.radius);
  near(developed, branch.chart.developed);
  assert.ok(polyline < developed);
  const sectionInverse = Math.max(...sections.flatMap(section =>
    section.vertices.map(point => distance(point, inverse(reciprocal(point))))));
  near(sectionInverse, 0);
  return {
    head, tail, headB: reciprocal(head), tailB: reciprocal(tail), center,
    chord: length, radius, developed, polyline, excess: developed - length,
    halfway: upSign * length / 2 * Math.tan(Math.PI / 8),
    headTangent, tailTangent, headTangentB: rotate(headTangent), tailTangentB: rotate(tailTangent),
    sectionInverse,
    contacts: sections.flatMap(section => section.stockContacts.map(stock => [section.q, stock])),
  };
}

const medium = inspectBranch(arcs.towardHere, arcs.sections.map(section => section.towardHere), -1);
const little = inspectBranch(arcs.overAcross, arcs.sections.map(section => section.overAcross), 1);
assert.deepEqual(medium.contacts, [[0, "monitor"], [1, "seat-pan"]]);
assert.deepEqual(little.contacts, [[0, "monitor"], [.75, "monitor"]]);
samePoint(little.tail, squares.toward.center);
samePoint(medium.head, little.head);

const reversedLittle = times(little.headTangent, -1);
const turnAtCommonTWO = signedTurn(reversedLittle, medium.headTangent);
near(signedTurn(rotate(reversedLittle), medium.headTangentB), turnAtCommonTWO);
assert.ok(Math.abs(turnAtCommonTWO) > 1);
const first = arcs.sections[0];
const maxCornerMiss = (left, right) =>
  Math.max(...left.map(corner => Math.min(...right.map(other => distance(corner, other)))));
const commonSectionCornerMiss = Math.max(
  maxCornerMiss(first.overAcross.vertices, first.towardHere.vertices),
  maxCornerMiss(first.towardHere.vertices, first.overAcross.vertices));
assert.ok(commonSectionCornerMiss > 1e-6);
near(first.finiteGap, 0);

const opening = arcs.groundwardOpening;
samePoint(unit(sub(opening.control, opening.from)), opening.fromBearing);
samePoint(unit(sub(opening.toward, opening.control)), opening.towardBearing);
near(distance(opening.from, opening.control), 1);
near(distance(opening.control, opening.toward), 1);
near(dot(opening.fromBearing, opening.towardBearing), 0);
const hinge = continuing.wedging.hingeDelta;
const accounts = [3, 6, 9].map((office, index) => [13 * (index + 1), office, 16 * (index + 1)]);
assert.ok(accounts.every(([account, office, sum]) => account + office === sum));

console.log(JSON.stringify({
  accounts,
  upstanding: {
    start: opening.from, control: opening.control, end: opening.toward,
    sources: opening.letters.map(({ id, point }) => ({ id, point })),
    length: 1 + Math.asinh(1) / Math.SQRT2,
    fromBearing: opening.fromBearing, towardBearing: opening.towardBearing,
    endToMediumTail: sub(medium.tail, opening.toward),
  },
  medium, little,
  commonTWO: { centerGap: distance(medium.head, little.head), turnAtCommonTWO, commonSectionCornerMiss },
  arcCenterSeparation: distance(medium.center, little.center),
  combinedExcess: medium.excess + little.excess,
  hinge: { A: hinge, B: rotate(hinge), length: norm(hinge) },
  qualifiedPhysicalConnection: arcs.physicalReceivingConnection,
}, null, 2));
