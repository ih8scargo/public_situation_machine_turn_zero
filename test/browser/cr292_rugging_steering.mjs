import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const url = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const profile = JSON.parse(await readFile(process.env.PSM_CR288_OWN_FILE, "utf8"))
const pairs = JSON.parse(await readFile(process.env.PSM_CR288_FIXTURE_FILE, "utf8"))
assert.match(url, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const errors = []
const key = "psm.rugging-regard.v1"

async function enter(name, touch = false) {
  const context = await browser.newContext({hasTouch: touch, reducedMotion: "reduce",
    viewport: touch ? {width: 390, height: 844} : {width: 1280, height: 920}})
  const page = await context.newPage()
  page.setDefaultTimeout(60000)
  page.on("pageerror", error => errors.push(error.message))
  await page.route("**/phoenix/live_reload/**", route => route.abort())
  await page.routeWebSocket(/\/phoenix\/live_reload\//, socket => socket.close())
  const press = async locator => {
    await locator.waitFor({state: "visible"})
    return touch ? locator.tap() : locator.press("Enter")
  }
  const open = async details => {
    if (await details.getAttribute("open") === null) await press(details.locator(":scope > summary"))
  }
  await page.goto(url)
  await page.locator(".phx-connected #steward-profile > summary").click()
  await page.locator("#profile_name").waitFor()
  await page.locator("#profile_name").fill(name)
  await page.locator("#profile_password").fill("synthetic-private-passphrase")
  await page.locator('#steward-credentials [value="return"]').click({noWaitAfter: true})
  const connected = async () => {
    await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
  }
  await connected()
  const state = () => page.locator("#at-rest-hook").evaluate(el => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    const {center, yaw, elevation, range, zoom} = app.model.view
    return {view: {center: center.toArray(), yaw, elevation, range, zoom},
      standing: app.context.standing, native: app.context.native_iii, selected: app.context.selected}
  })
  const rug = page.locator("#at-rest-rugging")
  const openRug = async () => {
    await open(page.locator("#at-rest-understage"))
    await open(rug)
  }
  const chooseNinth = async () => {
    await open(page.locator("#at-rest-things"))
    await press(page.locator("#at-rest-choice-ninth-perch"))
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
    await open(page.locator("#at-rest-understage"))
    await press(page.locator('[data-docent="furnishing-ask"]'))
    await press(page.locator("[data-en-purchasing-open]"))
    await open(page.locator("#at-rest-regarding-wheel"))
  }
  return {context, page, openRug, chooseNinth, rug, state, press, connected}
}

try {
  const person = await enter(profile)
  await person.openRug()
  const {page, rug, state, press} = person
  const initial = await state()
  const groundStatus = rug.locator("[data-rs-ground-status]")
  const groundRead = rug.locator("[data-rs-ground-reading]")
  await press(rug.locator('[data-rs-pose="seated"]'))
  await groundStatus.filter({hasText: /COB stands seated/}).waitFor()
  await press(rug.locator('[data-rs-pose="standing"]'))
  assert.match(await groundRead.textContent(), /radius 1.5 EX-TENTS at G. Circle comparisons reach side middles at 2 and corners.*FORE EDGE/)
  await press(rug.locator('[data-rs-pose="table"]'))
  await groundStatus.filter({hasText: /COB stands UP BY ONE/}).waitFor()
  await press(rug.locator('[data-rs-pose="underside"]'))
  await groundStatus.filter({hasText: /REAL PRETEND TERRESTRIAL COMPUTER/}).waitFor()
  await press(rug.locator('[data-rs-pose="seated"]'))
  await rug.locator("[data-rs-quarter]").selectOption("1")
  await groundStatus.filter({hasText: /Quarter 1/}).waitFor()
  const heldEye = await state()
  await rug.locator("[data-rs-counter]").uncheck()
  assert.notDeepEqual((await state()).view, heldEye.view)
  const left = await state()
  await press(rug.locator('[data-rs-action="away"]'))
  assert.deepEqual((await state()).view, initial.view)
  await press(rug.locator('[data-rs-action="resume"]'))
  assert.deepEqual((await state()).view, left.view)
  await press(rug.locator('[data-rs-action="keep"]'))
  await groundStatus.filter({hasText: /saved for Return in this tab/}).waitFor()
  const token = await page.evaluate(key => sessionStorage.getItem(key), key)
  assert.ok(token && !token.includes("quarter"))
  await page.reload()
  await person.connected()
  await person.openRug()
  await press(rug.locator('[data-rs-action="recall"]'))
  await groundStatus.filter({hasText: /saved target and camera are recovered/}).waitFor()
  assert.deepEqual((await state()).view, left.view)
  assert.equal(await rug.locator("[data-rs-quarter]").inputValue(), "1")
  assert.equal(await rug.locator("[data-rs-counter]").isChecked(), false)
  const returned = await state()
  assert.equal(returned.standing.turn, initial.standing.turn)
  assert.equal(returned.standing.sequence, initial.standing.sequence)

  await person.chooseNinth()
  const wheel = page.locator("#at-rest-regarding-wheel")
  const rotorStatus = wheel.locator("[data-rs-wheel-status]")
  const incoming = await state()
  assert.equal(await wheel.locator("[data-rs-target] option").count(), 9)
  await wheel.locator("[data-rs-target]").selectOption("table")
  await rotorStatus.filter({hasText: /TABLE · bearing/}).waitFor()
  await wheel.locator('[data-rs-steer="previous"]').click()
  await rotorStatus.filter({hasText: /Projectioning Crossing · bearing/}).waitFor()
  await wheel.locator('[data-rs-steer="next"]').click()
  await rotorStatus.filter({hasText: /TABLE · bearing/}).waitFor()
  const steered = await state()
  assert.notDeepEqual(steered.view, incoming.view)
  assert.deepEqual(steered.selected, incoming.selected)
  assert.deepEqual(steered.native, incoming.native)
  const wheelAccount = await rotorStatus.textContent()
  await page.setViewportSize({width: 390, height: 844})
  assert.equal(await rotorStatus.textContent(), wheelAccount)
  await press(wheel.locator('[data-rs-action="return"]'))
  assert.deepEqual((await state()).view, incoming.view)
  assert.equal(await wheel.locator("[data-rs-target]").inputValue(), "ground")
  await press(wheel.locator('[data-rs-action="recall"]'))
  await rotorStatus.filter({hasText: /different owner, source or occasion/}).waitFor()
  await person.context.close()

  const other = await enter(pairs[0].pupil, true)
  await other.openRug()
  await other.page.evaluate(({key, token}) => sessionStorage.setItem(key, token), {key, token})
  await other.press(other.rug.locator('[data-rs-action="recall"]'))
  await other.rug.locator("[data-rs-ground-status]").filter({hasText: /different owner, source or occasion/}).waitFor()
  await other.chooseNinth()
  const otherWheel = other.page.locator("#at-rest-regarding-wheel")
  const beforeTouch = await other.state()
  await other.press(otherWheel.locator('[data-rs-steer="next"]'))
  await otherWheel.locator("[data-rs-wheel-status]").filter({hasText: /Seat · bearing/}).waitFor()
  await other.press(otherWheel.locator('[data-rs-action="return"]'))
  assert.deepEqual((await other.state()).view, beforeTouch.view)
  await other.context.close()
  assert.deepEqual(errors, [])
  console.log(JSON.stringify({build, seating: true, awayAndResume: true, reload: true,
    ownerRefusal: true, staleSource: true, keyboardWheel: true, touchWheel: true, pointerWheel: true, turn: 0}))
} finally {
  await browser.close()
}
