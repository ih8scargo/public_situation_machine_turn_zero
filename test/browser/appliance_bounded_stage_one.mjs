import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {mkdir, writeFile} from "node:fs/promises"
import {join} from "node:path"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entry = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4399/machine/at-rest"
const build = process.env.THIRTIETH_EXPECT_BUILD
const folder = process.env.WITNESS_SCREENSHOTS
assert.match(build, /^[a-f0-9]{40}$/)
if (folder) await mkdir(folder, {recursive: true})
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const evidence = []

try {
  for (const [width, height, touch] of [[1280, 900, false], [390, 844, true], [844, 390, true]]) {
    const page = await browser.newPage({viewport: {width, height}, hasTouch: touch, reducedMotion: "reduce"})
    page.setDefaultTimeout(12000)
    const cdp = touch ? await page.context().newCDPSession(page) : null
    const effects = [], errors = [], writes = []
    page.on("pageerror", error => errors.push(error.message))
    page.on("request", request => {
      if (!["GET", "HEAD", "OPTIONS"].includes(request.method())) writes.push(request.method())
    })
    page.on("websocket", socket => socket.on("framesent", ({payload}) => {
      const message = JSON.parse(payload.toString())
      if (message[3] === "event") effects.push(message[4]?.event)
    }))
    const id = name => page.locator(`#shell-${name}`)
    const b = name => id(`stage-${name}`)
    const aperture = id("aperture"), canvas = id("theatre"), main = page.locator("#appliance-shell")
    const activate = locator => touch ? locator.tap() : locator.click()
    const action = name => activate(b(name))
    const witness = () => aperture.getAttribute("data-witness").then(JSON.parse)
    const shot = name => folder && page.screenshot({path: join(folder, `${name}-${width}.png`)})
    const pixels = async () => createHash("sha256").update(await canvas.evaluate(el => el.toDataURL())).digest("hex")
    const locked = () => main.getAttribute("data-standing")
    const custody = () => main.getAttribute("data-stage-context")
    const waitPhase = phase => page.waitForFunction(phase => {
      const w = JSON.parse(document.querySelector("#shell-aperture").dataset.witness)
      return w.enrichedStageOne?.phase?.phase === phase
    }, phase)
    const query = fields => aperture.evaluate((el, fields) =>
      new Promise(resolve => window.liveSocket.owner(el).getHook(el).pushEvent("at-rest-stage-one-read", fields, resolve)), fields)

    await page.goto(entry)
    await page.locator("#shell-aperture[data-witness]").waitFor()
    assert.equal(await main.getAttribute("data-build"), build)
    assert.equal(await aperture.locator("canvas").count(), 1)
    const contract = await aperture.getAttribute("data-stage-registration").then(JSON.parse)
    const packet = await aperture.getAttribute("data-source")
    const standing = await locked(), draft = await custody()
    assert.equal(contract.revision, build)
    const zero = await witness()
    const originPixels = await pixels()
    await b("begin").hover()
    assert.deepEqual(await witness(), zero)
    await action("begin")
    assert.equal((await witness()).enrichedStageOne.card, "ground")
    assert.match(await b("title").textContent(), /ZERO/)
    await action("seat")
    assert.match(await b("geometry").textContent(), /Seat ONE \[3, 1, -3\].*Eye TWO \[3, 1.63, -3\]/)
    await action("noticing")
    assert.ok(await b("detail").isVisible())
    await action("out")
    assert.match(await b("detail").textContent(), /Exterior NINTH/)
    await action("toy")
    assert.match(await b("detail").textContent(), /room:zero-one/)
    await action("wedge")
    assert.match(await b("geometry").textContent(), /180°.*135°.*45°/)
    const wedge = await witness()
    await action("around")
    const wheel = await witness()
    assert.equal(wheel.enrichedStageOne.index.office, "AROUND ABOUT Wheel")
    assert.equal(wheel.enrichedStageOne.index.degrees, 24)
    assert.notDeepEqual(wheel.view, wedge.view)
    await canvas.press("ArrowLeft")
    assert.deepEqual((await witness()).view, wedge.view)
    await action("needle")
    assert.equal((await witness()).sourceReview.office, "needle")
    await action("for")
    assert.match(await b("geometry").textContent(), /Inscriptioning FOR Needle/)
    await action("upon")
    assert.match(await b("geometry").textContent(), /signed support and contact/)
    await action("release-needle")
    assert.equal((await witness()).sourceReview, null)

    await b("buttoning").locator("summary").click()
    await action("pending")
    await waitPhase("pending")
    await action("opening")
    await waitPhase("opening-refused")
    const phase = await b("phase").textContent()
    assert.match(phase, /Station 24 -0.15.*Fixed Light outside/)
    assert.match(phase, /post-opening Seat Pan polygon.*assenting Tuple Ship/)
    await action("horn")
    await waitPhase("horn-refused")
    for (const [office, reason] of [
      ["observation", /scoped receiver/], ["bell", /consent/], ["foot", /Loaded contact/],
      ["step", /same Door/], ["airplane", /YT TOWARD XT.*UN-CLASPING.*steering-column/], ["reseat", /same-Holding/]
    ]) {
      await action(office)
      assert.match(await b("phase").textContent(), reason)
    }
    const beforeRefusal = await witness()
    const fields = {...JSON.parse(draft), chart: "A", source: contract.phase.source, receiver: contract.phase.receiver,
      action: "opening", elected: true, pending: true}
    const refusals = []
    for (const [patch, expected] of [
      [{revision: "old"}, "stale_revision"], [{geometry_revision: "old"}, "stale_geometry_revision"],
      [{owner_scope: "foreign"}, "foreign_owner"], [{turn: -1}, "stale_turn"],
      [{draft_digest: "old"}, "stale_draft"], [{chart: "W"}, "unregistered_chart"],
      [{receiver: "Other Tuple Ship"}, "wrong_receiver"], [{source: "drawn pane"}, "wrong_source"],
      [{elected: false}, "missing_election_or_assent"], [{action: "horn", already_rolled: true}, "duplicate_roll"]
    ]) {
      assert.deepEqual(await query({...fields, ...patch}), {refusal: expected})
      refusals.push(expected)
      assert.deepEqual(await witness(), beforeRefusal)
    }

    await action("table")
    assert.match(await b("geometry").textContent(), /Structural Table.*finished surface/)
    await action("ceiling")
    assert.match(await b("geometry").textContent(), /Ceiling.*Flooring/)
    await b("traction").locator("summary").click()
    await action("shoe")
    assert.equal(await b("shoe").getAttribute("aria-pressed"), "true")
    await action("alongside")
    const stations = [(await witness()).enrichedStageOne.travel]
    await action("along-next")
    stations.push((await witness()).enrichedStageOne.travel)
    await action("along-next")
    stations.push((await witness()).enrichedStageOne.travel)
    await action("along-next")
    assert.equal((await witness()).enrichedStageOne.travel, 2)
    await action("along-back")
    assert.equal((await witness()).enrichedStageOne.travel, 1)
    assert.match(await b("course").textContent(), /N18.*M19.*Camera transform/)
    if (!touch) {
      await aperture.evaluate(el => {
        const hook = window.liveSocket.owner(el).getHook(el)
        const pushEvent = hook.pushEvent.bind(hook)
        hook.pushEvent = (event, fields, callback) => pushEvent(event, fields,
          event === "at-rest-stage-one-read" ? reply => {
            window.releaseBoundedReply = () => callback(reply)
            hook.pushEvent = pushEvent
          } : callback)
      })
      await action("pending")
      await page.waitForFunction(() => typeof window.releaseBoundedReply === "function")
    }
    await action("return")
    if (!touch) await page.evaluate(() => window.releaseBoundedReply())
    assert.deepEqual(await witness(), zero)
    assert.equal(await pixels(), originPixels)
    assert.equal(await locked(), standing)

    await activate(id("reciprocal"))
    const grip = id("presentation-grip")
    await grip.press("ArrowRight")
    await grip.press("ArrowDown")
    await page.waitForFunction(() => JSON.parse(document.querySelector("#shell-aperture")
      .dataset.witness).presentation.offset.every(v => v === 24))
    const bEntry = await witness()
    assert.equal(bEntry.side, "B")
    const bPixels = await pixels()
    await b("begin").press("Enter")
    await action("seat")
    await page.evaluate(() => { document.documentElement.style.fontSize = "150%" })
    const stage = await canvas.boundingBox(), sign = await b("sign").boundingBox()
    assert.ok(sign.x >= stage.x + stage.width || sign.y >= stage.y + stage.height)
    const target = await id("wedge-down").evaluate(el => {
      const r = el.getBoundingClientRect()
      return document.elementFromPoint(r.x + r.width / 2, r.y + r.height / 2)?.closest("button")?.id
    })
    assert.equal(target, "shell-wedge-down")
    await activate(id("wedge-down"))
    const rail = await witness()
    assert.equal(rail.enrichedStageOne.index.office, "Signed UP/DOWN Rail")
    assert.equal(rail.enrichedStageOne.index.toward, "cob")
    await canvas.press("ArrowDown")
    assert.equal((await witness()).enrichedStageOne.index.toward, "vertical-rail-9")
    await canvas.press("ArrowUp")
    assert.equal((await witness()).enrichedStageOne.index.toward, "cob")
    await action("wedge")
    let cutFace = null
    if (!touch) {
      const location = await canvas.evaluate(el => {
        const r = el.getBoundingClientRect(), root = el.closest("#shell-aperture")
        const theatre = window.liveSocket.owner(root).getHook(root).theatre
        for (let y = .22; y < .76; y += .035) {
          for (let x = .25; x < .78; x += .035) {
            const event = {clientX: r.x + r.width * x, clientY: r.y + r.height * y, pointerType: "mouse"}
            if (document.elementFromPoint(event.clientX, event.clientY) === el &&
                theatre.pick(event)?.finiteFace && !theatre.purchaseAt(event)) return [event.clientX, event.clientY]
          }
        }
        return null
      })
      assert.ok(location)
      await page.mouse.click(...location)
      cutFace = (await witness()).enrichedStageOne.face
      assert.match(cutFace.id, /^EIGHT\/[0-7]\/[0-7]\/[0-7]\/face/)
      assert.ok(cutFace.extent > 0 && cutFace.uv.every(v => v >= 0 && v <= 1))
      assert.match(await b("geometry").textContent(), /right-of-Seat crossing remains open/)
    }
    if (!touch) {
      const beforeReconnect = await witness()
      await page.evaluate(() => window.liveSocket.disconnect())
      await page.waitForFunction(() => !window.liveSocket.isConnected())
      await page.evaluate(() => window.liveSocket.connect())
      await page.waitForFunction(() => {
        const root = document.querySelector("#shell-aperture")
        const owner = root && window.liveSocket.owner(root)
        return owner?.isConnected() && !owner.isJoinPending() && root.dataset.witness
      })
      assert.deepEqual(await witness(), beforeReconnect)
      assert.equal(await custody(), draft)
      await b("begin").focus()
    }
    await b("title").evaluate(el => el.scrollIntoView({block: "center"}))
    await shot("seated-ninth")
    await page.evaluate(() => { document.documentElement.style.fontSize = "" })
    await action("return")
    assert.deepEqual(await witness(), bEntry)
    assert.equal(await pixels(), bPixels)
    assert.equal(await page.evaluate(() => document.activeElement.id), "shell-stage-begin")
    assert.equal(await locked(), standing)
    assert.equal(await custody(), draft)
    assert.equal(await aperture.getAttribute("data-source"), packet)
    assert.deepEqual(errors, [])
    assert.deepEqual(writes, [])
    assert.ok(effects.length && effects.every(event => event === "at-rest-stage-one-read"))

    const flatURL = new URL(entry)
    flatURL.searchParams.set("regard", "flat")
    await page.goto(flatURL.href)
    const flat = page.locator("#at-rest-ninth-draft")
    const input = page.locator("#at-rest-native-string")
    const regard = page.locator("#at-rest-draft-regard")
    const preview = page.locator("#at-rest-draft-regarding")
    await flat.waitFor()
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    assert.equal(await page.locator("#at-rest-canvas").count(), 1)
    await page.locator('#at-rest-aperture[data-renderer="three"]').waitFor()
    await input.fill("ALONG THROUGH · NINTH fixture draft")
    await input.evaluate(el => el.setSelectionRange(2, 9, "backward"))
    await input.focus()
    if (touch) {
      await regard.scrollIntoViewIfNeeded()
      const box = await regard.boundingBox()
      const x = Math.round(box.x + box.width / 2), y = Math.round(box.y + box.height / 2)
      await cdp.send("Input.dispatchTouchEvent", {type: "touchStart", touchPoints: [{x, y}]})
      await cdp.send("Input.dispatchTouchEvent", {type: "touchCancel", touchPoints: []})
      assert.equal(await preview.isVisible(), false)
    }
    const scoping = await page.locator("#at-rest").getAttribute("data-standing")
    await activate(regard)
    await preview.waitFor()
    assert.equal(await preview.textContent(), "ALONG THROUGH · NINTH fixture draft")
    assert.ok(await flat.getAttribute("data-source"))
    await activate(page.locator("#at-rest-draft-return"))
    assert.equal(await preview.isVisible(), false)
    assert.deepEqual(await input.evaluate(el => [el.value, el.selectionStart, el.selectionEnd, el.selectionDirection]),
      ["ALONG THROUGH · NINTH fixture draft", 2, 9, "backward"])
    assert.equal(await page.locator("#at-rest").getAttribute("data-standing"), scoping)
    assert.deepEqual(writes, [])
    assert.deepEqual(errors, [])
    evidence.push({viewport: [width, height], touch, matchedSource: true,
      enteringSides: ["A", "B"], exactReturn: true, cancelledDraft: touch, draftReturn: true,
      protectedWrites: writes, exposedRefusals: refusals, stations, phase, cutFace,
      lateReplyDiscarded: !touch, heldReconnectExact: !touch})
    await page.close()
  }
} finally {
  await browser.close()
}
const report = JSON.stringify({build, entry, viewports: evidence}, null, 2) + "\n"
if (folder) await writeFile(join(folder, "bounded-browser.json"), report)
process.stdout.write(report)
