import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const profiles = JSON.parse(await readFile(process.env.PSM_CR094_FIXTURE_FILE, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []
async function electPerch(page) {
  await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
  const things = page.locator("#at-rest-things")
  if (await things.getAttribute("open") === null) await things.locator(":scope > summary").press("Enter")
  await page.locator("#at-rest-choice-ninth-perch").press("Enter")
  await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
}

async function open(name) {
  const context = await browser.newContext({reducedMotion:"reduce",viewport:{width:1280,height:920}})
  const page = await context.newPage()
  page.on("pageerror", error => errors.push(error.message))
  page.setDefaultTimeout(15000)
  await page.goto(entrance)
  const profile = page.locator(".phx-connected #steward-profile")
  await profile.waitFor()
  if (await profile.getAttribute("open") === null) await profile.locator(":scope > summary").press("Enter")
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(name)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([page.waitForNavigation({waitUntil:"domcontentloaded"}),
    form.locator('[name="profile[action]"][value="return"]').press("Enter")])
  await electPerch(page)
  const hook = page.locator("#at-rest-hook")
  return {
    call: (action, fields={}) => hook.evaluate((el, packet) => new Promise(resolve => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      app.sendPreference("at-rest-situation-pathway",{source:app.context.selected.source,...packet},resolve)
    }), {action,...fields}),
    resume: async () => { await page.reload(); await electPerch(page) },
    phase: () => hook.evaluate(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      const {turn, material_present} = app.context.standing
      return {turn, material_present}
    })
  }
}

try {
  const a = await open(profiles.teacher)
  const b = await open(profiles.pupil)
  const phases = await Promise.all([a.phase(), b.phase()])
  const reports = []
  for (const [origin, visitor, originName, visitorName, threshold, turn, value] of [
    [a,b,profiles.teacher,profiles.pupil,6,4,9],
    [b,a,profiles.pupil,profiles.teacher,7,3,7]
  ]) {
    const gallery = "Bounded synthetic Gallery comparison"
    const request = {pupil:visitorName,purpose:"situation-pathway",gallery,condition:{resource:"garden-meter",threshold}}
    const prepared = await origin.call("preview",request)
    assert.ok(prepared.preview, prepared.refusal)
    const offer = await origin.call("offer",{...request,preview:prepared.preview})
    assert.ok(offer.invitation, offer.refusal)
    const galleryRead = await visitor.call("gallery-regard",{invitation:offer.invitation})
    assert.equal(galleryRead.gallery?.what_for, gallery)
    const regarded = await visitor.call("regard",{invitation:offer.invitation})
    assert.equal(regarded.hailing?.condition?.threshold, threshold)
    const accepted = await visitor.call("receive",{invitation:offer.invitation})
    assert.ok(accepted.received?.id, accepted.refusal)
    const occurrence = accepted.received.id
    const elected = await visitor.call("four-a-elect",{occurrence,steps:turn})
    assert.equal(elected.occurrence,occurrence,elected.refusal)
    const args = {pupil:originName,occurrence,result:"personal/read/"+turn}
    let supplied
    for (let attempt = 0; attempt < 30; attempt++) {
      await new Promise(resolve => setTimeout(resolve,1000))
      if (attempt > 0 && attempt % 5 === 0) await visitor.resume()
      supplied = await visitor.call("four-a-furnish",args)
      if (supplied.result) break
    }
    assert.ok(supplied.result, "The visitor's timer and elected result reached the connected writer")
    const id = supplied.result
    const returned = await origin.call("four-a-read",{id})
    assert.equal(returned.four_a?.occurrence,occurrence)
    assert.equal(returned.four_a?.conditionRevision,regarded.hailing.condition.revision)
    assert.deepEqual(returned.four_a?.result,{turn,value,unit:"marks"})
    assert.ok((await visitor.call("four-a-read",{id})).refusal)
    await origin.resume()
    assert.deepEqual(await origin.call("four-a-read",{id}),returned)
    if (threshold === 6) {
      const withdrawal = await visitor.call("four-a-withdraw",{pupil:originName,occurrence,id})
      assert.equal(withdrawal.withdrawn,id,withdrawal.refusal)
      assert.ok((await origin.call("four-a-read",{id})).refusal)
    }
    reports.push({threshold, turn, value, exactRemoteRead:true, galleryRead:true, wrongReaderRefused:true, repeatAfterReconnect:true, withdrawn:threshold===6})
  }
  assert.deepEqual(await Promise.all([a.phase(), b.phase()]),phases)
  assert.deepEqual(phases,[{turn:0,material_present:false},{turn:0,material_present:false}])
  assert.deepEqual(errors,[])
  await writeFile(process.env.PSM_EVIDENCE,JSON.stringify({build,reports,materialPhases:phases},null,2)+"\n")
} finally {
  await browser.close()
}
