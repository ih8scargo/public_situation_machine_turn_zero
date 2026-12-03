import assert from "node:assert/strict";
import {composeSeventeenthPurchase} from "../../docs/architecture/inspectioning/one-working-machine/seventeenth-purchase.mjs";

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const route = new URL(process.env.SEVENTEENTH_MACHINE_URL || "http://127.0.0.1:4328/machine");
const build = process.env.SEVENTEENTH_EXPECT_BUILD || "";
assert.equal(route.hostname,"127.0.0.1");
assert.equal(route.pathname,"/machine");
assert.notEqual(route.port,"4310","The ordinary authoring witness uses an isolated private appliance.");
if (process.env.SEVENTEENTH_ALLOW_DEVELOPING === "1") assert.equal(build,"seventeenth-developing");
else assert.match(build,/^[a-f0-9]{40}$/i,"Supply the exact Seventeenth candidate.");

const launch = {executablePath:process.env.STEERING_CHROMIUM};
if (process.env.SEVENTEENTH_CHROMIUM_NO_SANDBOX === "1") launch.args = ["--no-sandbox"];
const browser = await chromium.launch(launch);
const plate = "#seventeenth-aperture";
const readback = "#fourteenth-readback";
const aperture = "#fourteenth-opening";
const scene = "#fourteenth-aperture";
const root = "#fourteenth-machine";
const readying = "THE MACHINE STANDS TOWARD THIS ONE CONSTITUTIONING HUMAN FROM HERE WITHIN THIS ONE READying-MENTING POSTURE.";

const material = page => page.locator("#machine-material-state").getAttribute("data-state").then(JSON.parse);
const grounding = page => page.locator("#machine-fountain").getAttribute("data-fountain-reading").then(JSON.parse);

async function mount(page,url=route.href) {
  await page.goto(url);
  await page.waitForFunction(() => window.liveSocket?.isConnected() === true);
  assert.equal(await page.locator("#human-machine").getAttribute("data-build"),build);
}

async function atCard(page,id) {
  const card=page.locator(`${plate}[data-card="${id}"]`);
  await card.waitFor();
  return card;
}

async function openReading(page,press) {
  if (!(await page.locator("#seventeenth-open").isVisible())) await press("#fourteenth-rail");
  await press("#seventeenth-open");
  return atCard(page,"index");
}

async function plainRegarding(page,press) {
  const square = await page.locator(aperture).boundingBox();
  assert.ok(square && Math.abs(square.width-square.height) < 1);
  const before = await material(page);
  const ground = await grounding(page);
  const angle = await page.locator(scene).getAttribute("data-azimuth");
  await openReading(page,press);

  const svgPick = `${plate} .seventeenth-pick[data-subject="here"] circle:first-of-type`;
  await press(svgPick);
  const firstFace = await atCard(page,"here");
  const sameAddress = await firstFace.getAttribute("data-address");
  assert.equal(sameAddress,"EIGHT/exterior/here");
  const trace = firstFace.locator('[data-part="rail-extension"]');
  const points = JSON.parse(await trace.getAttribute("data-world-path"));
  const inner = JSON.parse(await firstFace.locator('[data-part="inner-face"]').getAttribute("data-world-path"));
  const outer = JSON.parse(await firstFace.locator('[data-part="outer-face"]').getAttribute("data-world-path"));
  assert.equal(points.length,3);
  assert.notDeepEqual(inner,outer);
  assert.match(await page.locator(readback).textContent(),/Native finite face incidences. Inner 0 · outer 0/);

  const toward = page.locator("#seventeenth-traverse-needle");
  const nextAddress = await toward.getAttribute("data-address");
  await toward.evaluate(node => { node.dataset.address="substituted/exterior"; });
  await press("#seventeenth-traverse-needle");
  await atCard(page,"here");
  await toward.evaluate((node,address) => { node.dataset.address=address; },nextAddress);
  await press("#seventeenth-traverse-needle");
  await atCard(page,"needle");
  await press("#seventeenth-traverse-here");
  assert.equal(await (await atCard(page,"here")).getAttribute("data-address"),sameAddress);

  const index = `${readback} [data-fourteenth-action="seventeenth-index"]`;
  await press(index);
  await press("#seventeenth-elect-knee-scissoring");
  const scissor = await atCard(page,"knee-scissoring");
  const hip = await scissor.getAttribute("data-hip");
  const opening = Number(await scissor.getAttribute("data-opening"));
  const coordinates = await scissor.locator(".seventeenth-active").evaluateAll(paths=>paths.map(path=>path.dataset.worldPath));
  await press("#seventeenth-scissor-1");
  assert.equal(await scissor.getAttribute("data-hip"),hip);
  assert.notEqual(Number(await scissor.getAttribute("data-opening")),opening);
  const retained = await scissor.locator(".seventeenth-baseline").evaluateAll(paths=>paths.map(path=>path.dataset.worldPath));
  assert.deepEqual(retained,coordinates);
  await press("#seventeenth-view-overhead");
  assert.equal(await scissor.getAttribute("data-view"),"overhead");
  assert.deepEqual(await scissor.locator(".seventeenth-baseline").evaluateAll(paths=>paths.map(path=>path.dataset.worldPath)),retained);
  await press(index);
  await press("#seventeenth-elect-reliable-points");
  const pointsCard = await atCard(page,"reliable-points");
  assert.equal(await pointsCard.getAttribute("data-reliable-count"),"4");
  await press(index);
  await press("#seventeenth-elect-lanterning");
  const lanterning = await atCard(page,"lanterning");
  const captionFits = await lanterning.locator(".seventeenth-caption").evaluate(caption => {
    const bounds = caption.getBBox();
    const circle = caption.ownerSVGElement.querySelector("#fourteenth-circle circle");
    const {cx,cy,r} = Object.fromEntries(["cx","cy","r"].map(key => [key,Number(circle.getAttribute(key))]));
    return [bounds.x,bounds.x + bounds.width].every(x =>
      [bounds.y,bounds.y + bounds.height].every(y => Math.hypot(x - cx,y - cy) + 2 <= r));
  });
  assert.ok(captionFits,"The full Lanterning title must remain legible inside the appointed circle.");
  const ray = await lanterning.locator('[data-part="human-regarding-ray"]').getAttribute("data-world-path");
  const light = await lanterning.locator('[data-part="accompanying-light"]').getAttribute("data-world-path");
  assert.notEqual(ray,light);
  assert.equal(await lanterning.locator('[data-part="table-reliable-points"]').count(),4);
  for (const id of ["pointing-able-thing","snail-house-eye","table-camera"])
    assert.equal(await lanterning.locator(`[data-part="${id}"]`).count(),1);
  await press("#seventeenth-footing-Little-ROUNDING-Footing--12");
  await press("#seventeenth-mode-steady");
  assert.equal(Number(await lanterning.getAttribute("data-lean")),0);
  await press("#seventeenth-mode-xt");
  const xt = Number(await lanterning.getAttribute("data-lean"));
  await press("#seventeenth-mode-yt");
  const yt = Number(await lanterning.getAttribute("data-lean"));
  const readings = composeSeventeenthPurchase({footing:"Little ROUNDING Footing /12"}).lanterning.values;
  assert.ok(Math.abs(xt-readings.xt) < 1e-12);
  assert.ok(Math.abs(yt-readings.yt) < 1e-12);
  assert.notEqual(xt,yt);
  assert.equal(await lanterning.getAttribute("data-mode"),"yt");
  await press(index);
  await press("#seventeenth-elect-pocketing");
  assert.match(await page.locator(readback).textContent(),/Finite prospective address.*edge margin/);
  await press("#seventeenth-return");
  await page.locator(plate).waitFor({state:"detached"});
  await page.locator("#seventeenth-open").waitFor();
  assert.deepEqual(await material(page),before);
  assert.deepEqual(await grounding(page),ground);
  assert.equal(await page.locator(scene).getAttribute("data-azimuth"),angle);
}

async function appointGround(page,press) {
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
  return (await grounding(page)).pittoning;
}

async function appointReference(page,press,{u,v,foot}) {
  await page.locator("#fountain-purchase-reference").evaluate(node => {node.open=true;});
  await page.locator("#fountain-purchase-u").fill(u);
  await page.locator("#fountain-purchase-v").fill(v);
  await page.locator("#fountain-purchase-foot").selectOption(foot);
  await page.locator("#fountain-purchase-scissor").fill("0.5");
  await page.locator("#fountain-purchase-bias").fill("-0.25");
  await page.locator("#fountain-purchase-lanterning").selectOption("Little ROUNDING Footing /12");
  const previous = (await grounding(page)).particularReference?.id;
  await press("#fountain-purchase-appoint");
  await page.waitForFunction(previous => {
    const state = JSON.parse(document.getElementById("machine-fountain").dataset.fountainReading);
    return state.particularReference?.id && state.particularReference.id !== previous;
  },previous);
  await page.locator("#fountain-reference-standing").waitFor();
  return (await grounding(page)).particularReference;
}

async function enterSeat(page,press) {
  await press("#fourteenth-puff");
  await page.locator(`${root}[data-phase="within"]`).waitFor();
  await press('.fourteenth-door[data-room="ROOMING/01"]');
  await press("#fourteenth-poof");
  await page.locator(`${root}[data-phase="pocketing"]`).waitFor();
  await press("#fourteenth-fashion");
  await page.locator("#machine-words").waitFor();
}

async function operative(page,press) {
  const pittoning = await appointGround(page,press);
  const first = await appointReference(page,press,{u:"0.10",v:"0.15",foot:"right"});
  const reference = await appointReference(page,press,{u:"0.19",v:"-0.12",foot:"left"});
  assert.equal(reference.predecessor,first.id);
  assert.equal(reference.pittoning,pittoning.id);
  assert.deepEqual(reference.address,[0.19,-0.12]);
  assert.equal((await grounding(page)).earlierReferences.find(record => record.id===first.id).id,first.id);

  await enterSeat(page,press);
  await page.locator("#machine-words").fill("Exact Seventeenth authored material");
  await press("#machine-prepare");
  await page.locator("#machine-seventeenth-holding").waitFor();
  const staged = await material(page);
  assert.equal(staged.seventeenthHolding.reference.id,reference.id);
  assert.equal(staged.seventeenthHolding.term,staged.draft.term);
  assert.deepEqual(staged.seventeenthHolding.pin.ordered,["XT","YT","YT","YT"]);
  assert.equal(staged.seventeenthHolding.receipt,null);
  const heldWall = staged.seventeenthHolding.pin.turnAddress;
  await press("#appliance-fashion-close");
  await openReading(page,press);
  await press("#seventeenth-elect-pinned-wall");
  const wall = await atCard(page,"pinned-wall");
  assert.equal(await wall.getAttribute("data-reference"),reference.id);
  assert.equal(await wall.getAttribute("data-wall"),heldWall);
  assert.match(await page.locator(readback).textContent(),/Retained Tail address/);
  await press("#seventeenth-return");
  assert.deepEqual(await material(page),staged);
  await press("#fourteenth-fashion");
  await press("#machine-qualify");
  await page.locator("#machine-seventeenth-consequence").waitFor();
  const standing = (await material(page)).standing;
  assert.equal(standing.term,staged.draft.term);
  assert.equal(standing.text,staged.draft.text);
  assert.equal(standing.seventeenth.reference.id,reference.id);
  assert.equal(standing.seventeenth.pin.turnAddress,heldWall);
  assert.equal(standing.seventeenth.receipt,null);
  assert.equal(standing.passage.occupiedReceipt,null);
  assert.equal(standing.physicalPassage.margin,-.15);

  const reciprocal = await page.context().newPage();
  try {
    await mount(reciprocal,new URL("/machine/tf",route).href);
    assert.deepEqual((await material(reciprocal)).standing,standing);
    const regard = selector => reciprocal.locator(selector).click();
    await openReading(reciprocal,regard);
    await regard("#seventeenth-elect-consequent-standing");
    const consequence = await atCard(reciprocal,"consequent-standing");
    assert.equal(await consequence.getAttribute("data-reference"),reference.id);
    assert.equal(await consequence.getAttribute("data-wall"),heldWall);
    assert.equal(await consequence.getAttribute("data-material"),standing.term);
    assert.match(await reciprocal.locator(readback).textContent(),/inverse residual 0/);
    await regard("#seventeenth-return");
    assert.deepEqual((await material(reciprocal)).standing,standing);
  } finally {
    await reciprocal.close();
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
    const errors = [];
    page.on("pageerror",error => errors.push(error.message));
    const press = selector => scenario.hasTouch ? page.locator(selector).tap() : page.locator(selector).click();
    try {
      await mount(page);
      await page.locator("#fourteenth-pull").waitFor();
      assert.equal(await page.locator("#sixteenth-readying-inscription").textContent().then(text=>text.trim().replace(/\s+/g," ")),readying);
      await plainRegarding(page,press);
      if (!scenario.hasTouch) await operative(page,press);
      else {
        await press("#fourteenth-pull");
        await enterSeat(page,press);
        await press("#appliance-fashion-close");
      }
      assert.deepEqual(errors,[]);
      console.log(`Seventeenth connected ${scenario.viewport.width}×${scenario.viewport.height}: signed Regarding and Return${scenario.hasTouch ? "" : ", exact Holding and reciprocal Standing"}.`);
    } finally {
      await context.close();
    }
  }
} finally {
  await browser.close();
}
