import assert from "node:assert/strict";

const {chromium}=await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const route=new URL(process.env.SEVENTEENTH_C_MACHINE_URL || "http://127.0.0.1:4330/machine");
const build=process.env.SEVENTEENTH_C_EXPECT_BUILD ?? "";
assert.equal(route.hostname,"127.0.0.1");
assert.equal(route.pathname,"/machine");
const successorPort=process.env.SEVENTEENTH_C_SUCCESSOR_PORT;
assert.notEqual(route.port,"4310");
assert.notEqual(route.port,"4329");
assert.equal(route.port,successorPort || "4330","Use the separate candidate witness");
assert.match(build,process.env.SEVENTEENTH_C_ALLOW_DEVELOPING==="1" ? /^seventeenth-c-developing$/ : /^[a-f0-9]{40}$/);
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:process.env.SEVENTEENTH_C_CHROMIUM_NO_SANDBOX==="1" ? ["--no-sandbox"] : []});
const diagram="#seventeenth-b-aperture";
const readback="#fourteenth-readback";
const material=page=>page.locator("#machine-material-state").getAttribute("data-state").then(JSON.parse);
const grounding=page=>page.locator("#machine-fountain").getAttribute("data-fountain-reading").then(JSON.parse);

async function connected(page) {
  await page.waitForFunction(()=>window.liveSocket?.isConnected()===true);
  assert.equal(await page.locator("#human-machine").getAttribute("data-build"),build);
}

async function registered(page,subject,role) {
  const area=page.locator(`${diagram}[data-subject="${subject}"][data-regard="${role}"]`);
  await area.waitFor();
  return area;
}

async function openPassage(page,press) {
  if (!(await page.locator("#seventeenth-c-open").isVisible())) await press("#fourteenth-rail");
  await press("#seventeenth-c-open");
}

async function subject(page,press,id) {
  const details=page.locator("#seventeenth-b-other-subjects");
  if (!(await details.evaluate(node=>node.open))) await press("#seventeenth-b-other-subjects > summary");
  await press(`#seventeenth-b-subject-${id}`);
}

async function reciprocal(page,press,role) {
  const href=new URL(await page.locator("#seventeenth-b-match").getAttribute("href"),route);
  assert.equal(href.pathname,role==="ft" ? "/machine" : "/machine/tf");
  assert.match(href.searchParams.get("address"),/^17c:[a-z-]+:[a-f0-9]{64}$/);
  await press("#seventeenth-b-match");
  await page.waitForURL(href.href);
  await connected(page);
  return registered(page,href.searchParams.get("regarding"),role);
}

async function examine(page,press) {
  const initialMaterial=await material(page);
  const initialGrounding=await grounding(page);
  await openPassage(page,press);
  let area=await registered(page,"material-throughing","ft");
  const address=await area.getAttribute("data-reference");
  const camera=await area.getAttribute("data-camera");
  await press("#seventeenth-c-passage-bounded-region");
  assert.equal(await area.getAttribute("data-passage"),"bounded-region");
  assert.match(await page.locator(readback).textContent(),/Seat Pan station 24/);
  await press("#seventeenth-b-section");
  assert.equal(await area.getAttribute("data-view"),"section");
  area=await reciprocal(page,press,"tf");
  assert.equal(await area.getAttribute("data-reference"),address);
  assert.equal(await area.getAttribute("data-passage"),"bounded-region");
  assert.equal(await area.getAttribute("data-view"),"elevation");
  assert.equal(await area.getAttribute("data-camera"),camera);
  await press("#seventeenth-c-section-stations > summary");
  await press("#seventeenth-c-passage-quarter-2");
  assert.equal(await area.getAttribute("data-passage"),"quarter-2");
  assert.match(await page.locator(readback).textContent(),/TOWARD HERE.*receiving center.*OVER ACROSS.*receiving center/);
  await subject(page,press,"c-quarter-region");
  area=await registered(page,"c-quarter-region","tf");
  await press("#seventeenth-b-section");
  assert.ok(await area.locator('[data-finite-section="AT REST"]').count());
  await subject(page,press,"c-down-under-seat");
  area=await registered(page,"c-down-under-seat","tf");
  assert.equal(await area.getAttribute("data-camera"),camera);
  assert.match(await page.locator(readback).textContent(),/Ribbon refusal at station 24/);
  await press("#seventeenth-b-return");
  await page.locator(diagram).waitFor({state:"detached"});
  assert.deepEqual(await material(page),initialMaterial);
  assert.deepEqual(await grounding(page),initialGrounding);
}

async function reference(page,press,u,v) {
  await page.locator("#fountain-purchase-reference").evaluate(node=>{node.open=true;});
  await page.locator("#fountain-purchase-u").fill(u);
  await page.locator("#fountain-purchase-v").fill(v);
  await page.locator("#fountain-purchase-foot").selectOption("left");
  await page.locator("#fountain-purchase-scissor").fill("0.5");
  await page.locator("#fountain-purchase-bias").fill("-0.25");
  await page.locator("#fountain-purchase-lanterning").selectOption("Little ROUNDING Footing /12");
  const previous=(await grounding(page)).particularReference?.id;
  await press("#fountain-purchase-appoint");
  await page.waitForFunction(prior=>{
    const read=JSON.parse(document.getElementById("machine-fountain").dataset.fountainReading);
    return read.particularReference?.id && read.particularReference.id!==prior;
  },previous);
  return (await grounding(page)).particularReference;
}

async function authored(page,press) {
  await page.goto(route.href);
  await connected(page);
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
  const prior=await reference(page,press,"-0.24","0.16");
  const current=await reference(page,press,"0.18","-0.10");
  assert.equal(current.pittoning,prior.pittoning);
  assert.equal(current.predecessor,prior.id);
  assert.notDeepEqual(current.anchor,prior.anchor);
  assert.equal((await material(page)).standing,null);

  await press("#fourteenth-puff");
  await press('.fourteenth-door[data-room="ROOMING/01"]');
  await press("#fourteenth-poof");
  await press("#fourteenth-fashion");
  await page.locator('#machine-story[data-in-aperture="true"]').waitFor();
  await page.locator("#machine-words").fill("UP OVER");
  await press("#machine-prepare");
  await page.locator("#machine-seventeenth-holding").waitFor();
  const prospective=JSON.parse(await page.locator("#machine-prospective-back-plane").getAttribute("data-origin"));
  const pending=await material(page);
  assert.equal(pending.draft.wedging.purchase.id,current.id);
  const previous=(await grounding(page)).revision;
  await press("#machine-qualify");
  await page.locator("#machine-seventeenth-consequence").waitFor();
  await page.waitForFunction(revision=>JSON.parse(document.getElementById("machine-fountain").dataset.fountainReading).revision>revision,previous);
  const secured=await material(page);
  const proof=await grounding(page);
  const standing=secured.standing;
  assert.equal(standing.term,pending.draft.term);
  assert.equal(standing.turn,pending.draft.turn);
  assert.equal(standing.material,pending.draft.material);
  assert.equal(standing.source,pending.draft.source);
  assert.deepEqual(standing.passage.backPlane.origin,prospective);
  assert.equal(standing.seventeenth.consequent.receipt,null);

  await page.goto(route.href);
  await connected(page);
  await openPassage(page,press);
  let area=await registered(page,"material-throughing","ft");
  assert.equal(await area.getAttribute("data-material"),standing.material);
  assert.equal(await area.getAttribute("data-term"),standing.term);
  assert.equal(await area.getAttribute("data-turn"),standing.turn);
  await press("#seventeenth-c-section-stations > summary");
  await press("#seventeenth-c-passage-quarter-2");
  assert.match(await page.locator(readback).textContent(),/finite miss 1\.300793.*finite miss 1\.798919/);
  await press("#seventeenth-c-passage-qualified-placement");
  assert.match(await page.locator(readback).textContent(),/preserve the bound Placementing/);
  area=await reciprocal(page,press,"tf");
  assert.equal(await area.getAttribute("data-material"),standing.material);
  assert.equal(await area.getAttribute("data-groundward"),prior.pittoning);
  assert.equal(await area.getAttribute("data-basis"),current.id);
  await subject(page,press,"retained-placement");
  await registered(page,"retained-placement","tf");
  assert.match(await page.locator(readback).textContent(),/exact computational Placementing survives/);
  await subject(page,press,"two-pocketings");
  area=await registered(page,"two-pocketings","tf");
  assert.match(await page.locator(readback).textContent(),/Two retained finite placements/);
  await press("#seventeenth-c-pocketing-1");
  await page.locator(`${diagram}[data-basis="${prior.id}"]`).waitFor();
  assert.equal(await area.getAttribute("data-groundward"),prior.pittoning);
  area=await reciprocal(page,press,"ft");
  assert.equal(await area.getAttribute("data-basis"),prior.id);
  assert.deepEqual(await material(page),secured);
  assert.deepEqual(await grounding(page),proof);
  await press("#seventeenth-b-return");
  await page.locator(diagram).waitFor({state:"detached"});
  assert.deepEqual(await material(page),secured);
  assert.deepEqual(await grounding(page),proof);
}

try {
  for (const [width,height] of [[1180,920],[390,844],[844,390]]) {
    const hasTouch=width!==1180;
    const context=await browser.newContext({viewport:{width,height},hasTouch,isMobile:hasTouch,deviceScaleFactor:hasTouch?2:1});
    try {
      const page=await context.newPage();
      const press=selector=>hasTouch ? page.locator(selector).tap() : page.locator(selector).click();
      const errors=[];
      page.on("pageerror",error=>errors.push(error.message));
      await page.goto(route.href);
      await connected(page);
      await examine(page,press);
      if (!hasTouch) await authored(page,press);
      assert.deepEqual(errors,[]);
      console.log(`Seventeenth C ${width}×${height} · signed passage, independent Sectioning and exact Return.`);
    } finally {
      await context.close();
    }
  }
} finally {
  await browser.close();
}
