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
  if (input === "keyboard") await page.setViewportSize({width:1280,height:920})
  const profilePanel = page.locator(".phx-connected #steward-profile")
  await profilePanel.waitFor()
  await open(profilePanel)
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(profile)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([page.waitForNavigation({waitUntil:"domcontentloaded"}),
    form.locator('[name="profile[action]"][value="return"]').click()])
  await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
  if (input === "keyboard") await page.setViewportSize({width,height})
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
  return {field,act,enter,leave,control,send,page,context,part,snapshot,hook,button,open}
}

const empty=/No particular/
const area=/native square units/
const refused=/unavailable/
const issued=/Private Hailing available/
const preview=/Only these particulars/
const resume=!!process.env.PSM_RESUME
const retained=process.env.PSM_CR115_PRIVATE
const evidence={build,resume,layouts:[]}
async function arcRead(actor) {
  const panel = actor.page.locator("#at-rest-rooming-fashion")
  const scope = panel.locator("[data-rooming-fashion-scope]")
  const before = await actor.snapshot()
  await actor.open(panel)
  await actor.open(scope.locator(".."))
  await scope.getByText(/Source bearing .* reciprocal/).waitFor()
  const readings = await actor.hook.evaluate(el =>
    window.liveSocket.owner(el).getHook(el).appliance.roomingFashion.reading.projectioning.reservedZeros)
  assert.deepEqual(readings.head.conditioning, readings.tail.conditioning)
  assert.equal(readings.head.conditioning.phase, "AT REST")
  assert.notEqual(readings.head.identity, readings.tail.identity)
  assert.deepEqual(readings.head.arcPinning, {office:"Reference Arc PINNING", mounted:null})
  assert.deepEqual(readings.tail.arcPinning, {office:"Traversaling Arc PINNING", mounted:null})
  for (const {arc, directions} of Object.values(readings)) {
    assert.equal(arc.fittedLocality,null)
    for (const row of Object.values(directions.charts)) {
      assert.deepEqual(row.forward.from,row.reciprocal.toward)
      assert.deepEqual(row.forward.toward,row.reciprocal.from)
      assert.ok(Math.abs(Math.abs(row.forward.signedBearing-row.reciprocal.signedBearing)-180)<1e-9)
      assert.ok(row.inverseResidual<1e-9)
    }
  }
  await actor.button(panel.locator('[data-rooming-fashion="return"]'))
  assert.deepEqual(await actor.snapshot(),before)
  return readings
}
async function undertaking(actor,existing) {
  const {part,control,button,page}=actor
  const click=async key=>button(control(key))
  await click("ask")
  await part("status").getByText(/through U13/).waitFor()
  await click("yes")
  await part("controls").waitFor()
  await button(page.getByText("Continue the File-backed undertaking",{exact:true}))
  await click("undertaking-start")
  await part("undertaking-result").getByText(/My independent signed TWO/).waitFor()
  const excerpt=part("undertaking-excerpt")
  if(!existing) {
    assert.match(await excerpt.textContent(),/No NEXT/)
    await part("undertaking-first").fill("4")
    await part("undertaking-count").fill("11")
    await click("undertaking-elect")
  }
  await excerpt.getByText(/NEXT · marks 4–14 · independent/).waitFor()
  await click("undertaking-next")
  await part("undertaking-result").getByText(/Correspondencing/).waitFor()
  await click("undertaking-cancel")
  assert.equal(await excerpt.textContent(),"")
  await click("return")
}
async function tone(actor,existing) {
  const {button,page,open,hook}=actor
  const el=id=>page.locator("#at-rest-"+id)
  const arch=(name,value)=>el("architecture").locator('[data-architecture="'+name+'"]'+
    (value?'[data-value="'+value+'"]':'')).filter({visible:true})
  await open(el("architecture"))
  await button(arch("open","framing"))
  await button(arch("framing-panel","on-on"))
  await button(el("on-on-ahead"))
  await el("on-on-sound").and(page.locator(":enabled")).waitFor()
  const out=el("on-on-sound-reading")
  if (!existing) {
    const previous=await hook.evaluate(el=>window.liveSocket.owner(el).getHook(el).appliance.onOnTone.guard)
    await el("on-on-hz").fill("80")
    await el("on-on-level").fill("0")
    await button(el("on-on-tone"))
    await out.getByText(/Tone saved/).waitFor()
    await button(el("on-on-sound"))
    await out.getByText(/No comparison within/).waitFor()
    const stale=await hook.evaluate((el,guard)=>new Promise(resolve=>{
      const app=window.liveSocket.owner(el).getHook(el).appliance
      app.sendPreference("at-rest-on-on",{operation:"tone",token:app.onOnToken,guard,hz:770,level:2},resolve)
    }),previous)
    assert.ok(stale.refusal)
    await el("on-on-hz").fill("360")
    await el("on-on-level").fill("4")
    await button(el("on-on-tone"))
    await out.getByText(/Tone saved/).waitFor()
    assert.match(await out.textContent(),/Tone saved/)
  }
  assert.equal(await el("on-on-hz").inputValue(),"360")
  assert.equal(await el("on-on-level").inputValue(),"4")
  await button(el("on-on-sound"))
  await out.getByText(/360 → .*SOUNDING is off/).waitFor()
  const direct=await out.textContent()
  await button(el("on-on-reciprocal"))
  await page.waitForFunction(()=> {
    const el=document.querySelector("#at-rest-hook")
    const app=window.liveSocket.owner(el).getHook(el).appliance
    return !app.onOnRequest && app.architecture.onOn.side==="B"
  })
  await button(el("on-on-sound"))
  await out.getByText(/360 → .*SOUNDING is off/).waitFor()
  assert.equal(await out.textContent(),direct)
  await button(el("on-on-return"))
  await el("on-on-sound").and(page.locator(":disabled")).waitFor()
  await button(arch("return"))
  return direct
}
try {
  const earlier=resume?JSON.parse(await readFile(retained,"utf8")):null
  for (const layout of (resume?[layouts[2]]:layouts)) {
    const a=await approach(fixture.teacher,layout)
    const b=await approach(fixture.visitor,layout)
    const first=!resume && layout===layouts[0]
    const last=layout===layouts[2]
    const before=await a.snapshot(),landing=await b.snapshot()
    const arcs={A:await arcRead(a),B:await arcRead(b)}
    for (const key of ["head","tail"]) assert.notEqual(arcs.A[key].identity,arcs.B[key].identity)
    await undertaking(b,!first)
    const comparison=await tone(b,!first)
    await a.enter()
    await b.enter()
    await b.field("kind").selectOption("saved")
    const ownSelection = await b.act("own", /No particular|Looking continues/)
    if(!ownSelection.selected) {
      await b.field("start").fill("1")
      await b.field("count").fill("5")
      await b.act("fashion", /Looking continues/)
    }
    const current=await a.act("own",/No particular|native square units/)
    if(!current.selected) {
      await a.field("start").fill("3")
      await a.field("count").fill("8")
      await a.act("fashion",area)
    }
    const issue=async()=>{
      await a.field("pupil").fill(fixture.visitor)
      await a.field("section").check()
      await a.act("prepare",preview)
      await a.act("hail",issued)
      return a.field("invitation").inputValue()
    }
    const check=async (response,received)=>{
      await a.leave()
      await a.enter()
      const own=await a.act("own",area)
      const slots=own.inquiry.particular.outgoing
      assert.equal(slots.length,1)
      assert.equal(await a.field("invitation").inputValue(),"")
      assert.equal(slots[0].response,response)
      assert.equal(slots[0].received,received)
      const live=await a.act("recover",/Current private Hailing/)
      assert.deepEqual(live.metadata.extent,[3,10])
      assert.equal(live.outcome,response)
      assert.equal(live.term,own.inquiry.term)
      assert.equal(live.hailingReceived,received)
      assert.equal(Object.hasOwn(live,"comparison"),false)
      if(received) {
        assert.equal(live.observation.turn,1)
        assert.equal(live.observation.chart,"A")
        assert.match(await a.field("status").textContent(),/NINTH Observationing Harbor/)
      } else assert.equal(live.observation,null)
      assert.equal(live.outgoing.reference,slots[0].reference)
      assert.ok(!/invitation|recipient|nonce|owner/.test(JSON.stringify(live)))
      return slots[0].reference
    }
    let invitation
    if(!resume) {
      const firstIssue=await issue()
      const old=await check("unreturned",false)
      await b.field("invitation").fill(firstIssue)
      const review=await b.act("metadata",/Private Regard/)
      assert.deepEqual(review.comparison.own.extent,[1,5])
      assert.deepEqual(review.comparison.offered.extent,[3,10])
      assert.equal(review.comparison.same_text,false)
      assert.equal(Object.hasOwn(review.comparison.own,"particular"),false)
      assert.match(await b.field("choice").textContent(),/Literal comparison.*different text/)
      await b.act("declined",/declined/)
      await check("declined",false)
      invitation=await issue()
      assert.ok((await a.send({action:"outcome",outgoing:old})).refusal)
      const ref=await check("unreturned",false)
      assert.notEqual(ref,old)
      for (const data of [{action:"outcome"},{action:"withdraw"},{action:"metadata"}])
        assert.ok((await b.send({...data,outgoing:ref})).refusal)
      assert.ok((await a.send({action:"outcome",outgoing:ref,holding:"other"})).refusal)
      await b.field("invitation").fill(invitation)
      await b.act("metadata",/Private Regard/)
      assert.match(await b.field("choice").textContent(),
        /Traversaling Furnishing · independent prepared TWO · Hailing awaiting election/)
      assert.match(await b.field("choice").textContent(),/B material acquisition and Tail PINNING held/)
      await b.act("receive-hailing",/Receipt of Hailing/)
      assert.equal(await check("unreturned",true),ref)
      if(last) await writeFile(retained,JSON.stringify({invitation,ref}),{mode:0o600})
    } else {
      invitation=earlier.invitation
      assert.equal(await check("unreturned",true),earlier.ref)
      await b.field("invitation").fill(invitation)
      await b.act("metadata",/Receipt of Hailing/)
    }
    const receipt=JSON.parse(await b.field("result").textContent())
    const panel=await b.field("comparison").textContent()
    assert.match(panel,/Same A in chart B/)
    assert.match(panel,/B · own preparation/)
    assert.match(panel,/Visiting YT TOWARD YT.*Directed bearing unavailable/)
    assert.match(panel,/no microphone, camera or live session/)
    const {issuing,receiving,issuing_in_b}=receipt
    const bar = receipt.reference_bar
    assert.match(panel,/TWELVE Reference Bar.*junction and support held/)
    assert.deepEqual([bar.proposal.here_extent, bar.proposal.over_across_extent, bar.proposal.conjoint_extent], [6,6,12])
    assert.equal(bar.proposal.junction,null)
    assert.equal(bar.proposal.mounted,null)
    assert.ok(Math.abs(bar.reference.chord-6)<1e-9)
    assert.equal(bar.reference.independent_partial_sources,null)
    assert.notEqual(bar.here.provenance,bar.over_across.provenance)
    assert.deepEqual([bar.here.turn,bar.over_across.turn],[issuing.turn,0])
    assert.deepEqual(bar.here.screen.corners,issuing.screen)
    assert.deepEqual(bar.over_across.screen.corners,receiving.screen)
    assert.notDeepEqual(bar.over_across.screen.corners,issuing.screen)
    assert.ok(bar.center_relation.chord<1e-9)
    assert.ok(bar.center_relation.inverse_residual<1e-9)
    assert.equal(bar.center_relation.direction,null)
    assert.equal(bar.center_relation.bodily_180_degrees,null)
    assert.ok(Math.abs(bar.here.near.diagonal_extent-Math.sqrt(4.25))<1e-9)
    assert.ok(Math.abs(bar.here.near.unit_corner_comparison.extent-Math.SQRT2)<1e-9)
    assert.equal(bar.here.near.unit_corner_comparison.finite.inside,true)
    assert.equal(bar.here.near.unit_corner_comparison.corner_control.inside,false)
    assert.equal(bar.here.near.eye_to_other_center.inside,false)
    assert.equal(bar.over_across.screen.eye_to_other_center.inside,true)
    assert.ok(Math.abs(bar.over_across.screen.eye_to_other_center.parameter-1)<1e-9)
    assert.notDeepEqual(bar.here.near.center,bar.here.physical_monitor_stock.center)
    assert.notDeepEqual(bar.here.gallery.center,bar.here.gallery.left_midpoint)
    assert.deepEqual(bar.here.rays,issuing.rays)
    assert.deepEqual(bar.over_across.rays,receiving.rays)
    const incidence = receipt.reference_incidence
    assert.equal(incidence.filed_reference.turn,1)
    assert.match(incidence.filed_reference.source,/J05 toward \/ J06 from and toward/)
    assert.equal(incidence.filed_reference.literal_near.source,"twentieth-c-relationings.json#/paths/c-pane-near")
    assert.equal(incidence.filed_reference.monitor_stock.source,"Computatorium.native_world/0#/stock/cb:monitor")
    assert.equal(incidence.owner_local.B.turn,0)
    assert.deepEqual(incidence.owner_local.B.seventh.corners,receiving.section)
    assert.equal(incidence.owner_local.B.phase.office,"prepared")
    assert.equal(incidence.mounted_seventh,null)
    const departure = receipt.pretending_departure
    assert.equal(departure.actual_finite_passage, false)
    assert.equal(departure.measured_out_by, null)
    assert.deepEqual(departure.depth_interval, [2, 10])
    assert.ok(Math.abs(departure.original_early_gap - .05394948716770464) < 1e-9)
    assert.ok(Math.abs(departure.detached_early_gap - .02685136009693756) < 1e-9)
    const opticalApproach = receipt.optical_approach
    assert.deepEqual(opticalApproach.order, ["furnishing Ray", "approaching Ray", "approaching Light"])
    assert.deepEqual(opticalApproach.furnishing.ray, issuing.rays.eye)
    assert.deepEqual(opticalApproach.furnishing.light, issuing.rays.light)
    assert.deepEqual(opticalApproach.approaching.ray, receiving.rays.eye)
    assert.deepEqual(opticalApproach.approaching.light, receiving.rays.light)
    assert.notEqual(opticalApproach.furnishing.provenance, opticalApproach.approaching.provenance)
    assert.deepEqual([opticalApproach.furnishing.turn, opticalApproach.approaching.turn], [1, 0])
    assert.equal(opticalApproach.approaching.phase.office, "prepared")
    assert.ok(opticalApproach.furnished_ray_in_approaching_chart.inverse_residual < 1e-9)
    assert.equal(opticalApproach.finite_following.common_forward_point, null)
    assert.deepEqual(opticalApproach.finite_following.screen, receiving.screen)
    assert.equal(receipt.projected_hailing.registration, receipt.registration)
    assert.equal(receipt.projected_hailing.toward.regarding_from, "own TWO")
    assert.equal(opticalApproach.approaching.ray_interface.forward_hit, false)
    assert.equal(opticalApproach.approaching.light_interface.forward_hit, false)
    const eighth = incidence.eighth_turn
    assert.equal(eighth.appointed_turn_degrees,45)
    assert.deepEqual(eighth.comparison_axis,[0,0,-1])
    assert.equal(eighth.split.boundary,2)
    assert.ok(Math.abs(eighth.split.trial-.02685136009693756)<1e-9)
    assert.ok(Math.abs(eighth.split.each_unsigned_magnitude-.00006169174345738)<1e-9)
    assert.equal(eighth.split.signed_arc_conversion,null)
    const sacral = eighth.trials.sacral
    assert.deepEqual(sacral.traces.map(row=>row.hit.inside),[false,true,true,false])
    assert.ok(sacral.depths.every(depth=>depth<2))
    assert.ok(!sacral.through_selected_span && !sacral.forward_light_on_trial)
    assert.ok(!eighth.trials["sacral-opposite"].traces.some(row=>row.hit.inside))
    for(const trial of Object.values(eighth.trials)) assert.ok(trial.inverse_residual<1e-9)
    assert.equal(incidence.receiving_cloth.trials.length,2)
    for(const trial of incidence.receiving_cloth.trials) {
      assert.equal(trial.prepared_elevation,45)
      assert.ok(Math.abs(trial.appointed_seventh_elevation-35.264389683)<1e-9)
      assert.ok(trial.inverse_residual<1e-9)
      assert.equal(trial.loaded_deformation,null)
      assert.equal(trial.comparison.traces.length,4)
    }
    const distance=(a,b)=>Math.hypot(...a.map((x,i)=>x-b[i]))
    const across=([x,y,z])=>[x+3,z+5.02,.4-y]
    assert.match(panel,/Nearest perpendicular gap 0\.017423593/)
    assert.match(panel,/-50\.986759909°/)
    assert.ok(Math.abs(receiving.perpendicular-.017423593)<1e-9)
    assert.ok(Math.abs(receipt.receiving_gap.distance-.053949487)<1e-9)
    assert.ok(receipt.frame_comparison.residual<1e-9)
    assert.deepEqual(receipt.optical_course.order,["A.Eye","A.Light","B.Light","B.Eye"])
    assert.equal(receipt.optical_course.same_forward_address,false)
    assert.match(panel,/no common forward Light address/)
    assert.match(panel,/No acquired Tail/)
    assert.ok(distance(across(issuing.acquired_tail),receipt.issuing_tail_in_b)<1e-9)
    assert.equal(receiving.acquired_tail,null)
    assert.equal(receipt.standing.readiness.turn,0)
    assert.equal(receipt.standing.readiness.office,"Traversaling Furnishing")
    assert.deepEqual(receipt.standing.furnished,{office:"Furnishing Traversaling",turn:1,hailing:"received"})
    assert.deepEqual(receipt.standing.acquisition,{standing:"held",turn:null,tail_pinning:null})
    assert.equal(receipt.finite_receiving.common_forward_light,false)
    assert.equal(receipt.wharf_receiving.office, "RE-STEPPING")
    assert.equal(receipt.wharf_receiving.invitation, "RE-SOUNDING")
    assert.equal(receipt.wharf_receiving.offered_return, "HAILING")
    assert.match(panel, /common receiving office for the ENCOUNTERINGMENTING Wharf/)
    assert.equal(receipt.finite_receiving.through_selected_span,false)
    assert.equal(receipt.finite_receiving.mounted_width,null)
    assert.match(panel,/B material acquisition and Tail PINNING held/)
    const {shared_boundary:boundary,offered_endpoints:endpoints}=receipt.correspondence
    assert.equal(endpoints.length,8)
    assert.ok([...boundary,...endpoints].every(p=>p.forward_residual<1e-9 && p.reverse_residual<1e-9))
    assert.ok(endpoints.some(p=>distance(p.issuing,p.receiving)>1e-9))
    assert.ok(distance(receipt.issuing_tail_in_b,receiving.seams.groundward)>1)
    for(const {seams} of [issuing,receiving]) {
      const {eye, light}=seams.readings
      assert.ok(seams.door.startsWith("ROOMING/"))
      assert.equal(seams.ninth_clearance.faces.length,2)
      assert.equal(seams.sail_cloth.stock.purchases.length,4)
      assert.equal(seams.sail_cloth.regarding_from_ninth.corners.length,4)
      assert.notDeepEqual(seams.sail_cloth.stock.purchases,seams.sail_cloth.regarding_from_ninth.corners)
      assert.equal(seams.sail_cloth.reciprocal_mount,null)
      assert.equal(seams.near_aperture.source,"twentieth-c-relationings.json#/paths/c-pane-near")
      assert.equal(seams.near_aperture.hits.eye.inside,false)
      assert.equal(seams.near_aperture.hits.light.inside,false)
      assert.ok(Math.abs(seams.near_aperture.hits.light.parameter+.0374437215)<1e-9)
      assert.equal(seams.archways.incoming.direction,"XT TOWARD YT TOWARD OVER ACROSS THERE")
      assert.equal(seams.archways.outgoing.direction,"YT TOWARD YT TOWARD HERE")
      assert.notDeepEqual(eye.origin,light.origin)
      assert.ok(eye.inverse_residual<1e-9 && light.inverse_residual<1e-9)
      assert.equal(light.through_ninth_clearance,false)
      assert.equal(seams.table_degrees,0)
      assert.ok(eye.four.forward && eye.four.t===2)
      assert.ok(light.four.departure && !light.four.forward && !light.two.inside)
      assert.ok(light.rear.forward && Math.abs(light.rear.t-.132154311)<1e-9)
      assert.ok(!light.interface.forward_hit && Math.abs(light.interface.distance-2.498750747)<1e-9)
    }
    assert.equal(issuing.turn,1)
    assert.equal(receiving.turn,0)
    assert.equal(receipt.mounted,null)
    for(const side of [issuing,receiving]) {
      assert.ok(side.traces.every(t=>t.position==="beyond" && t.hit.parameter<0))
      assert.notDeepEqual(side.rays.eye.origin,side.rays.light.origin)
    }
    for(const cut of [issuing.incidence,issuing_in_b,receiving.incidence]) {
      assert.ok(Math.abs(cut.length-4)<1e-9)
      assert.ok(distance(cut.purchase.hit,cut.center)<1e-9)
      assert.equal(cut.purchase.area,0)
      assert.ok(Math.abs(cut.purchase.parameter-.5)<1e-9)
      assert.equal(cut.supported_pivot,null)
    }
    for(const [i,end] of issuing.incidence.ends.entries()) {
      assert.ok(distance(across(end),issuing_in_b.ends[i])<1e-9)
      assert.ok(distance(issuing_in_b.ends[i],receiving.incidence.ends[i])>1)
    }
    if(!last || resume) {
      if(!resume) {
        await b.field("invitation").fill(invitation)
        await b.act("metadata",/Receipt of Hailing/)
      }
      await b.act("returned",/returned/)
      const ref=await check("returned",true)
      await a.act("revoke",/withdrawn/)
      assert.ok((await a.send({action:"outcome",outgoing:ref})).refusal)
      assert.ok((await b.send({action:"metadata",invitation})).refusal)
      if(resume) await a.act("end",empty)
    }
    await b.field("kind").selectOption("saved")
    const ownB=await b.act("own",/Looking continues/)
    assert.equal(ownB.inquiry.received_here,0)
    await a.leave()
    await b.leave()
    assert.deepEqual(await a.snapshot(),before)
    assert.deepEqual(await b.snapshot(),landing)
    assert.deepEqual(errors,[])
    evidence.layouts.push({layout,comparison,arcs,cloth:{A:issuing.seams.sail_cloth,B:receiving.seams.sail_cloth},referenceIncidence:incidence,exactReturn:true,turns:[before.standing.turn,landing.standing.turn],noMaterial:true,
      standing:receipt.standing,finiteReceiving:receipt.finite_receiving,boundaryCorrespondence:receipt.correspondence,
      order:receipt.optical_course, opticalApproach, departure, referenceBar:bar, tail:issuing.acquired_tail, sameTailInB:receipt.issuing_tail_in_b,
      bGroundward:receiving.seams.groundward, bAcquisition:receiving.acquired_tail,
      perpendicular:receiving.perpendicular,depth:receipt.receiving_gap.distance,frames:receipt.frame_comparison,
      incidence:issuing.incidence,reciprocal:issuing_in_b,independent:receiving.incidence,explicitNext:true,declineAndReplace:!resume,receivedUnreturned:true,returnedAndWithdrawn:!last||resume})
    await a.context.close()
    await b.context.close()
    console.log("Completed",layout)
  }
  await writeFile(process.env.PSM_EVIDENCE,JSON.stringify(evidence))
} finally {await browser.close()}
