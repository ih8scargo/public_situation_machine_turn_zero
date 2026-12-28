import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const url = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
assert.match(url, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[0-9a-f]{40}$/)
const profiles = JSON.parse(await readFile(process.env.PSM_INAUGURAL_PROFILES, "utf8"))
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const layouts = [
  {method: "pointer", mode: "pointer-control", viewport: {width: 1440, height: 900}},
  {method: "phone", mode: "touch-control", viewport: {width: 390, height: 844}},
  {method: "keyboard", mode: "keyboard-or-assistive", viewport: {width: 900, height: 900}}
]

async function replay({method, mode, viewport}) {
  const context = await browser.newContext({viewport, hasTouch: method === "phone", reducedMotion: "reduce"})
  try {
    const page = await context.newPage()
    page.setDefaultTimeout(16000)
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    await page.route("**/phoenix/live_reload/**", route => route.abort())
    await page.routeWebSocket(/\/phoenix\/live_reload\//, socket => socket.close())
    const press = locator => method === "keyboard" ? locator.press("Enter") :
      method === "phone" ? locator.tap() : locator.click()
    const panel = page.locator("#at-rest-native-iii")
    const action = name => panel.locator(`button[data-native-iii="${name}"]`)
    const touch = action("touch")
    const hook = page.locator("#at-rest-hook")
    const status = page.locator("#at-rest-first-touch-purchase")
    const read = () => hook.evaluate(node => {
      const app = window.liveSocket.owner(node).getHook(node).appliance
      return {
        native: app.context.native_iii, turn: app.context.standing.turn,
        view: {center: app.model.view.center.toArray(), yaw: app.model.view.yaw, pitch: app.model.view.pitch,
          range: app.model.view.range, zoom: app.model.view.zoom},
        rooming: app.roomingRegard?.reading.room.id ?? null,
        withheld: app.roomingRegard?.withheld ?? false,
        tableCamera: app.roomingRegard?.tableCamera ?? false
      }
    })
    const send = (action, fields = {}) => hook.evaluate((node, {action, fields}) => {
      const app = window.liveSocket.owner(node).getHook(node).appliance
      return new Promise(resolve => app.sendPreference("at-rest-native-iii", {action, ...fields}, reply => {
        if (reply.context) app.acceptReply({context: reply.context})
        resolve(reply)
      }))
    }, {action, fields})
    const waitPhase = phase => page.waitForFunction(phase => {
      const node = document.querySelector("#at-rest-hook")
      return window.liveSocket?.owner(node)?.getHook(node)?.appliance?.context?.native_iii?.phase === phase
    }, phase)

    assert.equal((await page.goto(url)).status(), 200)
    await page.locator(".phx-connected #steward-profile > summary").click()
    const form = page.locator("#steward-credentials")
    await form.locator("#profile_name").fill(profiles[method])
    await form.locator("#profile_password").fill("synthetic-private-passphrase")
    await form.locator('[name="profile[action]"][value="return"]').click()
    await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    await press(panel.locator(":scope > summary"))
    await touch.waitFor()
    await waitPhase("rest")
    const before = await read()
    assert.equal(before.native.first_touch, null)
    assert.equal(before.native.successor, null)
    assert.equal(before.native.token, null)

    await press(touch)
    await waitPhase("seated")
    await page.waitForFunction(() => /FIRST TOUCH occasion/.test(
      document.querySelector("#at-rest-first-touch-purchase")?.textContent ?? ""))
    const captured = await read()
    const first = captured.native.first_touch
    const visible = await status.textContent()
    assert.equal(first.mode, mode)
    assert.equal(first.turn, 0)
    assert.equal(first.materialEffect, "none")
    assert.equal(first.presentation.finitePoint, null)
    assert.deepEqual(first.halves.map(half => half.extent), [0.5, 0.5])
    assert.ok(first.halves.every(half => half.actualEndpoint === null && half.materialTransferred === false))
    assert.equal(first.chaining.actualJoint, null)
    assert.equal(first.poofingCrossLock, null)
    assert.equal(captured.native.bar, null)
    assert.equal(captured.native.bar_available, false)
    assert.equal(captured.native.successor, null)
    assert.equal(captured.native.token, null)
    assert.equal(captured.turn, before.turn)
    await touch.waitFor({state: "hidden"})
    const duplicate = await send("touch")
    assert.match(duplicate.refusal, /TOUCH requires AT REST/)
    assert.deepEqual((await read()).native.first_touch, first)

    await press(action("return"))
    const returned = await read()
    assert.deepEqual(returned.view, before.view)
    assert.deepEqual(returned.native.first_touch, first)
    assert.equal(returned.turn, before.turn)

    const things = page.locator("#at-rest-things")
    if (await things.getAttribute("open") === null) await press(things.locator(":scope > summary"))
    await press(page.locator('[id="at-rest-choice-ROOMING/01"]'))
    await page.locator('#at-rest-aperture[data-selected="ROOMING/01"]').waitFor()
    const selected = await read()
    await press(action("regard-rooming"))
    await action("rooming-camera").waitFor()
    assert.equal((await read()).rooming, "ROOMING/01")
    await press(action("rooming-camera"))
    assert.equal((await read()).tableCamera, true)
    assert.deepEqual((await read()).native.first_touch, first)
    assert.equal(await page.locator("#at-rest-rooming-route-withhold").isVisible(), false)
    await press(action("back-gallery"))
    assert.deepEqual((await read()).view, selected.view)

    const samples = Array.from({length: 9}, (_, index) => {
      const angle = index * Math.PI / 5
      return [275 + 90 * Math.cos(angle), 272 + 90 * Math.sin(angle)]
    })
    const within = await send("swirl", {samples})
    assert.equal(within.context.native_iii.phase, "within")
    await waitPhase("within")
    const beforeWithhold = await read()
    await press(action("regard-rooming"))
    await action("rooming-camera").waitFor()
    await press(page.locator("#at-rest-rooming-route-withhold"))
    await page.waitForFunction(() => /Withheld proposed mark/.test(
      document.querySelector("#at-rest-rooming-route-reading")?.textContent ?? ""))
    const withheld = await read()
    assert.equal(withheld.withheld, true)
    assert.equal(withheld.turn, before.turn)
    assert.equal(withheld.native.token, null)
    assert.deepEqual(withheld.native.first_touch, first)
    assert.match(await page.locator("#at-rest-rooming-route-reading").textContent(), /Withheld proposed mark/)
    await press(action("back-gallery"))
    const afterRegard = await read()
    assert.equal(afterRegard.rooming, null)
    assert.deepEqual(afterRegard.view, beforeWithhold.view)
    assert.deepEqual(afterRegard.native.first_touch, first)

    const relinquish = page.locator("#at-rest-first-holding-release")
    await press(relinquish.locator(":scope > summary"))
    await action("relinquish-holding").waitFor()
    await press(action("relinquish-holding"))
    await page.locator("#at-rest-first-holding-receipt").waitFor()
    const released = await read()
    assert.deepEqual(released.native.first_touch, first)
    assert.equal(released.native.holding_release.firstTouchOccasion, first.occasion)
    assert.equal(released.native.holding_release.materialEffect, "none")
    assert.equal(released.turn, before.turn)

    await page.reload()
    await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
    await waitPhase("within")
    const reloaded = await read()
    assert.deepEqual(reloaded.native.first_touch, first)
    assert.deepEqual(reloaded.native.holding_release, released.native.holding_release)
    assert.equal(reloaded.turn, before.turn)
    assert.deepEqual(errors, [])
    return {
      method, viewport, before: before.native.phase, after: captured.native.phase,
      input: first.mode, touchTurn: first.turn, shownAcknowledgment: visible,
      touchPlanePoint: first.presentation.finitePoint, physicalFinger: first.actualFinger,
      preparedHalves: first.halves.map(({id, extent, preparedReference}) => ({id, extent, A: preparedReference.A})),
      actualJoint: first.chaining.actualJoint, bar: captured.native.bar,
      barAvailable: captured.native.bar_available, successor: captured.native.successor,
      materialLock: captured.native.token, standingTurnUnchanged: true,
      duplicateRefusal: duplicate.refusal, backRestoredView: true, backPreservedOccurrence: true,
      selectedRooming: "ROOMING/01", tableCameraPreservedOccurrence: true,
      seatedWithholdControlVisible: false, withinEntry: "native signed SWIRL samples",
      withholdWithinPreservedOccurrence: true, galleryBackRestoredView: true,
      ownerRelinquished: true, originalRetainedAcrossReload: true, pageErrors: errors
    }
  } finally {
    await context.close()
  }
}

try {
  const readings = []
  for (const layout of layouts) readings.push(await replay(layout))
  console.log(JSON.stringify({build, route: "/machine/at-rest", readings}, null, 2))
} finally {
  await browser.close()
}
