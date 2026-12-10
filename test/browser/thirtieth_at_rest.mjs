import assert from "node:assert/strict";
import {mkdir} from "node:fs/promises";
import {join} from "node:path";
import {PerspectiveCamera, Vector3} from "../../assets/node_modules/three/build/three.module.js";

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4350/machine";
const build = process.env.THIRTIETH_EXPECT_BUILD;
const captures = process.env.PSM_THIRTIETH_CAPTURES;
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine$/);
assert.match(build, /^[a-f0-9]{40}$/);
if (captures) await mkdir(captures, {recursive: true});

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
});

const results = [];
const dimensions = [[1180, 920, false], [390, 844, true], [844, 390, true]];
try {
  for (const [width, height, touch] of dimensions) {
    const context = await browser.newContext({viewport: {width, height}, hasTouch: touch, reducedMotion: "reduce"});
    try {
      results.push(await exercise(await context.newPage(), width, height, touch, context));
    } finally {
      await context.close();
    }
  }
} finally {
  await browser.close();
}
console.log(JSON.stringify({build, profile: "thirtieth-at-rest", entrance, results}, null, 2));

async function exercise(page, width, height, touch, context) {
  const errors = [];
  const clientEvents = [];
  const serverFrames = [];
  page.on("pageerror", error => errors.push(error.message));
  page.on("websocket", socket => {
    socket.on("framesent", ({payload}) => {
      const frame = JSON.parse(payload.toString());
      if (frame[3] === "event") clientEvents.push(frame[4]);
    });
    socket.on("framereceived", frame => serverFrames.push(Buffer.byteLength(frame.payload)));
  });
  const at = name => page.locator("#at-rest-" + name);
  const root = page.locator("#at-rest");
  const aperture = at("aperture");
  const canvas = at("canvas");
  const read = async () => JSON.parse(await aperture.getAttribute("data-view"));
  const waitView = async old => page.waitForFunction(previous => {
    const aperture = document.querySelector("#at-rest-aperture");
    return aperture.dataset.view !== previous;
  }, JSON.stringify(old));
  const action = async (name, old) => {
    await at(name).click();
    await waitView(old);
    return read();
  };

  const response = await page.goto(entrance);
  assert.equal(response.status(), 200);
  await page.locator(".phx-connected #at-rest-aperture[data-renderer='three']").waitFor();
  await page.locator("#at-rest-aperture[data-context-generation]").waitFor();
  assert.equal(await root.getAttribute("data-build"), build);
  assert.equal(await root.getAttribute("data-profile"), "thirtieth-at-rest");
  await at("cob").waitFor();
  await at("here").waitFor();
  assert.equal(await page.locator("canvas").count(), 1);
  const bounds = await containedSquare(page, aperture);
  assert.equal(await page.locator(".at-rest-staging > aside").count(), 0);
  const staged = await page.locator(".at-rest-staging").boundingBox();
  assert.ok(Math.abs(bounds.x + bounds.width / 2 - staged.x - staged.width / 2) < 1);
  const standing = await root.getAttribute("data-standing");
  assert.deepEqual(JSON.parse(standing), {
    holding: false, material_present: false, revision: 0, sequence: 0, turn: 0
  });
  const sceneText = await at("scene-source").getAttribute("data-scene");
  const scene = JSON.parse(sceneText);
  assert.equal(scene.frame, "Native World · A");
  const seam = scene.things.find(thing => thing.id === "working-seam");
  assert.deepEqual(seam.shapes, [{kind: "line", points: [seam.registration.from, seam.registration.toward]}]);
  assert.deepEqual(seam.registration.axis, [1, 0, 0]);
  assert.equal(seam.registration.extent, 4);
  assert.notDeepEqual(seam.shapes, scene.things.find(thing => thing.id === "transverse-bar").shapes);
  const initial = await read();
  const cob = await at("cob").boundingBox();
  assert.ok(Math.abs(cob.x + cob.width / 2 - (bounds.x + bounds.width / 2)) < bounds.width / 5);
  const boot = await page.evaluate(() => ({
    usableFrameMs: Number(document.querySelector("#at-rest-aperture").dataset.firstFrameMs),
    assets: performance.getEntriesByType("resource")
      .filter(resource => /\/assets\/(js|css)\/app\./.test(resource.name))
      .map(resource => ({file: new URL(resource.name).pathname, bytes: resource.encodedBodySize}))
  }));
  if (captures) await page.screenshot({path: join(captures, `opening-${width}x${height}.png`)});

  const project = async (data, fraction, normalOffset = 0) => {
    const box = await canvas.boundingBox();
    const camera = new PerspectiveCamera(44, box.width / box.height, 0.025, 200);
    camera.position.fromArray(data.eye);
    camera.lookAt(new Vector3(...data.center));
    camera.zoom = data.zoom;
    camera.updateMatrixWorld();
    camera.updateProjectionMatrix();
    const position = a => new Vector3(...a).project(camera);
    const a = position(seam.registration.from);
    const b = position(seam.registration.toward);
    const worldPoint = new Vector3(...seam.registration.from)
      .lerp(new Vector3(...seam.registration.toward), fraction);
    const point = worldPoint.project(camera);
    const dx = (b.x - a.x) * box.width;
    const dy = (b.y - a.y) * box.height;
    const length = Math.hypot(dx, dy);
    return {
      x: box.x + box.width * (point.x + 1) / 2 + normalOffset * dy / length,
      y: box.y + box.height * (1 - point.y) / 2 + normalOffset * dx / length
    };
  };
  const click = touch ? (...xy) => page.touchscreen.tap(...xy) : (...xy) => page.mouse.click(...xy);
  const outside = await project(initial, -0.09);
  await click(outside.x, outside.y);
  assert.notEqual(await aperture.getAttribute("data-selected"), "working-seam");
  assert.equal(await at("hit-choices").locator("[data-thing='working-seam']").count(), 0);
  const interior = await project(initial, 0.28);
  assert.equal(await page.evaluate(({x, y}) => document.elementFromPoint(x, y)?.id, interior),
    "at-rest-canvas", `The finite seam must remain pointable at ${width}×${height}`);
  const clip = {x: Math.floor(interior.x)-7, y: Math.floor(interior.y)-7, width: 14, height: 14};
  const beforeLight = await page.screenshot({clip});
  await click(interior.x, interior.y);
  const overlap = await at("hit-choices").isVisible();
  if (overlap) await at("hit-choices").locator("[data-thing='working-seam']").click();
  await page.locator("#at-rest-aperture[data-selected='working-seam']").waitFor();
  await aperture.locator("#at-rest-current[data-source='working-seam']").waitFor();
  const sourceReadback = await at("source").textContent();
  assert.match(sourceReadback, /Computatorium.reference\/0 · seam/);
  assert.ok((await at("registration").textContent()).includes("Extent4"));
  assert.notDeepEqual(await page.screenshot({clip}), beforeLight, "The picked portion must visibly light up");
  const projectedMidpoint = await project(initial, 0.5);
  const label = await at("current").boundingBox();
  assert.ok(label && !(projectedMidpoint.x >= label.x && projectedMidpoint.x <= label.x + label.width &&
    projectedMidpoint.y >= label.y && projectedMidpoint.y <= label.y + label.height));
  for (const [name, fraction] of [["from", 0], ["toward", 1]]) {
    const marker = at("directed-" + name);
    if (!await marker.isVisible()) continue;
    const anchor = await project(initial, fraction);
    const placement = await marker.boundingBox();
    assert.equal(await marker.getAttribute("data-source"), "working-seam");
    assert.ok(Math.abs(placement.x + placement.width / 2 - anchor.x) < 1.5);
    assert.ok(anchor.y > placement.y && anchor.y - placement.y < 30);
  }
  if (captures) await page.screenshot({path: join(captures, `seam-${width}x${height}.png`)});

  let view = await action("toward", initial);
  assert.ok(view.range < initial.range);
  assert.notDeepEqual(view.eye, initial.eye);
  assert.equal(view.zoom, initial.zoom);
  const nearer = view;
  view = await action("magnify", view);
  assert.ok(view.zoom > nearer.zoom);
  assert.deepEqual(view.eye, nearer.eye);
  view = await action("away", view);
  assert.ok(view.range > nearer.range);
  const beforeReduce = view;
  view = await action("reduce", view);
  assert.ok(view.zoom < beforeReduce.zoom);
  assert.deepEqual(view.eye, beforeReduce.eye);
  view = await action("center", view);
  assert.deepEqual(view.center, seam.registration.from.map((n, i) => (n + seam.registration.toward[i]) / 2));
  await at("isolate").click();
  assert.equal(await at("isolate").getAttribute("aria-pressed"), "true");
  view = await action("return", view);
  assert.deepEqual(view, initial);
  assert.equal(await at("isolate").getAttribute("aria-pressed"), "false");
  assert.equal(await aperture.getAttribute("data-selected"), "working-seam");

  await page.evaluate(() => {
    const aperture = document.querySelector("#at-rest-aperture");
    window.pointerFrames = [];
    new MutationObserver(() => window.pointerFrames.push(Number(aperture.dataset.pointerFrameMs)))
      .observe(aperture, {attributes: true, attributeFilter: ["data-pointer-frame-ms"]});
  });
  const drag = touch ? await touchDrag(context, page, bounds) : await mouseDrag(page, bounds);
  await page.waitForFunction(startingYaw =>
    Math.abs(JSON.parse(document.querySelector("#at-rest-aperture").dataset.view).yaw - startingYaw) > 2 * Math.PI,
  initial.yaw);
  view = await read();
  assert.ok(Math.abs(view.yaw - initial.yaw) > 2 * Math.PI);
  assert.deepEqual(view.center, initial.center);
  assert.equal(view.range, initial.range);
  const pointerFrames = await page.evaluate(() => window.pointerFrames);
  assert.ok(pointerFrames.length > 0 && pointerFrames.every(Number.isFinite));
  const yaw = view.yaw;
  await canvas.focus();
  for (let i = 0; i < 14; i++) await canvas.press("ArrowUp");
  await page.waitForFunction(() => JSON.parse(document.querySelector("#at-rest-aperture").dataset.view).elevation > 1.1);
  const above = await read();
  for (let i = 0; i < 34; i++) await canvas.press("ArrowDown");
  await page.waitForFunction(() => JSON.parse(document.querySelector("#at-rest-aperture").dataset.view).elevation < -1.1);
  const below = await read();
  assert.ok(above.eye[1] > initial.center[1]);
  assert.ok(below.eye[1] < initial.center[1]);
  assert.equal(below.yaw, yaw);
  await canvas.press("Shift+ArrowRight");
  await waitView(below);
  view = await read();
  assert.notDeepEqual(view.center, initial.center);
  if (touch) {
    const beforePinch = view;
    await pinch(context, page, bounds);
    await waitView(beforePinch);
    view = await read();
    assert.ok(view.range < beforePinch.range);
    assert.equal(view.zoom, beforePinch.zoom);
    assert.notDeepEqual(view.center, beforePinch.center);
  }

  await page.setViewportSize({width: height, height: width});
  await containedSquare(page, aperture);
  await page.addStyleTag({content: "html { font-size: 125% !important; }"});
  await containedSquare(page, aperture);
  assert.deepEqual(await read(), view);
  assert.equal(await aperture.getAttribute("data-selected"), "working-seam");
  await canvas.press("Home");
  await waitView(view);
  assert.deepEqual(await read(), initial);
  await at("things").locator("summary").click();
  await at("choice-here").press("Enter");
  assert.equal(await aperture.getAttribute("data-selected"), "here");
  const lifecycle = touch ? null : await checkContext(page, at, read, initial);
  assert.equal(await root.getAttribute("data-standing"), standing);
  const heartbeatBytes = serverFrames.slice();
  const reloaded = await page.reload();
  assert.equal(reloaded.status(), 200);
  await page.locator(".phx-connected #at-rest-aperture[data-renderer='three']").waitFor();
  assert.equal(await root.getAttribute("data-standing"), standing);
  assert.equal(await at("scene-source").getAttribute("data-scene"), sceneText);
  const allowedReadback = new Set(["at-rest-context", "at-rest-regard", "at-rest-disclosure"]);
  assert.deepEqual(clientEvents.filter(event => !allowedReadback.has(event.event)), []);
  assert.deepEqual(errors, []);
  return {
    viewport: [width, height], input: touch ? "emulated touch and keyboard" : "pointer and keyboard",
    square: bounds, cob, boot, geometryBytes: Buffer.byteLength(sceneText),
    nativeProducerUs: Number(await root.getAttribute("data-scene-read-us")), sourceReadback,
    seam: seam.registration, yawTravelRadians: Math.abs(yaw - initial.yaw),
    aboveEye: above.eye, belowEye: below.eye, initialCamera: initial, initialSocketFrameBytes: heartbeatBytes,
    readbackEvents: clientEvents.length, clientOperations: 0, lifecycle, drag, pointerFrames, exactReturn: true,
    offFootprint: "refused", overlap, enlargedText: "125% CSS font", rotation: "viewport swap",
    unchangedStanding: JSON.parse(standing)
  };
}

async function checkContext(page, at, read, initial) {
  const aperture = at("aperture");
  await page.locator("#at-rest-current[data-source='here']").waitFor();
  const stableCanvas = await at("canvas").elementHandle();
  const readContext = () => page.evaluate(() => {
    const hook = document.querySelector("#at-rest-hook");
    return window.liveSocket.owner(hook).getHook(hook).appliance.context;
  });
  const stale = await readContext();
  const point = await at("canvas").evaluate(canvas => {
    const {x, y, width, height} = canvas.getBoundingClientRect();
    return {x: x + width * 0.2, y: y + height * 0.78};
  });
  await page.mouse.move(point.x, point.y);
  await page.mouse.down();
  await page.mouse.move(point.x + 28, point.y);
  await page.waitForFunction(view => {
    const actual = document.querySelector("#at-rest-aperture").dataset.view;
    return actual && actual !== JSON.stringify(view);
  }, initial);
  const firstOrbit = await read();

  const patch = async mode => {
    await at("disclosure-" + mode).evaluate(button => button.click());
    await page.locator(`#at-rest[data-disclosure="${mode}"]`).waitFor();
  };
  await patch("off");
  await page.mouse.move(point.x + 51, point.y);
  await page.waitForFunction(view => {
    const actual = document.querySelector("#at-rest-aperture").dataset.view;
    return actual && actual !== JSON.stringify(view);
  }, firstOrbit);
  await patch("hover");
  const beforeChange = await read();

  await page.evaluate(() => {
    const hook = document.querySelector("#at-rest-hook");
    window.liveSocket.owner(hook).getHook(hook).appliance.select("working-seam");
  });
  await page.locator("#at-rest-current[data-source='working-seam']").waitFor();
  const changed = await readContext();
  await page.evaluate(packet => window.dispatchEvent(new CustomEvent("phx:at-rest:context", {detail: packet})), stale);
  await page.mouse.move(point.x + 83, point.y);
  await page.mouse.up();
  assert.deepEqual(await read(), beforeChange);
  assert.equal(await aperture.getAttribute("data-selected"), "working-seam");
  assert.equal((await readContext()).generation, changed.generation);
  assert.ok(await stableCanvas.evaluate(canvas => canvas === document.querySelector("#at-rest-canvas")));

  const refusal = await page.evaluate(() => new Promise(resolve => {
    const hook = document.querySelector("#at-rest-hook");
    window.liveSocket.owner(hook).getHook(hook).pushEvent("at-rest-regard", {address: "unknown"}, resolve);
  }));
  assert.deepEqual(refusal, {refusal: "No registered Thing at this address."});
  assert.equal(await aperture.getAttribute("data-selected"), "working-seam");
  await at("canvas").press("Home");
  await page.waitForFunction(view => document.querySelector("#at-rest-aperture").dataset.view === JSON.stringify(view), initial);
  await page.evaluate(() => window.liveSocket.disconnect());
  await page.waitForFunction(() => !window.liveSocket.isConnected());
  await page.evaluate(() => window.liveSocket.connect());
  await page.waitForFunction(old => {
    const hook = document.querySelector("#at-rest-hook");
    const context = window.liveSocket.owner(hook).getHook(hook).appliance.context;
    return context.scope !== old && context.selected?.id === "working-seam";
  }, changed.scope);
  assert.deepEqual(await read(), initial);
  assert.ok(await stableCanvas.evaluate(canvas => canvas === document.querySelector("#at-rest-canvas")));
  return {unrelatedPatches: 2, retainedCanvas: true, receiverChangeCancelledCapture: true,
    staleGenerationIgnored: true, unknownAddressRefused: true, exactReturn: true,
    reconnectRestoredSource: true, generation: changed.generation};
}

async function containedSquare(page, aperture) {
  const box = await aperture.boundingBox();
  const viewport = page.viewportSize();
  assert.ok(Math.abs(box.width - box.height) < 1, JSON.stringify(box));
  assert.ok(box.width > 100 && box.x >= 0 && box.y >= 0);
  assert.ok(box.x + box.width <= viewport.width + 1 && box.y + box.height <= viewport.height + 1,
    JSON.stringify({box, viewport}));
  const slot = await page.locator(".at-rest-square-space").boundingBox();
  assert.ok(Math.abs(box.width - Math.min(slot.width, slot.height)) < 1, JSON.stringify({box, slot}));
  return box;
}

async function mouseDrag(page, box) {
  const point = (h, v) => [box.x + h * box.width, box.y + v * box.height];
  const row = await uncoveredStartingRow(page);
  const start = performance.now();
  for (let pass = 0; pass < 2; pass++) {
    await page.mouse.move(...point(0.10, row));
    await page.mouse.down();
    await page.mouse.move(...point(0.88, row), {steps: 14});
    await page.mouse.up();
  }
  return {twoDragsMs: Math.round(performance.now() - start)};
}

async function touchDrag(context, page, box) {
  const session = await context.newCDPSession(page);
  const dispatch = (type, touchPoints) => session.send("Input.dispatchTouchEvent", {type, touchPoints});
  const row = await uncoveredStartingRow(page);
  const point = fraction => ({x: box.x + fraction * box.width, y: box.y + box.height * row});
  const start = performance.now();
  for (let pass = 0; pass < 2; pass++) {
    await dispatch("touchStart", [point(0.10)]);
    for (let i = 1; i <= 14; i++) await dispatch("touchMove", [point(0.10 + i * 0.78 / 14)]);
    await dispatch("touchEnd", []);
  }
  await session.detach();
  return {twoDragsMs: Math.round(performance.now() - start)};
}

async function uncoveredStartingRow(page) {
  const row = await page.locator("#at-rest-canvas").evaluate(canvas => {
    const {x, y, width, height} = canvas.getBoundingClientRect();
    return [0.48, 0.32, 0.70, 0.82].find(row =>
      document.elementFromPoint(x + 0.10 * width, y + row * height) === canvas);
  });
  assert.ok(row, "The orbit witness needs a canvas point clear of the contextual controls");
  return row;
}

async function pinch(context, page, box) {
  const session = await context.newCDPSession(page);
  const dispatch = (type, touchPoints) => session.send("Input.dispatchTouchEvent", {type, touchPoints});
  const row = await page.locator("#at-rest-canvas").evaluate(canvas => {
    const {x, y, width, height} = canvas.getBoundingClientRect();
    return [0.5, 0.3, 0.7, 0.82].find(row => [0.42, 0.58].every(column =>
      document.elementFromPoint(x + column * width, y + row * height) === canvas));
  });
  assert.ok(row, "Both touches start on the uncovered canvas");
  const pair = (spread, slide) => [-1, 1].map((sign, index) => ({
    x: box.x + box.width * (0.5 + sign * spread + slide), y: box.y + box.height * row, id: index
  }));
  await dispatch("touchStart", pair(0.08, 0));
  for (let i = 1; i <= 7; i++) await dispatch("touchMove", pair(0.08 + i * 0.013, i * 0.01));
  await dispatch("touchEnd", []);
  await session.detach();
}
