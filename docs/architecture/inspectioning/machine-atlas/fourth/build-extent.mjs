import assert from "node:assert/strict";
import {execFileSync} from "node:child_process";
import {readFileSync, writeFileSync} from "node:fs";
import "./geometry.js";

const load = path => JSON.parse(readFileSync(new URL(path, import.meta.url)));
const composition = load("../../one-working-machine/composition.json");
const operating = load("../../one-working-machine/operating-witness.json");
const rail = load("../third/rail-source.json");
const native = JSON.parse(execFileSync("mix", ["run", "--no-start", "-e", `
alias PublicSituationMachineTurnZero.Architecture.{
  AtRestHarbor, HelicalNext, InauguralComingAboard, ReciprocalBearings, RoundaboutPlan
}
alias PublicSituationMachineTurnZero.Workshop.RailRecovery

stock = Enum.find(RailRecovery.apparatus(), &(&1.id == "RE-STEP-Wall-FOUR"))
plan = RoundaboutPlan.read()
pockets = Map.new(plan.doors, &{&1["id"], InauguralComingAboard.pockets(&1["id"])})
helix = HelicalNext.reference()
course = helix.roundabout
terminal = List.last(course.spatial).a
IO.puts(Jason.encode!(%{plan: plan, wall: AtRestHarbor.wall_source(), wallStock: stock,
  pretend: ReciprocalBearings.out(), pockets: pockets, course: course.spatial,
  helicalStations: helix.stations, railJunction: [terminal, course.rail.destination["point"]]}))
`], {encoding:"utf8"}).trim().split("\n").at(-1));
const {plan, wall, wallStock, pockets} = native;
const sub = (a, b) => a.map((value, i) => value - b[i]);
const distance = (a, b) => Math.hypot(...sub(a, b));
const midpoint = (a, b) => a.map((value, i) => (value + b[i]) / 2);
const pointsOf = (thing, paths) => thing.paths.map((points, i) => ({
  id: String(i + 1), points, source: paths + "/" + i
}));
const rows = {};
const occurrenceHold = "Recover the current owner, role, signed occurrence, File, TURN/TERM and applicable grant and finite support.";
function add(id, label, source, standing, paths, {related = [], stop = occurrenceHold, detail = null} = {}) {
  assert.ok(!rows[id], id);
  rows[id] = {
    id, label, source, standing, related, stop, detail,
    branches: paths.map(({id, source, points, developed = null}) => {
      assert.ok(points.length && points.every(point => point.length === 3 && point.every(Number.isFinite)), source);
      const from = points[0], toward = points.at(-1);
      const delta = sub(toward, from);
      const sampled = points.slice(1).reduce((total, point, i) => total + distance(point, points[i]), 0);
      return {
        id, source, points, direction: {from, toward, delta, reverse: delta.map(n => -n)},
        measures: {sampled, developed, chord: distance(from, toward), elevation: delta[1],
          elevationDegrees: Math.atan2(delta[1], Math.hypot(delta[0], delta[2])) * 180 / Math.PI},
        maxima: {
          regarding: {lastSample: points.length - 1, limit: "End of this filed path"},
          prepared: null, authorizedFashioning: null, acquired: null, consequential: null
        }
      };
    })
  };
}
for (const [index, item] of composition.things.entries()) {
  add(item.id, item.name, item.source, item.standing,
    pointsOf(item, "composition.json#/things/" + index + "/paths"),
    {related: item.related ?? [], detail: item.office});
}
for (const door of plan.doors) {
  const from = door.first, to = door.threshold;
  const registered = pockets[door.id];
  add(door.id, door.id, door.source, "Registered Door · Regarding only in this survey", [
    {id: "bearing", source: "ResponsiveApproach.source/0#/doors/" + door.id, points: [from, to]},
    {id: "face", source: door.source, points: [...door.points, door.points[0]]}
  ], {related: ["roundabout-gallery", ...registered.map(p => p.key)],
    stop: registered.length ? occurrenceHold : "No appointed Pocketing is returned for this Door."});
  for (const pocket of registered) {
    const footprint = pocket.footprint;
    add(pocket.key, pocket.key, "InauguralComingAboard.pockets/1", "Finite prepared Pocketing",
      Array.isArray(footprint) && footprint.every(p => Array.isArray(p) && p.length === 3) ?
        [{id: "footprint", source: "CardThreshold.source/0#/pockets", points: [...footprint, footprint[0]]}] : [],
      {related: [door.id], detail: pocket});
  }
}
for (const course of plan.courses) {
  add(course.id, course.id, course.source, "RoomToyBox · native reference", [
    {id: "native", source: course.source, points: course.points}
  ], {related: ["roundabout-gallery", "Purchasing crossing"]});
}
add("Purchasing crossing", "Prospective Purchasings and equator", plan.source, "Reversible PRETEND comparison", [
  {id: "crossing", source: "Outer U · native inner two samples", points: plan.purchasing},
  {id: "equator", source: "RoomToyBox THREE → FOUR", points: [plan.three, plan.four]}
], {related: ["Outer U", "roundabout-gallery", "table"], detail: {
  midpoint: midpoint(...plan.purchasing), tableCenter: plan.center, structuralThree: plan.three,
  storedRimAnchor: plan.anchor, rimRadius: plan.radius, planReach: plan.pad,
  overrun: plan.pad - plan.radius
}});
add(wall.id, "RE-STEPPING Wall · stock face", "AtRestHarbor.wall_source/0", "Native candidate stock",
  wall.face.map((point, i) => ({id: "edge-" + (i+1), source: "RailRecovery.apparatus/0", points: [point, wall.face[(i+1)%4]]})),
  {related: ["longhouse-wall", "rail-terminal", "pretend-elevation"],
    stop: "Actual Wall contact and receiving support require the same fitted occurrence.",
    detail: {width: 2 * wallStock.half[0], height: 2 * wallStock.half[1], depth: 2 * wallStock.half[2], stock: wallStock}});
add("rail-terminal", "Rail · archived line and terminal AT", "third/rail-source.json", "Archived signed Rail",
  [{id: "whole", source: "third/rail-source.json#/samples", points: rail.samples.map(row => row.point),
    developed: rail.samples.at(-1).distance - rail.samples[0].distance}],
  {related: ["rail", "fitted-rail-junction", wall.id, ...[0,24,48,72,96,168].map(index => rail.samples[index].id)],
    detail: {revision: rail.revision, terminal: rail.samples.at(-1), retainedStations: [0,24,48,72,96]},
    stop: "Rail termination is filed. The occupied junction and continuing Line require finite receiving support."});
for (const address of [0,24,48,72,96,168]) {
  const sample = rail.samples[address];
  const index = [0,24,48,72,96,168].indexOf(address);
  const stops = [0,24,48,72,96,168];
  const next = [stops[index-1],stops[index+1]].filter(Number.isInteger);
  add(sample.id, "Rail /" + address, "third/rail-source.json#/samples/" + address,
    "Archived Rail stop", next.map(target => ({
      id: "to-" + target, source: "third/rail-source.json#/samples",
      points: (target > address ? rail.samples.slice(address,target+1) :
        rail.samples.slice(target,address+1).reverse()).map(row => row.point),
      developed: Math.abs(rail.samples[target].distance - sample.distance)
    })), {related: ["rail-terminal", ...next.map(target => rail.samples[target].id)], detail:sample});
}
for (const [index, station] of native.helicalStations.entries()) {
  add("helical/" + index, station.id ?? ("Gallery helical stop " + index),
    "HelicalNext.reference/0#/stations/" + index, "Prepared helical Regarding", [],
    {related: ["gallery-spatial", ...[index-1,index+1].filter(i => i >= 0 &&
      i < native.helicalStations.length).map(i => "helical/" + i)], detail: station});
}
add("gallery-spatial", "Placed Gallery · developed Course", "HelicalNext.reference/0#/roundabout/spatial",
  "Filed spatial reference", [{id: "placed", source: "operating-witness.json#/assembly/coil",
    points: native.course.map(row => row.a), developed: native.course.at(-1).developed - native.course[0].developed}],
  {related: ["roundabout-gallery", "rail-terminal", "fitted-rail-junction", ...native.helicalStations.map((_, index) => "helical/" + index)]});
add("fitted-rail-junction", "Actual Elevationing · Gallery terminal to Rail", "ReciprocalBearings.attach/5",
  "Filed actual-line comparison · occupied transfer held",
  [{id: "terminal-chord", source: "HelicalNext.reference/0#/roundabout", points: native.railJunction}],
  {related: ["gallery-spatial", "rail-terminal", "pretend-elevation"],
    stop: "Read the mounted signed NINTH course and its receiving support in the current appliance. Static Rail samples do not supply the occupied junction."});
add("pretend-elevation", "PRETEND Elevationing · World OUT", "ReciprocalBearings.out/0", "Native World reference",
  [{id: "world-out", source: "ReciprocalBearings.out/0", points: native.pretend}],
  {related: ["fitted-rail-junction", wall.id]});
add("historical-road", "Retained operating-witness Road", "operating-witness.json#/route/nativeRoute",
  "Historical fixture · occupied passage refused",
  [{id: "route", source: "operating-witness.json#/route/nativeRoute", points: operating.route.nativeRoute}],
  {related: ["cob", "gallery-door"], detail: operating.route.native,
    stop: "The retained Mix→Valve interval intersects cb:seat. The historical route has no current support receipt."});

const g = globalThis.AtlasGeometry.native;
const framing = g.framing.A.points;
assert.deepEqual(framing.map(p => p.address), [24,25,26,27,28]);
for (const [index, point] of framing.entries()) {
  add("framing/" + point.address, "Framing /" + point.address, "AtRestReadiness.framing/1",
    "Prepared 24–28", [], {
    related: [framing[index-1], framing[index+1]].filter(Boolean).map(p => "framing/" + p.address),
    detail: point, stop: point.address === 28 ? "Actual ordered 27→28 and RE-CLASPING require acquired sections." : occurrenceHold
  });
}
for (const [ordinal, name, office, references] of [
  [0,"ZERO","Groundward HERE and U13 zero",["groundward-zero","here-square","U13"]],
  [1,"ONE","Seated ONE and Seat/Stanchion",["seated-one","seat","axle"]],
  [2,"TWO","Regarding eye and distinct ROOMING admission",["eye","ROOMING/01"]],
  [3,"THREE","Structural Table and Gallery plan",["table","roundabout-gallery"]],
  [4,"FOUR","Local signed reference and Table corners",["table-corner-1","table-corner-2","table-corner-3","table-corner-4",wall.id]],
  [5,"FIVE","Ordinary changed receiving FIVE held",["seam","cob"]],
  [6,"SIX","Native SIX and reference gauge",["six","table-six-wedging"]],
  [7,"SEVENTH","Signed Needle comparison",["seven","needle", "PINNING/XT"]],
  [8,"EIGHTH","Inherited World and SEAM",["world","seam"]],
  [9,"NINTH","Regarding, Rail and registered ROOMING Doors",["rail-terminal", ...plan.doors.map(d => d.id)]]
]) {
  add(name, name, "CardMotor / Fourth Atlas native profiles", "Registered office index", [],
    {related: references, detail: {ordinal, office, profile: g.manifold.A[ordinal].source ?? null}});
}
for (const [id, label, refs, stop] of [
  ["U13","ZERO U13 and terminal AT",["ZERO","rail-terminal"],"Shared Reference, mounted pivot and elected terminal still require occurrence binding."],
  ["PINNING/XT","XT PINNING",["SEVENTH","needle","PINNING/YT"],"Actual XT mounting and supported seat require the same occurrence."],
  ["PINNING/YT","YT PINNING",["PINNING/XT","table-receiver"],"The receiving YT needs the signed Bar-to-Cage registration, finite seat and support."],
  ["CENTER","Signed CENTER",["seam","table","FOUR","FIVE"],"The current grant, local FOUR and ordinary receiver must be joined to the same authorized source."]
]) {
  add(id, label, "CR-241 joined register · Fourth Atlas A–G", "Held comparison", [], {related:refs, stop});
}

const branches = Object.values(rows).flatMap(row => row.branches);
assert.equal(composition.things.length, new Set(composition.things.map(row => row.id)).size);
assert.equal(plan.doors.length, 8);
assert.ok(Math.abs(plan.radius - 1.5) < 1e-12);
assert.ok(distance(plan.rim[0], plan.rim.at(-1)) < 1e-12);
assert.ok(Math.abs(plan.pad - 1.628630587) < 1e-8);
assert.ok(branches.every(branch => branch.maxima.authorizedFashioning === null));
for (const row of Object.values(rows)) row.related = row.related.filter(id => rows[id]);
const result = {
  coverage: {
    compositionObjects: composition.things.length, registeredDoors: plan.doors.length,
    registeredPocketings: Object.values(pockets).flat().length,
    localityRecords: Object.keys(rows).length, filedPathComponents: branches.length,
    rowsWithMeasurements: Object.values(rows).filter(row => row.branches.length).length,
    occurrenceQualifiedMaxima: 0, missingNativeInventoryCount: null
  },
  sources: {compositionRevision: composition.revision, railRevision: rail.revision, chart: plan.chart.source},
  chart: plan.chart, units: "EX-TENT", rows
};
writeFileSync(new URL("extent.json", import.meta.url), JSON.stringify(result) + "\n");
console.log(JSON.stringify(result.coverage));
