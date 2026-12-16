import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4402/machine/at-rest"
const build = process.env.THIRTIETH_EXPECT_BUILD
assert.match(build, /^[a-f0-9]{40}$/)
const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
const cases = []

try {
  for (const [width,height,touch] of [[1280,920,false],[390,844,true],[844,390,true]]) {
    if (process.env.PSM_VIEWPORT_WIDTH && Number(process.env.PSM_VIEWPORT_WIDTH) !== width) continue
    const page = await browser.newPage({viewport:{width,height},hasTouch:touch})
    const errors = [], events = [], loads = []
    page.on("pageerror", error => errors.push(error.message))
    page.on("domcontentloaded", () => loads.push(page.url()))
    page.on("websocket", socket => socket.on("framesent", ({payload}) => {
      const message = JSON.parse(payload.toString())
      if (message[3] === "event") events.push(message[4].event)
    }))
    const element = id => page.locator("#at-rest-" + id)
    const panel = element("conjoint")
    const summary = panel.locator(":scope > summary")
    const canvas = element("canvas")
    const action = name => panel.locator('[data-conjoint-action="' + name + '"]')
    const press = button => touch ? button.tap() : button.click()
    const app = (mode, data) => element("hook").evaluate((element, {mode,data}) => {
      const appliance = window.liveSocket.owner(element).getHook(element).appliance
      if (mode === "intercept") {
        const original = appliance.sendPreference
        appliance.sendPreference = function(event, packet, callback) {
          if (event !== "at-rest-conjoint" || packet.action !== "elect") return original.call(this,event,packet,callback)
          appliance.sendPreference = original
          original.call(this, event, packet, reply => {
            window.releaseConjoint = () => { delete window.releaseConjoint; callback(reply) }
          })
        }
        return
      }
      if (mode === "packet") {
        const context = appliance.context
        return new Promise(resolve => appliance.hook.pushEvent("at-rest-conjoint", {
          action:"elect", source:context.selected.source, revision:appliance.root.dataset.build,
          receiver_revision:context.receiver_revision, geometry_revision:context.geometry_revision,
          scope:context.scope, ...data
        }, resolve))
      }
      if (mode === "interrupt") return window.liveSocket.socket.conn.close(4001, "witness transport interruption")
      return new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(() => resolve({
        pose: JSON.parse(appliance.aperture.dataset.view),
        standing: appliance.context.standing,
        receiver: appliance.context.receiver_revision,
        aperture: appliance.context.geometry_revision,
        token: appliance.conjointRegard.token,
        geometryObjects: appliance.conjointRegard.geometry?.children.map(item => item.uuid)
      }))))
    }, {mode,data})
    const chart = value => panel.and(page.locator('[data-chart="' + value + '"]')).waitFor()
    const captureDelay = () => page.waitForFunction(() => Boolean(window.releaseConjoint))
    const resolveDelay = () => page.evaluate(() => window.releaseConjoint())
    const focus = () => summary.evaluate(node => document.activeElement === node)

    assert.equal((await page.goto(entrance)).status(),200)
    await page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"),build)
    await element("things").locator(":scope > summary").press("Enter")
    await element("thing-list").locator('[data-thing="ninth-perch"]').press("Enter")
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()

    const initial = await app("snapshot")
    const startEvents = events.length
    assert.match((await app("packet",{scope:"foreign"})).refusal,/current signed NINTH/)
    assert.match((await app("packet",{revision:"stale"})).refusal,/current signed NINTH/)
    await app("intercept")
    await press(summary)
    await captureDelay()
    await canvas.press("ArrowRight")
    const later = await app("snapshot")
    assert.notDeepEqual(later.pose,initial.pose)
    await resolveDelay()
    await chart("A")
    assert.deepEqual((await app("snapshot")).pose,later.pose)

    const needle = panel.locator("[data-conjoint-needle]")
    await press(needle.locator(":scope > summary"))
    await needle.getByText(/MEDIUM CASE · MEDIUM SHOE · STEADY PLUS STEADY/).waitFor()
    assert.equal(await needle.locator("li").count(),5)
    const support = needle.locator("[data-support-section]")
    const supportStatus = needle.locator("[data-support-status]")
    for (let i = 0; i < 3; i++) {
      if (width === 844) await support.nth(i).press("Enter")
      else await press(support.nth(i))
      await supportStatus.getByText(/Section extends beyond support/).waitFor()
      assert.equal(await support.nth(i).getAttribute("aria-pressed"),"true")
    }
    assert.match(await supportStatus.textContent(),/-0.0297902 · -0.0313510/)
    assert.deepEqual(await element("hook").evaluate(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      const c = app.conjointRegard
      const triangle = c.supports[2].faces[0].signed
      triangle.reverse()
      const reversed = c.inspectSupport(2)
      triangle.reverse()
      const source = c.entry.source
      c.entry.source = "foreign"
      const changed = c.inspectSupport(2)
      c.entry.source = source
      return [reversed,changed,c.inspectSupport(2)]
    }),[false,false,true])
    const hits = await element("hook").evaluate(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      const c = app.conjointRegard, mesh = c.supportMesh
      const [a,b,d] = c.supports[2].faces[0].native.map(p => mesh.position.clone().fromArray(p))
      const center = a.clone().add(b).add(d).divideScalar(3)
      const normal = b.clone().sub(a).cross(d.clone().sub(a)).normalize()
      const ray = app.ray
      const fire = (target, solids) => {
        ray.set(target.clone().add(normal), normal.clone().negate())
        return c.pickSupport(ray, solids)
      }
      const cover = mesh.clone()
      mesh.parent.add(cover)
      cover.position.copy(normal).multiplyScalar(.5)
      cover.updateMatrixWorld()
      const covered = fire(center, [cover])
      cover.removeFromParent()
      const outside = fire(a.clone().multiplyScalar(2).sub(center), [])
      const chart = c.supportChart
      c.supportChart = "foreign"
      const wrong = fire(center, [])
      c.supportChart = chart
      const hit = fire(center, [])
      return [covered, outside, wrong, hit, document.activeElement === c.supportButtons[2]]
    })
    assert.deepEqual(hits,[false,false,false,true,true])
    const compare = async key => {
      const button = needle.locator('[data-purchase="' + key + '"]')
      if (width === 844) await button.press("Enter")
      else await press(button)
    }
    const purchase = needle.locator("[data-purchase-status]")
    const prior = await app("snapshot")
    await compare("around")
    assert.match(await purchase.textContent(),/UP first/)
    await compare("plan")
    assert.match(await purchase.textContent(),/-15.945395901/)
    await compare("coil")
    assert.match(await purchase.textContent(),/85 sections.*HERE .01 and OVER ACROSS .01.*-0.54/)
    await compare("up")
    assert.match(await purchase.textContent(),/Table UP 90°/)
    assert.match(await purchase.textContent(),/carried margins 0.107568009 .* -0.031351016.*Fixed vertical control 0.009087234/)
    await compare("around")
    assert.match(await purchase.textContent(),/Reversed order differs by 1.837730377/)
    await compare("return")
    assert.equal(await purchase.textContent(),"")
    assert.ok(await needle.locator('[data-purchase="plan"]').evaluate(el => el === document.activeElement))
    assert.deepEqual(await app("snapshot"),prior)
    const measures = panel.locator("[data-conjoint-measures]")
    assert.equal(await measures.textContent(),"")
    await measures.locator("..").locator("summary").press("Enter")
    await measures.getByText(/"chart":/).waitFor()
    const reading = JSON.parse(await measures.textContent())
    const {needle_mixing:measure, cloth_wedgings:cloth} = reading
    assert.equal(measure.standing,"prepared")
    assert.equal(measure.valve.native_needle.finiteContact,false)
    assert.equal(measure.ready_for_reclasping,false)
    assert.equal(measure.origin.roomings.length,8)
    assert.equal(cloth.squares.length,4)
    assert.equal(cloth.support,null)
    assert.equal(measure.cushion.fitted_contact,null)
    assert.ok(Math.abs(measure.cushion.plan_separation - 1.31041978) < 1e-7)
    const string = panel.locator("[data-conjoint-string]")
    await press(string.locator(":scope > summary"))
    await string.getByText(/ZERO and reliable HERE stand ready/).waitFor()
    assert.equal(reading.string_regarding.fitted_pinning,null)
    assert.equal(reading.string_regarding.here.corners.length,4)
    assert.equal(reading.string_regarding.ordered_road,null)
    const nativeObjects = (await app("snapshot")).geometryObjects
    assert.ok(nativeObjects.length > 0)
    await press(action("B"))
    await chart("B")
    await press(support.nth(2))
    await supportStatus.getByText(/chart B.*-0.0313510/).waitFor()
    await compare("coil")
    assert.match(await purchase.textContent(),/^B · 85 sections/)
    await compare("return")
    const across = JSON.parse(await panel.locator("[data-conjoint-measures]").textContent())
    assert.deepEqual(across.string_regarding.geometry,reading.string_regarding.geometry)
    assert.notDeepEqual(across.string_regarding.here,reading.string_regarding.here)
    assert.deepEqual((await app("snapshot")).geometryObjects,nativeObjects)
    await press(action("A"))
    await chart("A")
    assert.deepEqual((await app("snapshot")).pose,later.pose)
    assert.deepEqual((await app("snapshot")).geometryObjects,nativeObjects)
    await press(action("return"))
    await panel.and(page.locator(":not([open])")).waitFor()
    assert.deepEqual((await app("snapshot")).pose,initial.pose)
    assert.ok(await focus())
    assert.deepEqual((await app("snapshot")).geometryObjects,[])

    await app("intercept")
    await summary.press("Enter")
    await captureDelay()
    await canvas.press("ArrowLeft")
    await canvas.press("Escape")
    assert.deepEqual((await app("snapshot")).pose,initial.pose)
    assert.ok(await focus())
    await summary.press("Enter")
    await chart("A")
    const fresh = await app("snapshot")
    await resolveDelay()
    assert.equal((await app("snapshot")).token,fresh.token)

    await press(action("B"))
    await chart("B")
    const reciprocal = await app("snapshot")
    await app("interrupt")
    await page.waitForFunction(() => window.liveSocket.socket.connectionState() === "closed")
    await page.evaluate(() => window.liveSocket.connect())
    await page.waitForFunction(({previous}) => {
      const el = document.querySelector("#at-rest-hook")
      const reg = window.liveSocket.owner(el)?.getHook(el)?.appliance.conjointRegard
      return reg?.token && reg.token !== previous && reg.panel.dataset.chart === "B"
    }, {previous:reciprocal.token})
    assert.deepEqual((await app("snapshot")).pose,reciprocal.pose)
    await press(action("return"))
    const returned = await app("snapshot")
    assert.deepEqual(returned.pose,initial.pose)
    assert.deepEqual(returned.standing,initial.standing)
    assert.deepEqual(returned.receiver,initial.receiver)
    assert.deepEqual([...new Set(events.slice(startEvents))].sort(),
      ["at-rest-conjoint","at-rest-context"].sort())
    assert.deepEqual(errors,[])
    assert.equal(loads.length,1)
    cases.push({viewport:[width,height],touch,earlierAndLater:true,independentPivot:true,
      exactABAReturn:true, supersededReplyRefused:true, reconnected:true, exactFocus:true,
      chartGeometry:initial.aperture, needleSections:measure.stations.map(({id,point,source})=>({id,point,source})),
      clothSquares:cloth.squares.length, held:!measure.ready_for_reclasping})
    await page.close()
  }
} finally {
  await browser.close()
}

const output = JSON.stringify({build,entrance,cases},null,2) + "\n"
if (process.env.PSM_MIXING_EVIDENCE) await writeFile(process.env.PSM_MIXING_EVIDENCE,output)
else process.stdout.write(output)
