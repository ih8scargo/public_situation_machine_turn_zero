import assert from "node:assert/strict";

const { chromium } = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4351/machine";
const build = process.env.THIRTIETH_EXPECT_BUILD || "213dce21ad50375ac3c0e76a51026cda9eb1469a";
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
});

try {
  const results = [];
  for (const profile of [
    { viewport: { width: 1180, height: 920 } },
    { viewport: { width: 390, height: 844 }, hasTouch: true, isMobile: true }
  ]) {
    const page = await browser.newPage(profile);
    await page.goto(entrance);
    await page.locator(".phx-connected #at-rest-aperture[data-renderer=three][data-context-generation]").waitFor();
    const root = page.locator("#at-rest");
    const readContext = () => page.evaluate(() => {
      const el = document.querySelector("#at-rest-hook");
      const app = window.liveSocket.owner(el).getHook(el).appliance;
      return {
        active: app.context?.selected?.id ?? null,
        available: ["regarding-eye", "projectioning-light", "bodily-cob", "pointingable", "gauge"].map(id => {
          const thing = app.things.get(id);
          return {
            id, source: thing?.source,
            visible: app.meshes.get(id)?.visible
          };
        }),
        gauge: app.gauge
      };
    });

    const elect = async id => {
      const catalogue = page.getByText("Regard a Thing", { exact: true });
      if (profile.hasTouch) await catalogue.tap();
      else await catalogue.click();
      const target = page.locator(`#at-rest-thing-list [data-thing="${id}"]`);
      if (profile.hasTouch) await target.tap();
      else await target.click();
      await page.waitForFunction(id => {
        const el = document.querySelector("#at-rest-hook");
        return window.liveSocket.owner(el).getHook(el).appliance.context?.selected?.id === id;
      }, id);
    };

    assert.equal(await root.getAttribute("data-build"), build);
    const standing = await root.getAttribute("data-standing");
    const initial = await readContext();
    const selected = [];
    for (const id of ["regarding-eye", "projectioning-light", "pointingable", "bodily-cob", "gauge"]) {
      await elect(id);
      selected.push((await readContext()).active);
    }
    const refusal = page.getByRole("button", { name: "Seat-back refusal", exact: true });
    const reverse = page.getByRole("button", { name: "Reverse section", exact: true });
    const act = button => profile.hasTouch ? button.tap() : button.click();
    const gaugeReadout = page.locator("#at-rest-comparison-report");
    await act(refusal);
    assert.equal((await readContext()).gauge.refusal, true);
    const finiteRefusal = await gaugeReadout.textContent();
    await act(reverse);
    const final = await readContext();
    assert.equal(final.gauge.refusal, false);
    assert.equal(final.gauge.reciprocal, true);
    const reciprocalReadout = await gaugeReadout.textContent();
    assert.equal(await root.getAttribute("data-standing"), standing);
    results.push({
      viewport: profile.viewport,
      touch: !!profile.hasTouch,
      initialActive: initial.active,
      selected,
      initialVisible: initial.available.filter(thing => thing.visible).map(thing => thing.id),
      sources: initial.available.map(thing => ({ id: thing.id, source: thing.source })),
      finiteRefusal,
      reciprocalReadout,
      reflectedGaugeControl: final.gauge,
      standing: JSON.parse(standing)
    });
    await page.close();
  }
  console.log(JSON.stringify({ build, results }, null, 2));
} finally {
  await browser.close();
}
