import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const profiles = JSON.parse(await readFile(process.env.PSM_HERE_FIXTURE, "utf8"))
const build = process.env.THIRTIETH_EXPECT_BUILD
const url = process.env.PSM_BROWSER_MACHINE_URL
assert.match(build, /^[a-f0-9]{40}$/)
assert.match(url, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const pointB = ([x, y, z]) => [x + 3, z + 5.02, 0.4 - y]
const close = (actual, expected) =>
  actual.forEach((value, index) => assert.ok(Math.abs(value - expected[index]) < 1e-8))

async function check(owner, name, touch) {
  const page = await browser.newPage({
    viewport: touch ? {width: 390, height: 844} : {width: 1280, height: 920},
    hasTouch: touch, reducedMotion: "reduce"
  })
  const errors = []
  page.on("pageerror", error => errors.push(error.message))
  page.setDefaultTimeout(30000)
  const element = id => page.locator("#at-rest-" + id)
  const use = control => touch ? control.tap() : control.click()
  const disclose = async details => {
    if (await details.getAttribute("open") === null) await use(details.locator(":scope > summary"))
  }
  const painted = () => page.evaluate(() => new Promise(resolve =>
    requestAnimationFrame(() => requestAnimationFrame(resolve))))
  const select = async id => {
    await disclose(element("things"))
    await use(element("choice-" + id))
    await page.locator('#at-rest-aperture[data-selected="' + id + '"][data-renderer="three"]').waitFor()
  }

  assert.equal((await page.goto(url)).status(), 200)
  const profile = page.locator(".phx-connected #steward-profile")
  await profile.waitFor()
  await disclose(profile)
  await page.locator("#profile_name").fill(name)
  await page.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([page.waitForNavigation(), use(page.locator('#steward-credentials [value="return"]'))])
  await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)

  await select("ninth-perch")
  const conjoint = element("conjoint")
  await disclose(conjoint)
  const local = async chart => {
    await page.waitForFunction(chart => {
      const hook = document.querySelector("#at-rest-hook")
      const regard = window.liveSocket.owner(hook).getHook(hook).appliance.conjointRegard
      return regard.token && regard.chart === chart
    }, chart)
    return element("hook").evaluate(hook =>
      window.liveSocket.owner(hook).getHook(hook).appliance.conjointRegard.measurement.local_opening)
  }
  const initial = await local("A")
  await use(conjoint.locator('[data-conjoint-action="B"]'))
  const reciprocal = await local("B")
  for (const key of ["frame", "holding", "file", "saved_revision", "reference", "turn"])
    assert.deepEqual(initial[key], reciprocal[key])
  close(reciprocal.receiver.origin, pointB(initial.receiver.origin))
  close(reciprocal.two.point, pointB(initial.two.point))
  await use(conjoint.locator('[data-conjoint-action="return"]'))
  await page.waitForFunction(() => !document.querySelector("#at-rest-conjoint").open)
  assert.equal(initial.turn, 0)
  assert.equal(initial.material_receipt, null)
  assert.equal(initial.new_occupancy, 0)

  // The independently registered placed Gallery comparison has its own native-basis read.
  await select("bodily-cob")
  await disclose(element("native-basis"))
  await element("native-basis-status").filter({hasText: "View A"}).waitFor()
  const panel = element("roundabout")
  await disclose(panel)
  const button = action => panel.locator('[data-roundabout="' + action + '"]')
  const status = label => element("roundabout-status").filter({hasText: label}).waitFor()
  const pose = () => element("hook").evaluate(hook => {
    const app = window.liveSocket.owner(hook).getHook(hook).appliance
    const {view} = app.model
    return {
      camera: app.camera.position.toArray(),
      up: app.camera.up.toArray(),
      target: view.center.toArray(),
      yaw: view.yaw,
      elevation: view.elevation,
      range: view.range,
      zoom: view.zoom
    }
  })
  await painted()
  const before = await pose()
  await use(button("elect"))
  await status("Placed ZERO")
  const placed = []
  for (const index of [0, 24, 48]) {
    if (index) await use(button("next"))
    await status(index === 0 ? "Placed ZERO" : "Placed " + index)
    await painted()
    const current = await pose()
    const measures = JSON.parse(await element("roundabout-measures").textContent())
    assert.equal(measures.placed.index, index)
    close(current.target, before.target)
    assert.ok(Math.abs(current.yaw - before.yaw - index * Math.PI / 48) < 1e-8)
    placed.push({station: measures.placed, pose: current})
  }
  assert.notDeepEqual(placed[0].pose.camera, placed[1].pose.camera)
  await use(button("return"))
  await status("Returned to the entering Regard")
  await painted()
  assert.deepEqual(await pose(), before)

  const refused = await element("hook").evaluate(hook => {
    const app = window.liveSocket.owner(hook).getHook(hook).appliance
    return new Promise(resolve => app.sendPreference("at-rest-roundabout-read", {
      chart: "B", a: "obsolete-basis", revision: app.root.dataset.build,
      source: app.context.selected.source
    }, resolve))
  })
  assert.match(refused.refusal, /View A/)
  await use(element("draft-bearing"))
  await element("native-basis-status").filter({hasText: "View B"}).waitFor()
  await painted()
  const reciprocalBefore = await pose()
  await use(button("elect"))
  await status("View B")
  await use(button("next"))
  await status("Placed 24")
  const b24 = JSON.parse(await element("roundabout-measures").textContent()).placed
  close(b24.regarded, pointB(placed[1].station.regarded))
  await use(button("return"))
  await status("Returned to the entering Regard")
  await painted()
  assert.deepEqual(await pose(), reciprocalBefore)
  assert.deepEqual(errors, [])
  await page.close()

  return {
    scope: initial.frame,
    evidence: {
      fixture_owner: owner, input: touch ? "touch" : "pointer",
      same_owner_and_file_in_both_charts: true, turn: 0,
      here_A_chart: initial.frame_origin ?? initial.here.point,
      here_B_chart: reciprocal.frame_origin ?? reciprocal.here.point,
      receiver_A_chart: initial.receiver.origin, receiver_B_chart: reciprocal.receiver.origin,
      material_receipt: null, occupancy: 0,
      placed_view: {before, stations: placed, reciprocal_station_24: b24,
        exact_return_both_charts: true, stale_basis_refused: true}
    }
  }
}

try {
  const a = await check("A", profiles.first, false)
  const b = await check("B", profiles.second, true)
  assert.notEqual(a.scope, b.scope)
  await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({
    build, distinct_prepared_owners: true, owners: [a.evidence, b.evidence]
  }, null, 2) + "\n")
} finally {
  await browser.close()
}
