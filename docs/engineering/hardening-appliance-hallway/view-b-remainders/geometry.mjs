import assert from "node:assert/strict";
import {readFileSync, writeFileSync} from "node:fs";
import {resolve} from "node:path";
import {pathToFileURL} from "node:url";

const [checkout, stagingFile, output] = process.argv.slice(2);
assert.ok(checkout && stagingFile && output, "Pass the pinned source checkout, staging.json and output directory.");
const atlas = "docs/architecture/inspectioning/one-working-machine/";
const source = path => JSON.parse(readFileSync(resolve(checkout, path), "utf8"));
const stage = JSON.parse(readFileSync(stagingFile, "utf8"));
const {composeSeventeenthCQuarter} = await import(pathToFileURL(resolve(checkout, atlas, "seventeenth-c-quarter.mjs")));
const {arcs, squares} = composeSeventeenthCQuarter();
const things = source(atlas + "composition.json").things;
const world = source("docs/architecture/inspectioning/machine-atlas/source-world.json");
const foldedHinge = source(atlas + "seventeenth-f-ledger.json").seam.hinge;
const continuing = source("priv/grounding/twentieth/continuing-relationings.json");
const sourceSeam = source("priv/grounding/twentieth/twentieth-c-relationings.json").seam;
const add = (a, b) => a.map((value, axis) => value + b[axis]);
const sub = (a, b) => a.map((value, axis) => value - b[axis]);
const times = (vector, scalar) => vector.map(number => number * scalar);
const dot = (a, b) => a.reduce((sum, value, axis) => sum + value * b[axis], 0);
const cross = ([x, y, z], [u, v, w]) => [y*w-z*v, z*u-x*w, x*v-y*u];
const norm = vector => Math.hypot(...vector);
const distance = (a, b) => norm(sub(a, b));
const unit = vector => times(vector, 1 / norm(vector));
const angle = (a, b) => Math.atan2(norm(cross(a, b)), dot(a, b)) * 180 / Math.PI;
const developed = points => points.slice(1).reduce((sum, point, index) => sum + distance(point, points[index]), 0);
const B = ([x, y, z]) => [x + 3, z + 5.02, .4 - y];
const A = ([x, y, z]) => [x - 3, .4 - z, y - 5.02];
const vectorB = ([x, y, z]) => [x, z, -y];
const pair = points => ({A: points, B: points.map(B)});
const close = points => [...points, points[0]];
const near = (first, second) => assert.ok(Math.abs(first - second) < 1e-10, `${first} ≠ ${second}`);
const nativeTurn = arcs.commonDisplayedEndpoint;
const middle = stage.poseFrame.center;
const grip = stage.poseFrame.grip;
const theta = stage.foldA * Math.PI / 180;
const rotateXT = ([x, y, z], t) => [x, y * Math.cos(t) - z * Math.sin(t), y * Math.sin(t) + z * Math.cos(t)];
const move = point => add(grip, rotateXT(sub(point, middle), theta));
const undo = point => add(middle, rotateXT(sub(point, grip), -theta));
near(distance(move([0, 0, 0]), stage.poseFrame.originForward), 0);

function arcReading(arc) {
  const path = arc.points;
  const chord = distance(path[0], path.at(-1));
  const analytic = arc.chart.radius * Math.PI / 2;
  const sampled = developed(path);
  const tangents = [arc.samples[0].tangent, arc.samples.at(-1).tangent];
  const inStaging = path.map(move);
  for (let index = 0; index < path.length; index++) {
    near(distance(undo(A(B(inStaging[index]))), path[index]), 0);
  }
  near(developed(inStaging), sampled);
  return {source: arc.id, endpoints: arc.endpoints, center: arc.chart.center, radius: arc.chart.radius,
    chord, analytic, sampled, analyticExcess: analytic - chord, sampledExcess: sampled - chord,
    path: pair(path), tangents: {A: tangents, B: tangents.map(vectorB)},
    stagedComparison: {path: pair(inStaging), tangentsA: tangents.map(t => rotateXT(t, theta)),
      tangentsB: tangents.map(t => vectorB(rotateXT(t, theta)))}};
}

const tiny = arcReading(arcs.overAcross);
const medium = arcReading(arcs.towardHere);
const inwardTiny = times(tiny.tangents.A.at(0), -1);
const outgoingMedium = medium.tangents.A.at(0);
const joinAngle = angle(inwardTiny, outgoingMedium);
const residual = sub(foldedHinge.from, foldedHinge.oldHinge[0]);
near(distance(residual, continuing.wedging.hingeDelta), 0);
near(distance(residual, stage.hinge.edgeDelta), 0);
const c = medium.chord;
const historicLipReach = (4 + c) / 2;
near(norm(residual), (4 - c) / 2);
near(norm(stage.hinge.sacralToLip), historicLipReach);
near(norm(cross(residual, unit(stage.hinge.sacralToSeam))), 0);
const halfPoints = sourceSeam.halfSections.flatMap((section, index) => section.path.slice(index ? 1 : 0));
near(developed(halfPoints), 2.5);
const fullSample = sourceSeam.totalSampleLength;
const actualMonitor = world.stock["cb:monitor"];
const glass = world.stock["cb:glass"];
const cabinet = world.aperture;
const [left, right] = cabinet.x;
const [bottom, top] = cabinet.y;
const nearPane = cabinet.z[1];
const rise = (top - bottom) / Math.SQRT2;
const cutaway = [[left, bottom, nearPane], [right, bottom, nearPane],
  [right, bottom + rise, nearPane + rise], [left, bottom + rise, nearPane + rise]];
// Reconstruct one source-addressed shell cut facet using the existing aperture law.
const [eightLow, eightHigh] = world.eight;
const extent = eightHigh[1] - eightLow[1];
const cutDatum = eightLow[1] - eightHigh[2] + 2 * extent - extent / Math.SQRT2;
const indices = [2, 7, 5];
const [cellX, cellY, cellZ] = add(eightLow, indices);
const firstZ = Math.max(cellZ, cellY - cutDatum);
const lastZ = Math.min(cellZ + 1, cellY + 1 - cutDatum);
assert.ok(lastZ > firstZ);
const shellSection = [[cellX,firstZ], [cellX+1,firstZ], [cellX+1,lastZ], [cellX,lastZ]]
  .map(([x,z]) => [x, cutDatum+z, z]);
const aliveGap = stage.tailToBar.A.nearest;
const [seat, table] = stage.twoThree.A.twoTowardThree;
const ground = squares.ground.center;
const four = things.find(thing => thing.id === "quadrangling");
const [worldLow, worldHigh] = world.six;
const fourCorner = four.paths[0][0];
const fourFar = four.paths.flat().reduce((far, point) => distance(point, fourCorner) > distance(far, fourCorner) ? point : far);
const sixFar = worldHigh;

function triangle([from, rightAngle, toward]) {
  return {points: pair([from, rightAngle, toward]), legs: [sub(rightAngle, from), sub(toward, rightAngle)],
    lengths: [distance(from, rightAngle), distance(rightAngle, toward), distance(from, toward)],
    elevation: angle(sub(toward, from), [toward[0]-from[0], 0, toward[2]-from[2]])};
}

const cubical = (low, high) => triangle([low, [high[0], low[1], high[2]], high]);
const chartSquares = Object.fromEntries(["ground", "here", "toward", "cross", "crossTable", "crossUp"].map(name => {
  const square = squares[name];
  const side = distance(...square.corners.slice(0, 2));
  return [name, {address: square.id, center: square.center, corners: pair(square.corners),
    basis: square.basis, side, half: side / 2, diagonal: distance(square.corners[0], square.corners[2])}];
}));
const stageThreeFour = triangle([aliveGap.closest, [aliveGap.point[0], aliveGap.closest[1], aliveGap.point[2]], aliveGap.point]);
const twoThree = triangle([seat, [table[0], seat[1], table[2]], table]);
const historicTriangle = triangle([nativeTurn, [nativeTurn[0], nativeTurn[1], medium.path.A.at(-1)[2]], medium.path.A.at(-1)]);
const orderedRoad = stage.path.A;
const roadTriangle = [orderedRoad[0], orderedRoad[3], orderedRoad.at(-1)];
const roadTriangleRead = triangle(roadTriangle);
const [leg1, leg2, roadChord] = roadTriangleRead.lengths;
const triangleExcess = leg1 + leg2 - roadChord;
assert.ok(triangleExcess > 0 && triangleExcess <= stage.seven.available);
const result = {tiny, medium, join: {ordered: [tiny.path.A.at(-1), nativeTurn, medium.path.A.at(-1)],
  tangentsA: [inwardTiny, outgoingMedium], tangentsB: [inwardTiny, outgoingMedium].map(vectorB), joinAngle,
  mountedReceivingConnection: arcs.physicalReceivingConnection, sections: arcs.sections.map(section => ({
    q: section.q, profile: section.towardHere.profile, finiteGap: section.finiteGap,
    stockContacts: {tiny: section.overAcross.stockContacts, medium: section.towardHere.stockContacts}}))},
  stock: {monitor: actualMonitor, monitorDepth: actualMonitor.bounds[1][2] - actualMonitor.bounds[0][2], glass,
    glassDepth: glass.bounds[1][2] - glass.bounds[0][2], cabAperture: cabinet,
    detachedCabCutaway: {corners: pair(cutaway), angleAboutXT: 45, source: "AtRestTheatre.detached_cutaway/1"},
    shellWedge: {source: "assets/js/appliance-shell.js · signedCage", address: "EIGHT/2/7/5/cutaway/45",
      interface: "EIGHT/face/Y/7/2/5", equationA: [0,1,-1,cutDatum], boundary: pair(shellSection)}},
  hinge: {source: "seventeenth-f-ledger.json#/seam/hinge and Twentieth B continuing source",
    historical: pair([foldedHinge.from, foldedHinge.toward]), reliable: pair(foldedHinge.oldHinge),
    foldedInclination: foldedHinge.degrees, deltaA: residual, deltaB: vectorB(residual), separation: norm(residual),
    derivedHalfDifference: (4-c)/2, historicLipReach, actualPinning: stage.hinge.actualPinning},
  variance: {arcAnalyticExcessSum: tiny.analyticExcess + medium.analyticExcess,
    fullNativeSample: fullSample, nativeHalfTrace: pair(halfPoints), consumed: 2.5, nativeQuarterRemainder: fullSample - 2.5,
    sameSampleArcMinusSacralChord: fullSample - c, sameQuarterAnalyticMinusSampled: medium.analytic - fullSample,
    ninthHistory: sourceSeam.eighth, tenthCorner: sourceSeam.tenthCorner},
  frames: {six: {bounds: world.six, diagonalTriangle: cubical(worldLow, sixFar)},
    four: {id: four.id, corners: pair([...new Set(four.paths.flat().map(JSON.stringify))].map(JSON.parse)),
      diagonalTriangle: cubical(fourCorner, fourFar)}, chartSquares,
    triangularReadings: {twoThree, threeFour: stageThreeFour, historicTriangle, roadTriangle: {...roadTriangleRead, sourceIndices: [0,3,5], triangleExcess}}, ground,
    waistbandNine: {developed: 9, detachedGalleryChord: 8, detachedRemainder: 1,
      source: "Bill Thirteen · Twenty-Eighth material-flow.md", registeredAsMounted: false},
    squareControls: [[3,4], [2,3], [4,6]].map(([s,t]) => ({s, t, cornerDelta: (t-s)/Math.SQRT2}))}};
assert.equal(result.join.mountedReceivingConnection, null);
assert.equal(result.variance.tenthCorner, null);
near(result.frames.six.diagonalTriangle.elevation, result.frames.four.diagonalTriangle.elevation);
writeFileSync(resolve(output, "geometry.json"), JSON.stringify(result, null, 2) + "\n");

const fields = ["station", "fold_A_deg", "fold_B_deg", "grip_x_A", "grip_x_B", "signed_normal", "order_A",
  "order_B", "allocated", "remaining", "projected_THREE", "return_FOUR", "road_to_seam_gap", "native_contacts", "valve_collar_matched"];
const rows = stage.sweep.map(({station, seven, charts: {A: a, B: b}}) => [
  station, a.viewFold, b.viewFold, a.bar.grip[0], b.bar.grip[0], a.bar.signedNormal,
  a.bar.order.join("→"), b.bar.order.join("→"), seven.particular, seven.remaining, seven.three.projected, seven.four.return,
  a.nearestRoad.residual, new Set(a.contact.map(contact => JSON.stringify(contact.point.map(n => Number(n.toFixed(10)))))).size, a.matchedValveCollar
]);
writeFileSync(resolve(output, "stations.tsv"), [fields, ...rows].map(row => row.join("\t")).join("\n") + "\n");

const colors = {tiny: "#06766b", medium: "#9d4e25", stage: "#344aa2", tail: "#136b5f", bar: "#172f44", gap: "#a73a39"};
const text = (x, y, value, cls = "small") => `<text x="${x}" y="${y}" class="${cls}">${value}</text>`;
const stroke = (points, plot, color, dash = "", width = 2.5) => `<polyline points="${points.map(p => plot(p).map(v => v.toFixed(2)).join(",")).join(" ")}" fill="none" stroke="${color}" stroke-width="${width}" ${dash ? `stroke-dasharray="${dash}"` : ""} stroke-linecap="round" stroke-linejoin="round"/>`;
const pin = (p, plot, color, r = 4) => { const [x,y] = plot(p); return `<circle cx="${x}" cy="${y}" r="${r}" fill="${color}"/>`; };
const box = (x, y) => `<rect x="${x}" y="${y}" width="535" height="308" rx="12" fill="#fffefb" stroke="#d4d8d6"/>`;
const format = n => n.toFixed(6);
function historic(face, offset) {
  const plot = face === "A" ? ([,y,z]) => [offset+400+z*92, 386-y*70] : ([,y,z]) => [offset+400+(y-5.02)*92, 386-(.4-z)*70];
  const mount = result.stock.detachedCabCutaway.corners[face];
  const handle = face === "A" ? "VIEW A · FIVE–SIX–NINE · UP" : "VIEW B · SIX–FIVE–NINE · OUT";
  const points = [tiny.path[face].at(-1), medium.path[face][0], medium.path[face].at(-1)];
  const [a,b] = actualMonitor.bounds;
  const monitor = [[3,a[1],a[2]],[3,b[1],a[2]],[3,b[1],b[2]],[3,a[1],b[2]]];
  const [g,h] = glass.bounds;
  const glazing = [[3,g[1],g[2]],[3,h[1],g[2]],[3,h[1],h[2]],[3,g[1],h[2]]];
  return box(offset, 86) + text(offset+18, 114, handle, "heading") + text(offset+18, 133, face === "A" ? "Sagittal read · +Y up, +Z right" : "Sagittal read · −Z up, +Y right")
    + stroke(close(pair(monitor)[face]), plot, "#263d4d", "", 2)
    + stroke(close(pair(glazing)[face]), plot, "#6e8794", "", 1)
    + stroke([mount[1], mount[2]], plot, "#647580", "5 5", 1.5)
    + stroke(tiny.path[face].toReversed(), plot, colors.tiny) + stroke(medium.path[face], plot, colors.medium)
    + points.map((p, i) => pin(p, plot, [colors.tiny, colors.bar, colors.medium][i])).join("")
    + [["Tiny", -30,-12], ["Common turn", 13,23], ["Medium endpoint", -95,18]].map(([label, dx, dy], i) => { const [x,y]=plot(points[i]); return text(x+dx,y+dy,label); }).join("")
    + text(offset+18, 374, `Tiny chord ${format(tiny.chord)} · Medium chord ${format(medium.chord)} · tangent break ${joinAngle.toFixed(3)}°`);
}
function paused(face, offset) {
  const plot = face === "A" ? ([x,y,z]) => [offset+49 + 70*x + 34*z, 658-22*y+10*z] : ([x,y,z]) => [offset+17 + 70*(x-3) + 34*(y-3), 628+22*z+10*(y-2)];
  const resident = stage.sweep.find(item => item.station === stage.station).charts[face];
  const [first,last] = resident.orderedReadingEnds;
  const nearest = stage.tailToBar[face].nearest;
  const ninth = stage.ninth.point[face][0];
  return box(offset, 408) + text(offset+18, 435, `Paused STAGING · ${face} · fold ${resident.viewFold}° · ${resident.bar.order.join(" → ")}`, "heading")
    + text(offset+18, 455, "Same source Bar, Tail and TURN · opposite end of Regarding")
    + stroke(stage.seatedHinge[face], plot, "#79848a", "5 6", 1.5)
    + stroke([first,last], plot, colors.bar, "", 4) + pin(first,plot,"#5b50a6",5) + pin(last,plot,"#172f44",5)
    + [[first,"Approaching end"], [last,"Receiving end"]].map(([point,label], i) => {const [x,y]=plot(point); return text(x+(i?5:-54),y+(i?20:-13),label);}).join("")
    + stroke(resident.approaching,plot,colors.stage) + stroke(stage.tail[face],plot,colors.tail,"7 3")
    + stroke([nearest.closest,nearest.point],plot,colors.gap,"3 4",2) + pin(ninth,plot,"#755092")
    + (() => { const [x,y]=plot(ninth); return text(x-34,y-12,"NINTH Perch"); })()
    + text(offset+18, 682, `Finite Tail–Bar gap ${format(nearest.residual)} · no contact`)
    + text(offset+18, 701, `THREE projected = FOUR return = ${format(stage.seven.three.projected)} extents`);
}
const svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1110 779" role="img" aria-labelledby="title description">
<title id="title">The little bend and the other end of the Bar</title><desc id="description">Paired native charts of the source quarter curves and one signed prospective Stage, with finite Tail miss, the same Bar in reverse reading order, and held NINTH.</desc>
<style>text{font-family:system-ui,sans-serif;fill:#182d3c}.heading{font-size:17px;font-weight:650}.small{font-size:12px}.headline{font-size:29px;font-weight:680}.leg{font-size:13px}</style>
<rect width="1110" height="779" fill="#f2f4f2"/>
${text(16,42,"The little bend and the other end of the Bar","headline")}${text(16,65,"Bill Green the Sixteenth · one held synthetic STAGING, decoded with the existing signed chart","leg")}
${historic("A",12)}${historic("B",563)}${paused("A",12)}${paused("B",563)}
${text(16,742,"Upper plates · teal tiny, rust medium, grey dashed CAB cutaway, dark Monitor and lighter Glass","leg")}
${text(16,762,"Lower plates · indigo ordered Road, teal dashed Tail, red dashed clearance witness. TENTH corner and mounted Cage legs await registration.","leg")}
</svg>\n`;
writeFileSync(resolve(output, "paired-regard.svg"), svg);
