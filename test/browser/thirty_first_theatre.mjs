import assert from "node:assert/strict"
import {join} from "node:path"
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const build = process.env.THIRTIETH_EXPECT_BUILD
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4351/machine"
const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
const results = []
try {
  for (const [width,height] of [[1180,920],[390,844]]) {
    const touch = width < 1000
    const page = await browser.newPage({viewport:{width,height},hasTouch:touch})
    const wait = () => page.locator("#at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
    const aperture = page.locator("#at-rest-aperture")
    const canvas = page.locator("#at-rest-canvas")
    const standing = () => page.locator("#at-rest").getAttribute("data-standing")
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    await page.goto(entrance)
    await wait()
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"),build)
    const originalStanding = await standing()
    const originalView = await aperture.getAttribute("data-view")
    const staged = await page.locator("#at-rest-hook").evaluate(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      return app.data.theatre
    })
    const extent = ([a,b]) => b.map((value,i) => value-a[i])
    assert.deepEqual(extent(staged.bounds),[8,8,8])
    assert.deepEqual(extent(staged.contraption),[6,6,6])
    assert.equal(staged.partition.here[1]-staged.partition.here[0],4)
    assert.equal(staged.partition.across[1]-staged.partition.across[0],4)
    assert.equal(staged.doors.length,8)
    assert.equal(staged.opening_slices.length,8)
    assert.equal(staged.cutaway.pitch,45)
    await page.locator("#at-rest-theatre > summary").press("Enter")
    for (const mode of ["empty","through-ninth","cutaway","contraption","gallery","bellows","empty","machine"]) {
      await page.locator(`[data-theatre=${mode}]`).press("Enter")
      await aperture.and(page.locator(`[data-theatre=${mode}]`)).waitFor()
      const state = await page.locator("#at-rest-hook").evaluate(el => {
        const app = window.liveSocket.owner(el).getHook(el).appliance
        return {visible:app.theatre.group.visible, lights:app.stageLight.visible,
          subjects:[...app.meshes.values()].filter(group => group.visible).length,
          overlays:app.theatre.group.children.slice(1).filter(group => group.visible).length}
      })
      assert.equal(state.visible,mode !== "machine")
      assert.equal(state.lights,mode === "machine")
      assert.equal(state.overlays,["machine","empty","through-ninth"].includes(mode) ? 0 : 1)
      if (mode !== "machine") assert.equal(state.subjects,0)
      if (process.env.WITNESS_SCREENSHOTS && ["empty","cutaway","contraption"].includes(mode))
        await aperture.screenshot({path:join(process.env.WITNESS_SCREENSHOTS,`${mode}-${width}.png`)})
    }
    await page.waitForFunction(view => document.querySelector("#at-rest-aperture").dataset.view === view,originalView)
    await page.locator("#at-rest-theatre > summary").press("Enter")

    const elect = async address => {
      await page.locator("#at-rest-things > summary").press("Enter")
      await page.locator(`#at-rest-choice-${address}`).press("Enter")
      await aperture.and(page.locator(`[data-selected=${address}]`)).waitFor()
    }
    await elect("waistband")
    const before = await aperture.getAttribute("data-view")
    await page.locator("#at-rest-on-ninth").press("Enter")
    await aperture.and(page.locator("[data-ninth-flat=waistband]")).waitFor()
    const read = () => aperture.getAttribute("data-ninth-reading").then(JSON.parse)
    await page.waitForFunction(() => {
      const hook = document.querySelector("#at-rest-hook")
      const app = window.liveSocket.owner(hook).getHook(hook).appliance
      return JSON.parse(app.aperture.dataset.view).eye.every((value,i) =>
        Math.abs(value-app.things.get("ninth-perch").registration.perch.groundward.eye[i])<1e-9)
    })
    const original = await read()
    assert.deepEqual(original.address,[0.22,0.26])
    assert.deepEqual(original.normal,[0,0,-1])
    assert.ok(original.a.every(p => p[2] === original.a[0][2]))
    const coords = await page.locator("#at-rest-hook").evaluate(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      const flat = app.ninthInscription
      const [u,v] = flat.address
      const [w,h] = flat.spec.extent
      const rect = app.canvas.getBoundingClientRect()
      const transfer = (s,t) => {
        const p = flat.resolve(flat.near,s,t).project(app.camera)
        return {x:rect.x+(p.x+1)*rect.width/2,y:rect.y+(1-p.y)*rect.height/2}
      }
      return [transfer(u+w*0.7,v+h*0.5),transfer(u+w*0.7+0.12,v+h*0.5+0.06)]
    })
    const [start,end] = coords
    if (touch) {
      const cdp = await page.context().newCDPSession(page)
      await cdp.send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[start]})
      await cdp.send("Input.dispatchTouchEvent",{type:"touchMove",touchPoints:[end]})
      await cdp.send("Input.dispatchTouchEvent",{type:"touchEnd",touchPoints:[]})
      await cdp.detach()
    } else {
      await page.mouse.move(start.x,start.y)
      await page.mouse.down()
      await page.mouse.move(end.x,end.y,{steps:4})
      await page.mouse.up()
    }
    const moved = await read()
    assert.ok(Math.abs(moved.address[0]-0.34)<0.015, JSON.stringify({start,end,moved:moved.address,width}))
    assert.ok(Math.abs(moved.address[1]-0.32)<0.015)
    await page.locator("#at-rest-on-ninth").press("Enter")
    await page.waitForFunction(view => document.querySelector("#at-rest-aperture").dataset.view === view,before)
    assert.equal(await aperture.getAttribute("data-selected"),"waistband")
    await page.reload()
    await wait()
    await elect("waistband")
    await page.locator("#at-rest-on-ninth").press("Enter")
    assert.deepEqual((await read()).address,moved.address)
    await page.locator("#at-rest-on-ninth").press("Enter")
    await elect("bodily-cob")
    const beforeCob = await aperture.getAttribute("data-view")
    await page.locator("#at-rest-cob-bearing").press("Enter")
    await aperture.and(page.locator("[data-out-bearing=bodily-cob]")).waitFor()
    await page.waitForFunction(() => JSON.parse(document.querySelector("#at-rest-aperture").dataset.view).eye
      .every((value,i)=>Math.abs(value-[6,4,-2][i])<1e-9))
    const eye = JSON.parse(await aperture.getAttribute("data-view")).eye
    assert.ok(Math.hypot(...eye.map((value,i) => value-[6,4,-2][i]))<1e-10)
    await page.locator("#at-rest-cob-bearing").press("Enter")
    await page.waitForFunction(view => document.querySelector("#at-rest-aperture").dataset.view === view,beforeCob)
    assert.equal(await standing(),originalStanding)
    assert.equal(await canvas.count(),1)
    assert.deepEqual(errors,[])
    results.push({viewport:[width,height],extents:extent(staged.bounds),partition:staged.partition,
      contraption:extent(staged.contraption),openingSlices:staged.opening_slices.length,
      flat:{before:original,after:moved},cobEye:eye,exactReturn:true,standing:JSON.parse(originalStanding)})
    await page.close()
  }
} finally { await browser.close() }
console.log(JSON.stringify({build,results},null,2))
