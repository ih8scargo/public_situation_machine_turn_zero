import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {randomUUID} from "node:crypto"

const url = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const database = process.env.PSM_DEV_DATABASE
assert.equal(url, "http://127.0.0.1:4369/machine/at-rest")
assert.equal(database, "psm_thirtieth_gobbs_cr219_candidate")
assert.match(build, /^[a-f0-9]{40}$/)

const password = "fixture-only-" + randomUUID()
const profiles = Array.from({length: 2}, () => "cr219-" + randomUUID().slice(0, 12))
const output = execFileSync("mix", ["run", "-e", `
  alias PublicSituationMachineTurnZero.{Grounding, Repo}
  alias PublicSituationMachineTurnZero.Architecture.{CardMotor, InauguralComingAboard, ResponsiveApproach}
  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

  database = System.fetch_env!("PSM_DEV_DATABASE")
  ^database = Repo.config()[:database]
  password = System.fetch_env!("PSM_CR219_PASSWORD")

  for name <- Jason.decode!(System.fetch_env!("PSM_CR219_PROFILES")) do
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

  IO.puts("CR-219 disposable owners prepared")
`], {env: {...process.env, PSM_COMPOSITION_FIXTURE_DB: database,
  PSM_CR219_PROFILES: JSON.stringify(profiles), PSM_CR219_PASSWORD: password},
  encoding: "utf8"})
assert.match(output, /CR-219 disposable owners prepared/)

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})

async function open(details) {
  if (!await details.evaluate(node => node.open)) await details.locator(":scope > summary").click()
}

async function read(profile) {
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
    const purchasing = furnishing.locator("[data-en-purchasing]")
    await open(purchasing)
    const detail = purchasing.locator("[data-en-purchasing-reading]")
    await detail.getByText(/Prepared carried SEVENTH CENTER/).waitFor()
    await detail.getByText(/Appointed NEAR 45°/).waitFor()
    await detail.getByText(/Operative FIFTH and actual Purchasing election HELD/).waitFor()

    const select = purchasing.locator("[data-en-purchasing-chart]")
    const current = () => hook.evaluate(node => {
      const app = window.liveSocket.owner(node).getHook(node).appliance
      const furnishing = app.docenting.furnishing
      const chart = furnishing.element("purchasing-chart").value
      return {
        shaped: furnishing.reading.purchasing_surfacing.charts[chart].involuming,
        lock: app.context.restep.token,
        turn: app.context.standing.turn
      }
    })
    const a = await current()
    await purchasing.locator("[data-en-purchasing-relation]").selectOption("1")
    assert.deepEqual(await current(), a)
    await select.selectOption("B")
    const b = await current()
    assert.notDeepEqual(a.shaped.prepared.ordered_four, b.shaped.prepared.ordered_four)
    assert.deepEqual(a.shaped.scope, b.shaped.scope)
    assert.equal(a.shaped.file.file, b.shaped.file.file)
    assert.ok(Math.abs(a.shaped.elevations.resolved.elevation - b.shaped.elevations.resolved.elevation) < 1e-9)
    assert.equal(a.shaped.prepared.active_fifth, null)
    assert.equal(a.shaped.wrist.installed_seat_to_wrist, null)
    assert.equal(b.lock, lock)
    assert.equal(b.turn, 0)
    await select.selectOption("A")
    assert.deepEqual(await current(), a)
    return a.shaped
  } finally {
    await page.close()
  }
}

try {
  const a = await read(profiles[0])
  const b = await read(profiles[1])
  assert.notEqual(a.scope.owner_scope, b.scope.owner_scope)
  assert.notEqual(a.file.file, b.file.file)
  assert.deepEqual(a.prepared.ordered_four, b.prepared.ordered_four)
  console.log(JSON.stringify({
    witness: "CR-219 · two authenticated owners, paired source rays and exact reciprocal Return",
    resolved: a.elevations.resolved.elevation,
    pretend: a.elevations.pretend.elevation,
    resolvedFinite: a.elevations.resolved.cut?.finite ?? false,
    pretendFinite: a.elevations.pretend.cut?.finite ?? false
  }))
} finally {
  await browser.close()
}
