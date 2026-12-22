import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_CR094_FIXTURE_FILE, "utf8"))
const retained = JSON.parse(await readFile(process.env.PSM_YAW_RETAINED_FIXTURE, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []

async function approach(profile, touch) {
  const context = await browser.newContext({
    viewport: touch ? {width: 390, height: 844} : {width: 1280, height: 920},
    hasTouch: touch, reducedMotion: "reduce"
  })
  const page = await context.newPage()
  page.setDefaultTimeout(45000)
  page.on("pageerror", error => errors.push(error.message))
  const press = locator => touch ? locator.tap() : locator.click()
  const open = async details => {
    if (await details.getAttribute("open") === null) await press(details.locator(":scope > summary"))
  }

  assert.equal((await page.goto(entrance)).status(), 200)
  await open(page.locator(".phx-connected #steward-profile"))
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(profile)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([page.waitForNavigation({waitUntil: "domcontentloaded"}),
    press(form.locator('[name="profile[action]"][value="return"]'))])

  const panel = page.locator("#at-rest-conjoint")
  const aperture = page.locator("#at-rest-aperture")
  const canvas = page.locator("#at-rest-canvas")
  const action = name => panel.locator(`[data-conjoint-action="${name}"]`)
  const chart = name => panel.and(page.locator(`[data-chart="${name}"]`)).waitFor()
  const pose = async () => JSON.parse(await aperture.getAttribute("data-view"))
  const settle = expected => page.waitForFunction(value =>
    document.querySelector("#at-rest-aperture").dataset.view === JSON.stringify(value), expected)
  const chooseNinth = async () => {
    await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    await open(page.locator("#at-rest-things"))
    await press(page.locator("#at-rest-choice-ninth-perch"))
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
    await aperture.waitFor()
  }
  const enter = async () => {
    await open(panel)
    await chart("A")
  }
  const change = async name => {
    await press(action(name))
    await chart(name)
    await page.evaluate(() => new Promise(resolve => requestAnimationFrame(resolve)))
  }
  const edit = async keys => {
    const before = await pose()
    for (const key of keys) await canvas.press(key)
    await page.evaluate(() => new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve))))
    await page.waitForFunction(value =>
      document.querySelector("#at-rest-aperture").dataset.view !== JSON.stringify(value), before)
    return pose()
  }
  const drag = async () => {
    await canvas.scrollIntoViewIfNeeded()
    const bounds = await canvas.boundingBox()
    const x = bounds.x + bounds.width * .55
    const y = bounds.y + Math.min(bounds.height * .45, 145)
    const prior = await pose()
    if (touch) {
      const cdp = await context.newCDPSession(page)
      try {
        await cdp.send("Input.dispatchTouchEvent", {type: "touchStart", touchPoints: [{x, y}]})
        await cdp.send("Input.dispatchTouchEvent", {type: "touchMove", touchPoints: [{x: x + 37, y: y + 14}]})
        await cdp.send("Input.dispatchTouchEvent", {type: "touchEnd", touchPoints: []})
      } finally {
        await cdp.detach()
      }
    } else {
      await page.mouse.move(x, y)
      await page.mouse.down()
      await page.mouse.move(x + 47, y + 19, {steps: 3})
      await page.mouse.up()
    }
    await page.waitForFunction(value =>
      document.querySelector("#at-rest-aperture").dataset.view !== JSON.stringify(value), prior)
    return pose()
  }
  const state = () => page.locator("#at-rest-hook").evaluate(node => {
    const app = window.liveSocket.owner(node).getHook(node).appliance
    return {standing: app.context.standing, restep: app.context.restep,
      detent: document.querySelector("#at-rest-detent").textContent}
  })

  await chooseNinth()
  const fixed = () => page.locator("#at-rest-hook").evaluate(node => {
    const tuple = window.liveSocket.owner(node).getHook(node).appliance.conjointRegard.measurement.tupleship
    return {table: tuple.five_seven.diameter, crossing: tuple.ninth_crossing.allocations,
      gallery: tuple.reciprocal_gallery.fixed, letter: tuple.reciprocal_gallery.letter}
  })
  return {page, context, panel, action, chart, pose, settle, chooseNinth, enter, change, edit, drag, open, press, state, fixed}
}

const sameTargetDifferentEye = (from, to) => {
  assert.deepEqual(from.center, to.center)
  assert.notDeepEqual(from.eye, to.eye)
}

async function delayReply(actor, destination) {
  await actor.page.locator("#at-rest-hook").evaluate((node, chart) => {
    const app = window.liveSocket.owner(node).getHook(node).appliance
    const send = app.sendPreference
    app.sendPreference = function(event, params, callback) {
      if (event !== "at-rest-conjoint" || params.action !== chart)
        return send.call(this, event, params, callback)
      this.sendPreference = send
      return send.call(this, event, params, data => {
        window.finishYawRead = () => {
          delete window.finishYawRead
          callback(data)
        }
      })
    }
  }, destination)
  await actor.action(destination).press("Enter")
  await actor.page.waitForFunction(() => typeof window.finishYawRead === "function")
}

async function witness(profile, touch, first) {
  const actor = await approach(profile, touch)
  const {page, panel, change, edit, pose, settle, action, state, open} = actor
  const original = await pose()
  const initial = await state()
  await actor.enter()
  const filedA = await pose()
  if (first === "B") await change("B")
  const initialView = await pose()
  const enteringFixed = await actor.fixed()
  const modified = await edit(["ArrowLeft", "ArrowUp"])
  sameTargetDifferentEye(initialView, modified)
  const alternate = first === "A" ? "B" : "A"
  await change(alternate)
  const otherFiled = await pose()
  await change(first)
  await settle(modified)
  const retainedFirst = await pose()
  const filedB = first === "B" ? initialView : otherFiled

  await open(panel.locator("[data-seated-yaw]"))
  const sample = await actor.drag()
  const changedFirst = await edit(["+"])
  assert.equal(changedFirst.zoom, sample.zoom * 1.2)
  await change(alternate)
  const changedSecond = await edit(["ArrowRight", "ArrowDown"])
  await change(first)
  await settle(changedFirst)
  await change(alternate)
  await settle(changedSecond)
  await change(first)
  await settle(changedFirst)

  await panel.locator("[data-seated-yaw-pivots]").press("Enter")
  const signed = panel.locator("[data-seated-yaw-reading]")
  await signed.getByText(/Orbit about fixed target.*Look from fixed Eye/s).waitFor()
  const pivotReadback = await signed.textContent()
  assert.match(pivotReadback, /Look from fixed Eye.*Eye travel 0\.000000/)
  assert.match(pivotReadback, /Orbital OAG PRETENDING/)
  assert.match(pivotReadback, /Embodied Sacral PRETENDING.*Eye travel 0\.036584962/)
  const cdp = await actor.context.newCDPSession(page)
  try {
    const {nodes} = await cdp.send("Accessibility.getFullAXTree")
    assert.ok(nodes.some(node => node.name?.value === "Reset this view to entry"))
    assert.ok(nodes.some(node => node.name?.value?.includes("Signed yaw axis")))
  } finally {
    await cdp.detach()
  }

  await delayReply(actor, alternate)
  const during = await edit(["ArrowRight", "ArrowUp"])
  assert.equal(await panel.locator("[data-seated-yaw-reset]").isDisabled(), true)
  assert.equal(await action(alternate).isDisabled(), true)
  await action(alternate).dispatchEvent("click")
  await actor.chart(first)
  await page.evaluate(() => window.finishYawRead())
  await actor.chart(alternate)
  await settle(changedSecond)
  await change(first)
  await settle(during)
  assert.deepEqual(await actor.fixed(), enteringFixed)
  await panel.locator("[data-seated-yaw-reset]").press("Enter")
  await settle(first === "A" ? filedA : filedB)
  const reset = await pose()
  await change(alternate)
  await change(first)
  await settle(reset)

  await change(alternate)
  await settle(changedSecond)
  await panel.locator("[data-seated-yaw-reset]").press("Enter")
  await settle(alternate === "A" ? filedA : filedB)
  await change(first)
  await settle(reset)
  await delayReply(actor, alternate)
  await action("return").press("Enter")
  await settle(original)
  await page.evaluate(() => window.finishYawRead())
  assert.equal(await panel.getAttribute("open"), null)
  assert.ok(await panel.locator(":scope > summary").evaluate(node => document.activeElement === node))
  await settle(original)
  assert.deepEqual(await state(), initial)
  const beforeHome = await edit(["ArrowLeft"])
  const globalHome = await edit(["Home"])
  assert.notDeepEqual(globalHome, beforeHome)
  assert.deepEqual(await state(), initial)

  await page.reload({waitUntil: "domcontentloaded"})
  await actor.chooseNinth()
  await actor.enter()
  await open(panel.locator("[data-seated-yaw]"))
  await change("B")
  await settle(filedB)
  assert.deepEqual(await state(), initial)
  await edit(["ArrowLeft", "ArrowUp"])
  await page.locator("#at-rest-hook").evaluate(node => {
    const app = window.liveSocket.owner(node).getHook(node).appliance
    app.conjointRegard.disconnect()
    app.conjointRegard.reconnect(app.context)
  })
  await actor.chart("B")
  await settle(filedB)
  await action("return").press("Enter")
  await actor.context.close()
  return {first, filedA, filedB, modified, retainedFirst, changedFirst, changedSecond, during, reset,
    pivotReadback, beforeHome, globalHome, exactReturn: true, lateReplyIgnored: true, freshReloadUsesEntry: true, disconnectUsesEntry: true, ordinaryStateUnchanged: true}
}

async function archived(profile, marks, first) {
  const actor = await approach(profile, false)
  const entering = await actor.state()
  assert.equal(entering.restep.acquired.marks.count, marks)
  await actor.enter()
  if (first === "B") await actor.change("B")

  const visible = () => actor.page.locator("#at-rest-hook").evaluate(node => {
    const app = window.liveSocket.owner(node).getHook(node).appliance
    const tuple = app.conjointRegard.measurement.tupleship
    return {
      nativeLetter: tuple.reciprocal_gallery.letter,
      retained: tuple.five_seven.authored.retained,
      lightPolicy: tuple.cage_ray.ray.human_directed_light_return
    }
  })
  const held = await visible()
  assert.equal(held.lightPolicy, "withdrawn")
  assert.equal(held.retained.addresses.length, marks)
  const tuple = actor.panel.locator("[data-conjoint-tupleship]")
  await actor.open(tuple)
  await tuple.locator('[data-tuple-action="authored-addresses"]').press("Enter")
  const address = tuple.getByRole("combobox", {name: "Authored address", exact: true})
  const course = tuple.getByRole("list", {name: "Same Letter course"})
  const status = tuple.locator("[data-tuple-address-status]")
  const previous = tuple.getByRole("button", {name: "Previous authored address"})
  const next = tuple.getByRole("button", {name: "Next authored address"})
  await actor.open(tuple.locator("[data-tuple-material-details]"))
  assert.ok(await previous.isDisabled())
  await status.getByText(/Filed authored Head/).waitFor()
  await course.getByText(/This occurrence binds the filed computational Head/).waitFor()
  await address.selectOption(String(marks))
  assert.ok(await next.isDisabled())
  await course.getByText(/First unsupported physical joint/).waitFor()
  await course.getByText(/transverse frame for this address are unregistered/).waitFor()
  await tuple.getByRole("button", {name: "Inspect FOUR points and supporting relations"}).press("Enter")
  const four = tuple.locator("[data-tuple-four-points]")
  const fourStatus = four.locator("[data-four-status]")
  const fourReading = four.locator("[data-four-reading]")
  await fourStatus.getByText(/principal Thing OVER ACROSS.*Resolved/).waitFor()
  const fourOriginal = await fourReading.textContent()
  const gaugeButton = tuple.getByRole("button", {name: "Regard DOWN or UP with the AIRINESS GAUGE"})
  if (first === "B") await actor.press(gaugeButton)
  else await gaugeButton.press("Enter")
  const gauge = tuple.locator("[data-tuple-airiness-doll]")
  const airinessStatus = gauge.locator("[data-airiness-status]")
  const airinessReading = gauge.locator("[data-airiness-reading]")
  const variation = gauge.locator("[data-airiness-variation]")
  const whereWithin = gauge.getByRole("combobox", {name: "Gauge WHERE WITHIN"})
  const direction = gauge.getByRole("combobox", {name: "Direction of Regarding"})
  await airinessStatus.getByText(new RegExp(`Chart ${first} · Regard DOWN · WHERE WITHIN 13 of 25`)).waitFor()
  assert.equal(await gauge.locator("summary").evaluate(el => el === document.activeElement), true)
  const down = await airinessReading.textContent()
  assert.match(down, /Principal THIS ONE STANDINGING LANDINGING FROM HERE/)
  assert.match(down, new RegExp(`same authored occurrence ${marks} of ${marks}`))
  assert.match(down, /Filed SEVENTH.*prepared fraction (?:NIL|[0-9.]+).*carried fraction [0-9.]+/)
  const toeButton = tuple.getByRole("button", {name: "Inspect Toe Stitchings and COB Return"})
  await toeButton.press("Enter")
  const toe = tuple.locator("[data-tuple-toe-curvature]")
  const toeStatus = toe.locator("[data-toes-status]")
  const toeRead = toe.locator("[data-toes-reading]")
  const projectionRead = toe.locator("[data-toes-projection]")
  const toeOffice = toe.getByRole("combobox", {name: "COB and Doll office"})
  const toeControl = toe.getByRole("combobox", {name: "Toe and guide comparison"})
  const toeReceiver = toe.getByRole("combobox", {name: "Projection comparison"})
  await toeStatus.getByText(/COB traces the Glass/).waitFor()
  const traceToe = await toeRead.textContent()
  assert.match(traceToe, new RegExp(`Authenticated address ${marks} of ${marks}`))
  assert.match(traceToe, /ordered Toe offices leading → trailing/)
  const material = text => text.split("\n").find(row => row.includes("Curved material coordinates"))
  const beforeProjection = await projectionRead.textContent()
  await toeOffice.selectOption("stitch")
  await toeStatus.getByText(/Doll holds the two Toe registrations/).waitFor()
  await toeControl.selectOption("swapped")
  await toeStatus.getByText(/REFUSED · reversed Leading and Trailing order/).waitFor()
  await toeControl.selectOption("missing")
  await toeStatus.getByText(/Trailing Toe withheld/).waitFor()
  await toeControl.selectOption("guide")
  await toeRead.getByText(/90° roll about the Toe chord/).waitFor()
  const guideAdverse = await toeRead.textContent()
  await toeControl.selectOption("reverse")
  await toeStatus.getByText(/reversed source direction/).waitFor()
  await toeControl.selectOption("address")
  await toeStatus.getByText(/authored address does not appoint the ROOM specimen/).waitFor()
  await toeControl.selectOption("filed")
  await toeOffice.selectOption("return")
  await toeStatus.getByText(/COB returns ALONGSIDE WITH/).waitFor()
  const returnToe = await toeRead.textContent()
  assert.equal(material(returnToe), material(traceToe))
  assert.equal(await projectionRead.textContent(), beforeProjection)
  await toeReceiver.selectOption("substituted_origin")
  await projectionRead.getByText(/Substituted Perch origin/).waitFor()
  const substituted = await projectionRead.textContent()
  await toeReceiver.selectOption("fixed_eye")
  assert.equal(await projectionRead.textContent(), beforeProjection)
  const viewBeforeGauge = await actor.pose()
  await whereWithin.selectOption("7")
  await direction.selectOption("up")
  await airinessStatus.getByText(/Regard UP · WHERE WITHIN 8 of 25/).waitFor()
  const up = await airinessReading.textContent()
  assert.match(up, /Principal Bearinging standing UP OVER ACROSS FROM HERE/)
  assert.match(up, /Doll housing plane: MISS/)
  assert.match(up, /Intermediate finite Screen MISS .* MISS/)
  assert.equal(up.split("\n")[1], down.split("\n")[1])
  const variations = await variation.textContent()
  for (const [office, delta] of [["FOUR", "-0.5"], ["SIX", "0"], ["EIGHT", "+0.5"]])
    assert.ok(variations.includes(`${office} · radius ${({FOUR: 1, SIX: 1.5, EIGHT: 2})[office]} · signed radial variation ${delta}`))
  await gauge.getByRole("button", {name: "Read the selected Gauge source"}).press("Enter")
  const source = await gauge.locator("[data-airiness-antecedent]").textContent()
  assert.match(source, /Native A04 WHERE WITHIN 7/)
  assert.match(source, /fourteenth-gauge-office.json/)
  assert.equal(await address.inputValue(), String(marks))
  assert.deepEqual(await actor.pose(), viewBeforeGauge)
  await four.getByRole("combobox", {name: "Principal Thing"}).selectOption("screen")
  await fourStatus.getByText(/principal Finite Screen.*Screen interception/).waitFor()
  await four.getByRole("combobox", {name: "Finite comparison"}).selectOption("outside")
  await fourReading.getByText(/Finite Screen MISS/).waitFor()
  const fourAdverse = await fourReading.textContent()
  await four.getByRole("combobox", {name: "Finite comparison"}).selectOption("five")
  await fourStatus.getByText(/FIVE OVER ACROSS.*Resolved/).waitFor()
  await fourReading.getByText(/Finite Screen MISS/).waitFor()
  await four.getByRole("combobox", {name: "Point assignment"}).selectOption("head_eye")
  await fourReading.getByText(/FOR Head · filed computational reference/).waitFor()
  const fourHead = await fourReading.textContent()
  await actor.open(four.getByText("Locality and phase register", {exact: true}).locator(".."))
  await four.getByRole("combobox", {name: "Phase", exact: true}).selectOption("Approach")
  await four.getByRole("combobox", {name: "Joint", exact: true}).selectOption({label: "Bellows 36° finite section"})
  await four.locator("[data-four-register] dt").getByText(/Bellows 36° finite section · MISS/).waitFor()
  const fourRegister = await four.locator("[data-four-register]").textContent()
  await actor.open(four.getByText("TEN Motor Cards and conditionings", {exact: true}).locator(".."))
  await four.getByRole("combobox", {name: "Motor Card"}).selectOption("9")
  const motor = await four.locator("[data-four-motor]").textContent()
  assert.match(motor, /A face.*B face/s)
  assert.match(motor, /successor NIL/)
  await actor.open(four.getByText("COB · FOR BE-HOLDING", {exact: true}).locator(".."))
  await four.getByRole("combobox", {name: "Signed OUT comparison"}).selectOption("model")
  await four.locator("[data-four-cob]").getByText(/A ROUND ABOUT.*OUT 4\.5/s).waitFor()
  await four.getByRole("button", {name: "Restore FOUR-point comparison"}).press("Enter")
  assert.equal(await fourReading.textContent(), fourOriginal)
  assert.deepEqual(await actor.state(), entering)
  const groundward = tuple.locator("[data-tuple-groundward-gallery]")
  await actor.open(groundward)
  const offsetReading = groundward.locator("[data-groundward-reading]")
  const offsetStatus = groundward.locator("[data-groundward-status]")
  const offsetNext = groundward.getByRole("button", {name: "Next PRETEND quarter"})
  const offsetPrior = groundward.getByRole("button", {name: "Previous offset"})
  const offsetReset = groundward.getByRole("button", {name: "Restore comparison baseline"})
  await offsetReading.getByText(/CUBICAL 35\.264389683/).waitFor()
  await offsetReading.getByText(/YT above XT/).waitFor()
  await offsetReading.getByText(/signed finite margin -0\.590000000/).waitFor()
  await groundward.getByRole("combobox", {name: "WEDGING"}).selectOption("ROOMING/02")
  await groundward.getByRole("combobox", {name: "Groundward view"}).selectOption("under")
  const groundCamera = await actor.pose()
  await groundward.getByRole("button", {name: "Frame the Groundward view"}).press("Enter")
  await actor.page.waitForFunction(value =>
    document.querySelector("#at-rest-aperture").dataset.view !== JSON.stringify(value), groundCamera)
  await groundward.getByRole("button", {name: "Return to the prior camera"}).press("Enter")
  await actor.settle(groundCamera)
  await offsetStatus.getByText(/ROOMING\/02.*0°.*debit 0/).waitFor()
  await offsetNext.press("Enter")
  await offsetStatus.getByText(/90°/).waitFor()
  const firstOffset = await offsetReading.textContent()
  for (let index = 0; index < 4; index++) await offsetNext.press("Enter")
  await offsetStatus.getByText(/450°/).waitFor()
  assert.ok(await offsetNext.isDisabled())
  await offsetPrior.press("Enter")
  await offsetStatus.getByText(/360°/).waitFor()
  const winding = await offsetReading.textContent()
  const offsetMode = groundward.getByRole("combobox", {name: "Offset comparison"})
  await offsetMode.selectOption("zero")
  const zero = await offsetReading.textContent()
  assert.notEqual(zero, winding)
  await offsetMode.selectOption("applied")
  assert.equal(await offsetReading.textContent(), winding)
  await offsetReset.press("Enter")
  await offsetStatus.getByText(/0°/).waitFor()
  assert.ok(await offsetPrior.isDisabled())
  await groundward.getByRole("combobox", {name: "Groundward view"}).selectOption("section")
  assert.deepEqual(await actor.state(), entering)
  const leaves = tuple.locator("[data-tuple-curved-leaves]")
  await actor.open(leaves)
  const sections = leaves.locator("[data-leaves-reading]")
  const reservation = leaves.locator("[data-leaves-reservation]")
  await reservation.getByText(new RegExp(`Selected ${marks} of ${marks}.*other ${marks - 1} addresses`)).waitFor()
  await sections.getByText(/ISSUING FORTH.*RETURNING/s).waitFor()
  const directed = await sections.textContent()
  const canvas = leaves.getByRole("img", {name: /Plan and section comparison/})
  assert.ok(await canvas.evaluate(c => c.getContext("2d").getImageData(5, 5, 1, 1).data[3] === 255))
  await leaves.locator("[data-leaves-reference]").selectOption("slate")
  await sections.getByText(/Keyboard Slate.*Registered finite reference/s).waitFor()
  await sections.getByText(/Same-endpoint chord/).waitFor()
  await leaves.locator("[data-leaves-reference]").selectOption("seat_back_rear")
  await sections.getByText(/Seat-back rear.*NinthPerch/s).waitFor()
  await sections.getByText(/Voicing against registered Seat-back depth faces/).waitFor()
  await sections.getByText(/2 of 4 corner tracks enter the stock face/).waitFor()
  await leaves.locator("[data-leaves-reference]").selectOption("slit")
  await leaves.locator("[data-leaves-hand]").selectOption("reflected")
  const reflected = await sections.textContent()
  assert.match(reflected, /Reflection changes the lateral bow/)
  assert.notEqual(reflected, directed)
  await leaves.locator("[data-leaves-hand]").selectOption("reverse")
  await sections.getByText(/Reverse travel reverses/).waitFor()
  await leaves.locator("[data-leaves-hand]").selectOption("directed")
  await leaves.locator("[data-leaves-scope]").selectOption("returning")
  await leaves.locator("[data-leaves-section]").selectOption("longitudinal")
  await leaves.locator("[data-leaves-station]").press("End")
  await sections.getByText(/RETURNING · station 24 of 24 · width 0.6800/).waitFor()
  await leaves.locator("[data-leaves-section]").selectOption("transverse")
  await sections.getByText(/ordered section/).waitFor()
  const behindSeat = await sections.textContent()
  assert.ok(await actor.page.locator("#at-rest-hook").evaluate(node => {
    const layer = window.liveSocket.owner(node).getHook(node).appliance.conjointRegard.tupleship.layer
    return layer.children.some(mesh => mesh.isMesh && mesh.geometry.attributes.position.count === 24 * 6)
  }))
  await next.dispatchEvent("click")
  assert.equal(await address.inputValue(), String(marks))
  const forward = await course.locator("li").allTextContents()
  await previous.press("Enter")
  assert.equal(await address.inputValue(), String(marks - 1))
  await next.press("Enter")
  assert.equal(await address.inputValue(), String(marks))
  await tuple.getByRole("combobox", {name: "Course direction"}).selectOption("reverse")
  const reverse = await course.locator("li").allTextContents()
  assert.match(reverse[0], /First reverse obstruction/)
  assert.match(reverse.at(-1), new RegExp(`address ${marks}`))
  await actor.open(actor.panel.locator("[data-seated-yaw]"))
  const changed = await actor.edit(["ArrowLeft", "ArrowUp"])
  await actor.change(first === "B" ? "A" : "B")
  const across = await visible()
  await airinessStatus.getByText(/Regard DOWN · WHERE WITHIN 13 of 25/).waitFor()
  await whereWithin.selectOption("19")
  await airinessStatus.getByText(/Regard DOWN · WHERE WITHIN 20 of 25/).waitFor()
  const reciprocal = await airinessReading.textContent()
  await toeStatus.getByText(/COB traces the Glass/).waitFor()
  const reciprocalToe = await toeRead.textContent()
  await gauge.getByRole("button", {name: "Restore this chart's inaugural Regard"}).press("Enter")
  await airinessStatus.getByText(/Regard DOWN · WHERE WITHIN 13 of 25/).waitFor()
  assert.equal(await address.inputValue(), String(marks))
  assert.deepEqual(across.retained.addresses.map(row => row.identity), held.retained.addresses.map(row => row.identity))
  await sections.getByText(new RegExp(`View ${first === "A" ? "B" : "A"}`)).waitFor()
  const reciprocalLeaves = await sections.textContent()
  await offsetStatus.getByText(new RegExp(`View ${first === "A" ? "B" : "A"}.*ROOMING/02`)).waitFor()
  const reciprocalGround = await offsetReading.textContent()
  assert.equal(across.retained.term, held.retained.term)
  assert.deepEqual(across.retained.file, held.retained.file)
  assert.deepEqual(across.nativeLetter, held.nativeLetter)
  assert.deepEqual(across.retained.stringing, held.retained.stringing)
  assert.deepEqual(across.retained.chaining, held.retained.chaining)
  assert.equal(across.retained.reciprocal_debit, 0)
  await actor.change(first)
  await actor.settle(changed)
  assert.deepEqual(await visible(), held)
  await airinessStatus.getByText(/Regard UP · WHERE WITHIN 8 of 25/).waitFor()
  assert.equal(await airinessReading.textContent(), up)
  await toeStatus.getByText(/COB returns ALONGSIDE WITH/).waitFor()
  assert.equal(await toeRead.textContent(), returnToe)
  await toe.getByRole("button", {name: "Restore this Toe comparison"}).press("Enter")
  await toeStatus.getByText(/COB traces the Glass/).waitFor()
  assert.equal(await toeRead.textContent(), traceToe)
  assert.equal(await gauge.locator("[data-airiness-antecedent]").textContent(), source)
  await gauge.getByRole("button", {name: "Restore this chart's inaugural Regard"}).press("Enter")
  await airinessStatus.getByText(/Regard DOWN · WHERE WITHIN 13 of 25/).waitFor()
  assert.equal(await airinessReading.textContent(), down)
  assert.deepEqual(await actor.state(), entering)
  await actor.action("return").press("Enter")
  await actor.page.reload({waitUntil: "domcontentloaded"})
  await actor.chooseNinth()
  assert.deepEqual(await actor.state(), entering)
  await actor.context.close()
  return {
    first, marks, turn: held.retained.turn,
    head: held.retained.head.point, tail: held.retained.tail.point,
    interval: held.retained.road.geometry.interval,
    purchasingAngle: held.retained.signed_angle,
    sameFileTermLetterAndBudget: true, incrementalDebit: across.retained.reciprocal_debit,
    exactReturnAndReload: true, forward, reverse, airiness: {down, up, variations, source, reciprocal, bothInauguralRestores: true}, toeCurvature: {traceToe, returnToe, guideAdverse, reciprocalToe, beforeProjection, substituted}, fourPoints: {fourOriginal, fourAdverse, fourHead, fourRegister, motor}, groundward: {firstOffset, winding, zero, reciprocalGround}, leaves: {directed, reflected, behindSeat, reciprocalLeaves}
  }
}

async function preparedCage(profile) {
  const actor = await approach(profile, false)
  const {panel, open, page} = actor
  const before = await actor.state()
  await actor.enter()
  const localities = panel.locator("[data-conjoint-localities]")
  const cages = localities.locator("[data-native-cages]")
  await open(localities)
  await open(cages)
  const occurrence = cages.locator("[data-loading-occurrence]")
  await occurrence.locator("option").nth(2).waitFor({state: "attached"})
  await cages.locator('[data-cage-id="inscription-letter-18"]').press("Enter")
  await occurrence.selectOption({index: 2})
  await cages.locator("[data-loading-elect]").press("Enter")
  await cages.locator("[data-loading-status]").getByText(/Prepared occurrence 2/).waitFor()
  const tuple = panel.locator("[data-conjoint-tupleship]")
  await open(tuple)
  await tuple.locator('[data-tuple-action="authored-addresses"]').press("Enter")
  await tuple.locator("[data-tuple-address-phase]").selectOption("current_draft")
  await open(tuple.locator("[data-tuple-material-details]"))
  const address = tuple.locator("[data-tuple-authored-address]")
  const reading = tuple.locator("[data-tuple-material-course] li").nth(1)
  await address.selectOption("1")
  await reading.getByText(/First unsupported physical joint/).waitFor()
  await address.selectOption("2")
  await reading.getByText(/Selected occurrence matches ordered face inscription-letter-18/).waitFor()
  const a = await reading.textContent()
  await actor.change("B")
  await reading.getByText(/Selected occurrence matches ordered face inscription-letter-18/).waitFor()
  const b = await reading.textContent()
  assert.notEqual(a, b)
  for (const chart of [a, b]) {
    assert.match(chart, /2\.071845553 EX-TENTS normal separation/)
    assert.match(chart, /Registered Needle Loading extent is unavailable/)
  }
  await actor.action("return").press("Enter")
  assert.deepEqual(await actor.state(), before)
  await actor.context.close()
  return {a, b, firstEqualGlyphUnbound: true}
}

try {
  const b = await witness(fixture.pupil, true, "B")
  const a = await witness(fixture.teacher, false, "A")
  assert.deepEqual(a.filedB, b.filedB)
  const seventeen = await archived(retained.pupil, 17, "B")
  const thirtyOne = await archived(retained.teacher, 31, "A")
  const cageFixture = process.env.PSM_CR163_CAGE_FIXTURE
  const cage = cageFixture ? await preparedCage(JSON.parse(await readFile(cageFixture, "utf8")).successor) : null
  assert.deepEqual(errors, [])
  await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({
    build, route: entrance.replace(/^https?:\/\/[^/]+/, ""), witnesses: [b, a], retained: [seventeen, thirtyOne], cage
  }))
  console.log("CR-163 ordinary independent A/B Regarding ·", build)
} finally {
  await browser.close()
}
