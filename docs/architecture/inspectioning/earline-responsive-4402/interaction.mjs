import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT ?? "playwright")
const origin = "http://127.0.0.1:4402"
const build = "4dde8dabdff74ac4e0be3b0b33dcd15decf2eddd"
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})

async function rehearse(width, height, touch) {
  const ctx = await browser.newContext({viewport: {width, height}, hasTouch: touch})
  const actions = [], denied = [], errors = [], timingsMs = {}
  let isolatedPreference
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
      if (row[3] === "event" && row[4]?.event === "at-rest-arrange") {
        isolatedPreference = row[4].value
        return
      }
      if (row[3] === "event" && !["at-rest-context", "at-rest-regard"].includes(row[4]?.event)) {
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
    const aperture = page.locator("#at-rest-aperture")
    const enteredObserver = await aperture.getAttribute("data-view")
    let started = performance.now()
    await door.focus()
    await page.keyboard.press("Space")
    await page.waitForFunction(() => /Surveyed Door 1/.test(document.querySelector("#at-rest-rehearsal-status").textContent))
    timingsMs.firstPocketing = performance.now() - started
    started = performance.now()
    await canvas.press("ArrowLeft")
    await page.waitForFunction(before => document.querySelector("#at-rest-aperture").getAttribute("data-view") !== before, enteredObserver)
    timingsMs.pivot = performance.now() - started
    const secondDoor = panel.locator('[data-rehearsal="door"][data-door="ROOMING/02"]')
    started = performance.now()
    await secondDoor.focus()
    await page.keyboard.press("Space")
    await page.waitForFunction(() => /no signed Pocketing/.test(document.querySelector("#at-rest-rehearsal-status").textContent))
    timingsMs.nextDoorRefusal = performance.now() - started
    const nextDoorRefusal = (await status.textContent()).trim()
    await canvas.press("Home")
    await page.waitForFunction(before => document.querySelector("#at-rest-aperture").getAttribute("data-view") === before, enteredObserver)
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
    assert.deepEqual(actions, ["touch", "swirl", "swirl", "door", "door", "lock", "reset", "touch", "swirl", "reset"])
    await panel.locator("summary").press("Enter")
    await canvas.scrollIntoViewIfNeeded()
    const el = page.locator("#at-rest-hook")
    const probe = async (requested = null) => el.evaluate((hook, requested) => {
      const appliance = window.liveSocket.owner(hook).getHook(hook).appliance
      const bounds = appliance.canvas.getBoundingClientRect()
      const width = Math.min(bounds.right, innerWidth)
      const height = Math.min(bounds.bottom, innerHeight)
      for (let y = Math.max(bounds.top, 0) + 7; y < height - 7; y += 7) {
        for (let x = Math.max(bounds.left, 0) + 7; x < width - 7; x += 7) {
          if (document.elementFromPoint(x, y) !== appliance.canvas) continue
          const source = appliance.hitIds({clientX: x, clientY: y}).find(id =>
            requested ? id === requested : !appliance.things.get(id)?.registration.out_bearing)
          if (source) return {source, point: {x, y}}
        }
      }
      return null
    }, requested)
    const initial = await probe()
    assert.ok(initial, "Visible native source with a Consoling section")
    const {source} = initial
    await el.evaluate((hook, source) => window.liveSocket.owner(hook).getHook(hook).appliance.select(source), source)
    await page.waitForFunction(source => {
      const hook = document.querySelector("#at-rest-hook")
      return window.liveSocket.owner(hook).getHook(hook).appliance.selected === source
    }, source)
    const target = await probe(source)
    assert.ok(target, `Visible canvas location for ${source}`)
    const {point} = target
    const opened = () => el.evaluate((hook, source) =>
      window.liveSocket.owner(hook).getHook(hook).appliance.offsets.get(source).openPreference === true, source)
    await el.evaluate((hook, source) => {
      const appliance = window.liveSocket.owner(hook).getHook(hook).appliance
      appliance.offsets.get(source).openPreference = false
      appliance.placeLabelsIfReady()
    }, source)
    assert.equal(await opened(), false)
    started = performance.now()
    if (touch) await cdp.send("Input.dispatchTouchEvent", {type: "touchStart", touchPoints: [point]})
    else {
      await page.mouse.move(point.x, point.y)
      await page.mouse.down()
    }
    try {
      await page.waitForFunction(source => {
        const el = document.querySelector("#at-rest-hook")
        return window.liveSocket.owner(el).getHook(el).appliance.offsets.get(source).openPreference === true
      }, source, {timeout: 2500, polling: "raf"})
      timingsMs.longPress = performance.now() - started
    } finally {
      if (touch) await cdp.send("Input.dispatchTouchEvent", {type: "touchEnd", touchPoints: []})
      else await page.mouse.up()
    }
    assert.equal(isolatedPreference?.address, source)
    assert.ok(isolatedPreference?.changes.expanded)
    assert.equal(await main.getAttribute("data-standing"), standing)
    assert.deepEqual(denied, [])
    assert.deepEqual(errors, [])
    return {build, viewport: [width, height], touch, route: "/machine/at-rest",
      shortRefusal, nextDoorRefusal, timingsMs, longPress: {source, preferenceBlocked: true}, canceledTouchRestoredSeated: touch, signedSwirlAndKeyboardReplay: true,
      surveyedDoorAndProspectiveLock: true, returnedAtRestWithStandingHeld: true, actions}
  } finally { await ctx.close() }
}

try {
  const cases = []
  for (const viewport of [[1280, 900, false], [390, 844, true]]) cases.push(await rehearse(...viewport))
  await writeFile(process.argv[2], JSON.stringify({origin, cases}, null, 2) + "\n")
} finally { await browser.close() }
