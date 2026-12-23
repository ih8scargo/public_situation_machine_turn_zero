import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const route = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const profiles = JSON.parse(await readFile(process.env.PSM_CR173_RESOUNDING_FIXTURE, "utf8"))
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
assert.match(route, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
try {
  const page = await browser.newPage()
  page.setDefaultTimeout(100000)
  const errors = []
  page.on("pageerror", error => errors.push(error.message))
  const $ = id => page.locator("#at-rest-" + id)
  await page.goto(route)
  await page.locator(".phx-connected #steward-profile > summary").click()
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(profiles.chain)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([page.waitForNavigation({waitUntil:"domcontentloaded"}),
    form.locator('[name="profile[action]"][value="return"]').click()])
  await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"),build)
  const read = () => $("hook").evaluate(el => {
    const {standing,restep} = window.liveSocket.owner(el).getHook(el).appliance.context
    return {turn:standing.turn,sequence:standing.sequence,...restep}
  })
  const file = process.env.PSM_CR173_RESOUNDING_FIXTURE
  const {steps} = JSON.parse(await readFile(file + ".json", "utf8"))
  const expected = steps.filter(s => s.receipt).at(-1)?.receipt
  const rows = []
  for (const reload of [false,true]) {
    if (reload) await page.reload()
    await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
    await page.waitForFunction(() => {
      const el = document.querySelector("#at-rest-hook")
      return window.liveSocket.owner(el)?.getHook(el)?.appliance?.context?.standing
    })
    const {turn,sequence,acquired} = await read()
    assert.equal(turn,expected?.turn ?? 0)
    if (expected) {
      assert.deepEqual(acquired.isolated_extent,expected.isolatedExtent)
      assert.deepEqual(acquired.saved_rooming,expected.savedRooming)
      assert.deepEqual(acquired.plane.corners,expected.faceA)
      assert.deepEqual(acquired.tail,expected.headTail.tail)
      assert.equal(acquired.material,expected.material)
    } else assert.equal(acquired,null)
    rows.push({turn,sequence,receipt:acquired?.isolated_extent ?? null})
  }
  assert.deepEqual(rows[0],rows[1])
  assert.deepEqual(errors,[])
  await writeFile(file + ".browser",JSON.stringify({build,rows}))
} finally {
  await browser.close()
}
