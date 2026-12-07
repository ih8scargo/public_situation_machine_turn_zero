// Run from the pinned checkout against the disposable loopback preview.
import assert from "node:assert/strict";
import { createHash } from "node:crypto";
import { readFile } from "node:fs/promises";

const entrance = "http://127.0.0.1:45440/machine";
const build = "93dc8d7b0835844d3c61d29c2f04312f4631beb4";
const { chart } = JSON.parse(await readFile("priv/grounding/twentieth/lawful-relationings.json"));
const { chromium } = await import(process.env.STEERING_PLAYWRIGHT || "playwright");

const pointB = (point) => chart.table.map((origin, target) => origin +
  chart.basis.reduce((sum, axis, i) => sum + axis[target] * (point[i] - chart.native[i]), 0));
const id = (page, name) => page.locator("#" + name);
const reading = async (page) => JSON.parse(await id(page, "ordinary-reciprocal").getAttribute("data-reading"));
const ready = (page) => page.locator(`.phx-connected #civic-instrument[data-build="${build}"]`).waitFor();
const draft = async (page, text) => {
  await id(page, "ordinary-string").fill(text);
  const digest = createHash("sha256").update(text).digest("hex");
  await page.locator(`#ordinary-waist-reading[data-draft-digest="${digest}"]`).waitFor();
  return digest;
};

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox"],
});
try {
  const context = await browser.newContext({ viewport: { width: 1180, height: 920 } });
  const a = await context.newPage();
  await a.goto(entrance);
  await ready(a);
  await id(a, "computatorium-aboard").click();
  await draft(a, "Bill Thirteen synthetic retained material");
  await id(a, "ordinary-address-cross").click();
  await id(a, "ordinary-light-ray").waitFor();
  await id(a, "constitutional-cross").locator("circle").click();
  await id(a, "ordinary-re-step").click();
  await a.locator('#constitutional-middle[data-turn="1"]').waitFor();
  const prior = (await reading(a)).acquired;
  assert.ok(prior.reciprocalSuccession.road.registration);

  const text = "Bill Thirteen synthetic prospective LOCK";
  const digest = await draft(a, text);
  await id(a, "ordinary-address-cross").click();
  await id(a, "ordinary-light-ray").waitFor();
  await id(a, "prospective-cross-grip").press("ArrowRight");
  await a.locator('#constitutional-flat[data-pocket$="/02"]').waitFor();
  await id(a, "constitutional-cross").locator("circle").click();
  await id(a, "ordinary-re-step").waitFor();

  const b = await context.newPage();
  await b.goto(entrance + "/tf");
  await ready(b);
  await b.locator('#constitutional-middle[data-turn="1"]').waitFor();
  const [heldA, heldB] = await Promise.all([reading(a), reading(b)]);
  assert.equal(heldA.face, "A");
  assert.equal(heldB.face, "B");
  assert.equal(heldA.revision, digest);
  assert.equal(heldB.revision, digest);
  assert.equal(heldA.pocket, heldB.pocket);
  assert.equal(heldA.turn, 1);
  assert.equal(heldB.turn, 1);
  const residual = Math.max(...heldA.prospect.flatMap((point, i) =>
    pointB(point).map((v, j) => Math.abs(v - heldB.prospect[i][j]))));
  assert.ok(residual < 1e-9);
  assert.deepEqual(heldA.acquired, prior);
  assert.deepEqual(heldB.acquired, prior);

  await id(a, "ordinary-staging-regardings").locator("summary").click();
  await id(a, "ordinary-return-regarding").click();
  await id(a, "ordinary-light-ray").waitFor({ state: "detached" });
  await b.reload();
  await ready(b);
  const [returnedA, returnedB] = await Promise.all([reading(a), reading(b)]);
  for (const returned of [returnedA, returnedB]) {
    assert.equal(returned.turn, 1);
    assert.equal(returned.revision, digest);
    assert.deepEqual(returned.acquired, prior);
  }
  assert.equal(await id(a, "ordinary-string").inputValue(), text);
  console.log(JSON.stringify({
    build,
    lockedPocket: heldA.pocket,
    startingTurn: 1,
    returnedTurn: returnedA.turn,
    reciprocalChartResidual: residual,
    sameDraftDigest: true,
    exactAcquiredRecord: true,
  }, null, 2));
} finally {
  await browser.close();
}
