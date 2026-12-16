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

// Use only the isolated CR-130 pair after its second authorized synthetic sweep.
// The two owners never share a page. No acquisition event is sent by this probe.
async function check(profile,turn,layout) {
  const {context,page,button,open,hook}=await approach(profile,layout)
  const card=name=>page.locator("#ninth-course-"+name)
  const click=name=>button(card(name))
  const snapshot=()=>hook.evaluate(el=>{
    const app=window.liveSocket.owner(el).getHook(el).appliance
    return {turn:app.context.standing.turn,authority:el.closest("main").dataset.encompassingContext,
      receipt:app.context.restep.acquired,prepared:app.context.restep.prepared,
      lock:app.context.restep.token,view:app.aperture.dataset.view}
  })
  const at=async chart=>{
    await page.waitForFunction(c=>JSON.parse(document.querySelector("[data-ninth-course]").dataset.reading || "null")?.chart===c,chart)
    return JSON.parse(await card("open").evaluate(el=>el.closest("[data-ninth-course]").dataset.reading))
  }
  // Selecting the Thing and restoring a pose schedule separate Three renders.
  // Keyboard presses can finish before either render updates the DOM.
  await page.evaluate(()=>new Promise(done=>requestAnimationFrame(()=>requestAnimationFrame(()=>done()))))
  const before=await snapshot()
  assert.equal(before.turn,turn)
  assert.equal(before.lock,null)
  assert.equal(Boolean(before.receipt),turn>0)
  await click("open")
  const original=await at("A")
  assert.equal(original.ordinal,9)
  await open(card("bearings"))
  await click("actual")
  await page.locator('#ninth-course-actual[aria-pressed="true"]').waitFor()
  const a=await at("A")
  assert.deepEqual(a.receiver,original.receiver)
  assert.ok(a.bearings.four.finished.inside && a.bearings.four.structural.inside)
  assert.equal(a.receiver.phase,turn?"acquired":"prepared")
  assert.equal(a.purchase.state,turn?"acquired":"prospective")
  assert.deepEqual(await snapshot(),before)
  await open(card("conjoint"))
  await click("compare")
  await card("comparison").waitFor()
  const inspect=async chart=>{
    const seen=[]
    for(const i of (layout[2]==="pointer"?[0,1,2,3,4,5,6,7]:[0,7])){
      await card("door").selectOption(String(i))
      await card("comparison").waitFor()
      const d=(await at(chart)).conjoint
      assert.equal(d.camera.id,"ROOMING/0"+(i+1))
      assert.equal(d.camera.opening.inside,true)
      assert.equal(d.camera.prepared.inside,false)
      assert.equal(d.camera.prepared.parameter>0,[4,5,6].includes(i))
      assert.deepEqual(d.visible_bar,[5])
      assert.equal(d.corners.length,!turn && chart==="B"?0:4)
      for(const row of d.corners){
        assert.equal(row.boundary.inside,false)
        if(chart==="B") assert.deepEqual(row.from,row.corner)
      }
      assert.equal(d.camera.cloth_role,null)
      assert.equal(await card("field").locator("polygon").count(),turn?1:0)
      seen.push(d.camera.id)
      if(!turn) assert.equal(d.current,null)
      else {
        const {accounts,clip,gauge,tail,cloth,tunnel}=d.current
        assert.equal(gauge.following.turn,turn)
        assert.equal(gauge.following.chart,chart)
        assert.equal(gauge.following.debit,null)
        assert.equal(d.current.buttoning.opened,1)
        assert.equal(d.current.buttoning.second_xt_fit,null)
        assert.equal(d.current.paired.twist.applied,false)
        assert.equal(d.current.paired.letter_phase,null)
        assert.equal(d.current.paired.independent_cup,null)
        assert.equal(tunnel.invariant.length,4)
        assert.equal(tunnel.along_through,null)
        assert.equal(tunnel.transfer,null)
        assert.ok(Math.abs(clip.region.area-.881693242)<1e-9)
        assert.ok(Math.abs(clip.region.transit.parameter-.667980753)<1e-9)
        assert.equal(clip.rail_hit.inside,false)
        assert.equal(clip.selected_ray,null)
        assert.ok(cloth.inverse<1e-9)
        assert.deepEqual(accounts.terminal,tail.point)
        assert.equal(accounts.stringing.extent,1.5)
        assert.ok(Math.abs(gauge.available-.273511886)<1e-9)
      }
    }
    await card("helical").press("End")
    assert.match(await card("step").innerText(),/Beyond retained Gallery/)
    const baseline=(await at(chart)).conjoint
    if(turn) {
      await click("halfway")
      await card("comparison").waitFor()
      const current=(await at(chart)).conjoint.current
      assert.equal(current.gauge.entered,current.gauge.available/2)
      assert.deepEqual(current.accounts,baseline.current.accounts)
      assert.deepEqual(current.gauge.following,baseline.current.gauge.following)
      await card("wedge-extent").fill("-1")
      await click("gauge")
      await card("variance").getByText(/within/).waitFor()
      assert.equal((await at(chart)).conjoint.current.gauge.entered,null)
      await click("ungauge")
      await card("comparison").waitFor()
      assert.deepEqual((await at(chart)).conjoint,baseline)
    }
    return seen.length
  }
  const directionsA=await inspect("A")
  const entering=await at("A")
  // Lose the compact comparison after the request. Require a full reply.
  const requests=await hook.evaluate(el=>new Promise(resolve=>{
    const course=window.liveSocket.owner(el).getHook(el).encompassing
    const original=course.read
    const observed=[]
    course.read=function(packet,reply){
      return original.call(course,packet,r=>{
        observed.push([packet.comparison_chart??null,Boolean(r.reading?.measuring.comparison)])
        if(packet.comparison_chart) course.comparisons.clear()
        else course.read=original
        reply(r)
        if(!packet.comparison_chart) resolve(observed)
      })
    }
    course.elect()
  }))
  assert.deepEqual(requests,[["A",false],[null,true]])
  assert.deepEqual(await at("A"),entering)
  await click("reciprocal")
  const b=await at("B")
  assert.ok(b.bearings.four.finished.inside)
  assert.equal(b.bearings.receiving_rail,null)
  const directionsB=await inspect("B")
  await click("release")
  assert.deepEqual((await at("B")).receiver,b.receiver)
  assert.equal((await at("B")).conjoint,undefined)
  assert.equal(await card("field").locator("svg").count(),0)
  await open(card("approach"))
  await card("square").selectOption("flat")
  for(const name of ["from","through","material"]) await click(name)
  const status=await card("approach-status").innerText()
  if(!turn) {
    assert.equal(b.receiver,null)
    assert.equal(b.purchase.state,"unavailable")
    assert.match(status,/B requires its receipt/)
    for (const r of [a,b]) for(const key of ["seventh","cap","continuity","rim","phase"])
      assert.ok(!Object.hasOwn(r.purchase,key))
  } else {
    assert.match(status,/Purchasing Surfacing · acquired/)
    assert.deepEqual(b.receiver.identity,a.receiver.identity)
    assert.equal(b.receiver.identity.turn,turn)
    assert.deepEqual(b.purchase.phase,before.receipt.seventh_phase)
    assert.deepEqual(b.receiver.native,before.receipt.plane.corners)
    assert.equal(b.purchase.seventh.length,4)
    assert.equal(b.purchase.pivot,null)
    const c=b.purchase.continuity
    assert.deepEqual(c.pin,c.previous.tail)
    assert.deepEqual(c.pin,c.purchase_from)
    assert.deepEqual(c.current.here,c.previous.here)
    assert.notDeepEqual(c.pin,c.current.here)
  }
  await click("restore")
  await click("return")
  await page.waitForFunction(view=>document.querySelector("#at-rest-aperture").dataset.view===view,before.view)
  assert.deepEqual(await snapshot(),before)
  await context.close()
  return {turn,layout,directionsA,directionsB,cacheRetry:true,wallInside:true,phase:a.receiver.phase,reciprocal:b.purchase.state,
    acquiredReadback:!!turn,unchanged:true,exactReturn:true,
    verdict:turn ? status.split(". ").at(-1) : "B requires its receipt"}
}
try {
  assert.equal(fixture.turn,2)
  const layouts=[[1280,920,"pointer"],[390,844,"touch"],[844,390,"keyboard"]]
  const resume=process.env.PSM_RESUME==="1"
  const results=resume?[]:[await check(fixture.visitor,0,layouts[0])]
  for(const layout of resume?[layouts[2]]:layouts){
    console.log(layout[2])
    results.push(await check(fixture.teacher,2,layout))
  }
  assert.deepEqual(errors,[])
  await writeFile(process.env.PSM_EVIDENCE,JSON.stringify({build,resume,results}))
} finally { await browser.close() }
