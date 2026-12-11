import assert from "node:assert/strict";
import {createHash} from "node:crypto";

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const shell = process.env.CLOSURE_SHELL_URL || "http://127.0.0.1:4390/machine/at-rest";
const ordinary = process.env.CLOSURE_ORDINARY_URL || "http://127.0.0.1:4351/machine/at-rest";
const expected = "98d4c1040a9bc1f0f9d188003b0faec6ee75e169";
const predecessor = "310f4240c4fb4b4e8b41c22e0843ba175f4aeb08";
const hash = text => createHash("sha256").update(text).digest("hex");
const status = async url => (await (await fetch(new URL("/machine/status", url))).text()).trim();
assert.equal(await status(shell), `PSM private appliance ${expected}`);
assert.equal(await status(ordinary), `PSM private appliance ${predecessor}`);
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]});
const result = {shell: expected, ordinary: predecessor, ordinaryReadScope: "status only", viewports: []};
try {
  for (const [width, height] of [[1280, 900], [390, 844]]) {
    const touch = width < 500;
    const page = await browser.newPage({viewport: {width, height}, hasTouch: touch});
    const writes = [], operations = [], errors = [];
    page.on("request", request => { if (!["GET", "HEAD", "OPTIONS"].includes(request.method())) writes.push(request.method()); });
    page.on("websocket", socket => socket.on("framesent", ({payload}) => {
      if (typeof payload === "string" && JSON.parse(payload)[3] === "event") operations.push("event");
    }));
    page.on("pageerror", error => errors.push(error.message));
    const aperture = page.locator("#shell-aperture");
    const canvas = page.locator("#shell-theatre");
    const root = page.locator("#appliance-shell");
    const cob = page.locator("#shell-cob");
    const note = page.locator("#shell-ninth");
    const down = page.locator("#shell-wedge-down");
    const read = () => aperture.getAttribute("data-witness").then(JSON.parse);
    const pixel = () => canvas.evaluate(el => el.toDataURL()).then(hash);
    const tap = locator => touch ? locator.tap() : locator.click();
    const response = await page.goto(shell);
    assert.equal(response.status(), 200);
    await page.locator("#shell-aperture[data-witness]").waitFor();
    assert.equal(await root.getAttribute("data-build"), expected);
    assert.equal(await root.locator("canvas").count(), 1);
    assert.equal(await root.locator("#shell-cob").count(), 1);
    const source = await aperture.getAttribute("data-source");
    const packet = JSON.parse(source);
    const standing = hash(await root.getAttribute("data-standing"));
    assert.equal(await note.isVisible(), false);
    const initial = await read(), initialPixels = await pixel();
    await tap(cob);
    const top = await read();
    assert.ok(top.purchase, "Take up COB enters the finite Rail.");
    await canvas.press("i");
    assert.equal(await note.isVisible(), true);
    const prior = await read(), priorPixels = await pixel();
    const beforeBox = await note.boundingBox();
    assert.match(await down.getAttribute("aria-label"), /back along the rail/i);
    const occluder = await down.evaluate(element => {
      const rect = element.getBoundingClientRect();
      const hit = document.elementFromPoint(rect.x + rect.width / 2, rect.y + rect.height / 2);
      return element.contains(hit) ? null : hit?.closest("[id]")?.id || "unidentified";
    });
    if (occluder) {
      assert.equal(occluder, "shell-ninth");
      await down.press("Enter");
    } else await tap(down);
    const moved = await read();
    const ordinal = ({segment, fraction}) => segment + fraction;
    assert.equal(ordinal(moved.purchase), ordinal(prior.purchase) - 1);
    assert.notDeepEqual(moved.view.center, prior.view.center);
    assert.deepEqual(moved.view.center, moved.purchase.point);
    const movedBox = await note.boundingBox();
    const tether = await page.locator("#shell-wedge-line").evaluate(el => ({shown: !el.hidden, length: parseFloat(el.style.width) || 0}));
    await canvas.press("Escape");
    assert.deepEqual(await read(), prior);
    assert.equal(await pixel(), priorPixels);
    const fold = note.locator("[data-fold]");
    const signControls = await note.getByRole("button").allTextContents();
    await tap(fold);
    assert.equal(await note.isVisible(), false);
    assert.deepEqual((await read()).purchase, top.purchase);
    assert.deepEqual((await read()).view, top.view);
    let foldedTouchBack = null;
    if (touch) {
      await tap(down);
      foldedTouchBack = (await read()).purchase;
      assert.deepEqual(foldedTouchBack, moved.purchase);
      await canvas.press("Escape");
      assert.deepEqual(await read(), top);
    }
    await canvas.press("Escape");
    await canvas.press("Escape");
    assert.deepEqual(await read(), initial);
    assert.equal(await pixel(), initialPixels);
    assert.equal(hash(await root.getAttribute("data-standing")), standing);
    assert.equal(await aperture.getAttribute("data-source"), source);
    assert.deepEqual([writes, operations, errors], [[], [], []]);
    const things = Object.fromEntries(Object.entries(packet.things).map(([id, thing]) => [id, {source: thing.source, origin: thing.origin}]));
    result.things ??= things;
    assert.deepEqual(result.things, things);
    result.viewports.push({width,height,touch, controls:signControls.map(label=>label.trim()).filter(Boolean),
      downLabel: await down.getAttribute("aria-label"), heldBefore: prior.purchase, heldAfter: moved.purchase,
      noteOffsetBefore: [beforeBox.x,beforeBox.y], noteOffsetAfter: [movedBox.x,movedBox.y],
      occluder, foldedTouchBack, tether, exactReturn: true, foldPreservesHold: true, writes, operations, errors});
    await page.close();
  }
} finally { await browser.close(); }
console.log(JSON.stringify(result, null, 2));
