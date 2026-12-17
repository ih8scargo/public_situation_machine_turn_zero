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
  assert.equal(a.finite_road_section.binding.turn, a.zeroth_issuing.current_file.turn)
  assert.deepEqual(a.finite_road_section.binding.roadRegistration, a.road.registration)
  assert.equal(a.finite_road_section.ribbon_edges.length, 2)
  assert.equal(a.finite_road_section.leading_cap.length, 4)
  assert.equal(a.finite_road_section.trailing_cap.length, 4)
  assert.ok(a.furnishing_tip.center.inside)
  assert.ok(a.furnishing_tip.center.uv.every(coordinate => Math.abs(coordinate - .5) < 1e-9))
  assert.ok(!a.furnishing_tip.shifted.inside)
  assert.ok(Math.abs(a.furnishing_tip.shifted.uv[0] - 1.0625) < 1e-9)
  assert.equal(a.furnishing_tip.fitted_contact, null)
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
  await writeFile(process.env.PSM_EVIDENCE, JSON.stringify(a.finite_road_section))
} finally {
  await browser.close()
}
