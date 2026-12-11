import assert from "node:assert/strict";

const { chromium } = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const build = process.env.EIGHTEENTH_EXPECT_BUILD;
const entrance = process.env.PSM_BROWSER_MACHINE_URL;
assert.ok(build && entrance);
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox"],
});

const viewports = [];
try {
  for (const [width, height] of [[1180, 920], [390, 844]]) {
    const mobile = width < 600;
    const context = await browser.newContext({
      viewport: { width, height },
      isMobile: mobile,
      hasTouch: mobile,
    });
    try {
      const page = await context.newPage();
      await page.goto(entrance);
      await page.locator(
        `.phx-connected #civic-instrument[data-build="${build}"][data-inaugural-phase="rest"]`,
      ).waitFor();
      const result = await page.evaluate(() => {
        const read = (id, key) => JSON.parse(document.getElementById(id).dataset[key]);
        const section = read("ordinary-ribbon-section", "section");
        const stage = read("ordinary-prepared-stage", "reading");
        const configuration = read("constitutional-middle", "configuration");
        const cageNodes = [...document.querySelectorAll("#civic-aperture [data-letter-cage]")];

        return {
          apertureCount: document.querySelectorAll("#civic-aperture").length,
          turn: Number(document.getElementById("constitutional-middle").dataset.turn),
          acquiredRoad: configuration.acquired_road,
          authoredHead: section.reservation.authored,
          preparedSection: section.standing,
          exemplar: section.sourceSpecimen.letter,
          ordinaryCageNodes: cageNodes.length,
          ordinaryCageIndices: cageNodes.map(node => Number(node.dataset.letterCage)),
          ordinaryStringCount: document.querySelectorAll("#ordinary-string").length,
          publishedExtent: stage.preparedThere.extent,
          stageMinimumDepth: Math.min(...stage.stageSignedDepths),
        };
      });
      assert.equal(result.apertureCount, 1);
      assert.equal(result.turn, 0);
      assert.equal(result.acquiredRoad, null);
      assert.equal(result.authoredHead, null);
      assert.equal(result.preparedSection, "prepared");
      assert.equal(result.exemplar, "T");
      assert.equal(result.ordinaryCageNodes, 25);
      assert.equal(new Set(result.ordinaryCageIndices).size, 25);
      assert.equal(result.ordinaryStringCount, 0);
      assert.equal(result.publishedExtent, 4);
      assert.ok(result.stageMinimumDepth >= 1 - 1e-9);
      viewports.push({width, height, ...result});
    } finally {
      await context.close();
    }
  }
} finally {
  await browser.close();
}
console.log(JSON.stringify({build, viewports}, null, 2));
