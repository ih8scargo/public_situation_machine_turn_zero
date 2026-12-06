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
const data = async (page, tag, attr) => JSON.parse(await id(page, tag).getAttribute("data-" + attr));
const length = ([a, b]) => Math.hypot(...b.map((coordinate, i) => coordinate - a[i]));

async function alignedTurn(page, turn) {
  await page.locator(`#ordinary-waist-reading[data-turn="${turn}"] #ordinary-return-registration`).waitFor();
  const reading = await data(page, "ordinary-return-registration", "alignment");
  assert.ok(Math.abs(length(reading.xtToXt) - 6) < 1e-10);
  assert.ok(Math.abs(length(reading.xtTowardYt) - 6) < 1e-10);
  assert.ok(Math.abs(length(reading.hereFour.slice(0,2)) - 4) < 1e-10);
  assert.ok(Math.abs(length(reading.framingSix.slice(0,2)) - 6) < 1e-10);
  return reading;
}

async function furnishNext(page, text) {
  const digest = createHash("sha256").update(text).digest("hex");
  await id(page, "ordinary-string").fill(text);
  await page.locator(`#ordinary-waist-reading[data-draft-digest="${digest}"]`).waitFor();
  await click(page, "sheet-globe-panel-3");
  await click(page, "ordinary-puff");
  await click(page, "ordinary-re-step");
  return digest;
}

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
      const seven = page.locator('#responsive-stage [data-responsive-door="ROOMING/07"]');
      await seven.press("Space");
      await id(page, "centered-door-regarding").waitFor();
      const firstRegarding = await data(page, "centered-door-regarding", "registration");
      await id(page, "responsive-handle").press("ArrowRight");
      await page.waitForFunction(yaw => JSON.parse(document.getElementById("centered-door-regarding").dataset.registration).yaw !== yaw, firstRegarding.yaw);
      const turnedRegarding = await data(page, "centered-door-regarding", "registration");
      assert.equal(turnedRegarding.door, "ROOMING/07");
      assert.deepEqual(turnedRegarding.field, firstRegarding.field);
      assert.notDeepEqual(turnedRegarding.fieldImage, firstRegarding.fieldImage);
      assert.notDeepEqual(turnedRegarding.squares, firstRegarding.squares);
      assert.ok(Math.hypot(turnedRegarding.centered[0] - 300, turnedRegarding.centered[1] - 303) < 1e-10);
      assert.equal(await id(page, "civic-instrument").getAttribute("data-material-turn"), "0");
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
      const originalPlane = await data(page, "ninth-aperture-standing", "registration");
      await id(page, "groundward-aperture-plane").selectOption("nearPlane");
      await page.waitForFunction(() => JSON.parse(document.getElementById("ninth-aperture-standing").dataset.registration).datum === "nearPlane");
      const nearPlane = await data(page,"ninth-aperture-standing","registration");
      assert.notEqual(nearPlane.seatedDistance, originalPlane.seatedDistance);
      assert.equal(nearPlane.apertureBearing, originalPlane.apertureBearing);
      assert.deepEqual(nearPlane.seat, originalPlane.seat);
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
      await click(page, "diorama-reading-close");
      const first = await alignedTurn(page, 1);
      assert.equal(first.operation,"new-aperture");
      assert.equal(first.material.digest,digest);

      const other = await context.newPage();
      try {
        await other.goto(url + "/tf");
        await ready(other);
        await other.locator('#responsive-stage [data-responsive-door="ROOMING/01"]').press("Enter");
        const reciprocal = await alignedTurn(other, 1);
        assert.equal(reciprocal.face, "B");
        assert.deepEqual(reciprocal.material, first.material);
        assert.deepEqual(reciprocal.nativePin, first.nativePin);
        assert.deepEqual(reciprocal.tunnel, first.tunnel);

        const retainedDigest = await furnishNext(page, text + " Through the acquired tunnel.");
        const retained = await alignedTurn(page, 2);
        assert.equal(retained.material.digest, retainedDigest);
        assert.equal(retained.operation, "retained-tunnel");
        assert.deepEqual(retained.tunnel, first.tunnel);
        assert.deepEqual(retained.terminal, first.terminal);
        assert.equal((await alignedTurn(other, 2)).material.id, retained.material.id);

        await id(page,"responsive-handle").press("ArrowRight");
        const newDigest = await furnishNext(page, text + " With the changed Regarding.");
        const changed = await alignedTurn(page, 3);
        assert.equal(changed.operation, "new-aperture");
        assert.notDeepEqual(changed.tunnel, retained.tunnel);
        assert.deepEqual(changed.pin, retained.terminal);
        assert.equal(changed.material.digest, newDigest);
        assert.ok(Math.abs(changed.purchase.signedDegrees) > 1e-10);
        const opposed = await alignedTurn(other, 3);
        assert.deepEqual(opposed.material, changed.material);
        assert.deepEqual(opposed.nativePin, changed.nativePin);
        assert.notDeepEqual(opposed.pin, changed.pin);
        assert.ok(Math.abs(opposed.purchase.signedDegrees - changed.purchase.signedDegrees) < 1e-10);
        assert.deepEqual(changed.groundwardValve, opposed.groundwardValve);
        assert.equal(changed.groundwardValve.posture, "CLOSED");
        assert.equal(changed.groundwardValve.upperRouteAvailable, true);
        assert.deepEqual((await data(page,"ninth-aperture-standing","registration")).plane, nearPlane.plane);
      } finally {
        await other.close();
      }
      assert.deepEqual(errors, []);
      console.log(`Ordinary alignment ${width}×${height} passed · centered Door SEVEN, six extents, retained tunnel, changed Bearing and reciprocal A/B TURNs.`);
    } finally {
      await context.close();
    }
  }
} finally {
  await browser.close();
}
