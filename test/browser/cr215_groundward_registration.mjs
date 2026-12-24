import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {randomUUID} from "node:crypto"

const url = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const database = process.env.PSM_DEV_DATABASE
assert.equal(url, "http://127.0.0.1:4366/machine/at-rest")
assert.equal(database, "psm_thirtieth_gobbs_cr215_candidate")
assert.match(build, /^[a-f0-9]{40}$/)

const password = "fixture-only-" + randomUUID()
const profiles = Array.from({length: 2}, () => "cr215-" + randomUUID().slice(0, 12))
const output = execFileSync("mix", ["run", "-e", `
  alias PublicSituationMachineTurnZero.{Grounding, Repo}
  alias PublicSituationMachineTurnZero.Architecture.{CardMotor, InauguralComingAboard, ResponsiveApproach}
  alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile

  database = System.fetch_env!("PSM_DEV_DATABASE")
  ^database = Repo.config()[:database]
  password = System.fetch_env!("PSM_CR215_PASSWORD")

  for name <- Jason.decode!(System.fetch_env!("PSM_CR215_PROFILES")) do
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

  IO.puts("CR-215 disposable owners prepared")
`], {env: {...process.env, PSM_COMPOSITION_FIXTURE_DB: database,
  PSM_CR215_PROFILES: JSON.stringify(profiles), PSM_CR215_PASSWORD: password},
  encoding: "utf8"})
assert.match(output, /CR-215 disposable owners prepared/)

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})

async function open(details) {
  if (!await details.evaluate(node => node.open)) await details.locator(":scope > summary").press("Enter")
}

async function read(profile) {
  const page = await browser.newPage({viewport: {width: 1280, height: 920}})
  try {
    await page.goto(url)
    const aperture = page.locator(".phx-connected #at-rest-aperture[data-renderer=three]")
    await aperture.waitFor()
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)

    const credentials = page.locator("#steward-profile")
    await open(credentials)
    await credentials.locator('[name="profile[name]"]').fill(profile)
    await credentials.locator('[name="profile[password]"]').fill(password)
    await credentials.locator('[value="return"]').press("Enter")
    await page.locator("#steward-authenticated").waitFor({state: "attached"})
    await open(page.locator("#at-rest-things"))
    await page.locator('#at-rest-thing-list [data-thing="ninth-perch"]').press("Enter")
    await aperture.and(page.locator('[data-selected="ninth-perch"]')).waitFor()
    const panel = page.locator("#at-rest-conjoint")
    await open(panel)
    const tuple = panel.locator("[data-conjoint-tupleship]")
    await open(tuple)

    async function plane(chart) {
      await panel.and(page.locator(`[data-chart="${chart}"]`)).waitFor()
      await tuple.locator("[data-tuple-plane]").selectOption("grounded-HERE")
      await tuple.locator('[data-tuple-action="plane-register"]').press("Enter")
      const detail = tuple.locator("[data-tuple-plane-detail]")
      await detail.waitFor()
      const {grounding} = JSON.parse(await detail.textContent())
      assert.equal(grounding.chart, chart)
      assert.equal(grounding.turn, 0)
      assert.equal(grounding.there, null)
      assert.equal(grounding.physical_folder_point, null)
      assert.equal(grounding.files.prepared.status, "registered")
      assert.equal(grounding.files.acquired, null)
      return grounding
    }

    const a = await plane("A")
    await panel.locator('[data-conjoint-action="B"]').press("Enter")
    const b = await plane("B")
    assert.equal(a.owner_scope, b.owner_scope)
    assert.equal(a.folder, b.folder)
    assert.equal(a.occurrence, b.occurrence)
    assert.deepEqual(a.grounded_here.center, [3, 0, -3])
    assert.deepEqual(a.grounded_here.corners, b.grounded_here.inverse_corners)
    assert.deepEqual(a.files.prepared, b.files.prepared)
    await panel.locator('[data-conjoint-action="A"]').press("Enter")
    assert.deepEqual(await plane("A"), a)
    return a
  } finally {
    await page.close()
  }
}

try {
  const [a, b] = await Promise.all(profiles.map(read))
  assert.notEqual(a.owner_scope, b.owner_scope)
  assert.notEqual(a.folder, b.folder)
  assert.notEqual(a.files.prepared.file, b.files.prepared.file)
  assert.deepEqual(a.grounded_here, b.grounded_here)
  console.log("CR-215 · two recognized owners × two charts · ordinary native plane consumer · exact A Return")
} finally {
  await browser.close()
}
