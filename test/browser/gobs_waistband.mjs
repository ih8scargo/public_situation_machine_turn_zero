import assert from "node:assert/strict";
import {createHash} from "node:crypto";
import {mkdir, readFile, writeFile} from "node:fs/promises";
import {join} from "node:path";

const entrance = process.env.PSM_BROWSER_MACHINE_URL;
const build = process.env.EIGHTEENTH_EXPECT_BUILD;
const visuals = process.env.PSM_WAISTBAND_VISUALS;
assert.ok(entrance && build);
const source = new URL("../../priv/grounding/twentieth/lawful-relationings.json", import.meta.url);
const {chart} = JSON.parse(await readFile(source, "utf8"));
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox"],
});
const numerical = {build, viewports: []};
const near = (a, b) => assert.ok(Math.abs(a-b) < 1e-8, `${a} differs from ${b}`);
const reciprocal = point => chart.table.map((origin, target) =>
  origin + chart.basis.reduce((sum, axis, i) => sum + axis[target] * (point[i] - chart.native[i]), 0));

async function drag(page, session, mode, step) {
  const grip = page.locator("#ordinary-transverse-bar .waistband-bar-grip");
  await grip.scrollIntoViewIfNeeded();
  const gesture = await grip.evaluate((element, mode) => {
    const control = element.parentElement;
    const svg = element.ownerSVGElement;
    const matrix = svg.getScreenCTM();
    const project = ([x,y]) => new DOMPoint(x,y).matrixTransform(matrix);
    const [from, toward] = JSON.parse(control.dataset.seam).map(project);
    const [here, inside] = JSON.parse(control.dataset.here).map(project);
    const span = Math.hypot(toward.x-from.x, toward.y-from.y);
    const across = [(toward.x-from.x)/span, (toward.y-from.y)/span];
    const normal = [-across[1], across[0]];
    const sign = Math.sign((inside.x-here.x)*normal[0] + (inside.y-here.y)*normal[1]);
    const direction = mode === "pull" ? normal.map(value => value*sign) : across;
    const center = new DOMPoint(0,0).matrixTransform(element.getScreenCTM());
    return {
      x:center.x, y:center.y, displacement:direction.map(value => value*span/(2*Number(control.dataset.limit))),
      hit:document.elementFromPoint(center.x,center.y)?.closest("[data-transverse-control]")?.id,
      obstruction:document.elementFromPoint(center.x,center.y)?.outerHTML.slice(0,250),
    };
  }, mode);
  const {x,y,displacement,hit,obstruction} = gesture;
  assert.equal(hit,"ordinary-transverse-bar", obstruction);
  const toward = {x:x+step*displacement[0],y:y+step*displacement[1]};
  if (session) {
    await session.send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[{x,y}]});
    await session.send("Input.dispatchTouchEvent",{type:"touchMove",touchPoints:[toward]});
    await session.send("Input.dispatchTouchEvent",{type:"touchEnd",touchPoints:[]});
  } else {
    await page.mouse.move(x,y);
    await page.mouse.down();
    await page.mouse.move(toward.x,toward.y,{steps:5});
    await page.mouse.up();
  }
}

try {
  if (visuals) await mkdir(visuals,{recursive:true});
  for (const [width,height] of [[1180,920],[390,844]]) {
    const touch = width < 600;
    const context = await browser.newContext({viewport:{width,height},isMobile:touch,hasTouch:touch});
    try {
      const page = await context.newPage();
      const errors = [];
      page.on("pageerror", error => errors.push(error.message));
      const touchSession = touch ? await context.newCDPSession(page) : null;
      const id = name => page.locator("#"+name);
      const read = async (name,attribute) => JSON.parse(await id(name).getAttribute("data-"+attribute));
      const resolution = () => read("ordinary-transverse","resolution");
      const points = name => id(name).getAttribute("points");
      const station = value => page.locator(`#ordinary-transverse-bar[data-station="${value}"]`).waitFor();
      const turn = value => page.locator(`#constitutional-middle[data-turn="${value}"]`).waitFor();
      const draft = async text => {
        await id("ordinary-string").fill(text);
        const digest = createHash("sha256").update(text).digest("hex");
        await page.locator(`#ordinary-waist-reading[data-draft-digest="${digest}"]`).waitFor();
        return digest;
      };
      const shot = async suffix => {
        if (visuals) await id("civic-aperture").screenshot({path:join(visuals,`${width}x${height}-${suffix}.png`)});
      };

      await page.goto(entrance);
      await page.locator(`.phx-connected #civic-instrument[data-build="${build}"]`).waitFor();
      const aperture = await id("civic-aperture").elementHandle();
      await id("computatorium-aboard").click();
      await station(0);
      await id("ordinary-transverse-bar").press("ArrowUp");
      await station(1);
      await id("ordinary-common-onward").click();
      await page.locator('#constitutional-middle[data-face="B"]').waitFor();
      assert.match(await id("ordinary-transverse-reading").innerText(), /YT TOWARD YT FROM THERE/);
      assert.equal((await resolution()).native.station,1);
      assert.equal(await read("ordinary-aligning","acquired-road"),null);
      await turn(0);
      await id("ordinary-common-onward").click();
      await page.locator('#constitutional-middle[data-face="A"]').waitFor();
      await id("ordinary-transverse-bar").press("Home");
      await station(0);

      await draft("Synthetic antecedent for the Waistband");
      await id("ordinary-address-cross").click();
      await id("ordinary-light-ray").waitFor();
      await id("constitutional-cross").locator("circle").click();
      await id("ordinary-re-step").click();
      await turn(1);
      const acquired = await read("ordinary-aligning","acquired-road");
      assert.equal(acquired.addresses.length,25);
      const material = (await read("ordinary-reciprocal","reading")).acquired;
      const authored = await draft("Synthetic prospective Waistband String");
      const neutral = await resolution();
      const outline = await points("ordinary-here-wedging");
      const crossing = await id("ordinary-transverse-crossing").locator("polyline").evaluateAll(
        lines => lines.map(line => line.getAttribute("points")));
      const wide = await id("ordinary-here-wedging").boundingBox();
      assert.equal(neutral.native.squares.length,4);

      await drag(page,touchSession,"across",2);
      await station(2);
      const narrow = await id("ordinary-here-wedging").boundingBox();
      assert.ok(narrow.width < wide.width);
      assert.notEqual(await points("ordinary-here-wedging"),outline);
      assert.notDeepEqual(await id("ordinary-transverse-crossing").locator("polyline").evaluateAll(
        lines => lines.map(line => line.getAttribute("points"))),crossing);
      assert.ok((await id("ordinary-issued-arc").boundingBox()).height > 0);
      await shot("a-wedging");
      await drag(page,touchSession,"across",-2);
      await station(0);
      assert.equal(await points("ordinary-here-wedging"),outline);

      const limit = neutral.native.limit;
      await drag(page,touchSession,"pull",limit);
      await station(limit);
      const end = await resolution();
      assert.equal(end.native.fraction,1);
      near(end.native.remaining,0);
      assert.deepEqual(end.native.held,neutral.native.held);
      near(end.native.grip[1],neutral.native.grip[1]);
      near(end.native.grip[2],neutral.native.grip[2]);
      assert.deepEqual(end.native.seam,neutral.native.seam);
      assert.deepEqual(end.native.reference,neutral.native.reference);
      assert.ok((await id("ordinary-transverse-crossing").boundingBox()).width > 0);
      await shot("a-sweep");
      const aProjection = await points("ordinary-transverse-projection");

      await id("ordinary-common-onward").click();
      await page.locator('#constitutional-middle[data-face="B"]').waitFor();
      const b = await resolution();
      assert.deepEqual(b.native,end.native);
      assert.equal(b.signed_fold,-end.signed_fold);
      assert.notEqual(await points("ordinary-transverse-projection"),aProjection);
      b.signed_outline.forEach((point,i) => point.forEach((value,j) =>
        near(value,reciprocal(end.native.outline[i])[j])));
      assert.match(await id("ordinary-transverse-reading").innerText(), /YT TOWARD YT FROM THERE/);
      await shot("b-sweep");
      await id("ordinary-common-onward").click();
      await page.locator('#constitutional-middle[data-face="A"]').waitFor();
      await drag(page,touchSession,"pull",-limit);
      await station(0);
      await drag(page,touchSession,"across",-limit);
      await station(-limit);
      const opposite = await resolution();
      assert.equal(opposite.native.fraction,1);
      assert.equal(opposite.signed_fold,-end.signed_fold);
      assert.deepEqual(opposite.native.held,neutral.native.held);
      await drag(page,touchSession,"across",limit);
      await station(0);

      await turn(1);
      assert.deepEqual(await resolution(),neutral);
      assert.equal(await points("ordinary-here-wedging"),outline);
      assert.deepEqual(await read("ordinary-aligning","acquired-road"),acquired);
      assert.deepEqual((await read("ordinary-reciprocal","reading")).acquired,material);
      assert.equal((await resolution()).native.reference.draftDigest,authored);
      assert.equal(await aperture.evaluate(node => node===document.querySelector("#civic-aperture")),true);
      const bounds = await aperture.evaluate(node => {
        const {width,height}=node.getBoundingClientRect();
        return {width,height,available:node.closest(".toy-box-apparatus").getBoundingClientRect().width};
      });
      assert.deepEqual(bounds,{width:bounds.available,height:bounds.available,available:bounds.available});
      assert.deepEqual(errors,[]);
      numerical.viewports.push({
        width,height,bounds,source:end.native.sources,stationLimit:limit,
        foldA:end.signed_fold,oppositeFoldA:opposite.signed_fold,foldB:b.signed_fold,held:end.native.held,
        developed:end.native.developed,wide:wide.width,narrow:narrow.width,turn:1,
        priorRoadPreserved:true,referenceRecovered:true,
      });
    } finally {
      await context.close();
    }
  }
  if (visuals) await writeFile(join(visuals,"verification.json"),JSON.stringify(numerical,null,2)+"\n");
  console.log(JSON.stringify(numerical,null,2));
} finally {
  await browser.close();
}
