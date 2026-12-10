import assert from "node:assert/strict"
import {join} from "node:path"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const build = process.env.THIRTIETH_EXPECT_BUILD
const entrance = process.env.PSM_BROWSER_MACHINE_URL
assert.match(build, /^[0-9a-f]{40}$/)
assert.ok(entrance)
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const results = []
try {
  for (const [width, height] of [[1180, 920], [390, 844], [844, 390]]) {
    const page = await browser.newPage({viewport: {width, height}, hasTouch: width < 1000})
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    const aperture = page.locator("#at-rest-aperture")
    const panel = page.locator("#at-rest-architecture")
    const root = page.locator("#at-rest")
    const read = () => aperture.getAttribute("data-architecture-reading").then(JSON.parse)
    const button = (action, value) => panel.locator(`[data-architecture="${action}"]` +
      (value === undefined ? "" : `[data-value="${value}"]`))
    const press = (action, value) => button(action, value).press("Enter")
    const frame = () => aperture.evaluate(() => new Promise(resolve =>
      requestAnimationFrame(() => requestAnimationFrame(resolve))))
    const view = () => aperture.getAttribute("data-view")
    const standing = () => root.getAttribute("data-standing")

    assert.equal((await page.goto(entrance)).status(), 200)
    await page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
    assert.equal(await root.getAttribute("data-build"), build)
    const priorStanding = await standing()
    const priorView = await view()
    const refused = await page.locator("#at-rest-hook").evaluate(el => {
      const hook = window.liveSocket.owner(el).getHook(el)
      return new Promise(resolve => hook.pushEvent("at-rest-architecture", {view: "glass", scope: "stale"}, resolve))
    })
    assert.match(refused.refusal, /current signed source/)
    await panel.locator("summary").press("Enter")
    await press("open", "glass")
    await aperture.and(page.locator("[data-architecture-reading]")).waitFor()
    const center = await read()
    assert.equal(center.gap, 0)
    assert.deepEqual(center.head, [3, 2.4, -1.025])
    assert.equal(Math.abs(center.post[1][1] - center.post[0][1] - 1) < 1e-12, true)
    assert.equal(center.cage.letter, "T")
    assert.deepEqual(center.cage.allocation, [[-.5,.5],[-.5,.5],[-.5,.5]])
    assert.deepEqual(center.cage.toes[0], center.head)
    assert.equal(center.thickness, null)
    assert.equal(center.computational, true)
    assert.equal(center.physical, false)
    assert.ok(center.stock_hit && center.eye.monitor.parameter > center.eye.one.parameter)
    assert.equal(center.eye.direct_two.inside, false)
    assert.equal(center.light.receiving.inside, true)
    await press("address", "1")
    assert.equal((await read()).computational, true)
    await press("address", "2")
    const receiver = await read()
    assert.equal(receiver.computational, false)
    assert.deepEqual([receiver.one, receiver.two, receiver.receiver.inside], [true,true,false])
    await press("address", "3")
    const xt = await read()
    assert.equal(xt.one, false)
    assert.equal(xt.two, true)
    assert.ok(Math.abs(xt.xt - Math.SQRT2) < 1e-9)
    assert.deepEqual(xt.address, [-1,-1])
    await press("side")
    assert.equal((await read()).side, "B")
    assert.ok((await read()).reciprocal_error < 1e-12)
    await press("address", "0")
    const reciprocal = await read()
    assert.equal(reciprocal.computational, true)
    assert.deepEqual(reciprocal.inverse, [0,0,0])
    await press("profile")
    assert.equal((await read()).profile, true)
    assert.match(await page.locator("#at-rest-architecture-status").textContent(), /-0.059012/)
    await frame()
    if (process.env.WITNESS_SCREENSHOTS)
      await aperture.screenshot({path: join(process.env.WITNESS_SCREENSHOTS, `glass-${width}.png`)})
    await press("return")
    await page.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view === prior, priorView)
    assert.equal(await aperture.getAttribute("data-architecture-reading"), null)
    assert.equal(await standing(), priorStanding)
    assert.equal(await root.locator("canvas").count(), 1)
    assert.deepEqual(errors, [])
    results.push({viewport: [width,height], glass: {head: center.head, post: center.post, gap: center.gap,
      receiver: center.receiver, reciprocal: reciprocal.receiver, lowerLeft: xt.address, xtExtent: xt.xt,
      receiverRefusal: receiver.receiver, opticalStop: center.eye.monitor, stockHit: center.stock_hit},
      exactReturn: true, standing: JSON.parse(priorStanding)})
    await page.close()
  }
} finally {
  await browser.close()
}
console.log(JSON.stringify({build, results}, null, 2))
