import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_CR166_MARBLE_FIXTURE_FILE, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []
async function approach(profile, [width,height,input]) {
  const context = await browser.newContext({viewport:{width,height}, hasTouch:input === "touch", reducedMotion:"reduce"})
  const page = await context.newPage()
  page.setDefaultTimeout(18000)
  page.on("pageerror", error => errors.push(error.message))
  const button = locator => input === "touch" ? locator.tap() : input === "keyboard" ? locator.press("Enter") : locator.click()
  const open = async details => {
    if (await details.getAttribute("open") === null) await button(details.locator(":scope > summary"))
  }

  assert.equal((await page.goto(entrance)).status(),200)
  const profilePanel = page.locator(".phx-connected #steward-profile")
  await profilePanel.waitFor()
  await open(profilePanel)
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(profile)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([page.waitForNavigation({waitUntil:"domcontentloaded"}),
    button(form.locator('[name="profile[action]"][value="return"]'))])
  await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"),build)
  await open(page.locator("#at-rest-things"))
  await button(page.locator("#at-rest-choice-ninth-perch"))
  await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
  await open(page.locator("#at-rest-understage"))

  const hook = page.locator("#at-rest-hook")
  const snapshot = () => hook.evaluate(el => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    return {standing:app.context.standing, receiver:app.context.receiver_revision,
      view:app.aperture.dataset.view, source:app.context.selected.source}
  })
  const panel = page.locator("[data-docent-furnishing]")
  const control = key => panel.locator(`[data-docent="furnishing-${key}"]`)
  const read = key => panel.locator(`[data-en-conditioning-${key}]`)
  const harbor = panel.locator("[data-en-harbor]")
  const conditioning = panel.locator("[data-en-conditioning]")
  const part = key => panel.locator(`[data-en-${key}]`)
  const inspect = async (name, key, value, expected) => {
    await read(key).fill(value)
    await button(control(`conditioning-${name}`))
    await read("status").getByText(expected).waitFor()
    const result = await read("result").textContent()
    return result ? JSON.parse(result) : null
  }
  const pathway = async () => {
    if (!await part("controls").isVisible()) {
      await button(control("ask"))
      await part("status").getByText(/through U13/).waitFor()
      await control("yes").waitFor()
      await button(control("yes"))
      await part("controls").waitFor()
    }
    const details = part("invitation").locator("xpath=ancestor::details[1]")
    await open(details)
  }
  return {page,context,open,button,hook,snapshot,control,part,read,harbor,conditioning,inspect,pathway}
}

async function offer(actor, audience) {
  await actor.open(actor.conditioning)
  await actor.inspect("preview","pupil",audience,/Prepared locally/)
  await actor.button(actor.control("conditioning-offer"))
  await actor.read("status").getByText(/Invitation ready/).waitFor()
  const invitation = await actor.read("invitation").inputValue()
  assert.ok(invitation.length > 25)
  return invitation
}

async function regard(actor, invitation) {
  await actor.open(actor.harbor)
  await actor.button(actor.control("harbor-hailing"))
  const before = await actor.snapshot()
  const first = await actor.inspect("regard", "invitation", invitation, /Available private Hailing/)
  const repeated = await actor.inspect("regard", "invitation", invitation, /Available private Hailing/)
  assert.deepEqual(repeated, first)
  assert.equal(first.derivative, undefined)
  assert.deepEqual(await actor.snapshot(), before)
  await actor.button(actor.control("conditioning-return"))
  assert.equal(await actor.read("invitation").inputValue(), "")
  assert.ok(await actor.control("harbor-hailing").evaluate(el => el === document.activeElement))
  assert.deepEqual(await actor.snapshot(), before)
  await actor.button(actor.control("harbor-return"))
  assert.ok(await actor.harbor.locator(":scope > summary").evaluate(el => el === document.activeElement))
  return first
}

try {
  const a = await approach(fixture.teacher, [844, 580, "keyboard"])
  const b = await approach(fixture.pupil, [390, 844, "touch"])
  const other = await approach(fixture.other, [1280, 920, "pointer"])
  const aBefore = await a.snapshot()
  const bBefore = await b.snapshot()
  const aOffer = await offer(a, fixture.pupil)
  const bOffer = await offer(b, fixture.teacher)
  assert.notEqual(aOffer, bOffer)
  await other.open(other.harbor)
  await other.button(other.control("harbor-hailing"))
  assert.equal(await other.inspect("regard", "invitation", aOffer, /Recover the authenticated ROOMING/), null)
  const fromA = await regard(b, aOffer)
  const fromB = await regard(a, bOffer)
  assert.notEqual(fromA.term, fromB.term)
  assert.deepEqual(await a.snapshot(), aBefore)
  assert.deepEqual(await b.snapshot(), bBefore)
  assert.deepEqual(errors, [])
  await writeFile(process.env.PSM_CR166_MARBLE_BROWSER_EVIDENCE, JSON.stringify({
    build, independentTerms: true, foreignScopeRefused: true, repeatedReadSameOffer: true,
    ordinaryReturnClearsSelectionAndFocus: true, noStandingChange: true,
    keyboard: true, pointer: true, touch: true
  }, null, 2) + "\n")
} finally {
  await browser.close()
}
