import assert from "node:assert/strict";

const { chromium } = await import(process.env.ATLAS_PLAYWRIGHT ?? "playwright");
const url = process.env.ATLAS_URL ??
  "http://127.0.0.1:4210/docs/architecture/inspectioning/one-working-machine/index.html";
const browser = await chromium.launch({ executablePath: process.env.CHROMIUM_PATH, headless: true });
try {
  const page = await browser.newPage({ viewport: { width: 1440, height: 1060 } });
  const writes = [], errors = [];
  page.on("request", request => { if (request.method() !== "GET") writes.push(request.method()); });
  page.on("pageerror", error => errors.push(error.message));
  assert.equal((await page.goto(url)).status(), 200);
  await page.locator("#workbench").waitFor();
  await page.locator("[data-view=inheritance-view]").click();
  for (const file of ["bill-eleven.md", "viewer-requirements.md", "conjoint-build-plan.md"]) {
    const entrance = page.locator(`#inheritance-links a[href$="/${file}"]`);
    assert.equal(await entrance.count(), 1, file);
    assert.equal((await page.request.get(await entrance.getAttribute("href"))).status(), 200, file);
  }
  await page.locator("[data-view=operating-view]").click();
  const svg = page.locator("#operating-scene");
  const view = () => svg.evaluate(e => ({...e.dataset}));
  const signature = async () => {
    const {pose, material, acquired} = await view();
    return [pose, material, acquired, await page.locator("#magnitudes").textContent()];
  };
  const initial = await view();
  const poses = page.locator("#operating-pose");
  const select = (id,value) => page.locator("#"+id).selectOption(value);
  const checked = [];
  for (const stock of ["trial","native"]) {
    await select("operating-stock",stock);
    const addresses = await poses.locator("option").evaluateAll(options => options.map(o => o.value));
    assert.equal(addresses.length, stock === "trial" ? 47 : 45);
    for (const address of addresses) {
      await poses.selectOption(address);
      const before = await view();
      const frozen = await signature();
      await svg.press("ArrowRight");
      const pivoted = await view();
      assert.notEqual(pivoted.yaw,before.yaw,stock+"/"+address);
      await svg.press("PageUp");
      const approached = await view();
      assert.ok(Number(approached.distance)<Number(pivoted.distance),stock+"/"+address);
      assert.notEqual(approached.eye,pivoted.eye,stock+"/"+address);
      assert.equal(approached.zoom,pivoted.zoom,stock+"/"+address);
      await svg.press("PageDown");
      assert.ok(Math.abs(Number((await view()).distance)-Number(pivoted.distance))<1e-8,stock+"/"+address);
      assert.deepEqual(await signature(),frozen,stock+"/"+address);
    }
    checked.push(addresses.length);
  }
  const frozen = await signature();
  await page.locator("#operating-home").click();
  assert.equal((await view()).center,initial.center);
  assert.deepEqual((await signature()).slice(0,3),frozen.slice(0,3));
  const original = await view();
  let prior = Number(original.yaw), circuit = 0;
  for (let i=0;i<40;i++) {
    await svg.press("ArrowRight");
    const heading = Number((await view()).yaw);
    circuit += ((heading-prior+540)%360)-180;
    prior = heading;
  }
  assert.ok(circuit>360,circuit);
  assert.deepEqual(await signature(),frozen);

  await svg.scrollIntoViewIfNeeded();
  const bounds = await svg.boundingBox();
  const x = bounds.x + bounds.width*.5, y = bounds.y + bounds.height*.5;
  const panBefore = await view();
  await page.keyboard.down("Shift");
  await page.mouse.move(x,y);
  await page.mouse.down();
  await page.mouse.move(x+40,y+32,{steps:8});
  await page.mouse.up();
  await page.keyboard.up("Shift");
  const panAfter = await view();
  assert.notEqual(panAfter.pan,panBefore.pan);
  assert.equal(panAfter.yaw,panBefore.yaw);
  assert.equal(panAfter.distance,panBefore.distance);
  assert.deepEqual(await signature(),frozen);

  for (const format of ["front","plan","section","volume"]) {
    await select("operating-projection",format);
    const status = await page.locator("#operating-bearing").textContent();
    assert.ok(status.includes(format==="volume" ? "ROUNDABOUT" : "Flat "+format));
    assert.deepEqual(await signature(),frozen);
  }
  await page.locator("#reset").click();
  assert.ok(await page.locator("#motor-view").isVisible());
  assert.match(await page.locator("#motor-standing").textContent(),/AT REST/);
  assert.deepEqual(writes,[]);
  assert.deepEqual(errors,[]);

  for (const [viewer,count] of [["",10],["second/",14],["third/",11]]) {
    const historical = await browser.newPage();
    const retained = new URL("../machine-atlas/"+viewer+"viewer.html",url);
    const failures = [], missing = [];
    historical.on("pageerror",error=>failures.push(error.message));
    historical.on("response",response=>{ if(response.status()>=400) missing.push(response.url()); });
    assert.equal((await historical.goto(retained.href)).status(),200);
    const selector = historical.locator("#plate");
    await selector.locator("option").first().waitFor({state:"attached"});
    assert.equal(await selector.locator("option").count(),count,viewer);
    await selector.selectOption({index:1});
    await historical.waitForFunction(()=>Array.from(document.images).every(img=>img.complete&&img.naturalWidth>0));
    if(viewer==="third/") assert.ok(await historical.locator("#joint-geometry > *").count()>0);
    assert.deepEqual(failures,[],viewer);
    assert.deepEqual(missing,[],viewer);
    await historical.close();
  }
  console.log(`Viewer acceptance passed ${checked[0]} relieved and ${checked[1]} native frozen addresses, RE-STEP keyboard 360°, camera/pose independence, intact Return, succession links and three earlier viewers.`);
} finally {
  await browser.close();
}
