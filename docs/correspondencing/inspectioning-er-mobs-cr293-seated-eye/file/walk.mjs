import assert from "node:assert/strict"
import {mkdir, readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_EIGHT_PROFILES, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []
const captures = process.env.PSM_EIGHT_CAPTURE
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
  await form.locator("#profile_password").fill(process.env.SYNTHETIC_FIXTURE_PASSWORD)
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
const room = index => `ROOMING/0${index}`

try {
  for (const [key, input, chart, first, viewport] of replays.filter(([key]) =>
    !process.env.PSM_EIGHT_REPLAY || key === process.env.PSM_EIGHT_REPLAY)) {
    const {ctx, page, press, reveal, read, send} = await enter(fixture[key], input, viewport)
    const native = page.locator("#at-rest-native-iii")
    const action = id => native.locator(`button[data-native-iii="${id}"]`)

    if (input === "keyboard") {
      const scoop = page.locator("#at-rest-scoop")
      const summary = scoop.locator(":scope > summary")
      const side = scoop.getByLabel("Signed chart")
      const passage = scoop.getByLabel("Passage")
      const output = scoop.locator("output")
      const back = scoop.getByRole("button", {name:"Return to entering trial"})
      await reveal(native, summary)
      await summary.evaluate(el => {
        el.addEventListener("click", () => queueMicrotask(() => {
          const root = el.parentElement
          const chart = root.querySelector("[data-side]")
          root.dataset.firstOutput = root.querySelector("output").textContent
          chart.value = "B"
          chart.dispatchEvent(new Event("input", {bubbles:true}))
        }), {once:true})
      })
      await press(summary)
      assert.equal(await scoop.getAttribute("data-first-output"), "")
      await passage.press("Home")
      await passage.press("End")
      await press(back)
      await output.getByText(/A · Entering trial restored/).waitFor()
      assert.equal(await side.inputValue(), "A")
      assert.equal(await passage.inputValue(), "500")
      assert.ok(await summary.evaluate(el => el === document.activeElement))
      await side.selectOption("B")
      await passage.press("Home")
      await passage.press("End")
      await press(back)
      assert.equal(await side.inputValue(), "A")
      assert.equal(await passage.inputValue(), "500")
      await press(summary)
    }
    const chosen = room(first)
    const door = page.locator(`[id="at-rest-choice-${chosen}"]`)
    await reveal(native, action("touch"))
    await press(action("touch"))
    await page.waitForFunction(() => {
      const n = document.querySelector("#at-rest-hook")
      return window.liveSocket.owner(n).getHook(n).appliance.context.native_iii.phase === "seated"
    })
    const samples = Array.from({length:9}, (_, i) => {
      const angle = i * Math.PI / 5
      return [275 + 90 * Math.cos(angle), 272 + 90 * Math.sin(angle)]
    })
    assert.equal((await send("swirl", {samples})).context.native_iii.phase, "within")
    await reveal(page.locator("#at-rest-things"), door)
    await press(door)
    await page.locator(`#at-rest-aperture[data-selected="${chosen}"]`).waitFor()
    await press(action("regard-rooming"))
    await page.locator("#at-rest-gallery-regard-chart").selectOption(chart)
    const agar = page.locator("#at-rest-rooming-agar")
    const opener = agar.getByRole("button", {name:"Open Groundward File"})
    await reveal(agar, opener)
    await page.waitForFunction(() => {
      const node = document.querySelector("#at-rest-hook")
      const app = window.liveSocket.owner(node).getHook(node).appliance
      const eye = app.roomingRegard?.reading.eye
      return eye && app.camera.position.toArray().every((value, i) => Math.abs(value - eye[i]) < 1e-9)
    })
    const retained = await read()
    let origin
    const checkFile=async()=>{
      const request=(action,fields)=>send(action,fields,"at-rest-groundward")
    const modal = page.locator("#at-rest-groundward")
    const listing = modal.locator("#at-rest-groundward-entries")
    const glass = modal.locator("#at-rest-groundward-agar-glass")
    const trace = modal.locator("#at-rest-groundward-agar-trace")
      await press(opener)
      await modal.waitFor()
      await press(listing.locator('button[data-resource="folder"]').first())
      const file = listing.locator('button[data-resource="file"]').first()
      await file.waitFor()
      const fileId = await file.getAttribute("data-id")
      const revision = await file.getAttribute("data-revision")
      if (!origin) {
        assert.match((await request("file", {id:"missing-file", revision})).refusal, /exact source revision/)
        assert.match((await request("file", {id:fileId, revision:"stale"})).refusal, /exact source revision/)
        assert.match((await request("file", {id:fileId, revision, scope:"foreign"})).refusal, /signed Agar File/)
        assert.match((await request("file", {id:fileId, revision, holding:"foreign"})).refusal, /exact signed Groundward Holding/)
      }
      await press(file)
      await trace.getByText(/File-to-angle registration NIL/).waitFor()
      assert.match(await trace.textContent(), new RegExp(`File File ${fileId}`))
      assert.match(await trace.textContent(), /Grounding.ordinary_resources\/6/)

      const descriptor={fileId,revision}
      if(origin)assert.deepEqual(descriptor,origin)
      else origin=descriptor
      await press(modal.getByRole("button",{name:"Return",exact:true}))
      await modal.waitFor({state:"hidden"})
      assert.deepEqual(await read(),retained)
      console.log("SOURCE",key,JSON.stringify({revision,first:retained.native.first_touch.occasion,angle:null}))
    }
    if(process.env.FIRST_FILE)await checkFile()
    const section = agar.locator("[data-gallery-course]")
    const start = section.getByRole("button", {name:"Begin course at TWO"})
    await reveal(section, start)
    await section.getByText(/Idle in this ROOMING/).waitFor()
    const framing = section.locator("[data-gallery-framing]")
    const firstReading = framing.locator('[data-framing-pocket="first"]')
    const secondReading = framing.locator('[data-framing-pocket="second"]')
    const closure = framing.locator("[data-framing-closure]")
    const frameOpening = framing.locator("[data-framing-opening]")
    const identity = framing.locator("[data-framing-identity]")
    const pick = framing.getByLabel("Approach surveyed Door")
    const firstPlace = framing.getByRole("button",{name:"Place Pocketing ONE"})
    const secondPlace = framing.getByRole("button",{name:"Place Pocketing TWO"})
    const applyClosure = framing.getByRole("button",{name:"Set closure Conditioning"})
    const applyOpening = framing.getByRole("button",{name:"Set succeeding opening Conditioning"})
    const arrangement = framing.getByLabel("Pocketing arrangement")
    await reveal(framing, firstPlace)
    await firstReading.getByText(/filed source/).waitFor()
    assert.equal(await pick.locator("option").count(), 8)
    const initial = await read()
    const retainedOne=new Map()
    const two=framing.locator('[data-framing-pocket="second"]')
    const sample=async()=>[await firstReading.textContent(),await two.textContent()]
    const params={view:"current",holding:initial.native.first_touch.holding,occasion:initial.native.first_touch.occasion,chart,rooming:chosen}
    const compare=async extra=>send(null,{...params,...extra},"at-rest-gallery-framing")
    const originalPacket=await compare({})
    assert.ok(originalPacket.framing)
    for(const extra of [{file:{name:"same",revision:"different"}},{parent:"another"},{pin:"substitute"}]){
      assert.deepEqual(await compare(extra),originalPacket)
    }
    const stale=await compare({occasion:params.occasion+1})
    assert.ok(stale.refusal)
    console.log("CHECK",key,JSON.stringify({swappedDoor:(await compare({rooming:room(first%8+1)})).refusal??"read",stale:stale.refusal}))
    const ordering = Array.from({length:8}, (_, i) => 1 + (first - 1 + (chart === "A" ? i : 8 - i)) % 8)
    const targets = process.env.FIRST_FILE?[first]:input === "keyboard" ? [first, ordering[1]] : ordering
    const owner = ["synthetic",input,chart].join("-")

    async function go(index) {
      const address = room(index)
      await pick.selectOption(address)
      await identity.getByText(new RegExp(address + " · " + chart)).waitFor()
    }

    for (const index of targets) {
      await go(index)
      for (const [plan, label] of [["within","WITHIN"],["alongside","ALONGSIDE WITH"]]) {
        await arrangement.selectOption(plan)
        await framing.locator("[data-framing-relation]").getByText(new RegExp("^" + label + " ·")).waitFor()
        await framing.getByLabel("Across ONE").fill("0.02")
        await framing.getByLabel("Up ONE").fill("0.03")
        await framing.getByLabel("Depth ONE").fill("0.04")
        await framing.getByLabel("Footing ONE elevation").fill("1.70")
        await press(firstPlace)
        await framing.getByText("Pocketing ONE placed in PRETEND.",{exact:true}).waitFor()
        const firstAfter = await firstReading.textContent()
        if(plan==="within")retainedOne.set(index,firstAfter)
        else assert.equal(firstAfter,retainedOne.get(index))
        await framing.getByLabel("Up TWO").fill(plan==="within"?"0.01":"-0.02")
        await framing.getByLabel("Depth TWO").fill(plan==="within"?"0.03":"-0.01")
        await framing.getByLabel("Across TWO").fill(plan === "within" ? "-0.01" : "-0.04")
        await framing.getByLabel("Footing TWO elevation").fill("1.71")
        await press(secondPlace)
        await framing.getByText("Pocketing TWO placed in PRETEND.",{exact:true}).waitFor()
        assert.equal(await firstReading.textContent(), firstAfter)
        const placed=await sample(), relation=await framing.locator("[data-framing-relation]").textContent()
        if(index===first){
          await page.setViewportSize({...viewport,height:viewport.height+30})
          await page.setViewportSize(viewport)
          assert.deepEqual(await sample(),placed)
          await arrangement.selectOption(plan==="within"?"alongside":"within")
          await framing.locator("[data-framing-relation]").getByText(plan==="within"?/^ALONGSIDE/:/^WITHIN/).waitFor()
          assert.equal(await firstReading.textContent(), firstAfter)
          await arrangement.selectOption(plan)
          await framing.locator("[data-framing-relation]").getByText(new RegExp("^"+label)).waitFor()
          assert.deepEqual(await sample(),placed)
        }
        await framing.getByLabel("Closure ceiling").fill("1.75")
        await framing.getByLabel("Closure rule").selectOption("both")
        await press(applyClosure)
        await framing.getByText("Closure Conditioning compared.",{exact:true}).waitFor()
        await closure.getByText(/Both required · trial condition held/).waitFor()
        await framing.getByLabel("Footing ONE elevation").fill("1.75")
        await press(firstPlace)
        await closure.getByText(/ONE first.*held/).waitFor()
        await framing.getByLabel("Footing ONE elevation").fill("1.72")
        await press(firstPlace)
        await closure.getByText(/signed Footing distances \(0.03, 0.04\)/).waitFor()
        await framing.getByLabel("Footing TWO elevation").fill("1.76")
        await press(secondPlace)
        await closure.getByText(/TWO first.*Both required · trial condition held/).waitFor()
        await framing.getByLabel("Closure rule").selectOption("first")
        await press(applyClosure)
        await closure.getByText(/TWO first.*Either sufficient · trial condition reached/).waitFor()
        await framing.getByLabel("Footing ONE elevation").fill("1.76")
        await press(firstPlace)
        await closure.getByText(/TOGETHER.*trial condition reached/).waitFor()
        await framing.getByLabel("Closure rule").selectOption("both")
        await press(applyClosure)
        await closure.getByText(/TOGETHER.*Both required · trial condition reached/).waitFor()
        const inheritedOpening = await frameOpening.getByText(/Succeeding opening/).textContent()
        await framing.getByLabel("Closure ceiling").fill("1.76")
        await press(applyClosure)
        await closure.getByText(/Ceiling 1.76.*distances \(0, 0\).*TOGETHER/).waitFor()
        assert.equal((await frameOpening.textContent()).split(" · ")[0], inheritedOpening.split(" · ")[0])
        await framing.getByLabel("Closure ceiling").fill("1.75")
        await press(applyClosure)
        await closure.getByText(/Ceiling 1.75.*TOGETHER.*Both required/).waitFor()
        const closed = await closure.textContent()
        await framing.getByLabel("Succeeding opening elevation").fill("1.82")
        await press(applyOpening)
        await framing.getByText("Opening Conditioning compared.",{exact:true}).waitFor()
        await frameOpening.getByText(/Succeeding opening 1.82 · signed gap or overlap 0.07/).waitFor()
        assert.equal(await closure.textContent(), closed)
        const pairBefore=await sample()
        const before = await read()
        await press(framing.getByRole("button", {name:"Visit succeeding framing UP OVER"}))
        await identity.getByText(/Succeeding framing/).waitFor()
        assert.notDeepEqual((await read()).view, before.view)
        await press(framing.getByRole("button", {name:"BACK to current framing"}))
        await identity.getByText(/Current framing/).waitFor()
        assert.deepEqual((await read()).view, before.view)
        assert.deepEqual(await sample(),pairBefore)
        await press(framing.getByRole("button", {name:"Visit succeeding framing UP OVER"}))
        await identity.getByText(/Succeeding framing/).waitFor()
        await press(framing.getByRole("button", {name:"Withhold framing"}))
        await identity.getByText(/Current framing/).waitFor()
        assert.deepEqual((await read()).view, before.view)
        assert.deepEqual(await sample(),pairBefore)
        for (const [name, mode] of [["Regard TURN TWO · ALONG WITH","along"],["Regard TURN ONE · WITHIN","within"],["Regard TURN ZERO","zero"]]) {
          await press(framing.getByRole("button", {name,exact:true}))
          await section.locator("[data-bodily-readiness] button[aria-pressed=true]").getByText(
            mode === "along" ? /TURN TWO/ : mode === "within" ? /TURN ONE/ : /TURN ZERO/).waitFor()
        }
        const ended = await read()
        assert.deepEqual(ended.native.first_touch, initial.native.first_touch)
        assert.equal(ended.standing.turn, 0)
        console.log(JSON.stringify({
          build, owner, placed,relation,occasion:params.occasion,door:room(index), arrangement:label,
          first:await firstReading.textContent(), second:await secondReading.textContent(),
          closure:closed, opening:await frameOpening.textContent(),
          fixedAndMoving:await framing.locator("[data-framing-diagonal]").textContent(),
          decimal:await framing.locator("[data-framing-midpoint]").textContent(),
          receiving:await identity.textContent(), inverse:true,
          firstFailure:"No exact File parent in framing request",
          turn:0, demonstrated:["edit each","two closure rules","independent ceiling and opening","visit, BACK and withhold","direct TWO, ONE, ZERO"]
        }))
      }
    }

    await go(first)
    const reference = await read()
    for (const index of (process.env.FIRST_FILE?[]:[...ordering.slice(1).reverse(), first])) await go(index)
    const reverse = await read()
    assert.deepEqual(reverse.view, reference.view)
    assert.deepEqual(reverse.native.first_touch, initial.native.first_touch)
    const signed = initial.native.first_touch
    const wrong = await send(null, {rooming:chosen, chart, view:"current", holding:"foreign", occasion:signed.occasion}, "at-rest-gallery-framing")
    assert.match(wrong.refusal, /original FIRST TOUCH/)
    await press(framing.getByRole("button",{name:"Withhold framing"}))
    await framing.getByText(/Withheld at the retained Door/).waitFor()
    if(process.env.CHECK_REENTRY){
      const saved=await sample()
      await press(framing.getByRole("button",{name:"BACK to Gallery bearings"}))
      await page.locator("[data-gallery-framing]:not([open]) > summary:focus").waitFor()
      await reveal(framing,firstPlace)
      await firstReading.getByText(/filed source/).waitFor()
      const returned=await sample()
      console.log("REENTRY",JSON.stringify({same:JSON.stringify(saved)===JSON.stringify(returned),saved,returned}))
    }
    await press(framing.getByRole("button",{name:"Re-clasp prepared framing"}))
    await framing.getByText(/Prepared framing re-clasped/).waitFor()
    await press(framing.getByRole("button",{name:"BACK to Gallery bearings"}))
    await page.locator("[data-gallery-framing]:not([open]) > summary:focus").waitFor()
    await reveal(framing,firstPlace)
    await firstReading.getByText(/filed source/).waitFor()
    const reopened=await sample()
    await press(framing.getByRole("button",{name:"BACK to Gallery bearings"}))
    if(process.env.FIRST_FILE)await checkFile()
    console.log(JSON.stringify({build, owner,reopened,circuit:!process.env.FIRST_FILE, drift:0, firstRetained:true, foreignRefused:true, turn:0}))
    await ctx.close()
  }
  assert.deepEqual(errors, [])
} finally {
  await browser.close()
}
