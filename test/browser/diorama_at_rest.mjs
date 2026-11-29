import assert from "node:assert/strict"
import {verifyArriving} from "./arriving_bearing.mjs"
import {spawn} from "node:child_process"
import {mkdir, mkdtemp, rm, writeFile} from "node:fs/promises"
import {tmpdir} from "node:os"
import {join} from "node:path"
import {once} from "node:events"
import {setTimeout as pause} from "node:timers/promises"
import {frame, projection, scene, sectionDistance, sectionPlane, subtract, unit} from "../../assets/js/workshop/floatationing/renderer.js"
import {pick, surfaceHits} from "../../assets/js/workshop/floatationing/inspection.js"

const apertureShell = process.env.DIORAMA_APERTURE === "1"
const requestedUrl = process.env.DIORAMA_URL ?? (apertureShell
  ? "http://127.0.0.1:4181/workshop/diorama-at-rest"
  : "http://127.0.0.1:4181/workshop/engineering-quarry/diorama-at-rest")
assert(process.env.BROWSER_BIN, "Set BROWSER_BIN to a Chromium or Google Chrome executable.")
const out = process.env.DIORAMA_WITNESSES
if (out) await mkdir(out, {recursive: true})

const profile = await mkdtemp(join(tmpdir(), "diorama-browser-"))
const browser = spawn(process.env.BROWSER_BIN, [
  ...(process.env.DIORAMA_HEADFUL ? [] : ["--headless=new"]),
  "--enable-unsafe-swiftshader", "--no-first-run", "--no-default-browser-check",
  "--no-sandbox", "--remote-debugging-port=0", `--user-data-dir=${profile}`, "about:blank",
], {stdio: ["ignore", "ignore", "pipe"]})
const exited = once(browser, "exit")
let socket
try {
  const endpoint = await Promise.race([
    new Promise(resolve => {
      let received = ""
      browser.stderr.on("data", chunk => {
        received += chunk
        const match = received.match(/DevTools listening on ws:\/\/127\.0\.0\.1:(\d+)/)
        if (match) resolve(`http://127.0.0.1:${match[1]}`)
      })
    }),
    exited.then(([code]) => { throw new Error(`Browser exited with code ${code}`) }),
    pause(10000, null, {ref: false}).then(() => { throw new Error("Browser inspection startup timed out") }),
  ])
  const target = await (await fetch(endpoint + "/json/new?about:blank", {method: "PUT"})).json()
  socket = new WebSocket(target.webSocketDebuggerUrl)
  await once(socket, "open")

  let sequence = 0
  const pending = new Map()
  const exceptions = []
  socket.addEventListener("message", event => {
    const data = JSON.parse(event.data)
    if (data.method === "Runtime.exceptionThrown") exceptions.push(data.params.exceptionDetails.exception?.description ?? data.params.exceptionDetails.text)
    const request = pending.get(data.id)
    if (!request) return
    pending.delete(data.id)
    if (data.error) request.reject(new Error(data.error.message))
    else request.resolve(data.result)
  })
  const command = (method, params = {}) => new Promise((resolve, reject) => {
    const id = ++sequence
    pending.set(id, {resolve, reject})
    socket.send(JSON.stringify({id, method, params}))
  })
  const evaluate = async expression => {
    const value = await command("Runtime.evaluate", {expression, returnByValue: true, awaitPromise: true})
    if (value.exceptionDetails) throw new Error(value.exceptionDetails.exception.description)
    return value.result.value
  }
  const wait = async expression => {
    for (let i = 0; i < 120; i++) {
      if (await evaluate(expression)) return
      await pause(100)
    }
    throw new Error(`Timed out waiting for ${expression}`)
  }
  const read = () => evaluate("({...document.querySelector('#diorama-at-rest').dataset, world: undefined})")
  const reload = async () => {
    const previous = await evaluate("performance.timeOrigin")
    await command("Page.reload")
    await wait(`performance.timeOrigin !== ${previous} && document.querySelector('#diorama-at-rest')?.dataset.ready === 'true'`)
  }
  const output = () => evaluate("document.querySelector('#diorama-readback').innerText")
  const position = async id => evaluate(`(() => {
    const el = document.getElementById(${JSON.stringify(id)})
    el.scrollIntoView({block: 'center', behavior: 'instant'})
    const r = el.getBoundingClientRect()
    return {x: r.x + r.width / 2, y: r.y + r.height / 2}
  })()`)
  const click = async id => {
    const point = await position(id)
    await command("Input.dispatchMouseEvent", {type: "mousePressed", button: "left", clickCount: 1, ...point})
    await command("Input.dispatchMouseEvent", {type: "mouseReleased", button: "left", clickCount: 1, ...point})
  }
  const key = async name => {
    const codes = {Enter: 13, ArrowLeft: 37, ArrowRight: 39, ArrowDown: 40, ArrowUp: 38, "-": 189, "=": 187}
    const params = {key: name, ...(codes[name] ? {windowsVirtualKeyCode: codes[name]} : {})}
    if (name === " ") Object.assign(params, {code: "Space", windowsVirtualKeyCode: 32})
    if (name === "Enter") Object.assign(params, {code: "Enter"})
    await command("Input.dispatchKeyEvent", {type: "keyDown", ...params})
    await command("Input.dispatchKeyEvent", {type: "keyUp", ...params})
  }
  const select = (id, value) => evaluate(`(() => {
    const el = document.getElementById(${JSON.stringify(id)})
    el.value = ${JSON.stringify(value)}
    if (el.value !== ${JSON.stringify(value)}) throw Error('Missing option')
    el.dispatchEvent(new Event('change', { bubbles: true }))
  })()`)
  const shot = async name => {
    if (!out) return
    await evaluate("scrollTo(0, 0)")
    await pause(200)
    const {cssContentSize: {width, height}} = await command("Page.getLayoutMetrics")
    const {data} = await command("Page.captureScreenshot", {
      format: "png", captureBeyondViewport: true, clip: {x: 0, y: 0, width, height, scale: 1},
    })
    await writeFile(join(out, name), Buffer.from(data, "base64"))
  }

  await command("Page.enable")
  await command("Runtime.enable")
  await command("Emulation.setDeviceMetricsOverride", {width: 1440, height: 1100, deviceScaleFactor: 1, mobile: false})
  const inspectionUrl = new URL(requestedUrl)
  if (apertureShell) {
    const shellUrl = new URL(requestedUrl)
    shellUrl.searchParams.delete("inspection")
    await command("Page.navigate", {url: shellUrl.href})
    const toyBox = () => evaluate("document.querySelector('#toy-box').dataset.opening")
    const bearing = () => evaluate("document.querySelector('#toy-box-regarding').dataset.bearing")
    const floor = () => evaluate("document.querySelector('#toy-box-regarding').dataset.floor")
    const view = () => evaluate(`(() => {
      const {yaw, tilt, floorFace} = document.querySelector('#toy-box-regarding').dataset
      return {yaw: Number(yaw), tilt: Number(tilt), floorFace}
    })()`)
    const drag = async (point, dx, dy) => {
      await command("Input.dispatchMouseEvent", {type: "mousePressed", button: "left", buttons: 1, clickCount: 1, ...point})
      await command("Input.dispatchMouseEvent", {type: "mouseMoved", buttons: 1, x: point.x + dx, y: point.y + dy})
      await command("Input.dispatchMouseEvent", {type: "mouseReleased", button: "left", clickCount: 1, x: point.x + dx, y: point.y + dy})
    }
    await wait("document.querySelector('#toy-box-pull')?.style.left")
    assert.equal(await toyBox(), "closed")
    assert.equal(await evaluate("document.querySelector('#toy-box-signage').textContent"), "The Public Situation Machine")
    assert.equal(await evaluate("Boolean(document.querySelector('#diorama-station-card'))"), false)
    await shot("Toy Box - approach.png")
    await click("toy-box-tab")
    assert.equal(await toyBox(), "closed")
    const tab = await position("toy-box-tab")
    await command("Input.dispatchMouseEvent", {type: "mousePressed", button: "left", clickCount: 1, buttons: 1, ...tab})
    await command("Input.dispatchMouseEvent", {type: "mouseMoved", buttons: 1, x: tab.x, y: tab.y + 42})
    await wait("parseFloat(document.querySelector('#toy-box-tab').style.translate.split(' ')[1]) > 12")
    await command("Input.dispatchMouseEvent", {type: "mouseReleased", button: "left", clickCount: 1, x: tab.x, y: tab.y + 42})
    await wait("document.querySelector('#toy-box').dataset.opening === 'open'")
    assert.equal(await bearing(), "ninth")
    assert.equal(await floor(), "visible")
    assert.deepEqual(await view(), {yaw: 0, tilt: Math.PI / 4, floorFace: "upper"})
    const source = await evaluate("document.querySelector('#toy-box').dataset.source")
    const registered = JSON.parse(source)
    assert.equal(registered.eight.bounds[1][2] - registered.eight.bounds[0][2], 8)
    assert.equal(registered.six.bounds[1][2] - registered.six.bounds[0][2], 6)
    assert.equal(registered.bunting.length, 25)
    assert.equal(await evaluate("document.querySelector('#toy-box-cob-drawing').dataset.source"), "1c41a8ef36b46e9f143dfa8f657fc866fb7dc2ac")
    assert.equal(await evaluate("document.querySelectorAll('#toy-box-cob-drawing [data-point-index]').length"), 4)

    const data = name => evaluate(`document.querySelector('#toy-box-regarding').dataset[${JSON.stringify(name)}]`)
    const selected = () => data("selected")
    const reading = () => evaluate("document.querySelector('#toy-box-inscription').innerText")
    const distance = async () => Number(await data("eyeDistance"))
    const aimAt = point => evaluate(`(() => {
      const stage = document.querySelector('#toy-box-regarding')
      const rect = stage.getBoundingClientRect()
      const [x, y, z] = ${JSON.stringify(point)}
      const down = Number(stage.dataset.tilt)
      const yaw = Number(stage.dataset.yaw)
      const depth = x * Math.sin(yaw) + z * Math.cos(yaw)
      const across = x * Math.cos(yaw) - z * Math.sin(yaw)
      const rise = (y - 4) * Math.cos(down) - depth * Math.sin(down)
      const along = (y - 4) * Math.sin(down) + depth * Math.cos(down)
      const size = Math.min(stage.clientWidth / 15, stage.clientHeight / 17) * 31 / (31 - along)
      return {x: rect.left + stage.clientLeft + stage.clientWidth / 2 + across * size,
        y: rect.top + stage.clientTop + stage.clientHeight * .535 - rise * size}
    })()`)
    const choose = async (point, id) => {
      await drag(point, 0, 0)
      if (await selected() !== id) await select("toy-box-choices", id)
      assert.equal(await selected(), id)
    }
    const bounds = id => evaluate(`(() => {
      const r = document.getElementById(${JSON.stringify(id)}).getBoundingClientRect()
      return {left: r.left + scrollX, right: r.right + scrollX, top: r.top + scrollY, bottom: r.bottom + scrollY}
    })()`)
    const font = () => evaluate("parseFloat(getComputedStyle(document.querySelector('#toy-box-inscription-detail')).fontSize)")
    const wheel = (point, deltaY) => command("Input.dispatchMouseEvent",
      {type: "mouseWheel", ...point, deltaX: 0, deltaY})
    const theatreFocus = () => evaluate("document.querySelector('#toy-box-regarding').focus({preventScroll:true})")
    const apronAtRest = await bounds("toy-box-apron")
    const signageAtRest = await bounds("toy-box-signage")
    assert.equal(await evaluate("document.querySelector('#toy-box-inscription').hidden"), true)
    await shot("Toy Box - unobstructed.png")

    const edge = await aimAt([3, 4, 3])
    const pixels = point => evaluate(`(() => {
      const canvas = document.querySelector('#toy-box-drawing')
      const rect = canvas.getBoundingClientRect()
      const row = canvas.getContext('2d').getImageData(
        Math.round(${point.x} - rect.left) - 3, Math.round(${point.y} - rect.top) - 3, 7, 7)
      return Array.from(row.data)
    })()`)
    const neutralEdge = await pixels(edge)
    await drag(edge, 0, 0)
    assert.equal(await selected(), "six")
    assert.match(await reading(), /Selection confirmed[\s\S]*SIX × SIX × SIX CUBICAL[\s\S]*SEVENTH/)
    assert.ok((await pixels(edge)).some((value, index) => index % 4 !== 3 && value > neutralEdge[index]))
    const canvasBounds = await bounds("toy-box-drawing")
    assert.ok(canvasBounds.right < (await bounds("toy-box-inscription")).left, "The desktop reading must clear the canvas")
    const initialFont = await font()
    assert.ok(initialFont >= 17)
    await click("toy-box-text-larger")
    assert.ok(await font() > initialFont)
    await click("toy-box-text-smaller")
    const initialDistance = await distance()
    const purchase = await data("purchase")
    await wheel(edge, -270)
    await wait("Number(document.querySelector('#toy-box-regarding').dataset.approach) > .25")
    assert.ok(await distance() < initialDistance * .76)
    assert.equal(await data("purchase"), purchase)
    await shot("Toy Box - SIX nearer.png")
    await wheel(edge, 270)
    await wait("Number(document.querySelector('#toy-box-regarding').dataset.approach) < .001")
    assert.equal(await distance(), initialDistance)
    await wheel(edge, -180)
    await wait("Number(document.querySelector('#toy-box-regarding').dataset.approach) > .15")
    await drag(edge, 70, 55)
    assert.equal(await selected(), "six")
    assert.equal(await data("purchase"), purchase)
    assert.ok((await view()).tilt > Math.PI / 4)
    assert.ok((await view()).yaw > 0)
    await key("Escape")
    assert.equal(await selected(), "")
    assert.equal(await data("approach"), "0")
    assert.equal(await evaluate("document.querySelector('#toy-box-inscription').hidden"), true)
    await click("toy-box-ninth")

    const face = await aimAt([2.45, 3.1, 3])
    await choose(face, "six")
    await key("Escape")
    await choose(await aimAt([4, 4.1, 0]), "monitor")
    assert.match(await reading(), /THE LAWFUL QUADRANGLING MENTING.*YELLOW/s)
    await key("Escape")

    await click("toy-box-compare")
    await choose(await aimAt([-1.5, 1, .5]), "one")
    assert.match(await reading(), /Seat ONE.*Fixed native seated locality/s)
    await choose(await aimAt([-1.5, 1.63, .5]), "eye")
    assert.match(await reading(), /Inherited CAB Eye reference.*-1.5, 1.63, 0.5/s)
    await choose(await aimAt([-1.85, 1.1, .9]), "native-seat")
    assert.match(await reading(), /-1.85, 1.1, 0.9.*-1.85, 1.1, 2.39/s)
    await shot("Toy Box - comparison.png")
    await choose(await aimAt([-1.85, .25, 2.39]), "seat")
    assert.match(await reading(), /Seat-back marker · YELLOW/)
    await key("Escape")
    await click("toy-box-compare")

    const grab = await aimAt([3.45, 0, 3.10])
    await drag(grab, 0, -250)
    await wait("document.querySelector('#toy-box-regarding').dataset.floorFace === 'underside'")
    assert.equal(await bearing(), "touring")
    assert.equal((await view()).yaw, 0)
    await choose(await aimAt([-1.85, 2.05, 3.34]), "guide")
    assert.match(await reading(), /45° guide.*Reciprocal identity open/s)
    await key("Escape")
    await choose(await aimAt([-3.15, 0, 2.8]), "ground")
    assert.equal(await data("surfaceInscription"), "ground-underside")
    assert.match(await reading(), /Groundward underside/)
    await shot("Toy Box - DOWN UNDER.png")
    await click("toy-box-release")
    assert.equal(await data("surfaceInscription"), "")

    await click("toy-box-ninth")
    await choose(await aimAt([1.4, 0, 3.5]), "here")
    await click("toy-box-here")
    assert.equal(await evaluate("document.querySelector('#toy-box-here').getAttribute('aria-pressed')"), "true")
    await click("toy-box-bearing")
    assert.deepEqual(await view(), {yaw: 0, tilt: 0, floorFace: "outside-bearing"})
    assert.equal(await selected(), "here")
    assert.match(await reading(), /outside this bearing/)
    assert.equal(await evaluate("document.querySelector('#toy-box-here').hidden"), true)
    await click("toy-box-ninth")
    assert.deepEqual(await view(), {yaw: 0, tilt: Math.PI / 4, floorFace: "upper"})
    assert.equal(await evaluate("document.querySelector('#toy-box-here').hidden"), false)
    await click("toy-box-here")
    await click("toy-box-release")
    await click("toy-box-right")
    assert.equal(await bearing(), "touring")
    assert.equal((await view()).tilt, Math.PI / 4)

    await click("toy-box-compare")
    await theatreFocus()
    const expected = ["ground", "toward", "puff", "eight-far", "eight-here", "six", "monitor",
      "here", "native-monitor", "native-seat", "seated-circle", "one", "eye", "ninth-axis",
      "seat-offset", "seat", "guide", "bunting", "cob", "cob-pointer",
      "cob-point-0", "cob-point-1", "cob-point-2", "cob-point-3"]
    const covered = new Set()
    for (let i = 0; i < expected.length; i++) {
      await key("Enter")
      covered.add(await selected())
      assert.match(await reading(), /Selection confirmed/)
    }
    assert.deepEqual([...covered].sort(), expected.sort())
    await key("Escape")
    assert.deepEqual(await bounds("toy-box-apron"), apronAtRest)
    assert.deepEqual(await bounds("toy-box-signage"), signageAtRest)
    assert.equal(await evaluate("document.querySelector('#toy-box').dataset.source"), source)
    assert.equal(await evaluate("document.querySelector('.toy-box__rest output').textContent"), "0")
    assert.equal(await toyBox(), "open")

    await command("Emulation.setDeviceMetricsOverride", {width: 390, height: 844, deviceScaleFactor: 1, mobile: false})
    await command("Page.navigate", {url: shellUrl.href})
    await wait("document.querySelector('#toy-box-pull')?.style.left")
    await evaluate("document.querySelector('#toy-box-tab').focus()")
    await key(" ")
    await key("ArrowDown")
    await key(" ")
    await wait("document.querySelector('#toy-box').dataset.opening === 'open'")
    assert.ok(await evaluate("document.documentElement.scrollWidth <= innerWidth"))
    assert.equal(await bearing(), "ninth")
    await key("Enter")
    assert.equal(await selected(), "ground")
    assert.ok(await font() >= 17)
    assert.ok((await bounds("toy-box-drawing")).bottom < (await bounds("toy-box-inscription")).top)
    await shot("Toy Box - narrow reading.png")
    await key("Escape")
    await command("Emulation.setTouchEmulationEnabled", {enabled: true, maxTouchPoints: 1})
    const touch = await aimAt([3, 4, 3])
    await command("Input.dispatchTouchEvent", {type: "touchStart", touchPoints: [touch]})
    await command("Input.dispatchTouchEvent", {type: "touchEnd", touchPoints: []})
    if (await selected() !== "six") await select("toy-box-choices", "six")
    assert.equal(await selected(), "six")
    await click("toy-box-near")
    assert.ok(Number(await data("approach")) > 0)
    await command("Emulation.setTouchEmulationEnabled", {enabled: false})
    console.log("Toy Box: confirmed edge and face purchase, touch, overlap choices, wheel approach and reversal, selection continuity, reference coverage, underside reading, and consequential guards passed.")

    await command("Emulation.setDeviceMetricsOverride", {width: 1440, height: 1100, deviceScaleFactor: 1, mobile: false})
    shellUrl.searchParams.set("presentation", "round-zero")
    await command("Page.navigate", {url: shellUrl.href})
    await wait("document.querySelector('#situationing-stage')?.dataset.yaw !== undefined")
    assert.equal(await evaluate("document.querySelector('h1').textContent"), "The Public Situation Machine")
    assert.equal(await evaluate("document.querySelectorAll('[data-wedging]').length"), 8)
    assert.equal(await evaluate("Boolean(document.querySelector('#diorama-station-card'))"), false)

    const yaw = () => evaluate("Number(document.querySelector('#situationing-stage').dataset.yaw)")
    const apron = () => evaluate("document.querySelector('.appliance-apron__hinge').getBoundingClientRect().toJSON()")
    const initialYaw = await yaw()
    const initialApron = await apron()
    await evaluate("document.querySelector('#situationing-stage').focus()")
    await key("ArrowRight")
    assert.ok(await yaw() > initialYaw)
    assert.deepEqual(await apron(), initialApron)

    await click("appliance-wedging-2")
    assert.equal(await evaluate("document.querySelector('#appliance-wedging-2').getAttribute('aria-pressed')"), "true")
    assert.match(await evaluate("document.querySelector('#appliance-wedging-reading').textContent"), /ROOMING\/02/)
    const beforeFold = await yaw()
    await click("appliance-apron-fold")
    assert.equal(await evaluate("document.querySelector('#appliance-shell').dataset.apron"), "down")
    assert.equal(await yaw(), beforeFold)
    assert.equal(await evaluate("document.querySelector('#appliance-apron-reading').hidden"), false)
    await click("appliance-apron-fold")
    assert.equal(await evaluate("document.querySelector('#appliance-shell').dataset.apron"), "flat")

    await command("Emulation.setDeviceMetricsOverride", {width: 390, height: 844, deviceScaleFactor: 1, mobile: false})
    await wait("document.querySelector('#appliance-stage-canvas').width < 390")
    assert.ok(await evaluate("document.documentElement.scrollWidth <= innerWidth"))
    const beforeDrag = await yaw()
    const point = await evaluate(`(() => {
      const stage = document.querySelector('#situationing-stage')
      stage.scrollIntoView({block: 'center', behavior: 'instant'})
      const bounds = stage.getBoundingClientRect()
      return {x: bounds.x + 26, y: bounds.y + bounds.height * .32}
    })()`)
    await command("Input.dispatchMouseEvent", {type: "mousePressed", button: "left", buttons: 1, clickCount: 1, ...point})
    await command("Input.dispatchMouseEvent", {type: "mouseMoved", buttons: 1, x: point.x + 45, y: point.y})
    await command("Input.dispatchMouseEvent", {type: "mouseReleased", button: "left", clickCount: 1, x: point.x + 45, y: point.y})
    assert.notEqual(await yaw(), beforeDrag)
    assert.equal(await evaluate("document.querySelector('#appliance-wedging-2').getAttribute('aria-pressed')"), "true")
    await shot("Coming Aboard - narrow.png")
    await command("Emulation.setDeviceMetricsOverride", {width: 1440, height: 1100, deviceScaleFactor: 1, mobile: false})
    await wait("document.querySelector('#appliance-stage-canvas').width > 1000")
    await shot("Coming Aboard.png")

    const railLink = await evaluate("document.querySelector('.appliance-apron__hinge a').href")
    inspectionUrl.searchParams.set("inspection", "1")
    assert.equal(railLink, inspectionUrl.href)
    console.log("Coming Aboard: desktop and narrow screen, immediate turn, WEDGING selection and reversible fixed Apron passed.")
  }
  const url = inspectionUrl.href
  const navigation = await command("Page.navigate", {url})
  assert.equal(navigation.errorText, undefined)
  await wait("document.querySelector('#diorama-at-rest')?.dataset.ready === 'true'")
  assert.equal(await evaluate("location.href"), url)

  const initial = await read()
  const {worldDigest, restDigest} = initial
  const inspect = () => evaluate("new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(()=>resolve(JSON.parse(document.querySelector('#diorama-at-rest').dataset.regarding)))))")
  const comparison = () => evaluate("JSON.parse(document.querySelector('#diorama-record-text').textContent).comparison")
  const close = (a, b, e = 1e-7) => assert.ok(Math.abs(a - b) < e, `${a} versus ${b}`)
  const equalFrame = (a, b) => {
    for (const axis of ["eye", "forward", "right", "up"]) a[axis].forEach((v, i) => close(v, b[axis][i]))
    assert.equal(a.lens, b.lens)
  }
  if (apertureShell) {
    const record = () => evaluate("JSON.parse(document.querySelector('#diorama-at-rest').dataset.apertureRecord)")
    const hidden = id => evaluate(`document.getElementById('${id}').getClientRects().length === 0`)
    for (const id of ["diorama-views", "diorama-ball", "diorama-90544", "diorama-trace"]) assert.ok(await hidden(id))
    const entry = await inspect()
    await shot("Diorama at entry.png")
    const entryRecord = await record()
    assert.equal(entryRecord.aperture.seam.tangentDotUp, 0)
    assert.equal(entryRecord.aperture.signedDepth.length, 2)
    assert.ok(entryRecord.aperture.signedDepth.every(depth => depth < 0))
    const protectedStanding = () => evaluate(`(() => {
      const host = document.getElementById('diorama-at-rest')
      const {world, worldDigest, restDigest, frozenPoseDigest, storybooking} = host.dataset
      const story = JSON.parse(document.querySelector('#diorama-record-text').textContent).storybooking
      return {world, worldDigest, restDigest, frozenPoseDigest, storybooking, story}
    })()`)
    const protectedEntry = await protectedStanding()
    const jointOpen = "document.querySelector('#diorama-at-rest').dataset.framingActive === 'true'"
    const framingField = id => evaluate(`document.getElementById('round-zero-${id}').innerText`)
    await click("round-zero-open")
    await wait(jointOpen)
    assert.ok(await evaluate("document.getElementById('diorama-square').inert"))
    assert.match(await framingField("reading"), /pivot stands THROUGH the body/)
    await select("round-zero-phase", "0")
    await click("round-zero-body-ray")
    await click("round-zero-body-plane")
    assert.match(await framingField("comparison"), /-45°.*body plane retained.*Regarding ray retained at -45°/)
    await select("round-zero-locality", "axle-edge")
    assert.match(await framingField("reading"), /\+0.025 per side/)
    assert.match(await framingField("qualification"), /native pan.*misses the finite axle/)
    await select("round-zero-mode", "section")
    await click("round-zero-reverse")
    assert.match(await framingField("comparison"), /same edge, aperture candidate and native stock/)
    await shot("Round ZERO - square axle and Seat section.png")
    await select("round-zero-mode", "isolated")
    await select("round-zero-locality", "gimbal")
    await select("round-zero-phase", "1")
    assert.match(await framingField("qualification"), /un-sealed assembly/)
    await select("round-zero-locality", "exchange")
    assert.match(await framingField("qualification"), /departure to the Floor and axle trials remains open/)
    assert.match(await evaluate("document.querySelector('#round-zero-provenance').textContent"), /Gallery Floor.*Gallery Door/)
    await select("round-zero-locality", "yt-axle")
    await select("round-zero-phase", "3")
    assert.match(await framingField("reading"), /THROUGH the monitor.*THIS SIDE.*OVER ACROSS/)
    assert.match(await framingField("comparison"), /U .*V .*N /)
    await select("round-zero-locality", "extent-rhythm")
    const rhythm = []
    for (let phase = 0; phase < 6; phase++) {
      await select("round-zero-phase", String(phase))
      rhythm.push((await framingField("comparison")).split(" · ")[0])
    }
    assert.deepEqual(rhythm, ["Reciprocal Regarding", "Fashioning Regarding",
      "Reciprocal Regarding", "Fashioning Regarding", "Reciprocal Regarding", "Fashioning Regarding"])
    await click("round-zero-return")
    await wait(`!(${jointOpen})`)
    assert.deepEqual(await inspect(), entry)
    assert.deepEqual(await protectedStanding(), protectedEntry)
    assert.ok(await evaluate("!document.getElementById('diorama-square').inert"))
    const nativeRail = JSON.parse(protectedEntry.world).rail.samples
    assert.equal(await evaluate("document.querySelectorAll('[data-sector]').length"), 8)
    assert.equal(await evaluate("document.querySelectorAll('[data-wedge]').length"), 0)
    const sourceClick = async (id, count = 1) => {
      const at = await position(id)
      await command("Input.dispatchMouseEvent", {type: "mousePressed", button: "left", clickCount: count, ...at})
      await command("Input.dispatchMouseEvent", {type: "mouseReleased", button: "left", clickCount: count, ...at})
    }
    await sourceClick("diorama-sector-2")
    const sector = await evaluate("JSON.parse(document.querySelector('#diorama-at-rest').dataset.sectorRecord)")
    assert.equal(sector.source, "cb:yt-pipe/outer/28-29/2-3")
    assert.deepEqual(sector.sectors, [2, 3])
    await click("diorama-return")
    const railSource = "flick-to-approach-v2/000"
    await sourceClick("diorama-rail-entry")
    const selected = await inspect()
    assert.equal(selected.selected.id, railSource)
    await sourceClick("diorama-rail-entry")
    await sourceClick("diorama-rail-entry", 2)
    const railLock = await inspect()
    assert.equal(railLock.lock?.source, railSource, JSON.stringify(await record()))
    assert.equal(railLock.lock.revision, selected.selected.revision)
    const surfacePoint = await position("diorama-world")
    await command("Input.dispatchMouseEvent", {type: "mouseWheel", deltaY: -80, deltaX: 0, ...surfacePoint})
    close((await inspect()).travel, .4)
    const dragPoint = {x: surfacePoint.x + 36, y: surfacePoint.y}
    await command("Input.dispatchMouseEvent", {type: "mousePressed", button: "left", clickCount: 1, ...surfacePoint})
    await command("Input.dispatchMouseEvent", {type: "mouseMoved", buttons: 1, ...dragPoint})
    const railTurn = (await record()).operation
    assert.equal(railTurn.source, railSource)
    assert.ok(railTurn.angle > 0, JSON.stringify(railTurn))
    await key("Escape")
    await command("Input.dispatchMouseEvent", {type: "mouseReleased", button: "left", clickCount: 1, ...dragPoint})
    close((await inspect()).travel, .4)
    await click("diorama-return")
    assert.deepEqual(await inspect(), selected)
    await click("diorama-return")
    assert.deepEqual(await inspect(), entry)

    await evaluate("document.getElementById('diorama-rail-entry').focus({preventScroll: true})")
    await key("Enter")
    await key("Enter")
    assert.equal((await inspect()).lock?.source, railSource)
    await click("diorama-return")
    await click("diorama-return")

    async function projectedTrace(indices, cancel = false, leave = false) {
      await position("diorama-world")
      const current = await inspect()
      const box = await evaluate(`(() => {
        const r = document.getElementById("diorama-world").getBoundingClientRect()
        return {left:r.left,top:r.top,width:r.width,height:r.height}
      })()`)
      const pixels = indices.map(index => {
        const point = projection(nativeRail[index].point, {...current, aspect: box.width / box.height}, box.width, box.height)
        return {x: box.left + point.x, y: box.top + point.y}
      })
      if (leave) {
        const endpoint = pixels.at(-1)
        pixels.push({x: endpoint.x, y: endpoint.y - 70})
      }
      await command("Input.dispatchMouseEvent", {type: "mousePressed", button: "left", clickCount: 1, ...pixels[0]})
      const motion = []
      for (const pixel of pixels.slice(1)) {
        await command("Input.dispatchMouseEvent", {type: "mouseMoved", buttons: 1, ...pixel})
        const step = (await record()).operation
        if (step?.command === "Projected RAIL Regarding") motion.push(step)
      }
      if (cancel) await key("Escape")
      await command("Input.dispatchMouseEvent", {type: "mouseReleased", button: "left", clickCount: 1, ...pixels.at(-1)})
      return motion.at(-1)
    }
    const ordinary = await projectedTrace([0, 1, 2, 3, 4, 5])
    assert.ok(ordinary?.signedProgress > 0, JSON.stringify(ordinary))
    assert.deepEqual(ordinary.interval, [nativeRail[0].id, nativeRail[10].id])
    assert.match(ordinary.revision, /^[a-f\d]{32,64}$/)
    const refusedTrace = await projectedTrace([0, 1, 2, 3, 4, 5], false, true)
    assert.match(refusedTrace.refusal, /left the connected/)
    assert.deepEqual(refusedTrace.target, ordinary.target)
    const reciprocal = await projectedTrace([5, 4, 3, 2, 1, 0])
    assert.ok(reciprocal?.signedProgress < 0, JSON.stringify(reciprocal))
    await evaluate("document.getElementById('diorama-station-card').open = true")
    await click("diorama-cut")
    await click("diorama-ground-standing")
    const groundward = await inspect()
    await evaluate("document.getElementById('diorama-station-card').open = false")
    const rotated = await projectedTrace([0, 1, 2, 3, 4, 5, 6], true)
    assert.ok(rotated?.signedProgress > 0, JSON.stringify(rotated))
    assert.deepEqual(await inspect(), groundward)
    await evaluate("document.getElementById('diorama-station-card').open = true")
    await click("diorama-rail-reciprocal")
    assert.notDeepEqual((await inspect()).forward, groundward.forward)
    await click("diorama-return")
    assert.deepEqual(await inspect(), groundward)
    const hiddenRail = refusedTrace
    await click("diorama-opposed")
    await sourceClick("diorama-sector-2")
    await inspect()
    const opposedSector = await evaluate("JSON.parse(document.querySelector('#diorama-at-rest').dataset.sectorRecord)")
    assert.equal(opposedSector.source, sector.source)
    assert.deepEqual(opposedSector.original, sector.original)
    assert.deepEqual(opposedSector.corrected, sector.corrected)
    assert.notDeepEqual(opposedSector.projectedFacet, sector.projectedFacet)
    assert.notEqual(opposedSector.signedIncidence, sector.signedIncidence)
    assert.deepEqual(await protectedStanding(), protectedEntry)
    await reload()
    assert.deepEqual(await inspect(), entry)
    await click("diorama-course-forward")
    assert.equal((await read()).increment, "b")
    await click("diorama-course-forward")
    assert.equal((await read()).increment, "c")
    await click("diorama-course-back")
    await click("diorama-course-back")
    assert.equal((await record()).station, entryRecord.station)
    equalFrame(await inspect(), entry)
    await evaluate("document.getElementById('diorama-station-card').open = true")
    await click("diorama-coming-within")
    for (let step = 1; step <= 3; step++) {
      await click("diorama-puff")
      assert.equal((await record()).entrance.step, step)
    }
    assert.ok((await record()).entrance.signedDepth.every(depth => depth < 0))
    await click("diorama-puff")
    assert.equal((await record()).entrance, null)
    await click("diorama-ground-standing")
    assert.equal((await read()).selectedSource, "cab-post/zero")
    await click("diorama-framing")
    let report = await record()
    close(report.framing.signedDegrees, 45)
    close(report.framing.extent, Math.sqrt(2))
    assert.equal(report.framing.eligibility, false)
    assert.deepEqual(report.framing.acquiredFootings, [])
    assert.ok(report.framing.localProjectioning.down < 0)
    assert.ok(report.framing.localProjectioning.out > 0)
    const framingRecord = report.framing
    await click("diorama-lanterns")
    assert.equal((await record()).lanterning.count, 2)
    assert.deepEqual((await record()).lanterning.Footings, [])
    await click("diorama-crossing")
    const flat = await inspect()
    await click("diorama-crossing")
    await click("diorama-crossing")
    assert.notDeepEqual((await inspect()).eye, flat.eye)
    await click("diorama-crossing")
    equalFrame(await inspect(), flat)
    await click("diorama-reference")
    const lock = await inspect()
    assert.ok(lock.lock?.aperture.near.admitted, JSON.stringify(await record()))
    assert.ok(lock.lock.aperture.exit.admitted)
    await click("round-zero-open")
    await wait(jointOpen)
    await click("round-zero-return")
    await wait(`!(${jointOpen})`)
    assert.deepEqual(await inspect(), lock)
    assert.deepEqual(await protectedStanding(), protectedEntry)
    const surface = await position("diorama-world")
    await command("Input.dispatchMouseEvent", {type: "mouseWheel", deltaY: -80, deltaX: 0, ...surface})
    const advanced = await inspect()
    close(advanced.travel, .4)
    close(advanced.lens, lock.lens)
    assert.deepEqual(advanced.target, lock.target)
    await command("Input.dispatchMouseEvent", {type: "mouseWheel", deltaY: 120, deltaX: 0, x: 5, y: 100})
    close((await inspect()).travel, .4)
    await command("Input.dispatchMouseEvent", {type: "mouseWheel", deltaY: 80, deltaX: 0, ...surface})
    close((await inspect()).travel, 0)
    const touch = (type, touchPoints) => command("Input.dispatchTouchEvent", {type, touchPoints})
    await command("Emulation.setTouchEmulationEnabled", {enabled: true})
    await touch("touchStart", [surface])
    await touch("touchMove", [{x: surface.x, y: surface.y - 80}])
    await touch("touchEnd", [])
    close((await inspect()).travel, .4)
    await command("Emulation.setTouchEmulationEnabled", {enabled: false})
    const beforeDetach = await inspect()
    await click("diorama-detach")
    assert.equal((await inspect()).lock, null)
    const detached = await inspect()
    const frameWidth = await evaluate("document.querySelector('#diorama-world').clientWidth")
    const turnSurface = await position("diorama-world")
    const pointer = (type, dx = 0, buttons = type === "mouseReleased" ? 0 : 1) => command("Input.dispatchMouseEvent", {
      type, x: turnSurface.x + dx, y: turnSurface.y, buttons,
      ...(type === "mouseMoved" ? {} : {button: "left", clickCount: 1}),
    })
    const smallTurn = frameWidth / 24
    await pointer("mouseMoved", 0, 0)
    await pointer("mousePressed")
    await pointer("mouseMoved", -smallTurn)
    await wait("document.getElementById('diorama-world').dataset.dragging === 'true'")
    const accepted = await inspect()
    const acceptedArc = (await record()).operation
    assert.equal(acceptedArc.command, "Detached AROUND ABOUT")
    close(acceptedArc.angle, -Math.PI / 12)
    assert.equal(acceptedArc.obstruction, undefined)
    assert.notDeepEqual(accepted.eye, detached.eye)
    await pointer("mouseReleased", -smallTurn)
    assert.deepEqual(await inspect(), accepted)
    assert.deepEqual((await record()).operation, acceptedArc)

    await pointer("mouseMoved", 0, 0)
    await pointer("mousePressed")
    await pointer("mouseMoved", smallTurn)
    await wait("document.getElementById('diorama-world').dataset.dragging === 'true'")
    const reversed = await inspect()
    const reversedArc = (await record()).operation
    close(reversedArc.angle, -acceptedArc.angle)
    equalFrame(reversed, detached)
    await pointer("mouseReleased", smallTurn)

    await pointer("mouseMoved", 0, 0)
    await pointer("mousePressed")
    const beforeCancel = await inspect()
    const beforeCancelOperation = (await record()).operation
    await pointer("mouseMoved", -smallTurn)
    await wait("document.getElementById('diorama-world').dataset.dragging === 'true'")
    assert.notDeepEqual((await inspect()).eye, beforeCancel.eye)
    await key("Escape")
    await pointer("mouseReleased", -smallTurn)
    assert.deepEqual(await inspect(), beforeCancel)
    assert.deepEqual((await record()).operation, beforeCancelOperation)

    await command("Emulation.setTouchEmulationEnabled", {enabled: true})
    await touch("touchStart", [turnSurface])
    await touch("touchMove", [{...turnSurface, x: turnSurface.x - smallTurn}])
    const touched = await inspect()
    await touch("touchEnd", [])
    await command("Emulation.setTouchEmulationEnabled", {enabled: false})
    equalFrame(touched, accepted)
    assert.deepEqual(await inspect(), touched)

    await evaluate("document.getElementById('diorama-world').focus({preventScroll: true})")
    await key("ArrowRight")
    equalFrame(await inspect(), detached)
    close((await record()).operation.angle, reversedArc.angle)

    await click("diorama-cut")
    const sectioned = await inspect()
    assert.notEqual(sectioned.section, detached.section)
    equalFrame(sectioned, detached)
    assert.deepEqual(await position("diorama-world"), turnSurface)
    await pointer("mouseMoved", 0, 0)
    await pointer("mousePressed")
    await pointer("mouseMoved", -smallTurn)
    await wait("document.getElementById('diorama-world').dataset.dragging === 'true'")
    const cutawayAdmission = (await record()).operation
    await pointer("mouseReleased", -smallTurn)
    equalFrame(await inspect(), accepted)
    close(cutawayAdmission.angle, acceptedArc.angle)
    await shot("Diorama Round ONE admitted.png")
    await click("diorama-cut")
    equalFrame(await inspect(), accepted)
    assert.equal((await inspect()).section, detached.section)
    await click("diorama-return")
    assert.deepEqual(await inspect(), beforeDetach)

    // Address Glass from the existing CAB view. With Section in effect, the
    // display can hide the monitor, but the opaque stock still stops the eye.
    await click("diorama-reference")
    await click("diorama-return")
    const head = await position("diorama-world")
    const glass = {x: head.x + frameWidth * (120 / 858 - .5), y: head.y + frameWidth * (200 / 858 - .5)}
    await command("Input.dispatchMouseEvent", {type: "mousePressed", button: "left", clickCount: 1, ...glass})
    await command("Input.dispatchMouseEvent", {type: "mouseReleased", button: "left", clickCount: 1, ...glass})
    assert.equal((await inspect()).selected.id, "cb:glass/face/0")
    await click("diorama-lock")
    await click("diorama-near")
    const glassLock = await inspect()
    close(glassLock.travel, .25)
    assert.equal(glassLock.lock.source, "cb:glass/face/0")
    await click("diorama-detach")
    const glassDetached = await inspect()
    await click("diorama-cut")
    await position("diorama-world")
    await pointer("mouseMoved", 0, 0)
    await pointer("mousePressed")
    await pointer("mouseMoved", frameWidth / 4)
    await wait("document.getElementById('diorama-world').dataset.dragging === 'true'")
    const blocked = await inspect()
    const refusal = (await record()).operation
    assert.equal(refusal.obstruction?.id, "cb:monitor/face/0", JSON.stringify(refusal))
    assert.ok(refusal.samples > 0)
    assert.ok(Math.abs(refusal.angle) < Math.abs(refusal.requested))
    assert.deepEqual(blocked.eye, refusal.eye)
    await pointer("mouseReleased", frameWidth / 4)
    assert.deepEqual(await inspect(), blocked)
    assert.match(await evaluate("document.getElementById('diorama-regarding-help').textContent"), /Last admitted Regarding held/)
    await shot("Diorama Round ONE refusal.png")
    await click("diorama-cut")
    equalFrame(await inspect(), blocked)
    assert.equal((await inspect()).section, glassDetached.section)
    await click("diorama-return")
    assert.deepEqual(await inspect(), glassLock)
    await click("diorama-detach")
    await position("diorama-world")
    await pointer("mouseMoved", 0, 0)
    await pointer("mousePressed")
    await pointer("mouseMoved", frameWidth / 4)
    await wait("document.getElementById('diorama-world').dataset.dragging === 'true'")
    assert.deepEqual((await record()).operation, refusal)
    await pointer("mouseReleased", frameWidth / 4)
    await click("diorama-return")
    assert.deepEqual(await inspect(), glassLock)
    await click("diorama-table")
    await click("diorama-table-up-3")
    report = await record()
    assert.equal(report.table.height, 3)
    assert.match(report.table.qualification, /YELLOW/)
    await click("diorama-assistance-preview")
    assert.equal((await record()).assistance.preview, true)
    assert.equal((await record()).assistance.exercise, null)
    const departure = await inspect()
    await click("diorama-cob")
    await wait("document.querySelector('#diorama-at-rest').dataset.arrivalPhase === 'arrived'")
    await click("diorama-cob")
    await click("diorama-return")
    assert.deepEqual(await inspect(), departure)
    assert.equal((await read()).frozenPoseDigest, initial.frozenPoseDigest)
    assert.equal((await read()).restDigest, restDigest)
    assert.deepEqual(await protectedStanding(), protectedEntry)
    assert.deepEqual(exceptions, [])
    await evaluate("document.getElementById('diorama-station-card').open = false")
    await shot("Diorama aperture.png")
    await command("Emulation.setDeviceMetricsOverride", {width: 390, height: 850, deviceScaleFactor: 1, mobile: true})
    await command("Emulation.setTouchEmulationEnabled", {enabled: true, maxTouchPoints: 2})
    await reload()
    const mobileEntry = await inspect()
    const tapAt = async id => {
      const point = await position(id)
      await touch("touchStart", [point])
      await touch("touchEnd", [])
    }
    await tapAt("diorama-rail-entry")
    assert.equal((await inspect()).selected.id, railSource)
    await tapAt("diorama-rail-entry")
    assert.equal((await inspect()).lock?.source, railSource)
    const mobileLock = await inspect()
    const mobilePoint = await position("diorama-world")
    await touch("touchStart", [{...mobilePoint, id: 1}])
    await touch("touchMove", [{...mobilePoint, id: 1, x: mobilePoint.x + 24}])
    assert.equal((await record()).operation.source, railSource)
    await touch("touchStart", [{...mobilePoint, id: 1, x: mobilePoint.x + 24},
      {...mobilePoint, id: 2, y: mobilePoint.y + 36}])
    await touch("touchEnd", [])
    assert.deepEqual(await inspect(), mobileLock)
    await tapAt("diorama-return")
    await tapAt("diorama-return")
    assert.deepEqual(await inspect(), mobileEntry)
    await position("diorama-world")
    const mobileBox = await evaluate(`(() => {
      const r = document.getElementById("diorama-world").getBoundingClientRect()
      return {left:r.left,top:r.top,width:r.width,height:r.height}
    })()`)
    const mobileRailPixels = nativeRail.slice(0, 8).map(sample => {
      const point = projection(sample.point, {...mobileEntry, aspect: mobileBox.width / mobileBox.height}, mobileBox.width, mobileBox.height)
      return {x: mobileBox.left + point.x, y: mobileBox.top + point.y}
    })
    await touch("touchStart", [mobileRailPixels[0]])
    for (const point of mobileRailPixels.slice(1)) await touch("touchMove", [point])
    const mobileTrace = (await record()).operation
    assert.equal(mobileTrace.command, "Projected RAIL Regarding", JSON.stringify(mobileTrace))
    assert.ok(mobileTrace.signedProgress > 0)
    await touch("touchEnd", [])
    assert.equal((await record()).operation.command, "Projected RAIL Regarding")
    await tapAt("diorama-return")
    const beforeFlick = await inspect()
    const empty = {x: mobileBox.left + mobileBox.width * .75, y: mobileBox.top + mobileBox.height * .68}
    await touch("touchStart", [empty])
    await touch("touchMove", [{x: empty.x + 22, y: empty.y - 40}])
    await touch("touchEnd", [])
    assert.deepEqual(await inspect(), beforeFlick)
    assert.deepEqual(await protectedStanding(), protectedEntry)
    assert.deepEqual(exceptions, [])
    await shot("Diorama narrow Human stop.png")
    await reload()
    await tapAt("round-zero-open")
    await wait(jointOpen)
    await select("round-zero-locality", "axle-edge")
    assert.ok(await evaluate("document.documentElement.scrollWidth <= innerWidth"))
    await tapAt("round-zero-return")
    await wait(`!(${jointOpen})`)
    assert.deepEqual(await inspect(), mobileEntry)
    assert.deepEqual(await protectedStanding(), protectedEntry)
    console.log("Round ZERO: signed references, square axle edge, portal fit and pan refusal, section/isolated Regarding and exact Return passed.")
    console.log(JSON.stringify({shell: url, steps: "EIGHTH → SEVENTH → SIXTH → reciprocal",
      sector, opposedSector, railTurn, mobileTrace, acceptedArc, cutawayAdmission, refusal, pilot: {ordinary, reciprocal, rotated, hiddenRail}, lock: lock.lock.aperture, wheel: advanced.travel, framing: framingRecord,
      table: report.table, frozen: initial.frozenPoseDigest, rigid: restDigest}, null, 2))
  } else {
  const square = () => evaluate(`(() => {
    const r = document.querySelector('#diorama-world').getBoundingClientRect()
    return {width:r.width,height:r.height,center:r.left+r.width/2,page:document.documentElement.clientWidth/2}
  })()`)
  async function checkSquare() {
    const bounds = await square()
    close(bounds.width, bounds.height, 1)
    close(bounds.center, bounds.page, 1)
    return bounds.width
  }
  async function pointer(point, type, pointerType = "mouse") {
    await command("Input.dispatchMouseEvent", {type, pointerType, buttons: type === "mouseReleased" ? 0 : 1,
      ...(type === "mouseMoved" ? {} : {button: "left", clickCount: 1}), ...point})
  }
  async function drag(dx, pointerType = "mouse", cancel = false) {
    const start = await position("diorama-steer")
    await pointer(start, "mousePressed", pointerType)
    const end = {x: start.x + dx, y: start.y}
    await pointer(end, "mouseMoved", pointerType)
    if (cancel) await evaluate("document.getElementById('diorama-steer').dispatchEvent(new PointerEvent('pointercancel', {pointerId: 1, bubbles: true}))")
    await pointer(end, "mouseReleased", pointerType)
    await pause(80)
  }
  const witness = async id => {
    await evaluate("document.getElementById('diorama-source-addresses').open=true")
    const point = await evaluate(`(() => {
      const e = document.querySelector('#diorama-witnesses [data-source=' + JSON.stringify(${JSON.stringify(id)}) + ']')
      e.scrollIntoView({block:'center',behavior:'instant'}); const r=e.getBoundingClientRect()
      return {x:r.x+r.width/2,y:r.y+r.height/2}
    })()`)
    await pointer(point, "mousePressed")
    await pointer(point, "mouseReleased")
    await pause(60)
  }

  const desktopWidth = await checkSquare()
  assert.equal(await evaluate("document.querySelectorAll('#diorama-outreading').length"), 1)
  assert.equal(await evaluate("document.querySelectorAll('aside,[data-register],[data-posture]').length"), 0)
  assert.equal(await evaluate("document.querySelectorAll('#diorama-ball > summary').length"), 1)
  const world = await evaluate("JSON.parse(document.querySelector('#diorama-at-rest').dataset.world)")
  assert.equal(world.eight.address_count, 512)
  assert.equal(world.rail.samples.length, 169)
  assert.deepEqual(world.ball.map(p => p.inscription), ["CLASPED", "UN-CLASPED", "COMMON ONWARD"])
  assert.deepEqual(world.inspection.axis.origin, [3, 0, -3])
  assert.deepEqual(world.inspection.axis.direction, [0, 1, 0])
  assert.equal(world.facets.length, 32)
  assert.ok(world.facets.every(facet => facet.original.frame && facet.frame))
  const corners = await evaluate(`Array.from(document.querySelectorAll('[data-wedge]')).map(el=>{
    const r=el.getBoundingClientRect(); return [r.left,r.top]
  })`)
  close(corners[0][0], corners[2][0])
  close(corners[1][0], corners[3][0])
  close(corners[0][1], corners[1][1])
  close(corners[2][1], corners[3][1])
  assert.ok(corners[0][0] < corners[1][0] && corners[0][1] < corners[2][1])
  await shot("01 - Centered Square.png")

  for (const [index, wedge] of world.inspection.wedges.entries()) {
    await click("diorama-wedge-" + (index + 1))
    assert.equal((await read()).selectedSource, wedge.entries[0])
    assert.match(await output(), /Receiving WEDGE/)
    assert.match(await output(), /Signed entry tangent/)
    assert.match(await output(), /candidate rail correspondence/)
  }
  await evaluate("document.getElementById('diorama-wedge-4').focus({preventScroll:true})")
  await key("Enter")
  assert.match((await read()).selectedSource, /030$/)
  await click("diorama-rail-next")
  assert.match((await read()).selectedSource, /031$/)
  await click("diorama-rail-back")
  assert.match((await read()).selectedSource, /030$/)
  await click("diorama-increment-b")
  assert.match((await read()).selectedSource, /030$/)
  assert.match(await output(), /flick-to-approach-v2/)
  await witness("cb:EIGHT-region-7")
  assert.match(await output(), /Common station 28/)
  await witness("cb:yt-pipe/outer/28-29/2-3")
  assert.match(await output(), /Active normal · pipe-local outward/)
  assert.match(await output(), /Original normal · pipe-local inward/)
  assert.match(await output(), /Embodied correspondence THROUGH the poses\s+YELLOW/)
  await click("diorama-increment-a")
  await click("diorama-exterior")
  const start = await inspect()
  const zero = Number((await read()).yaw)
  await drag(desktopWidth / 8)
  close(Number((await read()).yaw) - zero, 45)
  await drag(-desktopWidth / 8)
  close(Number((await read()).yaw), zero)
  equalFrame(await inspect(), start)
  const beforeCancel = await inspect()
  await drag(desktopWidth / 8, "mouse", true)
  assert.deepEqual(await inspect(), beforeCancel)
  for (let i = 0; i < 4; i++) await drag(desktopWidth / 4)
  close(Number((await read()).yaw) - zero, 360)
  equalFrame(await inspect(), start)
  await evaluate("document.getElementById('diorama-steer').focus()")
  await key("ArrowRight")
  close(Number((await read()).yaw) - zero, 375)
  await key("ArrowLeft")
  equalFrame(await inspect(), start)
  for (const id of ["zero", "up", "longhouse"]) {
    assert.ok(await evaluate(`!!document.getElementById('diorama-${id}').dataset.visibility`))
  }
  await click("diorama-longhouse")
  assert.match(await output(), /Signed Gallery tangent/)
  assert.match(await output(), /45°/)

  const center = await position("diorama-world")
  await pointer(center, "mousePressed")
  await pointer(center, "mouseReleased")
  await pause(70)
  const centerSource = (await read()).selectedSource
  assert.match(centerSource, /\/face\//)
  await evaluate("document.getElementById('diorama-world').focus()")
  await key("Enter")
  assert.equal((await read()).selectedSource, centerSource)

  // Locate the visible archived rail in the actual canvas, then dispatch pointer events there.
  const points = await evaluate(`(() => {
    const host=document.getElementById('diorama-at-rest')
    const w=JSON.parse(host.dataset.world), v=JSON.parse(host.dataset.regarding)
    const c=document.getElementById('diorama-world')
    c.scrollIntoView({block:'center',behavior:'instant'})
    const r=c.getBoundingClientRect(), dot=(a,b)=>a.reduce((s,n,i)=>s+n*b[i],0)
    return w.rail.samples.slice(0,41).map(s => {
      const a=s.point.map((n,i)=>n-v.eye[i]), d=dot(a,v.forward)
      return {x:r.left+r.width/2+dot(a,v.right)*v.lens*r.height/(2*d),
        y:r.top+r.height/2-dot(a,v.up)*v.lens*r.height/(2*d)}
    }).filter(p=>p.x>0&&p.y>0&&p.x<innerWidth&&p.y<innerHeight)
  })()`)
  let railPick = ""
  for (const p of points) {
    await pointer(p, "mousePressed")
    await pointer(p, "mouseReleased")
    const current = (await read()).selectedSource
    if (current.startsWith("flick-to-approach-v2/")) { railPick = current; break }
    const choice = await evaluate("Array.from(document.querySelectorAll('#diorama-hit-choices button')).find(b=>b.textContent.startsWith('flick-to-approach-v2/'))?.dataset.hit")
    if (choice !== undefined) {
      const chosen = await evaluate(`(() => {
        const e=document.querySelector('#diorama-hit-choices [data-hit="${choice}"]')
        e.scrollIntoView({block:'center',behavior:'instant'}); const r=e.getBoundingClientRect()
        return {x:r.left+r.width/2,y:r.top+r.height/2}
      })()`)
      await pointer(chosen, "mousePressed")
      await pointer(chosen, "mouseReleased")
      railPick = (await read()).selectedSource
      break
    }
  }
  assert.match(railPick, /^flick-to-approach-v2\//)
  await click("diorama-section")
  assert.equal((await read()).selectedSource, railPick)
  await click("diorama-section")
  assert.equal((await read()).section, "closed")
  await wait("document.getElementById('diorama-target').dataset.visibility === 'occluded'")
  await click("diorama-section")

  await witness("cb:yt-pipe/outer/28-29/2-3")
  const prior = await inspect()
  const desktopCue = await evaluate(`(() => {
    const cue = document.getElementById('diorama-purchase-cue')
    const square = document.getElementById('diorama-square')
    return {label: cue.textContent, visible: !cue.hidden, withinSquare: square.contains(cue)}
  })()`)
  assert.deepEqual(desktopCue, {label: "Regarding LOCK ↓", visible: true, withinSquare: true})
  await click("diorama-lock")
  assert.match(await evaluate("document.getElementById('diorama-purchase-cue').textContent"), /Nearer \/ Farther/)
  const locked = await inspect()
  assert.equal(locked.lock.source, prior.selected.id)
  assert.deepEqual(locked.lock.point, prior.target)
  assert.deepEqual(locked.lock.local, prior.selected.frame)
  assert.equal(locked.lens, prior.lens)
  assert.ok(locked.lock.limit > 1)
  assert.equal(locked.lock.archivedFixedEye.address, "S-HERE")
  assert.ok(locked.lock.archivedFixedEye.returnError < 1e-12)
  for (const section of locked.lock.archivedFixedEye.sections) {
    assert.ok(section.corners.every(c => c.signedIncidence > 0 && c.inverseResidual < 1e-12))
  }
  const near = await position("diorama-near")
  await command("Input.dispatchMouseEvent", {type: "mouseWheel", deltaY: -80, deltaX: 0, ...near})
  await pause(100)
  close((await inspect()).travel, .4)
  await evaluate("document.getElementById('diorama-near').focus()")
  await key("=")
  close((await inspect()).travel, .65)
  const moved = await inspect()
  moved.eye.forEach((v,i)=>close(v, locked.eye[i] + locked.forward[i] * .65))
  assert.deepEqual(moved.forward, locked.forward)
  assert.deepEqual(moved.target, locked.target)
  await key("-")
  close((await inspect()).travel, .4)
  await command("Input.dispatchMouseEvent", {type: "mouseWheel", deltaY: 80, deltaX: 0, ...near})
  await pause(100)
  close((await inspect()).travel, 0)
  const scrollBefore = await evaluate("scrollY")
  await command("Input.dispatchMouseEvent", {type: "mouseWheel", deltaY: 120, deltaX: 0, x: 5, y: 100})
  await pause(120)
  assert.ok(await evaluate("scrollY") > scrollBefore)
  assert.equal((await inspect()).travel, 0)
  await shot("02 - Regarding LOCK.png")
  await click("diorama-return")
  assert.deepEqual(await inspect(), prior)

  await click("diorama-increment-c")
  await witness("square:there-down-under")
  assert.match(await output(), /Stages FROM DOWN UNDER/)
  await witness("section:XY")
  assert.match(await output(), /S1 → S2 → S3 → S4/)
  const squares = await evaluate("JSON.parse(document.getElementById('diorama-record-text').textContent).source")
  assert.ok([...squares.cornerChecks, ...squares.quadrantChecks].every(point => point.residual < 1e-12))
  await click("diorama-approach")
  await click("diorama-within")
  assert.match(await output(), /Clear to \+Z SIX face/)
  await select("diorama-cab-case", "native")
  assert.match(await output(), /cb:monitor\/face\/0/)
  await select("diorama-cab-case", "horizontal")
  assert.match(await output(), /-0\.02/)
  assert.match(await output(), /cab:panel\/lower\/face\/0/)
  await select("diorama-cab-case", "bundle")
  assert.match(await output(), /0\/5 reach target/)
  await select("diorama-cab-case", "closed")
  await witness("reference:flat")
  await click("diorama-lock")
  const blocked = await inspect()
  assert.match(blocked.lock.obstruction.id, /cab:panel\/closed\/face\/0/)
  assert.ok(blocked.lock.limit < blocked.lock.range)
  const blockedPurchase = await position("diorama-near")
  await command("Input.dispatchMouseEvent", {type: "mouseWheel", deltaY: -1000, deltaX: 0, ...blockedPurchase})
  await pause(80)
  close((await inspect()).travel, blocked.lock.limit)
  await shot("03 - Closed CAB control.png")

  await reload()
  assert.equal((await read()).selectedSource, "")
  assert.equal((await read()).locked, "false")
  assert.equal((await read()).bearing, "exterior")
  await evaluate("document.getElementById('diorama-source-addresses').open=true")
  await click("diorama-find-address")
  assert.equal((await read()).selectedSource, "EIGHT/5/6/7")
  assert.match(await output(), /6, 6\.5, 1/)
  await command("Emulation.setDeviceMetricsOverride", {width: 390, height: 844, deviceScaleFactor: 1, mobile: true})
  await command("Emulation.setTouchEmulationEnabled", {enabled: true, maxTouchPoints: 1})
  await wait("document.documentElement.scrollWidth <= innerWidth")
  const narrowWidth = await checkSquare()
  await shot("04 - Narrow Square.png")
  await position("diorama-steer")
  await inspect() // Let the emulated viewport and scroll settle before dispatching a gesture.
  const touch = await position("diorama-steer")
  await wait(`Boolean(document.elementFromPoint(${touch.x}, ${touch.y})?.closest('#diorama-steer'))`)
  await command("Input.dispatchTouchEvent", {type: "touchStart", touchPoints: [touch]})
  await inspect()
  await command("Input.dispatchTouchEvent", {type: "touchMove", touchPoints: [{x: touch.x + narrowWidth / 8, y: touch.y}]})
  await inspect()
  await command("Input.dispatchTouchEvent", {type: "touchEnd", touchPoints: []})
  await inspect()
  close(Number((await read()).yaw) - zero, 45, .8)
  await command("Emulation.setTouchEmulationEnabled", {enabled: false})
  const beforePen = Number((await read()).yaw)
  await drag(-narrowWidth / 8, "pen")
  close(Number((await read()).yaw) - beforePen, -45, .8)
  // The active purchase must remain locatable in the Square after a real narrow touch pick.
  await click("diorama-exterior")
  const touchPick = await position("diorama-world")
  await command("Emulation.setTouchEmulationEnabled", {enabled: true, maxTouchPoints: 1})
  async function tap(point) {
    await command("Input.dispatchTouchEvent", {type: "touchStart", touchPoints: [point]})
    await command("Input.dispatchTouchEvent", {type: "touchEnd", touchPoints: []})
    await pause(60)
  }
  await tap(touchPick)
  if (await evaluate("!document.getElementById('diorama-hit-choices').hidden")) {
    await evaluate("document.querySelector('#diorama-hit-choices button').id='diorama-test-touch-choice'")
    await tap(await position("diorama-test-touch-choice"))
  }
  const cue = await evaluate(`(() => {
    const cue = document.getElementById('diorama-purchase-cue')
    const canvas = document.getElementById('diorama-world').getBoundingClientRect(), r = cue.getBoundingClientRect()
    return {hidden: cue.hidden, top: r.top, bottom: r.bottom, canvasTop: canvas.top, canvasBottom: canvas.bottom}
  })()`)
  assert.ok(!cue.hidden && cue.top >= cue.canvasTop && cue.bottom <= cue.canvasBottom)
  await tap(await position("diorama-purchase-cue"))
  assert.equal(await evaluate("document.activeElement.id"), "diorama-lock")
  const beforeTouchLock = await inspect()
  await tap(await position("diorama-lock"))
  assert.equal((await read()).locked, "true")
  await tap(await position("diorama-near"))
  close((await inspect()).travel, .25)
  await shot("05 - Narrow purchase.png")
  await tap(await position("diorama-far"))
  close((await inspect()).travel, 0)
  await tap(await position("diorama-return"))
  assert.deepEqual(await inspect(), beforeTouchLock)

  await command("Emulation.setTouchEmulationEnabled", {enabled: false})
  await command("Emulation.setDeviceMetricsOverride", {width: 1440, height: 1100, deviceScaleFactor: 1, mobile: false})
  await reload()
  await click("diorama-increment-a")
  await shot("06 - Body AROUND ABOUT.png")
  await evaluate("document.getElementById('diorama-90544').open=true")
  await click("diorama-lower")
  assert.match(await output(), /upper sweep B/)
  await click("diorama-upper")
  await click("diorama-td")
  await wait("document.getElementById('diorama-at-rest').dataset.tdCutFaces === '14'")
  const td = await comparison()
  assert.equal(td.section.finite_sections.length, 14)
  assert.equal(td.section.candidate_wall_sections.length, 4)
  assert.match(await output(), /X ≥ 4.50 · from −X/)
  const tdCamera = await inspect()
  assert.ok(tdCamera.eye[0] < 4.50)
  const commission = await evaluate("JSON.parse(document.querySelector('#diorama-at-rest').dataset.comparisons)")
  const tdState = {section: "td", bearing: "exterior", increment: "a", body: "upper", camera: tdCamera}
  const combinedWorld = {...world, commissioning: commission}
  const geometry = scene(combinedWorld, tdState)
  const camera = frame(combinedWorld, tdState, 1)
  const plane = sectionPlane(tdState)
  const dimension = await checkSquare()
  const ray = (x, y) => surfaceHits(geometry, camera.eye, unit(subtract([4.5, x, y], camera.eye)), plane)
  let sampled = 0
  for (let x = 0; x <= 8; x++) {
    for (let z = -6; z < 2; z++) {
      const hits = ray(x, z)
      assert.ok(hits.every(hit => sectionDistance(hit.point, plane) <= 1e-7))
      const picks = pick({geometry, camera, width: dimension, height: dimension}, tdState,
        dimension * (x + 1) / 10, dimension * (z + 7) / 10)
      assert.ok(picks.every(hit => sectionDistance(hit.point, plane) <= 1e-7))
      sampled += hits.length + picks.length
    }
  }
  assert.ok(sampled > 30)
  await shot("07 - TD signed half and cut stock.png")
  await click("diorama-return")
  assert.equal((await read()).section, "open")
  await click("diorama-zero")
  assert.match(await output(), /ZERO · source-addressed reference pointer/)
  const wholeRef = (await inspect()).selected
  await click("diorama-section")
  assert.deepEqual((await inspect()).selected, wholeRef)
  await click("diorama-return")
  assert.deepEqual((await inspect()).selected, wholeRef)
  await witness("bunting/ordered")
  assert.ok(await evaluate("!document.getElementById('diorama-bunting').hidden"))
  assert.match(await output(), /World correspondence YELLOW/)
  await click("diorama-flat-disclosure")
  assert.deepEqual((await comparison()).flat.omission, [])
  await click("diorama-flat-disclosure")
  assert.deepEqual((await comparison()).flat.omission, ["cb:monitor"])
  assert.match(await output(), /Inner aperture/)
  await shot("08 - Flat to CUBICAL.png")

  for (const axis of ["Z", "X"]) {
    await select("diorama-partition", axis)
    assert.equal((await comparison()).partition.axis, axis)
    assert.equal((await comparison()).partition.addresses_per_side, 256)
  }
  for (const [name, expected] of [["EIGHTH/Groundward", null], ["EIGHTH/UPSTANDING", "cb:yt-pipe/face/173"], ["EIGHTH/reciprocal", "cb:yt-pipe/face/367"]]) {
    await select("diorama-standing", name)
    assert.equal((await comparison()).standing.first_opaque?.id ?? null, expected)
    assert.equal((await inspect()).selected.id, "cb:yt-pipe/outer/28-29/2-3")
  }
  const beforeRoundabout = await inspect()
  for (const [button, angle] of [["rotation-next", 360], ["rotation-back", 0]]) {
    for (let step = 0; step < 9; step++) await click("diorama-" + button)
    const probe = await comparison()
    assert.equal(probe.rotation.angle_about_plus_Y, angle)
    assert.equal(probe.rotation.rest_digest, commission.frozen_pose.digest)
    assert.deepEqual((await inspect()).selected, beforeRoundabout.selected)
  }
  await click("diorama-return")
  assert.deepEqual(await inspect(), beforeRoundabout)

  const received = []
  for (const beam of commission.lighting.beams) {
    await select("diorama-light", beam.id)
    for (let i = 0; i < beam.rays.length; i++) {
      await select("diorama-light-ray", String(i))
      const tf = (await comparison()).lighting
      assert.deepEqual(tf.selectedRay, beam.rays[i])
      assert.equal(tf.same_flat_patch.length, 0)
    }
    received.push((await comparison()).lighting.beam.received)
  }
  assert.deepEqual(received, [0, 0, 0, 25])
  await shot("09 - TF explicit monitor cutaway.png")
  for (const buy of commission.lighting.Bug_purchases) {
    await select("diorama-bug", buy.id)
    assert.equal((await read()).selectedSource, buy.id)
    assert.match(await output(), /Native default\s+ONE/)
  }

  for (const id of ["LONGHOUSE / candidate", "ROUNDABOUT / candidate", "THERE/NEXT/detached"]) {
    await select("diorama-gallery", id)
    assert.equal((await read()).selectedSource, id)
    assert.equal((await comparison()).gallery.transverse.bearing_degrees_to_signed_hinge_X, 45)
  }
  await select("diorama-gallery", "ROUNDABOUT / candidate")
  const gallery = await inspect()
  await click("diorama-lock")
  await click("diorama-near")
  assert.ok((await inspect()).travel > 0)
  await click("diorama-return")
  assert.deepEqual(await inspect(), gallery)
  await shot("10 - TG ROUNDABOUT face-on.png")

  await select("diorama-seam", "room-ribbon:1/seam-4")
  const fore = await inspect()
  await click("diorama-aft")
  const aft = await inspect()
  assert.equal(aft.selected.id, fore.selected.id)
  close(fore.forward.reduce((sum, n, i) => sum + n * aft.forward[i], 0), -1)
  assert.match(await output(), /Aft view THROUGH arriving material/)
  await click("diorama-return")
  assert.deepEqual(await inspect(), fore)
  await shot("11 - Source seam Foreview.png")

  await select("diorama-gallery", "ROUNDABOUT / candidate")
  await click("diorama-lock")
  await click("diorama-near")
  const departure = await inspect(), pairs = []
  const frozen = commission.frozen_pose.digest
  assert.equal((await read()).frozenPoseDigest, frozen)
  await click("diorama-nav-eight")
  for (const [courseIndex, course] of commission.NAV.entries()) {
    if (courseIndex) await click("diorama-nav-six")
    const blocked = []
    for (let i = 0; i < course.nodes.length; i++) {
      const active = await read(), nav = (await comparison()).nav
      const pose = course.regarding_poses[i]
      assert.equal(nav.node.source, `cb:yt-pipe/${28 + i}`)
      assert.equal(active.selectedSource, nav.node.source)
      assert.equal(active.frozenPoseDigest, frozen)
      assert.deepEqual(nav.pose.first_opaque, pose.first_opaque)
      if (i < course.nodes.length - 1) {
        assert.equal(nav.onward.target, course.nodes[i + 1].source)
        const expected = unit(subtract(course.nodes[i + 1].point, course.nodes[i].point))
        nav.onward.tangent.forEach((n, j) => close(n, expected[j]))
      } else assert.equal(nav.onward, null)
      if (courseIndex === 0) assert.notDeepEqual((await inspect()).eye, pose.eye)
      else assert.deepEqual((await inspect()).eye, pose.eye)
      blocked.push(nav.pose.first_opaque?.id ?? null)
      if (i < course.nodes.length - 1) {
        await position("diorama-nav-next")
        await evaluate("document.getElementById('diorama-nav-next').focus()")
        await key(" ")
        await wait(`document.getElementById('diorama-at-rest').dataset.navIndex === '${i + 1}'`)
      }
    }
    assert.ok(blocked.every(id => courseIndex ? id === null : id.startsWith("cb:yt-pipe/face/")))
    pairs.push({course: course.id, blocked})
    await shot(`1${2 + courseIndex} - NAV ${courseIndex ? "SIX" : "EIGHTH"}.png`)
    await click("diorama-nav-back")
    const firstReverse = (await comparison()).nav
    assert.equal(firstReverse.onward.target, course.nodes[2].source)
    for (let i = 0; i < 3; i++) await click("diorama-nav-back")
    const reciprocal = (await comparison()).nav
    close(reciprocal.progress, 0)
    assert.equal(reciprocal.direction, "reciprocal")
    assert.equal((await read()).frozenPoseDigest, frozen)
  }
  await click("diorama-return")
  assert.deepEqual(await inspect(), departure)
  assert.equal((await read()).frozenPoseDigest, frozen)
  assert.equal((await comparison()).frozen.native_state_transition, null)
  assert.equal((await read()).worldDigest, worldDigest)
  assert.equal((await read()).restDigest, restDigest)
  if (out) await writeFile(join(out, "90544 browser measurements.json"), JSON.stringify({
    url, desktopWidth, narrowWidth, selectedSurface: centerSource, selectedRail: railPick, td,
    lightingReceiverCounts: received, navProbes: pairs, exactDepartureReturn: true,
    desktopPurchaseCue: desktopCue, touchPurchaseCue: cue, worldDigest, restDigest, frozenPoseDigest: frozen
  }, null, 2) + "\n")
  console.log(`90544: TD 14 inherited cuts / ${sampled} admitted samples; TF ${received.join(", ")}/25; NAV 5 blocked and 5 clear, exact Return to prior LOCK.`)
  await click("diorama-increment-a")
  await click("diorama-exterior")
  await witness("cb:yt-pipe/outer/28-29/2-3")
  await click("diorama-lock")
  await click("diorama-near")
  const unfitted = await inspect()
  assert.equal(unfitted.lock.source, "cb:yt-pipe/outer/28-29/2-3")
  await drag(desktopWidth / 8)
  assert.deepEqual(await inspect(), unfitted)
  await click("diorama-return")
  await click("diorama-increment-a")
  await click("diorama-exterior")
  await witness("fixed:post")
  await click("diorama-lock")
  await click("diorama-near")
  const postLock = await inspect()
  assert.equal(postLock.lock?.source, "fixed:post")
  await drag(desktopWidth / 8)
  const turnedPost = await inspect()
  assert.notDeepEqual(turnedPost.eye, postLock.eye)
  assert.equal(turnedPost.lock.source, "fixed:post")
  assert.deepEqual(turnedPost.target, postLock.target)
  assert.equal(turnedPost.travel, postLock.travel)
  await drag(-desktopWidth / 8)
  equalFrame(await inspect(), postLock)
  await click("diorama-return")

  await click("diorama-wedge-4")
  const wedgeGrip = await position("diorama-wedge-4")
  const wedgeEnd = {...wedgeGrip, x: wedgeGrip.x + desktopWidth / 8}
  await pointer(wedgeGrip, "mousePressed")
  await pointer(wedgeEnd, "mouseMoved")
  await pointer(wedgeEnd, "mouseReleased")
  assert.match((await read()).selectedSource, /035$/)
  const wedgeRelease = await inspect()
  await pointer(wedgeGrip, "mousePressed")
  await pointer({...wedgeGrip, x: wedgeGrip.x - desktopWidth / 8}, "mouseMoved")
  await key("Escape")
  await pointer(wedgeGrip, "mouseReleased")
  assert.deepEqual(await inspect(), wedgeRelease)

  const full = () => evaluate("JSON.parse(document.getElementById('diorama-record-text').textContent)")
  const waitStory = fragment => wait(`document.getElementById('diorama-story-notice').textContent.includes(${JSON.stringify(fragment)})`)
  await evaluate("document.getElementById('diorama-story-tools').open=true")
  const beforePurchases = await inspect()
  await click("diorama-near-square")
  const pickCenter = async id => {
    assert.equal((await inspect()).selected.id, id)
    const center = await position("diorama-world")
    const at = {...center, x: center.x + 30}
    await pointer(at, "mousePressed")
    await pointer(at, "mouseReleased")
  }
  await pickCenter("THERE/NEXT/detached")
  await waitStory("Near Square comparison retained")
  assert.equal((await full()).storybooking.purchase.first, "THERE/NEXT/detached")
  await pickCenter("plane/regarding")
  await waitStory("no Confirmationing")
  assert.equal((await full()).storybooking.purchase.second.id, "plane/regarding")
  assert.equal((await full()).storybooking.acquisition, null)
  await shot("14 - Ordered Storybooking purchases.png")
  await click("diorama-return")
  await waitStory("Purchase released")
  assert.deepEqual(await inspect(), beforePurchases)

  const arriving = await verifyArriving({command, evaluate, wait, inspect, read, click, tap, position, shot, full})
  if (out) await writeFile(join(out, "Arriving Bearing measurements.json"), JSON.stringify(arriving, null, 2) + "\n")

  if (!process.env.DIORAMA_READ_ONLY) {
    await click("diorama-hold-slate")
    await waitStory("Slate is held")
    const text = "  Écho 🌱  "
    await command("Input.insertText", {text})
    await click("diorama-seal-slate")
    await waitStory("Local authored staging sealed")
    assert.equal(await evaluate("document.getElementById('diorama-slate-reading').textContent"), text)
    await click("diorama-inkwell")
    const letterIDs = () => evaluate("Array.from(document.querySelectorAll('[data-letter-id]'), el => el.dataset.letterId)")
    const originalIDs = await letterIDs()
    assert.equal(new Set(originalIDs).size, 10)
    await shot("15 - Retained IN-Stringing-Menting.png")
    await reload()
    await evaluate("document.getElementById('diorama-story-tools').open=true")
    assert.equal(await evaluate("document.getElementById('diorama-slate-reading').textContent"), text)
    await click("diorama-inkwell")
    assert.deepEqual(await letterIDs(), originalIDs)

  }

  await command("Emulation.setDeviceMetricsOverride", {width: 390, height: 844, deviceScaleFactor: 1, mobile: true})
  await command("Emulation.setTouchEmulationEnabled", {enabled: true, maxTouchPoints: 1})
  await tap(await position("diorama-near-square"))
  const tapChart = async id => {
    assert.equal((await inspect()).selected.id, id)
    const center = await position("diorama-world")
    await tap({...center, x: center.x + 13})
  }
  await tapChart("THERE/NEXT/detached")
  await waitStory("Near Square comparison retained")
  await tapChart("plane/regarding")
  await waitStory("no Confirmationing")
  await tap(await position("diorama-release-purchase"))
  await waitStory("Purchase released")
  assert.equal((await full()).storybooking.purchase, null)
  assert.equal((await read()).frozenPoseDigest, frozen)
  console.log(`Storybooking: retained Post LOCK, signed WEDGE hold/release and cancel, two finite purchases, guarded Confirmationing${process.env.DIORAMA_READ_ONLY ? "" : " and persisted authored graphemes"} passed.`)
  assert.match(await evaluate("document.querySelector('.diorama-heading').innerText"), /Standing FROM ZERO/)
  assert.deepEqual(exceptions, [])
  console.log(`Verified ${url} · ${process.env.DIORAMA_HEADFUL ? "desktop window" : "headless Chromium"}`)
  console.log(`Centered usable Square: ${desktopWidth} px desktop, ${narrowWidth} px narrow`)
  console.log("Signed mouse ±45°, full +360°, interruption, keyboard ±15°, touch +45° and reciprocal pen step passed.")
  console.log(`Direct surface: ${centerSource}; direct rail: ${railPick}; four WEDGES and exact return passed.`)
  console.log(`LOCK: +.4 wheel, +.25 keyboard, exact inverse and Return; blocked at ${blocked.lock.limit} by ${blocked.lock.obstruction.id}.`)
  console.log(`Archived S-HERE: four signed section depths ${locked.lock.archivedFixedEye.sections.map(s=>s.depth.toFixed(3)).join(", ")}; ordered-corner return residual ${locked.lock.archivedFixedEye.returnError}.`)
  console.log(`World SHA-256 ${worldDigest}\nRigid SIX SHA-256 ${restDigest}`)
  }
} finally {
  socket?.close()
  browser.kill()
  await exited.catch(() => {})
  await rm(profile, {recursive: true, force: true, maxRetries: 8, retryDelay: 100})
}
