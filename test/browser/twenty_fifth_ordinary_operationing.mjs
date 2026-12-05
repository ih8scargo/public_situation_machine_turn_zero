import assert from "node:assert/strict";
import {createHash} from "node:crypto";

const url = process.env.PSM_BROWSER_MACHINE_URL;
const build = process.env.EIGHTEENTH_EXPECT_BUILD;
assert.ok(url && build, "Set the private candidate URL and its exact checkpoint.");
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const browser = await chromium.launch({
  executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox", "--enable-unsafe-swiftshader"]
});

const id = (page, name) => page.locator("#" + name);
const click = (page, name) => id(page, name).click();
const ready = page => page.locator(".phx-connected #civic-instrument").waitFor();

async function workingStanding(page) {
  const locality = await id(page, "responsive-stage").evaluate(({dataset}) =>
    [dataset.locality, dataset.yaw, dataset.distance, dataset.tableTilt]);
  const table = await id(page, "ordinary-waist-reading").getAttribute("data-table");
  return {locality, table};
}

async function roundaboutFromGlass(page) {
  const aperture = id(page, "civic-glass");
  await aperture.scrollIntoViewIfNeeded();
  const glass = await aperture.boundingBox();
  const x = glass.x + glass.width * .12;
  const y = glass.y + glass.height * .7;
  await page.mouse.move(x, y);
  await page.mouse.down();
  await page.mouse.move(x + 45, y, {steps:5});
  await page.mouse.up();
  await page.locator('#responsive-stage:not([data-yaw="0"])').waitFor();
}

try {
  for (const [width, height] of [[1180,920], [390,844], [844,390]]) {
    const mobile = width !== 1180;
    const context = await browser.newContext({viewport:{width,height}, isMobile:mobile, hasTouch:mobile});
    try {
      const page = await context.newPage();
      const errors = [];
      page.on("pageerror", error => errors.push(error.message));
      const text = `  Ordinary ${width} × ${height} · Å\nExact authored String.  `;
      const digest = createHash("sha256").update(text).digest("hex");
      assert.equal((await page.goto(url)).status(), 200);
      await ready(page);
      assert.equal(await id(page, "civic-instrument").getAttribute("data-build"), build);
      assert.equal(await id(page, "civic-instrument").getAttribute("data-holding"), null);
      assert.equal(await id(page, "civic-instrument").getAttribute("data-readying"), "READYINGMENTING");
      assert.equal(await id(page, "civic-instrument").getAttribute("data-material-turn"), "0");
      assert.equal(await id(page, "ordinary-string").count(), 0);
      const squares = await page.locator(".shellhouse-motor-squares button").evaluateAll(elements =>
        elements.map(el => ({top:el.getBoundingClientRect().top, left:el.getBoundingClientRect().left})));
      assert.equal(squares.length, 4);
      assert.ok(squares.every((square, index) =>
        square.top === squares[0].top && (index === 0 || square.left > squares[index - 1].left)));

      if (!mobile) {
        const tab = id(page, "shellhouse-here-tab");
        const ground = await tab.getAttribute("data-ground");
        const bar = await tab.getAttribute("data-bar");
        await tab.press("Enter");
        await page.locator('#shellhouse-here-tab[aria-expanded="true"]').waitFor();
        assert.equal(await tab.getAttribute("data-ground"), ground);
        assert.equal(await tab.getAttribute("data-bar"), bar);
      }
      const glass = id(page, "civic-glass");
      await glass.press("Enter");
      await page.locator("#civic-instrument[data-cob-ready=true]").waitFor();
      await glass.press("Enter");
      await id(page, "responsive-stage").waitFor();
      if (!mobile) await roundaboutFromGlass(page);
      const door = page.locator('#responsive-stage [data-responsive-door="ROOMING/01"]');
      if (mobile) await door.tap();
      else await door.click();
      await id(page, "ordinary-string").fill(text);
      const prospective = page.locator(`#ordinary-projection[data-standing="prospective"][data-digest="${digest}"]`);
      await prospective.waitFor();
      const table = await workingStanding(page);
      assert.equal(table.locality[0], "ROOMING/01");
      const tableRegistration = JSON.parse(table.table);
      assert.deepEqual(JSON.parse(await id(page,"diorama-table").getAttribute("data-placement")), tableRegistration.table);
      assert.deepEqual(JSON.parse(await id(page,"diorama-table").getAttribute("data-world")), tableRegistration.tablePath);
      assert.equal(await page.locator("#civic-aperture form, #civic-aperture input, #civic-aperture textarea").count(), 0);
      assert.equal(await id(page, "ordinary-waist-reading").getAttribute("data-draft-digest"), digest);

      for (const square of [0,1,2,3]) {
        await click(page, "sheet-globe-panel-" + square);
        await page.locator(`#sheet-globe-panel-${square}[aria-pressed="true"]`).waitFor();
        assert.equal(await id(page, "diorama-stage-apron").getAttribute("data-posture"), "UN-CLASPING");
        assert.equal(await id(page, "ordinary-waist-reading").getAttribute("data-turn"), "0");
      }
      assert.equal(await id(page, "ordinary-re-step").count(), 0);
      await click(page, "ordinary-understage");
      const understage = page.locator(`#ordinary-understage-reading[data-draft-digest="${digest}"][data-turn="0"]`);
      await understage.waitFor();
      assert.equal(await understage.getAttribute("data-table"), table.table);
      const proposedPlane = JSON.parse(await understage.getAttribute("data-plane"));
      assert.ok(proposedPlane.corners.length === 4);
      assert.ok(JSON.parse(await understage.getAttribute("data-pinning")).length > 0);
      assert.ok(await understage.locator("svg polyline").count() > 1);
      const retained = await id(page, "shellhouse-consoling-stand").getAttribute("data-retained-cob");
      assert.ok(retained && JSON.parse(retained).length === 3);
      await click(page, "ordinary-understage-return");
      await understage.waitFor({state:"hidden"});
      assert.deepEqual(await workingStanding(page), table);
      assert.equal(await id(page, "ordinary-string").inputValue(), text);

      await click(page, "ordinary-seat");
      await click(page, "ordinary-puff");
      await click(page, "ordinary-re-step");
      const signed = page.locator(`#ordinary-registered[data-turn="1"][data-digest="${digest}"]`);
      await signed.waitFor();
      assert.equal(await id(page, "diorama-stage-apron").getAttribute("data-posture"), "COMMON ONWARD");
      assert.deepEqual(JSON.parse(await signed.getAttribute("data-plane")), proposedPlane);
      assert.equal(await signed.getAttribute("data-table"), table.table);
      assert.equal(await id(page, "ordinary-string").inputValue(), "");
      assert.deepEqual(await workingStanding(page), table);
      await page.locator('#ordinary-projection[data-standing="registered-pretend"][data-turn="1"]').waitFor();
      assert.equal(await id(page, "ordinary-re-step").count(), 0);

      await page.reload();
      await ready(page);
      await signed.waitFor();
      assert.deepEqual(await workingStanding(page), table);
      await click(page, "diorama-cabinet");
      const file = page.locator('#diorama-cabinet-register details[data-status="verified"][data-turn="1"]');
      await file.waitFor();
      assert.equal(await file.getAttribute("data-reference") !== null, true);
      assert.equal(await file.locator("pre").textContent(), text);
      assert.equal(await id(page, "diorama-preserve-string").count(), 0);
      assert.deepEqual(errors, []);
      console.log(`Ordinary Operationing ${width}×${height} passed · exact Table, prospective Understage, qualified TURN 1 and preserved String.`);
    } finally {
      await context.close();
    }
  }
} finally {
  await browser.close();
}
