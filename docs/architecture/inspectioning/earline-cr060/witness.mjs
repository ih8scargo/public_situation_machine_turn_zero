import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const build = process.env.THIRTIETH_EXPECT_BUILD
const entrance = process.env.PSM_BROWSER_MACHINE_URL
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.equal(build, "26c9644f367de13e1fa40dd6cf45f5bf4248ec36")

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})

async function enter(profile) {
  const context = await browser.newContext({viewport: {width: 1280, height: 920}, reducedMotion: "reduce"})
  const page = await context.newPage()
  const errors = []
  page.on("pageerror", error => errors.push(error.message))
  page.setDefaultTimeout(18000)
  const id = name => page.locator("#at-rest-" + name)
  const open = async node => {
    if (await node.getAttribute("open") === null) await node.locator(":scope > summary").click()
  }
  assert.equal((await page.goto(entrance)).status(), 200)
  await open(page.locator("#steward-profile"))
  const credentials = page.locator("#steward-credentials")
  await credentials.locator("#profile_name").fill(profile)
  await credentials.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([
    page.waitForNavigation({waitUntil: "domcontentloaded"}),
    credentials.locator('[name="profile[action]"][value="return"]').click()
  ])
  await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
  await open(id("things"))
  await id("choice-ninth-perch").click()
  await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
  await id("canvas").evaluate(() => new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve))))

  const rooming = id("rooming-fashion")
  const snapshot = () => id("hook").evaluate(el => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    return {standing: app.context.standing, selected: app.context.selected.source,
      receiver: app.context.receiver_revision, view: app.aperture.dataset.view}
  })
  const furnishing = id("docenting").locator("[data-docent-furnishing]")
  const part = name => furnishing.locator(`[data-en-${name}]`)
  const act = name => furnishing.locator(`[data-docent="furnishing-${name}"]`).click()
  const status = pattern => part("status").getByText(pattern).waitFor()
  const openPathway = async () => {
    await open(id("understage"))
    const before = await snapshot()
    assert.equal(before.standing.turn, 0)
    await act("ask")
    await status(/through U13/)
    await act("yes")
    await part("controls").waitFor()
    await furnishing.getByText("Situation Cartridge · authorized Pathway", {exact: true}).click()
    return before
  }
  const returnFromFurnishing = async before => {
    await act("return")
    await part("controls").waitFor({state: "hidden"})
    assert.deepEqual(await snapshot(), before)
    assert.equal(await furnishing.locator('[data-docent="furnishing-ask"]').evaluate(el => el === document.activeElement), true)
    assert.deepEqual(errors, [])
  }
  return {page, rooming, open, part, act, status, openPathway, returnFromFurnishing}
}

try {
  const mother = await enter("cr060-mother")
  await mother.open(mother.rooming)
  const appointment = mother.rooming.locator("#at-rest-rooming-agent-appointment")
  await appointment.locator("..").locator(":scope > summary").click()
  await appointment.locator('input[name="agent[name]"]').fill("cr060-partner")
  await appointment.locator('[type="submit"]').click()
  await mother.rooming.locator("#at-rest-rooming-agent-result").getByText(/Draft appointment/).waitFor()

  const motherBefore = await mother.openPathway()
  const invited = await enter("cr060-regard")
  const invitedBefore = await invited.openPathway()
  const foreign = await enter("cr060-unappointed")
  const foreignBefore = await foreign.openPathway()

  await invited.act("pathway-read")
  await invited.status(/no received Pathways/)
  assert.equal(await mother.part("invitation").inputValue(), "")
  await mother.part("pupil").fill("cr060-regard")
  await mother.act("pathway-offer")
  await mother.status(/Invitation ready/)
  const revoked = await mother.part("invitation").inputValue()
  assert.ok(revoked.length > 80)
  await invited.act("pathway-read")
  await invited.status(/no received Pathways/)

  await foreign.part("invitation").fill(revoked)
  await foreign.act("pathway-receive")
  await foreign.status(/Recover the authenticated ROOMING/)
  await mother.act("pathway-revoke")
  await mother.status(/offer is withdrawn/)
  await invited.part("invitation").fill(revoked)
  await invited.act("pathway-receive")
  await invited.status(/Recover the authenticated ROOMING/)

  await mother.act("pathway-offer")
  await mother.status(/Invitation ready/)
  const current = await mother.part("invitation").inputValue()
  assert.notEqual(current, revoked)
  await invited.part("invitation").fill(current)
  await invited.act("pathway-receive")
  await invited.status(/signed Pathway is in your ROOMING/)
  await invited.part("received").getByText(/continuing synthetic Garden Notes undertaking/).waitFor()
  await invited.part("invitation").fill(current)
  await invited.act("pathway-receive")
  await invited.status(/Recover the authenticated ROOMING/)
  await foreign.act("pathway-read")
  await foreign.status(/no received Pathways/)

  await mother.returnFromFurnishing(motherBefore)
  await invited.returnFromFurnishing(invitedBefore)
  await foreign.returnFromFurnishing(foreignBefore)
  await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({
    build, input: "desktop pointer", three_private_contexts: true, native_draft_appointment: true,
    invitation_requires_separate_acceptance: true, wrong_profile_refused: true,
    withdrawn_invitation_refused: true, current_content_receipt: true, replay_refused: true,
    source_view_standing_and_focus_return: true, turn: 0
  }, null, 2) + "\n")
} finally {
  await browser.close()
}
