import assert from "node:assert/strict"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const build = process.env.THIRTIETH_EXPECT_BUILD
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4351/machine"
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const results = []
try {
  for (const viewport of [{width: 1180, height: 920}, {width: 390, height: 844}]) {
    const touch = viewport.width < 1000
    const page = await browser.newPage({viewport, hasTouch: touch})
    page.setDefaultTimeout(12000)
    const aperture = page.locator("#at-rest-aperture")
    const canvas = page.locator("#at-rest-canvas")
    const root = page.locator("#at-rest")
    const native = page.locator("#at-rest-native-iii")
    const ribbon = page.locator("#at-rest-ribbon")
    const control = id => ribbon.locator(`[data-ribbon="${id}"]`)
    const act = locator => touch ? locator.tap() : locator.click()
    const standing = () => root.getAttribute("data-standing")
    const reading = async () => JSON.parse(await aperture.getAttribute("data-ribbon-reading"))
    const phase = value => page.waitForFunction(value =>
      document.querySelector("#at-rest-native-iii").dataset.phase === value, value)
    const errors = []
    page.on("pageerror", error => errors.push(error.message))

    async function stroke(points, cancel = false) {
      if (touch) {
        const cdp = await page.context().newCDPSession(page)
        for (const [index, point] of points.entries())
          await cdp.send("Input.dispatchTouchEvent", {
            type: index ? "touchMove" : "touchStart", touchPoints: [point]
          })
        await cdp.send("Input.dispatchTouchEvent", {type: cancel ? "touchCancel" : "touchEnd", touchPoints: []})
        await cdp.detach()
      } else {
        await page.mouse.move(points[0].x, points[0].y)
        await page.mouse.down()
        for (const point of points.slice(1)) await page.mouse.move(point.x, point.y)
        if (cancel) await canvas.evaluate(element => {
          const hook = document.querySelector("#at-rest-hook")
          const app = window.liveSocket.owner(hook).getHook(hook).appliance
          element.dispatchEvent(new PointerEvent("pointercancel", {bubbles: true, pointerId: app.ribbonDrag.id}))
        })
        await page.mouse.up()
      }
    }

    assert.equal((await page.goto(entrance)).status(), 200)
    await page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
    assert.equal(await root.getAttribute("data-build"), build)
    assert.ok(await control("prepare").isDisabled())
    await act(native.locator("summary"))
    await act(native.locator('[data-native-iii="touch"]'))
    await phase("seated")
    await canvas.scrollIntoViewIfNeeded()
    const box = await canvas.boundingBox()
    await stroke(Array.from({length: 26}, (_, i) => {
      const angle = i * Math.PI * 1.8 / 25
      return {x: box.x + box.width/2 + box.width*.25*Math.cos(angle),
        y: box.y + box.height/2 + box.height*.25*Math.sin(angle)}
    }))
    await phase("within")
    await native.getByRole("button", {name: "Door 1", exact: true}).press("Enter")
    for (const name of ["door", "pocket", "lock", "confirm"])
      await act(native.locator(`[data-native-iii="${name}"]`))
    await phase("confirmed")
    const nativeStanding = await standing()
    const architecture = page.locator("#at-rest-architecture")
    const architectural = (action, value) => architecture.locator(
      `[data-architecture="${action}"]` + (value ? `[data-value="${value}"]` : "") + ":visible")
    const architectureRead = () => aperture.getAttribute("data-architecture-reading").then(JSON.parse)
    await architecture.locator("summary").press("Enter")
    await architectural("open","civic").press("Enter")
    await aperture.and(page.locator("[data-architecture-reading]")).waitFor()
    assert.equal((await architectureRead()).cob.ribbon_ready,true)

    await architectural("civic-ribbon").press("Enter")
    await aperture.and(page.locator("[data-ribbon-preview]")).waitFor()
    assert.equal((await reading()).source,"ribbon-source-25")
    await page.locator('#at-rest-ribbon [data-ribbon="return"]').press("Enter")
    await page.locator("#at-rest-ribbon summary").press("Enter")
    assert.equal(await standing(),nativeStanding)
    await architectural("open","civic").press("Enter")
    await aperture.and(page.locator("[data-architecture-reading]")).waitFor()

    await architectural("civic-panel","gallery").press("Enter")
    await page.locator("#at-rest-gallery-draft").fill("Connected fixture")
    assert.equal((await architectureRead()).eligible,true)
    await architectural("elect-draft").press("Enter")
    const offered = await architectureRead()
    assert.equal(offered.elected,true)
    assert.equal(offered.promotion,null)
    assert.equal(await standing(),nativeStanding)
    await architectural("door-step","1").press("Enter")
    assert.equal((await architectureRead()).eligible,false)
    assert.ok(await architectural("elect-draft").isDisabled())
    await architectural("return").press("Enter")
    await architecture.locator("summary").press("Enter")

    const before = await standing()
    await act(native.locator("summary"))
    await act(ribbon.locator("summary"))
    await canvas.evaluate(() => new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve))))
    const prior = await aperture.getAttribute("data-view")
    await act(control("prepare"))
    await page.locator("#at-rest-aperture[data-ribbon-reading]").waitFor()

    const initial = await reading()
    assert.equal(initial.draft, "e632b7095b0bf32c260fa4c539e9fd7b852d0de454e9be26f24d0d6f91d069d3")
    assert.deepEqual(initial.address, [0, 0])
    assert.equal(initial.t, "transverse:letter:2")
    assert.equal(initial.mountedThickness, null)
    assert.deepEqual(initial.order, ["FOUR", "THREE"])
    assert.ok(Object.values(initial.stock).every(volume => volume === 0))
    const order = [initial.phase]
    for (let i = 0; i < 5; i++) {
      await act(control("push"))
      order.push((await reading()).phase)
    }
    assert.deepEqual(order, ["HERE", "first incidence", "partial passage", "through", "trailing contact", "OVER ACROSS"])
    const across = await reading()
    assert.deepEqual(across.order, ["THREE", "FOUR"])
    assert.ok(across.limits[0] > 0 && Math.abs(across.developed - initial.developed) < 1e-12)
    await act(control("reverse"))
    assert.deepEqual((await reading()).chaining, across.chaining)
    await act(control("reverse"))
    await act(control("raised"))
    const raised = await reading()
    assert.equal(raised.phase, "raised refusal")
    assert.ok(raised.stock["cb:monitor"] > 0 && raised.stock["cb:glass"] > 0)
    assert.ok(await control("push").isDisabled())
    await act(control("raised"))
    assert.equal((await reading()).translation, across.translation)
    await act(control("optics"))
    await page.getByText(/Neutral Eye hits ONE and misses TWO/).waitFor()
    await act(control("optics"))
    await act(control("cancel"))
    assert.deepEqual((await reading()).wedging, initial.wedging)

    await canvas.scrollIntoViewIfNeeded()
    await canvas.evaluate(() => new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve))))
    const points = await canvas.evaluate(element => {
      const hook = document.querySelector("#at-rest-hook")
      const app = window.liveSocket.owner(hook).getHook(hook).appliance
      const preview = app.ribbonPreview
      const bound = element.getBoundingClientRect()
      const rings = preview.source.coupon.sections
      const near = rings[0][3].map((value, i) => (value + rings[0][2][i]) / 2)
      const mid = rings[1][3].map((value, i) => (value + rings[1][2][i]) / 2)
      return [0, .12, .24, .37].map(shift => {
        const target = preview.material.position.clone().set(
          (near[0] + mid[0]) / 2, (near[1] + mid[1]) / 2 + .0001,
          (near[2] + mid[2]) / 2 + preview.translation + shift).project(app.camera)
        return {x: bound.left + (1 + target.x) * bound.width/2,
          y: bound.top + (1 - target.y) * bound.height/2}
      })
    })
    await stroke(points, true)
    assert.deepEqual((await reading()).wedging, initial.wedging)
    await stroke(points)
    const moved = await reading()
    assert.ok(moved.translation > initial.translation + .2, JSON.stringify(moved))
    assert.equal(moved.pickup.source, initial.source)
    assert.equal(moved.pickup.contact.length, 3)
    assert.equal(await standing(), before)

    if (process.env.WITNESS_SCREENSHOTS)
      await aperture.screenshot({path: `${process.env.WITNESS_SCREENSHOTS}/ribbon-${viewport.width}.png`})
    await control("return").press("Enter")
    await page.waitForFunction(view => document.querySelector("#at-rest-aperture").dataset.view === view, prior)
    assert.equal(await aperture.getAttribute("data-ribbon-reading"), null)
    assert.equal(await standing(), before)
    await page.reload()
    await phase("confirmed")
    assert.equal(await standing(), before)
    assert.equal(await aperture.getAttribute("data-ribbon-reading"), null)
    assert.deepEqual(errors, [])
    results.push({viewport, stages: order, draft: initial.draft, road: initial.road,
      width: initial.width, developed: initial.developed, marker: initial.t,
      orderAtReturn: initial.order, orderAcross: across.order, raisedStock: raised.stock,
      pickup: moved.pickup, displacement: moved.translation - initial.translation,
      eligibleDraft: offered.door, promoted: offered.promotion, exactReturn: true, ownerStanding: JSON.parse(before)})
    await page.close()
  }
} finally {
  await browser.close()
}
console.log(JSON.stringify({build, results}, null, 2))
