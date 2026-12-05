import test from "node:test";
import assert from "node:assert/strict";
import snapshot from "../../docs/architecture/inspectioning/one-working-machine/composition.json" with {type: "json"};
import inheritance from "../../docs/architecture/inspectioning/one-working-machine/architectural-accounting/architectural-inheritance-ledger.json" with {type: "json"};
import authority from "../../docs/architecture/inspectioning/one-working-machine/fifteenth-contraption-authority.json" with {type: "json"};
import {composeFourteenthGeometry} from "../../docs/architecture/inspectioning/one-working-machine/fourteenth-geometry.mjs";
import {composeFifteenthContraption} from "../../docs/architecture/inspectioning/one-working-machine/fifteenth-contraption.mjs";
import {composeFifteenthTheatre} from "../../docs/architecture/inspectioning/one-working-machine/fifteenth-theatre.mjs";
import {createFifteenthToyBox, layToyBoxCarrier} from "../../docs/architecture/inspectioning/one-working-machine/fifteenth-toy-box.mjs";

const nearlyEqual = (a, b, tolerance = 1.0e-9) => Math.abs(a - b) <= tolerance;
const close = (a, b) => a.length === b.length && a.every((value, i) => nearlyEqual(value, b[i]));
const box = () => createFifteenthToyBox(snapshot.things, composeFifteenthContraption());
const circuit = () => composeFourteenthGeometry().theatre;

test("28–29 · the exact 86 offices govern localized signed Stationings and core Storybooking", () => {
  const toybox = box();
  assert.equal(toybox.offices.length, 86);
  assert.deepEqual(toybox.offices, inheritance.toyBoxOfficeRecords);
  assert.equal(toybox.stations.length, 45);
  assert.equal(toybox.unfurnished.length, 48);
  assert.equal(toybox.byId.get("floor").cubical, null, "the inherited −.32 Groundward floor lies adjoining EIGHT");
  const cards = ["alcove", "sitting", "seat", "horn", "tunnel", "cross", "crossing", "table",
    "footings", "pedal", "pan", "valve", "lockings", "mixing", "needle", "bobbin", "bug",
    "gauge", "camera", "projectioning", "eye", "glass", "diorama", "contraption"];
  const officesByID = new Map(toybox.offices.map(office => [office.id, office]));
  for (const id of cards) {
    const station = toybox.byId.get(id);
    assert.ok(station, `unfurnished Core Affordmenting: ${id}`);
    assert.ok(officesByID.get(station.inheritedOffice));
    assert.match(station.source.revision, /^[a-f0-9]{40}$/);
    assert.ok(station.source.path);
    assert.equal(station.authority, "regarding-only");
    assert.ok(station.datum.length === 3 && station.datum.every(Number.isFinite));
    assert.ok(station.links.every(id => toybox.byId.has(id)), "each adjoining Rail authorizes a readback");
  }
  for (const [id, thing, expectedPoint] of [
    ["pedal", authority.pedal.id, [3.175, 1.1, -3]],
    ["cross", authority.cross.id, authority.table.surface],
    ["crossing", authority.crossing.id, authority.table.surface],
    ["valve", authority.valve.id, [3.175, 1.1, -3]],
    ["camera", "table-camera", authority.camera.origin],
  ]) {
    const station = toybox.byId.get(id);
    assert.equal(station.thing, thing);
    assert.ok(close(station.datum, expectedPoint));
  }
  const gauge = toybox.byId.get("gauge");
  assert.equal(gauge.label, "THIS ONE OSCILLATIONING AIRINESS GAUGE");
  assert.equal(gauge.cubicalOffice, "FOUR");
  assert.equal(toybox.byId.get("airplane"), undefined, "the missing supported correspondence remains disclosed");
});

test("30–33 · a square Rail Stationing, circular disc and return retain the same source", () => {
  const toybox = box();
  const station = toybox.byId.get("cross");
  assert.ok(nearlyEqual(Math.max(...station.square.map(Math.abs)), 1));
  assert.ok(Math.hypot(...station.aperture) + station.discRadius < station.circleRadius);
  const fromSeatedGround = station.datum.map((value, i) => value - [3, 0, -3][i]);
  const length = Math.hypot(fromSeatedGround[0], fromSeatedGround[2]);
  assert.ok(close(station.bearing, [fromSeatedGround[0] / length, -fromSeatedGround[2] / length]));
  assert.ok(nearlyEqual(station.aperture[0] * station.square[1] - station.aperture[1] * station.square[0], 0));
  const elected = toybox.elect(station.id, station.address);
  assert.ok(elected.ok);
  assert.equal(elected.disc.source, station.source);
  assert.equal(elected.disc.origin, station.datum);
  assert.equal(elected.disc.thing, authority.cross.id);
  assert.equal(elected.disc.needle, "needle");
  assert.equal(toybox.regard(elected).station, station);
  assert.deepEqual(toybox.returnFrom(elected).square, station.square);
  assert.equal(toybox.returnFrom(elected).authority, "regarding-only");
  const neighbour = toybox.byId.get("pedal");
  assert.ok(!toybox.elect(station.id, neighbour.address).ok);
  assert.ok(!toybox.regard({...elected, disc: {...elected.disc, thing: neighbour.thing}}).ok);
  assert.ok(!toybox.regard({...elected, disc: {...elected.disc, source: neighbour.source}}).ok);
  assert.ok(!toybox.regard({...elected, disc: {...elected.disc, address: "generic-carousel/0"}}).ok);
  assert.equal(layToyBoxCarrier([3, 3, -3]), null, "an axial point alone provides no circumferential Bearing");
});

test("continuing octagonal Standing · the receiving setback retains all originating Bearings and conflicts", () => {
  const source = circuit();
  const composed = composeFifteenthTheatre(source);
  assert.equal(source.setback, 4.6);
  assert.ok(nearlyEqual(composed.setback, 2.257567610675572));
  assert.deepEqual(composed.inheritedConflicts, ["ROOMING/03", "ROOMING/04", "ROOMING/05", "ROOMING/06"]);
  assert.deepEqual(composed.conflicts, []);
  assert.equal(composed.nativeCommonEnvelope, true);
  assert.equal(composed.fittedJambs, false);
  assert.equal(composed.approachAuthority, false);
  const bounds = [[.5, 0, -6.5], [8.5, 8, 1.5]];
  const finitePoints = [...composed.flooring, ...composed.doors.flatMap(door => door.corners)];
  assert.ok(finitePoints.every(point => point.every((value, i) => value >= bounds[0][i] - 1e-9 && value <= bounds[1][i] + 1e-9)));
  assert.ok(finitePoints.some(point => nearlyEqual(point[0], bounds[0][0])));
  const measure = (a, b) => Math.hypot(...a.map((n, i) => n - b[i]));
  for (const [index, door] of composed.doors.entries()) {
    const old = source.doors[index];
    assert.equal(door.angle, old.angle);
    assert.equal(door.bearing, old.bearing);
    assert.equal(door.threshold, old.threshold);
    assert.equal(door.sourceCorners, old.corners);
    assert.ok(nearlyEqual(measure(door.corners[0], door.corners[1]), .84));
    assert.ok(nearlyEqual(measure(door.corners[1], door.corners[2]), 2.05));
    assert.ok(close(composed.toSourceFloor(composed.flooring[index]), source.flooring[index]));
  }
  const rotated = structuredClone(source);
  rotated.doors[0].bearing = [1, 0, 0];
  assert.throws(() => composeFifteenthTheatre(rotated), /Bearing was substituted/);
  const equal = structuredClone(source);
  equal.doors[0].angle = 45;
  assert.throws(() => composeFifteenthTheatre(equal), /substituted Door/);
});
