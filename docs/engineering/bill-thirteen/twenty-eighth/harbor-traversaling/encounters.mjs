// Run from the exact ffc7b8de checkout. Exercises inherited Storybooking only.
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { resolve } from "node:path";
import { pathToFileURL } from "node:url";

const steering = "docs/architecture/inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering";
const inherited = name => import(pathToFileURL(resolve(steering, name + ".mjs")));
const [model, inhabit, computation, restep, harbor] = await Promise.all(
  ["model", "inhabit", "computation", "restep", "harbor"].map(inherited)
);

const sourceFiles = await Promise.all(Object.entries(model.sources).map(async ([key, path]) =>
  [key, JSON.parse(await readFile(resolve(path), "utf8"))]));
const geometry = model.prepare(Object.fromEntries(sourceFiles), { minLevel: -2 });

function localFoot(state, drafts) {
  const start = computation.beginStringing(state, geometry, "fresh");
  const drafted = drafts.reduce((held, text) => computation.enterStringing(held, text), start);
  return restep.acquireFooting(restep.stageFooting(drafted, geometry));
}

let state = inhabit.furnishRoom(inhabit.enter(harbor.installHarbor(restep.composedAtRest(
  computation.installComputing(inhabit.inhabit(model.start())), geometry))), geometry);
state = localFoot(state, ["RO", "ROOM"]);
state = restep.createInnerPocket(state, geometry, "adjacent");
state = computation.confirmStringing(computation.beginStringing(state, geometry, "well"), geometry, "computational");
while (state.computing.operation) state = computation.advanceComputing(state, geometry);
state = computation.navigate(state, geometry, "rooming:pretend/01/pocketing/01/term/1");
state = localFoot(state, ["SE", "SECOND"]);
state = harbor.appointReference(state, geometry, "transverse", 0);
state = harbor.appointReference(state, geometry, "longitudinal", 2);
state = harbor.appointAbout(state, geometry, 30);
state = harbor.castCondition(state, geometry, {orientation: "sideways", branch: "through", bugs: ["presence", "ground"]});
state = harbor.appointBell(state, geometry);

function trial(route, revision) {
  state = harbor.beginEncounter(state, geometry, route, revision);
  assert.equal(state.computing.operation?.kind, "harbor", state.harbor.notice);
  while (state.computing.operation) state = harbor.advanceEncounter(state, geometry);
  const record = state.harbor.records.at(-1);
  assert.equal(record.actualAcquisitionDelta, 0);
  assert.equal(record.receipt, null);
  assert.equal(record.payout, null);
  return record;
}

const registry = JSON.parse(await readFile("priv/floatationing/lanterning.json", "utf8"));
const {lanterningAppointment} = await import(pathToFileURL(resolve("assets/js/workshop/floatationing/lanterning.js")));
const unevaluated = state.harbor.records.length;
const miss = trial("miss", "selected");
const native = trial("native", "selected");
const initial = trial("crossing", "first");
const evaluated = trial("crossing", "selected");
assert.equal(miss.measure.status, "non-encounter");
assert.equal(miss.ground, null);
assert.equal(native.measure.status, "native refusal");
assert.equal(initial.bell.sounded, false);
assert.equal(evaluated.bell.sounded, true);
assert.equal(evaluated.result.value, true);
assert.equal(evaluated.sectional.fitted, null);
assert.equal(evaluated.sectional.monitor.comparisonExtent, evaluated.sectional.table.comparisonExtent);
assert.ok(Math.abs(evaluated.measure.fraction - .5) < 1e-9);

// The inherited selector changes only its voluntary field. Each comparison
// executes the real Storybooking encounter with the same finite test stock.
const voluntary = [1, 2, 3].map(count => {
  const elected = lanterningAppointment(registry, count);
  state = {...state, embodied: {...state.embodied, seventhLanterning: elected.count}};
  const hit = trial("crossing", "first");
  assert.ok(hit.bugs.some(bug => bug.rule === "presence" && bug.awake));
  assert.equal(hit.result.value, false);
  return {count, inscription: elected.inscription, term: hit.id, turn: hit.turn,
    status: hit.measure.status, bugs: hit.bugs, condition: hit.result, receipt: hit.receipt};
});
assert.equal(new Set(voluntary.map(row => row.term)).size, 3);
assert.equal(unevaluated, 0);

state = harbor.appointOutward(state, geometry, 30);
const readback = harbor.harborReadback(state, geometry);
const outward = readback.outward.at(-1);
assert.equal(outward.publication, null);
assert.equal(outward.engagement, null);
assert.equal(outward.receipt, null);

const concise = record => ({
  id: record.id, turn: record.turn, material_revision: record.condition.materialRevision,
  measure: record.measure, visited: record.visited.map(station => station.index),
  ground: record.ground, result: record.result, bugs: record.bugs, bell: record.bell,
  material_receipt: record.receipt, payout: record.payout
});
const window = evaluated.condition.window;
const displacement = window.material.tail.map((value, index) => value - window.material.head[index]);
const scalar = (left, right) => left.reduce((sum, value, index) => sum + value * right[index], 0);
const rawDot = {
  net: scalar(displacement, window.plane.normal),
  monitor: scalar(displacement, evaluated.sectional.monitor.outward),
  table: scalar(displacement, evaluated.sectional.table.outward)
};
assert.ok(Math.abs(Math.abs(rawDot.net) - evaluated.sectional.monitor.comparisonExtent) < 1e-9);
assert.notEqual(rawDot.monitor, rawDot.table);
console.log(JSON.stringify({
  baseline: "ffc7b8de71f55165f14a887bb7c3415dbc220e52",
  offices: readback.architecture.offices,
  purchase: readback.architecture.purchase,
  reference: readback.reference, previous_reference: readback.references[0],
  material: { head: window.material.head, tail: window.material.tail, term: window.term },
  net_plane: window.plane,
  trial_course: evaluated.traversaled,
  sectional: evaluated.sectional,
  native_vector_normal_dots: rawDot,
  records: [miss, native, initial, evaluated].map(concise),
  voluntary, unevaluated, outward
}, null, 2));
