import assert from "node:assert/strict";
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const build = process.env.THIRTIETH_EXPECT_BUILD || "213dce21ad50375ac3c0e76a51026cda9eb1469a";
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4351/machine";
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
});
const page = await browser.newPage({viewport:{width:1180,height:920}});
try {
  await page.goto(entrance);
  await page.locator(".phx-connected #at-rest-aperture[data-renderer=three][data-context-generation]").waitFor();
  const root=page.locator("#at-rest");
  assert.equal(await root.getAttribute("data-build"),build);
  const standing=await root.getAttribute("data-standing");
  const waitForSource = id => page.waitForFunction(id => {
    const hook=document.querySelector("#at-rest-hook");
    return window.liveSocket.owner(hook).getHook(hook).appliance.context?.selected?.id === id;
  }, id);
  async function elect(id) {
    await page.getByText("Regard a Thing",{exact:true}).click();
    await page.locator(`#at-rest-thing-list [data-thing="${id}"]`).click();
    await waitForSource(id);
  }
  await elect("working-seam");
  await page.locator("#at-rest-follow").click();
  await waitForSource("transverse-bar");

  const rays = await page.evaluate(() => {
    const hook = document.querySelector("#at-rest-hook");
    const app = window.liveSocket.owner(hook).getHook(hook).appliance;
    const box=app.canvas.getBoundingClientRect();
    const groups=[...app.meshes.values()].filter(g=>g.visible);
    const result={matched:null,blocked:null,ambiguous:null};
    for (let y=24; y<box.height-24; y+=3) {
      for(let x=24; x<box.width-24; x+=3) {
        const clientX=box.left+x,clientY=box.top+y;
        if(document.elementFromPoint(clientX,clientY)!==app.canvas) continue;
        const shown=app.hitIds({clientX,clientY});
        const point={x:2*x/box.width-1,y:1-2*y/box.height};
        const raw=app.ray.intersectObjects(groups,true).filter(h=>app.withinSource(h,point));
        const front=raw.find(h=>h.object.isMesh&&!h.object.material.transparent);
        const detail=()=>({clientX,clientY,shown,firstOpaque:front?.object.userData.id??null,
          nativeHits:[...new Set(raw.map(h=>h.object.userData.id))]});
        if(!result.matched && shown.length===1 && shown[0]==="seat") result.matched=detail();
        if(!result.blocked && raw.some(h=>h.object.userData.id==="seat") && !shown.includes("seat")) result.blocked=detail();
        if(!result.ambiguous && shown.includes("seat") && shown.length>1) result.ambiguous=detail();
        if(Object.values(result).every(Boolean)) return result;
      }
    }
    return result;
  });

  async function clickSample(sample) {
    if(!sample) return null;
    await page.mouse.click(sample.clientX,sample.clientY);
    const choices=page.locator("#at-rest-hit-choices");
    if(sample.shown.length>1) await choices.waitFor({state:"visible"});
    else if(sample.shown.length===1) await waitForSource(sample.shown[0]);
    return {selected:await page.locator("#at-rest-aperture").getAttribute("data-selected"),
      choices: await choices.isVisible()?await choices.locator("button").evaluateAll(nodes=>nodes.map(n=>n.dataset.thing)):[]};
  }
  const effects={blocked:await clickSample(rays.blocked),ambiguous:await clickSample(rays.ambiguous)};
  if (rays.ambiguous) {
    await page.locator("#at-rest-hit-choices [data-thing=seat]").click();
    await waitForSource("seat");
    effects.resolvedSeat=await page.locator("#at-rest-aperture").getAttribute("data-selected");
  }
  if (rays.matched) effects.matched=await clickSample(rays.matched);

  await elect("transverse-bar");
  const grip=page.locator("#at-rest-move-inscription");
  await grip.waitFor();
  const target=await page.evaluate(()=>{
    const hook=document.querySelector("#at-rest-hook");
    const app=window.liveSocket.owner(hook).getHook(hook).appliance;
    const p=app.placements.get("transverse-bar"), r=p.box, v=p.viewport;
    const candidates={insideFootprint:null,clear:null,outsideViewport:null};
    for(let dx=-240;dx<=240;dx+=4) for(let dy=-180;dy<=180;dy+=4) {
      if(Math.hypot(dx,dy)<20)continue;
      const left=r.left+dx,top=r.top+dy,right=left+r.width,bottom=top+r.height;
      const bound=left>=7&&top>=7&&right<=v.width-7&&bottom<=v.height-7;
      const intersects=p.footprint.some(poly=>poly.points.some(([x,y])=>x>=left&&x<=right&&y>=top&&y<=bottom));
      const clear=p.footprint.every(o=>right+5<o.bounds.left||left-5>o.bounds.right||bottom+5<o.bounds.top||top-5>o.bounds.bottom);
      if(!candidates.insideFootprint && bound && intersects)candidates.insideFootprint=[dx,dy];
      if(!candidates.clear && bound && clear)candidates.clear=[dx,dy];
      if(!candidates.outsideViewport && !bound)candidates.outsideViewport=[dx,dy];
    }
    return {candidates, footprintCount:p.footprint.length, viewport:[v.width,v.height]};
  });
  const pos = () => page.evaluate(()=>{
    const hook=document.querySelector("#at-rest-hook");
    const app=window.liveSocket.owner(hook).getHook(hook).appliance;
    return {preferred:app.offsets.get("transverse-bar").preferred??null, box:app.placements.get("transverse-bar")?.box.offset};
  });
  const movement={};
  for (const type of ["insideFootprint","outsideViewport","clear"]) {
    const delta=target.candidates[type];
    if(!delta)continue;
    const before=await pos(), bounds=await grip.boundingBox();
    const x=bounds.x+bounds.width/2,y=bounds.y+bounds.height/2;
    await page.mouse.move(x,y);
    await page.mouse.down();
    await page.mouse.move(x+delta[0],y+delta[1]);
    await page.mouse.up();
    movement[type]={delta,before,after:await pos()};
  }
  assert.equal(await root.getAttribute("data-standing"),standing);
  console.log(JSON.stringify({build,viewport:[1180,920],followed:"working-seam to transverse-bar",
    rays,effects,placement:target,movement,standing:JSON.parse(standing)},null,2));
} finally {await browser.close();}
