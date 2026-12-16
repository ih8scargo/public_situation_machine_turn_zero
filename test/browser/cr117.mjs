import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_CR109_FIXTURE_FILE, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []
const layouts = [[1280,920,"pointer"], [390,844,"touch"], [844,390,"keyboard"]]

async function approach(profile, [width,height,input]) {
  const context = await browser.newContext({viewport:{width,height}, hasTouch:input === "touch", reducedMotion:"reduce"})
  const page = await context.newPage()
  page.setDefaultTimeout(60000)
  page.on("pageerror", error => errors.push(error.message))
  const button = locator => input === "touch" ? locator.tap() : input === "keyboard" ? locator.press("Enter") : locator.click()
  const open = async details => {
    if (await details.getAttribute("open") === null) await button(details.locator(":scope > summary"))
  }

  assert.equal((await page.goto(entrance)).status(),200)
  const profilePanel = page.locator(".phx-connected #steward-profile")
  await profilePanel.waitFor()
  await open(profilePanel)
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(profile)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([page.waitForNavigation({waitUntil:"domcontentloaded"}),
    button(form.locator('[name="profile[action]"][value="return"]'))])
  await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"),build)
  await open(page.locator("#at-rest-things"))
  await button(page.locator("#at-rest-choice-ninth-perch"))
  await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
  await open(page.locator("#at-rest-understage"))

  const hook = page.locator("#at-rest-hook")
  const snapshot = () => hook.evaluate(el => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    return {standing:app.context.standing, receiver:app.context.receiver_revision,
      view:app.aperture.dataset.view, source:app.context.selected.source}
  })
  return {context,page,button,open,snapshot,hook}
}

const frames="4 11 5 4 3 7 6 0\n16 6 2 1 0 1 1 0\n1 2 3 2 2 2 1 -1"
const resume=!!process.env.PSM_RESUME
const results=[]
try {
  for (const layout of resume ? [layouts[2]] : layouts) {
    const {context,page,button,open,snapshot,hook}=await approach(fixture.visitor,layout)
    const before=await snapshot()
    const el=id=>page.locator("#at-rest-"+id)
    const score=name=>page.locator("[data-score="+name+"]")
    const arch=(name,value)=>el("architecture").locator('[data-architecture="'+name+'"]'+
      (value?'[data-value="'+value+'"]':'')).filter({visible:true})
    const first=!resume && layout===layouts[0]
    const pulse=k=>el("pulse").locator("[data-pulse="+k+"]")
    const pending=page.locator('[data-docent="buttoning"]').locator("..")
    assert.equal(await pending.locator("summary").count(),1)
    await open(el("pulse"))
    await pulse("ms").fill("250")
    await pulse("pattern").fill("X.x.")
    await button(pulse("start"))
    await pulse("tick").getByText(/Pulse /).waitFor()
    const start=await pulse("tick").textContent()
    const refusal=await hook.evaluate(el=>new Promise(done=>{
      const app=window.liveSocket.owner(el).getHook(el).appliance
      app.sendPreference("at-rest-bounded-furnishing",{mode:"pedal",request:3},done)
    }))
    assert.match(refusal.refusal,/Pedal is withdrawn/)
    await page.waitForTimeout(580)
    const after=await pulse("tick").textContent()
    assert.notEqual(start,after)
    await button(pulse("pause"))
    const held=await pulse("tick").textContent()
    await page.waitForTimeout(450)
    assert.equal(await pulse("tick").textContent(),held)
    await button(pulse("pause"))
    await page.waitForTimeout(530)
    assert.notEqual(await pulse("tick").textContent(),held)
    await button(pulse("stop"))
    assert.equal(await pulse("tick").textContent(),"")
    await button(el("pulse").locator(":scope > summary"))
    assert.deepEqual(await snapshot(),before)
    await open(el("architecture"))
    await button(arch("open","framing"))
    await button(arch("framing-panel","on-on"))
    await button(el("on-on-ahead"))
    await el("on-on-tone").and(page.locator(":enabled")).waitFor()
    if(first) {
      await el("on-on-hz").fill("360")
      await el("on-on-level").fill("4")
      await button(el("on-on-tone"))
      await el("on-on-sound-reading").getByText(/Tone saved/).waitFor()
    }
    // Exercise occlusion before any pointer pick in the keyboard course.
    if (layout[2] === "keyboard") {
      for (let i=0;i<7;i++) await button(el("toward"))
      for (let i=0;i<5;i++) await button(el("reduce"))
      await page.waitForFunction(view=>document.querySelector("#at-rest-aperture").dataset.view!==view,before.view)
    }
    await open(el("score"))
    await score("source").getByText(/360 Hz/).waitFor()
    if(first) {
      await score("pulse").fill("320")
      await score("pattern").fill("X.x.")
      await score("frames").fill("1 1 4 2 3 9 1 0")
      await button(score("preview"))
      await score("status").getByText(/Frame 1/).waitFor()
      await score("frames").fill(frames)
      const old=await hook.evaluate(el=>window.liveSocket.owner(el).getHook(el).appliance.score.source.guard)
      await button(score("save"))
      await score("status").getByText(/Saved score 1/).waitFor()
      const result=await hook.evaluate((el,guard)=>new Promise(done=>{
        const app=window.liveSocket.owner(el).getHook(el).appliance
        app.sendPreference("at-rest-on-on",{operation:"score-clear",guard,token:app.onOnToken},done)
      }),old)
      assert.ok(result.refusal)
    }
    assert.equal(await score("frames").inputValue(),frames)
    if(first) {
      await score("pulse").fill("410")
      await button(score("save"))
      await score("status").getByText(/Saved score 2/).waitFor()
      const guard=async()=>hook.evaluate(el=>window.liveSocket.owner(el).getHook(el).appliance.score.source.guard)
      const saved=await guard()
      await button(score("save"))
      await page.waitForFunction(()=> {
        const el=document.querySelector("#at-rest-hook")
        return !window.liveSocket.owner(el).getHook(el).appliance.onOnRequest
      })
      assert.equal(await guard(),saved)
      assert.match(await score("status").textContent(),/Saved score 2/)
      await button(score("earlier"))
      await score("status").getByText(/320 ms per pulse/).waitFor()
      await button(score("stop"))
    }
    assert.equal(await score("pulse").inputValue(),"410")
    await score("link").check()
    await score("repeat").check()
    await score("percussion").check()
    await score("clock").evaluate(el=>{
      window.scoreSteps=[]
      new MutationObserver(()=>{
        const text=el.textContent
        if (text) window.scoreSteps.push([text,document.querySelector("[data-pulse=tick]").textContent])
      }).observe(el,{childList:true})
    })
    await button(score("replay"))
    await score("clock").getByText(/420.000 Hz/).waitFor()
    await score("word").getByText("independent",{exact:true}).waitFor()
    assert.match(await score("status").textContent(),/quiet/)
    const anchor=await hook.evaluate(el=>{
      const app=window.liveSocket.owner(el).getHook(el).appliance
      const label=document.querySelector("#at-rest-furnishing-mark-1")
      return {word:label.textContent,visibility:app.standingMark(app.architecture.onOn.grip),
        hidden:label.hidden}
    })
    assert.equal(anchor.word,"independent")
    assert.equal(anchor.hidden,anchor.visibility!=="visible")
    await button(score("pause"))
    const frozen=await score("clock").textContent()
    await page.waitForTimeout(420)
    assert.equal(await score("clock").textContent(),frozen)
    await button(score("pause"))
    await score("clock").getByText(/frame 2 .*rest/).waitFor()
    await score("clock").getByText(/frame 3 .*360.000 Hz/).waitFor()
    await page.waitForFunction(()=>window.scoreSteps.some(([s])=>/pulse 11 .*frame 1/.test(s)))
    const timeline=await page.evaluate(()=>window.scoreSteps.slice())
    for(const [text,clock] of timeline) {
      const [,tick,accent]=text.match(/pulse (\d+) · ([Xx.])/)
      assert.equal(clock,"Pulse "+tick+" · "+accent+" · ON–ON")
    }
    await button(score("stop"))
    assert.equal(await score("clock").textContent(),"")
    await button(el("on-on-reciprocal"))
    await score("source").getByText(/View B/).waitFor()
    assert.equal(await score("frames").inputValue(),frames)
    await button(score("replay"))
    await score("clock").getByText(/420.000 Hz/).waitFor()
    await button(el("on-on-return"))
    await el("score").waitFor({state:"hidden"})
    assert.equal(await score("word").textContent(),"")
    await button(arch("return"))
    await page.waitForFunction(view=>document.querySelector("#at-rest-aperture").dataset.view===view,before.view)
    assert.deepEqual(await snapshot(),before)
    assert.deepEqual(errors,[])
    results.push({layout,turn:before.standing.turn,frequencies:[420,null,360],pulse:410,anchor,clock:{start,after,held,refusal:refusal.refusal},linkedPulses:timeline.length,duplicatePreserved:first,priorReplayed:first,
      paused:true,repeated:true,quiet:true,reciprocal:true,exactReturn:true})
    await context.close()
    console.log("Completed",layout)
  }
  await writeFile(process.env.PSM_EVIDENCE,JSON.stringify({build,resume,results}))
} finally {await browser.close()}
