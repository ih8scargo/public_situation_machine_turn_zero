import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4400/machine/at-rest"
const build = process.env.THIRTIETH_EXPECT_BUILD
assert.match(build, /^[a-f0-9]{40}$/)
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const result = {}
const economy = process.env.PSM_CR026 === "1"
const datumWitness = process.env.PSM_CR034 === "1"
const measuring = process.env.PSM_CR022 === "1"

try {
  const profiles = measuring ? [
    ["flat", 1280, 900, false], ["portrait", 390, 844, true], ["landscape", 844, 390, true]
  ] : [
    ["flat", 1280, 900, false], ["diorama", 1280, 900, false],
    ["portrait", 390, 844, true], ["landscape", 844, 390, true], ["large-text", 1280, 900, false]
  ]
  for (const [name, width, height, touch] of profiles) {
    const shell = !measuring && ["diorama", "landscape"].includes(name)
    const page = await browser.newPage({viewport: {width, height}, hasTouch: touch})
    const errors = [], sent = []
    page.on("pageerror", error => errors.push(error.message))
    let accounting
    page.on("websocket", socket => {
      const pending = new Map()
      socket.on("framesent", ({payload}) => {
        const frame = JSON.parse(payload.toString())
        if (frame[3] === "event") sent.push(frame[4].event)
        if (accounting && frame[3] === "event" && frame[4].event === "at-rest-encompassing-read") {
          accounting.sent += Buffer.byteLength(payload)
          pending.set(frame[1], accounting)
        }
      })
      socket.on("framereceived", ({payload}) => {
        const frame = JSON.parse(payload.toString())
        const account = pending.get(frame[1])
        if (!account || frame[3] !== "phx_reply") return
        pending.delete(frame[1])
        account.received += Buffer.byteLength(payload)
        account.replies++
      })
    })
    const q = id => page.locator(`#ninth-course-${id}`)
    const act = id => touch ? q(id).tap() : q(id).click()
    const course = page.locator("[data-ninth-course]")
    const view = page.locator(shell ? "#shell-aperture" : "#at-rest-aperture")
    const hook = page.locator(shell ? "#shell-aperture" : "#at-rest-hook")
    const mark = shell ? "data-witness" : "data-view"
    const main = page.locator(shell ? "#appliance-shell" : "#at-rest")
    const reading = () => course.getAttribute("data-reading").then(JSON.parse)
    const at = (ordinal, chart) => page.waitForFunction(([ordinal, chart]) => {
      const data = JSON.parse(document.querySelector("[data-ninth-course]").dataset.reading || "null")
      return data?.ordinal === ordinal && data?.chart === chart
    }, [ordinal, chart])

    const url = new URL(entrance)
    if (shell) url.searchParams.set("regard", "diorama")
    assert.equal((await page.goto(url.href)).status(), 200)
    await page.locator(shell ? "#shell-aperture[data-witness]" : "#at-rest-aperture[data-view]").waitFor()
    assert.equal(await main.getAttribute("data-build"), build)
    if (name === "large-text") await page.addStyleTag({content: "html { font-size: 150%; }"})

    const draft = page.locator("#at-rest-native-string")
    if (shell) await page.locator("#shell-reciprocal").click()
    else if (!measuring) {
      await draft.fill("Draft retained through the ten Things")
      await draft.evaluate(element => element.setSelectionRange(3, 12, "backward"))
    }
    const state = async () => ({
      standing: await main.getAttribute("data-standing"),
      view: await view.getAttribute(mark),
      custody: await main.getAttribute("data-encompassing-context"),
      draft: shell ? null : await draft.evaluate(el => [el.value, el.selectionStart, el.selectionEnd, el.selectionDirection])
    })
    const before = await state()
    await q("open").hover()
    assert.equal(await course.getAttribute("data-reading"), null)
    const beforeFocus = await page.evaluate(() => document.activeElement.id)
    if (name === "large-text") await q("open").press("Enter")
    else await act("open")
    const startChart = shell ? "B" : "A"
    const otherChart = shell ? "A" : "B"
    await at(0, startChart)
    let datum
    if (datumWitness) {
      const initialCount = sent.length
      const reference = JSON.parse(await course.getAttribute("data-card-reference"))
      assert.equal(await q("card").locator("option").count(), 10)
      const disclose = name => {
        const summary = q(name).locator(":scope > summary")
        return touch ? summary.tap() : summary.press("Enter")
      }
      await disclose("datum")
      await q("datum-reading").getByText(/World ZERO · \[3, 0, -2\]/).waitFor()
      await q("datum-reading").getByText(/Groundward \[3, 0, -3\].*Seat ONE/).waitFor()
      assert.equal(sent.length, initialCount)
      await disclose("datum")
      await q("card").selectOption("5")
      await at(5, startChart)
      const count = sent.length
      await disclose("fifth")
      await q("fifth-reading").getByText(/Prepared FOUR Wall center.*within face/).waitFor()
      await q("fifth-reading").getByText(/Off-face refusal.*outside finite face/).waitFor()
      await q("fifth-reading").getByText(/Direct FIVE toward NINTH · finite passage refused/).waitFor()
      assert.equal(sent.length, count)
      await act("reciprocal")
      await at(5, otherChart)
      await q("fifth-reading").getByText(/signed reciprocal reading/).waitFor()
      assert.equal(reference.charts.A.fifth.wall.contact.inside, true)
      assert.equal(reference.charts.B.fifth.wall.outside.inside, false)
      assert.ok(reference.wall_inverse_residual < 1e-10)
      if (process.env.PSM_CR038 === "1") {
        const {A,B} = reference.charts
        assert.ok(Math.abs(A.fifth.stringing_joint.centered_margin - .257631487) < 5e-10)
        assert.ok(Math.abs(B.fifth.stringing_joint.lower.occupation - .20) < 1e-12)
        assert.deepEqual(B.fifth.stringing_joint.upper.residual.map(v => Number(v.toFixed(9))), [1,0,-1.7])
        assert.equal(B.fifth.stringing_joint.installed_continuation,null)
      }
      assert.notDeepEqual(reference.charts.B.tenth.zero, reference.charts.B.tenth.human.groundward)
      await disclose("fifth")
      await act("reciprocal")
      await at(5, startChart)
      datum = {reference, localReadsSent:0, retainedTen:true, physicalPurchaseHeld:true}
    }
    if (measuring) {
      await q("card").selectOption("5")
      await at(5, startChart)
      const count = sent.length
      await act("projected")
      assert.match(await q("measurement").textContent(), /Plan projection · X\/Z.*source extents/)
      await act("spatial")
      assert.match(await q("measurement").textContent(), /Spatial chord.*source extents/)
      await act("developed")
      assert.match(await q("measurement").textContent(), /Sampled polyline.*ordered points/)
      assert.equal(sent.length, count)
      assert.equal(await hook.evaluate(el => Boolean(window.liveSocket.owner(el).getHook(el).appliance.cardMeasure?.parent)), true)
      await q("card").selectOption("0")
      await at(0, startChart)
    }
    const rows = []
    for (let ordinal = 0; ordinal < 10; ordinal++) {
      await at(ordinal, startChart)
      const initial = await reading()
      await act("mode")
      await at(ordinal, startChart)
      assert.deepEqual(await reading(), initial)
      await act("under")
      assert.ok(await q("story").isVisible())
      assert.equal(await page.evaluate(() => document.activeElement.id), "ninth-course-story")
      await act("reciprocal")
      await at(ordinal, otherChart)
      const across = await reading()
      assert.equal(initial.native_return_to, across.card)
      assert.equal(across.native_return_to, initial.card)
      assert.equal(initial.story_digest, across.story_digest)
      assert.equal(initial.thing, across.thing)
      assert.notDeepEqual(initial.direction, across.direction)
      if (measuring) {
        assert.equal(initial.measuring.native.perimeter.length, initial.face.length)
        assert.ok(Math.abs(initial.measuring.spatial - across.measuring.spatial) < 1e-9)
        assert.ok(Math.abs(initial.measuring.developed - across.measuring.developed) < 1e-9)
        assert.ok(initial.measuring.developed + 1e-9 >= initial.measuring.spatial)
        assert.ok(Math.abs(initial.measuring.comparison.plan.extent - 11.313708499) < 1e-9)
        assert.ok(Math.abs(initial.measuring.comparison.rail.developed - 11.809816602) < 1e-9)
        assert.ok(Math.abs(initial.measuring.comparison.relative_to_ten.rail -
          initial.measuring.comparison.relative_to_ten.plan - 0.496108103) < 1e-9)
      }
      await act("reciprocal")
      await at(ordinal, startChart)
      assert.deepEqual(await reading(), initial)
      rows.push({ordinal, thing: initial.thing, height: initial.height_station, digest: initial.story_digest,
        here: startChart === "A" ? initial.card : across.card,
        across: startChart === "A" ? across.card : initial.card,
        directionA: (startChart === "A" ? initial : across).direction,
        directionB: (startChart === "B" ? initial : across).direction,
        bow: ordinal === 8 ? {a: (startChart === "A" ? initial : across).bow,
          b: (startChart === "B" ? initial : across).bow} : undefined})
      if (ordinal < 9) await act("next")
    }
    assert.notEqual(rows[8].thing, rows[9].thing)
    assert.equal(rows[8].bow.a.points.length, 17)
    assert.ok(Math.abs(rows[8].bow.a.developed - 0.7969971277010065) < 1e-12)
    assert.ok(Math.abs(rows[8].bow.b.chord - 0.7496665925596523) < 1e-12)
    if (measuring) {
      await act("center")
      await page.waitForFunction(prior =>
        document.querySelector("#at-rest-aperture").dataset.view !== prior, before.view)
      if (name === "flat" && process.env.PSM_CR022_CAPTURE)
        await q("sign").screenshot({path: process.env.PSM_CR022_CAPTURE})
    }
    await act("return")
    if (measuring) await page.waitForFunction(prior =>
      document.querySelector("#at-rest-aperture").dataset.view === prior, before.view)
    if (measuring) assert.equal(await hook.evaluate(el =>
      window.liveSocket.owner(el).getHook(el).appliance.cardMeasure), null)
    assert.deepEqual(await state(), before)
    if (!touch && name !== "large-text") {
      assert.equal(await page.evaluate(() => document.activeElement.id), beforeFocus || "ninth-course-open")
    }
    assert.equal(await view.locator("canvas").count(), 1)
    assert.equal(await page.locator(shell ? "#shell-cob" : "#at-rest-cob").count(), 1)

    const query = fields => hook.evaluate((element, fields) => {
      const hook = window.liveSocket.owner(element).getHook(element)
      const main = element.closest("main")
      return new Promise(resolve => hook.pushEvent("at-rest-encompassing-read", {
        ...JSON.parse(main.dataset.encompassingContext), ordinal: 0, chart: "A", mode: "thing",
        source: "eighteenth:configuration/here/0", elected: true, ...fields
      }, resolve))
    }, fields)
    const guards = [
      [{revision: "stale"}, "stale_revision"], [{geometry_revision: "stale"}, "stale_geometry_revision"],
      [{scope: "elsewhere"}, "foreign_receiver"], [{owner_scope: "elsewhere"}, "foreign_owner"],
      [{turn: -1}, "stale_turn"], [{draft_digest: "elsewhere"}, "stale_draft"],
      [{source: "other"}, "wrong_source"], [{chart: "C"}, "unregistered_chart"],
      [{ordinal: 10}, "unregistered_ordinal"], [{mode: "invalid"}, "unregistered_mode"], [{elected: false}, "missing_election"]
    ]
    for (const [params, reason] of guards) assert.deepEqual(await query(params), {refusal: reason})

    if (name === "flat") {
      await act("open")
      await at(0, "A")
      const button = await q("thing").boundingBox()
      await page.mouse.move(button.x + 10, button.y + 10)
      await page.mouse.down()
      await q("story").waitFor({state: "visible"})
      await page.mouse.up()
      assert.equal(await q("under").getAttribute("aria-expanded"), "true")
      await act("under")
      await page.mouse.move(button.x + 10, button.y + 10)
      await page.mouse.down()
      await page.mouse.move(button.x + 28, button.y + 10)
      await page.mouse.up()
      assert.ok(await q("story").isHidden())
      await hook.evaluate(element => {
        const owner = window.liveSocket.owner(element).getHook(element)
        const send = owner.pushEvent.bind(owner)
        owner.pushEvent = (name, payload, callback) => send(name, payload, response => {
          window.releaseCourseReply = () => {
            owner.pushEvent = send
            callback(response)
          }
        })
      })
      await act("next")
      await page.waitForFunction(() => window.releaseCourseReply)
      await act("return")
      await page.evaluate(() => window.releaseCourseReply())
      assert.equal(await course.getAttribute("data-reading"), null)
      assert.deepEqual(await state(), before)
    }

    if (name === "portrait") {
      await act("open")
      await at(0, "A")
      const client = await page.context().newCDPSession(page)
      const button = await q("thing").boundingBox()
      await client.send("Input.dispatchTouchEvent", {type: "touchStart",
        touchPoints: [{x: button.x + 10, y: button.y + 10}]})
      await client.send("Input.dispatchTouchEvent", {type: "touchCancel", touchPoints: []})
      await page.waitForTimeout(625)
      assert.ok(await q("story").isHidden())
      await act("return")
      assert.deepEqual(await state(), before)
    }

    if (name === "flat") {
      await act("open")
      await at(0, "A")
      await page.evaluate(() => window.liveSocket.disconnect())
      await page.waitForFunction(() => !window.liveSocket.isConnected())
      await page.evaluate(() => window.liveSocket.connect())
      await page.locator("[data-phx-session].phx-connected").waitFor()
      await act("thing")
      await at(0, "A")
      await act("return")
      const recovered = await state()
      assert.deepEqual(recovered.draft, before.draft)
      assert.deepEqual(recovered.standing, before.standing)
      assert.deepEqual(recovered.view, before.view)
      const {scope: _beforeScope, ...original} = JSON.parse(before.custody)
      const {scope: _newScope, ...rejoined} = JSON.parse(recovered.custody)
      assert.deepEqual(rejoined, original)
    }

    let needle
    if (name === "diorama") {
      await page.locator("#shell-stage-begin").click()
      await page.locator("#shell-stage-needle").click()
      const b = await page.locator("#shell-stage-geometry").textContent()
      assert.match(b, /route \[6\.18, 2, -0\.52\] → \[6\.18, 2, -0\.64\]/)
      await page.locator("#shell-reciprocal").click()
      const a = await page.locator("#shell-stage-geometry").textContent()
      assert.match(a, /route \[3\.18, 0\.92, -3\.02\] → \[3\.18, 1\.04, -3\.02\]/)
      needle = {a, b}
    }
    assert.deepEqual(errors, [])
    assert.ok(sent.includes("at-rest-encompassing-read"))
    assert.ok(sent.every(event => ["at-rest-encompassing-read", "at-rest-context"].includes(event)), JSON.stringify(sent))
    let connected
    if (economy) {
      const batch = async referenced => {
        accounting = {sent:0, received:0, replies:0}
        const render = await view.getAttribute("data-draws")
        const readbacks = await hook.evaluate(async (el, referenced) => {
          const live = window.liveSocket.owner(el).getHook(el)
          const course = document.querySelector("[data-ninth-course]")
          const cards = JSON.parse(course.dataset.ninthCourse)
          const context = JSON.parse(course.closest("main").dataset.encompassingContext)
          const comparisons = {}
          const readings = []
          for (const card of cards) for (const chart of ["A", "B"]) {
            const value = {...context, ordinal:card.ordinal, chart, mode:"thing",
              source:card.charts[chart], elected:true}
            if (referenced && comparisons[chart]) value.comparison_chart = chart
            const reply = await new Promise(resolve => live.pushEvent("at-rest-encompassing-read", value, resolve))
            if (!reply.reading) throw new Error(reply.refusal)
            const measure = reply.reading.measuring
            if (measure.comparison) comparisons[chart] = measure.comparison
            else if (measure.comparison_ref === chart && comparisons[chart]) {
              delete measure.comparison_ref
              measure.comparison = comparisons[chart]
            } else throw new Error("Missing signed chart comparison")
            readings.push(reply.reading)
          }
          return readings
        }, referenced)
        const counts = {...accounting, draws:Number(await view.getAttribute("data-draws")) - Number(render)}
        accounting = null
        assert.equal(counts.replies, 20)
        return {counts, readbacks}
      }
      const full = await batch(false)
      const reference = await batch(true)
      assert.deepEqual(reference.readbacks, full.readbacks)
      assert.ok(reference.counts.received < full.counts.received)
      connected = {full:full.counts, reference:reference.counts}
    }
    result[name] = {startChart, rows, needle, measuring, connected, datum, returnExact: true, guardRefusals: guards.map(([, reason]) => reason)}
    await page.close()
  }
  const evidence = {build, entrance, viewports: result}
  if (process.env.PSM_EVIDENCE) await writeFile(process.env.PSM_EVIDENCE, JSON.stringify(evidence, null, 2) + "\n")
  console.log(JSON.stringify({build, entrance, witnesses: Object.keys(result), facesPerWitness: 20,
    guardRefusals: 11, reversibles: ["SHAKING OFF", "A-B-A", "long press", "drag cancellation", "touchCancel", "late response", "reconnect"]}))
} finally {
  await browser.close()
}
