import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_CR109_FIXTURE_FILE, "utf8"))
const turn = fixture.turn ?? 1
const evidencePath = process.env.PSM_EVIDENCE
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const layouts = [[1280, 920, "pointer"], [390, 844, "touch"], [844, 390, "keyboard"]]
const evidence = []

async function approach(profile, width, height, input) {
  const context = await browser.newContext({viewport: {width,height}, hasTouch: input === "touch", reducedMotion: "reduce"})
  const page = await context.newPage()
  page.setDefaultTimeout(60000)
  const errors = []
  page.on("pageerror", error => errors.push(error.message))
  const act = control => input === "touch" ? control.tap() : input === "keyboard" ? control.press("Enter") : control.click()
  const open = async details => {
    if (await details.getAttribute("open") === null) await act(details.locator(":scope > summary"))
  }
  assert.equal((await page.goto(entrance)).status(), 200)
  await page.locator(".phx-connected #at-rest-aperture[data-renderer=three]").waitFor()
  await open(page.locator("#steward-profile"))
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(profile)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([page.waitForNavigation({waitUntil:"domcontentloaded"}),
    act(form.locator('[name="profile[action]"][value="return"]'))])
  await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
  await open(page.locator("#at-rest-things"))
  await act(page.locator("#at-rest-choice-ninth-perch"))
  await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
  await page.locator("#at-rest-canvas").evaluate(() => new Promise(resolve =>
    requestAnimationFrame(() => requestAnimationFrame(resolve))))
  const pose = () => page.locator("#at-rest-aperture").evaluate(el =>
    new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(() => resolve(el.dataset.view)))))
  const card = key => page.locator("#ninth-course-" + key)
  const press = key => act(card(key))
  const before = await pose()
  await press("open")
  const at = async chart => {
    await page.waitForFunction(chart => JSON.parse(document.querySelector("[data-ninth-course]").dataset.reading ?? "null")?.chart === chart,chart)
    return JSON.parse(await page.locator("[data-ninth-course]").getAttribute("data-reading"))
  }
  await at("A")
  const rows=[], bearings=[]
  const gap=(a,b)=>Math.hypot(...a.map((n,i)=>n-b[i]))
  for(const ordinal of [5,7,9]) {
    await card("card").selectOption(String(ordinal))
    await page.waitForFunction(n=>JSON.parse(document.querySelector("[data-ninth-course]").dataset.reading || "null")?.ordinal===n,ordinal)
    const a=await at("A")
    assert.equal(a.purchase.state,"acquired")
    assert.equal(a.purchase.turn,turn)
    assert.equal(a.purchase.pivot,null)
    assert.match(await card("cob").textContent(),/Pivot unavailable/)
    assert.ok(Math.abs(gap(...a.motor.half)-.5)<1e-9)
    const rim=a.purchase.rim
    assert.ok(rim.inverse<1e-9 && rim.clearance<0)
    assert.equal(rim.mounted,null)
    assert.equal(rim.corners.length,4)
    if(ordinal===9) {
      await open(card("bearings"))
      for (const name of ["actual","pretend"]) {
        await press(name)
        await page.locator("#ninth-course-"+name+'[aria-pressed="true"]').waitFor()
        const {bearings:d,purchase,receiver}=await at("A")
        assert.equal(d.line,name)
        assert.equal(d.receiving_rail,null)
        assert.equal(d.four.source,"RE-STEP-Wall-FOUR")
        assert.ok(d.four.finished.inside && !d.four[name].wall.inside)
        assert.match(await card("limits").innerText(),/FOUR Projectioning Crossing.*RE-STEP-Wall-FOUR/)
        assert.match(await card("limits").innerText(),/8\/33, 33\/33, 6\/33, 33\/33/)
        assert.deepEqual(receiver.identity,a.receiver.identity)
        assert.deepEqual(purchase.phase,a.purchase.phase)
        assert.equal(purchase.seventh.length,4)
        assert.equal(purchase.cap.length,4)
        assert.equal(await card("plate").locator("svg").count(),1)
        assert.match(await card("bearing").innerText(),name==="actual"?/10.974705819°/:/45.000000000°/)
        await card("station").press("Home")
        await card("sample").getByText(/Gallery \/0 /).waitFor()
        await press("reciprocal")
        const b=await at("B")
        assert.equal(b.bearings.line,name)
        assert.ok(gap(b.bearings.four.finished.uv,d.four.finished.uv)<1e-9)
        assert.equal(b.bearings[name].extent,d[name].extent)
        assert.deepEqual(b.receiver.identity,receiver.identity)
        assert.deepEqual(b.purchase.phase,purchase.phase)
        for (const key of ["cap","seventh"]) for (const [i,[x,y,z]] of purchase[key].entries())
          assert.ok(gap(b.purchase[key][i],[x+3,z+5.02,.4-y])<1e-9)
        assert.match(await card("sample").innerText(),/Gallery \/0 /)
        bearings.push({name,turn:purchase.turn,elevation:d[name].elevation,extent:d[name].extent,reciprocal:true})
        await press("reciprocal")
        await at("A")
      }
      await act(card("bearings").locator(":scope > summary"))
      await open(card("datum"))
      const report=await card("datum-reading").innerText()
      for(const label of ["STEADY PLUS STEADY", "LITTLE BUMP", "VOICING BOXING", "transverse Bar",
        "AT REST Projectioning Light","First civic rim","Receiving face unassigned","Human take-up","RE-ZIPPERING held"]) {
        assert.ok(report.includes(label),label)
      }
      await act(card("datum").locator(":scope > summary"))
    }
    await open(card("approach"))
    const entry=await pose()
    await press("motor")
    await press("restore")
    assert.equal(await pose(),entry)
    await press("reciprocal")
    const b=await at("B")
    assert.deepEqual(b.receiver.identity,a.receiver.identity)
    if(turn===2) {
      const c=a.purchase.continuity
      assert.deepEqual(c.pin,c.previous.tail)
      assert.deepEqual(c.pin,c.purchase_from)
      assert.deepEqual(c.current.here,c.previous.here)
      assert.notDeepEqual(c.pin,c.current.here)
      assert.equal(c.same_path,true)
      assert.equal(c.same_registration,false)
      assert.equal(c.previous.extent,24)
      assert.equal(c.current.extent,27)
      assert.equal(c.time.cob.re_zippering,null)
      assert.equal(c.time.human_aperture.take_up,null)
      assert.equal(c.time.human_aperture.relinquish.operation,"surface_open")
      assert.ok(c.time.human_aperture.relinquish.occasion>0)
      assert.deepEqual(c.roundabout.occurrence,c.time.human_aperture.relinquish)
      assert.deepEqual(c.roundabout.computational_pin,c.pin)
      assert.equal(c.roundabout.roundabout_reference.predecessor,1)
      assert.ok(c.roundabout.return_inverse_residual<1e-9)
      assert.equal(c.roundabout.tail_closure.fitted_end,null)
      assert.equal(c.roundabout.supported_return,null)
      assert.deepEqual(b.purchase.continuity.roundabout.occurrence,c.roundabout.occurrence)
      assert.deepEqual(c.time.human_aperture,b.purchase.continuity.time.human_aperture)
      const clock=c.time.operator_clock
      assert.deepEqual(clock,b.purchase.continuity.time.operator_clock)
      assert.equal(clock.occurrence.turn,turn)
      assert.equal(clock.cob.turns,1)
      assert.deepEqual(clock.human.map(({office,optional})=>[office,optional]),[
        ["PIVOTING FOR Regarding",true],["STAGING FOR STANDING",true]
      ])
      assert.equal(clock.standing,"held")
      assert.match(await card("cob").textContent(),/Needle relinquished through signed RE-STEP/)
      assert.match(await card("cob").textContent(),/Operator Clock · COB ONE, Human TWO by choice.*COB completion with qualified Return held/)
      assert.equal(c.current.length,c.previous.length)
      const [x,y,z]=c.pin
      assert.ok(gap(b.purchase.continuity.pin,[x+3,z+5.02,.4-y])<1e-9)
      assert.match(await card("cob").textContent(),/TURN 1 Tail = PINNING.*24 → 27 CUBICAL.*reliable HERE/)
    }
    for(const [i,corner] of rim.corners.entries())
      assert.ok(gap(corner,b.purchase.rim.corners[i])<1e-9)
    assert.deepEqual(b.purchase.phase,a.purchase.phase)
    if(a.purchase.pointer) {
      const p=a.purchase.pointer
      assert.ok(Math.abs(gap(p.origin,p.tip)-.5)<1e-9)
      for(const key of ["origin","tip"]) {
        const [x,y,z]=p[key]
        assert.ok(gap(b.purchase.pointer[key],[x+3,z+5.02,.4-y])<1e-9)
      }
      if(p.margin<0) assert.match(await card("cob").textContent(),/Outside ROOMING/)
    } else assert.equal(b.purchase.pointer,null)
    for(const [i,[x,y,z]] of a.purchase.incidence.ends.entries())
      assert.ok(gap(b.purchase.incidence.ends[i],[x+3,z+5.02,.4-y])<1e-9)
    await press("reciprocal")
    assert.deepEqual((await at("A")).purchase,a.purchase)
    rows.push({ordinal,turn:a.purchase.turn,phase:a.purchase.phase,half:a.motor.half,
      rim,continuity:a.purchase.continuity,pointer:a.purchase.pointer,cut:a.purchase.incidence.length})
  }
  await press("return")
  assert.equal(await pose(),before)
  await open(page.locator("#at-rest-understage"))
  const part=key=>page.locator("[data-en-"+key+"]")
  const operate=key=>act(page.locator('[data-docent="furnishing-'+key+'"]'))
  await operate("ask")
  await part("status").getByText(/through U13/).waitFor()
  await operate("yes")
  await part("controls").waitFor()
  await act(page.getByText("Card OUT-Reading-Mentings",{exact:true}))
  assert.match(await part("cards").textContent(),new RegExp("Acquired TURN "+turn+".*Pivot unavailable"))
  await operate("return")
  await open(part("helmet"))
  const trials=[]
  for (const side of ["A","B"]) {
    await part("helmet-face").selectOption(side)
    await operate("helmet-arcs")
    await part("helmet-arcs-status").getByText(new RegExp("Chart "+side+".*Acquired Road")).waitFor()
    await part("helmet-address").fill("1")
    await operate("helmet-bind")
    await part("helmet-course-status").getByText(/Ready to RE-SEAT/).waitFor()
    const {course}=JSON.parse(await part("helmet-course-reading").textContent())
    assert.equal(course.chart,side)
    assert.equal(course.binding.turn,turn)
    assert.match(await part("helmet-section").textContent(),/Pivot unavailable.*PRETEND/)
    assert.ok(course.comparison.inverse<1e-9 && course.comparison.wrong_order>1)
    if(turn===2) assert.match(await part("helmet-section").textContent(),/TURN 1 Tail = PINNING/)
    assert.equal(course.comparison.table_axis,null)
    assert.equal(await page.locator('[data-docent="furnishing-helmet-around-about"]').isDisabled(),true)
    for(const key of ["seat","over","around-about","back"]) await operate("helmet-"+key)
    trials.push(course.comparison)
  }
  await operate("helmet-return")
  assert.equal(await pose(),before)
  assert.deepEqual(errors,[])
  evidence.push({width,height,input,rows,trials,bearings,exactReturn:true})
  await context.close()
  console.log("Completed",input)
}
try {
  for (const layout of layouts) await approach(fixture.teacher,...layout)
  await writeFile(evidencePath,JSON.stringify({build,evidence}))
} finally { await browser.close() }
