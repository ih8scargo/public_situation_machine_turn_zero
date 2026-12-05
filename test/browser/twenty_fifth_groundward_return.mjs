import assert from "node:assert/strict";
import {readFile} from "node:fs/promises";

const url = process.env.PSM_BROWSER_MACHINE_URL;
const witness = process.env.PSM_CABINET_WITNESS_DIR;
assert.equal(url, "http://127.0.0.1:4340/machine");
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--enable-unsafe-swiftshader"]
});

const connected = page => page.locator(".phx-connected #civic-instrument");
const click = (page, id) => page.locator("#" + id).click();
const visible = (page, id) => page.locator("#" + id).waitFor();
const snapshot = panel => panel.locator('details[data-status="verified"]').evaluateAll(items =>
  items.map(({dataset: d}) => ({reference:d.reference, digest:d.digest, turn:d.turn})));

async function cabinet(page) {
  await click(page, "diorama-cabinet");
  const panel = page.locator("#diorama-cabinet-register");
  await panel.waitFor();
  if (await panel.getAttribute("data-register") === "work") await click(page, "diorama-reciprocal-holding");
  await page.locator('#diorama-cabinet-register[data-register="personal"]').waitFor();
  return panel;
}

async function submit(page, account, passphrase) {
  await page.locator("#profile_name").fill(account.name);
  await page.locator("#profile_password").fill(passphrase);
  await Promise.all([
    page.waitForNavigation(),
    page.getByRole("button",{name:"Authenticate and Return",exact:true}).click()
  ]);
  assert.equal(page.url(), url);
  await connected(page).waitFor();
}

async function measure(page) {
  return page.locator("#steward-profile").evaluate(disclosure => {
    const frame = document.querySelector("#civic-glass").getBoundingClientRect();
    const trigger = disclosure.querySelector("summary").getBoundingClientRect();
    const panel = disclosure.querySelector("section").getBoundingClientRect();
    const mark = document.querySelector("#groundward-landinging").getBBox();
    const screen = document.querySelector("#civic-glass").getScreenCTM();
    return {
      frameTop:frame.top, frameBottom:frame.bottom, frameWidth:frame.width,
      triggerMiddle:(trigger.top + trigger.bottom) / 2,
      markMiddle:new DOMPoint(mark.x + mark.width / 2, mark.y + mark.height / 2).matrixTransform(screen).y,
      panelTop:panel.top, panelBottom:panel.bottom, panelWidth:panel.width,
      seam:frame.top + frame.height * parseFloat(disclosure.style.getPropertyValue("--return-seam-y")) / 100
    };
  });
}

try {
  for (const [width,height] of [[1180,920],[390,844],[844,390]]) {
    const name = width + "x" + height;
    const account = JSON.parse(await readFile(`${witness}/sheet-${name}.record.json`, "utf8"));
    const inherited = JSON.parse(await readFile(`${witness}/surfacings-${name}.record.json`, "utf8"));
    const context = await browser.newContext({
      viewport:{width,height}, isMobile:width !== 1180, hasTouch:width !== 1180
    });

    try {
      const page = await context.newPage();
      const errors = [];
      page.on("pageerror", error => errors.push(error.message));

      assert.equal((await page.goto(url)).status(), 200);
      await connected(page).waitFor();
      assert.equal(await connected(page).getAttribute("data-build"), process.env.EIGHTEENTH_EXPECT_BUILD);
      assert.equal(await connected(page).getAttribute("data-holding"), null);
      assert.equal(await page.locator("#civic-aperture").getAttribute("data-seat-taken"), "false");
      assert.equal(await page.locator("#civic-instrument header #steward-profile").count(), 0);
      assert.ok(await page.locator("#civic-aperture #groundward-return").isVisible());
      assert.equal(await page.locator("#steward-credentials").isVisible(), false);
      assert.equal(await page.locator("#groundward-landinging").getAttribute("data-world"), "[3,0,-3]");

      const entry = page.locator("#groundward-return");
      const closed = await measure(page);
      assert.ok(Math.abs(closed.markMiddle - closed.triggerMiddle) < 2);
      assert.ok(closed.triggerMiddle > closed.seam && closed.triggerMiddle < closed.frameBottom);
      if (width === 1180) {
        await entry.focus();
        await entry.press("Enter");
      } else {
        await entry.tap();
      }
      await visible(page, "steward-credentials");
      assert.equal(await page.locator("#steward-credentials button[value=appoint]").count(), 0);
      const opened = await measure(page);
      assert.ok(opened.panelTop > opened.seam);
      assert.ok(opened.panelBottom <= opened.frameBottom);
      assert.ok(opened.panelWidth < opened.frameWidth);
      if (width === 1180) {
        await page.waitForFunction(() => document.activeElement?.id === "profile_name");
        await page.locator("#profile_name").press("Escape");
        await page.locator("#steward-credentials").waitFor({state:"hidden"});
        await page.waitForFunction(() => document.activeElement?.id === "groundward-return");
        await entry.press("Enter");
      }
      if (width === 390) {
        await submit(page, account, "invalid fixture passphrase");
        await visible(page, "groundward-return-objection");
        assert.equal(await page.locator("#flash-error").isVisible(), false);
        assert.equal(await connected(page).getAttribute("data-holding"), null);
        assert.equal(await page.locator("#profile_password").inputValue(), "");
      }
      await submit(page, account, account.passphrase);
      await visible(page, "groundward-recovered");
      assert.equal(await page.locator("#groundward-return-surface").isVisible(), false);
      assert.ok(await connected(page).getAttribute("data-holding"));
      assert.equal(await page.locator("#civic-aperture").getAttribute("data-seat-taken"), "false");

      assert.deepEqual(await snapshot(await cabinet(page)), inherited.cabinet);
      await click(page, "diorama-theatre");
      await page.locator('#re-surfacing-table[data-turn="15"]').waitFor();
      await page.locator('#conjoint-standing[data-machine="CLASPED"][data-occupied="false"]').waitFor();
      assert.equal(await page.locator("#conjoint-standing").getAttribute("data-material"), inherited.id);
      assert.equal(await page.locator("#voice_text").inputValue(), inherited.next);
      assert.deepEqual(JSON.parse(await page.locator("#surface-prospect").getAttribute("data-acquired")), inherited.second);
      assert.deepEqual(errors, []);
      console.log(`Groundward Return ${name} passed. Surface below SEAM by ${(opened.panelTop - opened.seam).toFixed(1)} CSS px. TURN 15. Seat available.`);
    } finally {
      await context.close();
    }
  }
} finally {
  await browser.close();
}
