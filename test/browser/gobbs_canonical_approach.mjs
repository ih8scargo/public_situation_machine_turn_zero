import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const route = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
assert.match(route, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})

const cases = []

try {
  for (const layout of ["pointer", "touch", "keyboard"]) {
    const viewport = {pointer:{width:1280,height:920}, touch:{width:390,height:844},
      keyboard:{width:844,height:390}}[layout]
    const page = await browser.newPage({viewport, hasTouch:layout === "touch", reducedMotion:"reduce"})
    page.setDefaultTimeout(45000)
    const cdp = await page.context().newCDPSession(page)
    const packets = []
    page.on("websocket", connection => connection.on("framesent", ({payload}) => {
      const row = JSON.parse(payload.toString())
      if (row[3] === "event" && row[4].event === "at-rest-native-iii") packets.push(row[4].value)
    }))
    const $ = short => page.locator("#at-rest-" + short)
    const panel = $("native-iii"), canvas = $("canvas")
    const click = item => layout === "touch" ? item.tap() : layout === "keyboard" ? item.press("Enter") : item.click()
    const use = action => click(panel.locator('[data-native-iii="' + action + '"]'))
    const phase = name => panel.and(page.locator('[data-phase="' + name + '"]')).waitFor()
    const read = () => $("hook").evaluate(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      return {phase:app.native.phase, turn:app.context.standing.turn, receipt:app.native.receipt,
        successor:app.native.successor, successorReceipt:app.native.successor_receipt,
        nativeReceiptPresent:app.native.receipt != null, cob:app.things.get("bodily-cob").origin,
        prepared:app.native.preparation, gallery:app.native.gallery, approach:app.native.approach, token:app.native.token, selected:app.selected,
        receiver:app.context.receiver_revision}
    })
    const request = operation => $("hook").evaluate((el, operation) => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      if (operation.action === "stale") {
        return new Promise(resolve => app.hook.pushEvent("at-rest-native-iii", {
          action: "swirl", samples: [[385,272],[375,322]],
          scope: app.context.scope, geometry_revision: app.context.geometry_revision, receiver_revision: ["prior"]
        }, resolve))
      }
      return new Promise(resolve => app.sendPreference("at-rest-native-iii", operation, resolve))
    }, operation)
    const winding = samples => samples.slice(1).reduce((sum, [c,d], i) => {
      const [a,b] = samples[i]
      const u = a-275, v = b-272, x = c-275, y = d-272
      return sum + Math.atan2(u*y-v*x,u*x+v*y)
    },0) / Math.PI

    // Locate a visible canvas starting point and send real browser pointer events.
    async function swirl(amount, cancel=false, steps=30, nearOrigin=false) {
      await canvas.evaluate(el => el.scrollIntoView({block:"center",inline:"center"}))
      const start = await canvas.evaluate(el => {
        const b = el.getBoundingClientRect()
        for (let i=0; i<12; i++) {
          const t=i*Math.PI/6
          const hit=document.elementFromPoint(b.x+b.width*(.5+.18*Math.cos(t)), b.y+b.height*(.5+.18*Math.sin(t)))
          if (hit === el) return t
        }
        return undefined
      })
      assert.notEqual(start,undefined,"a qualified canvas point is visible")
      const b = await canvas.boundingBox()
      const point = i => {
        const radius = nearOrigin && i === Math.floor(steps * .65) ? .015 : .18 + .07 * i / steps
        return {x:b.x+b.width*(.5+radius*Math.cos(start+amount*i/steps)),
          y:b.y+b.height*(.5+radius*Math.sin(start+amount*i/steps)),id:1}
      }
      const p = point(0)
      if (layout === "touch") {
        await cdp.send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[p]})
        for(let i=1;i<=steps;i++) await cdp.send("Input.dispatchTouchEvent",{type:"touchMove",touchPoints:[point(i)]})
        await cdp.send("Input.dispatchTouchEvent",{type:cancel?"touchCancel":"touchEnd",touchPoints:[]})
      } else {
        await page.mouse.move(p.x,p.y)
        await page.mouse.down()
        for(let i=1;i<=steps;i++) await page.mouse.move(point(i).x,point(i).y)
        if (cancel) await canvas.press("Escape")
        await page.mouse.up()
      }
    }

    assert.equal((await page.goto(route,{waitUntil:"domcontentloaded"})).status(),200)
    await page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"),build)
    assert.equal(await $("cob").count(),1)
    await page.locator("#at-rest-undulation[data-motion=still][aria-pressed=true]").waitFor({state:"attached"})
    const before=await read()
    await click(panel.locator(":scope > summary"))
    await use("touch")
    await phase("seated")
    assert.equal((await read()).gallery.doors,8)
    assert.equal((await read()).gallery.prepared.door,"ROOMING/01")
    await $("first-turn-offer").getByText(/Crossing prepared/).waitFor()
    const enteringView = await $("aperture").getAttribute("data-view")
    await use("approach-roundabout")
    await $("roundabout-status").getByText(/Placed ZERO/).waitFor()
    await click($("roundabout").locator('[data-roundabout="next"]'))
    await $("roundabout-status").getByText(/Placed 24/).waitFor()
    await click($("roundabout").locator('[data-roundabout="return"]'))
    await $("roundabout-status").getByText(/Returned to the entering Regard/).waitFor()
    await page.waitForFunction(view => document.querySelector("#at-rest-aperture").dataset.view === view, enteringView)
    const seated=await read()
    assert.equal(seated.prepared.half_offices.length,2)
    assert.equal(seated.phase,"seated")
    assert.deepEqual(seated.cob,before.cob)
    const beforeCancel=packets.length
    await swirl(1.75*Math.PI,true)
    assert.equal(packets.length,beforeCancel)
    assert.deepEqual(await read(),seated)
    await swirl(.75*Math.PI)
    await $("native-status").getByText(/signed SWIRL stopped short/).waitFor()
    const short=packets.at(-1)
    assert.equal(short.action,"swirl")
    assert.ok(Math.abs(winding(short.samples)) < 1.5)
    assert.deepEqual(await read(),seated)
    assert.match((await request({action:"stale"})).refusal,/signed native context has changed/)
    let innerRefusal=null
    if (layout === "touch") {
      await swirl(1.75*Math.PI,false,110,true)
      await $("native-status").getByText(/signed SWIRL stopped short/).waitFor()
      innerRefusal=packets.at(-1)
      assert.equal(innerRefusal.action,"swirl")
      assert.ok(innerRefusal.samples.length<=96)
      assert.ok(Math.min(...innerRefusal.samples.map(([x,y])=>Math.hypot(x-275,y-272)))<24)
      assert.deepEqual(await read(),seated)
    }
    if (layout==="touch" && process.env.FIRST_TURN_CAPTURES) {
      await $("native-status").scrollIntoViewIfNeeded()
      await page.screenshot({path:process.env.FIRST_TURN_CAPTURES+"/canonical-short-swirl-mobile.png"})
    }


    await swirl(1.75*Math.PI,false,layout==="touch"?270:30)
    await phase("within")
    const full=packets.at(-1)
    assert.equal(full.action,"swirl")
    assert.ok(winding(full.samples)>=1.5)
    assert.ok(full.samples.length<=96)
    const within=await read()
    assert.equal(within.approach.door,null)
    assert.equal(within.approach.terminal.samples, full.samples.length)
    assert.ok(within.approach.terminal.outward>30)
    assert.deepEqual(within.approach.terminal.terminal,full.samples.at(-1))
    assert.equal(await panel.locator("[data-native-door]").count(), 8)
    const comparisons = []
    for (const ordinal of [2, 1, 3, 4, 5, 6, 7, 8]) {
      const door = `ROOMING/${String(ordinal).padStart(2, "0")}`
      await click(panel.locator(`[data-native-door="${door}"]`))
      await page.locator(`#at-rest-aperture[data-selected="${door}"]`).waitFor()
      const galleryView = await $("aperture").getAttribute("data-view")
      const galleryStanding = await read()
      await use("regard-rooming")
      await $("native-status").getByText(new RegExp(`FROM WITHIN ${door}.*around the fixed Seat`)).waitFor()
      const compared = await $("hook").evaluate(el =>
        window.liveSocket.owner(el).getHook(el).appliance.roomingRegard.reading.gallery)
      if ([5, 6].includes(ordinal)) {
        await $("rooming-pocketing").selectOption("1")
        const closure = $("rooming-closure")
        await closure.waitFor()
        await click(closure.locator(":scope > summary"))
        const detail = $("rooming-closure-reading")
        const start = $("rooming-closure-start")
        const resolve = $("rooming-closure-return")
        const cancel = $("rooming-closure-cancel")
        assert.equal(await resolve.isDisabled(), true)

        const initialView = await $("aperture").getAttribute("data-view")
        await click(start)
        await $("native-status").getByText(/PRETEND comparison at .39/).waitFor()
        await click(resolve)
        await $("native-status").getByText(/back from .39 to .38.*final .01.*TURN ZERO/).waitFor()
        assert.match(await detail.textContent(), /HOLDING IN STANDING/)
        assert.match(await detail.textContent(), /Your Seat occasion [0-9]+/)
        assert.match(await detail.textContent(), /FORE EDGE FROM TURN ZERO/)
        assert.match(await detail.textContent(), new RegExp(ordinal === 5 ? "0[.]012289036" : "0[.]010879676"))
        assert.notEqual(await $("rooming-closure-screen").getAttribute("data-point"), "null")
        await $("rooming-closure-mode").selectOption("fixed_x")
        assert.match(await detail.textContent(), /fixed native X path 0[.]010000000/)
        assert.equal(await $("aperture").getAttribute("data-view"), initialView)
        await $("gallery-regard-chart").selectOption("B")
        await $("rooming-pocketing").selectOption("2")
        assert.match(await detail.textContent(), /View B.*Pocketing 2/)
        assert.match(await detail.textContent(), /[+]\.13 aimed \.09975 above center · inside face · .*Seat-back clear/)
        assert.deepEqual(await read(), galleryStanding)

        await click(cancel)
        assert.equal(await start.evaluate(el => document.activeElement === el), true)
        assert.equal(await resolve.isDisabled(), true)
        assert.equal(await $("rooming-closure-screen").isHidden(), true)
        await click(start)
        await click(resolve)
        assert.match(await detail.textContent(), /0[.]010000000/)
        assert.deepEqual(await read(), galleryStanding)
        await click(cancel)
        await $("rooming-pocketing").selectOption("0")
        await $("gallery-regard-chart").selectOption("A")
        compared.closureReplayed = true
      }
      if (ordinal === 2) {
        const own = compared.own_aperture
        assert.equal(own.source,"responsive-registration.json#/doors/1/points")
        assert.equal(own.incidence.inside,true)
        assert.ok(Math.abs(own.incidence.parameter - 4.6) < 1e-9)
        assert.ok(own.inverse_residual < 1e-9)
        assert.equal(own.first_missing,"directed_receiver")
        assert.equal(compared.pockets[0].optics.A.directedReceiving,false)
        assert.notDeepEqual(own.charts.A.four,own.charts.B.four)
        await $("native-status").getByText(/hits within the opening.*Pocketing 1.*wrong-side receiving.*own directed receiver/).waitFor()
      }
      assert.deepEqual(compared.pivot, [3, 1, -3])
      assert.ok(compared.post_pivot_residual < 1e-9 && compared.post_inverse_residual < 1e-9)
      assert.equal(compared.selected_plan.before_door, [4, 5, 6].includes(ordinal))
      assert.ok(compared.plan.charts.B.inverse_residual < 1e-9)
      assert.deepEqual(compared.rotated_seat, compared.pivot)
      assert.deepEqual(compared.signed_axis, [0, 1, 0])
      assert.equal(compared.degrees + compared.inverse_degrees, 0)
      assert.ok([compared.first_residual, compared.threshold_residual, compared.outline_residual].every(value => value < 1e-9))
      assert.equal(compared.regarding.carrier, "Human PIVOTING of Regarding")
      assert.deepEqual(compared.regarding.eye, [3, 1.63, -3])
      assert.deepEqual(compared.regarding.toward, compared.threshold)
      assert.deepEqual(compared.regarding.direction, compared.bearing)
      await page.waitForFunction(({eye, direction}) => {
        const el = document.querySelector("#at-rest-hook")
        const {camera} = window.liveSocket.owner(el).getHook(el).appliance
        return camera.fov > 0 &&
          camera.position.toArray().every((value, i) => Math.abs(value - eye[i]) < 1e-6) &&
          camera.getWorldDirection(camera.position.clone()).toArray().every((value, i) =>
            Math.abs(value - direction[i]) < 1e-6)
      }, compared.regarding)
      assert.deepEqual(await read(), galleryStanding)
      assert.equal(compared.mounted, null)
      if (ordinal === 2) {
        const registration = compared.own_aperture.table_camera.A
        const reciprocal = compared.own_aperture.table_camera.B
        assert.deepEqual(registration.mount.origin, [6, 6, -2])
        assert.deepEqual(reciprocal.mount.returned_origin, registration.mount.origin)
        assert.equal(registration.installation.receipt, null)
        assert.equal(registration.aimed.ray.state, reciprocal.aimed.ray.state)
        assert.ok(registration.aimed.ray.inverse_residual < 1e-9)
        const waitForCamera = (expected, forward) => page.waitForFunction(({expected, forward}) => {
          const el = document.querySelector("#at-rest-hook")
          const {camera} = window.liveSocket.owner(el).getHook(el).appliance
          return camera.position.toArray().every((value, i) => Math.abs(value - expected[i]) < 1e-6) &&
            camera.getWorldDirection(camera.position.clone()).toArray().every((value, i) =>
              Math.abs(value - forward[i]) < 1e-6)
        }, {expected, forward})
        await use("rooming-camera")
        await $("native-status").getByText(/invariant TABLE Camera.*ROOMING\/02.*own directed receiver/).waitFor()
        await waitForCamera(registration.mount.origin, registration.aimed.forward)
        assert.deepEqual(await read(), galleryStanding)
        if (layout === "pointer") {
          await page.setViewportSize({width: 390, height: 844})
          await waitForCamera(registration.mount.origin, registration.aimed.forward)
          await page.setViewportSize(viewport)
        }
        await use("rooming-camera")
        await waitForCamera(compared.regarding.eye, compared.regarding.direction)
        await $("native-status").getByText(/around the fixed Seat/).waitFor()
        await $("gallery-regard-chart").selectOption("B")
        await $("native-status").getByText(/View B.*Horse Stanchion/).waitFor()
        if ([5, 6].includes(ordinal)) {
          await $("rooming-pocketing").selectOption("1")
          await click($("rooming-closure").locator(":scope > summary"))
          assert.equal(await $("rooming-closure-return").isDisabled(), true)
          assert.equal(await $("rooming-closure-mode").inputValue(), "bearing")
          await $("rooming-pocketing").selectOption("0")
        }
        await $("rooming-pocketing").selectOption("1")
        await $("native-status").getByText(/Pocketing 1.*wrong side/).waitFor()
        await $("rooming-pocketing").selectOption("2")
        await $("native-status").getByText(/Pocketing 2.*opaque Monitor first/).waitFor()
        await use("rooming-camera")
        const second = compared.pockets[1].table_camera.A
        await waitForCamera(second.mount.origin, second.aimed.forward)
        if (await $("rooming-plan").getAttribute("open") === null) {
          await $("rooming-plan").locator(":scope > summary").press("Enter")
        }
        const planReadout = $("rooming-plan-reading")
        await planReadout.waitFor({state: "visible"})
        const planText = await planReadout.textContent()
        assert.match(planText, /^Chart B · Post/)
        assert.match(planText, /HALF of ROOMING\/07 and ROOMING\/01/)
        assert.match(planText, /Linear HALF.*hits the finite opening.*chart B.*Jamb margin 0.42 EX-TENT/)
        assert.match(planText, /Angular HALF.*misses the finite opening.*chart B.*Jamb margin -0.194339 EX-TENT/)
        assert.match(await $("rooming-plan").getByRole("link", {name: "K-03 Gallery Plating"}).getAttribute("href"), /580f9280405638bd5a2df981536a984a9b69cf02.*gallery-bearings\.html$/)
        await $("rooming-ray").selectOption("angular")
        await $("native-status").getByText(/Angular HALF from the Seat misses the finite opening/).waitFor()
        await waitForCamera(second.mount.origin, second.aimed.forward)
        await $("rooming-ray").selectOption("linear")
        await $("native-status").getByText(/Linear HALF from the Seat hits the finite opening/).waitFor()
        await waitForCamera(second.mount.origin, second.aimed.forward)
        await $("rooming-ray").selectOption("own")
        assert.deepEqual(await read(),galleryStanding)
        await $("rooming-pocketing").selectOption("0")
        await use("rooming-camera")
        await $("gallery-regard-chart").selectOption("A")
        await waitForCamera(compared.regarding.eye, compared.regarding.direction)
      }
      if (ordinal === 4 && layout === "pointer") {
        const planReadout = $("rooming-plan-reading")
        const opening = compared.selected_plan.opening
        assert.deepEqual(opening.camera_door.origin, opening.camera_shell.origin)
        assert.notDeepEqual(opening.camera_door.target, opening.camera_shell.target)
        await $("rooming-ray").selectOption("camera_shell")
        await $("native-status").getByText(/TABLE Camera to EIGHT boundary mark/).waitFor()
        assert.match(await planReadout.textContent(), /TABLE Camera to EIGHT boundary mark.*A azimuth -95.194429°/)
        await $("rooming-ray").selectOption("camera_door")
        await $("native-status").getByText(/TABLE Camera to Door center/).waitFor()
        assert.match(await planReadout.textContent(), /TABLE Camera to Door center.*A azimuth -90.746535°/)
        await $("rooming-ray").selectOption("axis")
        await $("native-status").getByText(/forward EIGHT boundary at 5.797509 EX-TENT.*Door plane lies behind/).waitFor()
        assert.match(await planReadout.textContent(), /Separate Door plane endpoint.*signed t -5.298055 EX-TENT/)
        await $("gallery-regard-chart").selectOption("B")
        assert.match(await planReadout.textContent(), /Forward EIGHT boundary.*t [+]5.797509 EX-TENT/)
        assert.match(await planReadout.textContent(), /Separate Door plane endpoint.*signed t -5.298055 EX-TENT/)
        const registered = await $("aperture").getAttribute("data-view")
        await $("rooming-virtual").locator(":scope > summary").press("Enter")
        await $("rooming-offset-y").fill("0.1")
        await $("rooming-pitch").fill("15")
        await $("rooming-virtual-preview").press("Enter")
        await $("native-status").getByText(/still seated at the Horse Stanchion.*PRETEND viewpoint in chart B/).waitFor()
        await page.waitForFunction(() => {
          const el = document.querySelector("#at-rest-hook")
          const {camera} = window.liveSocket.owner(el).getHook(el).appliance
          return Math.abs(camera.position.y - 1.73) < 1e-6 &&
            Math.abs(camera.getWorldDirection(camera.position.clone()).y - Math.sin(Math.PI / 12)) < 1e-6
        })
        assert.match(await planReadout.textContent(), /PRETENDING.*offset 0 · 0 · -0.1 EX-TENT/)
        assert.deepEqual(await read(), galleryStanding)
        const virtualLimit = () => $("hook").evaluate(el =>
          window.liveSocket.owner(el).getHook(el).appliance.roomingRegard.virtual.first_limit)
        let verdict
        for (const offset of ["0.125000011", "0.125000021"]) {
          await $("rooming-offset-x").fill(offset)
          await $("rooming-virtual-preview").press("Enter")
          await $("native-status").getByText(new RegExp(`native offset ${offset.replace(".", "[.]")}`)).waitFor()
          const limit = await virtualLimit()
          if (verdict) assert.equal(limit, verdict)
          verdict = limit
        }
        await $("rooming-pocketing").selectOption("1")
        await $("native-status").getByText(/PRETEND viewpoint in chart B.*Pocketing 1/).waitFor()
        await $("rooming-virtual-return").press("Enter")
        await page.waitForFunction(view => document.querySelector("#at-rest-aperture").dataset.view === view, registered)
        assert.equal(await $("rooming-pocketing").inputValue(), "0")
        assert.equal(await $("rooming-virtual-preview").evaluate(el => document.activeElement === el), true)
        await $("gallery-regard-chart").selectOption("A")
        await $("rooming-ray").selectOption("own")
        assert.deepEqual(await read(), galleryStanding)
      }
      if (layout === "pointer" && [5, 6].includes(ordinal)) {
        await $("gallery-regard-chart").selectOption("B")
        await $("rooming-pocketing").selectOption("2")
        await $("native-status").getByText(/line meets the Seat-back bounds first/).waitFor()
        if (await $("rooming-plan").getAttribute("open") === null) {
          await $("rooming-plan").locator(":scope > summary").press("Enter")
        }
        const readout = $("rooming-plan-reading")
        assert.match(await readout.textContent(), /Z− is the registered rear face/)
        assert.match(await readout.textContent(), /From the selected endpoint back · Z−/)
        await $("rooming-virtual").locator(":scope > summary").press("Enter")
        for (const height of ["0.1", "0.13"]) {
          await $("rooming-offset-y").fill(height)
          await $("rooming-virtual-preview").press("Enter")
          await $("native-status").getByText(/PRETEND viewpoint in chart B/).waitFor()
          await page.waitForFunction(({height, crossing}) => {
            const el = document.querySelector("#at-rest-hook")
            const {roomingRegard} = window.liveSocket.owner(el).getHook(el).appliance
            return roomingRegard.virtual?.offset[1] === height &&
              Boolean(roomingRegard.virtual.cap) === crossing
          }, {height: Number(height), crossing: height === "0.1"})
        }
        await $("rooming-virtual-return").press("Enter")
        await $("rooming-pocketing").selectOption("0")
        await $("gallery-regard-chart").selectOption("A")
        assert.deepEqual(await read(), galleryStanding)
      }
      assert.deepEqual(compared.pockets.map(row => row.ordinal), [1, 2])
      assert.equal(compared.pretend.opening.source, `responsive-registration.json#/doors/${ordinal - 1}/points`)
      assert.ok(Math.abs(compared.pretend.offset[2] - 1.728035085) < 1e-9)
      assert.ok(compared.pretend.offset.every((value, i) => value + compared.pretend.reverse_offset[i] === 0))
      assert.match(await $("native-status").textContent(), /PRETEND registration within the projected Opening/)
      for (const row of compared.pockets) {
        assert.ok(row.inverse_residual < 1e-9)
        assert.equal(row.pretend.address, `${door}/PRETEND/Pocketing/${row.ordinal}`)
        assert.equal(row.pretend.antecedent, row.antecedent)
        assert.ok(row.pretend.inside_opening && row.pretend.inverse_residual < 1e-9)
        assert.ok(Math.abs(row.pretend.opening_margins.lateral - 0.27) < 1e-9)
        assert.notDeepEqual(row.optics.A.eye.origin, row.optics.A.projection.origin)
        assert.equal(row.optics.A.directedReceiving, row.optics.B.directedReceiving)
        assert.equal(row.optics.A.monitorThrough, false)
        const camera = row.table_camera.A
        assert.equal(camera.id, "invariant-table-camera")
        assert.equal(camera.installation.receipt, null)
        assert.equal(camera.aimed.ray.state, row.table_camera.B.aimed.ray.state)
        assert.equal(camera.edges.length, 4)
        assert.equal(row.transported_two.finite_hit, ordinal === 2)
        assert.equal(row.transported_two.receiver, null)
        for (const side of ["A", "B"]) {
          assert.equal(row.light_camera_contrary[side].equal_depth, ordinal === 2)
          assert.equal(row.light_camera_contrary[side].replacement, "refused_distinct_optical_origin")
        }
      }
      if (ordinal === 2) {
        await $("rooming-details").locator(":scope > summary").press("Enter")
        await $("rooming-signed").getByText(/equal signed depth.*Substituting the Camera for the Light is refused/).waitFor()
      }
      if (ordinal === 2 || ordinal === 3) assert.equal(compared.pockets[0].optics.A.directedReceiving, false)
      if (ordinal === 4) assert.ok(compared.pockets[1].shell_margin < 0)
      await use("back-gallery")
      await page.waitForFunction(view => document.querySelector("#at-rest-aperture").dataset.view === view, galleryView)
      assert.deepEqual(await read(), galleryStanding)
      assert.deepEqual(galleryStanding.approach, within.approach)
      if (ordinal !== 1) {
        compared.receiverChecks = []
        for (const pocket of compared.pockets) {
          const receiver = pocket.pretend.address
          const trial = await request({action:"door", door, receiver})
          assert.match(trial.refusal, /no directed receiver/)
          compared.receiverChecks.push({receiver, refusal:trial.refusal})
        }
        const foreign = await request({action:"door", door, receiver:"rooming:pretend/01/pocketing/01"})
        assert.match(foreign.refusal, /no directed receiver/)
        assert.deepEqual(await read(), galleryStanding)
      }
      comparisons.push(compared)
    }
    assert.equal(new Set(comparisons.map(row => row.degrees)).size, 8)
    comparisons.sort((a,b)=>a.door.localeCompare(b.door))

    if (layout === "pointer") {
      for (const ordinal of [8, 7, 6, 5, 4, 3, 2, 1]) {
        const door = `ROOMING/${String(ordinal).padStart(2, "0")}`
        await click(panel.locator(`[data-native-door="${door}"]`))
        await page.locator(`#at-rest-aperture[data-selected="${door}"]`).waitFor()
        const entering = await $("aperture").getAttribute("data-view")
        const held = await read()
        await use("regard-rooming")
        await $("native-status").getByText(new RegExp(`FROM WITHIN ${door}.*around the fixed Seat`)).waitFor()
        if (ordinal === 8) await $("gallery-regard-chart").selectOption("B")
        assert.equal(await $("gallery-regard-chart").inputValue(), "B")
        await $("native-status").getByText(/View B.*Horse Stanchion/).waitFor()
        const angular = $("rooming-ray").locator('option[value="angular"]')
        assert.equal(await angular.isDisabled(), ordinal % 2 !== 0)
        if (ordinal === 8 || ordinal === 4) {
          await $("rooming-ray").selectOption("angular")
          const result = ordinal === 8 ? "hits" : "misses"
          await $("native-status").getByText(new RegExp(`Angular HALF from the Seat ${result} the finite opening`)).waitFor()
        }
        assert.deepEqual(await read(), held)
        await use("back-gallery")
        await page.waitForFunction(view => document.querySelector("#at-rest-aperture").dataset.view === view, entering)
        assert.deepEqual(await read(), held)
      }
    }

    await click(panel.locator('[data-native-door="ROOMING/01"]'))
    await page.locator('#at-rest-aperture[data-selected="ROOMING/01"]').waitFor()
    await use("door")
    await phase("rooming")
    const elected=await read()
    assert.equal(elected.approach.door.id,"ROOMING/01")
    assert.deepEqual(elected.approach.terminal,within.approach.terminal)
    await use("close")
    await phase("within")
    assert.deepEqual((await read()).approach,within.approach)
    await use("door")
    await phase("rooming")
    assert.deepEqual((await read()).approach,elected.approach)
    assert.ok((await request({action:"pocket",address:[20,20]})).refusal)
    assert.ok((await request({action:"confirm",token:"absent",face:"A"})).refusal)
    await use("pocket")
    await $("native-status").getByText(/Cross unlocked toward Pocketing 1/).waitFor()
    const lockButton = panel.locator('[data-native-iii="lock"]')
    if (layout === "keyboard") {
      await lockButton.focus()
      await page.waitForFunction(() => document.activeElement?.dataset?.nativeIii === "lock")
      await page.keyboard.press("Enter")
    } else await click(lockButton)
    await panel.and(page.locator("[data-here-open=true]")).waitFor()
    const locked=await read()
    assert.ok(locked.token)
    await use("confirm")
    await phase("confirmed")
    const confirmed=await read()
    assert.equal(confirmed.nativeReceiptPresent,true)
    assert.equal(confirmed.turn,before.turn)
    assert.deepEqual(confirmed.approach,elected.approach)
    assert.deepEqual(confirmed.cob,before.cob)
    const used=await request({action:"confirm",token:locked.token,face:"A"})
    assert.ok(used.refusal)
    assert.deepEqual(await read(),confirmed)
    for (const toward of [[300,0],[300,54]]) {
      const from = toward[1] === 0 ? [300,54] : [300,0]
      const response = await request({action:"restep-sweep", from, toward, face:"A",token:null})
      assert.ok(response.refusal)
    }
    assert.deepEqual(await read(),confirmed)
    if (layout==="touch" && process.env.FIRST_TURN_CAPTURES) {
      await panel.scrollIntoViewIfNeeded()
      await page.screenshot({path:process.env.FIRST_TURN_CAPTURES+"/canonical-approach-mobile.png"})
    }

    let secondPocketing
    if (process.env.PSM_CR290_WALL === "1") {
      assert.equal(confirmed.successor.door,"ROOMING/01")
      assert.match(confirmed.successor.source,/\/02$/)
      const first = confirmed.receipt
      const wrong = await request({action:"successor", door:"ROOMING/02", source:confirmed.successor.source,
        address:[0,0], placement:"from-within"})
      assert.ok(wrong.refusal)
      await use("successor")
      await $("native-status").getByText(/Pocketing 2.*first Pocketing retained/).waitFor()
      await use("lock")
      await $("native-status").getByText(/Pocketing 2.*Cross locked/).waitFor()
      await use("confirm")
      await $("native-status").getByText(/Pocketing 2 confirmed FROM WITHIN/).waitFor()
      const received = await read()
      assert.deepEqual(received.receipt,first)
      assert.equal(received.successorReceipt.door,"ROOMING/01")
      assert.equal(received.successorReceipt.source,confirmed.successor.source)
      assert.deepEqual(received.successorReceipt.predecessor,confirmed.successor.predecessor)
      assert.equal(received.successorReceipt.materialReceipt,null)
      assert.equal(received.turn,confirmed.turn)
      await page.reload()
      await page.waitForFunction(() => {
        const node = document.querySelector("#at-rest-hook")
        return Boolean(node && window.liveSocket?.owner(node)?.getHook(node)?.appliance?.native?.successor_receipt)
      })
      const reopened = await read()
      assert.deepEqual(reopened.receipt,first)
      assert.deepEqual(reopened.successorReceipt,received.successorReceipt)
      assert.equal(reopened.turn,received.turn)
      secondPocketing = {first:first.pocket, signed:received.successorReceipt.source, reopened:true}
    }

    cases.push({layout, phase:["rest",seated.phase,within.phase,locked.phase,confirmed.phase],
      actions:packets.map(x=>x.action), short:{samples:short.samples,windingPi:winding(short.samples),refused:true},
      full:{samples:full.samples,windingPi:winding(full.samples),admitted:true}, cancelledNoDispatch:true,
      innerRadiusRefused:innerRefusal!=null, staleRefused:true, wrongDoorRefused:true, outsideAddressRefused:true, missingLockRefused:true,
      usedLockRefused:true, materialSweepWithoutLockRefused:true, sameCOB:true,
      roundaboutReturned:true, surveyedDoorCount:seated.gallery.doors, farDoorRegardReturned:true,
      galleryComparisons:comparisons, secondPocketing, reverseFromB:layout === "pointer",
      reopenedSameTrace:true, terminalBearing:confirmed.approach.terminal, electedDoor:confirmed.approach.door, turn:confirmed.turn, locativeConfirmation:true, materialReceipt:null})
    console.log("Connected canonical Approach: " + layout)
    await page.close()
  }
} finally {
  await browser.close()
}

await writeFile(process.env.PSM_EVIDENCE,JSON.stringify({build,route,cases},null,2)+"\n")
