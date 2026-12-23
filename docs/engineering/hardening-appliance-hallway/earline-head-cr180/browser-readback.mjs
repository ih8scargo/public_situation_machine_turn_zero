import assert from "node:assert/strict"
import {readFile, writeFile, rename} from "node:fs/promises"
import {dirname, join} from "node:path"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const url = process.env.PSM_BROWSER_MACHINE_URL
const expected = process.env.THIRTIETH_EXPECT_BUILD
const input = process.env.PSM_CR180_FIXTURE
const names = JSON.parse(await readFile(input, "utf8"))
assert.match(expected, /^[0-9a-f]{40}$/)
assert.match(url, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.equal(new Set(Object.values(names)).size, 3)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []

async function open(name) {
  const context = await browser.newContext({reducedMotion: "reduce", viewport: {width: 1280, height: 920}})
  const page = await context.newPage()
  page.setDefaultTimeout(60000)
  page.on("pageerror", error => errors.push(error.message))

  const details = async (id) => {
    const panel = page.locator(id)
    if (await panel.getAttribute("open") === null) await panel.locator(":scope > summary").press("Enter")
  }
  const electPerch = async () => {
    await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), expected)
    await details("#at-rest-things")
    await page.locator("#at-rest-choice-ninth-perch").press("Enter")
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
  }

  await page.goto(url)
  await page.locator(".phx-connected #steward-profile").waitFor()
  await details("#steward-profile")
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(name)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([
    page.waitForNavigation({waitUntil: "domcontentloaded"}),
    form.locator('[name="profile[action]"][value="return"]').press("Enter")
  ])
  await electPerch()

  const hook = page.locator("#at-rest-hook")
  return {
    call: (action, fields = {}) => hook.evaluate((element, packet) => new Promise(resolve => {
      const app = window.liveSocket.owner(element).getHook(element).appliance
      app.sendPreference("at-rest-situation-pathway", {source: app.context.selected.source, ...packet}, resolve)
    }), {action, ...fields}),
    resume: async () => { await page.reload(); await electPerch() },
    phase: () => hook.evaluate(element => {
      const app = window.liveSocket.owner(element).getHook(element).appliance
      const {turn, sequence, material_present} = app.context.standing
      const gallery = document.querySelector("#at-rest-gallery-plan")
      return {turn, sequence, material_present, receipt: app.context.restep.acquired ?? null,
        plan: {body: JSON.parse(gallery.dataset.body), reference: JSON.parse(gallery.dataset.reference),
          doors: Array.from(gallery.querySelectorAll("[data-plan-door]"), door => Number(door.dataset.planDoor))}}
    })
  }
}

function refused(reply) {
  assert.ok(reply.refusal)
  for (const key of ["received", "invitation", "four_a", "hailing", "conditioning"]) {
    assert.equal(reply[key], undefined)
  }
}
const assertSaved = async (visitor, receipt) => {
  const reloaded = await visitor.call("read")
  assert.deepEqual(reloaded.receipts.find(candidate => candidate.id === receipt.id), receipt)
}

async function furnish(origin, visitorName, request) {
  const prepared = await origin.call("preview", request)
  assert.ok(prepared.preview, prepared.refusal)
  const offered = await origin.call("offer", {...request, pupil: visitorName, preview: prepared.preview})
  assert.ok(offered.invitation, offered.refusal)
  return offered.invitation
}

try {
  const a = await open(names.teacher)
  const b = await open(names.pupil)
  const other = await open(names.other)
  const baseline = await Promise.all([a.phase(), b.phase(), other.phase()])
  const reports = []
  const frames = []
  for (const [direction, origin, visitor, originName, visitorName, threshold, steps, value] of [
    ["A → B → A", a, b, names.teacher, names.pupil, 6, 4, 9],
    ["B → A → B", b, a, names.pupil, names.teacher, 7, 3, 7]
  ]) {
    console.log("Checking " + direction)
    const request = {pupil: visitorName, purpose: "situation-pathway",
      gallery: "CR-180 synthetic Garden Meter", condition: {resource: "garden-meter", threshold}}
    refused(await origin.call("preview", {...request, purpose: "foreign-scope"}))

    const old = await origin.call("preview", request)
    const current = await origin.call("preview", request)
    assert.ok(old.preview && current.preview && old.preview !== current.preview)
    refused(await origin.call("offer", {...request, preview: old.preview}))

    const withdrawnInvite = await furnish(origin, visitorName, request)
    assert.equal((await origin.call("revoke", {invitation: withdrawnInvite})).revoked, true)
    refused(await visitor.call("regard", {invitation: withdrawnInvite}))

    const invitation = await furnish(origin, visitorName, request)
    refused(await other.call("regard", {invitation}))
    refused(await origin.call("regard", {invitation}))
    const gallery = await visitor.call("gallery-regard", {invitation})
    assert.equal(gallery.gallery?.what_for, request.gallery)
    const regarded = await visitor.call("regard", {invitation})
    assert.equal(regarded.hailing?.condition?.threshold, threshold)
    const {received} = await visitor.call("receive", {invitation})
    assert.ok(received?.id)
    assert.notEqual(received.from, received.toward)
    frames.push([received.from, received.toward])
    assert.equal(received.condition.revision, regarded.hailing.condition.revision)
    refused(await visitor.call("receive", {invitation}))
    await assertSaved(visitor, received)

    const occurrence = received.id
    const elected = await visitor.call("four-a-elect", {occurrence, steps})
    assert.equal(elected.occurrence, occurrence, elected.refusal)
    refused(await visitor.call("four-a-elect", {occurrence, steps}))
    let supplied
    for (let attempt = 0; attempt < 40; attempt++) {
      await new Promise(resolve => setTimeout(resolve, 1000))
      if (attempt > 0 && attempt % 5 === 0) await visitor.resume()
      supplied = await visitor.call("four-a-furnish", {
        pupil: originName, occurrence, result: "personal/read/" + steps
      })
      if (supplied.result) break
    }
    const id = supplied?.result
    assert.ok(id, "The appointed computational result did not reach the connected writer.")
    const returned = await origin.call("four-a-read", {id})
    const f = returned.four_a
    assert.equal(f.id, id)
    assert.equal(f.occurrence, occurrence)
    assert.equal(f.from, received.toward)
    assert.equal(f.toward, received.from)
    assert.equal(f.term, received.digest)
    assert.equal(f.sourceRevision, received.file.revision)
    assert.equal(f.conditionRevision, received.condition.revision)
    assert.deepEqual(f.result, {turn: steps, value, unit: "marks"})
    refused(await visitor.call("four-a-read", {id}))
    refused(await other.call("four-a-read", {id}))
    await origin.resume()
    assert.deepEqual(await origin.call("four-a-read", {id}), returned)
    await visitor.resume()
    await assertSaved(visitor, received)

    if (threshold === 6) {
      const withdrawn = await visitor.call("four-a-withdraw", {pupil: originName, occurrence, id})
      assert.equal(withdrawn.withdrawn, id, withdrawn.refusal)
      refused(await origin.call("four-a-read", {id}))
      await origin.resume()
      refused(await origin.call("four-a-read", {id}))
      await assertSaved(visitor, received)
    }
    reports.push({direction, file: received.file.id, fileRevision: f.sourceRevision,
      term: f.term, conditionRevision: f.conditionRevision, occurrence, threshold,
      exactOriginAndReceivingFrames: true, exactSourceAndReturn: true, result: f.result,
      invitationWithdrawnBeforeReceipt: true, unrelatedReaderRefused: true,
      foreignScopeRefused: true, supersededPreviewRefused: true, repeatedReceiptRefused: true,
      exactReload: true, resultGrant: threshold === 6 ? "withdrawn" : "current"})
  }
  assert.deepEqual(frames[0], frames[1].toReversed())
  assert.notEqual(reports[0].term, reports[1].term)
  assert.notEqual(reports[0].occurrence, reports[1].occurrence)
  assert.deepEqual(await Promise.all([a.phase(), b.phase(), other.phase()]), baseline)
  for (const phase of baseline) {
    assert.equal(phase.turn, 0)
    assert.equal(phase.material_present, false)
    assert.equal(phase.receipt, null)
    assert.deepEqual(phase.plan.doors, [1, 2, 3, 4, 5, 6, 7, 8])
  }
  assert.deepEqual(errors, [])
  const output = join(dirname(input), "browser.json")
  await writeFile(output + ".next", JSON.stringify({build: expected, reports, baseline}, null, 2) + "\n")
  await rename(output + ".next", output)
  console.log("Both addressed synthetic Returns matched their originating File and TERM after reload.")
} finally {
  await browser.close()
}
