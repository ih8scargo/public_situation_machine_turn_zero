import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import test from "node:test";

const read = path => JSON.parse(readFileSync(new URL("../../" + path, import.meta.url)));
const c = read("priv/grounding/twentieth/twentieth-c-relationings.json");
const lawful = read("priv/grounding/twentieth/lawful-relationings.json");
const continuing = read("priv/grounding/twentieth/continuing-relationings.json");
const eighth = read("docs/architecture/constitutional-invariants/eighth-geometry-expectations.json");
const add = (a, b) => a.map((x, i) => x + b[i]);
const minus = (a, b) => a.map((x, i) => x - b[i]);
const scale = (a, t) => a.map(x => x * t);
const dot = (a, b) => a.reduce((sum, x, i) => sum + x * b[i], 0);
const cross = ([x,y,z], [a,b,c]) => [y*c-z*b,z*a-x*c,x*b-y*a];
const near = (a, b) => assert.ok(Math.hypot(...minus(a, b)) < 1e-10);
const {native, table, basis} = lawful.chart;
const across = point => basis.reduce((v, axis, i) => add(v, scale(axis, point[i] - native[i])), table);
const restore = point => add(native, basis.map(axis => dot(axis, minus(point, table))));

test("the native Monitor meets the inherited FOUR while the old two endpoint discrepancy is retained", () => {
  const here = lawful.squares.find(item => item.id === "constitutional:HERE");
  const along = (c.slate.monitorPlane - here.center[2]) / here.v[2];
  const common = add(here.center, scale(here.v, along));
  near(common, continuing.wedging.center);
  const wall = x => add(common, scale(here.u, x));
  assert.equal(wall(-2)[2], c.slate.monitorPlane);
  assert.equal(wall(2)[2], c.slate.monitorPlane);
  const upper = here.boundary.filter(point => point[2] > c.slate.monitorPlane);
  assert.equal(upper.length, 2);
  for (const point of upper) {
    const delta = minus(point, wall(point[0] - common[0]));
    near(delta, continuing.wedging.hingeDelta);
    assert.ok(Math.abs(Math.hypot(...delta) - 0.733052389) < 1e-9);
    near(restore(across(point)), point);
  }
  assert.deepEqual([c.slate.center[2], c.slate.nearPlane, c.slate.farPlane, c.slate.monitorPlane],
    [-1.035, -1.034, -1.025, -1]);
});

test("the proper reciprocal basis retains all four points and distinct optical incidence on a common target", () => {
  assert.equal(dot(cross(basis[0], basis[1]), basis[2]), 1);
  const [here, monitor] = lawful.squares.slice(1, 3);
  for (const square of [here, monitor]) {
    assert.equal(square.boundary.slice(0, 4).length, 4);
    square.boundary.slice(0, 4).forEach(point => near(restore(across(point)), point));
  }
  const point = eighth.sourceThing.center;
  near(restore(across(point)), point);
  const origins = [eighth.body.eye, eighth.body.mainProjectioning, eighth.body.pretendProjectioning];
  const meet = (origin, z) => {
    const ray = minus(point, origin);
    const t = (z - origin[2]) / ray[2];
    return {t, position: add(origin, scale(ray, t))};
  };
  for (const z of [c.slate.center[2], c.slate.nearPlane, c.slate.farPlane, c.slate.monitorPlane]) {
    const [eye, main, pretend] = origins.map(origin => meet(origin, z));
    assert.ok(eye.t > 0 && pretend.t > 0);
    assert.ok(main.t <= 0);
    assert.notDeepEqual(eye.position, pretend.position);
  }
});
