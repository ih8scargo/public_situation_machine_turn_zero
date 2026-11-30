import assert from "node:assert/strict";

const { chromium } = await import(process.env.ATLAS_PLAYWRIGHT ?? "playwright");
const url = process.env.ATLAS_URL ??
  "http://127.0.0.1:4206/docs/architecture/inspectioning/one-working-machine/index.html";
const browser = await chromium.launch({ executablePath: process.env.CHROMIUM_PATH, headless: true });
try {
  const page = await browser.newPage({ viewport: {width: 1400, height: 1000} });
  const writes = [], errors = [];
  page.on("request", request => {
    if (request.method() !== "GET") writes.push(request.method());
  });
  page.on("pageerror", error => errors.push(error.message));
  const text = id => page.locator(id).textContent();
  const click = id => page.locator(id).click();
  const select = (id, choice) => page.locator(id).selectOption(choice);
  const svg = id => page.locator(id).innerHTML();
  const turnHead = async () => {
    const input = page.locator("#headYaw");
    await input.focus();
    await input.press("End");
  };
  assert.equal((await page.goto(url)).status(), 200);
  await page.locator("#workbench").waitFor();
  const medium = await svg("#scene-marks");
  assert.match(await text("#thing-title"), /EIGHT/);

  await select("#thing", "squares");
  assert.match(await text("#magnitudes"), /XT TO XT → XT TOWARD XT → XT TOWARD YT/);
  assert.match(await text("#magnitudes"), /5\.656854.*8\.485281/);
  await select("#thing", "eight");
  await select("#bearing", "side");
  assert.notEqual(await svg("#scene-marks"), medium);
  await select("#plane", "monitor");
  assert.equal(await page.locator("#scene-marks polygon").count(), 2); // Native face and detached CAB outline
  await click("#reset");
  assert.equal(await svg("#scene-marks"), medium);

  await select("#lens", "material");
  assert.match(await text("#station"), /R58 \/55/);
  const frameBefore = await page.locator("#scene-marks [data-thing='ribbon']").evaluateAll(nodes =>
    nodes.map(node => node.outerHTML));
  await turnHead();
  assert.deepEqual(await page.locator("#scene-marks [data-thing='ribbon']").evaluateAll(nodes =>
    nodes.map(node => node.outerHTML)), frameBefore);
  await click("#advance");
  assert.match(await text("#station"), /R58 \/56.*no TURN/);
  await click("#previous");
  assert.match(await text("#station"), /R58 \/55/);
  await select("#course", "rail");
  await page.locator("#step").press("End");
  assert.match(await text("#station"), /approach-v2\/168/);
  assert.ok(await page.locator("#advance").isDisabled());
  await click("#course-return");
  await click("#play");
  await page.waitForFunction(() => Number(document.querySelector("#step").value) > 0);
  await click("#play");
  const paused = await text("#station");
  await page.waitForTimeout(550);
  assert.equal(await text("#station"), paused);

  await select("#lens", "particular");
  assert.match(await text("#magnitudes"), /0\.006101269/);
  await select("#thing", "stock-refusal");
  assert.match(await text("#magnitudes"), /0\.025.*WITHHELD/);

  await click("[data-view=ninth]");
  const held = await svg("#ninth-marks");
  await click("#tab");
  assert.match(await text("#stage-status"), /Slit FOR ACROSS/);
  await select("#stage", "5");
  assert.match(await text("#stage-status"), /QUIET ALCOVE.*RESTFULLYINGINGLYMENTING.*Atlas preview/);
  assert.notEqual(await svg("#ninth-marks"), held);
  await select("#face", "convex");
  assert.match(await text("#ninth-marks"), /Convex.*THREE OVER ACROSS/);

  await click("[data-view=custody]");
  await select("#actor", "recipient");
  assert.match(await text("#scope-readback"), /Authorized reference.*Withheld.*private.*No receipt/);
  await select("#actor", "revoked");
  assert.match(await text("#scope-readback"), /grant withdrawn.*historical and Harbor/);
  await select("#actor", "return");
  assert.match(await text("#scope-readback"), /device B.*Retained Groundward.*No receipt/);
  await select("#plan", "profile");
  assert.match(await text("#plan-steps"), /Phoenix Accounts.*without sign-in.*Converge/);
  await select("#plan", "arrival");
  assert.match(await text("#plan-steps"), /reversible public arrival.*Protected continuity/);

  await page.setViewportSize({ width: 390, height: 844 });
  for (const view of ["custody", "ninth", "geometry"]) {
    await click("[data-view=" + view + "]");
    assert.ok(await page.evaluate(() => document.documentElement.scrollWidth <= window.innerWidth));
  }
  await click("#reset");
  assert.equal(await svg("#scene-marks"), medium);
  assert.equal(await page.evaluate(() => localStorage.length + sessionStorage.length), 0);
  assert.deepEqual(await page.context().cookies(), []);
  assert.deepEqual(writes, []);
  assert.deepEqual(errors, []);

  for (const path of ["/.git", "/.env", "/lib/public_situation_machine_turn_zero/repo.ex"]) {
    assert.equal((await page.request.get(new URL(path, url).href)).status(), 404);
  }
  await page.route("**/source-world.json", route => route.fulfill({status: 200, body: "{}"}));
  await page.reload();
  await page.waitForFunction(() => document.querySelector("#loading").textContent.includes("changed"));
  assert.ok(await page.locator("#workbench").isHidden());
  console.log("Chromium passed the three views, keyboard, 390px, independent Head/NAV, exact Return, signed refusals and inspection-only custody.");
  console.log("No client persistence or state-changing requests. Local server allowlist and changed-source fail-closed control passed.");
} finally {
  await browser.close();
}
