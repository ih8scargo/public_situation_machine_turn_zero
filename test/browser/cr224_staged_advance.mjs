import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_CR224_FIXTURE_FILE, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:4374\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []

async function enter(profile, method, hasTouch = method === "touch") {
  const ctx = await browser.newContext({
    viewport: method === "touch" ? {width: 390, height: 840} : {width: 1280, height: 920},
    hasTouch, reducedMotion: "reduce"
  })
  const page = await ctx.newPage()
  page.setDefaultTimeout(30000)
  page.on("pageerror", error => errors.push(error.message))
  const press = (el, options) => method === "keyboard" ? el.press("Enter", options) :
    method === "touch" ? el.tap(options) : el.click(options)
  const details = async (el, options) => {
    if (await el.getAttribute("open", options) === null) await press(el.locator(":scope > summary"), options)
  }
  const reveal = async (el, target) => {
    for (let attempt = 0; attempt < 5; attempt++) {
      try {
        if (await target.isVisible()) return
        await details(el, {timeout: 4000})
        await target.waitFor({state: "visible", timeout: 2000})
        return
      } catch (error) {
        if (error.name !== "TimeoutError" || attempt === 4) throw error
      }
    }
  }
  assert.equal((await page.goto(entrance)).status(), 200)
  const form = page.locator("#steward-credentials")
  await reveal(page.locator(".phx-connected #steward-profile"), form.locator("#profile_name"))
  await form.locator("#profile_name").fill(profile)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await form.locator('[name="profile[action]"][value="return"]').click()
  await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
  const open = async () => {
    await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
    const ninth = page.locator("#at-rest-choice-ninth-perch")
    await reveal(page.locator("#at-rest-things"), ninth)
    await press(ninth)
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
    await details(page.locator("#at-rest-understage"))
    await details(part("harbor"))
    await details(part("exchange"))
  }
  const panel = page.locator("[data-docent-furnishing]")
  const part = key => panel.locator(`[data-en-${key}]`)
  const control = key => panel.locator(`[data-docent="furnishing-${key}"]`)
  const act = async (key, pattern) => {
    await press(control(`ex-${key}`))
    const status = part("ex-status")
    await status.getByText(pattern).waitFor().catch(async error => {
      throw new Error(`${key}: ${await status.textContent()}`, {cause: error})
    })
  }
  const snapshot = () => page.locator("#at-rest-hook").evaluate(node => {
    const app = window.liveSocket.owner(node).getHook(node).appliance
    return {standing: app.context.standing, restep: app.context.restep,
      selected: app.context.selected, view: app.aperture.dataset.view}
  })
  const fill = token => part("ex-invitation").fill(token)
  await open()
  const native = async (event, fields) => {
    for (let attempt = 0; attempt < 3; attempt++) {
      await page.waitForFunction(() => {
        const node = document.querySelector("#at-rest-hook")
        return node && Boolean(window.liveSocket?.owner(node)?.getHook(node)?.appliance?.context?.selected)
      })
      const reply = await page.locator("#at-rest-hook").evaluate((node, {event, fields}) => {
        const app = window.liveSocket?.owner(node)?.getHook(node)?.appliance
        if (!app?.context?.selected) return null
        return new Promise(resolve => app.sendPreference(event, {
          source: app.context.selected.source, ...fields
        }, resolve))
      }, {event, fields})
      if (reply !== null) return reply
    }
    throw new Error("The ordinary NINTH hook was replaced before the request could be sent.")
  }
  const send = fields => native("at-rest-harbor-exchange", {purpose: "harbor-regard", ...fields})
  const result = async () => JSON.parse(await part("ex-result").textContent())
  return {ctx, page, part, control, act, snapshot, fill, press, open, reveal, send, result, native}
}

async function inspectPinching(root, press, chart) {
  const workshop = root.locator("[data-pinching]")
  const field = key => workshop.locator("[data-pinching-" + key + "]")
  const button = order => workshop.locator('[data-pinching-action="' + order + '"]')
  const emitted = async () => (await field("reading").textContent()).match(/^Emitted FROM .*$/m)?.[0]
  await press(workshop.locator("summary"))
  await field("reading").getByText(/Fixed reliable CENTER/).waitFor()
  const initial = await field("reading").textContent()
  assert.match(initial, /Constructed finite hit/)
  assert.match(initial, /Appointed FIVE point · held/)
  const firstEmitted = await emitted()
  await field("first").fill(".25")
  await field("second").fill(".75")
  await field("central").fill("35")
  await field("knuckle").fill("-20")
  await press(button("ordered"))
  await field("reading").getByText(/Central PITTONING 35°/).waitFor()
  const ordered = await emitted()
  assert.notEqual(ordered, firstEmitted)
  await field("second").fill(".6")
  await press(button("ordered"))
  await field("reading").getByText(/parameter 0.6 in/).waitFor()
  const changed = await emitted()
  assert.equal(changed.split(" TOWARD ")[0], ordered.split(" TOWARD ")[0])
  assert.notEqual(changed, ordered)
  await field("first").fill("1.1")
  await press(button("ordered"))
  await field("status").getByText(/from 0 to 1/).waitFor()
  assert.equal(await emitted(), changed)
  await press(button("decline"))
  await field("status").getByText(/Prior regard retained/).waitFor()
  assert.equal(await field("first").inputValue(), "0.25")
  await press(button("reverse"))
  await workshop.locator('[data-pinching-reading][data-order="reverse"]').waitFor()
  assert.notEqual(await emitted(), changed)
  await field("chart").selectOption(chart === "A" ? "B" : "A")
  await workshop.locator('[data-pinching-reading][data-chart="' + (chart === "A" ? "B" : "A") + '"]').waitFor()
  await press(button("return"))
  await field("status").getByText(/Initial Workshop regard restored/).waitFor()
  assert.equal(await field("reading").textContent(), initial)
}

function checkPurchasingSurface(stage, chart) {
  const {four, zero_i: zeroI} = stage.interim_standing
  const surface = zeroI.purchasing_surface
  assert.ok(surface, "the authorized local FOUR must carry its own prepared surface")
  assert.equal(surface.frame, stage.direction.toward)
  assert.notEqual(surface.frame, stage.direction.from)
  assert.equal(surface.term, four.interim_strings.term)
  assert.equal(surface.road, four.interim_strings.road)
  assert.equal(surface.screen, stage.center.screen)
  assert.equal(surface.registration, stage.registration)
  assert.equal(zeroI.receiver, null)
  assert.equal(zeroI.particular_refusal, null)
  assert.equal(zeroI.lock_receipt, null)
  assert.equal(surface.receipt, undefined)
  const signed = zeroI.charts[chart].purchasing_surface
  assert.equal(signed.corners.length, 4)
  for (const [index, corner] of signed.corners.entries()) {
    const expected = stage.center.corners[index]
    assert.ok(Math.hypot(...corner.map((coordinate, axis) => coordinate - expected[axis])) < 1e-9)
  }
  const [a, b, c, d] = signed.corners
  assert.deepEqual(signed.from_edge, [a, b])
  assert.deepEqual(signed.toward_edge, [d, c])
  assert.deepEqual(signed.transverse_course[1], signed.center)
  assert.ok(signed.inverse_residual < 1e-9)
  return {phase:surface.phase, sameLocalFrame:true, sameRetainedScreen:true, signedBearing:signed.bearing,
    inverse:signed.inverse_residual, finiteComparison:signed.segment_comparison.phase}
}

async function inspectSurfacing(pupil, teacher, pair) {
  const {chart, invitation} = pair
  const diorama = pupil.page.locator("#diorama-dimensional")
  await pupil.press(pupil.page.locator("#regard-ninth-diorama"))
  await diorama.waitFor()
  const own = JSON.parse(await diorama.getAttribute("data-dimensional")).zero_i
  assert.equal(own.purchasing_surface, null)
  const quadrangling = diorama.locator("[data-quadrangling]")
  await pupil.press(quadrangling.locator("summary"))
  const regardCorner = quadrangling.locator("[data-quadrangling-corner]")
  const regardChart = quadrangling.locator("[data-quadrangling-chart]")
  const regardView = quadrangling.locator("[data-quadrangling-view]")
  const regardRead = quadrangling.locator("[data-quadrangling-read]")
  await regardCorner.locator("option").nth(16).waitFor({state:"attached"})
  assert.equal(await regardCorner.locator("option").count(), 17)
  for (const side of ["A", "B"]) {
    await regardChart.selectOption(side)
    await regardView.selectOption("raised")
    for (let address = 0; address < 16; address++) {
      await regardCorner.selectOption(String(address))
      assert.match(await regardRead.textContent(), new RegExp(`Address ${address} ·.+NINTH · ninth-flat`, "s"))
    }
    await regardView.selectOption("cube")
    assert.match(await regardRead.textContent(), /TWO cube · 2 × 2 × 2/)
    await pupil.press(quadrangling.locator("[data-quadrangling-return]"))
    assert.equal(await regardCorner.inputValue(), "")
    assert.equal(await regardView.inputValue(), "raised")
    assert.equal(await regardChart.inputValue(), side)
  }
  assert.equal(own.charts.A.structural_five.source, "FurnishingSurface.fifth_projection/0")
  await pupil.press(pupil.page.locator("#return-ninth-diorama"))
  await diorama.waitFor({state:"detached"})
  await pupil.part("harbor-chart").selectOption(chart)
  await pupil.fill(invitation)
  await pupil.act("metadata", /Private Regard/)
  await pupil.act("receive-hailing", /Receipt of Hailing/)
  const accepted = (await pupil.send({action:"metadata", invitation})).receipt
  assert.ok(accepted)
  const stage = async side => pupil.send({
    action:"stage-center", invitation, chart:side, registration:accepted.registration,
    center:accepted.projected_hailing.charts[side].own_two
  })
  const before = await stage(chart)
  assert.ok(before.stage, before.refusal)
  assert.equal(before.stage.interim_standing.four, null)

  const conjoint = pupil.page.locator("#at-rest-conjoint")
  if (await conjoint.getAttribute("open") === null) await pupil.press(conjoint.locator(":scope > summary"))
  await pupil.page.waitForFunction(() => {
    const hook = document.querySelector("#at-rest-hook")
    return Boolean(hook && window.liveSocket.owner(hook).getHook(hook).appliance.conjointRegard.measurement?.local_opening)
  })
  const wall = conjoint.locator("[data-seated-wall]")
  if (await wall.getAttribute("open") === null) await pupil.press(wall.locator(":scope > summary"))
  await pupil.press(wall.locator("[data-wall-elect]"))
  await pupil.page.locator("#at-rest-conjoint:not([open])").waitFor()

  const surfaces = []
  for (const side of ["A", "B"]) {
    const reading = await stage(side)
    assert.ok(reading.stage, reading.refusal)
    surfaces.push({chart:side, ...checkPurchasingSurface(reading.stage, side)})
  }
  const current = await stage(chart)
  const reference = {chart, reference:current.center_clip}
  const five = (action, address = reference) => pupil.native("at-rest-incoming-five", {action, ...address})
  assert.ok((await five("read-five")).refusal)
  assert.ok((await five("elect-five", {...reference, reference:"old occurrence"})).refusal)
  await pupil.open()
  const beforePupil = await pupil.snapshot()
  const beforeTeacher = await teacher.snapshot()
  await pupil.part("harbor-chart").selectOption(chart)
  await pupil.fill(invitation)
  await pupil.act("metadata", /Shared lesson.*repeated/)
  await pupil.act("stage-center", /Shared lesson.*repeated/)
  const panel = pupil.part("ex-five-surface")
  await pupil.press(pupil.part("ex-five-elect"))
  await panel.waitFor()
  const visible = panel.locator("[data-en-ex-five-zero-i]")
  await pupil.reveal(panel.locator(":scope > details"), visible.locator(":scope > summary"))
  const reading = visible.locator("[data-en-ex-five-zero-i-reading] pre")
  await pupil.reveal(visible, reading)
  const rendered = await reading.textContent()
  assert.match(rendered, /Prepared owner-local FOUR Purchasing Surfacing · prepared/)
  assert.match(rendered, /FIVE mounting · Seat authenticated · material held.*Purchasing Point through CENTER/)
  assert.match(rendered, /FIVE · Observationing Harbor Purchasing Surfacing/)
  const shownReceipt = await panel.getAttribute("data-receipt")
  await pupil.part("ex-center-extent").selectOption("toward-here")
  await pupil.press(pupil.part("ex-center-regard"))
  const centerStatus = pupil.part("ex-center-status")
  await centerStatus.getByText(/Clipped signed FIVE/).waitFor().catch(async error => {
    throw new Error("Elected FIVE clip: " + await centerStatus.textContent(), {cause:error})
  })
  const selected = await pupil.part("ex-center-reading").textContent()
  assert.ok(Number(selected.match(/Signed extent ([\d.]+)/)?.[1]) > 0)
  const nearIncidence = selected.match(/^Near incidence · ([^\n·]+)/m)?.[1]?.trim()
  const furtherIncidence = selected.match(/^Further incidence · ([^\n·]+)/m)?.[1]?.trim()
  assert.ok(nearIncidence && furtherIncidence)
  assert.equal(await panel.getAttribute("data-receipt"), shownReceipt)
  await pupil.press(pupil.part("ex-center-return"))
  await centerStatus.getByText(/Returned to the same accepted CENTER/).waitFor()
  assert.equal(await panel.getAttribute("data-receipt"), shownReceipt)
  await pupil.press(pupil.part("ex-five-return"))
  await panel.waitFor({state:"hidden"})
  const electedStage = await stage(chart)
  const routeRows = {}
  for (const side of ["A", "B"]) {
    const signedStage = await stage(side)
    const clip = (action, corner, reference = signedStage.center_clip) => pupil.native(
      "at-rest-center-clip", {action, chart:side, reference, choice:"toward-here", corner}
    )
    const first = await clip("regard", 0)
    assert.ok(first.clip, first.refusal)
    const read = first.clip.groundward_incidence
    assert.equal(read.ninth.id, "ninth-flat")
    assert.deepEqual(read.choices.map(row => row.address), Array.from({length:16}, (_, i) => i))
    assert.equal(read.sq_binding.ordered_four.length, 4)
    assert.ok(read.sq_binding.inverse_residual < 1e-9)
    assert.equal(read.sq_binding.installed_crossing, null)
    for (const row of read.choices) {
      const chosen = await clip("regard", row.address)
      assert.ok(chosen.clip, chosen.refusal)
      assert.deepEqual(chosen.clip.groundward_incidence.selected, row)
      assert.equal(row.ninth.target, read.ninth.id)
      assert.ok(row.inverse < 1e-9)
    }
    assert.match((await clip("regard", 16)).refusal, /Choose a filed CENTER or corner/)
    assert.ok((await clip("regard", 0, "wrong occurrence")).refusal)
    assert.equal((await clip("return", 0)).registration, signedStage.stage.registration)
    routeRows[side] = read.choices.map(row => ({
      address:row.address, source:row.source, corner:row.corner,
      approach:row.ninth.approach.status, reciprocal:row.ninth.reciprocal.status,
      near:row.near.status, further:row.far.status
    }))
  }
  assert.deepEqual(routeRows.A, routeRows.B)
  const electedRef = {chart, reference:(await stage(chart)).center_clip}
  const result = await five("read-five", electedRef)
  const elected = result.ordinary_five
  assert.ok(elected, result.refusal)
  assert.equal(elected.receipt, shownReceipt)
  assert.ok(selected.includes("Receiver " + elected.screen))
  assert.equal(elected.receiving_turn, 0)
  const purchase = elected.purchase_section
  const observationing = purchase.observationing_five
  assert.equal(observationing.receipt, elected.receipt)
  assert.equal(observationing.receiver, elected.screen)
  assert.equal(observationing.registration, electedStage.stage.registration)
  assert.deepEqual(observationing.surface.center, elected.retained_four.point)
  assert.deepEqual(observationing.surface.corners, elected.retained_four.corners)
  assert.deepEqual(observationing.targets.map(target => target.id),
    ["center", "lower-left", "lower-right", "upper-right", "upper-left"])
  assert.deepEqual(observationing.targets.map(target => target.point),
    [elected.retained_four.point, ...elected.retained_four.corners])
  assert.ok(observationing.surface.inverse < 1e-9)
  assert.equal(observationing.particular_point, null)
  assert.equal(purchase.elected_face, null)
  assert.equal(purchase.ordered_toes, null)
  assert.equal(purchase.zero_i.particular_refusal, null)
  assert.equal(purchase.zero_i.purchasing_surface.receipt, elected.receipt)
  assert.equal(purchase.zero_i.purchasing_surface.grant, elected.source.reference)
  assert.equal(purchase.zero_i.purchasing_surface.screen, elected.screen)
  const attachment = purchase.zero_i.purchasing_surface.five_mounting
  assert.equal(attachment.phase, "Seat authenticated · material held")
  assert.equal(attachment.receipt, elected.receipt)
  assert.equal(attachment.grant, elected.source.reference)
  assert.equal(attachment.recipient.screen, elected.screen)
  const local = electedStage.stage.interim_standing.four.interim_strings
  assert.equal(attachment.recipient.term, local.term)
  assert.equal(attachment.recipient.road, local.road)
  assert.equal(attachment.recipient.turn, elected.receiving_turn)
  assert.ok(attachment.seat.occasion < attachment.seat.confirmation)
  for (const field of ["material_point", "material_datum", "ordered_vertices", "seat_transform", "support"]) {
    assert.equal(attachment[field], null)
  }
  for (const [axis, delta] of attachment.seat.to_observationing_center.entries()) {
    assert.ok(Math.abs(delta - (observationing.surface.center[axis] - attachment.seat.signed[axis])) < 1e-9)
  }
  assert.equal(purchase.zero_i.purchasing_surface.five_mounting.first_missing, purchase.first_missing)
  assert.ok((await five("elect-five", electedRef)).refusal)
  assert.deepEqual((await five("return-five", electedRef)).returned, elected.retained_four)
  assert.deepEqual(await pupil.snapshot(), beforePupil)
  assert.deepEqual(await teacher.snapshot(), beforeTeacher)

  await pupil.page.reload()
  await pupil.open()
  const opposite = chart === "A" ? "B" : "A"
  const restored = await stage(opposite)
  const readback = await five("read-five", {chart:opposite, reference:restored.center_clip})
  assert.equal(readback.ordinary_five?.receipt, elected.receipt)
  assert.equal(readback.ordinary_five?.purchase_section.zero_i.purchasing_surface.screen, elected.screen)
  const reciprocal = readback.ordinary_five.purchase_section.observationing_five
  const reciprocalAttachment = readback.ordinary_five.purchase_section.zero_i.purchasing_surface.five_mounting
  assert.deepEqual(reciprocalAttachment.recipient, attachment.recipient)
  assert.equal(reciprocalAttachment.receipt, attachment.receipt)
  assert.equal(reciprocalAttachment.seat.occasion, attachment.seat.occasion)
  assert.deepEqual(reciprocalAttachment.seat.native, attachment.seat.native)
  assert.notDeepEqual(reciprocalAttachment.seat.signed, attachment.seat.signed)
  assert.equal(reciprocal.chart, opposite)
  assert.equal(reciprocal.receiver, elected.screen)
  assert.deepEqual(reciprocal.surface.center, readback.ordinary_five.retained_four.point)
  assert.deepEqual(reciprocal.surface.corners, readback.ordinary_five.retained_four.corners)
  assert.ok(reciprocal.surface.inverse < 1e-9)

  await pupil.press(pupil.page.locator("#regard-ninth-diorama"))
  await diorama.waitFor()
  const joined = JSON.parse(await diorama.getAttribute("data-dimensional"))
  assert.equal(joined.quadrangling.A.conjoint.owners.flatMap(ship => ship.toes).length, 4)
  assert.equal(joined.quadrangling.A.conjoint.half_offices.length, 2)
  for (const side of ["A", "B"]) {
    const mounted = joined.conjoint_local[side].purchasing
    assert.ok(mounted, "the Diorama must revalidate the owner-local existing B58")
    assert.equal(mounted.receipt, elected.receipt)
    assert.equal(mounted.provenance.screen, elected.screen)
    assert.equal(mounted.provenance.term, local.term)
    assert.equal(mounted.material_contract.status, "held")
    assert.equal(mounted.material_contract.first_missing, "material_point")
    assert.equal(mounted.material_contract.requirements.length, 5)
    assert.equal(mounted.material_contract.pointing, null)
    assert.equal(mounted.material_point, null)
    assert.equal(mounted.support, null)
    assert.equal(mounted.targets.length, 5)
  }
  assert.deepEqual(joined.conjoint_local[opposite].purchasing.corners, reciprocal.surface.corners)
  await pupil.press(quadrangling.locator("summary"))
  const optical = quadrangling.locator("[data-conjoint-point]")
  await optical.locator("option").nth(5).waitFor({state:"attached"})
  assert.equal(await quadrangling.locator("[data-conjoint-toes] li").count(), 4)
  await optical.selectOption("lower-left")
  assert.match(await quadrangling.locator("[data-conjoint-detail]").textContent(),
    /Observationing address lower-left.*Optical COB Pointing.*reciprocal.*Material appointment HELD/s)
  await pupil.press(quadrangling.locator("[data-quadrangling-return]"))
  assert.equal(await optical.inputValue(), "")
  await quadrangling.locator("[data-conjoint-owner]").selectOption("reciprocal")
  assert.equal(await optical.isDisabled(), true)
  assert.doesNotMatch(await quadrangling.locator("[data-conjoint-detail]").textContent(), /Existing receiving B58/)
  await pupil.press(pupil.page.locator("#return-ninth-diorama"))
  await diorama.waitFor({state:"detached"})
  return {chart, surfaces, conjointDiorama:true, sourceAbsent:true, singleFive:true, receivingReadVisible:true,
    fiveMounting:purchase.zero_i.purchasing_surface.five_mounting.phase, recipientTurn:elected.receiving_turn,
    observationingFive:{targets:observationing.targets.map(target => target.id),
      sameReceiptAndScreen:true, explicitTowardHere:true, exactOpticalReturn:true, inverse:observationing.surface.inverse,
      reciprocalInverse:reciprocal.surface.inverse, nearIncidence, furtherIncidence},
    ninthRoutes:routeRows, exactReturn:true, exactReload:true, wrongOccurrenceRefused:true}
}

try {
  const evidence = []
  for (const pair of fixture) {
    const chart = pair.chart
    const teacher = await enter(pair.teacher, "pointer", true)
    const pupil = await enter(pair.pupil, "keyboard", chart === "B")
    if (process.env.PSM_CR253_SURFACING_ONLY === "1") {
      evidence.push(await inspectSurfacing(pupil, teacher, pair))
      await pupil.ctx.close()
      await teacher.ctx.close()
      continue
    }
    const foreign = await enter(pair.foreign, "pointer")
    const outgoing = {outgoing: pair.outgoing}
    const invitation = {invitation: pair.invitation}
    const prior = await pupil.snapshot()
    const teacherPrior = await teacher.snapshot()

    const openDiorama = pupil.page.locator("#regard-ninth-diorama")
    const diorama = pupil.page.locator("#diorama-dimensional")
    await pupil.press(openDiorama)
    await diorama.waitFor()
    const dimension = JSON.parse(await diorama.getAttribute("data-dimensional"))
    const cagePacket = {...dimension.access, action:"cage-regard", chart, revision:dimension.digest,
      census:dimension.caging.summary.sourceDigest, address:"EIGHT/3/3/3",
      face:"EIGHT/3/3/3/face/Y/1", direction:"reciprocal"}
    const {cage: acrossCage} = await pupil.native("ninth-pivot-reference", cagePacket)
    assert.equal(acrossCage.out_reading.operation, "cage_reciprocal")
    assert.deepEqual(acrossCage.out_reading.before, acrossCage.out_reading.return)
    assert.notDeepEqual(acrossCage.out_reading.scope.before_basis, acrossCage.out_reading.scope.after_basis)
    assert.deepEqual((await foreign.native("ninth-pivot-reference", cagePacket)).cage,
      {status:"unavailable"})
    const {cage: edgeCage} = await pupil.native("ninth-pivot-reference", {...cagePacket,
      address:"EIGHT/0/0/0", face:"EIGHT/0/0/0/face/X/-1"})
    assert.equal(edgeCage.out_reading.disposition.knowledge, "known")
    assert.equal(edgeCage.out_reading.status, "refused")
    assert.deepEqual(edgeCage.out_reading.before, edgeCage.out_reading.return)
    const comparisonPacket = {...dimension.access, action:"five-comparison", chart, face:dimension.five_comparison.face,
      revision:dimension.digest, comparison_revision:dimension.five_comparison.workshop.revision}
    assert.equal((await pupil.native("ninth-pivot-reference", comparisonPacket)).admitted,true)
    assert.equal((await pupil.native("ninth-pivot-reference", {...comparisonPacket, face:"unregistered"})).admitted,false)
    assert.equal((await pupil.native("ninth-pivot-reference", {...comparisonPacket, revision:"old"})).admitted,false)
    assert.equal((await pupil.native("ninth-pivot-reference", {...comparisonPacket, comparison_revision:"old"})).admitted,false)
    assert.equal((await foreign.native("ninth-pivot-reference",comparisonPacket)).admitted,false)
    const section = dimension.throughing
    const framing = diorama.locator("[data-restep-framing]")
    await pupil.press(framing.locator(":scope > summary"))
    const frameRegard = framing.locator("[data-framing-current]")
    await frameRegard.getByText(/Current · entering/).waitFor()
    const priorFrame = await frameRegard.textContent()
    assert.equal(dimension.restep_framing.turn,0)
    assert.equal(dimension.restep_framing.current.receipt,null)
    assert.equal(dimension.restep_framing.fold.chord,null)
    await framing.locator("[data-framing-fold]").getByText(/First missing operand/).waitFor()
    await diorama.locator("select[data-chart]").selectOption("B")
    await pupil.press(diorama.locator("button[data-reference]"))
    assert.equal(await frameRegard.getAttribute("data-chart"),"B")
    assert.equal(await frameRegard.getAttribute("data-turn"),"0")
    await pupil.press(diorama.locator("button[data-return]"))
    assert.equal(await frameRegard.textContent(),priorFrame)
    const scene = diorama.locator("canvas[data-world]")
    const priorLayer = await scene.getAttribute("data-scene")
    const originCell = framing.locator('[data-framing-cell="0"]')
    await pupil.press(originCell.locator(":scope > summary"))
    await pupil.press(originCell.locator("[data-framing-regard]"))
    await scene.and(diorama.locator('[data-scene="framing"][data-framing-turn="0"]')).waitFor()
    await pupil.press(framing.locator("[data-framing-compare]"))
    assert.equal(await framing.locator("[data-framing-compare]").getAttribute("aria-pressed"),"true")
    await pupil.press(framing.locator("[data-framing-return]"))
    assert.equal(await scene.getAttribute("data-scene"),priorLayer)

    assert.equal(dimension.eighth.facets.length,32)
    const facet = dimension.eighth.facets.find(candidate => candidate.id === dimension.eighth.reference)
    assert.equal(facet.face.length,4)
    const pivotPacket = {...dimension.access, action:"eighth-regard", chart, face:facet.id,
      facet_revision:facet.revision, revision:dimension.digest, angle:26, bearing:0, distance:3, section:false}
    assert.equal((await pupil.native("ninth-pivot-reference",pivotPacket)).admitted,false)
    assert.equal((await pupil.native("ninth-pivot-reference",{...pivotPacket,face:"O2"})).admitted,false)
    assert.equal((await pupil.native("ninth-pivot-reference",{...pivotPacket,facet_revision:"old"})).admitted,false)
    assert.equal((await foreign.native("ninth-pivot-reference",pivotPacket)).admitted,false)
    await diorama.locator("select[data-chart]").selectOption(chart)
    await pupil.press(diorama.locator("button[data-reference]"))
    const eighth = diorama.locator("[data-eighth-panel]")
    await pupil.press(eighth.locator(":scope > summary"))
    assert.equal(await eighth.locator("[data-eighth-regard]").isDisabled(),true)
    await pupil.press(eighth.locator("[data-eighth-lock]"))
    await scene.and(diorama.locator('[data-scene="eighth"][data-bearing="0"][data-aim="0"]')).waitFor()
    const readEighth = () => eighth.locator("[data-eighth-reading]").textContent()
    const eyeFor = reading => reading.match(/detached orbit Eye (\([^)]*\))/)?.[1]
    const opening = await readEighth()
    await eighth.locator("[data-eighth-aim]").fill("12")
    await pupil.press(eighth.locator("[data-eighth-regard]"))
    await scene.and(diorama.locator('[data-bearing="0"][data-aim="12"]')).waitFor()
    const fixedEye = await readEighth()
    assert.equal(eyeFor(fixedEye),eyeFor(opening))
    assert.notEqual(fixedEye,opening)
    await eighth.locator("[data-eighth-angle]").fill("26")
    await pupil.press(eighth.locator("[data-eighth-regard]"))
    await scene.and(diorama.locator('[data-scene="eighth"][data-bearing="26"][data-aim="12"]')).waitFor()
    const pivotRead = await readEighth()
    assert.notEqual(eyeFor(pivotRead),eyeFor(fixedEye))
    assert.match(pivotRead,/first missing operand is the signed same-occurrence Bar-to-Aperture correspondence/)
    assert.ok(pivotRead.includes("chart " + chart))
    assert.equal((await pupil.native("ninth-pivot-reference",{...pivotPacket,bearing:100})).admitted,false)
    await pupil.press(eighth.locator("[data-eighth-near]"))
    await eighth.locator("[data-eighth-reading]").getByText(/apparent approach 2.75/).waitFor()
    await pupil.press(eighth.locator("[data-eighth-far]"))
    await eighth.locator("[data-eighth-reading]").getByText(/apparent approach 3/).waitFor()
    await pupil.press(eighth.locator("[data-eighth-section]"))
    await scene.and(diorama.locator('[data-section="true"]')).waitFor()
    assert.match(await readEighth(),/visual cut; stock and authority retained/)
    await pupil.press(eighth.locator("[data-eighth-section]"))
    await scene.and(diorama.locator('[data-section="false"]')).waitFor()
    await pupil.press(eighth.locator("[data-eighth-reciprocal]"))
    await scene.and(diorama.locator('[data-scene="eighth"][data-bearing="-26"][data-aim="-12"]')).waitFor()
    if (chart === "A") await eighth.locator("[data-eighth-aim]").press("Escape")
    else await pupil.press(eighth.locator("[data-eighth-return]"))
    await scene.and(diorama.locator('[data-scene="' + priorLayer + '"]')).waitFor()
    assert.equal((await pupil.native("ninth-pivot-reference",pivotPacket)).admitted,false)
    assert.equal(dimension.zero_i.occurrence.turn,0)
    assert.equal(dimension.zero_i.purchasing_surface, null)
    assert.equal(dimension.zero_i.charts.A.structural_five.source, "FurnishingSurface.fifth_projection/0")
    if (dimension.restep_framing.approaching.phase === "prepared") {
      assert.equal(dimension.zero_i.occurrence.term,dimension.restep_framing.approaching.term)
      assert.equal(dimension.zero_i.charts.A.endpoints.length,2)
    } else {
      assert.equal(dimension.zero_i.charts.A.endpoints,null)
    }
    const zeroI = diorama.locator("[data-zero-i-panel]")
    await pupil.press(zeroI.locator(":scope > summary"))
    await zeroI.getByText(/Filed inscription cage comparison/).waitFor()
    await zeroI.getByText(/Same-occurrence Bar receiver and Crossing LOCK held/).waitFor()
    const stringOffices = ["string-head", "zero-for-head", "string-tail", "one-for-tail", "projectioning-crossing"]
    const stringSymbols = ["O", "0", "I", "1", "+"]
    for (const font of ["serif", "monospace"]) {
      const displayed = await zeroI.locator("[data-string-office]").evaluateAll((rows, font) => rows.map(row => {
        row.style.fontFamily = font
        return [row.dataset.stringOffice, row.querySelector("strong").textContent,
          row.querySelector("strong").getAttribute("aria-label")]
      }), font)
      assert.deepEqual(displayed.map(([id]) => id), stringOffices)
      assert.deepEqual(displayed.map(([, glyph]) => glyph), stringSymbols)
      assert.ok(displayed.every(([, , label]) => label))
    }
    const zeroRead = dimension.zero_i.charts[chart]
    assert.equal(zeroRead.filed_toes.ordered.length,4)
    assert.equal(zeroRead.filed_toes.u.letter,"inscription-letter-13")
    assert.ok(zeroRead.filed_toes.inverse_residual < 1e-9)
    assert.ok(zeroRead.aperture_comparison.near.phase)
    assert.ok(zeroRead.aperture_comparison.far.phase)
    assert.equal(dimension.zero_i.particular_refusal,null)
    await pupil.press(zeroI.locator("[data-zero-i-regard]"))
    await scene.and(diorama.locator('[data-scene="zero-i"]')).waitFor()
    await pupil.press(zeroI.locator("[data-zero-i-return]"))
    await scene.and(diorama.locator('[data-scene="' + priorLayer + '"]')).waitFor()

    await teacher.press(teacher.page.locator("#regard-ninth-diorama"))
    const ownDiorama = teacher.page.locator("#diorama-dimensional")
    await ownDiorama.waitFor()
    const ownFrame = JSON.parse(await ownDiorama.getAttribute("data-dimensional")).restep_framing
    assert.equal(ownFrame.turn,1)
    assert.equal(ownFrame.current.phase,"acquired")
    assert.equal(ownFrame.current.succession.preceding,0)
    assert.ok(ownFrame.current.receipt.material)
    assert.equal(ownFrame.approaching.after_turn,1)
    assert.equal(ownFrame.approaching.receipt,null)
    const touchEighth = ownDiorama.locator("[data-eighth-panel]")
    await touchEighth.locator(":scope > summary").tap()
    await touchEighth.locator("[data-eighth-lock]").tap()
    await ownDiorama.locator('[data-scene="eighth"][data-aim="0"]').waitFor()
    await touchEighth.locator("[data-eighth-aim]").fill("7")
    await touchEighth.locator("[data-eighth-regard]").tap()
    await ownDiorama.locator('[data-scene="eighth"][data-bearing="0"][data-aim="7"]').waitFor()
    await touchEighth.locator("[data-eighth-return]").tap()
    await ownDiorama.locator('[data-scene="table"]').waitFor()
    await inspectPinching(ownDiorama.locator("[data-five-comparison]"), node => node.tap(), "A")
    await teacher.press(teacher.page.locator("#return-ninth-diorama"))
    await ownDiorama.waitFor({state:"detached"})
    assert.deepEqual(await teacher.snapshot(),teacherPrior)
    const joints = diorama.locator("[data-five-comparison]")
    const jointReading = joints.locator("[data-five-reading]")
    await jointReading.getByText(/Fixed reliable CENTER/).waitFor()
    const originalJoints = await jointReading.textContent()
    await joints.locator("[data-central]").fill("35")
    await joints.locator("[data-knuckle]").fill("-20")
    await pupil.press(joints.locator("[data-pose=central]"))
    await jointReading.getByText(/Central q1 35°.*Relative q2 0°/s).waitFor()
    await pupil.press(joints.locator("[data-pose=knuckle]"))
    await jointReading.getByText(/Central q1 0°.*Relative q2 -20°/s).waitFor()
    await pupil.press(joints.locator("[data-pose=ordered]"))
    await joints.locator("[data-five-reading][data-mode=ordered]").waitFor()
    const orderedJoints = await jointReading.textContent()
    await pupil.press(joints.locator("[data-pose=reverse]"))
    await joints.locator("[data-five-reading][data-mode=reverse]").waitFor()
    assert.notEqual(await jointReading.textContent(), orderedJoints)
    await joints.locator("select[data-five-chart]").selectOption(chart)
    await joints.locator('[data-five-reading][data-chart="' + chart + '"]').waitFor()
    await joints.locator("[data-footing]").selectOption("3")
    await pupil.press(joints.locator("[data-five-condition-action=adjust]"))
    await joints.locator("[data-five-condition]").getByText(/little loose/).waitFor()
    await pupil.press(joints.locator("[data-five-condition-action=return]"))
    await joints.locator("[data-five-condition]").getByText(/STEADY PLUS STEADY/).waitFor()
    await pupil.press(joints.locator("[data-five-return]"))
    await joints.locator("[data-five-reading][data-mode=original]").waitFor()
    assert.equal(await jointReading.textContent(),originalJoints)
    assert.equal(section.stationings.length, 24)
    assert.equal(new Set(section.stationings.map(row => row.id)).size, 24)
    assert.equal(section.obstruction.source, "cb:pivot-three")
    assert.ok(section.obstruction.signed_clearance < 0)
    assert.ok(Math.abs(section.table_bore_margin - .093624) < .000002)
    assert.equal(section.mounted_maximum, null)
    assert.ok(section.point.inverse < 1e-12)
    assert.equal(section.line, undefined)
    assert.deepEqual(section.trials.map(trial => trial.face), ["cb:pivot-three/face/4", "cb:pivot-three/face/3"])
    const frameReading = diorama.locator("[data-throughing]")
    const frameStatus = diorama.locator("[data-contact-status]")
    await pupil.press(diorama.getByRole("button", {name:"Paired Throughing section"}))
    await frameReading.getByText(/Parameter-zero occupancy cb:pivot-three/).waitFor()
    await diorama.locator("select[data-chart]").selectOption(chart)
    await pupil.press(diorama.getByRole("button", {name:"Regard this relation"}))
    const lower = section.trials[0]
    const request = {...dimension.access, action:"regard", revision:dimension.digest, chart, trial:lower.id, face:lower.face}
    const call = (side, change) => side.native("ninth-pivot-reference", {...request, ...change})
    for (const change of [{chart:"both"}, {face:"cb:glass/face/0"}, {revision:"old"}, {action:"return"}]) {
      assert.equal((await call(pupil,change)).admitted,false)
    }
    assert.equal((await call(foreign,{})).admitted,false)
    const beforeContact = await frameReading.textContent()
    for (const trial of section.trials) {
      await pupil.press(diorama.locator('[data-contact-frame="' + trial.id + '"]'))
      await frameStatus.getByText(new RegExp(trial.face)).waitFor()
      await frameReading.getByText(new RegExp(trial.face)).waitFor()
      assert.equal((await call(pupil,{trial:trial.id,face:trial.face})).admitted,false)
      await pupil.press(diorama.locator("button[data-contact-return]"))
      await frameStatus.getByText("Exact prior view restored.").waitFor()
      assert.equal(await frameReading.textContent(),beforeContact)
    }
    await diorama.locator("[data-through-subject]").selectOption("optical")
    await diorama.locator("[data-through-direction]").selectOption("reverse")
    await frameReading.getByText(/ordered Monitor square/).waitFor()
    await diorama.locator("[data-station]").selectOption(section.stationings[23].id)
    await diorama.locator("[data-station-reading]").getByText(/native address comparison/).waitFor()
    if (process.env.CR246_CAPTURE && chart === "B") {
      await pupil.press(diorama.getByRole("button", {name:"Paired Throughing section"}))
      await diorama.locator("[data-contacts]").screenshot({path:process.env.CR246_CAPTURE})
    }
    await pupil.press(pupil.page.locator("#return-ninth-diorama"))
    await diorama.waitFor({state:"detached"})
    await openDiorama.waitFor()
    assert.deepEqual(await pupil.snapshot(),prior)
    assert.equal((await pupil.native("ninth-pivot-reference",comparisonPacket)).admitted,false)
    assert.equal((await call(pupil,{action:"return"})).admitted,false)

    const readOwn = async (side, chart) => {
      const {reading} = await side.native("at-rest-en-furnishing", {chart})
      const local = reading.readiness
      assert.equal(local.owner_local, true)
      assert.equal(local.chart, chart)
      assert.equal(local.ready_to_regard, true)
      assert.equal(local.ready_to_restep, null)
      assert.deepEqual(local.turns.map(turn => turn.index), [0, 1, 2])
      assert.ok(local.turns.every(turn => turn.acquired_by_view === false))
      return local
    }
    const stanchionCells = []
    for (const chart of ["A", "B"]) {
      const supplying = await readOwn(teacher, chart)
      const receiving = await readOwn(pupil, chart)
      assert.equal(supplying.turns.find(turn => turn.standing === "current").index, 1)
      assert.equal(receiving.turns.find(turn => turn.standing === "current").index, 0)
      assert.equal(supplying.material_acquired, true)
      assert.equal(receiving.material_acquired, false)
      assert.equal(supplying.stanchion.apparatus, receiving.stanchion.apparatus)
      assert.notEqual(supplying.stanchion.occurrence, receiving.stanchion.occurrence)
      assert.deepEqual(supplying.stanchion.reference, receiving.stanchion.reference)
      assert.ok(receiving.stanchion.acquired === null)
      for (const local of [supplying, receiving]) {
        assert.equal(local.stanchion.mounted_axis, null)
        assert.equal(local.stanchion.shared_aperture, null)
        assert.equal(local.stanchion.physical_pinnings, null)
        for (const line of [local.stanchion.acquired, local.stanchion.prepared].filter(Boolean)) {
          assert.deepEqual(line.inverse, [...line.forward].reverse())
          assert.deepEqual(line.reverse_direction.map(value => -value || 0), line.direction.map(value => value || 0))
          assert.equal(line.aperture.length, 4)
          assert.equal(line.local_incidence.disposition, line.inverse_incidence.disposition)
        }
      }
      stanchionCells.push({chart, supplying: supplying.stanchion, receiving: receiving.stanchion})
    }
    for (const side of ["supplying", "receiving"]) {
      const [a, b] = stanchionCells.map(cell => cell[side])
      assert.ok(a.occurrence)
      assert.equal(a.occurrence, b.occurrence)
      for (const phase of ["acquired", "prepared"]) {
        assert.equal(a[phase]?.occurrence, b[phase]?.occurrence)
        if (a[phase]) assert.notDeepEqual(a[phase].forward, b[phase].forward)
      }
    }
    const visibleStanchions = stanchionCells.map(({chart, supplying, receiving}) => ({
      chart, supplying: supplying.acquired?.local_incidence.disposition ?? null,
      receiving: receiving.prepared?.local_incidence.disposition ?? null
    }))
    await teacher.press(teacher.control("ask"))
    await teacher.part("readiness").getByText(/TURN 1 current.*Horse Stanchion and Aperture/).waitFor()
    await pupil.press(pupil.control("ask"))
    await pupil.part("readiness").getByText(/Owner-local TURNs ready to regard.*TURN 0 current/).waitFor()
    const wrongRead = await pupil.native("at-rest-en-furnishing", {chart: "outside"})
    assert.match(wrongRead.refusal, /current signed NINTH/)
    const wrongSource = await pupil.native("at-rest-en-furnishing", {chart: "A", source: "outside"})
    assert.match(wrongSource.refusal, /current signed NINTH/)
    assert.deepEqual(await teacher.snapshot(), teacherPrior)
    assert.deepEqual(await pupil.snapshot(), prior)

    const outside = await foreign.send({action: "metadata", ...invitation})
    assert.match(outside.refusal, /reference is unavailable/)
    const wrongDirection = await teacher.send({action: "metadata", ...invitation})
    assert.match(wrongDirection.refusal, /reference is unavailable/)

    await teacher.part("ex-kind").selectOption("acquired")
    await teacher.act("own", /native square units|Looking continues/)
    await teacher.part("ex-issued").selectOption(pair.outgoing)
    await teacher.act("recover", /Current private Hailing/)
    assert.equal((await teacher.result()).shared_study, null)

    await pupil.fill(pair.invitation)
    await pupil.act("metadata", /Private Regard/)
    assert.doesNotMatch(await pupil.part("ex-status").textContent(), /Shared lesson/)
    await pupil.act("receive-hailing", /Receipt of Hailing/)
    const accepted = await pupil.result()
    assert.equal((await teacher.send({action: "outcome", ...outgoing})).shared_study, null)

    const wrong = await pupil.send({
      action: "stage-center", ...invitation, chart, registration: accepted.registration, center: [0, 0, 0]
    })
    assert.match(wrong.refusal, /reference is unavailable/)
    assert.equal((await teacher.send({action: "outcome", ...outgoing})).shared_study, null)

    await pupil.part("harbor-chart").selectOption(chart)
    await pupil.act("metadata", /Receipt of Hailing/)
    await pupil.act("stage-center", /Shared lesson.*repeated/)
    const staged = await pupil.result()
    const clipEvent = (side, fields) => side.native("at-rest-center-clip", fields)
    const assertRefused = reply => assert.match(reply.refusal, /current signed Harbor CENTER/)
    const clipPacket = async stage => {
      const {center_clip: reference, stage: restaged, shared_study} = await pupil.send({
        action: "stage-center", ...invitation, chart: stage.chart,
        registration: stage.registration, center: stage.center.point
      })
      assert.ok(reference)
      assert.deepEqual(JSON.parse(JSON.stringify({...restaged, shared_study})), stage)
      return {chart: stage.chart, reference, choice: "center"}
    }
    const checkClip = async (stage, packet) => {
      const {clip, refusal} = await clipEvent(pupil, {action: "regard", ...packet})
      assert.ok(clip, refusal)
      assert.equal(clip.registration, stage.registration)
      assert.equal(clip.chart, stage.chart)
      assert.equal(clip.term, stage.path.term)
      assert.equal(clip.turn, stage.turn)
      assert.equal(clip.clip.signed_extent, 0)
      assert.deepEqual(clip.clip.returned, clip.surface.center)
      const course = clip.oag.centered_course
      assert.deepEqual(course.held_center, clip.surface.center)
      assert.deepEqual(course.return, clip.surface.corners)
      assert.equal(course.material_effect, "none")
      assert.deepEqual(course.sides.sides.map(side => side.id), ["within_voice", "across_cage"])
      assert.notDeepEqual(course.sides.sides[0].from, course.sides.sides[1].from)
      assert.notDeepEqual(course.sides.sides[0].face.source, course.sides.sides[1].face.source)
      for (const side of course.sides.sides) {
        assert.equal(side.face.corners.length, 4)
        assert.equal(side.arms.length, 5)
        assert.deepEqual(side.arms[0].out_reading.before, side.arms[0].out_reading.return)
        assert.equal(side.arms[0].forward.actual, null)
      }
      assert.equal(course.sides.actual_tunneling, null)
      const historical = course.sides.sides[1].original_through_alongs
      assert.equal(historical.regarding.forward.status, "behind_origin")
      assert.equal(historical.projectioning.forward.status, "behind_origin")
      assert.equal(historical.regarding.forward.inside, false)
      assert.equal(historical.projectioning.forward.inside, false)
      assert.ok(Math.abs(historical.regarding.forward.parameter - (-.131732728352)) < 1e-9)
      assert.ok(Math.abs(historical.projectioning.forward.parameter - (-.634146139491)) < 1e-9)
      assert.equal(course.table.around_about.length, 4)
      assert.notDeepEqual(course.table.surrounding_square, course.table.around_about)
      assert.equal(course.table.mounted_support, null)
      assert.ok(Math.abs(course.table.structural_up_one.extent - 1) < 1e-9)
      assert.ok(Math.abs(course.table.framed_up_by_out.relation.extent - Math.SQRT2) < 1e-9)
      assert.ok(Math.abs(course.fold.developed - .20) < 1e-9)
      assert.ok(Math.abs(course.fold.signed_axis_dot - Math.SQRT1_2) < 1e-9)
      assert.ok(Math.abs(course.fold.direct - .18477590650225736) < 1e-9)
      assert.ok(Math.abs(course.fold.perpendicular_reference_direct - Math.SQRT2 * .10) < 1e-9)
      assert.equal(course.fold.handover.actual, null)
      assert.deepEqual(course.fold.inverse, [...course.fold.path].reverse())
      assert.equal(course.remainder.sampled_rounded, 3.21)
      assert.equal(course.remainder.analytic_rounded, 3.22)
      assert.ok(course.remainder.historical_half_fraction.reciprocalResidual < 1e-9)
      assert.equal(course.remainder.matched_table_occurrence, null)
      assert.deepEqual(Object.keys(course.optical.eye_and_light).sort(), ["eye", "light"])
      assert.equal(course.elevation.offices.near_prepared.qualification, "prepared")
      for (const office of ["near_actual", "down_under_originating_actual", "down_under_upstanding_actual"])
        assert.equal(course.elevation.offices[office].actual, null)
      assert.equal(course.elevation.hip.length, 2)
      assert.notEqual(course.elevation.hip[0].along_here, course.elevation.hip[1].along_here)
      assert.deepEqual(course.down_under.map(row => row.office), ["appointmenting", "longhouse_gallery_wall"])
      assert.notEqual(course.down_under[0].source, course.down_under[1].source)
      assert.notDeepEqual(course.down_under[0].receiver, course.down_under[1].receiver)
      assert.notDeepEqual(course.down_under[0].direction.vector, course.down_under[1].direction.vector)
      assert.equal(course.prepared_head.actual_applied, null)
      const read = course.ribbon_registration
      assert.equal(read.scope.receiving_holding, stage.station_registration.scope.receiving_holding)
      assert.deepEqual(read.floor.appointment.volume, [8, 8, 8])
      assert.deepEqual(read.floor.appointment.plan, [8, 8])
      assert.deepEqual(read.floor.appointment.each_half, [8, 4])
      assert.notDeepEqual(read.floor.own_working_four.corners, read.floor.ordered_four)
      assert.deepEqual(read.floor.seam.reciprocal, [...read.floor.seam.forward].reverse())
      assert.equal(read.floor.appointment.installed_seam, null)
      assert.equal(read.floor.seam.bottom_layer_pairs.length, 8)
      assert.ok(read.floor.seam.bottom_layer_pairs.every(pair =>
        pair.same_interface && pair.center_residual < 1e-9 && pair.normal_residual < 1e-9))
      assert.equal(read.floor.alternate_partition.disposition, "separate_comparison")
      assert.equal(read.floor.approach.material_effect, "none")
      assert.deepEqual(read.offices.map(row => row.id), stringOffices)
      assert.deepEqual(read.offices.map(row => row.codepoint), ["U+004F", "U+0030", "U+0049", "U+0031", "U+002B"])
      assert.equal(read.crossing.illumination, "dark")
      assert.equal(read.crossing.receipt, null)
      assert.deepEqual(read.passage.forward, stage.hairpin.traversaling.forward.path)
      assert.deepEqual(read.passage.reciprocal, [...read.passage.forward].reverse())
      assert.deepEqual(read.passage.out_reading.return, read.passage.forward)
      assert.deepEqual(read.passage.bend.ordered, read.passage.forward.slice(-3))
      assert.equal(read.passage.pin.next_pin, null)
      assert.equal(read.passage.original_point, null)
      assert.equal(read.passage.original_datum, null)
      assert.deepEqual(read.diagonal.a.reciprocal, [...read.diagonal.a.forward].reverse())
      assert.equal(read.diagonal.a.name, "a")
      assert.equal(read.helix.ordinals.length, 17)
      assert.deepEqual(read.helix.datum_stations.map(row => row.index), [0, 8, 16])
      assert.equal(read.joint.civic.eligible_as_eight_face, false)
      assert.equal(read.joint.cage.selected.opposite, read.joint.cage.reciprocal.id)
      assert.equal(read.joint.cage.exterior.neighbor, null)
      assert.equal(read.joint.out_reading.after, null)
      const fore = course.fore_edge
      assert.equal(fore.stock.fore_edge.turn, 0)
      assert.equal(fore.stock.fore_edge.id, "square-axle/fore-edge")
      assert.deepEqual(fore.stock.fore_edge.reciprocal, [...fore.stock.fore_edge.forward].reverse())
      assert.ok(Math.abs(fore.stock.xt_to_xt.hits[0].parameter - .94) < 1e-9)
      assert.equal(fore.stock.xt_to_xt.finite_face.disposition, "boundary_not_interior")
      assert.equal(fore.stock.xt_to_xt.finite_face.incidence.inside, false)
      assert.equal(fore.stock.actual_receiver, null)
      assert.equal(fore.stock.yt_to_xt.axle_intersections.length, 0)
      assert.ok(Math.abs(fore.historical_r58.transverse_comparison.gap - .06) < 1e-9)
      assert.ok(Math.abs(fore.historical_r58.axial_cuts[1].forward - 8/27) < 1e-9)
      assert.ok(Math.abs(fore.historical_r58.pan.nativeStation24.margin - (-.15)) < 1e-9)
      assert.equal(fore.projection.actual_occupied_passage, null)
      assert.equal(fore.projection.degrees, 90)
      assert.deepEqual(fore.projection.out_reading.return, fore.projection.original)
      assert.ok(fore.projection.inverse_residual < 1e-9)
      assert.ok(Math.abs(fore.screen.unit_remainder - (1 - Math.SQRT1_2)) < 1e-9)
      assert.equal(fore.screen.actual_left_offset, null)
      assert.equal(read.bunting.u13.purchase, .50)
      assert.equal(read.bunting.u13.prepared_next.dense_sample, 72)
      assert.ok(read.bunting.u13.centerline_residual < 1e-12)
      assert.deepEqual(read.bunting.n18.leading.dense_segment, [97, 98])
      assert.deepEqual(read.bunting.n18.trailing.point, read.bunting.n18.m19.point)
      assert.deepEqual(read.bunting.compression_at_u13[0].return, read.bunting.compression_at_u13[0].original)
      assert.notDeepEqual(read.joint.civic.key, read.joint.transported.key)
      assert.notDeepEqual(read.joint.civic.toe.point, read.joint.transported.ordered_toes[0].point)
      assert.ok(Math.abs(read.joint.civic.toe.extent - .5) < 1e-9)
      assert.ok(Math.abs(read.joint.transported.ordered_toes[0].extent - .5) < 1e-9)
      assert.ok(Math.abs(course.fold.dimensionless_fold.value - .458803899853803) < 1e-9)
      assert.deepEqual(await clipEvent(pupil, {action: "regard", ...packet}), {clip})
      assert.deepEqual(await clipEvent(pupil, {action: "return", ...packet}), {
        returned: true, registration: stage.registration, chart: stage.chart
      })
      return clip
    }
    assert.equal(await pupil.part("ex-center-clip").isVisible(), true)
    await pupil.press(pupil.part("ex-center-regard"))
    await pupil.part("ex-center-status").getByText(/Clipped signed FIVE/).waitFor()
    await pupil.part("ex-center-reading").getByText(/Two UN-VANISHING side references/).waitFor()
    const opticalTarget = pupil.part("ex-groundward-target")
    const opticalControls = pupil.part("ex-groundward-controls")
    await pupil.press(opticalControls.locator(":scope > summary"))
    await opticalTarget.selectOption("upper-right")
    await pupil.press(pupil.part("ex-center-regard"))
    await pupil.part("ex-center-reading").getByText(/Regard pivot · center → upper-right · retained FOUR/).waitFor()
    const hipPitch = pupil.part("ex-center-hip-pitch")
    await hipPitch.selectOption("-45")
    await pupil.press(pupil.part("ex-center-regard"))
    await pupil.part("ex-center-reading").getByText(/Prepared hip pitch -45°.*0\.042975731/).waitFor()
    await hipPitch.selectOption("45")
    await pupil.press(pupil.part("ex-center-regard"))
    await pupil.part("ex-center-reading").getByText(/Prepared hip pitch 45°.*-0\.042975731/).waitFor()
    await pupil.press(pupil.part("ex-center-return"))
    await pupil.part("ex-center-status").getByText(/Returned to the same accepted CENTER/).waitFor()
    assert.equal(await hipPitch.inputValue(), "0")
    const firstClip = await clipPacket(staged)
    const currentClip = await clipPacket(staged)
    const clipped = await checkClip(staged, currentClip)
    assertRefused(await clipEvent(pupil, {action: "regard", ...firstClip}))
    assertRefused(await clipEvent(pupil, {action: "regard", ...currentClip, chart: chart === "A" ? "B" : "A"}))
    assertRefused(await clipEvent(foreign, {action: "regard", ...currentClip}))

    const shared = staged.shared_study
    assert.equal(staged.chart, chart)
    assert.equal(staged.acquisition, null)
    const station = staged.oag_station
    assert.equal(station.appointment, "YT TOWARD YT FROM HERE")
    assert.equal(station.registration, staged.registration)
    assert.equal(station.phase, staged.office)
    assert.equal(station.issuing.term, staged.path.term)
    assert.equal(station.issuing.road, staged.path.road)
    assert.deepEqual(station.issuing.file, staged.path.file)
    assert.equal(station.issuing.turn, 1)
    assert.equal(station.receiving.turn, 0)
    assert.deepEqual(station.receiving.own_here, staged.receiving_here.center)
    assert.deepEqual(station.bearing.toward, staged.center.point)
    assert.deepEqual(station.bearing.from, staged.bar.from)
    assert.deepEqual(station.gauge.point, staged.center.point)
    assert.ok(station.gauge.distance > 0)
    assert.ok(station.gauge.inverse_residual < 1e-9)
    assert.equal(station.gauge.station_binding, null)
    assert.equal(station.gauge.station_arrival, null)
    const gaugeSection = station.stationing
    assert.deepEqual(gaugeSection.current.extent, shared.source.extent)
    assert.deepEqual(gaugeSection.stationings.stations.map(row => row.address), ["/route/ribbon/27", "/route/ribbon/28"])
    assert.deepEqual(gaugeSection.bellows.slices.map(row => row.id), ["snail:coil/27", "snail:coil/28"])
    assert.deepEqual(gaugeSection.mixing.addresses, ["/route/ribbon/15", "/route/ribbon/16", "/route/ribbon/17"])
    assert.ok(Math.abs(gaugeSection.mixing.developed - .55) < 1e-9)
    assert.ok(Math.abs(gaugeSection.axial.wall.axial_gap - 1.46) < 1e-9)
    assert.equal(gaugeSection.axial.wall.axle_intersections.length, 0)
    assert.equal(gaugeSection.axial.wall.straight_trial.occupied_hits.length, 1)
    assert.equal(gaugeSection.axial.wall.developed_same_source, null)
    assert.equal(gaugeSection.station_arrival, null)
    assert.equal(gaugeSection.stationings.finite_face_comparison.forward.crosses_both, false)
    await pupil.part("ex-status").filter({hasText: /YT TOWARD YT FROM HERE.*arrival held/}).waitFor()
    const incidence = staged.incidence_plate
    assert.equal(incidence.chart, chart)
    assert.equal(incidence.pretend.square_pair.signed_degrees, -90)
    assert.equal(incidence.pretend.square_pair.normals_dot, 0)
    assert.ok(incidence.pretend.square_pair.inverse_residual < 1e-9)
    assert.notDeepEqual(incidence.real.near.corners, incidence.pretend.monitor.corners)
    assert.notEqual(incidence.real.near.native_depth, incidence.real.far.native_depth)
    assert.deepEqual(incidence.folds.offices.map(fold => fold.extent), [.04, .04])
    assert.equal(incidence.material_incidence, null)
    const three = station.pretend_three
    assert.equal(three.extent, 3)
    assert.equal(three.native_wall_four.extent, 4)
    assert.deepEqual(three.return_order, [3, 2, 1, 0])
    three.stations.forEach((at, i) =>
      assert.ok(Math.abs(at.extent - [0, 102 / 49, 120 / 49, 3][i]) < 1e-9))
    assert.ok(Math.abs(three.false_lock.separation - 2.783022613365598) < 1e-9)
    assert.equal(three.arrival, null)
    await pupil.part("ex-status").filter({hasText: /Two Incidences.*PRETEND THREE/}).waitFor()
    const advance = staged.staged_advance
    assert.equal(advance.current.registration, staged.registration)
    assert.equal(advance.current.source_term, staged.path.term)
    assert.notEqual(advance.current.term, advance.current.source_term)
    assert.equal(advance.current.turn, 0)
    assert.deepEqual(advance.stages.map(stage => stage.reference_height), [2.63, 2.76, 2.89, 3.02])
    assert.deepEqual(advance.stages.map(stage => stage.extent), [0, .13, .26, .39])
    assert.deepEqual(advance.return_order, [3, 2, 1, 0])
    for (const row of advance.stages) {
      assert.deepEqual(row.tail, advance.reference_tail.endpoints)
      assert.ok(row.inverse_residual < 1e-9)
    }
    assert.equal(advance.regarding.furnishing.office, "W FROM HERE")
    assert.equal(advance.regarding.approaching.office, "M FROM approaching Standing")
    assert.equal(advance.regarding.finite_receiver, null)
    assert.equal(advance.retained_tail.turn, 1)
    assert.equal(advance.eligible_restep, null)
    assert.equal(advance.verse.u13.id, "inscription-letter-13")
    assert.equal(advance.verse.u13.mounted_return.finite_line, null)
    assert.equal(advance.verse.extent_correspondence.ordered_signed_measure, null)
    assert.equal(advance.helix.stations.length, 17)
    const expectedPitch = chart === "A" ? [0, 1, 0] : [0, 0, -1]
    assert.ok(advance.helix.pitch.every((value, axis) => Math.abs(value - expectedPitch[axis]) < 1e-9))
    assert.equal(advance.helix.terminal_binding, null)
    const hairpin = staged.hairpin
    assert.equal(hairpin.chart, chart)
    assert.equal(hairpin.registration, staged.registration)
    assert.equal(hairpin.receiving.screen, staged.center.screen)
    assert.equal(hairpin.pathway, staged.path.receipt)
    assert.match(hairpin.reference.source, /glass-reference/)
    assert.match(hairpin.historical_excursion.source, /glass-particular/)
    assert.ok(hairpin.reference.inverse_residual < 1e-9)
    assert.equal(hairpin.u13.mounted_correspondence, null)
    assert.ok(hairpin.u13.reciprocal_residual < 1e-9)
    assert.equal(hairpin.traversaling.road, staged.succession.road)
    assert.equal(hairpin.traversaling.file.file, staged.groundward_registration.receiving.files.prepared.file)
    assert.deepEqual(hairpin.traversaling.reverse.path, [...hairpin.traversaling.forward.path].reverse())
    assert.ok(hairpin.traversaling.chart_inverse_residual < 1e-9)
    assert.equal(hairpin.first_tail_pinning.locality.standing, "reserved")
    assert.deepEqual(hairpin.first_tail_pinning.prospective_tail, hairpin.traversaling.terminal)
    assert.equal(hairpin.first_tail_pinning.opening, null)
    assert.equal(hairpin.second_tail_pinning.prepared_election, null)
    assert.equal(hairpin.second_tail_pinning.actual_end_of_instringing_menting, null)
    assert.equal(hairpin.second_tail_pinning.confirmation, null)
    assert.match(await pupil.part("ex-status").textContent(), /U13 Reference Arc.*Two Tail PINNINGS held/)

    const ready = staged.readiness
    const needles = ready.needle_purchases
    assert.equal(needles.registration, staged.registration)
    assert.equal(needles.grounding.screen, staged.center.screen)
    assert.equal(needles.grounding.receiving_file_registered, true)
    assert.equal(needles.grounding.supplying_file_registered, true)
    assert.equal(needles.grounding.turn, staged.turn)
    assert.equal(needles.chart, chart)
    assert.notEqual(needles.faces[0].id, needles.faces[1].id)
    assert.ok(Math.abs(needles.faces[0].normal_offset - .01) < 1e-9)
    assert.ok(Math.abs(needles.faces[1].normal_offset + .01) < 1e-9)
    assert.ok(Math.abs(needles.separation - .02) < 1e-9)
    assert.equal(needles.e_merging_menting.appointed_line, null)
    assert.equal(needles.e_merging_menting.pointer_purchase, null)
    assert.equal(needles.actual_purchases, null)
    if (needles.finite_pair) {
      const [from, toward] = needles.finite_pair.contacts
      assert.ok(from.forward.parameter < toward.forward.parameter)
      assert.deepEqual(needles.finite_pair.return_order, [toward.face, from.face])
    }
    assert.equal(ready.registration, staged.registration)
    assert.equal(ready.chart, chart)
    assert.equal(ready.re_clasping, null)
    assert.equal(ready.acquisition, null)
    assert.deepEqual(ready.framing.points.map(point => point.address), [24, 25, 26, 27, 28])
    assert.deepEqual(ready.framing.return_order, [28, 27, 26, 25, 24])
    assert.deepEqual(ready.framing.allocation, {interpolationing: 3, projectioning: 1, binding: null})
    assert.equal(ready.framing.up_rise, 0)
    assert.ok(ready.framing.inverse_residual < 1e-9)
    assert.ok(ready.line.separation > 1)
    assert.ok(ready.line.projection_residual < 1e-9)
    assert.equal(ready.line.mounted, null)
    assert.deepEqual(ready.turns.furnishing.map(turn => turn.standing), ["unavailable", "current", "unavailable"])
    assert.deepEqual(ready.turns.receiving.map(turn => turn.standing), ["current", "prepared", "unavailable"])
    assert.ok(Object.values(ready.turns).flat().every(turn => !turn.acquired_by_view))

    const ninth = staged.ninth_resolution
    assert.equal(ninth.registration, staged.registration)
    assert.equal(ninth.pathway, staged.path.receipt)
    assert.deepEqual(ninth.direction, staged.direction)
    assert.equal(ninth.chart, chart)
    assert.equal(ninth.originating.prepared_cut_count, 0)
    assert.equal(ninth.originating.local_turn, 0)
    assert.ok(ninth.originating.historical_cut.inside)
    assert.equal(ninth.originating.mounted_uppointing, null)
    assert.equal(ninth.receiving.cut_count, 1)
    assert.deepEqual(ninth.receiving.ordered_face, staged.center.corners)
    assert.deepEqual(ninth.receiving.cut.forward, hairpin.traversaling.course.receiving[0].forward)
    assert.ok(ninth.receiving.cut.forward.signed * ninth.receiving.cut.reverse.signed < 0)
    assert.ok(ninth.receiving.cut.parameter_residual < 1e-9)
    assert.ok(ninth.receiving.cut.point_residual < 1e-9)
    assert.equal(ninth.receiving.cut.segment_interior_at_tolerance, false)
    assert.ok(ninth.receiving.cut.endpoint_margin < 1e-9)
    const arrival = ninth.receiving.terminal_arrival
    assert.equal(arrival.screen, staged.center.screen)
    assert.equal(arrival.road, hairpin.traversaling.road)
    assert.deepEqual(arrival.terminal, hairpin.traversaling.terminal.signedPoint)
    assert.deepEqual(arrival.terminal, hairpin.traversaling.forward.path.at(-1))
    assert.equal(arrival.segment, hairpin.traversaling.forward.path.length - 2)
    assert.ok(Math.abs(arrival.forward.parameter - 1) < 1e-9)
    assert.ok(Math.abs(arrival.reverse.parameter) < 1e-9)
    assert.ok(arrival.forward.signed * arrival.reverse.signed < 0)
    assert.ok(arrival.terminal_residual < 1e-9)
    assert.ok(arrival.face_residual < 1e-9)
    assert.equal(ninth.receiving.appointed_angle, null)
    assert.ok(Math.abs(ninth.receiving.cut.workshop_reference.signed_degrees -
      ninth.receiving.cut.reciprocal_workshop_reference.signed_degrees) < 1e-9)
    assert.equal(ninth.crossing.four.length, 4)
    assert.deepEqual(ninth.crossing.diagonals.a.center, ninth.crossing.diagonals.b.center)
    assert.equal(ninth.crossing.diagonals.b.current_turn, true)
    assert.equal(ninth.crossing.sixteen.intervals, 16)
    assert.equal(ninth.crossing.cubical.faces.length, 6)
    assert.equal(ninth.crossing.cubical.common_mount, null)
    assert.equal(ninth.succession.prepared_next_turn, 1)
    assert.equal(ninth.succession.acquired_next_turn, null)
    assert.equal(ninth.references.pretend_monitor_degrees, -90)
    assert.equal(ninth.references.material_incidence, null)
    assert.match(await pupil.part("ex-status").textContent(), /U13 cuts 0.*NINTH screen cuts 1.*appointed 45° held/)

    const prepared = staged.prepared_purchasing
    assert.equal(prepared.structural_five.extent, 0.01)
    assert.ok(Math.abs(prepared.structural_five.magnitude - 0.005411961001) < 1e-12)
    assert.equal(prepared.up_one.extent, 1)
    const angular = prepared.facing.angular_relation
    assert.equal(angular.registration, staged.registration)
    assert.ok(angular.prepared.separation < 1e-9)
    assert.equal(angular.prepared.center_line, null)
    assert.ok(angular.prepared.ft_normal_incidence.inside)
    assert.ok(Math.abs(angular.prepared.ft_normal_incidence.parameter) < 1e-9)
    assert.ok(angular.prepared.ft_normal_incidence.uv.every(value => Math.abs(value - 0.5) < 1e-9))
    assert.ok(Math.abs(angular.prepared.unsigned_degrees - 50.986759909204) < 1e-9)
    assert.deepEqual(angular.furnishing_comparison.samples.map(sample => sample.degrees), [0, 90, -90, 180])
    const dots = [0.629499959604, -0.777000515353, 0.777000515353, -0.629499959604]
    angular.furnishing_comparison.samples.forEach(({normal_dot: value}, index) => {
      assert.ok(Math.abs(value - dots[index]) < 1e-9)
    })
    assert.ok(Math.abs(angular.furnishing_comparison.samples[3].shortfall_from_opposition -
      angular.prepared.unsigned_degrees) < 1e-9)
    for (const phase of ["elected", "locked", "resolved"]) assert.equal(angular[phase], null)
    assert.match(await pupil.part("ex-status").textContent(), /shared CENTER.*50\.986760° apart.*TF Electioning TOWARD/)
    assert.equal(prepared.facing.selected_fold, null)
    assert.equal(prepared.recupping.degrees, 180)
    assert.equal(prepared.recupping.applied, false)
    assert.equal(prepared.machine_wrist.supported_cylinder_axis, null)
    assert.ok(prepared.cushion.margin < 0)
    assert.ok(prepared.upper_rail.inverse_residual < 1e-9)
    assert.ok(prepared.upper_rail.nodal_displacements.slice(2).every(n => n < 1e-9))
    assert.equal(prepared.gallery.doors.length, 8)
    assert.ok(prepared.gallery.doors.every(door => door.inverse_residual < 1e-9))
    assert.equal(shared.phase, "staged · RE-SEATING")
    assert.equal(shared.source.particular, "repeated")
    assert.deepEqual(shared.source.extent, [3, 10])
    assert.equal(shared.source.turn, 1)
    assert.notDeepEqual(shared.charts.A.center, shared.charts.B.center)
    assert.deepEqual(Object.keys(shared.source).sort(), ["extent", "file", "particular", "reference", "turn"])

    await teacher.act("recover", /Shared lesson.*repeated/)
    assert.deepEqual((await teacher.result()).shared_study, shared)

    await pupil.part("harbor-chart").selectOption(chart === "A" ? "B" : "A")
    await pupil.act("metadata", /Shared lesson.*repeated/)
    await pupil.act("stage-center", /Shared lesson.*repeated/)
    const reciprocal = await pupil.result()
    assert.deepEqual(reciprocal.shared_study, shared)
    assert.deepEqual(reciprocal.hairpin.reference.native, hairpin.reference.native)
    assert.notDeepEqual(reciprocal.hairpin.reference.points, hairpin.reference.points)
    assert.equal(reciprocal.hairpin.traversaling.road, hairpin.traversaling.road)
    assert.equal(reciprocal.hairpin.first_tail_pinning.locality.identity, hairpin.first_tail_pinning.locality.identity)
    assert.notDeepEqual(reciprocal.hairpin.traversaling.forward.path, hairpin.traversaling.forward.path)
    assert.deepEqual(reciprocal.readiness.turns, ready.turns)
    const otherNeedles = reciprocal.readiness.needle_purchases
    assert.equal(otherNeedles.faces[0].id, needles.faces[1].id)
    assert.ok(Math.abs(otherNeedles.separation - needles.separation) < 1e-9)
    assert.equal(otherNeedles.actual_purchases, null)
    assert.deepEqual(reciprocal.readiness.framing.points.map(point => point.native),
      ready.framing.points.map(point => point.native))
    assert.ok(reciprocal.readiness.line.projection_residual < 1e-9)
    const otherNinth = reciprocal.ninth_resolution
    assert.notDeepEqual(otherNinth.crossing.center, ninth.crossing.center)
    assert.equal(otherNinth.succession.prospective_road, ninth.succession.prospective_road)
    assert.equal(otherNinth.originating.prepared_cut_count, 0)
    assert.equal(otherNinth.receiving.cut_count, 1)
    assert.equal(otherNinth.receiving.terminal_arrival.road, arrival.road)
    assert.equal(otherNinth.receiving.terminal_arrival.screen, arrival.screen)
    assert.ok(otherNinth.receiving.terminal_arrival.face_residual < 1e-9)
    assert.ok(Math.abs(otherNinth.receiving.cut.workshop_reference.signed_degrees -
      ninth.receiving.cut.workshop_reference.signed_degrees) < 1e-9)
    assert.ok(Math.abs(otherNinth.receiving.cut.workshop_reference.full_degrees -
      ninth.receiving.cut.workshop_reference.full_degrees) < 1e-9)
    const oppositeClip = await clipPacket(reciprocal)
    await checkClip(reciprocal, oppositeClip)
    const glass = hairpin.glass_sides
    assert.equal(glass.appointed_relation, "same_side_of_this_glass")
    assert.equal(glass.filed_pair_same_side, true)
    assert.ok(Math.abs(glass.table.finished_to_prepared_aperture - 1.809396309570) < 1e-9)
    assert.equal(glass.actual_ft_cob_arc, null)
    assert.equal(glass.table.bound_common_center, null)
    assert.ok(glass.paired_depths.some(sample => sample.relation === "same_side"))
    assert.ok(glass.paired_depths.every(sample => sample.inverse_residual < 1e-9))
    const oppositeGlass = reciprocal.hairpin.glass_sides
    assert.deepEqual(oppositeGlass.paired_depths.map(row => row.relation), glass.paired_depths.map(row => row.relation))
    glass.paired_depths.forEach((sample, index) => {
      assert.ok(Math.abs(sample.reference_depth - oppositeGlass.paired_depths[index].reference_depth) < 1e-9)
      assert.ok(Math.abs(sample.particular_depth - oppositeGlass.paired_depths[index].particular_depth) < 1e-9)
    })
    const otherStation = reciprocal.oag_station
    assert.equal(otherStation.stationing.reference, gaugeSection.reference)
    assert.notDeepEqual(otherStation.stationing.stationings.forward, gaugeSection.stationings.forward)
    assert.notDeepEqual(otherStation.gauge.point, station.gauge.point)
    otherStation.gauge.native.forEach((value, index) =>
      assert.ok(Math.abs(value - station.gauge.native[index]) < 1e-9))
    assert.ok(Math.abs(otherStation.gauge.distance - station.gauge.distance) < 1e-9)
    assert.equal(otherStation.gauge.station_arrival, null)
    assert.deepEqual(reciprocal.staged_advance.stages.map(row => row.reference_height),
      advance.stages.map(row => row.reference_height))
    assert.notDeepEqual(reciprocal.staged_advance.axis, advance.axis)
    assert.deepEqual(reciprocal.staged_advance.current.file, advance.current.file)
    const oppositeAngular = reciprocal.prepared_purchasing.facing.angular_relation
    assert.notDeepEqual(oppositeAngular.prepared.ft_center, angular.prepared.ft_center)
    assert.ok(oppositeAngular.prepared.separation < 1e-9)
    assert.equal(oppositeAngular.prepared.center_line, null)
    oppositeAngular.furnishing_comparison.samples.forEach(({normal_dot: value}, index) => {
      assert.ok(Math.abs(value - dots[index]) < 1e-9)
    })
    assert.equal(reciprocal.prepared_purchasing.gallery.yaw, prepared.gallery.yaw)
    assert.deepEqual(reciprocal.prepared_purchasing.gallery.doors.map(door => door.threshold),
      prepared.gallery.doors.map(door => door.threshold))
    assert.notDeepEqual(reciprocal.prepared_purchasing.gallery.stanchion, prepared.gallery.stanchion)
    assert.deepEqual(await pupil.snapshot(), prior)
    assert.deepEqual(await teacher.snapshot(), teacherPrior)

    await pupil.page.reload()
    await pupil.open()
    assertRefused(await clipEvent(pupil, {action: "return", ...oppositeClip}))
    assert.equal((await readOwn(pupil, chart)).turns[0].standing, "current")
    await pupil.part("harbor-chart").selectOption(chart)
    await pupil.fill(pair.invitation)
    await pupil.act("metadata", /Shared lesson.*repeated/)
    assert.deepEqual((await pupil.result()).shared_study, shared)
    await pupil.act("stage-center", /Three .13 PRETEND advances.*Tail held/)
    const restoredStage = await pupil.result()
    assert.deepEqual(restoredStage.prepared_purchasing.facing.angular_relation, angular)
    assert.deepEqual(restoredStage.staged_advance, advance)
    assert.deepEqual(restoredStage.oag_station, station)
    assert.deepEqual(restoredStage.incidence_plate, incidence)
    assert.deepEqual(restoredStage.hairpin, hairpin)
    assert.deepEqual(restoredStage.ninth_resolution, ninth)
    assert.deepEqual(restoredStage.readiness, ready)

    const restoredClip = await clipPacket(restoredStage)
    assert.deepEqual(await checkClip(restoredStage, restoredClip), clipped)
    assert.deepEqual(await pupil.snapshot(), prior)
    assert.deepEqual(await teacher.snapshot(), teacherPrior)

    const conjoint = pupil.page.locator("#at-rest-conjoint")
    const wallPanel = conjoint.locator("[data-seated-wall]")
    const open = async panel => {
      if (await panel.getAttribute("open") === null) await pupil.press(panel.locator(":scope > summary"))
    }
    const openConjoint = async () => {
      await open(conjoint)
      await pupil.page.waitForFunction(() => {
        const hook = document.querySelector("#at-rest-hook")
        return Boolean(hook && window.liveSocket.owner(hook).getHook(hook).appliance.conjointRegard.measurement?.local_opening)
      })
      return pupil.page.locator("#at-rest-hook").evaluate(node => {
        const regard = window.liveSocket.owner(node).getHook(node).appliance.conjointRegard
        return {chart: regard.chart, token: regard.token, opening: regard.measurement?.local_opening}
      })
    }
    const beforeWall = await openConjoint()
    const beforeStrings = restoredStage.interim_standing
    assert.equal(beforeStrings.four, null)
    assert.equal(beforeStrings.ordinary_five, null)
    assert.equal(beforeStrings.prospective.authored_square, 1)
    assert.equal(beforeStrings.prospective.first_head_is_current, true)
    assert.equal(beforeStrings.prospective.interim_interim_tail.confirmation, null)
    assert.equal(beforeWall.opening.wall_facing, null)
    const elect = fields => pupil.native("at-rest-conjoint", {
      action: "elect-wall", revision: build, token: beforeWall.token, chart: beforeWall.chart,
      local_reference: beforeWall.opening.reference, order: ["one", "two"], ...fields
    })
    for (const fields of [{order: ["two", "one"]}, {token: "stale"}, {chart: "C"}, {local_reference: "other File"}]) {
      assert.ok((await elect(fields)).refusal)
    }
    await open(wallPanel)
    await pupil.press(wallPanel.locator("[data-wall-elect]"))
    await pupil.page.locator("#at-rest-conjoint:not([open])").waitFor()
    await open(conjoint)
    await pupil.page.locator('#at-rest-conjoint[data-chart="A"]').waitFor()
    const readOpening = () => pupil.page.locator("#at-rest-hook").evaluate(node =>
      window.liveSocket.owner(node).getHook(node).appliance.conjointRegard.measurement.local_opening)
    const afterWall = await readOpening()
    assert.equal(afterWall.turn, beforeWall.opening.turn)
    assert.deepEqual(afterWall.two, beforeWall.opening.two)
    assert.equal(afterWall.file.id, beforeWall.opening.file.id)
    assert.ok((await elect({})).refusal)
    await pupil.press(conjoint.locator('[data-conjoint-action="B"]'))
    await pupil.page.locator('#at-rest-conjoint[data-chart="B"]').waitFor()
    const afterWallB = await readOpening()
    assert.equal(afterWallB.turn, afterWall.turn)
    assert.equal(Boolean(afterWallB.wall_facing), Boolean(afterWall.wall_facing))
    assert.equal(Boolean(afterWallB.receiving_course), Boolean(afterWall.receiving_course))
    assert.equal((await pupil.snapshot()).standing.turn, prior.standing.turn)
    assert.equal((await pupil.snapshot()).restep?.token, prior.restep?.token)
    const fourWedge = {
      before: Boolean(beforeWall.opening.wall_facing), wrongOrderChartFileAndTokenRefused: true,
      oldTokenRefused: true, charts: ["A", "B"], turn: afterWall.turn,
      ownerFileSame: afterWall.file.id === beforeWall.opening.file.id,
      wallFacing: Boolean(afterWall.wall_facing), receivingCourse: Boolean(afterWall.receiving_course),
      chartWidth: afterWall.wall_facing?.width ?? null, inverse: afterWallB.wall_facing?.inverse_residual ?? null
    }

    assertRefused(await clipEvent(pupil, {action: "regard", ...restoredClip}))
    const renewed = await pupil.send({action: "metadata", ...invitation})
    assert.equal(renewed.receipt.registration, accepted.registration)
    const through = []
    for (const reread of ["A", "B"]) {
      const section = await pupil.send({
        action: "stage-center", ...invitation, chart: reread, registration: renewed.receipt.registration,
        center: renewed.receipt.projected_hailing.charts[reread].own_two
      })
      assert.ok(section.stage, section.refusal)
      const standing = section.stage.interim_standing
      assert.equal(standing.prospective.authored_square, 3)
      assert.equal(standing.prospective.term, beforeStrings.prospective.term)
      assert.equal(standing.prospective.road, beforeStrings.prospective.road)
      assert.equal(standing.prospective.interim_interim_tail.confirmation, null)
      assert.ok(standing.four)
      const zeroI = standing.zero_i
      assert.equal(zeroI.occurrence.term,standing.four.interim_strings.term)
      assert.equal(zeroI.occurrence.turn,section.stage.turn)
      assert.deepEqual(zeroI.offices.map(item => item.glyph), stringSymbols)
      assert.equal(zeroI.lexical.normalized_difference,.02)
      assert.equal(zeroI.toes.ordered,null)
      assert.equal(zeroI.particular_refusal,null)
      assert.equal(zeroI.lock_receipt,null)
      assert.equal(zeroI.charts[reread].near.length,4)
      assert.equal(zeroI.charts[reread].far.length,4)
      assert.ok(zeroI.aperture_separation > 0)
      assert.ok(zeroI.charts[reread].inverse_residual < 1e-9)
      assert.ok(Number.isFinite(zeroI.charts[reread].crossing.working.head.parameter))
      assert.equal(standing.four.five.ordinary_change, null)
      assert.equal(standing.ordinary_five, null)
      assert.deepEqual(standing.four.interim_strings.interim_head, standing.prospective.interim_head)
      assert.deepEqual(standing.four.interim_strings.interim_interim_tail, standing.prospective.interim_interim_tail)
      through.push({chart: reread, phase: standing.four.phase, orderedCenterResidual: standing.four.ordered_center_residual,
        orderedCenterMatches: standing.four.ordered_center_matches, fiveHeld: standing.ordinary_five === null,
        purchasingSurface:checkPurchasingSurface(section.stage, reread)})
    }

    await pupil.open()
    const enteringTeacher = await teacher.snapshot()
    const enteringPupil = await pupil.snapshot()
    const fiveAction = (side, action, fields = {}) => side.native("at-rest-incoming-five", {
      action, chart: fields.chart, reference: fields.reference
    })
    const fiveRefused = reply => assert.match(reply.refusal, /current grant, retained Screen and signed local FOUR/)
    const sourceStage = (side, chart) => side.send({
      action: "stage-center", ...invitation, chart, registration: renewed.receipt.registration,
      center: renewed.receipt.projected_hailing.charts[chart].own_two
    })
    const chartStage = await sourceStage(pupil, chart)
    const registered = chartStage.stage.station_registration
    assert.equal(registered.chart, chart)
    assert.equal(registered.scope.registration, renewed.receipt.registration)
    assert.equal(registered.scope.screen, chartStage.stage.center.screen)
    assert.deepEqual(registered.scope.extent, shared.source.extent)
    assert.equal(registered.scope.turn, 0)
    assert.equal(registered.scope.office, "tf")
    assert.equal(registered.ring.namespace, "cb:yt-pipe")
    assert.deepEqual(registered.ring.regions.map(row => row.stations), [[20,24],[24,28],[28,32]])
    assert.equal(registered.ring.stations.length, 13)
    assert.equal(registered.ring.edges.length, 12)
    assert.equal(registered.ring.faces.length, 96)
    assert.equal(registered.ring.cell_face_census.directed_occurrences, 576)
    assert.equal(registered.ring.cell_face_census.emitted_boundary_occurrences, 200)
    assert.equal(registered.ring.additional_face_addresses.length, 104)
    assert.ok(registered.ring.faces.every(face => face.inverse_residual < 1e-9))
    assert.equal(registered.ring.physical_join, null)
    assert.equal(registered.station_24.mounted_stanchion, null)
    assert.equal(registered.station_24.horse_stanchion.disposition.knowledge, "known")
    assert.equal(registered.station_24.mount.knowledge, "unknown")
    const monitor = registered.monitor_reference
    assert.equal(monitor.out_reading.scope.registration, renewed.receipt.registration)
    assert.equal(monitor.out_reading.return.length, 3)
    assert.equal(monitor.corners.length, 4)
    assert.equal(monitor.comparison_run.first_missing, "same_original_monitor_to_cob_horizontal_run")
    assert.equal(monitor.comparison_run.consequence, "held")
    assert.notDeepEqual(monitor.point, monitor.civic_monitor.point)
    const remainder = registered.quarter_comparison
    assert.ok(Math.abs(remainder.sum_local_excess - .32049965261407887) < 1e-12)
    assert.ok(Math.abs(remainder.historical_half.remaining - .31416740417640465) < 1e-12)
    assert.deepEqual(remainder.return, remainder.toward)
    assert.equal(registered.cross_registration.disposition, "known_prepared_reference")
    assert.equal(registered.cross_registration.authored_cage_helix_toe.consequence, "held")
    const upOver = registered.bodies.hip.up_over
    assert.ok(Math.abs(upOver.along_reliable_v - .052168564059330916) < 1e-9)
    assert.equal(upOver.groundward_up, 0)
    const crosswalk = registered.station_24
    assert.ok(Math.hypot(...crosswalk.seat_to_center.vector.map((n, i) =>
      n - crosswalk.from_seat_to_ring.vector[i] - crosswalk.horse_stanchion.from_ring_to_center.vector[i])) < 1e-9)
    assert.deepEqual(registered.local_four.corners, chartStage.stage.center.corners)
    assert.equal(registered.local_four.points.length, 5)
    assert.equal(registered.w_m.ft.office, "W FROM HERE")
    assert.equal(registered.w_m.tf.office, "M FROM approaching Standing")
    assert.equal(registered.w_m.mounted_strokes, null)
    assert.equal(registered.collar_sail.term, registered.scope.local_term)
    for (const [i, point] of registered.collar_sail.valve_face.collarSection.entries()) {
      const transported = registered.collar_sail.transport.transported[i]
      assert.ok(Math.hypot(...point.map((n, j) => n - transported[j])) < 1e-9)
    }
    assert.equal(registered.head_tail.ft_disclosed_tail.turn, 1)
    assert.equal(registered.head_tail.tf_prepared.interim_interim_tail.confirmation, null)
    assert.equal(registered.head_tail.tf_acquired_tail, null)
    const outReads = registered.out_readings
    assert.equal(outReads.staged_advances.length, 3)
    for (const [i, advanceRead] of outReads.staged_advances.entries()) {
      assert.deepEqual(advanceRead.scope.station, ["cb:yt-pipe", 24+i, 25+i])
      assert.deepEqual(advanceRead.return, advanceRead.before)
      assert.equal(advanceRead.effect, "none")
      assert.ok(advanceRead.offsets.every(offset => Math.abs(offset.extent - .13) < 1e-9))
    }
    assert.equal(outReads.filed_seventh.scope.filed_seventh.turn, 1)
    assert.deepEqual(outReads.filed_seventh.return, outReads.filed_seventh.before)
    assert.deepEqual(outReads.filed_seventh.scope.filed_seventh.named_comparisons.map(test =>
      test.arithmetic.humanFraction), [null, 0, .125, 1])
    assert.deepEqual(outReads.landinging.scope, registered.scope)
    assert.deepEqual(outReads.landinging.return, registered.local_four.corners)
    assert.equal(outReads.landinging.status, "refused")
    assert.equal(outReads.landinging.after, null)
    const stageRef = {reference: chartStage.center_clip, chart}
    const signed = await clipEvent(pupil, {action:"reference", ...stageRef, target:"finished-table"})
    assert.equal(signed.reference_read.units, "EX-TENT")
    assert.equal(signed.reference_read.feet_per_extent, null)
    assert.ok(signed.reference_read.inverse < 1e-12)
    assert.equal(signed.reference_read.out_reading.operation, "signed_regard")
    assert.deepEqual(signed.reference_read.out_reading.return, [signed.reference_read.from])
    const replayDatum = await clipEvent(pupil, {action:"reference", ...stageRef, target:"finished-table"})
    assert.deepEqual(replayDatum, signed)
    const datum = request => clipEvent(pupil, {action: "reference", ...stageRef, ...request})
    const fore = await datum({target: "fore-edge-raising", phase: "preview"})
    assert.equal(fore.reference_phase, "preview")
    assert.equal(fore.reference_read.out_reading.scope.variation.degrees, 90)
    const wrongFore = await datum({target: "fore-edge-raising/-90", phase: "hold", reference_stamp: fore.reference_stamp})
    assert.equal(wrongFore.out_reading.after, null)
    const heldFore = await datum({target: "fore-edge-raising", phase: "hold", reference_stamp: fore.reference_stamp})
    assert.equal(heldFore.reference_phase, "held")
    const returnedFore = await datum({target: "four", phase: "return"})
    assert.equal(returnedFore.reference_phase, "returned")
    assert.deepEqual(returnedFore.reference_read.out_reading.return, [chartStage.stage.center.point])
    const two = await datum({target: "bunting/u13/helical-two", phase: "preview"})
    assert.equal(two.reference_phase, "preview")
    assert.deepEqual(two.reference_read.toward, registered.ribbon_registration.bunting.u13.point)
    const wrongDense = await datum({target: "bunting/u13/13", phase: "preview"})
    assert.equal(wrongDense.out_reading.after, null)
    const one = await datum({target: "one-for-tail", phase: "preview"})
    assert.equal(one.reference_phase, "preview")
    assert.equal(one.reference_read.out_reading.scope.re_reference, "string-tail")
    assert.equal(one.reference_read.out_reading.scope.passage, "ribbon-passageway")
    assert.equal(one.reference_read.out_reading.scope.ribbon_occurrence.road, registered.ribbon_registration.passage.scope.road)
    const wrongOffice = await datum({target: "string-tail", phase: "hold", reference_stamp: one.reference_stamp})
    assert.equal(wrongOffice.out_reading.after, null)
    for (const target of ["1", "I", "0", "O", "+"]) {
      const glyph = await datum({target, phase: "preview"})
      assert.equal(glyph.out_reading.after, null)
    }
    const refusedOwner = await clipEvent(foreign, {action: "reference", ...stageRef, target: "one-for-tail", phase: "preview"})
    assertRefused(refusedOwner)
    const heldOne = await datum({target: "one-for-tail", phase: "hold", reference_stamp: one.reference_stamp})
    assert.equal(heldOne.reference_phase, "held")
    const regardedOne = await datum({target: "one-for-tail", phase: "regard", reference_stamp: heldOne.reference_stamp})
    assert.equal(regardedOne.reference_read.out_reading.effect, "none")
    assert.deepEqual(regardedOne.reference_read.out_reading.return, [chartStage.stage.center.point])
    const preview = await datum({target: "monitor-reliable", phase: "preview"})
    assert.equal(preview.reference_phase, "preview")
    assert.deepEqual(preview.reference_read.toward, monitor.point)
    const wrongTarget = await datum({target: "monitor", phase: "hold", reference_stamp: preview.reference_stamp})
    assert.match(wrongTarget.refusal, /this exact signed datum/)
    assert.equal(wrongTarget.out_reading.after, null)
    assert.deepEqual(wrongTarget.out_reading.return, [chartStage.stage.center.point])
    assert.match((await datum({target: {u: .25, v: .75}, phase: "preview"})).refusal, /registered datum/)
    const held = await datum({target: "monitor-reliable", phase: "hold", reference_stamp: preview.reference_stamp})
    assert.equal(held.reference_phase, "held")
    const regard = {target: "monitor-reliable", phase: "regard", reference_stamp: held.reference_stamp}
    const regarded = await datum(regard)
    assert.equal(regarded.reference_phase, "regarded")
    assert.deepEqual(regarded.reference_read, preview.reference_read)
    assert.deepEqual(await datum(regard), regarded)
    const perchDatum = await datum({target: "seam-perch", phase: "preview"})
    assert.equal(perchDatum.reference_read.out_reading.scope.relation, "known_prepared_reference")
    assert.match((await clipEvent(pupil, {action:"reference", ...stageRef, target:"unregistered"})).refusal,
      /Choose a registered datum/)
    const ringPoint = await clipEvent(pupil, {action:"reference", ...stageRef, target:"cb:yt-pipe/station/24"})
    assert.ok(Math.hypot(...ringPoint.reference_read.toward.map(
      (n, i) => n - registered.ring.stations[4].point[i])) < 1e-9)
    assert.equal(ringPoint.reference_read.out_reading.scope.revision, registered.ring.revision)
    const stationFace = registered.ring.faces[32]
    const ringFace = await clipEvent(pupil, {action:"reference", ...stageRef, target:stationFace.address})
    assert.deepEqual(ringFace.reference_read.out_reading.scope.face_basis, stationFace.basis)
    assert.ok(Math.hypot(...ringFace.reference_read.toward.map((n, i) => n - stationFace.center[i])) < 1e-9)
    const additional = registered.ring.additional_face_addresses[0]
    for (const target of [additional, "assembly:coil/station/8", "glass/c-pane-near",
      "glass/c-pane-far", "horse-stanchion/reference/foot", "stage-floor/point/0"]) {
      const {reference_read: datum} = await clipEvent(pupil, {action:"reference", ...stageRef, target})
      assert.equal(datum.target, target)
      assert.equal(datum.out_reading.disposition.knowledge, "known")
      assert.ok(datum.inverse < 1e-9)
    }
    const internalFace = await clipEvent(pupil, {action:"reference", ...stageRef,
      target:"cb:yt-pipe/cell/24/0/face/0"})
    assert.equal(internalFace.disposition.knowledge, "known")
    assert.equal(internalFace.disposition.consequence, "ineligible")
    assert.deepEqual(internalFace.out_reading.return, [chartStage.stage.center.point])
    for (const target of ["24", "Gauge/station/24", "cb:yt-pipe/station/33"]) {
      assert.match((await clipEvent(pupil, {action:"reference", ...stageRef, target})).refusal,
        /Choose a registered datum/)
    }
    const zeroDatum = await clipEvent(pupil, {action:"reference", ...stageRef, target:"four"})
    assert.ok(zeroDatum.reference_read.chord < 1e-12)
    assert.ok(chartStage.stage.interim_standing.selection?.available,
      JSON.stringify({four: chartStage.stage.interim_standing.four?.ordered_center_matches,
        localCourse: typeof chartStage.stage.interim_standing.four?.course,
        localTerm: typeof chartStage.stage.interim_standing.four?.interim_strings?.term,
        localRoad: typeof chartStage.stage.interim_standing.four?.interim_strings?.road,
        sourceScreen: typeof chartStage.stage.center.screen,
        paired: Boolean(chartStage.stage.paired_cob)}))
    assert.equal(chartStage.stage.interim_standing.selection.elected, undefined)
    fiveRefused(await fiveAction(pupil, "read-five", stageRef))
    fiveRefused(await fiveAction(foreign, "elect-five", stageRef))
    await foreign.ctx.close()
    fiveRefused(await fiveAction(teacher, "elect-five", stageRef))
    fiveRefused(await fiveAction(pupil, "elect-five", {...stageRef, chart: chart === "A" ? "B" : "A"}))
    fiveRefused(await fiveAction(pupil, "elect-five", {...stageRef, reference:"old occurrence"}))

    await pupil.part("harbor-chart").selectOption(chart)
    await pupil.fill(pair.invitation)
    await pupil.act("metadata", /Shared lesson.*repeated/)
    await pupil.act("stage-center", /Shared lesson.*repeated/)
    const referenceTarget = pupil.part("ex-reference-target")
    await pupil.press(referenceTarget.locator("xpath=ancestor::details[1]").locator("summary"))
    await referenceTarget.selectOption("monitor-reliable")
    const gesture = async (action, phase) => {
      const button = pupil.part("ex-reference-" + action)
      if (chart === "B") await button.tap()
      else if (action === "hold") await button.click()
      else await button.press("Enter")
      await pupil.page.waitForFunction(phase =>
        document.querySelector("[data-en-ex-reference-values]").dataset.phase === phase, phase)
    }
    await gesture("read", "preview")
    await gesture("hold", "held")
    await gesture("regard", "regarded")
    await gesture("return", "returned")
    assert.match(await pupil.part("ex-reference-values").textContent(), /Exact signed FOUR Return/)
    await referenceTarget.selectOption("seam-perch")
    await gesture("read", "preview")
    await pupil.press(pupil.part("ex-reference-cancel"))
    assert.match(await pupil.part("ex-reference-values").textContent(), /Cancelled/)
    assert.ok(await pupil.part("ex-reference-hold").isDisabled())
    const fivePanel = pupil.part("ex-five-surface")
    await pupil.press(pupil.part("ex-five-elect"))
    await fivePanel.waitFor()
    const electedId = await fivePanel.getAttribute("data-receipt")
    const receivingJoints = fivePanel.locator("[data-en-ex-five-comparison]")
    await fivePanel.getByText("TWO .01 Purchasings · source section", {exact:true}).click()
    const receivingReading = receivingJoints.locator("[data-five-reading]")
    await receivingReading.getByText(/Current receiving FIVE/).waitFor()
    assert.equal(await receivingReading.getAttribute("data-chart"),chart)
    await receivingJoints.locator("[data-knuckle]").fill("12")
    await pupil.press(receivingJoints.locator("[data-pose=knuckle]"))
    await receivingReading.getByText(/Relative q2 12°/).waitFor()
    await inspectPinching(receivingJoints, pupil.press, chart)
    assert.equal(await fivePanel.getAttribute("data-receipt"), electedId)
    assert.ok(electedId)
    const receivedZeroI = fivePanel.locator("[data-en-ex-five-zero-i]")
    await pupil.press(receivedZeroI.locator(":scope > summary"))
    await receivedZeroI.locator("[data-en-ex-five-zero-i-reading]").getByText(/ordered four Toe placements/).waitFor()
    await receivedZeroI.locator("[data-en-ex-five-zero-i-reading]").getByText(/Prepared owner-local FOUR Purchasing Surfacing/).waitFor()
    assert.equal(await pupil.part("ex-five-text").textContent(), shared.source.particular)
    assert.match(await pupil.part("ex-five-cob").textContent(), /FT.*TURN 1.*TF.*TURN 0/)
    await pupil.press(pupil.part("ex-five-return"))
    await fivePanel.waitFor({state:"hidden"})
    assert.equal(await receivingReading.count(),0)
    await pupil.part("ex-five-status").getByText("Returned to the exact signed FOUR.").waitFor()
    assert.deepEqual(await pupil.snapshot(), enteringPupil)
    assert.deepEqual(await teacher.snapshot(), enteringTeacher)

    const currentStage = await sourceStage(pupil, chart)
    const sameRef = {reference:currentStage.center_clip, chart}
    const localRead = await fiveAction(pupil, "read-five", sameRef)
    assert.equal(localRead.ordinary_five.receipt, electedId)
    const purchase = localRead.ordinary_five.purchase_section
    const faceAtFive = purchase.station_registration
    assert.equal(faceAtFive.receipt, electedId)
    assert.equal(faceAtFive.scope.reference, registered.scope.reference)
    assert.equal(faceAtFive.scope.seat_occasion, registered.scope.seat_occasion)
    assert.equal(faceAtFive.first_missing, "material_point")
    assert.equal(faceAtFive.local_four.disposition.knowledge, "known")
    assert.equal(faceAtFive.actual_material.knowledge, "unknown")
    assert.equal(faceAtFive.actual_material.consequence, "held")
    assert.equal(faceAtFive.actual_datum.first_missing, "original_author_material_datum_through_this_placementing")
    const head = faceAtFive.head_first
    assert.equal(head.office, "receiving_head_toward_hailing_before_reseating")
    assert.equal(head.receipt, electedId)
    assert.equal(head.comparison.status, "pretend")
    assert.equal(head.comparison.degrees, 180)
    assert.ok(head.comparison.inverse_error < 1e-9)
    assert.equal(head.head_applied, false)
    assert.equal(head.same_pin.confirmed, null)
    assert.deepEqual(faceAtFive.monitor_reference, registered.monitor_reference)
    assert.deepEqual(faceAtFive.cross_registration, registered.cross_registration)
    const joined = purchase.engaging_menting
    assert.equal(joined.five.receipt, electedId)
    assert.equal(joined.gauge_stationing, currentStage.stage.oag_station.stationing.reference)
    const bridge = joined.seventh_bridge
    assert.equal(bridge.chart, chart)
    assert.equal(bridge.gauge, joined.gauge_stationing)
    assert.deepEqual(bridge.source, currentStage.stage.oag_station.stationing.current)
    assert.deepEqual(bridge.caging.selected_addresses,
      Array.from({length: shared.source.extent[1] - shared.source.extent[0] + 1},
        (_, i) => shared.source.extent[0] + i))
    assert.equal(bridge.seventh.ordered_four.length, 4)
    assert.ok(bridge.seventh.inverse_residual < 1e-9)
    assert.ok(bridge.seventh.variance.reciprocalResidual < 1e-9)
    assert.deepEqual(bridge.hip.order, ["XT", "sacral", "YT"])
    assert.deepEqual(bridge.hip.signed_up, chart === "A" ? [0, 1, 0] : [0, 0, -1])
    assert.ok(Math.abs(bridge.hip.neutral_up_difference) < 1e-9)
    assert.ok(Math.abs(bridge.hip.constitutional_v_difference - .052168564059) < 1e-9)
    assert.ok(bridge.hip.inverse_residual < 1e-9)
    assert.deepEqual(bridge.cushioning.comparison_quanta, [3, 2, 3])
    assert.deepEqual(bridge.cushioning.proportional_24, [9, 6, 9])
    assert.deepEqual(bridge.helix.stations.map(station => station.index), [0, 2, 4, 8])
    assert.equal(bridge.common_seam.common_point.id, "cb:yt-pipe/station/24")
    assert.equal(bridge.common_seam.mounted_common_point, null)
    assert.equal(bridge.hip.mounted_w_m, null)
    assert.equal(bridge.caging.mounted_toes, null)
    assert.deepEqual(joined.section.authored_extent, shared.source.extent)
    assert.ok(joined.section.inverse_residual < 1e-9)
    assert.equal(joined.first_missing, "material_point")
    assert.equal(joined.material_point, null)
    assert.equal(joined.material_datum, null)
    assert.equal(joined.authored_placement.scope.five_receipt, electedId)
    assert.deepEqual(joined.authored_placement.first_missing, ["material_point", "material_datum"])
    assert.notEqual(joined.authored_placement.scope.author, joined.authored_placement.scope.recipient)
    assert.equal(joined.authored_placement.out_reading.after, null)
    assert.equal(joined.authored_placement.out_reading.return.length, 4)
    assert.equal(joined.bunting_reference.u13.prepared_next.dense_sample, 72)
    assert.equal(joined.mounted_e, null)
    assert.equal(joined.acquisition, null)
    assert.equal(joined.restep, "held")
    assert.equal(purchase.zero_i.occurrence.screen,localRead.ordinary_five.screen)
    assert.equal(purchase.zero_i.occurrence.turn,0)
    assert.equal(purchase.zero_i.particular_refusal,null)
    assert.equal(purchase.zero_i.purchasing_surface.receipt, electedId)
    assert.equal(purchase.zero_i.purchasing_surface.screen, localRead.ordinary_five.screen)
    assert.equal(purchase.zero_i.purchasing_surface.grant, localRead.ordinary_five.source.reference)
    assert.equal(purchase.elected_face, null)
    assert.equal(purchase.ordered_toes, null)
    assert.equal(purchase.comparison.actual_purchases, null)
    assert.equal(purchase.independent.workshop.occurrence.reference, electedId)
    assert.equal(purchase.independent.workshop.occurrence.turn, 0)
    assert.equal(purchase.independent.workshop.appointed_point, null)
    assert.equal(purchase.comparison.faces.length, 2)
    assert.ok(Math.abs(purchase.comparison.separation - .02) < 1e-9)
    assert.ok(Math.abs(purchase.structural.magnitude - .005411961001) < 1e-9)
    assert.deepEqual(localRead.ordinary_five.source.extent, shared.source.extent)
    assert.equal(localRead.ordinary_five.receiving_turn, 0)
    assert.deepEqual(localRead.ordinary_five.retained_four.corners, currentStage.stage.center.corners)
    fiveRefused(await fiveAction(pupil, "elect-five", sameRef))
    const exactReturn = await fiveAction(pupil, "return-five", sameRef)
    assert.deepEqual(exactReturn.returned, localRead.ordinary_five.retained_four)
    const supplier = await teacher.send({action:"outcome", ...outgoing})
    assert.equal(supplier.ordinary_five.receipt, electedId)
    assert.equal(supplier.ordinary_five.turn, 1)
    await pupil.page.reload()
    await pupil.open()
    const reciprocalChart = chart === "A" ? "B" : "A"
    const opposite = await sourceStage(pupil, reciprocalChart)
    assert.equal(opposite.stage.interim_standing.selection.elected, true)
    const oppositeRef = {reference:opposite.center_clip, chart:reciprocalChart}
    const oppositeRead = await fiveAction(pupil, "read-five", oppositeRef)
    assert.equal(oppositeRead.ordinary_five.receipt, electedId)
    const oppositeRegistration = oppositeRead.ordinary_five.purchase_section.station_registration
    assert.equal(oppositeRegistration.scope.reference, faceAtFive.scope.reference)
    assert.equal(oppositeRegistration.chart, reciprocalChart)
    assert.notDeepEqual(oppositeRegistration.local_four.corners, faceAtFive.local_four.corners)
    assert.equal(oppositeRead.ordinary_five.purchase_section.engaging_menting.reference, joined.reference)
    const reciprocalBridge = oppositeRead.ordinary_five.purchase_section.engaging_menting.seventh_bridge
    assert.equal(reciprocalBridge.chart, reciprocalChart)
    assert.deepEqual(reciprocalBridge.source, bridge.source)
    assert.deepEqual(reciprocalBridge.seventh.variance, bridge.seventh.variance)
    assert.deepEqual(reciprocalBridge.caging, bridge.caging)
    assert.notDeepEqual(reciprocalBridge.seventh.ordered_four, bridge.seventh.ordered_four)
    assert.equal(reciprocalBridge.seventh.fraction, bridge.seventh.fraction)
    assert.equal(reciprocalBridge.receiving_seat.occasion, bridge.receiving_seat.occasion)
    assert.equal(oppositeRead.ordinary_five.source.particular, shared.source.particular)
    assert.notDeepEqual(oppositeRead.ordinary_five.retained_four.corners, exactReturn.returned.corners)

    await teacher.act("revoke", /withdrawn/)
    assert.match((await datum(regard)).refusal, /current signed Harbor CENTER/)
    assertRefused(await clipEvent(pupil, {action: "regard", ...restoredClip}))
    assertRefused(await clipEvent(pupil, {action: "return", ...restoredClip}))
    fiveRefused(await fiveAction(pupil, "read-five", oppositeRef))
    fiveRefused(await fiveAction(pupil, "elect-five", oppositeRef))
    fiveRefused(await fiveAction(pupil, "return-five", oppositeRef))
    const expired = await pupil.send({action: "metadata", ...invitation})
    assert.match(expired.refusal, /reference is unavailable/)
    const retired = await teacher.send({action: "outcome", ...outgoing})
    assert.match(retired.refusal, /reference is unavailable/)
    const returned = await pupil.snapshot()
    assert.equal(returned.standing.turn, prior.standing.turn)
    assert.equal(returned.restep?.token, prior.restep?.token)
    evidence.push({chart, sharedSource: shared.source.extent, turn: shared.source.turn,
      wrongDirection: true, wrongRecipient: true, beforeStageHeld: true, wrongCenterHeld: true, fourWedge,
      glass: hairpin.glass_sides, interimStrings: through,
      ordinaryFive: {bothCharts: true, priorReturn: true, exactReload: true,
        unchangedMaterial: true, pairedAccounts: true, duplicateRefused:true, withdrawnRefused:true},
      independentPurchasing: {modes:true, h35:true, exactReturn:true, receivingScope:true},
      zeroI: {scope:purchase.zero_i.occurrence.role, bothCharts:true, fourthAndFifth:true,
        nearFar:purchase.zero_i.aperture_separation, held:purchase.zero_i.first_missing, exactReturn:true},
      pinchingWorkshop: {touchNinth:true, keyboardFive:true, bothCharts:true, priorReceipt:true,
        changedLine:true, independentPoint:true, invalidParameterRefused:true, reverse:true, exactReturn:true},
      nativeAffordmentings: {sceneFraming:true, eighthOpaque:true, facets:dimension.eighth.facets.length,
        facet:facet.id, revision:facet.revision, pivot:26, reciprocal:-26, exactReturn:true, pivotRead},
      eighthLock: {currentSource:true, fixedEye:true, detachedOrbit:true, nearFar:true, sectionOpen:true, touch:true,
        cancel:chart === "A" ? "Escape" : "Return", unchangedStanding:true, opening, fixedEye},
      restepFraming: {entering:dimension.restep_framing.turn, acquired:ownFrame.turn,
        approaching:ownFrame.approaching.phase, exactChartReturn:true, foldChord:dimension.restep_framing.fold.chord},
      ninthDiorama: {stationings:section.stationings.length, chartRoundTrip:section.point.inverse,
        source:section.obstruction.source, signedClearance:section.obstruction.signed_clearance,
        isolatedBoreMargin:section.table_bore_margin, exactPriorNinth:true, physicalMaximum:null},
      purchaseSection: {faces:purchase.comparison.faces.length, separation:purchase.comparison.separation,
        structuralGap:purchase.structural.magnitude, electedFace:purchase.elected_face, orderedToes:purchase.ordered_toes},
      affine: {deterministic:true, priorFour:true, unregisteredRefused:true,
        inverse:signed.reference_read.inverse, physicalFeetUncalibrated:true},
      cr280: {knownMonitorReference:true, namedInput:chart === "B" ? "touch" : "keyboard and mouse",
        verifiedTokenScope:true, exactReturn:true, cancel:true, withdrawn:true},
      clipReturn: {bothCharts: true, priorReferenceRefused: true, wrongRecipientRefused: true,
        wrongChartRefused: true, exactReload: true, withdrawnRefused: true}, ownerLocalBeforeHailing: true, stanchions: visibleStanchions,
      sameAfterReload: true, revokeRefused: true, recipientMaterialTurn: returned.standing.turn,
      cr283: {foreEdge: true, nativePanRefused: true, buntingSample: 72, sameAuthoredDatumHeld: true},
      cr282: {floor: clipped.oag.centered_course.ribbon_registration.floor.appointment.plan,
        glyphs: stringSymbols, oneOwnerBound: true, exactRibbonReturn: true,
        plus: clipped.oag.centered_course.ribbon_registration.crossing.illumination,
        bend: clipped.oag.centered_course.ribbon_registration.passage.bend.degrees,
        jointHeld: clipped.oag.centered_course.ribbon_registration.joint.out_reading.status === "refused"},
      readiness: {lineResidual: ready.line.projection_residual, lineSeparation: ready.line.separation,
        inverse: ready.line.inverse_residual, framingChord: ready.framing.chord,
        turns: ready.turns, reClasping: ready.re_clasping,
        needles: {faces: needles.faces.map(face => face.id), separation: needles.separation,
          travel: needles.finite_pair?.travel ?? null, inverse: needles.inverse_residual,
          actualPurchases: needles.actual_purchases, groundingRegistered: needles.grounding.receiving_file_registered}},
      ninth: {workshopCuts: ninth.originating.prepared_cut_count, receivingCuts: ninth.receiving.cut_count,
        historicalCut: ninth.originating.historical_cut.inside,
        terminalArrival: {segment: arrival.segment, terminalResidual: arrival.terminal_residual,
          faceResidual: arrival.face_residual, parameterResidual: arrival.parameter_residual,
          pointResidual: arrival.point_residual, forwardSign: arrival.forward.signed,
          reverseSign: arrival.reverse.signed},
        signedDegrees: ninth.receiving.cut.workshop_reference.signed_degrees,
        fullDegrees: ninth.receiving.cut.workshop_reference.full_degrees,
        axialComponent: ninth.receiving.cut.workshop_reference.axial_component,
        parameter: ninth.receiving.cut.forward.parameter,
        reverseParameter: ninth.receiving.cut.reverse.parameter,
        pointResidual: ninth.receiving.cut.point_residual,
        endpointMargin: ninth.receiving.cut.endpoint_margin,
        segmentInteriorAtTolerance: ninth.receiving.cut.segment_interior_at_tolerance,
        parameterResidual: ninth.receiving.cut.parameter_residual,
        diagonalBChord: ninth.crossing.diagonals.b.chord,
        corners: ninth.crossing.four.length, signedIntervals: ninth.crossing.sixteen.intervals},
      hairpin: {reference: hairpin.reference.source, road: hairpin.traversaling.road,
        course: Object.fromEntries(Object.entries(hairpin.traversaling.course).map(([key, cuts]) => [key, cuts.length])),
        workshopResidual: hairpin.u13.reciprocal_residual,
        chartInverseResidual: hairpin.traversaling.chart_inverse_residual,
        firstMissing: hairpin.first_missing},
      structuralSeparation: prepared.structural_five.magnitude,
      normalsDot: prepared.facing.signed_normal_dot,
      angular: {separation: angular.prepared.separation, centerLine: angular.prepared.center_line,
        preparedAngle: angular.prepared.unsigned_degrees, dots: angular.furnishing_comparison.samples.map(s => s.normal_dot),
        after: angular.resolved, exactReload: true},
      fixedRail: prepared.upper_rail.axis_points,
      cushionMargin: prepared.cushion.margin,
      foldHeld: prepared.facing.selected_fold === null, stageHeights: advance.stages.map(row => row.reference_height),
      fittedStepHeld: advance.eligible_restep === null, pitch: advance.helix.pitch,
      retainedTailSource: advance.retained_tail.source, oag: {direction: station.appointment, native: station.gauge.native, distance: station.gauge.distance, inverseResidual: station.gauge.inverse_residual, held: station.gauge.station_arrival === null},
      incidences: {nearDepth: incidence.real.near.native_depth, farDepth: incidence.real.far.native_depth,
        rotation: incidence.pretend.square_pair.signed_degrees,
        eyeNear: incidence.real.near.rays.eye.forward.status, lightNear: incidence.real.near.rays.light.forward.status,
        materialHeld: incidence.material_incidence === null},
      pretendThree: {stations: three.stations.map(row => row.extent), falseLockSeparation: three.false_lock.separation,
        arrivalHeld: three.arrival === null}})
    await pupil.ctx.close()
    await teacher.ctx.close()
  }
  assert.deepEqual(errors, [])
  console.log(JSON.stringify({build, evidence}))
} finally {
  await browser.close()
}
