import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4402/machine/at-rest"
const build = process.env.THIRTIETH_EXPECT_BUILD
assert.match(build, /^[a-f0-9]{40}$/)
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const cases = []
try {
  for (const [width, height, touch] of [[1280, 920, false], [390, 844, true], [844, 390, true]]) {
    if (process.env.PSM_VIEWPORT_WIDTH && Number(process.env.PSM_VIEWPORT_WIDTH) !== width) continue
    const page = await browser.newPage({viewport: {width, height}, hasTouch: touch})
    page.setDefaultTimeout(18000)
    const errors = [], documents = []
    page.on("pageerror", error => errors.push(error.message))
    page.on("domcontentloaded", () => documents.push(page.url()))
    const $ = id => page.locator("#at-rest-" + id)
    const native = $("native-iii")
    const action = name => native.locator('[data-native-iii="' + name + '"]')
    const status = (text, id = "native-status") => $(id).filter({hasText: text}).waitFor()
    const press = el => touch ? el.tap() : el.click()
    const hook = (code, value) => $("hook").evaluate((el, {code, value}) => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      if (code === "receiver") return app.context
      if (code === "pose") return new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(() => resolve(app.aperture.dataset.view))))
      if (code === "ray") return app.helicalRay?.geometry.attributes.position.count ?? null
      if (code === "architecture") return app.architecture?.source
      if (code === "reading") return app.architecture?.onOn
      if (code === "token") return app.onOnToken
      const {event, data} = value
      return new Promise(resolve => app.sendPreference(event, data, reply => {
        if (data.action === "successor" && reply.context && !reply.refusal) app.acceptReply({context:reply.context})
        resolve(reply)
      }))
    }, {code, value})
    const pick = async key => {
      const things = $("things")
      if (!await things.evaluate(el => el.open)) await things.locator(":scope > summary").press("Enter")
      await $("thing-list").locator('[data-thing="' + key + '"]').press("Enter")
      await page.locator('#at-rest-aperture[data-selected="' + key + '"]').waitFor()
    }

    assert.equal((await page.goto(entrance)).status(), 200)
    await page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    const run = (event, data) => hook("event", {event, data})
    await native.locator(":scope > summary").press("Enter")
    await action("touch").press("Enter")
    await page.locator('#at-rest-native-iii[data-phase="seated"]').waitFor()
    const canvas = $("canvas")
    await canvas.evaluate(el => el.scrollIntoView({block: "center"}))
    const room = await canvas.evaluate(el => {
      const b = el.getBoundingClientRect()
      for (let i = 0; i < 12; i++) {
        const angle = i * Math.PI / 6
        const x = b.x + b.width * (.5 + .18 * Math.cos(angle))
        const y = b.y + b.height * (.5 + .18 * Math.sin(angle))
        if (document.elementFromPoint(x,y) === el) return {angle, x: b.x, y: b.y, width: b.width, height: b.height}
      }
      return null
    })
    assert.ok(room)
    const cdp = touch ? await page.context().newCDPSession(page) : null
    for (let step = 0; step <= 26; step++) {
      const theta = room.angle + step * Math.PI * 1.75 / 26
      const x = room.x + room.width * (.5 + .18 * Math.cos(theta))
      const y = room.y + room.height * (.5 + .18 * Math.sin(theta))
      if (touch) await cdp.send("Input.dispatchTouchEvent", {
        type: step === 0 ? "touchStart" : "touchMove", touchPoints:[{x,y}]
      })
      else {
        await page.mouse.move(x,y)
        if (step === 0) await page.mouse.down()
      }
    }
    if (touch) await cdp.send("Input.dispatchTouchEvent", {type:"touchEnd", touchPoints:[]})
    else await page.mouse.up()
    await page.locator('#at-rest-native-iii[data-phase="within"]').waitFor()
    await native.locator('[data-native-door="ROOMING/02"]').press("Enter")
    await page.locator('#at-rest-aperture[data-selected="ROOMING/02"]').waitFor()
    await action("door").press("Enter")
    await status("no directed receiver")
    await native.locator('[data-native-door="ROOMING/01"]').press("Enter")
    await page.locator('#at-rest-aperture[data-selected="ROOMING/01"]').waitFor()
    await press(action("door"))
    await page.locator('#at-rest-native-iii[data-phase="rooming"]').waitFor()
    await press(action("default-lock"))
    await action("confirm").waitFor()
    await press(action("confirm"))
    await status("Pocketing 1 confirmed")
    await pick("ninth-perch")
    await $("groundward-open").press("Enter")
    const groundward = $("groundward")
    await groundward.getByRole("button", {name: "Garden Situationing", exact: true}).press("Enter")
    await groundward.getByRole("button", {name: "Garden Notes", exact: true}).press("Enter")
    await $("groundward-use").waitFor()
    await $("groundward-use").press("Enter")
    await groundward.waitFor({state:"hidden"})
    const architecture = $("architecture")
    const arch = (type,value) => architecture.locator('[data-architecture="' + type + '"]' +
      (value ? '[data-value="' + value + '"]' : "")).filter({visible:true})
    const material = () => page.waitForFunction(() => {
      const data = JSON.parse(document.querySelector("#at-rest-aperture").dataset.architectureReading || "null")
      return data?.section === "stringing" && data?.material?.draft_source?.id === "garden-notes" && data.material
    }).then(value => value.jsonValue())
    await architecture.locator(":scope > summary").press("Enter")
    await arch("open","framing").press("Enter")
    await arch("framing-panel","stringing").press("Enter")
    await $("draft-edit").press("Enter")
    await $("native-string").fill("Signed draft through both Pocketings")
    await $("draft-editor-return").press("Enter")
    await arch("stringing-save").press("Enter")
    const authored = await material()
    assert.equal(authored.draft, "Signed draft through both Pocketings")
    await arch("return").press("Enter")
    const first = await hook("receiver")
    await pick("table")
    const table = $("table-plane")
    const paperCanvas = $("paper-table-canvas")
    const enteringTable = await hook("pose")
    await table.locator(":scope > summary").press("Enter")
    await table.and(page.locator('[data-paper="ready"]')).waitFor()
    const [point] = JSON.parse(await table.getAttribute("data-points"))
    const pressAt = (el,x,y) => touch ? el.tap({position:{x,y}}) : el.click({position:{x,y}})
    await pressAt(paperCanvas,point[0],point[1])
    await table.and(page.locator('[data-elected="0"]')).waitFor()
    const paperBox = await paperCanvas.boundingBox()
    await pressAt(paperCanvas,paperBox.width/2,paperBox.height/2)
    await status("Zero-depth lift","table-plane-status")
    const lift = JSON.parse(await table.getAttribute("data-lift"))
    assert.ok(Math.abs(lift.towardLocal[2]) < 1e-9)
    assert.equal(lift.acquisition,"refused")

    await canvas.scrollIntoViewIfNeeded()
    const three = await $("hook").evaluate(async el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      await new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve)))
      const b = app.canvas.getBoundingClientRect()
      const project = entry => {
        const p = app.camera.position.clone().fromArray(entry).project(app.camera)
        const x = b.width * (1 + p.x) / 2
        const y = b.height * (1 - p.y) / 2
        return {x,y,visible:document.elementFromPoint(b.left+x,b.top+y) === app.canvas}
      }
      return app.tablePlane.reading.native.map(project)
    })
    const seen = three.findIndex((p,i) => p.visible && i !== 0)
    assert.ok(seen >= 0, JSON.stringify(three))
    await pressAt(canvas,three[seen].x,three[seen].y)
    await table.and(page.locator('[data-elected="' + seen + '"]')).waitFor()
    await table.locator('[data-table-vertex="2"]').press("Enter")
    await table.and(page.locator('[data-elected="2"]')).waitFor()
    const {source} = (await hook("receiver")).selected
    const stale = await run("at-rest-sensory", {action:"lift", revision:build, source,
      token:"old", point:"2", x:0,y:0,depth:0})
    assert.match(stale.refusal,/exact current source/)
    await table.locator("[data-table-return]").press("Enter")
    assert.equal(await hook("pose"),enteringTable)
    assert.deepEqual((await hook("receiver")).native_iii,first.native_iii)

    await pick("bodily-cob")
    await press($("undulation"))
    await page.locator('#at-rest-undulation[aria-pressed="true"][data-seed]').waitFor()
    const seed = await $("undulation").getAttribute("data-seed")
    await page.emulateMedia({reducedMotion:"reduce"})
    await page.locator('#at-rest-undulation[data-motion="still"]').waitFor()
    const phaseZero = await $("undulation").getAttribute("data-level")
    await hook("pose")
    assert.equal(await $("undulation").getAttribute("data-level"),phaseZero)
    await press($("undulation"))
    await page.locator('#at-rest-undulation[aria-pressed="false"]').waitFor()
    assert.equal(await $("undulation").getAttribute("data-level"),null)
    await $("native-basis").locator(":scope > summary").press("Enter")
    await $("native-basis").locator('[data-helical="onward"]').press("Enter")
    await status("acquired source","helical-station")
    await $("native-basis").locator('[data-helical="next"]').press("Enter")
    await status("Station 1 · 45°","helical-station")
    await $("native-basis").locator('[data-helical="next"]').press("Escape")
    await status("entering Regard","helical-station")

    await pick("pointingable")
    await $("inherited-offices").locator(":scope > summary").press("Enter")
    await status("TAMPING","inherited-offices-status")
    const inherited = JSON.parse(await $("inherited-offices-measures").textContent())
    assert.ok(inherited.offices.find(row => row.name === "TAMPING")?.witness?.tamping_source)

    const tamping = $("tamping")
    const tamp = direction => tamping.locator('[data-tamping="' + direction + '"]')
    const tampReading = async () => JSON.parse(await $("tamping-measures").textContent())
    const beforeTamp = await hook("pose")
    await tamping.locator(":scope > summary").press("Enter")
    await press(tamp("elect"))
    await tamping.and(page.locator('[data-position="square"]')).waitFor()
    const square = await tampReading()
    const visibleTamping = () => $("hook").evaluate(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      return app.tamping.marking?.children.map(part => ({
        points: Array.from(part.geometry.attributes.position.array),
        dashed: part.material.isLineDashedMaterial === true
      })) ?? []
    })
    const matchesContour = (actual, expected) =>
      actual.length === expected.length &&
      actual.every((value, i) => Math.abs(value - expected[i]) < 1e-5)
    const heldMarks = await visibleTamping()
    assert.equal(heldMarks.length, 1)
    assert.equal(heldMarks[0].dashed, false)
    assert.ok(matchesContour(heldMarks[0].points, square.native_boundary.flat()))
    assert.ok(square.authored.source)
    assert.equal(square.authored.file.id,"garden-notes")
    await press(tamp("away"))
    await tamping.and(page.locator('[data-position="tamp"]')).waitFor()
    const awayA = await tampReading()
    assert.deepEqual(awayA.native_reference_boundary, square.native_boundary)
    assert.deepEqual(awayA.outline_measures.reference, square.outline_measures.elected)
    assert.notDeepEqual(awayA.outline_measures.elected, square.outline_measures.elected)
    assert.ok(awayA.outline_measures.elected.spatial > 0)
    assert.ok(awayA.outline_measures.elected.developed > awayA.outline_measures.elected.spatial)
    await status("sampled perimeter", "tamping-status")
    const compared = await visibleTamping()
    assert.equal(compared.length, 2)
    assert.deepEqual(compared[0], heldMarks[0])
    assert.ok(compared[1].dashed)
    assert.ok(matchesContour(compared[1].points, [...awayA.native_boundary, awayA.native_boundary[0]].flat()))
    await status("prepared TAMP OUT (dashed)", "tamping-status")
    assert.notDeepEqual(awayA.center,square.center)
    assert.deepEqual(awayA.held_here,square.held_here)
    assert.deepEqual(awayA.regarding.origin_a,square.regarding.origin_a)
    assert.deepEqual(awayA.projectioning.origin_a,square.projectioning.origin_a)
    assert.equal(awayA.projectioning.crossing.inside,false)
    assert.equal(awayA.joint,null)
    await press(tamp("away"))
    await status("refuses beyond","tamping-status")
    assert.deepEqual(await tampReading(),awayA)
    const staleTamp = await run("at-rest-tamping",{action:"toward",revision:build,source:(await hook("receiver")).selected.source,token:"old"})
    assert.match(staleTamp.refusal,/stale/)
    await press(tamp("chart"))
    await tamping.and(page.locator('[data-chart="B"]')).waitFor()
    const awayB = await tampReading()
    assert.deepEqual(await visibleTamping(), compared)
    assert.deepEqual(awayB.native_center,awayA.native_center)
    assert.ok(awayB.inverse_residual < 1e-10)
    assert.deepEqual(awayB.outline_measures, awayA.outline_measures)
    await press(tamp("toward"))
    await tamping.and(page.locator('[data-position="square"]')).waitFor()
    assert.deepEqual((await tampReading()).native_center,square.native_center)
    await tamp("return").press("Enter")
    await status("entering reliable-center Regard","tamping-status")
    assert.deepEqual(await visibleTamping(), [])
    assert.equal(await hook("pose"),beforeTamp)
    assert.deepEqual((await hook("receiver")).native_iii,first.native_iii)

    const soundEnable = $("sounding").locator('[data-sound="enable"]')
    await press(soundEnable)
    await $("sounding").getByText("SOUNDING enabled").waitFor()
    await arch("open","framing").press("Enter")
    await arch("framing-panel","on-on").press("Enter")
    await $("on-on-ahead").press("Enter")
    await $("on-on-sound").and(page.locator(":enabled")).waitFor()
    await $("on-on-ahead").press("Enter")
    await page.waitForFunction(() => {
      const el = document.querySelector("#at-rest-hook")
      return window.liveSocket.owner(el).getHook(el).appliance.architecture?.onOn?.station === 2
    })
    await press($("on-on-sound"))
    await status("c/(c+q)","on-on-sound-reading")
    const heard = await $("on-on-sound-reading").textContent()
    assert.match(heard,/Sounding.*Hz/)
    await $("on-on-return").press("Enter")
    await $("on-on-sound").and(page.locator(":disabled")).waitFor()
    assert.deepEqual((await hook("receiver")).native_iii,first.native_iii)
    assert.deepEqual((await hook("receiver")).standing,first.standing)
    await arch("framing-panel","stringing").press("Enter")
    const retained = await material()
    assert.equal(retained.draft,authored.draft)
    assert.deepEqual(retained.draft_source,authored.draft_source)
    await arch("return").press("Enter")
    const beforeBellows = await hook("pose")
    await arch("open", "harbor").press("Enter")
    await arch("harbor-panel", "bellows").press("Enter")
    const bellowsReading = angle => page.waitForFunction(expected => {
      const packet = JSON.parse(document.querySelector("#at-rest-aperture").dataset.architectureReading ?? "null")
      return packet?.section === "bellows" && packet.angle === expected ? packet : false
    }, angle).then(handle => handle.jsonValue())
    const clear = await bellowsReading(0)
    assert.equal(clear.clear, true)
    assert.deepEqual(clear.opening_comparison.elected, clear.opening_comparison.clear)
    assert.deepEqual(clear.opening_comparison.reference_measure, clear.opening_comparison.elected_measure)
    await press(arch("bellows-station", "blocked"))
    const blocked = await bellowsReading(12)
    assert.equal(blocked.clear, false)
    assert.match(blocked.status, /Monitor refusal.*reference \(dashed\)/)
    assert.deepEqual(blocked.opening_comparison.clear, clear.opening_comparison.elected)
    assert.notDeepEqual(blocked.opening_comparison.elected, clear.opening_comparison.elected)
    assert.deepEqual(blocked.opening_comparison.reference_measure, clear.opening_comparison.reference_measure)
    assert.notDeepEqual(blocked.opening_comparison.elected_measure, clear.opening_comparison.elected_measure)
    assert.ok(blocked.opening_comparison.elected_measure.spatial > 0)
    assert.ok(blocked.opening_comparison.elected_measure.developed > blocked.opening_comparison.elected_measure.spatial)
    assert.match(blocked.status, /spatial diagonal.*X\/Z projected diagonal.*sampled perimeter/)
    await press(arch("bellows-hold", "through"))
    assert.equal(await arch("bellows-station", "clear").isDisabled(), true)
    await arch("return").press("Enter")
    assert.equal(await hook("pose"), beforeBellows)
    assert.deepEqual((await hook("receiver")).standing, first.standing)
    let exercising
    if (process.env.PSM_CR026 === "1") {
      const reading = kind => $("aperture").getAttribute(`data-${kind}-reading`).then(JSON.parse)
      const beforeExercise = await hook("pose")
      await arch("open", "framing").press("Enter")
      await press(arch("framing-panel", "coiling"))
      const footing = await reading("architecture")
      assert.deepEqual(footing.footings.map(f => [f.present, f.awake, f.acquired]), [[2,false,false],[2,false,false]])
      assert.match(footing.appointments.contraption, /YELLOW/)
      assert.ok(footing.filed_trial.inverse_residual < 1e-10)
      assert.deepEqual(footing.signed_intervals.map(i => [i.first, i.last]), [[12,24],[36,48]])
      await press(arch("coiling-source"))
      assert.equal((await reading("architecture")).nativeCoil, true)
      await press(arch("coiling-unclasp"))
      await press(arch("coiling-count", "1"))
      await press(arch("coiling-footing", "1"))
      await press(arch("coiling-count", "3"))
      const voluntary = await reading("architecture")
      assert.deepEqual(voluntary.footings.map(f => [f.present, f.awake, f.acquired]), [[1,false,false],[3,false,false]])
      assert.equal(voluntary.filed_trial.source, "snail:coil/24")
      await press(arch("coiling-cancel"))
      assert.deepEqual((await reading("architecture")).footings, footing.footings)
      await arch("furnishing-open", "gauge").press("Enter")
      await status("A04 13/25", "architecture-status")
      const gauge = await reading("furnishing")
      await press(arch("furnishing-gauge", "down"))
      const down = await reading("furnishing")
      assert.equal(down.controls.address, gauge.controls.address - 1)
      await press(arch("furnishing-gauge", "up"))
      assert.deepEqual(await reading("furnishing"), gauge)
      await arch("furnishing-return").press("Enter")
      await arch("return").press("Enter")
      assert.equal(await hook("pose"), beforeExercise)

      await arch("open", "civic").press("Enter")
      await arch("civic-panel", "letters").press("Enter")
      const eye = await $("hook").evaluate(async element => {
        const app = window.liveSocket.owner(element).getHook(element).appliance
        const view = app.model.view
        const yaw = view.yaw
        const counts = {frames:0, reads:0, equal:0, changes:0, glyphChanges:0, panelMutations:0, disposals:0}
        const panel = element.querySelector("#at-rest-architecture") ?? document.querySelector("#at-rest-architecture")
        const observer = new MutationObserver(records => counts.panelMutations += records.length)
        observer.observe(panel, {subtree:true, childList:true, attributes:true, characterData:true})
        const packet = JSON.stringify
        let prior = app.aperture.dataset.architectureReading
        JSON.stringify = (value, ...params) => {
          const encoded = packet(value, ...params)
          if (value?.mode === "civic" && value?.section === "letters") {
            counts.reads++
            if (encoded === prior) counts.equal++
            else counts.changes++
            prior = encoded
          }
          return encoded
        }
        const child = app.architecture.group.children.find(item => item.geometry)
        let prototype = Object.getPrototypeOf(child.geometry)
        while (!Object.hasOwn(prototype, "dispose")) prototype = Object.getPrototypeOf(prototype)
        const dispose = prototype.dispose
        prototype.dispose = function (...args) { counts.disposals++; return dispose.apply(this, args) }
        const glyphs = () => app.architecture.illuminated.map(({plane}) => plane.material.color.getHex())
        let previousGlyphs = glyphs()
        try {
          for (let i = 0; i < 8; i++) {
            view.yaw = yaw + Math.floor(i / 2) * .04
            app.invalidate()
            await new Promise(resolve => requestAnimationFrame(resolve))
            counts.frames++
            const currentGlyphs = glyphs()
            if (currentGlyphs.some((colour, index) => colour !== previousGlyphs[index])) counts.glyphChanges++
            previousGlyphs = currentGlyphs
          }
          counts.panelMutations += observer.takeRecords().length
        } finally {
          observer.disconnect()
          prototype.dispose = dispose
          JSON.stringify = packet
          view.yaw = yaw
          app.invalidate()
        }
        return counts
      })
      assert.equal(eye.frames, 8)
      assert.ok(eye.reads >= 8)
      if (process.env.PSM_CR042 === "1") {
        assert.ok(eye.glyphChanges > 0)
        assert.ok(eye.panelMutations < 30)
        assert.equal(eye.disposals, 0)
      }
      await arch("return").press("Enter")
      assert.equal(await hook("pose"), beforeExercise)
      assert.equal((await hook("receiver")).standing.turn, 0)
      exercising = {footing, voluntary:voluntary.footings, gauge:{entering:gauge.controls.address, down:down.controls.address}, eye, exactReturn:true}
    }
    assert.deepEqual(documents,[entrance])
    assert.deepEqual(errors,[])
    cases.push({viewport:[width,height],touch, paperToThree:true, threeToPaper:true,
      zeroDepth:lift.towardLocal, paperReturn:true, seed, phaseZero, hearing:heard,
      source:authored.draft_source.id, turn:first.standing.turn, onwardRefused:true, exercising,
      tamping:{square:square.center,toward:awayB.interval.from,away:awayA.center,awayB:awayB.center,scope:square.locative,
        outlineMeasures:awayA.outline_measures, signedReferenceAndPreparedOutline:true,exactReturn:true,boundedRefusal:true,authoredSource:square.authored.source,stale:staleTamp.refusal},
      bellows:{clearOpening:clear.opening_comparison.elected,electedOpening:blocked.opening_comparison.elected,
        referenceMeasure:clear.opening_comparison.reference_measure,electedMeasure:blocked.opening_comparison.elected_measure,
        source:blocked.opening_comparison.source,monitorRefusal:true,holdThroughBlockedStationChange:true,exactReturn:true}})
    console.log(width+"×"+height+" · signed Paper/Three, native Tone and seeded COB")
    await page.close()
  }
} finally {
  await browser.close()
}
if (process.env.PSM_EVIDENCE) await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({build,entrance,cases},null,2)+"\n")
