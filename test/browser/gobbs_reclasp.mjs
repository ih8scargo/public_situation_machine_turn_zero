import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_CR094_FIXTURE_FILE, "utf8"))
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
  const panel = page.locator("[data-docent-furnishing]")
  const control = key => panel.locator(`[data-docent="furnishing-${key}"]`)
  const part = key => panel.locator(`[data-en-${key}]`)
  return {page,open,button,hook,control,part}
}

async function regard(actor,face,reference="") {
  const {part,button,control,open}=actor
  await open(actor.page.locator("#at-rest-understage"))
  await open(part("helmet"))
  await part("helmet-reference").fill(reference)
  await part("helmet-face").selectOption(face)
  await button(control("helmet-arcs"))
  await part("helmet-arcs-status").getByText(/Chart |Choose B/).waitFor()
  const result=await part("helmet-arc-reading").textContent()
  if(!result) {
    assert.match(await part("helmet-arcs-status").textContent(),/Choose B/)
    return null
  }
  const {story,condition}=JSON.parse(result)
  if (story?.phase === "prepared") {
    assert.equal(condition.requested,false)
    assert.equal(condition.buttoned,true)
    await button(control("helmet-request"))
    await part("helmet-condition").getByText(/Cup UP OVER Horn/).waitFor()
    const preview=JSON.parse(await part("helmet-arc-reading").textContent())
    assert.deepEqual(preview.story,story)
    assert.equal(preview.condition.twist.degrees,180)
    assert.equal(preview.condition.twist.applied,false)
  } else assert.equal(condition,null)
  await button(control("helmet-return"))
  assert.equal(await part("helmet-arc-reading").textContent(),"")
  assert.ok(await part("helmet").locator(":scope > summary").evaluate(el=>document.activeElement===el))
  return story
}

async function furnish(actor, firstChart) {
    const {page,open}=actor
    const $ = name => page.locator("#at-rest-"+name)
    const send = (event, data) => $("hook").evaluate((el, [event, data]) => new Promise(resolve => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      const {selected} = app.context
      const packet = event === "at-rest-rooming-fashion"
        ? {source: selected.source, holding: selected.groundward?.folder?.id, ...data}
        : data
      app.sendPreference(event, packet, reply => {
        if (reply.context) app.acceptReply({context: reply.context})
        resolve(reply)
      })
    }), [event, data])
    const savePending = async () => {
      const operate = async (action, params, read) => {
        const result = await send("at-rest-rooming-fashion", {action, ...params,
          frame: read?.frame.identity, expected: read?.revision})
        assert.ok(result.reading, result.refusal)
        return result.reading
      }
      let read = await operate("read", {}, null)
      for (const locality of ["one", "two"]) {
        read = await operate("save", {locality, digest: read.stringRevision}, read)
      }
      read = await operate("pending", {locality: "two", draft: read.record.two.id}, read)
      const pending = read.record.pending
      read = await operate("elect", {pending: pending.id, receiver: pending.preparedReceiver}, read)
      assert.equal(read.record.election.materialConfirmation, null)
      return {id: pending.id, election: read.record.election.id, frame: read.frame.identity}
    }
    const opticalRegard = async pivot => {
      const reply = await send("at-rest-native-iii", {action: "material-regard", pivot})
      assert.ok(!reply.refusal, reply.refusal)
      assert.equal(reply.context.restep.prepared.optical.pivot, pivot)
    }
    const act=async name=>{
      await open($("native-iii"))
      await $("native-iii").locator('[data-native-iii="'+name+'"]').press("Enter")
    }
    const state = () => actor.hook.evaluate(el=>window.liveSocket.owner(el).getHook(el).appliance.context.restep)
    const locative = () =>
      actor.hook.evaluate(el=>window.liveSocket.owner(el).getHook(el).appliance.context.native_iii)
    assert.equal((await state()).isolated,true)
    const before = await locative()
    assert.equal(before.successor_receipt.materialReceipt,null)
    assert.equal(before.successor_boundary.source,before.successor_receipt.source)
    assert.equal(await $("atlas-detail").evaluate(el => getComputedStyle(el).borderInlineStartStyle), "solid")
    assert.equal(await $("pair-counts").evaluate(el => getComputedStyle(el).fontWeight), "650")
    const unavailable = await send("at-rest-native-iii",{action:"successor",
      door:before.successor_receipt.door, source:before.successor_receipt.source.replace(/02$/, "03"),
      placement:"from-within", address:[0,0]})
    assert.match(unavailable.refusal,/appointed finite receiver.*confirmed predecessor/)
    assert.deepEqual((await locative()).successor_receipt,before.successor_receipt)
    assert.equal(await $("detent").textContent(),"")
    await opticalRegard(9)
    const panel = $("architecture")
    const press = (action,value) => actor.button(panel.locator(`[data-architecture="${action}"]` +
      (value === undefined ? "" : `[data-value="${value}"]`)).filter({visible:true}))
    const atlas = () => $("aperture").evaluate(el=>JSON.parse(el.dataset.architectureReading).atlas)
    const camera = () => actor.hook.evaluate(async el => {
      await new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)))
      const app=window.liveSocket.owner(el).getHook(el).appliance
      return [...app.camera.matrixWorld.elements,...app.camera.projectionMatrix.elements,...app.model.view.center.toArray()]
    })
    const beforeAtlas = await state()
    await open(panel)
    await press("open","framing")
    await press("framing-panel","diorama")
    if (firstChart === "B") await press("side")
    const entryCamera = await camera()
    await press("atlas-focus","macaroni")
    const first = await atlas()
    assert.equal(first.chart,firstChart)
    assert.match(first.note,/Filed transport.*sampled.*chord.*Traveling Eye.*Projectioning Light/)
    assert.equal(first.macaroni.sampled_glass_cuts.length,10)
    assert.equal(first.macaroni.sampled_monitor_cuts.length,10)
    assert.ok(first.macaroni.target)
    assert.equal(first.macaroni.monitor_stock_incidence.aimed_light.length,2)
    assert.deepEqual(first.macaroni.four_endpoints[1],first.macaroni.w)
    assert.deepEqual(first.macaroni.candidate_return,first.macaroni.candidate.toReversed())
    const poses = []
    for (const view of ["plan","front","transverse"]) {
      await press("atlas-view",view)
      assert.equal((await atlas()).aspect,view)
      poses.push(await camera())
    }
    assert.equal(new Set(poses.map(pose=>JSON.stringify(pose))).size,3)
    await press("side")
    const reciprocalView = await atlas()
    assert.notEqual(reciprocalView.chart,firstChart)
    assert.equal(reciprocalView.macaroni.sampled_glass_cuts.length,10)
    assert.equal(reciprocalView.macaroni.eye.hit.state,first.macaroni.eye.hit.state)
    await press("side")
    assert.deepEqual((await atlas()).macaroni,first.macaroni)
    await press("atlas-return")
    assert.deepEqual(await camera(),entryCamera)
    if (firstChart === "B") await press("side")
    await press("return")
    assert.deepEqual(await state(),beforeAtlas)
    assert.deepEqual((await locative()).successor_receipt,before.successor_receipt)
    assert.equal(await $("detent").textContent(),"")
    console.log("Macaroni exact Return",firstChart,reciprocalView.chart,firstChart,"·",build)
    await press("open","framing")
    await press("framing-panel","on-on")
    const bar = await actor.hook.evaluate(el=>window.liveSocket.owner(el).getHook(el).appliance.architecture.source.on_on.bar)
    const begin = await send("at-rest-on-on", {operation:"begin"})
    assert.ok(begin.token,begin.refusal)
    const otherChart = firstChart === "A" ? "B" : "A"
    const contacts = bar.endpoints.map((point,i)=>({id:i+1,point,delta:1}))
    const barPacket = {operation:"pair",token:begin.token,source:bar.source,side:firstChart,contacts}
    const pair = await send("at-rest-on-on",barPacket)
    assert.ok(pair.pair,pair.refusal)
    const line = pair.pair.line
    assert.equal(line.phase,"PRETEND")
    assert.equal(line.elected,null)
    assert.equal(line.result,null)
    assert.equal(line.comparison.ordered_equal,false)
    assert.ok(line.comparison.maximum > 0)
    assert.deepEqual(line.charts.A.ordinary,beforeAtlas.prepared.plane.corners)
    assert.deepEqual(line.charts.A.candidate,pair.pair.corners)
    for (const chart of [firstChart,otherChart])
      assert.deepEqual(line.charts[chart].return,line.charts[chart].reliable)
    const other = await send("at-rest-on-on",{...barPacket,side:otherChart})
    assert.deepEqual(other.pair.line,line)
    const invalid = await send("at-rest-on-on",{...barPacket,
      contacts:contacts.map(c=>({...c,id:1}))})
    assert.ok(invalid.refusal)
    const refusedLine = await send("at-rest-native-iii",{action:"material-lock",paired_preview:line})
    assert.match(refusedLine.refusal,/no exact election/)
    assert.deepEqual(await state(),beforeAtlas)
    const returned = await send("at-rest-on-on",{operation:"return",token:begin.token})
    assert.equal(returned.returned,true)
    const stalePair = await send("at-rest-on-on",barPacket)
    assert.ok(stalePair.refusal)
    await press("return")
    assert.deepEqual(await state(),beforeAtlas)
    assert.deepEqual((await locative()).successor_receipt,before.successor_receipt)
    assert.equal(await $("detent").textContent(),"")
    console.log("Paired Line held",firstChart,otherChart,"maximum gap",line.comparison.maximum,"·",build)
    const room = $("rooming-fashion")
    await open(room)
    const measures = room.locator("[data-rooming-measuring]")
    await open(measures)
    const values = measures.locator("[data-rooming-measure-values]")
    await values.getByText("FROM OUT OF Traversaling Seat", {exact: true}).waitFor()
    assert.match(await values.textContent(), /FROM OUT OF Traversaling Seat\s*\[3\.000000, 1\.000000, -3\.000000\]/)
    assert.match(await values.textContent(), /FROM OUT OF Ground FROM HERE\s*\[3\.000000, 0\.000000, -3\.000000\]/)
    assert.match(await values.textContent(), /6 EX-TENTS FOR HERE · 6 FOR OVER ACROSS · THROUGH 4/)
    assert.match(await values.textContent(), /Station 24 stock margin -0\.15.*Occupied passage at Station 24 is refused/)
    assert.match(await values.textContent(), /COB–Table reliable reference.*ACROSS \/ UP BY \/ OUT BY \[0\.000000, 1\.300000, 0\.000000\]/)
    assert.match(await values.textContent(), /Table F 45°.*radius 1\.500000000.*Table Seat ONE 90°/)
    assert.match(await values.textContent(), /Pocketing WHERE.*2 source settings in this ROOMING/)
    assert.match(await values.textContent(), /Pocketing 2 · phase 96.*1\.728035085/)
    assert.match(await values.textContent(), /Projected Pointing TOWARD WHERE.*Supported Needle held/)
    assert.match(await values.textContent(), /Inaugural WEDGING · signed ancestry.*prism thickness 0\.040000000/)
    assert.match(await values.textContent(), /Table Projectioning reference.*midpoint 0\.310000000.*intermediate level 3\.010000000/)
    assert.match(await values.textContent(), /Table Projectioning reference.*structural rise 1\.000000000 · finished rise 0\.980000000 · difference 0\.020000000/)
    assert.match(await values.textContent(), /\.01 HERE · authored Road.*physical length 0\.010000000/)
    assert.match(await values.textContent(), /\.01 OVER ACROSS · filed Glass.*physical length 0\.010000000/)
    assert.match(await values.textContent(), /Resolutioning THROUGH \.04.*mounted accommodation held/)
    assert.match(await values.textContent(), /Valve closure on the filed rail.*forward \[0\.296296, 0\.333333, 0\.370370, 0\.407407, 0\.444444\].*occupied Pan interval \[0\.444444, 0\.666667\]/)
    assert.match(await values.textContent(), /UPSTANDING sample to elected Collar.*Occupied Valve exit and Collar entry held/)
    assert.match(await values.textContent(), /Oscillationing Airiness Gauge · Observationing Harbor.*Consequential passage held/)
    assert.match(await values.textContent(), /Filed Eye · PRETEND Regarding\s*PRETEND MISS.*Elected aim reaches the finite face/)
    const circuit = measures.locator("[data-rooming-circuit]")
    await circuit.getByRole("img", {name:/chart A/}).waitFor()
    assert.equal(await circuit.locator("canvas").count(), 3)
    assert.match(await values.textContent(), /THREE Table EX-TENTS · flat PRETEND.*\[4\.500000, 3\.020000, -2\.000000\].*\[7\.500000, 3\.020000, -2\.000000\]/)
    assert.match(await values.textContent(), /COB UP BY ONE\s*\[6\.000000, 3\.000000, -2\.000000\] → \[6\.000000, 4\.000000, -2\.000000\]/)
    assert.match(await values.textContent(), /YT TOWARD YT · elected Ray and Light.*separate origins.*physical passage held/)
    assert.match(await values.textContent(), /YT TOWARD YT · elected material reference.*7\.630000.*Mounted support held/)
    assert.match(await values.textContent(), /Directed Valve exit → Collar entry\s*\[3\.180000, 1\.190000, -3\.020000\].*actual support/)
    assert.match(await values.textContent(), /Terminal YT → ROOMING → FROM WITHIN.*ROOMING\/01.*Return/)
    assert.match(await values.textContent(), /Reserved Road interval.*developed EX-TENTS.*normalized fraction 0\.125000000/)
    assert.match(await values.textContent(), /Finite HERE from reliable W.*signed offset \[0\.000000, 0\.000000, -0\.035000\]/)
    assert.match(await values.textContent(), /Neutral Collar.*signed normal -0\.490233987.*finite segment gap 1\.430028139/)
    assert.match(await values.textContent(), /Elected Collar.*signed normal [0-9].*finite segment gap/)
    assert.match(await values.textContent(), /ONE toward SEVENTH · neutral comparison.*0\.009766013.*0\.069971861.*0\.000205848/)
    assert.match(await values.textContent(), /Seat ZERO · TOWARD HERE.*\[3\.000000, 1\.000000, -3\.000000\].*Return.*required for an occupied pull/)
    assert.match(await values.textContent(), /FIVE Purchasing references.*elected Gauge.*material FIVE YELLOW/)
    assert.match(await values.textContent(), /SEVENTH · prepared material-facing receiver.*EIGHTH · continuing filed SEAM.*Phase -45°/)
    assert.match(await values.textContent(), /World ZERO\s*\[3\.000000, 0\.000000, -2\.000000\].*from G \[0\.000000, 0\.000000, 1\.000000\]/)
    assert.match(await values.textContent(), /Surveyed Gallery bearings.*ROOMING\/01.*elected.*ROOMING\/08/)
    assert.match(await values.textContent(), /Archived Longhouse · HERE\s*\[3\.000000, 2\.400000, -1\.035000\].*finite face/)
    assert.match(await values.textContent(), /Archived Longhouse · Monitor.*plane only/)
    assert.match(await values.textContent(), /UN-CLASPING · preparation · Stringing.*paid out held/)
    assert.match(await values.textContent(), /UN-CLASPING · preparation · Chaining.*used held/)
    await room.locator("[data-rooming-measure-chart]").selectOption("B")
    await measures.locator("[data-rooming-measure-status]").getByText(/View B/).waitFor()
    await circuit.getByRole("img", {name:/chart B/}).waitFor()
    assert.match(await values.textContent(), /THREE Table EX-TENTS · flat PRETEND.*\[7\.500000, 3\.020000, -2\.620000\].*\[10\.500000, 3\.020000, -2\.620000\]/)
    assert.match(await values.textContent(), /FROM OUT OF Ground FROM HERE\s*\[6\.000000, 2\.020000, 0\.400000\]/)
    assert.match(await values.textContent(), /COB–Table reliable reference.*ACROSS \/ UP BY \/ OUT BY \[0\.000000, 1\.300000, -1\.838478\]/)
    assert.match(await values.textContent(), /Square Axle to elected reference\s*\[6\.000000, 2\.020000, 0\.280000\]/)
    assert.match(await values.textContent(), /Directed Valve exit → Collar entry.*direction \[0\.000000, 0\.000000, -1\.000000\]/)
    assert.match(await values.textContent(), /Finite HERE from reliable W.*signed offset \[0\.000000, -0\.035000, 0\.000000\]/)
    assert.match(await values.textContent(), /Neutral Collar.*-0\.490233987.*Return/)
    assert.match(await values.textContent(), /Seat ZERO · TOWARD HERE.*\[6\.000000, 2\.020000, -0\.600000\].*Return/)
    assert.equal((await state()).acquired, null)
    assert.equal(await $("detent").textContent(), "")
    await room.locator('[data-rooming-fashion="return"]').press("Enter")
    assert.equal(await circuit.count(), 0)
    assert.deepEqual((await locative()).successor_receipt,before.successor_receipt)
    await page.reload({waitUntil:"domcontentloaded"})
    await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
    await page.locator('#at-rest-aperture[data-renderer="three"]').waitFor()
    assert.deepEqual((await locative()).successor_receipt,before.successor_receipt)
    assert.match(await $("native-status").textContent(),/appointed finite receiver/)
    assert.equal((await state()).acquired,null)
    assert.equal(await $("detent").textContent(),"")
    if (await $("aperture").getAttribute("data-selected") !== "ninth-perch") {
      await open($("things"))
      await actor.button($("choice-ninth-perch"))
      await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
    }
    await opticalRegard(9)
    const saved=await savePending()
    await act("material-lock")
    await page.locator('[data-native-iii="material-unlock"]').waitFor()
    const firstLock = await state()
    assert.equal(firstLock.prepared.budget.phase, "held")
    await act("material-unlock")
    await page.locator('[data-native-iii="material-lock"]').waitFor()
    const unlocked = await state()
    assert.equal(unlocked.prepared.budget.phase, "prepared")
    assert.equal(unlocked.acquired, null)
    assert.deepEqual({...firstLock.prepared.budget, phase:"prepared"}, unlocked.prepared.budget)
    assert.equal(await $("detent").textContent(), "")
    await act("material-lock")
    await page.locator('[data-native-iii="material-unlock"]').waitFor()
    const lock=await state()
    assert.ok(lock.token)
    assert.notEqual(lock.token, firstLock.token)
    const refusedPairSweep = await send("at-rest-native-iii", {action:"restep-sweep",face:"A",token:lock.token,
      from:[300,0],toward:[300,54],paired_preview:line})
    assert.match(refusedPairSweep.refusal,/no exact election/)
    assert.deepEqual(await state(),lock)
    const cancelled = await send("at-rest-native-iii", {action:"restep-sweep",face:"A",token:firstLock.token,from:[300,0],toward:[300,54]})
    assert.ok(cancelled.refusal)
    assert.equal((await state()).acquired, null)
    assert.equal(lock.wedging.binding.phase,"locked")
    assert.equal(lock.wedging.cob,null)
    assert.match(await $("seated-wedging").textContent(),/Cross locked/)
    const a=await regard(actor,"A")
    assert.equal(a?.phase,"prepared")
    assert.equal(a.turn,0)
    assert.equal(await regard(actor,"B"),null)
    assert.deepEqual(await state(),lock)
    const wrong=await send("at-rest-native-iii",{action:"restep-sweep",face:"B",token:lock.token,from:[300,0],toward:[300,54]})
    assert.ok(wrong.refusal)
    assert.equal(await $("detent").textContent(),"")
    await actor.hook.evaluate(el=>{
      const app=window.liveSocket.owner(el).getHook(el).appliance
      window.clicks=[]
      const out=document.querySelector("#at-rest-detent")
      new MutationObserver(records=>records.forEach(r=>r.addedNodes.forEach(n=>window.clicks.push(n.textContent)))).observe(out,{childList:true})
      const send=app.sendPreference.bind(app)
      app.sendPreference=(event,payload,callback)=>send(event,payload,response=>{
        callback(response)
        if(payload.action==="restep-sweep") callback(response)
      })
    })
    await act("restep-accessible")
    await $("restep-status").getByText(/RE-CLASPED at TURN 1/).waitFor({state:"attached"})
    const acquired=(await state()).acquired
    assert.deepEqual(acquired.plane.corners,lock.prepared.plane.corners)
    assert.notDeepEqual(acquired.plane.corners,line.charts.A.candidate)
    assert.equal(acquired.saved_rooming.pending,saved.id)
    assert.equal(acquired.budget.phase,"filed")
    assert.equal(acquired.budget.receipt.turn,1)
    assert.equal(acquired.budget.receipt.material,acquired.material)
    assert.equal(acquired.seventh_material.receipt.turn,acquired.turn)
    assert.equal(acquired.seventh_material.receipt.revision,acquired.draft_revision)
    assert.equal(acquired.seventh_material.aperture,acquired.pocket)
    assert.equal(acquired.seventh_material.mounted,null)
    assert.equal(acquired.budget.stringing.paid_out,null)
    assert.equal(acquired.budget.chaining.used,null)
    assert.equal(acquired.road_extent.registration,acquired.reservation.registration)
    assert.equal(acquired.road_extent.fraction,0.125)
    assert.deepEqual(acquired.road_extent.returning,acquired.road_extent.interval.toReversed())
    const w=(await state()).wedging
    assert.equal(w.binding.phase,"filed")
    assert.equal(w.cob.turn,1)
    assert.deepEqual(w.cob.phase,acquired.seventh_phase)
    assert.ok(w.cob.phase)
    assert.deepEqual(w.charts.B.second,lock.wedging.charts.B.second)
    assert.deepEqual(w.charts.A.second,lock.wedging.charts.A.second)
    assert.notEqual(w.reference,lock.wedging.reference)
    assert.equal(w.support.loaded_axle,null)
    assert.match(await $("seated-wedging").textContent(),/Filed PRETEND/)
    const repeated=await send("at-rest-native-iii",{action:"restep-sweep",face:"A",token:lock.token,from:[300,0],toward:[300,54]})
    assert.ok(repeated.refusal)
    assert.equal((await state()).acquired.turn,1)
    assert.deepEqual((await state()).acquired.budget, acquired.budget)
    const clicks=await page.evaluate(()=>window.clicks)
    console.log("clicks",clicks,errors)
    assert.equal(clicks.length,1)
    assert.match(clicks[0],/synthetic receipt.*CLICK.*RE-STANDING COB.*0 → 1/)
    assert.deepEqual(errors,[])
}
try {
  await furnish(await approach(fixture.teacher,layouts[0]),"A")
  await furnish(await approach(fixture.pupil,layouts[2]),"B")
} finally {await browser.close()}
