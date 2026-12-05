import assert from "node:assert/strict";

const {chromium}=await import(process.env.STEERING_PLAYWRIGHT||"playwright");
const route="http://127.0.0.1:4336/machine";
const build=process.env.EIGHTEENTH_EXPECT_BUILD??"";
assert.match(build,process.env.EIGHTEENTH_ALLOW_DEVELOPING==="1"?/^eighteenth-developing$/:/^[0-9a-f]{40}$/);
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:process.env.EIGHTEENTH_CHROMIUM_NO_SANDBOX==="1"?["--no-sandbox"]:[]});
const id=name=>"#eighteenth-"+name;
const aperture=id("aperture");
const flat=id("flat-sheet");
const standing=page=>page.locator(id("machine")).getAttribute("data-standing").then(JSON.parse);
const optics=page=>page.locator(aperture).getAttribute("data-regarding").then(JSON.parse);
const gate=(page,name,value)=>page.waitForFunction(([name,value])=>
  document.querySelector("#eighteenth-machine").dataset[name]===value,[name,value]);
const condition=(page,selector,key,value)=>page.waitForFunction(([selector,key,value])=>
  document.querySelector(selector)?.dataset[key]===value,[selector,key,value]);
const named=(page,name)=>page.getByRole("button",{name,exact:true});
const files=["bookshelf","gardening"];

async function actualArrangement(page,defect){
  const world=await page.evaluate(defect=>{
    const stage=document.querySelector(".eighteenth-stage");
    const square=document.querySelector("#eighteenth-square");
    const perch=document.querySelector("#eighteenth-perch");
    const seam=document.querySelector('[data-thing="seam"]');
    const bar=document.querySelector('[data-thing="bar"]');
    const reading=document.querySelector("#eighteenth-situated");
    const wedging=square.querySelector("[data-perch-cob]");
    const element=defect==="side"?perch:defect==="small"?square:defect==="seam"?seam:reading;
    const width=document.documentElement.clientWidth,height=innerHeight;
    const style=element.getAttribute("style");
    const source=seam.dataset.world;
    try {
      if(defect==="side") Object.assign(perch.style,{position:"absolute",top:"100px",left:"110%"});
      if(defect==="small") square.style.width="160px";
      if(defect==="seam") seam.dataset.world=bar.dataset.world;
      if(defect==="reading") reading.style.left="120%";
      function rect(node){
        const b=node.getBoundingClientRect();
        return {left:b.left,right:b.right,top:b.top+scrollY,bottom:b.bottom+scrollY,width:b.width,height:b.height};
      }
      return {
        width,height,stage:rect(stage),square:rect(square),perch:rect(perch),
        seam:rect(seam.querySelector("polyline")),bar:rect(bar.querySelector("polyline")),
        seamWorld:JSON.parse(seam.dataset.world),barWorld:JSON.parse(bar.dataset.world),
        pull:rect(document.querySelector("#eighteenth-pull")),reading:rect(reading.querySelector("summary")),
        sourceBound:reading.dataset.origin===document.querySelector("[data-reading-origin]")?.dataset.readingOrigin,
        placedThroughCross:perch.parentElement===square&&!!wedging.querySelector("[data-perch-situated]"),
        form:wedging.dataset.perchForm,ordered:wedging.dataset.perchOrder,
        cob:wedging.dataset.perchCob,ground:wedging.dataset.perchGround,sectionCount:wedging.querySelectorAll("[data-perch-section]").length,
        grip:rect(document.querySelector("#eighteenth-cob-surface")),perchHidden:perch.hidden,
        cardRows:[...perch.querySelectorAll(".eighteenth-config-row")].map(row=>row.children.length)
      };
    } finally{
      seam.dataset.world=source;
      if(style===null) element.removeAttribute("style");
      else element.setAttribute("style",style);
    }
  },defect);
  const {square,stage,perch,seam,bar,pull,width,height,reading}=world;
  assert.ok(Math.abs(square.width-square.height)<1.5,"APL-09 exact aperture square.");
  assert.ok(square.top<=Math.min(125,height*.29),"APL-10 upper aperture.");
  assert.ok(square.width>=Math.min(width*.88,height*.68),"APL-10 dominant centered CROSS.");
  assert.ok(Math.abs((square.left+square.right)/2-width/2)<3,"APL-10 horizontal center.");
  assert.ok(square.bottom<=height*1.04,"APL-10 aperture immediately available. "+JSON.stringify({height,square}));
  if(world.form==="flat"){
    assert.ok(world.placedThroughCross&&perch.top>=square.top+.48*square.height&&perch.bottom<=square.bottom+1&&
      perch.left>=square.left&&perch.right<=square.right&&perch.width>=.68*square.width,
      "APL-11 NINTH Groundward Perch stands within the lower CROSS via the COB.");
  } else assert.equal(world.perchHidden,true,"The globular COB has no detached Flat panel.");
  assert.equal(world.cob,"cob");
  assert.equal(world.ground,"zero");
  assert.equal(world.ordered,"zero → rp-computer → bridge → cross → ninth → cob");
  assert.ok(world.sectionCount>=4,"The same aperture renders the intervening native anchored WEDGING.");

  assert.deepEqual(world.cardRows,[10,10],"Both Configurationing courses stand through the Groundward Perch.");
  assert.ok(seam.top>square.top+.56*square.height&&seam.top<square.bottom-.12*square.height,
    "APL-12–13 native SEAM stands across the lower region.");
  assert.ok(seam.width>=square.width*.36&&seam.width>bar.width,"APL-13 distinct SEAM and transverse bar.");
  assert.deepEqual(world.seamWorld,[[1,2.4,-1],[5,2.4,-1]],"APL-13 signed FOUR SEAM.");
  assert.deepEqual(world.barWorld,[[1.8,2.4,-1],[4.2,2.4,-1]],"APL-13 independent bar.");
  assert.ok(pull.top>square.top+.55*square.height&&pull.bottom<square.bottom,"The Apron pull is situated in the lower region.");
  assert.ok(world.sourceBound&&reading.left>=square.left-2&&reading.right<=square.right+2&&reading.bottom<=square.bottom+2,
    "APL-17 OUT-Reading-Menting stays alongside its Thing inside the aperture.");
  return +square.width.toFixed(2);
}
function ordinary({apertures,legacy,viewer}){
  assert.equal(apertures,1,"18-03 one privileged geometrical aperture.");
  assert.equal(legacy,0,"18-05 superseded surfaces may not enter the contemporary course.");
  for (const name of ["approach","withdraw","plus","focus","isolate","pan-left","home"]){
    assert.ok(viewer.includes("eighteenth-"+name),"18-06 missing inherited Regarding: "+name);
  }
}
const particular=name=>"eighteenth:pocketing:"+name;

async function position(locator) {
  await locator.scrollIntoViewIfNeeded();
  const box=await locator.boundingBox();
  assert.ok(box);
  return {x:box.x+box.width/2,y:box.y+box.height/2};
}

async function gesture(page,touch,start,end,hold=0) {
  if(!touch){
    await page.mouse.move(start.x,start.y);
    await page.mouse.down();
    if(end) await page.mouse.move(end.x,end.y,{steps:5});
    if(hold) await new Promise(resolve=>setTimeout(resolve,hold));
    await page.mouse.up();
    return;
  }
  const cdp=await page.context().newCDPSession(page);
  try{
    await cdp.send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[start]});
    if(end) for(const fraction of [.25,.5,.75,1]){
      await cdp.send("Input.dispatchTouchEvent",{type:"touchMove",touchPoints:[
        {x:start.x+(end.x-start.x)*fraction,y:start.y+(end.y-start.y)*fraction}
      ]});
    }
    if(hold) await new Promise(resolve=>setTimeout(resolve,hold));
    await cdp.send("Input.dispatchTouchEvent",{type:"touchEnd",touchPoints:[]});
  } finally{await cdp.detach();}
}

async function cleanOrbitStart(page) {
  const square=page.locator(aperture);
  await square.scrollIntoViewIfNeeded();
  return await square.evaluate(svg=>{
    const b=svg.getBoundingClientRect();
    return [[.32,.36],[.39,.34],[.23,.38],[.28,.58],[.55,.48]].map(([x,y])=>
      ({x:b.left+x*b.width,y:b.top+y*b.height})).find(({x,y})=>{
      const target=document.elementFromPoint(x,y);
      return target&&svg.contains(target)&&!target.closest("[data-eighteenth-pick],[data-eighteenth-hold]");
    });
  });
}

try{
  for(const viewport of [{width:1180,height:920},{width:390,height:844},{width:844,height:390}]){
    const touch=viewport.width!==1180;
    const context=await browser.newContext({viewport,hasTouch:touch,isMobile:touch,deviceScaleFactor:touch?2:1});
    try{
      const page=await context.newPage();
      const errors=[];
      page.on("pageerror",error=>errors.push(error.message));
      const activate=selector=>touch?page.locator(selector).tap():page.locator(selector).click();
      await page.goto(route);
      await page.waitForFunction(()=>window.liveSocket?.isConnected()===true);
      await gate(page,"selected","ninth");
      assert.equal(await page.locator(id("machine")).getAttribute("data-build"),build);
      const ordinaryScope={
        apertures:await page.locator(aperture).count(),
        legacy:await page.locator("#fourteenth-aperture,#machine-use,#seventeenth-e-aperture,#machine-fountain").count(),
        viewer:await page.locator(id("camera")+" button,"+id("home")).evaluateAll(controls=>controls.map(control=>control.id))
      };
      ordinary(ordinaryScope);
      assert.throws(()=>ordinary({...ordinaryScope,apertures:0}),/privileged/);
      assert.throws(()=>ordinary({...ordinaryScope,apertures:2}),/privileged/);
      assert.throws(()=>ordinary({...ordinaryScope,legacy:1}),/superseded/);
      assert.throws(()=>ordinary({...ordinaryScope,viewer:ordinaryScope.viewer.filter(name=>!name.endsWith("-home"))}),/missing inherited/);
      const bounds=await page.locator(id("square")).boundingBox();
      assert.ok(bounds.width<=viewport.width&&Math.abs(bounds.width-bounds.height)<1,"The appointed square survives rotation.");
      await activate(".eighteenth-custody summary");
      assert.deepEqual(await page.locator(id("square")).boundingBox(),bounds,"Build disclosure preserves the appointed square.");
      await activate(".eighteenth-custody summary");
      assert.equal(await page.locator(".eighteenth-custody details").evaluate(details=>details.open),false);
      assert.equal(await page.locator('button[data-stage-operation="configuration"]').count(),20);
      assert.ok((await page.locator('button[data-span]').evaluateAll(rows=>rows.map(row=>row.dataset.span))).every(n=>n==="1"));
      const begin=await optics(page);
      assert.deepEqual([begin.yaw,begin.pitch,begin.projection],[0,0,"front"],"18-12 initial centered Regarding.");
      assert.equal(await page.locator("[data-centered-axis]").getAttribute("data-centered-axis"),"XT TOWARD YT");
      const old=await page.request.get(route+"/inspectioning",{maxRedirects:0});
      assert.equal(old.status(),302,"18-04 the old inspection entrance yields the ordinary aperture.");
      assert.equal(old.headers().location,"/machine");
      assert.equal((await page.request.get(route.replace("/machine","/workshop/diorama-at-rest"))).status(),404);
      const measuredWidth=await actualArrangement(page);
      const originalStanding=await standing(page);
      const openPerch=async()=>{
        if((await page.locator(id("perch")).isHidden())){
          await activate(id("cob-surface"));
          await condition(page,id("machine"),"cobPresentation","flat");
        }
      };
      const round=async()=>{
        if((await page.locator(id("perch")).isVisible())){
          await activate(id("globular"));
          await condition(page,id("machine"),"cobPresentation","globular");
        }
      };
      const groundFiles=async()=>{
        await openPerch();
        const drawer=page.locator(id("file-drawer"));
        if(!(await drawer.evaluate(node=>node.open))) await activate(id("file-drawer")+" summary");
      };
      await openPerch();
      assert.equal(await actualArrangement(page),measuredWidth);
      assert.equal(await page.locator(id("perch")).getAttribute("data-cob"),"cob");
      assert.equal(await page.locator(id("perch")).getAttribute("data-zero"),"zero");
      for(const [defect,reason] of [["side",/lower CROSS/],["small",/dominant centered/],["seam",/signed FOUR/],["reading",/alongside its Thing/]]){
        await assert.rejects(()=>actualArrangement(page,defect),reason);
      }
      await round();
      assert.deepEqual(await standing(page),originalStanding,"Changing the COB’s presentation preserves exact authority and election.");
      if(process.env.EIGHTEENTH_ARRANGEMENT_ONLY==="1"){
        const pull=await position(page.locator(id("pull")));
        await gesture(page,touch,pull,{x:pull.x,y:pull.y+35});
        await gate(page,"apron","down");
        assert.equal(await page.locator('[data-stage-room="UNDERSTAGE"]').count()>0,true);
        await page.locator('[data-thing="understage"]').press("Enter");
        await gate(page,"selected","understage");
        assert.match(await page.locator(id("local-title")).textContent(),/UNDERSTAGE PROJECTIONING COMPOSEMENTING RESOURCE ROOM/);
        assert.equal(await page.locator(id("situated")).getAttribute("data-origin"),"understage");
        assert.equal(await page.locator(id("square")).evaluate(n=>Number(n.getBoundingClientRect().width.toFixed(2))),measuredWidth);
        assert.deepEqual(errors,[]);
        console.log(`Eighteenth APL Arrangementing ${viewport.width}×${viewport.height} · ${measuredWidth}px CROSS; COB furnishes Perch through ZERO; actual ${touch?"swipe":"pointer Pull"} and situated UNDERSTAGE`);
        continue;
      }
      const original=await standing(page);
      const filed=JSON.parse(await page.locator(id("machine")).getAttribute("data-filing"));

      await openPerch();
      await activate(id("across-4"));
      await condition(page,flat,"election","eighteenth:configuration/across/4");
      assert.equal(await page.locator('[data-configuration="eighteenth:configuration/across/4"]').count()>0,true);
      await activate(id("here-9"));
      await gate(page,"selected","ninth");
      await round();
      const table=page.locator('[data-thing="table"] circle');
      if(!touch){
        await table.hover();
        await condition(page,aperture,"pointing","table");
        assert.match(await page.locator(id("notice")).textContent(),/RE-Surfacing Table/);
      }
      await activate('[data-thing="table"] circle');
      await gate(page,"selected","table");
      await condition(page,flat,"election","eighteenth:configuration/here/5");
      assert.match(await page.locator(id("local")).textContent(),/Source/);
      assert.equal(await page.locator(id("situated")).getAttribute("data-origin"),"table");
      await page.locator(id("local-title")).click();
      const unchanged=await page.locator(aperture).getAttribute("data-filing");

      await activate(id("viewer")+" summary");
      await activate(id("approach"));
      let after=await optics(page);
      assert.ok(after.distance<begin.distance&&after.zoom===begin.zoom,"18-06 spatial approach.");
      await activate(id("plus"));
      const magnified=await optics(page);
      assert.ok(magnified.zoom>after.zoom&&magnified.distance===after.distance,"18-06 optical magnification.");
      await activate(id("withdraw"));
      assert.ok((await optics(page)).distance>after.distance);
      await activate(id("focus"));
      assert.deepEqual((await optics(page)).center,filed.things.table.point);
      await activate(id("isolate"));
      assert.equal(await page.locator(aperture).getAttribute("data-isolated"),"true");
      await activate(id("pan-left"));
      assert.ok((await optics(page)).x<0);
      await activate(id("home"));
      await page.waitForFunction(() => JSON.parse(document.querySelector("#eighteenth-aperture").dataset.regarding).projection === "front", null, {timeout:5000});
      assert.deepEqual(await optics(page),begin);
      await activate(id("viewer")+" summary");
      await openPerch();
      const oldFlat=await page.locator(flat).getAttribute("data-regarding");
      const orbit=await cleanOrbitStart(page);
      assert.ok(orbit,"Unclaimed aperture receives ordinary orbit input.");
      await gesture(page,touch,orbit,{x:orbit.x+53,y:orbit.y-31});
      after=await optics(page);
      assert.equal(after.projection,"volume");
      await condition(page,id("machine"),"cobPresentation","globular");
      assert.notEqual(after.yaw,begin.yaw);
      assert.notEqual(await page.locator(flat).getAttribute("data-regarding"),oldFlat);
      await activate(id("home"));
      await page.waitForFunction(() => JSON.parse(document.querySelector("#eighteenth-aperture").dataset.regarding).projection === "front", null, {timeout:5000});
      assert.deepEqual(await optics(page),begin);

      const pull=await position(page.locator(id("pull")));
      await gesture(page,touch,pull,{x:pull.x,y:pull.y+45});
      await gate(page,"apron","down");
      assert.equal(await page.locator('[data-stage-room="UNDERSTAGE"]').count()>0,true);
      await page.locator(id("fold-up")).press("Enter");
      await gate(page,"apron","up");
      await activate(id("refold"));
      await gate(page,"apron","folded");
      assert.deepEqual((await standing(page)).authority,original.authority,"18-10 unchanged material authority.");
      assert.equal(await page.locator(aperture).getAttribute("data-filing"),unchanged);

      await page.locator('[data-thing="lower-door"]').press("Enter");
      await gate(page,"selected","lower-door");
      await named(page,"Open / close little Door").click();
      await page.locator(id("grounding-open")).waitFor();
      await page.locator('[data-thing="pp-computer"]').press("Enter");
      await gate(page,"selected","pp-computer");
      await named(page,"Open / close cabinet").click();
      await page.locator(id("cabinet-open")).waitFor();

      for(const name of files){
        await groundFiles();
        await activate(id("file-"+name));
        await gate(page,"selected",particular(name));
        await condition(page,flat,"election",particular(name));
        const heldStanding=await standing(page);
        await round();
        assert.deepEqual(await standing(page),heldStanding);
        await page.locator(id("recover-locus")).waitFor();
        const material=page.locator('[data-file="'+particular(name)+'"]');
        assert.match(await material.getAttribute("data-ancestry"),/bridge → rail → cage/);
        assert.equal(await material.locator("[data-letter]").count(),25);
        const file=filed.materials.find(row=>row.id===particular(name));
        const hold=await position(page.locator(id("recover-locus")+" circle"));
        await gesture(page,touch,hold,null,150);
        assert.equal(await page.locator(id("recovered")).count(),0,"A short touch is not a recovery.");
        await gesture(page,touch,hold,null,600);
        await condition(page,id("recovered"),"source",file.id);
        assert.equal(await page.locator(id("recovered")).getAttribute("data-term"),file.term);
        assert.equal(await page.locator(id("recovered")).getAttribute("data-ancestry"),file.recovery.retained.lastRezippering);
        assert.deepEqual((await standing(page)).recovered.hereHere,file.address);
        await page.locator('[data-thing="cross"]').press("Enter");
        await gate(page,"selected","cross");
        await named(page,"Confirm from FIVE").click();
        await gate(page,"selected","five");
        assert.equal(await page.locator(id("recovered")).getAttribute("data-source"),file.id);
        await named(page,"Return through the same Bearing").click();
        await page.locator(id("recovered")).waitFor({state:"detached"});
        await condition(page,flat,"election",file.id);
      }

      if(!(await page.locator(id("situated")).evaluate(node=>node.open))){
        await page.locator(id("local-title")).click();
      }
      await activate(id("lamp-1"));
      await condition(page,'[data-lantern="0"]',"lanternOn","false");
      assert.equal(await page.locator('[data-lantern="1"]').getAttribute("data-lantern-on"),"true");
      await named(page,"Tilt sheet OVER ACROSS").click();
      await condition(page,'[data-sheet-angle]',"sheetAngle","15");
      assert.deepEqual((await standing(page)).authority,original.authority);

      const reciprocal=await context.newPage();
      reciprocal.on("pageerror",error=>errors.push(error.message));
      await reciprocal.goto(route+"/tf");
      await reciprocal.waitForFunction(()=>window.liveSocket?.isConnected()===true);
      await gate(reciprocal,"selected",particular("gardening"));
      assert.equal(await reciprocal.locator(aperture).getAttribute("data-filing"),unchanged);
      assert.equal(await reciprocal.locator(flat).getAttribute("data-basis"),"over-across");
      assert.equal(await reciprocal.locator(id("perch")).isHidden(),true);
      assert.deepEqual((await reciprocal.locator(id("machine")).getAttribute("data-filing").then(JSON.parse)).materials,filed.materials);
      await reciprocal.locator(id("viewer")+" summary").click();
      await reciprocal.locator(id("plus")).click();
      assert.notDeepEqual(await optics(page),await optics(reciprocal),"18-13 optical offices remain independent.");
      await groundFiles();
      await activate(id("file-bookshelf"));
      await round();
      await gate(reciprocal,"selected",particular("bookshelf"));
      await reciprocal.close();

      await activate(id("board"));
      await gate(page,"stage","within");
      assert.equal(await page.locator("[data-floor-vertices='8'][data-floor-scale='1']").count(),1);
      assert.equal(await page.locator('[data-thing^="ROOMING/"]').count(),8);
      assert.equal(await named(page,"PRETEND POOFING").count(),0);
      await page.locator('[data-thing="ROOMING/02"]').press("Enter");
      await gate(page,"selected","ROOMING/02");
      await named(page,"PRETEND POOFING").click();
      await gate(page,"stage","pocketing");
      assert.deepEqual(errors,[]);
      console.log(`Eighteenth actual ${touch?"touch":"desktop"} ${viewport.width}×${viewport.height} · filing, optical Return, apron, pockets, two connected offices and native Theatre`);
    } finally{await context.close();}
  }
} finally{await browser.close();}
