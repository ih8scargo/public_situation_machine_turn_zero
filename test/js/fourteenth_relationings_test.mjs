import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { test } from "node:test";
import { compareRegisteredFrames, fourteenthAccount } from "../../docs/architecture/inspectioning/one-working-machine/fourteenth-relationings.mjs";

const fixture = JSON.parse(readFileSync(new URL(
  "../../docs/architecture/inspectioning/one-working-machine/composition.json",
  import.meta.url,
)));

test("Rail has separate exact originating Things and both directions of the registered Relationings", () => {
  const account = fourteenthAccount(fixture.things);
  const things = new Map(account.things.map(row => [row.thing, row]));
  assert.equal(things.size, 207);
  assert.equal(account.relations.length, 57);
  assert.equal(account.toyBoxOffices, 86);
  for (const edge of account.relations) {
    assert.ok(things.get(edge.from).following.includes(edge));
    assert.ok(things.get(edge.toward).returning.includes(edge));
    assert.ok(edge.authority.length > 0);
  }
  const ground = things.get("landinging");
  const seat = things.get("seat");
  assert.notEqual(ground.address, seat.address);
  const shoe = ground.following.find(row => row.id === "AR-13").shoe;
  assert.deepEqual(shoe.source, [3, 0, -3]);
  assert.deepEqual(shoe.receiver, [3, 1, -3]);
  assert.deepEqual(shoe.difference, [0, 1, 0]);
  const worldZero = [3, 0, -2];
  assert.notDeepEqual(shoe.receiver.map((x, i) => x - worldZero[i]), shoe.difference);
  assert.equal(seat.returning.find(row => row.id === "AR-13").conformity.appointment,
    "established by the Fourteenth");
  assert.equal(account.relations.find(row => row.id === "AR-20").shoe, null);
});

test("native frame readbacks invert an actual Camera–Table comparison and refuse a reflected basis", () => {
  const edge = fourteenthAccount(fixture.things).relations.find(row => row.id === "AR-03");
  const comparison = edge.signedComparison;
  assert.ok(comparison, "the registered Camera and Table supply complete native bases");
  const apply = (record, vector) => record.basis.map(
    (row, i) => row.reduce((value, coefficient, j) => value + coefficient * vector[j], record.offset[i])
  );
  const sample = [0.2, -0.3, 0.4];
  apply(comparison.inverse, apply(comparison.forward, sample)).forEach((value, i) => {
    assert.ok(Math.abs(value - sample[i]) < 1e-8);
  });
  const flipped = { ...edge.receiver, basis: [
    edge.receiver.basis[0].map(value => -value), ...edge.receiver.basis.slice(1),
  ] };
  assert.equal(compareRegisteredFrames(edge.source, flipped), null);
});
