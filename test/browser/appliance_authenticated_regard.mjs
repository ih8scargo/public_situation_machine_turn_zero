import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {writeFile} from "node:fs/promises"
import {randomUUID} from "node:crypto"

const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
assert.equal(entrance, "http://127.0.0.1:14556/machine/at-rest")
assert.equal(process.env.PSM_DEV_DATABASE, "psm_thirtieth_gobbs_auth")
assert.match(build, /^[a-f0-9]{40}$/)
const name = "synthetic-" + randomUUID().slice(0, 12)
const password = "fixture-only-" + randomUUID()
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})

function delegatedMachineFixture(step) {
  execFileSync("mix", ["run", "-e", `
    alias PublicSituationMachineTurnZero.{Grounding, Repo}
    alias PublicSituationMachineTurnZero.Architecture.{CardMotor, InauguralComingAboard, ResponsiveApproach}
    alias PublicSituationMachineTurnZero.Grounding.{CoStewardingProfile, Standing}
    import Ecto.Query

    owner =
      case System.fetch_env!("PSM_AUTH_FIXTURE_STEP") do
        "locative" -> Repo.one!(from row in Standing, order_by: [desc: row.updated_at], limit: 1, select: row.id)
        "advance" ->
          {:ok, token} = CoStewardingProfile.authenticate(
            System.fetch_env!("PSM_AUTH_FIXTURE_NAME"),
            System.fetch_env!("PSM_AUTH_FIXTURE_PASSWORD"),
            preserve_standing: true
          )
          token
      end

    command = fn op, data ->
      {:ok, _} = Grounding.card_event(owner, :ft, op, data, CardMotor.initial())
    end

    if System.fetch_env!("PSM_AUTH_FIXTURE_STEP") == "locative" do
      door = InauguralComingAboard.prepared()
      [first | _] = InauguralComingAboard.pockets(door)
      {:ok, lock} = InauguralComingAboard.prospect(door, first["key"], [0, 0], ResponsiveApproach.initial())
      command.("inaugural_within", %{"direction" => 1})
      command.("inaugural_rooming", %{"door" => door})
      command.("inaugural_confirm", %{"lock" => lock})
    end

    {:ok, _, file} = Grounding.ordinary_resources(owner, "personal", ["garden"], "garden-notes", 0)
    text = if System.fetch_env!("PSM_AUTH_FIXTURE_STEP") == "locative",
      do: "Auth antecedent fixture", else: "Independently advanced draft fixture"
    command.("ordinary_text", %{"text" => text, "turn" => "0",
      "draft_source" => %{"path" => ["garden"], "descriptor" => file}})
  `], {env: {...process.env, PSM_COMPOSITION_FIXTURE_DB: process.env.PSM_DEV_DATABASE,
    PSM_AUTH_FIXTURE_STEP: step, PSM_AUTH_FIXTURE_NAME: name, PSM_AUTH_FIXTURE_PASSWORD: password},
    stdio: ["ignore", "pipe", "pipe"]})
}

async function connect() {
  const page = await browser.newPage({viewport: {width: 1280, height: 920}})
  await page.goto(entrance)
  await page.locator(".phx-connected #at-rest-aperture[data-renderer=three]").waitFor()
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
  return page
}

async function credentials(page, action) {
  const surface = page.locator("#steward-profile")
  if (!await surface.evaluate(el => el.open)) await surface.locator(":scope > summary").press("Enter")
  await surface.locator('[name="profile[name]"]').fill(name)
  await surface.locator('[name="profile[password]"]').fill(password)
  await surface.locator('[value="' + action + '"]').press("Enter")
  await page.locator(".phx-connected #at-rest-aperture[data-renderer=three]").waitFor()
  await page.locator("#steward-authenticated").waitFor({state: "attached"})
}

async function conjoint(page) {
  await page.locator("#at-rest-things > summary").press("Enter")
  await page.locator('#at-rest-thing-list [data-thing="ninth-perch"]').press("Enter")
  await page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
  await page.locator("#at-rest-conjoint > summary").press("Enter")
  await page.locator('#at-rest-conjoint[data-chart="A"]').waitFor()
}

const act = (page, name) => page.locator('#at-rest-conjoint [data-conjoint-action="' + name + '"]').press("Enter")
const pose = page => page.locator("#at-rest-aperture").getAttribute("data-view")
const status = page => page.locator("#at-rest-conjoint [data-conjoint-status]")
const read = page => page.locator("#at-rest-hook").evaluate(node => {
  const app = window.liveSocket.owner(node).getHook(node).appliance
  return {standing: app.context.standing, receipt: app.context.native_iii.receipt}
})

try {
  const first = await connect()
  await first.locator("#at-rest-native-iii > summary").press("Enter")
  await first.locator('#at-rest-native-iii [data-native-iii="touch"]').press("Enter")
  await first.locator('#at-rest-native-iii[data-phase="seated"]').waitFor()
  delegatedMachineFixture("locative")
  await first.reload()
  await first.locator(".phx-connected #at-rest-aperture[data-renderer=three]").waitFor()
  await credentials(first, "appoint")
  await conjoint(first)
  await act(first, "B")
  await first.locator('#at-rest-conjoint[data-chart="B"]').waitFor()
  const beforePivot = await pose(first)
  await first.locator("#at-rest-canvas").press("ArrowRight")
  await first.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view !== prior, beforePivot)
  const retained = {pose: await pose(first), ...(await read(first))}
  await act(first, "remember-regard")
  await status(first).getByText(/retained under the authenticated Groundward Holding/).waitFor()
  await first.close()

  delegatedMachineFixture("advance")
  const second = await connect()
  await credentials(second, "return")
  await conjoint(second)
  const machine = await read(second)
  assert.equal(machine.standing.sequence, retained.standing.sequence)
  assert.equal(await second.locator("#at-rest-native-string").inputValue(), "Independently advanced draft fixture")
  assert.deepEqual(machine.receipt, retained.receipt)
  await act(second, "recover-regard")
  await status(second).getByText(/Retained View B.*current String has advanced/).waitFor()
  assert.equal(await pose(second), retained.pose)
  assert.deepEqual(await read(second), machine)
  assert.ok(await second.locator("#at-rest-conjoint > summary").evaluate(el => el === document.activeElement))

  const profile = second.locator("#steward-profile")
  if (!await profile.evaluate(el => el.open)) await profile.locator(":scope > summary").press("Enter")
  await profile.locator('[value="relinquish"]').press("Enter")
  await second.locator("#steward-authenticated").waitFor({state: "detached"})
  await second.close()
  const third = await connect()
  await credentials(third, "return")
  await conjoint(third)
  const afterRelinquish = await read(third)
  await act(third, "recover-regard")
  await status(third).getByText(/Retained View B/).waitFor()
  assert.equal(await pose(third), retained.pose)
  assert.deepEqual(await read(third), afterRelinquish)
  assert.equal(afterRelinquish.standing.turn, 0)

  const evidence = JSON.stringify({build, entrance, fixture: "isolated",
    disconnect: true, explicitRelinquishment: true, authenticatedFormerView: true,
    laterAuthorizedDraft: true, antecedentSequence: retained.standing.sequence,
    laterSequence: machine.standing.sequence, differentDraftAtSameLocativeSequence: true, materialTurnHeld: true}, null, 2) + "\n"
  if (process.env.PSM_AUTH_EVIDENCE) await writeFile(process.env.PSM_AUTH_EVIDENCE, evidence)
  process.stdout.write(evidence)
} finally {
  await browser.close()
}
