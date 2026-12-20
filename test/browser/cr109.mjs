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
  page.setDefaultTimeout(35000)
  page.on("pageerror", error => errors.push(error.message))
  const button = locator => input === "touch" ? locator.tap() : input === "keyboard" ? locator.press("Enter") : locator.click()
  const open = async details => {
    if (await details.getAttribute("open") === null) await button(details.locator(":scope > summary"))
  }

  const arrive = async reload => {
  assert.equal((await (reload ? page.reload() : page.goto(entrance))).status(),200)
  await page.locator(".phx-connected #steward-profile,.phx-connected #steward-authenticated").first().waitFor({state:"attached"})
  if (!await page.locator(".phx-connected #steward-authenticated").count()) {
  const profilePanel = page.locator(".phx-connected #steward-profile")
  await profilePanel.waitFor()
  await open(profilePanel)
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(profile)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([
    page.waitForResponse(r => new URL(r.url()).pathname === "/machine/profile" &&
      r.request().method() === "POST"),
    form.locator('[name="profile[action]"][value="return"]').press("Enter")
  ])
  }
  await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"),build)
  await open(page.locator("#at-rest-things"))
  await button(page.locator("#at-rest-choice-ninth-perch"))
  await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
  await open(page.locator("#at-rest-understage"))

  }
  await arrive(false)
  const hook = page.locator("#at-rest-hook")
  const snapshot = () => hook.evaluate(el => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    return {standing:app.context.standing, receiver:app.context.receiver_revision,
      view:app.aperture.dataset.view, source:app.context.selected.source}
  })
  const panel = page.locator("[data-docent-furnishing]")
  const control = key => panel.locator(`[data-docent="furnishing-${key}"]`)
  const part = key => panel.locator(`[data-en-${key}]`)
  const field = key => part("ex-"+key)
  const send = data => hook.evaluate((el,data)=>new Promise(resolve=>{
    const app=window.liveSocket.owner(el).getHook(el).appliance
    app.sendPreference("at-rest-harbor-exchange",{source:app.context.selected.source,purpose:"harbor-regard",...data},resolve)
  }),data)
  const enter = async () => {
    await open(part("harbor"))
    await open(part("exchange"))
  }
  const leave = async () => {
    await button(control("harbor-return"))
    assert.equal(await field("result").textContent(),"")
    assert.equal(await field("invitation").inputValue(),"")
    assert.equal(await field("comparison").textContent(),"")
    assert.ok(await part("harbor").locator(":scope > summary").evaluate(el=>document.activeElement===el))
  }
  const act = async (key,pattern) => {
    if (key==="fashion") {
      const prepared=await act("inquire",/Prepared on TWO/)
      assert.equal(prepared.extent[0],Number(await field("start").inputValue()))
    }
    await button(control("ex-"+key))
    await field("status").getByText(pattern).waitFor()
    const value=await field("result").textContent()
    return value && JSON.parse(value)
  }
  return {arrive,field,act,enter,leave,control,send,page,context,part,snapshot,hook,button}
}

const empty=/No particular/
const area=/native square units/
const refused=/unavailable/
const issued=/Private Hailing available/
const preview=/Only these particulars/
const received=/Private Regard/
const retained = process.env.PSM_CR109_PRIVATE
const resume = !!process.env.PSM_RESUME
const receipt = /Receipt of Hailing · this one Hailing received/
const evidence = {build,resume}
const near = (a,b) => assert.ok(Math.abs(a-b)<1e-9)
const material = (b,packet) => b.hook.evaluate((el,packet)=>new Promise(resolve=>{
  const app=window.liveSocket.owner(el).getHook(el).appliance
  app.sendPreference("at-rest-situation-pathway",{source:app.context.selected.source,...packet},resolve)
}),packet)
async function run() {
  const a=await approach(fixture.teacher,layouts[0])
  const b=await approach(fixture.visitor,layouts[resume?2:1])
  const start=await a.snapshot(), landing=await b.snapshot()
  assert.equal(start.standing.turn,1)
  assert.equal(landing.standing.turn,0)
  // Exercise both independent receivers before either owner opens Hailing.
  const remembered = new Map()
  const annex = async (actor, other, baseline, untouched, order, recall=false) => {
    const {page,button} = actor
    // Read the actual Three camera after painting, including the untouched peer.
    const camera = actor => actor.hook.evaluate(async el => {
      await new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve)))
      const app = window.liveSocket.owner(el).getHook(el).appliance
      const values = [...app.camera.matrixWorld.elements, ...app.camera.projectionMatrix.elements,
        ...app.model.view.center.toArray()]
      if (!values.every(Number.isFinite)) throw Error("Nonfinite native camera")
      return values
    })
    const capture = async () => {
      const pose = await camera(actor)
      const box = await page.locator("#at-rest-canvas").evaluate(el => {
        const {x,y,width,height} = el.getBoundingClientRect()
        return {x,y,width,height,scrollX,scrollY,innerWidth,innerHeight}
      })
      assert.ok(box.x >= -1 && box.y >= -1 && box.width > 0 && box.height > 0 &&
        box.x+box.width <= box.innerWidth+1 && box.y+box.height <= box.innerHeight+1,
        "Canvas outside viewport "+JSON.stringify(box))
      const {x,y,width,height} = box
      // The WebGL compositor can present the previous draw for one frame.
      // Compare only stable viewport pixels, without scrolling the locator.
      const shot = () => page.screenshot({clip:{x,y,width,height}})
      let prior = await shot()
      for (let i=0;i<6;i++) {
        const pixels = await shot()
        if (pixels.equals(prior)) {
          const center = await page.screenshot({clip:{x:x+width/4,y:y+height/4,width:width/2,height:height/2}})
          return {pose,box,pixels,center}
        }
        prior = pixels
      }
      throw Error("Diorama pixels did not settle")
    }
    if (!recall) {
      const entering = await camera(actor)
      const peer = await camera(other)
      const viewport = page.viewportSize()
      const scroll = () => page.evaluate(()=>[scrollX,scrollY])
      const initialScroll = await scroll()
      const flip = page.locator("#at-rest-ninth-switch")
      const back = page.locator("#at-rest-ninth-back")
      const chart = () => page.locator("#at-rest-aperture").getAttribute("data-regard-chart")
      const rotate = async size => {
        await page.setViewportSize(size)
        await page.waitForFunction(() => {
          const r=document.querySelector("#at-rest-canvas").getBoundingClientRect()
          return r.top>=-1 && r.bottom<=innerHeight+1
        })
      }
      await button(page.locator("#at-rest-draft-bearing"))
      const across = await capture()
      assert.equal(await chart(),"B")
      await button(flip)
      const home = await capture()
      assert.equal(await chart(),null)
      assert.deepEqual(home.pose,entering)
      assert.ok(!home.center.equals(across.center))
      if (actor===b) await rotate({width:viewport.height,height:viewport.width})
      const rotated = await capture()
      await button(flip)
      const reverse = await capture()
      assert.equal(await chart(),"B")
      assert.ok(!reverse.center.equals(rotated.center))
      if (actor===b) await rotate(viewport)
      const restored = await capture()
      assert.deepEqual(restored.pose,across.pose)
      assert.ok(restored.pixels.equals(across.pixels),"NINTH pixels did not return")
      await button(back)
      assert.deepEqual(await camera(actor),entering)
      assert.deepEqual(await scroll(),initialScroll)
      assert.deepEqual(await actor.snapshot(),baseline)
      assert.deepEqual(await camera(other),peer)
      assert.deepEqual(await other.snapshot(),untouched)
      console.log("NINTH returned",viewport,initialScroll,rotated.box,reverse.box)
    }
    const panel = page.locator("#at-rest-architecture")
    if (await panel.getAttribute("open")===null) await button(panel.locator(":scope > summary"))
    const press = (action,value) => button(panel.locator(`[data-architecture="${action}"]` +
      (value===undefined ? "" : `[data-value="${value}"]`)).filter({visible:true}))
    const aperture = page.locator("#at-rest-aperture")
    const read = () => aperture.evaluate(el=>JSON.parse(el.dataset.architectureReading))
    await press("open","framing")
    await press("framing-panel","diorama")
    if (!recall) {
      const atlas = async () => (await read()).atlas
      const entering = await camera(actor)
      const peer = await camera(other)
      await press("atlas-focus","pairs")
      const pairPanel=page.locator("#at-rest-pairs")
      const startPair=await atlas()
      assert.equal(startPair.count,49)
      assert.match(startPair.note,/Upper 0 .*MISS.*Lower 96 .*HIT.*0.201520913.*0.224334601/)
      assert.match(await pairPanel.textContent(),/49 pairs .*12 both HIT .3 .*9.*37 lower only/)
      const poses=[]
      for (const view of ["plan","front","oblique"]) {
        await press("atlas-view",view)
        poses.push(JSON.stringify(await camera(actor)))
      }
      assert.equal(new Set(poses).size,3)
      const held=await camera(actor)
      const run=async i=>button(page.locator('#at-rest-pair-runs [data-value="'+i+'"]'))
      for (const i of [11,14,33,42]) {
        await run(i)
        const current=await atlas()
        assert.equal(current.index,i)
        await press("atlas-step","-1")
        const previous=await atlas()
        assert.equal(previous.index,i-1)
        assert.notEqual(previous.note.includes("MISS"),current.note.includes("MISS"))
        assert.deepEqual(await camera(actor),held)
      }
      await button(pairPanel.locator("summary"))
      const picks=page.locator("#at-rest-pair-choices button")
      assert.equal(await picks.count(),49)
      await button(picks.nth(12))
      const cornerHit=await atlas()
      assert.match(cornerHit.note,/Upper 12 .*\+X\/\+Z.*Lower 108/)
      await press("side")
      assert.notEqual((await atlas()).chart,cornerHit.chart)
      assert.equal((await atlas()).index,12)
      await press("side")
      assert.deepEqual(await atlas(),cornerHit)
      await button(picks.nth(48))
      assert.match((await atlas()).note,/Upper 48 .*MISS.*Lower 144/)
      await press("atlas-step","1")
      assert.deepEqual(await atlas(),startPair)
      await button(pairPanel.locator("summary"))
      await press("atlas-decline")
      assert.deepEqual(await camera(actor),entering)
      assert.deepEqual(await camera(other),peer)
      assert.equal(await page.locator("#at-rest-detent").textContent(),"")
      await press("atlas-focus","gallery")
      for (const status of ["outside","inside","inside","beyond","behind","behind","behind","beyond"]) {
        assert.ok((await atlas()).note.includes("Monitor FOUR "+status))
        await press("atlas-step","1")
      }
      await press("atlas-step","1")
      assert.match((await atlas()).note,/Square FOR Regarding .*inside.*0.108302694/)
      await press("atlas-receiver","1")
      await press("atlas-receiver","1")
      assert.match((await atlas()).note,/Glass entry .*outside/)
      await press("atlas-view","eye")
      const second=await camera(actor)
      await press("atlas-park")
      await press("atlas-step","1")
      assert.notDeepEqual(await camera(actor),second)
      await press("atlas-receiver","1")
      await press("atlas-recover")
      assert.match((await atlas()).note,/Glass entry .*outside/)
      assert.equal((await atlas()).index,1)
      assert.deepEqual(await camera(actor),second)
      await press("atlas-decline")
      assert.deepEqual(await camera(actor),entering)
      assert.equal(await page.locator("#at-rest-detent").textContent(),"")
      assert.deepEqual(await camera(other),peer)
      await press("atlas-focus","circle")
      const originalCircle=await atlas()
      assert.equal(originalCircle.count,5)
      for (let i=0;i<5;i++) {
        const before=await atlas()
        assert.match(before.note,i<3?/beyond .*reverse -0.846154/:/S → W/)
        await press("atlas-center")
        assert.match((await atlas()).title,/Centered comparison/)
        await press("side")
        assert.notEqual((await atlas()).chart,before.chart)
        await press("side")
        await press("atlas-center")
        assert.deepEqual(await atlas(),before)
        await press("atlas-step","1")
      }
      assert.deepEqual(await atlas(),originalCircle)
      await press("atlas-return")
      assert.deepEqual(await camera(actor),entering)
      assert.deepEqual(await camera(other),peer)
      assert.equal(await page.locator("#at-rest-detent").textContent(),"")
      await press("atlas-focus","body")
      const body = await atlas()
      assert.match(body.note,/grounded-HERE.*G to F 0\.175 EX-TENT/)
      await press("side")
      assert.notEqual((await atlas()).chart,body.chart)
      assert.match((await atlas()).note,/G to F 0\.175 EX-TENT/)
      await press("side")
      assert.deepEqual(await atlas(),body)
      for (const focus of ["house","ground","seam","macaroni"]) {
        await press("atlas-focus",focus)
        const first = await atlas()
        assert.equal(first.focus,focus)
        await camera(actor)
        if (focus==="house") continue
        for (let i=0;i<4;i++) {
          const reading=await atlas()
          assert.equal(reading.index,i)
          if (focus==="seam") assert.match(reading.note,[/-0\.015384615/,/behind origin/,/0\.243/,/Rear piece 2/][i])
          if (focus==="macaroni") assert.match(reading.note,/Bump identity open/)
          await press("side")
          await camera(actor)
          await press("side")
          assert.deepEqual(await atlas(),reading)
          await press("atlas-step","1")
        }
        if (focus!=="macaroni") assert.deepEqual(await atlas(),first)
      }
      const frames = []
      await press("atlas-focus","fold")
      await press("atlas-motion","wall")
      const neutralWall = await atlas()
      assert.match(neutralWall.note,/inside Bar.*center shift 0.000000.*reversed face.*WIDTH unelected.*A04.*0\.816326531/)
      for (let step=1;step<=4;step++) await press("atlas-step","1")
      const beyond=await atlas()
      for (const mode of ["ground","inclined"]) {
        await press("atlas-motion",mode)
        const reading=await atlas()
        assert.equal(reading.index,beyond.index)
        assert.match(reading.note,mode==="ground"?/Eye parallel/:/Light outside V 1.217425.*inside V 0.967425/)
        assert.match(reading.note,/coral B at 90° trial/)
        assert.match(reading.note,/TAMP OUT.*1\.8868.*Bow UP 0.120.*0.733052389.*WIDTH unelected/)
        await press("side")
        assert.notEqual((await atlas()).note,reading.note)
        await press("side")
        assert.deepEqual(await atlas(),reading)
      }
      await press("atlas-motion","wall")
      assert.deepEqual(await atlas(),beyond)
      assert.match(beyond.note,/Bar margin -0\.400.*MISS beyond Bar/)
      await press("side")
      assert.notEqual((await atlas()).note,beyond.note)
      await press("side")
      assert.deepEqual(await atlas(),beyond)
      for (let step=1;step<=4;step++) await press("atlas-step","-1")
      assert.deepEqual(await atlas(),neutralWall)
      await press("atlas-motion","reach")
      const original = await atlas()
      for (const aspect of ["oblique","front","plan","transverse","oblique"]) {
        await press("atlas-view",aspect)
        const show = page.locator("#at-rest-atlas-show")
        await show.scrollIntoViewIfNeeded()
        const scroll = () => page.evaluate(() => [scrollX,scrollY])
        const prior = await scroll()
        await button(show)
        const frame = await capture()
        await button(page.locator("#at-rest-atlas-back"))
        assert.deepEqual(await scroll(),prior)
        frames.push(frame)
        await press("side")
        assert.notEqual((await atlas()).chart,original.chart)
        await camera(actor)
        await press("side")
        assert.deepEqual(await camera(actor),frame.pose)
      }
      assert.deepEqual(await atlas(),original)
      assert.deepEqual(frames.at(-1).pose,frames[0].pose)
      assert.deepEqual(frames.at(-1).box,frames[0].box)
      assert.ok(frames.at(-1).pixels.equals(frames[0].pixels),"Fold pixels did not return")
      assert.equal(new Set(frames.map(f=>f.pixels.toString("base64"))).size,4)
      await press("atlas-return")
      assert.deepEqual(await camera(actor),entering)
      assert.deepEqual(await camera(other),peer)
      console.log("Fold camera and pixels returned",frames[0].box)
      if (process.env.PSM_CAMERA_ONLY === "1") {
        await press("return")
        await page.waitForFunction(view => {
          const data = document.querySelector("#at-rest-aperture").dataset
          return !data.architectureReading && data.view === view
        },baseline.view)
        assert.deepEqual(await actor.snapshot(),baseline)
        assert.deepEqual(await other.snapshot(),untouched)
        return {cameraReturned:true,viewport:frames[0].box}
      }
      await press("atlas-focus","house")
      assert.equal((await atlas()).focus,"house")
      for (const aspect of ["plan","front","transverse","oblique"]) {
        await press("atlas-view",aspect)
        assert.equal((await atlas()).aspect,aspect)
      }
      for (const name of ["piece","body","optics","cloth","course"]) {
        await press("atlas-focus",name)
        assert.ok((await atlas()).bindings.every(b=>b.source && b.point.length===3))
      }
      for (const [name,count] of [["sweep",6],["gallery",8],["macaroni",8],["rodding",0],["seated",2],["squares",4],["scissors",6],["pointer",null]]) {
        await press("atlas-focus",name)
        const atStart = await atlas()
        if(count) assert.equal(atStart.count,count)
        else assert.ok(atStart.count>=(name==="rodding"?1:44))
        if(["sweep","gallery","macaroni","rodding"].includes(name)) {
          for(let i=1;i<atStart.count;i++) {
            await press("atlas-step","1")
            assert.equal((await atlas()).index,i)
          }
          await press("side")
          assert.notEqual((await atlas()).chart,atStart.chart)
          await press("side")
          await press("atlas-step","1")
          assert.deepEqual(await atlas(),atStart)
        }
        if(name==="seated")assert.match(atStart.note,/2.143105/)
        await press("atlas-step","-1")
        assert.equal((await atlas()).index,atStart.count-1)
        await press("atlas-step","1")
        assert.deepEqual(await atlas(),atStart)
      }
      await press("atlas-focus","fold")
      assert.match((await atlas()).note,/6.456073441/)
      for(const [mode,count] of [["reach",5],["half",4],["wall",25],["table",6]]) {
        await press("atlas-motion",mode)
        const start=await atlas()
        assert.equal(start.motion,mode)
        assert.equal(start.count,count)
        await press("atlas-step","1")
        await press("atlas-target")
        assert.equal((await atlas()).zoomTarget,true)
        await press("atlas-target")
        await press("side")
        assert.notEqual((await atlas()).chart,start.chart)
        await press("side")
        await press("atlas-step","-1")
        assert.deepEqual(await atlas(),start)
      }
      await press("atlas-focus","doors")
      await press("atlas-step","-1")
      assert.equal((await atlas()).door,"ROOMING/08")
      await press("atlas-step","1")
      assert.equal((await atlas()).door,"ROOMING/01")
      await press("atlas-focus","cards")
      assert.equal((await atlas()).index,9)
      assert.ok(await panel.locator('[data-architecture="atlas-step"][data-value="1"]').isDisabled())
      await press("atlas-step","-1")
      const first = await atlas()
      assert.equal(first.index,8)
      await press("side")
      assert.notEqual((await atlas()).face,first.face)
      await press("atlas-return")
      assert.equal((await read()).side,first.chart)
      assert.equal(await atlas(),null)
      assert.deepEqual(await other.snapshot(),untouched)
    }
    await press("framing-seat")
    const initial = (await read()).seat
    assert.equal(initial.reference,null)
    const results = []
    for (const index of order) {
      const key = initial.receivers[index].key
      const started = performance.now()
      await press("seat-receiver",index)
      await page.waitForFunction(key=>JSON.parse(document.querySelector("#at-rest-aperture")
        .dataset.architectureReading).seat?.reference?.pocket===key,key)
      const elapsed = performance.now()-started
      const seat = (await read()).seat
      const ref = seat.reference
      assert.equal(ref.monitor_depth,null)
      assert.equal(ref.acquired,false)
      assert.equal(ref.mounted,false)
      assert.deepEqual(ref.charts.A.origin,seat.here_here)
      assert.deepEqual(ref.charts.B.origin,seat.receivers[index].target_b)
      for (const side of ["A","B"]) {
        const c = ref.charts[side]
        assert.ok(c.residual<1e-9 && c.eye.receiving.inside)
        const status = await page.locator("#at-rest-architecture-status").textContent()
        assert.ok(status.includes("Origin ["+c.origin.map(n=>n.toFixed(6)).join(", ")+"]"))
        assert.match(status,/Monitor alone gives no depth/)
        await press("side")
      }
      if (index===0 && !recall) {
        const wall = page.locator("#at-rest-wall-panel")
        const field = name => wall.locator(`[data-wall="${name}"]`)
        const output = wall.locator("#at-rest-wall-result")
        const result = async pattern => {
          await press("wall-read")
          assert.match(await output.textContent(),pattern)
        }
        await button(wall.locator(":scope > summary"))
        await result(/Reliable Wall interior/)
        const consent = wall.locator("#at-rest-use-chair")
        if (resume && actor===b) await consent.press("Space")
        else await button(wall.locator("label").filter({has:page.locator("#at-rest-use-chair")}))
        await page.waitForFunction(()=>document.querySelector("#at-rest-use-chair").checked)
        assert.ok(await consent.isChecked())
        await field("unit").selectOption(actor===a?"ft":"m")
        const values = actor===a ?
          {six:"6",chair:"0 1 0",offset:"0 .2 0",glass:"0 1.6 2",right:"1 0 0",height:"1.4"} :
          {six:"3",chair:"1 1 2",offset:"0 .1 0",glass:"1.5 1.415 2",right:"0 0 -1",height:".4"}
        for (const [name,val] of Object.entries({...values,normal:"0 1 0",x:values.right,
            y:"0 1 0",up:"0 1 0",width:"1",v:".77"})) await field(name).fill(val)
        await result(/Ordinary Glass interior/)
        assert.match(await output.textContent(),actor===a?/coplanar and enclosed/:/different plane/)
        assert.match(await output.textContent(), actor===a?/on Glass · signed distance -2.00000/:
          /outside Glass · signed distance -0.50000/)
        assert.equal(seat.wall.cards.length,10)
        assert.equal(seat.wall.facet_assignment,null)
        assert.equal(new Set(seat.wall.cards.flatMap(card=>Object.values(card.charts))).size,20)
        assert.equal(seat.wall.tamping.tamp.length,4)
        await field("anchor").selectOption("issuing")
        await field("aim").selectOption("two")
        await result(/civic-registration.json/)
        assert.match(await output.textContent(),/monitor-FOUR-projected-HERE/)
        await field("anchor").selectOption("four")
        await field("aim").selectOption("polar")
        await field("mobile").selectOption("regard")
        const pose = actor===a ?
          {viewer:"0 1.6 0",optical:"0 1.6 .51",phone:"0 1.6 .5",net:"0 1.6 1"} :
          {viewer:"1 1.415 2",optical:"1.21 1.415 2",phone:"1.2 1.415 2",net:"1.4 1.415 2"}
        for (const [k,val] of Object.entries({...pose,phoneX:values.right,phoneY:"0 1 0",
          netX:values.right,netY:"0 1 0",phoneW:".2",phoneH:".3",netW:"1",netH:"1",
          angle:"-360",elevation:"0",depth:"0"})) await field(k).fill(val)
        await result(/positive depth/)
        await field("depth").fill("1")
        await result(/Centered ray/)
        for (const angle of ["89.99999","90.00001"]) {
          await field("angle").fill(angle)
          await result(/indeterminate face/)
          assert.match(await output.textContent(),/Centered ray/)
        }
        await field("aim").selectOption("address")
        await result(/Observationary Net · interior/)
        assert.match(await output.textContent(),/Phone · behind/)
        assert.match(await output.textContent(),/Viewing point through phone · interior/)
        await press("side")
        assert.match(await output.textContent(),/B target/)
        await press("side")
        await field("mobile").selectOption("catch")
        await result(/Refused · elect an acquired local COB pin/)
        await field("aim").selectOption("pin")
        await result(seat.wall.cob ? /Local COB/ : /No acquired COB pin/)
        await field("mobile").selectOption("")
        await field("aim").selectOption("")
        await field("u").fill("0")
        await field("v").fill("4")
        await result(/Reliable Wall boundary/)
        assert.match(await output.textContent(),/Ordinary Glass outside/)
        await press("side")
        assert.match(await output.textContent(),/B target/)
        await press("side")
        await field("surface").selectOption("crossing")
        await field("origin").selectOption("camera")
        await result(/Crossing boundary/)
        await field("surface").selectOption("1")
        await field("table").selectOption("raised")
        await result(/Table 90°/)
        assert.match(await output.textContent(),/prepared swing 45°/)
        await page.waitForFunction(()=>/Target (off|in) frame/.test(document.querySelector("#at-rest-wall-locator").textContent))
        const saved = await aperture.getAttribute("data-view")
        await press("wall-frame")
        await page.waitForFunction(()=>document.querySelector("#at-rest-wall-locator").textContent.startsWith("Target in frame"))
        await press("wall-frame")
        await page.waitForFunction(v=>document.querySelector("#at-rest-aperture").dataset.view===v,saved)
        await field("width").fill("0")
        await result(/positive Glass dimensions/)
        await press("wall-clear")
        assert.equal(await field("optical").inputValue(),"")
        assert.equal(await field("chair").inputValue(),"")
        assert.equal(await output.textContent(),"")
        assert.deepEqual((await read()).seat,seat)
        assert.deepEqual(await other.snapshot(),untouched)
      }
      if (index === 0) {
        const unit = actor===a ? "ft" : "m"
        const room = page.locator("#at-rest-room-reference")
        await button(room.locator(":scope > summary"))
        const field = name => page.locator("#at-rest-room-"+name)
        const status = page.locator("#at-rest-architecture-status")
        if (!recall) {
          await field("unit").selectOption(unit)
          await field("six").fill(actor===a?"6":"3")
          await field("range").fill("999")
          await press("seat-keep")
          await status.getByText(/no farther/).waitFor()
          assert.equal((await read()).seat.measurement,undefined)
          await field("range").fill(actor===a?"":"0.5")
        }
        await press(recall?"seat-recall":"seat-keep")
        await page.waitForFunction(()=>JSON.parse(document.querySelector("#at-rest-aperture")
          .dataset.architectureReading).seat?.measurement)
        const measured = (await read()).seat.measurement
        assert.equal(measured.unit,unit)
        assert.equal(measured.plane,actor===a)
        assert.match(await status.textContent(),/No Cup placement/)
        for (const c of Object.values(measured.charts)) assert.ok(c.residual<1e-9)
        if (recall) {
          assert.deepEqual(measured,remembered.get(actor))
          await press("seat-forget")
          await page.waitForFunction(()=>!JSON.parse(document.querySelector("#at-rest-aperture")
            .dataset.architectureReading).seat?.measurement)
          await press("seat-recall")
          await status.getByText(/No matching reference/).waitFor()
        } else {
          remembered.set(actor,measured)
          const token = await page.evaluate(()=>sessionStorage.getItem(Object.keys(sessionStorage)
            .find(k=>k.startsWith("at-rest:reference:"))))
          assert.ok(token)
          const attempt = (who,address,bookmark) => who.hook.evaluate((el,params)=>new Promise(resolve=>{
            const app=window.liveSocket.owner(el).getHook(el).appliance
            app.sendPreference("at-rest-seat-back",params,result=>resolve(Boolean(result.refusal)))
          }),{address,bookmark,reference_action:"recall"})
          assert.ok(await attempt(other,key,token))
          assert.ok(await attempt(actor,initial.receivers[1].key,token))
          assert.ok(await attempt(actor,key,"invalid"))
          const stale = await actor.hook.evaluate((el,address)=>new Promise(resolve=>{
            const app=window.liveSocket.owner(el).getHook(el).appliance
            app.hook.pushEvent("at-rest-seat-back",{address,scope:app.context.scope,
              geometry_revision:app.context.geometry_revision,receiver_revision:[],
              reference_action:"keep",unit:"ft",six:"6",range:""},reply=>resolve(reply.refusal))
          }),key)
          assert.match(stale,/stale/)
          assert.deepEqual((await read()).seat.measurement,measured)
        }
      }
      results.push({index,elapsed,origin:ref.charts.A.origin,reciprocal:ref.charts.B.origin,
        up:ref.up_by,out:ref.out_by,range:ref.charts.A.eye_range,source:ref.source})
      assert.deepEqual(await other.snapshot(),untouched)
      await press("seat-return")
      assert.deepEqual((await read()).seat,initial)
    }
    await press("return")
    await page.waitForFunction(view=>{
      const data=document.querySelector("#at-rest-aperture").dataset
      return !data.architectureReading && data.view===view
    },baseline.view)
    assert.deepEqual(await actor.snapshot(),baseline)
    return results
  }
  const visits = [[b,a,landing,start,[0,1]],[a,b,start,landing,[1,0]]]
  if (resume) visits.reverse()
  evidence.annex = {}
  for (const args of visits) evidence.annex[args[0]===a?"teacher":"visitor"] = await annex(...args)
  if (process.env.PSM_CAMERA_ONLY === "1") {
    for (const actor of [a,b]) assert.deepEqual((await material(actor,{action:"read"})).receipts,[])
    assert.deepEqual(errors,[])
    await writeFile(process.env.PSM_EVIDENCE,JSON.stringify(evidence))
    return
  }
  for (const [actor,other,baseline,untouched] of visits.reverse()) {
    await actor.arrive(true)
    await annex(actor,other,baseline,untouched,[0],true)
  }
  evidence.recovered = remembered.size
  await a.enter()
  await b.enter()
  await b.field("kind").selectOption("saved")
  const own=await b.act("own",empty)
  assert.equal(own.inquiry.received_here,0)
  assert.deepEqual((await material(b,{action:"read"})).receipts,[])
  let invitation, record
  if (!resume) {
    const first=await a.act("own",empty)
    assert.notEqual(first.inquiry.term,own.inquiry.term)
    assert.notEqual(first.inquiry.rooming,own.inquiry.rooming)
    await a.field("start").fill("3")
    await a.field("count").fill("8")
    const selected=await a.act("fashion",area)
    const offer=async()=>{
      await a.field("pupil").fill(fixture.visitor)
      await a.field("section").check()
      const shown=await a.act("prepare",preview)
      assert.deepEqual(shown.extent,[3,10])
      assert.equal(shown.particular,"repeated")
      assert.match(await a.field("status").textContent(),/J06/)
      await a.act("hail",issued)
      return a.field("invitation").inputValue()
    }
    const references=new Map()
    const read=async token=>{
      const {review}=await b.send({action:"metadata",invitation:token})
      assert.match(review.screen_reference,/^[a-f0-9]{64}$/)
      if(references.has(token)) assert.equal(references.get(token),review.screen_reference)
      else assert.ok(![...references.values()].includes(review.screen_reference))
      references.set(token,review.screen_reference)
      await b.field("invitation").fill(token)
      const m=await b.act("metadata",received)
      assert.equal(m.metadata.particular,"repeated")
      assert.deepEqual(m.order,["light","eye"])
      assert.ok(await b.control("ex-receive-hailing").isVisible())
      const choice=await b.field("choice").textContent()
      assert.match(choice,/TURN 0/)
      assert.ok(choice.includes(review.screen_reference))
      return review
    }
    const reject=async(token,extra={})=>{
      assert.ok((await b.send({action:"respond",answer:"receive-hailing",invitation:token,...extra})).refusal)
    }
    const withdrawn=await offer()
    await reject(withdrawn)
    await read(withdrawn)
    await a.act("withdraw",/withdrawn/)
    await b.act("receive-hailing",refused)
    const denied=await offer()
    await read(denied)
    await b.act("declined",/declined/)
    await reject(denied)
    const stale=await offer()
    await read(stale)
    await a.field("count").fill("7")
    await a.act("fashion",area)
    await b.act("receive-hailing",refused)
    await a.field("count").fill("8")
    await a.act("fashion",area)
    invitation=await offer()
    assert.ok((await a.send({action:"metadata",invitation})).refusal)
    assert.ok((await material(b,{action:"receive",invitation})).refusal)
    for (const change of [{extent:[1,8]},{phase:1},{recipient:"other"},{source:"wrong"},{purpose:"situation-pathway"},{term:"wrong"}]) {
      const m=await b.send({action:"metadata",invitation})
      assert.ok(m.review && !m.receipt && !m.hailingReceived)
      await reject(invitation,{ticket:m.ticket,...change})
      await reject(invitation,{ticket:m.ticket})
    }
    await read(invitation)
    await b.leave()
    assert.deepEqual(await b.snapshot(),landing)
    await a.act("outcome",/unreturned/)
    assert.doesNotMatch(await a.field("status").textContent(),/recorded separately/)
    await b.enter()
    const pending=await read(invitation)
    record=await b.act("receive-hailing",receipt)
    assert.deepEqual(record.prepared_screen,{
      reference:pending.screen_reference,receiver:pending.prepared_receiver.receiver,
      address:pending.address,pocket:pending.pocket,extent:[3,10],visiting_pivot:null
    })
    assert.equal(record.particular,pending.reference)
    assert.deepEqual(record.receiving.phase,pending.phase)
    assert.equal(record.receiving_term,pending.term)
    await a.act("outcome",/recorded separately/)
    assert.match(await a.field("status").textContent(),/unreturned/)
    await b.leave()
    assert.deepEqual(await b.snapshot(),landing)
    await b.enter()
    await b.field("invitation").fill(invitation)
    assert.deepEqual(await b.act("metadata",receipt),record)
    const m=await b.send({action:"metadata",invitation})
    await reject(invitation,{ticket:m.ticket})
    await writeFile(retained,JSON.stringify({invitation,reference:record.registration,own:own.source}),{mode:0o600})
    evidence.controls={unanswered:true,withdrawn:true,declined:true,stale:true,altered:true,replay:true,wrongActor:true,wrongPurpose:true}
  } else {
    const earlier=JSON.parse(await readFile(retained,"utf8"))
    invitation=earlier.invitation
    assert.equal(earlier.own,own.source)
    await b.field("invitation").fill(invitation)
    record=await b.act("metadata",receipt)
    assert.equal(earlier.reference,record.registration)
    assert.ok(await b.control("ex-receive-hailing").isHidden())
    assert.ok(await b.control("ex-declined").isHidden())
    await b.act("returned",/returned/)
    await a.field("invitation").fill(invitation)
    await a.act("outcome",/recorded separately/)
    assert.match(await a.field("status").textContent(),/returned/)
    await b.field("invitation").fill(invitation)
    const answered=await b.act("metadata",receipt)
    if(record.seam_accounts) {
      assert.equal(record.seam_accounts.disposition,"Hailing received · prepared seam comparison")
      assert.deepEqual(answered,{...record,seam_accounts:{
        ...record.seam_accounts,disposition:"Hailing returned · prepared seam comparison"
      }})
    } else assert.deepEqual(answered,record)
    evidence.separateAnswer=true
  }
  const left=record.issuing, right=record.receiving
  assert.deepEqual(record.prepared_screen.receiver.corners,right.screen)
  const comparison=await b.field("comparison").textContent()
  assert.ok(comparison.includes(record.prepared_screen.reference))
  assert.match(comparison,/offered marks 3–10.*Visiting NINTH pivot unconfirmed/)
  assert.equal(record.finite_receiving.through_selected_span,false)
  assert.equal(record.finite_receiving.mounted_width,null)
  assert.equal(right.turn,0)
  assert.equal(left.turn,1)
  assert.notEqual(left.provenance,right.provenance)
  assert.equal(record.receiving_term,own.inquiry.term)
  assert.deepEqual(record.bounds,[2,10])
  assert.equal(record.purchase.kind,"line")
  assert.equal(record.mounted,null)
  for (const [side,gap] of [[left,record.issuing_gap],[right,record.receiving_gap]]) {
    const nearest=Math.max(...side.traces.map(t=>2+8*t.hit.parameter))
    assert.equal(gap.side,"before")
    assert.ok(Math.abs(gap.depth-nearest)<1e-9 && Math.abs(gap.distance-(2-nearest))<1e-9)
  }
  assert.match(await b.field("comparison").textContent(),/0\.0539495 depth units before the selected span/)
  assert.ok(record.inverse<1e-9)
  for(const side of [left,right]) {
    assert.equal(side.squares.length,2)
    assert.notDeepEqual(side.rays.light.origin,side.rays.eye.origin)
    assert.ok(side.rays.eye.toward_purchase.inside && side.rays.light.toward_purchase.inside)
    assert.equal(side.traces.length,4)
    for(const t of side.traces) {
      assert.ok(t.inverse<1e-9 && t.hit.inside)
      assert.equal(t.position,"beyond")
      assert.ok(t.hit.parameter<0)
    }
  }
  for (let i=0;i<4;i++) {
    const same=record.reexpressed[i], original=left.traces[i], other=right.traces[i]
    near(same.hit.parameter,original.hit.parameter)
    same.hit.uv.forEach((v,j)=>near(v,original.hit.uv[j]))
    assert.ok(Math.abs(other.hit.parameter-same.hit.parameter)>.001)
  }
  assert.match(await b.field("comparison").textContent(),/B · receiving/)
  assert.deepEqual((await material(b,{action:"read"})).receipts,[])
  await b.leave()
  await b.enter()
  await b.field("kind").selectOption("saved")
  assert.deepEqual(await b.act("own",empty),own)
  await b.leave()
  const now=await a.act("own",area)
  assert.equal(now.inquiry.particular.hailing_receipts,1)
  assert.equal(now.inquiry.particular.reference,record.particular)
  if(resume) await a.act("end",empty)
  await a.leave()
  assert.deepEqual(await a.snapshot(),start)
  assert.deepEqual(await b.snapshot(),landing)
  // The saved recipient may compare A's excerpt, but cannot inherit A's Tail.
  for (const actor of [a,b]) {
    const panel=actor.page.locator("#at-rest-architecture")
    if (await panel.getAttribute("open")===null) await actor.button(panel.locator(":scope > summary"))
    const press=selector=>actor.button(panel.locator(selector).filter({visible:true}))
    const read=()=>actor.page.locator("#at-rest-aperture").evaluate(el=>JSON.parse(el.dataset.architectureReading))
    await press('[data-architecture="open"][data-value="framing"]')
    await press('[data-architecture="framing-panel"][data-value="stringing"]')
    const first=await read()
    const filed=first.material.returned_section
    const status=actor.page.locator("#at-rest-architecture-status")
    if (actor===a) {
      assert.equal(filed.turn,1)
      assert.equal(filed.revision,first.material.acquired.revision)
      assert.equal(filed.material,first.material.acquired.material)
      assert.deepEqual(filed.section.sourceInterval,[0,.04])
      assert.deepEqual(filed.section.sourcePurchase,[0,1])
      assert.ok(filed.section.developedInterval[1]>0)
      assert.notDeepEqual(filed.charts.A.terminal,filed.charts.A.filed_return)
      for (const key of ["next_origin","next_toe","debit","landing_receipt"]) assert.equal(filed[key],null)
      for (const side of ["A","B"]) {
        const reading=await read()
        assert.equal(reading.side,side)
        assert.deepEqual(reading.material.returned_section,filed)
        const text=await status.textContent()
        assert.ok(text.includes(filed.occurrence) && text.includes(filed.file.revision))
        const calibration=filed.wall_calibration
        assert.deepEqual(calibration.index,[filed.turn,filed.pocket,filed.address])
        assert.equal(calibration.opened_at,1)
        assert.equal(calibration.preceding,null)
        assert.equal(calibration.wall.id,"tuple:re-step-wall")
        assert.equal(calibration.wall.alignment,null)
        assert.equal(reading.material.wall_election,null)
        assert.match(text,/No qualified prospective Wall election/)
        const face=calibration.charts[side]
        assert.ok(text.includes("Wall · Card SIX · "+face.card))
        assert.equal(face.card,"eighteenth:configuration/"+(side==="A"?"here":"across")+"/6")
        near(calibration.developed-calibration.chord,calibration.seven.available)
        near(calibration.seven.three.projected,calibration.seven.four.return)
        const chart=filed.charts[side]
        const xyz=p=>p.map(n=>n.toFixed(6)).join(", ")
        const opening=calibration.receiver
        const frame=opening.charts[side]
        assert.ok(text.includes("Door "+opening.door+" · confirmation "+opening.confirmation))
        assert.ok(text.includes("Cup reference ["+xyz(frame.registration.cup)+"]"))
        assert.equal(frame.registration.transported.length,4)
        assert.ok(text.includes("Ordered Cloth "+frame.registration.transported.map(p=>"["+xyz(p)+"]").join(" → ")))
        assert.deepEqual(frame.lines.ytToXt,[...frame.lines.xtTowardYt].reverse())
        assert.deepEqual(frame.lines.ytTowardYt[0],frame.tail)
        assert.ok(text.includes("Groundward ZERO depth to aperture "+opening.zero_plane_depth.toFixed(6)))
        assert.match(text,/Cup placement unverified/)
        for (const key of ["cup_placement","elected_receiver","rear_frame","resounding","unbuttoning","material_acceptance"])
          assert.equal(opening[key],null)
        assert.ok(text.includes("Leading Toe ["+xyz(chart.leading)+"] TOWARD trailing Toe ["+xyz(chart.trailing)+"]"))
        assert.ok(text.includes("Projected Toes ["+xyz(face.projected_leading)+"] → ["+xyz(face.projected_trailing)+"]"))
        assert.ok(text.includes("Inherited point ["+xyz(face.inherited)+"]"))
        assert.ok(text.includes("Section end ["+xyz(chart.section_end)+"]"))
        assert.ok(text.includes("Tail direction ["+xyz(chart.direction)+"]"))
        assert.ok(text.includes("Next purchase reference at Tail ["+xyz(chart.terminal)+"]"))
        await press('[data-architecture="side"]')
      }
      await press('[data-architecture="stringing-snapshot"]')
      assert.equal((await read()).snapshot.acquired,false)
      assert.equal((await read()).snapshot.revision,filed.revision)
      assert.deepEqual((await read()).material.returned_section,filed)
    } else {
      assert.equal(filed,null)
      assert.match(await status.textContent(),/No verified opening receiver/)
      assert.match(await status.textContent(),/No verified Wall calibration/)
      assert.match(await status.textContent(),/No qualified returned section/)
    }
    // A draw during the press can precede restoration. Wait for the saved view too.
    const baseline=actor===a?start:landing
    const draws=await actor.page.locator("#at-rest-aperture").getAttribute("data-draws")
    await press('[data-architecture="return"]')
    await actor.page.waitForFunction(({previous,view})=>{
      const data=document.querySelector("#at-rest-aperture").dataset
      return !data.architectureReading && Number(data.draws)>Number(previous) && data.view===view
    },{previous:draws,view:baseline.view})
    assert.deepEqual(await actor.snapshot(),baseline)
  }
  evidence.stringing={reciprocal:true,exactReturn:true,unacquiredHeld:true}
  assert.deepEqual(errors,[])
  const compact=side=>side.traces.map(t=>({t:t.hit.parameter,uv:t.hit.uv,interval:t.interval,position:t.position,inverse:t.inverse}))
  evidence.measured={bounds:record.bounds,issuingGap:record.issuing_gap,receivingGap:record.receiving_gap,issuing:compact(left),receiving:compact(right),
    purchase:record.purchase,chartInvariant:true,inverse:record.inverse,exactReturn:true,
    unchangedTurns:[1,0],materialReceipts:0,ownSourceRetained:true}
  await writeFile(process.env.PSM_EVIDENCE,JSON.stringify(evidence))
}

try { await run() } finally { await browser.close() }
