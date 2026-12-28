import assert from "node:assert/strict"
import {mkdir, readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_PREREF_PROFILES, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []
const captures = process.env.PSM_PREREF_CAPTURE
if (captures) await mkdir(captures, {recursive:true})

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
  const send = (action, fields = {}, event = "at-rest-native-iii") => hook.evaluate((node, {action, fields, event}) => {
    const app = window.liveSocket.owner(node).getHook(node).appliance
    const context = app.context
    return new Promise(resolve => app.hook.pushEvent(event, {
      action, source: context.selected?.source, scope: context.scope,
      geometry_revision: context.geometry_revision, receiver_revision: context.receiver_revision,
      ...(event === "at-rest-groundward" ? {office: "agar", holding: app.groundwardAgar.holding.id,
        browse: app.groundwardBrowse, step: app.groundward.step} : {}),
      ...fields
    }, resolve))
  }, {action, fields, event})
  return {ctx, page, press, reveal, read, send}
}

const replays = [
  ["a", "pointer", "A", 1, {width:1440,height:900}],
  ["b", "touch", "B", 5, {width:390,height:844}],
  ["c", "keyboard", "B", 3, {width:900,height:900}]
]
try {
  for (const [key, input, chart, first, viewport] of replays.filter(([key]) =>
    !process.env.PSM_PREREF_REPLAY || key === process.env.PSM_PREREF_REPLAY)) {
    const {ctx, page, press, reveal, read, send} = await enter(fixture[key], input, viewport)
    const native = page.locator("#at-rest-native-iii")
    const action = id => native.locator(`button[data-native-iii="${id}"]`)
    const room = index => `ROOMING/0${index}`
    const start = room(first)
    const door = page.locator(`[id="at-rest-choice-${start}"]`)
    const eligible = process.env.PSM_PREREF_ELIGIBLE === "1"
    if (!eligible) {
      await reveal(native, action("touch"))
      await press(action("touch"))
      await page.waitForFunction(() => window.liveSocket.owner(document.querySelector("#at-rest-hook"))
        .getHook(document.querySelector("#at-rest-hook")).appliance.context.native_iii.phase === "seated")
      const samples = Array.from({length:9}, (_, index) => {
        const angle = index * Math.PI / 5
        return [275 + 90 * Math.cos(angle), 272 + 90 * Math.sin(angle)]
      })
      assert.equal((await send("swirl", {samples})).context?.native_iii?.phase, "within")
    }
    await reveal(page.locator("#at-rest-things"), door)
    await press(door)
    await page.locator(`#at-rest-aperture[data-selected="${start}"][data-renderer="three"]`).waitFor()
    const initial = await read()
    if (eligible) assert.ok(initial.native.receipt)
    await reveal(native, action("regard-rooming"))
    await press(action("regard-rooming"))
    const chartControl = page.locator("#at-rest-gallery-regard-chart")
    await chartControl.selectOption(chart)
    const agar = page.locator("#at-rest-rooming-agar")
    const opener = agar.getByRole("button", {name:"Open Groundward File"})
    const modal = page.locator("#at-rest-groundward")
    const listing = modal.locator("#at-rest-groundward-entries")
    const glass = modal.locator("#at-rest-groundward-agar-glass")
    const trace = modal.locator("#at-rest-groundward-agar-trace")
    const camera = () => page.locator("#at-rest-hook").evaluate(node => {
      const camera = window.liveSocket.owner(node).getHook(node).appliance.camera
      return [camera.matrixWorld.toArray(), camera.projectionMatrix.toArray()]
    })
    const request = (action, fields) => send(action, fields, "at-rest-groundward")
    let originalFile

    const path = [start,room(first===1?5:1)]
    for (const [step, id] of path.entries()) {
      if (step > 0) await page.locator("#at-rest-rooming-route-door").selectOption(id)
      await page.waitForFunction(id => {
        const node = document.querySelector("#at-rest-hook")
        return window.liveSocket.owner(node).getHook(node).appliance.roomingRegard?.reading.route.toward === id
      }, id)
      await reveal(agar, opener)
      await agar.getByText(/Mounted axis, shared aperture and physical pinnings: NIL/).waitFor()
      const retained = await read()
      assert.equal(Boolean(retained.route.available.opening), id === room(1))
      const depth = page.locator("#at-rest-rooming-pocketing")
      const depthStatus = page.locator("#at-rest-rooming-depth")
      for (const [value, label] of [["1", "ONE"], ["2", "TWO"], ["1", "ONE"], ["0", "Door"]]) {
        await depth.selectOption(value)
        await depthStatus.getByText(new RegExp(`Selected ${label}`)).waitFor()
      }
      const matrix = await camera()
      await press(opener)
      await modal.waitFor()
      await press(listing.locator('button[data-resource="folder"]').first())
      const file = listing.locator('button[data-resource="file"]').first()
      await file.waitFor()
      const fileId = await file.getAttribute("data-id")
      const revision = await file.getAttribute("data-revision")
      if (step === 0) {
        assert.match((await request("file", {id:fileId,revision,step:null})).refusal,/election has changed/)
        assert.match((await request("file", {id:fileId,revision,browse:"stale"})).refusal,/originating Groundward File/)
        assert.match((await request("file", {id:"missing-file", revision})).refusal, /exact source revision/)
        assert.match((await request("file", {id:fileId, revision:"stale"})).refusal, /exact source revision/)
        assert.match((await request("file", {id:fileId, revision, step:"stale"})).refusal, /Folder or File election has changed/)
        assert.match((await request("file", {id:fileId, revision, scope:"foreign"})).refusal, /signed Agar File/)
        assert.match((await request("file", {id:fileId, revision, holding:"foreign"})).refusal, /exact signed Groundward Holding/)
      }
      await press(file)
      await trace.getByText(/File-to-angle registration NIL/).waitFor()
      assert.match(await trace.textContent(), new RegExp(`File File ${fileId}`))
      assert.match(await trace.textContent(), /Grounding.ordinary_resources\/6/)
      const sourceTrace = await trace.textContent()
      originalFile ??= sourceTrace
      assert.equal(sourceTrace, originalFile)
      await press(glass.locator(":scope > summary"))
      const pre = glass.locator("#at-rest-groundward-pre-reference")
      const status = pre.getByRole("status")
      await status.getByText(/1\.232135 px · P→Q 1\.324398/).waitFor()
      const placements = pre.locator("p").last()
      await press(pre.getByRole("button", {name:"Regard ALONGSIDE WITH"}))
      assert.match(await placements.textContent(), /Actual spatial parent NIL · trial parent NIL/)
      if (eligible && id === room(1)) assert.match(await placements.textContent(), /Antecedent FIRST rooming:pretend\/01\/pocketing\/01/)
      await press(pre.getByRole("button", {name:"Regard FROM WITHIN"}))
      assert.match(await placements.textContent(), new RegExp(`trial parent ${id}/PRETEND/Pocketing/1`))
      if (eligible && id === room(1)) assert.match(await placements.textContent(), /established directed FROM WITHIN preview has an eligible/)
      if (id === room(5)) assert.match(await placements.textContent(), /needs its own directed FIRST/)
      const pose=await page.locator("#at-rest-hook").evaluate(node=>{
        const a=window.liveSocket.owner(node).getHook(node).appliance
        const cam=a.camera
        return {eye:cam.position.toArray(),direction:cam.getWorldDirection(cam.position.clone()).toArray(),target:a.model.view.center.toArray()}
      })
      console.log(JSON.stringify({input,eligible,id,fileId,pose,first:!!retained.native.receipt,firstShown:(await placements.textContent()).includes("Antecedent FIRST rooming:pretend/01/pocketing/01"),own:!!retained.route.available.opening}))
      console.log(JSON.stringify({stage:"File",id,original:(await placements.textContent()).includes("Holding's original FIRST rooming:pretend/01/pocketing/01"),angleNil:sourceTrace.includes("File-to-angle registration NIL"),issueButtons:await modal.getByRole("button",{name:/begin issuing|first pin/i}).count()}))
      if (step === 0 || id===room(5)) {
        await press(pre.getByRole("button", {name:"Aim next"}))
        await status.getByText(/Half aim.*22\.878439/).waitFor()
        await press(pre.getByRole("button", {name:"Test projection limit"}))
        await status.getByText(/First display limit right/).waitFor()
        await press(pre.getByRole("button", {name:"Aim next"}))
        await status.getByText(/Full aim.*22\.500000/).waitFor()
        await press(pre.getByRole("button", {name:"Regard HERE FROM OVER ACROSS"}))
        await status.getByText(/First display limit left/).waitFor()
        await pre.getByLabel("View scale").selectOption("0")
        await status.getByText(/Singular control retains the last valid bearing/).waitFor()
        await pre.getByLabel("View scale").selectOption("1")
        await press(pre.getByRole("button", {name:"Withhold aim"}))
        await status.getByText(/Withheld. Returned to the original intended reference/).waitFor()
        assert.deepEqual(await camera(), matrix)
        if (captures) await pre.screenshot({path:`${captures}/${input}-pre-reference.png`})
      }
      assert.equal(await trace.textContent(),originalFile)
      await press(modal.getByRole("button", {name:"Return", exact:true}))
      await modal.waitFor({state:"hidden"})
      assert.equal(await page.evaluate(() => document.activeElement.id), "at-rest-rooming-agar-file")
      assert.deepEqual(await read(), retained)
      assert.deepEqual(await camera(), matrix)
      if(step===0) {
        const ray=name=>page.locator("#at-rest-rooming-"+name)
        await reveal(ray("virtual"),ray("yaw"))
        for(const [stage,yaw,pitch] of [["alpha",-5.71059313749964,0],["wrap",360,0],["beta",26.56505117707799,0],["pivot",45,0],["reverse",26.56505117707799,0],["planOnly",Math.atan2(-1,1.7708622481510412)*180/Math.PI,0],["aim",Math.atan2(-1,1.7708622481510412)*180/Math.PI,Math.atan2(.6330441023431517,Math.hypot(1,1.7708622481510412))*180/Math.PI]]) {
          await ray("yaw").fill(String(yaw));await ray("pitch").fill(String(pitch))
          await press(ray("virtual-preview"))
          await page.waitForFunction(([yaw,pitch])=>{
            const n=document.querySelector("#at-rest-hook"),a=window.liveSocket.owner(n).getHook(n).appliance
            const v=a.roomingRegard?.virtual
            return v && v.yaw===yaw%360 && v.pitch===pitch
          },[yaw,pitch])
          const v=await page.locator("#at-rest-hook").evaluate(n=>{
            const a=window.liveSocket.owner(n).getHook(n).appliance
            const {yaw,pitch,render,first_limit,kind}=a.roomingRegard.virtual
            return {yaw,pitch,render,first_limit,kind}
          })
          const current=await read()
          for(const key of ["standing","native","selected"])assert.deepEqual(current[key],retained[key])
          console.log(JSON.stringify({stage,entered:yaw,...v,equal:true}))
        }
        await press(ray("virtual-return"))
        assert.deepEqual(await read(),retained)
      }
    }
    await press(action("back-gallery"))
    assert.deepEqual(await read(), initial)

    const ninth = page.locator("#at-rest-choice-ninth-perch")
    await reveal(page.locator("#at-rest-things"), ninth)
    await press(ninth)
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
    const reference=await read()
    const pad=page.locator("[data-tracking-pad]")
    const poll=async stage=>{
      const data=await page.locator("#at-rest-hook").evaluate(node=>{
        const a=window.liveSocket.owner(node).getHook(node).appliance,t=a.galleryPlan.tracking
        return {raw:t.cursor,origin:t.source.center,dir:a.camera.getWorldDirection(a.camera.position.clone()).toArray(),offset:a.context.native_iii.receipt?.address??null,phase:a.context.native_iii.phase,turn:a.context.standing.turn}
      })
      assert.deepEqual(await read(),reference)
      console.log(JSON.stringify({stage,...data,rawContextEqual:true}))
    }
    await reveal(native,pad);await pad.press("Escape");await poll("entry")
    await pad.press("ArrowUp");await pad.press("ArrowUp");await pad.press("Shift+ArrowLeft");await poll("pause")
    await page.waitForTimeout(300);await poll("paused")
    await pad.press("Shift+ArrowRight");await poll("resume")
    await pad.press("ArrowRight");await poll("beta")
    await pad.press("ArrowRight");await poll("pivot")
    await pad.press("ArrowLeft");await poll("reverse")
    await pad.press("Escape");await poll("cancel")
    const card = id => page.locator("#ninth-course-" + id)
    await press(card("open"))
    await card("card").selectOption("2")
    await page.waitForFunction(() => Boolean(JSON.parse(
      document.querySelector("[data-ninth-course]").dataset.reading || "null")?.standing_geometry?.agar))
    for (const id of ["standing-geometry", "closing-register", "agar"])
      await press(card(id).locator(":scope > summary"))
    await card("agar").getByText(/Mounted axis, shared aperture and physical pinnings: NIL/).waitFor()
    await press(card("agar-file"))
    await modal.waitFor()
    await press(modal.getByRole("button", {name:"Return", exact:true}))
    await modal.waitFor({state:"hidden"})
    assert.equal(await page.evaluate(() => document.activeElement.id), "ninth-course-agar-file")
    console.log(JSON.stringify({build, input, chart, start, routes:path.length, realFile:true, exactReturn:true, eligible,
      adverse:["missing step","stale browse","missing", "stale revision", "stale step", "foreign", "wrong Holding"], detachedOnly:true, closingRegister:true}))
    await ctx.close()
  }
  assert.deepEqual(errors, [])
} finally {
  await browser.close()
}
