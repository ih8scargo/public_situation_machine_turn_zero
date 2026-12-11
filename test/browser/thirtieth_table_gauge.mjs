import assert from "node:assert/strict";

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const build = process.env.THIRTIETH_EXPECT_BUILD;
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4351/machine";
assert.match(build, /^[a-f0-9]{40}$/);
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]});
const results = [];
try {
  for (const [width, height] of [[1180, 920], [390, 844]]) {
    const page = await browser.newPage({viewport: {width, height}, hasTouch: width < 1000});
    page.setDefaultTimeout(8500);
    const errors = [];
    page.on("pageerror", error => errors.push(error.message));
    assert.equal((await page.goto(entrance)).status(), 200);
    await page.locator(".phx-connected #at-rest-aperture[data-context-generation]").waitFor();
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build);
    const standing = await page.locator("#at-rest").getAttribute("data-standing");
    const scene = JSON.parse(await page.locator("#at-rest-scene-source").getAttribute("data-scene"));
    const sources = Object.fromEntries(scene.things.map(thing => [thing.id, thing]));
    const control = id => page.locator(`#at-rest-comparison-tray [data-gauge="${id}"]`);
    const text = () => page.locator("#at-rest-comparison-report").textContent();
    await page.locator("#at-rest-things > summary").press("Enter");
    await page.locator("#at-rest-choice-table").press("Enter");
    await openSign(page, "table");
    await page.locator("#at-rest-follow").click();
    await openSign(page, "gauge");
    if (await page.locator("#at-rest-isolate").getAttribute("aria-pressed") === "false")
      await page.locator("#at-rest-isolate").click();
    await openSign(page, "gauge");
    const held = await text();
    assert.match(held, /13 of 25.*0°.*6: 0.*Finite Seat-back incidence/);
    for (let i = 0; i < 12; i++) await control("down").click();
    assert.match(await text(), /A04 1 of 25/);
    const stations = [await text()];
    for (let i = 1; i < 25; i++) {
      await control("up").click();
      const sample = await text();
      assert.match(sample, new RegExp(`A04 ${i + 1} of 25.*6: 0`));
      stations.push(sample);
    }
    await control("pivot").click();
    assert.match(await text(), /X pivot 15°/);
    await control("pivot-back").click();
    assert.equal(await text(), stations.at(-1));
    await control("bearing").click();
    assert.match(await text(), /Finite Seat-back incidence · FROM TWO/);
    const reciprocal = await text();
    await control("refusal").click();
    const refusal = await text();
    assert.match(refusal, /Refusal outside the finite Seat-back face/);
    await control("return").click();
    assert.equal(await text(), held);
    await page.locator("#at-rest-follow").click();
    await openSign(page, "paired-flats");
    const {from, toward, common_edge: edge, points} = sources["paired-flats"].registration.flats;
    assert.deepEqual(from.corners.slice(0, 2), edge);
    assert.deepEqual(toward.corners.slice(0, 2), edge);
    for (const [i, point] of points.entries()) {
      assert.ok(Math.hypot(...point.toward.map((v, k) => v - toward.corners[i][k])) < 1e-10);
      assert.ok(point.residual < 1e-10);
    }
    assert.deepEqual(points.slice(0,2).map(point => point.prospect), edge);
    await control("prospect").click();
    const prospect = await text();
    assert.match(prospect, /UP OVER prospect/);
    await control("inverse").click();
    const inverse = await text();
    assert.match(inverse, /Four original points restored/);
    await page.locator("#at-rest-follow").click();
    await openSign(page, "table");
    assert.equal(await page.locator("#at-rest canvas").count(), 1);
    assert.deepEqual(JSON.parse(standing), JSON.parse(await page.locator("#at-rest").getAttribute("data-standing")));
    assert.deepEqual(errors, []);
    results.push({viewport: [width, height], stations, held, reciprocal, refusal, prospect, inverse,
      inverseResidual: Math.max(...points.map(point => point.residual)), standing: JSON.parse(standing)});
    await page.close();
  }
} finally {
  await browser.close();
}
console.log(JSON.stringify({build, results}, null, 2));

async function openSign(page, id) {
  const panel = page.locator(`#at-rest-current[data-source="${id}"]`);
  await panel.waitFor({state: "attached"});
  if (!await panel.isVisible() && await page.locator("#at-rest-isolate").getAttribute("aria-pressed") === "false") {
    await page.locator("#at-rest-isolate[aria-pressed=false]").click();
  }
  const aperture = page.locator("#at-rest-aperture");
  for (let step = 0; step < 3 && !await panel.isVisible(); step++) {
    const draws = await aperture.getAttribute("data-draws");
    await page.locator("#at-rest-away").click();
    await page.waitForFunction(draws => document.querySelector("#at-rest-aperture").dataset.draws !== draws, draws);
  }
  await panel.waitFor();
  if (await panel.locator("#at-rest-readback-details").getAttribute("open") === null)
    await panel.locator("#at-rest-details-toggle").press("Enter");
}
