import assert from "node:assert/strict";
import {readFile, writeFile} from "node:fs/promises";

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const address = process.env.PSM_BROWSER_MACHINE_URL;
const build = process.env.EIGHTEENTH_EXPECT_BUILD;
const phase = process.argv[2];
const witness = process.env.PSM_CABINET_WITNESS_DIR;
assert.equal(address, "http://127.0.0.1:4340/machine");
assert.match(build, /^[a-f0-9]{40}$/);
assert.ok(["prepare", "recover"].includes(phase) && witness);

const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM, args: ["--no-sandbox"]});

async function connected(page, path = "") {
  assert.equal((await page.goto(address + path)).status(), 200);
  await page.waitForFunction(() => window.liveSocket?.isConnected());
  assert.equal(await page.locator("#civic-instrument").getAttribute("data-build"), build);
}

async function actualCabinet(page) {
  await page.locator("#diorama-cabinet").click();
  await page.locator("#diorama-cabinet-register").waitFor();
  const files = await page.locator('#diorama-cabinet-register details[data-status="verified"]')
    .evaluateAll(items => items.map(({dataset: d}) => ({reference: d.reference, digest: d.digest, turn: d.turn})));
  assert.deepEqual(files.map(f => f.turn), ["1", "2", "3"]);
  return files;
}

async function expose(page, selector) {
  const section = page.locator(selector);
  if (!await section.evaluate(element => element.open)) await section.locator(":scope > summary").click();
}

async function dragDown(page, context, handle, mobile) {
  await handle.scrollIntoViewIfNeeded();
  const bounds = await handle.boundingBox();
  const from = {x: Math.round(bounds.x + bounds.width / 2), y: Math.round(bounds.y + bounds.height / 2)};
  assert.equal(await page.evaluate(({x, y}) =>
    document.elementFromPoint(x, y)?.closest("[data-cross-handle]")?.id, from), "responsive-handle",
    "The occupied Cross handle is directly reachable from the Glass.");
  if (mobile) {
    const input = await context.newCDPSession(page);
    await input.send("Input.dispatchTouchEvent", {type: "touchStart", touchPoints: [from]});
    await input.send("Input.dispatchTouchEvent", {type: "touchMove", touchPoints: [{x: from.x, y: from.y + 42}]});
    await input.send("Input.dispatchTouchEvent", {type: "touchEnd", touchPoints: []});
    await input.detach();
  } else {
    await page.mouse.move(from.x, from.y);
    await page.mouse.down();
    await page.mouse.move(from.x, from.y + 42, {steps: 4});
    await page.mouse.up();
  }
}

async function rail(page, current, selected) {
  await page.locator("#diorama-cards").click();
  await page.locator("#diorama-understage > summary").click();
  await page.locator("#diorama-turn-shades > summary").click();
  await page.locator("#diorama-rail-turn-" + selected).click();
  await page.locator('#diorama-rail[data-inspected-turn="' + selected + '"]').waitFor();
  assert.equal(await page.locator("#diorama-rail").getAttribute("data-current-turn"), current);
  assert.equal(await page.locator(".diorama-card-shade").count(), 10);
  assert.match(await page.locator("#diorama-turn-shades").innerText(), /OVER ACROSS/);
  await page.locator("#diorama-reading-close").click();
}

try {
  for (const [width, height] of [[1180, 920], [390, 844], [844, 390]]) {
    const name = width + "x" + height;
    const stateFile = witness + "/developed-" + name + ".session.json";
    const recordFile = witness + "/developed-" + name + ".record.json";
    const options = {viewport: {width, height}, isMobile: width !== 1180, hasTouch: width !== 1180};
    if (phase === "recover") options.storageState = JSON.parse(await readFile(stateFile, "utf8"));
    const context = await browser.newContext(options);
    try {
      const a = await context.newPage();
      const errors = [];
      a.on("pageerror", error => errors.push(error.message));
      await connected(a);
      if (phase === "prepare") {
        await a.locator("#diorama-board-developed").click();
        await a.locator("#diorama-developed-standing").waitFor();
        const handle = a.locator("#responsive-handle");
        const fixed = await handle.getAttribute("cx");
        await handle.press("ArrowRight");
        await a.locator("#responsive-stage[data-yaw='18.0'],#responsive-stage[data-yaw='18']").waitFor();
        assert.equal(await handle.getAttribute("cx"), fixed);
        if (process.env.PSM_COURSE_SCREENSHOTS && width === 1180) {
          await a.screenshot({path: process.env.PSM_COURSE_SCREENSHOTS + "/before-table-turn.png"});
        }
        await dragDown(a, context, handle, width !== 1180);
        await a.waitForFunction(() => Number(document.querySelector("#responsive-stage").dataset.tableTilt) > 0);
        assert.equal(Number(await a.locator("#responsive-stage").getAttribute("data-yaw")), 18);
        await a.locator("#diorama-purchase-geometry").waitFor();
        await a.locator('#diorama-stage-gauge[data-approaching="4"]').waitFor();
        if (process.env.PSM_COURSE_SCREENSHOTS && width === 1180) {
          await a.screenshot({path: process.env.PSM_COURSE_SCREENSHOTS + "/after-table-turn.png"});
        }
        await handle.press("ArrowUp");

        await a.locator("#diorama-purchase").click();
        await a.locator("#diorama-seat[data-seat-taken=true][data-puffed=true][data-equalized=true][data-prepared=true][data-qualified='3']").waitFor();
        const opposite = await context.newPage();
        await connected(opposite, "/tf");
        await opposite.locator("#diorama-purchase").click();
        await opposite.locator("#diorama-seat[data-seat-taken=true][data-equalized=true][data-qualified='3']").waitFor();
        assert.equal(await opposite.locator("#diorama-take-seat").count(), 0);
        await opposite.locator("#diorama-reading-close").click();
        await rail(opposite, "3", "2");
        await opposite.close();

        await a.locator("#diorama-reading-close").click();
        await rail(a, "3", "1");
        const files = await actualCabinet(a);
        await expose(a, "#diorama-crew-desk");
        assert.ok(await a.locator('#diorama-custody-dirt [data-kind="trajectory"]').count() >= 3);
        assert.equal(await a.locator('#diorama-custody-dirt [data-kind="custody"]').count(), 3);
        await expose(a, "#diorama-withdrawal-toy-box");
        assert.equal(await a.locator("#diorama-withdrawal-toy-box").getAttribute("data-actual"), "false");
        await a.locator("#diorama-reciprocal-holding").click();
        await a.locator('#diorama-cabinet-register[data-register="work"]').waitFor();
        const furnished = a.locator('#diorama-cabinet-register details[data-status="verified"]');
        assert.equal(await furnished.count(), 1);
        await expose(a, "#diorama-crew-desk");
        await expose(a, "#diorama-withdrawal-toy-box");
        assert.equal(await a.locator("#diorama-withdrawal-toy-box").getAttribute("data-actual"), "false");
        assert.equal(await furnished.count(), 1);
        await a.locator("#diorama-reciprocal-holding").click();
        await a.locator('#diorama-cabinet-register[data-register="personal"]').waitFor();
        await writeFile(stateFile, JSON.stringify(await context.storageState()), {mode: 0o600});
        await writeFile(recordFile, JSON.stringify(files), {mode: 0o600});
      } else {
        await a.locator("#diorama-developed-standing").waitFor();
        assert.deepEqual(await actualCabinet(a), JSON.parse(await readFile(recordFile, "utf8")));
      }
      assert.deepEqual(errors, []);
      console.log("Twenty-Third developed " + phase + " " + name + " passed.");
    } finally {
      await context.close();
    }
  }
} finally {
  await browser.close();
}
