import assert from "node:assert/strict";
const {chromium}=await import(process.env.STEERING_PLAYWRIGHT||"playwright");
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,args:["--no-sandbox"]});
const entrance="http://127.0.0.1:4339/machine";
try{
  for(const viewport of [{width:1180,height:920},{width:390,height:844},{width:844,height:390}]){
    const touch=viewport.width!==1180;
    const context=await browser.newContext({viewport,hasTouch:touch,isMobile:touch,reducedMotion:"reduce"});
    try{
      const page=await context.newPage();
      const errors=[];
      page.on("pageerror",e=>errors.push(e.message));
      await page.goto(entrance);
      await page.waitForFunction(()=>window.liveSocket?.isConnected());
      const host=page.locator("#civic-instrument");
      const glass=page.locator("#civic-glass");
      const wait=(name,value)=>page.waitForFunction(([k,v])=>document.querySelector("#civic-instrument")?.dataset[k]===v,[name,value]);
      assert.equal(await host.getAttribute("data-build"),process.env.EIGHTEENTH_EXPECT_BUILD);
      await wait("standing","arrival");
      assert.equal(await page.locator("#civic-rest .arrival-letter").count(),25);
      assert.equal(await page.locator("#civic-instrument-reading").isHidden(),true);
      for(const retired of ["Tap to Puff","Stand FROM WITHIN","Open the Toy Box","Bookshelf","Gardening Pocketing","Regard OVER ACROSS"]){
        assert.equal(await page.getByRole("button",{name:retired,exact:true}).count(),0);
      }
      const bounds=await glass.boundingBox();
      assert.ok(Math.abs(bounds.width-bounds.height)<1);
      const x=bounds.x+bounds.width*.5,y=bounds.y+bounds.height*.5;
      if(touch) await page.touchscreen.tap(x,y);
      else await page.mouse.click(x,y);
      await wait("standing","ready");
      assert.equal(await page.locator("[data-wedging]").count(),8);
      assert.equal(await page.locator("#civic-cross polyline").count(),2);
      assert.equal(await page.locator("#civic-instrument-reading dt").first().textContent(),"Sacral PITTONING");
      const holding=await host.getAttribute("data-holding");
      assert.ok(holding);
      await page.reload();
      await wait("standing","ready");
      assert.equal(await host.getAttribute("data-holding"),holding);
      await page.locator("#civic-inspection").click();
      const projection=page.locator("#civic-projection");
      await projection.waitFor();
      const state=()=>projection.evaluate(el=>({source:el.dataset.source,id:el.dataset.specimen,locality:el.dataset.locality,term:el.dataset.term,turn:el.dataset.turn,ancestry:el.dataset.ancestry,
        distance:Number(el.dataset.distance),span:Number(el.dataset.span),drawing:el.innerHTML,
        drawnSpan:Math.max(...[...el.children].flatMap(n=>n.getAttribute("points").split(" ").map(p=>Number(p.split(",")[0]))))-
          Math.min(...[...el.children].flatMap(n=>n.getAttribute("points").split(" ").map(p=>Number(p.split(",")[0]))))}));
      const initial=await state();
      const initialReading=await page.locator("#civic-distance").textContent();
      await page.locator("#civic-approach").click();
      await wait("election","approach");
      const near=await state();
      assert.ok(near.distance<initial.distance&&near.span>initial.span);
      assert.ok(Math.abs(near.span-near.drawnSpan)<1e-8);
      assert.notEqual(near.drawing,initial.drawing);
      assert.equal(near.id,initial.id);
      assert.equal(near.source,initial.source);
      assert.equal(near.locality,initial.locality);
      assert.equal(near.term,initial.term);
      assert.equal(near.turn,initial.turn);
      assert.match(near.ancestry,/bridge → rail → cage/);
      assert.notEqual(await page.locator("#civic-distance").textContent(),initialReading);
      await page.reload();
      await wait("election","approach");
      assert.deepEqual(await state(),near);
      await page.locator("#civic-inspection").click();
      await wait("election","reference");
      assert.equal(await projection.count(),0);
      assert.equal(await page.locator("#civic-specimen-width").count(),0);
      assert.equal(await page.locator("#civic-distance").textContent(),initialReading);
      await page.locator("#civic-inspection").click();
      await wait("election","approach");
      assert.deepEqual(await state(),near);
      await page.locator("#civic-withdraw").click();
      await wait("election","withdraw");
      assert.ok((await state()).span<initial.span);
      await page.locator("#civic-reference").click();
      await wait("election","reference");
      assert.deepEqual(await state(),initial);
      assert.equal(await page.locator("#civic-distance").textContent(),initialReading);
      await glass.scrollIntoViewIfNeeded();
      const box=await glass.boundingBox();
      const from={x:box.x+box.width*.17,y:box.y+box.height*.15};
      if(touch){
        const cdp=await context.newCDPSession(page);
        await cdp.send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[from]});
        for(const d of [16,29,49]) await cdp.send("Input.dispatchTouchEvent",{type:"touchMove",touchPoints:[{x:from.x,y:from.y+d}]});
        await cdp.send("Input.dispatchTouchEvent",{type:"touchEnd",touchPoints:[]});
        await cdp.detach();
      }else{
        await page.mouse.move(from.x,from.y);await page.mouse.down();
        await page.mouse.move(from.x,from.y+50,{steps:4});await page.mouse.up();
      }
      const card=page.locator("#civic-card");
      await card.waitFor();
      assert.match(await card.textContent(),/THIS ONE TRULY BORINGINGING PUFFINGINGING TUNNELING THING/);
      assert.match(await card.textContent(),/toy-box\/rail\/tunnel\/tube/);
      assert.equal(await page.locator("#civic-card-geometry").getAttribute("data-station"),"toy-box/rail/tunnel/tube");
      assert.equal(await host.getAttribute("data-holding"),holding);
      await page.locator("#civic-reservation").press("Enter");
      await card.waitFor({state:"detached"});
      await page.getByRole("link",{name:"Optional Toy Box"}).click();
      await page.locator("#toy-box-opening").waitFor();
      assert.equal(await page.locator("#toy-box-invitation").textContent(),"PULL THE TAB TO STAND OPEN THE TOY BOX FROM HERE HERE.");
      assert.deepEqual(errors,[]);
      console.log(`Civic Instrument ${viewport.width}×${viewport.height}: arrival, readying, live optical re-reference, exact Return, elected card and Toy Box`);
    }finally{await context.close();}
  }
}finally{await browser.close();}
