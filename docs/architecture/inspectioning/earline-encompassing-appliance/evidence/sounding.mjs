import assert from "node:assert/strict"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT ?? "playwright")
const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const builds = {
  4351:"310f4240c4fb4b4e8b41c22e0843ba175f4aeb08",
  4390:"98d4c1040a9bc1f0f9d188003b0faec6ee75e169",
  4395:"53fc04ae97d31b9e7d5eae0c8f17245815d47520"
}
const allowedMethods = new Set(["GET", "HEAD", "OPTIONS"])
const results = []
try {
  for (const [port,build] of Object.entries(builds)) {
    const ctx = await browser.newContext({viewport:{width:1280,height:900}})
    const deniedHttp = [], deniedEvents = [], graph = []
    await ctx.route("**/*", route => {
      const method = route.request().method()
      if (allowedMethods.has(method)) return route.continue()
      deniedHttp.push(method)
      return route.abort()
    })
    await ctx.routeWebSocket("**/live/websocket*", ws => {
      const server = ws.connectToServer()
      ws.onMessage(message => {
        const frame = JSON.parse(String(message))
        if (frame[3] === "event") deniedEvents.push(frame[4]?.event)
        else server.send(message)
      })
      server.onMessage(message => ws.send(message))
    })
    const page = await ctx.newPage()
    const cdp = await ctx.newCDPSession(page)
    await cdp.send("WebAudio.enable")
    cdp.on("WebAudio.contextChanged", event => graph.push(["context",event.context.contextState]))
    cdp.on("WebAudio.audioNodeCreated", event => graph.push(["created",event.node.nodeType]))
    cdp.on("WebAudio.audioNodeWillBeDestroyed", () => graph.push(["disposed"]))
    await page.goto(`http://127.0.0.1:${port}/machine/at-rest`)
    assert.equal(await page.locator("main[data-build]").getAttribute("data-build"),build)
    await page.waitForFunction(() => !!document.querySelector("[data-phx-main].phx-connected"))
    const panel = page.locator("#at-rest-sounding")
    const count = await panel.count()
    const evidence = {port,build,soundingConsumers:count}
    if (count) {
      const status = panel.locator("[role=status]")
      const test = panel.locator("[data-sound=test]")
      evidence.start = {status:await status.innerText(), testDisabled:await test.isDisabled()}
      await panel.locator("[data-sound=enable]").click()
      await test.waitFor()
      await page.waitForFunction(() => document.querySelector("#at-rest-sounding [role=status]")?.textContent === "SOUNDING enabled", undefined, {timeout:5000})
      evidence.enabled = {status:await status.innerText(), testDisabled:await test.isDisabled()}
      const since = graph.length
      await test.click()
      await page.waitForTimeout(500)
      evidence.trustedTestGraph = graph.slice(since)
      evidence.browserAudioGraph = graph
      assert.ok(evidence.trustedTestGraph.some(event => event[1] === "Oscillator"))
    }
    assert.deepEqual(deniedHttp,[])
    evidence.guards = {deniedHttp,deniedEvents}
    await ctx.close()
    results.push(evidence)
  }
} finally { await browser.close() }
console.log(JSON.stringify(results,null,2))
