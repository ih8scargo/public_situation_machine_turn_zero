import assert from "node:assert/strict"
import {writeFile, mkdir} from "node:fs/promises"
import {join} from "node:path"
import {setTimeout as delay} from "node:timers/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT ?? "playwright")
const hosts = [
  [4402, "4dde8dabdff74ac4e0be3b0b33dcd15decf2eddd"],
  [4401, "ed022d8fb2aca38362112f00965df7c17d71f17c"]
]
const profiles = [
  ["desktop", {width: 1280, height: 920}, false],
  ["portrait", {width: 390, height: 844}, true],
  ["landscape", {width: 844, height: 390}, true]
]
const folder = process.argv[2]
await mkdir(folder, {recursive: true})
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const allowed = new Set(["at-rest-context", "at-rest-rehearsal", "at-rest-regard", "at-rest-two-zero-read",
  "at-rest-two-origins-read", "at-rest-primitive-read", "at-rest-encompassing-read", "at-rest-signed-locality"])
const twoFrames = page => page.evaluate(() => new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve))))

async function sample(port, build, profile, viewport, touch, trial) {
  const origin = `http://127.0.0.1:${port}`
  const context = await browser.newContext({viewport, hasTouch: touch, isMobile: touch, deviceScaleFactor: 1,
    reducedMotion: "reduce", colorScheme: "dark"})
  await context.addInitScript(() => {
    window.earline = {long: [], initialScroll: null, firstOperable: null}
    new PerformanceObserver(list => {
      for (const entry of list.getEntries()) window.earline.long.push([entry.startTime, entry.duration])
    }).observe({type: "longtask", buffered: true})
    const observer = new MutationObserver(() => {
      const aperture = document.querySelector("#at-rest-aperture")
      if (window.earline.firstOperable === null && aperture?.dataset.renderer === "three" &&
          Number(aperture.dataset.draws) > 0 && aperture?.dataset.contextGeneration &&
          document.querySelector(".phx-connected")) {
        window.earline.firstOperable = performance.now()
        window.earline.initialScroll = window.scrollY
        observer.disconnect()
      }
    })
    observer.observe(document, {childList: true, subtree: true, attributes: true,
      attributeFilter: ["class", "data-renderer", "data-context-generation", "data-draws"]})
  })
  const messages = [], denied = [], methods = [], errors = []
  await context.routeWebSocket("**/live/websocket*", socket => {
    const server = socket.connectToServer()
    socket.onMessage(payload => {
      const row = JSON.parse(String(payload))
      if (row[3] === "event" && !allowed.has(row[4]?.event)) { denied.push(row[4]?.event); return }
      if (row[3] === "event") messages.push({dir: "up", kind: row[4].event, bytes: Buffer.byteLength(String(payload))})
      server.send(payload)
    })
    server.onMessage(payload => {
      const row = JSON.parse(String(payload))
      messages.push({dir: "down", kind: row[3], bytes: Buffer.byteLength(String(payload)),
        diff: row[3] === "diff" || Boolean(row[4]?.response?.diff),
        reply: row[3] === "phx_reply" ? row[1] : null, ref: row[1]})
      socket.send(payload)
    })
  })
  const page = await context.newPage()
  page.setDefaultTimeout(8500)
  page.on("pageerror", e => errors.push(e.name))
  page.on("request", r => methods.push(r.method()))
  const cdp = await context.newCDPSession(page)
  await cdp.send("Performance.enable")
  const root = page.locator("#at-rest"), aperture = page.locator("#at-rest-aperture")
  const node = id => page.locator("#at-rest-" + id)
  const warm = []
  const interact = async action => {
    const prior = await cdp.send("Performance.getMetrics")
    const time = performance.now()
    await action()
    await twoFrames(page)
    const later = await cdp.send("Performance.getMetrics")
    const map = values => Object.fromEntries(values.metrics.map(x => [x.name, x.value]))
    const from = map(prior), to = map(later)
    return {elapsedMs: performance.now() - time, scriptMs: (to.ScriptDuration - from.ScriptDuration) * 1000,
      layoutMs: (to.LayoutDuration - from.LayoutDuration) * 1000,
      taskMs: (to.TaskDuration - from.TaskDuration) * 1000, layouts: to.LayoutCount - from.LayoutCount}
  }
  try {
    for (const temperature of ["cold", "warm"]) {
      messages.length = 0
      await page.goto(origin + "/machine/at-rest", {waitUntil: "domcontentloaded"})
      await page.waitForFunction(() => window.earline.firstOperable !== null)
      await twoFrames(page)
      if (await root.getAttribute("data-build") !== build) throw new Error("Exact 4402 or 4401 build changed")
      assert.equal(await root.getAttribute("data-identity"), "fresh")
      const sceneReadUs = Number(await root.getAttribute("data-scene-read-us"))
      const read = await page.evaluate(() => {
        const navigation = performance.getEntriesByType("navigation")[0]
        const resources = performance.getEntriesByType("resource").filter(r => /\/assets\/(js|css)\/app\./.test(r.name))
          .map(r => ({path: new URL(r.name).pathname, transfer: r.transferSize,
            encoded: r.encodedBodySize, decoded: r.decodedBodySize, end: r.responseEnd}))
        const rect = id => {
          const {top, bottom, height} = document.getElementById(id).getBoundingClientRect()
          return {top, bottom, height}
        }
        return {ttfbMs: navigation.responseStart, documentEndMs: navigation.responseEnd,
          htmlEncoded: navigation.encodedBodySize, htmlDecoded: navigation.decodedBodySize,
          domContentLoadedMs: navigation.domContentLoadedEventEnd, firstOperableMs: window.earline.firstOperable,
          paints: performance.getEntriesByType("paint").map(r => [r.name, r.startTime]),
          longTasks: window.earline.long, resources, initialScroll: window.earline.initialScroll,
          initialEditControl: rect("at-rest-draft-edit"), initialCanvas: rect("at-rest-canvas"),
          layoutHeight: innerHeight, viewportHeight: visualViewport.height, docHeight: document.documentElement.scrollHeight,
          domElements: document.querySelectorAll("#at-rest *").length,
          disclosureGroups: document.querySelectorAll("#at-rest details").length,
          controls: document.querySelectorAll("#at-rest button").length}
      })
      warm.push({temperature, sceneReadUs, ...read, websocket: [...messages]})
    }
    const result = {port, build, profile, trial, touch, startup: warm}
    if (trial !== 1) return result
    const baseline = await root.getAttribute("data-standing")
    const activate = locator => touch ? locator.tap() : locator.click()
    const field = node("native-string")
    result.editorStartsHidden = !(await field.isVisible())
    result.editorOpen = await interact(async () => {
      await activate(node("draft-edit"))
      await field.waitFor()
    })
    await field.pressSequentially("EARLINE 4402 sample", {delay: 12})
    assert.equal(await field.inputValue(), "EARLINE 4402 sample")
    const contrast = async () => field.evaluate(el => {
      const box = getComputedStyle(el), panel = getComputedStyle(el.closest("#at-rest-ninth-draft"))
      const context = document.createElement("canvas").getContext("2d", {willReadFrequently: true})
      const rgba = value => {
        context.clearRect(0, 0, 1, 1)
        context.fillStyle = value
        context.fillRect(0, 0, 1, 1)
        return [...context.getImageData(0, 0, 1, 1).data]
      }
      const blend = (fg, bg) => fg.slice(0, 3).map((x, i) => x * fg[3] / 255 + bg[i] * (1 - fg[3] / 255))
      const surface = blend(rgba(box.backgroundColor), rgba(panel.backgroundColor))
      const luminance = rgb => rgb.slice(0, 3).map(v => v / 255).map(v => v <= .04045 ? v / 12.92 :
        Math.pow((v + .055) / 1.055, 2.4)).reduce((total, value, i) => total + value * [.2126,.7152,.0722][i], 0)
      const ratio = (fg, bg) => {
        const a = luminance(fg), b = luminance(bg)
        return (Math.max(a,b) + .05) / (Math.min(a,b) + .05)
      }
      const read = value => ({color: value, ratio: ratio(blend(rgba(value), surface), surface)})
      const selected = getComputedStyle(el, "::selection")
      const placeholder = getComputedStyle(el, "::placeholder")
      return {scheme: box.colorScheme, theme: document.documentElement.dataset.theme,
        systemDark: matchMedia("(prefers-color-scheme: dark)").matches,
        background: box.backgroundColor, panel: panel.backgroundColor, surface,
        text: read(box.color), caret: read(box.caretColor), border: read(box.borderTopColor),
        placeholder: placeholder.color, placeholderOpacity: placeholder.opacity, hasPlaceholder: Boolean(el.placeholder),
        selection: [selected.color, selected.backgroundColor], outline: box.outlineColor,
        borderWidth: box.borderTopWidth, outlineWidth: box.outlineWidth, shadow: box.boxShadow,
        inputFont: box.fontSize, disabled: el.disabled, autofill: el.matches(":autofill"), box: el.getBoundingClientRect().toJSON()}
    })
    result.contrast = []
    for (const [mode, scheme, theme] of [["system-light","light","system"],["system-dark","dark","system"],
      ["light","light","light"],["dark","dark","dark"]]) {
      await page.emulateMedia({colorScheme: scheme})
      await page.evaluate(theme => {
        if (theme === "system") delete document.documentElement.dataset.theme
        else document.documentElement.dataset.theme = theme
      }, theme)
      await field.focus()
      await twoFrames(page)
      result.contrast.push({mode, ...await contrast()})
      if (port === 4402 && profile !== "landscape" && mode.startsWith("system"))
        await field.screenshot({path: join(folder, `${profile}-${mode}.png`)})
    }
    if (port === 4402) {
      const palette = await page.addStyleTag({content: `
        #at-rest-ninth-local-draft { color-scheme: light; }
        #at-rest-native-string { color:#302a20; background:#fff8ea; border:1px solid #6f583b;
          caret-color:#302a20; font-size:16px; }
        #at-rest-native-string:focus-visible { outline:2px solid #254a65; outline-offset:2px; }
        #at-rest-native-string::selection { background:#304961; color:#fff8ea; }
      `})
      await field.focus()
      await twoFrames(page)
      result.palettePreview = await contrast()
      if (profile === "portrait") await field.screenshot({path: join(folder, "portrait-palette-preview.png")})
      await palette.evaluate(el => el.remove())
    }
    await field.press("Escape")
    assert.equal(await page.evaluate(() => document.activeElement.id), "at-rest-draft-edit")
    const before = await aperture.getAttribute("data-view")
    const renderer = await node("hook").evaluate(el => {
      const ap = window.liveSocket.owner(el).getHook(el).appliance
      window.earline.originalRenderer = ap.renderer
      window.earline.originalScene = ap.scene
      const {memory, render} = ap.renderer.info
      return {geometries: memory.geometries, textures: memory.textures, calls: render.calls,
        triangles: render.triangles, things: ap.things.size, pendingContacts: ap.contacts.size}
    })
    const count = Number(await aperture.getAttribute("data-draws"))
    const motionStart = messages.length
    result.reciprocal = await interact(async () => {
      await activate(node("draft-bearing"))
      await aperture.and(page.locator('[data-regard-chart="B"]')).waitFor()
      await activate(node("draft-bearing"))
      await page.waitForFunction(() => !document.querySelector("#at-rest-aperture").dataset.regardChart)
    })
    assert.equal(await aperture.getAttribute("data-view"), before)
    result.motion = await interact(async () => {
      await node("canvas").focus()
      const timestamps = await node("canvas").evaluate(async el => {
        const deltas = []
        let prev = performance.now()
        for (let step = 0; step < 12; step++) {
          await new Promise(resolve => requestAnimationFrame(resolve))
          const now = performance.now()
          deltas.push(now - prev)
          prev = now
          el.dispatchEvent(new KeyboardEvent("keydown", {key: "ArrowRight", bubbles: true}))
        }
        return deltas
      })
      result.frameIntervalsMs = timestamps.slice(1)
      await node("canvas").press("Home")
    })
    result.motionDraws = Number(await aperture.getAttribute("data-draws")) - count
    result.motionMessages = messages.slice(motionStart)
    result.renderer = renderer
    result.viewReturn = (await aperture.getAttribute("data-view")) === before
    result.sameSceneAndRenderer = await node("hook").evaluate(el => {
      const ap = window.liveSocket.owner(el).getHook(el).appliance
      return ap.scene === window.earline.originalScene && ap.renderer === window.earline.originalRenderer
    })
    const reconnect = messages.length
    result.reconnect = await interact(async () => {
      await page.evaluate(() => window.liveSocket.disconnect())
      await page.waitForFunction(() => !window.liveSocket.isConnected())
      await page.evaluate(() => window.liveSocket.connect())
      await page.waitForFunction(() => {
        const element = document.querySelector("#at-rest-hook")
        const view = element && window.liveSocket.owner(element)
        return view?.isConnected() && !view.isJoinPending()
      })
      const start = performance.now()
      while (!messages.slice(reconnect).some(item => item.dir === "up" && item.kind === "at-rest-context") &&
        performance.now() - start < 4000) await delay(25)
    })
    result.reconnectMessages = messages.slice(reconnect)
    result.draftAfterReconnect = (await field.inputValue()) === "EARLINE 4402 sample"
    result.standingSame = (await root.getAttribute("data-standing")) === baseline
    assert.equal(result.standingSame, true)
    assert.deepEqual(denied, [])
    assert.deepEqual(errors, [])
    assert.ok(methods.every(method => method === "GET" || method === "HEAD"))
    return result
  } finally { await context.close() }
}

try {
  const all = []
  for (const [port, build] of hosts) {
    for (const [profile, viewport, touch] of profiles) {
      for (let trial = 1; trial <= Number(process.env.TRIALS ?? 3); trial++) {
        if (process.env.PROFILE && process.env.PROFILE !== profile) continue
        const result = await sample(port, build, profile, viewport, touch, trial)
        all.push(result)
        await writeFile(join(folder, "browser.json"), JSON.stringify({browser: browser.version(), cases: all}, null, 2) + "\n")
        process.stderr.write(`${port} ${profile} ${trial} complete\n`)
      }
    }
  }
} finally { await browser.close() }
