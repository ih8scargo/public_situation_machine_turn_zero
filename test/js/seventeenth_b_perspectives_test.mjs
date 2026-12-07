import test from "node:test";
import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {composeSeventeenthBAtRest} from "../../docs/architecture/inspectioning/one-working-machine/seventeenth-b-at-rest.mjs";
import {
  composePerspective, finiteSection, particularDeformation, projectSigned, regardingBasis,
  renderSeventeenthBPlateF, views,
} from "../../docs/architecture/inspectioning/one-working-machine/seventeenth-b-perspectives.mjs";

const atRest = composeSeventeenthBAtRest();
const active = composeSeventeenthBAtRest({deformation:particularDeformation});
const cross = ([a,b,c],[x,y,z]) => [b*z-c*y,c*x-a*z,a*y-b*x];
const zeroes = values => values.map(value => value || 0);

test("both eyes are right-handed presentations with independent settings and inverse direction", () => {
  const point = atRest.optics.table.point;
  const origin = atRest.origin.sacral;
  for (const view of views) {
    const ft = regardingBasis(view,"ft");
    const tf = regardingBasis(view,"tf");
    assert.deepEqual(zeroes(cross(ft.u,ft.v)),ft.normal);
    assert.deepEqual(zeroes(cross(tf.u,tf.v)),tf.normal);
    const [u,v,n] = projectSigned(point,origin,ft);
    assert.deepEqual(projectSigned(point,origin,tf),zeroes([-u,v,-n]));
  }
  assert.throws(()=>regardingBasis("arbitrary","ft"),/registered perspective/);
  assert.throws(()=>regardingBasis("plan","third"),/registered perspective/);
});

test("finite perpendicular section is invariant under reciprocal presentation and refuses an unoccupied cut", () => {
  const subject = atRest.subjects.find(item=>item.id==="seated-pittoning");
  const paths = subject.paths;
  const first = composePerspective({view:"section",role:"ft",origin:subject.point,registered:paths});
  const second = composePerspective({view:"section",role:"tf",origin:subject.point,registered:paths});
  assert.ok(first.section.length);
  assert.deepEqual(second.section,first.section);
  for (const path of first.section) assert.ok(path.every(p=>Math.abs(p[0]-subject.point[0])<1e-9));
  assert.deepEqual(finiteSection(paths,{origin:[100,0,0],normal:[1,0,0]}),[]);
  assert.deepEqual(first.registered,paths);
  assert.deepEqual(second.registered,paths);
});

test("Plate F uses the same retained geometry, changed knees and one-extent discovery", () => {
  assert.deepEqual(atRest.origin.sacral,active.origin.sacral);
  assert.deepEqual(atRest.optics.table.point,active.optics.table.point);
  assert.deepEqual(atRest.reliable.points,active.reliable.points);
  assert.deepEqual(atRest.reliable.centroidOffset,[0,0,1]);
  assert.notDeepEqual(active.comparisons.particular.still,active.comparisons.particular.moved);
  const plate = new URL("../../docs/architecture/inspectioning/one-working-machine/seventeenth-b-plate-f.svg",import.meta.url);
  assert.equal(readFileSync(plate,"utf8"),renderSeventeenthBPlateF(atRest,active));
});
