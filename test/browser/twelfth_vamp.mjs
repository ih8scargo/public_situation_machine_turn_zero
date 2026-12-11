import assert from "node:assert/strict";
import {createVampGeometry} from "../../docs/architecture/inspectioning/one-working-machine/vamp-geometry.mjs";

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const entrance = new URL(process.env.TWELFTH_MACHINE_URL || "http://127.0.0.1:4310/machine");
assert.equal(entrance.hostname, "127.0.0.1");
assert.equal(entrance.pathname, "/machine");
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM});
const authority = page => page.locator("#machine-material-state").getAttribute("data-vamp-authority").then(JSON.parse);
const standing = page => page.locator("#machine-material-state").getAttribute("data-state").then(JSON.parse);
const phase = (page, value) => page.locator(`#machine-material-state[data-phase="${value}"]`).waitFor();
const ready = page => page.locator(".phx-connected #machine-material-state").waitFor({state:"attached"});
const using = "#vamp-presentation";
const first = "  A chair, within the light.  ";
const second = "The evening regards the same chair.";
const noSideEffects = (actual, expected) => assert.deepEqual(actual, expected, "Regarding and motion preserve exact material custody");
const modes = [
  {width: 1180, height: 920, touch: false},
  {width: 390, height: 844, touch: true},
  {width: 844, height: 390, touch: true},
];

function registeredCourse(wedging) {
  return createVampGeometry({stagingPoint: wedging.anchor, crossingPoint: wedging.crossing.anchor});
}

async function geometry(page, wedging, defect) {
  const computed = registeredCourse(wedging);
  const measured = await page.evaluate(defect => {
    const find = id => document.getElementById(id);
    const square = find("conjoint-scene");
    const part = find("vamp-string-across");
    const original = part?.getAttribute("data-world");
    const parent = part?.parentElement;
    const next = part?.nextSibling;
    if (defect === "omission") part.remove();
    if (defect === "substitution") part.dataset.world = find("vamp-string-here").dataset.world;
    try {
      return {
        within: square.contains(find("vamp-presentation")),
        bounds: {width: square.clientWidth, height: square.clientHeight},
        parts: ["vamp-aperture-a", "vamp-aperture-b", "vamp-seam", "vamp-string-here", "vamp-string-across", "vamp-coil"].map(id => {
          const element = find(id);
          return element ? {world: JSON.parse(element.dataset.world), painted: Boolean(element.getAttribute("points"))} : null;
        }),
        bearings: ["vamp-surface-a", "vamp-surface-b"].map(id => JSON.parse(find(id).dataset.bearing)),
        columns: getComputedStyle(find("machine-use")).gridTemplateColumns.trim().split(/\s+/).length,
      };
    } finally {
      if (defect === "omission") parent.insertBefore(part, next);
      if (defect === "substitution") part.setAttribute("data-world", original);
    }
  }, defect);
  assert.ok(measured.within, "VAMP-01 · same principal square");
  assert.ok(Math.abs(measured.bounds.width - measured.bounds.height) < 2, "VAMP-01 · square");
  assert.equal(measured.columns, 1, "VAMP-01 · no competing column");
  const sources = [computed.A.aperture.corners, computed.B.aperture.corners, computed.seam.line,
    computed.strings[0].points, computed.strings[1].points, computed.coil.points];
  for (const [index, points] of sources.entries()) {
    assert.ok(measured.parts[index], `VAMP-06 · missing rendered source ${index}`);
    assert.deepEqual(measured.parts[index].world, points, `VAMP-06 · signed rendered source ${index}`);
    assert.ok(measured.parts[index].painted, `VAMP-06 · actual rendered source ${index}`);
  }
  assert.deepEqual(measured.bearings, [computed.A.bearing, computed.B.bearing]);
  assert.notDeepEqual(measured.bearings[0], measured.bearings[1], "VAMP-02 · differentiated signed bearings");
  return measured.bounds;
}

async function witness({width, height, touch}) {
  const context = await browser.newContext({viewport: {width, height}, hasTouch: touch, isMobile: touch});
  try {
    const page = await context.newPage();
    const press = selector => touch ? page.locator(selector).tap() : page.locator(selector).click();
    const active = page.locator(using);
    const classReading = (field, value) => page.locator(`${using}[data-${field}="${value}"]`).waitFor({state:"attached"});
    await page.route("**/phoenix/live_reload/frame", route => route.abort());
    await page.goto(entrance.href);
    await ready(page);
    if (await page.locator("#machine-equivalent-controls").count())
      await page.locator("#machine-equivalent-controls").click();
    if (process.env.TWELFTH_EXPECT_BUILD)
      assert.equal(await page.locator("#human-machine").getAttribute("data-build"), process.env.TWELFTH_EXPECT_BUILD);
    await page.locator("#vamp-start").waitFor();
    assert.equal(await active.isVisible(), false, "VAMP-01 · the ordinary appliance opens at rest");
    await phase(page, "available");
    await press("#vamp-start");
    await classReading("mode", "ready");
    assert.equal(await active.getAttribute("data-progress"), "0");
    await press("#vamp-fashion");
    assert.equal(await page.locator("#machine-story").getAttribute("data-in-aperture"), "true",
      "VAMP-01 · native Fashioning in the same appliance square");

    async function prepare(words, wedging) {
      await page.locator("#machine-region").selectOption("toward");
      await page.locator("#machine-wedging").selectOption(wedging);
      await page.locator("#machine-field-name").fill("A chair");
      await page.locator("#machine-here-here").fill("At the appointed opening");
      await page.locator("#machine-words").fill(words);
      await press("#machine-prepare");
      await phase(page, "staging");
      return authority(page);
    }

    const proposed = await prepare(first, "below");
    assert.equal(proposed.direction, "A→B");
    assert.equal(proposed.a.draft.text, first);
    assert.deepEqual(proposed.a.draft, proposed.b.prospective);
    assert.equal(proposed.b.standing, null);
    assert.equal(proposed.b.projectionAvailable, false);
    await page.locator('#vamp-surface-b[data-office="prospective inheritance · PRETEND"]').waitFor({state:"attached"});
    const receiver = registeredCourse(proposed.a.draft.wedging).B.point;
    assert.deepEqual(JSON.parse(await page.locator("#vamp-material-anchor-b").getAttribute("data-world")), receiver,
      "VAMP-02 · B inherits A's exact signed prospective anchor before qualification");
    assert.equal(await page.locator("#vamp-surface-b").getAttribute("data-term"), proposed.a.draft.term);
    await press("#machine-confirm");
    await phase(page, "confirmed");
    assert.equal((await authority(page)).b.projectionAvailable, true);
    await press("#machine-qualify");
    await phase(page, "qualified");
    const qualified = await authority(page);
    const held = (await standing(page)).standing;
    assert.equal(qualified.b.standing.text, first);
    assert.equal(qualified.b.standing.term, proposed.a.draft.term);
    assert.deepEqual(qualified.b.standing.wedging, proposed.a.draft.wedging);
    assert.equal(held.physicalPassage.station, 24);
    assert.equal(held.physicalPassage.margin, -0.15);
    assert.equal(held.receipt, null);
    assert.equal(held.actualAcquisitionDelta, 0);

    const ongoing = await prepare(second, "above");
    assert.equal(ongoing.a.draft.text, second);
    assert.deepEqual(ongoing.b.standing, qualified.b.standing);
    assert.notEqual(ongoing.a.draft.term, ongoing.b.standing.term);
    assert.equal(ongoing.a.draft.turn, ongoing.b.standing.turn);
    const exact = await standing(page);
    await press("#appliance-fashion-close");
    const activeA = ongoing.a.draft.wedging;
    const retainedB = ongoing.b.standing.wedging;
    const square = await geometry(page, activeA);
    await press("#vamp-view-b");
    await classReading("view", "b");
    assert.equal(await page.locator("#vamp-surface-b").getAttribute("data-term"), held.term);
    assert.equal(await page.locator("#vamp-surface-b").getAttribute("data-authored-words"), first);
    assert.equal(await page.locator("#vamp-surface-a").getAttribute("data-authored-words"), second);
    assert.equal(await active.getAttribute("data-trace-term"), held.term, "VAMP-02 · the reciprocal trail belongs to the retained B");
    assert.notDeepEqual(activeA.anchor, retainedB.anchor);
    await geometry(page, retainedB);

    await press("#vamp-view-through");
    await press("#vamp-play");
    await page.waitForFunction(() => {
      const reading = document.getElementById("vamp-presentation").dataset;
      return Number(reading.progress) > .03 && Number(reading.velocity) > 0;
    });
    await press("#vamp-hold");
    await classReading("mode", "held");
    const pause = await active.getAttribute("data-progress");
    const pausedWorld = await active.getAttribute("data-world");
    await page.evaluate(() => new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve))));
    assert.equal(await active.getAttribute("data-progress"), pause);
    assert.equal(await active.getAttribute("data-world"), pausedWorld);
    noSideEffects(await standing(page), exact);

    const slider = page.locator("#vamp-rate");
    await slider.fill("2.5");
    await press("#vamp-footing");
    await classReading("mode", "parked");
    await classReading("phase", "coiling");
    const footing = registeredCourse(retainedB).footings[0];
    const where = JSON.parse(await active.getAttribute("data-world"));
    assert.ok(footing.pathPoint.every((coordinate, axis) => Math.abs(coordinate - where[axis]) < .001),
      "VAMP-07 · park at the registered coil station");
    assert.deepEqual(JSON.parse(await page.locator("#vamp-rounded-footing-0").getAttribute("data-world")), footing.point,
      "VAMP-07 · independent native Footing contact");
    assert.equal(await page.locator("#vamp-coil").getAttribute("data-source"), "operating-witness.json#/assembly/ribbon");
    assert.match(await page.locator("#vamp-inscriptions").textContent(), /[A-Z]{2}/);
    noSideEffects(await standing(page), exact);

    if (!touch) {
      await assert.rejects(geometry(page, retainedB, "omission"), /missing rendered source/);
      await assert.rejects(geometry(page, retainedB, "substitution"), /signed rendered source/);
      const grip = page.locator("#vamp-grip");
      await grip.scrollIntoViewIfNeeded();
      const box = await grip.boundingBox();
      await page.mouse.move(box.x + box.width * .7, box.y + box.height / 2);
      await page.mouse.down();
      await page.mouse.move(box.x + box.width * .5, box.y + box.height / 2, {steps: 3});
      await page.mouse.up();
      assert.ok(Number(await page.locator("#vamp-hand").getAttribute("data-displacement")) < 0);
      assert.equal(await page.locator("#vamp-hand").getAttribute("data-pressure"), "unmeasured");
      noSideEffects(await standing(page), exact);
    }
    await press("#vamp-dismiss");
    await classReading("mode", "returning");
    await page.waitForFunction(() => Number(document.getElementById("vamp-presentation").dataset.velocity) < 0);
    await page.locator(`${using}[data-last-return="same-trail"][hidden]`).waitFor({state: "attached"});
    assert.equal(await page.locator("#appliance-ninth").count(), 1);
    const after = await page.locator("#conjoint-scene").boundingBox();
    assert.ok(Math.abs(after.width - square.width) < 2 && Math.abs(after.height - square.height) < 2,
      "VAMP-01 · exact ordinary aperture after dismissal");
    noSideEffects(await standing(page), exact);

    await press("#machine-regard-tf");
    await page.waitForURL(url => url.pathname === "/machine/tf");
    assert.equal(await page.locator("#machine-author").count(), 0);
    assert.equal(await page.locator("#machine-authored-words").textContent(), first);
    await press("#machine-pending-unbuttoning");
    await page.waitForURL(url => url.pathname === entrance.pathname);
    noSideEffects(await standing(page), exact);
    console.log(`Twelfth ${width}×${height} · native A, qualified B, further A, signed motion and Footing, same-trail dismissal and reciprocal Return passed.`);
  } finally {
    await context.close();
  }
}

try {
  for (const mode of modes) await witness(mode);
} finally {
  await browser.close();
}
