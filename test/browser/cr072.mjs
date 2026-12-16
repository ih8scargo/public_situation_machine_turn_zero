import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_CR058_FIXTURE_FILE, "utf8"))
const evidencePath = process.env.PSM_EVIDENCE
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const layouts = [[1280, 920, "pointer"], [390, 844, "touch"], [844, 390, "keyboard"]]
const evidence = []

async function approach(profile, width, height, input) {
  const context = await browser.newContext({viewport: {width,height}, hasTouch: input === "touch", reducedMotion: "reduce"})
  const page = await context.newPage()
  page.setDefaultTimeout(18000)
  const errors = []
  page.on("pageerror", error => errors.push(error.message))
  const act = control => input === "touch" ? control.tap() : input === "keyboard" ? control.press("Enter") : control.click()
  const open = async details => {
    if (await details.getAttribute("open") === null) await act(details.locator(":scope > summary"))
  }
  assert.equal((await page.goto(entrance)).status(), 200)
  await page.locator(".phx-connected #at-rest-aperture[data-renderer=three]").waitFor()
  await open(page.locator("#steward-profile"))
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(profile)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([page.waitForNavigation({waitUntil:"domcontentloaded"}),
    act(form.locator('[name="profile[action]"][value="return"]'))])
  await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
  await open(page.locator("#at-rest-things"))
  await act(page.locator("#at-rest-choice-ninth-perch"))
  await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
  await page.locator("#at-rest-canvas").evaluate(() => new Promise(resolve =>
    requestAnimationFrame(() => requestAnimationFrame(resolve))))
  const pose = () => page.locator("#at-rest-aperture").evaluate(el =>
    new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(() => resolve(el.dataset.view)))))
  const panel = page.locator("#at-rest-conjoint")
  await open(panel)
  await panel.locator("[data-conjoint-status]").getByText(/View A/).waitFor()
  const index = key => act(panel.locator('[data-index-regard="' + key + '"]'))
  const status = panel.locator("[data-index-status]")
  const before = await pose()
  await index("down")
  assert.match(await status.textContent(),/^cob /)
  await index("up")
  assert.match(await status.textContent(),/End of/)
  await index("down")
  assert.match(await status.textContent(),/vertical-rail-9 · A \(3, 8, -3\)/)
  await index("up")
  await index("left")
  assert.match(await status.textContent(),/−?24°/)
  await index("left")
  assert.match(await status.textContent(),/End of/)
  await index("right")
  await index("return")
  assert.equal(await pose(),before)
  assert.equal(await panel.locator('[data-index-regard="down"]').evaluate(el => el === document.activeElement),true)
  const string = panel.locator("[data-conjoint-string]")
  await open(string)
  const story = action => act(string.locator('[data-story="' + action + '"]'))
  const message = string.locator("[data-story-status]")
  const inscription = panel.locator("[data-conjoint-inscription]")
  const what = await inscription.textContent()
  assert.ok(what.length)
  await story("flat")
  assert.match(await message.textContent(),/Point to/)
  await story("point")
  assert.match(await message.textContent(),/TURN 2/)
  await story("flat")
  const flat = await pose()
  assert.notEqual(flat,before)
  await story("withdraw")
  assert.equal(await pose(),before)
  await story("flat")
  assert.equal(await pose(),flat)
  await story("release")
  assert.equal(await pose(),before)
  assert.equal(await inscription.textContent(),what)
  await act(panel.locator('[data-conjoint-action="return"]'))
  const architecture = page.locator("#at-rest-architecture")
  const arch = (action,value) => architecture.locator('[data-architecture="' + action + '"]' +
    (value ? '[data-value="' + value + '"]' : '')).filter({visible:true})
  await open(architecture)
  await act(arch("open","framing"))
  await act(arch("furnishing-open","gauge"))
  const aperture = page.locator("#at-rest-aperture")
  await page.waitForFunction(() => JSON.parse(document.querySelector("#at-rest-aperture").dataset.furnishingReading || "null")?.mode === "gauge")
  const gauge = async () => JSON.parse(await aperture.getAttribute("data-furnishing-reading"))
  const initial = await gauge(), gaugeView = await pose()
  const command = value => act(arch("furnishing-gauge",value))
  for (const label of ["upper-right","upper-left","lower-left","lower-right"]) {
    await command("roof")
    const row = await gauge()
    assert.equal(row.offset.label,label)
    assert.deepEqual(row.held,initial.held)
    assert.match(row.status,/Finite Wall miss/)
    await command("bearing")
    assert.deepEqual((await gauge()).offset,row.offset)
    await command("bearing")
  }
  await command("roof-return")
  assert.deepEqual(await gauge(),initial)
  assert.equal(await pose(),gaugeView)
  await command("down")
  assert.equal((await gauge()).controls.address,11)
  await command("up")
  assert.deepEqual(await gauge(),initial)
  await act(arch("furnishing-return"))
  assert.deepEqual(errors,[])
  evidence.push({width,height,input,rail:true,roof:4,exactReturn:true})
  await context.close()
}
try {
  for (const layout of layouts) await approach(fixture.name,...layout)
  await writeFile(evidencePath,JSON.stringify({build,evidence}))
} finally { await browser.close() }
