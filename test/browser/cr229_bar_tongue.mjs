import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const pairs = JSON.parse(await readFile(process.env.PSM_CR222_FIXTURE_FILE, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:4374\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const evidence = []

async function check(profile, charts) {
  const context = await browser.newContext({viewport: {width: 1280, height: 920}, reducedMotion: "reduce"})
  const page = await context.newPage()
  page.setDefaultTimeout(30000)
  const open = async (selector) => {
    const details = page.locator(selector)
    if (await details.getAttribute("open") === null) await details.locator(":scope > summary").click()
  }
  const reachNinth = async () => {
    await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    await open("#at-rest-things")
    await page.locator("#at-rest-choice-ninth-perch").click()
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
  }
  await page.goto(entrance)
  await open(".phx-connected #steward-profile")
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(profile)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await form.locator('[name="profile[action]"][value="return"]').click()
  await reachNinth()

  const bar = page.locator("#at-rest-originating-bar")
  const ton = page.locator("#at-rest-select-tongue")
  const output = page.locator("#at-rest-tongue-receipt")
  const currentInstrument = async () => JSON.parse(await bar.getAttribute("data-instrument"))
  const receipt = async () => JSON.parse(await output.getAttribute("data-reading"))
  const stand = async () => JSON.parse(await page.locator("#at-rest").getAttribute("data-standing"))
  const initial = await stand()
  assert.equal(initial.turn, 1)
  assert.equal(initial.material_present, true)

  const sign = page.locator("#ninth-course-sign")
  if (await sign.getAttribute("hidden") !== null) await page.locator("#ninth-course-open").click()
  await page.locator("#ninth-course-card").selectOption("0")
  await page.waitForFunction(() => document.querySelector("#at-rest-originating-bar")?.dataset.instrument)
  let last = null
  const results = []
  for (const chart of charts) {
    if ((await currentInstrument()).chart !== chart) await page.locator("#ninth-course-reciprocal").click()
    await page.waitForFunction(chart => JSON.parse(document.querySelector("#at-rest-originating-bar")
      .getAttribute("data-instrument")).chart === chart, chart)
    const station = chart === "B" ? 1 : -1
    await page.locator(`#at-rest-regard-bar-${station}`).press("Enter")
    await ton.waitFor()
    const before = await stand()
    const payload = Object.fromEntries(await ton.evaluate(el => Array.from(el.attributes)
      .filter(a => a.name.startsWith("phx-value-")).map(a => [a.name.slice(10), a.value])))
    const attempt = fields => page.locator("#at-rest-hook").evaluate((el, fields) => {
      const hook = window.liveSocket.owner(el).getHook(el)
      hook.pushEvent("at-rest-select-tongue", fields)
    }, fields)
    await attempt({...payload, origin: "foreign-scope"})
    await output.filter({hasText: /Recover the current signed Bar/}).waitFor()
    assert.equal((await stand()).sequence, before.sequence)

    if (chart === "B") await ton.press("Enter")
    else await ton.click()
    await page.waitForFunction(({chart, sequence}) => {
      const value = document.querySelector("#at-rest-tongue-receipt")?.getAttribute("data-reading")
      return value && JSON.parse(value).chart === chart && JSON.parse(value).occasion === sequence
    }, {chart, sequence: before.sequence + 1})
    const elected = await receipt()
    assert.equal(elected.station, String(station))
    assert.equal(elected.source.turn, 1)
    assert.equal(elected.source.phase, "acquired")
    assert.equal(elected.source.file.descriptor.id, "garden-notes")
    assert.equal((await stand()).turn, 1)
    assert.equal((await stand()).sequence, before.sequence + 1)
    await attempt(payload)
    await output.filter({hasText: /Recover the current signed Bar/}).waitFor()
    assert.equal((await stand()).sequence, before.sequence + 1)
    results.push({chart, station, turn: 1, oneElection: true, wrongOwnerAndStaleRefused: true})
    last = elected
  }

  const currentSequence = (await stand()).sequence
  await page.waitForFunction(sequence => {
    const el = document.querySelector("#at-rest-hook")
    return window.liveSocket.owner(el).getHook(el).appliance.context.standing.sequence === sequence
  }, currentSequence)
  const native = (action, fields = {}) => page.locator("#at-rest-hook").evaluate((el, [action, fields]) => {
    const hook = window.liveSocket.owner(el).getHook(el)
    const app = hook.appliance
    return new Promise(resolve => app.sendPreference("at-rest-native-iii",
      {action, source: app.context.selected.source, ...fields}, reply => {
        if (reply.context) app.acceptReply({context: reply.context})
        resolve(reply)
      }))
  }, [action, fields])
  const cross = await native("material-lock")
  assert.match(cross.refusal, /authored File.*same-Pocketing prospect/)
  assert.equal(cross.context.restep.token, null)
  assert.equal(cross.context.standing.turn, 1)
  await page.reload()
  await reachNinth()
  await output.filter({hasText: /Selected TOWARD/}).waitFor()
  assert.deepEqual(await receipt(), last)
  assert.equal((await stand()).turn, 1)
  await page.locator("#at-rest-groundward-open").click()
  const folder = page.locator("#at-rest-groundward")
  await folder.getByRole("button", {name: "Garden Situationing", exact: true}).click()
  await folder.getByRole("button", {name: "Garden Notes", exact: true}).click()
  await page.locator("#at-rest-groundward-use").click()
  await page.locator("#at-rest-draft-edit").click()
  await page.locator("#at-rest-native-string").fill("Prepared ordinary sequel")
  await open("#at-rest-architecture")
  await page.locator('[data-architecture="open"][data-value="framing"]').click()
  await page.locator('[data-architecture="framing-panel"][data-value="stringing"]').click()
  await page.locator('[data-architecture="stringing-save"]').click()
  await page.waitForFunction(() => {
    const el = document.querySelector("#at-rest-hook")
    return window.liveSocket.owner(el).getHook(el).appliance.context.restep.prepared
  })

  if (await sign.getAttribute("hidden") !== null) await page.locator("#ninth-course-open").click()
  await page.locator("#ninth-course-card").selectOption("0")
  if ((await currentInstrument()).chart !== charts[0]) await page.locator("#ninth-course-reciprocal").click()
  await page.waitForFunction(chart => JSON.parse(document.querySelector("#at-rest-originating-bar")
    .getAttribute("data-instrument")).chart === chart, charts[0])
  await page.locator("#at-rest-regard-bar-0").press("Enter")
  await ton.press("Enter")
  await output.filter({hasText: /Bar station 0/}).waitFor()
  const preparedTongue = await receipt()
  assert.equal(preparedTongue.source.phase, "prepared")
  assert.equal(preparedTongue.chart, charts[0])
  await page.waitForFunction(sequence => {
    const el = document.querySelector("#at-rest-hook")
    return window.liveSocket.owner(el).getHook(el).appliance.context.standing.sequence === sequence
  }, preparedTongue.occasion)
  const locked = await native("material-lock")
  assert.ok(locked.context?.restep.token, locked.refusal)
  assert.deepEqual(locked.context.restep.elected_line.tongue, preparedTongue)
  assert.equal(locked.context.restep.elected_line.road, preparedTongue.source.road)
  assert.equal(locked.context.restep.elected_line.charts.A.length, 4)
  assert.equal(locked.context.standing.turn, 1)
  const sweep = {token: locked.context.restep.token, face: "A", from: [300, 0], toward: [300, 360]}
  const refused = await native("restep-sweep", sweep)
  assert.match(refused.refusal, /saved ROOMING receiver election and PINNING reference/)
  assert.equal(refused.context.restep.token, sweep.token)
  assert.equal(refused.context.standing.turn, 1)
  const cancelled = await native("material-unlock")
  assert.equal(cancelled.context.restep.token, null)
  assert.equal(cancelled.context.standing.turn, 1)
  evidence.push({charts: results, exactReload: true, crossRefusal: cross.refusal,
    prepared: {chart: preparedTongue.chart, sameTongue: true, orderedCorners: 4, turn: 1,
      refusedSweep: refused.refusal, lockRetained: true, cancelled: true}})
  await context.close()
}

try {
  await check(pairs[0].teacher, ["B", "A"])
  await check(pairs[1].teacher, ["A", "B"])
  console.log(JSON.stringify({build, evidence}))
} finally {
  await browser.close()
}
