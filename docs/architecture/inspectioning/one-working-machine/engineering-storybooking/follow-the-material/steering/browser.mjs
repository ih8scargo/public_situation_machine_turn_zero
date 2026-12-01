import assert from "node:assert/strict"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const url = process.env.STEERING_URL || "http://127.0.0.1:4216/"
const executablePath = process.env.STEERING_CHROMIUM
const browser = await chromium.launch(executablePath ? {executablePath} : {})

try {
  const page = await browser.newPage({viewport: {width: 1100, height: 900}})
  const errors = []
  const badRequests = []
  page.on("pageerror", error => errors.push(error.message))
  page.on("request", request => {
    if (request.method() !== "GET" || new URL(request.url()).origin !== new URL(url).origin) {
      badRequests.push(request.method() + " " + request.url())
    }
  })
  await page.goto(new URL("?engineering", url).href)
  await page.waitForSelector("#controls:not([hidden])")
  const text = selector => page.locator(selector).textContent()
  const record = async name => JSON.parse(await text("#" + name))
  const first = "rooming:pretend/01/pocketing/01"
  const click = id => page.locator("#" + id).click()
  const patch = () => page.locator(`[data-pocket="${first}"]`)
  const square = async () => {
    const box = await page.locator("#geometry").boundingBox()
    assert.ok(Math.abs(box.width - box.height) <= 1)
    return box
  }
  const pointerPick = async () => {
    await patch().scrollIntoViewIfNeeded()
    const box = await patch().boundingBox()
    await page.mouse.click(box.x + box.width * .59, box.y + box.height * .43)
    assert.equal(await page.locator("#pocket").inputValue(), first)
  }

  assert.match(await text("#standing"), /ONE · AT REST/)
  const wide = await square()
  await click("aboard")
  assert.match(await text("#standing"), /TWO · STAGED/)
  await pointerPick()
  await click("appoint")
  await click("needle")
  await page.locator("#stringing").pressSequentially("ROOM")
  const originalGrounding = await record("grounding")
  const originalToward = await record("toward")
  const originalView = await record("readback")
  assert.equal(originalToward[first].terms[0].revision, 4)
  assert.equal(await text("#caption"), "ROOMING 1 · 8 extents")

  // Exercise the real wheel event while the ROOM is held.
  await patch().scrollIntoViewIfNeeded()
  const wheelBox = await patch().boundingBox()
  await page.mouse.move(wheelBox.x + wheelBox.width / 2, wheelBox.y + wheelBox.height / 2)
  await page.keyboard.down("Shift")
  await page.mouse.wheel(0, 100)
  await page.keyboard.up("Shift")
  await page.waitForFunction(() => document.querySelector("#rooming").value === "1")
  assert.notDeepEqual((await record("readback")).address.edge, originalView.address.edge)
  await click("up")
  assert.equal(await text("#caption"), "ROOMING 10 · 16 extents")
  await click("up")
  assert.equal(await text("#caption"), "ROOMING 18 · 24 extents")
  await page.locator("#reference").selectOption("2")
  assert.equal((await record("readback")).aboveBelow, "AT reference")
  await click("globular")
  assert.equal(await page.locator("[data-cob-presentation]").getAttribute("data-cob-presentation"), "Globular")
  assert.match(await text("#hold"), /Holding elsewhere/)
  assert.deepEqual(await record("grounding"), originalGrounding)
  assert.deepEqual(await record("toward"), originalToward)
  await click("restep")
  assert.match(await text("#action"), /Return to the held Pocketing/)
  assert.deepEqual(await record("toward"), originalToward)

  await page.setViewportSize({width: 390, height: 750})
  const small = await square()
  assert.ok(small.width < wide.width)
  await page.locator("#recall").selectOption(first)
  assert.equal((await record("readback")).current.index, 0)
  await page.locator("#pocket").selectOption("")
  await patch().scrollIntoViewIfNeeded()
  await pointerPick()
  await click("square")
  assert.equal(await page.locator("#stringing").inputValue(), "ROOM")
  assert.deepEqual((await record("readback")).address, originalView.address)
  assert.deepEqual(await record("grounding"), originalGrounding)
  assert.deepEqual(await record("toward"), originalToward)

  await page.locator("#scene").selectOption("tube")
  assert.match(await text("#geometry"), /Ribbon opening/)
  await page.locator("#scene").selectOption("wall")
  const wallCorner = page.getByText("Same source corner")
  const wallX = Number(await wallCorner.getAttribute("x"))
  await page.locator("#scene").selectOption("reciprocal")
  assert.ok(wallX < 300 && Number(await wallCorner.getAttribute("x")) > 300)
  await page.locator("#scene").selectOption("gallery")
  assert.match(await text("#geometry"), /Gallery Door/)
  await click("restep")
  assert.match(await text("#action"), /cb:seat · station 24/)
  assert.deepEqual(await record("toward"), originalToward)
  await page.locator("#route").selectOption("relieved")
  await click("restep")
  assert.match(await text("#standing"), /THREE · STANDING/)
  assert.match(await text("#hold"), /material standing OVER ACROSS/)
  assert.match(await text("#geometry"), /retained PRETEND Standing/)
  const deformation = (await record("toward"))[first].terms[0].deformation
  assert.deepEqual(deformation.letters.map(letter => letter.id), ["r1", "o1", "o2", "m1"])
  assert.equal(deformation.receipt, null)
  assert.equal(deformation.payout, null)
  assert.equal(deformation.acquired, false)

  await page.locator("#scene").selectOption("return")
  assert.match(await text("#geometry"), /physical return join pending/)
  assert.equal((await record("readback")).cob.course, "room:six-arc")
  await page.locator("#scene").selectOption("regard")
  const second = page.locator('[data-pocket="rooming:pretend/01/pocketing/02"]')
  const later = await second.boundingBox()
  await second.scrollIntoViewIfNeeded()
  const laterVisible = await second.boundingBox()
  await page.mouse.click(laterVisible.x + later.width / 2, laterVisible.y + later.height / 2)
  assert.equal(await page.locator("#pocket").inputValue(), "rooming:pretend/01/pocketing/02")
  await page.locator("#recall").selectOption(first)
  await click("needle")
  const terms = (await record("toward"))[first].terms
  assert.equal(terms[1].number, 2)
  assert.deepEqual(terms[0].deformation, deformation)
  assert.deepEqual(errors, [])
  assert.deepEqual(badRequests, [])
  assert.equal((await page.request.get(new URL("/AGENTS.md", url).href)).status(), 404)
  console.log("Chromium passed: wheel, wide and narrow mouse picks, re-Regard, retained native refusal, material and reciprocal Wall views, exact PRETEND Standing, TERM TWO and read-only requests.")
} finally {
  await browser.close()
}
