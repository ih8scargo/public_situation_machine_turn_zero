import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {writeFile} from "node:fs/promises"

const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
assert.equal(entrance, "http://127.0.0.1:14549/machine/at-rest")
assert.equal(process.env.PSM_DEV_DATABASE, "psm_thirtieth_closing_preview")
assert.match(build, /^[a-f0-9]{40}$/)
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})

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
    path = ["garden", "plans"]
    {:ok, _, file} = Grounding.ordinary_resources(owner, "personal", path, "garden-log", 0)
    command.("ordinary_text", %{"text" => "Closing browser witness", "turn" => "0",
      "draft_source" => %{"path" => path, "descriptor" => file}})
  `], {env: {...process.env, PSM_COMPOSITION_FIXTURE_DB: process.env.PSM_DEV_DATABASE},
    stdio: ["ignore", "pipe", "pipe"]})
}

const result = []
const percentile = (samples, p) => [...samples].sort((a,b) => a-b)[Math.ceil(samples.length*p)-1]

try {
  for (const [width,height,touch] of [[1280,920,false],[390,844,true],[844,390,true]]) {
    const page = await browser.newPage({viewport:{width,height},hasTouch:touch})
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    const id = name => page.locator("#at-rest-" + name)
    const wait = () => page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
    const enter = node => touch ? node.tap() : node.press("Enter")
    const pick = async item => {
      if (!await id("things").evaluate(node => node.open))
        await id("things").locator(":scope > summary").press("Enter")
      await id("thing-list").locator(`[data-thing="${item}"]`).press("Enter")
      await page.locator(`#at-rest-aperture[data-selected="${item}"]`).waitFor()
    }
    const pose = () => id("aperture").evaluate(node => JSON.parse(node.dataset.view))
    const state = () => id("hook").evaluate(node => {
      const app = window.liveSocket.owner(node).getHook(node).appliance
      return {standing:app.context.standing, receiver:app.context.receiver_revision}
    })
    const timings = () => id("hook").evaluate(async node => {
      const app = window.liveSocket.owner(node).getHook(node).appliance
      const measure = async request => {
        const from = performance.now()
        const response = await new Promise(resolve => app.sendPreference("at-rest-conjoint", {
          source: app.context.selected.source, revision: app.root.dataset.build, ...request
        }, resolve))
        const duration = performance.now() - from
        return {response, bytes:new TextEncoder().encode(JSON.stringify(response)).byteLength, duration}
      }
      const cold = await measure({action:"elect"})
      const token = cold.response.token
      const firstB = await measure({action:"B",token,reference:cold.response.reference})
      const full = [], warm = []
      for (let index=0;index<10;index++) {
        const chart = index % 2 === 0 ? "A" : "B"
        const first = chart === "A" ? cold : firstB
        const warmRead = await measure({action:chart,token,reference:first.response.reference})
        const fullRead = await measure({action:chart,token})
        warm.push({bytes:warmRead.bytes, duration:warmRead.duration, reuse:warmRead.response.reuse,
          equal:JSON.stringify({...first.response.reading,...warmRead.response.reading}) ===
            JSON.stringify(fullRead.response.reading)})
        full.push({bytes:fullRead.bytes, duration:fullRead.duration})
      }
      const refused = await measure({action:"B",token:"foreign",reference:firstB.response.reference})
      const returned = await measure({action:"return",token})
      return {cold:cold.bytes, firstB:firstB.bytes, crossedReused:firstB.response.reuse,
        full,warm,refusal:refused.response.refusal,returned:returned.response.returned}
    })

    assert.equal((await page.goto(entrance)).status(),200)
    await wait()
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"),build)
    await id("native-iii").locator(":scope > summary").press("Enter")
    await id("native-iii").locator('[data-native-iii="touch"]').press("Enter")
    await page.locator('#at-rest-native-iii[data-phase="seated"]').waitFor()
    seed()
    await page.reload()
    await wait()
    await id("native-iii").locator(":scope > summary").press("Enter")
    const regard = id("native-iii").locator('[data-native-iii="regard-rooming"]')
    const back = id("native-iii").locator('[data-native-iii="back-gallery"]')
    const rooms = []
    for (let room = 1; room <= 8; room++) {
      const address = `ROOMING/0${room}`
      await pick(address)
      const original = await pose()
      const standing = await state()
      await enter(regard)
      await id("native-status").getByText(`FROM WITHIN ${address}`,{exact:false}).waitFor()
      await page.waitForFunction(initial =>
        document.querySelector("#at-rest-aperture").dataset.view !== JSON.stringify(initial), original)
      if (room === 1) {
        await id("things").locator(":scope > summary").press("Enter")
        await id("thing-list").locator('[data-thing="ROOMING/02"]').press("Enter")
        await id("native-status").getByText(/Return to the Gallery first|Return to the Gallery before/).waitFor()
        assert.equal(await id("aperture").getAttribute("data-selected"),address)
      }
      await enter(back)
      await page.waitForFunction(initial =>
        document.querySelector("#at-rest-aperture").dataset.view === JSON.stringify(initial), original)
      assert.deepEqual(await state(),standing)
      assert.equal(await regard.evaluate(node => document.activeElement === node),true)
      rooms.push(address)
    }
    await pick("bodily-cob")
    await id("native-basis").locator(":scope > summary").press("Enter")
    await id("native-basis-status").getByText(/View A/).waitFor()
    await id("forbearing").locator(":scope > summary").press("Enter")
    const inscription = (await id("forbearing").locator("blockquote p").allTextContents())
      .map(line => line.trim())
    assert.deepEqual(inscription,[
      "THIS ONE ROUNDABOUT GALLERY STANDING UP FROM HERE",
      "FOR THIS ONE CONSTITUTIONING HUMAN'S REGARDING FROM HERE",
      "THROUGHBY PRESENTING ITS TRANSVERSE BEARING",
      "FORBEARING TOWARD THIS ONE CONSTITUTIONING HUMAN REGARDING FROM HERE OVER ACROSS TOWARD THERE."
    ])
    await pick("ninth-perch")

    const comparative = await timings()
    assert.equal(comparative.crossedReused,false)
    assert.ok(comparative.warm.every(item => item.reuse && item.equal))
    assert.ok(comparative.warm.every((item,index) => item.bytes < comparative.full[index].bytes))
    assert.match(comparative.refusal,/current View A/)
    assert.equal(comparative.returned,true)

    const browse = async () => {
      await id("groundward-open").press("Enter")
      for (const item of ["garden", "plans", "garden-log"])
        await id("groundward-entries").locator(`[data-id="${item}"]`).press("Enter")
      await id("groundward-entries").locator('[data-id="garden-log"][aria-pressed="true"]').waitFor()
    }

    await browse()
    await id("groundward-filing").locator(":scope > summary").press("Enter")
    await enter(id("groundward-appoint"))
    await id("groundward-status").getByText(/TWO Lanterning Bugs appointed/).waitFor()
    const before = await state()
    await enter(id("groundward-prepare"))
    await id("groundward-status").getByText(/Prospective Pocketing Folder/).waitFor()
    assert.equal(await id("groundward-entries").getByRole("button",{name:"Pocketing 1",exact:true}).count(),0)
    await enter(id("groundward-confirm"))
    await id("groundward-status").getByText(/inaugural File File filed/).waitFor()
    assert.equal(await id("groundward-preview").textContent(),"Closing browser witness")
    assert.equal(await id("groundward-folder").textContent(),"Pocketing 1")
    assert.deepEqual(await state(),before)
    await page.reload()
    await wait()
    await pick("ninth-perch")
    await browse()
    await id("groundward-entries").getByRole("button",{name:"Pocketing 1",exact:true}).press("Enter")
    await id("groundward-entries").getByRole("button",{name:"Inaugural File File",exact:true}).press("Enter")
    await id("groundward-preview").getByText("Closing browser witness").waitFor()
    assert.deepEqual(errors,[])

    const metric = items => ({
      bytes:percentile(items.map(item=>item.bytes),.5),
      median_ms:percentile(items.map(item=>item.duration),.5),
      p95_ms:percentile(items.map(item=>item.duration),.95)
    })
    result.push({viewport:[width,height],touch,cold:comparative.cold,first_b:comparative.firstB,
      full:metric(comparative.full),reference:metric(comparative.warm),sample_count:10,
      exact_reconstruction:true,crossed_reference_received_full:true,foreign_session_refused:true,
      exact_rooming_returns:rooms,forbearing_exact:true,recursive_file_reloaded:true})
    await page.close()
  }
} finally {
  await browser.close()
}
const evidence = JSON.stringify({build,entrance,result},null,2) + "\n"
if (process.env.PSM_CLOSING_EVIDENCE) await writeFile(process.env.PSM_CLOSING_EVIDENCE,evidence)
process.stdout.write(evidence)
