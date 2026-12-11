import assert from "node:assert/strict";
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT);
const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]});
const page = await browser.newPage({viewport:{width:1180,height:920}});
await page.goto(process.env.PSM_BROWSER_MACHINE_URL);
await page.locator('.phx-connected #at-rest-aperture[data-renderer="three"]').waitFor();
const standing = await page.locator("#at-rest").getAttribute("data-standing");
const layouts = [];
for (const [width,height] of [[1180,920],[820,1180],[390,844],[844,390],[1180,920]]) {
  await page.setViewportSize({width,height});
  await page.evaluate(() => new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve))));
  const data = await page.evaluate(() => {
    const stage = document.querySelector("#at-rest-staging").getBoundingClientRect();
    const box = document.querySelector("#at-rest-aperture").getBoundingClientRect();
    return {width:box.width,height:box.height, offset:box.x + box.width/2 - (stage.x + stage.width/2),
      canvasCount:document.querySelectorAll("#at-rest-aperture canvas").length,
      standing:document.getElementById("at-rest").dataset.standing,
      perFootingControl:!!document.querySelector('[data-view="lanterning"]')};
  });
  assert.ok(Math.abs(data.width-data.height)<1);
  assert.ok(Math.abs(data.offset)<1);
  assert.equal(data.canvasCount,1);
  assert.equal(data.standing,standing);
  layouts.push({viewport:[width,height],...data});
}
console.log(JSON.stringify({layouts},null,2));
await browser.close();
