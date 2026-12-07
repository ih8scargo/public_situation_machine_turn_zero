import assert from "node:assert/strict";
import {readFile} from "node:fs/promises";
import {setTimeout as delay} from "node:timers/promises";

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const machine = new URL(process.env.SIXTEENTH_MACHINE_URL || "http://127.0.0.1:4327/machine");
const expected = process.env.SIXTEENTH_EXPECT_BUILD || "";
const authority = JSON.parse(await readFile(new URL(
  "../../docs/architecture/inspectioning/one-working-machine/sixteenth-approach.json", import.meta.url,
)));
assert.equal(machine.hostname, "127.0.0.1");
assert.equal(machine.pathname, "/machine");
assert.notEqual(machine.port, "4310", "The authoring witness uses a disposable private appliance.");
if (process.env.SIXTEENTH_ALLOW_DEVELOPING === "1") assert.equal(expected, "sixteenth-developing");
else assert.match(expected, /^[0-9a-f]{40}$/i, "Supply the exact published Engineering candidate.");

const launch = {executablePath:process.env.STEERING_CHROMIUM};
if (process.env.SIXTEENTH_CHROMIUM_NO_SANDBOX === "1") launch.args = ["--no-sandbox"];
const browser = await chromium.launch(launch);
const scene = "#fourteenth-aperture";
const observation = "#sixteenth-observation-aperture";
const aperture = "#fourteenth-opening";
const material = page => page.locator("#machine-material-state").getAttribute("data-state").then(JSON.parse);
const grounding = page => page.locator("#machine-fountain").getAttribute("data-fountain-reading").then(JSON.parse);

async function mounted(page, url = machine.href) {
  await page.goto(url);
  await page.waitForFunction(() => window.liveSocket?.isConnected() === true);
  assert.equal(await page.locator("#human-machine").getAttribute("data-build"),expected);
}

async function openObservationing(page, press) {
  await press("#fourteenth-rail");
  await press("#sixteenth-open-observationing");
  const group = page.locator(observation);
  await group.waitFor();
  return group;
}

async function expectStation(page, station, phase = "rest") {
  const group = page.locator(`${observation}[data-station="${station}"][data-phase="${phase}"]`);
  await group.waitFor();
  assert.deepEqual(JSON.parse(await group.getAttribute("data-origin")),authority.sacral);
  return group;
}

async function observe(page, press, onGeometry = false) {
  const before = await material(page);
  const fountain = await grounding(page);
  const oldBearing = await page.locator(scene).getAttribute("data-azimuth");
  const bounds = await page.locator(aperture).boundingBox();
  assert.ok(bounds && Math.abs(bounds.width - bounds.height) < 1,"the opening stays square");
  const opening = await openObservationing(page, press);
  const initialIdentity = await opening.getAttribute("data-identity");
  await expectStation(page,"originating-pittoning");

  const here = page.locator("#sixteenth-toward-here-square");
  const originalAddress = await here.getAttribute("data-address");
  await here.evaluate(node => { node.dataset.address = "[9,9,9]"; });
  await press("#sixteenth-toward-here-square");
  await expectStation(page,"originating-pittoning");
  await here.evaluate((node, held) => { node.dataset.address = held; },originalAddress);

  if (onGeometry) {
    await press(`${observation} .sixteenth-route-station[data-destination="here-square"] circle:first-of-type`);
  } else await press("#sixteenth-toward-here-square");
  const hereStanding = await expectStation(page,"here-square");
  assert.equal(await hereStanding.getAttribute("data-identity"),initialIdentity);

  await press("#sixteenth-toward-originating-pittoning");
  await press("#sixteenth-toward-traversaling-cup");
  await press("#sixteenth-toward-resting-knee-foot");
  const rest = await expectStation(page,"resting-knee-foot");
  const baseline = await rest.locator('.sixteenth-selected-path[data-part="resting-knee-foot"]').evaluateAll(paths =>
    paths.map(path => JSON.parse(path.dataset.world))
  );
  assert.ok(baseline.length > 0);

  await press("#sixteenth-compare-walking");
  const changing = await expectStation(page,"resting-knee-foot","walking");
  assert.equal(await changing.getAttribute("data-identity"),initialIdentity);
  const retained = await changing.locator(".sixteenth-selected-path").evaluateAll(paths =>
    paths.map(path => JSON.parse(path.dataset.world))
  );
  const walked = await changing.locator(".sixteenth-exercised-path").evaluateAll(paths =>
    paths.map(path => JSON.parse(path.dataset.world))
  );
  assert.deepEqual(retained,baseline);
  assert.ok(walked.length > 0);
  assert.notDeepEqual(walked,baseline);

  await press("#sixteenth-toward-rounding-footing");
  await press("#sixteenth-toward-crossing");
  await press("#sixteenth-toward-gallery-reciprocal");
  await expectStation(page,"gallery-reciprocal","walking");
  await press("#sixteenth-toward-crossing");
  await press("#sixteenth-toward-pedal-valve");
  await expectStation(page,"pedal-valve","walking");

  await press("#sixteenth-observe-card");
  const card = page.locator('#sixteenth-office-geometry[data-card="pedal"][data-posture="walking"]');
  await card.waitFor();
  await press("#sixteenth-working-return");
  await expectStation(page,"pedal-valve","walking");
  await press("#sixteenth-observe-stand");
  const exterior = page.locator('#sixteenth-office-geometry[data-exterior-address="EIGHT/exterior/pedal"]');
  await exterior.waitFor();
  assert.notDeepEqual(
    JSON.parse(await page.locator("#sixteenth-exterior-inner").getAttribute("data-world-path")),
    JSON.parse(await page.locator("#sixteenth-exterior-outer").getAttribute("data-world-path")),
  );
  await press('#fourteenth-readback [data-fourteenth-action="exterior-reciprocal"][data-stand="gallery"]');
  await page.locator('#sixteenth-office-geometry[data-exterior-address="EIGHT/exterior/gallery"]').waitFor();
  await press('#fourteenth-readback [data-fourteenth-action="exterior-reciprocal"][data-stand="pedal"]');
  await exterior.waitFor();
  await press("#sixteenth-working-return");
  await expectStation(page,"pedal-valve","walking");

  await press("#sixteenth-observe-rehearsal");
  await page.locator('#fifteenth-section[data-phase="rest"][data-contact="false"]').waitFor();
  await press("#fifteenth-pivot");
  await press("#fifteenth-step");
  await press("#fifteenth-lower");
  await page.locator('#fifteenth-section[data-phase="down-under"][data-contact="true"][data-valve="closed"]').waitFor();
  await press("#fifteenth-return");
  await expectStation(page,"pedal-valve","walking");

  await press("#sixteenth-observation-return");
  await page.locator(observation).waitFor({state:"detached"});
  await page.locator("#sixteenth-open-observationing").waitFor();
  assert.equal(await page.locator(scene).getAttribute("data-azimuth"),oldBearing);
  assert.deepEqual(await material(page),before);
  assert.deepEqual(await grounding(page),fountain);
}

function holdNativeFurnishing(page) {
  let observed;
  const waiting = new Promise(resolve => { observed = resolve; });
  const route = page.routeWebSocket("**/live/websocket*", socket => {
    const server = socket.connectToServer();
    socket.onMessage(message => {
      if (typeof message === "string" && message.includes('"material_stage_native"')) {
        observed(() => server.send(message));
      } else {
        server.send(message);
      }
    });
  });
  return {route, waiting};
}

async function author(page, press, nativeFurnishing) {
  await press("#fourteenth-pull");
  await press("#fourteenth-ground");
  await page.locator("#fountain-scope").selectOption("personal");
  await press("#fountain-ground");
  await press("#fountain-poof");
  await press("#fountain-quick-garden");
  await press("#fountain-approach > summary");
  await page.locator("#fountain-pittoning-file").selectOption("garden-notes");
  await page.locator("#fountain-pittoning-bearing").selectOption("XT TOWARD YT");
  await press("#fountain-pittoning-appoint");
  await page.locator("#fountain-pittoning-standing").waitFor();
  const source = (await grounding(page)).pittoning;
  assert.equal(source.file.id,"garden-notes");
  assert.equal(source.bearing,"XT TOWARD YT");
  assert.deepEqual(source.approach.zero,authority.zero);
  assert.deepEqual(source.approach.one,authority.one);

  await press("#fourteenth-puff");
  await page.locator('#fourteenth-machine[data-phase="within"]').waitFor();
  await press('.fourteenth-door[data-room="ROOMING/01"]');
  await press("#fourteenth-poof");
  await page.locator('#fourteenth-machine[data-phase="pocketing"]').waitFor();
  await press("#fourteenth-fashion");
  const release = await Promise.race([
    nativeFurnishing.waiting,
    delay(10_000, null, {ref:false}).then(() => { throw new Error("Phoenix did not receive the native Seat furnishing request."); }),
  ]);
  assert.notEqual(await page.locator("#machine-story").getAttribute("data-in-aperture"),"true");
  release();
  await page.locator('#machine-story[data-in-aperture="true"]').waitFor({state:"visible"});
  assert.equal(await page.locator("#machine-native-field").inputValue(),"seat");
  await page.locator("#machine-words").fill("Sixteenth exact ordinary Human witness");
  await press("#machine-prepare");
  await page.locator('#machine-material-state[data-phase="staging"], #machine-material-notice').first()
    .waitFor({state:"attached"});
  assert.equal((await material(page)).phase,"staging",await page.locator("#machine-material-notice").allTextContents());
  const retained = (await material(page)).draft;
  await press("#machine-qualify");
  await page.locator("#machine-fifteenth-contact").waitFor();
  const held = (await material(page)).standing;
  assert.equal(held.term,retained.term);
  assert.equal(held.text,retained.text);
  assert.equal(held.grounding.appointment.id,source.id);
  assert.equal(held.passage.occupiedReceipt,null);
  assert.equal(held.physicalPassage.margin,-.15);

  const counterpart = await page.context().newPage();
  try {
    await mounted(counterpart,new URL("/machine/tf",machine).href);
    assert.deepEqual((await material(counterpart)).standing,held);
    const viewB = selector => counterpart.locator(selector).click();
    const group = await openObservationing(counterpart,viewB);
    assert.equal(await group.getAttribute("data-appointment"),source.id);
    assert.equal(await group.getAttribute("data-material"),held.term);
    await viewB("#sixteenth-observation-return");
    assert.deepEqual((await material(counterpart)).standing,held);
  } finally {
    await counterpart.close();
  }
}

try {
  for (const scenario of [
    {viewport:{width:1180,height:920},hasTouch:false},
    {viewport:{width:390,height:844},hasTouch:true,isMobile:true,deviceScaleFactor:2},
    {viewport:{width:844,height:390},hasTouch:true,isMobile:true,deviceScaleFactor:2},
  ]) {
    const context = await browser.newContext(scenario);
    const page = await context.newPage();
    const nativeFurnishing = scenario.hasTouch ? null : holdNativeFurnishing(page);
    if (nativeFurnishing) await nativeFurnishing.route;
    const problems = [];
    page.on("pageerror",error => problems.push(error.message));
    const press = selector => scenario.hasTouch ? page.locator(selector).tap() : page.locator(selector).click();
    try {
      await mounted(page);
      await page.locator("#fourteenth-pull").waitFor();
      assert.equal(await page.locator("#sixteenth-readying-inscription").textContent().then(value => value.trim().replace(/\s+/g," ")),
        "THE MACHINE STANDS TOWARD THIS ONE CONSTITUTIONING HUMAN FROM HERE WITHIN THIS ONE READying-MENTING POSTURE.");
      assert.equal(await page.locator(observation).count(),0);
      await observe(page,press,true);
      if (nativeFurnishing) await author(page,press,nativeFurnishing);
      assert.deepEqual(problems,[]);
      console.log(`Sixteenth connected appliance ${scenario.viewport.width}×${scenario.viewport.height}: exact Observationing and Return${scenario.hasTouch ? "" : " with authored A / reciprocal B"}.`);
    } finally {
      await context.close();
    }
  }
} finally {
  await browser.close();
}
