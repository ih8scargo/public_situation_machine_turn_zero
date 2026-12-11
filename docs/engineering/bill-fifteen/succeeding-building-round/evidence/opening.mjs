import assert from "node:assert/strict";

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright");
const build = process.env.THIRTIETH_EXPECT_BUILD || "c5099a8c3d40ff0de10b539af502f2031cfdcf60";
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4351/machine";
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
});
const output = [];

function snapshot() {
  const hook = document.querySelector("#at-rest-hook");
  const app = window.liveSocket.owner(hook).getHook(hook).appliance;
  const panels = Array.from(hook.querySelectorAll(".at-rest-readback[data-source]"));
  return {
    active: app.context.selected?.id ?? null,
    canvas: hook.querySelectorAll("canvas").length,
    labels: hook.querySelectorAll("#at-rest-thing-list button").length,
    rendered: panels.map(panel => ({
      id: panel.dataset.source,
      visible: !panel.hidden && panel.getClientRects().length > 0,
      color: getComputedStyle(panel).backgroundColor,
      group: panel.id === "at-rest-current" ? "active" : "retained",
      selectedMarker: panel.getAttribute("aria-current") || panel.dataset.active || null,
      expanded: panel.querySelector("details").open,
      cue: panel.querySelector('[data-field="connection"]').hidden ? 0 :
        Math.round(panel.querySelector('[data-field="connection"]').getBoundingClientRect().width)
    }))
  };
}

try {
  for (const [width, height, touch] of [[1180, 920, false], [390, 844, true]]) {
    const context = await browser.newContext({viewport: {width, height}, hasTouch: touch});
    const page = await context.newPage();
    page.setDefaultTimeout(8000);
    const transport = {sent: [], received: []};
    page.on("websocket", socket => {
      for (const [event, direction] of [["framesent", "sent"], ["framereceived", "received"]]) {
        socket.on(event, ({payload}) => {
          const data = payload.toString();
          try {
            const frame = JSON.parse(data);
            transport[direction].push({type: frame[3], event: frame[4]?.event, bytes: Buffer.byteLength(data)});
          } catch {
            transport[direction].push({type: "other", bytes: Buffer.byteLength(data)});
          }
        });
      }
    });
    await page.goto(entrance);
    const aperture = page.locator("#at-rest-aperture");
    const canvas = page.locator("#at-rest-canvas");
    await page.locator(".phx-connected #at-rest-aperture[data-renderer=three][data-context-generation]").waitFor();
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build);
    const standing = await page.locator("#at-rest").getAttribute("data-standing");
    const initial = await page.evaluate(snapshot);
    const assetTransfer = await page.evaluate(() => {
      const sizes = Object.fromEntries(performance.getEntriesByType("resource")
        .filter(entry => /\/assets\/.*\.(js|css|wasm)(\?|$)/.test(entry.name))
        .map(entry => [new URL(entry.name).pathname, {
          transferred: entry.transferSize, encoded: entry.encodedBodySize,
          elapsedMs: Math.round(entry.duration * 10) / 10
        }]));
      const geometry = document.querySelector("#at-rest-scene-source").getAttribute("data-scene");
      return {geometryBytes: new TextEncoder().encode(geometry).length, assets: sizes};
    });

    const sentStart = transport.sent.length;
    const receivedStart = transport.received.length;
    const before = await aperture.getAttribute("data-view");
    for (const key of ["ArrowLeft", "ArrowUp", "Shift+ArrowRight", "PageUp", "+", "PageDown", "Home"]) await canvas.press(key);
    const after = await aperture.getAttribute("data-view");
    const motionWire = {sent: transport.sent.slice(sentStart), received: transport.received.slice(receivedStart), exactReturn: before === after};

    const target = await page.evaluate(function () {
      const hook = document.querySelector("#at-rest-hook");
      const app = window.liveSocket.owner(hook).getHook(hook).appliance;
      const box = app.canvas.getBoundingClientRect();
      for (let y = Math.floor(box.height * 0.1); y < box.height * 0.9; y += 3) {
        for (let x = Math.floor(box.width * 0.1); x < box.width * 0.9; x += 3) {
          const clientX = box.left + x, clientY = box.top + y;
          if (document.elementFromPoint(clientX, clientY) === app.canvas &&
              app.hitIds({clientX, clientY})[0] === "working-seam") return {x: clientX, y: clientY};
        }
      }
      return null;
    });
    if (target) {
      if (touch) await page.touchscreen.tap(target.x, target.y);
      else await page.mouse.click(target.x, target.y);
      const choice = page.locator("#at-rest-hit-choices button[data-thing='working-seam']");
      if (await choice.isVisible()) {
        if (touch) await choice.tap(); else await choice.click();
      }
    }
    async function choose(id) {
      const summary = page.locator("#at-rest-things summary");
      if (touch) await summary.tap(); else await summary.click();
      const button = page.locator(`#at-rest-thing-list button[data-thing="${id}"]`);
      if (touch) await button.tap(); else await button.click();
      await page.waitForFunction(id => document.querySelector("#at-rest-current")?.dataset.source === id, id);
    }
    let geometryClick = false;
    if (target) {
      try {
        await page.waitForFunction(() => document.querySelector("#at-rest-current")?.dataset.source === "working-seam", null, {timeout: 1500});
        geometryClick = true;
      } catch {}
    }
    if (!geometryClick) await choose("working-seam");
    const afterThing = await page.evaluate(snapshot);
    await choose("transverse-bar");
    const retained = page.locator("#at-rest-retained [data-source='working-seam'] [data-field=thing]");
    let signClick = null;
    if (await retained.isVisible()) {
      const details = page.locator("#at-rest-retained [data-source='working-seam'] details").first();
      const wasExpanded = await details.getAttribute("open") !== null;
      if (touch) await retained.tap(); else await retained.click();
      await page.waitForFunction(x => document.querySelector("#at-rest-retained [data-source='working-seam'] details")?.open !== x, wasExpanded);
      signClick = {before: "transverse-bar", after: (await page.evaluate(snapshot)).active,
        expansionChanged: true, retainsConnectionReadback: (await page.evaluate(snapshot)).rendered};
    }
    for (const id of ["cob", "here", "table", "ROOMING/01", "ROOMING/02", "ROOMING/03"]) await choose(id);
    const afterElections = await page.evaluate(snapshot);
    await page.reload();
    await page.locator(".phx-connected #at-rest-aperture[data-renderer=three][data-context-generation]").waitFor();
    await page.waitForFunction(() => {
      const hook = document.querySelector("#at-rest-hook");
      return window.liveSocket.owner(hook).getHook(hook).appliance.context.selected?.id === "ROOMING/03";
    });
    const reopened = await page.evaluate(snapshot);
    assert.equal(await page.locator("#at-rest").getAttribute("data-standing"), standing);
    output.push({viewport: [width, height], touch, initial, assetTransfer, motionWire, geometryClick, afterThing,
      signClick, afterElections, reopened, standing: JSON.parse(standing)});
    await context.close();
  }
} finally {
  await browser.close();
}
console.log(JSON.stringify({build, results: output}, null, 2));
