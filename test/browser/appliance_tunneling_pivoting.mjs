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
    const nativeEvent = params => run("at-rest-native-iii", params)
    const rest = await hook("receiver")
    await pick("transverse-bar")
    await $("native-basis").locator(":scope > summary").press("Enter")
    const basis = $("native-basis-reading").locator("[data-basis]")
    const readBasis = async () => JSON.parse(await basis.getAttribute("data-basis"))
    const a = await readBasis()
    const near = (a, b) => assert.ok(a.every((value, index) => Math.abs(value - b[index]) < 1e-12))
    near(a.helical.station_step.up, [0,.125,0])
    assert.deepEqual(Object.values(a.helical.courses).map(course => course.count).sort((a,b) => a - b), [17,145,169])
    await $("draft-bearing").press("Enter")
    await status("View B", "native-basis-status")
    near((await readBasis()).helical.station_step.up, [0,0,-.125])

    const comparisons = $("native-basis").locator("details").filter({hasText: "Seat phase comparisons"})
    await comparisons.locator("summary").press("Enter")
    await comparisons.locator('[data-seat-phase="pending"]').press("Enter")
    await status("Seat remains closed", "seat-phase")
    await comparisons.locator('[data-seat-phase="opening"]').press("Enter")
    await status("post-opening Seat Pan polygon", "seat-phase")
    await comparisons.locator('[data-seat-phase="horn"]').press("Enter")
    await status("same asymmetric Letter", "seat-phase")
    const stale = await run("at-rest-stage-one-read", {action:"pending", chart:"B",
      revision:"earlier", source:rest.selected?.source})
    assert.equal(stale.refusal, "stale_executable_or_receiver")
    assert.deepEqual((await hook("receiver")).standing, rest.standing)
    await $("draft-bearing").press("Enter")
    await status("View A", "native-basis-status")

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
    const boundary = await hook("pose")
    const candidate = first.native_iii.successor
    assert.ok(candidate.source.endsWith("/02"))
    const request = {...candidate, action:"successor", placement:"from-within", address:[0.03,-0.02]}
    const bad = await nativeEvent({...request, address:[8,8]})
    assert.match(bad.refusal, /finite/)
    await action("successor").press("Enter")
    await status("exact first Pocketing")
    await action("return").press("Enter")
    await status("Pocketing 1 confirmed")
    assert.equal(await hook("pose"), boundary)
    assert.deepEqual((await hook("receiver")).native_iii.receipt, first.native_iii.receipt)
    assert.equal((await nativeEvent(request)).refusal, undefined)
    await status("exact first Pocketing")
    await action("lock").press("Enter")
    await status("Pocketing 2 · Cross locked")
    const locked = await hook("receiver")
    const reverse = await nativeEvent({action:"confirm", token:locked.native_iii.token, face:"B"})
    assert.match(reverse.refusal, /originating Face/)
    await press(action("confirm"))
    await status("Pocketing 2 confirmed FROM WITHIN")
    const final = await hook("receiver")
    const receipt = final.native_iii.successor_receipt
    assert.equal(receipt.source, candidate.source)
    assert.deepEqual(receipt.predecessor, candidate.predecessor)
    assert.equal(receipt.materialReceipt, null)
    assert.deepEqual(final.native_iii.receipt, first.native_iii.receipt)
    assert.equal(final.standing.turn, first.standing.turn)
    const duplicate = await nativeEvent({action:"confirm", token:locked.native_iii.token, face:"A"})
    assert.ok(duplicate.refusal)
    assert.deepEqual(receipt.address, [.03,-.02])
    await arch("open","framing").press("Enter")
    await arch("framing-panel","on-on").waitFor()
    const framing = await hook("architecture")
    assert.deepEqual(framing.successor.pockets.map(pocket => pocket.native_receipt), [true,true])
    assert.equal(framing.seat_back.pocket, receipt.source)
    assert.deepEqual(framing.seat_back.receivers.map(receiver => receiver.address), [[0,0],[.03,-.02]])
    await arch("framing-panel","on-on").press("Enter")
    const entering = await hook("pose")
    await $("on-on-ahead").press("Enter")
    const waitReading = (side, station) => page.waitForFunction(({side,station}) => {
      const el = document.querySelector("#at-rest-hook")
      const onOn = window.liveSocket.owner(el).getHook(el).appliance.architecture?.onOn
      return onOn?.side === side && onOn.station === station
    }, {side,station})
    try {
      await waitReading("A", 1)
    } catch (error) {
      const status = await $("aperture").getAttribute("data-architecture-reading")
      throw new Error("ON-ON first station: " + (JSON.parse(status)?.status || status), {cause:error})
    }
    const original = await hook("reading")
    const initialToken = await hook("token")
    assert.equal(original.file.id, authored.draft_source.id)
    assert.equal(original.file.revision, authored.draft_source.revision)
    assert.ok(original.optics.eye.incidence.inside)
    assert.equal(original.optics.light.incidence.inside, false)
    await $("on-on-reciprocal").press("Enter")
    await waitReading("B", 1)
    const fromB = await hook("reading")
    assert.deepEqual(fromB.section, original.section)
    assert.equal(fromB.purchase_side, "A")
    assert.notDeepEqual(fromB.chart_section, original.chart_section)
    assert.equal(await hook("pose"), entering)
    const replay = await run("at-rest-on-on", {operation:"reciprocal", side:"A", token:initialToken})
    assert.match(replay.refusal, /stale/)
    await $("on-on-ahead").press("Enter")
    await waitReading("B", 2)
    const moved = await hook("reading")
    assert.notDeepEqual(moved.section, original.section)
    assert.deepEqual(moved.head, original.head)
    assert.deepEqual(moved.tail, original.tail)
    assert.deepEqual(moved.file, original.file)
    assert.ok(moved.return_residual < 1e-10)
    await $("on-on-reciprocal").press("Enter")
    await waitReading("A", 2)
    await $("on-on-return").press("Enter")
    await $("on-on-return").filter({visible:true}).evaluate(el => new Promise(resolve => {
      if (el.disabled) return resolve()
      const observer = new MutationObserver(() => {
        if (el.disabled) { observer.disconnect(); resolve() }
      })
      observer.observe(el, {attributes:true, attributeFilter:["disabled"]})
    }))
    assert.equal(await hook("reading"), null)
    assert.equal(await hook("pose"), entering)
    assert.deepEqual((await hook("receiver")).native_iii, final.native_iii)
    assert.deepEqual((await hook("receiver")).standing, final.standing)
    await arch("return").press("Enter")
    await pick("transverse-bar")
    if (!await $("native-basis").evaluate(el => el.open)) await $("native-basis").locator(":scope > summary").press("Enter")
    await status("signed FROM WITHIN", "tunneling-passage")
    const passage = (await readBasis()).passage
    assert.ok(passage.entry.elected_ray.inside && passage.exit.elected_ray.inside)
    for (const control of [passage.entry, passage.exit]) {
      assert.ok(control.center_forward.parameter > 0)
      assert.ok(control.center_reverse.parameter < 0)
      assert.equal(control.exterior.inside, false)
    }
    assert.equal(passage.occupied, null)
    assert.deepEqual(passage.contrary.directed_receivers, [])
    assert.equal(await page.locator("#at-rest canvas").count(),1)
    assert.equal(await page.locator("#at-rest-cob").count(),1)
    assert.equal(await $("native-string").count(),1)
    assert.deepEqual(documents, [entrance])
    assert.deepEqual(errors, [])
    cases.push({viewport:[width,height], touch, original, fromB, moved, exactReturn: true,
      inherited:first.native_iii.receipt, receipt, passage, standing:final.standing,
      file: moved.file.id, refusals:[bad.refusal,reverse.refusal,duplicate.refusal,replay.refusal]})
    console.log(`${width}×${height} · reciprocal ON-ON, fixed Eye, held Light and off-center successor`)
    await page.close()
  }
} finally {
  await browser.close()
}
if (process.env.PSM_EVIDENCE) await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({build,entrance,cases},null,2) + "\n")
