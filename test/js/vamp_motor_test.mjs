import assert from "node:assert/strict";
import test from "node:test";
import {holdVamp, measureVampGrip, readyVamp, setVampRate, setVampTarget, tickVamp}
  from "../../docs/architecture/inspectioning/one-working-machine/vamp-motor.mjs";

function trace(motor) {
  const readings = [];
  for (let step = 0; step < 1000 && motor.mode !== "parked"; step++) {
    motor = tickVamp(motor, 1 / 60);
    readings.push(motor);
  }
  assert.equal(motor.mode, "parked");
  return readings;
}

test("COB is quiet at rest and ranges the same bounded course in either direction", () => {
  const ready = readyVamp();
  assert.deepEqual(ready, {progress: 0, velocity: 0, target: 0, rate: 1, mode: "ready"});
  const outgoing = trace(setVampTarget(ready, 1));
  assert.deepEqual(trace(setVampTarget(ready, 1)), outgoing);
  assert.ok(outgoing[25].velocity > outgoing[4].velocity, "begins by accelerating");
  assert.ok(outgoing.at(-5).velocity < outgoing[25].velocity, "brakes before parking");
  assert.equal(outgoing.at(-1).progress, 1);
  const returning = trace(setVampTarget(outgoing.at(-1), 0, "returning"));
  assert.equal(returning.at(-1).progress, 0);
  for (const reading of [...outgoing, ...returning]) assert.ok(reading.progress >= 0 && reading.progress <= 1);
  assert.ok(returning.slice(0, -1).every(reading => reading.velocity < 0));
});

test("held position and bounded reversals preserve the exact parked address", () => {
  const early = trace(setVampTarget(readyVamp(), 1))[81];
  const held = holdVamp(early);
  assert.equal(held.progress, early.progress);
  assert.equal(held.velocity, 0);
  const parked = trace(setVampTarget(setVampRate(held, 2.5), .615, "branching")).at(-1);
  assert.equal(parked.progress, .615);
  const startingOver = setVampTarget({progress: .001, velocity: -.16, target: 0, rate: 1, mode: "playing"}, 1);
  assert.equal(trace(startingOver).at(-1).progress, 1, "an opposite impulse at the end can reverse without a stall");
  assert.equal(trace(setVampTarget(parked, 2)).at(-1).progress, 1);
  assert.equal(trace(setVampTarget(parked, -.2)).at(-1).progress, 0);
});

test("a Thumb gesture supplies measured displacement, direction and velocity", () => {
  const previous = {x: 100, time: 1000};
  assert.deepEqual(measureVampGrip(previous, {x: 120, time: 1100}, 200),
    {displacement: .1, elapsed: .1, velocity: 1});
  assert.deepEqual(measureVampGrip(previous, {x: 80, time: 1200}, 200),
    {displacement: -.1, elapsed: .2, velocity: -.5});
});
