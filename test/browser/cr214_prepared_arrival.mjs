import assert from "node:assert/strict"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const url = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
assert.match(url ?? "", /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build ?? "", /^[0-9a-f]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})

try {
  for (const [width, height, touch] of [[1280, 920, false], [390, 844, true]]) {
    const page = await browser.newPage({viewport: {width, height}, hasTouch: touch})
    page.setDefaultTimeout(20000)
    const element = id => page.locator("#at-rest-" + id)
    const hook = element("hook")
    const panel = element("native-iii")
    const phase = value => page.locator('#at-rest-native-iii[data-phase="' + value + '"]').waitFor()
    const action = name => panel.locator('[data-native-iii="' + name + '"]')
    const send = params => hook.evaluate((el, data) => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      return new Promise(resolve => app.sendPreference("at-rest-native-iii", data, reply => {
        if (reply.context && !reply.refusal) app.acceptReply({context: reply.context})
        resolve(reply)
      }))
    }, params)
    const snapshot = () => hook.evaluate(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      const {native_iii: native, standing} = app.context
      return {native, standing, tableLines: app.nativeCross?.children.length ?? 0,
        selection: app.selected, view: {
          center: app.model.view.center.toArray(), yaw: app.model.view.yaw,
          pitch: app.model.view.pitch, distance: app.model.view.distance
        }}
    })

    assert.equal((await page.goto(url)).status(), 200)
    await page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    await panel.locator(":scope > summary").press("Enter")
    await action("touch").press("Enter")
    await phase("seated")

    const trace = await element("canvas").evaluate(el => {
      el.scrollIntoView({block: "center"})
      const rect = el.getBoundingClientRect()
      for (let i = 0; i < 12; i++) {
        const angle = i * Math.PI / 6
        const x = rect.x + rect.width * (.5 + .18 * Math.cos(angle))
        const y = rect.y + rect.height * (.5 + .18 * Math.sin(angle))
        if (document.elementFromPoint(x, y) === el)
          return {angle, x: rect.x, y: rect.y, width: rect.width, height: rect.height}
      }
      return null
    })
    assert.ok(trace)
    const cdp = touch ? await page.context().newCDPSession(page) : null
    for (let i = 0; i <= 26; i++) {
      const angle = trace.angle + i * Math.PI * 1.75 / 26
      const x = trace.x + trace.width * (.5 + .18 * Math.cos(angle))
      const y = trace.y + trace.height * (.5 + .18 * Math.sin(angle))
      if (touch) {
        await cdp.send("Input.dispatchTouchEvent", {
          type: i === 0 ? "touchStart" : "touchMove", touchPoints: [{x, y}]
        })
      } else {
        await page.mouse.move(x, y)
        if (i === 0) await page.mouse.down()
      }
    }
    if (touch) await cdp.send("Input.dispatchTouchEvent", {type: "touchEnd", touchPoints: []})
    else await page.mouse.up()
    await phase("within")

    const door = "ROOMING/01"
    await panel.locator('[data-native-door="ROOMING/01"]').press("Enter")
    await page.locator('#at-rest-aperture[data-selected="ROOMING/01"]').waitFor()
    const hit = await hook.evaluate(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      app.canvas.scrollIntoView({block: "center"})
      const rect = app.canvas.getBoundingClientRect()
      const selected = app.context.selected
      for (let row = 10; row < 34; row++) {
        for (let column = 4; column < 37; column++) {
          const x = rect.left + rect.width * column / 40
          const y = rect.top + rect.height * row / 40
          if (document.elementFromPoint(x, y) !== app.canvas ||
              !app.hitIds({clientX: x, clientY: y}).includes(selected.id)) continue
          const hit = app.ray.intersectObject(app.meshes.get(selected.id), true)
            .find(hit => hit.object.isMesh && !hit.object.material.isLineMaterial)
          if (hit) return {x, y, distance: rect.height * .15, source: selected.source,
            receiver: selected.door_receiver, contact: hit.point.toArray()}
        }
      }
      return null
    })
    assert.ok(hit, "The finite elected Door must expose a Monitor contact")
    const request = {action: "door-sweep", door, source: hit.source, receiver: hit.receiver,
      contact: hit.contact, from: [300, 350], toward: [300, 280]}
    for (const adverse of [{door: "ROOMING/02"}, {receiver: "wrong"}, {toward: [300, 410]}]) {
      const failed = await send({...request, ...adverse})
      assert.match(failed.refusal, /finite Door|signed native Door source/)
      assert.equal(failed.context.native_iii.phase, "within")
    }

    if (touch) {
      await cdp.send("Input.dispatchTouchEvent", {type: "touchStart", touchPoints: [{x: hit.x, y: hit.y}]})
      await cdp.send("Input.dispatchTouchEvent", {type: "touchMove", touchPoints: [{x: hit.x, y: hit.y - hit.distance}]})
      await cdp.send("Input.dispatchTouchEvent", {type: "touchEnd", touchPoints: []})
    } else {
      await page.mouse.move(hit.x, hit.y)
      await page.mouse.down()
      await page.mouse.move(hit.x, hit.y - hit.distance, {steps: 4})
      await page.mouse.up()
    }
    await phase("rooming")
    const arrival = await snapshot()
    assert.equal(arrival.native.door.id, door)
    assert.deepEqual(arrival.native.table.tableSource, arrival.native.door.tableSource)
    assert.equal(arrival.tableLines, 1, "Show the prepared Table before the Cross prospect")
    assert.equal(arrival.native.prospect, null)
    assert.equal(arrival.native.token, null)
    assert.equal(arrival.native.receipt, null)

    await action("default-lock").press("Enter")
    await panel.locator('[data-native-iii="unlock"]:visible').waitFor()
    const locked = await snapshot()
    assert.ok(locked.native.token)
    assert.deepEqual(locked.native.prospect.address, [0, 0])
    assert.equal(locked.tableLines, 3)
    assert.equal(locked.native.receipt, null)
    assert.equal(locked.standing.turn, arrival.standing.turn)

    if (await panel.evaluate(el => el.open)) await panel.locator(":scope > summary").press("Enter")
    await element("canvas").scrollIntoViewIfNeeded()
    const short = await element("canvas").evaluate(canvas => new Promise(resolve => requestAnimationFrame(() => {
      const r = canvas.getBoundingClientRect()
      for (let row = 3; row < 19; row++) {
        for (let column = 2; column < 18; column++) {
          const x = r.left + column * r.width / 20
          const y = r.top + row * r.height / 20
          const toward = y + r.height * .015
          if (document.elementFromPoint(x, y) === canvas && document.elementFromPoint(x, toward) === canvas) {
            resolve({x, y, toward})
            return
          }
        }
      }
      resolve(null)
    })))
    assert.ok(short, "The prepared aperture exposes a short sweep trial")
    for (const cancel of [false, true]) {
      if (touch) {
        await cdp.send("Input.dispatchTouchEvent", {type: "touchStart", touchPoints: [{x: short.x, y: short.y}]})
        await cdp.send("Input.dispatchTouchEvent", {type: "touchMove", touchPoints: [{x: short.x, y: short.toward}]})
        await cdp.send("Input.dispatchTouchEvent", {type: cancel ? "touchCancel" : "touchEnd", touchPoints: []})
      } else {
        await page.mouse.move(short.x, short.y)
        await page.mouse.down()
        await page.mouse.move(short.x, short.toward, {steps: 2})
        if (cancel) await element("canvas").dispatchEvent("pointercancel", {pointerId: 1, bubbles: true})
        await page.mouse.up()
      }
      const after = await snapshot()
      assert.equal(after.native.token, locked.native.token)
      assert.deepEqual(after.native.prospect, locked.native.prospect)
      assert.equal(after.native.receipt, null)
      assert.equal(after.standing.turn, locked.standing.turn)
    }

    for (const gesture of ["default-lock", "lock"]) {
      const retry = await send({action: gesture})
      assert.ok(!retry.refusal, retry.refusal)
      assert.equal(retry.context.native_iii.token, locked.native.token)
      assert.deepEqual(retry.context.native_iii.prospect, locked.native.prospect)
    }

    const replaced = await send({action: "pocket", address: [0.01, 0]})
    assert.match(replaced.refusal, /Unlock the current signed Cross/)
    assert.equal(replaced.context.native_iii.token, locked.native.token)

    await hook.evaluate(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      app.openUnderstage(app.canvas)
    })
    await element("understage").locator('[data-understage="return"]').press("Enter")
    await page.waitForFunction(() => !document.querySelector("#at-rest-understage").open)
    const returned = await snapshot()
    assert.equal(returned.native.token, locked.native.token)
    assert.deepEqual(returned.native.prospect, locked.native.prospect)
    assert.deepEqual(returned.view, locked.view)
    assert.equal(returned.native.receipt, null)
    assert.equal(returned.standing.turn, arrival.standing.turn)
    console.log(width + "px " + (touch ? "touch" : "pointer") +
      " · finite upward Door, prepared Table, short release/cancel, same locative LOCK and Understage Return passed")
    await page.context().close()
  }
} finally {
  await browser.close()
}
