import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4401/machine/at-rest"
const build = process.env.THIRTIETH_EXPECT_BUILD
assert.match(build, /^[a-f0-9]{40}$/)
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const cases = []
try {
  for (const [width, height, touch, doorInput] of [
    [1280, 920, false, "pointer"], [390, 844, true, "Enter"], [844, 390, true, "Space"]
  ]) {
    if (process.env.PSM_VIEWPORT_WIDTH && Number(process.env.PSM_VIEWPORT_WIDTH) !== width) continue
    const page = await browser.newPage({viewport: {width, height}, hasTouch: touch, reducedMotion: "reduce"})
    page.setDefaultTimeout(15000)
    const errors = [], events = [], documents = []
    page.on("pageerror", error => errors.push(error.message))
    page.on("domcontentloaded", () => documents.push(page.url()))
    page.on("websocket", socket => socket.on("framesent", ({payload}) => {
      const frame = JSON.parse(payload.toString())
      if (frame[3] === "event") events.push(frame[4].event)
    }))
    const $ = name => page.locator(`#at-rest-${name}`)
    const expose = name => $(name).locator("summary").first().press("Enter")
    const activate = node => touch ? node.tap() : node.click()
    const apply = name => activate($(name))
    const canvas = $("canvas"), aperture = $("aperture"), root = page.locator("#at-rest")
    const native = $("native-iii"), nativeAct = name => native.locator(`[data-native-iii="${name}"]`)
    const phase = name => native.and(page.locator(`[data-phase="${name}"]`)).waitFor()
    const picked = id => aperture.and(page.locator(`[data-selected="${id}"]`)).waitFor()
    const painted = () => page.evaluate(() => new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve))))
    const state = async () => {
      await painted()
      return aperture.getAttribute("data-view")
    }
    const awaitView = async view => {
      await painted()
      assert.equal(await state(), view)
    }
    const joined = () => page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
    const field = $("native-string")
    const reading = async () => JSON.parse(await aperture.getAttribute("data-architecture-reading"))
    const appData = () => $("hook").evaluate(el => {
      const {context} = window.liveSocket.owner(el).getHook(el).appliance
      return {address: context.selected?.id, source: context.selected?.source,
        standing: context.standing, receiver: context.receiver_revision, native: context.native_iii}
    })
    const sameDocument = async () => {
      assert.equal(page.url(), entrance)
      assert.equal(documents.length, 1, JSON.stringify(documents))
      assert.equal(await page.locator("main[data-constitutional-succession]").count(), 1)
      assert.equal(await root.locator("canvas").count(), 1)
      assert.equal(await page.locator("#at-rest-cob").count(), 1)
      assert.equal(await field.count(), 1)
      assert.equal(await page.locator("#shell-aperture").count(), 0)
    }

    assert.equal((await page.goto(entrance)).status(), 200)
    await joined()
    assert.equal(await root.getAttribute("data-build"), build)
    await sameDocument()

    // Select the structural SEAM through the live canvas's native finite hit.
    await canvas.scrollIntoViewIfNeeded()
    const scene = JSON.parse(await $("scene-source").getAttribute("data-scene"))
    const seam = scene.things.find(thing => thing.id === "working-seam")
    await painted()
    const point = await $("hook").evaluate((el, seam) => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      const box = app.canvas.getBoundingClientRect()
      const from = app.camera.position.clone().fromArray(seam.registration.from)
      const toward = app.camera.position.clone().fromArray(seam.registration.toward)
      for (const fraction of [.55, .7, .4, .8, .28, .16]) {
        const sample = from.clone().lerp(toward, fraction).project(app.camera)
        const x = Math.round(box.x + box.width * (1 + sample.x) / 2)
        const y = Math.round(box.y + box.height * (1 - sample.y) / 2)
        const clear = [[0, 0], [-8, 0], [8, 0], [0, -8], [0, 8]].every(([dx, dy]) =>
          document.elementFromPoint(x + dx, y + dy) === app.canvas)
        if (clear &&
            app.hitIds({clientX: x, clientY: y}, true).includes(seam.id)) return {x, y}
      }
      return null
    }, seam)
    assert.ok(point, "Working S-E-A-M is reachable through the live ray")
    if (touch) await page.touchscreen.tap(point.x, point.y)
    else await page.mouse.click(point.x, point.y)
    const choice = $("hit-choices").locator('[data-thing="working-seam"]')
    await choice.or(aperture.and(page.locator('[data-selected="working-seam"]'))).first().waitFor()
    if (await choice.isVisible()) await activate(choice)
    await picked("working-seam")
    await canvas.press("ArrowLeft")
    const entryPose = await state()

    // Take up the native Seat and draw the SWIRL. Test all three Door activations.
    await expose("native-iii")
    await nativeAct("touch").press("Enter")
    await phase("seated")
    await canvas.scrollIntoViewIfNeeded()
    const spin = async (cancel = false) => {
      await canvas.evaluate(el => el.scrollIntoView({block: "center", inline: "center"}))
      await painted()
      const b = await canvas.boundingBox()
      const start = await canvas.evaluate((el, b) => {
        for (let i = 0; i < 12; i++) {
          const angle = i * Math.PI / 6
          const x = b.x + b.width * (.5 + .18 * Math.cos(angle))
          const y = b.y + b.height * (.5 + .18 * Math.sin(angle))
          if (document.elementFromPoint(x, y) === el) return angle
        }
        return null
      }, b)
      assert.notEqual(start, null, "The signed SWIRL has an exposed native starting point")
      for (let i = 0; i <= 25; i++) {
        const angle = start + i * Math.PI * 1.75 / 25
        await page.mouse.move(b.x + b.width * (.5 + .18 * Math.cos(angle)), b.y + b.height * (.5 + .18 * Math.sin(angle)))
        if (i === 0) {
          await page.mouse.down()
          assert.ok(await $("hook").evaluate(el =>
            window.liveSocket.owner(el).getHook(el).appliance.rehearsalContact))
        }
      }
      if (cancel) await page.keyboard.press("Escape")
      await page.mouse.up()
    }
    await spin(true)
    await phase("seated")
    await spin()
    await phase("within").catch(async error => {
      throw new Error(await $("native-status").textContent(), {cause: error})
    })
    const door = native.locator('[data-native-door="ROOMING/01"]')
    const beforeDoor = events.filter(event => event === "at-rest-regard").length
    if (doorInput === "pointer") await door.click()
    else await door.press(doorInput)
    await picked("ROOMING/01")
    assert.equal(events.filter(event => event === "at-rest-regard").length - beforeDoor, 1)
    for (const action of ["door", "pocket", "lock", "confirm"]) {
      await nativeAct(action).waitFor()
      await nativeAct(action).press("Enter")
    }
    await phase("confirmed")
    await expose("native-iii")
    await expose("things")
    await $("choice-ninth-perch").press("Enter")
    await picked("ninth-perch")
    await $("signed-locality").locator("summary").first().press("Enter")
    await page.waitForFunction(() => document.querySelector("#at-rest-signed-locality-reading")
      .textContent.includes("G17 · A"))
    const locality = JSON.parse(await $("signed-locality-geometry").textContent())
    assert.equal(locality.geometry.perch.id, "ninth-perch")
    assert.ok(locality.geometry.perch.origin.every((value, i) => Math.abs(value - [1.97, 3.91, -1][i]) < 1e-10))

    // Read a signed Groundward File and use it with the existing guarded writer.
    await $("groundward-open").press("Enter")
    const groundward = $("groundward")
    await groundward.getByRole("button", {name: "Garden Situationing", exact: true}).press("Enter")
    await groundward.getByRole("button", {name: "Garden Notes", exact: true}).press("Enter")
    await $("groundward-title").waitFor()
    const fileSource = await $("groundward-source").textContent()
    assert.match(fileSource, /Originating File.*garden-notes\.txt.*sha256:/)
    await $("groundward-use").press("Enter")
    await groundward.waitFor({state: "hidden"})
    const authorized = await appData()
    assert.ok(authorized.standing.holding)
    assert.ok(authorized.native.receipt)

    const arch = $("architecture")
    const archAction = (action, value) => arch.locator(`[data-architecture="${action}"]` +
      (value ? `[data-value="${value}"]` : "")).filter({visible: true})
    await expose("architecture")
    await archAction("open", "framing").press("Enter")
    const awaitSection = section => page.waitForFunction(section => {
      return JSON.parse(document.querySelector("#at-rest-aperture").dataset.architectureReading || "null")?.section === section
    }, section)
    await awaitSection("diorama")
    const gaugePose = await state()
    const awaitFurnishing = mode => page.waitForFunction(mode =>
      JSON.parse(document.querySelector("#at-rest-aperture").dataset.furnishingReading || "null")?.mode === mode, mode)
    await archAction("furnishing-open", "tables").press("Enter")
    await awaitFurnishing("tables")
    const tablePose = await state()
    await archAction("furnishing-open", "gauge").press("Enter")
    await awaitFurnishing("gauge")
    const gauge = JSON.parse(await aperture.getAttribute("data-furnishing-reading"))
    assert.equal(gauge.mode, "gauge")
    const tableRegarding = gauge.gauge.table_regarding
    assert.equal(tableRegarding.bar.id, "transverse-bar")
    assert.deepEqual(tableRegarding.bar.endpoints.map(point => point[0]), [1.8, 4.2])
    assert.deepEqual(tableRegarding.transverse_frame.positions.map(position => position.native[0]), [1, 2, 3, 4, 5])
    assert.deepEqual(tableRegarding.transverse_frame.positions.map(position => position.offset), [-2, -1, 0, 1, 2])
    assert.equal(tableRegarding.eighth_seam.phase, -45)
    assert.deepEqual(tableRegarding.eighth_seam.sections.map(section => section.extent), [.5, 1, 1.5, 2, 2.5])
    assert.ok(tableRegarding.eighth_seam.sections.every(section => section.path.every(point => point[0] === 3)))
    assert.ok(tableRegarding.eighth_seam.sections.every(section => section.reciprocal[0] === 6))
    const projectedEye = tableRegarding.tail.prepared_eye_projection
    assert.ok(Math.abs(projectedEye.signed_chart[0]) < 1e-12 && Math.abs(projectedEye.signed_chart[1]) < 1e-12)
    assert.ok(Math.abs(projectedEye.signed_chart[2] - 3.228035085020) < 1e-12)
    assert.ok(projectedEye.returned_eye.every((value, i) => Math.abs(value - projectedEye.previous_eye[i]) < 1e-12))
    assert.deepEqual(tableRegarding.optical_origins.eye, [3, 1.63, -3])
    assert.deepEqual(tableRegarding.optical_origins.pointing_purchase, [3, 1.63, -2.5])
    assert.deepEqual(tableRegarding.optical_origins.main_projectioning, [3, 3.63, -1])
    assert.equal(tableRegarding.optical_origins.elevation.prepared, 45)
    assert.equal(tableRegarding.optical_origins.elevation.appointed_seventh, 35.264389683)
    assert.equal(tableRegarding.tail.qualified_same_occasion_meeting, null)
    assert.match(gauge.status, /FOR REGARDING WHAT'S STANDING OUT-ABOUT THE TABLE FROM HERE/)
    await archAction("furnishing-gauge", "bearing").press("Enter")
    const oppositeGauge = JSON.parse(await aperture.getAttribute("data-furnishing-reading"))
    assert.notDeepEqual(oppositeGauge, gauge)
    assert.deepEqual(oppositeGauge.gauge.table_regarding, tableRegarding)
    assert.match(oppositeGauge.status, /B horizontal/)
    assert.equal(gauge.held.turn, 0)
    await archAction("furnishing-return").press("Enter")
    await awaitFurnishing("tables")
    await awaitView(tablePose)
    await archAction("furnishing-return").press("Enter")
    await awaitView(gaugePose)
    await archAction("framing-panel", "stringing").press("Enter")
    await awaitSection("stringing")
    assert.match(await $("native-string-source").textContent(), /Garden Notes/)
    await $("signed-editor-link").press("Enter")
    await field.fill("Synthetic single-source constitutional draft")
    await field.evaluate(el => el.setSelectionRange(2, 11, "backward"))
    await $("draft-editor-return").press("Enter")
    assert.equal(await page.evaluate(() => document.activeElement.id), "at-rest-signed-editor-link")
    assert.ok(await field.isHidden())
    await archAction("stringing-save").press("Enter")
    await page.waitForFunction(() => JSON.parse(document.querySelector("#at-rest-aperture").dataset.architectureReading || "null")
      ?.material?.draft_source?.id === "garden-notes")
    assert.equal((await reading()).material.draft, "Synthetic single-source constitutional draft")
    const authoredGaugePose = await state()
    await archAction("furnishing-open", "gauge").press("Enter")
    await awaitFurnishing("gauge")
    const authoredGauge = JSON.parse(await aperture.getAttribute("data-furnishing-reading"))
    assert.ok(authoredGauge.gauge.road.registration)
    assert.equal(authoredGauge.gauge.table_regarding.tail.directed_prospect.point.length, 3)
    assert.equal(authoredGauge.gauge.table_regarding.tail.closing.standing, "held")
    assert.equal(authoredGauge.gauge.table_regarding.tail.recorded_previous_eye, null)
    assert.equal(authoredGauge.gauge.table_regarding.tail.acquired_pinning, null)
    await archAction("furnishing-return").press("Enter")
    await awaitView(authoredGaugePose)
    await archAction("return").press("Enter")

    // Two Regardings share one canvas, draft, source and ordinary receiver.
    const heldA = await state()
    await apply("draft-bearing")
    await page.locator('#at-rest-aperture[data-regard-chart="B"]').waitFor()
    await page.waitForFunction(before => document.querySelector("#at-rest-aperture").dataset.view !== before, heldA)
    const heldB = await state()
    const held = await appData()
    const draft = await field.evaluate(el => [el.value, el.selectionStart, el.selectionEnd, el.selectionDirection])
    await (touch ? $("draft-regard").tap() : $("draft-regard").press("Enter"))
    await page.locator('#at-rest-aperture[data-regarding="ninth-flat"]').waitFor()
    assert.notEqual(await state(), heldB)
    assert.equal((await appData()).address, "ninth-perch")
    assert.match(await $("draft-regarding").textContent(), /Synthetic single-source/)
    await apply("draft-return")
    await awaitView(heldB)
    assert.deepEqual(await appData(), held)
    assert.deepEqual(await field.evaluate(el => [el.value, el.selectionStart, el.selectionEnd, el.selectionDirection]), draft)
    await apply("draft-bearing")
    await page.locator('#at-rest-aperture:not([data-regard-chart])').waitFor()
    await awaitView(heldA)
    await sameDocument()
    const preReconnect = await state()
    await page.evaluate(() => window.liveSocket.disconnect())
    await page.waitForFunction(() => !window.liveSocket.isConnected())
    await page.evaluate(() => window.liveSocket.connect())
    await joined()
    await awaitView(preReconnect)
    const after = await appData()
    assert.equal(after.address, held.address)
    assert.equal(after.source, held.source)
    assert.deepEqual(after.standing, held.standing)
    assert.deepEqual(after.native.receipt, held.native.receipt)
    assert.deepEqual(await field.evaluate(el => [el.value, el.selectionStart, el.selectionEnd, el.selectionDirection]), draft)
    await sameDocument()
    assert.notEqual(entryPose, heldB)
    assert.deepEqual(errors, [])
    cases.push({viewport: [width, height], touch, doorInput, nativeHit: seam.id, source: fileSource,
      geometry: scene.geometry_revision, sameDocument: true, oneAperture: true, oneEditor: true,
      canceledSwirl: true, nativeRegistration: "G17", gaugeReturn: true, reciprocalReturn: true,
      gaugeRegisters: tableRegarding.transverse_frame.positions, gaugeSeam: tableRegarding.eighth_seam,
      gaugePreparedEye: projectedEye, gaugeBar: tableRegarding.bar,
      gaugeOpticalOrigins: tableRegarding.optical_origins, authoredGaugeTail: authoredGauge.gauge.table_regarding.tail,
      signedSave: true, reconnectSameReceipt: true})
    console.log(`Connected ${width}×${height}`)
    await page.close()
  }
} finally {
  await browser.close()
}
if (process.env.PSM_EVIDENCE) await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({build, entrance, cases}, null, 2) + "\n")
