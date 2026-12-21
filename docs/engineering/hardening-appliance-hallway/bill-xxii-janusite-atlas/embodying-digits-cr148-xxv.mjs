/**
 * CR-148 disposable PRETEND input comparison.
 * Run: node embodying-digits-cr148-xxv.mjs
 * An adapter would resolve native contact and plane identities before producing
 * these packets. This model has no DOM listeners, material writer, or motor.
 */
import assert from "node:assert/strict";
import { pathToFileURL } from "node:url";

const handles = ["XT", "YT"];
const controlFields = ["owner", "holding", "term", "road", "receiverRevision", "pocket", "phase"];
const deviceKinds = ["touch", "trackpad", "keyboard", "switch"];

export function begin(scope, chart, planes, enteringPlane) {
  if (!["A", "B"].includes(chart) || scope.phase !== "PRETEND" ||
      controlFields.some((field) => scope[field] == null) ||
      !Array.isArray(scope.address) || scope.address.length !== 2 ||
      !scope.address.every(Number.isFinite) || !Array.isArray(planes) || !planes.includes(enteringPlane)) {
    throw new TypeError("Recover the exact authorized source, chart, and entering plane.");
  }
  return {
    scope: { ...scope, address: [...scope.address] }, chart, planes: [...planes],
    enteringPlane, plane: enteringPlane, contacts: {}, device: null, active: true
  };
}

const close = (state) => ({
  ...state, plane: state.enteringPlane, contacts: {}, device: null, active: false
});
const refuse = (state, reason) => ({ state, reason });

export function read(state) {
  const [l, r] = handles.map((handle) => state.contacts[handle]?.station);
  if (l === undefined || r === undefined) return { plane: state.plane, pair: null };
  return {
    plane: state.plane,
    pair: {
      left: l, right: r, common: (l + r) / 2, differential: (r - l) / 2,
      slides: [0.4 * l, 0.4 * r], folds: [9 * l, 9 * r],
      margins: [1.2 - Math.abs(0.4 * l), 1.2 - Math.abs(0.4 * r)]
    }
  };
}

export function step(state, packet) {
  const { action, chart, scope, focus, device, handle, id, station, plane } = packet;
  if (["blur", "cancel", "lost-capture", "Return"].includes(action)) {
    return { state: close(state), returned: true };
  }
  if (focus !== "regarding") {
    return { state: close(state), handled: false };
  }
  const address = scope?.address;
  if (!Array.isArray(address) || !state.active || chart !== state.chart ||
      controlFields.some((field) => scope?.[field] !== state.scope[field]) ||
      address?.length !== state.scope.address.length ||
      !state.scope.address.every((value, index) => value === address[index])) {
    return refuse(state, "The exact chart and contact occasion are required.");
  }
  if (action === "select-plane") {
    if (!state.planes.includes(plane)) return refuse(state, "The plane lies outside the elected volume.");
    if (Object.keys(state.contacts).length) return refuse(state, "Release the Bar before changing plane.");
    return { state: { ...state, plane } };
  }
  if (!handles.includes(handle) || !deviceKinds.includes(device) || typeof id !== "string" || !id ||
      (state.device && state.device !== device)) {
    return refuse(state, "Recover an addressed contact from the current device.");
  }
  const contact = state.contacts[handle];
  if (action === "release") {
    return contact?.id === id ? { state: close(state), returned: true } : refuse(state, "Contact is not held.");
  }
  if (!Number.isInteger(station) || Math.abs(station) > 3) {
    return refuse(state, "The model stops at the finite Bar rim.");
  }
  if (action === "down") {
    if (contact || Object.values(state.contacts).some((value) => value.id === id)) {
      return refuse(state, "Hold opposite addressed halves with distinct contacts.");
    }
  } else if (action !== "move" || contact?.id !== id) {
    return refuse(state, "Recover the matching entering contact.");
  }
  return {
    state: { ...state, device, contacts: { ...state.contacts, [handle]: { id, station } } }
  };
}

// The established Roller Feet retain two directed source offsets and one course.
export const rollerFeet = Object.freeze({
  "XT-forward": Object.freeze({ along: 0.22, across: -0.22 }),
  "XT-return": Object.freeze({ along: -0.22, across: -0.22 }),
  "YT-forward": Object.freeze({ along: 0.22, across: 0.22 }),
  "YT-return": Object.freeze({ along: -0.22, across: 0.22 })
});

// Select an address in a read-only unit-half-extent comparison cube.
// A selector chooses a plane independently of pointing or depth motion.
export function boundedPoint({ u, v, depth }) {
  const address = [u, v, depth];
  return address.every((value) => Number.isFinite(value) && Math.abs(value) <= 1)
    ? address
    : null;
}

function verify() {
  const scope = { owner: "fixture", holding: "personal", term: "draft", road: "road", receiverRevision: 7,
    pocket: "/02", phase: "PRETEND", address: [0, 0] };
  const model = (chart) => begin(scope, chart, ["near", "middle", "far"], "middle");
  const make = (action, fields = {}) => ({ action, chart: "B", scope, focus: "regarding",
    device: "touch", handle: "XT", id: "pointer1", station: -2, ...fields });
  const left = make("down");
  const right = make("down", { handle: "YT", id: "pointer2" });
  const accept = (state, packet) => {
    const result = step(state, packet);
    assert.equal(result.reason, undefined);
    return result.state;
  };
  const checkRefusal = (state, packet) => {
    const result = step(state, packet);
    assert.ok(result.reason);
    assert.equal(result.state, state);
  };

  assert.deepEqual(boundedPoint({ u: 0.25, v: -0.25, depth: 0.5 }), [0.25, -0.25, 0.5]);
  assert.equal(boundedPoint({ u: 0.25, v: -0.25, depth: 1.01 }), null);
  assert.equal(boundedPoint({ u: 1, v: 0, depth: NaN }), null);
  assert.equal(new Set(Object.values(rollerFeet).map((foot) => JSON.stringify(foot))).size, 4);
  const initial = model("B");
  const one = accept(initial, left);
  assert.equal(read(one).pair, null);
  const pair = accept(one, right);
  const reverseArrival = accept(accept(initial, right), left);
  assert.deepEqual(read(pair), read(reverseArrival));
  const values = read(pair).pair;
  assert.deepEqual([values.common, values.differential, ...values.slides, ...values.folds],
    [-2, 0, -0.8, -0.8, -18, -18]);
  const moved = accept(pair, { ...right, action: "move", station: 1 });
  assert.deepEqual([read(moved).pair.common, read(moved).pair.differential], [-0.5, 1.5]);

  for (const device of deviceKinds) {
    for (const chart of ["B", "A"]) {
      const entered = model(chart);
      const alternate = accept(accept(entered, { ...left, chart, device }), { ...right, chart, device });
      assert.deepEqual(read(alternate), read(pair));
      const returned = step(alternate, { ...right, chart, device, action: "release" });
      assert.ok(returned.returned);
      assert.deepEqual(read(returned.state), read(entered));
      assert.equal(returned.state.active, false);
    }
  }

  for (const action of ["blur", "cancel", "lost-capture", "Return"]) {
    const returned = step(pair, { action });
    assert.ok(returned.returned);
    assert.deepEqual(read(returned.state), read(initial));
  }
  const typing = step(pair, { ...left, focus: "writing" });
  assert.equal(typing.handled, false);
  assert.deepEqual(read(typing.state), read(initial));
  const selected = accept(initial, make("select-plane", { plane: "far" }));
  assert.equal(read(selected).plane, "far");
  assert.equal(read(step(selected, { action: "Return" }).state).plane, "middle");
  for (const packet of [
    left, { ...right, id: left.id }, { ...right, device: "keyboard" },
    { ...right, chart: "A" }, { ...right, station: -4 }, { ...right, station: 0.5 },
    { ...right, scope: { ...scope, owner: "foreign" } },
    { ...right, scope: { ...scope, receiverRevision: 8 } },
    { ...right, scope: { ...scope, phase: "acquired" } },
    { ...right, scope: { ...scope, address: [1, 0] } },
    { ...right, scope: { ...scope, term: "different" } },
    { ...right, scope: { ...scope, road: "different" } },
    make("select-plane", { plane: "far" })
  ]) checkRefusal(one, packet);
  checkRefusal(initial, make("select-plane", { plane: "outside" }));
  checkRefusal(close(initial), left);
  assert.deepEqual(scope.address, [0, 0]);
  console.log("CR-148 PRETEND input comparison passed.");
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) verify();
