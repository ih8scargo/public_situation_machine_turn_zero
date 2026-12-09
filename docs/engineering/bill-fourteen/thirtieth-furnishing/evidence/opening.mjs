import assert from "node:assert/strict";
import {mkdir} from "node:fs/promises";
import {join} from "node:path";

const {chromium}=await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const origin=process.env.BILL14_ORIGIN;
const output=process.env.BILL14_CAPTURES;
const expected=process.env.EIGHTEENTH_EXPECT_BUILD;
const isolated=process.env.BILL14_OPENING_GESTURES==="true";
assert.match(origin,/^http:\/\/127\.0\.0\.1:\d+$/);
assert.match(expected,/^[0-9a-f]{40}$/);
assert.ok(!isolated || expected==="d6e37b6b165f369da9bcdaa40cbe79e14483495f");
if (isolated) {
  assert.equal(origin,"http://127.0.0.1:4340");
  const status=await fetch(origin+"/machine/status");
  assert.ok(status.ok());
  assert.equal((await status.text()).trim(),"PSM private appliance "+expected);
}
if (output) await mkdir(output,{recursive:true});
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,args:["--no-sandbox"]});
const cases=[
  [1180,920,false,"desktop"],
  [390,844,true,"portrait"],
  [844,390,true,"landscape"],
  [620,730,false,"reduced-motion"],
];
const results=[];
try {
  for(const [width,height,touch,name] of cases) {
    const context=await browser.newContext({viewport:{width,height},hasTouch:touch,isMobile:touch,
      reducedMotion:name==="reduced-motion"?"reduce":"no-preference"});
    const page=await context.newPage();
    const response=await page.goto(origin);
    assert.ok(response.ok());
    const appliance=page.locator(`#civic-instrument[data-build="${expected}"]`);
    await appliance.waitFor();
    if (isolated) await page.locator(".phx-connected #civic-instrument").waitFor();
    const inspect=()=>page.evaluate(()=>{
      const one=id=>document.getElementById(id);
      const rect=id=>{
        const node=one(id);
        if (!node) return null;
        const {x,y,width:w,height:h}=node.getBoundingClientRect();
        return {x,y,w,h};
      };
      const root=one("civic-instrument");
      const cob=one("civic-rest-cob");
      const stage=one("situationing-staging");
      const counts={};
      for (const id of ["civic-aperture","civic-glass","constitutional-flat","ordinary-string","ordinary-seat"])
        counts[id]=document.querySelectorAll(`#${id}`).length;
      const holding=root.hasAttribute("data-holding");
      return {
        view:{width:document.documentElement.clientWidth,height:innerHeight},
        phase:root.dataset.inauguralPhase??null,
        holding, turn:one("constitutional-middle")?.dataset.turn??null,
        glass:rect("civic-glass"), aperture:rect("civic-aperture"),
        glass_viewbox:one("civic-glass")?.getAttribute("viewBox")??null,
        stagingWidth:stage?.getBoundingClientRect().width??null,
        cob:{rect:rect("civic-rest-cob"),morphology:cob?.dataset.morphology??null,
          bobbing:cob?.dataset.bobbing??null},
        flat:rect("constitutional-flat"),
        door_faces:document.querySelectorAll("[data-inaugural-target=door]").length,
        counts
      };
    });
    const atRest=await inspect();
    if (output && (name==="desktop" || name==="portrait"))
      await page.screenshot({path:join(output,`opening-${name}.png`),animations:"disabled"});
    let seated=null;
    if (isolated) {
      const glass=page.locator("#civic-glass");
      const point=await glass.evaluate((node,isTouch)=>{
        const m=node.getScreenCTM();
        const p=new DOMPoint(275,isTouch?285:260).matrixTransform(m);
        return {x:p.x,y:p.y};
      },touch);
      assert.equal(atRest.phase,"rest");
      assert.equal(atRest.turn,"0");
      assert.equal(atRest.holding,false);
      if (name==="portrait") await page.touchscreen.tap(point.x,point.y);
      else if (name==="desktop") await page.mouse.click(point.x,point.y);
      if (name==="portrait" || name==="desktop") {
        await page.locator('#civic-instrument[data-inaugural-phase="seated"]').waitFor();
        seated=await inspect();
        assert.equal(seated.turn,"0");
        assert.equal(seated.cob.bobbing,"false");
        assert.equal(seated.counts["ordinary-string"],0);
        if (output) await page.screenshot({path:join(output,`arrest-${name}.png`),animations:"disabled"});
      }
    }
    results.push({name,url:new URL(page.url()).pathname,atRest,seated});
    await context.close();
  }
} finally {
  await browser.close();
}
console.log(JSON.stringify({revision:expected,isolated,results},null,2));
