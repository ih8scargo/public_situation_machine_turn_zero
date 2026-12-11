import assert from "node:assert/strict";
import {readFile} from "node:fs/promises";

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const route = new URL(process.env.FIFTEENTH_MACHINE_URL || "http://127.0.0.1:4326/machine");
const expected = process.env.FIFTEENTH_EXPECT_BUILD;
assert.equal(route.hostname, "127.0.0.1");
assert.equal(route.pathname, "/machine");
assert.notEqual(route.port, "4310", "The ordinary authoring witness uses a disposable private candidate.");
if (process.env.FIFTEENTH_ALLOW_DEVELOPING === "1") {
  assert.equal(expected,"fifteenth-developing");
} else {
  assert.match(expected || "", /^[0-9a-f]{40}$/i, "Supply the exact disposable Fifteenth build.");
}

const authority = JSON.parse(await readFile(new URL(
  "../../docs/architecture/inspectioning/one-working-machine/fifteenth-contraption-authority.json",
  import.meta.url,
)));
const launch = {executablePath: process.env.STEERING_CHROMIUM};
if (process.env.FIFTEENTH_CHROMIUM_NO_SANDBOX === "1") launch.args = ["--no-sandbox"];
const browser = await chromium.launch(launch);
const app = "#fourteenth-machine";
const scene = "#fourteenth-aperture";
const diagram = "#fifteenth-section";
const materialPanel = "#machine-material-state";

async function standing(page) {
  return JSON.parse(await page.locator(materialPanel).getAttribute("data-state"));
}

async function fountain(page) {
  return JSON.parse(await page.locator("#machine-fountain").getAttribute("data-fountain-reading"));
}

async function mounted(page, url = route.href) {
  await page.goto(url);
  await page.waitForFunction(() => window.liveSocket?.isConnected() === true);
  assert.equal(await page.locator("#human-machine").getAttribute("data-build"), expected);
}

async function readSection(page, phase) {
  const section = page.locator(`${diagram}[data-phase="${phase}"]`);
  await section.waitFor();
  return section.evaluate(node => ({
    origin:JSON.parse(node.dataset.cameraOrigin),
    target:JSON.parse(node.dataset.cameraTarget),
    center:JSON.parse(node.dataset.crossCenter),
    corners:JSON.parse(node.dataset.crossCorners),
    plane:JSON.parse(node.dataset.tablePlane),
    line:JSON.parse(node.dataset.linePoints),
    stroke:Number(node.dataset.pedalTravel),
    contact:node.dataset.contact,
    valve:node.dataset.valve,
    view:node.dataset.view,
    material:node.dataset.material,
    under:node.dataset.materialUnder,
  }));
}

async function openToyBox(page, press, pointer) {
  await press("#fourteenth-rail");
  await press("#fifteenth-open-toy-box");
  const button = page.locator("#fifteenth-station-pedal");
  await button.waitFor();

  const source = await button.getAttribute("data-address");
  await button.evaluate(node => { node.dataset.address = "substituted/toy/station"; });
  await press("#fifteenth-station-pedal");
  assert.equal(await page.locator("#fifteenth-retained-disc").count(), 0);
  await button.evaluate((node, address) => { node.dataset.address = address; }, source);

  if (pointer) {
    const grip = page.locator("#fourteenth-cob");
    await grip.scrollIntoViewIfNeeded();
    const origin = await grip.boundingBox();
    const target = await page.locator('.fifteenth-disc[data-office="pedal"] circle').first().boundingBox();
    assert.ok(origin && target);
    await page.mouse.move(origin.x+origin.width/2, origin.y+origin.height/2);
    await page.mouse.down();
    await page.mouse.move(target.x+target.width/2,target.y+target.height/2,{steps:12});
    await page.mouse.up();
  } else {
    await press("#fifteenth-station-pedal");
  }
  const disc = page.locator("#fifteenth-retained-disc");
  await disc.waitFor();
  assert.equal(await disc.getAttribute("data-address"), source);
  assert.match(await disc.getAttribute("data-thing"), /restep-pedal/);
  assert.equal(await disc.getAttribute("data-needle"), "needle");
  assert.match(await page.locator("#fourteenth-readback").textContent(), /appointed pedal makes its Seat Pan contact/);
  return source;
}

async function rehearse(page, press, touch) {
  const before = await standing(page);
  const beforeFountain = await fountain(page);
  const beforeBearing = await page.locator(scene).getAttribute("data-azimuth");
  const originalDisc = await openToyBox(page, press, !touch);
  await press("#fifteenth-start");

  const still = await readSection(page,"rest");
  assert.deepEqual(still.origin, authority.camera.origin);
  assert.deepEqual(still.target, authority.camera.toward);
  assert.equal(still.corners.length, 4);
  assert.ok(still.corners.every(point => point[1] === still.plane[1]));
  assert.equal(Math.hypot(...still.corners[0].map((point,i)=>point-still.corners[1][i])),2);
  assert.equal(still.stroke,0);
  assert.equal(still.contact,"false");
  assert.equal(still.valve,"unchanged");

  const refused = await page.evaluate(async () => {
    const hook = document.querySelector("#fourteenth-machine");
    const view = window.liveSocket.getViewByEl(hook.closest("[data-phx-session]"));
    const {reply} = await view.pushHookEvent(hook,null,"fifteenth_rehearsal",{action:"lower"});
    return reply;
  });
  assert.equal(refused.ok,false);
  assert.equal(refused.contact,false);
  assert.equal(refused.valve,"unchanged");

  await press("#fifteenth-camera");
  const overhead = await readSection(page,"rest");
  assert.equal(overhead.view,"camera");
  assert.deepEqual(overhead.line, still.line);
  assert.deepEqual(overhead.origin, still.origin);
  const crossPath = await page.locator('polyline[data-part="projectioning-cross"]').first().getAttribute("points");
  assert.equal(new Set(crossPath.split(" ")).size,4,"the invariant Camera reveals the complete TWO square");
  await press("#fifteenth-camera");

  await press("#fifteenth-pivot");
  const pivot = await readSection(page,"pivot");
  assert.notDeepEqual(pivot.line,still.line);
  assert.equal(pivot.contact, "false");

  await press("#fifteenth-step");
  const through = await readSection(page,"crossing");
  assert.ok(through.line.some(point=>point[1] < through.plane[1]));
  assert.ok(through.line.some(point=>point[1] > through.plane[1]));
  assert.equal(through.contact, "false");
  assert.equal(through.valve, "unchanged");

  await press("#fifteenth-lower");
  const under = await readSection(page,"down-under");
  assert.equal(under.contact,"true");
  assert.equal(under.valve,"closed");
  assert.ok(under.line.every(point=>point[1] < under.plane[1]));
  assert.ok(under.stroke > 0);
  const native = JSON.parse(await page.locator('[data-part="native-seat-pan-refusal"]').first().getAttribute("data-world"));
  assert.ok(native.some(point=>point.every((coordinate,i)=>coordinate === authority.nativeRefusal.hit[i])));

  await press("#fifteenth-regard");
  const regard = await readSection(page,"upstanding");
  assert.equal(regard.view,"camera");
  assert.deepEqual(regard.line, under.line);
  for (const phase of [pivot,through,under,regard]) {
    assert.deepEqual(phase.origin, still.origin);
    assert.deepEqual(phase.target, still.target);
    assert.equal(phase.material, still.material);
  }
  await press(".fifteenth-gauge-office summary");
  await page.locator("#fifteenth-gauge-comparison").waitFor();
  const gaugeActual = await page.locator("#fifteenth-gauge-actual").getAttribute("data-world");
  const gaugeProjected = await page.locator("#fifteenth-gauge-projected").getAttribute("data-world");
  assert.notEqual(gaugeActual,gaugeProjected,"actual and projected curves retain different ordinates");
  await press("#fifteenth-gauge-next");
  assert.match(await page.locator(".fifteenth-gauge-office").textContent(), /Sectioning 13/);

  await press("#fifteenth-return");
  await page.locator(diagram).waitFor({state:"detached"});
  assert.equal(await page.locator("#fifteenth-retained-disc").getAttribute("data-address"),originalDisc);
  assert.equal(await page.locator(scene).getAttribute("data-azimuth"),beforeBearing);
  assert.deepEqual(await standing(page), before);
  assert.deepEqual(await fountain(page), beforeFountain);
  await press("#fourteenth-silent-return");
}

async function appointOpenValve(page, press) {
  await press("#fourteenth-ground");
  await page.locator("#fountain-scope").selectOption("personal");
  await press("#fountain-ground");
  await press("#fountain-poof");
  await page.locator("#fountain-poof-standing").waitFor();
  await page.locator("#fountain-room").evaluate(node => { node.open = true; });
  await press("#fountain-folder-garden");
  await page.locator("#fountain-source").selectOption("garden-notes");
  await page.locator("#fountain-name").fill("A native Fifteenth resource");
  await page.locator("#fountain-toward").fill("Toward the appointed Table");
  await page.locator("#fountain-bearing").selectOption("ALONG THROUGH");
  await page.locator("#fountain-what-for").fill("Read the appointed Planting Room source");
  await press("#fountain-appoint");
  await page.locator('#fountain-appointed-from[data-resource="garden-notes"]').waitFor();
  await press("#fountain-open");
  await page.locator('#fountain-lockings[data-incoming="true"][data-outgoing="false"]').waitFor();
  const retained = await fountain(page);
  assert.equal(retained.lockings.incoming,true);
  return retained;
}

async function comeAboard(page, press) {
  await press("#fourteenth-puff");
  await page.locator(`${app}[data-phase="within"]`).waitFor();
  const enclosed = page.locator('[data-fifteenth-envelope="true"]');
  assert.deepEqual(JSON.parse(await enclosed.getAttribute("data-inherited-conflicts")),
    ["ROOMING/03","ROOMING/04","ROOMING/05","ROOMING/06"]);
  await press('.fourteenth-door[data-room="ROOMING/01"]');
  await press("#fourteenth-poof");
  await page.locator(`${app}[data-phase="pocketing"]`).waitFor();
}

async function inspect(page, touch) {
  const press = selector => touch ? page.locator(selector).tap() : page.locator(selector).click();
  await mounted(page);
  await page.locator("#fourteenth-pull").waitFor();
  assert.equal(await page.locator(diagram).count(),0);
  await press("#fourteenth-pull");

  const oldFountain = touch ? null : await appointOpenValve(page, press);
  await comeAboard(page, press);

  if (touch) {
    await rehearse(page, press, true);
    return;
  }
  await press("#fourteenth-fashion");
  await page.locator("#machine-words").fill("Exact Fifteenth A material");
  await press("#machine-prepare");
  await page.locator(`${materialPanel}[data-phase="staging"]`).waitFor({state:"attached"});
  const draft = (await standing(page)).draft;
  await press("#appliance-fashion-close");
  await rehearse(page, press, false);
  assert.equal((await standing(page)).draft.term,draft.term);
  assert.deepEqual((await fountain(page)).lockings,oldFountain.lockings);

  await press("#fourteenth-fashion");
  await press("#machine-qualify");
  const contact = page.locator('#machine-fifteenth-contact[data-valve-closed="true"]');
  await contact.waitFor();
  const course = JSON.parse(await contact.getAttribute("data-course"));
  const held = (await standing(page)).standing;
  assert.equal(held.term,draft.term);
  assert.equal(held.text,draft.text);
  assert.equal(held.passage.occupiedReceipt,null);
  assert.equal(held.physicalPassage.station,24);
  assert.equal(held.physicalPassage.margin,-.15);
  assert.ok(course.length >= 3);
  assert.deepEqual(JSON.parse(await contact.getAttribute("data-contact")),[3.175,1.10,-3]);
  await page.locator('#fountain-lockings[data-incoming="false"]').waitFor({state:"attached"});
  assert.equal((await fountain(page)).lockings.incoming,false);
  assert.equal((await fountain(page)).lockings.outgoing,oldFountain.lockings.outgoing);

  const destination = new URL(route.href);
  destination.pathname += "/tf";
  const second = await page.context().newPage();
  try {
    await mounted(second,destination.href);
    await second.locator("#fourteenth-read-material").click();
    assert.equal((await standing(second)).standing.term,held.term);
    await page.locator("#machine-words").fill("A later prospective Fifteenth TERM");
    await press("#machine-prepare");
    await page.locator("#machine-prior-standing").waitFor();
    assert.deepEqual((await standing(second)).standing,held);
  } finally {
    await second.close();
  }
}

try {
  for (const [width,height,touch] of [[1180,920,false],[390,844,true],[844,390,true]]) {
    const context = await browser.newContext({viewport:{width,height},hasTouch:touch,isMobile:touch});
    const page = await context.newPage();
    const failures = [];
    page.on("pageerror",error=>failures.push(error.message));
    try {
      await inspect(page,touch);
      assert.deepEqual(failures,[]);
      console.log(`Fifteenth ordinary ${width}×${height}: ${touch ? "touch" : "pointer"}, exact Toy Box Return and finite Contraption.`);
    } finally {
      await context.close();
    }
  }
} finally {
  await browser.close();
}
