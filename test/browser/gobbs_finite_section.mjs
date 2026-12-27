import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const fixture = JSON.parse(await readFile(process.env.PSM_CR109_FIXTURE_FILE, "utf8"))
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader"]
})
try {
  const page = await browser.newPage({viewport: {width: 1180, height: 920}})
  page.setDefaultTimeout(60000)
  const url = process.env.PSM_BROWSER_MACHINE_URL
  assert.match(url, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
  await page.goto(url)
  const login = page.locator(".phx-connected #steward-profile")
  if (await login.getAttribute("open") === null) await login.locator(":scope > summary").press("Enter")
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(fixture.successor)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([page.waitForNavigation({waitUntil: "domcontentloaded"}),
    form.locator('[name="profile[action]"][value="return"]').click()])
  await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), process.env.THIRTIETH_EXPECT_BUILD)

  const menu = page.locator("#at-rest-things")
  if (await menu.getAttribute("open") === null) await menu.locator(":scope > summary").press("Enter")
  await page.locator("#at-rest-choice-pointingable").press("Enter")
  await page.locator('#at-rest-aperture[data-selected="pointingable"]').waitFor()
  const panel = page.locator("#at-rest-tamping")
  if (await panel.getAttribute("open") === null) await panel.locator(":scope > summary").press("Enter")
  const command = action => panel.locator('[data-tamping="' + action + '"]').press("Enter")
  const read = async (position, chart) => {
    await page.waitForFunction(([position, chart]) => {
      const panel = document.querySelector("#at-rest-tamping")
      const raw = document.querySelector("#at-rest-tamping-measures")?.textContent
      return panel?.dataset.position === position && panel?.dataset.chart === chart && raw &&
        JSON.parse(raw).material_section?.seventh_assembly?.finite_road_section
    }, [position, chart])
    return JSON.parse(await panel.locator("#at-rest-tamping-measures").textContent()).material_section.seventh_assembly
  }
  await command("elect")
  const a = await read("square", "A")
  assert.equal(a.finite_road_section.binding.turn, a.zeroeth_issuing.current_file.turn)
  assert.deepEqual(a.finite_road_section.binding.roadRegistration, a.road.registration)
  assert.equal(a.finite_road_section.ribbon_edges.length, 2)
  assert.equal(a.finite_road_section.leading_cap.length, 4)
  assert.equal(a.finite_road_section.trailing_cap.length, 4)
  assert.ok(a.furnishing_tip.center.inside)
  assert.ok(a.furnishing_tip.center.uv.every(coordinate => Math.abs(coordinate - .5) < 1e-9))
  assert.ok(!a.furnishing_tip.shifted.inside)
  assert.ok(Math.abs(a.furnishing_tip.shifted.uv[0] - 1.0625) < 1e-9)
  assert.equal(a.furnishing_tip.fitted_contact, null)
  const through = a.furnishing_tip.prepared_through
  assert.ok(through.wall.inside && through.wall.parameter > 0 && through.wall.parameter < 1)
  assert.notDeepEqual(through.wall.point, through.toward)
  assert.deepEqual(a.furnishing_tip.straight_yt_reference, a.second_yt_reference)
  assert.ok(Object.values(a.furnishing_tip.finite_passage).every(value => value === null))
  assert.ok(Object.values(a.issued).every(value => value === null))
  await command("away")
  assert.deepEqual(await read("tamp", "A"), a)
  await command("chart")
  const b = await read("tamp", "B")
  assert.deepEqual(b.finite_road_section.binding, a.finite_road_section.binding)
  assert.notDeepEqual(b.finite_road_section.leading_cap, a.finite_road_section.leading_cap)
  assert.deepEqual(b.furnishing_tip.center.uv, a.furnishing_tip.center.uv)
  assert.notDeepEqual(b.furnishing_tip.center.point, a.furnishing_tip.center.point)
  await command("chart")
  assert.deepEqual(await read("tamp", "A"), a)
  await command("toward")
  assert.deepEqual(await read("square", "A"), a)
  await command("return")
  await panel.locator("#at-rest-tamping-status").getByText(/entering reliable-center Regard/).waitFor()
  const understage = page.locator("#at-rest-understage")
  if (await understage.getAttribute("open") === null) await understage.locator(":scope > summary").press("Enter")
  const crossing = page.locator("#at-rest-four-crossing")
  if (await crossing.getAttribute("open") === null) await crossing.locator(":scope > summary").press("Enter")
  const view = page.locator("#at-rest-aperture")
  const entering = await view.getAttribute("data-view")
  const selected = await view.getAttribute("data-selected")
  const result = crossing.locator("output")
  const cornerReadings = {}
  for (const chart of ["A", "B"]) {
    await crossing.locator("select").selectOption(chart)
    const rows = []
    for (const name of ["lower-left", "upper-left", "upper-right", "lower-right"]) {
      await crossing.locator(`[data-understage="corner-${name}"]`).press("Enter")
      await result.getByText(new RegExp(`^${chart} · ${name} · OVER ACROSS`)).waitFor()
      const reading = JSON.parse(await result.getAttribute("data-reading"))
      await page.waitForFunction(({origin, target}) => {
        const node = document.querySelector("#at-rest-hook")
        const {camera, model} = window.liveSocket.owner(node).getHook(node).appliance
        return camera.position.toArray().every((axis, i) => Math.abs(axis - origin[i]) < 1e-6) &&
          model.view.center.toArray().every((axis, i) => Math.abs(axis - target[i]) < 1e-6)
      }, reading.render)
      rows.push(reading)
    }
    assert.equal(new Set(rows.map(row => JSON.stringify(row.selected.from))).size, 4)
    assert.ok(rows.every(row => row.selected.inverse_residual < 1e-9))
    assert.ok(rows.every(row => row.regard.office === rows[0].regard.office))
    assert.ok(rows.every(row => JSON.stringify(row.regard.target) === JSON.stringify(rows[0].regard.target)))
    assert.deepEqual(rows[0].diagonals.a.from, rows[0].entrances[0].from)
    assert.deepEqual(rows[0].diagonals.b.from, rows[0].entrances[1].from)
    assert.ok(rows[0].diagonals.b.current_turn)
    assert.equal(rows[0].local_registrations.length, 4)
    for (const row of rows) {
      const camera = row.mounted_registration
      assert.equal(camera.id, "invariant-table-camera")
      assert.deepEqual(camera.mount.returned_origin, [6, 6, -2])
      assert.deepEqual(camera.corner, row.selected)
      assert.equal(camera.installation.receipt, null)
      assert.ok(camera.aimed.ray.inverse_residual < 1e-9)
    }
    assert.deepEqual(rows[0].zeroeth.axis,[1,0,0])
    assert.equal(rows[0].zeroeth.width,0)
    assert.equal(new Set(rows.map(row=>JSON.stringify(row.zeroeth))).size,1)
    cornerReadings[chart] = rows
  }
  assert.notDeepEqual(cornerReadings.A[0].regard.target, cornerReadings.B[0].regard.target)
  assert.notDeepEqual(cornerReadings.A[0].selected.from, cornerReadings.B[0].selected.from)
  assert.deepEqual(cornerReadings.A.map(row => row.render), cornerReadings.B.map(row => row.render))
  for (const key of ["from","toward"]) {
    const [x,y,z]=cornerReadings.A[0].zeroeth[key]
    assert.deepEqual(cornerReadings.B[0].zeroeth[key],[x+3,z+5.02,.4-y])
  }
  const refusals = await page.locator("#at-rest-hook").evaluate(async el => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    const {scope, geometry_revision, receiver_revision, selected} = app.context
    const request = {corner:"lower-left", chart:"A", scope, geometry_revision, receiver_revision,
      source:selected.source, revision:el.closest("main").dataset.build}
    const send = changes => new Promise(resolve => app.hook.pushEvent("at-rest-four-crossing",
      {...request,...changes}, response => resolve(response.refusal)))
    const scoped = await Promise.all([send({receiver_revision:[]}), send({corner:"unknown"}), send({chart:"C"})])
    return {scoped, displaced: await send({camera_origin:[6,6.02,-2]})}
  })
  assert.ok(refusals.scoped.every(refusal => refusal.includes("current signed Projectioning Crossing")))
  assert.match(refusals.displaced, /substituted origin is refused/)
  await crossing.locator('[data-understage="corner-table-camera"]').press("Enter")
  await result.getByText(/View B.*invariant TABLE Camera.*FOUR Crossing/).waitFor()
  await page.waitForFunction(() => {
    const hook = document.querySelector("#at-rest-hook")
    const {camera} = window.liveSocket.owner(hook).getHook(hook).appliance
    return camera.position.toArray().every((value, i) => Math.abs(value - [6, 6, -2][i]) < 1e-6)
  })
  await crossing.locator('[data-understage="corner-return"]').press("Enter")
  await result.getByText("Entering Regarding restored").waitFor()
  await page.waitForFunction(([id, pose]) => {
    const aperture = document.querySelector("#at-rest-aperture")
    return aperture.getAttribute("data-selected") === id && aperture.dataset.view === pose
  }, [selected, entering])
  assert.equal(await page.evaluate(() => document.activeElement.dataset.understage), "corner-lower-left")
  await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({
    finite: a.finite_road_section, furnishing: a.furnishing_tip, corners: cornerReadings, refusals, returned: true
  }))
} finally {
  await browser.close()
}
