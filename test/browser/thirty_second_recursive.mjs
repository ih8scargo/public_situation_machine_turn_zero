import assert from "node:assert/strict"
import {randomUUID} from "node:crypto"
import {writeFile} from "node:fs/promises"
import {join} from "node:path"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const build = process.env.THIRTIETH_EXPECT_BUILD
const url = process.env.PSM_BROWSER_MACHINE_URL
const janusiteOnly = process.env.PSM_JANUSITE_WITNESS === "1"
assert.match(build, /^[0-9a-f]{40}$/)
assert.ok(url)
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const results = []
try {
  for (const [width,height] of [[1180,920],[820,1180],[390,844],[844,390]]) {
    const page = await browser.newPage({viewport:{width,height}, hasTouch: true})
    page.setDefaultTimeout(13000)
    const errors = []
    page.on("pageerror", e => errors.push(e.message))
    const root = page.locator("#at-rest")
    const aperture = page.locator("#at-rest-aperture")
    const panel = page.locator("#at-rest-architecture")
    const native = page.locator("#at-rest-native-iii")
    const canvas = page.locator("#at-rest-canvas")
    const button = (id,value) => panel.locator(`[data-architecture="${id}"]` +
      (value === undefined ? "" : `[data-value="${value}"]`) + ":visible")
    const press = (id,value) => button(id,value).press("Enter")
    const read = () => aperture.getAttribute("data-architecture-reading").then(JSON.parse)
    const furnished = () => aperture.getAttribute("data-furnishing-reading").then(JSON.parse)
    const openFurnishing = async mode => {
      await press("furnishing-open",mode)
      await page.waitForFunction(mode => JSON.parse(document.querySelector("#at-rest-aperture")
        .dataset.furnishingReading ?? "null")?.mode === mode, mode)
      return furnished()
    }
    const view = () => aperture.getAttribute("data-view")
    const standing = () => root.getAttribute("data-standing").then(JSON.parse)
    const ready = () => page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
    const opened = () => aperture.and(page.locator("[data-architecture-reading]")).waitFor()
    const architecture = async () => {
      await panel.locator(":scope > summary").press("Enter")
      await press("open","framing")
      await opened()
    }
    const checkCoiling = async () => {
      await press("framing-panel","coiling")
      const coiling = await read()
      assert.deepEqual(coiling.footings.map(f=>f.present),[2,2])
      assert.deepEqual(coiling.footings.map(f=>f.awake),[false,false])
      assert.equal(coiling.interference.reason,"occupied_common_aperture_contact")
      assert.deepEqual(coiling.extent,{footing:3,framing:6,alternatives:[3,12]})
      await press("coiling-source")
      assert.equal((await read()).nativeCoil,true)
      await press("coiling-unclasp")
      await press("coiling-count","1")
      await press("coiling-footing","1")
      await press("coiling-count","3")
      assert.deepEqual((await read()).footings.map(f=>[f.present,f.awake]),[[1,false],[3,false]])
      for (const [index, name] of ["from","through","toward"].entries()) {
        await press("coiling-hold",name)
        const anchored = (await read()).relations
        const available = ["from","through","toward"].filter(x=>x !== name)
        assert.deepEqual((await read()).fashionable, available)
        assert.ok(await button("coiling-shift",name+":1").isDisabled())
        for (const direction of available)
          await press("coiling-shift",direction+":1")
        const varied = (await read()).relations
        assert.deepEqual(varied[index],anchored[index])
        assert.equal(varied.filter((part,i)=>part.index !== anchored[i].index).length,2)
      }
      await press("coiling-extent","12")
      assert.equal((await read()).alternative,12)
      assert.equal((await read()).extent.framing,6)
      await press("coiling-reclasp")
      assert.equal((await read()).condition,"prepared-reclasp")
      assert.deepEqual((await read()).fashionable, [])
      await press("coiling-cancel")
      assert.deepEqual((await read()).footings,coiling.footings)
      assert.deepEqual((await read()).relations,coiling.relations)
      return coiling
    }
    const confirmNative = async () => {
      await native.locator(":scope > summary").press("Enter")
      const nativeButton = action => native.locator(`[data-native-iii="${action}"]`)
      await nativeButton("touch").press("Enter")
      await native.and(page.locator("[data-phase=seated]")).waitFor()
      await canvas.evaluate(element => element.scrollIntoView({block:"center", inline:"center"}))
      const start = await canvas.evaluate(element => {
        const bounds = element.getBoundingClientRect()
        for (let i = 0; i < 12; i++) {
          const angle = i * Math.PI / 6
          const x = bounds.x + bounds.width * (.5 + .18 * Math.cos(angle))
          const y = bounds.y + bounds.height * (.5 + .18 * Math.sin(angle))
          if (document.elementFromPoint(x, y) === element) return angle
        }
      })
      assert.notEqual(start, undefined, "a signed Swirl can start on the exposed canvas")
      const box = await canvas.boundingBox()
      for (let i = 0; i <= 25; i++) {
        const angle = start + i*Math.PI*1.75/25
        await page.mouse.move(box.x+box.width*(.5+.18*Math.cos(angle)),box.y+box.height*(.5+.18*Math.sin(angle)))
        if (i === 0) await page.mouse.down()
      }
      await page.mouse.up()
      await native.and(page.locator("[data-phase=within]")).waitFor()
      await native.locator('[data-native-door="ROOMING/01"]').press("Enter")
      const course = width === 390 ? ["door","default-lock","unlock","lock","confirm"] :
        ["door","pocket","lock","confirm"]
      for (const action of course) {
        await nativeButton(action).waitFor()
        await nativeButton(action).press("Enter")
        if (action === "default-lock")
          await native.and(page.locator('[data-here-open="true"]')).waitFor()
        if (action === "unlock")
          await native.and(page.locator('[data-here-open="false"]')).waitFor()
      }
      await native.and(page.locator("[data-phase=confirmed]")).waitFor()
      await native.locator(":scope > summary").press("Enter")
    }
    assert.equal((await page.goto(url)).status(),200)
    await ready()
    assert.equal(await root.getAttribute("data-build"),build)
    const original = await view()
    const before = await standing()
    await architecture()
    const diorama = await read()
    assert.equal(diorama.infrastructure.piton.mount, null)
    assert.equal(diorama.infrastructure.fixed_optics.eye.hit.inside, true)
    assert.equal(diorama.infrastructure.fixed_optics.light.hit.inside, false)
    assert.equal(diorama.infrastructure.fixed_optics.installed_screen_offset, null)
    assert.equal(diorama.infrastructure.issuing.fitted_contact, null)
    assert.equal(diorama.infrastructure.six_return.extent, 6)
    assert.equal(diorama.infrastructure.six_return.signed_endpoints, null)
    assert.equal(diorama.infrastructure.groundward_to_ceiling.length, 2)
    assert.equal(diorama.seventh.zero.qualified,true)
    assert.ok(diorama.seventh.remainder.available > 0)
    assert.ok(Math.abs(diorama.seventh.cubical.elevation - 35.264389682754654) < 1e-10)
    assert.deepEqual(diorama.divisions.map(at=>at.z),[-6.5,-4.5,-2.5,-.5,1.5])
    assert.notDeepEqual(diorama.volumes.eight[0],diorama.volumes.six[0])
    await press("framing-corner","0")
    assert.equal((await read()).corner.office,"TOWARD Folder")
    assert.deepEqual((await read()).chronology,[])
    for (const [chart, order, action] of [
      ["A", "forward", null],
      ["A", "reverse", "framing-course-order"],
      ["B", "reverse", "side"],
      ["B", "forward", "framing-course-order"],
      ["A", "forward", "side"]
    ]) {
      if (action) await press(action)
      const course = await read()
      assert.equal(course.side, chart)
      assert.equal(course.chronologyOrder, order)
      assert.deepEqual(course.chronology, [])
      assert.deepEqual(course.infrastructure, diorama.infrastructure)
      assert.deepEqual(await standing(), before)
    }
    if (janusiteOnly) {
      await checkCoiling()
      await press("framing-panel", "on-on")
      await press("on-on-step", "1")
      await page.waitForFunction(() => JSON.parse(document.querySelector("#at-rest-aperture")
        .dataset.architectureReading).refused?.includes("Holding"))
      await press("return")
      await page.waitForFunction(prior => {
        const aperture = document.querySelector("#at-rest-aperture")
        return !aperture.dataset.architectureReading && aperture.dataset.view === prior
      }, original)
      assert.deepEqual(errors, [])
      assert.deepEqual(await standing(), before)
      results.push({
        viewport: [width, height],
        fourRegardingsRetainedStanding: true,
        eachPreparedHoldRetained: true,
        preparation: diorama.infrastructure,
        wrongHoldingOnOnRefused: true,
        exactReturn: true
      })
      await page.close()
      continue
    }
    await page.waitForFunction(() => JSON.parse(document.querySelector("#at-rest-aperture")
      .dataset.view).center.join(",") === "4,3.2,-2.5")
    const preparation = {view:await view(), reading:await read()}
    const tables = await openFurnishing("tables")
    assert.ok(Math.abs(tables.angle - 45) < 1e-12)
    assert.equal(tables.tables.xt.corners.length,4)
    assert.equal(tables.tables.yt.corners.length,4)
    for (const i of [0,1])
      assert.ok(tables.tables.xt.corners[i].every((value,j) => Math.abs(value - tables.tables.yt.corners[i][j]) < 1e-12))
    await page.waitForFunction(() => JSON.parse(document.querySelector("#at-rest-aperture")
      .dataset.view).center.join(",") === "3,3,-1.6")
    const tableProjection = await page.locator("#at-rest-hook").evaluate(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      return Object.values(app.furnishing.source.tables).map(table => table.corners.map(point =>
        app.camera.position.clone().fromArray(point).project(app.camera).toArray()))
    })
    assert.ok(tableProjection.flat().every(point => point.every(value => Math.abs(value) < 1)))
    assert.ok(await button("furnishing-upbearing").isDisabled())
    for (const station of ["door", "four", "within", "table"]) {
      await press("furnishing-table-course",station)
      assert.equal((await furnished()).tableStation,station)
    }
    await page.waitForFunction(() => JSON.parse(document.querySelector("#at-rest-aperture")
      .dataset.view).center.join(",") === "6,3,-2")
    const flatTableView = await view()
    await press("furnishing-upbearing")
    await page.waitForFunction(() => Math.abs(JSON.parse(document.querySelector("#at-rest-aperture")
      .dataset.view).elevation - Math.PI / 4) < 1e-10)
    const upbearing = await furnished()
    assert.equal(upbearing.tableUp,true)
    assert.equal(upbearing.course.supports.length,4)
    assert.deepEqual(upbearing.course.camera.invariant,[6,6,-2])
    assert.equal(upbearing.course.mounted_support,null)
    assert.ok(upbearing.course.camera.start.every((v,i) => Math.abs(v - upbearing.course.camera.returned[i]) < 1e-12))
    await press("furnishing-upbearing")
    await page.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view === prior,flatTableView)
    assert.deepEqual(await standing(),before)
    await press("furnishing-pivot","xt:1")
    assert.deepEqual((await furnished()).pivots,{xt:1,yt:0})
    await press("furnishing-pivot","yt:-1")
    await press("furnishing-side")
    const reciprocal = await furnished()
    assert.deepEqual(reciprocal.pivots,{xt:1,yt:-1})
    assert.equal(reciprocal.side,"B")
    for (const [id, station] of Object.entries(reciprocal.pivots)) {
      const course = reciprocal.tables[id].pivots[station]
      assert.ok(course.hit.parameter > 0 && course.hit.inside)
      assert.ok(course.inverse_residual < 1e-12)
    }
    assert.deepEqual(reciprocal.tables,tables.tables)
    assert.deepEqual(reciprocal.held,tables.held)
    await press("furnishing-return")
    await page.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view === prior, preparation.view)
    assert.deepEqual(await read(),preparation.reading)
    assert.ok(await button("furnishing-open","tables").evaluate(el => el === document.activeElement))
    await press("side")
    assert.equal((await read()).side,"B")
    assert.equal((await read()).seventh.zero.qualified,true)
    assert.deepEqual((await read()).seventh.remainder,diorama.seventh.remainder)
    await press("framing-seat")
    const seat = (await read()).seat
    assert.equal(seat.wedgings.length,2)
    assert.equal(seat.toward_wedgings.length,2)
    assert.equal(seat.mounted,false)
    const coiling = await checkCoiling()

    await press("framing-panel","successor")
    assert.ok(await button("successor-floor").isDisabled())
    await press("successor-ceiling")
    assert.ok(await button("successor-floor").isDisabled())
    await press("successor-pocket","0")
    await press("successor-floor")
    const next = await read()
    assert.deepEqual(next.ceiling.a,next.opening.a)
    assert.deepEqual(next.ceiling.normal,[0,-1,0])
    assert.deepEqual(next.opening.normal,[0,1,0])
    assert.deepEqual(next.pockets.map(p=>p.elected),[true,false])
    assert.equal(next.acquired,false)
    assert.equal(next.ceiling.qualification.qualified,false)
    if (process.env.WITNESS_SCREENSHOTS)
      await aperture.screenshot({path:join(process.env.WITNESS_SCREENSHOTS,`recursive-${width}.png`)})
    await press("successor-cancel")
    assert.ok((await read()).pockets.every(p=>!p.elected))
    await press("framing-panel","stringing")
    const contact = (await read()).seam
    assert.ok(contact.point.every((value, index) => Math.abs(value - [3,1.1,-1][index]) < 1e-10))
    await press("stringing-stop","miss")
    const missed = (await read()).seam
    assert.ok(Math.abs(missed.residual-.087942731)<1e-8)
    await press("stringing-snapshot")
    assert.equal((await read()).snapshot.acquired,false)
    assert.ok(await button("stringing-save").isDisabled())
    await press("return")
    await page.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view === prior, original)
    assert.deepEqual(await standing(),before)
    assert.equal(await root.locator("canvas").count(),1)

    await press("open","framing")
    await opened()
    await press("framing-panel","on-on")
    const instrument = (await read()).instrument
    assert.equal(instrument.eye.hit.inside,true)
    assert.ok(instrument.eye.hit.parameter > 0)
    assert.equal(instrument.light.hit.inside,false)
    assert.equal(instrument.half.extent,-.5)
    await press("on-on-step","1")
    await page.waitForFunction(() => JSON.parse(document.querySelector("#at-rest-aperture")
      .dataset.architectureReading).refused?.includes("Holding"))
    assert.equal((await read()).readback,null)
    assert.ok(await page.locator("#at-rest-on-on-weighting").isHidden())
    await press("return")
    await page.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view === prior, original)


    let drafting
    let onOn
    if (width === 1180) {
      await panel.locator(":scope > summary").press("Enter")
      await confirmNative()
      await architecture()
      await press("framing-panel","stringing")
      const earlierOccasion = (await read()).occasion
      const input = page.locator("#at-rest-native-string")
      await input.fill("TEST STRING")
      await press("stringing-save")
      const signedDraft = () => page.waitForFunction(() => {
        const reading = JSON.parse(document.querySelector("#at-rest-aperture").dataset.architectureReading ?? "null")
        return reading?.section === "stringing" && reading.material.draft === "TEST STRING" && reading.material.section
      })
      await signedDraft()
      const saved = (await read()).material
      assert.ok(saved.section.path.length > 2)
      assert.equal(saved.section.road,"ribbon-source-25")
      const stale = await page.locator("#at-rest-hook").evaluate((el, occasion) => {
        const app = window.liveSocket.owner(el).getHook(el).appliance
        return new Promise(resolve => app.sendPreference("at-rest-fashion-string", {text: "STALE", occasion}, resolve))
      }, earlierOccasion)
      assert.match(stale.refusal,/current authored revision|stale/)
      assert.deepEqual(await standing().then(s=>[s.turn,s.material_present]),[0,false])
      await page.reload()
      await ready()
      await architecture()
      await press("framing-panel","stringing")
      await signedDraft()
      assert.equal((await read()).material.draft_revision,saved.draft_revision)
      drafting = {revision:saved.draft_revision, road:saved.section.road, pocket:saved.pocket, recovered:true}

      const fixtureStanding = await standing()
      await press("framing-panel","successor")
      for (const key of ["floor","acquiredCeiling","approachingFloor","nextApproachingCeiling"]) {
        await press("successor-office",key)
        assert.equal((await read()).electedOffice,key)
      }
      const ceilingBefore = await read()
      const ceilingInput = page.locator("#at-rest-ceiling-string")
      await ceilingInput.fill("NEXT STRING")
      await press("successor-fashion")
      const prospect = await page.waitForFunction(() => JSON.parse(document.querySelector("#at-rest-aperture")
        .dataset.architectureReading).prospect).then(handle => handle.jsonValue())
      assert.deepEqual(prospect.target.a.center,[3,12,-2])
      assert.equal(prospect.target.key,"nextApproachingCeiling")
      assert.deepEqual(prospect.target.a.center,ceilingBefore.opening.next_approaching_ceiling)
      assert.equal(prospect.section.road,saved.section.road)
      assert.notEqual(prospect.revision,saved.draft_revision)
      assert.ok(prospect.section.head.source)
      assert.ok(prospect.section.tail.direction)
      assert.equal(prospect.closure,null)
      assert.equal(prospect.receipt,null)
      await press("successor-release")
      assert.deepEqual(await read(),ceilingBefore)
      assert.equal(await ceilingInput.inputValue(),"")
      assert.deepEqual(await standing(),fixtureStanding)
      drafting.ceiling = {offices:ceilingBefore.offices,prospect,exactRelease:true}
      await press("framing-panel","on-on")
      await page.waitForFunction(() => JSON.parse(document.querySelector("#at-rest-aperture")
        .dataset.view).center.join(",") === "3,2,-1.05")
      const fixtureView = await view()
      const hook = page.locator("#at-rest-hook")
      const enable = page.locator('#at-rest-sounding [data-sound="enable"]')
      await enable.press("Enter")
      await page.waitForFunction(() => document.querySelector("#at-rest-sounding [role=status]")
        .textContent === "SOUNDING enabled")
      await hook.evaluate(el => {
        const app = window.liveSocket.owner(el).getHook(el).appliance
        const play = app.sounding.play.bind(app.sounding)
        app.onOnAudio = {count:0, peak:0}
        app.sounding.play = (...args) => {
          play(...args)
          app.onOnAudio.count++
          const meterUntil = performance.now() + 200
          function meter() {
            app.onOnAudio.peak = Math.max(app.onOnAudio.peak, 10 ** (app.sounding.meter.getValue() / 20))
            if (performance.now() < meterUntil) requestAnimationFrame(meter)
          }
          requestAnimationFrame(meter)
        }
      })
      await press("on-on-step","1")
      const moved = await page.waitForFunction(() => JSON.parse(document.querySelector("#at-rest-aperture")
        .dataset.architectureReading).readback).then(handle => handle.jsonValue())
      assert.equal(moved.station,1)
      assert.ok(Math.abs(moved.fold - 9) < 1e-12)
      assert.ok(moved.grip.every((n,i) => Math.abs(n - [3.4,1.1,-1][i]) < 1e-12))
      assert.notDeepEqual(moved.section,moved.original)
      assert.ok(moved.return_residual < 1e-12)
      assert.equal(moved.subject.revision,saved.draft_revision)
      assert.equal(moved.subject.source.road,saved.section.road)
      assert.deepEqual(moved.tail,saved.section.tail)
      assert.deepEqual(moved.receivers.map(receiver => receiver.office),["TWO–THREE","THREE–FOUR"])
      assert.ok(moved.receivers.every(receiver => !receiver.mounted && receiver.returned.length === 2))
      await page.waitForFunction(() => window.liveSocket.owner(document.querySelector("#at-rest-hook"))
        .getHook(document.querySelector("#at-rest-hook")).appliance.onOnAudio.peak > 0)

      const controls = await hook.evaluate(async el => {
        const app = window.liveSocket.owner(el).getHook(el).appliance
        const bar = app.architecture.source.on_on.bar
        const token = app.onOnToken
        const request = (params) => new Promise(resolve => app.sendPreference("at-rest-on-on", {
          operation:"move", token, point:bar.center, side:"A", source:bar.source, ...params
        }, resolve))
        return {outer:await request({station:6}), duplicate:await request({station:1}),
          unrelated:await request({station:2,source:"table"}), stale:await request({station:2,token:"old"}),
          missed:await request({station:2,point:[3,1.1,-1.1]})}
      })
      assert.match(controls.outer.refusal,/signed Bar limits/)
      assert.match(controls.duplicate.refusal,/already at that station/)
      assert.match(controls.unrelated.refusal,/finite Bar contact/)
      assert.match(controls.stale.refusal,/stale/)
      assert.match(controls.missed.refusal,/finite Bar contact/)
      assert.ok(Object.values(controls).every(result => !result.selectioning && !result.reading))
      assert.deepEqual((await read()).readback,moved)
      const audio = await hook.evaluate(el => window.liveSocket.owner(el).getHook(el).appliance.onOnAudio)
      assert.equal(audio.count,1)
      await canvas.scrollIntoViewIfNeeded()
      await canvas.hover()
      await page.mouse.wheel(0,80)
      await page.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view !== prior, fixtureView)
      await press("on-on-return")
      await page.waitForFunction(() => !JSON.parse(document.querySelector("#at-rest-aperture")
        .dataset.architectureReading).readback)
      await page.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view === prior, fixtureView)
      assert.deepEqual(await standing(),fixtureStanding)

      const points = await hook.evaluate(el => {
        const app = window.liveSocket.owner(el).getHook(el).appliance
        const {center,endpoints:[,toward]} = app.architecture.source.on_on.bar
        return [center,toward].map(point => {
          const bounds = app.canvas.getBoundingClientRect()
          const ndc = app.camera.position.clone().fromArray(point).project(app.camera)
          return [bounds.left + (ndc.x + 1) * bounds.width / 2, bounds.top + (1 - ndc.y) * bounds.height / 2]
        })
      })
      const [[x,y],[endX,endY]] = points
      const to = [x + (endX - x) / 3,y + (endY - y) / 3]
      await page.mouse.move(x,y)
      await page.mouse.down()
      await page.mouse.move(...to)
      assert.equal((await read()).readback,null)
      await hook.evaluate(el => {
        const app = window.liveSocket.owner(el).getHook(el).appliance
        assertCapture(app)
        app.aperture.dispatchEvent(new PointerEvent("pointercancel", {pointerId:app.onOnDrag.id}))
        function assertCapture(app) {
          if (!app.onOnDrag || !app.aperture.hasPointerCapture(app.onOnDrag.id))
            throw new Error("ON-ON did not capture the selected Bar contact")
        }
      })
      await page.mouse.up()
      assert.equal((await read()).readback,null)
      assert.equal(await hook.evaluate(el => window.liveSocket.owner(el).getHook(el).appliance.onOnAudio.count),1)
      await page.mouse.move(x,y)
      await page.mouse.down()
      await page.mouse.move(...to)
      await page.mouse.up()
      const drawn = await page.waitForFunction(() => JSON.parse(document.querySelector("#at-rest-aperture")
        .dataset.architectureReading).readback).then(handle => handle.jsonValue())
      assert.equal(drawn.station,1)
      assert.ok(Math.abs(drawn.contact[0] - instrument.bar.center[0]) < .06)
      assert.deepEqual(drawn.contact.slice(1),instrument.bar.center.slice(1))
      onOn = {movement:moved, controls, audio, capturedPointer:drawn.contact, canceledSilent:true,
        exactReturn:true, standing:fixtureStanding}

      await press("on-on-scan")
      const baselineScan = await page.waitForFunction(() => JSON.parse(document.querySelector("#at-rest-aperture")
        .dataset.architectureReading).scan).then(handle => handle.jsonValue())
      assert.match(baselineScan.refusal,/misses the finite Crossing/)
      assert.equal(baselineScan.receipt,null)
      assert.deepEqual((await read()).readback,drawn)
      await press("closure-begin")
      const waitClosure = () => page.waitForFunction(() => JSON.parse(document.querySelector("#at-rest-aperture")
        .dataset.architectureReading).closure).then(handle => handle.jsonValue())
      const starting = await waitClosure()
      assert.deepEqual(starting.held,drawn.subject)
      assert.deepEqual(starting.fit.a,[3,6,-2])
      assert.ok(starting.fit.b.every((value,i) => Math.abs(value - [6,3.02,-5.6][i]) < 1e-12))
      assert.deepEqual(starting.fit.normals,{a:[[0,1,0],[0,-1,0]],b:[[0,0,-1],[0,0,1]]})
      assert.deepEqual(starting.fit.inside,[.3,.2])
      assert.ok(Math.abs(starting.fit.contact_area - .0464) < 1e-12)
      assert.equal(starting.fit.mounted,null)
      assert.equal(starting.fit.receipt,null)
      assert.equal(starting.ceiling.qualification.qualified,false)
      assert.equal(starting.opening.mounted_entry,null)
      const settle = async (action,value) => {
        await press(action,value)
        await page.waitForFunction(() => !window.liveSocket.owner(document.querySelector("#at-rest-hook"))
          .getHook(document.querySelector("#at-rest-hook")).appliance.onOnRequest)
        return read()
      }
      const holds = []
      const relations = ["from","through","toward"]
      for (const [i, name] of relations.entries()) {
        const held = (await settle("closure-hold",name)).closure
        assert.equal(held.hold,name)
        assert.ok(await button("closure-shift",`${name}:1`).isDisabled())
        for (const other of relations.filter(relation => relation !== name))
          await settle("closure-shift",`${other}:1`)
        const shifted = (await waitClosure()).relations
        assert.deepEqual(shifted[i],held.relations[i])
        assert.equal(shifted.filter((relation,index) => relation.index !== held.relations[index].index).length,2)
        holds.push({held:name,before:held.relations,after:shifted})
      }
      const nativeRefusal = await hook.evaluate(async el => {
        const app = window.liveSocket.owner(el).getHook(el).appliance
        const send = params => new Promise(resolve => app.sendPreference("at-rest-on-on", {
          operation:"closure", token:app.onOnToken, ...params
        }, resolve))
        return {stale:await send({action:"hold",value:"from",token:"stale"}),
          held:await send({action:"shift",relation:"toward",delta:1})}
      })
      assert.match(nativeRefusal.stale.refusal,/current signed ON-ON/)
      assert.match(nativeRefusal.held.refusal,/held TOWARD reference/)
      assert.equal((await settle("closure-reclasp")).closure.reclasp,true)
      const first = (await settle("closure-fit","first")).closure
      assert.equal(first.selected,"first")
      assert.ok(first.fit.carriers.first.centered_clear)
      const offset = await settle("closure-fit","offset")
      assert.match(offset.refused,/interferes with both collars/)
      assert.deepEqual(offset.closure,first)
      const coincident = await settle("closure-fit","coincident")
      assert.match(coincident.refused,/Coincident Footings occupy the shared section/)
      assert.deepEqual(coincident.closure,first)
      const second = (await settle("closure-fit","second")).closure
      assert.equal(second.selected,"second")
      assert.ok(second.fit.carriers.second.centered_clear)
      const half = (await settle("closure-half")).closure
      assert.equal(half.light.local_height,11/12)
      const full = (await settle("closure-half")).closure
      assert.equal(full.light.local_height,1)
      assert.equal(full.light.qualified,false)
      assert.ok(full.light.crossing.parameter < 0)
      const boundary = full.receiving_boundary
      assert.equal(boundary.carrier,"snail-radial-arc-v1/24")
      assert.equal(boundary.door.id,"ROOMING/01")
      assert.ok(boundary.door.floorSource)
      assert.equal(boundary.pocket,full.held.pocket)
      assert.equal(boundary.shared.separation,0)
      assert.ok(boundary.shared.ceiling.receiving_normal.a.every((value,index) => value === [0,-1,0][index]))
      assert.ok(boundary.shared.flooring.receiving_normal.a.every((value,index) => value === [0,1,0][index]))
      assert.ok(boundary.shared.trial_mouth.residual < 1e-12)
      assert.equal(boundary.shared.flooring.mounted_entry,null)
      assert.equal(boundary.support.installed,null)
      assert.equal(boundary.support.receipt,null)
      assert.ok(boundary.light.incidence.parameter < 0)
      assert.equal(boundary.passage.survey.inlet_axis_incidence,null)
      assert.ok(boundary.passage.survey.inlet_rise > 4)
      assert.equal(boundary.passage.support.installed_face,null)
      assert.ok(boundary.passage.support.stock_candidates.every(stock => stock.bound_separation > 0))
      assert.equal(boundary.passage.light.fixed.forward_inside,false)
      assert.equal(boundary.passage.light.installed_scan,null)
      assert.deepEqual(full.six,starting.six)
      const encompassing = full.encompassing
      assert.equal(encompassing.road.identity,saved.section.road)
      assert.equal(encompassing.held.revision,saved.draft_revision)
      assert.deepEqual(encompassing.letters.map(letter => letter.letter).join(""),"THEPUBLICSITUATIONMACHINE")
      assert.deepEqual(encompassing.letters.map(letter => letter.id),Array.from({length:25},(_,i)=>`inscription-letter-${i+1}`))
      assert.deepEqual(encompassing.relations.receiving.a,[...encompassing.relations.excursion.a].reverse())
      assert.equal(encompassing.inherited_entry.prepared,false)
      assert.equal(encompassing.scan_receipt,null)
      assert.equal(encompassing.landing_receipt,null)
      await page.locator("#at-rest-closure-letter").selectOption("16")
      await page.waitForFunction(() => JSON.parse(document.querySelector("#at-rest-aperture")
        .dataset.architectureReading).closure.letter === 16)
      const electedLetter = (await read()).closure.encompassing.letters[15]
      assert.equal(electedLetter.letter,"I")
      assert.notDeepEqual(electedLetter.glyph.a,electedLetter.toes.a[0])
      assert.equal(encompassing.projection.humanFraction,null)
      assert.deepEqual(electedLetter.projected_glyph,electedLetter.glyph.a)
      assert.ok(full.fit.nearest_stock.bound_separation > 0)
      await page.locator("#at-rest-closure-letter").selectOption("1")
      await page.waitForFunction(() => JSON.parse(document.querySelector("#at-rest-aperture")
        .dataset.architectureReading).closure.letter === 1)
      const premature = await settle("closure-entry")
      assert.match(premature.refused,/Machine Piece needs a signed, loaded Needle–Collar–receiver/)
      assert.deepEqual(premature.closure,full)
      assert.deepEqual(await standing(),fixtureStanding)
      const scan = await settle("on-on-scan")
      assert.match(scan.scan.refusal,/behind its origin/)
      assert.equal(scan.scan.receipt,null)
      assert.deepEqual(scan.closure,full)
      const sequences = []
      for (const relation of ["alongside","within"]) {
        assert.equal((await settle("closure-arrange",relation)).closure.sequence,null)
        const reading = (await settle("closure-fit","second")).closure
        const sequence = reading.sequence
        assert.equal(sequence.arrangement,relation)
        assert.notEqual(sequence.standing.address,sequence.incoming.address)
        assert.equal(sequence.standing.interval[1],sequence.incoming.interval[1])
        assert.equal(sequence.same_door_qualified,false)
        assert.ok(sequence.sweep.nearest_stock.bound_separation > 0)
        assert.equal(sequence.sweep.installed_standing_clear,null)
        sequences.push(sequence)
      }
      const [alongside, within] = sequences.map(sequence => sequence.trial_neighbour)
      assert.notEqual(alongside.standing_pocket,alongside.incoming_pocket)
      assert.equal(alongside.translation_clear,true)
      assert.equal(alongside.contact_interval,null)
      assert.equal(within.parent,within.standing_pocket)
      assert.equal(within.translation_clear,false)
      assert.ok(within.contact_interval[0] < 0 && within.contact_interval[1] > 0)
      assert.equal(alongside.installed_clear,null)
      assert.equal(within.installed_clear,null)
      const forward = (await settle("closure-facet","toward135")).closure
      await page.waitForFunction(expected => JSON.parse(document.querySelector("#at-rest-aperture")
        .dataset.view).eye.every((value,i) => Math.abs(value - expected[i]) < 1e-10), forward.facets.toward135.origin)
      const reverse = (await settle("closure-facet","toward45")).closure
      await page.waitForFunction(expected => JSON.parse(document.querySelector("#at-rest-aperture")
        .dataset.view).eye.every((value,i) => Math.abs(value - expected[i]) < 1e-10), reverse.facets.toward45.origin)
      assert.equal(forward.facet_direction,"toward135")
      assert.equal(reverse.facet_direction,"toward45")
      assert.deepEqual(forward.facets,reverse.facets)
      for (const key of ["toward135","toward45"]) {
        assert.ok(forward.facets[key].hit.inside)
        assert.ok(forward.facets[key].hit.parameter > 0)
      }
      assert.equal(forward.facets.displaced_control.inside,false)
      const bodily = (await settle("closure-body")).closure
      assert.equal(bodily.body_regard,true)
      assert.deepEqual(bodily.encompassing.body.retained_tail,saved.section.tail)
      assert.ok(bodily.encompassing.body.issued_extent > 0)
      assert.ok(bodily.encompassing.body.remaining_road > 0)
      assert.equal(bodily.encompassing.body.pressure_transfer,null)
      const turned = (await settle("closure-head","25")).closure
      const body = turned.encompassing.body
      assert.equal(turned.head_turn,25)
      assert.notDeepEqual(body.regards[0].eye.origin,body.regards[25].eye.origin)
      assert.deepEqual(body.regards[0].sacral,body.regards[25].sacral)
      assert.deepEqual(body.retained_tail,bodily.encompassing.body.retained_tail)
      assert.equal(body.issued_extent,bodily.encompassing.body.issued_extent)
      assert.deepEqual((await settle("closure-head","0")).closure,bodily)
      await settle("closure-body")
      await settle("closure-fit","second")
      await settle("closure-half")
      await settle("closure-half")
      const selectedScan = await settle("on-on-scan")
      const beforeToy = await view()
      const toy = await openFurnishing("toy")
      assert.equal(toy.rail.station.id,"vertical-rail-3")
      assert.equal(toy.rail.station.ordinal,"THREE")
      assert.equal(toy.rail.seat.inscription,"Traversaling Seat")
      assert.ok(Math.abs(Math.hypot(...toy.rail.seat.half[0].map((value,i) => value - toy.rail.seat.half[1][i])) - .5) < 1e-12)
      assert.equal(toy.held.draft_revision,saved.draft_revision)
      assert.equal(toy.held.on_on_station,1)
      await press("furnishing-return")
      await page.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view === prior,beforeToy)
      assert.deepEqual(await read(),selectedScan)

      const heldTables = await openFurnishing("tables")
      assert.deepEqual(heldTables.held,toy.held)
      await press("furnishing-pivot","yt:1")
      assert.deepEqual((await furnished()).held,toy.held)
      const priorTables = await furnished()
      const tableGauge = await openFurnishing("gauge")
      assert.deepEqual(tableGauge.held,heldTables.held)
      await press("furnishing-return")
      assert.deepEqual(await furnished(),priorTables)
      await press("furnishing-return")
      assert.deepEqual(await read(),selectedScan)

      assert.equal(await panel.locator('[data-architecture="furnishing-open"][data-value="pedal"]').count(),0)
      const pedalRefusal = await hook.evaluate(el => {
        const app = window.liveSocket.owner(el).getHook(el).appliance
        return new Promise(resolve => app.hook.pushEvent("at-rest-bounded-furnishing", {mode:"pedal"}, resolve))
      })
      assert.match(pedalRefusal.refusal,/withdrawn.*Projectioning Cross/)
      assert.deepEqual(await read(),selectedScan)
      assert.deepEqual(await standing(),fixtureStanding)
      onOn.bounded = {baselineScan,closureScan:scan.scan,toy,heldTableSource:heldTables.held,
        pedalRefusal:pedalRefusal.refusal,exactReturn:true}
      assert.equal(await hook.evaluate(el => window.liveSocket.owner(el).getHook(el).appliance.onOnAudio.count),2)
      const back = await settle("on-on-return")
      assert.equal(back.closure,null)
      assert.equal(back.readback,null)
      await page.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view === prior, fixtureView)
      assert.deepEqual(await standing(),fixtureStanding)
      onOn.closure = {starting,holds,nativeRefusal,offset:offset.refused,coincident:coincident.refused,
        half:half.light,full,premature:premature.refused,sequences,facets:forward.facets,
        body:bodily.encompassing.body,exactReturn:true,standing:fixtureStanding}

      await press("framing-panel","diorama")
      await press("framing-seat")
      await page.waitForFunction(() => JSON.parse(document.querySelector("#at-rest-aperture")
        .dataset.view).center.join(",") === "3.6,1.8,-2.6")
      const seatView = await view()
      const seatOrigin = (await read()).seat
      const regardPocket = async (index) => {
        await press("seat-receiver",String(index))
        return page.waitForFunction(index => {
          const seat = JSON.parse(document.querySelector("#at-rest-aperture").dataset.architectureReading).seat
          return seat && seat.pocket === seat.receivers[index].key &&
            document.querySelector("#at-rest-architecture-status").textContent.includes("signed Seat depth") && seat
        }, index).then(handle => handle.jsonValue())
      }
      const firstSeat = await regardPocket(0)
      const secondSeat = await regardPocket(1)
      assert.notEqual(secondSeat.pocket,firstSeat.pocket)
      assert.deepEqual(firstSeat.from_here,secondSeat.from_here)
      assert.deepEqual(firstSeat.wedgings,secondSeat.wedgings)
      assert.equal(secondSeat.wedgings.length,2)
      assert.equal(firstSeat.mounted,false)
      assert.equal(secondSeat.mounted,false)
      assert.ok(Math.abs(secondSeat.seat_chord - .955248659) < 1e-9)
      const seatReceivers = [firstSeat.receivers[0],secondSeat.receivers[1]]
      assert.deepEqual(seatReceivers.map(receiver => receiver.native_receipt),[true,false])
      for (const receiver of seatReceivers) {
        assert.ok(Math.abs(receiver.flat_diagonal - Math.SQRT2) < 1e-12)
        assert.ok(receiver.seat_forward.parameter < 0)
        assert.equal(receiver.seat_forward.inside,false)
        assert.equal(receiver.seat_return.inside,false)
        assert.equal(receiver.monitor_through,false)
        assert.ok(receiver.target.every((value,i) => Math.abs(value - receiver.target_return[i]) < 1e-12))
      }
      const origin = page.locator("#at-rest-standing-origin")
      assert.ok(await origin.isVisible())
      assert.match(await origin.textContent(), /^FROM HERE · /)
      const badSeat = await hook.evaluate(async el => {
        const app = window.liveSocket.owner(el).getHook(el).appliance
        const address = app.architecture.seatReading.pocket
        const send = data => new Promise(resolve => app.hook.pushEvent("at-rest-seat-back", {
          address, scope:app.context.scope, geometry_revision:app.context.geometry_revision,
          receiver_revision:app.context.receiver_revision, ...data
        }, resolve))
        return {unrelated:await send({address:"unrelated"}), stale:await send({receiver_revision:[]})}
      })
      assert.match(badSeat.unrelated.refusal,/signed ROOMING/)
      assert.match(badSeat.stale.refusal,/stale/)
      assert.deepEqual((await read()).seat,secondSeat)
      const arrangements = () => hook.evaluate(el => {
        const app = window.liveSocket.owner(el).getHook(el).appliance
        return new Promise(resolve=>app.sendPreference("at-rest-context",{},reply=>resolve(reply.arrangements)))
      })
      const arrangementsBefore = await arrangements()
      const beforeGauge = await view()
      const gauge = await openFurnishing("gauge")
      assert.equal(gauge.gauge.station.station,"toy-box/rail/gauge/gauge")
      assert.equal(gauge.gauge.station.thing,"gauge")
      assert.deepEqual(gauge.gauge.perch.origin,[1.97,3.91,-1])
      assert.equal(gauge.held.draft_revision,saved.draft_revision)
      assert.equal(gauge.held.pocket,firstSeat.pocket)
      assert.equal(gauge.gauge.receipt,null)
      const request = (params) => hook.evaluate((el,extra)=>{
        const app = window.liveSocket.owner(el).getHook(el).appliance
        const {station,thingId,source,purpose} = app.element("toy-gauge").dataset
        return new Promise(resolve => app.hook.pushEvent("at-rest-bounded-furnishing", {
          mode:"gauge",station,thing:thingId,source,purpose,request:101,scope:app.context.scope,
          receiver_revision:app.context.receiver_revision,geometry_revision:app.context.geometry_revision,...extra
        },resolve))
      }, params)
      const wrong = await request({thing:"table"})
      const staleScope = await request({scope:"old"})
      assert.equal(wrong.request,101)
      assert.match(wrong.refusal,/registered Gauge station/)
      assert.match(staleScope.refusal,/earlier Standing/)
      await press("furnishing-gauge","up")
      await press("furnishing-gauge","pivot")
      await press("furnishing-gauge","bearing")
      await press("furnishing-gauge","full")
      assert.equal((await furnished()).variance.remaining,0)
      await press("furnishing-gauge","refusal")
      const priorGauge = await furnished()
      assert.equal(priorGauge.controls.address,13)
      assert.equal(priorGauge.controls.pivot,15)
      assert.equal(priorGauge.finite.interior,false)
      assert.ok(priorGauge.finite.edgeMargin<0)
      await button("furnishing-open","gauge").tap()
      await page.waitForFunction(() => window.liveSocket.owner(document.querySelector("#at-rest-hook"))
        .getHook(document.querySelector("#at-rest-hook")).appliance.furnishingHistory.length === 2)
      assert.deepEqual(await furnished(),priorGauge)
      await press("furnishing-gauge","return")
      assert.equal((await furnished()).controls.address,12)
      await press("furnishing-return")
      assert.deepEqual(await furnished(),priorGauge)
      await canvas.focus()
      for (let i=0;i<18;i++) await canvas.press("Shift+ArrowRight")
      await page.waitForFunction(() => /Gauge (occluded|outside the aperture)/.test(
        document.querySelector("#at-rest-standing-origin").textContent))
      assert.deepEqual(await furnished(),priorGauge)
      await press("furnishing-return")
      await page.waitForFunction(prior=>document.querySelector("#at-rest-aperture").dataset.view===prior,beforeGauge)
      assert.deepEqual((await read()).seat,secondSeat)
      assert.ok(await button("furnishing-open","gauge").evaluate(el => el === document.activeElement))
      assert.deepEqual(await standing(),fixtureStanding)
      assert.deepEqual(await arrangements(),arrangementsBefore)

      await hook.evaluate(el=>{
        const app = window.liveSocket.owner(el).getHook(el).appliance
        const send = app.sendPreference.bind(app)
        app.sendPreference = (event,data,reply) => send(event,data,value=>{
          if (event === "at-rest-bounded-furnishing" && data.mode === "gauge") app.lateGauge = () => reply(value)
          else reply(value)
        })
        app.restoreBoundedSend = () => { app.sendPreference = send }
      })
      await press("furnishing-open","gauge")
      await page.waitForFunction(() => window.liveSocket.owner(document.querySelector("#at-rest-hook"))
        .getHook(document.querySelector("#at-rest-hook")).appliance.lateGauge)
      await button("furnishing-open","gauge").press("Escape")
      await hook.evaluate(el=>{
        const app = window.liveSocket.owner(el).getHook(el).appliance
        app.restoreBoundedSend()
      })
      assert.equal(await furnished(),null)
      assert.deepEqual((await read()).seat,secondSeat)
      await openFurnishing("gauge")
      await press("furnishing-gauge","down")
      const laterGauge = await furnished()
      await hook.evaluate(el=>window.liveSocket.owner(el).getHook(el).appliance.lateGauge())
      assert.deepEqual(await furnished(),laterGauge)
      await press("furnishing-return")
      const audioReplay = await hook.evaluate(el=>{
        const app = window.liveSocket.owner(el).getHook(el).appliance
        const sound = app.sounding
        const before = app.onOnAudio.count
        const a = {kind:"Selectioning",sound:"THUMP/CLUNK",scope:app.context.scope,sequence:sound.selectionSequence+1,id:"a"}
        const b = {...a,id:"b",sequence:a.sequence+1}
        for (const event of [a,a,b,a,{...b,sequence:b.sequence+1,scope:"old"}]) sound.selection(event)
        return app.onOnAudio.count-before
      })
      assert.equal(audioReplay,2)
      onOn.gauge = {priorGauge,gauge,wrong,staleScope,canceledLateReply:true,exactReturn:true,audioReplay}
      await canvas.scrollIntoViewIfNeeded()
      await canvas.hover()
      await page.mouse.wheel(0,60)
      await page.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view !== prior, seatView)
      await press("seat-return")
      assert.deepEqual((await read()).seat,seatOrigin)
      await page.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view === prior, seatView)
      assert.deepEqual(await standing(),fixtureStanding)
      onOn.seat = {receivers:seatReceivers,fromHere:secondSeat.from_here,seatChord:secondSeat.seat_chord,
        badSeat,exactReturn:true}
    }
    let groundward
    if ([1180,390].includes(width)) {
      if (await panel.evaluate(el => el.open)) await panel.locator(":scope > summary").press("Enter")
      if (width === 390) await confirmNative()
      const things = page.locator("#at-rest-things")
      await things.locator("summary").first().press("Enter")
      await things.locator('button[data-thing="ninth-perch"]').press("Enter")
      const opener = page.locator("#at-rest-groundward-open")
      await opener.waitFor()
      const heldView = await view()
      const heldStanding = await standing()
      const sourcePanel = page.locator("#at-rest-groundward")
      const title = sourcePanel.locator("#at-rest-groundward-title")
      await opener.press("Enter")
      await sourcePanel.getByRole("button",{name:"Garden Situationing",exact:true}).click()
      await title.waitFor({state:"hidden"})
      await sourcePanel.getByRole("button",{name:"Garden Notes",exact:true}).click()
      await title.waitFor()
      assert.equal(await title.textContent(),"Garden Notes")
      const source = await sourcePanel.locator("#at-rest-groundward-source").textContent()
      assert.match(source,/Originating File · personal · priv\/grounding\/garden-notes\.txt · sha256:[0-9a-f]{64}/)
      assert.ok((await sourcePanel.locator("#at-rest-groundward-preview").textContent()).length > 0)
      await sourcePanel.getByRole("button",{name:"Parent Folder",exact:true}).press("Enter")
      await sourcePanel.getByRole("heading",{name:"My personal Folder",exact:true}).waitFor()
      assert.equal(await sourcePanel.locator("#at-rest-groundward-preview").textContent(),"")
      await sourcePanel.getByRole("button",{name:"Return",exact:true}).press("Enter")
      await sourcePanel.waitFor({state:"hidden"})
      await page.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view === prior, heldView)
      assert.equal(await aperture.getAttribute("data-selected"),"ninth-perch")
      assert.deepEqual(await standing(),heldStanding)
      assert.ok(await opener.evaluate(el => el === document.activeElement))
      await opener.press("Enter")
      await sourcePanel.getByRole("button",{name:"Garden Situationing",exact:true}).press("Enter")
      const hookup = page.locator("#at-rest-hook")
      await hookup.evaluate(el => {
        const app = window.liveSocket.owner(el).getHook(el).appliance
        const original = app.hook.pushEvent.bind(app.hook)
        app.hook.pushEvent = (event, data, reply) => original(event, data, result => {
          if (event === "at-rest-groundward" && data.action === "file" && !app.deliverFile) {
            app.deliverFile = () => reply(result)
          } else reply(result)
        })
      })
      await sourcePanel.getByRole("button",{name:"Garden Notes",exact:true}).press("Enter")
      await page.waitForFunction(() => {
        const el = document.querySelector("#at-rest-hook")
        return !!window.liveSocket.owner(el).getHook(el).appliance.deliverFile
      })
      await page.keyboard.press("Escape")
      await sourcePanel.waitFor({state:"hidden"})
      await hookup.evaluate(el => window.liveSocket.owner(el).getHook(el).appliance.deliverFile())
      assert.equal(await title.textContent(),"")
      assert.ok(await opener.evaluate(el => el === document.activeElement))
      await opener.press("Enter")
      await sourcePanel.getByRole("button",{name:"Garden Situationing",exact:true}).press("Enter")
      await sourcePanel.getByRole("button",{name:"Garden Notes",exact:true}).press("Enter")
      await title.waitFor()
      assert.equal(await title.textContent(),"Garden Notes")
      await page.evaluate(() => window.liveSocket.disconnect())
      await sourcePanel.waitFor({state:"hidden"})
      await page.evaluate(() => window.liveSocket.connect())
      await ready()
      await page.waitForFunction(() => {
        const el = document.querySelector("#at-rest-hook")
        return !window.liveSocket.owner(el).getHook(el).appliance.contextRequest
      })
      await opener.press("Enter")
      await sourcePanel.getByRole("button",{name:"Garden Situationing",exact:true}).press("Enter")
      await sourcePanel.getByRole("button",{name:"Garden Notes",exact:true}).press("Enter")
      await title.waitFor()
      await sourcePanel.getByRole("button",{name:"Use File for Stringing",exact:true}).press("Enter")
      await sourcePanel.waitFor({state:"hidden"})
      assert.deepEqual(await standing(),heldStanding)
      await architecture()
      await press("framing-panel","stringing")
      assert.match(await page.locator("#at-rest-native-string-source").textContent(),/Garden Notes/)
      const draftText = "Synthetic consolidated Stringing"
      await page.locator("#at-rest-native-string").fill(draftText)
      await press("stringing-save")
      await page.waitForFunction(text => {
        const packet = JSON.parse(document.querySelector("#at-rest-aperture").dataset.architectureReading ?? "null")
        return packet?.material?.draft === text && packet.material.draft_source?.id === "garden-notes"
      }, draftText)
      assert.equal((await standing()).turn,heldStanding.turn)
      groundward = {source, exactContextualReturn:true, standingUnchanged:true,
        pendingEscape:true, lateReplyDropped:true, reconnect:true, authoredDraftSource:true}
      if (width === 1180) {
        const profileName = "console-" + randomUUID().slice(0,8)
        const passphrase = randomUUID()
        const credentials = async (target, password, action) => {
          const details = target.locator("#steward-profile")
          if (!await details.evaluate(el => el.open)) await details.locator(":scope > summary").press("Enter")
          await target.locator("#profile_name").fill(profileName)
          await target.locator("#profile_password").fill(password)
          await Promise.all([target.waitForNavigation(), details.locator(`button[value="${action}"]`).click()])
        }
        await credentials(page,passphrase,"appoint")
        await page.locator('#at-rest[data-identity="recognized"]').waitFor()
        const authenticated = await standing()
        const fresh = await browser.newPage({viewport:{width,height}})
        await fresh.goto(url)
        await fresh.locator('#at-rest[data-identity="fresh"]').waitFor()
        await credentials(fresh,"incorrect test passphrase","return")
        await fresh.locator("#groundward-return-objection").waitFor()
        await credentials(fresh,passphrase,"return")
        await fresh.locator('#at-rest[data-identity="recognized"]').waitFor()
        const recovered = JSON.parse(await fresh.locator("#at-rest").getAttribute("data-standing"))
        assert.deepEqual(recovered,authenticated)
        await fresh.locator(".phx-connected #at-rest-aperture[data-renderer=three]").waitFor()
        await fresh.locator("#at-rest-architecture > summary").press("Enter")
        await fresh.locator('[data-architecture="open"][data-value="framing"]:visible').press("Enter")
        await fresh.locator('[data-architecture="framing-panel"][data-value="stringing"]:visible').press("Enter")
        assert.equal(await fresh.locator("#at-rest-native-string").inputValue(),draftText)
        assert.match(await fresh.locator("#at-rest-native-string-source").textContent(),/Garden Notes/)
        await fresh.locator('[data-architecture="framing-panel"][data-value="on-on"]:visible').press("Enter")
        await fresh.locator('[data-architecture="on-on-step"][data-value="1"]:visible').press("Enter")
        const weight = fresh.locator("#at-rest-on-on-weighting")
        await weight.filter({hasText:"Machine Piece 3 · COB 1 · Conjoint 4"}).waitFor()
        assert.match(await weight.textContent(),/View A.*Operative load held/)
        await fresh.locator("#at-rest-on-on-reciprocal").press("Enter")
        await weight.filter({hasText:"View B"}).waitFor()
        await fresh.locator("#at-rest-on-on-return").press("Enter")
        await weight.waitFor({state:"hidden"})
        if (process.env.PSM_CONSOLIDATED_RESTART_DIRECTORY) {
          const directory = process.env.PSM_CONSOLIDATED_RESTART_DIRECTORY
          const snapshot = {build, standing:recovered, draft:draftText,
            storage:await fresh.context().storageState()}
          await writeFile(join(directory,"restart.json"), JSON.stringify(snapshot), {mode:0o600})
        }
        await fresh.close()
        await page.reload()
        await page.locator('#at-rest[data-identity="return_required"]').waitFor()
        assert.equal((await standing()).turn,null)
        groundward.namedReturn = {exactStanding:true, savedDraft:true, wrongCredential:true, expiredEntrance:true}
      }
    }
    assert.deepEqual(errors,[])
    results.push({viewport:[width,height], divisions:diorama.divisions, corners:4, twoWedgings:seat.wedgings.length,
      footings:coiling.footings, commonAperture:coiling.interference, prospectiveClosure:next.ceiling,
      prospectiveOpening:next.opening, pockets:next.pockets, seamContact:contact.point, seamMiss:missed.residual,
      drafting, onOn, groundward, tableRegards:{angle:tables.angle, holds:reciprocal.pivots, faces:reciprocal.tables,
        projection:tableProjection, upbearing:upbearing.course.camera, exactReturn:true},
      exactReturn:true, standing:before})
    await page.close()
  }
} finally { await browser.close() }
console.log(JSON.stringify({build, results}, null, 2))
