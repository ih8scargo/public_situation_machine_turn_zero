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

async function verify(page, chart, index) {
  const root = page.locator(".phx-connected #diorama-dimensional")
  await root.waitFor()
  if (ordinary) assert.equal(await root.getAttribute("data-build"), process.env.THIRTIETH_EXPECT_BUILD)
  const field = key => root.locator(`[data-${key}]`)
  const gallery = key => field("gallery-" + key)
  const pixels = () => field("world").evaluate(canvas => canvas.toDataURL())
  const before = await pixels()
  await field('layer="gallery"').click()
  await gallery("chart").selectOption(chart)
  await gallery("room").selectOption("1")
  await gallery("inward").click()
  assert.match(await gallery("reading").textContent(), /flooring:0.*ROOMING\/02.*station 1/)
  await gallery("up").click()
  assert.match(await gallery("reading").textContent(), /flooring:1.*ROOMING\/02.*station 9/)
  await gallery("up").click()
  assert.match(await gallery("reading").textContent(), /flooring:2.*ROOMING\/02.*unopened/)
  assert.ok(await gallery("inward").isDisabled())
  await gallery("down").click()
  await gallery("down").click()
  assert.match(await gallery("reading").textContent(), /flooring:0.*ROOMING\/02.*station 1/)
  await gallery("panel").getByText("Signed Gallery, survey Door and Flooring source", {exact: true}).click()
  assert.match(await gallery("source").textContent(), /fixed Seat.*ROOMING|fixed Seat.*doors/)

  if (ordinary) {
    await gallery("room").selectOption("0")
    await gallery("inward").click()
    await gallery("inward").click()
    await gallery("authorize").click()
    await gallery("quill").waitFor()
    assert.match(await gallery("authority").textContent(), /TURN 0.*Filed survey Door jamb.*Quiet/)
    const note = `Independent synthetic placement ${index + 1}`
    assert.equal(await gallery("placement").textContent(), "")
    await gallery("text").fill("declined draft")
    await gallery("decline").click()
    assert.equal(await gallery("text").inputValue(), "")
    await gallery("text").fill(note)
    await gallery("place").click()
    await gallery("placement").filter({hasText: note}).waitFor()
    await gallery("inquire").click()
    await gallery("question").filter({hasText: /What relation shall we inspect/}).waitFor()
    await gallery("chart").selectOption(chart === "A" ? "B" : "A")
    await gallery("authorize").click()
    await gallery("placement").filter({hasText: note}).waitFor()

    const refused = await root.evaluate(node => {
      const data = JSON.parse(node.dataset.dimensional)
      const hook = window.liveSocket.owner(node).getHook(node)
      const request = fields => new Promise(resolve => hook.pushEvent("ninth-pivot-reference", {
        ...data.access, action: "gallery-flooring", election: "read", revision: data.digest,
        level: 0, chart: "A", room: "ROOMING/01", kind: "door", visibility: "own", ...fields
      }, resolve))
      return Promise.all([
        request({visibility: "public"}), request({source: "foreign"}),
        request({revision: "stale"}), request({room: "ROOMING/02"})
      ])
    })
    assert.ok(refused.every(reply => reply.gallery.status === "source_held"))

    await gallery("leave").click()
    assert.equal(await pixels(), before)
    await field('layer="gallery"').click()
    for (let step = 0; step < 3; step++) await gallery("inward").click()
    await gallery("authorize").click()
    await gallery("placement").filter({hasText: note}).waitFor()
  } else {
    assert.equal(await gallery("own").count(), 0)
    assert.equal(await root.getByRole("link", {name:"Public Tuple Ship Field Exchange"}).getAttribute("href"), "/this-tuple-ship-field")
  }

  await gallery("leave").click()
  assert.equal(await pixels(), before)
  assert.equal(await field('layer="gallery"').evaluate(el => document.activeElement === el), true)
}

try {
  const owners = ordinary ? JSON.parse(await readFile(fixture, "utf8")).slice(0, 2) : [null]
  for (const [index, owner] of owners.entries()) {
    const context = await browser.newContext({viewport: {width: 1280, height: 920}})
    const page = await context.newPage()
    page.setDefaultTimeout(90000)
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    await page.route("**/phoenix/live_reload/**", route => route.abort())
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

    const chart = index === 0 ? "A" : "B"
    await verify(page, chart, index)
    if (ordinary) {
      await page.locator("#return-ninth-diorama").click()
      await page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
      assert.equal(await page.locator("#dimensional-clothespin").count(), 0)
    }
    assert.deepEqual(errors, [])
    console.log(`${ordinary ? "Authenticated NINTH" : "Workshop"} · ${chart} · independent UP and INWARD, scoped Line and exact Return passed`)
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
