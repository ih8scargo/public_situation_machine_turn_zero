import assert from "node:assert/strict";
import {createHash} from "node:crypto";
import {readFile} from "node:fs/promises";
import {setTimeout as delay} from "node:timers/promises";

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const entrance = new URL(process.env.THIRTEENTH_MACHINE_URL || "http://127.0.0.1:4310/machine");
assert.equal(entrance.hostname, "127.0.0.1");
assert.equal(entrance.pathname, "/machine");
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM});
const materialPanel = "#machine-material-state";
const fountainPanel = "#machine-fountain";
const attrs = {
  before: "just-for-pretending",
  prospective: "pretending-for-pretending",
  settled: "pretending-for-real",
};
const modes = [
  {width: 1180, height: 920, touch: false},
  {width: 390, height: 844, touch: true},
  {width: 844, height: 390, touch: true},
];
const fixtures = {
  notes: await readFile(new URL("../../priv/grounding/garden-notes.txt", import.meta.url), "utf8"),
  program: await readFile(new URL("../../lib/public_situation_machine_turn_zero/grounding/program.ex", import.meta.url)),
  garden: await readFile(new URL("../../priv/grounding/garden-log.json", import.meta.url)),
};
const material = page => page.locator(materialPanel).getAttribute("data-state").then(JSON.parse);
const fountain = page => page.locator(fountainPanel).getAttribute("data-fountain-reading").then(JSON.parse);
const materialPhase = (page, phase) => page.locator(`${materialPanel}[data-pretending="${phase}"]`).waitFor({state: "attached"});
const browserGeometry = page => page.locator("#fountain-geometry-reading").getAttribute("data-reading").then(JSON.parse);
const field = (page, selector) => page.locator(selector);
const take = (page, selector, text) => field(page, selector).fill(text);

async function visit(page) {
  await page.route("**/phoenix/live_reload/**", route => route.abort());
  await page.goto(entrance.href);
  await page.locator(".phx-connected #machine-material-state").waitFor({state: "attached"});
  if (await page.locator("#machine-equivalent-controls").count())
    await page.locator("#machine-equivalent-controls").click();
  if (process.env.THIRTEENTH_EXPECT_BUILD)
    assert.equal(await field(page, "#human-machine").getAttribute("data-build"), process.env.THIRTEENTH_EXPECT_BUILD);
}

function use(page, touch) {
  return selector => touch ? field(page, selector).tap() : field(page, selector).click();
}

async function furnishChair(page, press, text, wedging) {
  await field(page, "#machine-region").selectOption("toward");
  await field(page, "#machine-wedging").selectOption(wedging);
  await take(page, "#machine-field-name", "A chair by the appointed opening");
  await take(page, "#machine-here-here", "From the fixed Traversaling Seat");
  await take(page, "#machine-words", text);
  await press("#machine-prepare");
  await page.locator(`${materialPanel}[data-phase="staging"][data-pretending="${attrs.before}"]`).waitFor({state: "attached"});
  return material(page);
}

async function appoint(page, press, id) {
  await field(page, "#fountain-source").selectOption(id);
  await take(page, "#fountain-name", "The " + id + " Fountain");
  await take(page, "#fountain-toward", "Harbor beside the Table");
  await field(page, "#fountain-bearing").selectOption("ALONG THROUGH");
  await take(page, "#fountain-what-for", "Regard one local source with its exact Relationing");
  await press("#fountain-appoint");
  try {
    await field(page, `#fountain-appointed-from[data-resource="${id}"]`).waitFor({timeout: 8000});
  } catch (error) {
    const notice = await page.locator("#fountain-refusal").allTextContents();
    throw Error(`Fountain appointment for ${id} did not appear. ${notice.join(" ")}`, {cause: error});
  }
  const observed = (await fountain(page)).fountain;
  assert.equal(observed.resource.id, id);
  assert.equal(observed.toward, "Harbor beside the Table");
  assert.equal(observed.bearing, "ALONG THROUGH");
  assert.match(observed.resource.revision, /^sha256:[a-f0-9]{64}$/);
  return observed;
}

async function guardedArrival(page, press, expectResource) {
  await press("#fountain-open");
  await field(page, '#fountain-lockings[data-incoming="true"][data-outgoing="false"]').waitFor();
  await press("#fountain-receive");
  await page.waitForFunction(() => Boolean(document.getElementById("fountain-mixing-standing")?.dataset.source));
  const retained = (await fountain(page)).lockings.mixing;
  assert.equal(retained.resource.id, expectResource);
  await press("#fountain-close");
  await field(page, '#fountain-lockings[data-incoming="false"][data-outgoing="false"]').waitFor();
  assert.deepEqual((await fountain(page)).lockings.mixing, retained, "closing retains the exact chamber record");
  assert.ok(!(await fountain(page)).harbor?.some(row => row.id === retained.id), "Harbor awaits separate furnishing");
  await press("#fountain-open-outgoing");
  await field(page, '#fountain-lockings[data-incoming="false"][data-outgoing="true"]').waitFor();
  await press("#fountain-furnish");
  await page.waitForFunction(id => {
    const reading = JSON.parse(document.getElementById("machine-fountain").dataset.fountainReading);
    return reading.harbor?.some(receipt => receipt.id === id);
  }, retained.id);
  const arrival = (await fountain(page)).harbor.find(row => row.id === retained.id);
  assert.deepEqual(arrival.resource, retained.resource);
  assert.deepEqual(arrival.output, retained.output);
  assert.equal(arrival.upstaged, false);
  return arrival;
}

async function run(mode) {
  const {width, height, touch} = mode;
  const options = {viewport: {width, height}, hasTouch: touch, isMobile: touch};
  let context = await browser.newContext(options);
  try {
    let page = await context.newPage();
    const errors = [];
    page.on("pageerror", error => errors.push(String(error)));
    await visit(page);
    let press = use(page, touch);
    const square = await page.locator("#conjoint-scene").boundingBox();
    assert.ok(square && Math.abs(square.width-square.height)<2, "upper aperture is square");
    assert.equal(await page.locator("#appliance-ninth").count(), 1);
    const empty = await material(page);
    await field(page, "#fountain-scope").selectOption("personal");
    await press("#fountain-ground");
    await press("#fountain-poof");
    await field(page, "#fountain-poof-standing").waitFor();
    assert.equal(await field(page, "#fountain-room").getAttribute("open"), null, "rapid POOF leaves optional TWO closed");
    assert.equal(await field(page, materialPanel).getAttribute("data-table-fashioning"), "unavailable");
    assert.deepEqual(await material(page), empty, "POOF consumes no material revision");

    const first = await furnishChair(page, press, "  Chair at first arrival  ", "below");
    assert.equal(first.standing, null);
    assert.equal(await field(page, "#machine-qualify").textContent().then(s=>s.trim()), "RE-STEP");
    await press("#machine-qualify");
    await materialPhase(page, attrs.settled);
    const firstHeld = (await material(page)).standing;
    assert.equal(firstHeld.text, "  Chair at first arrival  ");
    assert.equal(firstHeld.physicalPassage.station, 24);
    assert.equal(firstHeld.physicalPassage.margin, -.15);
    assert.equal(firstHeld.receipt, null);
    assert.equal(firstHeld.actualAcquisitionDelta, 0);

    const next = await furnishChair(page, press, "Across the Table", "center");
    assert.equal(await field(page, "#machine-confirm").textContent().then(s=>s.trim()), "PRETENDING FOR PRETENDING");
    await field(page, "#machine-rehearse-wedging").selectOption("above");
    await press("#machine-confirm");
    await materialPhase(page, attrs.prospective);
    const firstRehearsal = await material(page);
    assert.equal(firstRehearsal.rehearsal.count, 1);
    assert.equal(firstRehearsal.draft.term, next.draft.term);
    assert.deepEqual(firstRehearsal.standing, firstHeld);

    await press("#fountain-locate");
    const beforeRehearsal = await browserGeometry(page);
    assert.ok(beforeRehearsal.prospective && beforeRehearsal.constituted);
    await field(page, "#machine-rehearse-wedging").selectOption("from");
    await take(page, "#machine-rehearse-words", "  Across the appointed Table  ");
    await press("#machine-confirm");
    await page.waitForFunction(() => JSON.parse(document.getElementById("machine-material-state").dataset.state).rehearsal?.count === 2);
    const later = await material(page);
    assert.equal(later.draft.term, next.draft.term);
    assert.equal(later.draft.turn, firstHeld.turn);
    assert.equal(later.draft.text, "  Across the appointed Table  ");
    assert.deepEqual(later.standing, firstHeld);
    await page.waitForFunction(previous => {
      const reading = JSON.parse(document.getElementById("fountain-geometry-reading").dataset.reading);
      return JSON.stringify(reading.prospective.toward) !== JSON.stringify(previous);
    }, beforeRehearsal.prospective.toward);
    const recalculated = await browserGeometry(page);
    assert.deepEqual(recalculated.seat, beforeRehearsal.seat);
    assert.deepEqual(recalculated.constituted, beforeRehearsal.constituted);
    await press("#fountain-regard-b");
    await field(page, '#fountain-regard-b[aria-pressed="true"]').waitFor();
    assert.deepEqual(await material(page), later, "reciprocal Regarding does not furnish the prospective TERM");
    await field(page, "#fountain-waist").fill("24");
    const reach = await browserGeometry(page);
    assert.deepEqual(reach.seat, recalculated.seat, "the fixed Seat does not turn with the waist");
    assert.notDeepEqual(reach.reach, recalculated.reach);
    await press("#machine-qualify");
    await materialPhase(page, attrs.settled);
    const exact = await material(page);
    assert.equal(exact.standing.term, later.draft.term);
    assert.deepEqual(exact.standing.wedging, later.draft.wedging);
    assert.equal(exact.standing.receipt, null);
    assert.equal(exact.standing.turn, firstHeld.turn);

    await press("#fountain-room > summary");
    await press("#fountain-folder-garden");
    if (!touch) {
      await appoint(page, press, "garden-notes");
      const text = await guardedArrival(page, press, "garden-notes");
      assert.equal(text.output, fixtures.notes);
      await press("#fountain-close-outgoing");
      await field(page, '#fountain-lockings[data-outgoing="false"]').waitFor();
    }
    await press("#fountain-folder-plans");
    if (!touch) {
      await appoint(page, press, "garden-bed-a");
      const row = await guardedArrival(page, press, "garden-bed-a");
      assert.equal(row.input.record, "garden-bed-a");
      assert.equal(row.output.id, "garden-bed-a");
      await press("#fountain-close-outgoing");
      await field(page, '#fountain-lockings[data-outgoing="false"]').waitFor();
    }
    const meter = await appoint(page, press, "garden-meter");
    assert.equal(meter.resource.kind, "callable");
    assert.equal(meter.resource.source, "lib/public_situation_machine_turn_zero/grounding/program.ex · priv/grounding/garden-log.json#/programInput");
    const digest = createHash("sha256").update(fixtures.program).update(Buffer.from([0])).update(fixtures.garden).digest("hex");
    assert.equal(meter.resource.revision, "sha256:" + digest);
    await press("#fountain-open-outgoing");
    await field(page, '#fountain-lockings[data-incoming="false"][data-outgoing="true"]').waitFor();
    await press("#fountain-holdings > summary");
    await take(page, "#fountain-holding-steps", "4");
    await take(page, "#fountain-holding-threshold", "6");
    await press("#fountain-hold");
    await field(page, '#fountain-holding-standing[data-holding="running"]').waitFor();
    const departure = (await fountain(page)).holding;
    assert.ok(departure.remaining > 0);
    const custody = await context.storageState();

    await context.close();
    // The signed Human connection is absent through the first eligible supervised turn.
    await delay(Math.max(0, Date.parse(departure.dueAt) - Date.now()) + 650);
    context = await browser.newContext({...options, storageState: custody});
    page = await context.newPage();
    page.on("pageerror", error => errors.push(String(error)));
    await visit(page);
    press = use(page, touch);
    assert.ok((await fountain(page)).holding.trace.length > departure.trace.length,
      "the BEAM completed a scheduled turn while no Human browser connection was present");
    await press("#fountain-holdings > summary");
    await field(page, '#fountain-holding-standing[data-holding="completed"]').waitFor();
    const returned = await fountain(page);
    assert.equal(returned.holding.status, "completed");
    assert.ok(returned.holding.trace.length >= departure.trace.length + 1);
    const values = returned.holding.trace.map(entry => entry.receipt.value);
    assert.deepEqual(returned.holding.trace.map(entry=>entry.decision),
      ["condition-withheld","condition-withheld","furnished","furnished"]);
    assert.deepEqual(values, [3,5,7,9]);
    const meterArrivals = returned.harbor.filter(row => row.resource.id === meter.resource.id);
    assert.deepEqual(meterArrivals.map(row => row.value), [7,9]);
    assert.ok(meterArrivals.every(row => row.upstaged === false));
    assert.deepEqual(await material(page), exact);
    assert.equal(returned.gauge, null, "the Gauge requires a separate appointment");
    const appointed = meterArrivals.at(-1).id;
    await press("#fountain-harbor > summary");
    await press(`[id="fountain-regard-${appointed}"]`);
    await field(page, `#fountain-alongside[data-receipt="${appointed}"]`).waitFor();
    await press("#fountain-gauge-open > summary");
    await field(page, "#fountain-gauge-receipt").selectOption(appointed);
    await take(page, "#fountain-gauge-reference", "8");
    await press("#fountain-gauge-appoint");
    await field(page, "#fountain-gauge-reading").waitFor();
    assert.deepEqual([(await fountain(page)).gauge.delta, (await fountain(page)).gauge.successiveDelta], [1,2]);

    await press("#fountain-locate");
    const initialSlice = await browserGeometry(page);
    await field(page, "#fountain-bellows").fill("2");
    const changedSlice = await browserGeometry(page);
    assert.notDeepEqual(initialSlice.bellows.center, changedSlice.bellows.center);
    assert.equal(changedSlice.table.top, 3.02);
    assert.ok(Math.abs(changedSlice.table.upright-.008)<1e-8);
    assert.ok(Math.abs(changedSlice.table.halfTwist+.016)<1e-8);
    assert.equal(changedSlice.actualReceipt, null);
    assert.equal(await field(page, "#fountain-bellows-plane").getAttribute("data-receipt"), appointed);
    await field(page, "#fountain-arc").fill("64");
    await field(page, '#fountain-reference-arc[data-pivot="64"]').waitFor({state:"attached"});
    await field(page, "#fountain-transfer").selectOption("raised-half-twist");
    await field(page, "#fountain-handoff").fill(".5");
    const beforeCompression = await field(page, "#fountain-cob").getAttribute("data-shape");
    await press("#fountain-cob-size");
    assert.notEqual(await field(page, "#fountain-cob").getAttribute("data-shape"), beforeCompression);
    await press("#fountain-conduct");
    await press("#vamp-play");
    await page.waitForFunction(id => {
      const traveling = document.getElementById("fountain-carried-observation");
      return traveling?.dataset.receipt === id && Number(traveling.dataset.progress) > .12;
    }, appointed);
    await press("#vamp-hold");
    const carried = await field(page, "#fountain-carried-observation").getAttribute("data-output").then(JSON.parse);
    assert.deepEqual(carried, meterArrivals.at(-1).output);
    assert.equal(await field(page, "#fountain-bellows-plane").getAttribute("data-receipt"), appointed);
    await press("#vamp-dismiss");
    await field(page, '#vamp-presentation[data-last-return="same-trail"][hidden]').waitFor({state:"attached"});
    assert.deepEqual(await material(page), exact);
    await press("#machine-regard-tf");
    await page.waitForURL(url => url.pathname === "/machine/tf");
    assert.deepEqual(await material(page), exact);
    await press("#machine-pending-unbuttoning");
    await page.waitForURL(url => url.pathname === entrance.pathname);
    assert.deepEqual(await material(page), exact);
    assert.equal((await fountain(page)).fountain.resource.id, "garden-meter");

    // Return from Engineering-equivalent controls before using the ordinary Diorama.
    await press('#machine-equivalent-controls[aria-expanded="true"]');
    await field(page, '#machine-equivalent-controls[aria-expanded="false"]').waitFor();
    assert.equal(await field(page, "#vamp-from-cross").isVisible(), false);
    // Select the actual Seat in the ordinary Diorama. Its STAGING furnishes the native record.
    await press("#cob-native-hit-seat");
    await field(page, '#cob-native-reading[data-thing="seat"][data-phase="pittoning"]').waitFor({state:"attached"});
    await press("#cob-native-staging");
    await field(page, '#machine-native-field[value="seat"]').waitFor({state:"attached"});
    assert.equal(await field(page, "#machine-words").inputValue(), "THIS ONE TRAVERSALING SEAT");
    await press("#machine-prepare");
    await field(page, `${materialPanel}[data-phase="staging"]`).waitFor({state:"attached"});
    const native = (await material(page)).draft.placementing;
    assert.equal(native.thing, "seat");
    assert.deepEqual(native.nativeOrigin, [3,1,-3]);
    assert.deepEqual(native.seam.between, [2,3]);
    assert.equal(native.footingOpportunity.extent, .5);
    assert.equal(native.footingOpportunity.qualification, "prospective-only");
    await field(page, "#machine-rehearse-wedging").selectOption("toward");
    await press("#machine-confirm");
    await materialPhase(page, attrs.prospective);
    assert.deepEqual((await material(page)).draft.placementing, native);
    assert.deepEqual((await material(page)).standing, exact.standing);
    await press("#machine-qualify");
    await materialPhase(page, attrs.settled);
    assert.deepEqual((await material(page)).standing.placementing, native);
    assert.equal((await material(page)).standing.receipt, null);
    const restored = await field(page, "#conjoint-scene").boundingBox();
    assert.ok(Math.abs(square.width-restored.width)<2 && Math.abs(square.height-restored.height)<2);
    assert.deepEqual(errors, []);
    console.log(`Thirteenth ${width}×${height} · POOF, direct and repeated pretence, signed Table and fixed Seat, LOCKINGS, actual Holding, Harbor, Gauge, and exact Return passed.`);
  } finally {
    await context.close();
  }
}

try {
  for (const mode of modes) await run(mode);
} finally {
  await browser.close();
}
