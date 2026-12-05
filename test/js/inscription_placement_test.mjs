import assert from "node:assert/strict";
import { createHash } from "node:crypto";
import { readFileSync } from "node:fs";
import test from "node:test";
import { inscriptionPlacement, registeredInscriptionThings, resolveInscriptionPlacement, verifyInscriptionPlacement } from
  "../../docs/architecture/inspectioning/one-working-machine/inscription-placement.mjs";
import { resourceNavigationThing } from "../../docs/architecture/inspectioning/one-working-machine/thing-navigation.mjs";

const snapshot = JSON.parse(readFileSync(new URL(
  "../../docs/architecture/inspectioning/one-working-machine/composition.json", import.meta.url)));
const nativeThing = id => snapshot.things.find(thing => thing.id === id);
const close = (a, b) => assert.ok(Math.abs(a - b) < 1e-9, `${a} ≠ ${b}`);
const authoredSeat = {
  term: "TERM-1", turn: "TURN-1", source: "exact-authored-source", revision: 2, material: "same-material",
  placementing: {
    thing: "seat", nativeOrigin: [3, 1, -3], source: "composition.json#/things/id=seat",
    surface: nativeThing("seat").paths,
    footingOpportunity: {extent: .5, source: "operating-witness.json#/assembly/footings/0", station: 12, qualification: "prospective-only"},
  },
};

test("the inaugural Seat is authored on its own finite back with the native Seat and HALF opportunity preserved", () => {
  const seat = nativeThing("seat");
  const pending = inscriptionPlacement(seat, {snapshot, appointment: {...authoredSeat, phase: "staging"}});
  const standing = inscriptionPlacement(seat, {snapshot, appointment: {...authoredSeat, phase: "qualified"}});
  assert.ok(pending.ok && standing.ok);
  assert.deepEqual(standing.origin, pending.origin);
  assert.deepEqual(standing.origin.nativeOrigin, [3, 1, -3]);
  assert.deepEqual(standing.origin.pittoning, seat.anchor);
  assert.deepEqual(standing.placementing, authoredSeat.placementing);
  assert.equal(standing.material.term, pending.material.term);
  assert.equal(standing.material.source, pending.material.source);
  assert.equal(standing.material.phase, "qualified");
  assert.equal(standing.headline, seat.name);
  assert.equal(standing.detail, seat.office);
  assert.deepEqual(standing.relations, seat.related);
  assert.ok(standing.origin.surface.every(value => value[2] === -3.34));
  assert.ok(standing.origin.path.every(value => value[2] === -3.34));
  assert.ok(standing.origin.detailPath.every(value => value[2] === -3.34));
  assert.notDeepEqual(standing.origin.path, standing.origin.detailPath);
  assert.notDeepEqual(standing.origin.anchor, nativeThing("chair").anchor);
  assert.deepEqual(standing.staging.two, [3, 2.4, -1]);
  assert.deepEqual(standing.staging.three, [6, 3, -2]);
  assert.deepEqual(standing.staging.footingOpportunity, authoredSeat.placementing.footingOpportunity);
});

test("the native Floor, Table, bar, SEAM and NINTH have independent situated material", () => {
  const floor = inscriptionPlacement(nativeThing("gallery-floor"), {snapshot});
  assert.deepEqual(floor.origin.surface, nativeThing("gallery-floor").paths[0]);
  assert.ok(floor.origin.path.every(value => value[1] === -.32));
  const table = inscriptionPlacement(nativeThing("table"), {snapshot});
  assert.deepEqual(table.origin.pittoning, [6, 3.02, -2]);
  assert.deepEqual(table.origin.anchor, [6.75, 3.02, -2]);
  assert.ok(table.origin.path.every(value => value[1] === 3.02 && Math.hypot(value[0] - 6, value[2] + 2) > .32));
  const {bar, seam, ninth} = registeredInscriptionThings(snapshot);
  const barPlacement = inscriptionPlacement(bar, {snapshot});
  const seamPlacement = inscriptionPlacement(seam, {snapshot});
  const ninthPlacement = inscriptionPlacement(ninth, {snapshot});
  assert.deepEqual(barPlacement.origin.path, [[1.8, 2.4, -1], [4.2, 2.4, -1]]);
  assert.deepEqual(seamPlacement.origin.path, [[1, 2.4, -1], [5, 2.4, -1]]);
  assert.deepEqual(barPlacement.origin.anchor, seamPlacement.origin.anchor);
  assert.notEqual(barPlacement.source, seamPlacement.source);
  assert.ok(ninthPlacement.origin.surface.every(value => value[2] === -1));
  assert.ok(ninthPlacement.relations.includes("groundward-file"));
});

test("every available registered Thing keeps its signed source with a surface, line or Pointing locality", () => {
  for (const thing of snapshot.things) {
    const placed = inscriptionPlacement(thing, {snapshot});
    assert.ok(placed.ok, thing.id);
    assert.equal(placed.id, thing.id);
    assert.equal(placed.source, thing.source);
    assert.deepEqual(placed.origin.pittoning, thing.anchor);
    assert.ok(placed.origin.path.length && placed.origin.detailPath.length);
  }
});

test("the actual appointed Garden Notes preserves its material source at the independently registered Groundward point", () => {
  const source = "priv/grounding/garden-notes.txt";
  const notes = readFileSync(new URL("../../" + source, import.meta.url));
  const resource = {id: "garden-notes", source, label: "Garden Notes",
    revision: "sha256:" + createHash("sha256").update(notes).digest("hex")};
  const registration = nativeThing("groundward-file");
  const elected = resourceNavigationThing(resource, {resource: resource.id, source: resource.source,
    revision: resource.revision, registration, support: nativeThing("gallery-floor")});
  const options = {snapshot, appointedResource: resource};
  const placement = inscriptionPlacement(elected, options);
  assert.ok(placement.ok);
  assert.equal(placement.headline, "Garden Notes");
  assert.equal(placement.source, resource.source);
  assert.equal(placement.origin.kind, "point");
  assert.deepEqual(placement.origin.anchor, registration.anchor);
  assert.deepEqual(placement.origin.path, [registration.anchor]);
  assert.equal(placement.origin.thing, registration.id);
  assert.equal(placement.origin.source, registration.source);
  assert.equal(placement.origin.revision, snapshot.revision);
  assert.deepEqual(placement.origin.material, {id: resource.id, source: resource.source, revision: resource.revision});
  const aliased = inscriptionPlacement({...elected, id: registration.id, registeredId: resource.id, resource}, options);
  assert.deepEqual(aliased.origin, placement.origin);
  assert.equal(inscriptionPlacement(elected, {snapshot}).ok, false);
  assert.equal(inscriptionPlacement({...elected, locator: undefined}, options).ok, false);
  assert.equal(inscriptionPlacement({...elected, source: "priv/grounding/work-instructions.txt"}, options).ok, false);
  assert.equal(inscriptionPlacement({...elected, revision: "sha256:wrong"}, options).ok, false);
  assert.equal(inscriptionPlacement({...elected, anchor: nativeThing("ordinary-folder").anchor}, options).ok, false);
  assert.equal(inscriptionPlacement(elected, {...options, appointedResource: {...resource, id: "work-instructions"}}).ok, false);
});

test("different signed receiving apertures, bearings, Netting and SIX→SEVEN preserve the exact origin", () => {
  const seat = inscriptionPlacement(nativeThing("seat"), {snapshot, appointment: authoredSeat});
  const A = {aperture: {center: [3, 1.425, -3], basis: [[1, 0, 0], [0, 1, 0], [0, 0, 1]], width: 1.4, height: 1.2},
    bearing: [0, 0, 1], resolution: {width: 780, height: 780}, netting: {thing: seat.id, source: seat.source, id: "A"}};
  const B = {aperture: {center: [3.05, 1.425, -3.9], basis: [[-1, 0, 0], [0, 1, 0], [0, 0, -1]], width: 1.2, height: 1.4},
    bearing: [.3, .1, -1], resolution: {width: 420, height: 620}, netting: {thing: seat.id, source: seat.source, id: "B"}};
  const fromA = resolveInscriptionPlacement(seat, A);
  const fromB = resolveInscriptionPlacement(seat, B);
  const particularlyB = resolveInscriptionPlacement(seat, {...B, deformation: 1});
  assert.ok(fromA.ok && fromA.readable && fromB.ok && fromB.readable && particularlyB.ok);
  assert.deepEqual(fromA.origin, fromB.origin);
  assert.deepEqual(fromA.origin, particularlyB.origin);
  assert.notDeepEqual(fromA.anchor, fromB.anchor);
  assert.notDeepEqual(fromA.baseline, fromB.baseline);
  assert.deepEqual(fromB.baseline[0], particularlyB.baseline[0]);
  assert.deepEqual(fromB.baseline.at(-1), particularlyB.baseline.at(-1));
  assert.deepEqual(particularlyB.interpolation.offsets, [0, .0375, .05, .0375, 0]);
  close(particularlyB.baseline[2][1], (fromB.baseline[0][1] + fromB.baseline[1][1]) / 2 - .05 * 620 / 1.4);
  assert.ok(verifyInscriptionPlacement(seat, fromA, A));
  assert.ok(verifyInscriptionPlacement(seat, particularlyB, {...B, deformation: 1}));
  assert.ok(particularlyB.lettering.headline > particularlyB.lettering.detail * 1.7);
});

test("substitution refuses before projection and after a receiving view is drawn", () => {
  const changed = structuredClone(authoredSeat);
  changed.placementing.surface = nativeThing("chair").paths;
  assert.equal(inscriptionPlacement(nativeThing("seat"), {snapshot, appointment: changed}).ok, false);
  const foreign = {...nativeThing("seat"), paths: nativeThing("chair").paths};
  assert.equal(inscriptionPlacement(foreign, {snapshot}).ok, false);
  const inherited = registeredInscriptionThings(snapshot);
  const missing = {...snapshot, things: snapshot.things.filter(thing => thing.id !== "seam")};
  assert.equal(registeredInscriptionThings(missing), null);
  assert.equal(inscriptionPlacement(inherited.bar, {snapshot: missing}).ok, false);
  assert.equal(inscriptionPlacement({...inherited.bar, paths: inherited.seam.paths}, {snapshot}).ok, false);
  const model = inscriptionPlacement(nativeThing("seat"), {snapshot, appointment: authoredSeat});
  const settings = {project: ([x, y]) => [100 * x, 120 * y]};
  const after = resolveInscriptionPlacement(model, settings);
  assert.ok(verifyInscriptionPlacement(model, after, settings));
  const detached = {...after, anchor: [760, 30]};
  assert.equal(verifyInscriptionPlacement(model, detached, settings), false);
  const replaced = {...after, origin: {...after.origin, anchor: nativeThing("chair").anchor}};
  assert.equal(verifyInscriptionPlacement(model, replaced), false);
  assert.equal(resolveInscriptionPlacement(model, {...settings, netting: {thing: "chair", source: model.source}}).ok, false);
  assert.equal(resolveInscriptionPlacement(model, {project: () => null}).ok, false);
});
