import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const profiles = JSON.parse(await readFile(process.env.PSM_CR172_FIRST_FIXTURE, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})

async function witness(input) {
  const touch = input === "touch"
  const context = await browser.newContext({
    viewport: touch ? {width: 390, height: 844} : {width: 1280, height: 920},
    hasTouch: touch, reducedMotion: "reduce"
  })
  const page = await context.newPage()
  const errors = []
  page.on("pageerror", error => errors.push(error.message))
  await page.goto(entrance)
  const credentials = page.locator(".phx-connected #steward-profile")
  if (await credentials.getAttribute("open") === null) await credentials.locator(":scope > summary").press("Enter")
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(profiles[input])
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([page.waitForNavigation({waitUntil: "domcontentloaded"}), form.locator('[value="return"]').click()])
  await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)

  const native = page.locator("#at-rest-native-iii")
  const canvas = page.locator("#at-rest-canvas")
  const hook = page.locator("#at-rest-hook")
  const status = page.locator("#at-rest-first-touch-purchase")
  const action = name => native.locator(`[data-native-iii="${name}"]`)
  const material = () => hook.evaluate(node => {
    const app = window.liveSocket.owner(node).getHook(node).appliance
    return {turn: app.context.standing.turn, acquired: app.context.restep.acquired}
  })
  const entering = await material()
  await native.locator(":scope > summary").press("Enter")
  await action("touch").waitFor()
  const staleRefusal = await hook.evaluate(node => {
    const app = window.liveSocket.owner(node).getHook(node).appliance
    const {scope, geometry_revision} = app.context
    return new Promise(resolve => app.hook.pushEvent("at-rest-native-iii",
      {action: "touch", scope, geometry_revision, receiver_revision: ["stale-synthetic-control"]},
      reply => resolve(reply.refusal)))
  })
  assert.match(staleRefusal, /signed native context has changed/)
  assert.deepEqual(await material(), entering)

  let cancelled = false
  const aperture = page.locator("#at-rest-aperture")
  let previousView = await aperture.getAttribute("data-view")
  if (input === "keyboard") {
    await action("touch").press("Enter")
  } else {
    const things = page.locator("#at-rest-things")
    if (await things.getAttribute("open") === null) await things.locator(":scope > summary").press("Enter")
    await page.locator("#at-rest-choice-seated-human").press("Enter")
    await page.locator('#at-rest-aperture[data-selected="seated-human"]').waitFor()
    await page.locator("#at-rest-center").press("Enter")
    await page.locator("#at-rest-isolate").press("Enter")
    await page.locator('#at-rest-isolate[aria-pressed="true"]').waitFor()
    await canvas.evaluate(node => node.scrollIntoView({block: "center"}))
    previousView = await aperture.getAttribute("data-view")
    const target = await hook.evaluate(node => {
      const app = window.liveSocket.owner(node).getHook(node).appliance
      const rect = app.canvas.getBoundingClientRect()
      for (let row = 2; row < 58; row++) {
        for (let column = 2; column < 58; column++) {
          const x = rect.left + rect.width * column / 60
          const y = rect.top + rect.height * row / 60
          if (document.elementFromPoint(x, y) === app.canvas &&
              app.hitIds({clientX: x, clientY: y})[0] === "seated-human") return {x, y}
        }
      }
    })
    assert.ok(target, "The native seated landmark is visible at the entered canvas")
    if (touch) {
      const cdp = await context.newCDPSession(page)
      await cdp.send("Input.dispatchTouchEvent", {type: "touchStart", touchPoints: [target]})
      await cdp.send("Input.dispatchTouchEvent", {type: "touchCancel", touchPoints: []})
      assert.equal(await status.textContent(), "")
      cancelled = true
      await page.touchscreen.tap(target.x, target.y)
    } else {
      await page.mouse.move(target.x, target.y)
      await page.mouse.down()
      await canvas.dispatchEvent("pointercancel", {pointerId: 1, bubbles: true})
      await page.mouse.up()
      assert.equal(await status.textContent(), "")
      cancelled = true
      await page.mouse.click(target.x, target.y)
    }
  }

  await status.getByText(/No material TURN/).waitFor()
  const first = await status.textContent()
  assert.match(first, input === "keyboard" ? /Screen ray.*unavailable/ :
    /registered landmark trace.*signed elevation/)
  assert.deepEqual(await material(), entering)
  await action("touch").waitFor({state: "hidden"})
  if (input !== "keyboard") await page.locator("#at-rest-isolate").press("Enter")
  const controls = await hook.evaluate(node => {
    const app = window.liveSocket.owner(node).getHook(node).appliance
    const rect = app.canvas.getBoundingClientRect()
    const source = JSON.parse(app.element("first-touch-purchase").dataset.monitor)
    const cameraRay = app.ray.ray.clone()
    const at = (u, v, direction = 1) => {
      const z = source.faces.A.origin[2]
      const [x, y] = source.faces.A.origin
      const origin = cameraRay.origin.clone().set(x + u * source.dimensions[0], y + v * source.dimensions[1], z - 2)
      const ray = cameraRay.clone().set(origin, cameraRay.direction.clone().set(0, 0, direction))
      const event = {clientX: rect.left + rect.width / 2, clientY: rect.top + rect.height / 2}
      return app.firstTouchOffset(event, ray)
    }
    return {center: at(0, 0), offCenter: at(.25, -.25), repeated: at(.25, -.25), outside: at(.75, 0), opposite: at(0, 0, -1)}
  })
  assert.deepEqual(controls.center.uv, [.5, .5])
  assert.deepEqual(controls.offCenter.uv, [.75, .25])
  assert.deepEqual(controls.offCenter, controls.repeated)
  assert.ok(controls.offCenter.inverseResidual < 1e-10)
  assert.match(controls.outside.refusal, /misses the finite Monitor/)
  assert.match(controls.opposite.refusal, /No forward Monitor face intersection/)
  assert.match(first, input === "keyboard" ? /particular OFFSET unavailable/ : /Monitor UV|Monitor face intersection|misses the finite Monitor/)

  if (!touch) {
    await canvas.evaluate(node => node.scrollIntoView({block: "center"}))
    const bounds = await canvas.boundingBox()
    for (let i = 0; i <= 28; i++) {
      const theta = i * Math.PI * 1.75 / 28
      await page.mouse.move(bounds.x + bounds.width * (.5 + .18 * Math.cos(theta)),
        bounds.y + bounds.height * (.5 + .18 * Math.sin(theta)))
      if (i === 0) await page.mouse.down()
    }
    await page.mouse.up()
    const door = native.getByRole("button", {name: "Door 1", exact: true})
    await door.waitFor()
    assert.equal(await door.getAttribute("aria-pressed"), "false")
    if (input === "keyboard") await door.press("Enter")
    else await door.click()
    await page.locator('#at-rest-aperture[data-selected="ROOMING/01"]').waitFor()
    await action("door").waitFor()
    assert.deepEqual(await material(), entering)
  }

  await action("return").press("Enter")
  assert.equal(await status.textContent(), "")
  await page.waitForFunction(enteringView =>
    document.querySelector("#at-rest-aperture").dataset.view === enteringView, previousView)
  assert.deepEqual(await material(), entering)
  assert.deepEqual(errors, [])
  await context.close()
  return {input, first, controls, cancelled, staleRefusal, swirlAndSeparateDoor: !touch, materialRetained: true, exactView: true}
}

try {
  const observations = []
  for (const input of ["keyboard", "pointer", "touch"]) observations.push(await witness(input))
  await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({build, observations}))
  console.log("CR-172 native first touch and separate Door ·", build)
} finally {
  await browser.close()
}
