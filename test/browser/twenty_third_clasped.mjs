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
const click = (page, selector) => page.locator(selector).click();
const read = async (file) => JSON.parse(await readFile(directory + "/" + file, "utf8"));
const digest = (text) => createHash("sha256").update(text, "utf8").digest("hex");

async function connected(page, path = "") {
  assert.equal((await page.goto(address + path)).status(), 200);
  await page.waitForFunction(() => window.liveSocket?.isConnected());
  assert.equal(await page.locator("#civic-instrument").getAttribute("data-build"), build);
  await page.locator(".phx-connected #diorama-developed-standing").waitFor();
}

async function fashion(page, material) {
  if (!await page.locator("#diorama-fashioning").count()) {
    await page.locator('#responsive-stage [data-responsive-door="ROOMING/01"]').press("Enter");
  }
  const form = page.locator("#diorama-fashioning");
  await form.locator("textarea").fill(material);
  await form.getByRole("button", {name: "Fashion"}).click();
  await page.locator("#diorama-table-material").getByText(material, {exact: true}).waitFor();
  return page.locator("#diorama-table-material").getAttribute("data-material");
}

async function files(page) {
  return page.locator('#diorama-cabinet-register details[data-status="verified"]')
    .evaluateAll(items => items.map(({dataset: d}) => ({reference: d.reference, digest: d.digest, turn: d.turn})));
}

async function cabinet(page, original, added) {
  await click(page, "#diorama-cabinet");
  const register = page.locator("#diorama-cabinet-register");
  await register.waitFor();
  if (await register.getAttribute("data-register") === "work") {
    await click(page, "#diorama-reciprocal-holding");
  }
  await page.locator('#diorama-cabinet-register[data-register="personal"]').waitFor();
  const own = await files(page);
  const originalReferences = new Set(original.map(file => file.reference));
  assert.deepEqual(own.filter(file => originalReferences.has(file.reference)), original);
  if (added) assert.deepEqual(own.filter(file => !originalReferences.has(file.reference)), added);
  await click(page, "#diorama-reciprocal-holding");
  await page.locator('#diorama-cabinet-register[data-register="work"]').waitFor();
  const work = await files(page);
  assert.equal(work.length, 1);
  await click(page, "#diorama-reciprocal-holding");
  await page.locator('#diorama-cabinet-register[data-register="personal"]').waitFor();
  await click(page, "#diorama-reading-close");
  return {own, work};
}

async function inspected(page, face, turn) {
  await page.locator('#diorama-clasped-course[data-face="' + face + '"][data-turn="' + turn + '"]').waitFor();
  await click(page, "#clasped-valve > summary");
  assert.equal(await page.locator("#clasped-valve svg:visible").count(), 4);
  assert.match(await page.locator("#clasped-valve").innerText(), /-0\.150000/);
  await click(page, "#clasped-relay > summary");
  await click(page, "#clasped-section-12 > summary");
  assert.match(await page.locator("#clasped-section-12").innerText(), /Cage mouth/);
  assert.match(await page.locator("#clasped-table").innerText(), /outside bore/);
  await click(page, "#clasped-rotation > summary");
  await click(page, "#clasped-twist-1 > summary");
  assert.match(await page.locator("#clasped-twist-1").innerText(), /leading Toe/);
  await click(page, "#clasped-rotation > summary");
  await click(page, "#clasped-relay > summary");
  await click(page, "#clasped-valve > summary");
}

try {
  for (const [width, height] of [[1180, 920], [390, 844], [844, 390]]) {
    const name = width + "x" + height;
    const original = await read("developed-" + name + ".record.json");
    const context = await browser.newContext({
      viewport: {width, height}, isMobile: width !== 1180, hasTouch: width !== 1180,
      storageState: await read("developed-" + name + ".session.json")
    });
    try {
      const a = await context.newPage();
      const errors = [];
      a.on("pageerror", error => errors.push(error.message));
      await connected(a);
      const recordPath = "clasped-" + name + ".record.json";
      if (phase === "continue") {
        const before = await cabinet(a, original);
        const one = "G";
        const id = await fashion(a, one);
        await click(a, "#diorama-clasped");
        await inspected(a, "A", 3);
        await click(a, "#clasped-stage-material");
        await a.locator("#clasped-objection").getByText(/CLASPING is required/).waitFor();
        await click(a, "#clasped-posture");
        await click(a, "#clasped-stage-material");
        const entry = a.locator("#clasped-record-3");
        await a.locator('#clasped-record-3[data-phase="STAGING FOR STANDING"]').waitFor();
        assert.equal(await entry.getAttribute("data-material"), id);
        assert.equal(await entry.getAttribute("data-digest"), digest(one));
        await click(a, "#clasped-elect");
        await click(a, "#clasped-seat");
        await click(a, "#clasped-step");
        await a.locator("#clasped-objection").getByText(/Take the Seat/).waitFor();
        await click(a, "#clasped-seat");
        await click(a, "#clasped-step");
        await a.locator('#clasped-record-3[data-phase="PROVISIONALLY PINNED"]').waitFor();

        const b = await context.newPage();
        b.on("pageerror", error => errors.push(error.message));
        await connected(b, "/tf");
        await click(b, "#diorama-clasped");
        await inspected(b, "B", 4);
        assert.equal(await b.locator("#clasped-step").count(), 0);
        assert.equal(await b.locator("#clasped-record-3").getAttribute("data-digest"), digest(one));
        await click(a, "#clasped-elect");
        await click(a, "#clasped-step");
        await a.locator("#clasped-objection").getByText(/furnish PUFFING/).waitFor();
        await click(a, "#clasped-puff");
        await click(a, "#clasped-step");
        await a.locator("#clasped-objection").getByText(/receiving Purchase Angle/).waitFor();
        const purchaseA = a.locator("#clasped-record-3 .clasped-receiving-purchase");
        const purchaseB = b.locator("#clasped-record-3 .clasped-receiving-purchase");
        assert.equal(await purchaseA.getAttribute("data-angle"), await purchaseB.getAttribute("data-angle"));
        assert.ok(Math.abs(Number(await purchaseA.getAttribute("data-angle"))) > 1);
        await click(a, "#clasped-take-purchase");
        await a.locator('#clasped-record-3 .clasped-receiving-purchase[data-adopted="true"]').waitFor();
        await click(a, "#clasped-step");
        await a.locator('#clasped-record-3[data-phase="RE-ZIPPERED"]').waitFor();
        await b.locator('#clasped-record-3[data-phase="RE-ZIPPERED"]').waitFor();
        await b.close();
        await click(a, "#diorama-reading-close");

        await click(a, "#diorama-cabinet");
        await click(a, "#diorama-preserve-string");
        await a.locator('#diorama-cabinet-register details[data-status="verified"]').nth(3).waitFor();
        await click(a, "#diorama-reading-close");

        const two = "G · the continued PRETEND String";
        const later = await fashion(a, two);
        assert.notEqual(later, id);
        await click(a, "#diorama-clasped");
        await click(a, "#clasped-stage-material");
        await a.locator('#clasped-record-5[data-phase="STAGING FOR STANDING"]').waitFor();
        assert.equal(await a.locator("#clasped-record-5").getAttribute("data-digest"), digest(two));
        for (const turn of [6, 7]) {
          await click(a, "#clasped-puff");
          await click(a, "#clasped-elect");
          if (turn === 7) await click(a, "#clasped-take-purchase");
          await click(a, "#clasped-step");
          await a.locator('#diorama-clasped-course[data-turn="' + turn + '"]').waitFor();
        }
        await a.locator('#clasped-record-5[data-phase="RE-ZIPPERED"]').waitFor();
        await click(a, "#diorama-reading-close");
        await click(a, "#diorama-cabinet");
        await click(a, "#diorama-preserve-string");
        await a.locator('#diorama-cabinet-register details[data-status="verified"]').nth(4).waitFor();
        await click(a, "#diorama-reading-close");
        const after = await cabinet(a, original);
        assert.deepEqual(after.work, before.work);
        await writeFile(directory + "/" + recordPath, JSON.stringify({
          added: after.own.filter(file => !original.some(source => source.reference === file.reference)),
          work: after.work,
          passages: [{id, digest: digest(one)}, {id: later, digest: digest(two)}]
        }), {mode: 0o600});
      } else {
        const record = await read(recordPath);
        const after = await cabinet(a, original, record.added);
        assert.deepEqual(after.work, record.work);
        await click(a, "#diorama-clasped");
        await a.locator('#diorama-clasped-course[data-turn="7"]').waitFor();
        for (const [i, turn] of [3, 5].entries()) {
          const piece = a.locator('#clasped-record-' + turn + '[data-phase="RE-ZIPPERED"]');
          assert.equal(await piece.getAttribute("data-material"), record.passages[i].id);
          assert.equal(await piece.getAttribute("data-digest"), record.passages[i].digest);
          assert.equal(await piece.locator(".clasped-receiving-purchase").getAttribute("data-adopted"), "true");
        }
      }
      assert.deepEqual(errors, []);
      console.log("Twenty-Third CLASPED " + phase + " " + name + " passed.");
    } finally {
      await context.close();
    }
  }
} finally {
  await browser.close();
}
