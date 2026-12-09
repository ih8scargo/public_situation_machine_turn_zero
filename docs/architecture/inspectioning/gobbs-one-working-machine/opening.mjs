import assert from "node:assert/strict";

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const address = process.env.PSM_BROWSER_MACHINE_URL;
const build = process.env.EIGHTEENTH_EXPECT_BUILD;
assert.ok(address && build);
assert.match(address, /^http:\/\/127\.0\.0\.1:\d+\/machine$/);
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox"]
});

try {
  const observations = [];
  for (const [width, height, hasTouch] of [[1180, 920, false], [390, 844, true], [844, 390, true]]) {
    const context = await browser.newContext({viewport: {width, height}, hasTouch});
    try {
      const page = await context.newPage();
      const errors = [];
      page.on("pageerror", error => errors.push(error.message));
      await page.goto(address);
      const instrument = page.locator(".phx-connected #civic-instrument");
      await instrument.waitFor();
      await page.evaluate(() => document.fonts.ready);
      assert.equal(await instrument.getAttribute("data-build"), build);
      const opening = await instrument.evaluate(element => {
        const find = selector => element.querySelector(selector);
        const bounds = node => {
          if (!node) return null;
          const {x, y, width, height} = node.getBoundingClientRect();
          return [x, y, width, height].map(value => Math.round(value * 10) / 10);
        };
        const glass = find("#civic-glass");
        const cob = find("#civic-rest-cob, #constitutional-cob, #responsive-cob, [data-inaugural-cob]");
        return {
          heading: find("h1").textContent.trim(),
          phase: element.dataset.inauguralPhase || null,
          humanStanding: element.dataset.humanStanding || null,
          turn: element.dataset.materialTurn || null,
          holdingPresent: Boolean(element.dataset.holding),
          square: bounds(glass),
          cob: bounds(cob),
          cobId: cob?.id || null,
          glassLabel: glass.getAttribute("aria-label"),
          sceneElements: glass.querySelectorAll("*").length,
          renderedControls: [...element.querySelectorAll("button, a[href], [tabindex='0'], summary")]
            .filter(node => node.getClientRects().length)
            .map(node => node.getAttribute("aria-label") || node.textContent.trim().replace(/\s+/g, " "))
            .filter(Boolean)
        };
      });
      observations.push({width, height, hasTouch, opening, pageErrors: errors});
    } finally {
      await context.close();
    }
  }
  console.log(JSON.stringify({build, observations}, null, 2));
} finally {
  await browser.close();
}
