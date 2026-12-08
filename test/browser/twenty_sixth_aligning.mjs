import assert from "node:assert/strict";
import {createHash} from "node:crypto";

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--enable-unsafe-swiftshader"],
});

const entrance = process.env.PSM_BROWSER_MACHINE_URL;
const visuals = process.env.PSM_ALIGNING_VISUALS;
const near = (a, b) => assert.ok(Math.abs(a - b) < 1e-9);

try {
  for (const [width, height] of [[1180, 920], [390, 844]]) {
    const touch = width < 600;
    const context = await browser.newContext({viewport: {width, height}, isMobile: touch, hasTouch: touch});
    try {
      const page = await context.newPage();
      const id = name => page.locator("#" + name);
      const click = name => id(name).click();
      const read = async (name, attribute) => JSON.parse(await id(name).getAttribute("data-" + attribute));
      const turn = value => page.locator(`#civic-instrument[data-material-turn="${value}"]`).waitFor();
      const open = async name => {
        if (!await id(name).evaluate(element => element.open)) {
          await id(name).locator(":scope > summary").click();
        }
      };
      const furnish = async text => {
        const digest = createHash("sha256").update(text).digest("hex");
        await id("ordinary-string").fill(text);
        await page.locator(`#ordinary-waist-reading[data-draft-digest="${digest}"]`).waitFor();
      };
      const shot = async phase => {
        if (visuals) await id("situationing-staging").screenshot({
          path: `${visuals}/${width}x${height}-${phase}.png`, animations: "disabled",
        });
      };

      await page.goto(entrance);
      await page.locator(".phx-connected #civic-instrument").waitFor();
      assert.equal(await id("civic-instrument").getAttribute("data-build"), process.env.EIGHTEENTH_EXPECT_BUILD);
      const registered = await read("constitutional-middle", "configuration");
      assert.deepEqual(registered.medium_fitment.standing, ["MEDIUM CASE", "MEDIUM SHOE", "STEADY PLUS STEADY"]);
      near(registered.medium_fitment.sacralToMonitorChord, 2.533895223);
      assert.equal(await id("groundward-landinging").getByText("RE-CLASPING", {exact: true}).count(), 1);
      const initialLetters = await page.locator("#civic-rest [data-letter-cage]").evaluateAll(items => items.map(node => node.id));
      assert.equal(initialLetters.length, 25);
      assert.ok(await page.locator("#civic-rest .road-cell").evaluateAll(items =>
        items.every(node => node.querySelectorAll(".road-cell-face").length >= 6 &&
          node.querySelectorAll(".road-cell-ribbon").length === 2 && node.querySelector("text[transform]"))));
      await turn(0);
      await shot("at-rest");
      const globe = id("civic-rest-cob");
      await globe.scrollIntoViewIfNeeded();
      const hit = await globe.evaluate(group => {
        for (const path of group.querySelectorAll("polyline")) {
          const point = path.getPointAtLength(path.getTotalLength() / 2).matrixTransform(path.getScreenCTM());
          if (document.elementFromPoint(point.x, point.y)?.closest("#civic-rest-cob")) return [point.x, point.y];
        }
      });
      assert.ok(hit);
      if (touch) await page.touchscreen.tap(...hit);
      else await page.mouse.click(...hit);

      await id("ordinary-string").waitFor();
      assert.deepEqual(await page.locator("#ordinary-janusite-inscription [data-letter-address]").evaluateAll(items => items.map(node => node.dataset.letterAddress)),
        initialLetters);
      const reliableRoad = await read("ordinary-aligning", "road");
      assert.deepEqual(reliableRoad.addresses, initialLetters);
      await shot("aboard");
      const text = `Synthetic Road ${width} x ${height}`;
      await furnish(text);
      assert.deepEqual(await read("ordinary-aligning", "road"), reliableRoad);
      await click("ordinary-address-cross");
      await id("ordinary-light-ray").waitFor();
      const first = await read("ordinary-aligning", "optics");
      const authored = await read("ordinary-aligning", "fashioning");
      assert.equal(authored.access, "TWO TOWARD THREE");
      near(authored.road.interval[1] / authored.road.developed, 0.125);
      assert.equal(first.directedReceiving, true);
      assert.equal(first.monitorThrough, false);
      assert.equal(first.monitorObstruction.verified, true);
      assert.equal(first.monitorObstruction.throughAvailable, false);
      assert.notDeepEqual(first.eye.origin, first.projection.origin);
      const prospective = await read("ordinary-aligning", "fitment");
      const represented = await read("ordinary-aligning", "represented-receiver");
      assert.deepEqual(prospective.needle.point, first.target);
      near(prospective.tube.nativeSeparation, 2.259756624);
      near(prospective.tube.residual, 0);
      represented.screen.forEach((value, axis) => near(value, represented.pocket[axis]));
      near(prospective.pan.closureExtent, 0.04);
      near(prospective.pan.nativeStation24.margin, -0.15);
      assert.equal(prospective.pan.nativeStation24.occupiedPassageAvailable, false);
      assert.equal(prospective.projectedContinuationAvailable, true);
      await id("prospective-cross-grip").press("ArrowUp");
      await page.waitForFunction(() => JSON.parse(document.querySelector("#ordinary-aligning").dataset.optics).pivot === 9);
      const pivoted = await read("ordinary-aligning", "optics");
      assert.notDeepEqual(pivoted.eye.origin, first.eye.origin);
      assert.deepEqual(pivoted.projection.origin, first.projection.origin);
      assert.deepEqual(pivoted.target, first.target);

      await open("ordinary-staging-regardings");
      await click("ordinary-freeze-five");
      await id("ordinary-frozen-five").waitFor();
      const frozen = await read("ordinary-frozen-five", "registration");

      const grip = id("prospective-cross-grip");
      await grip.scrollIntoViewIfNeeded();
      const glass = await id("civic-glass").boundingBox();
      const handle = await grip.locator("circle").boundingBox();
      const x = handle.x + handle.width / 2;
      const y = handle.y + handle.height / 2;
      const end = x + glass.width / 5;
      if (touch) {
        const cdp = await context.newCDPSession(page);
        await cdp.send("Input.dispatchTouchEvent", {type: "touchStart", touchPoints: [{x, y}]});
        await cdp.send("Input.dispatchTouchEvent", {type: "touchMove", touchPoints: [{x: end, y}]});
        await cdp.send("Input.dispatchTouchEvent", {type: "touchEnd", touchPoints: []});
        await cdp.detach();
      } else {
        await page.mouse.move(x, y);
        await page.mouse.down();
        await page.mouse.move(end, y, {steps: 4});
        await page.mouse.up();
      }
      await page.locator('#constitutional-flat[data-pocket$="/02"]').waitFor();
      const second = await read("ordinary-aligning", "optics");
      assert.notDeepEqual(second.target, first.target);
      assert.deepEqual(second.projection.origin, first.projection.origin);
      assert.ok((await read("ordinary-aligning", "fashioning")).road.developed > authored.road.developed);
      const aperture = await read("ordinary-aligning", "aperture");
      await id("ordinary-finite-monitor").dispatchEvent("wheel", {deltaY: 20});
      await page.waitForFunction(value => JSON.parse(document.querySelector("#ordinary-aligning").dataset.aperture).monitor_displacement[2] !== value,
        aperture.monitor_displacement[2]);
      const displaced = await read("ordinary-aligning", "aperture");
      assert.equal(displaced.extent, aperture.extent);
      assert.equal(displaced.regarding_scale, aperture.regarding_scale);
      const displacedOptics = await read("ordinary-aligning", "optics");
      assert.notEqual(displacedOptics.monitorObstruction.datum, second.monitorObstruction.datum);
      assert.equal(displacedOptics.monitorObstruction.verified, true);

      await open("ordinary-staging-regardings");
      await click("ordinary-freeze-two");
      await id("ordinary-frozen-two").waitFor();
      assert.deepEqual(await read("ordinary-frozen-five", "registration"), frozen);
      await click("ordinary-regard-frozen-five");
      await id("ordinary-frozen-outline-vertical-rail-5").waitFor();
      assert.equal((await read("ordinary-aligning", "selected-regarding")).pocket, frozen.pocket);
      await click("ordinary-regard-frozen-two");
      await id("ordinary-frozen-outline-vertical-rail-2").waitFor();
      assert.equal(await id("ordinary-frozen-outline-vertical-rail-5").count(), 0);
      await turn(0);
      await click("ordinary-regard-current");
      await id("ordinary-string").waitFor();
      await click("ordinary-clasp-regardings");
      await page.locator('#ordinary-aligning:not([data-clasp="null"])').waitFor();
      await shot("staging");
      await click("ordinary-common-onward");
      await id("common-onward-tunnel").waitFor();
      await turn(0);
      await click("ordinary-common-onward");
      await id("ordinary-string").waitFor();

      await open("ordinary-inscription-resolution");
      const apertureBoundary = await id("ordinary-road-window").locator("polygon").getAttribute("points");
      await click("ordinary-road-aperture-footing");
      await page.locator('#ordinary-road-aperture-footing[aria-pressed="true"]').waitFor();
      assert.equal((await read("ordinary-aligning", "road-aperture")).extent, 3);
      assert.notEqual(await id("ordinary-road-window").locator("polygon").getAttribute("points"), apertureBoundary);
      await click("ordinary-road-aperture-whole");
      await page.locator('#ordinary-road-aperture-whole[aria-pressed="true"]').waitFor();
      assert.equal(await id("ordinary-road-window").locator("polygon").getAttribute("points"), apertureBoundary);
      await click("ordinary-inscription-word");
      await page.locator('#ordinary-janusite-inscription[data-scope="word"]').waitFor();
      assert.equal(await page.locator("#ordinary-janusite-inscription [data-letter-address]").count(), 3);
      await click("ordinary-inscription-interval");
      await page.locator('#ordinary-janusite-inscription[data-scope="interval"]').waitFor();
      const precise = await read("ordinary-letter-registration", "inscription");
      assert.equal(precise.divisions, 8);
      assert.equal(precise.selected.id, initialLetters[0]);
      const cage = id("ordinary-" + initialLetters[0]);
      assert.equal(await cage.locator(".road-cell-toe").count(), 2);
      assert.equal(await cage.locator(".road-cell-ribbon").count(), 2);
      assert.ok(await cage.locator(".road-cell-face").count() > 6);
      const measured = await read("ordinary-road-measures", "measures");
      assert.deepEqual(measured.cubical.bounds, [[1.5, 0, -5.5], [7.5, 6, 0.5]]);
      assert.deepEqual(measured.cob.rise, [[6, 3, -2], [6, 4, -2]]);
      near(measured.re_step.extent, 1);
      assert.equal(measured.opening.degrees, 90);
      assert.equal(await id("ordinary-interpolate-2").isDisabled(), true);
      await furnish(text + " in the next Pocketing");
      await click("ordinary-interpolate-2");
      await page.locator('#ordinary-interpolate-2[aria-pressed="true"]').waitFor();
      const interpolated = await read("ordinary-letter-registration", "inscription");
      assert.equal(interpolated.development, precise.development);
      near(interpolated.presented, interpolated.seven.three.projected);
      assert.deepEqual(interpolated.selected.samples.map(sample => sample.point),
        precise.selected.samples.map(sample => sample.point));
      assert.notDeepEqual(interpolated.selected.samples.map(sample => sample.projected),
        precise.selected.samples.map(sample => sample.projected));
      await shot("seven");
      await turn(0);
      await open("ordinary-staging-regardings");
      await click("ordinary-return-regarding");
      await id("ordinary-light-ray").waitFor({state: "detached"});
      await turn(0);
      assert.deepEqual((await read("constitutional-middle", "configuration")).grounding, registered.grounding);

      await click("ordinary-address-cross");
      await id("ordinary-light-ray").waitFor();
      const acquired = await read("ordinary-aligning", "optics");
      await open("ordinary-inscription-resolution");
      await furnish(text + " after reciprocal Return");
      await click("ordinary-interpolate-2");
      await page.locator('#ordinary-interpolate-2[aria-pressed="true"]').waitFor();
      await id("constitutional-cross").locator("circle").click();
      await id("ordinary-re-step").click();
      await turn(1);
      const receipt = (await read("ordinary-reciprocal", "reading")).acquired.reciprocalSuccession;
      near(receipt.bearing, acquired.bearing);
      near(receipt.lettering.presented, receipt.lettering.seven.three.projected);
      assert.equal(receipt.interpolation.fraction, 0.5);
      assert.equal(receipt.predecessor.turn, 0);
      assert.deepEqual(receipt.needles.from.address, [0, "constitutional:HERE", [0, 0]]);
      assert.equal(receipt.needles.toward.address[0], 1);
      assert.deepEqual(receipt.needles.toward.axis, receipt.needles.aperture.basis.at(-1));
      assert.equal(receipt.needles.aperture.extent, 4);
      assert.deepEqual(receipt.receivingFitment.needle.point, acquired.target);
      assert.equal(receipt.receivingFitment.acquiredAt.material, receipt.material);
      assert.equal(receipt.receivingFitment.monitorObstruction.datum, acquired.monitorDatum);
      assert.deepEqual(receipt.road.addresses, initialLetters);
      assert.deepEqual(await read("ordinary-aligning", "acquired-road"), receipt.road);
      assert.equal(receipt.conJointing.continuity.sameFrame, true);
      assert.deepEqual(receipt.conJointing.weave[0].toward, receipt.conJointing.weave[1].from);
      assert.equal(receipt.conJointing.weave[1].chart.disposition, "qualified computational CON-Jointing-Menting");
      const pointSource = await read("ordinary-aligning", "conjointing");
      assert.equal(Object.keys(pointSource.prepositionings).length, 26);
      assert.equal(pointSource.points.length, 8);
      receipt.inverseToA.forEach((point, i) => point.forEach((value, axis) => near(value, receipt.faceA[i][axis])));
      await click("ordinary-common-onward");
      await id("ordinary-material-from-there").waitFor();
      const alongside = await read("ordinary-aligning", "from-there");
      alongside.offset.forEach((value, axis) => near(value, [-2, 0, 0][axis]));
      assert.equal(alongside.elevation, -45);
      assert.equal(alongside.material, receipt.material);
      assert.equal(alongside.transfer, null);
      await turn(1);
      await shot("alongside");

      await click("ordinary-common-onward");
      await id("ordinary-string").waitFor();
      const succeedingText = `Synthetic succeeding Road ${width} x ${height}`;
      const succeedingDigest = createHash("sha256").update(succeedingText).digest("hex");
      await id("ordinary-string").fill(succeedingText);
      await page.locator(`#ordinary-waist-reading[data-draft-digest="${succeedingDigest}"]`).waitFor();
      const prepareNewBearing = async () => {
        await click("ordinary-address-cross");
        await id("ordinary-light-ray").waitFor();
        await id("prospective-cross-grip").press("ArrowRight");
        await page.locator('#constitutional-flat[data-pocket$="/02"]').waitFor();
        await id("prospective-cross-grip").press("ArrowUp");
        await page.waitForFunction(() => JSON.parse(document.querySelector("#ordinary-aligning").dataset.optics).pivot === 9);
      };
      await prepareNewBearing();
      const nextFitment = await read("ordinary-aligning", "fitment");
      assert.equal(nextFitment.from.turn, 1);
      assert.equal(nextFitment.from.material, receipt.material);
      assert.equal(nextFitment.from.revision, receipt.revision);
      assert.deepEqual(nextFitment.from.point, receipt.receivingFitment.needle.point);
      assert.ok(Math.abs(nextFitment.needle.bearing - receipt.bearing) > 0.01);
      near(nextFitment.collar.inverseResidual, 0);
      near(nextFitment.collar.nativeTransportResidual, 0);
      assert.equal(nextFitment.collar.toward.points.length, 4);

      await open("ordinary-staging-regardings");
      await click("ordinary-return-regarding");
      await id("ordinary-light-ray").waitFor({state: "detached"});
      await turn(1);
      assert.deepEqual((await read("ordinary-reciprocal", "reading")).acquired.reciprocalSuccession, receipt);

      await prepareNewBearing();
      await id("constitutional-cross").locator("circle").click();
      await click("ordinary-re-step");
      await turn(2);
      const successor = (await read("ordinary-reciprocal", "reading")).acquired.reciprocalSuccession;
      assert.equal(successor.predecessor.material, receipt.material);
      near(successor.bearing, nextFitment.needle.bearing);
      assert.deepEqual(successor.receivingFitment.needle, nextFitment.needle);
      assert.deepEqual(successor.receivingFitment.collar, nextFitment.collar);
      assert.equal(successor.receivingFitment.acquiredAt.revision, succeedingDigest);
      assert.ok(successor.receivingFitment.acquiredAt.occasion > receipt.receivingFitment.acquiredAt.occasion);
      console.log(`${width}×${height} · Medium fitment, appointed Monitor obstruction, projected Tube Head and two qualified Needle/Collar TURNs`);
    } finally {
      await context.close();
    }
  }
} finally {
  await browser.close();
}
