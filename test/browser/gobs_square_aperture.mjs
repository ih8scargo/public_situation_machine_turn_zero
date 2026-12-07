import assert from "node:assert/strict";
import {createHash} from "node:crypto";
import {mkdir, writeFile} from "node:fs/promises";
import {join} from "node:path";

const url = process.env.PSM_BROWSER_MACHINE_URL;
const build = process.env.EIGHTEENTH_EXPECT_BUILD;
const visuals = process.env.PSM_APERTURE_VISUALS;
assert.ok(url && build, "Supply the private ordinary entrance and exact build.");

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox"],
});
const witness = {build, viewports: []};

async function measure(page) {
  return page.locator("#civic-aperture").evaluate(host => {
    const presentation = host.closest("#civic-presentation");
    const glass = host.querySelector("#civic-glass");
    const middle = glass.querySelector("#constitutional-middle");
    const rect = element => {
      const {x, y, width, height} = element.getBoundingClientRect();
      return {x, y, width, height};
    };
    return {
      appliance: rect(host.closest(".toy-box-apparatus")),
      host: rect(host),
      glass: rect(glass),
      viewBox: glass.getAttribute("viewBox"),
      middle: middle && rect(middle),
      stations: Array.from(presentation.children).filter(element => element !== host).map(rect),
    };
  });
}

async function checkFrame(page, seated) {
  const bounds = await measure(page);
  const {appliance, host, glass, middle, stations, viewBox} = bounds;
  const near = (a, b) => assert.ok(Math.abs(a - b) <= 1, `${a} differs from ${b}`);
  assert.equal(viewBox, "0 0 600 600");
  near(host.width, host.height);
  near(host.width, appliance.width);
  near(host.x, appliance.x);
  near(host.y, appliance.y);
  near(glass.width, host.width);
  near(glass.height, host.height);
  near(glass.x, host.x);
  near(glass.y, host.y);
  assert.ok(middle?.width > 0 && middle?.height > 0, "The constitutional middle is rendered.");
  assert.equal(stations.length, seated ? 2 : 0);
  for (const station of stations) {
    assert.ok(station.y >= glass.y + glass.height - 1, "The station stands downstage of the glass.");
  }
  return bounds;
}

try {
  if (visuals) await mkdir(visuals, {recursive: true});

  for (const [width, height] of [[1180, 920], [390, 844]]) {
    const portrait = width < height;
    const context = await browser.newContext({
      viewport: {width, height},
      isMobile: portrait,
      hasTouch: portrait,
    });
    try {
      const page = await context.newPage();
      const errors = [];
      page.on("pageerror", error => errors.push(error.message));
      await page.goto(url);
      const middle = page.locator("#constitutional-middle");
      await page.locator(`.phx-connected #civic-instrument[data-build="${build}"]`).waitFor();
      const owner = await page.locator("#civic-aperture").elementHandle();
      const svg = await page.locator("#civic-glass").elementHandle();
      const standing = async () => JSON.parse(await middle.getAttribute("data-configuration"));

      const atRest = await checkFrame(page, false);
      const before = await standing();
      assert.deepEqual(before.grounding, [3, 0, -3]);
      assert.deepEqual(before.seat, [3, 1, -3]);
      const cages = await page.locator("#card-letter-curvature [data-letter-cage]").evaluateAll(
        elements => elements.map(element => element.id),
      );
      assert.equal(new Set(cages).size, 25);
      if (visuals) {
        await page.locator("#civic-aperture").screenshot({path: join(visuals, `${width}x${height}-at-rest.png`)});
      }

      if (portrait) {
        const hit = await page.locator("#civic-rest-cob polyline").evaluate(path => {
          const point = path.getPointAtLength(path.getTotalLength() / 2).matrixTransform(path.getScreenCTM());
          return {x: point.x, y: point.y};
        });
        await page.touchscreen.tap(hit.x, hit.y);
      } else {
        const aboard = page.locator("#computatorium-aboard");
        await aboard.focus();
        await page.keyboard.press("Enter");
      }

      await page.locator('#civic-aperture[data-seat-taken="true"]').waitFor();
      const input = page.getByRole("textbox", {name: "IN-Stringing-Menting"});
      await input.waitFor();
      const seated = await checkFrame(page, true);
      assert.equal(await owner.evaluate(element => element === document.querySelector("#civic-aperture")), true);
      assert.equal(await svg.evaluate(element => element === document.querySelector("#civic-glass")), true);
      const after = await standing();
      for (const key of ["grounding", "seat", "central", "medium_fitment", "squared_planes"]) {
        assert.deepEqual(after[key], before[key], key);
      }
      assert.equal(after.aperture.extent, before.aperture.extent);
      assert.equal(after.road_aperture.extent, 4);
      assert.equal(after.road_registration.identity, "ribbon-source-25");
      assert.deepEqual(after.road_registration.addresses, cages);
      assert.equal(after.road_registration.registration, before.road_registration.registration);
      assert.equal(await page.locator("#constitutional-middle").getAttribute("data-turn"), "0");

      const text = "Synthetic aperture Verification";
      const draft = createHash("sha256").update(text).digest("hex");
      await input.fill(text);
      await page.locator(`#ordinary-waist-reading[data-draft-digest="${draft}"]`).waitFor();
      assert.equal(await input.inputValue(), text);
      assert.equal(await page.locator("#constitutional-middle").getAttribute("data-turn"), "0");
      assert.equal((await standing()).acquired_road, null);
      assert.deepEqual(errors, []);
      if (visuals) {
        await page.locator("#situationing-staging").screenshot({path: join(visuals, `${width}x${height}-seated.png`)});
      }

      witness.viewports.push({
        width, height, atRest, seated, cages: cages.length, grounding: after.grounding,
        monitorExtent: after.aperture.extent, roadExtent: after.road_aperture.extent,
        stableHost: true, stableGlass: true, recoveredNativeDraft: true, turn: 0,
      });
    } finally {
      await context.close();
    }
  }
  if (visuals) await writeFile(join(visuals, "verification.json"), JSON.stringify(witness, null, 2) + "\n");
  console.log(JSON.stringify(witness, null, 2));
} finally {
  await browser.close();
}
