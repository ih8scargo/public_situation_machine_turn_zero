import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import test from "node:test";

const source = JSON.parse(readFileSync(new URL(
  "../../docs/architecture/inspectioning/one-working-machine/operating-witness.json", import.meta.url)));
const close = (actual, expected) => assert.ok(Math.abs(actual - expected) < 1e-10);

test("the supported Table comparison retains contact outside the bore", () => {
  const {table, support} = source.route;
  close(table.top, 3.02);
  close(support.lowest, table.top);
  close(support.marginFromBore, .280);
  assert.ok(support.marginAtRim > 0);
});

test("the native Footing is one addressed slice along the signed curvature", () => {
  const references = JSON.parse(readFileSync(new URL(
    "../../priv/grounding/twentieth/lawful-relationings.json", import.meta.url)));
  const foot = references.foot.coil;
  assert.equal(foot.station, 12);
  assert.equal(foot.section, "snail:coil/12");
  assert.equal(foot.platform.length, 4);
  foot.platform.forEach(point => close(point[1], foot.contact[1]));
  assert.ok(foot.footprintMargin > 0);
});
