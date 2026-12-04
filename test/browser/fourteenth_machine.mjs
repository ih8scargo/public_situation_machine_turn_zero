import assert from "node:assert/strict";
import {readFile} from "node:fs/promises";

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const office = new URL(process.env.FOURTEENTH_MACHINE_URL || "http://127.0.0.1:4326/machine");
assert.equal(office.hostname,"127.0.0.1");
assert.equal(office.pathname,"/machine");
assert.notEqual(office.port,"4310","The authoring witness requires a disposable private candidate.");
const expected = process.env.FOURTEENTH_EXPECT_BUILD;
if (process.env.FOURTEENTH_ALLOW_DEVELOPING !== "1") {
  assert.match(expected || "", /^[0-9a-f]{40}$/i, "Supply the exact disposable candidate build.");
} else {
  assert.equal(expected,"fourteenth-developing");
}

const measures = JSON.parse(await readFile(new URL(
  "../../docs/architecture/inspectioning/machine-atlas/third/measurements.json",import.meta.url
)));
const doors = measures.reinspection.roomings;
const launch = {executablePath: process.env.STEERING_CHROMIUM};
if (process.env.FOURTEENTH_CHROMIUM_NO_SANDBOX === "1") launch.args = ["--no-sandbox"];
const browser = await chromium.launch(launch);
const scene = "#fourteenth-aperture";
const surface = "#fourteenth-machine";
const standing = "#machine-material-state";
const paths = ["#fourteenth-xt-yt","#fourteenth-here-face"];
const layoutModes = [
  {width:1180,height:920,touch:false},
  {width:390,height:844,touch:true},
  {width:844,height:390,touch:true},
];

async function waitPhase(page, phase) {
  await page.locator(`${surface}[data-phase="${phase}"]`).waitFor({state:"attached"});
}

async function termRegister(page) {
  return JSON.parse(await page.locator(standing).getAttribute("data-state"));
}

function controls(page, touch) {
  return selector => touch ? page.locator(selector).tap() : page.locator(selector).click();
}

async function connected(page, url = office.href) {
  await page.goto(url);
  await page.waitForFunction(() => window.liveSocket?.isConnected() === true);
  assert.equal(await page.locator("#human-machine").getAttribute("data-build"),expected);
}

async function rest(page) {
  await waitPhase(page,"rest");
  assert.match(await page.locator("h1").textContent(),/YOUR VERY OWN SITUATIONING DOLLHOUSE THEATRE FROM HERE/);
  assert.equal(await page.locator("#fourteenth-pull").textContent(),"PULL THE TAB TO STAND OPEN THE TOY BOX FROM HERE.");
  assert.equal(await page.locator("#machine-equivalent-controls").count(),0);
  assert.equal(await page.locator("#machine-viewer").isVisible(),false);
  for (const path of paths) await page.locator(path).waitFor({state:"attached"});
  assert.ok(await page.locator("#fourteenth-here-face").isVisible());
  const shape = await page.locator("#fourteenth-xt-yt").evaluate(node => {
    const [top,bottom] = node.getAttribute("points").split(" ").map(value => value.split(",").map(Number));
    const surface = node.ownerSVGElement.viewBox.baseVal;
    return {top,bottom,middle:surface.width / 2,display:getComputedStyle(node).stroke};
  });
  assert.equal(shape.top[0],shape.middle,"Appointed Looking DOWN is centered on actual painted NINTH.");
  assert.equal(shape.bottom[0],shape.middle);
  assert.ok(shape.top[1] < shape.bottom[1] && shape.display !== "none");
  const ribbon = await page.locator("#fourteenth-ribbon-seam").evaluate(node => {
    const area = node.getBBox();
    return {bottom: area.y + area.height, top: area.y, source: node.dataset.source,
      world: JSON.parse(node.dataset.world), height: node.ownerSVGElement.viewBox.baseVal.height};
  });
  assert.equal(ribbon.source, "AI:seam");
  assert.deepEqual(ribbon.world, [[1,2.4,-1],[5,2.4,-1]]);
  assert.ok(ribbon.top > ribbon.height * .75 && ribbon.bottom < ribbon.height);
  const here = page.locator("#fourteenth-barring-here");
  assert.equal(await here.textContent(), "HERE");
  assert.notEqual(await here.getAttribute("data-source"), ribbon.source);
  const box = await page.locator(scene).boundingBox();
  assert.ok(box && Math.abs(box.width-box.height) < 1.1);
  assert.ok(await page.locator("#fourteenth-pull").isVisible());
}

async function pointerStroke(page,direction) {
  const bounds = await page.locator(scene).boundingBox();
  const startX = bounds.x + bounds.width * .5;
  const startY = bounds.y + bounds.height * .44;
  await page.mouse.move(startX,startY);
  await page.mouse.down();
  await page.mouse.move(startX+direction[0]*bounds.width/8,startY+direction[1]*bounds.height/8,{steps:8});
  await page.mouse.up();
}

async function startThroughRoom(page, press, touch) {
  await press("#fourteenth-pull");
  await waitPhase(page,"pulled");
  const graph = await page.locator("#fourteenth-here-face").getAttribute("data-world");
  assert.equal(JSON.parse(graph).length,5,"Pulled HERE is the complete registered face.");
  if (!touch) {
    await pointerStroke(page,[0,-1]);
    await waitPhase(page,"pulled");
  }
  await press("#fourteenth-puff");
  await waitPhase(page,"within");
  if (!touch) {
    const start = Number(await page.locator(scene).getAttribute("data-azimuth"));
    await pointerStroke(page,[-1,0]);
    const yt = Number(await page.locator(scene).getAttribute("data-azimuth"));
    assert.ok(Math.abs(yt-(start-45)) < .25,"Actual YT motion consumes the signed aperture extent.");
    await pointerStroke(page,[1,0]);
    const returned = Number(await page.locator(scene).getAttribute("data-azimuth"));
    assert.ok(Math.abs(returned-start) < .25,"XT returns to the same signed source address.");
  }
  const portal = ".fourteenth-door[data-room='ROOMING/01']";
  await page.locator(portal).waitFor({state:"visible"});
  assert.equal(Number(await page.locator(portal).getAttribute("data-source-bearing")),doors[0].angle);
  await press(portal);
  await waitPhase(page,"rooming");
  assert.equal(await page.locator(surface).getAttribute("data-room"),"ROOMING/01");
  assert.equal(await page.locator("#fourteenth-fashion").count(),0,"Selection PUFF does not furnish POOF or RE-STEP.");
  assert.equal(JSON.parse(await page.locator("#fourteenth-two-cross").getAttribute("data-world")).length,5);
  await press("#fourteenth-poof");
  await waitPhase(page,"pocketing");
}

async function blockEarlyField(page) {
  const refused = await page.evaluate(async () => {
    const hook = document.querySelector("#fourteenth-machine");
    const view = window.liveSocket.getViewByEl(hook.closest("[data-phx-session]"));
    const {reply} = await view.pushHookEvent(hook,null,"fourteenth_pose",{action:"poof",room:"ROOMING/01"});
    return reply;
  });
  assert.equal(refused.ok,false);
  assert.equal(refused.pose.phase,"rest");
  await waitPhase(page,"rest");
  assert.equal(await page.locator("#fourteenth-fashion").count(),0);
}

async function examineOrdinary(page, mode) {
  const press = controls(page,mode.touch);
  await connected(page);
  await rest(page);
  const initial = await termRegister(page);
  // Explicit refusal against a premature POOF from the connected ordinary. The
  // diagnostic link must not be needed for any successful UI operation here.
  if (!mode.touch) await blockEarlyField(page);
  await press("#fourteenth-alcove");
  assert.match(await page.locator("#fourteenth-readback").textContent(),/HERE YOU MAY SIT WITHIN RESTFULLYINGINGLYMENT/);
  await press("#fourteenth-sitting");
  assert.match(await page.locator("#fourteenth-readback").textContent(),/WHAT ARE YOU SITTING WITH WITHIN YOUR SITUATIONING FROM HERE/);
  await press("#fourteenth-silent-return");
  await press("#fourteenth-diorama");
  assert.ok(await page.locator("#machine-viewer").isVisible());
  await page.locator("#conjoint-scene [data-fourteenth-geometry]").first().waitFor({state:"attached"});
  await press("#fourteenth-leave-diorama");
  await rest(page);
  assert.equal((await termRegister(page)).revision, initial.revision);
  await startThroughRoom(page,press,mode.touch);
  await press("#fourteenth-cob");
  assert.match(await page.locator("#fourteenth-readback").textContent(),/Table-center Fashioning awaits RE-STEP/);
  await press("#fourteenth-pan");
  assert.match(await page.locator("#fourteenth-readback").textContent(),/Station 24 · signed margin −0.15 extent/);
  await press("#fourteenth-silent-return");
  await press("#fourteenth-rail");
  assert.equal(await page.locator(".fourteenth-stations > li").count(),207);
  await press("#fourteenth-gauge-station");
  assert.match(await page.locator("#fourteenth-readback").textContent(),/THIS ONE OSCILLATIONING AIRINESS GAUGE/);
  assert.equal(await page.locator(".fourteenth-gauge-section polyline").count(),3);
  await press("#fourteenth-gauge-next");
  assert.match(await page.locator("#fourteenth-readback").textContent(),/Signed Sectioning 13/);
  await press("#fourteenth-silent-return");
  assert.equal((await termRegister(page)).revision, initial.revision);
  if (mode.touch) return;

  await press("#fourteenth-fashion");
  await page.locator("#machine-words").waitFor({state:"visible"});
  assert.equal(await page.locator("#machine-native-field").inputValue(),"seat");
  const authored = "  Exact Fourteenth ordinary TERM.  ";
  await page.locator("#machine-words").fill(authored);
  await press("#machine-prepare");
  await page.locator(`${standing}[data-phase="staging"]`).waitFor({state:"attached"});
  const drafted = await termRegister(page);
  assert.equal(drafted.draft.text,authored);
  assert.equal(drafted.standing,null);
  const plane = JSON.parse(await page.locator("#machine-prospective-back-plane").getAttribute("data-origin"));
  await press("#machine-qualify");
  await page.locator(`${standing}[data-phase="qualified"]`).waitFor({state:"attached"});
  const qualified = await termRegister(page);
  assert.equal(qualified.standing.term,drafted.draft.term);
  assert.equal(qualified.standing.text,authored);
  assert.equal(qualified.standing.physicalPassage.station,24);
  assert.equal(qualified.standing.passage.occupiedReceipt,null);
  assert.deepEqual(JSON.parse(await page.locator("#machine-fourteenth-clasp").getAttribute("data-origin")),plane);
  const course = JSON.parse(await page.locator("#machine-fourteenth-clasp").getAttribute("data-course"));
  assert.ok(course.length >= 3);

  const B = new URL(office.href);
  B.pathname += "/tf";
  const second = await page.context().newPage();
  try {
    await connected(second,B.href);
    await second.locator("#fourteenth-read-material").waitFor({state:"visible"});
    await second.locator("#fourteenth-read-material").click();
    assert.equal(await second.locator("#machine-fourteenth-clasp").getAttribute("data-term"),qualified.standing.term);
    assert.equal((await termRegister(second)).standing.text,authored);
    await page.locator("#machine-words").fill("Further particular words from A");
    await page.locator("#machine-wedging").selectOption("toward");
    await press("#machine-prepare");
    await page.locator("#machine-prior-standing").waitFor({state:"visible"});
    assert.notDeepEqual(JSON.parse(await page.locator("#machine-prospective-back-plane").getAttribute("data-origin")),plane);
    const stillB = await termRegister(second);
    assert.equal(stillB.standing.term,qualified.standing.term);
    assert.equal(stillB.standing.text,authored);
    assert.equal(await second.locator("#machine-fourteenth-clasp").getAttribute("data-term"),qualified.standing.term);
  } finally {
    await second.close();
  }
}

try {
  for (const mode of layoutModes.filter(mode => !process.env.FOURTEENTH_WITNESS_TOUCH_ONLY || mode.touch)) {
    const context = await browser.newContext({viewport:{width:mode.width,height:mode.height},hasTouch:mode.touch,isMobile:mode.touch});
    const page = await context.newPage();
    const failures = [];
    page.on("pageerror",failure => failures.push(failure.message));
    try {
      await examineOrdinary(page,mode);
      assert.deepEqual(failures,[]);
      console.log(`Fourteenth ordinary ${mode.width}x${mode.height}, ${mode.touch ? "touch" : "pointer"} verified.`);
    } finally {
      await context.close();
    }
  }
} finally {
  await browser.close();
}
