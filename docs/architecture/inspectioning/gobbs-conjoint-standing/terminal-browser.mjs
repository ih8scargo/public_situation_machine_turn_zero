import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT)
const credentials = JSON.parse(await readFile(process.env.PSM_TERMINAL_FIXTURE, "utf8"))
const build = process.env.THIRTIETH_EXPECT_BUILD
const url = process.env.PSM_BROWSER_MACHINE_URL
assert.equal(new URL(url).origin,"http://127.0.0.1:4388")
const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
try {
  const page = await browser.newPage({viewport:{width:1180,height:920}})
  const errors = []
  page.on("pageerror", error => errors.push(error.message))
  assert.equal((await page.goto(url)).status(),200)
  const profile = page.locator("#steward-profile")
  await profile.locator("summary").press("Enter")
  await profile.locator("#profile_name").fill(credentials.name)
  await profile.locator("#profile_password").fill(credentials.passphrase)
  await Promise.all([page.waitForNavigation(),profile.locator('button[value="return"]').click()])
  const root = page.locator('#at-rest[data-identity="recognized"]')
  await root.waitFor()
  assert.equal(await root.getAttribute("data-build"),build)
  const aperture = page.locator("#at-rest-aperture[data-context-generation][data-renderer=three]")
  await aperture.waitFor()
  const before = JSON.parse(await root.getAttribute("data-standing"))
  assert.equal(before.turn,2)
  assert.equal(before.material_present,true)
  const view = await aperture.getAttribute("data-view")
  const panel = page.locator("#at-rest-architecture")
  const control = (action, value) => panel.locator(`[data-architecture="${action}"]` +
    (value ? `[data-value="${value}"]` : "") + ":visible")
  await panel.locator("summary").press("Enter")
  await control("open","framing").press("Enter")
  await control("framing-panel","stringing").press("Enter")
  const reading = () => aperture.getAttribute("data-architecture-reading").then(JSON.parse)
  const a = await reading()
  const transport = a.material.terminal_transport
  assert.equal(transport.terminal.turn,1)
  assert.equal(transport.head.turn,2)
  if (process.env.PSM_TERMINAL_ADJACENT === "1") {
    assert.notEqual(transport.terminal_address[1],transport.head_address[1])
    assert.ok(Math.hypot(...transport.charts.A.translation) > 1)
    assert.ok(Math.abs(transport.charts.A.signed_degrees) > .1)
  } else {
    assert.ok(Math.abs(Math.abs(transport.charts.A.signed_degrees) - 1.25) < 1e-9)
  }
  assert.ok(transport.charts.A.return_residual < 1e-12)
  assert.ok(transport.charts.B.return_residual < 1e-12)
  assert.equal(transport.mounted_terminal,null)
  assert.equal(transport.landing_receipt,null)
  assert.ok(transport.road.remainder > 0)
  await control("side").press("Enter")
  const b = await reading()
  assert.equal(b.side,"B")
  assert.deepEqual(b.material.terminal_transport,transport)
  await control("return").press("Enter")
  await page.waitForFunction(view => document.querySelector("#at-rest-aperture").dataset.view === view,view)
  assert.deepEqual(JSON.parse(await root.getAttribute("data-standing")),before)
  assert.deepEqual(errors,[])
  console.log(JSON.stringify({build, terminalAddress:transport.terminal_address,headAddress:transport.head_address,
    charts:transport.charts,retainedRemainder:transport.road.remainder,
    mountedTerminal:transport.mounted_terminal,landingReceipt:transport.landing_receipt,
    recognizedFixtureReturn:true,confirmedStandingHeld:true,exactContextualReturn:true},null,2))
} finally { await browser.close() }
