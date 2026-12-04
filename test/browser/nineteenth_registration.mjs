import assert from "node:assert/strict";
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM, args: ["--no-sandbox"]});
const url = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4310/machine";
try {
  for (const viewport of [{width:1180,height:920},{width:390,height:844},{width:844,height:390}]) {
    const touch=viewport.width!==1180;
    const context=await browser.newContext({
      viewport, hasTouch:touch, isMobile:touch, reducedMotion:"reduce",
      storageState:process.env.PSM_BROWSER_STORAGE_STATE || undefined,
    });
    try {
      const page=await context.newPage();
      const errors=[];
      page.on("pageerror",error=>errors.push(error.message));
      await page.goto(url);
      await page.waitForFunction(()=>window.liveSocket?.isConnected());
      assert.equal(await page.locator("#civic-instrument").getAttribute("data-build"),process.env.EIGHTEENTH_EXPECT_BUILD);
      const glass=page.locator("#civic-glass");
      const boxBefore=await glass.boundingBox();
      const disclosure=page.locator("#reciprocal-registration");
      if (!await disclosure.count()) await glass.press("Enter");
      await disclosure.locator("#reciprocal-disclosure").click();
      const correspondence=page.locator("#reciprocal-correspondence");
      const [a,b]=["A","B"].map(side=>page.locator("#reciprocal-aperture-"+side));
      const select=async (label, occasion)=>{
        await correspondence.getByRole("button",{name:label,exact:true}).click();
        await page.waitForFunction(occasion=>document.querySelector("#reciprocal-correspondence").dataset.occasion===occasion, occasion);
      };
      const byPose=()=>correspondence.evaluate(el=>[el.dataset.material,el.dataset.term,el.dataset.turn,el.dataset.source,el.dataset.authority]);
      const identity=await byPose();
      assert.equal(identity[0],"room-string/1");
      assert.equal(identity[4],"HELD");
      assert.notEqual(await a.getAttribute("data-origin"),await b.getAttribute("data-origin"));
      const inherited=await a.locator('g[data-geometry="inherited-square"] polyline').getAttribute("points");
      await select("TAMP OUT","tamp");
      await page.waitForFunction(()=> {
        const points=k=>document.querySelector('#reciprocal-aperture-A [data-geometry="'+k+'"] polyline').getAttribute("points");
        return points("inherited-square")!==points("tamping-plane");
      });
      assert.equal(await a.locator('g[data-geometry="inherited-square"] polyline').getAttribute("points"),inherited);
      assert.ok(await b.locator('g[data-geometry="bow-standing-up"]').count());

      await select("COB and Door","door");
      const angle=side=>page.locator("#reciprocal-reading-"+side+" [data-door-angle]").getAttribute("data-door-angle");
      const first=await angle("A");
      assert.notEqual(Number(first),0);
      assert.equal(await angle("B"),first);
      await correspondence.getByRole("button",{name:"Withdraw the Pointing-able Thing",exact:true}).click();
      await page.waitForFunction(()=>Number(document.querySelector("#reciprocal-reading-A [data-door-angle]").dataset.doorAngle)===0);
      await correspondence.getByRole("button",{name:"Bring the Pointing-able Thing toward the Door",exact:true}).click();
      await page.waitForFunction(first=>document.querySelector("#reciprocal-reading-A [data-door-angle]").dataset.doorAngle===first,first);
      await select("Gallery Door 01","door");
      await page.waitForFunction(()=>document.querySelector("#reciprocal-reading-B [data-door-angle]").textContent.includes("ROOMING/01"));
      assert.equal(await angle("A"),await angle("B"));
      await select("Mixing and THROUGHING","through");
      await page.waitForFunction(()=>document.querySelector("#reciprocal-reading-B [data-door-angle]").textContent.includes("lower-door"));
      assert.ok(await a.locator('[data-geometry="valve-station"]').count());
      assert.ok(await b.locator('[data-geometry="throughing"]').count());
      await select("HERE HERE · OVER ACROSS","alongside");
      for (const side of [a,b]) {
        assert.equal(await side.locator('[data-geometry^="landing-"]').count(),2);
        assert.ok(await side.locator('[data-geometry="cob-a"]').count());
        assert.ok(await side.locator('[data-geometry="cob-b"]').count());
      }

      if (process.env.PSM_CAPTURE_DIR && viewport.width===1180) {
        await correspondence.screenshot({path:process.env.PSM_CAPTURE_DIR+"/nineteenth-reciprocal.png"});
      }
      await a.scrollIntoViewIfNeeded();
      const box=await a.boundingBox();
      const from={x:Math.round(box.x+box.width*.38),y:Math.round(box.y+box.height*.40)};
      const to={...from,x:from.x+Math.round(box.width*.25)};
      if(touch) {
        const cdp=await context.newCDPSession(page);
        await cdp.send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[from]});
        await cdp.send("Input.dispatchTouchEvent",{type:"touchMove",touchPoints:[to]});
        await cdp.send("Input.dispatchTouchEvent",{type:"touchEnd",touchPoints:[]});
        await cdp.detach();
      } else {
        await page.mouse.move(from.x,from.y);
        await page.mouse.down();
        await page.mouse.move(to.x,to.y,{steps:4});
        await page.mouse.up();
      }
      await page.waitForFunction(()=>Number(document.querySelector("#reciprocal-aperture-A").dataset.yaw)!==0);
      assert.equal(Number(await b.getAttribute("data-yaw")),0);
      await b.press("ArrowUp");
      await page.waitForFunction(()=>Number(document.querySelector("#reciprocal-aperture-B").dataset.distance)<1);
      assert.equal(Number(await a.getAttribute("data-distance")),1);
      await a.press("Home");
      await page.waitForFunction(()=>Number(document.querySelector("#reciprocal-aperture-A").dataset.yaw)===0);
      assert.ok(Number(await b.getAttribute("data-distance"))<1);
      await select("Return both Regardings","square");
      assert.equal(Number(await b.getAttribute("data-distance")),1);
      assert.deepEqual(await byPose(),identity);
      const boxAfter=await glass.boundingBox();
      assert.equal(boxAfter.width,boxBefore.width);
      assert.equal(boxAfter.height,boxBefore.height);
      assert.deepEqual(errors,[]);
      console.log(`Nineteenth ${viewport.width}×${viewport.height}: source identity, frozen registrations, repeatable shared Door and independent Regarding`);
    } finally { await context.close(); }
  }
} finally { await browser.close(); }
