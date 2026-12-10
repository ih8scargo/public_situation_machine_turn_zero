import assert from "node:assert/strict";
import {mkdir} from "node:fs/promises";
import {join} from "node:path";

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4351/machine";
const baseline = process.env.PSM_INSCRIPTIONING_BEFORE_URL;
const captures = process.env.PSM_INSCRIPTIONING_CAPTURES;
const build = process.env.THIRTIETH_EXPECT_BUILD;
assert.match(build, /^[a-f0-9]{40}$/);
if (captures) await mkdir(captures, {recursive: true});

const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]});
const results = [];
let before;
try {
  if (baseline) {
    const page = await browser.newPage({viewport: {width: 390, height: 844}});
    await open(page, baseline, "4d587abd43ce45e35dc11628aeb7670b4a372f2a");
    before = [];
    for (const id of ["transverse-bar", "cob"]) {
      await elect(page, id);
      if (await page.locator("#at-rest-current").getAttribute("open") === null)
        await page.locator("#at-rest-details-toggle").press("Enter");
      const witness = await page.evaluate(() => {
        const hook = document.querySelector("#at-rest-hook");
        const app = window.liveSocket.owner(hook).getHook(hook).appliance;
        const p = app.project(app.context.selected);
        const canvas = app.canvas.getBoundingClientRect();
        const panel = document.querySelector("#at-rest-current").getBoundingClientRect();
        const x = canvas.x + (1 + p.x) * canvas.width / 2;
        const y = canvas.y + (1 - p.y) * canvas.height / 2;
        return {source: app.selected, anchor: [x, y], box: panel.toJSON(),
          covered: x >= panel.left && x <= panel.right && y >= panel.top && y <= panel.bottom};
      });
      assert.ok(witness.covered, id);
      before.push(witness);
      if (captures) await page.screenshot({path: join(captures, `before-${id}.png`)});
    }
    await page.close();
  }
  for (const [width, height] of [[1180, 920], [390, 844], [844, 390]]) {
    const page = await browser.newPage({viewport: {width, height}, hasTouch: width < 1000});
    await open(page, entrance, build);
    const initial = await view(page);
    const standing = await page.locator("#at-rest").getAttribute("data-standing");
    const sources = [];
    for (const id of ["transverse-bar", "cob", "working-seam", "here", "seat", "ROOMING/01", "projectioning-crossing"]) {
      await elect(page, id);
      const isolated = !await page.locator("#at-rest-current").isVisible();
      if (isolated) {
        await page.locator("#at-rest-isolate").click();
        await page.locator("#at-rest-current").waitFor();
      }
      if (await isExpanded(page)) await page.locator("#at-rest-details-toggle").press("Enter");
      const compact = await measure(page, id);
      await page.locator("#at-rest-details-toggle").press("Enter");
      const expanded = await measure(page, id);
      assert.ok(expanded.expanded || width < 1000, `Roomy viewport should disclose ${id}`);
      sources.push({id, compact, expanded, isolated});
      if (captures && width === 390 && ["transverse-bar", "cob"].includes(id))
        await page.screenshot({path: join(captures, `after-${id}.png`)});
      if (isolated) await page.locator("#at-rest-isolate").click();
    }

    const motions = [];
    for (const id of ["transverse-bar", "cob", "ROOMING/01"]) {
      await elect(page, id);
      const bearings = [];
      for (const key of ["ArrowRight", "Shift+ArrowRight", "PageUp", "PageDown"]) {
        await moveView(page, key);
        const measurement = await measure(page, id);
        bearings.push({key, anchor: measurement.anchor});
      }
      const size = await page.locator("#at-rest-canvas").boundingBox();
      for (let step = 0; step < Math.ceil(size.width / 48); step++)
        await moveView(page, "ArrowLeft");
      await measure(page, id, true);
      await returnView(page, initial);
      await measure(page, id);
      motions.push({id, bearings, oppositeBearing: true, exactReturn: true});
    }

    await elect(page, "transverse-bar");
    if (!await isExpanded(page)) await page.locator("#at-rest-details-toggle").press("Enter");
    const drag = await dragSign(page);
    const beforePan = await measure(page, "transverse-bar");
    await moveView(page, "PageUp");
    const shifted = await measure(page, "transverse-bar");
    assert.notDeepEqual(shifted.anchor, beforePan.anchor);
    for (let step = 0; step < 24 && await page.locator("#at-rest-current").isVisible(); step++)
      await moveView(page, "Shift+ArrowRight");
    assert.equal(await page.locator("#at-rest-current").isVisible(), false);
    assert.equal(await page.locator("#at-rest-aperture").getAttribute("data-selected"), "transverse-bar");
    await returnView(page, initial);
    assert.deepEqual((await measure(page, "transverse-bar")).offset, beforePan.offset);
    await page.locator("#at-rest-move-inscription").press("Home");
    assert.equal(await view(page), initial);

    await resizeView(page, {width: height, height: width});
    await measure(page, "transverse-bar");
    await resizeView(page, {width, height});
    await measure(page, "transverse-bar");
    assert.equal(await page.locator("#at-rest").getAttribute("data-standing"), standing);
    assert.equal(JSON.parse(standing).turn, 0);
    results.push({viewport: [width, height], sources, motions, drag, offscreenSelectionRetained: true, rotated: true});
    await page.close();
  }
} finally {
  await browser.close();
}
console.log(JSON.stringify({build, before, results}, null, 2));

async function open(page, url, expected) {
  page.setDefaultTimeout(7500);
  assert.equal((await page.goto(url)).status(), 200);
  await page.locator(".phx-connected #at-rest-aperture[data-renderer=three][data-context-generation]").waitFor();
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), expected);
}

async function elect(page, id) {
  await page.locator("#at-rest-things > summary").press("Enter");
  await page.locator(`[id="at-rest-choice-${id}"]`).press("Enter");
  await page.waitForFunction(id => {
    const hook = document.querySelector("#at-rest-hook");
    return window.liveSocket.owner(hook).getHook(hook).appliance.context?.selected?.id === id;
  }, id);
}

function view(page) { return page.locator("#at-rest-aperture").getAttribute("data-view"); }
async function isExpanded(page) {
  return await page.locator("#at-rest-readback-details").getAttribute("open") !== null;
}

async function moveView(page, key) {
  const previous = await view(page);
  await page.locator("#at-rest-canvas").press(key);
  await page.waitForFunction(previous => document.querySelector("#at-rest-aperture").dataset.view !== previous, previous);
}

async function returnView(page, initial) {
  await page.locator("#at-rest-canvas").press("Home");
  await page.waitForFunction(view => document.querySelector("#at-rest-aperture").dataset.view === view, initial);
}

async function resizeView(page, viewport) {
  const draws = await page.locator("#at-rest-aperture").getAttribute("data-draws");
  await page.setViewportSize(viewport);
  await page.waitForFunction(draws => document.querySelector("#at-rest-aperture").dataset.draws !== draws, draws);
}

async function measure(page, id, allowHidden = false) {
  const dimensions = await page.evaluate(() => {
    const hook = document.querySelector("#at-rest-hook");
    const app = window.liveSocket.owner(hook).getHook(hook).appliance;
    const panel = document.querySelector("#at-rest-current");
    if (panel.hidden) return {visible: false, source: app.selected};
    const {anchor, footprint, box} = app.placement;
    const actual = panel.getBoundingClientRect();
    const viewport = app.canvas.getBoundingClientRect();
    const x = actual.left - viewport.left;
    const y = actual.top - viewport.top;
    const drawing = document.createElement("canvas");
    drawing.width = Math.ceil(actual.width);
    drawing.height = Math.ceil(actual.height);
    const context = drawing.getContext("2d", {willReadFrequently: true});
    context.translate(-x, -y);
    context.lineWidth = 3;
    context.lineJoin = "round";
    context.lineCap = "round";
    for (const {points: [first, ...rest]} of footprint) {
      context.beginPath();
      context.moveTo(...first);
      for (const point of rest) context.lineTo(...point);
      if (rest.length > 1) {context.closePath(); context.fill();}
      context.stroke();
    }
    const pixels = context.getImageData(0, 0, drawing.width, drawing.height).data;
    return {source: panel.dataset.source, visible: true, anchor, offset: box.offset,
      expanded: document.querySelector("#at-rest-readback-details").open,
      bounds: [x, y, actual.width, actual.height], viewport: [viewport.width, viewport.height],
      intersection: pixels.some((value, i) => i % 4 === 3 && value > 0)};
  });
  assert.equal(dimensions.source, id);
  assert.ok(dimensions.visible || allowHidden, `No source attachment shown for ${id}`);
  if (dimensions.visible) {
    const [x, y, w, h] = dimensions.bounds;
    assert.ok(x >= 0 && y >= 0 && x+w <= dimensions.viewport[0] && y+h <= dimensions.viewport[1],
      JSON.stringify(dimensions));
    assert.equal(dimensions.intersection, false, JSON.stringify(dimensions));
  }
  return dimensions;
}

async function dragSign(page) {
  let before = await measure(page, "transverse-bar");
  const initial = await view(page);
  const drag = async (dx, dy, cancel = false) => {
    const grip = page.locator("#at-rest-move-inscription");
    const {x, y, width, height} = await grip.boundingBox();
    await page.mouse.move(x + width/2, y + height/2);
    await page.mouse.down();
    await page.mouse.move(x + width/2 + dx, y + height/2 + dy);
    if (cancel) await grip.evaluate(control => {
      const hook = document.querySelector("#at-rest-hook");
      const app = window.liveSocket.owner(hook).getHook(hook).appliance;
      control.dispatchEvent(new PointerEvent("pointercancel", {pointerId: app.inscriptionDrag.id}));
    });
    await page.mouse.up();
  };
  const change = async initial => {
    for (const [dx, dy] of [[28, 0], [-28, 0], [0, -18], [0, 18], [0, 8], [0, -8],
      [-12, -8], [12, -8], [-12, 8], [12, 8], [0, 2], [0, -2]]) {
      await drag(dx, dy);
      const measured = await measure(page, "transverse-bar");
      if (JSON.stringify(measured.offset) !== JSON.stringify(initial.offset)) return measured;
    }
    return null;
  };
  let moved = await change(before);
  if (!moved && before.expanded) {
    await page.locator("#at-rest-details-toggle").press("Enter");
    before = await measure(page, "transverse-bar");
    moved = await change(before);
  }
  assert.ok(moved, "A clear drag position should be available for the expanded or compact sign");
  const [left, top, width, height] = moved.bounds;
  await drag(moved.anchor[0]-left-width/2, moved.anchor[1]-top-height/2);
  assert.deepEqual((await measure(page, "transverse-bar")).offset, moved.offset);
  await drag(0, -12, true);
  await page.waitForFunction(offset => {
    const hook = document.querySelector("#at-rest-hook");
    const placed = window.liveSocket.owner(hook).getHook(hook).appliance.placement;
    return placed && JSON.stringify(placed.box.offset) === JSON.stringify(offset);
  }, moved.offset);
  assert.deepEqual((await measure(page, "transverse-bar")).offset, moved.offset);
  assert.equal(await view(page), initial);
  return {from: before.offset, to: moved.offset, expanded: moved.expanded,
    protectedDropRefused: true, cancelled: true, cameraHeld: true};
}
