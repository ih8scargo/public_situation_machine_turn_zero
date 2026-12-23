import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT)
const entrance = process.env.PSM_BROWSER_MACHINE_URL
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
const fixture = JSON.parse(await readFile(process.env.PSM_SEATED_FIXTURE, "utf8"))
const build = process.env.THIRTIETH_EXPECT_BUILD
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []

try {
  const context = await browser.newContext({viewport:{width:1280,height:920}, reducedMotion:"reduce"})
  await context.addInitScript(() => {
    window.earlineAudioStarts = []
    for (const [prototype, method] of [
      [HTMLMediaElement.prototype, "play"], [AudioScheduledSourceNode.prototype, "start"]
    ]) {
      const original = prototype[method]
      prototype[method] = function (...args) {
        window.earlineAudioStarts.push({
          kind: this.constructor.name, method,
          source: new Error().stack?.split("\n").slice(2, 6).map(line => line.replace(/http:\/\/127\.0\.0\.1:\d+/, ""))
        })
        return original.apply(this, args)
      }
    }
  })
  const page = await context.newPage()
  page.setDefaultTimeout(45000)
  page.on("pageerror", error => errors.push(error.message))
  const open = async panel => {
    if (await panel.getAttribute("open") === null) await panel.locator(":scope > summary").click()
  }
  assert.equal((await page.goto(entrance)).status(), 200)
  await open(page.locator(".phx-connected #steward-profile"))
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(fixture.visitor)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await form.locator('[name="profile[action]"][value="return"]').click()

  const panel = page.locator("[data-docent-furnishing]")
  const part = id => panel.locator(`[data-en-${id}]`)
  const field = id => part(`ex-${id}`)
  const button = id => panel.locator(`[data-docent="furnishing-${id}"]`)
  const text = pattern => field("status").getByText(pattern).waitFor()
  const audio = () => page.evaluate(() => window.earlineAudioStarts)
  const hook = page.locator("#at-rest-hook")
  const material = () => hook.evaluate(node => {
    const app = window.liveSocket.owner(node).getHook(node).appliance
    return {turn:app.context.standing.turn, acquired:app.context.restep.acquired}
  })

  async function approach() {
    await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    await open(page.locator("#at-rest-things"))
    await page.locator("#at-rest-choice-ninth-perch").click()
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
    await open(page.locator("#at-rest-understage"))
    await open(part("harbor"))
    await open(part("exchange"))
  }

  async function metadata(pattern) {
    await field("invitation").fill(fixture.invitation)
    await button("ex-metadata").click()
    await text(pattern)
  }

  await approach()
  const conjoint = page.locator("#at-rest-conjoint")
  await open(conjoint)
  const local = async chart => {
    await page.waitForFunction(chart => {
      const node = document.querySelector("#at-rest-hook")
      const regard = node && window.liveSocket.owner(node)?.getHook(node)?.appliance?.conjointRegard
      return regard?.chart === chart && regard.measurement?.local_opening
    }, chart)
    return hook.evaluate(node =>
      window.liveSocket.owner(node).getHook(node).appliance.conjointRegard.measurement.local_opening)
  }
  const a = await local("A")
  await conjoint.locator('[data-conjoint-action="B"]').click()
  const b = await local("B")
  await conjoint.locator('[data-conjoint-action="A"]').click()
  assert.deepEqual(await local("A"), a)
  for (const chart of [a, b]) {
    assert.equal(chart.turn, 0)
    assert.equal(chart.receiver.corners.length, 4)
    assert.equal(chart.material_receipt, null)
    assert.equal(chart.new_occupancy, 0)
    assert.equal(chart.tone, null)
    assert.deepEqual(chart.route, ["NINTH", "SEVENTH", "FIFTH", "TWO"])
  }
  assert.deepEqual(a.file, b.file)
  const reciprocal = ([x,y,z]) => [x + 3, z + 5.02, 0.4 - y]
  const distance = (a, b) => Math.hypot(...a.map((value, i) => value - b[i]))
  assert.ok(a.receiver.corners.every((point, i) => distance(reciprocal(point), b.receiver.corners[i]) < 1e-9))
  const openingSummary = value => ({
    chart:value.chart, file:{id:value.file.id, revision:value.file.revision},
    route:value.route, here:value.here, two:value.two,
    corners:value.receiver.corners, basis:value.receiver.basis,
    inverseResidual:value.receiver.inverse_residual, fifthDepth:value.fifth.depth,
    fifthAligned:value.fifth.here_to_two_alignment, turn:value.turn
  })
  const opening = {exactReturn:true, signed:[openingSummary(a), openingSummary(b)]}
  await conjoint.locator('[data-conjoint-action="return"]').click()
  await page.waitForFunction(() => !document.querySelector("#at-rest-conjoint").open)
  await approach()
  const before = await material()
  assert.equal(before.turn, 0)
  assert.ok(await button("ex-receive-hailing").isHidden())
  const audioBeforeFirstMetadata = await audio()
  await metadata(/Private Regard/)
  const preview = await field("result").textContent()
  const receives = await button("ex-receive-hailing").isVisible()
  await button("harbor-return").click()
  assert.equal(await field("invitation").inputValue(), "")
  assert.ok(await button("ex-receive-hailing").isHidden())
  assert.deepEqual(await material(), before)

  await approach()
  await metadata(/Private Regard/)
  assert.equal(await field("result").textContent(), preview)
  assert.equal(await button("ex-receive-hailing").isVisible(), receives)
  let receipt = null
  let reason = null
  let visible = null
  const audioStages = {beforeFirstMetadata:audioBeforeFirstMetadata, afterPreviewReturn:await audio()}
  let exactReload = false
  let duplicateControlHidden = false
  let persistentReturn = false
  if (receives) {
    audioStages.beforeReceive = await audio()
    await button("ex-receive-hailing").click()
    await text(/this one Hailing received/)
    visible = await field("status").innerText()
    const reading = JSON.parse(await field("result").textContent())
    const ledger = reading.seam_accounts
    receipt = {
      registration: reading.registration,
      projected: {from: reading.projected_hailing.from, toward: reading.projected_hailing.toward,
        charts:reading.projected_hailing.charts},
      inverse: reading.inverse,
      finiteReceiving: reading.finite_receiving,
      opticalApproach: reading.optical_approach,
      referenceIncidence: reading.reference_incidence,
      frameComparison: reading.frame_comparison,
      materialReceipt: ledger?.material_receipt ?? null,
      newOccupancy: ledger?.new_occupancy ?? null,
      mounted: reading.mounted,
      finiteSeams: ledger?.seams?.map(seam => ({
        office:seam.office, acceptedInterval:seam.accepted_interval,
        commonForwardLight:seam.common_forward_light ?? null
      })) ?? null,
      disposition:ledger?.disposition ?? null
    }
    assert.equal(receipt.materialReceipt, null)
    assert.equal(receipt.mounted, null)
    assert.deepEqual(await material(), before)
    audioStages.afterReceive = await audio()
    await page.reload({waitUntil:"domcontentloaded"})
    await approach()
    await metadata(/this one Hailing received/)
    assert.deepEqual(JSON.parse(await field("result").textContent()), reading)
    exactReload = true
    duplicateControlHidden = await button("ex-receive-hailing").isHidden()
    assert.ok(duplicateControlHidden)
    await button("ex-returned").click()
    await text(/returned|Return/)
    await metadata(/this one Hailing received/)
    const returned = JSON.parse(await field("result").textContent())
    assert.equal(returned.registration, reading.registration)
    assert.deepEqual(returned.finite_receiving, reading.finite_receiving)
    persistentReturn = true
    audioStages.afterReloadAndReturn = await audio()
  } else {
    reason = await field("status").innerText()
  }

  assert.deepEqual(await material(), before)
  audioStages.final = await audio()
  assert.deepEqual(errors, [])
  await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({
    build, connected:true, opening, explicitReceiveAvailable:receives, receipt, visible, reason,
    previewReturnCleared:true, exactReload, duplicateControlHidden, persistentReturn, audioStages,
    materialUnchanged:true
  }, null, 2))
} finally {
  await browser.close()
}
