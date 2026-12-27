import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const wobbling = process.env.PSM_CR289_WOBBLING === "1"
const fiveStations = process.env.PSM_CR290_STATIONS === "1"
const lessons = process.env.PSM_CR290_COB === "1"
const motorCards = process.env.PSM_CR290_MOTOR === "1"
const toeReading = process.env.PSM_CR290_TOES === "1"
const headViewport = process.env.PSM_CR290_HEAD_VIEWPORT === "1"
const cameraMount = process.env.PSM_CR290_CAMERA === "1"
const motorOffices = process.env.PSM_CR290_MOTOR_OFFICES === "1"
const cardTwoWithdrawal = process.env.PSM_CR292_CARD_TWO_WITHDRAWAL === "1"
const fixture = JSON.parse(await readFile(process.env.PSM_CR288_FIXTURE_FILE, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []

async function enter(profile, method, openHarbor = true) {
  const hasTouch = method === "touch"
  const ctx = await browser.newContext({
    viewport: method === "touch" ? {width: 390, height: 840} : {width: 1280, height: 920},
    hasTouch, reducedMotion: "reduce"
  })
  const page = await ctx.newPage()
  await page.route("**/phoenix/live_reload/**", route => route.abort())
  await page.routeWebSocket(/\/phoenix\/live_reload\//, socket => socket.close())
  page.setDefaultTimeout(90000)
  page.on("pageerror", error => {
    errors.push(error.message)
    console.error(error.message)
  })
  const press = (el, options) => method === "keyboard" ? el.press("Enter", options) :
    method === "touch" ? el.tap(options) : el.click(options)
  const details = async (el, options) => {
    if (await el.getAttribute("open", options) === null) await press(el.locator(":scope > summary"), options)
  }
  const reveal = async (el, target) => {
    for (let attempt = 0; attempt < 5; attempt++) {
      try {
        if (await target.isVisible()) return
        await details(el, {timeout: 4000})
        await target.waitFor({state: "visible", timeout: 2000})
        return
      } catch (error) {
        if (error.name !== "TimeoutError" || attempt === 4) throw error
      }
    }
  }
  assert.equal((await page.goto(entrance)).status(), 200)
  const form = page.locator("#steward-credentials")
  await reveal(page.locator(".phx-connected #steward-profile"), form.locator("#profile_name"))
  await form.locator("#profile_name").fill(profile)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await form.locator('[name="profile[action]"][value="return"]').click({noWaitAfter:true})
  await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
  const open = async () => {
    await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
    const ninth = page.locator("#at-rest-choice-ninth-perch")
    await reveal(page.locator("#at-rest-things"), ninth)
    await press(ninth)
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
    await reveal(page.locator("#at-rest-understage"), part("harbor").locator(":scope > summary"))
    await reveal(part("harbor"), part("exchange").locator(":scope > summary"))
    await reveal(part("exchange"), part("ex-invitation"))
  }
  const panel = page.locator("[data-docent-furnishing]")
  const part = key => panel.locator(`[data-en-${key}]`)
  const control = key => panel.locator(`[data-docent="furnishing-${key}"]`)
  const act = async (key, pattern) => {
    await press(control(`ex-${key}`))
    const status = part("ex-status")
    await status.getByText(pattern).waitFor().catch(async error => {
      throw new Error(`${key}: ${await status.textContent()}`, {cause: error})
    })
  }
  const snapshot = () => page.locator("#at-rest-hook").evaluate(node => {
    const app = window.liveSocket.owner(node).getHook(node).appliance
    return {standing: app.context.standing, restep: app.context.restep, native: app.context.native_iii,
      selected: app.context.selected, view: app.aperture.dataset.view,
      markers: ["door-one-current-regard", "door-one-held-cross"].map(name => Boolean(app.scene?.getObjectByName(name)))}
  })
  const fill = token => part("ex-invitation").fill(token)
  if (openHarbor) await open()
  const native = async (event, fields) => {
    for (let attempt = 0; attempt < 3; attempt++) {
      await page.waitForFunction(() => {
        const node = document.querySelector("#at-rest-hook")
        return node && Boolean(window.liveSocket?.owner(node)?.getHook(node)?.appliance?.context?.selected)
      })
      const reply = await page.locator("#at-rest-hook").evaluate((node, {event, fields}) => {
        const app = window.liveSocket?.owner(node)?.getHook(node)?.appliance
        if (!app?.context?.selected) return null
        return new Promise(resolve => {
          const limit = setTimeout(() => resolve({missingReply:event, action:fields.action}), 30000)
          app.sendPreference(event, {source:app.context.selected.source, ...fields}, answer => {
            clearTimeout(limit)
            resolve(answer)
          })
        })
      }, {event, fields})
      if (reply?.missingReply) throw new Error(`No reply for ${reply.missingReply} ${reply.action}`)
      if (reply !== null) return reply
    }
    throw new Error("The ordinary NINTH hook was replaced before the request could be sent.")
  }
  const send = fields => native("at-rest-harbor-exchange", {purpose: "harbor-regard", ...fields})
  return {ctx, page, part, control, act, snapshot, fill, press, open, reveal, send, native}
}

async function checkOwn(profile) {
  const human = await enter(profile, "keyboard", false)
  const {page} = human
  const controls = page.locator("#at-rest-native-iii")
  const action = name => controls.locator(`[data-native-iii="${name}"]:visible:enabled`)
  const viewportReturns = []
  const checkHeadViewport = async (course, control, read) => {
    const step = control("head-step")
    await step.selectOption("1")
    await control("head-view").selectOption("folded")
    await step.focus()
    const details = control("head-details")
    await details.getByText(/inverse uses the registered depth/).waitFor()
    const watch = await course.evaluateHandle(root => {
      const counts = {live: 0}
      const observer = new MutationObserver(records => { counts.live += records.length })
      for (const name of ["head-status", "held-door-status", "status"]) {
        observer.observe(root.querySelector(`#ninth-course-${name}`), {childList: true, characterData: true, subtree: true})
      }
      return {counts, observer}
    })
    const retained = await course.getAttribute("data-reading")
    const native = await human.snapshot()
    const recordedScales = []
    try {
      for (const [width, height] of [[1280, 920], [390, 844], [1280, 920]]) {
        await page.setViewportSize({width, height})
        await details.getByText(new RegExp(`viewport ${width} × ${height} CSS px`)).waitFor({timeout: 8000})
        const scale = await control("head-plot").evaluate(canvas => (canvas.clientWidth / canvas.width).toFixed(3))
        assert.match(await details.textContent(), new RegExp(`display scale ${scale}`))
        recordedScales.push(scale)
        assert.equal(await step.inputValue(), "1")
        assert.equal(await control("head-view").inputValue(), "folded")
        assert.equal(await step.evaluate(node => node.ownerDocument.activeElement === node), true)
        assert.equal(await course.getAttribute("data-reading"), retained)
      }
      assert.equal(recordedScales[0], recordedScales[2])
      assert.ok(Number(recordedScales[1]) < Number(recordedScales[0]))
      assert.equal(await watch.evaluate(({counts}) => counts.live), 0)
      const after = await human.snapshot()
      assert.equal(after.standing.turn, native.standing.turn)
      assert.deepEqual(after.restep, native.restep)
      assert.deepEqual(after.native.bar_cross, native.native.bar_cross)
      viewportReturns.push({card: read.ordinal, chart: read.chart, scales: recordedScales, liveMutations: 0})
    } finally {
      await watch.evaluate(({observer}) => observer.disconnect())
      await watch.dispose()
      await control("head-step").selectOption("0")
      await control("head-view").selectOption("flat")
    }
  }
  const readPurchaseCards = async (held, expected) => {
    const course = page.locator("[data-ninth-course]")
    const control = name => course.locator(`#ninth-course-${name}`)
    const before = await human.snapshot()
    await human.press(control("open"))
    for (const ordinal of [2, 5]) {
      await control("card").selectOption(String(ordinal))
      let prior
      for (let look = 0; look < 2; look++) {
        if (look === 1) await human.press(control("reciprocal"))
        await page.waitForFunction(({ordinal, chart}) => {
          const card = document.getElementById("ninth-course")
          const read = JSON.parse(card.dataset.reading || "null")
          return read?.ordinal === ordinal && read.held_door?.state === "held" &&
            (!chart || chart !== read.chart)
        }, {ordinal, chart:prior?.chart})
        const read = JSON.parse(await course.getAttribute("data-reading"))
        if (cameraMount) {
          const observed = read.observations.find(row => row.camera_registration)
          const camera = observed.camera_registration
          assert.equal(camera.id, "invariant-table-camera")
          assert.equal(camera.chart, read.chart)
          assert.deepEqual(camera.mount.returned_origin, [6, 6, -2])
          assert.equal(camera.installation.receipt, null)
          await control("observations").getByText(/Invariant TABLE Camera.*FOUR Crossing/).waitFor({state: "attached"})
        }
        const current = read.held_door
        assert.equal(current.datum, held.datum)
        assert.equal(current.original_chart, held.held.chart)
        assert.deepEqual(current.address, held.address)
        assert.equal(current.face.four.length, 4)
        assert.ok(current.residual <= 1e-9)
        assert.ok(Math.hypot(...current.inverse.map((value,index) => value - current.reference[index])) <= 1e-9)
        if (expected === "separate") {
          assert.ok(Math.abs(current.trial.wrong_mate_residual - 0.037831865) < 1e-9)
          assert.ok(Math.abs(current.line_comparison.preview - current.line_comparison.held - 0.03) < 1e-9)
          if (process.env.PSM_CR290_WALL === "1") {
            assert.deepEqual(current.head_tail.finite_face.map(({label, incidence, inside}) => [label, incidence, inside]),
              [["edge",true,false],["corner",true,false],["inside",true,true],["outside",true,false]])
            const summary = control("head-tail").locator(":scope > summary")
            if (await control("head-tail").getAttribute("open") === null) await human.press(summary)
            const headStatus = control("head-status")
            for (const [index, spatial, pixels] of [
              [0,"0.037831865","1.324398"], [1,"0.037703606","1.336899"],
              [2,"0.037606339","1.350093"], [1,"0.037703606","1.336899"], [0,"0.037831865","1.324398"]
            ]) {
              await control("head-step").selectOption(String(index))
              await headStatus.getByText(new RegExp(`${spatial} EX-TENT, ${pixels} canvas px`)).waitFor()
            }
            const sample = await headStatus.textContent()
            await control("head-details").getByText(/viewport.*552 × 212.*display scale/).waitFor()
            await control("head-view").selectOption("folded")
            await control("head-details").getByText(/inverse uses the registered depth/).waitFor()
            await control("head-view").selectOption("flat")
            assert.equal(await headStatus.textContent(),sample)
            await control("held-door-status").getByText(/Your prepared Cross is held\. I cannot yet verify the authored point for this Door\./).waitFor()
            if (headViewport) await checkHeadViewport(course, control, read)
          }
        }
        if (expected === "bisector") {
          assert.ok(Math.abs(current.line_comparison.bisector - 22.5) < 1e-9)
          assert.ok(Math.abs(current.line_comparison.held - current.line_comparison.preview + 0.034347826) < 1e-9)
        }
        if (expected === "past") {
          assert.ok(Math.abs(current.line_comparison.held - current.line_comparison.preview - 0.01) < 1e-9)
        }
        if (motorOffices && ordinal === 5) {
          const bilateral = read.door_bilateral
          assert.equal(bilateral.targets.length,5)
          assert.equal(bilateral.sides.length,2)
          assert.ok(bilateral.sides.every(side => side.arms.length === 5))
          assert.deepEqual(bilateral.four,current.face.four)
          assert.deepEqual(bilateral.held,current.point)
          assert.ok(Math.abs(bilateral.door_limit.maximum - 0.17) < 1e-9)
          assert.ok(Math.abs(bilateral.door_limit.available - 0.1275) < 1e-9)
          assert.equal(bilateral.door_limit.authorized_wall_maximum,null)
          assert.equal(bilateral.filed_zero_receiving,null)
          const controls = control("bilateral-five")
          if (await controls.getAttribute("open") === null) await human.press(controls.locator(":scope > summary"))
          await control("bilateral-side").selectOption("within_voice")
          await control("bilateral-target").selectOption("center")
          await control("bilateral-status").getByText(/WITHIN.*center/).waitFor()
          await control("bilateral-side").selectOption("across_cage")
          await control("bilateral-status").getByText(/OVER ACROSS.*center/).waitFor()
          assert.equal(await control("bilateral-target").inputValue(),"center")
        }
        if (prior) assert.equal(read.native_return_to, prior.card)
        prior = {chart:read.chart,card:read.card}
      }
    }
    await human.press(control("return"))
    await control("sign").waitFor({state:"hidden"})
    const restored = await human.snapshot()
    assert.deepEqual(restored.native.bar_cross, before.native.bar_cross)
    assert.deepEqual(restored.native.bar, before.native.bar)
    assert.equal(restored.view, before.view)
    assert.equal(restored.standing.turn, before.standing.turn)
  }
  if ((await human.snapshot()).native.phase === "rest") {
    await human.reveal(controls, action("touch"))
    await human.press(action("touch"))
  }
  await human.reveal(controls, action("approach-roundabout"))
  const waist = page.locator("#at-rest-choice-waistband")
  await human.reveal(page.locator("#at-rest-things"), waist)
  await human.press(waist)
  await page.locator('#at-rest-aperture[data-selected="waistband"][data-renderer="three"]').waitFor()
  await page.locator("#at-rest-center").press("Enter")
  await page.locator("#at-rest-isolate").press("Enter")
  await page.locator('#at-rest-isolate[aria-pressed="true"]').waitFor()
  await page.locator("#at-rest-canvas").evaluate(node => node.scrollIntoView({block:"center"}))
  const waistTarget = () => page.locator("#at-rest-hook").evaluate(node => {
    const app = window.liveSocket.owner(node).getHook(node).appliance
    const canvas = app.canvas
    const bounds = canvas.getBoundingClientRect()
    const label = app.aperture.querySelector('.at-rest-labels [data-thing="waistband"]')
    if (label) {
      const rect = label.getBoundingClientRect()
      const x = rect.left + rect.width / 2, y = rect.top + rect.height / 2
      if (document.elementFromPoint(x,y)?.closest('[data-thing="waistband"]')) return {x,y}
    }
    for (let y = Math.max(bounds.top + 2,2); y < Math.min(bounds.bottom - 2,innerHeight - 2); y += 7)
      for (let x = Math.max(bounds.left + 2,2); x < Math.min(bounds.right - 2,innerWidth - 2); x += 7)
        if (document.elementFromPoint(x,y) === canvas &&
            app.hitIds({clientX:x,clientY:y})[0] === "waistband") return {x,y}
    return null
  })
  const roundabout = page.locator("#at-rest-roundabout")
  const short = await waistTarget()
  assert.ok(short,"No reachable signed Waistband target.")
  await page.mouse.click(short.x,short.y)
  assert.equal(await roundabout.getAttribute("open"),null)
  const held = await waistTarget()
  assert.ok(held,"Recover the Waistband target after short touch.")
  await page.mouse.move(held.x,held.y)
  await page.mouse.down()
  await page.locator("#at-rest-roundabout[open]").waitFor()
  await page.mouse.up()
  await roundabout.locator(":scope > summary").click()
  await human.press(action("approach-roundabout"))
  await page.locator("#at-rest-roundabout[open]").waitFor()
  const seated = await human.snapshot()
  assert.equal(seated.native.phase, "seated")
  assert.equal(seated.native.bar, null)
  assert.equal(seated.native.token, null)
  assert.deepEqual(seated.native.first_touch.halves.map(half => half.extent), [0.5,0.5])
  assert.equal(seated.native.first_touch.presentation.finitePoint, null)
  const plan = page.locator("#at-rest-gallery-plan")
  const one = plan.locator('[data-plan-door="1"]')
  await one.scrollIntoViewIfNeeded()
  const target = await one.boundingBox()
  assert.ok(target)
  const x = target.x + target.width / 2, y = target.y + target.height / 2
  const range = plan.locator('input[type="range"]')
  await page.mouse.move(x,y)
  await page.mouse.down()
  await page.mouse.move(x + 20,y)
  await page.waitForTimeout(625)
  await page.mouse.up()
  assert.equal(await range.inputValue(), "0")
  await page.mouse.move(x,y)
  await page.mouse.down()
  await one.dispatchEvent("pointerdown", {pointerId:91, pointerType:"touch", isPrimary:false, bubbles:true})
  await page.waitForTimeout(625)
  await page.mouse.up()
  assert.equal(await range.inputValue(), "0")
  await page.mouse.move(x,y)
  await page.mouse.down()
  await page.waitForFunction(() => document.querySelector("#at-rest-gallery-plan input[type=range]").value === "100")
  await page.mouse.up()
  assert.equal((await human.snapshot()).native.bar, null)
  await human.press(plan.locator("[data-regular]:visible:enabled"))
  const samples = Array.from({length:9}, (_, index) => {
    const angle = index * Math.PI / 5
    return [275 + 90 * Math.cos(angle), 272 + 90 * Math.sin(angle)]
  })
  const swirl = await human.native("at-rest-native-iii", {action:"swirl", samples})
  assert.equal(swirl.context?.native_iii?.phase, "within", swirl.refusal)
  const door = page.locator('[id="at-rest-choice-ROOMING/01"]')
  await human.reveal(page.locator("#at-rest-things"), door)
  await human.press(door)
  await page.locator('#at-rest-aperture[data-selected="ROOMING/01"]').waitFor()
  await human.reveal(controls, action("door"))
  await human.press(action("door"))
  const bar = page.locator("#at-rest-bar-appointment")
  const crossReading = page.locator("#at-rest-bar-cross-reading")
  const positions = page.locator("#at-rest-bar-points")
  const findStatus = page.locator("#at-rest-cross-find-status")
  await bar.waitFor()
  assert.equal((await human.snapshot()).native.bar, null)
  const bad = await human.native("at-rest-native-iii", {
    action:"bar-preview", chart:"A", door:"ROOMING/02", address:[0,0]
  })
  assert.ok(bad.refusal)

  await page.locator("#at-rest-bar-u").fill("10")
  await human.press(action("bar-preview"))
  await page.locator("#at-rest-bar-refusal").getByText(/inside its finite TWO footprint/).waitFor()
  await page.locator("#at-rest-bar-u").fill("0")
  await human.press(action("bar-preview"))
  await page.locator("#at-rest-bar-reading").getByText(/PRETEND/).waitFor()
  const first = (await human.snapshot()).native.bar
  assert.equal(first.phase,"preview")
  if (wobbling) {
    assert.deepEqual(first.wobbling.five.reference, first.wobbling.five.point)
    assert.equal(first.wobbling.seventh.bridge.points.length, 5)
    await human.press(action("bar-return"))
    await page.locator("#at-rest-bar-reading").getByText(/BACK HERE/).waitFor()
    assert.equal(await action("bar-regard").count(), 0)
    assert.equal(await action("bar-find-cross").count(), 0)
    await human.press(action("bar-preview"))
    await human.press(action("bar-lock"))
    await human.press(action("bar-cross"))
    await page.locator('#at-rest-bar-points[data-cross-address="0,0"]').waitFor()
    const zero = await human.snapshot()
    assert.equal(zero.native.bar_cross.extent, 0)
    assert.deepEqual(zero.markers, [true, true])
    await human.press(action("bar-return"))
    await human.press(action("bar-release-cross"))
    await crossReading.getByText(/Cross LOCK open/).waitFor()
    await page.locator("#at-rest-bar-u").fill("0.4")
    await human.press(action("bar-preview"))
    await page.locator("#at-rest-wobbling-point").getByText(/particular FIVE/).waitFor()
    const trial = (await human.snapshot()).native
    assert.notDeepEqual(trial.bar.wobbling.five.point, trial.bar.wobbling.five.reference)
    const diagram = page.locator("#at-rest-wobbling-diagram")
    await diagram.scrollIntoViewIfNeeded()
    const area = await diagram.boundingBox()
    await page.mouse.move(area.x + area.width / 2, area.y + area.height / 2)
    await page.mouse.down()
    await page.locator("#at-rest-wobbling-contact").getByText(/Contact on/).waitFor()
    await page.mouse.up()
    await page.locator("#at-rest-wobbling-contact").getByText(/Contact lifted/).waitFor()
    assert.equal((await human.snapshot()).native.bar.phase, "preview")
    assert.equal((await human.snapshot()).native.token, null)
    await human.press(action("bar-return"))
    await page.locator("#at-rest-bar-reading").getByText(/BACK HERE/).waitFor()
    assert.deepEqual((await human.snapshot()).native.bar.exact_return, trial.bar.origin)
    assert.equal(await action("bar-regard").count(), 0)
    await page.locator("#at-rest-bar-u").fill("0.125")
    await page.locator("#at-rest-bar-v").fill("-0.1")
    await human.press(action("bar-preview"))
    await page.locator("#at-rest-bar-reading").getByText(/PRETEND/).waitFor()
  }
  await page.locator("#at-rest-bar-chart").selectOption("B")
  await human.press(action("bar-preview"))
  await page.locator("#at-rest-bar-reading").getByText(/Chart B/).waitFor()
  const reciprocal = (await human.snapshot()).native.bar
  if (wobbling) {
    assert.notDeepEqual(reciprocal.native_inverse, first.native_inverse)
    assert.notDeepEqual(reciprocal.point, reciprocal.origin)
  } else assert.deepEqual(reciprocal.native_inverse, first.point)
  assert.ok((await human.native("at-rest-native-iii", {
    action:"bar-lock", ticket:first.ticket
  })).refusal)
  assert.ok((await human.native("at-rest-native-iii", {
    action:"bar-preview", chart:"B", door:"ROOMING/01", source:"unregistered-door", address:[0,0]
  })).refusal)
  await human.press(action("bar-lock"))
  await page.locator("#at-rest-bar-reading").getByText(/your appointment/).waitFor()
  const locked = (await human.snapshot()).native
  assert.equal(locked.bar.phase, "locked")
  assert.equal(locked.token, null)
  assert.equal(locked.bar.restep_inheritance, null)
  assert.equal(locked.bar.comparison.return_course.detent, null)
  await human.press(action("bar-cross"))
  await crossReading.getByText(/Elected in Chart B/).waitFor()
  const crossed = (await human.snapshot()).native
  assert.ok(crossed.token)
  assert.deepEqual(crossed.bar_cross.point, reciprocal.point)
  assert.equal(crossed.receipt, null)
  if (wobbling) {
    const positive = action("bar-fold").and(page.locator('[data-fold-sense="1"]'))
    await human.press(positive)
    await page.locator('#at-rest-wobbling-square[data-fold="1"]').waitFor()
    const moved = (await human.snapshot()).native
    assert.notDeepEqual(moved.bar.wobbling.netting.projectioning, crossed.bar.wobbling.netting.projectioning)
    assert.deepEqual(moved.bar.wobbling.netting.stationary_aim, crossed.bar.wobbling.netting.stationary_aim)
    assert.deepEqual(moved.bar_cross.held, crossed.bar_cross.held)
    assert.equal(moved.bar_cross.datum, crossed.bar_cross.datum)
    assert.notDeepEqual(moved.bar_cross.locality.fold.image, crossed.bar_cross.locality.fold.image)
    const diagram = page.locator("#at-rest-wobbling-diagram")
    await diagram.scrollIntoViewIfNeeded()
    const area = await diagram.boundingBox()
    await page.mouse.move(area.x + area.width / 2, area.y + area.height / 2)
    await page.mouse.down()
    await page.locator("#at-rest-wobbling-contact").getByText(/Contact on/).waitFor()
    await page.mouse.up()
    await page.locator("#at-rest-wobbling-contact").getByText(/Contact lifted/).waitFor()
    assert.equal((await human.snapshot()).native.token, crossed.token)
    assert.equal((await human.snapshot()).native.bar.phase, "locked")
    await human.press(action("bar-fold").and(page.locator('[data-fold-sense="-1"]')))
    await page.locator('#at-rest-wobbling-square[data-fold="-1"]').waitFor()
    await human.press(action("bar-fold").and(page.locator('[data-fold-sense="0"]')))
    await page.locator('#at-rest-wobbling-square[data-fold="0"]').waitFor()
    assert.deepEqual((await human.snapshot()).native.bar.wobbling.square, crossed.bar.wobbling.square)
  }
  await human.press(action("bar-return"))
  await page.locator("#at-rest-bar-reading").getByText(/BACK HERE/).waitFor()
  const returned = await human.snapshot()
  assert.equal(returned.native.bar.phase, "returned")
  assert.deepEqual(returned.native.bar.exact_return, reciprocal.origin)
  assert.equal(returned.native.token, crossed.token)
  if (wobbling) {
    assert.deepEqual(returned.native.bar.wobbling.exact_return.four, crossed.bar.datum.four)
    await human.press(action("bar-regard"))
    await page.locator("#at-rest-bar-reading").getByText(/Regard held point/).waitFor()
    const same = (await human.snapshot()).native
    assert.deepEqual(same.bar.point, crossed.bar.point)
    assert.notEqual(same.bar.ticket, crossed.bar.ticket)
    assert.equal(same.bar.datum.reference, crossed.bar.datum.reference)
    assert.equal(same.token, crossed.token)
    const readStations = async chart => {
      const controls = page.locator("#at-rest-five-stations")
      const status = page.locator("#at-rest-five-stations-status")
      const click = label => human.press(controls.getByRole("button", {name:label, exact:true}))
      const prior = (await human.snapshot()).native
      await click("Start at Station 24")
      for (let n = 24; n <= 28; n++) {
        await status.getByText(new RegExp(`Station ${n}\\. Your point is still held.*Chart ${chart}`)).waitFor()
        if (n === 26) {
          await status.getByText(/[+]0.0500 EX-TENT UP. Greatest departure/).waitFor()
          const comparison = await page.locator("#at-rest-wobbling-values").textContent()
          assert.match(comparison, /Station 26 · coil sample 42\/144 · 0.06250 EX-TENT relative UP · I8/)
          assert.match(comparison, /8 subdivisions · inscription-letter-8 · bracket 0.290→0.295/)
          assert.match(comparison, /N18 · common leading CENTER error/)
        }
        if (n < 28) await click("Next Station")
      }
      await status.getByText(/mounted receiver/).waitFor()
      await click("Read back from Station 28")
      for (let n = 28; n >= 24; n--) {
        await status.getByText(new RegExp(`Station ${n}\\. Your point is still held.*Chart ${chart}`)).waitFor()
        if (n > 24) await click("Previous Station")
      }
      const restored = (await human.snapshot()).native
      assert.deepEqual(restored.bar, prior.bar)
      assert.deepEqual(restored.bar_cross, prior.bar_cross)
      assert.equal(restored.token, prior.token)
    }
    if (fiveStations) await readStations("B")
    await page.locator("#at-rest-bar-chart").selectOption("A")
    await human.press(action("bar-chart"))
    await page.locator("#at-rest-bar-reading").getByText(/Chart A/).waitFor()
    if (fiveStations) await readStations("A")
    const signedA = (await human.snapshot()).native
    assert.deepEqual(signedA.bar.native_point, crossed.bar.native_point)
    assert.ok(signedA.bar.native_inverse.every((value, i) => Math.abs(value - crossed.bar.native_point[i]) < 1e-9))
    assert.deepEqual(signedA.bar.point, signedA.bar_cross.point)
    assert.equal(signedA.bar_cross.datum, signedA.bar.datum.reference)
    await crossReading.getByText(/Elected in Chart B.*Chart A comparison/).waitFor()
    assert.ok(signedA.bar.wobbling.seventh.groundward_feet.every(foot => foot.rim_margin < 0))
    assert.deepEqual(signedA.bar.wobbling.netting.offset_from_one.segment_hits, [])
    await page.locator("#at-rest-bar-chart").selectOption("B")
    await human.press(action("bar-chart"))
    await page.locator("#at-rest-bar-reading").getByText(/Chart B/).waitFor()
    assert.deepEqual((await human.snapshot()).native.bar.point, crossed.bar.point)
  }
  assert.equal(returned.standing.turn, 0)
  if (wobbling) {
    assert.deepEqual(returned.markers, [true, true])
    await page.locator("#at-rest-bar-chart").selectOption("A")
    await page.locator("#at-rest-bar-u").fill("0.25")
    await page.locator("#at-rest-bar-v").fill("-0.125")
    await human.press(action("bar-preview"))
    await page.locator('#at-rest-bar-points[data-regard-address="0.25,-0.125"][data-cross-address="0.125,-0.1"][data-cross-chart="B"]').waitFor()
    await crossReading.getByText(/Elected in Chart B.*Chart A comparison/).waitFor()
    const firstTrial = await human.snapshot()
    if (motorCards) {
      await readPurchaseCards(firstTrial.native.bar_cross, "separate")
      assert.ok((await human.native("at-rest-native-iii", {
        action:"bar-find-cross", ticket:firstTrial.native.bar.ticket
      })).refusal)
      assert.deepEqual((await human.snapshot()).native.bar_cross, firstTrial.native.bar_cross)
      // The native Pocketing scales Across/Along by 2/3 and stores six decimal places.
      // These finite input ordinates preserve the exact 7/23 slope.
      for (const [along, across, expected] of [[0.23, -0.105, "bisector"], [0.25, -0.225, "past"], [0.25, -0.125, null]]) {
        const ticket = (await human.snapshot()).native.bar.ticket
        await page.locator("#at-rest-bar-u").fill(String(along))
        await page.locator("#at-rest-bar-v").fill(String(across))
        await human.press(action("bar-preview"))
        await page.waitForFunction(previous => {
          const node = document.querySelector("#at-rest-hook")
          return window.liveSocket.owner(node).getHook(node).appliance.context.native_iii.bar?.ticket !== previous
        }, ticket)
        if (expected) await readPurchaseCards(firstTrial.native.bar_cross, expected)
      }
    }
    const trialA = await human.snapshot()
    if (fiveStations) {
      const ledge = page.locator("#at-rest-groundward-ledge")
      const button = name => ledge.locator(`[data-ledge-action="${name}"]`)
      const status = ledge.locator("[data-ledge-status]")
      const field = name => ledge.locator(`[name="ledge-${name}"]`)
      const notes = key => ledge.locator(`[data-ledge-${key}]`)
      const press = name => human.press(button(name))
      await human.reveal(ledge, button("accept"))
      await press("accept")
      await status.getByText(/100 mm from the fixed Monitor and 100 mm/).waitFor()
      await press("advance")
      await status.getByText(/90 mm from the fixed Monitor and 90 mm/).waitFor()
      await press("level")
      await press("draw")
      await status.getByText(/100 mm from the fixed Monitor and 90 mm/).waitFor()
      await press("advance")
      await status.getByText(/90 mm from the fixed Monitor and 80 mm/).waitFor()
      await press("push")
      await status.getByText(/90 mm from the fixed Monitor and 100 mm/).waitFor()
      await press("zero")
      await status.getByText(/90 mm from the fixed Monitor and 90 mm/).waitFor()

      const cases = ledge.locator("details").filter({has:page.getByText("Aim and visibility checks",{exact:true})})
      await human.reveal(cases, button("tip"))
      await press("tip")
      await notes("receiving").getByText(/Current aim \(0, 8.7489, 0\)/).waitFor()
      await press("hidden-rise")
      await notes("groundward").getByText(/center \(0, -30, 100\).*height \+40/).waitFor()
      await notes("receiving").getByText(/Current aim \(0, 0, 0\)/).waitFor()
      for (const [mode, phrase] of [
        ["parallel", /Ray parallel/], ["backward", /behind the pointing ray/], ["miss", /misses the finite Monitor/]
      ]) {
        await press(mode)
        await notes("receiving").getByText(phrase).waitFor()
        await notes("receiving").getByText(/Current aim unavailable.*original ring \(0, 0, 0\)/).waitFor()
      }
      await press("level")
      await press("tip")
      await field("across").fill("10")
      await press("trial")
      await notes("receiving").getByText(/Comparison copy \(10, 8.7489, 0\)/).waitFor()
      await field("up").fill("6")
      await field("out").fill("9")
      await field("across").fill("14")
      await press("draw")
      for (const [lock, residual] of [["up", "(0, 6, 0)"], ["out", "(0, 0, 9)"], ["across", "(4, 0, 0)"]]) {
        await notes("lock").selectOption(lock)
        assert.ok((await notes("receiving").textContent()).includes(`response ${residual} mm`))
        if (lock === "out") assert.ok((await status.textContent()).includes("drew the copy 0 mm"))
      }
      await notes("lock").selectOption("")
      await press("record")
      await notes("record-status").getByText(/Recorded synthetic observation 1 at Station 24/).waitFor()
      const frozen = await notes("receiving").textContent()
      await press("occlude")
      await status.getByText(/occlusion.*point is still held.*Last synthetic reading/).waitFor()
      assert.equal(await field("out").isDisabled(), true)
      assert.equal(await notes("receiving").textContent(), frozen)
      await press("resume")
      await press("permission-loss")
      await status.getByText(/loss of camera permission/).waitFor()
      await press("resume")

      const nextStation = page.locator("#at-rest-five-stations").getByRole("button", {name:"Next Station", exact:true})
      await human.press(nextStation)
      await notes("context").getByText(/Station 25.*Fold 0°/).waitFor()
      assert.equal(await field("out").inputValue(), "9")
      assert.equal(await field("slide").inputValue(), "10")
      const ledgeBeforeFold = await notes("receiving").textContent()
      let fold = trialA.native.bar_cross.locality.fold
      for (const sense of [1, 0, -1, 0]) {
        await human.press(action("bar-fold").and(page.locator(`[data-fold-sense="${sense}"]`)))
        await page.locator(`#at-rest-wobbling-square[data-fold="${sense}"]`).waitFor()
        const changed = (await human.snapshot()).native
        assert.equal(changed.token, trialA.native.token)
        assert.equal(changed.bar.ticket, trialA.native.bar.ticket)
        assert.deepEqual(changed.bar_cross.held, trialA.native.bar_cross.held)
        assert.notDeepEqual(changed.bar_cross.locality.fold.image, changed.bar.wobbling.square.particular)
        assert.notDeepEqual(changed.bar_cross.locality.fold.image, fold.image)
        await notes("context").getByText(/Station 25/).waitFor()
        assert.equal(await field("out").inputValue(), "9")
        if (sense === 0) assert.equal(await notes("receiving").textContent(), ledgeBeforeFold)
        else assert.notEqual(await notes("receiving").textContent(), ledgeBeforeFold)
        fold = changed.bar_cross.locality.fold
      }
      assert.deepEqual(fold, trialA.native.bar_cross.locality.fold)
      await press("end")
      await status.getByText(/Observation ended.*Your chosen point is still held/).waitFor()
      await press("return")
      await status.getByText(/100 mm from the fixed Monitor and 100 mm/).waitFor()
      const afterObservation = await human.snapshot()
      assert.deepEqual(afterObservation.native.bar, trialA.native.bar)
      assert.deepEqual(afterObservation.native.bar_cross, trialA.native.bar_cross)
      assert.equal(afterObservation.native.token, trialA.native.token)
      assert.equal(afterObservation.standing.turn,0)
    }
    assert.deepEqual(trialA.markers, [true, true])
    assert.equal(trialA.native.token, crossed.token)
    assert.deepEqual(trialA.native.bar_cross.held, crossed.bar_cross.held)
    assert.notDeepEqual(trialA.native.bar.point, trialA.native.bar_cross.point)
    assert.ok(Math.abs(Math.hypot(...trialA.native.bar.wobbling.five.offset) - 0.079056941504) < 1e-9)
    await page.locator("#at-rest-bar-u").fill("10")
    await human.press(action("bar-preview"))
    await page.locator("#at-rest-bar-refusal").getByText(/inside its finite TWO footprint/).waitFor()
    assert.deepEqual((await human.snapshot()).native.bar_cross, trialA.native.bar_cross)
    assert.equal(await positions.getAttribute("data-regard-address"), "0.25,-0.125")
    await human.press(action("bar-return"))
    await page.locator('#at-rest-bar-points[data-regard-address="0,0"][data-cross-address="0.125,-0.1"]').waitFor()
    const beforeFind = (await human.snapshot()).native
    await human.press(action("bar-find-cross"))
    await findStatus.getByText(/Cross centered.*Bar stays/).waitFor()
    const found = (await human.snapshot()).native
    assert.deepEqual(found.bar, beforeFind.bar)
    assert.deepEqual(found.bar_cross, beforeFind.bar_cross)
    assert.equal(found.token, crossed.token)
    assert.equal(await positions.getAttribute("data-regard-address"), "0,0")
    await human.press(action("bar-return-find"))
    await human.press(action("bar-reclasp"))
    await findStatus.getByText(/PRETEND RE-CLASP/).waitFor()
    assert.deepEqual((await human.snapshot()).native.bar_cross, beforeFind.bar_cross)
    await human.press(action("bar-resume-cross"))
    await page.locator('#at-rest-bar-points[data-regard-address="0.125,-0.1"][data-cross-address="0.125,-0.1"]').waitFor()
    const recovered = await human.snapshot()
    assert.deepEqual(recovered.native.bar.point, recovered.native.bar_cross.point)
    assert.deepEqual(recovered.native.bar_cross.held, crossed.bar_cross.held)
    await human.press(action("bar-release-cross"))
    await crossReading.getByText(/Cross LOCK open/).waitFor()
    const opened = await human.snapshot()
    assert.equal(opened.native.token, null)
    assert.deepEqual(opened.markers, [true, false])
    assert.deepEqual(opened.native.bar.native_point, crossed.bar.native_point)
    assert.deepEqual(opened.native.first_touch, seated.native.first_touch)
    if (motorOffices) {
      const card = name => page.locator(`#ninth-course-${name}`)
      await human.press(card("open"))
      await card("card").selectOption("2")
      await card("held-door-status").getByText(/You released the Door ONE Cross/).waitFor()
      await human.press(card("return"))
      await card("sign").waitFor({state:"hidden"})
      assert.equal((await human.snapshot()).native.token,null)
    }

    // Elect A-first and recover the same Cross in B.
    const previousTicket = opened.native.bar.ticket
    await page.locator("#at-rest-bar-chart").selectOption("A")
    await page.locator("#at-rest-bar-u").fill(motorCards ? "0.125" : "0.25")
    await page.locator("#at-rest-bar-v").fill(motorCards ? "-0.10" : "-0.125")
    await human.press(action("bar-preview"))
    const address = motorCards ? "0.125,-0.1" : "0.25,-0.125"
    await page.locator(`#at-rest-bar-points[data-regard-address="${address}"]`).waitFor()
    await page.waitForFunction(previous => {
      const node = document.querySelector("#at-rest-hook")
      const bar = window.liveSocket.owner(node).getHook(node).appliance.context.native_iii.bar
      return bar?.ticket !== previous && bar?.chart === "A"
    }, previousTicket)
    await human.press(action("bar-lock"))
    await human.press(action("bar-cross"))
    await crossReading.getByText(/Elected in Chart A/).waitFor()
    await human.press(action("bar-return"))
    await page.locator("#at-rest-bar-chart").selectOption("B")
    await human.press(action("bar-chart"))
    await crossReading.getByText(/Elected in Chart A.*Chart B comparison/).waitFor()
    if (motorCards) await readPurchaseCards((await human.snapshot()).native.bar_cross)
    assert.deepEqual((await human.snapshot()).markers, [true, true])
    await page.locator("#at-rest-wobbling-reststanding").getByText(/no qualified RE-STANDING/).waitFor()
    // Keep this Cross through reload to witness exactly what reopens.
  } else await human.press(action("unlock"))
  if (wobbling) {
    const calibration = page.locator("#at-rest-ring-calibration")
    await human.press(calibration.locator(":scope > summary"))
    for (const [name, value] of Object.entries({
      "ring-worn-x":"20", "ring-worn-y":"20.02", "ring-method":"Synthetic ruler inputs",
      "ring-worn-u":"0.02", "ring-ref-x":"24", "ring-ref-y":"25", "ring-ref-u":"0.03", "ring-tolerance":"0.2"
    })) await calibration.locator(`[name="${name}"]`).fill(value)
    await human.press(calibration.locator("[data-ring-draw]"))
    const target = calibration.locator("[data-ring-target]")
    await target.waitFor()
    const bounds = await target.boundingBox()
    assert.ok(Math.abs(bounds.width - 80.04) < 0.05)
    assert.ok(Math.abs(bounds.height - 76.8384) < 0.05)
    for (const [name, value] of Object.entries({
      "ring-display-x1":"20", "ring-display-x2":"20.03", "ring-display-y1":"20",
      "ring-display-y2":"20.02", "ring-display-u":"0.04"
    })) await calibration.locator(`[name="${name}"]`).fill(value)
    await human.press(calibration.locator("[data-ring-verify]"))
    await calibration.locator("[data-ring-status]").getByText(/Match within.*Synthetic ruler inputs/).waitFor()
    await page.setViewportSize({width:390, height:840})
    await target.waitFor({state:"hidden"})
    await calibration.locator("[data-ring-status]").getByText(/Measure the two display references again/).waitFor()
    await positions.scrollIntoViewIfNeeded()
    assert.ok((await positions.boundingBox()).width <= 390)
    assert.deepEqual((await human.snapshot()).markers, [true, true])
  }
  await page.reload()
  await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
  const reopened = await human.snapshot()
  assert.equal(reopened.native.bar, null)
  assert.equal(reopened.native.bar_cross, null)
  assert.equal(reopened.native.token, null)
  assert.deepEqual(reopened.native.first_touch, seated.native.first_touch)
  if (wobbling) {
    await human.reveal(page.locator("#at-rest-things"), door)
    await human.press(door)
    await human.reveal(controls, action("bar-preview"))
    await page.locator("#at-rest-bar-reading").getByText(/no Bar election.*FIRST TOUCH keeps both HALFs/).waitFor()
    await crossReading.getByText(/Cross LOCK open/).waitFor()
  }
  await human.ctx.close()
  if (headViewport) assert.equal(viewportReturns.length, 4)
  return {door:first.door, charts:["A","B"], turn:0, explicitLock:true, distinctCross:true, exactReturn:true,
    reentry:true, galleryPressControls:true, waistbandPress:true, wobbling, heldBesidePreview:wobbling, commonSquare:wobbling, fiveStations, threeSquares:fiveStations, motorCards, motorOffices, viewportReturns}
}

async function checkHailing(pair) {
  const side = pair.chart
  const pupil = await enter(pair.pupil, side === "B" ? "touch" : "keyboard")
  await pupil.part("harbor-chart").selectOption(side)
  await pupil.fill(pair.invitation)
  await pupil.act("metadata", /Private Regard/)
  const invite = {invitation:pair.invitation}
  const recipientBefore = await pupil.snapshot()
  const before = await pupil.send({action:"metadata", ...invite})
  assert.equal(before.receipt,null)
  const preview = before.review.projected_hailing
  assert.ok((await pupil.send({action:"stage-center", ...invite, chart:side,
    registration:preview.registration, center:preview.charts[side].own_two})).refusal)
  if (fiveStations) {
    const withheld = await pupil.snapshot()
    assert.equal(withheld.standing.turn, recipientBefore.standing.turn)
    assert.deepEqual(withheld.restep?.acquired, recipientBefore.restep?.acquired)
  }
  await pupil.act("metadata", /Private Regard/)
  await pupil.act("receive-hailing", /Receipt of Hailing/)
  const {receipt} = await pupil.send({action:"metadata", ...invite})
  assert.equal(receipt.cob_recognition.registration, receipt.registration)
  assert.equal(receipt.cob_recognition.numeral_zero_confirmation, null)
  assert.equal(receipt.cob_recognition.numeral_one_confirmation, null)
  for (const chart of ["A","B"]) {
    const read = receipt.cob_recognition.charts[chart]
    assert.deepEqual(read.screen, read.return)
    assert.deepEqual(read.own, receipt.projected_hailing.charts[chart].own_two)
    assert.deepEqual(read.screen,preview.charts[chart].receiving_screen)
  }

  const stage = chart => pupil.send({action:"stage-center", ...invite, chart,
    registration:receipt.registration, center:receipt.projected_hailing.charts[chart].own_two})
  const firstStage = await stage(side)
  assert.ok(firstStage.stage, firstStage.refusal)
  if (lessons) {
    const read = fields => pupil.native("at-rest-incoming-five", {
      action:"lesson-read", reference:firstStage.center_clip, chart:side, ...fields
    })
    assert.match((await read()).lesson_refusal ?? "", /retained matching pathway/)
    assert.ok((await read({chart:side === "A" ? "B" : "A"})).refusal)
    const received = await pupil.native("at-rest-situation-pathway", {action:"receive", invitation:pair.pathway})
    assert.ok(received.received?.id, received.refusal)
  }
  const conjoint = pupil.page.locator("#at-rest-conjoint")
  const wall = conjoint.locator("[data-seated-wall]")
  if (await conjoint.getAttribute("open") === null) await pupil.press(conjoint.locator(":scope > summary"))
  await pupil.page.waitForFunction(() => {
    const node = document.querySelector("#at-rest-hook")
    return Boolean(node && window.liveSocket.owner(node).getHook(node).appliance.conjointRegard.measurement?.local_opening)
  })
  if (await wall.getAttribute("open") === null) await pupil.press(wall.locator(":scope > summary"))
  await pupil.press(wall.locator("[data-wall-elect]"))
  await pupil.page.locator("#at-rest-conjoint:not([open])").waitFor()

  const five = (action, chart, reference) => pupil.native("at-rest-incoming-five", {action,chart,reference})
  const authoredCards = process.env.PSM_CR290_AUTHORED === "1"
  const card = name => pupil.page.locator(`#ninth-course-${name}`)
  const readReceivedCard = async (ordinal, present) => {
    await card("card").selectOption(String(ordinal))
    await pupil.page.waitForFunction(({ordinal,present}) => {
      const read = JSON.parse(document.getElementById("ninth-course").dataset.reading || "null")
      return read?.ordinal === ordinal && Object.hasOwn(read,"door_received") && Boolean(read.door_received) === present
    }, {ordinal,present})
    return JSON.parse(await pupil.page.locator("[data-ninth-course]").getAttribute("data-reading"))
  }
  const charts = [side, side === "A" ? "B" : "A", side]
  let selected
  for (const chart of charts) {
    const signed = await stage(chart)
    assert.ok(signed.center_clip,signed.refusal)
    const reply = await five(selected ? "read-five" : "elect-five",chart,signed.center_clip)
    assert.ok(reply.ordinary_five,reply.refusal)
    const course = reply.ordinary_five
    selected ??= course.receipt
    assert.equal(course.receipt, selected)
    assert.equal(course.receiving_turn, 0)
    const placement = course.purchase_section.engaging_menting.authored_placement
    assert.equal(placement.material_datum.chart,chart)
    assert.equal(placement.material_datum.reference,pair.original.datum)
    assert.equal(placement.authored_occurrence.identity,pair.original.mark.identity)
    if (motorCards) {
      assert.equal(course.door_join.first_missing, "held_door_cross")
      assert.equal(course.door_join.source.mark.identity, pair.original.mark.identity)
      assert.equal(course.door_join.fifth_point, null)
    }
    assert.deepEqual((await five("return-five",chart,signed.center_clip)).returned, course.retained_four)
  }
  const other = side === "A" ? "B" : "A"
  if (toeReading) {
    await pupil.open()
    const beforeToe = await pupil.snapshot()
    const signedKeys = []
    for (const chart of [side, other, side]) {
      await pupil.part("harbor-chart").selectOption(chart)
      await pupil.fill(pair.invitation)
      await pupil.act("metadata", /Receipt of Hailing/)
      await pupil.act("stage-center", /Staged toward my TWO CENTER/)
      await pupil.press(pupil.part("ex-center-regard"))
      const reading = pupil.part("ex-center-reading")
      await reading.getByText(/same placed CENTER difference 0\.000000000 EX-TENT/).waitFor()
      const account = await reading.textContent()
      const rows = account.split("\n").filter(line => line.startsWith("N18 carrier "))
      assert.equal(rows.length,3)
      assert.ok(rows.some(line => line.includes("curved_civic") && line.includes("curved civic source")))
      assert.ok(rows.some(line => line.includes("transported_coil") && line.includes("4 subdivisions")))
      assert.ok(rows.some(line => line.includes("transported_bunting_cage") && line.includes("8 subdivisions")))
      assert.match(account,/separation 0\.022277572 EX-TENT/)
      assert.match(account,/Authorized attachment held/)
      signedKeys.push(rows.map(line => line.split(" · revision ")[0]))
      await pupil.press(pupil.part("ex-center-return"))
      await pupil.part("ex-center-status").getByText(/Returned to the same accepted CENTER/).waitFor()
    }
    assert.deepEqual(signedKeys[0],signedKeys[1])
    assert.deepEqual(signedKeys[0],signedKeys[2])
    const final = await pupil.snapshot()
    assert.equal(final.standing.turn,beforeToe.standing.turn)
    assert.deepEqual(final.restep?.acquired,beforeToe.restep?.acquired)
    await pupil.ctx.close()
    return {supplier:pair.supplier, charts, turn:0, toeGap:0.022277572, exactReturn:true, signedKeys}
  }
  if (motorCards) {
    const door = pupil.page.locator('[id="at-rest-choice-ROOMING/01"]')
    await pupil.reveal(pupil.page.locator("#at-rest-things"), door)
    await pupil.press(door)
    await pupil.page.locator('#at-rest-aperture[data-selected="ROOMING/01"]').waitFor()
    const preview = await pupil.native("at-rest-native-iii", {
      action:"bar-preview", door:"ROOMING/01", chart:side, address:[0.125,-0.1]
    })
    const ticket = preview.context?.native_iii?.bar?.ticket
    assert.ok(ticket, preview.refusal)
    const locked = await pupil.native("at-rest-native-iii", {action:"bar-lock",ticket})
    assert.equal(locked.context?.native_iii?.bar?.phase,"locked",locked.refusal)
    const crossed = await pupil.native("at-rest-native-iii", {action:"bar-cross",ticket})
    const held = crossed.context?.native_iii?.bar_cross
    assert.ok(held, crossed.refusal)
    const confirmation = await pupil.native("at-rest-native-iii", {
      action:"confirm", token:crossed.context.native_iii.token, face:"A"
    })
    assert.match(confirmation.refusal ?? "",/confirmed Seat.*for Regarding/)
    await pupil.open()
    for (const chart of [side, other]) {
      const current = await stage(chart)
      assert.ok(current.center_clip,current.refusal)
      const reply = await five("read-five",chart,current.center_clip)
      assert.equal(reply.ordinary_five?.receipt,selected,reply.refusal)
      const join = reply.ordinary_five.door_join
      assert.equal(join.held.datum,held.datum)
      assert.equal(join.seat_occasion,held.occasion)
      assert.equal(join.source.mark.identity,pair.original.mark.identity)
      assert.equal(join.first_missing,"authorized_same_occurrence_door_receiving_mate")
      assert.equal(join.fifth_point,null)
      assert.equal(join.placement.source.datum,pair.original.datum)
      assert.equal(join.placement.receiver.door,"ROOMING/01")
      assert.equal(join.placement.receiver.datum,held.datum)
      assert.deepEqual(join.placement.forward.point, join.source.point)
      assert.ok(join.placement.inverse.residual < 1e-9)
      assert.equal(join.placement.mounted_transform, null)
      if (authoredCards) {
        await pupil.press(card("open"))
        for (const ordinal of [2,5]) {
          const entry = await readReceivedCard(ordinal,true)
          assert.equal(entry.door_received.original.mark.identity,pair.original.mark.identity)
          assert.equal(entry.door_received.original.datum,pair.original.datum)
          assert.equal(entry.door_received.source_chart,chart)
          assert.equal(entry.door_received.receiving_five,selected)
          assert.equal(entry.door_received.seat_matches,true)
          assert.equal(entry.door_received.first_missing,"authorized_same_occurrence_door_receiving_mate")
          assert.equal(entry.door_received.fifth_point,null)
          // Card readback passes through a DOM JSON attribute. Its serializer
          // represents signed zero as 0 without changing the ordered frame.
          assert.deepEqual(entry.door_received.placement,JSON.parse(JSON.stringify(join.placement)))
          if (process.env.PSM_CR292_LINE === "1") {
            const original = entry.door_received.original
            assert.equal(original.term, reply.ordinary_five.purchase_section.engaging_menting.source.term)
            assert.ok(original.section)
            assert.match(await card("door-received-frame").textContent(), new RegExp(original.datum))
            assert.ok(original.residual < 1e-9)
          }
          await pupil.press(card("reciprocal"))
          await pupil.page.waitForFunction(from => {
            const read = JSON.parse(document.getElementById("ninth-course").dataset.reading || "null")
            return read?.door_received && read.chart !== from
          }, entry.chart)
          const reciprocal = JSON.parse(await pupil.page.locator("[data-ninth-course]").getAttribute("data-reading"))
          assert.ok(Math.hypot(...reciprocal.door_received.original.inverse.map((coordinate,i) =>
            coordinate - entry.door_received.original.inverse[i])) < 1e-9)
          assert.ok(reciprocal.door_received.original.residual < 1e-9)
          assert.equal(reciprocal.held_door.datum,held.datum)
        }
        const summary = card("door-received").locator(":scope > summary")
        if (await card("door-received").getAttribute("open") === null) await pupil.press(summary)
        await card("door-received-status").getByText(/verified mark.*reads in the ordered Door frame/).waitFor()
        await pupil.press(card("return"))
      }
    }
  }
  await pupil.page.reload()
  await pupil.open()
  if (process.env.PSM_CR291_CLOSURE === "1") {
    const before = await pupil.snapshot()
    await pupil.press(pupil.control("ask"))
    await pupil.part("purchasing-open").waitFor()
    await pupil.press(pupil.part("purchasing-open"))
    const closure = pupil.part("purchasing-closure")
    await closure.waitFor()
    await pupil.press(closure.locator(":scope > summary"))
    const detail = pupil.part("purchasing-closure-reading")
    await detail.getByText(/YT TOWARD YT TOWARD HERE.*registered SIX comparison/).waitFor()
    for (const chart of [side, side === "A" ? "B" : "A", side]) {
      await pupil.part("purchasing-chart").selectOption(chart)
      assert.match(await detail.textContent(), new RegExp(`Chart ${chart}.*[.]39 saved comparison point.*[.]38 proposed point`))
      assert.match(await detail.textContent(), /final .01 EX-TENT is available.*TURN ZERO/)
      assert.match(await detail.textContent(), /held pending a signed Door receiving transform and inverse/)
      assert.notEqual(await pupil.part("purchasing-closure-screen").getAttribute("data-point"), "null")
    }
    assert.match(await pupil.part("purchasing-reading").textContent(), /COB OUT 0[.]01 EX-TENT/)
    if (process.env.PSM_CR292_LINE === "1") {
      const line = pupil.part("emerging-line")
      await line.waitFor()
      await pupil.press(line.locator(":scope > summary"))
      const read = pupil.part("emerging-reading")
      const status = pupil.part("emerging-status")
      await status.getByText(/I8 · View/).waitFor()
      for (const chart of [side, side === "A" ? "B" : "A", side]) {
        await pupil.part("purchasing-chart").selectOption(chart)
        for (const ordinal of ["8", "11", "16", "23", "13", "18"]) {
          await pupil.part("emerging-letter").selectOption(ordinal)
          for (const divisions of ["2", "4", "8"]) {
            await pupil.part("emerging-divisions").selectOption(divisions)
            assert.match(await status.textContent(), new RegExp(`${ordinal} · View ${chart} · ${divisions} subdivisions`))
            assert.match(await read.textContent(), /normalized interval.*developed.*EX-TENTS/)
            assert.match(await read.textContent(), /Ordered face.*Leading Toe.*Trailing Toe/s)
            assert.match(await read.textContent(), /common 26.*COB OUT 0[.]01.*COB OUT 0[.]02/s)
          }
        }
      }
      await pupil.part("emerging-a").fill("1.2300000000001")
      await pupil.part("emerging-b").fill("1.2300000000001")
      assert.match(await pupil.part("emerging-precision").textContent(),
        /1[.]2300000000001.*swapped distance 0/)
      await pupil.part("emerging-b").fill("1.2300000000002")
      assert.match(await pupil.part("emerging-precision").textContent(),
        /1[.]2300000000002.*swapped distance [0-9.]+e-13/)
      await pupil.press(line.locator(":scope > summary"))
    }
    const after = await pupil.snapshot()
    assert.deepEqual(after.standing, before.standing)
    assert.deepEqual(after.native, before.native)
    assert.deepEqual(after.restep, before.restep)
    await pupil.press(closure.locator(":scope > summary"))
  }
  const restored = await stage(other)
  assert.equal((await five("read-five",other,restored.center_clip)).ordinary_five?.receipt, selected)
  if (authoredCards) {
    await pupil.press(card("open"))
    const reopened = await readReceivedCard(2,true)
    assert.equal(reopened.door_received.first_missing,"held_door_cross")
    assert.equal(reopened.door_received.placement,null)
    assert.equal(reopened.door_received.original.datum,pair.original.datum)
    await pupil.press(card("return"))
  }
  const teacher = await enter(pair.teacher,"pointer")
  if (lessons) {
    const outcome = () => teacher.send({action:"outcome", outgoing:pair.outgoing})
    assert.equal((await outcome()).elected_lesson_result, null)
    const fromPupil = pupil.part("ex-lesson")
    const lessonStatus = pupil.part("ex-lesson-status")
    const established = pupil.part("ex-lesson-private")
    const click = action => pupil.press(established.locator(`[data-lesson-decision="${action}"]:enabled`))
    const focused = action => pupil.page.waitForFunction(action =>
      document.activeElement.dataset.lessonDecision === action, action)
    const revealLesson = async chart => {
      await pupil.part("harbor-chart").selectOption(chart)
      await pupil.fill(pair.invitation)
      await pupil.act("metadata", /Receipt of Hailing/)
      await pupil.act("stage-center", /Staged toward my TWO CENTER/)
      await pupil.reveal(fromPupil, pupil.part("ex-lesson-read"))
      await pupil.press(pupil.part("ex-lesson-read"))
      await established.waitFor()
    }
    await revealLesson(side)
    await lessonStatus.getByText(/No encounter has been recorded/).waitFor()
    await click("start")
    await lessonStatus.getByText(/No comparison visit/).waitFor()
    await click("continue")
    await lessonStatus.getByText(/You reached ‘C follows B’/).waitFor()
    await click("start")
    await click("help")
    await lessonStatus.getByText(/asked for the comparison/).waitFor()
    if (motorOffices) await focused("enter")
    await click("enter")
    await click("resume")
    await click("continue")
    await lessonStatus.getByText(/came back to that mark.*You reached ‘C follows B’/).waitFor()
    await click("start")
    await click("help")
    await click("decline")
    await click("continue")
    await lessonStatus.getByText(/You declined the comparison.*You reached ‘C follows B’/).waitFor()
    await click("start")
    await click("help")
    await click("decline")
    await lessonStatus.getByText(/You declined the comparison/).waitFor()
    await click("help")
    await click("enter")
    await lessonStatus.getByText(/opened the comparison/).waitFor()
    await click("resume")
    await lessonStatus.getByText(/came back to that mark/).waitFor()
    await click("continue")
    await lessonStatus.getByText(/You reached ‘C follows B’/).waitFor()
    const expected = [
      "A precedes B → C follows B",
      "A precedes B → Requested comparison → Entered comparison → Returned to A precedes B → C follows B",
      "A precedes B → Requested comparison → Declined comparison → C follows B",
      "A precedes B → Requested comparison → Declined comparison → Requested comparison → Entered comparison → Returned to A precedes B → C follows B"
    ]
    if (motorOffices) {
      await click("start")
      await click("help")
      await focused("enter")
      await click("cancel")
      await focused("help")
      await click("continue")
      expected.push("A precedes B → Requested comparison → Cancelled help → C follows B")
      await lessonStatus.getByText(/You reached ‘C follows B’/).waitFor()
    }
    const routes = await pupil.part("ex-lesson-routes").locator("li").allTextContents()
    assert.deepEqual(routes, expected)
    assert.equal((await outcome()).elected_lesson_result, null)
    await pupil.page.reload()
    await pupil.open()
    await revealLesson(other)
    await lessonStatus.getByText(motorOffices ? /You reached ‘C follows B’/ : /came back to that mark/).waitFor()
    assert.deepEqual(await pupil.part("ex-lesson-routes").locator("li").allTextContents(),routes)
    assert.equal((await pupil.snapshot()).standing.turn,recipientBefore.standing.turn)
    const currentStage = await stage(other)
    const packet = {reference:currentStage.center_clip,chart:other}
    const current = await pupil.native("at-rest-incoming-five", {action:"lesson-read", ...packet})
    assert.ok(current.lesson, JSON.stringify(current))
    assert.equal(current.lesson.receiving.five,selected)
    assert.equal(current.lesson.receiving.turn,0)
    const wrong = await pupil.native("at-rest-incoming-five", {action:"lesson-act", ...packet,
      lesson:{decision:"start", revision:current.lesson.revision, condition:"substituted"} })
    assert.equal(wrong.lesson_refusal,"stale_lesson_decision")
    const stale = await pupil.native("at-rest-incoming-five", {action:"lesson-act", ...packet,
      lesson:{decision:"start", revision:0, condition:current.lesson.condition} })
    assert.equal(stale.lesson_refusal,"stale_lesson_decision")
    assert.equal(stale.lesson.revision,current.lesson.revision)
    const foreign = await teacher.native("at-rest-incoming-five", {action:"lesson-read", ...packet})
    assert.ok(foreign.refusal)

    await revealLesson(other)
    await pupil.part("ex-lesson-answer").selectOption("I placed A before B.")
    await pupil.press(pupil.part("ex-lesson-furnish"))
    await lessonStatus.getByText(/You elected to furnish/).waitFor()
    const furnished = await outcome()
    assert.deepEqual(Object.keys(furnished.elected_lesson_result).sort(),["condition_revision","text"])
    assert.equal(furnished.elected_lesson_result.text,"I placed A before B.")
    const teacherPacket = JSON.stringify(furnished)
    assert.doesNotMatch(teacherPacket,/Requested comparison|Declined comparison|mark_identity|resumed_at|courses/)
    assert.equal(await pupil.part("ex-lesson-furnish").isDisabled(),true)
  }
  const withdrawalCard = cardTwoWithdrawal ? 2 : 5
  let openCard, timeOrigin, withdrawalMs
  if (authoredCards) {
    await pupil.press(card("open"))
    openCard = await readReceivedCard(withdrawalCard,true)
    assert.equal(openCard.door_received.original.datum,pair.original.datum)
    assert.equal(openCard.door_received.original.mark.identity,pair.original.mark.identity)
    timeOrigin = await pupil.page.evaluate(() => performance.timeOrigin)
  }
  const withdrawalStart = performance.now()
  assert.equal((await teacher.send({action:"withdraw", outgoing:pair.outgoing})).withdrawn, true)
  if (authoredCards) {
    await card("door-received").waitFor({state:"hidden"})
    withdrawalMs = Math.round(performance.now() - withdrawalStart)
    assert.equal(await card("door-received-frame").textContent(),"")
    assert.equal(await card("card").inputValue(),String(withdrawalCard))
    assert.equal(await pupil.page.evaluate(() => performance.timeOrigin),timeOrigin)
    const refreshed = JSON.parse(await pupil.page.locator("[data-ninth-course]").getAttribute("data-reading"))
    assert.deepEqual(refreshed,{...openCard, door_received:null})
    if (cardTwoWithdrawal) {
      assert.match(await card("status").textContent(), /authorization ended.*Card remains open/)
    }
    assert.equal((await readReceivedCard(5,false)).door_received,null)
    await pupil.press(card("return"))
  }
  assert.ok((await five("read-five",other,restored.center_clip)).refusal)
  assert.ok((await stage(other)).refusal)
  if (lessons) {
    if (authoredCards) {
      await pupil.part("ex-status").getByText(/incoming authority is no longer current/).waitFor()
    } else if (await pupil.part("ex-lesson-read").isVisible()) {
      await pupil.press(pupil.part("ex-lesson-read"))
      await pupil.part("ex-lesson-status").getByText(/Recover this owner's current grant/).waitFor()
    }
    await pupil.part("ex-lesson-private").waitFor({state:"hidden"})
  }
  if (fiveStations) {
    const withdrawn = await pupil.snapshot()
    assert.equal(withdrawn.standing.turn, recipientBefore.standing.turn)
    assert.deepEqual(withdrawn.restep?.acquired, recipientBefore.restep?.acquired)
  }
  await teacher.ctx.close()
  await pupil.ctx.close()
  return {supplier:pair.supplier, charts, reloadedFirst:other, turn:0, sameReceipt:true, withdrawal:true,
    privateLesson:lessons, authoredCards, withdrawalCard:authoredCards ? withdrawalCard : null, withdrawalMs}
}

try {
  if (!toeReading) {
    const own = await checkOwn(JSON.parse(await readFile(process.env.PSM_CR288_OWN_FILE,"utf8")))
    console.log(JSON.stringify({build,own}))
  }
  for (const pair of headViewport || cameraMount ? [] : fixture) {
    const hailing = await checkHailing(pair)
    console.log(JSON.stringify({build,hailing}))
  }
  assert.deepEqual(errors, [])
} finally {
  await browser.close()
}
