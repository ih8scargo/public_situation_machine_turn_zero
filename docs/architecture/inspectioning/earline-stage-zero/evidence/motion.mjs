import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {writeFile} from "node:fs/promises"
import os from "node:os"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT ?? "playwright")
const args = ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM, args})
const exact = {4390: "98d4c1040a9bc1f0f9d188003b0faec6ee75e169", 4395: "53fc04ae97d31b9e7d5eae0c8f17245815d47520", 4396: "e3d22bf97811f74f8a0b211cb84d28022f126050"}
const sizes = [[1280,900,false], [390,844,true], [844,390,true]]
const sha = value => createHash("sha256").update(value).digest("hex")
const allow = new Set(["GET", "HEAD", "OPTIONS"])
const samples = []

async function run(port, [width,height,touch], repeat) {
  const ctx = await browser.newContext({viewport:{width,height}, hasTouch:touch, deviceScaleFactor:1})
  const httpDenied = [], eventDenied = [], errors = [], incoming = [], outgoing = [], transfers = []
  await ctx.route("**/*", route => {
    const request = route.request()
    if (allow.has(request.method())) return route.continue()
    httpDenied.push(request.method())
    return route.abort()
  })
  await ctx.routeWebSocket("**/live/websocket*", ws => {
    const server = ws.connectToServer()
    ws.onMessage(message => {
      const frame = JSON.parse(String(message))
      if (frame[3] === "event") {
        eventDenied.push(frame[4]?.event)
        return
      }
      outgoing.push([frame[3], Buffer.byteLength(message)])
      server.send(message)
    })
    server.onMessage(message => {
      const frame = JSON.parse(String(message))
      incoming.push([frame[3], Buffer.byteLength(message)])
      ws.send(message)
    })
  })
  await ctx.addInitScript(() => {
    const updates = [], frameGaps = []
    let lastFrame, active = false, pointerTime, moves = 0, longTasks
    try {
      longTasks = new PerformanceObserver(() => {})
      longTasks.observe({type: "longtask", buffered: true})
    } catch {}
    const observe = timestamp => {
      if (active && lastFrame !== undefined) frameGaps.push(timestamp - lastFrame)
      lastFrame = timestamp
      requestAnimationFrame(observe)
    }
    requestAnimationFrame(observe)
    window.addEventListener("pointermove", event => {
      if (active && event.buttons) {
        moves++
        pointerTime = performance.now()
      }
    }, true)
    new MutationObserver(records => {
      if (active && pointerTime !== undefined) {
        for (const record of records) if (record.target.id === "shell-aperture")
          updates.push(performance.now() - pointerTime)
        pointerTime = undefined
      }
    }).observe(document, {subtree:true, attributes:true, attributeFilter:["data-witness"]})
    window.auditMotion = {
      begin() { lastFrame = undefined; longTasks?.takeRecords(); active = true },
      end() { active = false; return {frameGaps, updates, moves, longTasks:
        (longTasks?.takeRecords() ?? []).map(entry => entry.duration)} }
    }
  })
  try {
    const page = await ctx.newPage()
    page.on("pageerror", e => errors.push(e.name))
    const cdp = await ctx.newCDPSession(page)
    await cdp.send("Performance.enable")
    await cdp.send("Network.enable")
    cdp.on("Network.loadingFinished", data => transfers.push(data.encodedDataLength))
    const readMetrics = async () => Object.fromEntries((await cdp.send("Performance.getMetrics")).metrics.map(({name,value})=>[name,value]))
    const pageUrl = `http://127.0.0.1:${port}/machine/at-rest`
    const status = await ctx.request.get(new URL("/machine/status", pageUrl).href)
    assert.ok((await status.text()).includes(exact[port]))
    const response = await page.goto(pageUrl)
    const markup = await response.body()
    await page.waitForFunction(() => document.querySelector("#shell-aperture")?.dataset.witness &&
      document.querySelector("#appliance-shell")?.classList.contains("phx-connected") ||
      document.querySelector("#shell-aperture")?.closest("[data-phx-main]")?.classList.contains("phx-connected"))
    const baseline = await page.evaluate(() => {
      const main = document.querySelector("#appliance-shell")
      const root = document.querySelector("#shell-aperture")
      const witness = JSON.parse(root.dataset.witness)
      const hit = el => {
        const {left,top,width,height} = el.getBoundingClientRect()
        const point = document.elementFromPoint(left + width/2, top + height/2)
        return point?.closest("[id]")?.id ?? null
      }
      return {build: main.dataset.build, geometry:witness.revision, canvases:root.querySelectorAll("canvas").length,
        sourceBytes:new TextEncoder().encode(root.dataset.source).length, witness, custody:main.dataset.custody,
        reachable: [...root.querySelectorAll("[data-wedge]")].map(el=>[el.id,hit(el)]),
        namedApproach: [...root.querySelectorAll("button")].filter(el =>
          /\b(APPROACH|WITHDRAW)\b/i.test(el.getAttribute("aria-label") ?? el.textContent)).map(el=>el.id),
        load: performance.getEntriesByType("navigation").map(n=>({responseStart:n.responseStart,domInteractive:n.domInteractive,
          transferSize:n.transferSize, decodedBodySize:n.decodedBodySize}))[0],
        scripts:performance.getEntriesByType("resource").filter(r=>r.initiatorType==="script")
          .map(r=>[new URL(r.name).pathname,r.transferSize,r.decodedBodySize])}
    })
    assert.equal(baseline.build, exact[port])
    assert.equal(baseline.canvases, 1)
    const button = page.locator("#shell-regard-0")
    const snapshot = async () => page.locator("#shell-aperture").getAttribute("data-witness").then(JSON.parse)
    const namedNote = async () => page.evaluate(() => {
      const note = document.querySelector("#shell-ninth")
      const hit = el => {
        const {left,top,width,height} = el.getBoundingClientRect()
        const target = document.elementFromPoint(left + width/2, top+height/2)
        return [el.id,target?.closest("[id]")?.id ?? null]
      }
      return {expanded: !note.hidden, centers:[...document.querySelectorAll("[data-wedge], [data-regard], #shell-cob")].map(hit)}
    })
    if (touch) await button.tap()
    else await button.click()
    const open = await namedNote()
    if (touch) await page.locator("[data-fold]").tap()
    else await page.locator("[data-fold]").click()
    // Use the same open canvas band, away from the labels, in both builds.
    const points = await page.evaluate(() => {
      const canvas = document.querySelector("#shell-theatre")
      const box = canvas.getBoundingClientRect()
      for (const x of [0.15,0.22,0.30,0.72,0.80]) for (const y of [0.34,0.45,0.52,0.60,0.69]) {
        const start = {x: Math.round(box.left+box.width*x), y: Math.round(box.top+box.height*y)}
        if (document.elementFromPoint(start.x,start.y) === canvas) return start
      }
    })
    assert.ok(points, "shared canvas start")
    const before = await readMetrics()
    const first = await snapshot()
    await page.evaluate(() => window.auditMotion.begin())
    const dragStarted = performance.now()
    const dispatch = (type, p) => cdp.send("Input.dispatchTouchEvent", {type,touchPoints:p?[p]:[]})
    if (touch) await dispatch("touchStart",points)
    else {await page.mouse.move(points.x,points.y); await page.mouse.down()}
    for (let step=1; step<=12; step++) {
      const goal = {x:points.x+step*6,y:points.y+step*2}
      if (touch) await dispatch("touchMove",goal)
      else await page.mouse.move(goal.x,goal.y)
    }
    if (touch) await dispatch("touchEnd")
    else await page.mouse.up()
    const drivingMs = performance.now() - dragStarted
    const motion = await page.evaluate(() => window.auditMotion.end())
    const after = await readMetrics()
    const moved = await snapshot()
    assert.notDeepEqual(moved.view, first.view)
    await page.keyboard.press("Escape")
    const returned = await snapshot()
    assert.deepEqual(returned.view, first.view)
    assert.deepEqual(returned.cob, first.cob)
    assert.deepEqual(httpDenied, [])
    assert.deepEqual(eventDenied, [])
    assert.deepEqual(errors, [])
    const metrics = Object.fromEntries(["TaskDuration","ScriptDuration","LayoutDuration","RecalcStyleDuration",
      "LayoutCount","RecalcStyleCount","JSHeapUsedSize","Nodes","JSEventListeners"].map(key=>[key,
        {before:before[key],after:after[key],delta:after[key]-before[key]}]))
    return {port,width,height,touch,repeat,build:baseline.build,geometry:baseline.geometry,status:status.status(),
      markupSha256:sha(markup),markupBytes:markup.length,packetBytes:baseline.sourceBytes,custody:baseline.custody,
      clipping:baseline.witness.clipping,facetCount:baseline.witness.visibleFacets,namedApproach:baseline.namedApproach,
      initialCenters:baseline.reachable,open,load:baseline.load,scripts:baseline.scripts,points,drivingMs,motion,metrics,
      httpTransfers:transfers,webSocket:{incoming,outgoing},guards:{httpDenied,eventDenied,errors},sameViewAndCOBAfterEscape:true}
  } finally { await ctx.close() }
}

try {
  for (const size of sizes) for (let i=0;i<3;i++) {
    for (const port of [[4390,4395,4396],[4395,4396,4390],[4396,4390,4395]][i]) samples.push(await run(port,size,i+1))
  }
  await writeFile(process.argv[2], JSON.stringify({browser:browser.version(), args, platform:os.platform(),
    cpu:os.cpus()[0].model, methodology:"12 trusted input moves; start at shared normalized canvas band; fresh routed context per sample",samples}, null, 2)+"\n")
} finally { await browser.close() }
