import assert from "node:assert/strict";
import {readFile, writeFile} from "node:fs/promises";

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const base = process.env.PSM_BROWSER_MACHINE_URL;
const build = process.env.EIGHTEENTH_EXPECT_BUILD;
const phase = process.argv[2];
const witness = process.env.PSM_CABINET_WITNESS_DIR;
assert.equal(base, "http://127.0.0.1:4340/machine");
assert.match(build, /^[a-f0-9]{40}$/);
assert.ok(["prepare", "recover"].includes(phase) && witness);

const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM, args: ["--no-sandbox"]});

async function connected(page, route = "") {
  assert.equal((await page.goto(base + route)).status(), 200);
  await page.waitForFunction(() => window.liveSocket?.isConnected());
  assert.equal(await page.locator("#civic-instrument").getAttribute("data-build"), build);
}

async function openCabinet(page) {
  await page.locator("#diorama-cabinet").click();
  await page.locator("#diorama-cabinet-register").waitFor();
}

try {
  for (const [width, height] of [[1180, 920], [390, 844], [844, 390]]) {
    const suffix = `${width}x${height}`;
    const stateFile = `${witness}/${suffix}.session.json`;
    const recordFile = `${witness}/${suffix}.record.json`;
    const options = {viewport: {width, height}, isMobile: width !== 1180, hasTouch: width !== 1180};
    if (phase === "recover") options.storageState = JSON.parse(await readFile(stateFile, "utf8"));
    const context = await browser.newContext(options);
    const page = await context.newPage();
    const errors = [];
    page.on("pageerror", error => errors.push(error.message));
    try {
      await connected(page);
      if (phase === "prepare") {
        const glass = page.locator("#civic-glass");
        await glass.press("Enter");
        await page.locator("#civic-instrument[data-cob-ready=true]").waitFor();
        await glass.press("Enter");
        await page.locator('[data-responsive-door="ROOMING/01"]').press("Enter");
        await page.locator("#diorama-naming input").fill("Twenty-Second disposable cabinet");
        await page.locator("#diorama-naming button").click();
        await page.locator("#diorama-room-name").waitFor();

        await page.locator("#diorama-purchase").click();
        await page.locator("#diorama-purchase-pocket-1").click();
        await page.locator("#diorama-open-aperture").click();
        await page.locator('#diorama-purchase-reading[data-turn="1"]').waitFor();
        await page.locator("#diorama-anchored-motor > summary").click();
        await page.locator("#diorama-use-centre").click();
        await page.locator("#diorama-ready-tongue").click();
        await page.locator("#diorama-threshold-yes").click();
        await page.locator("#diorama-tongue-return").waitFor();
        await page.locator("#diorama-regarding-cross-take").click();
        await page.locator("#diorama-regarding-cross-magnify").click();
        await page.locator('#diorama-regarding-cross-standing[data-extent="FOUR"]').waitFor();
        await page.locator("#diorama-regarding-cross-release").click();
        await page.locator("#diorama-reading-close").click();

        await page.locator("#diorama-fashioning textarea").fill("G");
        await page.locator("#diorama-fashioning button").click();
        await page.locator('#diorama-furnishing-course[data-turn="1"]').waitFor();
        await openCabinet(page);
        await page.locator("#diorama-preserve-string").click();
        const file = page.locator('#diorama-cabinet-register details[data-status="verified"]');
        await file.waitFor();
        const record = {reference: await file.getAttribute("data-reference"),
          digest: await file.getAttribute("data-digest"), turn: await file.getAttribute("data-turn")};
        assert.equal(record.turn, "1");

        await page.locator("#diorama-reciprocal-holding").click();
        await page.locator('#diorama-cabinet-register[data-register="work"]').waitFor();
        await page.locator("#diorama-consent").click();
        await page.locator('#diorama-consent[aria-pressed="true"]').waitFor();
        await page.locator("#diorama-reciprocal-holding").click();
        await page.locator('#diorama-cabinet-register[data-register="personal"]').waitFor();
        await file.locator("summary").click();
        await file.getByRole("button", {name: "Sound the RESOUNDING HORN"}).click();
        await page.locator("#diorama-reciprocal-holding").click();
        await page.locator('#diorama-cabinet-register[data-register="work"]').waitFor();
        await page.locator('details[data-received-at="work"][data-status="verified"]').waitFor();

        await writeFile(stateFile, JSON.stringify(await context.storageState()), {mode: 0o600});
        await writeFile(recordFile, JSON.stringify(record), {mode: 0o600});
      } else {
        const record = JSON.parse(await readFile(recordFile, "utf8"));
        await connected(page, "/tf");
        await openCabinet(page);
        const file = page.locator('details[data-received-at="work"][data-status="verified"]');
        await file.waitFor();
        assert.equal(await file.getAttribute("data-reference"), record.reference);
        assert.equal(await file.getAttribute("data-digest"), record.digest);
        assert.equal(await file.getAttribute("data-turn"), record.turn);
        await file.locator("summary").click();
        const letter = file.getByRole("img", {name: "Authored letter G"});
        await letter.waitFor();
        assert.equal((await letter.textContent()).trim(), "G");
        assert.equal(JSON.parse(await letter.getAttribute("data-orientation")).face, "B");
        assert.equal(await page.locator("#diorama-preserve-string").count(), 0);

        const other = await browser.newContext(optionsWithoutSession(options));
        try {
          const privatePage = await other.newPage();
          await connected(privatePage);
          assert.equal(await privatePage.locator("#diorama-cabinet").count(), 0);
        } finally {
          await other.close();
        }
      }
      assert.deepEqual(errors, []);
      console.log(`Twenty-Second ${phase} ${suffix} passed.`);
    } finally {
      await context.close();
    }
  }
} finally {
  await browser.close();
}

function optionsWithoutSession({viewport, isMobile, hasTouch}) {
  return {viewport, isMobile, hasTouch};
}
