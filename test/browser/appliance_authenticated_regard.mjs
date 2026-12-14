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
const practice = process.env.PSM_TOY_BOX_PRACTICE === "1"
const lawfulInscriptioning = process.env.PSM_LAWFUL_INSCRIPTIONING === "1"
const width = Number(process.env.PSM_VIEWPORT_WIDTH || 1280)
const height = Number(process.env.PSM_VIEWPORT_HEIGHT || 920)
const hasTouch = process.env.PSM_TOY_TOUCH === "1"
const press = node => hasTouch ? node.tap() : node.press("Enter")
const agentName = name + "-agent"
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

function agentFixture(grant) {
  const variables = {
    ...process.env, PSM_COMPOSITION_FIXTURE_DB: process.env.PSM_DEV_DATABASE,
    PSM_AUTH_FIXTURE_AGENT: agentName, PSM_AUTH_FIXTURE_PASSWORD: password,
    PSM_AUTH_FIXTURE_GRANT: JSON.stringify(grant || {})
  }
  execFileSync("mix", ["run", "-e", `
    alias PublicSituationMachineTurnZero.Grounding
    alias PublicSituationMachineTurnZero.Grounding.CoStewardingProfile
    grant = Jason.decode!(System.fetch_env!("PSM_AUTH_FIXTURE_GRANT"))
    name = System.fetch_env!("PSM_AUTH_FIXTURE_AGENT")
    password = System.fetch_env!("PSM_AUTH_FIXTURE_PASSWORD")
    if grant == %{} do
      owner = Ecto.UUID.generate()
      {:ok, _} = Grounding.open_personal(owner, :ft)
      {:ok, _} = CoStewardingProfile.claim(owner, name, password, preserve_standing: true)
    else
      {:ok, entrance} = CoStewardingProfile.authenticate(name, password, preserve_standing: true)
      command = %{"grant" => grant["receipt"], "expected" => 0, "text" => "Authenticated agent fixture"}
      {:ok, saved} = Grounding.rooming_agent_draft(
        entrance, grant["custodian"], grant["holding"], grant["rooming"], command)
      true = saved["author"] == grant["author"] and saved["custodian"] == grant["custodian"]
    end
  `], {env: variables, stdio: ["ignore", "pipe", "pipe"]})
}

async function connect() {
  const page = await browser.newPage({viewport: {width, height}, hasTouch})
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
  await selectThing(page, "ninth-perch")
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

async function ordinaryGalleryAndDraft(page) {
  const canvas = page.locator("#at-rest-canvas")
  const native = page.locator("#at-rest-native-iii")
  const action = value => native.locator('[data-native-iii="' + value + '"]')
  await canvas.evaluate(el => el.scrollIntoView({block: "center"}))
  const winding = await canvas.evaluate(el => {
    const box = el.getBoundingClientRect()
    for (let index = 0; index < 12; index++) {
      const angle = index * Math.PI / 6
      const x = box.x + box.width * (.5 + .18 * Math.cos(angle))
      const y = box.y + box.height * (.5 + .18 * Math.sin(angle))
      if (document.elementFromPoint(x,y) === el)
        return {angle, x: box.x, y: box.y, width: box.width, height: box.height}
    }
    return null
  })
  assert.ok(winding)
  const touch = hasTouch ? await page.context().newCDPSession(page) : null
  for (let index = 0; index <= 26; index++) {
    const angle = winding.angle + index * Math.PI * 1.75 / 26
    const x = winding.x + winding.width * (.5 + .18 * Math.cos(angle))
    const y = winding.y + winding.height * (.5 + .18 * Math.sin(angle))
    if (touch) await touch.send("Input.dispatchTouchEvent", {
      type: index === 0 ? "touchStart" : "touchMove", touchPoints: [{x,y}]
    })
    else {
      await page.mouse.move(x,y)
      if (index === 0) await page.mouse.down()
    }
  }
  if (touch) await touch.send("Input.dispatchTouchEvent", {type: "touchEnd", touchPoints: []})
  else await page.mouse.up()

  await page.locator('#at-rest-native-iii[data-phase="within"]').waitFor()
  await native.locator('[data-native-door="ROOMING/02"]').press("Enter")
  await page.locator('#at-rest-aperture[data-selected="ROOMING/02"]').waitFor()
  await action("door").press("Enter")
  await page.locator("#at-rest-native-status").getByText(/no directed receiver/).waitFor()
  await native.locator('[data-native-door="ROOMING/01"]').press("Enter")
  await page.locator('#at-rest-aperture[data-selected="ROOMING/01"]').waitFor()
  await press(action("door"))
  await page.locator('#at-rest-native-iii[data-phase="rooming"]').waitFor()
  await press(action("default-lock"))
  await native.and(page.locator('[data-here-open="true"]')).waitFor()
  await press(action("confirm"))
  const nativeStatus = page.locator("#at-rest-native-status")
  try {
    await nativeStatus.getByText(/Pocketing 1 confirmed/).waitFor()
  } catch (error) {
    throw new Error(await nativeStatus.textContent(), {cause: error})
  }
  assert.ok((await read(page)).receipt)

  await selectThing(page, "ninth-perch")
  await page.locator("#at-rest-groundward-open").press("Enter")
  const cabinet = page.locator("#at-rest-groundward")
  await cabinet.getByRole("button", {name: "Garden Situationing", exact: true}).press("Enter")
  await cabinet.getByRole("button", {name: "Garden Notes", exact: true}).press("Enter")
  await cabinet.locator('[data-id="garden-notes"][aria-pressed="true"]').waitFor()
  await cabinet.and(page.locator(":not([aria-busy])")).waitFor()
  const use = page.locator("#at-rest-groundward-use")
  await use.waitFor()
  await press(use)
  try {
    await cabinet.waitFor({state:"hidden"})
  } catch (error) {
    throw new Error(await cabinet.innerText(), {cause: error})
  }

  const architecture = page.locator("#at-rest-architecture")
  const arch = (type,value) => architecture.locator('[data-architecture="' + type + '"]' +
    (value ? '[data-value="' + value + '"]' : "")).filter({visible:true})
  await architecture.locator(":scope > summary").press("Enter")
  await arch("open","framing").press("Enter")
  await arch("framing-panel","stringing").press("Enter")
  await page.locator("#at-rest-draft-edit").press("Enter")
  await page.locator("#at-rest-native-string").fill("Auth antecedent fixture")
  await page.locator("#at-rest-draft-editor-return").press("Enter")
  await arch("stringing-save").press("Enter")
  await page.waitForFunction(() => {
    const reading = JSON.parse(document.querySelector("#at-rest-aperture").dataset.architectureReading || "null")
    return reading?.material?.draft === "Auth antecedent fixture" && reading.material?.draft_source?.id === "garden-notes"
  })
  await arch("return").press("Enter")
}

async function selectThing(page, id) {
  const things = page.locator("#at-rest-things")
  if (!await things.evaluate(el => el.open)) await things.locator(":scope > summary").press("Enter")
  await page.locator('#at-rest-thing-list [data-thing="' + id + '"]').press("Enter")
  await page.locator('#at-rest-aperture[data-selected="' + id + '"]').waitFor()
}

async function tampingPractice(page) {
  await selectThing(page, "pointingable")
  const tamping = page.locator("#at-rest-tamping")
  const action = value => tamping.locator('[data-tamping="' + value + '"]')
  const entering = await pose(page)
  await press(tamping.locator(":scope > summary"))
  await press(action("elect"))
  await tamping.and(page.locator('[data-position="square"]')).waitFor()
  await press(action("away"))
  await tamping.and(page.locator('[data-position="tamp"]')).waitFor()
  await press(action("chart"))
  await tamping.and(page.locator('[data-chart="B"]')).waitFor()
  await press(action("toward"))
  await tamping.and(page.locator('[data-position="square"]')).waitFor()
  await press(action("return"))
  await tamping.locator("#at-rest-tamping-status").getByText(/entering reliable-center Regard/).waitFor()
  await page.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view === prior, entering)
}

async function inspectLawfulLocalities(page) {
  const panel = page.locator("#at-rest-conjoint")
  const source = panel.locator("[data-conjoint-localities]")
  const reading = source.locator("[data-locality-witness]")
  const file = source.locator("[data-locality-binding]")
  const send = payload => page.locator("#at-rest-hook").evaluate((element, payload) => {
    const app = window.liveSocket.owner(element).getHook(element).appliance
    return new Promise(resolve => app.hook.pushEvent("at-rest-conjoint", {
      action: "inscriptioning", revision: app.root.dataset.build, source: app.context.selected.source,
      scope: app.context.scope, receiver_revision: app.context.receiver_revision,
      geometry_revision: app.context.geometry_revision, token: app.conjointRegard.token, ...payload
    }, resolve))
  }, payload)
  const exactEntry = await panel.locator("[data-conjoint-status]").isVisible()
  assert.equal(exactEntry, true)
  const standing = await read(page)
  const aPose = await pose(page)
  await press(source.locator(":scope > summary"))
  await file.getByText(/View A.*personal\/garden.*Garden Notes/).waitFor()
  const a = await send({})
  assert.ok(a.localities.binding.file.revision)
  assert.match((await send({token: "stale"})).refusal, /same signed NINTH/)
  assert.match((await send({source: "foreign"})).refusal, /current signed NINTH/)

  for (const [id, witness] of [["here", /CI-002/], ["seat", /intentional/],
    ["near", /prepared authenticated purchase/i], ["crossing", /prepared authenticated purchase/i], ["slate", /TAMPING:/],
    ["gallery", /Locative LOCK/], ["there", /BY ONE EXTENT.*35\.264389683/]]) {
    await press(source.locator(`[data-locality-id="${id}"]`))
    await reading.getByText(witness).waitFor()
  }

  const discussion = source.locator("[data-locality-discussion]")
  await discussion.getByText(/Working Inscriptioning.*THREE EXTENTS/).waitFor()
  await press(source.locator('[data-locality-id="seat"]'))
  await discussion.getByText(/Working Inscriptioning.*SITS FROM ONE UP TO THREE/).waitFor()

  const optics = panel.locator("[data-conjoint-zero]")
  await press(optics.locator(":scope > summary"))
  const opticalOrigins = optics.locator("[data-conjoint-optical-origins]")
  await opticalOrigins.getByText(/Shared offset 0\.63 \/ 0\.63.*2 UP and 2 forward at 45°/).waitFor()
  await opticalOrigins.getByText(/45° PRETEND.*35\.264389683° Resolutioned SEVENTH/).waitFor()
  await press(optics.locator(":scope > summary"))

  const stringing = panel.locator("[data-conjoint-string]")
  await press(stringing.locator(":scope > summary"))
  const authored = stringing.locator("[data-conjoint-fashioning]")
  await authored.getByText(/Authored Garden Notes.*Pocketing/).waitFor()
  await authored.getByText(/Actual PINNING remains HELD/).waitFor()
  await press(stringing.locator(":scope > summary"))

  const cages = source.locator("[data-native-cages]")
  await press(cages.locator(":scope > summary"))
  assert.deepEqual(await cages.locator("[data-cage-id]").allTextContents(), [
    "17 · O · SITUATION", "18 · N · SITUATION", "19 · M · MACHINE"
  ])
  const take = cages.locator('[data-cage-id="inscription-letter-18"]')
  await press(take)
  const cageWitness = cages.locator("[data-native-cage-witness]")
  await cageWitness.getByText(/N · SITUATION.*View A/).waitFor()
  await page.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view !== prior, aPose)
  await press(cages.locator('[data-cage-step="1"]'))
  await cageWitness.getByText(/M · MACHINE/).waitFor()
  await press(cages.locator('[data-cage-step="-1"]'))
  await cageWitness.getByText(/N · SITUATION/).waitFor()
  await press(cages.locator(":scope > summary"))
  await page.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view === prior, aPose)
  await act(page, "B")
  await file.getByText(/View B.*personal\/garden.*Garden Notes/).waitFor()
  const b = await send({})
  const reciprocal = await page.locator("#at-rest-hook").evaluate(element => {
    const app = window.liveSocket.owner(element).getHook(element).appliance
    const from = app.conjointRegard.fromA
    return {entered: from && {...from, center: from.center.toArray()}, view: app.aperture.dataset.view}
  })
  assert.deepEqual(reciprocal.entered?.center, JSON.parse(aPose).center)
  assert.deepEqual(a.localities.binding, b.localities.binding)
  assert.deepEqual(a.localities.three.distances, b.localities.three.distances)
  assert.notDeepEqual(a.localities.three.point, b.localities.three.point)
  assert.equal(b.localities.three.one_extent, null)
  const succession = a.localities.succession
  assert.equal(succession.here_half + succession.across_half, succession.extent)
  assert.deepEqual(succession.offices.map(office => office.id), ["zero", "one", "two", "three", "wall", "ninth", "table"])
  assert.deepEqual(b.localities.succession.offices.map(office => office.source),
    succession.offices.map(office => office.source))
  assert.notDeepEqual(b.localities.succession.offices[0].signed, succession.offices[0].signed)
  const embodied = source.locator("[data-locality-succession]")
  await press(embodied.locator(":scope > summary"))
  await embodied.getByText(/0\.5 TOWARD HERE.*0\.5 OVER ACROSS/).waitFor()
  await embodied.getByText(/UP FOUR extents FROM HERE.*TOWARD FOUR extents/).waitFor()
  assert.deepEqual(await embodied.locator("[data-succession-office]").evaluateAll(items =>
    items.map(item => item.dataset.successionOffice)), succession.offices.map(office => office.id))
  assert.deepEqual(a.cages.map(cage => [cage.id, cage.interval, cage.transverse_offset]),
    b.cages.map(cage => [cage.id, cage.interval, cage.transverse_offset]))
  await act(page, "A")
  await file.getByText(/View A.*Garden Notes/).waitFor()
  try {
    await page.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view === prior, aPose,
      {timeout: 4000})
  } catch (error) {
    throw new Error(JSON.stringify({aPose, actual: await pose(page), reciprocal}), {cause: error})
  }
  assert.deepEqual(await read(page), standing)
  await press(source.locator(":scope > summary"))
  return {
    extent: succession.extent, halfExtents: [succession.here_half, succession.across_half],
    viewA: succession.offices, viewB: b.localities.succession.offices,
    sameAuthorizedFile: true, staleAndForeignReadsRefused: true,
    reciprocalExactReturn: true, unchangedStanding: true, turn: standing.standing.turn,
    workingInscriptioningAtNativeCue: true, conjointOpticalOriginsRead: true,
    boundAuthoredFashioningRead: true, prospectivePinningHeld: true
  }
}

async function toyPractice(page) {
  const panel = page.locator("[data-conjoint-toy]")
  const action = name => panel.locator('[data-conjoint-toy-action="' + name + '"]')
  const state = await read(page)
  const entry = await pose(page)
  const step = payload => page.locator("#at-rest-hook").evaluate((element, payload) => {
    const app = window.liveSocket.owner(element).getHook(element).appliance
    return new Promise(resolve => app.hook.pushEvent("at-rest-toy-practice", {
      revision: app.root.dataset.build, source: app.context.selected.source,
      scope: app.context.scope, receiver_revision: app.context.receiver_revision,
      geometry_revision: app.context.geometry_revision, token: app.conjointRegard.toyToken, ...payload
    }, resolve))
  }, payload)
  const status = panel.locator("[data-conjoint-toy-status]")
  await press(panel.locator(":scope > summary"))
  await press(action("elect"))
  await status.getByText(/mounted near Square/).waitFor()
  assert.match((await step({action:"near",step:0,token:"superseded"})).refusal,/exact entering NINTH/)
  assert.equal(await action("crossing").isDisabled(), true)
  assert.match((await step({action:"crossing",step:0})).refusal,/unavailable/)
  assert.match((await step({action:"near",step:2})).refusal,/standing changed/)
  assert.match((await step({action:"near",step:0,point:[100,100,100]})).refusal,/registered near Square/)
  assert.match((await step({action:"near",step:0,scope:"wrong"})).refusal,/exact signed NINTH/)
  await press(action("near"))
  await status.getByText(/Near Square comparison retained/).waitFor()
  await press(action("crossing"))
  await status.getByText(/no Confirmationing/).waitFor()
  assert.deepEqual(await read(page),state)
  await press(action("return"))
  await status.getByText(/retained standing is unchanged/).waitFor()
  await page.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view === prior, entry)
  await press(action("elect"))
  await status.getByText(/mounted near Square/).waitFor()
  await press(action("near"))
  await status.getByText(/Near Square comparison retained/).waitFor()
  await press(action("crossing"))
  await status.getByText(/no Confirmationing/).waitFor()
  await press(action("slate"))
  await page.locator("#at-rest-draft-editor-return").waitFor()
  await page.locator("#at-rest-draft-editor-return").press("Enter")
  assert.deepEqual(await read(page),state)
}

try {
  const first = await connect()
  await first.locator("#at-rest-native-iii > summary").press("Enter")
  await first.locator('#at-rest-native-iii [data-native-iii="touch"]').press("Enter")
  await first.locator('#at-rest-native-iii[data-phase="seated"]').waitFor()
  if (practice) await ordinaryGalleryAndDraft(first)
  else delegatedMachineFixture("locative")
  agentFixture()
  await first.reload()
  await first.locator(".phx-connected #at-rest-aperture[data-renderer=three]").waitFor()
  await credentials(first, "appoint")
  await conjoint(first)
  if (practice) {
    await toyPractice(first)
    await tampingPractice(first)
    await conjoint(first)
  }
  if (lawfulInscriptioning) {
    const embodied = await inspectLawfulLocalities(first)
    if (process.env.PSM_EMBODIED_EVIDENCE) {
      await writeFile(process.env.PSM_EMBODIED_EVIDENCE, JSON.stringify({
        build, entrance, fixture: "isolated", viewport: [width, height], touch: hasTouch,
        ordinaryGalleryLockAndTamping: practice, twoPurchasesAndSlate: practice, ...embodied
      }, null, 2) + "\n")
    }
  }
  const fashion = first.locator("#at-rest-rooming-fashion")
  await fashion.locator(":scope > summary").press("Enter")
  await fashion.getByText(/ready for the current String/).waitFor()
  const form = fashion.locator("#at-rest-rooming-agent-appointment")
  await fashion.getByText("Appoint a ROOMING draft author", {exact: true}).press("Enter")
  await form.locator('[name="agent[name]"]').fill(agentName)
  await form.locator("button[type=submit]").press("Enter")
  const result = fashion.locator("#at-rest-rooming-agent-result")
  await result.getByText(/Draft appointment/).waitFor()
  const match = (await result.textContent()).match(
    /Draft appointment · (\S+) · ROOMING (\S+) · author (\S+) · custodian (\S+) · receipt (\S+)\./)
  assert.ok(match)
  const [, holding, rooming, author, custodian, receipt] = match
  assert.notEqual(author, custodian)
  await fashion.locator('[data-rooming-fashion="return"]').press("Enter")
  await act(first, "B")
  await first.locator('#at-rest-conjoint[data-chart="B"]').waitFor()
  const beforePivot = await pose(first)
  await first.locator("#at-rest-canvas").press("ArrowRight")
  await first.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view !== prior, beforePivot)
  const retained = {pose: await pose(first), ...(await read(first))}
  await act(first, "remember-regard")
  await status(first).getByText(/retained under the authenticated Groundward Holding/).waitFor()
  await first.close()

  agentFixture({holding, rooming, author, custodian, receipt})
  delegatedMachineFixture("advance")
  const second = await connect()
  await credentials(second, "return")
  await conjoint(second)
  const machine = await read(second)
  assert.equal(machine.standing.sequence, retained.standing.sequence)
  assert.deepEqual(machine.receipt, retained.receipt)
  await act(second, "recover-regard")
  await status(second).getByText(/Retained View B.*current String has advanced/).waitFor()
  await second.locator("[data-conjoint-agent-drafts]").getByText("Authenticated agent fixture", {exact: true}).waitFor()
  await second.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view === prior, retained.pose)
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
  await third.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view === prior, retained.pose)
  assert.deepEqual(await read(third), afterRelinquish)
  assert.equal(afterRelinquish.standing.turn, 0)

  const evidence = JSON.stringify({build, entrance, fixture: "isolated", viewport: [width, height], touch: hasTouch, twoPurchasesAndSlate: practice, ordinaryGalleryLockAndTamping: practice,
    disconnect: true, explicitRelinquishment: true, authenticatedFormerView: true,
    lawfulInscriptioning, laterAuthorizedDraft: true, scopedAgentDraft: true, distinctAuthorAndCustodian: true, antecedentSequence: retained.standing.sequence,
    laterSequence: machine.standing.sequence, differentDraftAtSameLocativeSequence: true, materialTurnHeld: true}, null, 2) + "\n"
  if (process.env.PSM_AUTH_EVIDENCE) await writeFile(process.env.PSM_AUTH_EVIDENCE, evidence)
  process.stdout.write(evidence)
} finally {
  await browser.close()
}
