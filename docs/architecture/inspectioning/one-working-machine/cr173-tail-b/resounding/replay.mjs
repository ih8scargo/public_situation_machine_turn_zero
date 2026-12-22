/** Ordinary PRETEND witness on authorized disposable fixtures. No material confirmation. */
import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT ?? "playwright")
const url = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_RESOUNDING_FIXTURE, "utf8"))
assert.match(url, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[0-9a-f]{40}$/)
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})

async function lane(name, input, perform) {
  const touch = input === "touch"
  const context = await browser.newContext({
    viewport: touch ? {width:390,height:844} : {width:1280,height:920}, hasTouch:touch, reducedMotion:"reduce"
  })
  try {
    const page = await context.newPage()
    page.setDefaultTimeout(15000)
    const hook = page.locator(".phx-connected #at-rest-hook")
    const panel = page.locator("#at-rest-native-iii")
    const action = key => panel.locator(`[data-native-iii="${key}"]`)
    const door = panel.locator('[data-native-door="ROOMING/01"]')
    const canvas = page.locator("#at-rest-canvas")
    const press = locator => touch ? locator.tap() : input === "keyboard" ? locator.press("Enter") : locator.click()
    const pauseFrame = () => page.evaluate(() => new Promise(resolve =>
      requestAnimationFrame(() => requestAnimationFrame(resolve))))
    const open = async element => {
      if (await element.getAttribute("open") === null) await press(element.locator(":scope > summary"))
    }
    await page.goto(url)
    await open(page.locator(".phx-connected #steward-profile"))
    const form = page.locator("#steward-credentials")
    await form.locator("#profile_name").fill(fixture[name])
    await form.locator("#profile_password").fill(process.env.PSM_RESOUNDING_PASSWORD)
    await Promise.all([page.waitForNavigation({waitUntil:"domcontentloaded"}),press(form.locator('[value="return"]'))])
    await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    await open(panel)

    const pointView = () => hook.evaluate(node => {
      const app = window.liveSocket.owner(node).getHook(node).appliance
      const {context: c} = app
      const n = app.native
      return {
        camera: app.aperture.dataset.view ?? "UNKNOWN",
        center: app.model.view.center.toArray(),
        selected: app.selected,
        electedDoor: n.door?.id ?? null,
        galleryDoor: n.gallery?.prepared?.door ?? null,
        preparedGalleryCenter: n.gallery?.prepared?.center ?? null,
        phase: n.phase,
        prospect: n.prospect?.address ?? null,
        lock: Boolean(n.token),
        detent: app.element("detent")?.textContent?.trim() || null,
        regardRevision: c.regard_revision ?? c.regardRevision ?? c.receiver_revision ?? "UNKNOWN",
        turn: c.standing.turn,
        material: c.restep.acquired ? "retained acquired receipt" : null,
        precedingLocativeReceipt: Boolean(n.receipt),
        source: n.prospect?.pocket ?? null,
        outreading: app.element("native-status")?.textContent?.trim() || null
      }
    })
    const held = async () => {
      const now = await pointView()
      assert.equal(now.turn, 0)
      assert.equal(now.material, null)
      assert.equal(now.precedingLocativeReceipt, false)
      return now
    }
    const entering = await held()
    assert.equal(entering.phase, "rest")
    if (name === "touch") {
      await open(page.locator("#at-rest-things"))
      await page.locator("#at-rest-choice-seated-human").press("Enter")
      await page.locator('#at-rest-aperture[data-selected="seated-human"]').waitFor()
      await page.locator("#at-rest-center").press("Enter")
      await page.locator("#at-rest-isolate").press("Enter")
      await canvas.evaluate(node => node.scrollIntoView({block:"center"}))
      const target = await hook.evaluate(node => {
        const app = window.liveSocket.owner(node).getHook(node).appliance
        const r = app.canvas.getBoundingClientRect()
        for (let iy=2;iy<58;iy++) for (let ix=2;ix<58;ix++) {
          const x = r.left + r.width * ix/60, y = r.top + r.height * iy/60
          if (document.elementFromPoint(x,y) === app.canvas &&
              app.hitIds({clientX:x,clientY:y})[0] === "seated-human") return {x,y}
        }
        return null
      })
      if (target) await page.touchscreen.tap(target.x,target.y)
      await action("touch").waitFor({state:"hidden",timeout:5000}).catch(error=>{
        if (error.name !== "TimeoutError") throw error
      })
      const afterTouch = await held()
      if (afterTouch.phase === "rest") return {name,input,entering,afterTouch,
        directDoorVisible:await door.isVisible(),physicalTargetFound:Boolean(target)}
      await page.locator("#at-rest-isolate").press("Enter")
    } else {
      await press(action("touch"))
    }
    await panel.locator("#at-rest-native-status").getByText(/draw the signed SWIRL|FROM WITHIN/).waitFor()
    const seated = await held()
    const direct = await door.isVisible()
    if (direct && name === "pointer") {
      await press(door)
      await page.locator('#at-rest-aperture[data-selected="ROOMING/01"]').waitFor()
      const selected = await held()
      return {name, input, entering, seated, directDoorVisible:direct, directSelected:selected}
    }
    // Independently exercise the authored SWIRL from each fresh entry.
    await canvas.evaluate(node => node.scrollIntoView({block:"center"}))
    await pauseFrame()
    const bounds = await canvas.boundingBox()
    const cdp = touch ? await context.newCDPSession(page) : null
    for (let i=0;i<=28;i++) {
      const angle = i * Math.PI * 1.75 / 28
      const x = bounds.x + bounds.width * (.5 + .18 * Math.cos(angle))
      const y = bounds.y + bounds.height * (.5 + .18 * Math.sin(angle))
      if (cdp) await cdp.send("Input.dispatchTouchEvent", {
        type:i ? "touchMove" : "touchStart",touchPoints:[{x,y}]
      })
      else {
        await page.mouse.move(x,y)
        if (!i) await page.mouse.down()
      }
    }
    if (cdp) await cdp.send("Input.dispatchTouchEvent", {type:"touchEnd",touchPoints:[]})
    else await page.mouse.up()
    await page.waitForFunction(() => {
      const node = document.querySelector("#at-rest-hook")
      const app = window.liveSocket.owner(node).getHook(node).appliance
      return ["within","rooming"].includes(app.native.phase)
    }, null, {timeout:4500}).catch(error=> {
      if (error.name !== "TimeoutError") throw error
    })
    const afterSwirl = await held()
    const record = {name,input,entering,seated,directDoorVisible:direct,afterSwirl}
    if (afterSwirl.phase !== "within" || !(await door.isVisible())) return record

    await press(door)
    await page.locator('#at-rest-aperture[data-selected="ROOMING/01"]').waitFor()
    record.selected = await held()
    if (name === "center") {
      await press(page.locator("#at-rest-center"))
      await pauseFrame()
      record.centered = await held()
    }
    await press(action("door"))
    await action("pocket").waitFor()
    await press(action("pocket"))
    await action("lock").waitFor()
    record.prepared = await held()
    assert.deepEqual(record.prepared.prospect,[0,0])
    assert.equal(record.prepared.lock,false)

    if (perform === "withhold") {
      await pauseFrame()
      record.returned = await held()
      assert.deepEqual(record.prepared,record.returned)
    }
    if (perform === "return") {
      await press(action("lock"))
      await action("unlock").waitFor()
      record.locked = await held()
      await press(action("return"))
      await pauseFrame()
      record.returned = await held()
    }
    if (perform === "withdraw") {
      await press(action("close"))
      await action("pocket").waitFor({state:"hidden"})
      record.returned = await held()
    }
    if (perform === "unlock") {
      await press(action("lock"))
      await action("unlock").waitFor()
      record.locked = await held()
      await press(action("unlock"))
      await action("lock").waitFor()
      record.returned = await held()
    }
    if (perform === "back") {
      await press(action("regard-rooming"))
      await action("back-gallery").waitFor()
      record.inRegard = await held()
      await press(action("back-gallery"))
      await action("regard-rooming").waitFor()
      await page.waitForFunction(view => document.querySelector("#at-rest-aperture").dataset.view === view,
        record.prepared.camera,{timeout:5000}).catch(error=> {
        if (error.name !== "TimeoutError") throw error
      })
      record.returned = await held()
    }
    return record
  } finally {
    await context.close()
  }
}

try {
  const rows = []
  const chosen = process.env.PSM_RESOUNDING_LANES?.split(",")
  for (const [name,input,act] of [
    ["pointer","pointer","return"], ["keyboard","keyboard","return"], ["touch","touch","return"], ["touchButton","touch","return"],
    ["withdrawal","keyboard","withdraw"], ["inverse","keyboard","return"],
    ["back","keyboard","back"], ["withholding","keyboard","withhold"], ["reset","keyboard","unlock"], ["center","pointer","return"]
  ]) {
    if (chosen && !chosen.includes(name)) continue
    if (!fixture[name]) continue
    rows.push(await lane(name,input,act))
    await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({build,observations:rows},null,2)+"\n")
  }
} finally {
  await browser.close()
}
