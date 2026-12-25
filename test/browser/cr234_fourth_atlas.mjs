import assert from "node:assert/strict";
import { access } from "node:fs/promises";

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM || undefined, args: ["--no-sandbox"]});
const base = process.env.PSM_FOURTH_ATLAS_URL ||
  "http://127.0.0.1:4384/docs/architecture/inspectioning/machine-atlas/fourth/index.html";
const page = await browser.newPage({viewport: {width: 1440, height: 1000}, reducedMotion: "reduce"});
const errors = [], network = [];
page.on("pageerror", error => errors.push(error.message));
page.on("request", request => network.push({url: request.url(), method: request.method()}));
const select = async (key, value) => {
  await page.locator(`#${key}`).selectOption(value);
  await page.waitForFunction(([key, value]) => new URLSearchParams(location.hash.slice(1)).get(key) === value, [key, value]);
};
const includes = async (selector, text) => {
  const result = page.locator(selector);
  await result.filter({hasText: text}).waitFor({state: "attached"});
  assert.match(await result.innerText(), text);
};
try {
  const response = await page.goto(base);
  assert.equal(response.status(), 200);
  await includes("h1", /One Working Machine/);
  assert.equal(await page.locator("#plates a").count(), 7);
  assert.ok(Number(await page.locator("#diagram").getAttribute("data-projected")) > 10);
  if (process.env.PSM_ATLAS_SCREENSHOT) await page.screenshot({path: process.env.PSM_ATLAS_SCREENSHOT, fullPage: true});

  const survey = await browser.newPage();
  await survey.goto(base);
  await survey.getByRole("link", {name: /Maximum EX-TENT survey/}).click();
  await survey.locator("#coverage").getByText(/166 composition objects.*8 registered Doors.*2 registered Pocketings/).waitFor();
  await survey.locator("#locality").selectOption("Purchasing crossing");
  await survey.locator("#row-heading").getByText(/Prospective Purchasings/).waitFor();
  const forward = await survey.locator("#sample").textContent();
  await survey.locator("#survey-direction").selectOption("in");
  await survey.waitForFunction(() => location.hash.includes("direction=in"));
  assert.notEqual(await survey.locator("#sample").textContent(), forward);
  await survey.locator("#step").click();
  await survey.locator("#sample").getByText(/Sample 2 \/ 2/).waitFor();
  await survey.locator("#survey-chart").selectOption("B");
  await survey.locator("#sample").getByText(/Sample 1 \/ 2 · B/).waitFor();
  const surveyLocation = survey.url();
  await survey.reload();
  assert.equal(survey.url(), surveyLocation);
  await survey.locator("#sample").getByText(/Sample 1 \/ 2 · B/).waitFor();
  await survey.locator("#locality").selectOption("RE-STEP-Wall-FOUR");
  await survey.locator("#branch-data").getByText(/Endpoint chord 1\.600000000/).waitFor();
  await survey.close();

  await page.getByRole("link", {name: /Elevation & the .13 course/}).click();
  await includes("h1", /\.13 Relationing/);
  await includes("#stages", /24.*25.*26/s);
  await page.locator("#stages a").last().click();
  await includes("#measurements", /2\.89 → 3\.02/);
  await select("owner", "b");
  await select("chart", "b");
  await select("up", "down");
  await includes("#measurements", /−135\.754391715°/);
  await select("direction", "reverse");
  await includes("#measurements", /3\.02 → 2\.89/);
  await includes("#measurements", /\+\.13/);
  await includes("#measurements", /44\.245608285°/);
  await select("mode", "real");
  await includes("#measurements", /Both outside stock/);
  await includes("#diagram-caption", /Owner B scope · chart B/);
  await page.getByRole("link", {name: /Horse Stanchion and XT→YT/}).click();
  await page.locator("#joint-detail").getByText(/owner's own PINNING/).waitFor();
  await includes("#joint-detail", /receiving YT.*selected Door/);
  await page.getByRole("link", {name: /Projected FOUR and finite stock/}).click();
  await includes("#joint-detail", /ADVERSE \/ REFUSED/);
  const bRegard = page.url();
  await page.reload();
  assert.equal(page.url(), bRegard);
  await includes("#joint-detail", /Both|miss finite height/i);
  if (process.env.PSM_ATLAS_PLATE_B_SCREENSHOT) {
    await page.screenshot({path: process.env.PSM_ATLAS_PLATE_B_SCREENSHOT, fullPage: true});
  }

  const apertureLink = page.getByRole("link", {name: /Aperture & furnishing TWIST/});
  await apertureLink.focus();
  await page.keyboard.press("Enter");
  await page.waitForFunction(() => document.activeElement?.getAttribute("aria-current") === "page" &&
    document.activeElement?.textContent.includes("Aperture"));
  await page.reload();
  await page.locator("#prior-regard").click();
  assert.equal(page.url(), bRegard);
  await page.getByRole("link", {name: /Aperture & furnishing TWIST/}).click();
  await page.getByRole("link", {name: /Prepared FT\/TF angular relation/}).click();
  await page.locator("#joint-detail").getByText(/common CENTER supplies no directed/).waitFor();
  await includes("#joint-detail", /separately parallel/);
  await page.getByRole("link", {name: /TF Electioning TOWARD and later LOCKING/}).click();
  await includes("#joint-detail", /elected Door, ordered receiving YT/);
  await page.getByRole("link", {name: /One 180° furnishing TWIST/}).click();
  await page.locator("#joint-detail").getByText(/same 90° UPPOINTING axis/).waitFor();
  await includes("#joint-detail", /two Stanchions stay fixed/);
  await includes("#joint-detail", /−\.777000515353 at \+90°.*−\.629499959604 at 180°/);
  const scale = await page.locator("#diagram").getAttribute("data-scale");
  await select("view", "overhead");
  assert.equal(await page.locator("#diagram").getAttribute("data-scale"), scale);
  await page.locator("#prior-regard").click();
  await page.getByRole("link", {name: /Screen & Consoling/}).click();
  await page.getByRole("link", {name: /Ordinary FIVE & Consoling/}).click();
  await includes("#joint-detail", /operative AFTER remains open/i);
  await includes("#plate-scope", /Furnishing BEFORE.*Receiving BEFORE.*Receiving AFTER/s);
  await select("record", "prior");
  await includes("#joint-detail", /Prior evidence view/);
  const overviewScale = Number(await page.locator("#diagram").getAttribute("data-scale"));
  await page.getByRole("link", {name: "gallery-door", exact: true}).click();
  assert.ok(page.url().includes("focus=gallery-door"));
  assert.ok(Number(await page.locator("#diagram").getAttribute("data-scale")) > overviewScale);

  await page.goto(base + "#plate=a&layer=manifold&card=9&chart=b")
  await includes("#layer-scope", /across\/9.*chart B/)
  await includes("#layer-values", /Projected residual/)
  await page.getByRole("link", {name: /Hairpin & Tail/}).click()
  await includes("#layer-scope", /across\/9/)
  await page.locator("#layer").selectOption("framing")
  await page.waitForFunction(() => location.hash.includes("layer=framing"))
  await includes("#layer-values", /24.*25.*26.*27.*28/s)
  await select("direction", "reverse")
  await includes("#layer-values", /28.*27.*26.*25.*24/s)
  await includes("#layer-values", /THREE · appointed.*ONE reserve · appointed/s)
  await page.locator("#layer").selectOption("turns")
  await page.waitForFunction(() => location.hash.includes("layer=turns"))
  assert.equal(await page.locator(".turn-cell").count(), 6)
  await includes(".turn-row:first-child", /Owner A · furnishing/)
  await select("roles", "ba")
  await includes(".turn-row:first-child", /Owner A · receiving/)
  await page.locator(".turn-row").first().getByRole("link", {name: /TURN 1.*prepared/i}).click()
  await includes("#layer-values", /No acquired TURN 1 is implied/)
  const readiness = page.url()
  await page.reload()
  assert.equal(page.url(), readiness)
  await includes("#layer-values", /Owner A · receiving · TURN 1/)
  if (process.env.PSM_ATLAS_READINESS_SCREENSHOT) {
    await page.screenshot({path: process.env.PSM_ATLAS_READINESS_SCREENSHOT, fullPage: true});
  }

  await page.goto(base + "#plate=f&layer=needles&chart=b&card=9")
  await includes("#layer-scope", /Motor Card 09.*chart B/)
  await includes("#layer-values", /ACROSS.*HERE.*0\.020000 EX-TENT/s)
  await includes("#layer-values", /actual Needle Purchasings remain YELLOW/)
  await select("direction", "reverse")
  await includes("#layer-values", /Conditional order/)
  await page.getByRole("link", {name: /Screen & Consoling/}).click()
  await includes("#layer-scope", /two filed Needle profiles/)
  await page.reload()
  await includes("#layer-values", /E-MERGING-MENTING/)
  for (const id of "abcdefg") {
    const legacy = base.replace(/index\.html$/, `plates/${id}.html`);
    const result = await page.goto(legacy);
    assert.equal(result.status(), 200);
    assert.equal(await page.locator("canvas").count(), 1);
    assert.ok(Number(await page.locator("canvas").getAttribute("data-projected")) > 4);
    assert.ok(await page.locator("article").count() >= 2);
    if (id === "d") await includes("main", /historical Reference and particular Arc stand on the same side of THIS originating Glass/);
    if (id === "e") await includes("main", /Interim Head and Interim Interim Tail/);
    if (id === "b" || id === "c") await includes("main", /Same apparatus from each HERE/);
  }

  await page.setViewportSize({width: 390, height: 844});
  await page.goto(base + "#plate=b&direction=reverse&stage=25");
  assert.equal(await page.evaluate(() => document.documentElement.scrollWidth <= window.innerWidth), true);
  await includes("#measurements", /2\.89 → 2\.76/);
  assert.deepEqual(errors, []);
  assert.ok(network.every(item => item.method === "GET" && item.url.startsWith(new URL(base).origin)));
  if (process.env.PSM_ATLAS_SCREENSHOT) await access(process.env.PSM_ATLAS_SCREENSHOT);
  console.log(JSON.stringify({plates: 7, staticPlates: 7, signedElevation: true, allFamilyManifold: true, framingStations: 5, readinessCells: 6, needleProfiles: true, sameScaleMatchedViews: true,
    exactReload: true, linkedReturn: true, priorAfterReload: true, keyboardFocus: true, nativeFocus: true, mobileWidth: 390, requests: network.length,
    readOnly: true, sameApparatusAndAxis: true, preparedAngularPhases: true, pageErrors: errors.length}));
} finally {
  await browser.close();
}
