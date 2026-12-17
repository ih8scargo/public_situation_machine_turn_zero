import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

const source = readFileSync("assets/js/elementary_opening.js");
const { treadmillStep } = await import("data:text/javascript;base64," + source.toString("base64"));
const dt = 1 / 120;
const course = { length: 2, stations: [1] };
const state = (distance, velocity, reverse = false, attached = false) => ({
  distance, velocity, reverse, attached
});

const backward = treadmillStep(state(1.000015, -.01, true), course, "brake", dt);
const forward = treadmillStep(state(.999985, .01), course, "brake", dt);
assert.equal(backward.velocity, 0);
assert.ok(Math.abs(backward.distance - .9999872222222224) < 1e-12);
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
