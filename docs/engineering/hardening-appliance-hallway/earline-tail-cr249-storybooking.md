# CR-249 B04 supplement · Tail B · original authored fixture and runner recovery

[Human supplement](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/186ca599038c817e3835c469c7eac0dc85f9169e/docs/correspondencing/cr249-supplement-b04-banked-turn-two-cob-registrationings-restepping-framing-all-six-2026-12-25.md) · [Actual Tail B supplement receipt](https://github.com/ih8scargo/public_situation_machine_turn_zero/issues/37#issuecomment-8060741393) · [Exact B04 bank](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/46b0b80aa76c957d2caa5cd6ca4ff27cff3887a4/docs/correspondencing/medium-banked-registrationings-register.md#b04) · [Original Tail B Worked](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/0a79e42005f6bb55a1c21251ba61a1f450cd17b6/docs/engineering/hardening-appliance-hallway/earline-tail-cr231-worked.md) · [Original complete evidence](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/0a79e42005f6bb55a1c21251ba61a1f450cd17b6/docs/engineering/hardening-appliance-hallway/earline-tail-cr231-evidence.json)

## For Gobbs and Inspectioning-er

The exact B04 entering executable is `3234c7f8ad6012915c246bba82ed4807001d9bc2` under held seal `e32c96be632d159d311bfaf251d8aeb4250f02dd`. There are two fixture scopes. The standalone native `ticket.exs` ran in its own isolated database and verified ZERO→ONE once for two owners under explicit synthetic prerequisites, including ordered signed prepared/acquired corners, authorization and consumed-ticket refusal. The independently started browser fixture used its own database and Cabinet. Its stock fixture seeder itself ran a qualified ZERO→ONE for each persistent supplying profile before Chromium opened at ONE. The ordinary runner then used those same browser-fixture accounts to save ONE, POOF toward TWO, save TWO, elect the receiver/PINNING ticket, Return and re-LOCK the same Tongue and saved pin. There is a continuous seeded ONE→ordinary TWO progression inside each browser fixture account. The standalone ZERO→ONE receipts cannot be joined to the separate browser receipts. No cross-fixture or same-File identity is inferred from equal prepared Road digests.

The two ordinary sessions started B→A and A→B respectively, with the deliberate eligible sweep issued in signed A in each. Each reached TWO once, preserved all four armed corner correspondences in the acquired readback and refused a duplicate at TWO. A separate authenticated reload of each browser-fixture account returned its exact acquired TURN TWO, authored revision, material, pocket, Road and saved frame/election/head/pin/predecessor record. The consumed live LOCK/token and pending state were nil. I verified that the two original local reload rows match the published `entering.ordinarySyntheticJoinedTongueAndRooming.exactAcquiredReload` rows exactly.

The generated browser seeder is byte-identical to the pinned stock fixture after the isolated database literal substitution in the original launcher. It prepares the two browser owners before login. The four recovered original scripts follow verbatim. Their absolute paths refer to the original disposable Cloud workspace. They are evidence of what ran. Reuse for new candidates requires a new explicitly disposable isolation scope and matching build identity. The generated profiles, databases, runtime secrets and session files stay private. The original [pinned stock seeder](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/3234c7f8ad6012915c246bba82ed4807001d9bc2/test/browser/cr222_staged_harbor_fixture.exs) and [exact ordinary launcher](https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/3234c7f8ad6012915c246bba82ed4807001d9bc2/scripts/thirtieth-at-rest.exs) are the code dependencies.

This is exact source/evidence recovery. On `85ea81a7`, my separate authenticated Harbor replay again produced supplying ONE, receiving ZERO, unavailable approaching TWO and exact signed Return. This Harbor result does not replace B04. An eligible current-generation ordinary TWO and full six-cell owner-local COB Framing remain to be replayed on their precise furnished source.

## Original recovered runners

### ticket.exs

SHA-256 `3aedb7b0a4404994943b85cd877024e7035f62dc240ef40db1c13fd4f60dbb16`.

```elixir
alias PublicSituationMachineTurnZero.Repo
candidate = "3234c7f8ad6012915c246bba82ed4807001d9bc2"
{head, 0} = System.cmd("git", ["rev-parse", "HEAD"])
^candidate = String.trim(head)

app = :public_situation_machine_turn_zero
database = System.fetch_env!("PSM_TEST_DATABASE")
true = String.starts_with?(database, "psm_thirtieth_restep_earline_cr231_ticket")
System.put_env("PSM_DEV_DATABASE", database)
System.put_env("PSM_COMPOSITION_FIXTURE_DB", database)
Application.put_env(app, :dev_routes, true)
Application.put_env(app, Repo, Keyword.put(Application.fetch_env!(app, Repo), :pool, DBConnection.ConnectionPool))
Application.put_env(app, :private_machine,
  database: database,
  build: candidate,
  presentation: "thirtieth-at-rest",
  constitutional_shell: true,
  constitutional_succession: true,
  two_zero_localities: true,
  encompassing_cards: true,
  synthetic_restep: true,
  fixture_extents: 2
)
Logger.configure(level: :warning)
{:ok, _} = Application.ensure_all_started(app)
^database = Repo.config()[:database]

# Isolated accounts using the existing synthetic real acquisition prerequisite.
alias PublicSituationMachineTurnZero.{Grounding, Repo}

alias PublicSituationMachineTurnZero.Architecture.{
  AtRestRestep,
  InauguralComingAboard,
  TheatreStanding
}

"psm_thirtieth_restep_earline_cr231_ticket" = database = Repo.config()[:database]
^database = System.fetch_env!("PSM_DEV_DATABASE")
true = AtRestRestep.synthetic?()
System.put_env("PSM_COMPOSITION_FIXTURE_DB", database)
Code.require_file("test/browser/appliance_observationing_harbor_fixture.exs")
alias CR058HarborFixture, as: Fixture

holding = "personal"
cards = fn profile -> Grounding.diorama_standing(profile.token).cards end

expected = fn profile ->
  {:ok, state} = Grounding.read(profile.token)
  [state["scope"], state["revision"], state["cardMotor"]["sequence"]]
end

prepare = fn profile, text ->
  native = cards.(profile)
  candidate = InauguralComingAboard.successor_candidate(native)

  {:ok, lock} =
    InauguralComingAboard.successor_prospect(
      native,
      Map.merge(candidate, %{"address" => [0, 0], "placement" => "from-within"})
    )

  {:ok, _} =
    Fixture.event(profile.token, "inaugural_successor", %{
      "lock" => lock,
      "face" => "A",
      "expected_sequence" => native["sequence"],
      "expected_holding" => holding
    })

  {:ok, _, file} =
    Grounding.ordinary_resources(profile.token, holding, ["garden"], "garden-notes", 0)

  {:ok, _} =
    Fixture.event(profile.token, "ordinary_text", %{
      "turn" => "0",
      "text" => text,
      "draft_source" => %{"path" => ["garden"], "descriptor" => file}
    })
end

operate = fn profile, operation, params ->
  {:ok, read} = Grounding.rooming_fashion(profile.token, holding, "read", nil)

  fields = %{
    "action" => operation,
    "frame" => read["frame"]["identity"],
    "expected" => read["revision"]
  }

  Grounding.rooming_operation(profile.token, :ft, holding, nil, Map.merge(fields, params))
end

save = fn profile ->
  for locality <- ~w(one two) do
    {:ok, read} = Grounding.rooming_fashion(profile.token, holding, "read", nil)

    {:ok, _} =
      operate.(profile, "save", %{"locality" => locality, "digest" => read["stringRevision"]})
  end
end

checks =
  for rank <- 1..2 do
    owner = Fixture.profile()
    {:ok, _} = prepare.(owner, "CR-229 independently authenticated qualified fixture")
    {:ok, _} = AtRestRestep.regard(owner.token, cards.(owner), holding, 9)
    save.(owner)
    {:ok, read} = Grounding.rooming_fashion(owner.token, holding, "read", nil)
    {:ok, staged} =
      operate.(owner, "pending", %{"locality" => "two", "draft" => read["record"]["two"]["id"]})
    pending = staged["record"]["pending"]
    {:error,wrong_receiver} = operate.(owner,"elect",%{
      "pending"=>pending["id"],"receiver"=>read["frame"]["one"]["source"]
    })
    {:ok, elected} = operate.(owner, "elect", %{
      "pending" => pending["id"], "receiver" => pending["preparedReceiver"]
    })

    election=elected["record"]["election"]
    confirm=%{"election"=>election["id"],"receiver"=>election["receiver"],"pin"=>election["pinReference"]}
    {:error,physical_hold}=operate.(owner,"confirm",confirm)
    true=String.contains?(physical_hold,"both physical XT PINNINGS")
    {:error,wrong_pin}=operate.(owner,"confirm",Map.put(confirm,"pin","expired-fixture-pin"))
    {:error,premature}=operate.(owner,"unbutton",%{})
    true=String.contains?(premature,"premature")
    true=pending["headComputation"]["comparisonReceipt"]===election["tailComputation"]["headComparison"]
    true=pending["headComputation"]["comparisonReceipt"]!==election["tailComputation"]["comparisonReceipt"]
    nil=election["materialConfirmation"]
    nil=election["tailComputation"]["materialTailReceipt"]
    %{cards: before_cards}=Grounding.diorama_standing(owner.token)
    nil=TheatreStanding.current_turn(before_cards)

    {:ok, lock} = AtRestRestep.lock(owner.token, cards.(owner), holding)
    before = AtRestRestep.read(cards.(owner), holding, lock)
    %{prepared: prepared, elected_line: elected, acquired: nil} = before
    true = elected.charts === prepared.signed_corners
    true = elected.road === prepared.reservation["registration"]
    input = %{"token" => lock.token, "face" => "A", "from" => [300,0], "toward" => [300,54]}
    {:error, reciprocal} =
      AtRestRestep.sweep(owner.token, cards.(owner), holding, lock, %{input | "face" => "B"})
    {:ok, _} = AtRestRestep.sweep(owner.token, cards.(owner), holding, lock, input)
    %{elected_line: nil, acquired: acquired} = AtRestRestep.read(cards.(owner), holding, nil)
    %{turn: 1, signed_corners: acquired_corners, draft_revision: term} = acquired
    true = acquired_corners === elected.charts
    true = term === elected.draft_revision
    true = acquired.saved_rooming["pending"] === pending["id"]
    true = acquired.saved_rooming["election"] === election["id"]
    true = acquired.saved_rooming["pin"] === election["pinReference"]
    {:error,next_phase_refusal}=operate.(owner,"confirm",confirm)
    true=String.contains?(next_phase_refusal,"Refused substituted Pocketing")
    {:error, stale} = AtRestRestep.sweep(owner.token, cards.(owner), holding, lock, input)
    true = AtRestRestep.read(cards.(owner), holding, nil).acquired === acquired
    %{
      independent_owner: rank,
      signed_prepared_to_acquired: true,
      turn: [0, 1],
      road: acquired.reservation["registration"],
      pending: pending["id"],
      receipt_material: acquired.material,
      exact_same_term: true,
      reciprocal_face_refusal: reciprocal,
      replay_refusal: stale,
      repeat_kept_exact_receipt: true,
      exact_receiver_ticket: Map.take(acquired.saved_rooming,~w(frame pending election pin head receiver address authoredRevision predecessor)),
      current_confirmation_hold: physical_hold,wrong_receiver: wrong_receiver,
      stale_pin_refusal: wrong_pin,premature_unbutton: premature,post_receipt_confirmation_refusal: next_phase_refusal
    }
  end

true = Enum.uniq_by(checks, & &1.pending) |> length() == 2
File.write!(System.fetch_env!("PSM_CR231_TICKET_OUTPUT"),
  Jason.encode!(%{candidate: candidate, nonproduction: true, native_sweep: checks}, pretty: true) <> "\n")
```

### ticket-browser-server.sh

SHA-256 `1bb53d7449d1d5158786cade937ce4943e2a204cea626c388e6e4119e08e1128`.

```bash
#!/bin/bash
set -e
source /workspace/.psm-runtime/activate.sh
export MIX_ENV=dev
export PSM_DEV_DATABASE=psm_thirtieth_restep_gobbs_bars_yt_earline231_ticket_browser
export PSM_GROUNDWARD_CABINET_ROOT=/workspace/tb231-work/ticket-browser-cabinet
export PSM_HERE_FIXTURE=/workspace/tb231-work/ticket-browser-here.json
export PSM_CR224_FIXTURE_FILE=/workspace/tb231-work/ticket-browser-fixture.json
export PSM_CR222_FIXTURE_FILE="$PSM_CR224_FIXTURE_FILE"
export PSM_THIRTIETH_PORT=4375 PSM_CONSTITUTIONAL_SHELL=1 PSM_CONSTITUTIONAL_SUCCESSION=1
export PSM_TWO_ZERO_LOCALITIES=1 PSM_THIRTIETH_FIXTURE_EXTENTS=2 PSM_THIRTIETH_SYNTHETIC_RESTEP=1
export PSM_APPLIANCE_SECRET="$(openssl rand -base64 64)"
export TAILWIND_PATH=/workspace/.psm-runtime/tailwindcss-linux-x64-4.3.0
mix ecto.create
mix ecto.migrate
sed 's/"psm_thirtieth_restep_cr222"/"psm_thirtieth_restep_gobbs_bars_yt_earline231_ticket_browser"/' test/browser/cr222_staged_harbor_fixture.exs   > /workspace/tb231-work/ticket-browser-fixture.exs
mix run --no-start --no-halt -r scripts/thirtieth-at-rest.exs /workspace/tb231-work/ticket-browser-fixture.exs
```

### ticket-browser.mjs

SHA-256 `344272d48dcd4ef02d79476a383eaa6e877da678c407b210eefde72b82821b14`.

```javascript
import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const pairs = JSON.parse(await readFile(process.env.PSM_CR222_FIXTURE_FILE, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:4375\/machine\/at-rest$/)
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
  const room = page.locator("#at-rest-rooming-fashion")
  const ui = name=>room.locator('[data-rooming-fashion="'+name+'"]')
  const roomState=()=>page.locator("#at-rest-hook").evaluate(el=>{
    const app=window.liveSocket.owner(el).getHook(el).appliance
    return {record:app.roomingFashion.reading,token:app.context.restep.token,turn:app.context.standing.turn}
  })
  let continuation
  try {
    await room.waitFor({state:"visible",timeout:5000})
    await open("#at-rest-rooming-fashion")
    await ui("two").waitFor({state:"visible",timeout:5000})
    await ui("one").click({timeout:5500})
    await ui("save").click({timeout:5500})
    const status=room.locator("[data-rooming-fashion-status]")
    await status.getByText(/Locality ONE saved/).waitFor({timeout:5500})
    await ui("poof").click({timeout:5500})
    await ui("save").click({timeout:5500})
    await status.getByText(/Locality TWO saved/).waitFor({timeout:5500})
    await ui("pending").locator("xpath=ancestor::details[1]").locator(":scope > summary").click()
    await ui("pending").click({timeout:5500})
    await ui("elect").click({timeout:5500})
    await page.waitForFunction(()=> {
      const el=document.querySelector("#at-rest-hook")
      return window.liveSocket.owner(el).getHook(el).appliance.roomingFashion.reading?.record.election
    },{},{timeout:5500})
    const current=await roomState()
    continuation={status:await status.textContent(),exactPreparedPin:current.record.record.election.pinReference!==null,
      roomTurn:current.record.frame.antecedent.turn,roomPockets:[current.record.frame.one.source,current.record.frame.two.source],
      sameLockedToken:current.token===locked.context.restep.token}
    await ui("return").click()
    await native("material-unlock")
    const updated=await native("material-lock")
    continuation.relocked=!!updated.context.restep.token
    continuation.sameTongue=JSON.stringify(updated.context.restep.elected_line?.tongue)===JSON.stringify(preparedTongue)
    continuation.savedPinMatched=updated.context.restep.pending_buttoning?.pin===current.record.record.election.pinReference
    continuation.pendingReceiver=updated.context.restep.pending_buttoning?.receiver??null
    continuation.preparedRoad=updated.context.restep.elected_line?.road??null
    if(continuation.relocked && continuation.sameTongue && continuation.savedPinMatched) {
      const nextSweep={token:updated.context.restep.token,face:"A",from:[300,0],toward:[300,54]}
      const result=await native("restep-sweep",nextSweep)
      continuation.deliberateSweep={turn:result.context.standing.turn,refusal:result.refusal??null,
        exactSameCorners:JSON.stringify(result.context.restep.acquired?.signed_corners)===JSON.stringify(updated.context.restep.elected_line.charts)}
      if(result.context.standing.turn===2) {
        assert.equal(continuation.deliberateSweep.exactSameCorners,true)
        const replay=await native("restep-sweep",nextSweep)
        assert.ok(replay.refusal)
        assert.equal(replay.context.standing.turn,2)
        continuation.deliberateSweep.replayRefused=true
      }
    }
  } catch(error) {
    const status=await room.locator("[data-rooming-fashion-status]").textContent()
    const current=await roomState()
    continuation={status,statusCode:error.name,visible:await room.isVisible(),
      oneEnabled:await ui("one").isEnabled(),twoEnabled:await ui("two").isEnabled(),
      readingAvailable:!!current.record,sameLockedToken:current.token===locked.context.restep.token,turn:current.turn}
    if(await room.getAttribute("open")!==null) await ui("return").click()
  }
  const cancelled=await native("material-unlock")
  assert.equal(cancelled.context.restep.token,null)
  assert.ok([1,2].includes(cancelled.context.standing.turn))
  evidence.push({charts:results,preparedChart:preparedTongue.chart,continuation,turn:cancelled.context.standing.turn})
  await context.close()
}
try {
  await check(pairs[0].teacher,["B","A"])
  await check(pairs[1].teacher,["A","B"])
  console.log(JSON.stringify({build,evidence}))
} finally {await browser.close()}
```

### reload-ticket.mjs

SHA-256 `c7f0ef3053b7e946559e5baf40f2235fd5d33a76b3a1f82378b613d05796415c`.

```javascript
import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"
import {chromium} from "/opt/codex/cua_node/lib/node_modules/playwright/index.mjs"
const fixture=JSON.parse(await readFile("/workspace/tb231-work/ticket-browser-fixture.json","utf8"))
const browser=await chromium.launch({executablePath:"/usr/bin/chromium",args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
const result=[]
try {
  for(const {teacher} of fixture){
    const page=await browser.newPage({viewport:{width:1280,height:920}})
    try{
      await page.goto("http://127.0.0.1:4375/machine/at-rest")
      const profile=page.locator(".phx-connected #steward-profile")
      await profile.locator(":scope > summary").click()
      await profile.locator("#profile_name").fill(teacher)
      await profile.locator("#profile_password").fill("synthetic-private-passphrase")
      await profile.locator('[name="profile[action]"][value="return"]').click()
      const read=async()=>{
        await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
        assert.equal(await page.locator("#at-rest").getAttribute("data-build"),"3234c7f8ad6012915c246bba82ed4807001d9bc2")
        return page.locator("#at-rest-hook").evaluate(el=>{
          const app=window.liveSocket.owner(el).getHook(el).appliance
          return {turn:app.context.standing.turn,acquired:app.context.restep.acquired,
            pending:app.context.restep.pending_buttoning,token:app.context.restep.token}
        })
      }
      const before=await read()
      assert.equal(before.turn,2)
      assert.equal(before.acquired.turn,2)
      assert.ok(before.acquired.saved_rooming.pin)
      assert.ok(before.acquired.saved_rooming.election)
      await page.reload()
      assert.deepEqual(await read(),before)
      result.push({turn:before.turn,exactAfterReload:true,
        pending:before.pending, token:before.token,
        acquired:{revision:before.acquired.draft_revision,material:before.acquired.material,
          pocket:before.acquired.pocket,road:before.acquired.reservation.registration,
          ticket:before.acquired.saved_rooming}})
    }finally{await page.close()}
  }
  console.log(JSON.stringify(result))
}finally{await browser.close()}
```
