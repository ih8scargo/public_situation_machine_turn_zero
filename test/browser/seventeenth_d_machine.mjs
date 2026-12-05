import assert from "node:assert/strict";

const {chromium}=await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const route=new URL(process.env.SEVENTEENTH_D_MACHINE_URL || "http://127.0.0.1:4332/machine");
const candidate=process.env.SEVENTEENTH_D_EXPECT_BUILD || "";
assert.equal(route.hostname,"127.0.0.1");
assert.equal(route.port,["4334","4335"].includes(process.env.SEVENTEENTH_D_SUCCESSOR_PORT) ? process.env.SEVENTEENTH_D_SUCCESSOR_PORT : "4332");
assert.equal(route.pathname,"/machine");
assert.match(candidate,process.env.SEVENTEENTH_D_ALLOW_DEVELOPING==="1"
  ? /^seventeenth-d-developing$/ : /^[a-f0-9]{40}$/);

const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:process.env.SEVENTEENTH_D_CHROMIUM_NO_SANDBOX==="1" ? ["--no-sandbox"] : []});
const diagram="#seventeenth-d-frozen-aperture";
const readback="#fourteenth-readback";
const snapshot=async page=>({
  material:await page.locator("#machine-material-state").getAttribute("data-state").then(JSON.parse),
  grounding:await page.locator("#machine-fountain").getAttribute("data-fountain-reading").then(JSON.parse),
});
const current=async page=>{
  await page.waitForFunction(()=>window.liveSocket?.isConnected()===true);
  assert.equal(await page.locator("#human-machine").getAttribute("data-build"),candidate);
};
const number=async (plot,attribute)=>JSON.parse(await plot.getAttribute(attribute));

try {
  for (const viewport of [{width:1180,height:920},{width:390,height:844},{width:844,height:390}]) {
    const touch=viewport.width!==1180;
    const context=await browser.newContext({viewport,hasTouch:touch,isMobile:touch,deviceScaleFactor:touch?2:1});
    try {
      const page=await context.newPage();
      const press=selector=>touch?page.locator(selector).tap():page.locator(selector).click();
      const errors=[];
      page.on("pageerror",error=>errors.push(error.message));
      await page.goto(route.href);
      await current(page);
      const original=await snapshot(page);
      await press("#fourteenth-rail");
      await press("#seventeenth-c-open");
      await press("#seventeenth-d-open");
      const plot=page.locator(diagram);
      await plot.waitFor();
      assert.equal(await plot.getAttribute("data-pose"),"rest");
      assert.equal(await plot.getAttribute("data-b-qualified"),"false");
      await press("#seventeenth-d-ribbon-four");
      await press("#seventeenth-d-before");
      const camera=await number(plot,"data-invariant-camera");
      const bearing=await plot.getAttribute("data-reference");
      const beforeScene=await plot.getAttribute("data-scene");
      const svgBefore=await plot.locator('[data-layer="material"]').first().getAttribute("data-world");
      await press("#seventeenth-d-at-step");
      assert.equal(await plot.getAttribute("data-b-qualified"),"true");
      assert.notEqual(await plot.getAttribute("data-scene"),beforeScene);
      assert.deepEqual(await number(plot,"data-b-placement"),[6.795,3.02,-1.975]);
      assert.equal(await plot.locator('[data-layer="material"]').first().getAttribute("data-world"),svgBefore);
      const a=await plot.getAttribute("data-scene");
      const rotation=await plot.getAttribute("data-view");
      const turn=await plot.getAttribute("data-turn");

      await press("#seventeenth-b-match");
      await page.waitForURL(/\/machine\/tf/);
      await current(page);
      await page.locator(diagram+'[data-regard="tf"]').waitFor();
      assert.equal(await plot.getAttribute("data-scene"),a);
      assert.equal(await plot.getAttribute("data-pose"),"at-step");
      assert.equal(await plot.getAttribute("data-specimen"),"four");
      assert.equal(await plot.getAttribute("data-turn"),turn);
      assert.equal(await plot.getAttribute("data-reference"),bearing);
      assert.notEqual(await plot.getAttribute("data-view"),rotation);
      assert.deepEqual(await number(plot,"data-invariant-camera"),camera);
      await press("#seventeenth-b-section");
      assert.equal(await plot.getAttribute("data-view"),"section");
      await press("#seventeenth-d-pair");
      assert.equal(await plot.getAttribute("data-pose"),"pair");
      assert.match(await page.locator(readback).innerText(),/HERE Square folding trial 29\.566595/);
      await press("#seventeenth-d-ribbon-foot");
      assert.match(await page.locator(readback).innerText(),/3 signed half-extent intervals/);
      const held=await plot.getAttribute("data-scene");
      await page.waitForTimeout(450);
      assert.equal(await plot.getAttribute("data-scene"),held);
      await press("#seventeenth-d-before");
      assert.deepEqual(await snapshot(page),original);
      await press("#seventeenth-d-return");
      await page.locator("#seventeenth-d-open").waitFor();
      assert.equal(new URL(page.url()).searchParams.has("17d-pose"),false);
      await press("#seventeenth-b-return");
      await plot.waitFor({state:"detached"});
      assert.deepEqual(await snapshot(page),original);
      assert.deepEqual(errors,[]);
      console.log("Seventeenth D "+viewport.width+"×"+viewport.height+" · matched frozen state, lip comparison and exact Return.");
    } finally {
      await context.close();
    }
  }
} finally {
  await browser.close();
}
