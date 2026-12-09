import assert from "node:assert/strict";
import {spawn} from "node:child_process";
import {mkdtemp, readFile, rm} from "node:fs/promises";
import {tmpdir} from "node:os";
import {join} from "node:path";
import {once} from "node:events";

const declared = "e384826060146fbc6b1d967ba479c1c58e369a52";
const base = "http://127.0.0.1:4350";
const status = await fetch(base + "/machine/status");
assert.equal(await status.text(), "PSM private appliance " + declared);
const temporary = await mkdtemp(join(tmpdir(), "bill14-alignment."));
const browser = spawn(process.env.STEERING_CHROMIUM, [
  "--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader",
  "--remote-debugging-port=0", "--user-data-dir=" + temporary, "about:blank"
], {stdio: "ignore"});
const timeout = AbortSignal.timeout(30_000);
const eventual = async check => {
  while (!timeout.aborted) {
    const result = await check();
    if (result) return result;
    await new Promise(resolve => setTimeout(resolve, 55));
  }
  throw new Error("Did not observe the expected browser state.");
};

let socket;
try {
  const port = await eventual(async () => {
    const file = await readFile(join(temporary, "DevToolsActivePort"), "utf8").catch(() => "");
    return file.split("\n")[0];
  });
  const pages = await (await fetch("http://127.0.0.1:" + port + "/json/list")).json();
  socket = new WebSocket(pages.find(page => page.type === "page").webSocketDebuggerUrl);
  await once(socket, "open");
  let next = 0;
  const pending = new Map();
  socket.addEventListener("message", ({data}) => {
    const reply = JSON.parse(data);
    const callback = pending.get(reply.id);
    if (callback) {
      pending.delete(reply.id);
      callback(reply);
    }
  });
  const call = (method, params = {}) => new Promise((resolve, reject) => {
    const id = ++next;
    pending.set(id, reply => reply.error ? reject(reply.error) : resolve(reply.result));
    socket.send(JSON.stringify({id, method, params}));
  });
  const run = async expression => {
    const result = await call("Runtime.evaluate", {expression, returnByValue: true});
    assert.equal(result.exceptionDetails, undefined, JSON.stringify(result.exceptionDetails));
    return result.result.value;
  };
  const stable = () => run(`(() => {
    const root = document.querySelector(".phx-connected #at-rest");
    const aperture = document.querySelector("#at-rest-aperture");
    if (!root || !aperture?.dataset.view) return null;
    const {x,y,width,height} = aperture.getBoundingClientRect();
    return {build: root.dataset.build, rectangle: {x,y,width,height},
      standing: JSON.parse(root.dataset.standing), view: JSON.parse(aperture.dataset.view),
      picked: aperture.dataset.selected ?? null, canvas: document.querySelectorAll("canvas").length,
      cob: !document.querySelector("#at-rest-cob").hidden, here: !document.querySelector("#at-rest-here").hidden};
  })()`);
  const moveTo = async (width, height) => {
    await call("Emulation.setDeviceMetricsOverride", {width, height, screenWidth: width, screenHeight: height,
      deviceScaleFactor: 1, mobile: false});
    // Wait for the aperture's resize work to paint before using the new size.
    await new Promise(resolve => setTimeout(resolve, 180));
    const view = await eventual(stable);
    const rect = view.rectangle;
    assert.ok(Math.abs(rect.width - rect.height) < 1);
    assert.ok(rect.height + rect.y <= height + 1);
    assert.ok(rect.width + rect.x <= width + 1);
    return view;
  };
  await moveToBeforeNavigation();
  async function moveToBeforeNavigation() {
    await call("Emulation.setDeviceMetricsOverride", {width: 1180, height: 920, deviceScaleFactor: 1, mobile: false});
    await call("Page.navigate", {url: base + "/machine"});
  }
  const original = await eventual(stable);
  assert.equal(original.build, declared);
  assert.equal(original.canvas, 1);
  assert.ok(original.cob && original.here);
  assert.deepEqual(original.standing, {holding: false, material_present: false, revision: 0, sequence: 0, turn: 0});
  const click = id => run(`document.querySelector("#at-rest-" + ${JSON.stringify(id)}).click()`);
  await click("choice-working-seam");
  const selected = await eventual(async () => {
    const sample = await stable();
    return sample?.picked === "working-seam" ? sample : null;
  });
  const source = await run('document.querySelector("#at-rest-source").textContent');
  assert.equal(source, "Computatorium.reference/0 · seam");
  await click("toward");
  const near = await eventual(async () => {
    const sample = await stable();
    return sample?.view.range < selected.view.range ? sample : null;
  });
  assert.equal(near.view.zoom, original.view.zoom);
  await click("magnify");
  const zoom = await eventual(async () => {
    const sample = await stable();
    return sample?.view.zoom > near.view.zoom ? sample : null;
  });
  assert.deepEqual(zoom.view.eye, near.view.eye);
  const sizes = [];
  for (const [width, height] of [[1180,920],[390,844],[844,390]]) {
    const sample = await moveTo(width, height);
    assert.equal(sample.picked, "working-seam");
    assert.deepEqual(sample.view, zoom.view);
    assert.deepEqual(sample.standing, original.standing);
    sizes.push({viewport: [width,height], aperture: sample.rectangle});
  }
  await click("return");
  const returned = await eventual(async () => {
    const sample = await stable();
    return JSON.stringify(sample?.view) === JSON.stringify(original.view) ? sample : null;
  });
  assert.equal(returned.picked, "working-seam");
  const historical = await fetch(base + "/machine/tf");
  assert.equal(historical.status, 404);
  console.log(JSON.stringify({build: declared, sizes, original, source, near: near.view,
    magnified: zoom.view, returned: returned.view, preserved: returned.standing,
    tf_on_experimental_profile: historical.status}, null, 2));
} finally {
  socket?.close();
  browser.kill();
  await once(browser, "exit");
  await rm(temporary, {recursive: true, force: true});
}
