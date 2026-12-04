import assert from "node:assert/strict";

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const route = new URL(process.env.SEVENTEENTH_B_MACHINE_URL || "http://127.0.0.1:4329/machine");
const build = process.env.SEVENTEENTH_B_EXPECT_BUILD || "";
assert.equal(route.hostname,"127.0.0.1");
assert.equal(route.pathname,"/machine");
assert.notEqual(route.port,"4310","The ordinary connected witness uses an isolated candidate.");
if (process.env.SEVENTEENTH_B_ALLOW_DEVELOPING === "1") assert.equal(build,"seventeenth-b-developing");
else assert.match(build,/^[a-f0-9]{40}$/i,"Supply the exact Seventeenth B candidate.");

const launch = {executablePath:process.env.STEERING_CHROMIUM};
if (process.env.SEVENTEENTH_B_CHROMIUM_NO_SANDBOX === "1") launch.args = ["--no-sandbox"];
const chromiumInstance = await chromium.launch(launch);
const diagram = "#seventeenth-b-aperture";
const readback = "#fourteenth-readback";
const material = page => page.locator("#machine-material-state").getAttribute("data-state").then(JSON.parse);
const grounding = page => page.locator("#machine-fountain").getAttribute("data-fountain-reading").then(JSON.parse);

async function mounted(page,url=route.href) {
  await page.goto(url);
  await current(page);
}

async function current(page) {
  await page.waitForFunction(() => window.liveSocket?.isConnected() === true);
  assert.equal(await page.locator("#human-machine").getAttribute("data-build"),build);
}

async function at(page,subject,role,view) {
  const selector = `${diagram}[data-subject="${subject}"][data-regard="${role}"]`+
    (view ? `[data-view="${view}"]` : "");
  const matched = page.locator(selector);
  await matched.waitFor();
  return matched;
}

async function signedPaths(area,selector) {
  return area.locator(selector).evaluateAll(nodes=>nodes.map(node=>JSON.parse(node.dataset.world)));
}

async function openRegistration(page,press) {
  if (!(await page.locator("#seventeenth-b-open").isVisible())) await press("#fourteenth-rail");
  await press("#seventeenth-b-open");
}

async function select(page,press,subject) {
  if (!(await page.locator("#seventeenth-b-other-subjects").evaluate(node=>node.open)))
    await press("#seventeenth-b-other-subjects > summary");
  await press(`#seventeenth-b-subject-${subject}`);
}

async function cross(page,press,path) {
  const link = page.locator("#seventeenth-b-match");
  const expected = new URL(await link.getAttribute("href"),route);
  assert.equal(expected.pathname,path);
  assert.match(expected.searchParams.get("address"),/^17b:[a-z-]+:[a-f0-9]{64}$/);
  await press("#seventeenth-b-match");
  await page.waitForURL(expected.href);
  await current(page);
  return expected;
}

async function investigate(page,press) {
  const native = await material(page);
  const groundward = await grounding(page);
  const aperture = await page.locator("#fourteenth-opening").boundingBox();
  assert.ok(aperture && Math.abs(aperture.width-aperture.height) < 1);
  await openRegistration(page,press);
  const first = await at(page,"seated-pittoning","ft","plan");
  const controls = await page.locator(".seventeenth-b-controls").first().locator("button,a").evaluateAll(nodes=>
    nodes.map(node=>{const bounds=node.getBoundingClientRect(); return {
      width:bounds.width,height:bounds.height,within:bounds.x>=0 && bounds.right<=document.documentElement.clientWidth+1,
      clipped:node.scrollWidth>node.clientWidth+1,
    };})
  );
  assert.ok(controls.every(control=>control.within && !control.clipped && control.width>32 && control.height>=43));
  const anchor = await first.getAttribute("data-sacro");
  const camera = await first.getAttribute("data-camera");
  const address = await first.getAttribute("data-reference");
  const firstPaths = await signedPaths(first,'[data-part="seated-pittoning"][data-posture="AT REST"]');
  assert.ok(firstPaths.length > 0);
  assert.equal(await first.getAttribute("data-basis"),"prepared");
  assert.equal(await first.getAttribute("data-authority"),"read-only Regarding Standing");
  assert.ok((await first.locator('[data-part="unit-volume"]').count()) >= 12);
  await press("#seventeenth-b-section");
  const section = await at(page,"seated-pittoning","ft","section");
  assert.ok(await section.locator('[data-finite-section="AT REST"]').count() > 0);
  const sectionPlane = JSON.parse(await section.getAttribute("data-section-plane"));
  const cut = await signedPaths(section,'[data-finite-section="AT REST"]');
  assert.ok(cut.flat().every(point=>Math.abs(point[0]-sectionPlane.origin[0]) < 1e-8));
  assert.deepEqual(await signedPaths(section,'[data-part="seated-pittoning"][data-posture="AT REST"]'),firstPaths);

  await cross(page,press,"/machine/tf");
  const other = await at(page,"seated-pittoning","tf","elevation");
  assert.equal(await other.getAttribute("data-reference"),address);
  assert.equal(await other.getAttribute("data-camera"),camera);
  assert.equal(await other.getAttribute("data-sacro"),anchor);
  assert.deepEqual(await signedPaths(other,'[data-part="seated-pittoning"][data-posture="AT REST"]'),firstPaths);
  await press("#seventeenth-b-section");
  const otherSection = await at(page,"seated-pittoning","tf","section");
  const peerPlane = JSON.parse(await otherSection.getAttribute("data-section-plane"));
  assert.deepEqual(peerPlane.normal,sectionPlane.normal.map(n=>-n || 0));
  assert.deepEqual(peerPlane.origin,sectionPlane.origin);
  assert.deepEqual(await signedPaths(otherSection,'[data-finite-section="AT REST"]'),cut);
  await press("#seventeenth-b-elevation");
  await cross(page,press,"/machine");
  await at(page,"seated-pittoning","ft","section");

  await select(page,press,"knee-wedging");
  const resting = await at(page,"knee-wedging","ft");
  const before = await signedPaths(resting,'[data-part="knee-wedging"][data-posture="AT REST"]');
  assert.equal(await resting.getAttribute("data-comparison"),"false");
  await press("#seventeenth-b-deformation");
  const differential = await at(page,"knee-wedging","ft");
  assert.equal(await differential.getAttribute("data-comparison"),"true");
  const changed = await signedPaths(differential,'[data-part="knee-wedging"][data-posture="particular"]');
  assert.ok(changed.length);
  assert.notDeepEqual(changed,before);
  assert.deepEqual(await signedPaths(differential,'[data-part="knee-wedging"][data-posture="AT REST"]'),before);
  await cross(page,press,"/machine/tf");
  const inherited = await at(page,"knee-wedging","tf","elevation");
  assert.equal(await inherited.getAttribute("data-comparison"),"true");
  assert.equal(await inherited.getAttribute("data-camera"),camera);
  assert.equal(await inherited.getAttribute("data-sacro"),anchor);
  assert.deepEqual(await signedPaths(inherited,'[data-part="knee-wedging"][data-posture="particular"]'),changed);
  assert.equal(await page.locator("#machine-seventeenth-consequence").count(),0);
  assert.deepEqual(await material(page),native);
  assert.deepEqual(await grounding(page),groundward);
  await cross(page,press,"/machine");
  await at(page,"knee-wedging","ft");
  await press("#seventeenth-b-return");
  await page.locator(diagram).waitFor({state:"detached"});
  await page.locator("#fourteenth-pull").waitFor();
  assert.equal(new URL(page.url()).searchParams.has("regarding"),false);
  assert.deepEqual(await material(page),native);
  assert.deepEqual(await grounding(page),groundward);

  // The same signed register is reachable directly from the retained WORKING-ABLE card.
  await press("#fourteenth-rail");
  await press("#sixteenth-open-working-cards");
  await press("#sixteenth-other-cards > summary");
  await press('#sixteenth-other-cards [data-card="table"]');
  const existingCard = page.locator('#sixteenth-office-geometry[data-card="table"]');
  await existingCard.waitFor();
  const original = await existingCard.getAttribute("data-address");
  await press("#seventeenth-b-from-table");
  await at(page,"table","ft");
  assert.match(await page.locator(readback).textContent(),/finite gap to the Table annulus/);
  assert.match(await page.locator(readback).textContent(),/projected 0\.681966.*native 0\.673102/);
  await press("#seventeenth-b-return");
  assert.equal(await existingCard.getAttribute("data-address"),original);
  await press("#sixteenth-working-return");
}

async function reference(page,press,u,v) {
  await page.locator("#fountain-purchase-reference").evaluate(node=>{node.open=true;});
  await page.locator("#fountain-purchase-u").fill(u);
  await page.locator("#fountain-purchase-v").fill(v);
  await page.locator("#fountain-purchase-foot").selectOption("left");
  await page.locator("#fountain-purchase-scissor").fill("0.5");
  await page.locator("#fountain-purchase-bias").fill("-0.25");
  await page.locator("#fountain-purchase-lanterning").selectOption("Little ROUNDING Footing /12");
  const previous = (await grounding(page)).particularReference?.id;
  await press("#fountain-purchase-appoint");
  await page.waitForFunction(previous=>{
    const state = JSON.parse(document.getElementById("machine-fountain").dataset.fountainReading);
    return state.particularReference?.id && state.particularReference.id !== previous;
  },previous);
  return (await grounding(page)).particularReference;
}

async function inheritedConsequence(page,press,reference) {
  await press("#fourteenth-puff");
  await page.locator('#fourteenth-machine[data-phase="within"]').waitFor();
  await press('.fourteenth-door[data-room="ROOMING/01"]');
  await press("#fourteenth-poof");
  await page.locator('#fourteenth-machine[data-phase="pocketing"]').waitFor();
  await press("#fourteenth-fashion");
  await page.locator('#machine-story[data-in-aperture="true"]').waitFor({state:"visible"});
  assert.equal(await page.locator("#machine-native-field").inputValue(),"seat");
  await page.locator("#machine-words").fill("Retain this qualified B during reciprocal Regarding");
  await press("#machine-prepare");
  await page.locator("#machine-seventeenth-holding").waitFor();
  const priorRevision = (await grounding(page)).revision;
  await press("#machine-qualify");
  await page.locator("#machine-seventeenth-consequence").waitFor();
  await page.waitForFunction(prior => JSON.parse(document.getElementById("machine-fountain").dataset.fountainReading).revision > prior,priorRevision);
  const held = await material(page);
  assert.equal(held.standing.seventeenth.reference.id,reference.id);
  assert.deepEqual(held.standing.seventeenth.consequent.delta,[0,1,1]);
  assert.equal(held.standing.seventeenth.consequent.receipt,null);
  return held;
}

async function recoverReturnBearing(page,press,standing) {
  await select(page,press,"seat-cup-collar-sailcloth");
  const matched = await at(page,"seat-cup-collar-sailcloth","tf");
  await press("#seventeenth-b-plan");
  const bearing = matched.locator("#seventeenth-b-return-bearing");
  const line = bearing.locator('[data-return-part="rail"][data-world-bearing]').first();
  assert.equal(await bearing.getAttribute("data-turn"),standing.turn);
  assert.equal(await bearing.getAttribute("data-term"),standing.term);
  const signedPath = JSON.parse(await line.getAttribute("data-world"));
  const world = JSON.parse(await line.getAttribute("data-world-bearing"));
  const projected = JSON.parse(await line.getAttribute("data-regarded-bearing"));
  const address = await matched.getAttribute("data-reference");
  const old = await matched.getAttribute("data-basis");
  const inheritedResidual = JSON.parse(await bearing.getAttribute("data-native-needle-residual"));
  assert.ok(Math.hypot(...inheritedResidual) > .7);
  assert.equal(world[0],1);
  assert.equal(projected[0],-1);
  await press("#seventeenth-b-axis-lineOnly");
  assert.equal(await bearing.getAttribute("data-axis"),"lineOnly");
  assert.equal(await bearing.locator('[data-return-part="reciprocal-candidate"]').count(),0);
  assert.match(await page.locator(readback).textContent(),/same finite line admits different Needle directions/);
  await press("#seventeenth-b-axis-signedReference");
  assert.equal(await bearing.getAttribute("data-axis"),"signedReference");
  assert.ok(Number(await bearing.getAttribute("data-inverse-residual")) < 1e-8);
  await press("#seventeenth-b-axis-centerAndLine");
  assert.equal(await bearing.getAttribute("data-axis"),"centerAndLine");
  assert.match(await page.locator(readback).textContent(),/candidate direction \(0, 1, 0\).*upper mark sign 1/);
  await press("#seventeenth-b-axis-signedReference");
  await cross(page,press,"/machine");
  const reciprocal = await at(page,"seat-cup-collar-sailcloth","ft","plan");
  assert.equal(await reciprocal.getAttribute("data-reference"),address);
  assert.equal(await reciprocal.getAttribute("data-basis"),old);
  const retained = reciprocal.locator("#seventeenth-b-return-bearing");
  const returnLine = retained.locator('[data-return-part="rail"][data-world-bearing]').first();
  assert.deepEqual(JSON.parse(await returnLine.getAttribute("data-world")),signedPath);
  assert.deepEqual(JSON.parse(await returnLine.getAttribute("data-world-bearing")),world);
  assert.deepEqual(JSON.parse(await returnLine.getAttribute("data-regarded-bearing")),
    [-projected[0] || 0,projected[1],-projected[2] || 0]);
  assert.deepEqual(JSON.parse(await retained.getAttribute("data-native-needle-residual")),inheritedResidual);
  await cross(page,press,"/machine/tf");
  await at(page,"seat-cup-collar-sailcloth","tf","plan");
  await select(page,press,"needle-centers");
  const needle = await at(page,"needle-centers","tf");
  assert.equal(await needle.getAttribute("data-basis"),old);
  await needle.locator('[data-return-part="retained-needle"][data-world-bearing]').first().waitFor();
  assert.match(await page.locator(readback).textContent(),
    /finite shaft misses the lower rear Sounding Cup center by 2\.408672 extents/);
  assert.match(await page.locator(readback).textContent(),
    /Retained Collar glyph.*36\.699225°/);
  assert.match(await page.locator(readback).textContent(),/direction residual 0 and endpoint residual 0/);
  assert.match(await page.locator(readback).textContent(),/monitor issuing center.*separation 2\.753943 extents/);
  assert.match(await page.locator(readback).textContent(),/retained TURN carries no signed Collar Purchase angle/);
}

async function retainedAddress(page,press) {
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
  const old = await reference(page,press,"0.11","0.13");
  await openRegistration(page,press);
  await select(page,press,"here-here");
  const match = await at(page,"here-here","ft");
  assert.equal(await match.getAttribute("data-basis"),old.id);
  assert.equal(await match.getAttribute("data-groundward"),old.pittoning);
  assert.deepEqual(JSON.parse(await match.getAttribute("data-registered")),old.address);
  const heldLink = new URL(await page.locator("#seventeenth-b-match").getAttribute("href"),route);
  await press("#seventeenth-b-return");
  const next = await reference(page,press,"0.19","-0.12");
  assert.equal(next.predecessor,old.id);
  assert.equal(next.pittoning,old.pittoning);
  const pending = await inheritedConsequence(page,press,next);
  const heldGrounding = await grounding(page);
  await mounted(page,heldLink.href);
  const matched = await at(page,"here-here","tf");
  assert.equal(await matched.getAttribute("data-basis"),old.id);
  assert.equal(await matched.getAttribute("data-reference"),heldLink.searchParams.get("address"));
  assert.equal((await grounding(page)).particularReference.id,next.id);
  assert.deepEqual(await material(page),pending);
  assert.deepEqual(await grounding(page),heldGrounding);

  heldLink.searchParams.set("address","substituted-regarding-address");
  await mounted(page,heldLink.href);
  await page.locator(readback).getByText(/exact signed Regarding address is unavailable/).waitFor();
  assert.match(await page.locator(readback).textContent(),/exact signed Regarding address is unavailable/);
  assert.equal(await page.locator(diagram).count(),0);
  assert.deepEqual(await material(page),pending);
  assert.deepEqual(await grounding(page),heldGrounding);
  await press("#seventeenth-b-return");
  await page.locator("#fourteenth-pull").waitFor();
}

try {
  for (const scenario of [
    {viewport:{width:1180,height:920},hasTouch:false},
    {viewport:{width:390,height:844},hasTouch:true,isMobile:true,deviceScaleFactor:2},
    {viewport:{width:844,height:390},hasTouch:true,isMobile:true,deviceScaleFactor:2},
  ]) {
    const context = await chromiumInstance.newContext(scenario);
    const page = await context.newPage();
    const errors = [];
    page.on("pageerror",error=>errors.push(error.message));
    const press = selector => scenario.hasTouch ? page.locator(selector).tap() : page.locator(selector).click();
    try {
      await mounted(page);
      await investigate(page,press);
      if (!scenario.hasTouch) await retainedAddress(page,press);
      assert.deepEqual(errors,[]);
      console.log(`Seventeenth B ${scenario.viewport.width}×${scenario.viewport.height}: reciprocal exact address, independent perspectives, signed Sectioning, one Particular Deformationing and Return.`);
    } finally {
      await context.close();
    }
  }
} finally {
  await chromiumInstance.close();
}
