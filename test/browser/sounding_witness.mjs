import assert from "node:assert/strict";

export async function quietSounding(page) {
  const audio = page.locator("#seventh-sounding");
  await page.locator('#seventh-sounding[data-nodes="0"]').waitFor({state:"attached"});
  assert.deepEqual(JSON.parse(await audio.getAttribute("data-frequencies")),[]);
  await page.locator('#seventh-table-plane[data-projects="1"]').waitFor({state:"attached"});
  assert.equal(await page.locator("#seventh-table-plane").count(),1);
}

async function open(page, id) {
  const details=page.locator("#"+id);
  if (await details.getAttribute("open")===null) await details.locator(":scope > summary").click();
}

export async function exerciseSounding(page, touch, capture) {
  const id = value => page.locator("#"+value);
  const audio = () => id("seventh-sounding").evaluate(node=>JSON.parse(node.dataset.reading));
  const model = () => id("seventh-table-plane").evaluate(node=>JSON.parse(node.dataset.reading));
  const show = () => open(page,"sounding-controls");
  const table = () => open(page,"table-plane-controls");
  await quietSounding(page);
  const initial=await model();
  assert.equal(initial.jacket.acquired.length,0);
  assert.equal(initial.shimmer.faces.length,6);
  assert.equal(Number(await id("seventh-table-plane").getAttribute("data-projects")),1);

  await table();
  await id("cage-still").click();
  await page.waitForFunction(()=>JSON.parse(document.querySelector("#seventh-table-plane").dataset.reading).shimmer.still);
  const samples=await id("seventh-table-plane").getAttribute("data-shimmer-sample");
  await page.evaluate(()=>new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve))));
  assert.equal(await id("seventh-table-plane").getAttribute("data-shimmer-sample"),samples);
  await id("cage-still").click();

  await show();
  await id("sounding-hertz").fill("220");
  await id("sounding-level").fill("0");
  await id("sounding-profile").getByRole("button",{name:"Appoint tone"}).click();
  await page.waitForFunction(()=>JSON.parse(document.querySelector("#seventh-sounding").dataset.reading).profile?.hz===220);
  await show();
  const audioGlobals=await page.evaluateHandle(()=>[window.AudioContext,window.webkitAudioContext]);
  await page.evaluate(()=>{window.AudioContext=undefined; window.webkitAudioContext=undefined;});
  await id("sounding-enable").click();
  await page.locator('#seventh-sounding[data-audio="unavailable"]').waitFor({state:"attached"});
  await quietSounding(page);
  await page.evaluate(([context,webkit])=>{window.AudioContext=context; window.webkitAudioContext=webkit;},audioGlobals);
  await audioGlobals.dispose();
  await show();
  await id("sounding-enable").click();
  await page.locator('#seventh-sounding[data-audio="running"]').waitFor({state:"attached"});
  await quietSounding(page);

  const setBar = async station => {
    await open(page,"seventh-reference");
    await id("seventh-bar-coordinate").fill(String(station));
    await page.waitForFunction(value=>
      JSON.parse(document.querySelector("#seventh-sounding").dataset.reading).sounding.mappings.bar.station===value,station);
  };
  const bars=[];
  for (const [lock, station] of [["from",-3],["toward",3]]) {
    await show();
    await id("sounding-lock-"+lock).click();
    await page.waitForFunction(lock=>
      JSON.parse(document.querySelector("#seventh-sounding").dataset.reading).sounding.mappings.bar.lock===lock,lock);
    await setBar(station);
    if (bars.length===0) {
      await quietSounding(page);
      await show();
      await id("sounding-elect-bar").click();
    }
    await page.locator('#seventh-sounding[data-nodes="2"]').waitFor({state:"attached"});
    const current=await audio();
    const frequencies=JSON.parse(await id("seventh-sounding").getAttribute("data-frequencies"));
    const comparison=current.sounding.mappings.bar;
    assert.ok(Math.abs(frequencies[0]-220)<1e-8);
    assert.ok(Math.abs(frequencies[1]-220*comparison.ratio)<1e-3);
    assert.equal(comparison.station,station);
    assert.equal(comparison.lock,lock);
    bars.push({comparison,frequencies});
    if (capture && station === 3) await capture("sounding-oscillators",id("sounding-controls"));
  }
  await show();
  await id("sounding-mute").click();
  await quietSounding(page);
  await id("sounding-mute").click();
  await page.locator('#seventh-sounding[data-nodes="2"]').waitFor({state:"attached"});
  await setBar(0);
  await quietSounding(page);
  assert.equal((await audio()).sounding.mappings.bar.ratio,1);

  await table();
  const canvas=id("table-regarding-canvas");
  await canvas.scrollIntoViewIfNeeded();
  const projection=await id("seventh-table-plane").evaluate(root=>{
    const canvas=root.querySelector("canvas");
    return {point:JSON.parse(root.dataset.drawnPoints)[0],width:canvas.width,height:canvas.height,
      extent:Number(root.dataset.nativeLength),intersections:Number(root.dataset.intersections)};
  });
  const box=await canvas.boundingBox();
  const [x,y]=[box.x+projection.point[0]*box.width/projection.width,box.y+projection.point[1]*box.height/projection.height];
  const press = touch ? (x,y)=>page.touchscreen.tap(x,y) : (x,y)=>page.mouse.click(x,y);
  await press(x,y);
  await page.locator('#seventh-table-plane[data-hit="0"]').waitFor({state:"attached"});
  await press(x+18,y+18);
  await id("table-prospective-standing").waitFor();
  const proposed=(await model()).vector;
  if (capture) await capture("table-plane-proposal",id("table-plane-controls"));
  assert.equal(proposed.point,0);
  assert.equal(proposed.acquisition,"refused");
  assert.ok(Math.abs(projection.extent-initial.table.contourLength)<1e-9);
  assert.equal(projection.intersections,2);
  await table();
  await id("table-vector-cancel").click();
  await id("table-prospective-standing").waitFor({state:"detached"});
  assert.equal((await model()).vector,null);
  await table();
  await id("table-vector-x").fill("0");
  await id("table-vector-y").fill("0");
  await id("table-vector-proposal").locator('[name="token"]').evaluate(input=>input.value="older-source");
  await id("table-vector-proposal").getByRole("button",{name:"Propose at the Table"}).click();
  await id("sounding-disposition").getByText(/exact current source revision/).waitFor();
  assert.equal((await model()).vector,null);
  await page.locator('#constitutional-middle[data-turn="0"]').waitFor();
  await quietSounding(page);

  return {synthetic:{hz:220,level:0},shimmer:initial.shimmer,stillSamples:JSON.parse(samples),
    lockedComparisons:bars,projection,proposal:proposed,staleRefused:true,unavailableWasQuiet:true,held:(await audio()).sounding.held};
}

export async function exerciseLanterning(page) {
  const id=value=>page.locator("#"+value);
  await id("ordinary-understage").click();
  await id("ordinary-station-appointment").waitFor();
  await id("station_count").selectOption("3");
  await id("ordinary-station-appointment").getByRole("button",{name:"Appoint at the Cross"}).click();
  await page.waitForFunction(()=>JSON.parse(document.querySelector("#ordinary-station-result")?.dataset.rule || "null")?.count===3);
  const rule=JSON.parse(await id("ordinary-station-result").getAttribute("data-rule"));
  assert.equal(rule.station,"projectioning-cross");
  assert.equal(rule.if,"seated");
  await id("ordinary-understage-return").click();
  await open(page,"table-plane-controls");
  await id("sounding-attend-1").click();
  await id("sounding-lantern-target").getByText(/TURN 1/).waitFor();
  await open(page,"table-plane-controls");
  await id("sounding-attend-2").click();
  await id("sounding-lantern-target").getByText(/TURN 2/).waitFor();
  await page.locator('#constitutional-middle[data-turn="1"]').waitFor();
  await quietSounding(page);
  return rule;
}
