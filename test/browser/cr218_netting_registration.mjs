import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {randomUUID} from "node:crypto"

const url = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const database = process.env.PSM_DEV_DATABASE
assert.equal(url, "http://127.0.0.1:4368/machine/at-rest")
assert.equal(database, "psm_thirtieth_gobbs_cr218_candidate")
assert.match(build, /^[a-f0-9]{40}$/)

const password = "fixture-only-" + randomUUID()
const profiles = Array.from({length: 2}, () => "cr218-" + randomUUID().slice(0, 12))
const output = execFileSync("mix", ["run", "-e", `
  alias PublicSituationMachineTurnZero.{Grounding, Repo}
  alias PublicSituationMachineTurnZero.Architecture.{CardMotor, InauguralComingAboard, ResponsiveApproach}
  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

  database = System.fetch_env!("PSM_DEV_DATABASE")
  ^database = Repo.config()[:database]
  password = System.fetch_env!("PSM_CR218_PASSWORD")

  for name <- Jason.decode!(System.fetch_env!("PSM_CR218_PROFILES")) do
    owner = Ecto.UUID.generate()
    {:ok, _} = Grounding.open_personal(owner, :ft)
    door = InauguralComingAboard.prepared()
    [pocket | _] = InauguralComingAboard.pockets(door)
    {:ok, lock} = InauguralComingAboard.prospect(door, pocket["key"], [0, 0], ResponsiveApproach.initial())

    for {action, parameters} <- [
      {"inaugural_seat", %{}},
      {"inaugural_within", %{"direction" => 1}},
      {"inaugural_rooming", %{"door" => door}},
      {"inaugural_confirm", %{"lock" => lock}}
    ] do
      {:ok, _} = Grounding.card_event(owner, :ft, action, parameters, CardMotor.initial())
    end

    {:ok, entrance} = CoStewardingProfile.claim(owner, name, password, preserve_standing: true)
    {:ok, _, file} = Grounding.ordinary_resources(entrance, "personal", ["garden"], "garden-notes", 0)
    {:ok, _} = Grounding.card_event(entrance, :ft, "ordinary_text", %{
      "turn" => "0", "text" => "Identical disposable Groundward text",
      "draft_source" => %{"path" => ["garden"], "descriptor" => file}
    }, CardMotor.initial())
  end

  IO.puts("CR-218 disposable owners prepared")
`], {env: {...process.env, PSM_COMPOSITION_FIXTURE_DB: database,
  PSM_CR218_PROFILES: JSON.stringify(profiles), PSM_CR218_PASSWORD: password},
  encoding: "utf8"})
assert.match(output, /CR-218 disposable owners prepared/)

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})

async function open(details) {
  if (!await details.evaluate(node => node.open)) await details.locator(":scope > summary").click()
}

async function read(profile, pointer) {
  const page = await browser.newPage({viewport: {width: 1280, height: 920}})
  page.setDefaultTimeout(35000)
  try {
    await page.goto(url)
    const aperture = page.locator(".phx-connected #at-rest-aperture[data-renderer=three]")
    await aperture.waitFor()
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)

    const credentials = page.locator("#steward-profile")
    await open(credentials)
    await credentials.locator('[name="profile[name]"]').fill(profile)
    await credentials.locator('[name="profile[password]"]').fill(password)
    await credentials.locator('[value="return"]').click()
    await page.locator("#steward-authenticated").waitFor({state: "attached"})
    await open(page.locator("#at-rest-things"))
    await page.locator('#at-rest-thing-list [data-thing="ninth-perch"]').click()
    await aperture.and(page.locator('[data-selected="ninth-perch"]')).waitFor()

    const hook = page.locator("#at-rest-hook")
    const native = async (event, fields) => hook.evaluate((node, {event, fields}) => {
      const app = window.liveSocket.owner(node).getHook(node).appliance
      return new Promise(resolve => app.sendPreference(event, {
        source: app.context.selected.source, ...fields
      }, reply => {
        if (reply.context) app.acceptReply({context: reply.context})
        resolve(reply)
      }))
    }, {event, fields})

    const entered = await native("at-rest-native-iii", {action: "material-lock"})
    assert.ok(entered.context?.restep?.token, entered.refusal)
    const lock = entered.context.restep.token
    assert.equal(entered.context.standing.turn, 0)

    await open(page.locator("#at-rest-understage"))
    const furnishing = page.locator("#at-rest-docenting [data-docent-furnishing]")
    const control = name => furnishing.locator(`[data-docent="furnishing-${name}"]`)
    await control("ask").click()
    await control("yes").click()
    const netting = furnishing.locator("[data-en-netting]")
    await open(netting)
    await netting.locator("[data-en-netting-target]").selectOption("crossing")
    await netting.locator("[data-en-netting-hold]").click()
    const reading = netting.locator("[data-en-netting-reading]")
    await reading.getByText(/Authored File and current Cross LOCK recovered/).waitFor()
    await reading.getByText(/8 filed ROOMING thresholds/).waitFor()
    const sweep = netting.locator("[data-en-netting-sweep-input]")
    await sweep.waitFor()

    const packet = () => hook.evaluate(node => {
      const app = window.liveSocket.owner(node).getHook(node).appliance
      return {
        turn: app.context.standing.turn,
        lock: app.context.restep.token,
        registration: app.docenting.furnishing.netting.grounding_registration
      }
    })

    const a = await packet()
    await netting.locator("[data-en-netting-chart]").selectOption("B")
    await reading.getByText(/Held crossing.* · B/).waitFor()
    const b = await packet()
    assert.equal(a.registration.elected_cross.reference, b.registration.elected_cross.reference)
    assert.equal(a.registration.grounding.occurrence, b.registration.grounding.occurrence)
    assert.equal(a.registration.elected_cross.turn, 0)
    assert.deepEqual(a.registration.elected_cross.corners, b.registration.elected_cross.inverse_corners)
    assert.equal(a.registration.disposition.locative_detent, null)
    assert.equal(b.registration.disposition.appointed_netting, null)
    assert.equal(b.lock, lock)
    assert.equal(b.turn, 0)

    await netting.locator("[data-en-netting-chart]").selectOption("A")
    await reading.getByText(/Held crossing.* · A/).waitFor()
    assert.deepEqual(await packet(), a)
    if (!pointer) {
      await netting.locator("[data-en-netting-chart]").selectOption("B")
      await reading.getByText(/Held crossing.* · B/).waitFor()
    }
    await sweep.press("ArrowRight")
    assert.equal((await packet()).registration.disposition.appointed_netting, null)
    if (pointer) {
      await sweep.scrollIntoViewIfNeeded()
      const bounds = await sweep.boundingBox()
      const y = bounds.y + bounds.height / 2
      await page.mouse.move(bounds.x + 7, y)
      await page.mouse.down()
      await page.mouse.move(bounds.x + bounds.width - 7, y, {steps: 8})
    } else {
      await sweep.press("End")
    }
    await netting.locator("[data-en-netting-status]").getByText(/PRETEND Detent · last edge cleared/).waitFor()
    if (pointer) await page.mouse.up()
    const after = await packet()
    const receipt = after.registration.disposition.appointed_netting
    assert.equal(receipt.identity.turn, 0)
    assert.equal(receipt.identity.file, a.registration.elected_cross.file.file)
    assert.equal(receipt.native.roomings.length, 8)
    assert.equal(after.lock, lock)
    assert.equal(after.turn, 0)
    await netting.locator("[data-en-netting-chart]").selectOption("B")
    await reading.getByText(/Held crossing.* · B/).waitFor()
    assert.deepEqual((await packet()).registration.disposition.appointed_netting, receipt)
    await netting.locator("[data-en-netting-release]").click()
    await netting.locator("[data-en-netting-status]").getByText(/Returned/).waitFor()
    await netting.locator("[data-en-netting-hold]").click()
    await reading.getByText(/Appointed PRETEND Netting/).waitFor()
    assert.deepEqual((await packet()).registration.disposition.appointed_netting, receipt)
    await sweep.press("End")
    await reading.getByText(/Appointed PRETEND Netting/).waitFor()
    assert.doesNotMatch(await netting.locator("[data-en-netting-status]").textContent(), /last edge cleared/)
    const refusal = await native("at-rest-observationary-regard", {
      action: "regard", source: "foreign", reference: "stale", chart: "A", move: "center", table: 0
    })
    assert.match(refusal.refusal, /signed NINTH|held signed Crossing/)
    await page.reload()
    await page.locator("#steward-authenticated").waitFor({state: "attached"})
    await aperture.waitFor()
    await open(page.locator("#at-rest-things"))
    await page.locator('#at-rest-thing-list [data-thing="ninth-perch"]').click()
    await aperture.and(page.locator('[data-selected="ninth-perch"]')).waitFor()
    await open(page.locator("#at-rest-understage"))
    await control("ask").click()
    await control("yes").click()
    await open(netting)
    await netting.locator("[data-en-netting-target]").selectOption("crossing")
    await netting.locator("[data-en-netting-hold]").click()
    await reading.getByText(/Appointed PRETEND Netting/).waitFor()
    assert.deepEqual((await packet()).registration.disposition.appointed_netting, receipt)
    return after.registration
  } finally {
    await page.close()
  }
}

try {
  const [a, b] = [await read(profiles[0], true), await read(profiles[1], false)]
  assert.notEqual(a.grounding.owner_scope, b.grounding.owner_scope)
  assert.notEqual(a.elected_cross.file.file, b.elected_cross.file.file)
  console.log("CR-218 · two recognized owners, appointed finite PRETEND Detent, durable readback, LOCK and TURN retained")
} finally {
  await browser.close()
}
