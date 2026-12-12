import assert from "node:assert/strict"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entry = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4399/machine/at-rest"
const build = "ab0888fa756bf6980055af78964d3b9283e9502a"
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})

try {
  const page = await browser.newPage({viewport: {width: 1280, height: 900}})
  const effects = []
  page.on("websocket", socket => socket.on("framesent", ({payload}) => {
    const message = JSON.parse(payload.toString())
    if (message[3] === "event") effects.push(message[4]?.event)
  }))
  await page.goto(entry)
  const aperture = page.locator("#shell-aperture[data-witness]")
  await aperture.waitFor()
  const visibleBuild = await page.locator("#appliance-shell").getAttribute("data-build")
  assert.equal(visibleBuild, build)
  const witness = () => aperture.getAttribute("data-witness").then(JSON.parse)
  const text = () => page.locator("#shell-stage-geometry").textContent()
  const press = id => page.locator(`#shell-stage-${id}`).press("Enter")
  const trace = {}
  for (const chart of ["A", "B"]) {
    if (chart === "B") await page.locator("#shell-reciprocal").press("Enter")
    assert.equal((await witness()).side, chart)
    await press("begin")
    await press("needle")
    await press("for")
    trace[chart] = await text()
    await press("return")
  }

  assert.match(trace.A, /root \[3, 0, -3\].*route \[3\.18, 0\.92, -3\.02\] → \[3\.18, 1\.04, -3\.02\]/)
  assert.match(trace.B, /root \[6, 2\.02, 0\.4\].*route \[3\.18, 0\.92, -3\.02\] → \[3\.18, 1\.04, -3\.02\]/)
  assert.deepEqual(effects, [])
  console.log(JSON.stringify({build, sign: trace, liveViewEffects: effects}, null, 2))
} finally {
  await browser.close()
}
