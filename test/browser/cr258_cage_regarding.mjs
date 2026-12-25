import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const publicUrl = process.env.PSM_CAGE_WORKSHOP_URL ||
  "http://127.0.0.1:4001/workshop/diorama-at-rest?regard=dimension"
const ordinaryUrl = process.env.PSM_BROWSER_MACHINE_URL
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})

async function openPage() {
  const context = await browser.newContext({viewport: {width: 1280, height: 920}})
  const page = await context.newPage()
  await page.routeWebSocket(/\/phoenix\/live_reload\//, socket => socket.close())
  page.setDefaultTimeout(60000)
  const errors = []
  page.on("pageerror", error => errors.push(error.message))
  return {context, page, errors}
}

async function verify(page, firstChart) {
  const root = page.locator("#diorama-dimensional")
  await root.waitFor()
  if (process.env.THIRTIETH_EXPECT_BUILD) {
    assert.equal(await root.getAttribute("data-build"), process.env.THIRTIETH_EXPECT_BUILD)
  }
  const field = name => root.locator(`[data-cage-${name}]`)
  const layer = name => root.locator(`[data-layer="${name}"]`)
  const view = name => root.locator(`[data-view="${name}"]`)
  const canvas = root.locator("[data-world]")
  const waitForText = (field, expected) => page.waitForFunction(
    ([name, text]) => document.querySelector(`[data-cage-${name}]`)?.textContent.includes(text),
    [field, expected]
  )
  const waitForFace = id => waitForText("seat", id)
  await page.locator("#diorama-dimensional.phx-connected, .phx-connected #diorama-dimensional").waitFor({state: "attached"})
  const expected = "EIGHT/3/3/3/face/X/-1"
  await view("above").click()
  await layer("cage").click()
  await waitForFace(expected)
  assert.equal(await field("address").locator("option").count(), 512)
  assert.match(await field("census").textContent(), /512.*3072.*1344.*384/)
  await field("chart").selectOption(firstChart)
  await waitForText("seat", `chart ${firstChart}`)
  await view("across").click()
  const original = await field("seat").textContent()
  const priorCanvas = await canvas.evaluate(node => node.toDataURL())
  await field("groundward").click()
  await field("detail").waitFor()
  assert.match(await field("source").textContent(), /EIGHT\/3\/3\/3\/face\/X\/-1/)
  assert.match(await field("signed").textContent(), /ordered corners.*inverse native corners/)
  assert.match(await field("post").textContent(), /fixed\/post/)
  assert.match(await field("held").textContent(), /Folder File.*zero acquired TURN/)
  assert.equal(await field("detail").locator("li").count(), 6)
  assert.equal(await field("seat").textContent(), original)
  assert.equal(await view("under").getAttribute("aria-pressed"), "true")
  await field("return").click()
  assert.equal(await field("detail").isVisible(), false)
  assert.equal(await view("across").getAttribute("aria-pressed"), "true")
  assert.equal(await field("seat").textContent(), original)
  assert.equal(await canvas.evaluate(node => node.toDataURL()), priorCanvas)
  await field("reciprocal").click()
  await field("address").locator('option:checked[value="EIGHT/2/3/3"]').waitFor({state: "attached"})
  assert.equal(await field("face").inputValue(), "X/1")
  await field("reciprocal").click()
  await field("address").locator('option:checked[value="EIGHT/3/3/3"]').waitFor({state: "attached"})
  assert.equal(await field("face").inputValue(), "X/-1")
  assert.equal(await field("seat").textContent(), original)
  await field("chart").selectOption(firstChart === "A" ? "B" : "A")
  await waitForText("seat", firstChart === "A" ? "chart B" : "chart A")
  await field("address").selectOption("EIGHT/0/0/0")
  await waitForFace("EIGHT/0/0/0/face/X/-1")
  await field("reciprocal").click()
  await waitForText("status", "The selected face is retained.")
  assert.equal(await field("face").inputValue(), "X/-1")
  assert.equal(await field("address").inputValue(), "EIGHT/0/0/0")
  await field("leave").click()
  assert.equal(await field("panel").isVisible(), false)
  assert.equal(await layer("table").getAttribute("aria-pressed"), "true")
  assert.equal(await view("above").getAttribute("aria-pressed"), "true")
}

try {
  if (!process.env.PSM_CAGE_ORDINARY_ONLY) {
    const {context, page, errors} = await openPage()
    assert.equal((await page.goto(publicUrl, {waitUntil: "domcontentloaded", timeout: 45000})).status(), 200)
    await verify(page, "B").catch(async error => {
      console.error(await page.locator("[data-cage-status]").textContent(), errors)
      throw error
    })
    assert.equal(await page.locator("#dimensional-clothespin").count(), 1)
    assert.deepEqual(errors, [])
    await context.close()
    console.log("Public Workshop · B-first then A · reciprocal, boundary and exact camera Return passed")
  }

  if (ordinaryUrl) {
    const fixture = JSON.parse(await readFile(process.env.PSM_CR222_FIXTURE_FILE, "utf8"))
    for (const chart of ["A", "B"]) {
      const {context, page, errors} = await openPage()
      assert.equal((await page.goto(ordinaryUrl, {waitUntil: "domcontentloaded", timeout: 45000})).status(), 200)
      await page.locator(".phx-connected #steward-profile > summary").click()
      const form = page.locator("#steward-credentials")
      await form.locator("#profile_name").fill(fixture.find(row => row.chart === chart).pupil)
      await form.locator("#profile_password").fill("synthetic-private-passphrase")
      await form.locator('[name="profile[action]"][value="return"]').click()
      await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
      const ninth = page.locator("#at-rest-choice-ninth-perch")
      if (!(await ninth.isVisible())) await page.locator("#at-rest-things > summary").click()
      await ninth.click()
      await page.locator("#regard-ninth-diorama").click()
      await verify(page, chart)
      const refused = await page.locator("#diorama-dimensional").evaluate(node => {
        const {access, digest, caging} = JSON.parse(node.dataset.dimensional)
        return new Promise(resolve => window.liveSocket.owner(node).getHook(node).pushEvent(
          "ninth-pivot-reference", {...access, source: access.source + "/foreign", revision: digest,
            census: caging.summary.sourceDigest, action: "cage-regard", chart: "A",
            address: "EIGHT/3/3/3", face: "EIGHT/3/3/3/face/X/-1", direction: "selected"}, resolve))
      })
      assert.deepEqual(refused, {cage: {status: "unavailable"}})
      assert.equal(await page.locator("#dimensional-clothespin").count(), 0)
      await page.locator("#return-ninth-diorama").click()
      await page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
      assert.deepEqual(errors, [])
      await context.close()
      console.log(`Authenticated NINTH · synthetic Holding ${chart} · both charts and exact Return passed`)
    }
  }
} finally {
  await browser.close()
}
