import assert from "node:assert/strict";
const {chromium}=await import(process.env.STEERING_PLAYWRIGHT||"playwright");
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,args:["--no-sandbox"]});
const url="http://127.0.0.1:4338/machine";
try{
  for(const viewport of [{width:1180,height:920},{width:390,height:844},{width:844,height:390}]){
    const touch=viewport.width!==1180;
    const context=await browser.newContext({viewport,hasTouch:touch,isMobile:touch,reducedMotion:"reduce"});
    try{
      const page=await context.newPage();
      const errors=[];
      page.on("pageerror",error=>errors.push(error.message));
      await page.goto(url);
      const state=page.locator("#direct-arrival");
      const wait=(name,value)=>page.waitForFunction(([k,v])=>document.querySelector("#direct-arrival")?.dataset[k]===v,[name,value]);
      await wait("medium","direct-arrival/medium-1");
      await page.waitForFunction(()=>window.liveSocket?.isConnected());
      assert.ok((await context.cookies()).some(cookie=>cookie.name==="_psm_direct_arrival"));
      assert.equal(await state.getAttribute("data-build"),process.env.EIGHTEENTH_EXPECT_BUILD);
      const mark=await page.locator("#arrival-insignia polyline").count();
      assert.equal(mark,25);
      await wait("standing","at-rest");
      assert.equal(await state.getAttribute("data-holding"),"");
      const bounds=await page.locator("#arrival-glass").boundingBox();
      const x=bounds.x+bounds.width/2,y=bounds.y+bounds.height/2;
      const cdp=touch?await context.newCDPSession(page):null;
      async function gesture(samples){
        if(cdp){
          await cdp.send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[samples[0]]});
          for(const point of samples.slice(1)) await cdp.send("Input.dispatchTouchEvent",{type:"touchMove",touchPoints:[point]});
          await cdp.send("Input.dispatchTouchEvent",{type:"touchEnd",touchPoints:[]});
        }else{
          await page.mouse.move(samples[0].x,samples[0].y);await page.mouse.down();
          for(const point of samples.slice(1)) await page.mouse.move(point.x,point.y);
          await page.mouse.up();
        }
      }
      await gesture([{x:x-60,y},{x:x+35,y:y+45}]);
      await wait("standing","at-rest");
      assert.equal(await state.getAttribute("data-holding"),"");
      await gesture([{x,y}]);
      await page.locator("#arrival-holding").waitFor();
      const holding=await state.getAttribute("data-holding");
      assert.ok(holding);
      await wait("standing","at-rest");
      await gesture(Array.from({length:32},(_,index)=>{
        const angle=index*Math.PI*2/31;
        return {x:x+Math.cos(angle)*bounds.width*.24,y:y+Math.sin(angle)*bounds.width*.24};
      }));
      await wait("standing","within");
      assert.equal(await page.locator("#arrival-theatre polyline").isVisible(),true);
      await page.getByRole("button",{name:"Bookshelf",exact:true}).click();
      const projection=page.locator("#arrival-projection");
      await page.getByRole("button",{name:"Regard OVER ACROSS",exact:true}).click();
      await wait("bearing","reciprocal");
      assert.match(await page.locator("#arrival-bearing").textContent(),/YT TOWARD YT FOR HERE/);
      const custody=await projection.evaluate(el=>({...el.dataset}));
      const drawing=await projection.innerHTML();
      await page.reload();
      await wait("arrival","returning");
      await wait("standing","within");
      await wait("bearing","reciprocal");
      assert.deepEqual(await projection.evaluate(el=>({...el.dataset})),custody);
      assert.equal(await projection.innerHTML(),drawing);
      await page.locator("#arrival-puff").press("Enter");
      await wait("holding",holding);
      await page.getByRole("link",{name:"Open the Toy Box",exact:true}).click();
      await page.locator("#toy-box-opening").waitFor();
      await page.waitForFunction(()=>document.querySelector("#toy-box-opening")?.dataset.medium==="direct-arrival/medium-1");
      assert.equal(await page.locator("#toy-box-opening").getAttribute("data-medium"),"direct-arrival/medium-1");
      await page.getByRole("link",{name:"Return to Coming Aboard",exact:true}).click();
      await wait("standing","within");
      assert.deepEqual(await projection.evaluate(el=>({...el.dataset})),custody);
      assert.deepEqual(errors,[]);
      if(cdp) await cdp.detach();
      console.log(`Direct Coming Aboard ${viewport.width}×${viewport.height}: medium, tap, circle, exact reciprocal Return, optional Toy Box`);
    }finally{await context.close();}
  }
}finally{await browser.close();}
