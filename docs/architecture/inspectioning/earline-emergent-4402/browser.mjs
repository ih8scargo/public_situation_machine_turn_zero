import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {mkdtemp, readFile, rm, writeFile} from "node:fs/promises"
import {tmpdir} from "node:os"
import {join} from "node:path"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT ?? "playwright")
const expectedBefore = "4dde8dabdff74ac4e0be3b0b33dcd15decf2eddd"
const expectedAfter = "4d1c591cc39bedbd4766af5552883ed8771bec23"
const watched = [["before", 14521, expectedBefore], ["after", 14522, expectedAfter], ["persistent", 4402, expectedAfter]]
const profiles = [["desktop", 1280, 920, false], ["portrait", 390, 844, true], ["landscape", 844, 390, true]]
const output = process.argv[2]
const fixtureOnly = "http://127.0.0.1:14522/machine/at-rest"
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})

const allowed = new Set(["at-rest-context", "at-rest-regard", "at-rest-native-basis"])
const nextFrame = page => page.evaluate(() => new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve))))

async function measure([role, port, build], [profile, width, height, touch], iteration) {
  const context = await browser.newContext({viewport: {width, height}, isMobile: touch, hasTouch: touch, colorScheme: "dark", reducedMotion: "reduce"})
  await context.addInitScript(() => {
    window.earline = {ready: null, long: []}
    new PerformanceObserver(list => {
      for (const entry of list.getEntries()) window.earline.long.push(entry.duration)
    }).observe({type: "longtask", buffered: true})
    const observer = new MutationObserver(() => {
      const aperture = document.querySelector("#at-rest-aperture")
      if (aperture?.dataset.contextGeneration && aperture?.dataset.renderer === "three" &&
          Number(aperture.dataset.draws) > 0 && document.querySelector(".phx-connected")) {
        window.earline.ready = performance.now()
        observer.disconnect()
      }
    })
    observer.observe(document, {subtree: true, childList: true, attributes: true,
      attributeFilter: ["class", "data-context-generation", "data-renderer", "data-draws"]})
  })
  const sent = [], replies = [], denied = [], errors = []
  await context.routeWebSocket("**/live/websocket*", socket => {
    const server = socket.connectToServer()
    socket.onMessage(payload => {
      const row = JSON.parse(String(payload))
      if (row[3] === "event" && !allowed.has(row[4]?.event)) { denied.push(row[4]?.event); return }
      if (row[3] === "event") sent.push(row[4]?.event)
      server.send(payload)
    })
    server.onMessage(payload => {
      const row = JSON.parse(String(payload))
      if (row[3] === "phx_reply" || row[3] === "diff") replies.push(Buffer.byteLength(String(payload)))
      socket.send(payload)
    })
  })
  const page = await context.newPage()
  page.setDefaultTimeout(12000)
  page.on("pageerror", error => errors.push(error.name))
  const $ = id => page.locator("#at-rest-" + id)
  const aperture = $("aperture")
  const standing = () => page.locator("#at-rest").getAttribute("data-standing")
  const startup = []
  try {
    for (const temperature of ["cold", "warm"]) {
      replies.length = 0
      assert.equal((await page.goto(`http://127.0.0.1:${port}/machine/at-rest`, {waitUntil: "domcontentloaded"})).status(), 200)
      await page.waitForFunction(() => window.earline.ready !== null)
      await nextFrame(page)
      assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
      const read = await page.evaluate(() => {
        const nav = performance.getEntriesByType("navigation")[0]
        const main = document.getElementById("at-rest")
        const button = document.getElementById("at-rest-draft-edit").getBoundingClientRect()
        const js = performance.getEntriesByType("resource").find(entry => /\/assets\/js\/app\.js$/.test(entry.name))
        return {readyMs: window.earline.ready, ttfbMs: nav.responseStart, dclMs: nav.domContentLoadedEventEnd,
          longMs: window.earline.long.reduce((sum, next) => sum + next, 0),
          jsEncoded: js?.encodedBodySize, jsTransfer: js?.transferSize,
          immutableUs: Number(main.dataset.sceneReadUs), buttons: main.querySelectorAll("button").length,
          disclosures: main.querySelectorAll("details").length, editY: button.top, editBottom: button.bottom}
      })
      startup.push({temperature, ...read, replies: [...replies]})
    }
    const result = {role, port, build, profile, width, height, touch, iteration, startup}
    if (iteration === 1) {
      const initial = await standing()
      const pose = await aperture.getAttribute("data-view")
      const moveStart = sent.length
      const cdp = await context.newCDPSession(page)
      await cdp.send("Performance.enable")
      const metrics = async () => Object.fromEntries((await cdp.send("Performance.getMetrics")).metrics.map(row => [row.name, row.value]))
      const before = await metrics()
      const beginning = performance.now()
      result.motion = await $("hook").evaluate(async el => {
        const app = window.liveSocket.owner(el).getHook(el).appliance
        const renderer = app.renderer, scene = app.scene
        const seat = app.things.get("seat").origin.slice()
        const deltas = [], poses = new Set()
        let prior = performance.now()
        for (let i = 0; i < 12; i++) {
          await new Promise(resolve => requestAnimationFrame(resolve))
          const now = performance.now()
          deltas.push(now - prior)
          prior = now
          app.canvas.dispatchEvent(new KeyboardEvent("keydown", {key: i % 2 ? "ArrowRight" : "ArrowUp", bubbles: true}))
          poses.add(app.aperture.dataset.view)
        }
        return {deltas: deltas.slice(1), poses: poses.size, rendererHeld: renderer === app.renderer,
          sceneHeld: scene === app.scene, seatHeld: JSON.stringify(seat) === JSON.stringify(app.things.get("seat").origin),
          geometries: renderer.info.memory.geometries, textures: renderer.info.memory.textures}
      })
      await $("canvas").press("Home")
      await nextFrame(page)
      const after = await metrics()
      result.motion.elapsedMs = performance.now() - beginning
      result.motion.taskMs = (after.TaskDuration - before.TaskDuration) * 1000
      result.motion.events = sent.slice(moveStart)
      assert.deepEqual(result.motion.events, [])
      assert.equal(await aperture.getAttribute("data-view"), pose)
      assert.equal(await standing(), initial)
      const field = $("native-string")
      await $("draft-edit").press("Enter")
      await field.pressSequentially("EARLINE disposable sample")
      await field.evaluate(el => el.setSelectionRange(2, 9, "backward"))
      assert.equal(await field.inputValue(), "EARLINE disposable sample")
      result.palette = []
      for (const [theme, scheme] of [["dark","dark"],["light","light"],["system","dark"],["system","light"]]) {
        await page.emulateMedia({colorScheme: scheme})
        await page.evaluate(mode => mode === "system" ? delete document.documentElement.dataset.theme : document.documentElement.dataset.theme = mode, theme)
        result.palette.push(await field.evaluate((el, {theme, scheme}) => {
          const style = getComputedStyle(el), selection = getComputedStyle(el, "::selection")
          return {theme, scheme, ink: style.color, surface: style.backgroundColor, caret: style.caretColor,
            outline: style.outlineColor, outlineWidth: style.outlineWidth, fontSize: style.fontSize,
            selection: [selection.color, selection.backgroundColor], range: [el.selectionStart, el.selectionEnd, el.selectionDirection]}
        }, {theme, scheme}))
      }
      await field.press("Escape")
      result.focusReturned = await $("draft-edit").evaluate(el => el === document.activeElement)
      assert.equal(result.focusReturned, true)
      assert.equal(await page.locator("#at-rest canvas").count(), 1)
      assert.equal(await $("cob").count(), 1)
      assert.equal(await field.count(), 1)
      assert.deepEqual(errors, [])
      assert.deepEqual(denied, [])
    }
    return result
  } finally { await context.close() }
}

async function exteriorWheel() {
  const checks = []
  for (const [profile, width, height, touch] of profiles) {
    const context = await browser.newContext({viewport: {width, height}, hasTouch: touch})
    await context.routeWebSocket("**/live/websocket*", socket => {
      const server = socket.connectToServer()
      socket.onMessage(message => {
        const row = JSON.parse(String(message))
        if (row[3] !== "event" || row[4]?.event === "at-rest-context") server.send(message)
        else throw new Error("The exterior view emitted an unexpected application event")
      })
      server.onMessage(message => socket.send(message))
    })
    try {
      const page = await context.newPage()
      await page.goto("http://127.0.0.1:4402/machine/at-rest")
      await page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
      assert.equal(await page.locator("#at-rest").getAttribute("data-build"), expectedAfter)
      const canvas = page.locator("#at-rest-canvas")
      const snapshot = () => canvas.evaluate(el => {
        const hook = document.querySelector("#at-rest-hook")
        const app = window.liveSocket.owner(hook).getHook(hook).appliance
        const {yaw, center, elevation} = app.model.view
        return {yaw, center: center.toArray(), elevation, width: el.clientWidth, seat: app.things.get("seat").origin,
          eye: app.things.get("regarding-eye").origin, standing: app.context.standing, receipt: app.context.native_iii.receipt}
      })
      const entry = await snapshot()
      const turns = Math.ceil(entry.width / 24)
      for (let i = 0; i < turns; i++) await canvas.press("ArrowLeft")
      const far = await snapshot()
      for (let i = 0; i < turns; i++) await canvas.press("ArrowRight")
      const returned = await snapshot()
      const span = (far.yaw - entry.yaw) * 180 / Math.PI
      const residual = Math.abs(returned.yaw - entry.yaw)
      assert.ok(span >= 360 - 1e-10 && residual < 1e-10)
      for (const field of ["center", "elevation", "seat", "eye", "standing", "receipt"]) {
        assert.deepEqual(far[field], entry[field])
        assert.deepEqual(returned[field], entry[field])
      }
      checks.push({profile,width,height,touch,span,residual,seat:entry.seat,eye:entry.eye,standingHeld:true})
    } finally { await context.close() }
  }
  return checks
}

async function custodyWitness() {
  const scratch = await mkdtemp(join(tmpdir(), "earline-custody-"))
  const original = await readFile("test/browser/appliance_constitutional_succession.mjs", "utf8")
  const marker = '    await phase("confirmed")'
  assert.equal(original.split(marker).length, 2)
  const observed = original.replace(marker, marker + `
    const first = await appData()
    const priorToPivot = await state()
    await canvas.press("ArrowRight")
    assert.notEqual(await state(), priorToPivot)
    // The current display has no successor button in this phase. Send the existing
    // native Door action from its selected Things contract in this disposable session.
    await $("hook").evaluate(el => window.liveSocket.owner(el).getHook(el).appliance.select("ROOMING/02"))
    await picked("ROOMING/02")
    const response = await $("hook").evaluate(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      return new Promise(resolve => app.sendPreference("at-rest-native-iii", {action: "door"}, resolve))
    })
    assert.match(response.refusal, /no directed receiver/)
    assert.deepEqual((await appData()).native.receipt, first.native.receipt)
    assert.deepEqual((await appData()).standing, first.standing)
    if (!(await native.evaluate(el => el.open))) await expose("native-iii")
    await nativeAct("return").press("Enter")
    await awaitView(entryPose)
    assert.deepEqual((await appData()).native.receipt, first.native.receipt)
    await expose("native-iii")
  `.trimEnd()).replace("signedSave: true, reconnectSameReceipt: true",
    "signedSave: true, reconnectSameReceipt: true, nativeReturnToEntry: true, nextDoorRefusal: response.refusal")
  const script = join(scratch, "witness.mjs")
  const result = join(scratch, "custody.json")
  try {
    await writeFile(script, observed)
    execFileSync(process.execPath, [script], {
      stdio: "inherit", env: {...process.env, PSM_BROWSER_MACHINE_URL: fixtureOnly,
        THIRTIETH_EXPECT_BUILD: expectedAfter, PSM_EVIDENCE: result}})
    return JSON.parse(await readFile(result))
  } finally { await rm(scratch, {recursive: true, force: true}) }
}

try {
  const cases = process.argv.includes("--reuse-timing") ? JSON.parse(await readFile(output)).cases : []
  if (cases.length === 0) {
    for (let i = 1; i <= 3; i++) {
      for (const profile of profiles) {
        const pair = i % 2 ? watched.slice(0, 2) : watched.slice(0, 2).reverse()
        for (const target of pair) cases.push(await measure(target, profile, i))
        if (i === 1) cases.push(await measure(watched[2], profile, i))
      }
    }
  }
  const custody = await custodyWitness()
  const wheel = await exteriorWheel()
  const peer = await browser.newPage()
  await peer.goto(fixtureOnly)
  const fresh = JSON.parse(await peer.locator("#at-rest").getAttribute("data-standing"))
  assert.equal(fresh.identity, "fresh")
  assert.equal(fresh.holding, false)
  assert.equal(fresh.turn, 0)
  await peer.close()
  await writeFile(output, JSON.stringify({browser: browser.version(), cases, custody, wheel, newBrowserAfterFixtureWrites: fresh}, null, 2) + "\n")
} finally { await browser.close() }
