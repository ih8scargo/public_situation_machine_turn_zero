import assert from "node:assert/strict";

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM});
const entrance = new URL(process.env.TWELFTH_MACHINE_URL || "http://127.0.0.1:4310/machine");
const ftAddress = new URL("/machine", entrance);
const tfAddress = new URL("/machine/tf", entrance);
const panel = "#machine-material-state";
const read = (page, key) => page.locator(panel).getAttribute(key).then(JSON.parse);
const authority = page => read(page, "data-vamp-authority");
const custody = page => read(page, "data-state");
const phase = (page, name) => page.locator(`${panel}[data-phase="${name}"]`).waitFor();
const ready = page => page.locator(`.phx-connected ${panel}`).waitFor({state: "attached"});
const notice = (page, expression) => page.locator("#machine-material-notice").getByText(expression).waitFor();

async function furnish(page, words, wedging) {
  await page.locator("#machine-region").selectOption("toward");
  await page.locator("#machine-field-name").fill("Garden chair");
  await page.locator("#machine-here-here").fill("At the upper opening");
  await page.locator("#machine-words").fill(words);
  await page.locator("#machine-wedging").selectOption(wedging);
}

async function attempt(page, action, expected, record) {
  await page.evaluate(({main, action, expected, term, material}) => {
    const control = document.createElement("button");
    control.setAttribute("phx-click", "material_command");
    for (const [field, value] of Object.entries({action, expected, term, material})) {
      control.setAttribute(`phx-value-${field}`, value);
    }
    document.querySelector(main).append(control);
    control.click();
    control.remove();
  }, {main: panel, action, expected, term: record.term, material: record.material});
}

async function inspect({width, height, touch}) {
  const context = await browser.newContext({viewport: {width, height}, hasTouch: touch, isMobile: touch});
  await context.route("**/phoenix/live_reload/**", route => route.abort());
  const press = (page, selector) => touch ? page.locator(selector).tap() : page.locator(selector).click();

  try {
    const a = await context.newPage();
    const b = await context.newPage();
    for (const page of [a,b]) await page.route("**/phoenix/live_reload/**", route=>route.abort());
    await a.goto(ftAddress.href);
    await b.goto(tfAddress.href);
    await Promise.all([ready(a), ready(b)]);
    if (await a.locator("#machine-equivalent-controls").count()) {
      await a.locator(".phx-connected #machine-equivalent-controls").click();
      await a.locator('#machine-equivalent-controls[aria-expanded="true"]').waitFor();
    }
    const original = await custody(a);
    assert.equal(original.revision, 0);
    assert.deepEqual(await custody(b), original);
    assert.equal(await b.locator("#machine-author").count(), 0);

    const words = "  ROOM  ";
    await furnish(a, words, "below");
    await a.locator("#machine-wedging").evaluate(control => control.removeAttribute("name"));
    await press(a, "#machine-prepare");
    await notice(a, /Refused WEDGING outside the signed appointed choices/);
    assert.deepEqual(await custody(a), original);
    await a.reload();
    await ready(a);
    if (await a.locator("#machine-equivalent-controls").count()) {
      await a.locator(".phx-connected #machine-equivalent-controls").click();
      await a.locator('#machine-equivalent-controls[aria-expanded="true"]').waitFor();
    }

    await furnish(a, words, "below");
    await press(a, "#machine-prepare");
    await phase(a, "staging");
    await phase(b, "staging");
    const staged = await authority(a);
    assert.deepEqual(await authority(b), staged);
    assert.equal(staged.direction, "A→B");
    const draft = staged.a.draft;
    assert.deepEqual(staged.b.prospective, draft);
    assert.equal(staged.b.projectionAvailable, false);
    assert.equal(staged.b.standing, null);
    assert.equal(draft.text, words);
    assert.deepEqual(draft.wedging.anchor, [3, 1.9, -1]);
    assert.equal(draft.wedging.cross.width, 2);
    assert.equal(draft.wedging.crossing.width, 4);
    assert.equal(draft.wedging.road.bearing, "XT TOWARD YT");

    const beforeRefusals = await custody(a);
    await attempt(b, "confirm", staged.revision, draft);
    await notice(b, /Refused outside the FT Fashioning office/);
    await attempt(a, "confirm", original.revision, draft);
    await notice(a, /Refused stale authoritative revision/);
    assert.deepEqual(await custody(a), beforeRefusals);
    assert.deepEqual(await custody(b), beforeRefusals);

    await press(a, "#machine-confirm");
    await phase(a, "confirmed");
    await phase(b, "confirmed");
    const confirmed = await authority(b);
    assert.equal(confirmed.b.projectionAvailable, true);
    assert.equal(confirmed.b.prospective.phase, "confirmed");
    assert.equal(confirmed.b.standing, null);
    await press(a, "#machine-qualify");
    await phase(b, "qualified");
    await phase(a, "qualified");
    const held = await custody(a);
    const projection = await authority(b);
    assert.deepEqual(projection.b.standing, {...draft, phase: "qualified"});
    assert.equal(projection.b.prospective, null);
    assert.equal(held.standing.physicalPassage.station, 24);
    assert.equal(held.standing.physicalPassage.margin, -0.15);
    assert.equal(held.standing.receipt, null);
    assert.equal(held.standing.actualAcquisitionDelta, 0);
    await attempt(a, "reverse_material", projection.revision, projection.b.standing);
    await notice(a, /Refused material reversal/);
    await attempt(b, "reverse_material", projection.revision, projection.b.standing);
    await notice(b, /Refused outside the FT Fashioning office/);
    assert.deepEqual(await custody(a), held);
    assert.deepEqual(await custody(b), held);

    await furnish(a, "Next TERM", "above");
    await press(a, "#machine-prepare");
    await phase(a, "staging");
    await phase(b, "staging");
    const continuing = await authority(b);
    const continuedCustody = await custody(a);
    assert.deepEqual(continuing.b.standing, projection.b.standing);
    assert.deepEqual(continuing.b.prospective.wedging.anchor, [3, 2.9, -1]);
    assert.notEqual(continuing.b.prospective.term, continuing.b.standing.term);
    assert.equal(continuing.b.prospective.turn, continuing.b.standing.turn);
    await b.locator("#machine-b-prospective").waitFor();
    assert.equal(await b.locator("#machine-authored-words").textContent(), words);
    await press(b, "#machine-grounding-folder summary");
    assert.equal(await b.locator("#machine-grounding-source").getAttribute("data-term"), draft.term);
    await press(b, "#machine-pending-unbuttoning");
    await b.waitForURL(url => url.pathname === ftAddress.pathname);
    assert.deepEqual(await custody(b), continuedCustody);
    await b.reload();
    await ready(b);
    assert.deepEqual(await custody(b), continuedCustody);

    const outsider = await browser.newContext();
    try {
      const privateView = await outsider.newPage();
      await privateView.goto(tfAddress.href);
      await phase(privateView, "available");
      assert.equal((await authority(privateView)).b.standing, null);
      assert.equal((await authority(privateView)).b.prospective, null);
    } finally {
      await outsider.close();
    }

    console.log(`Twelfth material ${width}×${height} · signed WEDGING, A→B qualification, retained Standing, exact Return and four refusals passed.`);
  } finally {
    await context.close();
  }
}

try {
  await inspect({width: 1180, height: 920, touch: false});
  await inspect({width: 390, height: 844, touch: true});
} finally {
  await browser.close();
}
