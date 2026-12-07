import assert from "node:assert/strict";
import {mkdir, writeFile} from "node:fs/promises";
import {join} from "node:path";

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const entrance = process.env.PSM_BROWSER_MACHINE_URL;
const build = process.env.EIGHTEENTH_EXPECT_BUILD;
const visuals = process.env.PSM_INAUGURAL_VISUALS;
assert.ok(entrance && build);
const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,args:["--no-sandbox"]});
const witness = {build, viewports:[]};

try {
  if (visuals) await mkdir(visuals,{recursive:true});
  for (const [width,height] of [[1180,920],[390,844]]) {
    const touch = width < height;
    const context = await browser.newContext({viewport:{width,height},isMobile:touch,hasTouch:touch});

    try {
      const page = await context.newPage();
      const touchSession = touch ? await context.newCDPSession(page) : null;
      const errors = [];
      page.on("pageerror", error => errors.push(error.message));
      const id = name => page.locator("#"+name);
      const phase = value => page.locator(`#civic-instrument[data-inaugural-phase="${value}"]`).waitFor();
      const ready = () => page.locator(`.phx-connected #civic-instrument[data-build="${build}"]`).waitFor();
      const shot = async name => {
        if (visuals) await id("civic-aperture").screenshot({path:join(visuals,`${width}x${height}-${name}.png`)});
      };
      const touchOrClick = locator => touch ? locator.tap() : locator.click();
      const screen = async points => id("civic-glass").evaluate((svg,points) => {
        const transform = svg.getScreenCTM();
        return points.map(([x,y]) => {
          const p = new DOMPoint(x,y).matrixTransform(transform);
          return {x:p.x,y:p.y};
        });
      },points);
      const move = (kind,point) => touch
        ? touchSession.send("Input.dispatchTouchEvent",{type:kind,touchPoints:point ? [point] : []})
        : page.mouse.move(point.x,point.y);
      const down = async point => {
        if (touch) await move("touchStart",point);
        else { await move(null,point); await page.mouse.down(); }
      };
      const up = () => touch ? move("touchEnd") : page.mouse.up();
      const trace = async points => {
        await down(points[0]);
        for (const point of points.slice(1)) await move("touchMove",point);
        await up();
      };
      const zero = async () => {
        assert.equal(await id("constitutional-middle").getAttribute("data-turn"),"0");
        const configuration = JSON.parse(await id("constitutional-middle").getAttribute("data-configuration"));
        assert.equal(configuration.acquired_road,null);
        assert.deepEqual(configuration.grounding,[3,0,-3]);
      };
      const globe = async bobbing => {
        assert.equal(await id("civic-rest-cob").getAttribute("data-morphology"),"globular");
        assert.equal(await id("civic-rest-cob").getAttribute("data-bobbing"),String(bobbing));
      };

      await page.goto(entrance);
      await ready();
      await phase("rest");
      await globe(true);
      await zero();
      await id("inaugural-door-01").waitFor();
      assert.equal(await id("ordinary-string").count(),0);
      const owner = await id("civic-aperture").elementHandle();
      await shot("rest");
      await id("anchored-circle").scrollIntoViewIfNeeded();
      const [start, finish] = await screen([[275,260],[275,330]]);
      await trace([start,finish]);
      await phase("rest");

      if (touch) await page.touchscreen.tap(start.x,start.y);
      else await page.mouse.click(start.x,start.y);
      await phase("seated");
      await globe(false);
      await zero();
      assert.equal(await id("civic-aperture").getAttribute("data-seat-taken"),"true");
      assert.equal(await id("ordinary-string").count(),0);
      const folded = await id("inaugural-approaching-fold").getAttribute("points");
      const ring = await screen(Array.from({length:31},(_,i) => [
        275+65*Math.cos(i*Math.PI/15),272+65*Math.sin(i*Math.PI/15),
      ]));
      await down(ring[0]);
      for (const point of ring.slice(1,16)) await move("touchMove",point);
      await page.waitForFunction(before =>
        document.querySelector("#inaugural-approaching-fold").getAttribute("points")!==before, folded);
      await phase("seated");
      for (const point of ring.slice(16)) await move("touchMove",point);
      await up();
      await phase("within");
      await globe(false);
      await zero();
      assert.equal(await page.locator("[data-inaugural-target=door]").count(),8);
      const before = await id("inaugural-door-01").locator("polygon").getAttribute("points");
      const bearing = await id("inaugural-door-01").getAttribute("data-bearing");
      const sweep = await screen([[254,430],[298,431],[328,435]]);
      await trace(sweep);
      await page.waitForFunction(points =>
        document.querySelector("#inaugural-door-01 polygon").getAttribute("points")!==points, before);
      assert.equal(await id("inaugural-door-01").getAttribute("data-bearing"),bearing);
      await zero();
      await shot("within");

      if (touch) {
        await touchOrClick(id("inaugural-door-02").locator("polygon"));
        await id("inaugural-refusal").getByText(/no inherited signed Pocketing/).waitFor();
        await phase("within");
      }
      await touchOrClick(id("inaugural-door-01").locator("polygon"));
      await phase("rooming");
      assert.equal(await id("inaugural-there-plane").getAttribute("data-extent"),"4");
      assert.equal(await id("inaugural-footing").getAttribute("data-extent"),"2");
      assert.equal(await id("inaugural-lock-cross").getAttribute("data-extent"),"2");
      if (touch) await touchOrClick(id("inaugural-pocket-2").locator("circle"));
      await zero();
      assert.equal(await id("ordinary-string").count(),0);

      await touchOrClick(id("inaugural-lock-cross").locator("circle"));
      await phase("locked");
      const oldToken = await id("civic-aperture").getAttribute("data-inaugural-token");
      await touchOrClick(id("inaugural-lock-cross").locator("circle"));
      await phase("rooming");
      await touchOrClick(id("inaugural-lock-cross").locator("circle"));
      await phase("locked");
      const token = await id("civic-aperture").getAttribute("data-inaugural-token");
      assert.notEqual(token,oldToken);
      await page.evaluate(stale => {
        const root = document.querySelector("#civic-instrument");
        const button = document.createElement("button");
        button.setAttribute("phx-click","inaugural");
        button.setAttribute("phx-value-action","confirm-keyboard");
        button.setAttribute("phx-value-token",stale);
        root.append(button);
        button.click();
        button.remove();
      },oldToken);
      await phase("locked");
      await zero();
      await shot("locked");

      const cross = id("inaugural-lock-cross").locator("circle");
      await cross.scrollIntoViewIfNeeded();
      const origin = await cross.evaluate(node=>{
        const {x,y,width,height}=node.getBoundingClientRect();
        return {x:x+width/2,y:y+height/2};
      });
      const displacement = (await screen([[0,0],[0,57]]))
        .reduce((delta,p,index) => index ? p.y-delta : p.y,0);
      await trace([origin,{x:origin.x,y:origin.y+displacement}]);
      await phase("confirmed");
      await globe(false);
      await zero();
      const receipt = JSON.parse(await id("civic-instrument").getAttribute("data-inaugural-receipt"));
      assert.ok(receipt.pocket.endsWith(touch ? "/02" : "/01"));
      assert.equal(receipt.door,"ROOMING/01");
      assert.equal(await owner.evaluate(node=>node===document.querySelector("#civic-aperture")),true);
      await id("ordinary-string").waitFor();
      await id("ordinary-string").focus();
      await globe(false);
      const holder = await id("civic-instrument").getAttribute("data-holding");
      await shot("confirmed");

      await page.reload();
      await ready();
      await phase("confirmed");
      assert.equal(await id("civic-instrument").getAttribute("data-holding"),holder);
      assert.deepEqual(JSON.parse(await id("civic-instrument").getAttribute("data-inaugural-receipt")),receipt);
      await zero();
      await id("ordinary-string").fill("Synthetic inaugural String");
      await id("civic-rest-cob").waitFor({state:"detached"});
      await zero();
      assert.deepEqual(errors,[]);
      const bounds = await id("civic-aperture").evaluate(node=>{
        const rect=node.getBoundingClientRect();
        return [rect.width,rect.height,node.closest(".toy-box-apparatus").getBoundingClientRect().width];
      });
      assert.deepEqual(bounds,[bounds[0],bounds[0],bounds[0]]);
      witness.viewports.push({width,height,bounds,door:receipt.door,pocket:receipt.pocket,
        address:receipt.address,bearing:receipt.bearing,turn:0,globularUntilAuthored:true,
        reloadSameReceipt:true,staleTokenRejected:true});
    } finally {
      await context.close();
    }
  }
  if (visuals) await writeFile(join(visuals,"verification.json"),JSON.stringify(witness,null,2)+"\n");
  console.log(JSON.stringify(witness,null,2));
} finally {
  await browser.close();
}
