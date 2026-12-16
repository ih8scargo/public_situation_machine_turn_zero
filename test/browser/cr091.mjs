import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_CR091_FIXTURE_FILE, "utf8"))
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
  page.setDefaultTimeout(18000)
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
  const panel = page.locator("[data-docent-furnishing]")
  const control = key => panel.locator(`[data-docent="furnishing-${key}"]`)
  const read = key => panel.locator(`[data-en-conditioning-${key}]`)
  const harbor = panel.locator("[data-en-harbor]")
  const conditioning = panel.locator("[data-en-conditioning]")
  const part = key => panel.locator(`[data-en-${key}]`)
  const inspect = async (name, key, value, expected) => {
    await read(key).fill(value)
    await button(control(`conditioning-${name}`))
    await read("status").getByText(expected).waitFor()
    const result = await read("result").textContent()
    return result ? JSON.parse(result) : null
  }
  const pathway = async () => {
    if (!await part("controls").isVisible()) {
      await button(control("ask"))
      await part("status").getByText(/through U13/).waitFor()
      await control("yes").waitFor()
      await button(control("yes"))
      await part("controls").waitFor()
    }
    const details = part("invitation").locator("xpath=ancestor::details[1]")
    await open(details)
  }
  return {page,context,open,button,hook,snapshot,control,part,read,harbor,conditioning,inspect,pathway}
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
  const {story}=JSON.parse(result)
  if (story) {
    const original=await actor.snapshot()
    if (story.phase === "acquired") {
      await part("helmet-address").fill("1")
      await button(control("helmet-bind"))
      await part("helmet-course-status").getByText(/Ready to RE-SEAT/).waitFor()
      const {course}=JSON.parse(await part("helmet-course-reading").textContent())
      const [near,far]=course.crossing.screen
      assert.ok(near.on_screen && !far.on_screen)
      assert.ok(Math.abs(near.margin-.375)<1e-9 && far.depth.every(d=>Math.abs(d-1)<1e-9))
      assert.equal(course.binding.reservation.digest,story.order)
      for(const step of ["seat","over","around-about"]) await button(control("helmet-"+step))
      assert.equal(await control("helmet-head").isDisabled(),true)
      await button(control("helmet-back"))
    }
    await part("helmet-path").selectOption("story")
    await button(control("helmet-point"))
    await part("helmet-position").getByText(/station 1/).waitFor()
    if(story.seventh) {
      await button(control("helmet-later"))
      await part("helmet-position").getByText(/station 2/).waitFor()
    }
    await button(control("helmet-withdraw"))
    await actor.page.waitForFunction(view=>document.querySelector("#at-rest-aperture").dataset.view===view,original.view)
    assert.deepEqual(await actor.snapshot(),original)
  }
  await button(control("helmet-return"))
  assert.equal(await part("helmet-arc-reading").textContent(),"")
  assert.ok(await part("helmet").locator(":scope > summary").evaluate(el=>document.activeElement===el))
  return story
}

async function furnish(actor) {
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
    assert.equal((await state()).isolated,true)
    await opticalRegard(9)
    const saved=await savePending()
    await act("material-lock")
    await page.locator('[data-native-iii="material-unlock"]').waitFor()
    const lock=await state()
    assert.ok(lock.token)
    const a=await regard(actor,"A")
    assert.equal(a?.phase,"prepared")
    assert.equal(a.turn,0)
    assert.equal(await regard(actor,"B"),null)
    assert.deepEqual(await state(),lock)
    await act("restep-accessible")
    await $("restep-status").getByText(/RE-CLASPED at TURN 1/).waitFor({state:"attached"})
    const acquired=(await state()).acquired
    assert.equal(acquired.saved_rooming.pending,saved.id)
    const b=await regard(actor,"B")
    assert.equal(b?.phase,"acquired")
    assert.equal(b.turn,1)
    for(const key of ["order","count","term","road","pocket","address"]) assert.deepEqual(a[key],b[key],key)
    assert.deepEqual(a.receiver.native,b.receiver.native)
    assert.notDeepEqual(b.seventh.source,b.seventh.carried)
    assert.deepEqual(b.receiver.forward.uv.map(n=>n.toFixed(6)),["0.500000","0.500000"])
    return b
}

try {
  const author=await approach(fixture.teacher,layouts[0])
  const b=process.env.PSM_RESUME ? await regard(author,"B") : await furnish(author)
  assert.equal(b.turn,1)
  const before=await author.snapshot()
  let token,id
  if(!process.env.PSM_RESUME) {
    await author.open(author.conditioning)
    await author.read("acquired").check()
    const offer=await author.inspect("preview","pupil",fixture.pupil,/Prepared locally/)
    assert.equal(offer.derivative.course.order,b.order)
    assert.deepEqual(Object.keys(offer.derivative.course).sort(),
      ["address","count","order","plane","pocket","road","seventh","standing","term","turn"])
    await author.read("acquired").uncheck()
    assert.equal(await author.control("conditioning-offer").isVisible(),false)
    await author.read("acquired").check()
    const reread=await author.inspect("preview","pupil",fixture.pupil,/Prepared locally/)
    assert.deepEqual(offer.derivative,reread.derivative)
    id=offer.derivative.id
    await author.button(author.control("conditioning-offer"))
    await author.read("status").getByText(/Invitation ready/).waitFor()
    token=await author.read("invitation").inputValue()
    await author.button(author.control("conditioning-return"))
    assert.equal(await regard(author,"B","visit/"+id),null)
  }
  assert.deepEqual(await author.snapshot(),before)
  await author.context.close()
  const evidence=[]
  for(const layout of layouts){
    const visitor=await approach(fixture.pupil,layout)
    if(token) {
      assert.equal(await regard(visitor,"B","visit/"+id),null)
      await visitor.open(visitor.conditioning)
      const hailed=await visitor.inspect("regard","invitation",token,/Available private Hailing/)
      assert.equal(hailed.derivative,undefined)
      await visitor.button(visitor.control("conditioning-return"))
      await visitor.pathway()
      await visitor.part("invitation").fill(token)
      await visitor.button(visitor.control("pathway-receive"))
      await visitor.part("received").getByText(fixture.text,{exact:false}).waitFor()
      await visitor.open(visitor.conditioning)
      assert.equal(await visitor.inspect("regard","invitation",token,/Recover the authenticated ROOMING/),null)
      await visitor.button(visitor.control("conditioning-return"))
      token=null
    }
    await visitor.pathway()
    await visitor.button(visitor.control("pathway-read"))
    await visitor.part("status").getByText(/Signed Pathways/).waitFor()
    const ref=(await visitor.part("received").textContent()).match(/visit\/[a-f0-9]{64}/)[0]
    if(id) assert.equal(ref,"visit/"+id)
    const entering=await visitor.snapshot()
    assert.equal(await regard(visitor,"A",ref),null)
    const v=await regard(visitor,"B",ref)
    assert.equal(v.phase,"visiting")
    assert.equal(v.text,fixture.text)
    assert.equal("visit/"+v.id,ref)
    assert.equal(v.receiver.inverse < 1e-9,true)
    assert.equal(entering.standing.turn,0)
    assert.notEqual(v.from,v.toward)
    for(const key of ["order","count","term","road","standing","seventh","signed","turn"]) assert.deepEqual(v[key],b[key],key)
    assert.notDeepEqual(v.optics.rays.eye.origin,v.optics.rays.light.origin)
    for(const ray of Object.values(v.optics.rays)) {
      assert.equal(ray.seventh_position,"endpoint")
      assert.equal(ray.through_seventh,false)
      assert.equal(ray.through_perch,false)
    }
    const through=v.optics.rays.eye.visible
    assert.deepEqual(through.order,["seventh","near","far","eighth"])
    assert.ok(through.inverse<1e-9)
    assert.equal(v.optics.rays.light.visible,null)
    assert.ok(v.optics.sections.every(row=>row.inverse<1e-9 && row.upper_clearance[0]>0))
    assert.deepEqual(await visitor.snapshot(),entering)
    assert.equal(await visitor.page.locator("#at-rest-canvas").count(),1)
    assert.equal(await visitor.page.locator("#at-rest-cob").count(),1)
    evidence.push({layout,turn:v.turn,visitorTurn:entering.standing.turn,inverse:v.seventh.inverse,
      rays:Object.values(v.optics.rays).map(r=>({uv:r.aimed.uv,perch:r.through_perch,seventh:r.seventh_position,through:r.visible?.order || null,returnError:r.visible?.inverse || null}))})
    await visitor.context.close()
  }
  assert.deepEqual(errors,[])
  await writeFile(process.env.PSM_EVIDENCE,JSON.stringify({build,evidence}))
}finally{await browser.close()}
