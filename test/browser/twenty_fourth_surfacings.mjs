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
  args: ["--no-sandbox", "--enable-unsafe-swiftshader"]
});

const click = (page, id) => page.locator("#" + id).click();
const get = async (page, id, field) => JSON.parse(await page.locator("#" + id).getAttribute(field));
const turn = (page, index) => page.locator(`#re-surfacing-table[data-turn="${index}"]`).waitFor();
const staged = page => page.locator('#re-surfacing-table[data-phase="UN-CLASPING"]').waitFor();

async function open(page, id) {
  const panel = page.locator("#" + id);
  if (!await panel.evaluate(el => el.open)) await panel.locator(":scope > summary").click();
}

async function authenticate(page, account) {
  assert.equal((await page.goto(url)).status(), 200);
  await page.locator(".phx-connected #civic-instrument").waitFor();
  await open(page, "steward-profile");
  await page.locator("#profile_name").fill(account.name);
  await page.locator("#profile_password").fill(account.passphrase);
  await page.getByRole("button", {name:"Authenticate and Return", exact:true}).click();
  await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"});
  assert.equal(await page.locator("#civic-instrument").getAttribute("data-build"), process.env.EIGHTEENTH_EXPECT_BUILD);
  assert.equal(await page.locator("#civic-aperture").getAttribute("data-seat-taken"), "false");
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
  items.map(({dataset: d}) => ({reference:d.reference, digest:d.digest, turn:d.turn})));

async function exact(page, expected) {
  await open(page, "conjoint-understage");
  const panel = page.locator(`#conjoint-understage article[data-material="${expected.id}"]`);
  assert.equal(await panel.getAttribute("data-digest"), expected.digest);
  assert.equal(await panel.getByText(expected.text, {exact:true}).count(), 1);
  for (const [i, surface] of [[14, expected.first], [15, expected.second]]) {
    const rendered = panel.locator("#conjoint-turn-" + i + " [data-surface]");
    assert.deepEqual(JSON.parse(await rendered.getAttribute("data-surface")), surface);
  }
  return panel;
}

async function choose(page, id, attr, value) {
  await click(page,id);
  await page.locator(`#re-surfacing-table[${attr}="${value}"]`).waitFor();
}

async function setOne(page, axis) {
  await page.locator("#extent_value").press("End");
  await page.locator(`.surface-extents [data-axis="${axis}"] [data-value="1.0"], .surface-extents [data-axis="${axis}"] [data-value="1"]`).waitFor();
}

async function checkView(page, name) {
  if (name === "390x844") {
    await page.locator("#surface-three [role=status]").getByText("The finite signed view is available.").waitFor();
    await page.locator("#surface-finite [data-office=wall]").first().waitFor({state:"attached"});
  } else {
    await page.locator("#surface-three [role=status]").getByText("Three.js · registered Surfacings").waitFor();
    const magnify = page.locator("#surface-three [data-surface-view]");
    await magnify.click();
    assert.equal(await magnify.getAttribute("aria-pressed"), "true");
    await magnify.click();
  }
}

try {
  for (const [width,height] of [[390,844],[1180,920],[844,390]]) {
    const name = width + "x" + height;
    const account = JSON.parse(await readFile(`${witness}/sheet-${name}.record.json`, "utf8"));
    const inherited = JSON.parse(await readFile(`${witness}/conjoint-${name}.record.json`, "utf8"));
    const path = `${witness}/surfacings-${name}.record.json`;
    const context = await browser.newContext({
      viewport:{width,height}, isMobile:width !== 1180, hasTouch:width !== 1180
    });
    if (width === 390) {
      await context.addInitScript(() => {
        const native = HTMLCanvasElement.prototype.getContext;
        HTMLCanvasElement.prototype.getContext = function(type,...args) {
          return type === "webgl2" ? null : native.call(this,type,...args);
        };
      });
    }
    try {
      const page = await context.newPage();
      const errors = [];
      page.on("pageerror", error => errors.push(error.message));
      await authenticate(page, account);
      if (phase === "verify") {
        const expected = JSON.parse(await readFile(path, "utf8"));
        assert.deepEqual(await snapshot(await cabinet(page)), expected.cabinet);
        await click(page, "diorama-theatre");
        await turn(page,15);
        await staged(page);
        assert.equal(await page.locator("#voice_text").inputValue(), expected.next);
        await exact(page,expected);
        assert.equal(await page.locator("#conjoint-standing").getAttribute("data-occupied"), "false");
        assert.equal(await page.locator("#re-surfacing-table").getAttribute("data-ninth"), expected.ninth);
      } else {
        assert.deepEqual(await snapshot(await cabinet(page)), inherited.cabinet);
        await click(page, "diorama-theatre");
        await turn(page,13);
        await page.locator('#conjoint-standing[data-machine="CLASPED"][data-occupied="false"]').waitFor();
        assert.equal(await page.locator("#conjoint-standing").getAttribute("data-material"), inherited.id);
        await checkView(page, name);
        const ninth = await page.locator("#re-surfacing-table").getAttribute("data-ninth");
        const text = "Through the fixed Table I appoint this exact String.";
        const digest = createHash("sha256").update(text).digest("hex");
        await page.locator("#voice_text").fill(text);
        await staged(page);
        await page.locator('#re-surfacing-table[data-square="2"]').waitFor();
        await turn(page,13);
        assert.equal(await page.locator("#conjoint-standing").getAttribute("data-occupied"), "false");

        await choose(page,"surface-lock-up-across","data-pair","up-across");
        await setOne(page,"out");
        await choose(page,"surface-lock-across-out","data-pair","across-out");
        await setOne(page,"up");
        await choose(page,"surface-lock-out-up","data-pair","out-up");
        await choose(page,"surface-square-3","data-square","3");
        const firstOrder = await get(page,"surface-prospect","data-prospect");
        await choose(page,"surface-order-out-up","data-order","out-up");
        const secondOrder = await get(page,"surface-prospect","data-prospect");
        assert.deepEqual(firstOrder.extents,secondOrder.extents);
        assert.deepEqual(firstOrder.tablePath.at(-1),secondOrder.tablePath.at(-1));
        assert.notDeepEqual(firstOrder.tablePath[1],secondOrder.tablePath[1]);
        assert.notDeepEqual(firstOrder.bearing,secondOrder.bearing);
        await open(page,"surface-breakpoints");
        await click(page,"surface-pivot-1");
        await page.locator('#surface-pivot-1[aria-pressed="true"]').waitFor();
        assert.equal(await page.locator("#re-surfacing-table").getAttribute("data-ninth"),ninth);
        const fixed = await get(page,"re-surfacing-table","data-frame");
        assert.deepEqual(fixed.camera,[6,6,-2]);
        assert.notDeepEqual(fixed.upper,fixed.pivot_upper);
        assert.ok(fixed.body[0][1] < fixed.seam_center[1] && fixed.seam_center[1] < fixed.chest[1]);

        await choose(page,"surface-square-4","data-square","4");
        assert.ok(await page.locator("#surface-re-step").isDisabled());
        const first = await get(page,"surface-prospect","data-prospect");
        assert.notDeepEqual(first.five,first.four);
        await click(page,"conjoint-face-B");
        await page.locator('#continuing-theatre[data-face="B"]').waitFor();
        await page.locator('#surface-finite [data-office="five-regarding"]').waitFor({state:"attached"});
        await click(page,"conjoint-face-A");
        await page.locator('#continuing-theatre[data-face="A"]').waitFor();
        await click(page,"theatre-take-seat");
        await page.locator('#conjoint-standing[data-occupied="true"]').waitFor();
        await click(page,"theatre-puff");
        await page.locator("#surface-re-step:enabled").waitFor();
        await click(page,"surface-re-step");
        await turn(page,14);
        const received = await get(page,"surface-prospect","data-acquired");
        assert.deepEqual(received.line,first.line);
        assert.deepEqual(received.four,first.four);
        assert.deepEqual(received.locks,first.locks);
        assert.equal(received.pair,"out-up");
        assert.ok(await page.locator("#surface-re-step").isDisabled());

        await click(page,"theatre-receive");
        await page.locator("#theatre-receive").waitFor({state:"hidden"});
        await click(page,"theatre-puff");
        await page.locator("#surface-re-step:enabled").waitFor();
        const successor = await get(page,"surface-prospect","data-prospect");
        assert.deepEqual(successor.reference.four.line,received.line);
        assert.deepEqual(successor.reference.pin,received.four);
        await click(page,"surface-re-step");
        await turn(page,15);
        const confirmed = await get(page,"surface-prospect","data-acquired");
        assert.deepEqual(confirmed.line,successor.line);
        const expected = {id:confirmed.material,digest,text,first:received,second:confirmed,ninth};
        const under = await exact(page,expected);
        await under.getByRole("button", {name:"RE-Reference this confirmed String"}).click();
        await open(page,"theatre-reference");
        await page.locator(`#theatre-locked[data-reference="${expected.id}"]`).waitFor();
        await under.getByRole("button", {name:"Refashion this exact String"}).click();
        await staged(page);
        assert.equal(await page.locator("#voice_text").inputValue(),text);
        expected.next = text + " A succeeding draft remains at rest.";
        await page.locator("#voice_text").fill(expected.next);
        await page.locator("#voice_text").press("Tab");
        const draftDigest = createHash("sha256").update(expected.next).digest("hex");
        await page.locator(`#re-surfacing-table[data-draft-digest="${draftDigest}"]`).waitFor();
        await turn(page,15);
        await click(page,"theatre-leave-seat");
        await page.locator('#conjoint-standing[data-occupied="false"]').waitFor();
        await click(page,"diorama-reading-close");
        const panel = await cabinet(page);
        await click(page,"diorama-preserve-string");
        await panel.locator('details[data-status="verified"]').nth(inherited.cabinet.length).waitFor();
        expected.cabinet = await snapshot(panel);
        assert.deepEqual(expected.cabinet.slice(0,-1),inherited.cabinet);
        await writeFile(path, JSON.stringify(expected), {mode:0o600});
        await click(page,"diorama-reading-close");
        await open(page,"steward-profile");
        await page.getByRole("button",{name:"Relinquish this session",exact:true}).click();
        await page.locator(".phx-connected #steward-credentials").waitFor({state:"attached"});
      }
      assert.deepEqual(errors,[]);
      console.log("Twenty-Fourth Surfacings " + phase + " " + name + " passed.");
    } finally {
      await context.close();
    }
  }
} finally {
  await browser.close();
}
