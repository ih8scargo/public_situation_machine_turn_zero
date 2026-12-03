import assert from "node:assert/strict"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM});
const entrance = new URL(process.env.TENTH_MACHINE_URL || "http://127.0.0.1:4310/machine");
const ftAddress = new URL("/machine", entrance);
const tfAddress = new URL("/machine/tf", entrance);
const panel = "#machine-material-state";
const modes = [
  {width:1180, height:920, touch:false},
  {width:390, height:844, touch:true},
  {width:844, height:390, touch:true},
];

const read = page => page.locator(panel).getAttribute("data-state").then(JSON.parse);
const phase = (page, name) => page.locator(`${panel}[data-phase="${name}"]`).waitFor();
const ready = page => page.waitForFunction(() => window.liveSocket?.isConnected());
const notice = (page, expression) => page.locator("#machine-material-notice").getByText(expression).waitFor();
const press = (page, selector, touch) => touch ? page.locator(selector).tap() : page.locator(selector).click();

async function furnish(page, words) {
  await page.locator("#machine-region").selectOption("above");
  await page.locator("#machine-field-name").fill("Garden chair");
  await page.locator("#machine-here-here").fill("At the upper opening");
  await page.locator("#machine-words").fill(words);
}

async function attempt(page, action, expected, prospect) {
  await page.evaluate(({action, expected, term, material}) => {
    const control = document.createElement("button");
    control.setAttribute("phx-click", "material_command");
    for (const [name, value] of Object.entries({action, expected, term, material})) {
      control.setAttribute("phx-value-" + name, value);
    }
    document.querySelector("#machine-material-state").append(control);
    control.click();
    control.remove();
  }, {action, expected, term:prospect.term, material:prospect.material});
}

async function check({width, height, touch}) {
  const context = await browser.newContext({viewport:{width,height},hasTouch:touch,isMobile:touch});
  try {
    const ft = await context.newPage();
    await ft.route("**/phoenix/live_reload/**", route => route.abort());
    await ft.goto(ftAddress.href);
    await ready(ft);
    if (await ft.locator("#machine-equivalent-controls").count()) {
      await ft.locator(".phx-connected #machine-equivalent-controls").click();
      await ft.locator('#machine-equivalent-controls[aria-expanded="true"]').waitFor();
    }
    await phase(ft, "available");
    assert.equal((await read(ft)).revision, 0);

    const tf = await context.newPage();
    await tf.route("**/phoenix/live_reload/**", route => route.abort());
    await tf.goto(tfAddress.href);
    await ready(tf);
    assert.equal(await tf.locator("#machine-author").count(), 0);

    const words = "  ROOM  ";
    await furnish(ft, words);
    await press(ft, "#machine-prepare", touch);
    await phase(ft, "staging");
    await phase(tf, "staging");
    const initial = await read(ft);
    assert.deepEqual(await read(tf), initial);
    assert.equal(initial.draft.text, words, "preserve the exact authored bytes");

    await attempt(tf, "confirm", initial.revision, initial.draft);
    await notice(tf, /outside the FT Fashioning/);
    await attempt(ft, "confirm", 0, initial.draft);
    await notice(ft, /stale authoritative revision/);
    await attempt(ft, "confirm", initial.revision, {...initial.draft, material:"unrelated"});
    await notice(ft, /unrelated TERM or material identity/);
    assert.deepEqual(await read(ft), initial);

    await press(ft, "#machine-confirm", touch);
    await phase(ft, "confirmed");
    await phase(tf, "confirmed");
    assert.equal((await read(tf)).standing, null);
    await press(ft, "#machine-qualify", touch);
    await phase(ft, "qualified");
    await phase(tf, "qualified");
    const held = await read(ft);
    assert.deepEqual(await read(tf), held);
    assert.equal(held.standing.text, words);
    assert.deepEqual(held.standing.placement, initial.draft.placement);
    assert.equal(held.standing.physicalPassage.margin, -0.15);
    assert.equal(held.standing.receipt, null);
    assert.equal(held.standing.actualAcquisitionDelta, 0);

    await attempt(ft, "qualify", held.revision, held.standing);
    await notice(ft, /outside the appointed phase/);
    assert.deepEqual(await read(ft), held);

    await press(ft, "#machine-regard-tf", touch);
    await ft.waitForURL(url => url.pathname === tfAddress.pathname);
    assert.deepEqual(await read(ft), held);
    await press(ft, "#machine-pending-unbuttoning", touch);
    await ft.waitForURL(url => url.pathname === ftAddress.pathname);
    assert.deepEqual(await read(ft), held);

    await furnish(ft, "Further Fashioning");
    await press(ft, "#machine-prepare", touch);
    await phase(tf, "staging");
    const next = await read(ft);
    assert.deepEqual(next.standing, held.standing);
    assert.equal(next.draft.turn, next.standing.turn);
    assert.notEqual(next.draft.term, next.standing.term);
    assert.equal(next.draft.accounts.chaining.reservations[0].interval[0],
      next.standing.accounts.road.occupied);
    assert.equal(await tf.locator("#machine-authored-words").textContent(), words);

    await press(ft, "#machine-cancel", touch);
    await phase(tf, "qualified");
    const afterCancel = await read(ft);
    assert.deepEqual(afterCancel.standing, held.standing);
    await ft.reload();
    await ready(ft);
    await phase(ft, "qualified");
    assert.deepEqual(await read(ft), afterCancel);

    const outsider = await browser.newContext();
    try {
      const independent = await outsider.newPage();
      await independent.goto(tfAddress.href);
      await phase(independent, "available");
      assert.equal((await read(independent)).standing, null);
    } finally {
      await outsider.close();
    }

    console.log(`Tenth material ${width}×${height} · exact authoring, shared revision, four refusals, reciprocal Return, continued Road, cancellation, reload and outsider isolation passed.`);
  } finally {
    await context.close();
  }
}

try {
  for (const mode of modes) await check(mode);
} finally {
  await browser.close();
}
