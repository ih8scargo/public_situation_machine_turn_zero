import assert from "node:assert/strict";
import {createHash} from "node:crypto";

const url = process.env.PSM_BROWSER_MACHINE_URL;
const build = process.env.EIGHTEENTH_EXPECT_BUILD;
const visuals = process.env.PSM_CORRECTIVE_VISUALS;
assert.ok(url && build, "Supply the private ordinary entrance and exact build.");

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const browser = await chromium.launch({
  executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox", "--enable-unsafe-swiftshader"],
});

const get = (page, id) => page.locator("#" + id);
const click = (page, id) => get(page, id).click();
const read = async (page, id, key) => JSON.parse(await get(page, id).getAttribute("data-" + key));
const connected = page => page.locator(".phx-connected #civic-instrument").waitFor();
const turn = (page, index) =>
  page.locator(`#civic-instrument[data-material-turn="${index}"]`).waitFor();
const digestOf = text => createHash("sha256").update(text).digest("hex");
const heldDraft = (page, digest) =>
  page.locator(`#ordinary-waist-reading[data-draft-digest="${digest}"]`).waitFor();
const near = (a, b) => assert.ok(Math.abs(a - b) < 1e-10, `${a} differs from ${b}`);

async function swipe(page, context, touch) {
  const cross = get(page, "ordinary-swipe-cross");
  await cross.scrollIntoViewIfNeeded();
  const box = await cross.boundingBox();
  const start = {x:box.x + box.width / 2, y:box.y + box.height / 2};
  const finish = {x:start.x, y:start.y - 63};
  if (touch) {
    const cdp = await context.newCDPSession(page);
    await cdp.send("Input.dispatchTouchEvent", {type:"touchStart", touchPoints:[start]});
    await cdp.send("Input.dispatchTouchEvent", {type:"touchMove", touchPoints:[finish]});
    await cdp.send("Input.dispatchTouchEvent", {type:"touchEnd", touchPoints:[]});
    await cdp.detach();
  } else {
    await page.mouse.move(start.x, start.y);
    await page.mouse.down();
    await page.mouse.move(finish.x, finish.y, {steps:4});
    await page.mouse.up();
  }
}

async function appoint(page, count, condition, branch = "single", effect = "return") {
  await get(page, "station_count").selectOption(String(count));
  await get(page, "station_predicate").selectOption(condition);
  await get(page, "station_branch").selectOption(branch);
  await get(page, "station_effect").selectOption(effect);
  await get(page, "ordinary-station-appointment").getByRole("button").click();
  await page.waitForFunction(([count, condition, branch, effect]) => {
    const rule = JSON.parse(document.getElementById("ordinary-station-result")?.dataset.rule || "null");
    return rule?.count === count && rule?.if === condition && rule?.branch === branch && rule?.then === effect;
  }, [count, condition, branch, effect]);
  return read(page, "ordinary-station-result", "rule");
}

try {
  for (const [width,height] of [[1180,920], [390,844], [844,390]]) {
    const touch = width !== 1180;
    const context = await browser.newContext({viewport:{width,height}, isMobile:touch, hasTouch:touch});
    const page = await context.newPage();
    const failures = [];
    page.on("pageerror", error => failures.push(error.message));
    try {
      assert.equal((await page.goto(url)).status(), 200);
      await connected(page);
      await turn(page, 0);
      assert.equal(await get(page, "civic-instrument").getAttribute("data-build"), build);
      assert.equal(await get(page, "civic-instrument").getAttribute("data-holding"), null);
      assert.equal(await page.locator("#civic-rest [data-letter-cage]").count(), 25);
      const assembly = await read(page, "instrumented-surfacings", "registration");
      assert.deepEqual(assembly.world.extent, [8,8,8]);
      assert.deepEqual(assembly.intervening.extent, [3,3,3]);
      assert.deepEqual(assembly.optics.invariant_camera, [6,6,-2]);
      assert.deepEqual(assembly.optics.structural_table, [6,3,-2]);
      assert.deepEqual(assembly.optics.finished_table, [6,3.02,-2]);
      const corner = await read(page, "instrumented-surface-reading", "reading");
      near(corner.up.extent, 8);
      near(corner.out.extent, 8 * Math.sqrt(2));
      near(corner.across.extent, 0);
      assert.equal(await page.locator("#instrumented-surfacings button[id^='surface-address-']").count(), 30);
      assert.deepEqual(assembly.vertical_rail.stations.map(station => station.index), [0,1,2,3,4,5,6,7,8,9]);
      assert.deepEqual(assembly.vertical_rail.stations[2].point, [3,1.63,-3]);
      assert.deepEqual(assembly.ninth_join.perch, [4.5,8,0]);
      assert.deepEqual(assembly.ninth_join.opening, [4.5,6.5,1.5]);
      assert.deepEqual(assembly.intervening.bounds, [[4.5,0,-3.5],[7.5,3,-0.5]]);
      assert.equal(assembly.intervening.faces.length, 6);
      assert.equal(await page.locator("#at-rest-copyright p").count(), 10);
      await get(page, "instrumented-surfacings").locator(":scope > summary").click();
      const hidden = await read(page, "situated-camera", "optics");
      assert.equal(hidden.available, false);
      assert.equal(hidden.image, null);
      await click(page, "situated-camera-bar-5");
      await get(page, "situated-camera-image").waitFor();
      const available = await read(page, "situated-camera", "optics");
      assert.deepEqual(available.camera, hidden.camera);
      assert.equal(available.material, hidden.material);
      assert.ok(0 < available.aperture_parameter && available.aperture_parameter < available.tamping_parameter);
      assert.ok(available.tamping_parameter < 1);
      await click(page, "situated-camera-bar-0");
      await get(page, "situated-camera-image").waitFor({state:"detached"});
      assert.deepEqual(await read(page, "situated-camera", "optics"), hidden);
      await get(page, "instrumented-surfacings").locator(":scope > summary").click();
      await turn(page, 0);

      const standing = await read(page,"constitutional-middle","configuration");
      assert.deepEqual(standing.grounding, [3,0,-3]);
      assert.deepEqual(standing.seat, [3,1,-3]);
      assert.deepEqual(standing.central, [3,1.0999999999999999,-1]);
      assert.equal(await page.locator(".shellhouse-motor-squares").count(), 0);
      assert.equal(await page.locator("#constitutional-middle .central-election").count(), 4);
      if (visuals) await get(page, "situationing-staging").screenshot({path:`${visuals}/${width}x${height}-at-rest.png`, animations:"disabled"});
      const globe = get(page, "civic-rest-cob");
      await globe.scrollIntoViewIfNeeded();
      const hit = await globe.evaluate(group => {
        for (const path of group.querySelectorAll("polyline")) {
          const point = path.getPointAtLength(path.getTotalLength() / 2).matrixTransform(path.getScreenCTM());
          if (document.elementFromPoint(point.x, point.y)?.closest("#civic-rest-cob")) {
            return {x:point.x, y:point.y};
          }
        }
      });
      assert.ok(hit, "The native globe has a reachable touch point.");
      if (touch) await page.touchscreen.tap(hit.x, hit.y); else await page.mouse.click(hit.x, hit.y);
      await page.locator("#civic-aperture[data-seat-taken='true']").waitFor();
      await get(page, "ordinary-string").waitFor();
      assert.equal(await get(page, "ordinary-puff").count(), 0);
      const inaugural = await read(page, "ordinary-reciprocal", "reading");
      assert.equal(inaugural.bearing, 0);
      assert.match(inaugural.pocket, /01$/);
      assert.equal(await get(page, "constitutional-flat").getAttribute("data-pocket"), inaugural.pocket);
      assert.equal(await get(page, "approaching-rooming-one").isVisible(), true);
      assert.equal(await get(page, "approaching-pocketing-one").isVisible(), true);
      const beforeApproach = await get(page, "approaching-rooming-one").getAttribute("points");
      await click(page, "center-regard-near");
      await page.waitForFunction(before =>
        document.getElementById("approaching-rooming-one").getAttribute("points") !== before, beforeApproach);
      await click(page, "center-regard-away");
      await page.waitForFunction(before =>
        document.getElementById("approaching-rooming-one").getAttribute("points") === before, beforeApproach);

      await click(page, "center-regard-gallery");
      await page.locator('#responsive-stage[data-locality="gallery"]').waitFor();
      await page.locator('#responsive-stage [data-responsive-door="ROOMING/01"]').press("Enter");
      await get(page, "constitutional-flat").waitFor();
      assert.deepEqual((await read(page, "constitutional-middle", "configuration")).grounding, standing.grounding);
      await turn(page, 0);

      const text = `Synthetic measured specimen ${width} × ${height}`;
      await get(page, "ordinary-string").fill(text);
      await heldDraft(page, digestOf(text));
      const writing = await read(page, "ordinary-projection", "writing");
      writing.translation.forEach((value, axis) => near(value, [-2,0,0][axis]));
      assert.equal((await read(page,"computatorium-hip-sections","hip")).length, 3);
      if (visuals) await get(page, "situationing-staging").screenshot({path:`${visuals}/${width}x${height}-fashioning.png`, animations:"disabled"});
      await get(page, "constitutional-cross").locator("circle").click();
      await get(page, "ordinary-re-step").waitFor();
      await click(page, "ordinary-understage");
      await get(page, "ordinary-understage-reading").waitFor();
      await get(page, "transverse-regarding-station").fill("2");
      await page.waitForFunction(() =>
        JSON.parse(document.getElementById("ordinary-understage-reading")?.dataset.curvature || "null")?.degrees > 0);
      const prospective = await read(page, "ordinary-understage-reading", "curvature");
      assert.equal(prospective.antecedent, 0);
      assert.equal(prospective.lock, "from");
      assert.deepEqual(prospective.approaching[0], prospective.held);
      await click(page, "ordinary-curve-lock-toward");
      await page.waitForFunction(() =>
        JSON.parse(document.getElementById("ordinary-understage-reading").dataset.curvature).lock === "toward");
      const locked = await read(page, "ordinary-understage-reading", "curvature");
      assert.deepEqual(locked.approaching.at(-1), locked.held);
      assert.notDeepEqual(locked.approaching, prospective.approaching);
      assert.deepEqual(locked.pinning, prospective.pinning);
      assert.deepEqual(locked.returning, locked.approaching.toReversed());
      assert.equal(await get(page, "station_count").inputValue(), "2");
      assert.equal((await appoint(page, 1, "seated")).status, "satisfied");
      assert.equal((await appoint(page, 3, "purchase")).status, "unsatisfied");
      assert.equal((await appoint(page, 2, "seated", "and")).status, "unsatisfied");
      assert.equal((await appoint(page, 2, "seated", "or")).status, "satisfied");
      assert.equal((await appoint(page, 2, "seated", "through")).throughby, "withheld before presence");
      await appoint(page, 2, "seated", "or", "unbutton");
      await click(page, "ordinary-unbutton");
      await page.locator("#ordinary-understage-reading:not([data-draft-digest])").waitFor();
      await turn(page, 0);
      await click(page, "ordinary-understage-return");

      await get(page, "ordinary-string").fill(text);
      await heldDraft(page, digestOf(text));
      if (touch) {
        await get(page, "ordinary-camera-controls").locator("summary").click();
        const png = Buffer.from(
          "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+aPioAAAAASUVORK5CYII=",
          "base64"
        );
        await get(page, "ordinary-book-camera").setInputFiles({
          name:"synthetic-book.png", mimeType:"image/png", buffer:png,
        });
        assert.match(await get(page, "ordinary-book-preview").getAttribute("src"), /^blob:/);
        await click(page, "ordinary-book-appoint");
        await get(page, "ordinary-image-standing").waitFor();
        assert.equal((await read(page, "ordinary-image-standing", "image")).digest,
          createHash("sha256").update(png).digest("hex"));
        await click(page, "ordinary-book-release");
        assert.equal(await get(page, "ordinary-book-preview").getAttribute("src"), null);
        await get(page, "ordinary-camera-controls").locator("summary").click();
      }

      await click(page, "ordinary-swipe-cross");
      await get(page, "ordinary-re-step").waitFor();
      const other = await context.newPage();
      await other.goto(url + "/tf");
      await connected(other);
      await turn(other, 0);
      const draftA = await read(page, "ordinary-reciprocal", "reading");
      const draftB = await read(other, "ordinary-reciprocal", "reading");
      assert.equal(draftB.face, "B");
      assert.equal(draftA.revision, draftB.revision);
      assert.equal(draftB.acquired, null);

      await swipe(page, context, touch);
      await turn(page, 1);
      await turn(other, 1);
      assert.equal(await get(page, "ordinary-registered").getAttribute("data-digest"), digestOf(text));
      const acquiredA = await read(page, "ordinary-reciprocal", "reading");
      const acquiredB = await read(other, "ordinary-reciprocal", "reading");
      assert.deepEqual(acquiredA.acquired, acquiredB.acquired);
      assert.equal(await get(other, "flat-ninth-string").textContent().then(text => text.trim()), text);
      let previous = acquiredA.acquired;
      const bearings = [acquiredA.bearing];
      for (let index = 2; index <= 3; index++) {
        const doorBefore = await get(page, "approaching-rooming-one").getAttribute("points");
        const before = await read(page, "constitutional-middle", "configuration");
        await get(page, "responsive-handle").press("ArrowLeft");
        await page.waitForFunction(previous => {
          const reading = document.getElementById("ordinary-reciprocal")?.dataset.reading;
          return reading && JSON.parse(reading).bearing !== previous;
        }, bearings.at(-1));
        const modeled = await read(page, "constitutional-middle", "configuration");
        assert.deepEqual(modeled.grounding, before.grounding);
        assert.deepEqual(modeled.central, before.central);
        assert.notEqual(await get(page, "approaching-rooming-one").getAttribute("points"), doorBefore);
        const nextString = text + " · continuing " + index;
        await get(page, "ordinary-string").fill(nextString);
        await heldDraft(page, digestOf(nextString));
        await click(page, "ordinary-swipe-cross");
        await get(page, "ordinary-re-step").waitFor();
        const prospective = await read(page, "ordinary-reciprocal", "reading");
        await other.waitForFunction(({revision, bearing}) => {
          const json = document.getElementById("ordinary-reciprocal")?.dataset.reading;
          if (!json) return false;
          const reading = JSON.parse(json);
          return reading.revision === revision && reading.bearing === bearing;
        }, prospective);
        await swipe(page, context, touch);
        await turn(page, index);
        await turn(other, index);

        const continuedA = await read(page, "ordinary-reciprocal", "reading");
        const continuedB = await read(other, "ordinary-reciprocal", "reading");
        assert.equal(continuedA.acquired.preceding, previous.index);
        assert.deepEqual(continuedA.acquired, continuedB.acquired);
        assert.equal(await get(page, "ordinary-registered").getAttribute("data-digest"), digestOf(nextString));
        const receipt = continuedA.acquired.reciprocalSuccession;
        if (receipt.road.developed <= 1e-9) {
          assert.equal(receipt.headTail.tail.direction,null);
          assert.equal(receipt.headTail.receiving.signedTailPurchase,null);
          assert.match(receipt.headTail.receiving.finite.refusal,/no distinct terminal segment/);
          assert.equal(receipt.twoArrows.projectioning.developed,0);
          assert.equal(receipt.twoArrows.tail.held.direction.length,3);
          assert.equal(receipt.twoArrows.tail.closure.standing,"held");
          assert.equal(receipt.twoArrows.tail.reZippering.standing,"held");
        }
        assert.deepEqual(receipt.sequence, ["A", "B", "A"]);
        assert.equal(receipt.bearing, prospective.bearing);
        assert.equal(receipt.predecessor.turn, previous.index);
        assert.equal(receipt.predecessor.material, previous.reciprocalSuccession.material);
        receipt.faceA.forEach((vertex, j) => vertex.forEach((value, k) => near(value, receipt.inverseToA[j][k])));
        receipt.writing.A.forEach((value, axis) => near(value, receipt.writing.inverseToA[axis]));
        previous = continuedA.acquired;
        bearings.push(receipt.bearing);
      }

      assert.equal(new Set(bearings).size, 3);
      if (visuals) await get(other, "situationing-staging").screenshot({path:`${visuals}/${width}x${height}-reciprocal.png`, animations:"disabled"});
      await page.reload();
      await connected(page);
      await turn(page, 3);
      assert.deepEqual((await read(page, "ordinary-reciprocal", "reading")).acquired, previous);

      assert.deepEqual(failures, []);
      console.log(`${width}×${height} · exact AT REST world, globe touch, bounded Camera, signed station outcomes, reciprocal Bearings and Return`);
    } finally {
      await context.close();
    }
  }
} finally {
  await browser.close();
}
