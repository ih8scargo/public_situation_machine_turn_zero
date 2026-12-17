import assert from "node:assert/strict"

// Synthetic comparison only. The batch limit stresses this witness's
// resource bound. It specifies no limit, ranking or policy for the Machine.
function compare(events, pathways, batchLimit) {
  const paths = new Map(pathways.map(path => [path, {
    confirmations: 0,
    actors: new Set(),
    lastConfirmation: null,
  }]));
  const seen = new Set();
  const refusals = [];
  for (const event of events.slice(0, batchLimit)) {
    const path = paths.get(event.path);
    if (!path || !event.elected || !event.confirmed || event.paid || event.automated) {
      refusals.push(event.occasion);
      continue;
    }
    // A label or a retransmission nonce carries no canonical event identity.
    const identity = JSON.stringify([event.holding, event.material, event.turn, event.occasion]);
    if (seen.has(identity)) {
      refusals.push(event.occasion);
      continue;
    }
    seen.add(identity);
    path.confirmations += 1;
    path.actors.add(event.actor);
    path.lastConfirmation = event.time;
  }
  return {
    pathways: Object.fromEntries([...paths].map(([id, path]) => [id, {
      confirmations: path.confirmations,
      distinctActors: path.actors.size,
      lastConfirmation: path.lastConfirmation,
    }])),
    refused: refusals,
    unexamined: Math.max(0, events.length - batchLimit),
  };
}

const base = {
  path: "found",
  term: "same synthetic TERM",
  actor: "a",
  holding: "h1",
  material: "m1",
  turn: 1,
  occasion: 1,
  time: 10,
  elected: true,
  confirmed: true,
};
const events = [
  base,
  { ...base, time: 11, nonce: "retransmission" },
  { ...base, turn: 2, occasion: 2, time: 20 },
  { ...base, actor: "b", holding: "h2", material: "m2", time: 30 },
  { ...base, occasion: 3, time: 40, paid: true },
  { ...base, occasion: 4, time: 45, automated: true },
  { ...base, occasion: 5, time: 50, elected: false },
  { ...base, occasion: 6, time: 55, confirmed: false },
  { ...base, occasion: 7, time: 60, path: "unexpected" },
  { ...base, occasion: 8, time: 65, path: "absent" },
];
const paths = ["found", "cold", "unexpected"];
const result = compare(events, paths, 10);
assert.deepEqual(result.pathways.found, { confirmations: 3, distinctActors: 2, lastConfirmation: 30 });
assert.deepEqual(result.pathways.cold, { confirmations: 0, distinctActors: 0, lastConfirmation: null });
assert.deepEqual(result.pathways.unexpected, { confirmations: 1, distinctActors: 1, lastConfirmation: 60 });
assert.deepEqual(result.refused, [1, 3, 4, 5, 6, 8]);
assert.equal(result.unexamined, 0);

const pressure = compare([...events, ...Array(20).fill(base)], paths, 10);
assert.equal(pressure.unexamined, 20);
assert.deepEqual(pressure.pathways, result.pathways);
const idle = { elapsedSinceLastConfirmation: 80 - result.pathways.found.lastConfirmation };
assert.equal(idle.elapsedSinceLastConfirmation, 50);
console.log(JSON.stringify({ result, pressure: { unexamined: pressure.unexamined }, idle }, null, 2));
