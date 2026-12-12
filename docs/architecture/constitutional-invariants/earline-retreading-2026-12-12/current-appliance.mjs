import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT ?? "playwright")
const origin = "http://127.0.0.1:4401"
const build = "ed022d8fb2aca38362112f00965df7c17d71f17c"
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})

async function inspect(viewport, touch) {
  const context = await browser.newContext({viewport, hasTouch: touch, reducedMotion: "reduce"})
  const effects = [], denied = [], errors = []
  await context.route("**/*", route => {
    const request = route.request()
    if (new URL(request.url()).origin === origin && ["GET", "HEAD"].includes(request.method()))
      return route.continue()
    denied.push(request.method())
    return route.abort()
  })
  await context.routeWebSocket("**/live/websocket*", socket => {
    const service = socket.connectToServer()
    socket.onMessage(message => {
      const row = JSON.parse(String(message))
      if (row[3] === "event") {
        const name = row[4]?.event
        const value = row[4]?.value
        if (name !== "at-rest-context" && !(name === "at-rest-regard" &&
            ["seated-human", "seat", "ninth-perch", "working-seam", "gallery-floor", "bodily-cob"].includes(value?.address))) {
          denied.push(name)
          return
        }
        effects.push(name)
      }
      service.send(message)
    })
    service.onMessage(message => socket.send(message))
  })
  try {
    const page = await context.newPage()
    page.on("pageerror", error => errors.push(error.name))
    assert.match(await (await context.request.get(origin + "/machine/status")).text(), new RegExp(build))
    await page.goto(origin + "/machine/at-rest")
    const main = page.locator("#at-rest"), root = page.locator("#at-rest-aperture")
    await page.waitForFunction(() => window.liveSocket?.isConnected() &&
      Boolean(document.querySelector("#at-rest-aperture[data-context-generation][data-renderer=three]")))
    const standing = await main.getAttribute("data-standing")
    assert.equal(JSON.parse(standing).identity, "fresh")
    assert.equal(await main.getAttribute("data-build"), build)
    assert.equal(await main.getAttribute("data-constitutional-succession"), "true")
    assert.equal(await main.locator("canvas").count(), 1)
    assert.equal(await main.locator("#at-rest-cob").count(), 1)
    assert.equal(await main.locator("#at-rest-native-string").count(), 1)
    assert.equal(await page.locator("#shell-aperture").count(), 0)
    const addresses = ["seated-human", "seat", "ninth-perch", "working-seam", "gallery-floor", "bodily-cob"]
    const source = await page.locator("#at-rest-scene-source").getAttribute("data-scene").then(JSON.parse)
    assert.ok(addresses.every(id => source.things.some(thing => thing.id === id)))
    const before = await root.getAttribute("data-view")
    const read = await page.locator("#at-rest-hook").evaluate(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      const current = app.context
      return {hasSelectedFile: Boolean(current.selected?.groundward?.file),
        nativeReceipt: Boolean(current.native_iii?.receipt), hasPerspective: Boolean(app.camera)}
    })
    assert.deepEqual(read, {hasSelectedFile: false, nativeReceipt: false, hasPerspective: true})
    await page.locator("#at-rest-things summary").first().press("Enter")
    const target = page.locator("#at-rest-thing-list [data-thing=working-seam]")
    await (touch ? target.tap() : target.press("Space"))
    await root.and(page.locator('[data-selected="working-seam"]')).waitFor()
    assert.equal(await main.getAttribute("data-standing"), standing)
    assert.equal(await root.getAttribute("data-view"), before)
    assert.deepEqual(denied, [])
    assert.deepEqual(errors, [])
    return {viewport, touch, build, geometry: await main.getAttribute("data-geometry-revision"),
      addresses, oneCanvas: true, oneCOB: true, oneWriterControl: true,
      freshStanding: true, selectedFile: false, nativeReceipt: false,
      readSource: "working-seam", identicalStandingAndView: true, effects}
  } finally { await context.close() }
}

try {
  const cases = []
  for (const [viewport, touch] of [[{width: 1280, height: 920}, false], [{width: 390, height: 844}, true]])
    cases.push(await inspect(viewport, touch))
  await writeFile(process.argv[2], JSON.stringify({origin, cases}, null, 2) + "\n")
} finally { await browser.close() }
