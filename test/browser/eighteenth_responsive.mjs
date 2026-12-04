import assert from "node:assert/strict";
const {chromium}=await import(process.env.STEERING_PLAYWRIGHT||"playwright");
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,args:["--no-sandbox"]});
try{
  for(const viewport of [{width:1180,height:920},{width:390,height:844},{width:844,height:390}]){
    const touch=viewport.width!==1180;
    const context=await browser.newContext({viewport,hasTouch:touch,isMobile:touch,reducedMotion:"reduce",storageState:process.env.PSM_BROWSER_STORAGE_STATE||undefined});
    try{
      const page=await context.newPage();
      const errors=[];
      page.on("pageerror",e=>errors.push(e.message));
      await page.goto(process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4340/machine");
      await page.waitForFunction(()=>window.liveSocket?.isConnected());
      assert.equal(await page.locator("#civic-instrument").getAttribute("data-build"),process.env.EIGHTEENTH_EXPECT_BUILD);
      const glass=page.locator("#civic-glass");
      const center=async node=>{
        await node.scrollIntoViewIfNeeded();
        const b=await node.boundingBox();
        return {x:b.x+b.width/2,y:b.y+b.height/2};
      };
      async function gesture(from,to) {
        if(touch){
          const cdp=await context.newCDPSession(page);
          await cdp.send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[from]});
          if(to) for(const n of [.25,.5,.75,1]){
            await cdp.send("Input.dispatchTouchEvent",{type:"touchMove",touchPoints:[{
              x:from.x+(to.x-from.x)*n,y:from.y+(to.y-from.y)*n
            }]});
          }
          await cdp.send("Input.dispatchTouchEvent",{type:"touchEnd",touchPoints:[]});
          await cdp.detach();
        } else {
          await page.mouse.move(from.x,from.y);
          await page.mouse.down();
          if(to) await page.mouse.move(to.x,to.y,{steps:5});
          await page.mouse.up();
        }
      }
      const stage=page.locator("#responsive-stage");
      const wait=(name,value)=>page.waitForFunction(([k,v])=>
        document.querySelector("#responsive-stage")?.dataset[k]===v,[name,value]);
      await gesture(await center(glass));
      await stage.waitFor();
      assert.equal(await stage.locator("[data-sector]").count(),8);
      const leaves=stage.locator('[data-responsive-door^="ROOMING/"]');
      assert.deepEqual(await leaves.locator("text").allTextContents(),["01","02","03","04","05","06","07","08"]);
      const originalFloor=await stage.locator("[data-sector]").evaluateAll(ns=>ns.map(n=>n.dataset.world));
      const cross=page.locator("#responsive-cross");
      const world=await cross.getAttribute("data-world");
      const handle=page.locator("#responsive-handle");
      const nativeHandle=await handle.getAttribute("data-position");
      const start=await center(handle);
      const sweepPixels=78;
      await gesture(start,{x:start.x+sweepPixels,y:start.y});
      // LiveView reports each drag increment. Read the Door and Civic Instrument after the final Bearing.
      await page.waitForFunction(expected=>{
        const current=document.querySelector("#responsive-stage").dataset;
        return current.phase==="sweeping"&&Math.abs(Number(current.yaw)-expected)<1;
      },sweepPixels*.52);
      const responding=await leaves.evaluateAll(nodes=>nodes.filter(node=>Math.abs(Number(node.dataset.angle))>.05).map(node=>node.dataset.responsiveDoor));
      assert.ok(responding.length>0,"The actual Handle changes at least one Door leaf.");
      for(const door of responding) assert.equal(
        await stage.locator('[data-responsive-door="'+door+'"]').getAttribute("data-angle"),
        await page.locator('[data-response="'+door+'"]').getAttribute("data-angle")
      );
      assert.equal(await handle.getAttribute("data-position"),nativeHandle);
      assert.equal(await cross.getAttribute("data-world"),world);
      assert.equal(await page.locator("#responsive-tamping").getAttribute("data-degrees"),"90");
      assert.deepEqual(await stage.locator("[data-sector]").evaluateAll(ns=>ns.map(n=>n.dataset.world)),originalFloor);
      const finite=page.locator("#responsive-finite-pointing");
      let [a,b]=JSON.parse(await finite.getAttribute("data-world"));
      assert.ok(Math.abs(Math.hypot(...a.map((n,i)=>n-b[i]))-.5)<1e-8);
      assert.equal(await stage.getAttribute("data-material-authority"),"held");
      assert.equal(await page.locator("#responsive-over-across").getAttribute("data-material"),"eighteenth:pocketing:bookshelf");

      await page.locator("#responsive-reading summary").click();
      await page.locator("#responsive-return").click();
      await wait("yaw","0");
      const globe=page.locator("#responsive-cob circle");
      const grip=await center(globe);
      await gesture(grip,{x:grip.x,y:grip.y-32});
      await page.waitForFunction(()=>Number(document.querySelector("#responsive-stage").dataset.distance)<1);
      await page.locator("#responsive-away").click();
      await page.locator("#responsive-return").click();
      await wait("distance","1");

      const cylinder=page.locator("#responsive-cylinder");
      await cylinder.press("Enter");
      await wait("phase","selectioning");
      await cylinder.press("Enter");
      await wait("phase","clasping");
      assert.equal(await page.locator("#responsive-lock").getAttribute("data-locked"),"lower-door");
      await cylinder.press("Enter");
      await wait("locality","lower-door");
      await wait("phase","re-seated");
      const nested=stage.locator('[data-responsive-door="lower-door"]');
      assert.equal(await nested.count(),1);
      await glass.scrollIntoViewIfNeeded();
      const local=await glass.boundingBox();
      await gesture({x:local.x+local.width*340/600,y:local.y+local.height*380/600});
      await wait("phase","approaching");
      [a,b]=JSON.parse(await finite.getAttribute("data-world"));
      assert.ok(Math.abs(Math.hypot(...a.map((n,i)=>n-b[i]))-.5)<1e-8);
      const angle=await nested.getAttribute("data-angle");
      assert.ok(Math.abs(Number(angle))>.25,"The inherited Cylinder leaf must respond.");
      assert.equal(angle,await page.locator('[data-response="lower-door"]').getAttribute("data-angle"));
      await page.locator("#responsive-cob").press("Enter");
      const apron=page.locator("#responsive-apron");
      await apron.waitFor();
      const surfaces=await page.locator("#responsive-apron,#responsive-consoling,#civic-glass").evaluateAll(nodes=>
        nodes.map(n=>{const r=n.getBoundingClientRect();return [r.width,r.height]}));
      assert.ok(surfaces.every(([w,h])=>Math.abs(w-h)<1&&Math.abs(w-surfaces[0][0])<1));
      const hinge=await apron.getAttribute("data-hinge");
      const folded=await apron.innerHTML();
      await apron.press("Enter");
      await page.waitForFunction(()=>document.querySelector("#responsive-surfaces").dataset.apron==="true");
      assert.notEqual(await apron.innerHTML(),folded);
      assert.equal(await apron.getAttribute("data-hinge"),hinge);
      assert.deepEqual(errors,[]);
      console.log(`Responsive Approaching ${viewport.width}×${viewport.height}: Handle, finite reach, signed nested CLASP and three equal surfaces`);
    }finally{await context.close();}
  }
}finally{await browser.close();}
