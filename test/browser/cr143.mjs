import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"
import {fitmentTreadmillStep} from "../../assets/js/elementary_opening_fitment.js"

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
  assert.equal(original.line,undefined)
  await open(card("line"))
  await click("follow")
  await card("renewal").waitFor()
  if (turn) {
    await page.waitForFunction(expected => {
      const packet = JSON.parse(document.querySelector("[data-ninth-course]").dataset.reading || "null")
      return packet?.line?.material?.confirmed?.turn === expected
    }, turn)
  }
  const {line,...unchanged}=await at("A")
  assert.deepEqual(unchanged,original)
  assert.equal(line.stations.length,17)
  assert.equal(line.next,null)
  assert.equal(line.toward.id,original.card)
  assert.equal(line.reciprocal.id,original.native_return_to)
  assert.equal(line.station,null)
  const sourceLine=line.source_line
  if(turn===0) assert.equal(sourceLine,null)
  else {
    assert.equal(sourceLine.segmentationings.count,10)
    assert.deepEqual([sourceLine.segmentationings.first,sourceLine.segmentationings.last],[0,9])
    assert.equal(sourceLine.turn,turn)
    assert.equal(sourceLine.exact_return.turn,turn)
    assert.equal(sourceLine.exact_return.registration,sourceLine.registration)
    assert.ok(sourceLine.inverse_residual<1e-9)
    assert.deepEqual(sourceLine.returned.a,sourceLine.native)
  }
  assert.deepEqual(line.preparation.trials.map(t=>[t.station,t.awake,t.acquired,t.support]),
    [[12,false,false,null],[24,false,false,null]])
  if (turn === 2) {
    const conjoint = page.locator("#at-rest-conjoint")
    await open(conjoint)
    await page.waitForFunction(() => {
      const hook = document.querySelector("#at-rest-hook")
      return window.liveSocket.owner(hook).getHook(hook).appliance.conjointRegard?.token
    })
    const loading = await page.evaluate(() => new Promise(resolve => {
      const hook = document.querySelector("#at-rest-hook")
      const app = window.liveSocket.owner(hook).getHook(hook).appliance
      const regard = app.conjointRegard
      app.sendPreference("at-rest-conjoint", {
        action:"inscriptioning", token:regard.token, source:app.context.selected.source,
        revision:app.root.dataset.build
      }, resolve)
    }))
    assert.equal(loading.refusal,"Recover the same signed NINTH and originating File first.")
    assert.equal(loading.native_loading,undefined)
  }
  const confirmed=line.material.confirmed
  assert.equal(line.material.staged,null)
  if(turn){
    assert.equal(confirmed.turn,turn)
    const cob=confirmed.cob
    assert.equal(cob.turn,turn)
    // This issuer opens a fresh aperture while retaining the first Buttoning.
    assert.equal(cob.opening,turn)
    assert.equal(cob.opening,confirmed.tunnel)
    assert.equal(confirmed.fifth.phase,"confirmed")
    assert.equal(confirmed.fifth.purchase.opening,turn)
    assert.equal(confirmed.fifth.purchase.fifthPoint,null)
    assert.deepEqual(confirmed.fifth.purchase.four,confirmed.receiver.corners)
    assert.deepEqual(confirmed.fifth.pinning,confirmed.tail.pin)
    assert.deepEqual(confirmed.fifth.tail,confirmed.tail.current.tail)
    assert.equal(cob.phase.office,"new-aperture")
    assert.deepEqual(cob.phase,confirmed.phase)
    assert.deepEqual(cob.reference,confirmed.receiver.corners)
    const lineage=cob.first_xt_lineage
    assert.ok(lineage.seat_occasion < lineage.confirmation)
    assert.ok(lineage.confirmation < lineage.receiver_occasion)
    assert.equal(lineage.receiver_occasion,confirmed.receipt.occasion)
    assert.deepEqual(lineage.receiver_corners,confirmed.receiver.corners)
    assert.ok(lineage.receiver_inverse < 1e-9)
    assert.equal(lineage.fold,null)
    assert.deepEqual(cob.pin,confirmed.tail.pin)
    assert.deepEqual(cob.tail,confirmed.tail.current.tail)
    assert.equal(cob.release,null)
    assert.equal(cob.following.debit,null)
    assert.ok(cob.inverse < 1e-9)
    assert.equal(confirmed.opening,1)
    assert.equal(confirmed.tunnel,turn)
    assert.deepEqual(confirmed.receiver.corners,before.receipt.plane.corners)
    assert.deepEqual(confirmed.phase,before.receipt.seventh_phase)
    assert.equal(confirmed.sixth.length,4)
    assert.equal(confirmed.bodily.hip_update,null)
    assert.equal(confirmed.independent_cup,null)
    assert.equal(confirmed.letter_phase,null)
    assert.equal(confirmed.receipt.toward,line.from.id)
    if(turn===1) {
      assert.equal(confirmed.receipt.approach.toward,line.from.id)
      assert.match(confirmed.receipt.approach.from,/here\/8$/)
    } else {
      assert.equal(confirmed.receipt.approach,null)
      assert.deepEqual(confirmed.tail.previous.tail,confirmed.tail.pin)
    }
  } else assert.equal(confirmed,null)
  await click("zero")
  assert.match(await card("recurrence").innerText(),/360°.*angular ZERO.*Gallery 0.*shared boundary/)
  await card("winding").press("ArrowRight")
  assert.match(await card("recurrence").innerText(),/Station 9 .*FOR Projectioning.*both Tuple Ships/)
  await card("winding").press("End")
  assert.match(await card("recurrence").innerText(),/720°.*rise in A \+2/)
  assert.deepEqual(await snapshot(),before)
  await click("back")
  const eight=await at("A")
  assert.equal(eight.ordinal,8)
  assert.deepEqual(eight.line.next,line.toward)
  assert.equal(eight.line.material,undefined)
  assert.equal(await card("confirmation").textContent(),"")
  await click("next")
  assert.deepEqual((await at("A")).line,line)
  await click("reciprocal")
  const b=(await at("B")).line
  assert.deepEqual(b.toward,line.reciprocal)
  assert.equal(b.stations[16].gallery,null)
  assert.equal(b.stations[8].office,"boundary")
  assert.equal(b.stations[9].office,"projection-both")
  assert.equal(b.material.staged,null)
  if(turn) {
    assert.deepEqual(b.material.confirmed.receipt,confirmed.receipt)
    assert.notDeepEqual(b.material.confirmed.receiver,confirmed.receiver)
    const fifthB=b.material.confirmed.fifth
    assert.deepEqual(fifthB.from_head,confirmed.fifth.from_head)
    assert.deepEqual(fifthB.purchase.four,b.material.confirmed.receiver.corners)
    assert.deepEqual(fifthB.purchase.xtTowardYt,b.material.confirmed.cob.xt_toward_yt)
    assert.deepEqual(fifthB.purchase.ytTowardYt,b.material.confirmed.cob.yt_toward_yt)
    const other=b.material.confirmed.cob
    assert.equal(other.following.chart,"B")
    assert.equal(other.turn,turn)
    assert.notDeepEqual(other.seventh,confirmed.cob.seventh)
    assert.equal(other.first_xt_lineage.receiver_occasion,confirmed.receipt.occasion)
    assert.deepEqual(other.first_xt_lineage.receiver_corners,b.material.confirmed.receiver.corners)
    assert.deepEqual(other.first_xt_lineage.first_address,confirmed.cob.first_xt_lineage.first_address)
    assert.notDeepEqual(other.first_xt_lineage.first_xt,confirmed.cob.first_xt_lineage.first_xt)
    assert.ok(other.inverse < 1e-9)
  } else assert.equal(b.material.confirmed,null)
  await click("reciprocal")
  assert.deepEqual((await at("A")).line,line)
  await click("unfollow")
  assert.deepEqual(await at("A"),original)
  assert.equal(await card("confirmation").textContent(),"")
  await click("return")
  await page.waitForFunction(view=>document.querySelector("#at-rest-aperture").dataset.view===view,before.view)
  assert.deepEqual(await snapshot(),before)
  if (turn === 2) {
    await open(page.locator("#at-rest-things"))
    await button(page.locator("#at-rest-choice-pointingable"))
    await page.locator('#at-rest-aperture[data-selected="pointingable"]').waitFor()
    const tamping = page.locator("#at-rest-tamping")
    const control = name => button(tamping.locator(`[data-tamping="${name}"]`))
    const reading = async (position, chart) => {
      await page.waitForFunction(({position,chart}) => {
        const panel = document.querySelector("#at-rest-tamping")
        const text = document.querySelector("#at-rest-tamping-measures")?.textContent
        return panel?.dataset.position === position && panel.dataset.chart === chart && text &&
          JSON.parse(text).material_section?.turn === 2
      }, {position,chart})
      return JSON.parse(await page.locator("#at-rest-tamping-measures").textContent())
    }
    await open(tamping)
    await control("elect")
    const square = await reading("square","A")
    const signed = square.material_section
    assert.deepEqual(signed.ordered_four,confirmed.receiver.corners)
    assert.equal(signed.fifth_point,null)
    assert.equal(signed.issued_cut,null)
    assert.equal(signed.second_yt_contact,null)
    const assembly=signed.seventh_assembly
    assert.equal(assembly.material.turn,signed.turn)
    assert.equal(assembly.road.registration,before.receipt.reservation.registration)
    assert.deepEqual(assembly.second_yt_reference,signed.second_yt_reference)
    assert.ok(Object.values(assembly.issued).every(value=>value===null))
    assert.deepEqual(square.independent_camera.camera,[6,6,-2])
    assert.ok(signed.ninth.centered_incidence.inside)
    assert.ok(signed.ninth.normal_residual > 0)
    const table = signed.table_projection
    assert.deepEqual(table.from,[6,3,-2])
    assert.deepEqual(table.bodily.chord,[[6,3,-2],[6,4,-2]])
    assert.deepEqual(table.presentation.standing,[[363,303],[363,255]])
    assert.deepEqual(table.presentation.projection[0],table.presentation.standing[0])
    assert.ok(table.inverse.table_residual < 1e-9)
    assert.ok(table.inverse.zero_residual < 1e-9)
    assert.ok(table.screen.readable.parameter > 0)
    assert.equal(table.screen.readable.inside,false)
    assert.ok(table.screen.apertures.every(hit=>hit.parameter>0&&!hit.inside))
    const ordinaryTable = table.ordinary
    assert.equal(ordinaryTable.turn,signed.turn)
    assert.equal(ordinaryTable.locality,"ROOMING/01")
    assert.notDeepEqual(ordinaryTable.filed_pivot,table.from)
    assert.deepEqual(ordinaryTable.prospective.pivot,ordinaryTable.filed_pivot)
    assert.equal(ordinaryTable.prospective.screen_rim.length,ordinaryTable.filed_rim.length)
    await control("away")
    const out = await reading("tamp","A")
    assert.deepEqual(out.material_section,signed)
    assert.equal(out.joint,null)
    await control("chart")
    const across = await reading("tamp","B")
    assert.equal(across.material_section.opening,signed.opening)
    const assemblyB=across.material_section.seventh_assembly
    assert.deepEqual(assemblyB.material,assembly.material)
    assert.equal(assemblyB.seam.distinctContacts,assembly.seam.distinctContacts)
    assert.ok(Math.abs(assemblyB.seam.nearest.residual-assembly.seam.nearest.residual)<1e-9)
    assert.notDeepEqual(across.material_section.ordered_four,signed.ordered_four)
    assert.ok(Math.abs(across.material_section.ninth.normal_residual-signed.ninth.normal_residual)<1e-9)
    assert.deepEqual(across.material_section.table_projection.opening_material,table.opening_material)
    assert.deepEqual(across.material_section.table_projection.inverse,table.inverse)
    assert.notDeepEqual(across.material_section.table_projection.presentation,table.presentation)
    const reciprocalTable = across.material_section.table_projection.ordinary
    assert.deepEqual(reciprocalTable.source,ordinaryTable.source)
    assert.equal(reciprocalTable.turn,ordinaryTable.turn)
    assert.notDeepEqual(reciprocalTable.prospective.screen_pivot,ordinaryTable.prospective.screen_pivot)
    await control("return")
    await tamping.locator("#at-rest-tamping-status").getByText(/entering reliable-center Regard/).waitFor()
    assert.deepEqual((await snapshot()).receipt,before.receipt)
  }
  const beforeTicks = await snapshot()
  const gaugeTicks = turn === 2 && layout[2] === "pointer" ? await checkGaugeTicks(hook) : null
  assert.deepEqual(await snapshot(), beforeTicks)
  await context.close()
  return {turn,layout,gaugeTicks,exactReturn:true,unchanged:true,stations:line.stations.length,
    receipt:confirmed?.receipt??null,fifth:confirmed?.fifth.phase??null,tampingSection:turn===2,
    chartInverse:true,addedBytes:Buffer.byteLength(JSON.stringify(line))}
}
async function checkGaugeTicks(hook) {
  const ask = (treadmill, input = {}) => hook.evaluate((el, [treadmill, input]) => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    return new Promise(resolve => app.gaugeTreadmillEvent(treadmill, input, resolve))
  }, [treadmill, input])
  const evidence = []
  for (const direction of ["forward", "reverse"]) {
    const {ticket, course, refusal} = await ask("begin", {direction})
    assert.ok(ticket, refusal)
    assert.equal(course.source.turn, 2)
    assert.equal(course.tick_seconds, 1 / 120)
    assert.ok((await ask("begin", {direction})).refusal)
    const drive = fitmentTreadmillStep(course.drive, course.course, "working", course.tick_seconds, course.settings)
    assert.ok((await ask("scrub", {ticket, drive})).refusal)
    assert.ok((await ask("reset", {ticket, drive})).refusal)
    assert.ok((await ask("seven", {ticket, drive})).refusal)
    assert.ok((await ask("step", {ticket: "another-holding", drive})).refusal)
    assert.ok((await ask("step", {ticket, drive: course.drive})).refusal)
    assert.ok((await ask("step", {ticket, drive: {...drive, lateral: 1}})).refusal)
    const stale = await hook.evaluate((el, [ticket, drive]) => {
      const hook = window.liveSocket.owner(el).getHook(el)
      const app = hook.appliance
      const {station, thingId, source, purpose} = app.element("toy-gauge").dataset
      return new Promise(resolve => hook.pushEvent("at-rest-bounded-furnishing", {
        mode: "gauge", treadmill: "step", request: 100,
        station, thing: thingId, source, purpose, ticket, drive, scope: app.context.scope,
        geometry_revision: app.context.geometry_revision, receiver_revision: []
      }, resolve))
    }, [ticket, drive])
    assert.match(stale.refusal, /current signed Gauge station/)
    const {tick} = await ask("step", {ticket, drive})
    assert.equal(tick.station_arrival, null)
    assert.ok(tick.source.file.id && tick.source.file.revision && tick.source.motor_card.source)
    assert.deepEqual(tick.road_point.a,tick.realized_pose.origin)
    assert.ok(tick.road_point.on_segment && tick.road_point.inverse_residual<1e-9)
    const [rx,ry,rz]=tick.road_point.a
    assert.deepEqual(tick.road_point.b,[rx+3,rz+5.02,.4-ry])
    assert.equal(tick.tick_id, course.tick_id)
    assert.equal(tick.realized.previous, course.drive.distance)
    assert.ok(Math.abs(tick.realized.current - drive.distance) < 1e-10)
    assert.equal(Math.sign(tick.realized.displacement), direction === "forward" ? 1 : -1)
    const components = tick.displacement_components
    const [x, y, z] = tick.realized_pose.origin.map((value, i) => value - tick.road_pose.origin[i])
    assert.ok(Math.abs(components.ordered.across - x) < 1e-12)
    assert.ok(Math.abs(components.ordered.up_by - (y - z)) < 1e-12)
    assert.ok(Math.abs(components.ordered.out_by - Math.SQRT2 * z) < 1e-12)
    assert.ok(Math.abs(components.dot_products.up - y) < 1e-12)
    assert.ok(Math.abs(components.dot_products.out - (y + z) / Math.SQRT2) < 1e-12)
    assert.deepEqual((await ask("read", {ticket})).tick, tick)
    assert.ok((await ask("step", {ticket, drive})).refusal)
    assert.equal((await ask("return", {ticket})).returned, true)
    assert.ok((await ask("step", {ticket, drive})).refusal)
    assert.equal(tick.station.station, "toy-box/rail/gauge/gauge")
    assert.ok(tick.geometry_revision && tick.receiver_revision && tick.source.road_revision)
    evidence.push({direction, phase: tick.phase, station: tick.station, source: tick.source,
      geometryRevision: tick.geometry_revision, receiverRevision: tick.receiver_revision,
      realized: tick.realized, displacementComponents: components, roadPose: tick.road_pose,
      realizedPose: tick.realized_pose, roadSegment: tick.road_segment, roadPoint:tick.road_point,
      gaugePose: tick.gauge_pose, seatBackBounds: tick.gauge_pose.seat_back.bounds,
      stationArrival: tick.station_arrival})
  }
  return evidence
}

async function checkPrepared(profile, layout) {
  const {context, page, button, open, hook} = await approach(profile, layout)
  const panel = page.locator("#at-rest-conjoint")
  const summary = panel.locator(":scope > summary")
  const control = name => panel.locator(`[data-conjoint-action="${name}"]`)
  const send = (action, data = {}) => hook.evaluate((el, [action, data]) => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    const regard = app.conjointRegard
    return new Promise(resolve => app.sendPreference("at-rest-conjoint", {
      action, token: regard.token, source: app.context.selected.source, revision: app.root.dataset.build, ...data
    }, resolve))
  }, [action, data])
  const snapshot = () => hook.evaluate(el => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    const {center, yaw, elevation, range, zoom} = app.model.view
    return {standing: app.context.standing, receipt: app.context.restep.acquired,
      receiver: app.context.receiver_revision, selected: app.context.selected.id,
      view: [center.toArray(), yaw, elevation, range, zoom]}
  })
  const ready = async () => {
    await open(panel)
    await page.waitForFunction(() => {
      const el = document.querySelector("#at-rest-hook")
      return window.liveSocket.owner(el).getHook(el).appliance.conjointRegard?.token
    })
  }
  await page.evaluate(() => new Promise(done => requestAnimationFrame(() => requestAnimationFrame(() => done()))))
  const before = await snapshot()
  await ready()
  const packet = await send("inscriptioning")
  assert.ok(packet.native_loading?.source, JSON.stringify(packet.native_loading ?? packet))
  const {source, marks} = packet.native_loading
  assert.deepEqual(marks.map(mark => [mark.address, mark.mark]), [[1, "N"], [2, "N"]])
  const [first, second] = marks
  assert.notEqual(first.identity, second.identity)
  const face = packet.cages.find(cage => cage.id === "inscription-letter-18")
  const register = face.face_registration
  assert.equal(register.office, "public prepared Regarding")
  assert.equal(register.occurrence, face.id)
  assert.equal(register.chart, "A")
  assert.equal(register.faces.length, 18)
  assert.deepEqual(register.faces.slice(0, 2).map(face => face.id),
    [register.toes.leading.face, register.toes.trailing.face])
  assert.notDeepEqual(register.toes.leading.point, register.toes.trailing.point)
  assert.ok(register.faces.some(face => face.refusal))
  assert.ok(register.faces.filter(face => !face.refusal)
    .every(face => face.ordered_four.length === 4 && face.inverse_residual < 1e-9))
  assert.ok(!JSON.stringify(register).includes(second.identity))
  const occurrence = {identity: second.identity, ordinal: second.address,
    cage_face: face.id, cage_index: face.index, source}

  const changed = {}
  for (const [label, adverse] of Object.entries({
    equalGlyphIdentity: {...occurrence, identity: first.identity},
    faceOrder: {...occurrence, cage_index: face.index - 1},
    file: {...occurrence, source: {...source, file: {...source.file, id: "other"}}},
    holding: {...occurrence, source: {...source, holding: "other"}},
    turn: {...occurrence, source: {...source, turn: 1}},
    receiver: {...occurrence, source: {...source, receiver_revision: []}},
    pointer: {...occurrence, source: {...source, pointer: "other"}}
  })) {
    const reply = await send("elect-loading", {occurrence: adverse})
    assert.equal(reply.native_loading?.standing, "refused", label)
    assert.equal(reply.native_loading?.mark, null, label)
    assert.ok(!reply.native_loading?.seated, label)
    changed[label] = true
  }
  const stalePacket = await hook.evaluate(el => {
    const hook = window.liveSocket.owner(el).getHook(el)
    const app = hook.appliance
    return new Promise(resolve => hook.pushEvent("at-rest-conjoint", {
      action: "inscriptioning", token: app.conjointRegard.token, source: app.context.selected.source,
      revision: app.root.dataset.build, scope: app.context.scope,
      geometry_revision: app.context.geometry_revision, receiver_revision: []
    }, resolve))
  })
  assert.match(stalePacket.refusal, /current signed NINTH source and receiver/)

  const localities = panel.locator("[data-conjoint-localities]")
  const cages = localities.locator("[data-native-cages]")
  await open(localities)
  await open(cages)
  await button(cages.locator(`[data-cage-id="${face.id}"]`))
  await button(cages.locator("[data-cage-read-view]"))
  await cages.locator("[data-cage-out-reading]").filter({hasText: /finite FOUR references of 18/}).waitFor()
  await cages.locator("[data-loading-occurrence]").selectOption(second.identity)
  await button(cages.locator("[data-loading-elect]"))
  await cages.locator("[data-loading-status]").getByText(/Prepared occurrence 2/).waitFor()
  const a = (await send("inscriptioning", {occurrence})).native_loading
  assert.equal(a.standing, "prospective-authenticated-Needle-Loading")
  assert.equal(a.mark.identity, second.identity)
  assert.equal(a.cage_face, face.id)
  assert.equal(a.source.turn, 2)
  assert.equal(a.source.preceding_turn, 1)
  assert.ok(a.source.needle_occasion > 0)
  assert.equal(a.issuing, null)
  assert.equal(a.material_transfer, null)
  assert.equal(a.registered_extent, null)
  assert.equal(a.refusal, "registered-Loading-extent-unavailable")
  assert.match(a.refusal_detail, /Registered Needle Loading extent is unavailable/)
  const near = (actual, expected) => assert.ok(Math.abs(actual - expected) < 1e-9, `${actual} ≠ ${expected}`)
  const interval=a.seated.interval
  assert.deepEqual(interval.bounds,[0,1])
  near(interval.length,0.35)
  assert.ok(interval.edges>1 && interval.separated_by>0)
  assert.ok(interval.shaft_depth[1]<interval.face_depth[0])
  assert.equal(interval.clearance,null)
  assert.equal(interval.minimum.pair,5)
  assert.equal(interval.minimum.endpoint,1)
  assert.equal(interval.minimum.parameter,0)
  near(interval.minimum.distance,3.143651137543)
  assert.equal(a.seated.load,null)
  assert.equal(a.seated.consequential_turn,null)
  const status = await cages.locator("[data-loading-status]").textContent()
  assert.match(status,/normal separation/)
  assert.match(status,/Registered Needle Loading extent is unavailable for this occurrence/)
  assert.match(status,/inside Seat stock.*Permitted bearing or relief required/)
  assert.match(status,/crosses Table stock outside the bore/)
  assert.match(status,/Ordered XT stock endpoint gaps.*WEDGE attachments held/)
  assert.match(status,/Elected shaft misses the finite Seat Pan underside/)
  assert.match(status,/UP BY -1\.338593 · OUT BY -1\.686689 · physical length 3\.143651138/)
  const pan = a.seated.pan_underside
  assert.equal(pan.standing,"miss")
  near(pan.parameter,-0.457142857143)
  near(pan.depth_at_start,-0.16)
  near(pan.depth_change,-0.35)
  pan.outward.forEach((component,axis) => near(component,[0,-1,0][axis]))
  near(a.seated.oag_minimum.physical_length,interval.minimum.distance)
  near(a.seated.oag_minimum.inverse_residual,0)
  const [seat, table] = a.seated.prepared_stock_contacts
  assert.equal(seat.stock,"cb:seat")
  near(seat.top_face_gap_at_entry,-0.034920680)
  near(seat.bounds[1],0.101470579)
  assert.equal(seat.permitted_bearing,null)
  assert.equal(table.stock,"cb:table")
  near(table.bounds[0],5.361329380)
  near(table.bounds[1],5.680500325)
  assert.equal(table.permitted_bearing,null)
  const geometry = a.prepared_monitor_to_seat
  near(geometry.normal_offset, 2)
  geometry.foot_uv.forEach((value, axis) => near(value, [0.5, 0.35][axis]))
  assert.ok((await send("inscriptioning", {occurrence: {...occurrence, ordinal: 1}})).refusal)
  assert.ok((await send("elect-loading", {occurrence})).refusal)

  await button(control("B"))
  await page.waitForFunction(() => {
    const el = document.querySelector("#at-rest-hook")
    return window.liveSocket.owner(el).getHook(el).appliance.conjointRegard?.chart === "B"
  })
  const reciprocalPacket = await send("inscriptioning", {occurrence})
  const reciprocalRegister = reciprocalPacket.cages.find(cage => cage.id === face.id).face_registration
  assert.equal(reciprocalRegister.chart, "B")
  assert.notDeepEqual(reciprocalRegister.toes.leading.point, register.toes.leading.point)
  assert.deepEqual(reciprocalRegister.faces.map(({id, refusal}) => [id, refusal]),
    register.faces.map(({id, refusal}) => [id, refusal]))
  assert.ok(reciprocalRegister.faces.filter(face => !face.refusal)
    .every(face => face.inverse_residual < 1e-9))
  const b = reciprocalPacket.native_loading
  assert.deepEqual(b.source, a.source)
  assert.deepEqual(b.mark, a.mark)
  assert.equal(a.seated.reference,b.seated.reference)
  near(a.seated.interval.separated_by,b.seated.interval.separated_by)
  assert.notDeepEqual(a.seated.interval.offset,b.seated.interval.offset)
  near(a.seated.gap,b.seated.gap)
  near(a.seated.interval.minimum.distance,b.seated.interval.minimum.distance)
  assert.notDeepEqual(a.seated.interval.minimum.offset,b.seated.interval.minimum.offset)
  const reciprocalPan = b.seated.pan_underside
  assert.equal(reciprocalPan.standing,pan.standing)
  near(reciprocalPan.parameter,pan.parameter)
  near(reciprocalPan.depth_at_start,pan.depth_at_start)
  near(reciprocalPan.origin[2],-0.64)
  reciprocalPan.outward.forEach((component,axis) => near(component,[0,0,1][axis]))
  for (const component of ["along","up_by","out_by","physical_length"]) {
    near(a.seated.oag_minimum[component],b.seated.oag_minimum[component])
  }
  assert.deepEqual(a.seated.ordered_xt_stock,b.seated.ordered_xt_stock)
  a.seated.prepared_stock_contacts.forEach((contact, index) => {
    const reciprocalContact = b.seated.prepared_stock_contacts[index]
    assert.deepEqual(contact.bounds,reciprocalContact.bounds)
    assert.equal(contact.top_face_gap_at_entry,reciprocalContact.top_face_gap_at_entry)
    assert.notDeepEqual(contact.limits,reciprocalContact.limits)
  })
  const reciprocal = b.prepared_monitor_to_seat
  assert.notDeepEqual(reciprocal.signed.seat, geometry.signed.seat)
  for (const endpoint of ["monitor", "seat", "foot", "normal"]) {
    reciprocal.native[endpoint].forEach((value, axis) => near(value, geometry.native[endpoint][axis]))
  }
  near(reciprocal.normal_offset, 2)
  await button(cages.locator("[data-loading-cancel]"))
  await page.waitForFunction(() => document.querySelector("[data-loading-cancel]").disabled)
  assert.equal((await send("inscriptioning")).native_loading.mark, null)
  await button(control("return"))
  assert.equal(await summary.evaluate(el => document.activeElement === el), true)
  assert.deepEqual(await snapshot(), before)

  await page.reload()
  await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
  const menu = page.locator("#at-rest-things")
  await open(menu)
  await button(page.locator("#at-rest-choice-ninth-perch"))
  await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
  await ready()
  const reloaded = (await send("inscriptioning")).native_loading
  assert.deepEqual(reloaded.source, source)
  assert.deepEqual(reloaded.marks, marks)
  assert.deepEqual((await send("elect-loading", {occurrence})).native_loading, a)
  assert.deepEqual((await snapshot()).receipt, before.receipt)
  await context.close()
  return {adverse: changed, turn: a.source.turn, precedingTurn: a.source.preceding_turn,
    needleOccasion: a.source.needle_occasion, ordinal: a.mark.address,
    cage: a.cage_face, index: a.cage_index, geometry, reciprocal, exactReturn: true, reload: true}
}

async function checkPublicCages(profile) {
  const {context, page, button, open, hook} = await approach(profile, [1280, 920, "pointer"])
  const regard = page.locator("#at-rest-conjoint")
  const controls = name => regard.locator(`[data-conjoint-action="${name}"]`)
  const localities = regard.locator("[data-conjoint-localities]")
  const cages = localities.locator("[data-native-cages]")
  const faceId = "inscription-letter-18"
  const choose = cages.locator(`[data-cage-id="${faceId}"]`)
  const status = cages.locator("[data-cage-out-reading]")
  const request = (adverse = false) => hook.evaluate((el, adverse) => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    const fields = {action: "inscriptioning", token: app.conjointRegard.token,
      source: app.context.selected.source, revision: app.root.dataset.build}
    return new Promise(resolve => {
      if (adverse) {
        app.sendPreference("at-rest-conjoint", {...fields, token: "stale-regard"}, resolve)
      } else {
        app.sendPreference("at-rest-conjoint", fields, resolve)
      }
    })
  }, adverse)
  const ready = async () => {
    await open(regard)
    await page.waitForFunction(() => {
      const el = document.querySelector("#at-rest-hook")
      return window.liveSocket.owner(el).getHook(el).appliance.conjointRegard?.token
    })
  }
  const read = async chart => {
    await page.waitForFunction(chart => {
      const el = document.querySelector("#at-rest-hook")
      return window.liveSocket.owner(el).getHook(el).appliance.conjointRegard?.chart === chart
    }, chart)
    const packet = await request()
    assert.deepEqual(packet.cages?.map(cage => cage.index), [17, 18, 19], packet.refusal)
    const registration = packet.cages.find(cage => cage.id === faceId).face_registration
    assert.equal(registration.chart, chart)
    const [leading, trailing, ...excluded] = registration.faces
    assert.equal(leading.id, registration.toes.leading.face)
    assert.equal(trailing.id, registration.toes.trailing.face)
    assert.equal(excluded.length, 16)
    assert.ok(excluded.every(face => face.refusal === "finite planar convex FOUR unavailable"))
    assert.ok([leading, trailing].every(face => face.ordered_four.length === 4 && face.inverse_residual < 1e-9))
    assert.equal(packet.native_loading.mark, null)
    return registration
  }

  const standing = await page.locator("#at-rest").getAttribute("data-standing")
  await ready()
  const from = await read("A")
  await open(localities)
  await open(cages)
  await button(choose)
  await button(cages.locator("[data-cage-read-view]"))
  await status.filter({hasText: /View A.*2 finite FOUR references of 18/}).waitFor()
  assert.ok((await request(true)).refusal)

  await button(controls("B"))
  const toward = await read("B")
  assert.notDeepEqual(from.toes, toward.toes)
  await open(localities)
  await open(cages)
  await button(choose)
  await button(cages.locator("[data-cage-read-view]"))
  await status.filter({hasText: /View B.*2 finite FOUR references of 18/}).waitFor()
  await button(cages.locator("[data-cage-return]"))
  assert.equal(await cages.getAttribute("open"), null)
  assert.equal(await page.locator("#at-rest").getAttribute("data-standing"), standing)

  await page.reload()
  await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
  await open(page.locator("#at-rest-things"))
  await button(page.locator("#at-rest-choice-ninth-perch"))
  await ready()
  assert.deepEqual(await read("A"), from)
  assert.equal(await page.locator("#at-rest").getAttribute("data-standing"), standing)
  await context.close()
  return {faces: 2, refusedSides: 16, charts: ["A", "B"], staleTokenRefused: true, unchangedAfterReload: true}
}

try {
  if (process.env.PSM_PUBLIC_CAGE_ONLY === "1") {
    const witnesses = []
    for (const profile of fixture.map(pair => pair.pupil)) witnesses.push(await checkPublicCages(profile))
    assert.deepEqual(errors, [])
    await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({build, witnesses}))
  } else {
    assert.equal(fixture.turn,2)
    const layouts=[[1280,920,"pointer"],[390,844,"touch"],[844,390,"keyboard"]]
    const resume=process.env.PSM_RESUME==="1"
    const requestedLayout=process.env.PSM_LAYOUT
    const selectedLayouts=requestedLayout ? layouts.filter(([, ,name])=>name===requestedLayout) : layouts
    if(requestedLayout) assert.equal(selectedLayouts.length,1,"Unknown isolated layout")
    const preparedLoading = fixture.preparedLoading ? await checkPrepared(fixture.successor, layouts[0]) : null
    const results=resume?[]:[await check(fixture.visitor,0,layouts[0])]
    if (!resume && !fixture.preparedLoading) results.push(await check(fixture.successor,1,layouts[0]))
    for(const layout of resume?(requestedLayout?selectedLayouts:[layouts[2]]):selectedLayouts){
      console.log(layout[2])
      results.push(await check(fixture.teacher,2,layout))
    }
    assert.deepEqual(errors,[])
    await writeFile(process.env.PSM_EVIDENCE,JSON.stringify({build,resume,results,preparedLoading}))
  }
} finally { await browser.close() }
