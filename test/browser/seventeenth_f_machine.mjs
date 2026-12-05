import assert from "node:assert/strict";

const {chromium}=await import(process.env.STEERING_PLAYWRIGHT||"playwright");
const route="http://127.0.0.1:4335/machine";
assert.equal(process.env.SEVENTEENTH_F_MACHINE_URL??route,route);
const build=process.env.SEVENTEENTH_F_EXPECT_BUILD??"";
assert.match(build,process.env.SEVENTEENTH_F_ALLOW_DEVELOPING==="1"?/^seventeenth-f-developing$/:/^[0-9a-f]{40}$/);
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:process.env.SEVENTEENTH_F_CHROMIUM_NO_SANDBOX==="1"?["--no-sandbox"]:[]});
const atlas="#seventeenth-e-aperture", camera="#fourteenth-aperture", shell="#fourteenth-opening";
const id=name=>"#seventeenth-f-"+name;
const attrs=(page,names)=>page.locator(atlas).evaluate((node,n)=>Object.fromEntries(n.map(key=>[key,node.dataset[key]])),names);
const cameraState=page=>page.locator(atlas).getAttribute("data-viewer").then(JSON.parse);
const record=page=>page.locator("#fourteenth-readback #seventeenth-f-readback").evaluate(n=>({...n.dataset}));
const live=page=>page.evaluate(()=>[
  JSON.parse(document.getElementById("machine-material-state").dataset.state),
  JSON.parse(document.getElementById("machine-fountain").dataset.fountainReading)]);
const rendered=page=>page.locator(atlas+' [data-ribbon-layer="face"]').first().getAttribute("points");
const protectedState=["revision","identity","reference","standing","point","role","purchase","moment","authority","fNeedle","fIndex"];

function changedDistance(before,after) {
  assert.ok(after.distance<before.distance,"Approach changes the actual camera eye/distance.");
  assert.notEqual(after.eye,before.eye);
  assert.equal(after.zoom,before.zoom);
}
function changedMagnification(before,after) {
  assert.ok(after.zoom>before.zoom);
  assert.equal(after.eye,before.eye,"Magnification leaves the spatial Eye fixed.");
  assert.equal(after.distance,before.distance);
}
function exactViewer(before,after) {assert.deepEqual(after,before,"Exact Regarding Return.");}

async function gesture(page,touch) {
  const start=await page.locator(camera).evaluate(svg=>{
    const box=svg.getBoundingClientRect();
    return [[.31,.39],[.37,.57],[.26,.52],[.34,.67],[.44,.42]].map(([u,v])=>({
      x:box.x+box.width*u,y:box.y+box.height*v
    })).find(({x,y})=>{
      const target=document.elementFromPoint(x,y);
      return svg.contains(target)&&!target.closest("[data-f-thing],[data-ribbon-origin]");
    });
  });
  assert.ok(start,"An unclaimed part of the existing aperture receives orbit gestures.");
  const {x,y}=start;
  if(!touch) {
    await page.mouse.move(x,y);
    await page.mouse.down();
    await page.mouse.move(x+64,y-36,{steps:5});
    await page.mouse.up();
    return;
  }
  const cdp=await page.context().newCDPSession(page);
  try {
    await cdp.send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[{x,y}]});
    for(const d of [16,32,48,64]) await cdp.send("Input.dispatchTouchEvent",{
      type:"touchMove",touchPoints:[{x:x+d,y:y-d*.56}]});
    await cdp.send("Input.dispatchTouchEvent",{type:"touchEnd",touchPoints:[]});
  } finally {await cdp.detach();}
}

try {
  for(const viewport of [{width:1180,height:920},{width:390,height:844},{width:844,height:390}]) {
    const touch=viewport.width!==1180;
    const context=await browser.newContext({viewport,hasTouch:touch,isMobile:touch,deviceScaleFactor:touch?2:1});
    try {
      const page=await context.newPage();
      const activate=(sel,target=page)=>touch?target.locator(sel).tap():target.locator(sel).click();
      const errors=[];
      page.on("pageerror",error=>errors.push(error.message));
      await page.goto(route);
      await page.waitForFunction(()=>window.liveSocket?.isConnected()===true);
      assert.equal(await page.locator("#human-machine").getAttribute("data-build"),build);
      const original=await live(page);
      await activate("#fourteenth-rail");
      await activate("#seventeenth-c-open");
      await activate("#seventeenth-e-open");
      await page.locator(atlas).waitFor();
      await page.locator(shell).evaluate(el=>window.scrollTo(0,window.scrollY+el.getBoundingClientRect().top-7));
      const simultaneous=()=>page.evaluate(([gate,control,result])=>{
        const a=document.querySelector(gate).getBoundingClientRect();
        const b=document.querySelector(control).getBoundingClientRect();
        const g=document.querySelector(result)?.getBoundingClientRect();
        return {square:[a.width,a.height],joint:a.bottom+12>=b.top,
          visible:a.top>=-2&&a.bottom<=innerHeight&&b.top>=0&&b.bottom<=innerHeight&&
            g?.top>=0&&g?.bottom<=innerHeight,scrollY};
      },[shell,id("needle"),atlas+' [data-f-trace="needle"]']);
      const first=await simultaneous();
      assert.ok(first.visible&&first.joint&&Math.abs(first.square[0]-first.square[1])<=1,JSON.stringify(first));
      const retained=await attrs(page,protectedState);
      await activate(id("needle"));
      const effected=await attrs(page,protectedState);
      assert.notEqual(effected.fNeedle,retained.fNeedle);
      const together=await simultaneous();
      assert.ok(together.visible&&together.joint&&Math.abs(together.scrollY-first.scrollY)<8,JSON.stringify(together));
      assert.equal(effected.purchase,retained.purchase);
      await activate(id("sheet"));
      await activate(id("boundary"));
      const held=await attrs(page,protectedState);
      const boundary=await record(page);
      assert.equal(JSON.parse(held.revision).sheet,15);
      assert.equal(held.moment,"at-step");
      assert.equal(boundary.boundary,"at-step");
      assert.equal(boundary.revision,held.revision);
      assert.match(await page.locator(id("boundary")).innerText(),/B qualified/);
      const initial=await cameraState(page);
      const initialGeometry=await rendered(page);

      await gesture(page,touch);
      await page.waitForFunction(sel=>JSON.parse(document.querySelector(sel).dataset.viewer).projection==="volume",atlas);
      const signed=await cameraState(page);
      assert.notEqual(signed.yaw,initial.yaw);
      assert.notEqual(signed.pitch,initial.pitch);
      const angles=[signed.yaw];
      for(let i=0;i<40;i++){
        await page.locator(camera).press("ArrowRight");
        angles.push((await cameraState(page)).yaw);
      }
      const degrees=angles.slice(1).reduce((sum,angle,i)=>sum+((angle-angles[i]+540)%360)-180,0);
      assert.ok(degrees>360,"The keyboard orbit crosses the full seam without clamping.");
      for(let i=0;i<7;i++) await page.locator(camera).press("ArrowDown");
      const low=await cameraState(page);
      for(let i=0;i<14;i++) await page.locator(camera).press("ArrowUp");
      assert.notEqual(Math.sign(low.pitch),Math.sign((await cameraState(page)).pitch));
      const spatial=await cameraState(page);
      await activate(id("approach"));
      const approach=await cameraState(page);
      changedDistance(spatial,approach);
      assert.throws(()=>changedDistance(spatial,{...spatial,zoom:spatial.zoom*1.2}));
      await activate(id("plus"));
      changedMagnification(approach,await cameraState(page));
      await activate(id("minus"));
      assert.equal((await cameraState(page)).zoom,approach.zoom);
      await activate(id("withdraw"));
      assert.ok(Math.abs((await cameraState(page)).distance-spatial.distance)<1e-9);
      await activate(id("pan-left"));
      assert.notEqual((await cameraState(page)).x,spatial.x);
      assert.deepEqual(await attrs(page,protectedState),held);
      assert.deepEqual(await live(page),original);
      await activate(id("return"));
      exactViewer(initial,await cameraState(page));
      assert.equal(await rendered(page),initialGeometry);

      await activate(id("label-off"));
      assert.equal(await page.locator(atlas+" .seventeenth-f-label:visible").count(),0);
      await activate(id("label-all"));
      assert.ok(await page.locator(atlas+" .seventeenth-f-label:visible").count()>=4);
      await activate(id("label-hover"));
      const identified=page.locator(atlas+' [data-f-thing="needle"]');
      if(touch) await identified.locator("circle").tap();
      else {
        await identified.locator("circle").hover();
        assert.equal(await identified.locator("text").isVisible(),true);
        await identified.press("Enter");
      }
      assert.match(await page.locator(id("what-for")).innerText(),/Finite shaft.*YELLOW/);
      await activate(id("hold-label"));
      assert.equal(await identified.getAttribute("data-pinned"),"true");
      await activate(id("dismiss-label"));
      assert.equal(await identified.getAttribute("data-pinned"),"false");
      assert.equal(await identified.getAttribute("aria-pressed"),"true");
      await activate(id("surface"));
      assert.equal(await page.locator(atlas).getAttribute("data-surface"),"true");
      await activate(id("surface"));
      await activate(id("isolate"));
      assert.equal(await page.locator(atlas).getAttribute("data-isolated"),"true");
      await activate(id("focus"));
      assert.ok(Array.isArray((await cameraState(page)).center));
      await activate(id("return"));
      assert.deepEqual(await attrs(page,protectedState),held);

      const matched=await page.locator("#seventeenth-b-match").getAttribute("href");
      const peer=await context.newPage();
      peer.on("pageerror",error=>errors.push(error.message));
      await peer.goto(new URL(matched,route).href);
      await peer.waitForFunction(()=>window.liveSocket?.isConnected()===true);
      await peer.locator(atlas).waitFor();
      const there=await attrs(peer,protectedState);
      assert.equal(there.revision,held.revision);
      assert.equal(there.identity,held.identity);
      assert.equal(there.role,"tf");
      assert.equal((await record(peer)).turn,boundary.turn);
      const peerCamera=await cameraState(peer);
      await activate(id("approach"),peer);
      assert.notEqual((await cameraState(peer)).eye,peerCamera.eye);
      assert.equal((await cameraState(page)).eye,initial.eye);
      assert.deepEqual(await live(page),original);
      assert.deepEqual(await live(peer),original);
      await activate("#seventeenth-e-card-4",peer);
      assert.equal(await peer.locator(id("needle")).isHidden(),true);
      assert.equal(await peer.locator(atlas+' [data-f-trace="needle"]').count(),0);
      assert.deepEqual(errors,[]);
      console.log("Seventeenth F "+viewport.width+"×"+viewport.height+
        " · actual alongside controls, "+(touch?"touch":"pointer")+" orbit, independent optics, situated inscription, exact custody and Return.");
    } finally {await context.close();}
  }
} finally {await browser.close();}
