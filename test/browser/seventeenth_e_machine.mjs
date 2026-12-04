import assert from "node:assert/strict";

const {chromium}=await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const route=new URL(process.env.SEVENTEENTH_E_MACHINE_URL || "http://127.0.0.1:4334/machine");
const build=process.env.SEVENTEENTH_E_EXPECT_BUILD || "";
assert.equal(route.origin,process.env.SEVENTEENTH_E_SUCCESSOR_PORT==="4335" ? "http://127.0.0.1:4335" : "http://127.0.0.1:4334");
assert.equal(route.pathname,"/machine");
assert.match(build,process.env.SEVENTEENTH_E_ALLOW_DEVELOPING==="1"?/^seventeenth-e-developing$/:/^[a-f0-9]{40}$/);
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:process.env.SEVENTEENTH_E_CHROMIUM_NO_SANDBOX==="1"?["--no-sandbox"]:[]});
const id=key=>"#seventeenth-e-"+key;
const frame=id("aperture");
const state=async page=>({
  material:await page.locator("#machine-material-state").getAttribute("data-state").then(JSON.parse),
  grounding:await page.locator("#machine-fountain").getAttribute("data-fountain-reading").then(JSON.parse),
});
const attr=(page,key)=>page.locator(frame).getAttribute("data-"+key);
const trace=(page,key)=>page.locator(frame+' [data-ribbon-layer="'+key+'"]').first().getAttribute("data-world");
const mounted=async page=>{
  await page.waitForFunction(()=>window.liveSocket?.isConnected()===true);
  assert.equal(await page.locator("#human-machine").getAttribute("data-build"),build);
};

async function drag(page,touch,delta) {
  const grip=page.locator(id("grip"));
  await grip.scrollIntoViewIfNeeded();
  const box=await grip.boundingBox();
  const x=Math.round(box.x+box.width/2);
  const y=Math.round(box.y+box.height/2);
  if (!touch) {
    await page.mouse.move(x,y);
    await page.mouse.down();
    await page.mouse.move(x+delta,y,{steps:5});
    await page.mouse.up();
    return;
  }
  const session=await page.context().newCDPSession(page);
  try {
    await session.send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[{x,y}]});
    for(const fraction of [.25,.5,.75,1])
      await session.send("Input.dispatchTouchEvent",{type:"touchMove",touchPoints:[{x:x+delta*fraction,y}]});
    await session.send("Input.dispatchTouchEvent",{type:"touchEnd",touchPoints:[]});
    await page.waitForFunction(selector=>document.querySelector(selector)?.dataset.held!== "true",id("grip"));
  } finally {await session.detach();}
}

try {
  for(const viewport of [{width:1180,height:920},{width:390,height:844},{width:844,height:390}]) {
    const touch=viewport.width!==1180;
    const context=await browser.newContext({viewport,hasTouch:touch,isMobile:touch,deviceScaleFactor:touch?2:1});
    try {
      const page=await context.newPage();
      const press=(key,p=page)=>touch?p.locator(key).tap():p.locator(key).click();
      const errors=[];
      page.on("pageerror",error=>errors.push(error.message));
      await page.goto(route.href);
      await mounted(page);
      const original=await state(page);
      await press("#fourteenth-rail");
      await press("#seventeenth-c-open");
      await press(id("open"));
      const plot=page.locator(frame);
      await plot.waitFor();
      const nodes=page.locator(id("cages")+" button");
      assert.deepEqual(await nodes.evaluateAll(els=>els.map(e=>e.dataset.origin)),Array.from({length:10},(_,i)=>"rail-line/"+i));
      const boxes=await nodes.evaluateAll(els=>els.map(e=>{
        const {width,height}=e.getBoundingClientRect();
        return [width,height];
      }));
      assert.ok(boxes.every(([w,h])=>w>=42&&Math.abs(w-h)<=2),JSON.stringify(boxes));
      assert.equal(await page.locator(id("cages")+" svg").count(),10);
      assert.equal(await page.locator(id("mates")+" svg").count(),10);
      assert.equal(await attr(page,"standing"),"rail-line/0");
      assert.match(await page.locator(id("atlas")).innerText(),/TWO AND A HALF.*TEN/s);
      const area=await page.locator("#fourteenth-opening").boundingBox();
      assert.ok(Math.abs(area.width-area.height)<2);
      assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=window.innerWidth));

      await press(id("card-4"));
      await press(id("course-across"));
      assert.equal(await attr(page,"standing"),"rail-line/4");
      const front=await trace(page,"face");
      await press(id("turn"));
      assert.notEqual(await trace(page,"face"),front,"The physical opposite face has its own trace.");
      await press(id("gather"));
      assert.equal(await attr(page,"gathered"),"rail-line/0,rail-line/1,rail-line/2,rail-line/3,rail-line/4");
      const folded=await trace(page,"gathered");
      if(!touch){
        await page.locator(frame+' [data-ribbon-origin="rail-line/2"]').press("Enter");
        assert.equal(await attr(page,"standing"),"rail-line/2");
        await press(id("card-4"));
      }
      await press(id("unfold"));
      assert.notEqual(await trace(page,"gathered"),folded);
      await press(id("refold"));
      assert.equal(await trace(page,"gathered"),folded);
      await press(id("layer-gathered"));
      assert.equal(await attr(page,"layer"),"rail-line/3");
      await press(id("layer-card"));
      const stablePurchase=await attr(page,"purchase");
      const initial=await attr(page,"bearing");
      const initialBow=await trace(page,"bow");
      await drag(page,touch,45);
      await page.waitForFunction(selector=>JSON.parse(document.querySelector(selector).dataset.revision).sheet>0,frame);
      const signed=await attr(page,"bearing");
      const signedDegrees=JSON.parse(await attr(page,"revision")).sheet;
      assert.notEqual(signed,initial);
      assert.notEqual(await trace(page,"bow"),initialBow);
      assert.equal(await attr(page,"purchase"),stablePurchase);
      await press(id("sheet-0"));
      await page.waitForFunction(selector=>JSON.parse(document.querySelector(selector).dataset.revision).sheet===0,frame);
      assert.equal(await attr(page,"bearing"),initial);
      await drag(page,touch,45);
      await page.waitForFunction(selector=>JSON.parse(document.querySelector(selector).dataset.revision).sheet>0,frame);
      assert.equal(JSON.parse(await attr(page,"revision")).sheet,signedDegrees,"Identical gesture input retains its signed angle.");
      assert.equal(await attr(page,"bearing"),signed);

      await press(id("moment-before"));
      const beforeTrace=await trace(page,"face");
      const sameBow=await trace(page,"bow");
      assert.equal(await attr(page,"authority"),"1");
      await press(id("moment-at-step"));
      assert.equal(await attr(page,"authority"),"2");
      assert.equal(await attr(page,"b-qualified"),"true");
      assert.equal(await trace(page,"face"),beforeTrace);
      assert.equal(await trace(page,"bow"),sameBow);
      await press(id("moment-before"));
      assert.deepEqual(await state(page),original,"Inspectioning must not rewrite the actual connected authority.");
      await press(id("moment-at-step"));
      const match=await page.locator("#seventeenth-b-match").getAttribute("href");
      const peer=await context.newPage();
      peer.on("pageerror",error=>errors.push(error.message));
      await peer.goto(new URL(match,route).href);
      await mounted(peer);
      await peer.locator(frame).waitFor();
      for(const key of ["identity","revision","reference","standing","b-qualified","purchase"])
        assert.equal(await attr(peer,key),await attr(page,key),key);
      assert.equal(await attr(peer,"role"),"tf");
      assert.notEqual(await trace(peer,"face"),await trace(page,"face"));
      assert.equal(await peer.locator(frame+' [data-ribbon-layer="face"]').nth(1).getAttribute("data-world"),await attr(page,"counterpart"));
      const priorPeer=await state(peer);
      await press(id("sheet--15"));
      await peer.waitForFunction(selector=>JSON.parse(document.querySelector(selector).dataset.revision).sheet===-15,frame);
      assert.equal(await attr(peer,"revision"),await attr(page,"revision"));
      await press("#seventeenth-b-section",peer);
      assert.equal(await attr(peer,"revision"),await attr(page,"revision"));
      assert.deepEqual(await state(peer),priorPeer);
      await press(id("card-9"),peer);
      await press(id("slice-2"),peer);
      assert.match(await peer.locator("#fourteenth-readback").innerText(),/Bellows 24°.*center ray occluded/s);
      assert.ok(await peer.locator(frame+' [data-ribbon-layer="bellows"]').count()>0);
      await press(id("door-2"),peer);
      await press(id("bridge"),peer);
      assert.match(await peer.locator("#fourteenth-readback").innerText(),/Bridge route.*Passage and receipt HELD/s);
      await press(id("needle-new"),peer);
      assert.match(await peer.locator("#fourteenth-readback").innerText(),/YT first · XT TOWARD YT follows/);
      await press(id("return"),peer);
      assert.equal(await attr(peer,"standing"),"rail-line/0");
      assert.equal(await attr(peer,"gathered"),"rail-line/0,rail-line/1,rail-line/2,rail-line/3,rail-line/4");
      await press(id("leave"),peer);
      await peer.locator(id("open")).waitFor();
      assert.equal(new URL(peer.url()).searchParams.has("17e"),false);
      assert.deepEqual(await state(peer),priorPeer);
      assert.deepEqual(await state(page),original);
      assert.deepEqual(errors,[]);
      console.log("Seventeenth E "+viewport.width+"×"+viewport.height+" · ten square cages, "+(touch?"touch":"pointer")+
        " repeat, matched A/B, ordered Gathering, authoritative boundary and Return passed.");
    } finally {await context.close();}
  }
} finally {await browser.close();}
