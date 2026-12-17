import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";

const source = readFileSync("assets/js/elementary_opening.js");
const native = await import("data:text/javascript;base64," + source.toString("base64"));
const { treadmillStep } = native;
const dt = 1 / 120;
const course = { length: 2, stations: [1] };
const state = (distance, velocity, reverse = false, attached = false) => ({
  distance, velocity, reverse, attached
});

const backward = treadmillStep(state(1.000015, -.01, true), course, "brake", dt);
const forward = treadmillStep(state(.999985, .01), course, "brake", dt);
assert.equal(backward.velocity, 0);
if (process.argv.includes("--corrected-stopping")) {
  assert.deepEqual(backward, state(1, 0, true));
} else {
  assert.ok(Math.abs(backward.distance - .9999872222222224) < 1e-12);
}
assert.deepEqual(forward, state(1, 0));

const large = treadmillStep(state(.9, 2), { ...course, stations: [1, 1.04] }, "working", 1);
assert.deepEqual(large, state(1, 0));
const endpoint = treadmillStep(state(1.999, 2), course, "working", dt);
assert.deepEqual(endpoint, state(2, 0));
assert.deepEqual(treadmillStep(endpoint, course, "rest", dt), endpoint);
assert.deepEqual(treadmillStep(endpoint, course, "working", dt), endpoint);
assert.ok(treadmillStep(state(1.02, -.4, true), course, "rest", dt).distance < 1.02);
assert.ok(treadmillStep(state(1.02, -.4, true, true), course, "rest", dt).distance < 1.02);

const commands = [
  ...Array(90).fill(["strong", false]),
  ...Array(30).fill(["working", false]),
  ...Array(30).fill(["rest", false]),
  ...Array(25).fill(["brake", false]),
  ...Array(55).fill(["working", true]),
  ...Array(40).fill(["rest", true])
];
function replay() {
  const trace = [state(.1, 0)];
  for (const [command, reverse] of commands) {
    trace.push(treadmillStep({ ...trace.at(-1), reverse }, course, command, dt));
  }
  return trace;
}

function bumpPresentation(trace, { amplitude, spacing }, enabled = true) {
  if (!enabled) return [];
  return trace.slice(1).flatMap(({ distance, velocity }, index) => {
    const previous = trace[index].distance;
    const before = Math.floor(previous / spacing);
    const after = Math.floor(distance / spacing);
    if (before === after) return [];
    return [{ tick: index + 1, amplitude, spacing, velocity,
      signedDisplacement: distance - previous, signedBumps: after - before }];
  });
}

const trace = replay();
assert.deepEqual(trace, replay());
const broad = bumpPresentation(trace, { amplitude: .03, spacing: .14 });
const fine = bumpPresentation(trace, { amplitude: .01, spacing: .035 });
assert.ok(fine.length > broad.length && broad.length > 0);
assert.ok(fine.some(read => read.signedDisplacement < 0));
assert.ok(fine.some(read => read.signedDisplacement > 0));
assert.deepEqual(bumpPresentation(trace, { amplitude: .01, spacing: .035 }, false), []);
assert.deepEqual(trace, replay());

console.log(JSON.stringify({
  backward, forward, large, endpoint, repeatedCommands: commands.length,
  broad: { amplitude: .03, spacing: .14, signals: broad.length },
  fine: { amplitude: .01, spacing: .035, signals: fine.length },
  firstBroadSignal: broad[0], firstFineSignal: fine[0],
  firstReverseSignal: fine.find(read => read.signedDisplacement < 0)
}, null, 2));

if (process.argv.includes("--corrected-stopping")) {
  const fixture = JSON.parse(readFileSync("docs/visual-witnesses/cob-alongside/course-contract.json"));
  const traversal = { appointed: true, course: fixture.course };
  const section = native.bankWorkshopSection(fixture.course, fixture.stick);
  const savedDistance = section.address - .003;
  let restoredFocus = 0;
  let retainedReplay = null;
  globalThis.document = { activeElement: { focus: () => { restoredFocus++; } } };
  globalThis.cancelAnimationFrame = () => {};
  globalThis.sessionStorage = { setItem: (_key, value) => { retainedReplay = JSON.parse(value); } };

  const hook = {
    ...native.ElementaryOpening,
    model: { traversal, stick: fixture.stick }, gaugeWorkshopSource: "entry revision",
    motion: { play: 0 }, drive: state(savedDistance, 0), regard: { bearing: 45 },
    bearings: { flat: 45 }, navDistance: savedDistance, purchase: "rest",
    settings: native.treadmillSettings, gaugeWorkshopGear: "A",
    gaugeWorkshopProfiles: { A: { amplitude: .02, spacing: .25 } },
    draw() {}, endPurchase() { this.purchase = "rest"; }
  };
  const before = { ...state(savedDistance, .9), lateral: 0 };
  const after = treadmillStep(before, fixture.course, "rest", dt);
  hook.enterGaugeWorkshop();
  hook.gaugeWorkshopTick(traversal, before, after, "rest");
  assert.equal(hook.gaugeWorkshop.station, "SIX");
  assert.equal(retainedReplay.fromStation, "EIGHT");
  hook.gaugeWorkshopTick(traversal, before, after, "rest");
  assert.match(hook.gaugeWorkshopNotice, /Out-of-order/);
  hook.navDistance = after.distance;
  hook.returnGaugeWorkshop();
  assert.equal(hook.navDistance, savedDistance);
  assert.deepEqual(hook.drive, state(savedDistance, 0));
  assert.equal(restoredFocus, 1);

  hook.enterGaugeWorkshop();
  hook.invalidateGaugeWorkshop("scrub");
  hook.gaugeWorkshopTick(traversal, before, after, "rest");
  assert.equal(hook.gaugeWorkshop.station, "EIGHT");
  hook.returnGaugeWorkshop();

  hook.enterGaugeWorkshop();
  hook.gaugeWorkshopSource = "other revision";
  hook.gaugeWorkshopTick(traversal, before, after, "rest");
  assert.equal(hook.gaugeWorkshop.station, "EIGHT");
  assert.match(hook.gaugeWorkshopNotice, /Course changed/);
  hook.navDistance = after.distance;
  hook.returnGaugeWorkshop();
  assert.equal(hook.navDistance, after.distance);
  assert.match(hook.gaugeWorkshopNotice, /cannot Return/);
  console.log("BANK hook: release, duplicate, scrub, stale context and scoped state/focus Return checked");
}

const inherited = "65239c66a3865268d0bc038d48e0e46a27036996";
const panelPath = "lib/public_situation_machine_turn_zero_web/components/coming_aboard_panel.ex";
const panel = execFileSync("git", ["show", `${inherited}:${panelPath}`], { encoding: "utf8" });
const [_, circuit] = panel.match(/d="(M30 270 L30 30 L270 30 L270 270 Z)"/);
const chart = path => Array.from(path.matchAll(/[ML](\d+) (\d+)/g),
  ([, x, y]) => [(Number(x) - 30) / 60, (270 - Number(y)) / 60]);
const perimeter = chart(circuit);
assert.deepEqual(perimeter, [[0, 0], [0, 4], [4, 4], [4, 0]]);
const diagonal = name => chart(panel.match(new RegExp(`id=\{"ca-diagonal-${name}-#\\{i\\}"\\}\\s+d="([^"]+)"`))[1]);
const expectedDiagonals = { a: [perimeter[0], perimeter[2]], b: [perimeter[1], perimeter[3]] };
const diagonals = { a: diagonal("a"), b: diagonal("b") };
assert.deepEqual(diagonals, expectedDiagonals);
const center = [2, 2];
const subtract = (a, b) => a.map((coordinate, i) => coordinate - b[i]);
const add = (a, b) => a.map((coordinate, i) => coordinate + b[i]);
const close = (a, b) => Math.hypot(...subtract(a, b)) < 1e-12;
const directions = perimeter.map(entrance => subtract(center, entrance));
assert.deepEqual(directions, [[2, 2], [2, -2], [-2, -2], [-2, 2]]);
for (let i = 0; i < perimeter.length; i++) {
  assert.deepEqual(add(perimeter[i], directions[i]), center);
  assert.deepEqual(subtract(center, directions[i]), perimeter[i]);
  assert.ok(perimeter.every((other, j) => j === i || !close(add(other, directions[i]), center)));
}
assert.notDeepEqual([...diagonals.a].reverse(), diagonals.b);
for (const pair of Object.values(diagonals)) {
  assert.equal(Math.hypot(...subtract(...pair)), 4 * Math.SQRT2);
}
const normalizeSix = point => add(center, point.map(coordinate => (coordinate - 3) * 2 / 3));
const invertSix = point => point.map(coordinate => 3 + (coordinate - 2) * 3 / 2);
const sixB = [[0, 6], [6, 0]];
assert.equal(Math.hypot(...subtract(...sixB)), 6 * Math.SQRT2);
assert.deepEqual(sixB.map(normalizeSix), diagonals.b);
assert.deepEqual(diagonals.b.map(invertSix), sixB);
console.log(JSON.stringify({ inherited, perimeter, diagonals, center, directions, inheritedSixB: sixB }));
