import assert from "node:assert/strict";
import {readFileSync} from "node:fs";

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const scene = JSON.parse(readFileSync(new URL("scene.json", import.meta.url)));
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4351/machine/at-rest";
const build = process.env.THIRTIETH_EXPECT_BUILD || "7affbf9745fe16618d524d1e2e9134bbb36dea6b";
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
});
const viewports = [[1180, 920, false], [390, 844, true]];
const sampleIds = ["gallery-floor", "ROOMING/01", "here", "letter-cage"];
const results = [];

try {
  for (const [width, height, touch] of viewports) {
    const page = await browser.newPage({viewport: {width, height}, hasTouch: touch});
    assert.equal((await page.goto(entrance)).status(), 200);
    await page.locator(".phx-connected #at-rest-aperture[data-renderer=three][data-context-generation]").waitFor();
    const root = page.locator("#at-rest");
    assert.equal(await root.getAttribute("data-build"), build);
    const standing = await root.getAttribute("data-standing");
    const listed = await page.locator("#at-rest-thing-list button").evaluateAll(items =>
      items.map(item => ({id: item.dataset.thing, text: item.textContent.trim()}))
    );
    assert.deepEqual(listed.map(item => item.id).sort(), scene.things.map(item => item.id).sort());
    const independentUnVanishing = listed.some(item => /vanishing/i.test(item.text));
    const samples = [];

    for (const id of sampleIds) {
      const summary = page.locator("#at-rest-things summary");
      if (touch) await summary.tap();
      else await summary.click();
      const item = page.locator(`#at-rest-thing-list button[data-thing="${id}"]`);
      if (touch) await item.tap();
      else await item.click();

      await page.waitForFunction(source => document.querySelector("#at-rest-current")?.dataset.source === source, id);
      samples.push(await page.locator("#at-rest-current").evaluate(panel => {
        const summary = panel.querySelector("summary");
        return {
          id: panel.dataset.source,
          visible: !panel.hidden,
          expanded: panel.querySelector("details").open,
          name: summary.textContent.trim(),
          nameOverflow: summary.scrollWidth > summary.clientWidth,
          relationActions: panel.querySelectorAll("a, [data-relation]").length,
          readbackShells: document.querySelectorAll("#at-rest-current").length,
          canvasCount: document.querySelectorAll("#at-rest-aperture canvas").length
        };
      }));
    }
    assert.equal(await root.getAttribute("data-standing"), standing);
    results.push({viewport: [width, height], touch, listedCount: listed.length, samples,
      turn: JSON.parse(standing).turn, standingUnchanged: true, independentUnVanishing});
    await page.close();
  }
} finally {
  await browser.close();
}

console.log(JSON.stringify({build, geometryRevision: scene.geometry_revision, results}, null, 2));
