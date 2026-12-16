import assert from "node:assert/strict";
import {writeFile} from "node:fs/promises";

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const url = process.env.PSM_BROWSER_MACHINE_URL;
const build = process.env.THIRTIETH_EXPECT_BUILD;
assert.match(url, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/);
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]});
const layouts = [
  [1280, 920, "pointer"], [390, 844, "touch"], [844, 390, "touch"], [1100, 800, "keyboard"]
];
const results = [];

try {
  for (const [width, height, input] of layouts) {
    const page = await browser.newPage({viewport: {width, height}, hasTouch: input === "touch"});
    page.setDefaultTimeout(12000);
    const q = name => page.locator("#ninth-course-" + name);
    const course = page.locator("#ninth-course");
    const act = locator => input === "touch" ? locator.tap() :
      input === "keyboard" ? locator.press("Enter") : locator.click();
    const main = page.locator("#at-rest");
    const snapshot = async () => ({
      standing: await main.getAttribute("data-standing"),
      view: await page.locator("#at-rest-aperture").getAttribute("data-view")
    });
    const read = async () => JSON.parse(await course.getAttribute("data-reading"));
    const at = (ordinal, chart) => page.waitForFunction(([ordinal, chart]) => {
      const reading = JSON.parse(document.querySelector("#ninth-course").dataset.reading || "null");
      return reading?.ordinal === ordinal && reading?.chart === chart;
    }, [ordinal, chart]);
    const errors = [];
    page.on("pageerror", error => errors.push(error.message));

    assert.equal((await page.goto(url)).status(), 200);
    await page.locator(".phx-connected #at-rest-aperture[data-view]").waitFor();
    assert.equal(await main.getAttribute("data-build"), build);
    const before = await snapshot();
    await act(q("open"));
    const faces = [];
    for (let ordinal = 0; ordinal < 10; ordinal++) {
      await at(ordinal, "A");
      const a = await read();
      if (!await q("story").isVisible()) await act(q("under"));
      await q("story").waitFor();
      assert.ok((await q("inscription").textContent()).trim());
      assert.ok((await q("passage").textContent()).trim());
      await act(q("reciprocal"));
      await at(ordinal, "B");
      const b = await read();
      assert.equal(a.native_return_to, b.card);
      assert.equal(b.native_return_to, a.card);
      assert.equal(a.story_digest, b.story_digest);
      assert.notDeepEqual(a.direction, b.direction);
      await act(q("reciprocal"));
      await at(ordinal, "A");
      assert.deepEqual(await read(), a);
      faces.push(a.thing);
      if (ordinal < 9) await act(q("next"));
    }
    await act(q("return"));
    await q("sign").waitFor({state: "hidden"});
    assert.deepEqual(await snapshot(), before);
    assert.deepEqual(errors, []);
    results.push({viewport: [width, height], input, faces, reciprocalFaces: 20, exactReturn: true});
    await page.close();
  }
  await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({build, results}) + "\n");
} finally {
  await browser.close();
}
