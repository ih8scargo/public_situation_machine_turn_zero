import assert from "node:assert/strict";
import {pathToFileURL} from "node:url";
import {resolve} from "node:path";

const root = resolve(process.argv[2] ?? process.cwd());
const source = pathToFileURL(resolve(root,
  "docs/architecture/inspectioning/one-working-machine/fountain-geometry.mjs"));
const {fountainGaugeGeometry} = await import(source);
const samples = [];
for (let address = 0; address <= 24; ++address) {
  const {station} = fountainGaugeGeometry(0, address);
  assert.equal(station.address, address);
  assert.deepEqual(station.readings.map(x => x.bearing), [4, 6, 8]);
  station.readings.forEach((reading, i) => {
    assert.ok(Math.abs(reading.delta - [-0.5, 0, 0.5][i]) < 1e-9);
  });
  samples.push(station);
}
const model = fountainGaugeGeometry(0, 12);
assert.equal(model.mount, null);
assert.throws(() => fountainGaugeGeometry(0, 25), /registered A04 angular address/);
console.log(JSON.stringify({
  scope: "Exact prepared Gauge references and current return inspection. No material travel.",
  source: model.source,
  center: model.center,
  axis: model.axis,
  samples,
  return_inspection: model.returnInspection,
  mounted_probe: model.mount
}, null, 2));
