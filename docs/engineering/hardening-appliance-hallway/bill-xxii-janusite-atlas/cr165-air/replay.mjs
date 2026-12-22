import assert from "node:assert/strict";
import {join} from "node:path";
import {pathToFileURL} from "node:url";

const [checkout, mode = "geometry"] = process.argv.slice(2);
assert.ok(checkout, "Pass the absolute path to the exact native checkout.");

if (mode === "browser") {
  await browserReplay();
} else {
  assert.equal(mode, "geometry");
  const source = join(checkout, "docs/architecture/inspectioning/one-working-machine/fountain-geometry.mjs");
  const {fountainGaugeGeometry} = await import(pathToFileURL(source).href);
  const rows = [];
  for (let address = 0; address < 25; address++) {
    const at = fountainGaugeGeometry(0, address);
    const pivoted = fountainGaugeGeometry(15, address);
    const restored = fountainGaugeGeometry(0, address);
    assert.deepEqual(at.station, restored.station);
    assert.equal(at.mount, null);
    for (const [i, reading] of at.station.readings.entries()) {
      assert.ok(Math.abs(reading.radius - [1, 1.5, 2][i]) < 1e-9);
      assert.ok(Math.abs(reading.delta - [-0.5, 0, 0.5][i]) < 1e-9);
      assert.ok(Math.abs(reading.delta - pivoted.station.readings[i].delta) < 1e-9);
    }
    rows.push({native: at.station, pivoted: pivoted.station, restored: restored.station});
  }
  assert.throws(() => fountainGaugeGeometry(0, -1), RangeError);
  assert.throws(() => fountainGaugeGeometry(0, 25), RangeError);
  assert.throws(() => fountainGaugeGeometry(-1, 12), RangeError);
  const {id, source: custody, center, axis, returnInspection} = fountainGaugeGeometry();
  process.stdout.write(JSON.stringify({id, custody, center, axis, returnInspection, rows}) + "\n");
}

async function browserReplay() {
  const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
  const browser = await chromium.launch({
    executablePath: process.env.STEERING_CHROMIUM,
    args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
  });
  const runs = [];
  try {
    for (const [width, height] of [[1180,920], [390,844]]) {
      const page = await browser.newPage({viewport: {width, height}, hasTouch: width < 1000});
      page.setDefaultTimeout(10000);
      const errors = [];
      page.on("pageerror", error => errors.push(error.message));
      await page.goto(process.env.PSM_BROWSER_MACHINE_URL);
      await page.locator(".phx-connected #at-rest-aperture").waitFor();
      const root = page.locator("#at-rest");
      const build = await root.getAttribute("data-build");
      assert.equal(build, process.env.AIRINESS_EXPECT_BUILD);
      const held = await root.getAttribute("data-standing");
      const tray = page.locator("#at-rest-comparison-tray");
      const current = page.locator("#at-rest-current");
      const source = async id => {
        const list = page.locator("#at-rest-things");
        if (await list.getAttribute("open") === null) await list.locator("summary").first().press("Enter");
        await page.locator("#at-rest-choice-"+id).press("Enter");
        await page.locator(`#at-rest-current[data-source="${id}"]`).waitFor({state: "attached"});
      };
      const act = action => tray.locator(`[data-gauge="${action}"]`).click();
      const report = () => page.locator("#at-rest-comparison-report").textContent();
      const initial = [];
      for (const id of (width < 1000 ? ["doll-source","six","ninth-perch"] : ["ninth-perch","six","doll-source"])) {
        await source(id);
        initial.push(await current.getAttribute("data-source"));
      }
      await source("gauge");
      await tray.waitFor();
      const home = await report();
      assert.match(home, /A04 13 of 25.*45°.*4: -0.5.*6: 0.*8: 0.5/);
      for (let i = 0; i < 12; i++) await act("down");
      assert.match(await report(), /A04 1 of 25/);
      for (let i=1; i<25; i++) {
        await act("up");
        assert.match(await report(), new RegExp(`A04 ${i+1} of 25.*6: 0`));
      }
      const last = await report();
      await act("pivot"); assert.match(await report(), /X pivot 15°/);
      await act("pivot-back"); assert.equal(await report(), last);
      await act("bearing"); const reverse = await report(); assert.match(reverse, /FROM TWO/);
      await act("refusal"); const refusal = await report(); assert.match(refusal, /Refusal outside/);
      await act("return"); assert.equal(await report(), home);
      await act("up"); const selected = await report(); assert.match(selected, /A04 14 of 25/);
      await source("six");
      await source("doll-source");
      await source("ninth-perch");
      await source("gauge");
      await tray.waitFor();
      const reentry = await report();
      assert.equal(await root.getAttribute("data-standing"), held);
      assert.deepEqual(errors, []);
      runs.push({build, width, initial, home, last, reverse, refusal, selected, reentry,
        sameAddressAfterRegard: selected === reentry, standingPreserved: true});
      await page.close();
    }
  } finally { await browser.close(); }
  process.stdout.write(JSON.stringify(runs) + "\n");
}
