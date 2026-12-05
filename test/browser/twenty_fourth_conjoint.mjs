import assert from "node:assert/strict";
import {createHash} from "node:crypto";
import {readFile, writeFile} from "node:fs/promises";

const url = process.env.PSM_BROWSER_MACHINE_URL;
const witness = process.env.PSM_CABINET_WITNESS_DIR;
const phase = process.argv[2];
assert.equal(url, "http://127.0.0.1:4340/machine");
assert.ok(["continue", "verify"].includes(phase));
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox"]
});

async function click(page, id) {
  await page.locator("#" + id).click();
}

async function open(page, id) {
  const panel = page.locator("#" + id);
  if (!await panel.evaluate(el => el.open)) await panel.locator(":scope > summary").click();
}

async function turn(page, number, face = "A") {
  await page.locator(`#continuing-theatre[data-turn="${number}"][data-face="${face}"]`).waitFor();
}

async function standing(page, phase) {
  const field = page.locator('#conjoint-standing[data-phase="' + phase + '"]');
  await field.waitFor();
  return field;
}

async function wall(page, u, v, condition) {
  await open(page, "theatre-wall");
  const form = page.locator("#theatre-wall-form");
  await form.locator("#wall_u").fill(String(u));
  await form.locator("#wall_v").fill(String(v));
  await form.getByRole("button").click();
  const election = page.locator('#theatre-wall-election[data-address="' + JSON.stringify([u, v]) + '"]');
  await election.waitFor();
  const rule = page.locator("#theatre-logic-form");
  await rule.locator("#logic_condition").selectOption(condition);
  await rule.getByRole("button").click();
  return JSON.parse(await election.getAttribute("data-needle"));
}

async function cabinet(page) {
  await click(page, "diorama-cabinet");
  const panel = page.locator("#diorama-cabinet-register");
  await panel.waitFor();
  if (await panel.getAttribute("data-register") === "work") await click(page, "diorama-reciprocal-holding");
  await page.locator('#diorama-cabinet-register[data-register="personal"]').waitFor();
  return panel;
}

const snapshot = panel => panel.locator('details[data-status="verified"]').evaluateAll(items =>
  items.map(({dataset: d}) => ({reference: d.reference, digest: d.digest, turn: d.turn})));

async function authenticate(page, account) {
  assert.equal((await page.goto(url)).status(), 200);
  await page.locator(".phx-connected #civic-instrument").waitFor();
  await open(page, "steward-profile");
  await page.locator("#profile_name").fill(account.name);
  await page.locator("#profile_password").fill(account.passphrase);
  await page.getByRole("button", {name: "Authenticate and Return", exact: true}).click();
  await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"});
  assert.equal(await page.locator("#civic-instrument").getAttribute("data-build"), process.env.EIGHTEENTH_EXPECT_BUILD);
  assert.equal(await page.locator("#civic-aperture").getAttribute("data-seat-taken"), "false");
}

async function exactReadback(page, expected) {
  await open(page, "conjoint-understage");
  const entry = page.locator(`#conjoint-understage article[data-material="${expected.id}"]`);
  assert.equal(await entry.getAttribute("data-digest"), expected.digest);
  assert.equal(await entry.getByText(expected.text, {exact: true}).count(), 1);
  for (const [index, needle] of [[12, expected.first], [13, expected.second]]) {
    const row = entry.locator("#conjoint-turn-" + index);
    assert.deepEqual(JSON.parse(await row.getAttribute("data-needle")), needle);
  }
  await entry.getByRole("button", {name:"RE-Reference this confirmed String"}).click();
  await open(page, "theatre-reference");
  await page.locator(`#theatre-locked[data-reference="${expected.id}"]`).waitFor();
  await turn(page, 13);
}

try {
  for (const [width, height] of [[390, 844], [1180, 920], [844, 390]]) {
    const name = width + "x" + height;
    const account = JSON.parse(await readFile(witness + "/sheet-" + name + ".record.json", "utf8"));
    const path = witness + "/conjoint-" + name + ".record.json";
    const context = await browser.newContext({
      viewport: {width, height}, isMobile: width !== 1180, hasTouch: width !== 1180
    });

    try {
      const page = await context.newPage();
      const errors = [];
      page.on("pageerror", error => errors.push(error.message));
      await authenticate(page, account);
      if (phase === "verify") {
        const expected = JSON.parse(await readFile(path, "utf8"));
        assert.deepEqual(await snapshot(await cabinet(page)), expected.cabinet);
        await click(page, "diorama-theatre");
        await turn(page, 13);
        const machine = await standing(page, "AT REST · CONFIRMED");
        assert.equal(await machine.getAttribute("data-machine"), "CLASPED");
        assert.equal(await machine.getAttribute("data-valve"), "CLOSED");
        assert.equal(await machine.getAttribute("data-occupied"), "false");
        await exactReadback(page, expected);
        await open(page, "theatre-en-voluming");
        await page.locator('#sheet-reading[data-standing="RE-ZIPPERED"]').waitFor();
        assert.equal(await page.locator("#sheet-reading").getAttribute("data-sheet"), account.id);
      } else {
        await click(page, "diorama-theatre");
        await turn(page, 11);
        const ready = await standing(page, "AT REST");
        assert.equal(await ready.getAttribute("data-machine"), "CLASPED");
        assert.equal(await ready.getAttribute("data-occupied"), "false");
        await click(page, "theatre-take-seat");
        await page.locator('#conjoint-standing[data-occupied="true"][data-valve="CLOSED"]').waitFor();
        await click(page, "theatre-puff");
        await page.locator("#theatre-puff").waitFor({state: "hidden"});
        const text = "One continuing String THROUGH the Gallery, UP OVER ACROSS.";
        const digest = createHash("sha256").update(text).digest("hex");
        const voice = page.locator("#conjoint-voice");
        await voice.locator("#voice_text").fill(text);
        await voice.getByRole("button").click();
        const waiting = await standing(page, "STANDING FOR STAGING");
        const id = await waiting.getAttribute("data-material");
        assert.equal(await waiting.getAttribute("data-digest"), digest);
        await click(page, "theatre-stage");
        await standing(page, "STAGING FOR STANDING");
        await click(page, "theatre-present-standing");
        await standing(page, "UP FOR Regarding");
        await click(page, "sheet-globe-panel-2");
        await page.locator("#sheet-globe-panel-2.selected").waitFor();
        await turn(page, 11);
        assert.deepEqual(await page.locator("#sheet-waistband [data-posture]").evaluateAll(all =>
          [...new Set(all.map(el => el.dataset.posture))]), ["CLASPING", "UN-CLASPING", "COMING ONWARD"]);

        const first = await wall(page, 0.1, -0.07, "seated");
        const secondLook = await wall(page, 0.08, -0.04, "seated");
        assert.deepEqual(first.pin, secondLook.pin);
        assert.notDeepEqual(first.toward, secondLook.toward);
        assert.equal(secondLook.square, 2);
        await turn(page, 11);
        await click(page, "conjoint-face-B");
        await turn(page, 11, "B");
        await click(page, "theatre-nav-next");
        await page.locator('#continuing-theatre[data-turn="11"][data-face="B"][data-nav="1"]').waitFor();
        assert.equal(await page.locator("#conjoint-standing").getAttribute("data-digest"), digest);
        assert.ok(await page.locator(`[data-office="material-wedging"][data-material="${id}"]`).count());
        assert.equal(await page.locator('[data-office="little-flap"]').count(), 1);
        assert.equal(await page.locator('[data-office="gallery-wedging-way"]').count(), 1);
        assert.equal(await page.locator('[data-office="roundabout-material"]').count(), 0);
        await click(page, "conjoint-face-A");
        await turn(page, 11);
        await click(page, "theatre-re-step");
        await turn(page, 12);
        await standing(page, "QUALIFIED PRETEND RE-STEP");
        assert.equal(await page.locator("#conjoint-standing").getAttribute("data-valve"), "CLOSED");
        assert.equal(await page.locator(`[data-office="roundabout-material"][data-material="${id}"]`).count(), 1);
        await click(page, "theatre-receive");
        await page.locator("#theatre-receive").waitFor({state: "hidden"});
        await click(page, "theatre-puff");
        await page.locator("#theatre-puff").waitFor({state: "hidden"});
        const second = await wall(page, -0.06, 0.09, "purchase");
        assert.deepEqual(second.pin, secondLook.toward);
        await page.locator('#theatre-rule[data-ready="true"]').waitFor();
        await click(page, "theatre-re-step");
        await turn(page, 13);
        await standing(page, "AT REST · CONFIRMED");
        await open(page, "conjoint-framing");
        await click(page, "conjoint-regard-ninth");
        await page.locator('[data-office="ninth-reference"]').waitFor({state:"attached"});
        const framing = page.locator("#conjoint-recursion");
        assert.equal(await framing.getAttribute("data-camera"), "[6,6,-2]");
        const zero = await framing.getAttribute("data-zero");
        await click(page, "conjoint-regard-eleventh");
        await page.locator('[data-office="footing-accumulation"]').waitFor({state:"attached"});
        assert.equal(await framing.getAttribute("data-zero"), zero);
        assert.equal(await framing.getAttribute("data-completed"), "0");
        console.log((await framing.textContent()).replace(/\s+/g, " ").trim());
        const expected = {id, digest, text, first: secondLook, second};
        await exactReadback(page, expected);
        await click(page, "theatre-leave-seat");
        await page.locator('#conjoint-standing[data-occupied="false"][data-valve="CLOSED"]').waitFor();
        await click(page, "diorama-reading-close");
        const panel = await cabinet(page);
        assert.deepEqual(await snapshot(panel), account.after);
        await click(page, "diorama-preserve-string");
        await panel.locator('details[data-status="verified"]').nth(account.after.length).waitFor();
        expected.cabinet = await snapshot(panel);
        assert.deepEqual(expected.cabinet.slice(0, -1), account.after);
        await writeFile(path, JSON.stringify(expected), {mode: 0o600});
        await click(page, "diorama-reading-close");
        await open(page, "steward-profile");
        await page.getByRole("button", {name:"Relinquish this session", exact: true}).click();
        await page.locator(".phx-connected #steward-credentials").waitFor({state:"attached"});
      }
      assert.deepEqual(errors, []);
      console.log("Conjoint Diorama " + phase + " " + name + " passed.");
    } finally {
      await context.close();
    }
  }
} finally {
  await browser.close();
}
