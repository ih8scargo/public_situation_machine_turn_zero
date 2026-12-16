import {createHash} from "node:crypto"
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

  const hook = page.locator("#at-rest-hook")
  return {context,page,button,open,hook}
}

const resume=process.env.PSM_RESUME==="1"
const results=[]
const cycles=process.env.PSM_CR141_STRESS==="1"?3:1
const original="My independent signed TWO"
const changed="A second wording at the same Pocketing"
try {
  for(const layout of resume ? [layouts[2]] : layouts){
    const {context,page,button,open,hook}=await approach(fixture.visitor,layout)
    const id=k=>page.locator("#at-rest-"+k)
    const panel=id("architecture")
    const arch=(name,value)=>panel.locator('[data-architecture="'+name+'"]'+(value?'[data-value="'+value+'"]':'')).filter({visible:true}).first()
    const digest=text=>createHash("sha256").update(text).digest("hex")
    const field=id("native-string"), link=id("signed-editor-link")
    const state=()=>hook.evaluate(el=>{
      const app=window.liveSocket.owner(el).getHook(el).appliance
      return {turn:app.context.standing.turn,term:app.context.restep.prepared?.draft_revision,
        source:app.context.selected.source,view:app.aperture.dataset.view,receiver:app.context.receiver_revision}
    })
    // Reuse the actual signed request after returning to the same wording.
    const contextForCard=()=>page.locator("[data-ninth-course]").evaluate((el,stress)=>{
      const entry=JSON.parse(el.dataset.ninthCourse).find(card=>card.ordinal===9)
      const door=JSON.parse(el.dataset.cardReference).doors[0]
      const conjoint={door:door.id,index:door.index,source:door.source,extent:""}
      return {...JSON.parse(el.closest("main").dataset.encompassingContext),
        ...(stress?{conjoint}:{}),
        ordinal:9,chart:"A",mode:"thing",source:entry.charts.A,elected:true}
    },cycles>1)
    const readCard=packet=>hook.evaluate((el,packet)=>new Promise(resolve=>{
      window.liveSocket.owner(el).getHook(el).pushEvent("at-rest-encompassing-read",packet,reply=>
        resolve(reply.refusal || reply.reading?.purchase?.state))
    }),packet)
    const earlier=await contextForCard()
    assert.equal(await readCard(earlier),"prospective")
    for(const text of Array.from({length:cycles},()=>[changed,original]).flat()){
      console.log(layout[2],text===original?"restore":"replace")
      await button(id("groundward-open"))
      const folder=id("groundward")
      for(const name of ["Garden Situationing","Garden Notes"]) await button(folder.getByRole("button",{name,exact:true}))
      await id("groundward-source").getByText(/garden-notes\.txt/).waitFor()
      await button(id("groundward-use"))
      await folder.waitFor({state:"hidden"})
      const originalView=(await state()).view
      await open(panel)
      await button(arch("open","framing"))
      await button(arch("framing-panel","stringing"))
      await link.waitFor()
      await page.evaluate(()=>new Promise(done=>requestAnimationFrame(()=>requestAnimationFrame(()=>done()))))
      const before=await state()
      await button(link)
      assert.ok(await field.evaluate(el=>el===document.activeElement))
      await field.waitFor({timeout:5000})
      assert.equal(await field.inputValue(),text===original?changed:original)
      await field.fill(text)
      await button(id("draft-editor-return"))
      assert.ok(await link.evaluate(el=>el===document.activeElement))
      assert.deepEqual(await state(),before)
      await button(arch("stringing-save"))
      await page.waitForFunction(hash=>{
        const el=document.querySelector("#at-rest-hook")
        return window.liveSocket.owner(el).getHook(el).appliance.context.restep.prepared?.draft_revision===hash
      },digest(text))
      assert.equal((await state()).turn,0)
      if(await panel.getAttribute("open")!==null)await button(panel.locator(":scope > summary"))
      // The details toggle and the restored camera are rendered separately.
      // Compare refusals only after the exact pre-framing view has returned.
      await page.waitForFunction(view=>{
        const el=document.querySelector("#at-rest-hook")
        const app=window.liveSocket.owner(el).getHook(el).appliance
        return !app.architecture && !app.architectureRequest && app.aperture.dataset.view===view
      },originalView)
    }
    const fresh=await contextForCard()
    assert.equal(earlier.draft_digest,fresh.draft_digest)
    assert.ok(fresh.generation>earlier.generation)
    assert.ok(fresh.draft_order && fresh.draft_order!==earlier.draft_order)
    const focus=()=>page.evaluate(()=>document.activeElement.id)
    const entranceFocus=await focus()
    const prior=await state()
    const refusal=await readCard(earlier)
    assert.equal(refusal,"stale_receiver")
    for(const key of ["draft_order","generation"]) {
      assert.equal(await readCard({...fresh,[key]:earlier[key]}),"stale_receiver")
    }
    assert.equal(await readCard(fresh),"prospective")
    assert.deepEqual(await state(),prior)
    assert.equal(await focus(),entranceFocus)
    results.push({layout,cycles,refusal,restored:true,focus:true,unchangedPose:true,turn:0})
    await context.close()
  }
  assert.deepEqual(errors,[])
  await writeFile(process.env.PSM_EVIDENCE,JSON.stringify({build,resume,results}))
} finally {await browser.close()}
