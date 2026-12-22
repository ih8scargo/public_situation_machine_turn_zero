/** Tail B read-only replay of the ordinary correction and owner-local Return. */
import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT ?? "playwright")
const url = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const profiles = JSON.parse(await readFile(process.env.PSM_TWO_PURCHASES_FIXTURE, "utf8"))
assert.match(url, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)
const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})

async function witness(key, input, previousTurn) {
  const phone = input === "touch"
  const viewport = phone ? {width:390,height:844} : {width:1280,height:920}
  const context = await browser.newContext({viewport,hasTouch:phone,reducedMotion:"reduce"})
  try {
    const page = await context.newPage()
    const nativeCommands = []
    page.on("websocket", socket=>socket.on("framesent", ({payload})=>{
      try {
        const frame = JSON.parse(payload.toString())
        if(frame[3]==="event" && frame[4]?.event==="at-rest-native-iii") {
          nativeCommands.push(frame[4].value.action)
        }
      } catch {}
    }))
    page.setDefaultTimeout(22000)
    const $ = id => page.locator("#at-rest-"+id)
    const act = el => phone ? el.tap() : el.press("Enter")
    const open = async el => {
      if (await el.getAttribute("open")===null) await act(el.locator(":scope > summary"))
    }
    const view = expected => page.waitForFunction(wanted =>
      document.querySelector("#at-rest-aperture").dataset.view===wanted,expected)
    const frame = selector => page.locator(selector).waitFor({state:"attached"})
    await page.goto(url)
    await open(page.locator(".phx-connected #steward-profile"))
    const form = page.locator("#steward-credentials")
    await form.locator("#profile_name").fill(profiles[key])
    await form.locator("#profile_password").fill(process.env.PSM_TWO_PURCHASES_PASSWORD)
    await Promise.all([page.waitForNavigation({waitUntil:"domcontentloaded"}),
      act(form.locator('[name="profile[action]"][value="return"]'))])
    await frame(".phx-connected #steward-authenticated")
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"),build)
    await open($("things"))
    await act($("choice-ninth-perch"))
    await frame('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]')
    const raw = () => $("hook").evaluate(node=>{
      const app = window.liveSocket.owner(node).getHook(node).appliance
      const c = app.context
      return {
        view:app.aperture.dataset.view, selected:c.selected.id, source:c.selected.source,
        generation:c.generation, receiverRevision:c.receiver_revision, turn:c.standing.turn,
        ownerScope:c.scope, file:c.standing.file??null, mark:c.selected.standing_cob??null,
        phase:app.native.phase, door:app.native.door?.id??null, nativeLock:Boolean(app.native.token),
        preparedGallery:app.native.gallery?.prepared??null,
        materialLock:Boolean(c.restep.token), detent:app.element("detent").textContent.trim(),
        acquired:c.restep.acquired
      }
    })
    const sameCustody = (after,before)=>{
      for(const key of ["ownerScope","file","turn","acquired"]) assert.deepEqual(after[key],before[key],key)
    }
    const publicState = r=>({
      selected:r.selected, source:r.source, view:r.view, phase:r.phase, door:r.door,
      turn:r.turn, hasReceipt:Boolean(r.acquired), hasTail:Boolean(r.acquired?.tail),
      hasAuthoredOrigin:Boolean(r.acquired?.authored_origin), nativeLock:r.nativeLock,
      materialLock:r.materialLock, detent:r.detent, regardGeneration:r.generation,
      receiverRevision:r.receiverRevision, preparedGalleryCenter:r.preparedGallery?.center??null
    })
    const tenet = $("native-iii")
    await open(tenet)
    const oldDoor = tenet.locator('[data-native-door="ROOMING/01"]')
    const first = await raw()
    assert.equal(first.turn,previousTurn)
    if (previousTurn===0) {
      await act(tenet.locator('[data-native-iii="touch"]'))
      await $("native-iii").and(page.locator('[data-phase="seated"]')).waitFor()
      assert.equal(await oldDoor.isVisible(),false)
    }
    const entering = await raw()
    const count = nativeCommands.length
    const direct = $("door-regard")
    await open(direct)
    const select = () => act(direct.locator('[data-direct-door="ROOMING/01"]'))
    const field = name=>direct.locator(`[data-door-field="${name}"]`)
    const doCorrection = action=>act(direct.locator(`[data-door-correction="${action}"]`))
    const readCorrection = () => direct.locator("[data-door-corrections] li").allTextContents()
    const conditioned = async () => {
      await field("door").getByText("ROOMING/01",{exact:true}).waitFor()
      const center = JSON.parse("["+await field("center").textContent()+"]")
      await page.waitForFunction(p=>JSON.parse(document.querySelector("#at-rest-aperture").dataset.view)
        .center.every((v,i)=>Math.abs(v-p[i])<1e-6),center)
      return center
    }

    await select()
    const center = await conditioned()
    const centered = await raw()
    sameCustody(centered,entering)
    const original = await field("center").textContent()
    const cob = await field("cob").textContent()
    const axis = await field("axis").textContent()
    const source = await field("source").textContent()
    await doCorrection("hold")
    await doCorrection("preview")
    await field("proposal").getByText(/\+0\.10 EX-TENT/).waitFor()
    const displaced = await field("proposal").textContent()
    await doCorrection("pull")
    await field("proposal").getByText(/\+0\.05 EX-TENT/).waitFor()
    const firstCorrection = await field("proposal").textContent()
    await doCorrection("pull")
    await field("proposal").getByText(/ · 0\.00 EX-TENT/).waitFor()
    const secondCorrection = await field("proposal").textContent()
    const history = await readCorrection()
    assert.equal(history.length,3)
    const afterCorrections = await raw()
    sameCustody(afterCorrections,entering)
    assert.equal(await field("center").textContent(),original)
    assert.equal(await field("cob").textContent(),cob)
    assert.equal(afterCorrections.view,centered.view)
    assert.equal(afterCorrections.nativeLock,centered.nativeLock)
    assert.equal(afterCorrections.detent,centered.detent)

    await open($("understage"))
    await act($("understage").locator('[data-understage="mixing"]'))
    await frame('#at-rest-aperture[data-selected="gallery-floor"]')
    await direct.locator("[data-door-particular]").waitFor({state:"hidden"})
    await act($("understage").locator('[data-understage="return"]'))
    await field("proposal").getByText(/ · 0\.00 EX-TENT/).waitFor()
    await view(centered.view)
    assert.deepEqual(await readCorrection(),history)
    await doCorrection("withhold")
    assert.deepEqual(await readCorrection(),history)
    await doCorrection("inverse")
    assert.equal(await field("proposal").textContent(),firstCorrection)
    await doCorrection("reset")
    assert.equal(await field("proposal").textContent(),secondCorrection)
    await doCorrection("withdraw")
    assert.equal(await field("center").textContent(),original)
    assert.ok(await direct.locator('[data-door-correction="pull"]').isDisabled())
    await doCorrection("back")
    await view(entering.view)
    await frame(`#at-rest-aperture[data-selected="${entering.selected}"]`)
    const returned = await raw()
    sameCustody(returned,entering)
    assert.equal(returned.detent,entering.detent)
    assert.equal(returned.nativeLock,entering.nativeLock)
    assert.equal(returned.materialLock,entering.materialLock)
    assert.equal(returned.door,entering.door)
    assert.ok(returned.generation>entering.generation)

    // Intentionally remove the active proposal by BACK, then re-enter the same address.
    await select()
    await conditioned()
    const reentered = await raw()
    sameCustody(reentered,entering)
    assert.equal(await field("center").textContent(),original)
    assert.equal(await field("cob").textContent(),cob)
    assert.deepEqual(await readCorrection(),[])
    await doCorrection("back")
    await view(entering.view)
    sameCustody(await raw(),entering)
    assert.deepEqual(nativeCommands.slice(count),[])

    const documentWidth = await page.evaluate(()=>document.documentElement.scrollWidth)
    let reciprocal = null
    if (previousTurn>0) {
      await act($("draft-bearing"))
      await frame('#at-rest-aperture[data-regard-chart="B"]')
      sameCustody(await raw(),entering)
      const directVisibleWhileB = await direct.isVisible()
      const returnedB = await raw()
      if (directVisibleWhileB) {
        await open(direct)
        if (await direct.locator('[data-direct-door="ROOMING/01"]').isVisible()) await select()
      }
      await page.evaluate(()=>new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve))))
      const afterAttempt = await raw()
      sameCustody(afterAttempt,entering)
      reciprocal = {chart:"B", directDoorVisible:directVisibleWhileB,
        preAttemptSelection:returnedB.selected, afterAttemptSelection:afterAttempt.selected,
        permittedNewElection: afterAttempt.selected!==returnedB.selected, sameReceipt:true}
      await act($("draft-bearing"))
      await page.waitForFunction(()=>document.querySelector("#at-rest-aperture").dataset.regardChart!=="B")
      sameCustody(await raw(),entering)
    }
    return {
      station:key==="retainedB"?"Tail B retained":key==="retainedA"?"independent owner A":key,
      input,viewport,documentWidth,first:publicState(first),entering:publicState(entering),
      centered:publicState(centered),returned:publicState(returned),center,axis,source,cob,
      displaced,firstCorrection,secondCorrection,history,sameReceipt:true,sameOwner:true,
      parkedInUnderstageAndRestored:true,reenteredHistory:[], recenteredSameSource:true,
      nativeCommands:nativeCommands.slice(count),reciprocal
    }
  } finally { await context.close() }
}

try {
  const results=[]
  const chosen=process.env.PSM_TWO_PURCHASES_LANES?.split(",")
  for(const [key,input,turn] of [
    ["pointer","keyboard",0],["touch","touch",0],["retainedB","touch",2],["retainedA","keyboard",1]
  ]) {
    if(chosen && !chosen.includes(key)) continue
    results.push(await witness(key,input,turn))
    await writeFile(process.env.PSM_EVIDENCE,JSON.stringify({build,results},null,2)+"\n")
  }
} finally { await browser.close() }
