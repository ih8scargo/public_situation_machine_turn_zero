import assert from "node:assert/strict";

const { chromium } = await import(process.env.ATLAS_PLAYWRIGHT ?? "playwright");
const url = process.env.ATLAS_URL ??
  "http://127.0.0.1:4208/docs/architecture/inspectioning/one-working-machine/index.html";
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
  await click("[data-view=geometry]");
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
  await click("[data-view=geometry]");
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
  assert.match(await text("#plan-steps"), /Phoenix Accounts.*ROOMING RE-BUCKLING.*Valve/);
  await select("#plan", "arrival");
  assert.match(await text("#plan-steps"), /Reversible public YT arrival.*protected Groundward/);

  await click("[data-view=ninth]");
  await select("#entrance", "yt");
  assert.match(await text("#entrance-status"), /without an account or a guest choice/);
  const fold = await svg("#ninth-marks");
  await select("#entrance", "xt");
  await select("#room", "ROOMING B");
  assert.notEqual(await svg("#ninth-marks"), fold);
  assert.match(await text("#entrance-status"), /ROOMING B.*Authority and actual entry are still separate/);
  await select("#posture", "unclasping");
  assert.match(await text("#posture-status"), /UN-CLASPING.*PUSHING OFF.*issuing/);
  await select("#posture", "onward");
  assert.match(await text("#posture-status"), /COMMON ONWARD.*YELLOW/);
  await click("#attachment-return");
  assert.match(await text("#posture-status"), /CLASPING · Attached/);
  assert.match(await page.locator("#room").inputValue(), /ROOMING B/);

  await click("[data-view=geometry]");
  await select("#lens", "resolution");
  assert.match(await text("#magnitudes"), /2\.625.*-3\.80625.*outside native stock bounds/);
  const pinnedLine = await page.locator(".tentative[data-thing='resolution']").first().getAttribute("points");
  const neutralRay = await text("#magnitudes");
  const head = page.locator("#headYaw");
  await head.focus();
  await head.press("Home");
  assert.notEqual(await text("#magnitudes"), neutralRay);
  assert.equal(await page.locator(".tentative[data-thing='resolution']").first().getAttribute("points"), pinnedLine);

  await select("#lens", "joints");
  await select("#joint", "gallery");
  assert.match(await text("#magnitudes"), /90° phase.*45° elevation/);
  await select("#disposition", "confirmation");
  assert.match(await text("#scene-marks"), /FROM Ground.*THREE OVER ACROSS/);
  await select("#joint", "cage");
  assert.match(await text("#magnitudes"), /6, 1\.5, -3\.5.*2\.12132/);
  await select("#throughAxis", "X");
  assert.match(await text("#magnitudes"), /4\.5, 1\.5, -2.*2\.12132/);
  await select("#joint", "half");
  assert.match(await text("#magnitudes"), /1\.37 = 1\.5 \+ 0\.02 − 0\.15/);
  await select("#joint", "valve");
  await page.locator("#opening").press("End");
  assert.match(await text("#valve-readback"), /0\.025.*native pan still refuses/);
  await page.locator("#opening").press("ArrowLeft");
  assert.match(await text("#valve-readback"), /margin 0 · native/);
  await select("#piece", "2");
  assert.match(await text("#scene-marks"), /Piece of Time 2.*no inferred wake count or charge/);

  await click("[data-view=issuing-view]");
  const field = caption => page.locator("#issuance-state div").filter({hasText: caption}).locator("dd").textContent();
  const issued = await field("Held issuing address");
  const flatCenter = await field("displayed pixels");
  await page.locator("#flat-preview").click({position: {x: 25, y: 30}});
  assert.equal(await field("Held issuing address"), issued);
  await page.locator("#pointerU").press("End");
  await page.locator("#pointerV").fill("0");
  await page.locator("#draft").press("Home");
  assert.match(await field("Ordinary caret"), /offset 0.*r0/);
  await page.locator("#draft").press("End");
  await page.locator("#draft").press("X");
  assert.match(await field("Ordinary caret"), /r1/);
  assert.match(await field("Needle"), /first authored edit took up/);
  await select("#device", "phone");
  await page.locator("#flatSize").press("Home");
  assert.notEqual(await field("displayed pixels"), flatCenter);
  assert.equal(await field("Held issuing address"), issued);
  assert.match(await field("Pointing-able Thing"), /\(2, 0\)/);
  await select("#issueView", "line");
  assert.match(await text("#issue-marks"), /UN-VANISHING LINE.*R58 \/63/);
  assert.equal(await field("Held issuing address"), issued);
  await page.locator("#eligible").uncheck();
  await page.locator("#draft").press("Backspace");
  assert.match(await field("Needle"), /issuance withheld/);
  assert.match(await field("Payout, TURN and receipt"), /None/);

  await click("[data-view=custody]");
  await select("#resource", "desktop");
  assert.match(await text("#resource-readback"), /desktop resource · unavailable.*Closed comparison/);
  await click("#custody-valve");
  assert.match(await text("#resource-readback"), /Open comparison.*no transfer or charge/);
  await click("#harbor-collect");
  await click("#harbor-reopen");
  assert.match(await text("#harbor-status"), /RE-REGARDING cb:table.*signed bearing.*Harbor reference/);
  await select("#actor", "revoked");
  await click("#harbor-reopen");
  assert.match(await text("#harbor-status"), /Refused.*reference remains retained/);

  await page.setViewportSize({ width: 390, height: 844 });
  for (const view of ["custody", "issuing-view", "ninth", "geometry"]) {
    await click("[data-view=" + view + "]");
    assert.ok(await page.evaluate(() => document.documentElement.scrollWidth <= window.innerWidth));
  }
  await click("#reset");
  await click("[data-view=geometry]");
  assert.equal(await svg("#scene-marks"), medium);
  await click("[data-view=issuing-view]");
  assert.match(await field("Ordinary caret"), /offset 8.*r0/);
  assert.equal(await page.locator("#draft").inputValue(), "THIS ONE");
  assert.equal(await field("Held issuing address"), issued);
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
  console.log("Chromium passed the four views, keyboard and 390px, postures and ROOMING, Resolutioning, joints, caret/resize independence, Harbor reauthorization and exact Return.");
  console.log("No client persistence or state-changing requests. Local server allowlist and changed-source fail-closed control passed.");
} finally {
  await browser.close();
}
