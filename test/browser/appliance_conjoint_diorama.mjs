import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4402/machine/at-rest"
const build = process.env.THIRTIETH_EXPECT_BUILD
const signedFixture = process.env.PSM_CONJOINT_SIGNED_FIXTURE === "1"
assert.match(build, /^[a-f0-9]{40}$/)

// Only the named disposable database can receive these two synthetic PRETEND TURNs.
function seedFixture() {
  const fixtures = {
    "http://127.0.0.1:14548/machine/at-rest": ["psm_thirtieth_conjoint_diorama", "5446"],
    "http://127.0.0.1:14549/machine/at-rest": ["psm_thirtieth_closing_preview", "5432"]
  }
  assert.deepEqual([process.env.PSM_DEV_DATABASE, process.env.PGPORT],fixtures[entrance])
  const owner = execFileSync("psql", ["-h", "127.0.0.1", "-p", process.env.PGPORT, "-U", "postgres", "-d",
    process.env.PSM_DEV_DATABASE, "-Atc",
    "select id from grounding_stands order by updated_at desc, inserted_at desc limit 1"], {encoding:"utf8"}).trim()
  assert.match(owner, /^[a-f0-9-]{36}$/)
  execFileSync("mix", ["run", "-e", `
    alias PublicSituationMachineTurnZero.Grounding
    alias PublicSituationMachineTurnZero.Architecture.{CardMotor,FurnishingSurface}
    owner = "${owner}"
    initial = CardMotor.initial()
    {:ok, folder} = Grounding.open_personal(owner, :ft)
    {:ok, _, file} = Grounding.ordinary_resources(owner, folder["id"], ["garden"], "garden-notes", 0)
    selected = %{"descriptor" => file, "path" => ["garden"]}
    change = fn operation, data ->
      {:ok, result} = Grounding.card_event(owner, :ft, operation, data, initial)
      result
    end
    change.("ordinary_aboard", %{})
    Enum.each([{0, 0, "THIS ONE MACHINE FOUR EVERY ONE"}, {1, -1.25, "THIS ONE MACHINE FOR EVERY ONE"}],
      fn {turn, bearing, text} ->
        change.("ordinary_text", %{"text" => text, "turn" => to_string(turn), "draft_source" => selected})
        prepared = change.("ordinary_square", %{"index" => 3})
        proposal = FurnishingSurface.ordinary_proposal(prepared, bearing)
        change.("surface_open", %{"bearing" => bearing, "token" => FurnishingSurface.token(prepared, proposal), "ordinary_source" => selected})
      end)
    {:ok, _, draft_file} = Grounding.ordinary_resources(owner, folder["id"], ["garden", "plans"], "garden-log", 2)
    draft_source = %{"descriptor" => draft_file, "path" => ["garden", "plans"]}
    change.("ordinary_text", %{"text" => "Independent held draft", "turn" => "2", "draft_source" => draft_source})
  `], {env:{...process.env, PSM_COMPOSITION_FIXTURE_DB:process.env.PSM_DEV_DATABASE}, stdio:["ignore","ignore","pipe"]})
}

const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args:["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const cases = []
try {
  for (const [width,height,touch] of [[1280,920,false], [390,844,true], [844,390,true]]) {
    if (process.env.PSM_VIEWPORT_WIDTH && Number(process.env.PSM_VIEWPORT_WIDTH) !== width) continue
    const page = await browser.newPage({viewport:{width,height}, hasTouch:touch})
    page.setDefaultTimeout(20000)
    const events = [], errors = [], documents = []
    page.on("pageerror", error => errors.push(error.message))
    page.on("domcontentloaded", () => documents.push(page.url()))
    page.on("websocket", socket => socket.on("framesent", ({payload}) => {
      try {
        const frame = JSON.parse(payload)
        if (frame[3] === "event" && frame[4]?.event?.startsWith("at-rest-")) events.push(frame[4].event)
      } catch {}
    }))
    const $ = id => page.locator("#at-rest-" + id)
    const panel = $("conjoint")
    const command = action => panel.locator('[data-conjoint-action="' + action + '"]')
    const press = locator => touch ? locator.tap() : locator.press("Enter")
    const ready = () => page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
    const state = () => $("hook").evaluate(element => {
      const app = window.liveSocket.owner(element).getHook(element).appliance
      return new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(() => resolve({
        pose: JSON.parse(app.aperture.dataset.view), context:app.context,
        shapes: app.conjointRegard.geometry.children.length,
        workshop: app.conjointRegard.historyLayer?.children.length || 0
      }))))
    })
    const pick = async name => {
      if (!await $("things").evaluate(el => el.open)) await $("things").locator(":scope > summary").press("Enter")
      await $("thing-list").locator('[data-thing="' + name + '"]').press("Enter")
      await page.locator('#at-rest-aperture[data-selected="' + name + '"]').waitFor()
    }
    const send = data => $("hook").evaluate((element, data) => {
      const app = window.liveSocket.owner(element).getHook(element).appliance
      return new Promise(resolve => app.sendPreference("at-rest-conjoint", {
        revision:app.root.dataset.build, source:app.context.selected.source, ...data
      }, resolve))
    }, data)
    const reading = async chart => {
      await panel.and(page.locator('[data-chart="' + chart + '"]')).waitFor()
      const measures = panel.locator("[data-conjoint-measures]")
      const disclosure = measures.locator("..")
      if (await disclosure.getAttribute("open") === null)
        await disclosure.locator("summary").press("Enter")
      await measures.getByText(/"chart":/).waitFor()
      return JSON.parse(await measures.textContent())
    }

    assert.equal((await page.goto(entrance)).status(), 200)
    await ready()
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    if (signedFixture) {
      const aboard = $("native-iii")
      await aboard.locator(":scope > summary").press("Enter")
      await aboard.locator('[data-native-iii="touch"]').press("Enter")
      await page.locator('#at-rest-native-iii[data-phase="seated"]').waitFor()
      seedFixture()
      await page.reload()
      await ready()
    }

    await pick("ninth-perch")
    if (signedFixture) {
      await $("groundward-open").press("Enter")
      for (const id of ["garden","plans","garden-bed-a"])
        await $("groundward-entries").locator('[data-id="' + id + '"]').press("Enter")
      await $("groundward-entries").locator('[data-id="garden-bed-a"][aria-pressed="true"]').waitFor()
    }
    const entering = await state()
    const beginRead = events.length
    const noA = await send({action:"B",token:"unsigned"})
    assert.match(noA.refusal, /current View A/)
    assert.match((await send({action:"elect",revision:"stale"})).refusal, /current signed NINTH/)
    await press(panel.locator(":scope > summary"))
    const a = await reading("A")
    assert.equal(a.phase.pending.opened,false)
    assert.equal(a.computing.real_real.point,null)
    assert.ok(Math.abs(a.phase.pan_margin + 0.15) < 1e-12)
    assert.ok(a.sections.length >= 9)
    assert.equal(a.workshop.course.loop_collision, true)
    assert.equal(a.workshop.offset.terminal_four, null)
    assert.deepEqual(a.workshop.offset.events.map(station => Math.round(station.parameter_degrees)), [90,270])
    assert.deepEqual(a.workshop.passage.incidence.map(portion => portion.inside_opening.length), [4,0,4])
    assert.equal(a.workshop.passage.quadranglementing.appointed_four_points, null)
    const workshop = panel.locator("[data-conjoint-history]")
    await press(workshop.locator(":scope > summary"))
    await workshop.getByText(/One Door · 8 measured boundary samples/).waitFor()
    assert.ok((await state()).workshop >= 16)
    await press(workshop.locator(":scope > summary"))
    await workshop.and(page.locator(":not([open])")).waitFor()
    await page.waitForFunction(() => !document.querySelector("[data-conjoint-history-status]").textContent)
    assert.equal((await state()).workshop, 0)

    assert.ok((await state()).shapes >= 11)
    assert.equal(await $("hook").locator("canvas").count(), 1)
    assert.equal(a.optical.opened.moving_pan_polygon, null)
    assert.equal(a.held.find(row => row.office === "Hamburger RE-STEPPING").evidence.four_three_four_installed, null)
    const signed = Boolean(a.material.identity)
    if (signedFixture) {
      assert.equal(a.material.identity.turn, 2)
      assert.equal(a.material.inscription, "THIS ONE MACHINE FOR EVERY ONE")
      assert.equal(a.groundward.file.descriptor.id, "garden-log")
      assert.equal(a.groundward.comparison.descriptor.id, "garden-bed-a")
      assert.equal(a.groundward.provenance.standing, "bound")
      assert.deepEqual(a.groundward.provenance.record.folderPath, ["garden"])
      assert.deepEqual(a.groundward.cabinet.file.material, a.groundward.provenance.record.material)
      assert.notEqual(a.groundward.cabinet.file.digest, a.groundward.provenance.record.authoredRevision)
      assert.equal(a.groundward.acquired_file.descriptor.id, "garden-notes")
      assert.equal(a.string_regarding.entered_file.id, "garden-notes")
      assert.equal(a.string_regarding.draw_toward, true)
      assert.ok(a.string_regarding.ordered_road.length > 1)
      assert.deepEqual(a.string_regarding.head,a.string_regarding.ordered_road[0])
      assert.equal(a.groundward.cabinet.file_status, "verified")
      assert.equal(a.collar.cupToCollar.transported.length, 4)
    }

    await press(command("B"))
    const b = await reading("B")
    assert.notDeepEqual((await state()).pose, entering.pose)
    assert.deepEqual(a.material.identity,b.material.identity)
    assert.equal(a.material.material_receipt,b.material.material_receipt)
    assert.equal(a.material.native_bearing,b.material.native_bearing)
    assert.deepEqual(a.groundward,b.groundward)
    assert.equal(b.collar?.valve.matchedAttachment ?? null,null)
    const [x,y,z] = a.computing.real_pretend.point.native
    b.computing.real_pretend.point.signed.forEach((value,index) =>
      assert.ok(Math.abs(value - [x + 3,z + 5.02,0.4 - y][index]) < 1e-12))
    assert.deepEqual(a.sections.map(x => x.geometry.map(y => y.points)), b.sections.map(x => x.geometry.map(y => y.points)))
    assert.match((await send({action:"re-step",token:"unsupported"})).refusal, /current View A/)
    await $("canvas").press("ArrowRight")
    assert.notDeepEqual((await state()).pose, entering.pose)
    await press(command("A"))
    assert.deepEqual(await reading("A"), a)
    assert.deepEqual((await state()).pose, entering.pose)
    await press(command("return"))
    await panel.and(page.locator(":not([open])")).waitFor()
    const returned = await state()
    assert.deepEqual(returned.pose, entering.pose)
    assert.deepEqual(returned.context.standing, entering.context.standing)
    assert.deepEqual(returned.context.receiver_revision, entering.context.receiver_revision)
    assert.deepEqual(returned.context.native_iii, entering.context.native_iii)
    assert.equal(returned.shapes,0)
    assert.deepEqual([...new Set(events.slice(beginRead))], ["at-rest-conjoint"])
    if (signedFixture) {
      await page.reload()
      await ready()
      await pick("ninth-perch")
      await press(panel.locator(":scope > summary"))
      const recovered = await reading("A")
      assert.deepEqual(recovered.groundward.provenance, a.groundward.provenance)
      assert.deepEqual(recovered.groundward.acquired_file, a.groundward.acquired_file)
      assert.deepEqual(recovered.groundward.file, a.groundward.file)
      assert.deepEqual(recovered.groundward.cabinet, a.groundward.cabinet)
      assert.equal(recovered.groundward.comparison, null)
      assert.equal(recovered.material.material_receipt, a.material.material_receipt)
    }
    assert.equal(documents.length, signedFixture ? 3 : 1)
    assert.deepEqual(errors,[])
    cases.push({
      viewport:[width,height], touch, signed, exactReturn:true, readonlyEvents:events.slice(beginRead).length,
      sections:a.sections.map(({id,source})=>({id,source})), turn:a.material.identity?.turn,
      receipt:a.material.material_receipt, collar:a.collar?.cupToCollar?.signedDegrees,
      reciprocalComputer:[a.computing.real_pretend.point.native,b.computing.real_pretend.point.signed],
      preparedOnly:!signed, pan:a.phase.pan_margin,
      workshop: {loopCollision:a.workshop.course.loop_collision,
        stations:a.workshop.offset.events.map(station => [station.parameter_degrees,station.reference_gap]),
        measuredPerPass:a.workshop.passage.incidence.map(portion => portion.inside_opening.length)},
      cabinet:a.groundward.cabinet?.file_status, file:a.groundward.acquired_file?.descriptor.id,
      draftFile:a.groundward.file?.descriptor.id, comparisonFile:a.groundward.comparison?.descriptor.id,
      canonicalReentry:signedFixture
    })
    await page.close()
  }
} finally {
  await browser.close()
}
const evidence = JSON.stringify({build,entrance,signedFixture,cases},null,2) + "\n"
if (process.env.PSM_CONJOINT_EVIDENCE) await writeFile(process.env.PSM_CONJOINT_EVIDENCE,evidence)
else process.stdout.write(evidence)
