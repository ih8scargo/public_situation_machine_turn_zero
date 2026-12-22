import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_HAILING_MARBLE_FIXTURE, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []

async function enter(profile, method) {
  const ctx = await browser.newContext({
    viewport: method === "touch" ? {width: 390, height: 840} : {width: 1280, height: 920},
    hasTouch: method === "touch", reducedMotion: "reduce"
  })
  const page = await ctx.newPage()
  page.setDefaultTimeout(30000)
  page.on("pageerror", error => errors.push(error.message))
  const press = el => method === "keyboard" ? el.press("Enter") : method === "touch" ? el.tap() : el.click()
  const details = async el => {
    if (await el.getAttribute("open") === null) await press(el.locator(":scope > summary"))
  }
  assert.equal((await page.goto(entrance)).status(), 200)
  await details(page.locator(".phx-connected #steward-profile"))
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(profile)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await form.locator('[name="profile[action]"][value="return"]').click()
  await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
  const open = async () => {
    await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
    await details(page.locator("#at-rest-things"))
    await press(page.locator("#at-rest-choice-ninth-perch"))
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
    await details(page.locator("#at-rest-understage"))
    await details(part("harbor"))
    await details(part("exchange"))
  }
  const panel = page.locator("[data-docent-furnishing]")
  const part = key => panel.locator(`[data-en-${key}]`)
  const control = key => panel.locator(`[data-docent="furnishing-${key}"]`)
  const act = async (key, pattern) => {
    await press(control(`ex-${key}`))
    await part("ex-status").getByText(pattern).waitFor()
  }
  const snapshot = () => page.locator("#at-rest-hook").evaluate(node => {
    const app = window.liveSocket.owner(node).getHook(node).appliance
    return {standing: app.context.standing, restep: app.context.restep,
      selected: app.context.selected, view: app.aperture.dataset.view}
  })
  const fill = token => part("ex-invitation").fill(token)
  await open()
  return {ctx, page, part, control, act, snapshot, fill, press, open}
}

try {
  const evidence = []
  for (const method of ["keyboard", "touch", "pointer"]) {
    const b = await enter(fixture.visitor, method)
    const baseline = await b.snapshot()
    assert.ok(await b.part("ex-marble").isHidden())
    await b.fill(fixture.invitation)
    await b.act("metadata", /Private Regard/)
    await b.part("ex-marble-status").getByText(/Authorized private Hailing present at FIVE/).waitFor()
    assert.ok(await b.part("ex-marble-reading").isHidden())
    await b.act("marble", /Private Regard/)
    const signed = b.part("ex-marble-approach")
    await signed.getByText(/FIVE · signed chart B/).waitFor()
    assert.ok(await signed.evaluate(el => el === document.activeElement))
    const bRead = await signed.textContent()
    assert.match(bRead, /Crystal Ball Elevator.*17 prepared stations/s)
    assert.match(bRead, fixture.saved ? /separate receipt election/ : /Receiving registration unavailable/)
    assert.equal(await b.control("ex-receive-hailing").isVisible(), fixture.saved)
    assert.deepEqual(await b.snapshot(), baseline)
    await b.part("ex-marble-chart").selectOption("A")
    await signed.getByText(/FIVE · signed chart A/).waitFor()
    const aRead = await signed.textContent()
    assert.notEqual(aRead, bRead)
    await b.press(b.control("ex-marble-return"))
    assert.ok(await b.part("ex-marble-reading").isHidden())
    assert.ok(await b.control("ex-marble").evaluate(el => el === document.activeElement))
    await b.act("marble", /Private Regard/)
    await signed.getByText(/FIVE · signed chart A/).waitFor()
    assert.equal(await signed.textContent(), aRead)
    await b.press(b.control("harbor-return"))
    assert.ok(await b.part("ex-marble").isHidden())
    assert.equal(await signed.textContent(), "")
    assert.equal(await b.part("ex-invitation").inputValue(), "")
    assert.deepEqual(await b.snapshot(), baseline)
    evidence.push({method, aRead, bRead, exactReturn: true, repeatNoReceipt: true})
    await b.ctx.close()
  }
  const unaddressed = await enter(fixture.issuer, "pointer")
  await unaddressed.fill(fixture.invitation)
  await unaddressed.act("metadata", /reference is unavailable/)
  assert.ok(await unaddressed.part("ex-marble").isHidden())
  await unaddressed.ctx.close()

  const waiting = await enter(fixture.visitor, "keyboard")
  const before = await waiting.snapshot()
  await waiting.fill(fixture.invitation)
  await waiting.act("metadata", /Private Regard/)
  await waiting.part("ex-marble").waitFor()
  const issuer = await enter(fixture.issuer, "pointer")
  await issuer.fill(fixture.invitation)
  await issuer.act("withdraw", /withdrawn/)
  await waiting.act("marble", /reference is unavailable/)
  assert.ok(await waiting.part("ex-marble").isHidden())
  assert.deepEqual(await waiting.snapshot(), before)
  await waiting.page.reload({waitUntil: "domcontentloaded"})
  await waiting.open()
  assert.ok(await waiting.part("ex-marble").isHidden())
  assert.equal(await waiting.part("ex-invitation").inputValue(), "")
  assert.deepEqual(await waiting.snapshot(), before)
  assert.deepEqual(errors, [])
  await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({
    build, evidence, savedTwo: fixture.saved, wrongRecipientRefused: true,
    withdrawnSelectionRefused: true, exactReload: true
  }, null, 2))
} finally {
  await browser.close()
}
