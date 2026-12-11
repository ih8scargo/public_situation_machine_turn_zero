import assert from "node:assert/strict";

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const build = process.env.THIRTIETH_EXPECT_BUILD;
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4351/machine";
assert.match(build, /^[a-f0-9]{40}$/);
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]});
const results = [];
try {
  for (const [width, height] of [[1180, 920], [390, 844], [844, 390]]) {
    const options = {viewport: {width, height}, hasTouch: width < 1000};
    const context = await browser.newContext(options);
    const page = await context.newPage();
    const errors = [];
    const events = [];
    page.on("pageerror", error => errors.push(error.message));
    page.on("websocket", socket => socket.on("framesent", ({payload}) => {
      const frame = JSON.parse(payload.toString());
      if (frame[3] === "event") events.push(frame[4].event);
    }));
    await open(page);
    const standing = await page.locator("#at-rest").getAttribute("data-standing");
    assert.deepEqual(JSON.parse(standing), {revision: 0, sequence: 0, turn: 0, holding: false, material_present: false});
    const scene = JSON.parse(await page.locator("#at-rest-scene-source").getAttribute("data-scene"));
    const sources = Object.fromEntries(scene.things.map(thing => [thing.id, thing]));
    assert.deepEqual(sources["left-xt-hip"].registration.local, [2, 2, 0]);
    assert.deepEqual(sources["right-yt-hip"].registration.local, [-2, 2, 0]);
    assert.deepEqual(sources["seat-underside"].registration.normal, [0, -1, 0]);
    assert.deepEqual(sources["working-seam"].registration.relation.interval, sources["transverse-bar"].shapes[0].points);

    await elect(page, "working-seam");
    const follow = page.locator("#at-rest-follow");
    if (await follow.isVisible()) {
      await follow.click();
      await selected(page, "transverse-bar");
    } else {
      assert.ok(width < 1000, "The primary relation must be accessible on desktop");
      await elect(page, "transverse-bar");
    }
    for (const id of ["mixing-down-under", "seat-back", "seat-cushion"]) await elect(page, id);
    const retainedCount = await page.locator("#at-rest-retained [data-source]").count();
    assert.equal(retainedCount, 0);
    await elect(page, "seat-underside");
    const canvas = page.locator("#at-rest-canvas");
    for (let step = 0; step < 15; step++) await canvas.press("ArrowDown");
    await page.waitForFunction(() => JSON.parse(document.querySelector("#at-rest-aperture").dataset.view).elevation < -0.8);
    if (width === 1180) await page.locator("#at-rest-current[data-source='seat-underside']").waitFor();
    await canvas.press("Home");
    await elect(page, "transverse-bar");
    if (width === 1180) {
      const summary = page.locator("#at-rest-details-toggle");
      await summary.press("Enter");
      assert.equal(await page.locator("#at-rest-readback-details").getAttribute("open"), null);
    }
    await page.reload();
    await page.locator(".phx-connected #at-rest-aperture[data-context-generation]").waitFor();
    assert.equal(await page.locator("#at-rest-aperture").getAttribute("data-selected"), null);
    assert.equal(await page.locator(".at-rest-readback:visible").count(), 0);
    await page.locator("#at-rest-things > summary").press("Enter");
    await page.locator("#at-rest-saved > summary").press("Enter");
    await page.locator("[data-reopen=transverse-bar]").press("Enter");
    await selected(page, "transverse-bar");
    if (width === 1180) assert.equal(await page.locator("#at-rest-readback-details").getAttribute("open"), null);

    const enable = page.locator("[data-sound=enable]");
    const test = page.locator("[data-sound=test]");
    assert.ok(await test.isDisabled());
    await enable.click();
    await page.getByText("SOUNDING enabled", {exact: true}).waitFor();
    const baseline = await peak(page, test);
    await page.locator("[data-sound=less]").click();
    await page.locator("[data-sound=less]").click();
    const reduced = await peak(page, test);
    assert.ok(baseline > -65 && baseline < -10, JSON.stringify({baseline, reduced}));
    assert.ok(reduced < baseline - 2 && reduced > -70, JSON.stringify({baseline, reduced}));
    await page.locator("[data-sound=mute]").click();
    await page.getByText("Muted", {exact: true}).waitFor();
    assert.ok(await test.isDisabled());
    await page.evaluate(async () => {
      const hook = document.querySelector("#at-rest-hook");
      const app = window.liveSocket.owner(hook).getHook(hook).appliance;
      await app.sounding.context.suspend();
    });
    await page.getByText("SOUNDING suspended", {exact: true}).waitFor();
    assert.ok(await test.isDisabled());
    await enable.click();
    await page.getByText("Muted", {exact: true}).waitFor();
    await page.locator("[data-sound=mute]").click();
    await page.getByText("SOUNDING enabled", {exact: true}).waitFor();
    assert.ok(await peak(page, test) > -70);
    assert.equal(await page.locator("#at-rest").getAttribute("data-standing"), standing);
    assert.equal(await page.locator("#at-rest canvas").count(), 1);

    const outsider = await browser.newPage(options);
    await open(outsider);
    assert.equal(await outsider.locator("#at-rest-aperture").getAttribute("data-selected"), null);
    assert.ok(await outsider.locator("[data-sound=test]").isDisabled());
    await outsider.close();
    await context.close();
    assert.deepEqual(errors, []);
    assert.ok(events.every(event => ["at-rest-context", "at-rest-regard", "at-rest-follow",
      "at-rest-arrange", "at-rest-reopen", "at-rest-sounding-preference"].includes(event)), events.join(", "));
    results.push({viewport: [width, height], exactScene: scene.geometry_revision, sourceCount: scene.things.length,
      retainedCount, ownerIsolation: true, quietRefresh: true, explicitRecovery: "transverse-bar", baselineDb: baseline,
      reducedDb: reduced, muted: true, suspendedAndResumed: true, standing: JSON.parse(standing)});
  }
} finally {
  await browser.close();
}
console.log(JSON.stringify({build, results}, null, 2));

async function open(page) {
  page.setDefaultTimeout(8500);
  assert.equal((await page.goto(entrance)).status(), 200);
  await page.locator(".phx-connected #at-rest-aperture[data-renderer=three][data-context-generation]").waitFor();
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build);
}

async function selected(page, address) {
  await page.waitForFunction(address => {
    const hook = document.querySelector("#at-rest-hook");
    return window.liveSocket.owner(hook).getHook(hook).appliance.context?.selected?.id === address;
  }, address);
}

async function elect(page, address) {
  await page.locator("#at-rest-things > summary").press("Enter");
  await page.locator(`[id="at-rest-choice-${address}"]`).press("Enter");
  await selected(page, address);
}

async function peak(page, test) {
  const sample = page.evaluate(async () => {
    const hook = document.querySelector("#at-rest-hook");
    const meter = window.liveSocket.owner(hook).getHook(hook).appliance.sounding.meter;
    let maximum = -Infinity;
    const end = performance.now() + 450;
    while (performance.now() < end) {
      maximum = Math.max(maximum, meter.getValue());
      await new Promise(resolve => requestAnimationFrame(resolve));
    }
    return maximum;
  });
  await test.click();
  return sample;
}
