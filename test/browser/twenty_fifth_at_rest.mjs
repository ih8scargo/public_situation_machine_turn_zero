import assert from "node:assert/strict";
import {readFile} from "node:fs/promises";

const url = process.env.PSM_BROWSER_MACHINE_URL;
const build = process.env.EIGHTEENTH_EXPECT_BUILD;
assert.ok(url && build, "Supply the private ordinary route and exact build.");

const inherited = JSON.parse(await readFile(
  new URL("../../priv/grounding/twentieth/continuing-relationings.json", import.meta.url), "utf8"
));
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const browser = await chromium.launch({
  executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox"]
});

async function pull(tab, page, context, touch) {
  await tab.scrollIntoViewIfNeeded();
  const hit = await tab.evaluate(group => {
    const line = group.querySelector("polyline");
    for (let sample = 1; sample < 10; sample++) {
      const point = line.getPointAtLength(line.getTotalLength() * sample / 10).matrixTransform(line.getScreenCTM());
      if (document.elementFromPoint(point.x, point.y)?.closest("#shellhouse-here-tab")) {
        return {x:point.x, y:point.y};
      }
    }
  });
  assert.ok(hit, "Locate the projected native HERE outline.");
  if (touch) {
    const cdp = await context.newCDPSession(page);
    await cdp.send("Input.dispatchTouchEvent", {type:"touchStart", touchPoints:[hit]});
    await cdp.send("Input.dispatchTouchEvent", {type:"touchMove", touchPoints:[{x:hit.x, y:hit.y + 40}]});
    await cdp.send("Input.dispatchTouchEvent", {type:"touchEnd", touchPoints:[]});
    await cdp.detach();
  } else {
    await page.mouse.move(hit.x, hit.y);
    await page.mouse.down();
    await page.mouse.move(hit.x, hit.y + 40, {steps:4});
    await page.mouse.up();
  }
}

async function resting(page) {
  const appliance = page.locator("#civic-instrument");
  assert.equal(await appliance.getAttribute("data-occasion"), "at-rest");
  assert.equal(await appliance.getAttribute("data-holding"), null);
  assert.equal(await appliance.getAttribute("data-material-turn"), "0");
  assert.equal(await page.locator("#diorama-stage-apron").getAttribute("data-posture"), "RE-CLASPING");
  assert.equal(await page.locator("#responsive-stage, #diorama-table, #ordinary-string, #ordinary-understage, #diorama-cards, #diorama-cabinet, #diorama-board-developed").count(), 0);
  assert.equal(await page.locator("#civic-aperture :is(form,button,input,textarea):not(#computatorium-aboard)").count(), 0);
}

try {
  for (const [width,height] of [[1180,920],[390,844],[844,390]]) {
    const touch = width !== 1180;
    const context = await browser.newContext({viewport:{width,height}, isMobile:touch, hasTouch:touch});
    try {
      const page = await context.newPage();
      const errors = [];
      page.on("pageerror", error => errors.push(error.message));
      assert.equal((await page.goto(url)).status(), 200);
      assert.equal(page.url(), url);
      await page.locator(".phx-connected #civic-instrument").waitFor();
      assert.equal(await page.locator("#civic-instrument").getAttribute("data-build"), build);
      assert.equal(await page.locator("#civic-instrument").getAttribute("data-readying"), "READYINGMENTING");
      assert.match(await page.locator("#shellhouse-opening-standing").textContent(), /AT REST · RE-CLASPING/);
      await resting(page);

      const boundaries = await page.locator(".shellhouse").evaluate(root => {
        const box = id => root.querySelector("#" + id).getBoundingClientRect();
        const staging = box("situationing-staging");
        const aperture = box("civic-aperture");
        const waistband = box("shellhouse-waistband");
        const ground = box("shellhouse-groundward");
        return [staging, aperture, waistband, ground].map(({top,bottom,width}) => ({top,bottom,width}));
      });
      const [staging, aperture, waistband, ground] = boundaries;
      assert.ok(boundaries.every(region => region.width > 0));
      assert.ok(staging.top <= aperture.top && aperture.bottom <= waistband.top);
      assert.ok(waistband.bottom <= ground.top);

      const perch = page.locator("#shellhouse-perch");
      assert.match(await perch.getAttribute("data-readying-pocket"), /rooming:pretend/);
      const squares = page.locator("#diorama-stage-apron .shellhouse-motor-squares button");
      assert.equal(await squares.count(), 4);
      const wedges = await page.locator("#sheet-waistband [data-posture]").evaluateAll(elements =>
        [...new Set(elements.map(el => el.dataset.posture))]);
      assert.deepEqual(wedges, ["RE-CLASPING", "UN-CLASPING", "COMMON ONWARD"]);
      for (const [index, name] of ["RE-CLASPING", "UN-CLASPING", "RE-STEP", "Reciprocal Bearing"].entries()) {
        const square = squares.nth(index);
        assert.ok((await square.textContent()).includes(name));
        assert.ok(JSON.parse(await square.getAttribute("data-world")).length >= 4);
        await square.press("Enter");
        await page.locator(`#sheet-globe-panel-${index}[aria-pressed="true"]`).waitFor();
        await resting(page);
      }

      const tab = page.locator("#shellhouse-here-tab");
      const groundAnchor = await tab.getAttribute("data-ground");
      const bar = await tab.getAttribute("data-bar");
      await pull(tab, page, context, touch);
      await page.locator('#shellhouse-here-tab[aria-expanded="true"]').waitFor();
      assert.equal(Number(await tab.getAttribute("data-angle")), -inherited.pivot.upper.step);
      assert.equal(await tab.getAttribute("data-ground"), groundAnchor);
      assert.equal(await tab.getAttribute("data-bar"), bar);
      await page.waitForFunction(() => document.activeElement?.id === "groundward-return");

      const returnDoor = page.locator("#shellhouse-cylinder #groundward-return");
      await returnDoor.press("Enter");
      await page.locator("#shellhouse-cylinder #steward-credentials").waitFor();
      await resting(page);
      await page.locator("#profile_name").press("Escape");
      await page.locator("#steward-credentials").waitFor({state:"hidden"});

      await page.goto(url + "?toy_box=1");
      await page.locator(".phx-connected #civic-instrument").waitFor();
      assert.equal(await page.locator("#toy-box-opening, #human-machine, #machine-viewer").count(), 0);
      await resting(page);
      assert.equal((await context.request.get(url + "/engineering/eighteenth")).status(), 404);
      assert.equal((await context.request.get(url + "/engineering/history")).status(), 404);
      assert.deepEqual(errors, []);
      console.log(`AT REST ${width}×${height} · RE-CLASPING, zero TURN, no locality, native HERE pull and Groundward access.`);
    } finally {
      await context.close();
    }
  }
} finally {
  await browser.close();
}
