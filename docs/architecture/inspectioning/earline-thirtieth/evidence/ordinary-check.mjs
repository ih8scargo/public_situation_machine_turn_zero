import assert from "node:assert/strict";
import { createHash } from "node:crypto";

const { chromium } = await import(process.env.EARLINE_PLAYWRIGHT ?? "playwright-core");
const browser = await chromium.launch({
  executablePath: process.env.EARLINE_CHROMIUM,
});
const route = process.env.EARLINE_ROUTE ?? "http://127.0.0.1:4350/machine";
const build = "e384826060146fbc6b1d967ba479c1c58e369a52";
const cases = [];

try {
  for (const [width, height, touch] of [[1180, 920, false], [390, 844, true], [844, 390, true]]) {
    const context = await browser.newContext({ viewport: { width, height }, hasTouch: touch });
    try {
      const page = await context.newPage();
      const messages = {};
      const errors = [];
      page.on("pageerror", error => errors.push(error.message));
      page.on("websocket", socket => {
        socket.on("framesent", frame => {
          try {
            const [, , , event] = JSON.parse(frame.payload);
            messages[event] = (messages[event] ?? 0) + 1;
          } catch {
            messages.unparsed = (messages.unparsed ?? 0) + 1;
          }
        });
      });
      await page.goto(route);
      const root = page.locator("#at-rest");
      const aperture = page.locator("#at-rest-aperture");
      await page.locator(".phx-connected #at-rest-aperture[data-renderer=three]").waitFor();
      assert.equal(await root.getAttribute("data-build"), build);
      assert.equal(await root.getAttribute("data-profile"), "thirtieth-at-rest");
      const view = () => aperture.getAttribute("data-view").then(JSON.parse);
      const hash = async () => createHash("sha256")
        .update(await page.locator("#at-rest-scene-source").getAttribute("data-scene")).digest("hex");
      const geometry = await hash();
      const standing = await root.getAttribute("data-standing");
      assert.deepEqual(JSON.parse(standing), {
        revision: 0, holding: false, material_present: false, sequence: 0, turn: 0,
      });
      const initial = await view();
      const press = async selector => {
        const draw = Number(await aperture.getAttribute("data-draws"));
        if (touch) await page.locator(selector).tap();
        else await page.locator(selector).click();
        await page.waitForFunction(n => Number(document.querySelector("#at-rest-aperture").dataset.draws) > n, draw);
      };
      await press("#at-rest-cob");
      assert.equal(await aperture.getAttribute("data-selected"), "cob");
      await press("#at-rest-toward");
      const near = await view();
      assert.notDeepEqual(near.eye, initial.eye);
      assert.equal(near.zoom, initial.zoom);
      await press("#at-rest-magnify");
      const magnified = await view();
      assert.deepEqual(magnified.eye, near.eye);
      assert.notEqual(magnified.zoom, near.zoom);
      await press("#at-rest-return");
      assert.deepEqual(await view(), initial);
      assert.equal(await aperture.getAttribute("data-selected"), "cob");

      const box = await aperture.boundingBox();
      assert.ok(Math.abs(box.width - box.height) < 1);
      const labels = await page.evaluate(() => {
        const size = document.querySelector("#at-rest").getBoundingClientRect();
        return { shell: [size.width, size.height], viewport: [innerWidth, innerHeight] };
      });
      assert.equal(await hash(), geometry);
      assert.equal(await root.getAttribute("data-standing"), standing);
      assert.deepEqual(errors, []);
      assert.ok(Object.keys(messages).every(event => ["phx_join", "heartbeat"].includes(event)));
      cases.push({
        viewport: [width, height], touchEmulated: touch, aperture: [box.width, box.height],
        geometryDigest: geometry, renderer: "three", profile: "thirtieth-at-rest", labels,
        approachChangedEye: true, magnificationHeldEye: true, exactViewReturn: true,
        retainedSelection: "cob", standing: JSON.parse(standing), channelMessages: messages,
      });
    } finally {
      await context.close();
    }
  }
  console.log(JSON.stringify({build, checks: cases}, null, 2));
} finally {
  await browser.close();
}
