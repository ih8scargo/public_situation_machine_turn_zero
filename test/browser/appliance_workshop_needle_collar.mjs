import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {writeFile} from "node:fs/promises"

const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
assert.equal(entrance, "http://127.0.0.1:14550/machine/at-rest")
assert.equal(process.env.PSM_DEV_DATABASE, "psm_thirtieth_gobbs_workshop")
assert.match(build, /^[a-f0-9]{40}$/)
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})

function seed() {
  execFileSync("mix", ["run", "-e", `
    alias PublicSituationMachineTurnZero.{Grounding, Repo}
    alias PublicSituationMachineTurnZero.Architecture.{CardMotor, InauguralComingAboard, ResponsiveApproach}
    alias PublicSituationMachineTurnZero.Grounding.Standing
    import Ecto.Query
    owner = Repo.one(from row in Standing, order_by: [desc: row.updated_at], limit: 1, select: row.id)
    command = fn op, data ->
      {:ok, _} = Grounding.card_event(owner, :ft, op, data, CardMotor.initial())
    end
    door = InauguralComingAboard.prepared()
    [first | _] = InauguralComingAboard.pockets(door)
    {:ok, prospect} = InauguralComingAboard.prospect(door, first["key"], [0, 0], ResponsiveApproach.initial())
    command.("inaugural_within", %{"direction" => 1})
    command.("inaugural_rooming", %{"door" => door})
    command.("inaugural_confirm", %{"lock" => prospect})
    {:ok, _, file} = Grounding.ordinary_resources(owner, "personal", ["garden"], "garden-notes", 0)
    command.("ordinary_text", %{"text" => "First framed witness", "turn" => "0",
      "draft_source" => %{"path" => ["garden"], "descriptor" => file}})
  `], {env:{...process.env, PSM_COMPOSITION_FIXTURE_DB:process.env.PSM_DEV_DATABASE},stdio:["ignore","pipe","pipe"]})
}

const cases = []
try {
  for (const [width,height,touch] of [[1280,920,false],[390,844,true],[844,390,true]]) {
    if (process.env.PSM_VIEWPORT_WIDTH && Number(process.env.PSM_VIEWPORT_WIDTH) !== width) continue
    const page = await browser.newPage({viewport:{width,height},hasTouch:touch})
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    const id = name => page.locator("#at-rest-" + name)
    const wait = () => page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
    const press = node => touch ? node.tap() : node.press("Enter")
    const fashion = id("rooming-fashion")
    const summary = fashion.locator(":scope > summary")
    const action = name => fashion.locator(`[data-rooming-fashion="${name}"]`)
    const status = fashion.locator("[data-rooming-fashion-status]")
    const saved = fashion.locator("[data-rooming-fashion-saved]")
    const readState = () => id("hook").evaluate(node => {
      const app = window.liveSocket.owner(node).getHook(node).appliance
      return {pose:app.aperture.dataset.view, room:app.roomingFashion.reading,
        standing:app.context.standing, native:app.context.native_iii.receipt}
    })
    const select = async name => {
      if (!await id("things").evaluate(node => node.open))
        await id("things").locator(":scope > summary").press("Enter")
      await id("thing-list").locator(`[data-thing="${name}"]`).press("Enter")
      await page.locator(`#at-rest-aperture[data-selected="${name}"]`).waitFor()
    }
    const waitPose = value => page.waitForFunction(value =>
      document.querySelector("#at-rest-aperture").dataset.view === value, value)

    assert.equal((await page.goto(entrance)).status(),200)
    await wait()
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"),build)
    await id("native-iii").locator(":scope > summary").press("Enter")
    await id("native-iii").locator('[data-native-iii="touch"]').press("Enter")
    await page.locator('#at-rest-native-iii[data-phase="seated"]').waitFor()
    seed()
    await page.reload()
    await wait()
    await select("ninth-perch")

    const initial = await readState()
    await press(summary)
    await status.getByText(/ready for the current String/).waitFor()
    assert.ok(await action("poof").isDisabled())
    await press(action("save"))
    await saved.getByText("First framed witness",{exact:true}).waitFor()
    assert.equal((await readState()).room.record.pending,null)
    await id("canvas").press("ArrowRight")
    await page.waitForFunction(prior =>
      document.querySelector("#at-rest-aperture").dataset.view !== prior,initial.pose)
    await press(action("poof"))
    await status.getByText(/THIS ONE LITTLE POCKETING POOFING NEEDLE THING/).waitFor()
    assert.deepEqual((await readState()).native,initial.native)

    await id("groundward-open").press("Enter")
    for (const item of ["garden","plans","garden-log"])
      await id("groundward-entries").locator(`[data-id="${item}"]`).press("Enter")
    await id("groundward-entries").locator('[data-id="garden-log"][aria-pressed="true"]').waitFor()
    await id("groundward-use").press("Enter")
    await id("groundward").waitFor({state:"hidden"})

    const architecture = id("architecture")
    if (!await architecture.evaluate(node => node.open))
      await architecture.locator(":scope > summary").press("Enter")
    const arch = (office, value) => architecture.locator(
      `[data-architecture="${office}"]${value ? `[data-value="${value}"]` : ""}`).filter({visible:true})
    await arch("open","framing").press("Enter")
    await page.waitForFunction(() => JSON.parse(
      document.querySelector("#at-rest-aperture").dataset.architectureReading || "null")?.section === "diorama")
    await arch("framing-panel","stringing").press("Enter")
    await id("native-string-source").getByText(/Garden/).waitFor()
    await id("signed-editor-link").press("Enter")
    await id("native-string").fill("Second framed witness")
    await id("draft-editor-return").press("Enter")
    await arch("stringing-save").press("Enter")
    await page.waitForFunction(() => JSON.parse(
      document.querySelector("#at-rest-aperture").dataset.architectureReading || "null")?.material?.draft === "Second framed witness")
    await arch("return").press("Enter")
    await status.getByText(/ready for the current String/).waitFor()
    await press(action("save"))
    await saved.getByText("Second framed witness",{exact:true}).waitFor()
    assert.equal((await readState()).room.record.one.authored.descriptor.id,"garden-notes")
    assert.equal((await readState()).room.record.two.authored.descriptor.id,"garden-log")
    assert.equal((await readState()).room.frame.two.constituted,null)

    await fashion.getByText("Particular Pocketing",{exact:true}).press("Enter")
    await press(action("pending"))
    await status.getByText(/PENDING UN-BUTTONING appointed at locality TWO/).waitFor()
    await press(action("elect"))
    await status.getByText(/elected for separate Confirmationing/).waitFor()
    const elected = await readState()
    await press(action("confirm"))
    await status.getByText(/Consequential Confirmationing is HELD/).waitFor()
    assert.deepEqual((await readState()).standing,elected.standing)
    assert.equal((await readState()).room.projectioning.secondMaterialConfirmation,null)

    await fashion.getByText("Gallery Road, Standing and Correspondencing",{exact:true}).press("Enter")
    await press(action("rooming"))
    const correspondence = fashion.locator("[data-rooming-fashion-correspondence]")
    await correspondence.getByText(/THIS ONE ROOMING.*ONE and TWO/).waitFor()
    await press(action("pocketing"))
    await correspondence.getByText(/THIS ONE POCKETING WITHIN THIS ONE ROOMING/).waitFor()
    assert.match(await fashion.locator("[data-rooming-fashion-road]").textContent(),/^THIS ONE LONGHOUSE GALLERY ROAD STANDING UP FROM HERE/)
    await press(action("return"))
    await waitPose(initial.pose)
    assert.ok(await summary.evaluate(node => document.activeElement === node))

    await page.reload()
    await wait()
    await select("ninth-perch")
    await press(summary)
    await saved.getByText("Second framed witness",{exact:true}).waitFor()
    const restored = await readState()
    assert.deepEqual(restored.room.record,elected.room.record)
    assert.deepEqual(restored.native,initial.native)
    assert.equal(restored.standing.turn,0)
    await press(action("return"))

    const conjoint = id("conjoint")
    await press(conjoint.locator(":scope > summary"))
    await conjoint.and(page.locator('[data-chart="A"]')).waitFor()
    const needle = conjoint.locator("[data-conjoint-needle]")
    await press(needle.locator(":scope > summary"))
    await needle.getByText(/Posterior-aligned upper-face sleeve 0.213073/).waitFor()
    await needle.getByText(/Sacral-aligned upper-face sleeve 0.254018/).waitFor()
    assert.deepEqual(errors,[])
    cases.push({viewport:[width,height],touch,localities:["one","two"],sources:["garden-notes","garden-log"],
      replayedAfterReload:true,exactReturn:true,pocketingConfirmationHeld:true,
      correspondence:["rooming","constituted-pocketing"],finiteCandidates:[0.213072758,0.254017716]})
    await page.close()
  }
} finally {
  await browser.close()
}

const evidence = JSON.stringify({build,entrance,cases},null,2) + "\n"
if (process.env.PSM_WORKSHOP_EVIDENCE) await writeFile(process.env.PSM_WORKSHOP_EVIDENCE,evidence)
process.stdout.write(evidence)
