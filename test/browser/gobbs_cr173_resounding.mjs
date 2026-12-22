import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const baseline = process.env.PSM_RESOUNDING_BASELINE === "1"
const exactWidth = process.env.PSM_VIEWPORT_WIDTH
const profiles = JSON.parse(await readFile(process.env.PSM_CR173_RESOUNDING_FIXTURE, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const results = []
try {
  for (const viewport of [{width: 1280, height: 920}, {width: 390, height: 844}]) {
    if (exactWidth && viewport.width !== Number(exactWidth)) continue
    const portrait = viewport.width === 390
    const context = await browser.newContext({viewport, hasTouch: portrait, reducedMotion: "reduce"})
    const page = await context.newPage()
    page.setDefaultTimeout(15000)
    const errors = []
    const actions = []
    page.on("pageerror", error => errors.push(error.message))
    page.on("websocket", socket => socket.on("framesent", ({payload}) => {
      const frame = JSON.parse(payload.toString())
      if (frame[3] !== "event") return
      const packet = frame[4]
      if (packet.event === "at-rest-native-iii") actions.push(packet.value.action)
    }))

    const $ = id => page.locator("#at-rest-" + id)
    const act = (element, keyboard = false) => keyboard ? element.press("Enter")
      : portrait ? element.tap() : element.click()
    const open = async details => {
      if (await details.getAttribute("open") === null) await act(details.locator(":scope > summary"))
    }
    const native = $("native-iii")
    const nativeAction = action => native.locator(`[data-native-iii="${action}"]`)
    const establishedPhase = phase => native.and(page.locator(`[data-phase="${phase}"]`)).waitFor()
    const viewRestored = view => page.waitForFunction(expected =>
      document.querySelector("#at-rest-aperture").dataset.view === expected, view)
    const state = () => $("hook").evaluate(node => {
      const app = window.liveSocket.owner(node).getHook(node).appliance
      const context = app.context
      return {view: app.aperture.dataset.view, selected: context.selected.id,
        generation: context.generation, phase: app.native.phase, nativeLock: app.native.token,
        materialLock: context.restep.token, detent: app.element("detent").textContent,
        turn: context.standing.turn, material: context.restep.acquired, isolated: context.restep.isolated,
        cob: context.selected.standing_cob ?? null}
    })
    const documentWidth = () => page.evaluate(() => [window.innerWidth, document.documentElement.scrollWidth])
    await page.goto(entrance)
    await open(page.locator(".phx-connected #steward-profile"))
    const form = page.locator("#steward-credentials")
    await form.locator("#profile_name").fill(profiles[portrait ? "touch" : "pointer"])
    await form.locator("#profile_password").fill("synthetic-private-passphrase")
    await Promise.all([page.waitForNavigation({waitUntil: "domcontentloaded"}),
      act(form.locator('[name="profile[action]"][value="return"]'))])
    await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)

    await open($("things"))
    await act($("choice-ninth-perch"))
    await $('aperture').and(page.locator('[data-selected="ninth-perch"][data-renderer="three"]')).waitFor()
    await open($("conjoint"))
    const tuple = $("conjoint").locator("[data-conjoint-tupleship]")
    await open(tuple)
    const handle = tuple.locator('[data-tuple-action="survey-handle"]')
    await act(handle)
    const survey = tuple.locator("[data-tuple-survey-details]")
    await survey.waitFor()
    assert.match(await survey.textContent(), /Length 6\.000000 EX-TENTS/)
    const measure = node => ({
      width: node.getBoundingClientRect().width, scrollWidth: node.scrollWidth,
      viewport: innerWidth, document: document.documentElement.scrollWidth
    })
    const pane = await survey.evaluate(measure)
    if (!baseline) assert.ok(pane.width <= pane.viewport && pane.scrollWidth <= pane.viewport, JSON.stringify(pane))
    await act(tuple.locator('[data-tuple-action="authored-addresses"]'))
    const leaves = tuple.locator("[data-tuple-curved-leaves]")
    await open(leaves)
    await leaves.locator("[data-leaves-reference]").selectOption("seat_back_front")
    const leaf = leaves.locator("[data-leaves-reading]")
    await leaf.getByText(/Seat-back/).waitFor()
    const leafPane = await leaf.evaluate(measure)
    if (!baseline) assert.ok(leafPane.width <= leafPane.viewport && leafPane.scrollWidth <= leafPane.viewport,
      JSON.stringify(leafPane))
    await act(leaves.locator(":scope > summary"))
    await act(tuple.locator('[data-tuple-action="survey-return"]'))
    await act($("conjoint").locator(":scope > summary"))
    await open(native)
    await establishedPhase("rest")
    const firstView = (await state()).view
    await act(nativeAction("touch"))
    await establishedPhase("seated")
    const entering = await state()
    assert.equal(entering.turn, 0)
    assert.equal(entering.isolated, false)
    const oldDoor = native.locator('[data-native-door="ROOMING/01"]')
    assert.equal(await oldDoor.isHidden(), true)

    let direct = null
    if (!baseline) {
      const count = actions.length
      const directPanel = $("door-regard")
      await open(directPanel)
      await act(directPanel.locator('[data-direct-door="ROOMING/01"]'), !portrait)
      const field = key => directPanel.locator(`[data-door-field="${key}"]`)
      const correct = name => act(directPanel.locator(`[data-door-correction="${name}"]`), !portrait)
      await field("door").getByText("ROOMING/01", {exact: true}).waitFor()
      const center = JSON.parse("[" + await field("center").textContent() + "]")
      await page.waitForFunction(expected =>
        JSON.parse(document.querySelector("#at-rest-aperture").dataset.view).center.every(
          (value, index) => Math.abs(value - expected[index]) < 1e-6), center)
      const centered = await state()
      assert.equal(centered.phase, "seated")
      assert.equal(centered.turn, 0)
      assert.ok(centered.cob?.point.length === 3)
      assert.equal(centered.material, null)
      assert.equal(centered.detent, "")
      assert.equal(centered.nativeLock, null)
      assert.equal(centered.materialLock, null)
      const original = await field("center").textContent()
      const tip = await field("cob").textContent()

      await correct("hold")
      await correct("preview")
      await field("proposal").getByText(/\+0\.10 EX-TENT/).waitFor()
      const displaced = await field("proposal").textContent()
      await correct("pull")
      await field("proposal").getByText(/\+0\.05 EX-TENT/).waitFor()
      const adjusted = await field("proposal").textContent()
      await correct("pull")
      await field("proposal").getByText(/ · 0\.00 EX-TENT/).waitFor()
      const corrected = await field("proposal").textContent()
      const history = await directPanel.locator("[data-door-corrections] li").allTextContents()
      assert.deepEqual(history, ["Preview 0.00 → +0.10 EX-TENT", "PULL +0.10 → +0.05 EX-TENT", "PULL +0.05 → 0.00 EX-TENT"])
      assert.equal(await field("center").textContent(), original)
      assert.equal(await field("cob").textContent(), tip)
      assert.deepEqual(await state(), centered)
      const understage = $("understage")
      await open(understage)
      await act(understage.locator('[data-understage="mixing"]'))
      await $("aperture").and(page.locator('[data-selected="gallery-floor"]')).waitFor()
      assert.equal(await directPanel.locator("[data-door-particular]").isHidden(), true)
      await act(understage.locator('[data-understage="return"]'))
      await viewRestored(centered.view)
      await field("proposal").getByText(/ · 0\.00 EX-TENT/).waitFor()
      const afterUnderstage = await state()
      assert.deepEqual({...afterUnderstage, generation: centered.generation}, centered)
      assert.deepEqual(await directPanel.locator("[data-door-corrections] li").allTextContents(), history)
      await correct("withhold")
      assert.equal(await field("proposal").textContent(), corrected)
      assert.deepEqual(await state(), afterUnderstage)
      await correct("inverse")
      assert.equal(await field("proposal").textContent(), adjusted)
      await correct("reset")
      assert.equal(await field("proposal").textContent(), corrected)
      await correct("withdraw")
      assert.equal(await directPanel.locator('[data-door-correction="pull"]').isDisabled(), true)
      assert.equal(await field("center").textContent(), original)
      assert.deepEqual(await state(), afterUnderstage)
      const width = await documentWidth()

      await correct("back")
      await viewRestored(entering.view)
      assert.equal(await directPanel.locator("[data-door-particular]").isHidden(), true)
      const returned = await state()
      assert.ok(returned.generation > entering.generation)
      assert.deepEqual({...returned, generation: entering.generation}, entering)
      assert.deepEqual(actions.slice(count), [])
      direct = {center: original, tip, displaced, adjusted, corrected, history, width,
        nativeCommands: actions.slice(count), returnedFields: true, generationAdvanced: true,
        understageRestoredCenterAndCorrections: true,
        distinguishWithholdInverseResetWithdrawBack: true}
      await act(directPanel.locator(":scope > summary"))
    }

    // The circular SWIRL uses the canvas and the existing signed release.
    const canvas = $("canvas")
    await canvas.evaluate(node => node.scrollIntoView({block:"center"}))
    const box = await canvas.boundingBox()
    const at = i => {
      const angle = i * Math.PI * 1.75 / 28
      return {x: box.x + box.width * (.5 + .18 * Math.cos(angle)),
        y: box.y + box.height * (.5 + .18 * Math.sin(angle))}
    }
    if (portrait) {
      const cdp = await context.newCDPSession(page)
      await cdp.send("Input.dispatchTouchEvent", {type:"touchStart", touchPoints:[at(0)]})
      for (let i = 1; i <= 28; i++) {
        await cdp.send("Input.dispatchTouchEvent", {type:"touchMove", touchPoints:[at(i)]})
      }
      await cdp.send("Input.dispatchTouchEvent", {type:"touchEnd", touchPoints:[]})
      await cdp.detach()
    } else {
      const start = at(0)
      await page.mouse.move(start.x, start.y)
      await page.mouse.down()
      for (let i = 1; i <= 28; i++) {
        const point = at(i)
        await page.mouse.move(point.x, point.y)
      }
      await page.mouse.up()
    }

    let swirl = {sent: actions.includes("swirl"), doorExposed: false}
    try {
      await oldDoor.waitFor({timeout: 3500})
      swirl.doorExposed = true
      await act(oldDoor)
      await $("aperture").and(page.locator('[data-selected="ROOMING/01"]')).waitFor()
      await act(nativeAction("return"))
      await viewRestored(firstView)
      const returned = await state()
      assert.equal(returned.selected, "ROOMING/01")
      assert.ok(returned.generation > entering.generation)
      assert.equal(returned.turn, entering.turn)
      assert.equal(returned.detent, entering.detent)
      assert.deepEqual(returned.material, entering.material)
      swirl = {sent: true, doorExposed: true, cameraReturned: true, nativeDoorRetained: true,
        regardRevisionAdvanced: true, turn: returned.turn}
    } catch (error) {
      if (!portrait) throw error
      const adverse = await state()
      assert.equal(adverse.turn, entering.turn)
      assert.deepEqual(adverse.material, entering.material)
      swirl = {...swirl, phase: adverse.phase, selected: adverse.selected, turn: adverse.turn,
        status: await $("native-status").textContent()}
    }
    assert.deepEqual(errors, [])
    results.push({viewport, pane, leafPane, surveyedDoorHiddenBeforeSwirl: true, direct, swirl})
    await context.close()
    await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({build, baseline, results}, null, 2) + "\n")
  }
} finally {
  await browser.close()
}
console.log("CR-173 Direct Door and same-Particular RE-SOUNDING ·", build, baseline ? "baseline" : "candidate")
