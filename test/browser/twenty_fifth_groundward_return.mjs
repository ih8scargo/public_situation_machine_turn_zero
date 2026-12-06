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

async function regions(page) {
  return page.locator(".shellhouse").evaluate(root => {
    const box = element => {
      const rect = element.getBoundingClientRect();
      return {top:rect.top,bottom:rect.bottom,width:rect.width};
    };
    const aperture = root.querySelector("#civic-aperture");
    const waistband = root.querySelector("#shellhouse-waistband-geometry");
    const projected = root.querySelector("#groundward-landinging");
    return {
      aperture:box(aperture), seam:box(root.querySelector("#shellhouse-seam")),
      waistband:box(waistband), ground:box(root.querySelector("#shellhouse-groundward")),
      profile:box(root.querySelector("#groundward-return-surface")),
      anchoredWaistband:!!waistband.closest("#constitutional-middle"),
      projection:projected.textContent,
      apertureInputs:root.querySelectorAll("#civic-aperture form, #civic-aperture button, #civic-aperture input, #civic-aperture [data-diorama-controls]").length,
      profileInCylinder:!!root.querySelector("#shellhouse-groundward #shellhouse-stage-apron #shellhouse-cylinder #steward-profile")
    };
  });
}

function assertOutside(layout) {
  assert.equal(layout.apertureInputs, 0);
  assert.ok(layout.profileInCylinder);
  assert.ok(layout.aperture.bottom <= layout.seam.top + 1);
  assert.ok(layout.seam.bottom <= layout.ground.top + 1);
  if (layout.anchoredWaistband) {
    assert.ok(layout.waistband.top >= layout.aperture.top - 1);
    assert.ok(layout.waistband.bottom <= layout.aperture.bottom + 1);
  } else {
    assert.ok(layout.waistband.top >= layout.seam.bottom - 1);
    assert.ok(layout.waistband.bottom <= layout.ground.top + 1);
  }
  assert.ok(layout.profile.top >= layout.ground.top);
  assert.ok(layout.profile.bottom <= layout.ground.bottom + 1);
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
      assert.ok(await page.locator("#shellhouse-cylinder #groundward-return").isVisible());
      assert.equal(await page.locator("#shellhouse-cylinder").getAttribute("data-source"), "lower-door");
      assert.equal(await page.locator("#shellhouse-cylinder").getAttribute("data-world"), "[3,0.5215,-2.6087876341103406]");
      assert.equal(await page.locator("#shellhouse-waistband-geometry").getAttribute("data-material-turn"), "0");
      assert.equal(await page.locator("#shellhouse-waistband-geometry").getAttribute("data-segmentation"), "NINTH");
      const square = page.locator("#civic-aperture #constitutional-middle #sheet-globe-panel-3");
      await square.locator("circle").click();
      await square.and(page.locator('[aria-pressed="true"]')).waitFor();
      assert.equal(await connected(page).getAttribute("data-holding"), null);
      assert.equal(await page.locator("#steward-credentials").isVisible(), false);
      assert.equal(await page.locator("#groundward-landinging").getAttribute("data-world"), "[3,0,-3]");

      const entry = page.locator("#groundward-return");
      if (width === 1180) {
        await entry.focus();
        await entry.press("Enter");
      } else {
        await entry.tap();
      }
      await visible(page, "steward-credentials");
      assert.equal(await page.locator("#steward-credentials button[value=appoint]").count(), 0);
      const opened = await regions(page);
      assert.ok(opened.anchoredWaistband);
      assertOutside(opened);
      assert.match(opened.projection, /Groundward Landinging/);
      assert.equal(opened.projection.includes(account.name), false);
      assert.equal(opened.projection.includes(account.passphrase), false);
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

      const responsive = page.locator("#responsive-stage");
      const from = await responsive.evaluate(el => ({
        yaw: el.dataset.yaw, distance: el.dataset.distance, locality: el.dataset.locality
      }));
      assert.deepEqual(await snapshot(await cabinet(page)), inherited.cabinet);
      await click(page,"diorama-reading-close");
      assert.deepEqual(await responsive.evaluate(el => ({
        yaw: el.dataset.yaw, distance: el.dataset.distance, locality: el.dataset.locality
      })),from);
      await click(page, "diorama-theatre");
      await page.locator('#re-surfacing-table[data-turn="15"]').waitFor();
      await page.locator('#conjoint-standing[data-machine="CLASPED"][data-occupied="false"]').waitFor();
      assert.equal(await page.locator("#conjoint-standing").getAttribute("data-material"), inherited.id);
      assert.equal(await page.locator("#voice_text").inputValue(), inherited.next);
      assert.deepEqual(JSON.parse(await page.locator("#surface-prospect").getAttribute("data-acquired")), inherited.second);
      const stand = page.locator('#shellhouse-consoling-stand[data-sign="theatre"]');
      const retained = await stand.getAttribute("data-retained-cob");
      assert.ok(retained);
      assert.equal(await page.locator('#civic-aperture #shellhouse-regarding-connection').getAttribute("data-sign"), "theatre");
      await click(page,"conjoint-face-B");
      await page.locator('#continuing-theatre[data-face="B"][data-turn="15"]').waitFor();
      assert.equal(await stand.getAttribute("data-retained-cob"),retained);
      await click(page,"groundward-return");
      await visible(page,"steward-authenticated");
      assertOutside(await regions(page));
      await click(page,"groundward-return-close");
      await click(page,"diorama-reading-close");
      assert.deepEqual(await responsive.evaluate(el => ({
        yaw: el.dataset.yaw, distance: el.dataset.distance, locality: el.dataset.locality
      })),from);
      assert.deepEqual(errors, []);
      console.log(`Corrective Groundward Return ${name} passed. Aperture and input disjoint by ${(opened.profile.top - opened.aperture.bottom).toFixed(1)} CSS px. TURN 15. Seat available.`);
    } finally {
      await context.close();
    }
  }
} finally {
  await browser.close();
}
