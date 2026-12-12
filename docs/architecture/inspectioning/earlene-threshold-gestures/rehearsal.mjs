import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT ?? "playwright")
const origin = "http://127.0.0.1:4400"
const build = "241d61a88a580ba00dc1bfe206568cb56e92a969"
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})

async function rehearse(width, height, touch) {
  const ctx = await browser.newContext({viewport: {width, height}, hasTouch: touch})
  const actions = [], denied = [], errors = []
  await ctx.route("**/*", route => {
    const request = route.request()
    if (new URL(request.url()).origin === origin && ["GET", "HEAD"].includes(request.method())) return route.continue()
    denied.push(request.method())
    return route.abort()
  })
  await ctx.routeWebSocket("**/live/websocket*", socket => {
    const endpoint = socket.connectToServer()
    socket.onMessage(message => {
      const row = JSON.parse(String(message))
      if (row[3] === "event" && row[4]?.event !== "at-rest-context") {
        if (row[4]?.event !== "at-rest-rehearsal") { denied.push(row[4]?.event); return }
        actions.push(row[4].value.action)
      }
      endpoint.send(message)
    })
    endpoint.onMessage(message => socket.send(message))
  })

  try {
    const page = await ctx.newPage()
    page.setDefaultTimeout(8000)
    const cdp = touch ? await ctx.newCDPSession(page) : null
    page.on("pageerror", error => errors.push(error.name))
    await page.goto(origin + "/machine/at-rest")
    const main = page.locator("#at-rest"), panel = page.locator("#at-rest-coming-aboard")
    const canvas = page.locator("#at-rest-canvas"), status = page.locator("#at-rest-rehearsal-status")
    const expectPhase = phase => page.waitForFunction(phase =>
      document.querySelector("#at-rest-coming-aboard").dataset.phase === phase, phase)
    const act = async (action, extra = "") => {
      const button = panel.locator(`[data-rehearsal="${action}"]${extra}`)
      await button.waitFor()
      return touch ? button.tap() : button.click()
    }
    await page.waitForFunction(() => window.liveSocket?.isConnected() &&
      document.querySelector("#at-rest-aperture").dataset.renderer === "three")
    assert.equal(await main.getAttribute("data-build"), build)
    const standing = await main.getAttribute("data-standing")
    assert.equal(JSON.parse(standing).identity, "fresh")
    const packet = await main.getAttribute("data-encompassing-context")
    await panel.locator("summary").press("Enter")
    await act("touch")
    await expectPhase("seated")

    async function draw(turns, cancel = false) {
      await canvas.scrollIntoViewIfNeeded()
      const box = await canvas.boundingBox()
      const position = fraction => {
        const angle = Math.PI / 2 + 2 * Math.PI * turns * fraction
        return {x: Math.round(box.x + box.width * (.5 + .25 * Math.cos(angle))),
          y: Math.round(box.y + box.height * (.5 + .25 * Math.sin(angle)))}
      }
      const start = position(0)
      assert.equal(await page.evaluate(({x,y}) => document.elementFromPoint(x,y)?.id, start), "at-rest-canvas")
      if (touch) await cdp.send("Input.dispatchTouchEvent", {type: "touchStart", touchPoints: [start]})
      else {
        await page.mouse.move(start.x, start.y)
        await page.mouse.down()
      }
      for (let index = 1; index <= 24; index++) {
        const point = position(index / 24)
        if (touch) await cdp.send("Input.dispatchTouchEvent", {type: "touchMove", touchPoints: [point]})
        else await page.mouse.move(point.x, point.y)
      }
      if (touch) await cdp.send("Input.dispatchTouchEvent", {
        type: cancel ? "touchCancel" : "touchEnd", touchPoints: []
      })
      else await page.mouse.up()
    }

    await draw(.23)
    await page.waitForFunction(() =>
      /stopped short/.test(document.querySelector("#at-rest-rehearsal-status").textContent))
    const shortRefusal = await status.textContent()
    assert.equal(await panel.getAttribute("data-phase"), "seated")
    if (touch) {
      await draw(.9, true)
      assert.equal(await panel.getAttribute("data-phase"), "seated")
      assert.deepEqual(actions, ["touch", "swirl"])
    }
    await draw(.9)
    await expectPhase("within")
    const door = panel.locator('[data-rehearsal="door"][data-door="ROOMING/01"]')
    await door.focus()
    await page.keyboard.press("Space")
    await page.waitForFunction(() => /Surveyed Door 1/.test(document.querySelector("#at-rest-rehearsal-status").textContent))
    await act("lock")
    await page.waitForFunction(() => /Rehearsal LOCK/.test(document.querySelector("#at-rest-rehearsal-status").textContent))
    await act("reset")
    await expectPhase("rest")
    await act("touch")
    await expectPhase("seated")
    await panel.locator('[data-rehearsal="swirl"]').press("Enter")
    await expectPhase("within")
    await act("reset")
    await expectPhase("rest")
    assert.equal(await main.getAttribute("data-standing"), standing)
    assert.equal(await main.getAttribute("data-encompassing-context"), packet)
    assert.deepEqual(actions, ["touch", "swirl", "swirl", "door", "lock", "reset", "touch", "swirl", "reset"])
    assert.deepEqual(denied, [])
    assert.deepEqual(errors, [])
    return {build, viewport: [width, height], touch, route: "/machine/at-rest",
      shortRefusal, canceledTouchRestoredSeated: touch, signedSwirlAndKeyboardReplay: true,
      surveyedDoorAndProspectiveLock: true, returnedAtRestWithStandingHeld: true, actions}
  } finally { await ctx.close() }
}

try {
  const cases = []
  for (const viewport of [[1280, 900, false], [390, 844, true]]) cases.push(await rehearse(...viewport))
  await writeFile(process.argv[2], JSON.stringify({origin, cases}, null, 2) + "\n")
} finally { await browser.close() }
