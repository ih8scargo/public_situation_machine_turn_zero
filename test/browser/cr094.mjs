import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_CR094_FIXTURE_FILE, "utf8"))
const akimboOnly = process.env.PSM_CR158_AKIMBO_RESTEP === "1"
const ninthCrossingOnly = process.env.PSM_CR159_NINTH_RESTEP === "1"
const reseatingOnly = process.env.PSM_CR160_PURCHASE_RESTEP === "1"
const addressTrace = process.env.PSM_CR162_ADDRESSES === "1"
const retainedAddresses = process.env.PSM_CR162_RETAINED_ADDRESSES === "1"
const reciprocalGallery = process.env.PSM_CR162_GALLERY === "1" || addressTrace
const galleryHandleOnly = process.env.PSM_CR161_INDEPENDENT_RESTEP === "1" || reciprocalGallery
const isolatedWitness = akimboOnly || ninthCrossingOnly || reseatingOnly || galleryHandleOnly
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
      view:app.aperture.dataset.view, source:app.context.selected?.source}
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
  if (story?.phase === "visiting") {
    const wedging=story.optics.wedging
    assert.ok(wedging.inverse < 1e-9)
    assert.ok(wedging.offices.eye.sight.ordered)
    assert.deepEqual(wedging.offices.eye.sight.reverse,["eighth","far","near","seventh"])
    assert.equal(wedging.offices.light.sight,null)
    const size=actor.page.viewportSize()
    const screen=async()=>JSON.parse(await part("helmet-screen").getAttribute("data-reference"))
    const first=await screen()
    for(const next of [{width:390,height:844},{width:844,height:390},size]) {
      await actor.page.setViewportSize(next)
      await actor.page.waitForFunction(({width,height})=>{
        const value=document.querySelector("[data-en-helmet-screen]").dataset.reference
        return value && JSON.parse(value).screen.join() === [width,height].join()
      },next)
      const view=await screen()
      assert.ok(view.near[0][0]<view.near[1][0])
      if (next.width!==size.width) assert.notDeepEqual(view.aperture,first.aperture)
      assert.equal(await part("helmet-arc-reading").textContent(),result)
    }
  }
  if (story) {
    const original=await actor.snapshot()
    if (story.phase === "acquired" && !reseatingOnly && !galleryHandleOnly) {
      await part("helmet-address").fill("1")
      await button(control("helmet-bind"))
      await part("helmet-course-status").getByText(/Ready to RE-SEAT/).waitFor()
      const {course}=JSON.parse(await part("helmet-course-reading").textContent())
      const d=course.directed
      assert.equal(d.turn,story.turn)
      assert.equal(d.phase,story.seventh.fraction)
      assert.equal(d.mounted,null)
      assert.equal(d.toes.length,4)
      assert.equal(d.lattice.length,4)
      assert.ok(d.fashioning.every(row=>row.toward.inside))
      sleeve.push({fashioning:d.fashioning.map(row=>[row.office,row.seventh.position,row.seventh_first,row.finite?.area ?? null]),regarding:d.regarding.map(row=>row.position),center:d.center.position,road:d.road.position,pointer:d.pointer?.position || null,toes:d.toes.map(row=>row.position),lattice:d.lattice.map(row=>row.position)})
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

async function furnish(actor, pivot = 9) {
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
    const trace = []
    const record = async phase => {
      if (!addressTrace) return
      const context = await state()
      trace.push({
        phase, turn: context.acquired?.turn ?? context.prepared?.preceding,
        locked: Boolean(context.token), term: context.acquired?.draft_revision ?? context.prepared?.draft_revision,
        markCount: context.acquired?.marks.count ?? context.prepared?.mark_count,
        head: context.prepared?.head?.projected, lockedSquare: context.elected_line?.charts,
        optical: context.prepared?.optical?.eye, lockedAddress: context.elected_line?.address,
        acquiredSquare: context.acquired?.signed_corners, budget: context.acquired?.budget ?? context.prepared?.budget
      })
    }
    assert.equal((await state()).isolated,true)
    if (ninthCrossingOnly || reseatingOnly || galleryHandleOnly) {
      const foreign = await send("at-rest-rooming-fashion",
        {action:"read", source:"foreign-crossing-reference", holding:"foreign-holding"})
      assert.ok(foreign.refusal)
      assert.equal((await state()).acquired, null)
    }
    await record("before election")
    await opticalRegard(pivot)
    await record("approach and RE-SEATING")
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
    await record("immediately before guarded RE-STEP")
    const sweep = {action:"restep-sweep", token:lock.token, from:[300,0], toward:[300,360]}
    if (isolatedWitness) {
      const moved = await send("at-rest-native-iii", {...sweep, face:"A", paired_preview:[1,0]})
      assert.match(moved.refusal, /no exact election/)
      assert.ok((await send("at-rest-native-iii",{...sweep, face:"B"})).refusal)
      assert.deepEqual(await state(),lock)
    }
    await act("restep-accessible")
    await $("restep-status").getByText(/RE-CLASPED at TURN 1/).waitFor({state:"attached"})
    await record("immediately after guarded RE-STEP")
    const acquired=(await state()).acquired
    assert.equal(acquired.saved_rooming.pending,saved.id)
    const b=await regard(actor,"B")
    assert.equal(b?.phase,"acquired")
    assert.equal(b.turn,1)
    for(const key of ["order","count","term","road","pocket","address"]) assert.deepEqual(a[key],b[key],key)
    assert.deepEqual(a.receiver.native,b.receiver.native)
    assert.notDeepEqual(b.seventh.source,b.seventh.carried)
    assert.deepEqual(b.receiver.forward.uv.map(n=>n.toFixed(6)),["0.500000","0.500000"])
    if (isolatedWitness) {
      assert.deepEqual(acquired.signed_corners, lock.elected_line.charts)
      assert.deepEqual(acquired.plane.basis, lock.prepared.plane.basis)
      const duplicate = await send("at-rest-native-iii",{...sweep, face:"A"})
      assert.ok(duplicate.refusal)
      assert.deepEqual((await state()).acquired,acquired)
      if (reseatingOnly) {
        const conjoint = page.locator("#at-rest-conjoint")
        const tuple = conjoint.locator("[data-conjoint-tupleship]")
        const read = () => actor.hook.evaluate(el => window.liveSocket.owner(el).getHook(el)
          .appliance.conjointRegard.measurement?.tupleship?.reseating_purchase?.acquired)
        await open(conjoint)
        await conjoint.and(page.locator('[data-chart="A"]')).waitFor()
        await open(tuple)
        await tuple.locator('[data-tuple-action="reseating-purchase"]').press("Enter")
        await tuple.locator("[data-tuple-reading]").getByText(/Filed TURN 1/).waitFor()
        const original = await read()
        assert.equal(original.turn, 1)
        assert.equal(original.section.signed_degrees, -original.section.reversed_degrees)
        assert.deepEqual(original.section.receiver.corners, acquired.signed_corners.A)
        await conjoint.locator('[data-conjoint-action="B"]').press("Enter")
        await conjoint.and(page.locator('[data-chart="B"]')).waitFor()
        await tuple.locator('[data-tuple-action="reseating-reciprocal"]').press("Enter")
        await tuple.locator("[data-tuple-reading]").getByText(/Reciprocal Regard of TURN 1/).waitFor()
        const reciprocal = await read()
        assert.deepEqual(reciprocal.budget, original.budget)
        assert.deepEqual(reciprocal.section.receiver.corners, acquired.signed_corners.B)
        assert.deepEqual((await state()).acquired, acquired)
      }
      if (reciprocalGallery) {
        const conjoint = page.locator("#at-rest-conjoint")
        const tuple = conjoint.locator("[data-conjoint-tupleship]")
        const reading = () => actor.hook.evaluate(el => window.liveSocket.owner(el).getHook(el)
          .appliance.conjointRegard.measurement?.tupleship?.reciprocal_gallery)
        await open(conjoint)
        await conjoint.and(page.locator('[data-chart="A"]')).waitFor()
        await conjoint.locator('[data-conjoint-action="B"]').press("Enter")
        await conjoint.and(page.locator('[data-chart="B"]')).waitFor()
        await open(tuple)
        await tuple.locator('[data-tuple-action="reciprocal-B-B"]').press("Enter")
        await tuple.locator("[data-tuple-survey-details]").getByText(/Filed Tail.*Purchasing Angle.*TURN 1/).waitFor()
        const filed = (await reading()).local.filed_tail
        assert.equal(filed.turn, 1)
        assert.equal(filed.locked_bearing, acquired.optical.bearing)
        assert.deepEqual(filed.section.receiver.corners, acquired.signed_corners.B)
        await conjoint.locator('[data-conjoint-action="A"]').press("Enter")
        await conjoint.and(page.locator('[data-chart="A"]')).waitFor()
        const same = (await reading()).local.filed_tail
        assert.deepEqual(same.budget, filed.budget)
        assert.deepEqual(same.section.receiver.corners, acquired.signed_corners.A)
        if (addressTrace) {
          const panel = conjoint.locator("[data-conjoint-tupleship]")
          await panel.locator('[data-tuple-action="authored-addresses"]').press("Enter")
          const retained = await actor.hook.evaluate(el => window.liveSocket.owner(el).getHook(el)
            .appliance.conjointRegard.measurement?.tupleship?.five_seven?.authored?.retained)
          assert.equal(retained.term, same.budget.term)
          assert.equal(retained.turn, 1)
          const selector = panel.locator("[data-tuple-authored-address]")
          assert.equal(await selector.locator("option").count(), acquired.marks.count)
          await selector.selectOption(String(acquired.marks.count))
          await panel.locator("[data-tuple-address-status]").getByText(/Next end/).waitFor()
          await record("reciprocal Regarding")
          trace.at(-1).addressRows = retained.addresses
          await conjoint.locator('[data-conjoint-action="return"]').press("Enter")
          await record("Return")
          await page.reload()
          await page.waitForFunction(() => window.liveSocket?.isConnected() &&
            window.liveSocket.owner(document.querySelector("#at-rest-hook"))?.getHook(document.querySelector("#at-rest-hook"))?.appliance?.context?.restep?.acquired)
          assert.deepEqual((await state()).acquired, acquired)
          await record("reload")
        }
        assert.deepEqual((await state()).acquired, acquired)
      }
      if (galleryHandleOnly && process.env.PSM_CR161_CAGE_RAY === "1") {
        const conjoint = page.locator("#at-rest-conjoint")
        const tuple = conjoint.locator("[data-conjoint-tupleship]")
        const data = () => actor.hook.evaluate(el => window.liveSocket.owner(el).getHook(el)
          .appliance.conjointRegard.measurement?.tupleship?.cage_ray?.road)
        await open(conjoint)
        await conjoint.and(page.locator('[data-chart="A"]')).waitFor()
        await open(tuple)
        await tuple.locator('[data-tuple-action="survey-cage"]').press("Enter")
        await tuple.locator("[data-tuple-survey-details]").getByText(/retained owner-local occurrence, TURN 1/).waitFor()
        const original = await data()
        assert.equal(original.term, a.term)
        assert.deepEqual(original.order, Array.from({length: a.count}, (_, index) => index + 1))
        assert.equal(original.material_debit, null)
        await conjoint.locator('[data-conjoint-action="B"]').press("Enter")
        await conjoint.and(page.locator('[data-chart="B"]')).waitFor()
        await tuple.locator('[data-tuple-action="survey-cage"]').press("Enter")
        await tuple.locator("[data-tuple-survey-details]").getByText(/retained owner-local occurrence, TURN 1/).waitFor()
        const reciprocal = await data()
        for (const field of ["term", "file", "order", "shape", "budget", "material_debit"])
          assert.deepEqual(original[field], reciprocal[field], field)
        assert.deepEqual(reciprocal.geometry.reciprocal, [...reciprocal.geometry.forward].reverse())
        assert.deepEqual((await state()).acquired, acquired)
      }
      return {turn: b.turn, address: acquired.address, signedCorners: acquired.signed_corners,
        basis: acquired.plane.basis, optical: acquired.optical, marks: acquired.marks, ...(addressTrace && {trace})}
    }
    return b
}

const sleeve=[]
async function region(actor,name,expected) {
  const before=await actor.snapshot()
  await actor.open(actor.conditioning)
  const result=await actor.inspect("region","pupil",name,expected ? /Both private directions/ : /No current shared region/)
  assert.equal(!!result,expected)
  await actor.button(actor.control("conditioning-return"))
  assert.deepEqual(await actor.snapshot(),before)
  return result
}

async function offer(actor,name,source) {
  await actor.open(actor.conditioning)
  await actor.read("acquired").check()
  await actor.read("paired").check()
  const prepared=await actor.inspect("preview","pupil",name,/Prepared locally/)
  assert.equal(prepared.derivative.course.order,source.order)
  assert.equal(prepared.derivative.paired,true)
  await actor.button(actor.control("conditioning-offer"))
  await actor.read("status").getByText(/Invitation ready/).waitFor()
  const token=await actor.read("invitation").inputValue()
  await actor.button(actor.control("conditioning-return"))
  return {token,id:prepared.derivative.id}
}

async function receive(actor,name,{token,id},source) {
  await actor.open(actor.conditioning)
  const hailed=await actor.inspect("regard","invitation",token,/Available private Hailing/)
  assert.equal(hailed.derivative,undefined)
  assert.match(hailed.scope,/common EIGHTH/)
  await actor.button(actor.control("conditioning-return"))
  await region(actor,name,false)
  await actor.pathway()
  await actor.part("invitation").fill(token)
  await actor.button(actor.control("pathway-receive"))
  await actor.part("received").getByText(new RegExp(id)).waitFor()
  await actor.open(actor.conditioning)
  assert.equal(await actor.inspect("regard","invitation",token,/Recover the authenticated ROOMING/),null)
  await actor.button(actor.control("conditioning-return"))
  const story=await regard(actor,"B","visit/"+id)
  for(const key of ["order","count","term","road","standing","seventh","signed","turn"]) assert.deepEqual(story[key],source[key],key)
}

try {
  const bFirst = (reciprocalGallery && !addressTrace) || retainedAddresses
  const first = await approach(bFirst ? fixture.pupil : fixture.teacher, layouts[0])
  const second = await approach(bFirst ? fixture.teacher : fixture.pupil, layouts[0])
  const [a, b] = bFirst ? [second, first] : [first, second]
  if (retainedAddresses) {
    const panel = b.page.locator("#at-rest-conjoint")
    const data = () => b.hook.evaluate(el => window.liveSocket.owner(el).getHook(el)
      .appliance.conjointRegard.measurement?.tupleship?.five_seven?.authored?.retained)
    const before = (await b.snapshot()).standing
    await b.open(panel)
    await panel.and(b.page.locator('[data-chart="A"]')).waitFor()
    await panel.locator('[data-conjoint-action="B"]').press("Enter")
    await panel.and(b.page.locator('[data-chart="B"]')).waitFor()
    const tuple = panel.locator("[data-conjoint-tupleship]")
    await b.open(tuple)
    await tuple.locator('[data-tuple-action="authored-addresses"]').press("Enter")
    const addresses = tuple.locator("[data-tuple-authored-address]")
    assert.equal(await addresses.locator("option").count(),17)
    await addresses.selectOption("17")
    await tuple.locator("[data-tuple-address-status]").getByText(/Next end/).waitFor()
    const retained = await data()
    assert.equal(retained.turn, 1)
    assert.equal(retained.reciprocal_debit, 0)
    await panel.locator('[data-conjoint-action="A"]').press("Enter")
    await panel.and(b.page.locator('[data-chart="A"]')).waitFor()
    const reciprocal = await data()
    assert.equal(retained.term, reciprocal.term)
    assert.deepEqual(retained.file, reciprocal.file)
    assert.deepEqual(retained.stringing, reciprocal.stringing)
    assert.deepEqual(retained.chaining, reciprocal.chaining)
    await panel.locator('[data-conjoint-action="return"]').press("Enter")
    await b.page.reload()
    await b.page.waitForFunction(() => window.liveSocket?.isConnected() &&
      window.liveSocket.owner(document.querySelector("#at-rest-hook"))?.getHook(document.querySelector("#at-rest-hook"))?.appliance?.context?.restep?.acquired)
    assert.deepEqual((await b.snapshot()).standing, before)
    assert.deepEqual(errors, [])
    await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({build,retained,reciprocal,reloadExact:true}))
    console.log("Continuing CR-162 · retained 17-address B-first exact Return without advance ·", build)
  } else if (addressTrace) {
    const panel = a.page.locator("#at-rest-conjoint")
    await a.open(panel)
    await panel.and(a.page.locator('[data-chart="A"]')).waitFor()
    const tuple = panel.locator("[data-conjoint-tupleship]")
    await a.open(tuple)
    await tuple.locator('[data-tuple-action="five-seven"]').press("Enter")
    await tuple.locator("[data-tuple-survey-details]").getByText(/Invariant FOR HERE 1.50 and FOR OVER ACROSS 1.50/).waitFor()
    await tuple.locator('[data-tuple-action="authored-addresses"]').press("Enter")
    const addresses = tuple.locator("[data-tuple-authored-address]")
    assert.equal(await addresses.locator("option").count(),31)
    await addresses.selectOption("1")
    await tuple.locator("[data-tuple-address-status]").getByText(/Previous start/).waitFor()
    await addresses.selectOption("31")
    await tuple.locator("[data-tuple-address-status]").getByText(/Next end/).waitFor()
    const cdp = await a.page.context().newCDPSession(a.page)
    try {
      const {nodes} = await cdp.send("Accessibility.getFullAXTree")
      assert.ok(nodes.some(node => node.name?.value === "Authored address"))
      assert.ok(nodes.some(node => node.name?.value?.includes("Address 31. Next end.")))
    } finally {
      await cdp.detach()
    }
    await panel.locator('[data-conjoint-action="return"]').press("Enter")
    const unaffected = (await b.snapshot()).standing
    const result = await furnish(a)
    await b.page.reload()
    await b.page.waitForFunction(() => window.liveSocket?.isConnected() &&
      window.liveSocket.owner(document.querySelector("#at-rest-hook"))?.getHook(document.querySelector("#at-rest-hook"))?.appliance?.context?.standing)
    assert.deepEqual((await b.snapshot()).standing, unaffected)
    assert.deepEqual(errors, [])
    await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({build,result,otherOwnerRemainedAtEnteringStanding:true}))
    console.log("Continuing CR-162 · 31-address before, locked, filed, reciprocal and reload trace ·", build)
  } else if (reciprocalGallery) {
    const panel = b.page.locator("#at-rest-conjoint")
    await b.open(panel)
    await panel.and(b.page.locator('[data-chart="A"]')).waitFor()
    await panel.locator('[data-conjoint-action="B"]').press("Enter")
    await panel.and(b.page.locator('[data-chart="B"]')).waitFor()
    const tuple = panel.locator("[data-conjoint-tupleship]")
    await b.open(tuple)
    await tuple.locator('[data-tuple-action="reciprocal-B-B"]').press("Enter")
    await tuple.locator("[data-tuple-survey-details]").getByText(/Purchasing Angle await/).waitFor()
    await panel.locator('[data-conjoint-action="return"]').press("Enter")
    const untouched = (await a.snapshot()).standing
    const independent = await furnish(b, 10)
    await a.page.reload()
    await a.page.waitForFunction(() => window.liveSocket?.isConnected() &&
      window.liveSocket.owner(document.querySelector("#at-rest-hook"))?.getHook(document.querySelector("#at-rest-hook"))?.appliance?.context?.standing)
    assert.deepEqual((await a.snapshot()).standing, untouched)
    const priorB = (await b.snapshot()).standing
    await a.open(a.page.locator("#at-rest-things"))
    await a.button(a.page.locator("#at-rest-choice-ninth-perch"))
    await a.page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
    const result = await furnish(a)
    assert.deepEqual((await b.snapshot()).standing, priorB)
    assert.notEqual(independent.marks.revision, result.marks.revision)
    assert.notEqual(independent.optical.bearing, result.optical.bearing)
    assert.deepEqual(errors,[])
    await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({build,result,independent}))
    console.log("CR-162 B-first and A later independently authorized forward Road receipts ·", build)
  } else if (isolatedWitness) {
    const other=await b.snapshot()
    const result=await furnish(a)
    await b.page.reload()
    await b.hook.waitFor()
    await b.page.waitForFunction(() => window.liveSocket?.isConnected() &&
      window.liveSocket.owner(document.querySelector("#at-rest-hook"))?.getHook(document.querySelector("#at-rest-hook"))?.appliance?.context?.standing)
    assert.deepEqual((await b.snapshot()).standing,other.standing)
    if (galleryHandleOnly) {
      await b.open(b.page.locator("#at-rest-things"))
      await b.button(b.page.locator("#at-rest-choice-ninth-perch"))
      await b.page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
      const conjoint = b.page.locator("#at-rest-conjoint")
      await b.open(conjoint)
      await conjoint.and(b.page.locator('[data-chart="A"]')).waitFor()
      await conjoint.locator('[data-conjoint-action="B"]').press("Enter")
      await conjoint.and(b.page.locator('[data-chart="B"]')).waitFor()
      const tuple = conjoint.locator("[data-conjoint-tupleship]")
      await b.open(tuple)
      await tuple.locator('[data-tuple-action="survey-out"]').press("Enter")
      await tuple.locator("[data-tuple-reading]").getByText(/From HERE toward the surveyed Door/).waitFor()
      await conjoint.locator('[data-conjoint-action="return"]').press("Enter")
      const beforeA = await a.snapshot()
      const independent = await furnish(b)
      assert.equal(independent.turn, 1)
      assert.notEqual(independent.marks.revision, result.marks.revision)
      assert.deepEqual((await a.snapshot()).standing, beforeA.standing)
      assert.deepEqual(errors,[])
      await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({build,result,independent}))
      console.log("CR-161 separate authorized originating receipts, with B-first Regard for the second owner ·", build)
    } else {
      assert.deepEqual(errors,[])
      await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({build,result}))
      console.log(reseatingOnly ? "CR-160 one synthetic RE-STEP and exact reciprocal Purchase ·" : ninthCrossingOnly ?
        "CR-159 NINTH one synthetic RE-STEP, exact signed Square and reciprocal Return ·" :
        "CR-158 AKIMBO one synthetic RE-STEP, exact signed Square and reciprocal Return ·", build)
    }
  } else {
    const resume=process.env.PSM_RESUME
    const first=resume ? await regard(a,"B") : await furnish(a)
    const second=resume ? await regard(b,"B") : await furnish(b)
    assert.notEqual(first.term,second.term)
    if(!resume) {
      await region(a,fixture.pupil,false)
      const withdrawn=await offer(a,fixture.pupil,first)
      await a.pathway()
      await a.part("invitation").fill(withdrawn.token)
      await a.button(a.control("pathway-revoke"))
      await a.part("status").getByText(/offer is withdrawn/).waitFor()
      await b.open(b.conditioning)
      assert.equal(await b.inspect("regard","invitation",withdrawn.token,/Recover the authenticated ROOMING/),null)
      await b.button(b.control("conditioning-return"))
      const ab=await offer(a,fixture.pupil,first)
      await a.open(a.conditioning)
      assert.equal(await a.inspect("regard","invitation",ab.token,/Recover the authenticated ROOMING/),null)
      await a.button(a.control("conditioning-return"))
      await receive(b,fixture.teacher,ab,first)
      await region(a,fixture.pupil,false)
      await region(b,fixture.teacher,false)
      const ba=await offer(b,fixture.teacher,second)
      await receive(a,fixture.pupil,ba,second)
    }
    for(const wrong of [{purpose:"situation-pathway"},{pupil:fixture.teacher}]) {
      const refused=await a.hook.evaluate((el,data)=>new Promise(resolve=>{
        const app=window.liveSocket.owner(el).getHook(el).appliance
        app.sendPreference("at-rest-situation-pathway",{source:app.context.selected.source,
          action:"region",...data},resolve)
      }),{purpose:"paired-eighth",pupil:fixture.pupil,...wrong})
      assert.ok(refused.refusal)
    }
    const here=await region(a,fixture.pupil,true)
    const there=await region(b,fixture.teacher,true)
    assert.equal(here.outward,there.inward)
    assert.equal(here.inward,there.outward)
    assert.ok(here.region.eye.passage.area>0)
    assert.ok(Math.abs(here.region.eye.passage.area-there.region.eye.passage.area)<1e-9)
    assert.equal(here.region.light.passage,null)
    assert.deepEqual(errors,[])
    const area=office=>({perch:office.perch?.area ?? null,passage:office.passage?.area ?? null})
    await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({build,sleeve,eye:area(here.region.eye),light:area(here.region.light)}))
  }
} finally {await browser.close()}
