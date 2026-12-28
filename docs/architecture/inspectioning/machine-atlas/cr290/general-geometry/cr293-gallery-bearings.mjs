import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_293_PROFILES, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []

async function enter(profile, method, viewport) {
  const hasTouch = method === "touch"
  const ctx = await browser.newContext({
    viewport,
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
  await Promise.all([
    page.waitForResponse(response => response.url().endsWith("/machine/profile") && response.request().method() === "POST"),
    form.locator('[name="profile[action]"][value="return"]').click()
  ])
  await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
  const hook = page.locator("#at-rest-hook")
  const read = () => hook.evaluate(node => {
    const app = window.liveSocket.owner(node).getHook(node).appliance
    return {
      native: app.context.native_iii, standing: app.context.standing,
      selected: app.context.selected, survey: app.roomingRegard?.reading.survey, route: app.roomingRegard?.reading.route,
      view: {center: app.model.view.center.toArray(), yaw: app.model.view.yaw, pitch: app.model.view.pitch}
    }
  })
  const send = (action, fields = {}) => hook.evaluate((node, {action, fields}) => {
    const app = window.liveSocket.owner(node).getHook(node).appliance
    const context = app.context
    return new Promise(resolve => app.hook.pushEvent("at-rest-native-iii", {
      action, source: context.selected?.source, scope: context.scope,
      geometry_revision: context.geometry_revision, receiver_revision: context.receiver_revision,
      ...fields
    }, resolve))
  }, {action, fields})
  return {ctx, page, press, reveal, read, send}
}

const cycle = [2,3,4,5,6,7,8,1,2].map(n => `ROOMING/0${n}`)
const trials = [
  ["a","pointer","A",{width:1440,height:900}],
  ["b","touch","B",{width:390,height:844}],
  ["c","keyboard","B",{width:900,height:900}],
]
const tight = (a,b) => Math.max(...a.map((v,i) => Math.abs(v-b[i]))) < 1e-9

try {
  for (const [key,input,chart,viewport] of trials.filter(([k]) =>
       !process.env.PSM_293_REPLAY || k === process.env.PSM_293_REPLAY)) {
    const {ctx,page,press,reveal,read,send} = await enter(fixture[key],input,viewport)
    const native = page.locator("#at-rest-native-iii")
    const action = id => native.locator(`button[data-native-iii="${id}"]`)
    const route = id => page.locator(`#at-rest-rooming-route-${id}`)
    const depth = page.locator("#at-rest-rooming-pocketing")
    const chartSelect = page.locator("#at-rest-gallery-regard-chart")
    const labels = page.locator("#at-rest-rooming-depth")
    const hook = page.locator("#at-rest-hook")
    const idle = await read()
    await page.waitForTimeout(180)
    assert.deepEqual((await read()).standing,idle.standing)
    assert.deepEqual((await read()).native,idle.native)

    const snapshot = () => hook.evaluate(node => {
      const app = window.liveSocket.owner(node).getHook(node).appliance
      const {camera,canvas} = app
      const rect = canvas.getBoundingClientRect()
      const room = app.roomingRegard?.reading
      return {
        origin: camera.position.toArray(),
        forward: camera.getWorldDirection(camera.position.clone()).toArray(),
        matrix: camera.matrixWorld.elements.slice(),
        inverse: camera.matrixWorldInverse.elements.slice(),
        projection: camera.projectionMatrix.elements.slice(),
        fov: camera.fov, near: camera.near, far: camera.far,
        viewport: [rect.width,rect.height],
        table: !!app.roomingRegard?.tableCamera,
        eye: room?.eye, doorTarget: room?.toward,
        doorCenter: room?.gallery.selected_plan.door_center,
        pocketTargets: room?.gallery.pockets.map(p => p.center)
      }
    })
    const settled = (id,pocket = 0,table = false) => page.waitForFunction(
      ({id,pocket,table}) => {
        const node = document.querySelector("#at-rest-hook")
        const app = window.liveSocket.owner(node).getHook(node).appliance
        const state = app.roomingRegard
        if (state?.reading.route.toward !== id || state.tableCamera !== table) return false
        const selected = state.reading.gallery.pockets[pocket-1]
        const read = table ? (selected ?? state.reading.gallery.own_aperture).table_camera.A.aimed.render : {
          origin: state.reading.eye, target: selected?.center ?? state.reading.toward
        }
        return app.camera.position.toArray().every((v,i) => Math.abs(v-read.origin[i])<1e-9) &&
          app.model.view.center.toArray().every((v,i) => Math.abs(v-read.target[i])<1e-9)
      },{id,pocket,table})
    await reveal(native,action("touch"))
    await press(action("touch"))
    await page.waitForFunction(() => {
      const node = document.querySelector("#at-rest-hook")
      return window.liveSocket.owner(node).getHook(node).appliance.context.native_iii.phase === "seated"
    })
    const samples = Array.from({length:9},(_,i) => {
      const angle = i*Math.PI/5
      return [275+90*Math.cos(angle),272+90*Math.sin(angle)]
    })
    const swirled = await send("swirl",{samples})
    assert.equal(swirled.context.native_iii.phase,"within")
    const paint = () => page.evaluate(() => new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve))))
    const enterDoor = async id => {
      const button = page.locator(`[id="at-rest-choice-${id}"]`)
      await reveal(page.locator("#at-rest-things"),button)
      await press(button)
      await page.locator(`#at-rest-aperture[data-selected="${id}"]`).waitFor()
      await paint()
      const before = await read()
      const beforeCamera = await snapshot()
      await reveal(native,action("regard-rooming"))
      await press(action("regard-rooming"))
      await settled(id)
      await chartSelect.selectOption(chart)
      return {before,beforeCamera}
    }
    const leaveDoor = async (before,beforeCamera) => {
      await press(action("back-gallery"))
      await route("door").waitFor({state:"hidden"})
      assert.deepEqual(await read(),before)
      await paint()
      const afterCamera = await snapshot()
      assert.ok(tight(beforeCamera.matrix,afterCamera.matrix), `BACK camera matrix delta ${Math.max(...beforeCamera.matrix.map((x,i) => Math.abs(x-afterCamera.matrix[i])))}`)
      assert.equal(await page.evaluate(() => document.activeElement.dataset.nativeIii),"regard-rooming")
    }

    let independentFive = null
    if (chart === "B") {
      const own = await enterDoor("ROOMING/05")
      const standing = await read()
      assert.equal(standing.route.from,"ROOMING/05")
      assert.equal(standing.route.available.opening,null)
      assert.equal(standing.native.receipt,null)
      independentFive = {source:standing.route.from,opening:standing.route.available.opening,
        receipt:standing.native.receipt,camera:await snapshot()}
      await leaveDoor(own.before,own.beforeCamera)
    }

    const start = await enterDoor("ROOMING/02")
    const twoStart = await snapshot()
    const fixed = (await read()).route.charts[chart].fixed
    const legs = []
    for (let i=0;i<cycle.length;i++) {
      const door = cycle[i]
      await settled(door)
      const current = await read()
      assert.equal(current.route.from,"ROOMING/02")
      assert.deepEqual(current.standing,start.before.standing)
      assert.deepEqual(current.native.receipt,start.before.native.receipt)
      assert.deepEqual(current.route.charts[chart].fixed,fixed)
      assert.equal(current.route.charts[chart].new_occupation,null)
      if (i>0) assert.equal(current.route.charts[chart].from_prior_door.from,cycle[i-1])
      const initial = await snapshot()
      const look = async n => {
        await depth.selectOption(String(n))
        await settled(door,n)
        await labels.getByText(n === 1 ? /Selected ONE/ : /Selected TWO/).waitFor()
        return snapshot()
      }
      const one = await look(1)
      const two = await look(2)
      assert.ok(tight(one.matrix,two.matrix))
      await depth.selectOption("0")
      await settled(door)
      const leg = {door,from:current.route.from,prior:current.route.charts[chart].from_prior_door,
        opening:current.route.available.opening,successor:current.route.available.successor,
        initial,one,two,returned:await snapshot()}
      assert.ok(tight(initial.matrix,leg.returned.matrix))
      if (door === "ROOMING/05") {
        await reveal(native,action("rooming-camera"))
        await press(action("rooming-camera"))
        await settled(door,0,true)
        leg.table = await snapshot()
        await depth.selectOption("2")
        await settled(door,2,true)
        leg.tableTwo = await snapshot()
        await depth.selectOption("0")
        await settled(door,0,true)
        await press(action("rooming-camera"))
        await settled(door)
        assert.ok(tight(initial.matrix,(await snapshot()).matrix))
        await chartSelect.selectOption(chart === "A" ? "B" : "A")
        assert.ok(tight(initial.matrix,(await snapshot()).matrix))
        await chartSelect.selectOption(chart)
        await page.setViewportSize({width:viewport.width+18,height:viewport.height+19})
        await paint()
        const resized = await snapshot()
        assert.ok(tight(initial.matrix,resized.matrix))
        leg.resize = resized.viewport
        await page.setViewportSize(viewport)
        await paint()
      }
      legs.push(leg)
      if (i<cycle.length-1) await press(route("next"))
    }
    assert.ok(tight(twoStart.matrix,(await snapshot()).matrix))
    await press(route("withhold"))
    await route("reading").getByText(/Withheld proposed mark/).waitFor()
    for (const fields of [{geometry_revision:"stale"},{scope:"foreign"}]) {
      const refused = await send("regard-rooming",{rooming:"ROOMING/05",...fields})
      assert.match(refused.refusal,/current surveyed Gallery Door/)
    }
    await leaveDoor(start.before,start.beforeCamera)
    const ninth = page.locator("#at-rest-choice-ninth-perch")
    await reveal(page.locator("#at-rest-things"),ninth)
    await press(ninth)
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
    const perch = id => page.locator("#ninth-course-"+id)
    await reveal(page.locator("#at-rest-things"),perch("open"))
    await press(perch("open"))
    await perch("card").selectOption("2")
    await page.waitForFunction(() => {
      const node = document.querySelector("[data-ninth-course]")
      return Boolean(JSON.parse(node.dataset.reading || "null")?.standing_geometry?.rooming_marks)
    })
    await press(perch("return"))
    assert.equal(await page.evaluate(() => document.activeElement.id),"ninth-course-open")
    const end = await enterDoor("ROOMING/02")
    const final = await snapshot()
    assert.ok(tight(twoStart.matrix,final.matrix))
    assert.deepEqual(end.before.standing,start.before.standing)
    await leaveDoor(end.before,end.beforeCamera)
    console.log(JSON.stringify({build,input,chart,idle:idle.native.phase,independentFive,legs,
      returnToTwo:true,withhold:true,exactBack:true,perchCardRead:2,perchReturn:true,
      turn:idle.standing.turn}))
    await ctx.close()
  }
  assert.deepEqual(errors,[])
} finally {
  await browser.close()
}
