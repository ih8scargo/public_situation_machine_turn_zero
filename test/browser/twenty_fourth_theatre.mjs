import assert from "node:assert/strict";
import {createHash} from "node:crypto";
import {readFile, writeFile} from "node:fs/promises";

const address = process.env.PSM_BROWSER_MACHINE_URL;
const directory = process.env.PSM_CABINET_WITNESS_DIR;
const build = process.env.EIGHTEENTH_EXPECT_BUILD;
const phase = process.argv[2];
assert.equal(address, "http://127.0.0.1:4340/machine");
assert.ok(["continue", "verify"].includes(phase) && directory);
assert.match(build, /^[a-f0-9]{40}$/);

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM, args: ["--no-sandbox"]});
const read = async file => JSON.parse(await readFile(directory + "/" + file, "utf8"));
const click = (page, selector) => page.locator(selector).click();
const isConnected = page => page.locator(".phx-connected #diorama-developed-standing").waitFor();
const turnOnPlate = (page, turn) => page.locator('#continuing-theatre[data-turn="' + turn + '"]').waitFor();

async function openDetail(page, id) {
  const view = page.locator("#" + id);
  if (!await view.evaluate(el => el.open)) await view.locator(":scope > summary").click();
}

async function connected(page, path = "") {
  assert.equal((await page.goto(address + path)).status(), 200);
  await isConnected(page);
  assert.equal(await page.locator("#civic-instrument").getAttribute("data-build"), build);
}

async function wall(page, u, v, fraction) {
  await openDetail(page, "theatre-wall");
  const form = page.locator("#theatre-wall-form");
  await form.locator("#wall_u").fill(u);
  await form.locator("#wall_v").fill(v);
  await form.locator("#wall_index").selectOption(fraction);
  await form.getByRole("button").click();
  await page.locator('#theatre-wall-election[data-address="' + JSON.stringify([Number(u), Number(v)]) + '"]').waitFor();
  await page.locator('#theatre-wobbling[data-standing="TOWARD"]').waitFor();
}

async function logic(page, condition, effect) {
  const form = page.locator("#theatre-logic-form");
  await form.locator("#logic_condition").selectOption(condition);
  await form.locator("#logic_effect").selectOption(effect);
  await form.getByRole("button").click();
}

async function retainedElections(page) {
  await openDetail(page, "theatre-retained-elections");
  for (const [turn, address, fraction] of [[8, [0.12, -0.08], "0.5"], [9, [-0.17, 0.1], "0.75"]]) {
    const record = page.locator("#theatre-election-turn-" + turn);
    assert.equal(await record.getAttribute("data-address"), JSON.stringify(address));
    assert.equal(await record.getAttribute("data-fraction"), fraction);
  }
}

async function cupboard(page, expectedPrevious) {
  await click(page, "#diorama-cabinet");
  const register = page.locator("#diorama-cabinet-register");
  await register.waitFor();
  const files = () => register.locator('details[data-status="verified"]').evaluateAll(items =>
    items.map(({dataset: d}) => ({reference: d.reference, digest: d.digest, turn: d.turn})));
  if (await register.getAttribute("data-register") === "work") {
    await click(page, "#diorama-reciprocal-holding");
  }
  await page.locator('#diorama-cabinet-register[data-register="personal"]').waitFor();
  const personal = await files();
  const known = new Set(expectedPrevious.map(f => f.reference));
  assert.deepEqual(personal.filter(f => known.has(f.reference)), expectedPrevious);
  await click(page, "#diorama-reciprocal-holding");
  await page.locator('#diorama-cabinet-register[data-register="work"]').waitFor();
  const work = await files();
  await click(page, "#diorama-reciprocal-holding");
  await page.locator('#diorama-cabinet-register[data-register="personal"]').waitFor();
  await click(page, "#diorama-reading-close");
  return {personal, work};
}

try {
  for (const [width, height] of [[1180, 920], [390, 844], [844, 390]]) {
    const name = width + "x" + height;
    const original = await read("developed-" + name + ".record.json");
    const clasped = await read("clasped-" + name + ".record.json");
    const expectedPrevious = [...original, ...clasped.added];
    const out = "theatre-" + name + ".record.json";
    const context = await browser.newContext({
      viewport: {width, height}, isMobile: width !== 1180, hasTouch: width !== 1180,
      storageState: await read("developed-" + name + ".session.json")
    });
    try {
      const a = await context.newPage();
      const errors = [];
      a.on("pageerror", error => errors.push(error.message));
      await connected(a);
      if (phase === "continue") {
        const custody = await cupboard(a, expectedPrevious);
        assert.deepEqual(custody.work, clasped.work);
        await click(a, "#diorama-theatre");
        await turnOnPlate(a, 7);
        assert.equal(await a.locator('#continuing-theatre [id^="theatre-station-"]').count(), 6);
        assert.equal(await a.locator("#theatre-regarding-ray").count(), 1);
        const initialChain = await a.locator("#theatre-navigation-chain").getAttribute("points");
        const station = a.locator("#continuing-theatre");
        for (let i = Number(await station.getAttribute("data-nav")); i > 0; i--) {
          await click(a, "#theatre-nav-back");
          await a.locator('#continuing-theatre[data-nav="' + (i - 1) + '"]').waitFor();
        }
        const before = await a.locator("#theatre-cob").getAttribute("data-point");
        await openDetail(a, "theatre-reference");
        await click(a, "#theatre-lock-table");
        await a.locator('#theatre-locked[data-reference="table"]').waitFor();
        for (let i = 1; i <= 5; i++) {
          await click(a, "#theatre-nav-next");
          await a.locator('#continuing-theatre[data-nav="' + i + '"][data-turn="7"]').waitFor();
        }
        assert.notEqual(await a.locator("#theatre-cob").getAttribute("data-point"), before);
        assert.equal(await a.locator("#theatre-navigation-chain").getAttribute("points"), initialChain);
        assert.equal(await a.locator("#theatre-out-reading-ray").count(), 1);
        const surface = a.locator('#continuing-theatre [data-office="table"]');
        await click(a, "#theatre-present-table");
        await a.locator('#theatre-present-table[aria-pressed="true"]').waitFor();
        const normal = await surface.getAttribute("points");
        await click(a, "#theatre-present-standing");
        await a.locator('#theatre-present-standing[aria-pressed="true"]').waitFor();
        assert.notEqual(await surface.getAttribute("points"), normal);
        await click(a, "#theatre-present-tail");
        await a.locator('#theatre-present-tail[aria-pressed="true"]').waitFor();
        await click(a, "#diorama-reading-close");
        if (await a.locator("#diorama-return").isVisible()) await click(a, "#diorama-return");
        await a.locator('#responsive-stage[data-locality="gallery"]').waitFor();
        await a.locator('[data-responsive-door="ROOMING/01"]').press("Enter");
        const inscription = "G · from the standing Surfacing";
        const form = a.locator("#diorama-fashioning");
        await form.locator("textarea").fill(inscription);
        await form.getByRole("button", {name: "Fashion"}).click();
        await a.locator("#diorama-table-material").getByText(inscription, {exact: true}).waitFor();
        const id = await a.locator("#diorama-table-material").getAttribute("data-material");
        await click(a, "#diorama-theatre");
        await a.locator('#continuing-theatre[data-nav="5"][data-turn="7"]').waitFor();
        await openDetail(a, "theatre-reference");
        assert.equal(await a.locator("#theatre-locked").getAttribute("data-reference"), "table");
        await wall(a, "0.12", "-0.08", "2");
        await click(a, "#theatre-stage");
        await click(a, "#theatre-re-step");
        await a.locator("#theatre-objection").getByText(/Lanterning Bugs/).waitFor();
        await click(a, "#theatre-puff");
        await logic(a, "seated", "footing");
        await a.locator('#theatre-rule[data-ready="true"]').waitFor();
        await click(a, "#theatre-re-step");
        await turnOnPlate(a, 8);

        const b = await context.newPage();
        b.on("pageerror", error => errors.push(error.message));
        await connected(b, "/tf");
        await click(b, "#diorama-theatre");
        await b.locator('#continuing-theatre[data-face="B"][data-turn="8"]').waitFor();
        await openDetail(b, "theatre-footing");
        assert.match(await b.locator("#theatre-purchase").innerText(), /°/);
        await openDetail(b, "theatre-material-reader");
        assert.equal(await b.locator("#theatre-material-standing").innerText(), "PROVISIONALLY PINNED");
        assert.equal(await b.locator("#theatre-re-step").count(), 0);

        await wall(a, "-0.17", "0.1", "3");
        await logic(a, "purchase", "return");
        await a.locator('#theatre-rule[data-ready="false"]').waitFor();
        await click(a, "#theatre-receive");
        await click(a, "#theatre-puff");
        await a.locator('#theatre-rule[data-ready="true"]').waitFor();
        await click(a, "#theatre-re-step");
        await turnOnPlate(a, 9);
        await turnOnPlate(b, 9);
        await retainedElections(a);
        await retainedElections(b);
        await openDetail(a, "theatre-material-reader");
        assert.equal(await a.locator("#theatre-material-standing").innerText(), "RE-ZIPPERED");
        await b.close();

        await click(a, "#diorama-reading-close");
        await click(a, "#diorama-cabinet");
        await click(a, "#diorama-preserve-string");
        await a.locator('#diorama-cabinet-register details[data-status="verified"]').nth(expectedPrevious.length).waitFor();
        await click(a, "#diorama-reading-close");
        const retained = await cupboard(a, expectedPrevious);
        assert.deepEqual(retained.work, clasped.work);
        assert.equal(retained.personal.length, expectedPrevious.length + 1);
        const materialDigest = createHash("sha256").update(inscription).digest("hex");
        await writeFile(directory + "/" + out, JSON.stringify({id, materialDigest, retained}), {mode: 0o600});
      } else {
        const saved = await read(out);
        assert.deepEqual(await cupboard(a, expectedPrevious), saved.retained);
        await click(a, "#diorama-theatre");
        await turnOnPlate(a, 9);
        await retainedElections(a);
        await openDetail(a, "theatre-reference");
        await a.locator('#theatre-locked[data-reference="table"]').waitFor();
        await openDetail(a, "theatre-groundward");
        assert.equal(await a.locator("#theatre-groundward-file").getAttribute("data-material"), saved.id);
        await openDetail(a, "theatre-material-reader");
        assert.equal(await a.locator("#theatre-material-standing").innerText(), "RE-ZIPPERED");
        await click(a, "#diorama-clasped");
        const record = a.locator('#clasped-record-7[data-phase="RE-ZIPPERED"]');
        assert.equal(await record.getAttribute("data-digest"), saved.materialDigest);
      }
      assert.deepEqual(errors, []);
      console.log("Twenty-Fourth Surfacing " + phase + " " + name + " passed.");
    } finally {
      await context.close();
    }
  }
} finally {
  await browser.close();
}
