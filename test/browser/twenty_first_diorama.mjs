import assert from "node:assert/strict";
import {randomUUID} from "node:crypto";

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4310/machine";
const build = process.env.EIGHTEENTH_EXPECT_BUILD;
assert.ok(build, "Supply the exact candidate being regarded.");
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox"]
});

async function connected(page) {
  await page.waitForFunction(() => window.liveSocket?.isConnected());
  assert.equal(await page.locator("#civic-instrument").getAttribute("data-build"), build);
  assert.equal(await page.locator("#civic-instrument").getAttribute("data-course"), "diorama");
}

async function touchOrClick(page, locator, touch) {
  if (touch) await locator.tap();
  else await locator.click();
}

const dragExtent = 32;
const completedDragBearing = dragExtent * .52;

async function dragCross(page, context, touch) {
  const handle = page.locator("#responsive-handle");
  await handle.scrollIntoViewIfNeeded();
  const bounds = await handle.boundingBox();
  const from = {x: Math.round(bounds.x + bounds.width / 2), y: Math.round(bounds.y + bounds.height / 2)};
  if (touch) {
    const cdp = await context.newCDPSession(page);
    await cdp.send("Input.dispatchTouchEvent", {type: "touchStart", touchPoints: [from]});
    await cdp.send("Input.dispatchTouchEvent", {
      type: "touchMove", touchPoints: [{x: from.x + dragExtent, y: from.y}]
    });
    await cdp.send("Input.dispatchTouchEvent", {type: "touchEnd", touchPoints: []});
    await cdp.detach();
  } else {
    await page.mouse.move(from.x, from.y);
    await page.mouse.down();
    await page.mouse.move(from.x + dragExtent, from.y, {steps: 4});
    await page.mouse.up();
  }
}

try {
  for (const [width, height] of [[1180, 920], [390, 844], [844, 390]]) {
    const touch = width !== 1180;
    const context = await browser.newContext({viewport: {width, height}, isMobile: touch, hasTouch: touch});
    try {
      const token = randomUUID().slice(0, 8);
      const roomName = "PRETEND ROOMING " + token;
      const inscription = "  PRETEND α " + token + "\n  verbatim String  ";
      const a = await context.newPage();
      const errors = [];
      a.on("pageerror", error => errors.push(error.message));
      assert.equal((await a.goto(entrance)).status(), 200);
      await connected(a);

      const aperture = a.locator("#civic-glass");
      const first = await aperture.boundingBox();
      assert.equal(await aperture.getAttribute("viewBox"), "0 0 600 600");
      assert.ok(Math.abs(first.width - first.height) < 1);
      await aperture.locator("#constitutional-middle").waitFor();
      assert.equal(await a.locator("#civic-instrument h1").innerText(),
        "YOUR VERY OWN SITUATIONING DOLLHOUSE THEATRE FROM HERE.");
      assert.equal(await aperture.locator("#card-letter-curvature [data-letter-cage]").count(), 25);
      assert.equal(await aperture.locator("#card-letter-curvature").getAttribute("aria-label"),
        "THE PUBLIC SITUATION MACHINE");
      assert.equal(await a.locator("#civic-instrument").getAttribute("data-holding"), null);
      assert.equal(await a.locator("#responsive-stage,#card-motor,#diorama-reading").count(), 0);

      await aperture.press("Enter");
      await a.locator("#civic-instrument[data-cob-ready=true]").waitFor();
      assert.equal(await a.locator("#responsive-stage").count(), 0);
      assert.equal(await a.locator("#civic-instrument").getAttribute("data-holding"), null);
      if (touch) await aperture.tap();
      else await aperture.press("Enter");

      await a.locator("#responsive-stage[data-locality=gallery]").waitFor();
      const gallery = await aperture.boundingBox();
      assert.ok(Math.abs(gallery.width - gallery.height) < 1);
      assert.ok(Math.abs(gallery.width - first.width) < 1);
      const holding = await a.locator("#civic-instrument").getAttribute("data-holding");
      const owner = await a.locator("#civic-aperture").getAttribute("data-custody");
      assert.ok(holding && owner);
      assert.equal(await aperture.locator("[data-responsive-door]").count(), 8);
      assert.equal(await aperture.locator("[data-sector]").count(), 8);
      const door = aperture.locator('[data-responsive-door="ROOMING/01"]');
      const jamb = await door.getAttribute("data-jamb");
      const bearings = await aperture.locator("[data-responsive-door]").evaluateAll(doors =>
        doors.map(item => item.dataset.bearing));
      assert.equal(new Set(bearings).size, 8);
      await a.locator("#responsive-cob").press("Enter");
      await a.locator("#diorama-apron-standing").waitFor();
      await a.locator("#diorama-here-standing").waitFor();
      const rectangles = await a.locator("#civic-glass,#responsive-apron,#responsive-consoling")
        .evaluateAll(extents => extents.map(extent => extent.getBoundingClientRect().width));
      assert.equal(rectangles.length, 3);
      assert.ok(rectangles.every(extent => Math.abs(extent - rectangles[0]) < 1));
      await a.locator("#diorama-reading-close").click();
      await dragCross(a, context, touch);
      await a.locator("#responsive-ray[data-origin]").waitFor();
      await a.waitForFunction(expected =>
        Math.abs(Number(document.getElementById("responsive-stage").dataset.yaw) - expected) < 1e-8,
        completedDragBearing);
      const beforeYaw = await a.locator("#responsive-stage").getAttribute("data-yaw");
      assert.notEqual(beforeYaw, "0");
      const ray = a.locator("#responsive-ray");
      assert.equal(await ray.getAttribute("data-origin"), await a.locator("#responsive-cross").getAttribute("data-center"));
      assert.equal(await a.locator("#responsive-finite-pointing").getAttribute("data-extent"), "0.5");

      const [from] = (await ray.getAttribute("points")).trim().split(/\s+/).map(pair => pair.split(",").map(Number));
      const cross = await a.locator("#responsive-cross .toy-box-cross").nth(1).getAttribute("points");
      const ends = cross.trim().split(/\s+/).map(pair => pair.split(",").map(Number));
      assert.ok(from.every((value, index) => Math.abs(value - (ends[0][index] + ends[1][index]) / 2) < .01));

      await touchOrClick(a, door.locator("polygon"), touch);
      await a.locator('#responsive-stage[data-locality="ROOMING/01"][data-phase="re-seated"]').waitFor();
      assert.equal(await door.getAttribute("data-jamb"), jamb);
      await a.locator("#diorama-room .diorama-room-wall").first().waitFor();
      await a.locator("#diorama-table polygon").waitFor();
      await a.locator("#diorama-landinging").waitFor();
      assert.equal(await a.locator('#civic-aperture #responsive-cob[data-receiving="true"]').count(), 1);
      await a.locator("#responsive-cob").press("Enter");
      assert.equal(await a.evaluate(() => document.activeElement.id), "rooming_name");
      const naming = a.locator("#shellhouse-cylinder #diorama-naming");
      await naming.locator("input").fill(roomName);
      await touchOrClick(a, naming.getByRole("button"), touch);
      await a.locator("#diorama-room-name").waitFor();
      assert.equal(await a.locator("#diorama-room-name").innerText(), roomName);

      const fashioning = a.locator("#shellhouse-cylinder #diorama-fashioning");
      assert.equal(await fashioning.locator("textarea").inputValue(), "");
      await fashioning.locator("textarea").fill(inscription);
      await touchOrClick(a, fashioning.getByRole("button"), touch);
      const material = a.locator("#diorama-table-material");
      await material.waitFor();
      assert.equal(await material.locator("p").textContent(), inscription);
      const materialId = await material.getAttribute("data-material");

      await touchOrClick(a, a.locator("#diorama-groundward"), touch);
      await a.locator("#diorama-track-stitch").waitFor();
      const track = a.locator("#shellhouse-cylinder #diorama-dirt-track");
      await touchOrClick(a, track.locator("summary"), touch);
      assert.match(await track.locator("dl").innerText(), new RegExp(materialId));
      const trackOccasion = await track.getAttribute("data-occasion");
      await touchOrClick(a, a.locator("#diorama-reading-close"), touch);

      await touchOrClick(a, a.locator("#diorama-door-comparison"), touch);
      await a.locator("#shellhouse-consoling-stand #diorama-door-reading[data-source]").waitFor();
      assert.equal(await door.getAttribute("data-jamb"), jamb);
      await touchOrClick(a, a.locator("#diorama-reading-close"), touch);

      await touchOrClick(a, a.locator("#diorama-cards"), touch);
      await a.locator("#shellhouse-consoling-stand #card-elect-2").click();
      await a.locator('#civic-aperture #card-motor-geometry[data-ordinal="2"]').waitFor();
      const face = await a.locator("#card-motor-geometry").getAttribute("data-face");
      assert.equal(await a.locator("#diorama-card-reading").getAttribute("data-face"), face);
      assert.equal(await a.locator("#card-rooming-form,#card-inscription").count(), 0);
      assert.equal(await a.locator(".toy-box-apparatus > #card-motor, #civic-instrument-reading, #reciprocal-diorama").count(), 0);
      await touchOrClick(a, a.locator("#diorama-reading-close"), touch);

      await touchOrClick(a, a.locator("#diorama-return"), touch);
      await a.locator('#responsive-stage[data-locality="gallery"]').waitFor();
      assert.equal(await a.locator("#responsive-stage").getAttribute("data-yaw"), beforeYaw);
      await door.press("Enter");
      await material.waitFor();
      assert.equal(await a.locator("#diorama-room-name").innerText(), roomName);
      assert.equal(await material.locator("p").textContent(), inscription);
      await a.reload();
      await connected(a);
      await material.waitFor();
      assert.equal(await material.getAttribute("data-material"), materialId);
      assert.equal(await a.locator("#civic-instrument").getAttribute("data-holding"), holding);
      assert.equal(await a.locator("#civic-aperture").getAttribute("data-custody"), owner);
      await a.locator("#diorama-groundward").click();
      assert.equal(await track.getAttribute("data-occasion"), trackOccasion);

      const b = await context.newPage();
      assert.equal((await b.goto(entrance + "/tf")).status(), 200);
      await connected(b);
      assert.equal(await b.locator("#civic-aperture").getAttribute("data-custody"), owner);
      await b.locator('[data-responsive-door="ROOMING/01"]').press("Enter");
      assert.equal(await b.locator("#diorama-table-material p").textContent(), inscription);
      assert.equal(await b.locator("#diorama-fashioning,#diorama-naming").count(), 0);
      await a.locator("#diorama-reading-close").click();
      await a.locator("#diorama-purchase").click();
      const purchase = a.locator("#diorama-purchase-reading");
      const zero = await purchase.getAttribute("data-zero");
      assert.equal(await purchase.getAttribute("data-turn"), "0");
      await a.locator("#diorama-purchase-pocket-1").click();
      assert.equal(await purchase.getAttribute("data-turn"), "0");
      await a.locator("#diorama-open-aperture").click();
      await a.locator('#diorama-purchase-reading[data-turn="1"]').waitFor();
      const geometry = a.locator("#civic-glass #diorama-purchase-geometry[data-wedging]");
      const firstTarget = await geometry.getAttribute("data-target");
      const reliableFrame = await geometry.locator('[data-purchase-office="here"]').getAttribute("points");
      await a.locator("#diorama-appoint-needle").click();
      await geometry.locator('[data-purchase-office="needle"]').waitFor();
      assert.equal(await geometry.getAttribute("data-needle-from"), firstTarget);
      assert.equal(await geometry.getAttribute("data-tail-width"), "0.12");
      const actualPosture = await a.locator("#diorama-stage-apron").getAttribute("data-posture");
      await a.locator("#diorama-stage-apron #sheet-globe-panel-0").click();
      await a.locator('#sheet-globe-panel-0[aria-pressed="true"]').waitFor();
      await a.locator("#sheet-globe-panel-1").click();
      await a.locator('#sheet-globe-panel-1[aria-pressed="true"]').waitFor();
      await a.locator("#sheet-globe-panel-2").click();
      await a.locator('#sheet-globe-panel-2[aria-pressed="true"]').waitFor();
      assert.equal(await a.locator("#diorama-stage-apron").getAttribute("data-posture"), actualPosture);
      assert.equal(await purchase.getAttribute("data-turn"), "1");
      await b.locator("#diorama-purchase").click();
      const opposite = b.locator("#diorama-purchase-geometry");
      assert.equal(await opposite.getAttribute("data-needle-from"), firstTarget);
      assert.notEqual(await opposite.getAttribute("data-needle-chart"), firstTarget);
      assert.equal(await b.locator("#diorama-appoint-needle").count(), 0);
      await b.locator("#sheet-globe-panel-0").click();
      await b.locator('#sheet-globe-panel-0[aria-pressed="true"]').waitFor();
      assert.equal(await opposite.getAttribute("data-needle-from"), firstTarget);
      await b.locator("#diorama-reading-close").click();
      await a.locator("#diorama-purchase-regard").click();
      assert.equal(await geometry.getAttribute("data-target"), firstTarget);
      await a.waitForFunction(before =>
        document.querySelector('[data-purchase-office="here"]').getAttribute("points") !== before,
      reliableFrame);
      const regardedFrame = await geometry.locator('[data-purchase-office="here"]').getAttribute("points");
      await a.locator("#diorama-purchase-body").click();
      await a.locator("#diorama-purchase-interpolate").click();
      assert.equal(await purchase.getAttribute("data-turn"), "1");
      assert.equal(await a.locator("#diorama-open-aperture").count(), 0);
      await a.locator("#diorama-purchase-pocket-2").click();
      assert.equal(await purchase.getAttribute("data-turn"), "1");
      await a.locator("#diorama-open-aperture").click();
      await a.locator('#diorama-purchase-reading[data-turn="2"]').waitFor();
      assert.equal(await purchase.getAttribute("data-zero"), zero);
      await a.locator('#diorama-walking[data-from-turn="1"]').waitFor({state: "attached"});
      assert.notEqual(await geometry.getAttribute("data-target"), firstTarget);
      assert.equal(await geometry.getAttribute("data-needle-from"), firstTarget);
      assert.equal(await geometry.locator('[data-purchase-office="here"]').getAttribute("points"), regardedFrame);
      for (const office of ["preceding-plane", "current-plane", "prospective-plane", "material-toward-here",
        "regarding", "projectioning", "pretendProjectioning", "groundward-human", "needle-mount"]) {
        await geometry.locator('[data-purchase-office="' + office + '"]').waitFor({state: "attached"});
      }
      assert.ok(await geometry.locator('[data-purchase-office="wedging-square"]').count() >= 5);
      await geometry.locator('[data-purchase-point="Projected Footing"]').waitFor();
      await geometry.locator('[data-purchase-office="projectioning-backward"]').waitFor();
      const heading = await a.locator(".diorama-heading").boundingBox();
      const key = await geometry.locator(".diorama-manifold-key").boundingBox();
      assert.ok(key.y + key.height <= heading.y + 1, "The Perch heading clears the protected ray key.");
      const drawing = await geometry.locator("#diorama-manifold-drawing").boundingBox();
      const reading = await a.locator("#diorama-reading").boundingBox();
      assert.ok(drawing.y + drawing.height <= reading.y,
        `The reading starts at ${reading.y}; the ${width}×${height} drawing ends at ${drawing.y + drawing.height}.`);
      await geometry.locator('[data-purchase-office="projectioning"]').waitFor();
      await geometry.locator('[data-purchase-office="here-seam"]').waitFor({state: "attached"});
      await geometry.locator('[data-purchase-office="walking"]').waitFor();
      await geometry.locator('[data-purchase-office="seventh"]').waitFor();
      await a.locator("#diorama-purchase-return").click();
      assert.equal(await purchase.getAttribute("data-turn"), "2");
      await a.locator("#diorama-reading-close").click();
      const secondText = "PRETEND via HERE " + token;
      await fashioning.locator("textarea").fill(secondText);
      await fashioning.getByRole("button").click();
      await a.locator('#diorama-furnishing-course[data-turn="2"][data-via="constitutional:HERE"]').waitFor();
      await b.locator('#diorama-furnishing-course[data-turn="2"][data-via="constitutional:HERE"]').waitFor();
      assert.equal(await b.locator("#diorama-table-material p").textContent(), secondText);
      const secondMaterial = await a.locator("#diorama-table-material").getAttribute("data-material");
      await a.locator("#diorama-purchase").click();
      assert.equal(await geometry.getAttribute("data-target-source"), secondMaterial);
      await a.locator("#diorama-purchase-pocket-1").click();
      await a.locator("#diorama-open-aperture").click();
      await a.locator('#diorama-purchase-reading[data-turn="3"]').waitFor();
      await a.locator('#diorama-walking[data-from-turn="2"]').waitFor({state: "attached"});
      assert.equal(await geometry.getAttribute("data-needle-from"), firstTarget);
      if (process.env.PSM_MANIFOLD_SCREENSHOTS) {
        await a.screenshot({path: process.env.PSM_MANIFOLD_SCREENSHOTS + "/" + width + "x" + height + ".png"});
      }
      await a.reload();
      await connected(a);
      await a.locator("#diorama-purchase").click();
      await a.locator('#diorama-purchase-reading[data-turn="3"]').waitFor();
      assert.equal(await purchase.getAttribute("data-zero"), zero);
      assert.equal(await geometry.getAttribute("data-needle-from"), firstTarget);
      assert.deepEqual(errors, []);
      console.log(`Twenty-First ${width}×${height} · quiet COB, ROUNDABOUT, Cross, ROOMING/01, naming, verbatim String, Groundward, comparison, Return, three planes, three postures, FROM custody, rays, ZERO and signed HERE passage passed`);
    } finally {
      await context.close();
    }
  }
} finally {
  await browser.close();
}
