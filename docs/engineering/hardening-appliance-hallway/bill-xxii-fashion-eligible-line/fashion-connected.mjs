import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const fixture = JSON.parse(await readFile(process.env.PSM_HERE_FIXTURE, "utf8"))
const route = process.env.PSM_BROWSER_MACHINE_URL
assert.match(route, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const close = ([x, y, z], q) => [x, y, z].every((value, i) => Math.abs(value - q[i]) < 1e-9)
const sign = ([x, y, z]) => [x + 3, z + 5.02, 0.4 - y]

try {
  const page = await browser.newPage({viewport: {width: 1280, height: 920}, reducedMotion: "reduce"})
  page.setDefaultTimeout(35000)
  const open = async details => {
    if (await details.getAttribute("open") === null) await details.locator(":scope > summary").click()
  }
  const pane = page.locator("#at-rest-conjoint")
  const hook = page.locator("#at-rest-hook")
  const chooseNinth = async () => {
    await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), process.env.THIRTIETH_EXPECT_BUILD)
    await open(page.locator("#at-rest-things"))
    await page.locator("#at-rest-choice-ninth-perch").click()
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
    await open(pane)
  }
  const read = async chart => {
    await page.waitForFunction(side => {
      const el = document.querySelector("#at-rest-hook")
      const app = window.liveSocket.owner(el).getHook(el).appliance
      return app.conjointRegard.measurement?.local_opening?.chart === side
    }, chart)
    return hook.evaluate(el => window.liveSocket.owner(el).getHook(el).appliance.conjointRegard.measurement.local_opening)
  }
  const regard = pivot => hook.evaluate((el, pivot) => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    return new Promise(resolve => app.sendPreference("at-rest-native-iii", {action:"material-regard", pivot}, reply => {
      if (reply.context) app.acceptReply({context:reply.context})
      resolve(Boolean(reply.refusal))
    }))
  }, pivot)
  const view = () => hook.evaluate(el => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    const {center, yaw, elevation, range, zoom} = app.model.view
    return {camera:[center.toArray(),yaw,elevation,range,zoom], standing:app.context.standing,
      revision:app.context.receiver_revision}
  })

  assert.equal((await page.goto(route)).status(), 200)
  await open(page.locator(".phx-connected #steward-profile"))
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(fixture.second)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([page.waitForNavigation({waitUntil:"domcontentloaded"}),
    form.locator('[name="profile[action]"][value="return"]').click()])
  await chooseNinth()
  const before = await read("A")
  assert.equal(before.turn, 0)
  await pane.locator('[data-conjoint-action="return"]').click()
  assert.equal(await regard(91), true)
  assert.equal(await regard(9), false)
  await page.reload({waitUntil:"domcontentloaded"})
  await chooseNinth()
  const after = await read("A")
  assert.equal(after.turn, 0)
  assert.equal(after.bearing.source, "directed optical election")
  assert.deepEqual(after.frame, before.frame)
  assert.deepEqual(after.file, before.file)
  assert.deepEqual(after.two.address, before.two.address)
  assert.deepEqual(after.road.native, before.road.native)
  assert.equal(after.material_receipt, null)
  assert.equal(after.new_occupancy, 0)
  const saved = await view()
  await pane.locator('[data-conjoint-action="B"]').click()
  const alternate = await read("B")
  assert.ok(alternate.road.signed.every((p, i) => close(p,sign(after.road.native[i]))))
  await pane.locator('[data-conjoint-action="A"]').click()
  assert.deepEqual(await read("A"), after)
  await pane.locator('[data-conjoint-action="return"]').click()
  assert.deepEqual(await view(), saved)
  await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({served:process.env.THIRTIETH_EXPECT_BUILD,
    input:"pointer", authorized_scope:true, issued_optical_election:true, invalid_pivot_refused:true,
    before_bearing:before.bearing, after_bearing:after.bearing, saved_address:after.two.address,
    same_authored_road:true, signed_inverse_exact_return_and_reload:true, receiver_phase:after.seventh.phase,
    turn:after.turn, material_receipt:after.material_receipt, occupancy:after.new_occupancy}, null, 2) + "\n")
} finally {
  await browser.close()
}
