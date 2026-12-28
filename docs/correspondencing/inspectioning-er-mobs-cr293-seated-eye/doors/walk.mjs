import assert from "node:assert/strict"
import {mkdir, readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_BODILY_PROFILES, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []
const captures = process.env.PSM_BODILY_CAPTURE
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
const room = index => `ROOMING/0${index}`

try {
  for (const [key, input, chart, first, viewport] of replays.filter(([key]) =>
    !process.env.PSM_BODILY_REPLAY || key === process.env.PSM_BODILY_REPLAY)) {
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
const initial=(await read()).native.first_touch
for(const offset of (key==="c"&&process.env.CHECK_PANEL?[0,1,2,3,4,5,6,7,0]:key==="c"?[0]:[0,1,2,3,4,5,6,7,0,7,6,5,4,3,2,1,0])){
 const chosen=room(1+(first-1+offset* (key==="b"?-1:1)+8)%8)
 console.log("approach",key,chosen)
 const door=page.locator('[id="at-rest-choice-'+chosen+'"]')
    await reveal(page.locator("#at-rest-things"), door)
    await press(door)
    await page.locator(`#at-rest-aperture[data-selected="${chosen}"]`).waitFor()
    await press(action("regard-rooming"))
await page.locator("#at-rest-rooming-registration").waitFor()
const opt=page.locator("#at-rest-rooming-pocketing")
const snap=()=>page.locator("#at-rest-hook").evaluate(async node=>{
 await new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(r)))
 const app=window.liveSocket.owner(node).getHook(node).appliance
 const g=app.roomingRegard?.reading.gallery
 return {camera:app.camera.position.toArray(),matrix:app.camera.matrixWorld.toArray(),points:g?.pockets.map(p=>p.center),angle:g?.degrees}
})
const options=await opt.locator("option").allTextContents()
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
if(process.env.CHECK_PANEL){
 await opt.selectOption("1")
 const cap=page.locator("#at-rest-rooming-closure")
 const older=await page.locator("[data-architecture=closure-arrange],[data-architecture=coiling-footing]").evaluateAll(els=>els.map(e=>({action:e.dataset.architecture,value:e.dataset.value,hiddenAncestor:e.closest("[hidden]")?.id??null,disabled:e.disabled,visible:!!e.getClientRects().length})))
 const result={chosen,older,capHidden:await cap.evaluate(e=>e.hidden)}
 if(!result.capHidden){
  await reveal(cap,cap.locator("#at-rest-rooming-closure-start"))
  for(const op of ["start","return","cancel"])await press(cap.locator("#at-rest-rooming-closure-"+op))
  result.focusAfterCancel=await page.evaluate(()=>document.activeElement.id)
 }
 await press(action("back-gallery"))
 await page.locator("#at-rest-rooming-registration").waitFor({state:"hidden"})
 result.back=await page.evaluate(()=>[document.activeElement.tagName,document.activeElement.dataset.nativeIii])
 console.log("CHECK "+JSON.stringify(result))
 continue
}
const base=await snap(),views=[]
for(const v of ["1","2","1","0"]){await opt.selectOption(v);views.push(await snap())}
const controls=await page.locator("button,select,input").evaluateAll(els=>els.map(e=>e.getAttribute("aria-label")||e.textContent.trim()).filter(s=>/footing|alongside|closing conditioning|opening conditioning|fashion pocket/i.test(s)&&s.length<180))
    const section = agar.locator("[data-gallery-course]")
    const start = section.getByRole("button", {name:"Begin course at TWO"})
    await reveal(section, start)
    await section.getByText(/Idle in this ROOMING/).waitFor()
    const panel = section.locator("[data-drawbridge]")
    const preview = panel.getByRole("button",{name:"PRETEND STEP"})
    const status = panel.getByRole("status")
    await reveal(panel, preview)
    await panel.getByText(/Current FIRST TOUCH · prepared Drawbridge/).waitFor()
    assert.match(await panel.locator("[data-drawbridge-station]").textContent(), /FIRST TOUCH.*authored I NIL.*cage sample 48.*Detent NIL/)
    const ready = panel.locator("[data-bodily-readiness]")
    const along = ready.getByRole("button",{name:"Regard TURN TWO · ALONG WITH"})
    const within = ready.getByRole("button",{name:"Regard TURN ONE · WITHIN"})
    const zero = ready.getByRole("button",{name:"Regard TURN ZERO · arrival"})
    await ready.getByText(/Original prepared Purchase · both HALVES at arrival/).waitFor()
    const parent = ready.getByText(/Centered .01 on the original FIRST TOUCH/)
    const originalParent = await parent.textContent()
    await press(along)
    await ready.getByText(/succeeding .09 excludes this same prepared .01/).waitFor()
    assert.equal(await along.getAttribute("aria-pressed"), "true")
    await press(within)
    await ready.getByText(/Count the included .010 once/).waitFor()
    assert.equal(await parent.textContent(), originalParent)
    await press(along)
    await ready.getByText(/succeeding .09 excludes this same prepared .01/).waitFor()
    await press(ready.getByRole("button",{name:"BACK to TURN ZERO Regarding"}))
    await ready.getByText(/Original prepared Purchase · both HALVES at arrival/).waitFor()
    assert.ok(await zero.evaluate(el => el === document.activeElement))
    await ready.getByText(/Normal .010 gives along-Line 0.014521239. Normal .040 gives 0.058084957/).waitFor()
    await ready.getByText(/signed address 0.546753285 · outside the finite ONE/).waitFor()
    const field = panel.getByLabel("Prospective STEP elevation")
const original=retained
await field.fill("1.275")
await press(preview)
await panel.getByText(/PRETEND STEP · original COB mark retained/).waitFor()
const marks=await panel.locator("[data-drawbridge-marks]").textContent()
    const params = {rooming:chosen, chart, station:26, operation:"read",
      holding:original.native.first_touch.holding, occasion:original.native.first_touch.occasion}
    const stale = await send(null, {...params, occasion:params.occasion + 1}, "at-rest-drawbridge")
    assert.match(stale.refusal, /same owner/)
    const foreign = await send(null, {...params, holding:"foreign"}, "at-rest-drawbridge")
    assert.match(foreign.refusal, /same owner/)
    await press(panel.getByRole("button", {name:"Regard HALF from 27 → 28"}))
    const way = panel.locator("[data-half-passageway]")
    await way.getByText(/inside Monitor stock/).waitFor()
    await way.getByText(/Positive control inside within ONE.*Reversed face refused.*Fixed original origin refused/).waitFor()
    await way.getByText(/Curved ONE chord 0.987027265.*Road receipt, operative Loop and supported side NIL/).waitFor()
    const center = panel.locator("[data-centered-purchase]")
    await center.getByText(/HALF FOR HERE −.500 .*P .*HALF FOR OVER ACROSS \+.500/).waitFor()
    await center.getByText(".04 S-E-A-M · THE LAWFUL QUADRANGLING MENTING",{exact:true}).waitFor()
    await center.getByText(/Signed face -0.02.*Along ONE/).waitFor()
    await center.getByText(/Signed face 0.02.*Along ONE/).waitFor()
    const geometry = await center.getByText(/Horse Stanchion fixed/).textContent()
    const draw = () => page.locator("#at-rest-hook").evaluate(node => {
      const app = window.liveSocket.owner(node).getHook(node).appliance
      return app.roomingRegard.drawbridgeDrawing.children.map(child => ({
        position: child.position.toArray(), vertices: Array.from(child.geometry?.attributes?.position?.array ?? [])
      }))
    })
    const before = await draw()
    assert.ok(before.length >= 8)
    await press(panel.getByRole("button",{name:"PRETEND the line FROM DOWN UNDER"}))
    await center.getByText(/PRETEND office · FROM DOWN UNDER/).waitFor()
    assert.equal(await center.getByText(/Horse Stanchion fixed/).textContent(), geometry)
    assert.deepEqual(await draw(), before)
    await press(panel.getByRole("button",{name:"Restore UP FOR PRETENDING FROM THERE"}))
    await center.getByText(/PRETEND office · UP FOR PRETENDING FROM THERE/).waitFor()
    const attempted = await send(null, {...params, operation:"transfer", passage:true, passage_side:"across"}, "at-rest-drawbridge")
    assert.match(attempted.refusal, /finite elevation/)
    await press(panel.getByRole("button", {name:"Return 28 → 27"}))
    await panel.getByText(/28 → 27 · original locality retained/).waitFor()
    assert.equal(await way.textContent(), "")
    assert.ok(await panel.getByRole("button", {name:"Regard HALF from 27 → 28"}).evaluate(el => el === document.activeElement))
    await press(panel.getByRole("button",{name:"Withhold STEP"}))
    await panel.getByText(/STEP withheld/).waitFor()
    await panel.getByText(/No prospective displacement/).waitFor()
    await press(preview)
    await panel.getByText(/PRETEND STEP · original COB mark retained/).waitFor()
    await press(panel.getByRole("button",{name:"Re-clasp original"}))
    await panel.getByText(/Re-clasped the original comparison/).waitFor()
    await press(panel.getByRole("button",{name:"BACK from Drawbridge"}))
    await page.locator("[data-drawbridge]:not([open]) > summary:focus").waitFor()
await press(action("back-gallery"))
await page.locator("#at-rest-rooming-registration").waitFor({state:"hidden"})
const returned=await read()
assert.deepEqual(returned.native.first_touch,initial)
assert.deepEqual(returned.standing,retained.standing)
console.log("DATA "+JSON.stringify({key,chart,chosen,build,input,viewport,options,controls,base,views,marks,geometry,survey:retained.survey.survey,first:initial.occasion,focus:await page.evaluate(()=>document.activeElement.id),view:returned.view}))
}
await ctx.close()
}
assert.deepEqual(errors,[])
}finally{await browser.close()}
