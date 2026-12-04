import { createHash } from "node:crypto";
import { readFileSync } from "node:fs";
import assert from "node:assert/strict";
import test from "node:test";
import { createVampGeometry, nativeVampHelix, sampleVamp, vampWedging, verifyVampGeometry, VAMP_SOURCES } from
  "../../docs/architecture/inspectioning/one-working-machine/vamp-geometry.mjs";

const specimen = createVampGeometry();
const root = new URL("../../", import.meta.url);
const bytes = id => readFileSync(new URL(VAMP_SOURCES.sources[id].path, root));
const source = id => JSON.parse(bytes(id));
const close = (a, b) => assert.ok(Math.abs(a - b) < 1e-9, `${a} differs from ${b}`);
const near = (a, b) => a.forEach((coordinate, i) => close(coordinate, b[i]));
const difference = (a, b) => a.map((coordinate, i) => coordinate - b[i]);

test("all compact evidence resolves to exact inherited source bytes and signed records", () => {
  for (const [id, {sha256}] of Object.entries(VAMP_SOURCES.sources)) {
    assert.equal(createHash("sha256").update(bytes(id)).digest("hex"), sha256, id);
  }
  const ninth = source("ninth");
  const operating = source("operating");
  const eighth = source("eighth");
  assert.deepEqual(specimen.A.cross.corners, ninth.measures.cross.corners);
  assert.deepEqual(specimen.A.crossing.corners, ninth.measures.crossing.corners);
  assert.deepEqual(specimen.optical, ninth.optics.eyes);
  assert.deepEqual(specimen.coil.points, operating.assembly.ribbon.map(section => section.point));
  assert.deepEqual(specimen.footings.map(({platform}) => platform), operating.assembly.footings.map(({platform}) => platform));
  assert.deepEqual(specimen.tableFooting, ninth.platform);
  assert.deepEqual(specimen.nativeRefusal, eighth.heldNative);
  assert.equal(specimen.nativeRefusal.panStation, 24);
  assert.equal(specimen.nativeRefusal.panMargin, -.15);
  assert.deepEqual(VAMP_SOURCES.world.seventh, source("world").seventh);
  assert.deepEqual(VAMP_SOURCES.world.poses, source("composition").poses.map(({id}) => id));
  assert.equal(VAMP_SOURCES.world.poses.length, 28);
  assert.deepEqual(VAMP_SOURCES.helix, source("helix").law);
  assert.deepEqual(specimen.ceiling.trace, source("plates").configurationTrial.enclosure);
  assert.match(bytes("enclosure").toString(), /project\(\[3,y,-2\.3\]\) for y in \(6\.35,7\.27\)/);
  assert.deepEqual(verifyVampGeometry(specimen), []);
});

test("the two apparatuses and signed DOWN and UP apertures retain the independent THREE, FOUR and FOUR offices", () => {
  assert.deepEqual(specimen.A.seat, [3, 1, -3]);
  assert.deepEqual(specimen.B.seat, [3, 1, 1]);
  assert.notDeepEqual(specimen.A.cross.corners, specimen.B.cross.corners);
  assert.deepEqual(specimen.A.aperture.center, [3, 2.4, -2.5]);
  assert.deepEqual(specimen.seam.intermediate.center, [3, 2.4, -1]);
  assert.deepEqual(specimen.B.aperture.center, [3, 2.4, .5]);
  assert.equal(specimen.B.aperture, specimen.seam.mirror);
  for (let i = 0; i < 4; i += 1) {
    const [x, y, z] = specimen.A.aperture.corners[i];
    near(specimen.B.aperture.corners[i], [x, y, -2 - z]);
  }
  near(specimen.A.bearing, [0, -Math.SQRT1_2, Math.SQRT1_2]);
  near(specimen.B.bearing, [0, Math.SQRT1_2, Math.SQRT1_2]);
  assert.equal(specimen.seam.compoundAngle, 90);
  assert.deepEqual(specimen.seam.intervals, [1.5, 1.5]);
  assert.equal(specimen.seam.developedExtent, 3);
  assert.deepEqual(specimen.regions.here.bounds, [[.5, 0, -6.5], [8.5, 8, -2.5]]);
  assert.deepEqual(specimen.regions.projected.bounds, [[.5, 0, -2.5], [8.5, 8, 1.5]]);
  assert.equal(specimen.regions.here.depth, 4);
  assert.equal(specimen.regions.projected.depth, 4);
  assert.equal(specimen.regions.installedPartition, null);
  assert.equal(specimen.seventh.mountedTransform, null);
  assert.equal(specimen.seam.mirrorPlane.mounting, null);
  const {staircase} = specimen.seventh;
  assert.deepEqual(staircase.references, source("staircase").prospective_staircase.references);
  assert.equal(staircase.references.length, 9);
  assert.equal(staircase.references[0].source_parameter, 1);
  assert.equal(staircase.references.at(-1).source_parameter, 0);
  for (const {source_parameter, origin, tangent, xt_to_xt, acquired} of staircase.references) {
    const native = nativeVampHelix(1 - source_parameter);
    near(native.nativePoint, origin);
    near(native.tangent, tangent);
    assert.equal(acquired, false);
    close(Math.hypot(...difference(...xt_to_xt)), 1);
  }
});

test("authoring selects distinct signed staging and crossing addresses before any continuous reciprocal motion", () => {
  const stagingPoint = [2.5, 2.4, -1];
  const crossingPoint = [3.5, 1.75, -2.0875];
  const chosen = createVampGeometry({stagingPoint, crossingPoint, sourceRevision: specimen.sourceRevision});
  assert.deepEqual(sampleVamp(chosen, 0).point, stagingPoint);
  assert.deepEqual(chosen.phases[0].points, [stagingPoint, crossingPoint, [2.5, 2.4, -2.5]]);
  assert.deepEqual(chosen.B.point, [2.5, 2.4, .5]);
  assert.deepEqual(chosen.strings[0].toward, chosen.strings[1].from);
  assert.deepEqual(chosen.strings[0].toward, stagingPoint);
  assert.deepEqual(chosen.strings[1].toward, chosen.B.point);
  assert.ok(chosen.strings[0].points.every(point => point[2] <= -1));
  assert.ok(chosen.strings[1].points.every(point => point[2] >= -1));
  assert.deepEqual(verifyVampGeometry(chosen), []);
  assert.throws(() => createVampGeometry({stagingPoint: [3, 2.4, -1.01]}), /outside its registered/);
  assert.throws(() => createVampGeometry({stagingPoint: [5, 2.4, -1]}), /outside its registered/);
  assert.throws(() => createVampGeometry({crossingPoint: [3, 2.4, -1.05]}), /outside its registered/);
  assert.throws(() => createVampGeometry({chart: "screen pixels"}), /exact appointed TWO Cross/);
  assert.throws(() => createVampGeometry({sourceRevision: "other-revision"}), /exact appointed TWO Cross/);
});

test("motion is deterministic in either direction, connects exact Footings and stops at ceiling contact", () => {
  const addresses = Array.from({length: 257}, (_, index) => index / 256);
  const readings = addresses.map(progress => sampleVamp(specimen, progress));
  assert.deepEqual([...addresses].reverse().map(progress => sampleVamp(specimen, progress)).reverse(), readings);
  assert.ok(readings.every(sample => sample.point[1] <= 6.75 && !sample.roofStanding));
  assert.deepEqual(specimen.phases.map(({id}) => id), ["staging", "string-here", "string-across", "receiving", "coiling", "ceiling"]);
  specimen.phases.slice(1).forEach(({points, start}, i) => {
    assert.deepEqual(points[0], specimen.phases[i].points.at(-1));
    near(points[0], sampleVamp(specimen, start).point);
  });
  assert.deepEqual(specimen.footings.map(({station}) => station), [12, 24, 36, 48]);
  for (const footing of specimen.footings) {
    const sample = sampleVamp(specimen, footing.progress);
    assert.equal(sample.phase, "coiling");
    assert.equal(sample.station, footing.station);
    assert.deepEqual(sample.point, footing.pathPoint);
    assert.equal(footing.turn, 1 / 8);
  }
  assert.deepEqual(specimen.coil.transitions.map(({angle}) => angle), [-90, -90]);
  assert.deepEqual(specimen.coil.transitions[0].displacement, [0, 1, 1]);
  assert.equal(specimen.coil.nextApproaching.office, "THIS NEXT APPROACHING LANDINGING FROM HERE");
  const halfway = specimen.footings[1].progress;
  const wedges = vampWedging(specimen, halfway);
  assert.equal(wedges.lines.length, 6);
  assert.deepEqual(wedges.head.center, sampleVamp(specimen, halfway).point);
  assert.deepEqual(wedges.tail.center, sampleVamp(specimen, halfway + .045).point);
  assert.notDeepEqual(wedges.tail.normal, wedges.head.normal);
  assert.equal(specimen.inscriptions.length, 8);
  assert.ok(specimen.inscriptions.every(({progress, phaseId}) => sampleVamp(specimen, progress).phase === phaseId));
  const landing = sampleVamp(specimen, 1);
  assert.deepEqual(landing.point, [3, 6.75, -2.3]);
  assert.equal(landing.ceilingContact, true);
  assert.equal(landing.roofStanding, false);
  assert.deepEqual(sampleVamp(specimen, 1.25), landing);
  close(specimen.ceiling.approachExtent, .4);
  close(specimen.ceiling.beyondExtent, .52);
  assert.throws(() => sampleVamp(specimen, NaN), /finite number/);
});

test("deliberate omissions and substitutions refuse even when the remaining presentation can draw", () => {
  const refused = [
    [model => { delete model.A.cross; }, /TWO Cross/],
    [model => { model.A.crossing = model.A.cross; }, /FOUR Crossing/],
    [model => { model.B.seat = model.A.seat; }, /reciprocal Seat/],
    [model => { model.B.aperture = model.A.aperture; }, /mirror aperture/],
    [model => { model.seventh.staircase.references.reverse(); }, /staircase/],
    [model => { model.seam.intervals = [3, 0]; }, /SEAM/],
    [model => { model.regions.here.depth = 8; }, /FOUR and FOUR/],
    [model => { model.strings.pop(); }, /two-String/],
    [model => { model.phases[2].points.shift(); }, /discontinuous/],
    [model => { model.coil.points = model.coil.points.slice(1); }, /placed coil/],
    [model => { model.footings[0].point = model.tableFooting.anchor; }, /Footings/],
    [model => { model.bellows.sections.reverse(); }, /Bellows/],
    [model => { model.ceiling.roof = "ACQUIRED"; }, /roof hold/],
    [model => { model.phases.at(-1).points.push([3, 7.27, -2.3]); }, /discontinuous/],
    [model => { model.nativeRefusal.panMargin = .15; }, /Seat Pan refusal/],
  ];
  for (const [alter, reason] of refused) {
    const changed = structuredClone(specimen);
    alter(changed);
    assert.match(verifyVampGeometry(changed).join("; "), reason);
  }
});
