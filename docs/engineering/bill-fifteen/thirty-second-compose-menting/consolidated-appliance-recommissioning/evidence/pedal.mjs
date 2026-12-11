import assert from "node:assert/strict"

const url = new URL(process.env.PSM_BROWSER_MACHINE_URL)
assert.equal(url.hostname, "127.0.0.1")
assert.ok(["4373", "4374"].includes(url.port), "Use isolated disposable Standing.")
const expected = process.env.THIRTIETH_EXPECT_BUILD
assert.match(expected, /^[0-9a-f]{40}$/)
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const results = []
try {
  for (const viewport of [{width:1180,height:920},{width:390,height:844}]) {
    const page = await browser.newPage({viewport, hasTouch:true})
    page.setDefaultTimeout(10000)
    const aperture = page.locator("#at-rest-aperture")
    const panel = page.locator("#at-rest-architecture")
    const control = (name, value) => panel.locator(
      `[data-architecture="${name}"]` + (value ? `[data-value="${value}"]` : ""))
    const pedal = control("furnishing-pedal")
    const read = () => aperture.getAttribute("data-furnishing-reading").then(JSON.parse)
    const view = () => aperture.getAttribute("data-view")
    const standing = () => page.locator("#at-rest").getAttribute("data-standing")
    const waitFor = (label, pressed) => page.waitForFunction(({label, pressed}) => {
      const el = document.querySelector("#at-rest-aperture")
      const state = JSON.parse(el.dataset.furnishingReading ?? "null")
      return state?.mode === "pedal" && state.pressed === pressed &&
        state.point.every((n, i) => n === state.pedal.contact[label][i]) &&
        document.querySelector("#at-rest-furnishing-pedal").getAttribute("aria-pressed") === String(pressed)
    }, {label, pressed}, {polling:25})
    assert.equal(await (await page.request.get(new URL("/machine/status",url).href)).text(), "PSM private appliance " + expected)
    assert.equal((await page.goto(url.href)).status(),200)
    await page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), expected)
    await panel.locator("summary").click()
    await control("open","framing").press("Enter")
    await aperture.and(page.locator("[data-architecture-reading]")).waitFor()
    const priorView = await view()
    const priorStanding = await standing()
    const opener = control("furnishing-open","pedal")
    await opener.press("Enter")
    await waitFor("from",false)
    const initial = await read()
    assert.equal(initial.pedal.opposite_support.mounted_contact,null)
    assert.equal(initial.pedal.native_refusal.margin,-0.15)

    await pedal.evaluate(el => {
      const root = el.closest("#at-rest")
      const read = () => JSON.parse(document.querySelector("#at-rest-aperture").dataset.furnishingReading)
      window.pedalEvents = []
      for (const type of ["keydown", "keyup", "click", "pointerdown", "pointerup", "pointercancel"]) {
        root.addEventListener(type, event => {
          if (event.target !== el) return
          const state = read()
          window.pedalEvents.push({type, detail:event.detail, key:event.key, pointerType:event.pointerType,
            pressed:state.pressed, point:state.point})
        })
      }
    })

    await pedal.press("Enter")
    await waitFor("from",false)
    assert.match((await read()).status,/opposite Foot support comparison before pressing/)
    await control("furnishing-support").press("Enter")
    await page.waitForFunction(() => JSON.parse(document.querySelector("#at-rest-aperture").dataset.furnishingReading).support,
      undefined, {polling:25})

    const transitions = []
    for (const [label, next] of [["toward",true],["from",false]]) {
      await pedal.press("Space")
      const immediate = await read()
      await waitFor(label,next)
      transitions.push({label, immediate_pressed:immediate.pressed, settled_pressed:next})
    }

    await pedal.hover()
    await page.mouse.down()
    await waitFor("toward",true)
    await page.mouse.up()
    await waitFor("from",false)

    await pedal.tap()
    await waitFor("from",false)
    const events = await page.evaluate(() => window.pedalEvents)
    const touch = events.filter(event => event.pointerType === "touch" && event.type.startsWith("pointer"))
    assert.ok(touch.some(event => event.type === "pointerdown" && event.pressed))
    assert.ok(touch.some(event => event.type === "pointerup" && !event.pressed))

    await pedal.hover()
    await page.mouse.down()
    await pedal.evaluate(el => {
      const app = window.liveSocket.owner(el).getHook(document.querySelector("#at-rest-hook")).appliance
      const pointer = app.furnishingPress
      if (!el.hasPointerCapture(pointer)) throw new Error("The Pedal lacks its captured pointer")
      el.dispatchEvent(new PointerEvent("pointercancel", {pointerId:pointer}))
    })
    await page.mouse.up()
    await waitFor("from",false)
    assert.equal((await read()).pedal.receipt,null)
    await control("furnishing-return").press("Enter")
    await page.waitForFunction(value => document.querySelector("#at-rest-aperture").dataset.view === value,
      priorView, {polling:25})
    assert.equal(await standing(),priorStanding)
    assert.ok(await opener.evaluate(el => el === document.activeElement))
    results.push({viewport, transitions, events, from:initial.pedal.contact.from, toward:initial.pedal.contact.toward,
      travel:initial.pedal.contact.travel, support_mounted:false, standing_held:true, exact_return:true})
    await page.close()
  }
  console.log(JSON.stringify({build:expected,results},null,2))
} finally {
  await browser.close()
}
