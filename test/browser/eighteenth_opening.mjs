import assert from "node:assert/strict";
const {chromium}=await import(process.env.STEERING_PLAYWRIGHT||"playwright");
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,args:["--no-sandbox"]});
const route="http://127.0.0.1:4337/machine";
const locator="#toy-box-opening";
const builds=process.env.EIGHTEENTH_EXPECT_BUILD;
assert.match(builds??"",/^(?:[0-9a-f]{40}|opening-developing)$/);

try{
  for(const viewport of [{width:1180,height:920},{width:390,height:844},{width:844,height:390}]){
    const touch=viewport.width!==1180;
    const ctx=await browser.newContext({viewport,isMobile:touch,hasTouch:touch});
    try{
      const page=await ctx.newPage();
      const errors=[];
      page.on("pageerror",err=>errors.push(err.message));
      await page.goto(route);
      await page.waitForFunction(()=>window.liveSocket?.isConnected());
      const opening=page.locator(locator);
      const aperture=page.locator("#toy-box-aperture");
      const tab=page.locator("#toy-box-tab");
      const ground=page.locator("#toy-box-ground");
      assert.equal(await opening.getAttribute("data-build"),builds);
      const bounds=await aperture.boundingBox();
      assert.ok(Math.abs(bounds.width-bounds.height)<1);
      assert.ok(bounds.width>=Math.min(viewport.width*.85,viewport.height*.7));
      assert.ok(bounds.y+bounds.height<=viewport.height+3);
      assert.equal(await page.locator("#toy-box-four polyline").count(),6);
      assert.equal(await ground.isHidden(),true);
      assert.equal(await page.locator("#eighteenth-machine,#eighteenth-perch,#eighteenth-model").count(),0);
      const fixed=await aperture.innerHTML();
      const circle=await tab.locator("circle").getAttribute("r");
      const registered=await opening.getAttribute("data-registration");
      const seamBox=await page.locator(".toy-box-seam").boundingBox();
      assert.ok(seamBox.y+seamBox.height/2>=bounds.y+bounds.height-4,JSON.stringify({seamBox,bounds}));
      const cdp=touch?await ctx.newCDPSession(page):null;
      async function draw(distance,wait=false){
        const start=await tab.boundingBox();
        const x=start.x+start.width/2,y=start.y+start.height/2;
        const end=Math.min(viewport.height-6,y+distance);
        if(cdp){
          await cdp.send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[{x,y}]});
          for(const part of [.2,.4,.6,.8,1]) await cdp.send("Input.dispatchTouchEvent",{
            type:"touchMove",touchPoints:[{x,y:y+(end-y)*part}]});
        }else{
          await page.mouse.move(x,y);
          await page.mouse.down();
          await page.mouse.move(x,end,{steps:8});
        }
        assert.equal(await opening.getAttribute("data-standing"),"drawing");
        assert.equal(await page.locator("#toy-box-folder").isVisible(),false);
        if(wait) await page.waitForFunction(()=>Number(document.querySelector("#toy-box-tab").dataset.screenY)>=658+Number(document.querySelector("#toy-box-opening").dataset.gap));
        if(cdp) await cdp.send("Input.dispatchTouchEvent",{type:"touchEnd",touchPoints:[]});
        else await page.mouse.up();
      }
      await draw(bounds.width*.18);
      assert.equal(await opening.getAttribute("data-standing"),"closed","Short pull refuses initiation.");
      assert.equal(await ground.isHidden(),true);
      await draw(bounds.width*.73,true);
      assert.equal(await opening.getAttribute("data-standing"),"groundward");
      assert.equal(await tab.locator("circle").getAttribute("r"),circle);
      assert.equal(await aperture.innerHTML(),fixed);
      assert.equal(await opening.getAttribute("data-registration"),registered);
      assert.equal(await page.locator("#toy-box-projection polyline").count(),2);
      assert.equal(await page.locator("#toy-box-passage").isVisible(),true,"Both Projectioning lines must be visible across the gap.");
      const upper=await aperture.boundingBox();
      const lower=await ground.boundingBox();
      const landed=await tab.boundingBox();
      const gap=Number(await opening.getAttribute("data-gap"))*upper.width/600;
      assert.ok(Math.abs(lower.y-upper.y-upper.height-gap)<2);
      assert.ok(landed.y>upper.y+upper.height);
      assert.equal(await page.locator('form,[data-stage-operation]').count(),0);
      await page.locator("#toy-box-return").press("Enter");
      assert.equal(await ground.isHidden(),true);
      await tab.press("Enter");
      assert.equal(await opening.getAttribute("data-standing"),"groundward");
      assert.deepEqual(errors,[]);
      if(cdp) await cdp.detach();
      console.log(`Toy Box ${viewport.width}×${viewport.height}: closed, short-pull refusal, crossing, attached introductory Holding, exact Return`);
    }finally{await ctx.close();}
  }
}finally{await browser.close();}
