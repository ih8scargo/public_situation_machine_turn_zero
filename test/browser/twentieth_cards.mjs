import assert from "node:assert/strict";
const {chromium}=await import(process.env.STEERING_PLAYWRIGHT||"playwright");
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,args:["--no-sandbox"]});
const url=process.env.PSM_BROWSER_MACHINE_URL||"http://127.0.0.1:4310/machine";
try {
  for(const viewport of [{width:1180,height:920},{width:390,height:844},{width:844,height:390}]){
    const touch=viewport.width!==1180;
    const c=await browser.newContext({viewport,hasTouch:touch,isMobile:touch,reducedMotion:"reduce",storageState:process.env.PSM_BROWSER_STORAGE_STATE||undefined});
    try{
      const a=await c.newPage();
      const errors=[];
      a.on("pageerror",error=>errors.push(error.message));
      await a.goto(url);
      await a.waitForFunction(()=>window.liveSocket?.isConnected());
      if(process.env.EIGHTEENTH_EXPECT_BUILD) assert.equal(await a.locator("#civic-instrument").getAttribute("data-build"),process.env.EIGHTEENTH_EXPECT_BUILD);
      assert.equal(await a.locator("#civic-instrument h1").textContent().then(text=>text.trim()),
        "YOUR VERY OWN COMPUTATORIUM FROM HERE.");
      const glass=a.locator("#civic-glass");
      const standing=(await a.locator("#civic-instrument").getAttribute("data-standing"));
      const before=await glass.boundingBox();
      if(standing==="arrival") await glass.press("Enter");
      await a.locator("#civic-holding").waitFor();
      assert.equal(await a.locator("#card-motor .card-strip button").count(),10);
      for(let n=0;n<10;n++){
        await a.locator("#card-elect-"+n).click();
        await a.waitForFunction(n=>document.querySelector("#card-motor-geometry")?.dataset.ordinal===String(n),n);
        assert.equal(await a.locator("#card-letter-curvature [data-letter-cage]").count(),25);
      }
      const after=await glass.boundingBox();
      assert.ok(Math.abs(before.width-after.width)<1&&Math.abs(after.width-after.height)<1);
      await a.locator("#card-elect-2").click();
      await a.locator("#card-computatorium").click();
      const bounds=a.locator('[data-card-geometrical-office="computatorium"] polyline');
      await bounds.first().waitFor();
      assert.equal(await bounds.count(),6);
      await a.locator("#card-computatorium").click();
      assert.equal(await a.locator('#card-motor-geometry [data-card-geometrical-office^="square-"]').count(),4);
      const geometry=a.locator("#card-motor-geometry");
      const atRest=a.locator('[data-card-geometrical-office="at-rest-projection"] polyline').first();
      assert.equal(await geometry.getAttribute("data-bearing"),"25");
      const projection=await atRest.getAttribute("points");
      await a.locator("#card-regard-left").click();
      await a.waitForFunction(()=>document.querySelector("#card-motor-geometry")?.dataset.bearing==="10");
      assert.notEqual(await atRest.getAttribute("points"),projection);
      const freeBearing=await atRest.getAttribute("points");
      await a.locator("#card-rereference").click();
      await a.waitForFunction(()=>document.querySelector("#card-motor-geometry")?.dataset.regardingCenter==="[3,2.4,-1]");
      await a.locator("#card-reference-return").click();
      await a.waitForFunction(points=>document.querySelector('[data-card-geometrical-office="at-rest-projection"] polyline')?.getAttribute("points")===points,freeBearing);
      await a.locator("#card-regard-right").click();
      await a.waitForFunction(()=>document.querySelector("#card-motor-geometry")?.dataset.bearing==="25");
      await glass.scrollIntoViewIfNeeded();
      const sweep=await glass.evaluate(node=>{
        const box=node.getBoundingClientRect();
        for(const [u,v] of [[.28,.43],[.12,.39],[.25,.6],[.13,.56]]){
          const from={x:Math.round(box.x+box.width*u),y:Math.round(box.y+box.height*v)};
          const to={x:Math.round(from.x+box.width*.16),y:from.y};
          const target=document.elementFromPoint(from.x,from.y);
          if(node.contains(target)&&!target.closest("[data-card-thing],button")) return {from,to};
        }
        throw new Error("No available part of the Card aperture for a Regarding sweep.");
      });
      const sweepOccasion=await geometry.getAttribute("data-sequence");
      if(touch){
        const cdp=await c.newCDPSession(a);
        await cdp.send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[sweep.from]});
        await cdp.send("Input.dispatchTouchEvent",{type:"touchMove",touchPoints:[sweep.to]});
        await cdp.send("Input.dispatchTouchEvent",{type:"touchEnd",touchPoints:[]});
        await cdp.detach();
      }else{
        await a.mouse.move(sweep.from.x,sweep.from.y);
        await a.mouse.down();
        await a.mouse.move(sweep.to.x,sweep.to.y,{steps:4});
        await a.mouse.up();
      }
      await a.waitForFunction(occasion=>{
        const g=document.querySelector("#card-motor-geometry");
        return g.dataset.sequence!==occasion&&Number(g.dataset.bearing)>25;
      },sweepOccasion);
      await a.locator("#card-return").click();
      await a.waitForFunction(()=>document.querySelector("#card-motor-geometry")?.dataset.bearing==="25");
      await a.locator("#card-square-3").click();
      await a.waitForFunction(()=>document.querySelector("#card-square-standing")?.textContent.includes("THROUGH FROM HERE"));
      await a.locator("#card-reciprocal").click();
      await a.waitForFunction(()=>document.querySelector("#card-square-standing")?.textContent.includes("HERE HERE"));
      const heldProjection=await atRest.getAttribute("points");
      await a.locator("#card-lock").click();
      await a.locator("#card-waist").click();
      await a.waitForFunction(()=>document.querySelector("#card-motor-geometry").dataset.waist==="90");
      await a.locator("#card-deformation").waitFor();
      assert.equal(await atRest.getAttribute("points"),heldProjection);
      const grip=a.locator('[data-card-thing="cross"]');
      await grip.scrollIntoViewIfNeeded();
      const handle=await grip.boundingBox();
      const from={x:Math.round(handle.x+handle.width/2),y:Math.round(handle.y+handle.height/2)};
      const to={x:from.x+38,y:from.y};
      if(touch){
        const cdp=await c.newCDPSession(a);
        await cdp.send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[from]});
        await cdp.send("Input.dispatchTouchEvent",{type:"touchMove",touchPoints:[to]});
        await cdp.send("Input.dispatchTouchEvent",{type:"touchEnd",touchPoints:[]});
        await cdp.detach();
      }else{
        await a.mouse.move(from.x,from.y);
        await a.mouse.down();
        await a.mouse.move(to.x,to.y,{steps:4});
        await a.mouse.up();
      }
      await a.waitForFunction(()=>document.querySelector("#card-motor-geometry").dataset.cross==="45");
      assert.equal(await a.locator("#card-motor-geometry").getAttribute("data-waist"),"90");
      assert.equal(await geometry.getAttribute("data-bearing"),"25");
      assert.equal(await atRest.getAttribute("points"),heldProjection);
      const prior=await a.locator("#card-motor").getAttribute("data-occasion");
      await a.locator("#card-through").click();
      await a.locator('#card-motor-geometry [data-card-geometrical-office="pointing"]').waitFor();
      assert.notEqual(await a.locator("#card-motor").getAttribute("data-occasion"),prior);
      const inscription=a.locator("#card-inscription textarea");
      if(!process.env.PSM_BROWSER_STORAGE_STATE) assert.equal(await inscription.inputValue(),"");
      assert.equal(await inscription.getAttribute("placeholder"),null);
      await inscription.fill("First PRETEND α");
      await a.locator("#card-inscription button").click();
      await a.waitForFunction(()=>document.querySelector("#card-material")?.textContent.trim()==="First PRETEND α");
      await a.locator("#card-tongue").click();
      await a.waitForFunction(()=>document.querySelector("#card-threshold")?.textContent.includes("Selected TOWARD"));
      assert.equal(await a.locator("#card-motor-geometry").getAttribute("data-authority"),"HELD");

      const b=await c.newPage();
      await b.goto(url+"/tf");
      await b.waitForFunction(()=>window.liveSocket?.isConnected());
      await b.waitForFunction(()=>document.querySelector("#card-material")?.textContent.trim()==="First PRETEND α");
      assert.equal(await b.locator("#card-motor-geometry").getAttribute("data-side"),"B");
      assert.equal(await b.locator("#card-motor-geometry").getAttribute("data-cross"),"0");
      assert.equal(await b.locator("#card-motor-geometry").getAttribute("data-bearing"),"25");
      await b.locator("#card-reciprocal").click();
      await b.locator("#card-reading summary").first().click();
      await b.waitForFunction(()=>document.querySelector("#card-purchases")?.textContent.includes("6.000, 4.020, -2.000"));
      await b.locator("#card-eye").click();
      for(let n=0;n<10;n++){
        await b.locator("#card-elect-"+n).click();
        await b.waitForFunction(n=>document.querySelector("#card-motor-geometry")?.dataset.face.endsWith("/across/"+n),n);
      }
      await b.locator("#card-elect-2").click();
      await b.waitForFunction(()=>document.querySelector("#card-motor-geometry")?.dataset.ordinal==="2");
      await a.reload();
      await a.waitForFunction(()=>document.querySelector("#card-motor-geometry")?.dataset.cross==="45");
      assert.equal(await a.locator("#card-material").textContent().then(x=>x.trim()),"First PRETEND α");
      await a.locator("#card-return").click();
      await a.waitForFunction(()=>document.querySelector("#card-motor-geometry").dataset.cross==="0");
      assert.equal(await a.locator("#card-material").textContent().then(x=>x.trim()),"First PRETEND α");
      await a.locator("#card-elect-6").click();
      await a.locator("#card-one-tenth").waitFor();
      assert.equal(await a.locator('[data-card-geometrical-office="footing-tenth"]').count(),1);
      await a.locator("#card-reading summary").first().click();
      for(const joint of ["ground-optical","hinge-glass","occupied-mount","load-path","field-side","wedging-optical","footing-join","tongue-lockings","tail-pinning"]){
        await a.locator("#card-joint-"+joint).click();
        const reading=a.locator(`#card-joint-reading[data-joint="${joint}"]`);
        await reading.waitFor();
        assert.match(await reading.textContent(),/YELLOW/);
        assert.equal(await a.locator("#card-reading").evaluate(node=>node.open),true);
        const paths=a.locator('#card-motor-geometry [data-inspected="true"] polyline');
        assert.ok(await paths.count()>0);
      }
      await a.locator("#card-next").click();
      await a.waitForFunction(()=>document.querySelector("#card-motor-geometry")?.dataset.ordinal==="7");
      await a.locator("#card-elect-9").click();
      await a.locator("#card-apron").click();
      await a.locator("#card-resources").waitFor();
      if(!await a.locator("#responsive-apron").count()) await a.locator("#card-understage").getByRole("button",{name:"Open the three equal extents"}).click();
      await a.locator("#responsive-apron").waitFor();
      const squares=await a.locator("#civic-glass,#responsive-apron,#responsive-consoling").evaluateAll(nodes=>nodes.map(node=>node.getBoundingClientRect().width));
      assert.equal(squares.length,3);
      assert.ok(squares.every(x=>Math.abs(x-squares[0])<1));
      await a.locator("#card-elect-2").click();
      await a.locator("#card-originating-here").waitFor();
      assert.equal(await geometry.getAttribute("data-originating-here"),"[3,1.75,-2.0875]");
      assert.equal(await geometry.getAttribute("data-wedging"),"[3,2.4,-1]");
      if(await a.locator("#card-rooming-form").count()){
        await a.locator("#card-pocket-1").click();
        await a.waitForFunction(()=>document.querySelector("#card-objection")?.textContent.includes("stand FROM, FROM HERE?"));
        await a.locator("#card-rooming-form input").fill("My FROM Standing");
        await a.locator("#card-rooming-form button").click();
      }
      await a.locator("#card-rooming-standing").waitFor();
      await a.locator("#card-pocket-1").click();
      await a.locator("#card-particularize-form").waitFor();
      await a.locator("#card-particularize-form [name='purchase[u]']").fill("0.18");
      await a.locator("#card-particularize-form [name='purchase[v]']").fill("-0.10");
      await a.locator("#card-particularize-form button").click();
      const particular=a.locator("#card-particular");
      await particular.waitFor();
      const preservedWorld=await particular.getAttribute("data-world");
      assert.notEqual(preservedWorld,"[3,1.75,-2.0875]");
      const slate=a.locator('[data-card-geometrical-office="c-slate"] polyline').first();
      const fixedSlate=await slate.getAttribute("points");
      await a.locator("#card-slate-aperture").click();
      await a.locator("#card-slate-window").waitFor();
      await a.locator("#card-interpolate-2").click();
      await a.locator('#card-interpolation-reading[data-fraction="0.5"]').waitFor();
      assert.equal(await slate.getAttribute("points"),fixedSlate);
      assert.equal(await geometry.getAttribute("data-bearing"),"25");
      await b.waitForFunction(value=>document.querySelector("#card-particular")?.dataset.world===value,preservedWorld);
      await b.locator("#card-regard-pocket").click();
      await b.waitForFunction(()=>document.querySelector("#card-motor-geometry")?.dataset.regardingCenter!==document.querySelector("#card-particular")?.dataset.world && document.querySelector("#card-motor-geometry")?.dataset.regardingCenter.startsWith("[7"));
      await b.locator("#card-reference-return").click();
      await a.locator("#card-elect-5").click();
      await a.locator("#card-ready-threshold").click();
      await a.locator("#card-ready-reading").waitFor();
      assert.match(await a.locator("#card-ready-reading").textContent(),/HELD/);
      await a.locator("#card-tongue-sample-1").click();
      await a.locator('#card-tongue-chart[data-parameter="0.5"]').waitFor();
      assert.match(await a.locator("#card-tongue-chart").textContent(),/0.990/);
      for (const [sheet, chart] of [[a,"A"],[b,"B"]]) {
        await sheet.locator("#card-elect-5").click();
        const ledger = sheet.locator("#card-seam-reading");
        await sheet.locator(`#card-seam-reading[data-chart="${chart}"][data-halves="0"]`).waitFor();
        const revision = await ledger.getAttribute("data-revision");
        const original = Number(await ledger.getAttribute("data-remaining"));
        const material = await sheet.locator("#card-material").textContent();
        for (let half=1; half<=5; half++) {
          if (touch) await sheet.locator("#card-seam-half").tap();
          else await sheet.locator("#card-seam-half").press("Enter");
          await sheet.locator(`#card-seam-reading[data-halves="${half}"]`).waitFor();
          assert.equal(await ledger.getAttribute("data-revision"),revision);
          assert.equal(Number(await ledger.getAttribute("data-consumed")),half*.5);
          assert.ok(Math.abs(Number(await ledger.getAttribute("data-remaining"))-(original-half*.5)) < 1e-12);
        }
        assert.equal(await ledger.getAttribute("data-terminal"),"true");
        assert.ok(await sheet.locator("#card-seam-half").isDisabled());
        assert.match(await ledger.textContent(),/0\.314167404 EX-TENT remaining/);
        await sheet.locator('[data-card-geometrical-office="c-half-course"] polyline').first().waitFor();
        for (let half=4; half>=0; half--) {
          await sheet.locator("#card-seam-back").click();
          await sheet.locator(`#card-seam-reading[data-halves="${half}"]`).waitFor();
        }
        assert.equal(Number(await ledger.getAttribute("data-remaining")),original);
        assert.equal(await sheet.locator("#card-material").textContent(),material);
      }
      await a.locator("#card-return").click();
      await a.waitForFunction(()=>document.querySelector("#card-motor-geometry")?.dataset.bearing==="25");
      await a.locator("#card-toy-box").click();
      const toy=a.locator("#toy-box-opening");
      const toyTab=a.locator("#toy-box-tab");
      await a.waitForFunction(()=>window.liveSocket?.isConnected()&&document.querySelector("#toy-box-opening")?.dataset.medium);
      const media=await toy.getAttribute("data-medium");
      const gap=await toy.getAttribute("data-gap");
      await toyTab.press("Enter");
      await a.locator("#toy-box-receiving").waitFor();
      await a.waitForFunction(()=>document.querySelector("#toy-box-opening")?.dataset.standing==="groundward"&&
        !document.querySelector("#toy-box-opening")?.hasAttribute("data-phx-ref-loading"));
      assert.equal(await toy.getAttribute("data-medium"),media);
      assert.equal(await toy.getAttribute("data-gap"),gap);
      await a.locator("#toy-box-return").click();
      await a.locator("#toy-box-receiving").waitFor({state:"hidden"});
      await a.waitForFunction(()=>document.querySelector("#toy-box-opening")?.dataset.standing==="closed"&&
        !document.querySelector("#toy-box-opening")?.hasAttribute("data-phx-ref-loading"));
      await a.getByRole("link",{name:"Return to Coming Aboard"}).click();
      await a.waitForFunction(()=>window.liveSocket?.isConnected());
      await a.locator("#card-elect-2").click();
      await a.locator("#card-reading summary").first().click();
      for(const action of ["groundward","return"]){
        await a.getByRole("button",{name:new RegExp("HERE Square Tab · "+action)}).first().waitFor();
      }
      assert.deepEqual(errors,[]);
      console.log(`Twentieth ${viewport.width}×${viewport.height}: twenty Faces, independent aperture sweep and both pivots, nine joint readbacks, held Slate, reciprocal Pocketing, Tongue and signed Return`);
    }finally{await c.close();}
  }
}finally{await browser.close();}
