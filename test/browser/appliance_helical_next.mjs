import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"
import {execFileSync} from "node:child_process"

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
      return new Promise(resolve => app.sendPreference("at-rest-native-iii", value, resolve))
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
    const rest = await hook("receiver")
    await pick("transverse-bar")
    await $("native-basis").locator(":scope > summary").press("Enter")
    const basis = $("native-basis-reading").locator("[data-basis]")
    const a = JSON.parse(await basis.getAttribute("data-basis"))
    assert.ok(a.helical.next_pitch.every((v,i) => Math.abs(v - [0,1,0][i]) < 1e-12))
    assert.equal(a.helical.opening.mounted_boundary, null)
    const entering = await hook("pose")
    const next = $("native-basis").locator('[data-helical="next"]')
    for (let i = 0; i < 8; i++) await next.press("Enter")
    await status("Station 8 · 360°", "helical-station")
    assert.equal(await hook("ray"), 2)
    assert.equal(await hook("pose"), entering)
    await $("draft-bearing").press("Enter")
    await status("Station 8 · 360° · B", "helical-station")
    const b = JSON.parse(await basis.getAttribute("data-basis"))
    assert.ok(b.helical.next_pitch.every((v,i) => Math.abs(v - [0,0,-1][i]) < 1e-12))
    assert.deepEqual(b.helical.fixed_eye.a, a.helical.fixed_eye.a)
    await $("draft-bearing").press("Enter")
    await status("Station 8 · 360° · A", "helical-station")
    await next.press("Escape")
    assert.equal(await hook("ray"), null)
    assert.equal(await hook("pose"), entering)
    assert.equal((await hook("receiver")).standing.turn, rest.standing.turn)
    assert.equal((await hook("receiver")).native_iii.receipt, null)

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
    const address = touch ? [0.25,-0.25] : [0,0]
    await $("successor-u").fill(String(address[0]))
    await $("successor-v").fill(String(address[1]))
    const request = {...candidate, action:"successor", placement:"from-within", address}
    const bad = await hook("event", {...request, address:[8,8]})
    assert.match(bad.refusal, /finite/)
    await action("successor").press("Enter")
    await status("exact first Pocketing")
    await action("return").press("Enter")
    await status("Pocketing 1 confirmed")
    assert.equal(await hook("pose"), boundary)
    assert.deepEqual((await hook("receiver")).native_iii.receipt, first.native_iii.receipt)
    await press(action("successor"))
    await status("exact first Pocketing")
    assert.deepEqual((await hook("receiver")).native_iii.prospect.address,address)
    await action("lock").press("Enter")
    await status("Pocketing 2 · Cross locked")
    const locked = await hook("receiver")
    const reverse = await hook("event", {action:"confirm", token:locked.native_iii.token, face:"B"})
    assert.match(reverse.refusal, /originating Face/)
    await press(action("confirm"))
    await status("Pocketing 2 confirmed FROM WITHIN")
    const final = await hook("receiver")
    const receipt = final.native_iii.successor_receipt
    assert.equal(receipt.source, candidate.source)
    assert.deepEqual(receipt.address,address)
    assert.deepEqual(receipt.predecessor, candidate.predecessor)
    assert.equal(receipt.materialReceipt, null)
    assert.deepEqual(final.native_iii.receipt, first.native_iii.receipt)
    assert.equal(final.standing.turn, first.standing.turn)
    assert.equal(await $("detent").textContent(), "")
    assert.equal(await $("successor-address").isVisible(), false)
    assert.match(await $("native-status").textContent(), /appointed finite receiver/)
    const third = await hook("event", {...request, source:request.source.replace(/02$/, "03")})
    assert.match(third.refusal, /appointed finite receiver.*confirmed predecessor/)
    assert.deepEqual((await hook("receiver")).native_iii.successor_receipt, receipt)
    const duplicate = await hook("event", {action:"confirm", token:locked.native_iii.token, face:"A"})
    assert.ok(duplicate.refusal)
    await page.evaluate(() => window.liveSocket.disconnect())
    if (process.env.PSM_RESTART_SERVICE === "1") {
      assert.equal(entrance, "http://127.0.0.1:4402/machine/at-rest")
      execFileSync("systemctl", ["--user", "restart", "psm-two-zero-localities.service"])
      await page.waitForFunction(async build => {
        try {
          const response = await fetch("/machine/status", {cache:"no-store"})
          return await response.text() === "PSM private appliance " + build
        } catch {
          return false
        }
      }, build)
    }
    await page.evaluate(() => window.liveSocket.connect())
    await page.locator(".phx-connected #at-rest-aperture").waitFor()
    await status("Pocketing 2 confirmed FROM WITHIN")
    assert.deepEqual((await hook("receiver")).native_iii.successor_receipt, receipt)
    await arch("open", "framing").press("Enter")
    await arch("framing-panel", "stringing").press("Enter")
    const recovered = await material()
    assert.equal(recovered.draft, authored.draft)
    assert.deepEqual(recovered.draft_source, authored.draft_source)
    assert.equal(await page.locator("#at-rest canvas").count(),1)
    assert.equal(await $("native-string").count(),1)
    assert.deepEqual(documents, [entrance])
    assert.deepEqual(errors, [])
    cases.push({viewport:[width,height], touch, helicalExactReturn:true, fixedEye:a.helical.fixed_eye.a,
      inherited:first.native_iii.receipt, receipt, connectedReconnect:true,
      serviceRestart:process.env.PSM_RESTART_SERVICE === "1", recoveredFile:recovered.draft_source.id,
      refusals:[bad.refusal,reverse.refusal,duplicate.refusal]})
    console.log(`${width}×${height} · fixed Eye and guarded ROOMING/01 successor`)
    await page.close()
  }
} finally {
  await browser.close()
}
if (process.env.PSM_EVIDENCE) await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({build,entrance,cases},null,2) + "\n")
