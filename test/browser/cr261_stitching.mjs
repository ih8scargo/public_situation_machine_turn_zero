import assert from "node:assert/strict"
import {readFile, writeFile, access} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const ordinary = process.env.PSM_BROWSER_MACHINE_URL
const fixture = process.env.PSM_CR261_FIXTURE_FILE
const url = ordinary || "http://127.0.0.1:4001/workshop/diorama-at-rest?regard=dimension"
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})

async function verify(page, owner) {
  const root = page.locator(".phx-connected #diorama-dimensional")
  await root.waitFor()
  if (ordinary) assert.equal(await root.getAttribute("data-build"), process.env.THIRTIETH_EXPECT_BUILD)
  const field = name => root.locator(`[data-${name}]`)
  const pixels = () => field("world").evaluate(canvas => canvas.toDataURL())
  const prior = await pixels()
  await field('layer="glass"').click()
  await field("glass-trial").click()
  await field("glass-chart").selectOption("B")
  assert.match(await field("glass-reading").textContent(), /chart B.*separately aimed PRETEND Ray FOR Regarding.*opaque Monitor/i)
  assert.match(await field("glass-panel").textContent(), /Amber · THIS ONE EX-TENTION-ING LINE FOR PROJECTIONING/)
  assert.match(await field("glass-panel").textContent(), /Cyan · THIS ONE EYE BAR FOR REGARDING/)
  assert.match(await field("glass-evidence").textContent(), /mounted Bar held.*finite Glass miss.*native meeting held/)
  assert.equal(await page.evaluate(() => window.glassInscriptions.get("THIS ONE EX-TENTION-ING LINE FOR PROJECTIONING")), "#ffc781")
  assert.equal(await page.evaluate(() => window.glassInscriptions.get("THIS ONE EYE BAR FOR REGARDING")), "#72e5f2")
  await field("glass-reverse").click()
  assert.equal(await field("glass-reverse").getAttribute("aria-pressed"), "true")
  assert.equal(await field("glass-cells").locator("li").count(), 6)
  if (ordinary) {
    await field("furnishing").locator("summary").click()
    await field("furnishing-read").click()
    await field("furnishing-reading").locator("dt").first().waitFor()
    assert.match(await field("furnishing-reading").textContent(), /Own Groundward HERE.*TURN 0.*TWO · WEDGE.*FOUR · COB Placementing/)
  } else {
    assert.equal(await field("furnishing").count(), 0)
  }
  await field("glass-leave").click()
  assert.equal(await pixels(), prior)
  if (!ordinary) return

  await field('layer="cage"').click()
  await root.locator("[data-cage-status][data-result=ok]").waitFor()
  if (owner.face?.startsWith("EIGHT/2/3/3")) {
    await field("cage-reciprocal").click()
    await field("cage-address").locator('option:checked[value="EIGHT/2/3/3"]').waitFor({state: "attached"})
  }

  for (const chart of ["A", "B"]) {
    await field("cage-chart").selectOption(chart)
    await root.locator("[data-cage-status][data-result=ok]").waitFor()
    await field('view="across"').click()
    const selected = await field("cage-seat").textContent()
    const canvas = await pixels()
    await field("cage-groundward").click()
    await field("cage-appointment-preview").click()
    await root.locator(`[data-cage-appointment-status][data-result=${owner.face ? "available" : "unappointed"}]`).waitFor()
    if (owner.face) {
      await field("cage-appointment-open").click()
      await field("cage-appointment-file").waitFor()
      assert.match(await field("cage-appointment-file-read").textContent(), /ROOMING\/01.*issued lineage depth 1.*receipt.*TURN 0/)
      await field("cage-appointment-return").click()
      await root.locator("[data-cage-appointment-status][data-result=available]").waitFor()
      assert.equal(await field("cage-appointment-file").isVisible(), false)
    } else {
      assert.equal(await field("cage-appointment-open").isDisabled(), true)
    }
    await field("cage-appointment-decline").click()
    await field("cage-return").click()
    assert.equal(await field("cage-seat").textContent(), selected)
    assert.equal(await pixels(), canvas)
    assert.equal(await field("cage-groundward").evaluate(el => document.activeElement === el), true)
  }

  if (owner.face) {
    await field("cage-reciprocal").click()
    await root.locator("[data-cage-status][data-result=ok]").waitFor()
    await field("cage-groundward").click()
    await field("cage-appointment-preview").click()
    await root.locator("[data-cage-appointment-status][data-result=unappointed]").waitFor()
    await field("cage-return").click()

    const refused = await root.evaluate(node => {
      const data = JSON.parse(node.dataset.dimensional)
      return new Promise(resolve => window.liveSocket.owner(node).getHook(node).pushEvent(
        "ninth-pivot-reference", {...data.access, action: "cage-appointment", election: "open",
          source: data.access.source + "/foreign", revision: data.digest, census: data.caging.summary.sourceDigest,
          address: "EIGHT/3/3/3", face: "EIGHT/3/3/3/face/X/-1", chart: "A", direction: "selected"}, resolve))
    })
    assert.deepEqual(refused, {cage: {status: "unavailable"}})
  }

  assert.equal(await field("world").count(), 1)
  assert.equal(await page.locator("#dimensional-clothespin").count(), 0)
  await page.locator("#return-ninth-diorama").click()
  await page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
}

try {
  const owners = ordinary ? JSON.parse(await readFile(fixture, "utf8")) : [null]
  for (const owner of owners) {
    const context = await browser.newContext({viewport: {width: 1280, height: 920}})
    const page = await context.newPage()
    await page.addInitScript(() => {
      window.glassInscriptions = new Map()
      const fillText = CanvasRenderingContext2D.prototype.fillText
      CanvasRenderingContext2D.prototype.fillText = function (text, ...args) {
        if (this.canvas.closest("#diorama-dimensional") && text.startsWith("THIS ONE ")) {
          window.glassInscriptions.set(text, this.fillStyle)
        }
        return fillText.call(this, text, ...args)
      }
    })
    page.setDefaultTimeout(90000)
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    await page.routeWebSocket(/\/phoenix\/live_reload\//, socket => socket.close())
    assert.equal((await page.goto(url, {waitUntil: "domcontentloaded", timeout: 90000})).status(), 200)
    if (ordinary) {
      await page.locator(".phx-connected #steward-profile > summary").click()
      const form = page.locator("#steward-credentials")
      await form.locator("#profile_name").fill(owner.name)
      await form.locator("#profile_password").fill("synthetic-private-passphrase")
      await form.locator('[name="profile[action]"][value="return"]').click()
      await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
      const ninth = page.locator("#at-rest-choice-ninth-perch")
      if (!(await ninth.isVisible())) await page.locator("#at-rest-things > summary").click()
      await ninth.click()
      await page.locator("#regard-ninth-diorama").click()
    }
    await verify(page, owner)
    assert.deepEqual(errors, [])
    console.log(ordinary
      ? `NINTH · ${owner.face ?? "unappointed control"} · both charts and exact nested Return passed`
      : "Workshop · EYE BAR and separately aimed Ray, finite Glass, inverse and exact prior canvas passed")
    await context.close()
  }
  if (ordinary) {
    await writeFile(fixture + ".read", "")
    for (let attempt = 0; attempt < 25; attempt++) {
      if (await access(fixture + ".verified").then(() => true, () => false)) break
      await new Promise(resolve => setTimeout(resolve, 500))
    }
    assert.match(await readFile(fixture + ".verified", "utf8"), /snapshots unchanged/)
    console.log("Exact native Standing and CardMotor snapshots unchanged.")
  }
} finally {
  await browser.close()
}
