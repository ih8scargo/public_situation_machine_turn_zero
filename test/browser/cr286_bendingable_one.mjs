import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_CR286_FIXTURE_FILE, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []

async function enter(profile, method, openHarbor = true) {
  const hasTouch = method === "touch"
  const ctx = await browser.newContext({
    viewport: method === "touch" ? {width: 390, height: 840} : {width: 1280, height: 920},
    hasTouch, reducedMotion: "reduce"
  })
  const page = await ctx.newPage()
  page.setDefaultTimeout(90000)
  page.on("pageerror", error => {
    errors.push(error.message)
    console.error(error.message)
  })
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
  await form.locator('[name="profile[action]"][value="return"]').click({noWaitAfter:true})
  await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
  const open = async () => {
    await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
    const ninth = page.locator("#at-rest-choice-ninth-perch")
    await reveal(page.locator("#at-rest-things"), ninth)
    await press(ninth)
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
    await reveal(page.locator("#at-rest-understage"), part("harbor").locator(":scope > summary"))
    await reveal(part("harbor"), part("exchange").locator(":scope > summary"))
    await reveal(part("exchange"), part("ex-invitation"))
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
    return {standing: app.context.standing, restep: app.context.restep, native: app.context.native_iii,
      selected: app.context.selected, view: app.aperture.dataset.view}
  })
  const fill = token => part("ex-invitation").fill(token)
  if (openHarbor) await open()
  const native = async (event, fields) => {
    for (let attempt = 0; attempt < 3; attempt++) {
      await page.waitForFunction(() => {
        const node = document.querySelector("#at-rest-hook")
        return node && Boolean(window.liveSocket?.owner(node)?.getHook(node)?.appliance?.context?.selected)
      })
      const reply = await page.locator("#at-rest-hook").evaluate((node, {event, fields}) => {
        const app = window.liveSocket?.owner(node)?.getHook(node)?.appliance
        if (!app?.context?.selected) return null
        return new Promise(resolve => {
          const limit = setTimeout(() => resolve({missingReply:event, action:fields.action}), 30000)
          app.sendPreference(event, {source:app.context.selected.source, ...fields}, answer => {
            clearTimeout(limit)
            resolve(answer)
          })
        })
      }, {event, fields})
      if (reply?.missingReply) throw new Error(`No reply for ${reply.missingReply} ${reply.action}`)
      if (reply !== null) return reply
    }
    throw new Error("The ordinary NINTH hook was replaced before the request could be sent.")
  }
  const send = fields => native("at-rest-harbor-exchange", {purpose: "harbor-regard", ...fields})
  return {ctx, page, part, control, act, snapshot, fill, press, open, reveal, send, native}
}

const inverseB = ([x, y, z]) => [x - 3, .4 - z, y - 5.02]
const near = (a, b) => assert.ok(Math.hypot(...a.map((v, i) => v - b[i])) < 1e-9, `${a} != ${b}`)

async function checkPair(pair) {
  const side = pair.chart
  const teacher = await enter(pair.teacher, "pointer")
  const pupil = await enter(pair.pupil, side === "B" ? "touch" : "keyboard")
  const original = () => teacher.native("at-rest-authored-point", {action:"read"})
  const before = await original()
  assert.deepEqual(before.placement.accepted.local, pair.original.local)
  assert.deepEqual(before.placement.accepted.mark, pair.original.mark)
  assert.equal(before.placement.accepted.datum, pair.original.datum)
  await teacher.page.reload()
  await teacher.open()
  assert.deepEqual((await original()).placement.accepted, before.placement.accepted)
  await pupil.part("harbor-chart").selectOption(side)
  await pupil.fill(pair.invitation)
  await pupil.act("metadata", /Private Regard/)
  await pupil.act("receive-hailing", /Receipt of Hailing/)
  const invite = {invitation:pair.invitation}
  const {receipt} = await pupil.send({action:"metadata", ...invite})
  assert.ok(receipt)
  const stage = chart => pupil.send({action:"stage-center", ...invite, chart,
    registration:receipt.registration, center:receipt.projected_hailing.charts[chart].own_two})
  assert.ok((await stage(side)).stage)
  const conjoint = pupil.page.locator("#at-rest-conjoint")
  const wall = conjoint.locator("[data-seated-wall]")
  if (await conjoint.getAttribute("open") === null) await pupil.press(conjoint.locator(":scope > summary"))
  await pupil.page.waitForFunction(() => {
    const node = document.querySelector("#at-rest-hook")
    return Boolean(node && window.liveSocket.owner(node).getHook(node).appliance.conjointRegard.measurement?.local_opening)
  })
  if (await wall.getAttribute("open") === null) await pupil.press(wall.locator(":scope > summary"))
  await pupil.press(wall.locator("[data-wall-elect]"))
  await pupil.page.locator("#at-rest-conjoint:not([open])").waitFor()

  const results = []
  let selected, lastStage
  const five = (action, chart, reference) => pupil.native("at-rest-incoming-five", {action, chart, reference})
  for (const chart of [side, side === "A" ? "B" : "A"]) {
    const staged = await stage(chart)
    lastStage = staged
    assert.ok(staged.center_clip, staged.refusal)
    const wrong = await five("read-five", chart, "withdrawn-or-other-source")
    assert.ok(wrong.refusal)
    const accepted = await five(selected ? "read-five" : "elect-five", chart, staged.center_clip)
    assert.ok(accepted.ordinary_five, accepted.refusal)
    const {purchase_section:section, retained_four:four, receiving_turn:turn} = accepted.ordinary_five
    const {authored_placement:placement, ribbon_joint:ribbon, first_missing:missing} = section.engaging_menting
    assert.deepEqual(four.corners, staged.stage.center.corners)
    assert.equal(turn, 0)
    assert.equal(placement.authored_occurrence.identity, pair.original.mark.identity)
    assert.equal(placement.material_datum.reference, pair.original.datum)
    assert.equal(missing, "ordered_vertices")
    near(chart === "B" ? inverseB(placement.material_point) : placement.material_point, pair.original.point)
    assert.deepEqual(placement.out_reading.return, four.corners)
    const back = await five("return-five", chart, staged.center_clip)
    assert.deepEqual(back.returned, four)
    assert.equal(back.receipt, accepted.ordinary_five.receipt)
    assert.equal(placement.out_reading.effect, "none")
    assert.equal(section.station_registration.first_missing, "ordered_vertices")
    assert.equal(ribbon.first_missing, "same_occurrence_ordered_carrier_and_face")
    assert.equal(ribbon.selected_carrier, null)
    assert.equal(ribbon.authorized_mount, null)
    assert.deepEqual(Object.keys(placement.material_datum).sort(), ["chart", "normal", "reference"])
    for (const field of ["frame", "firstTouch", "event", "local", "point", "source"]) {
      assert.equal(Object.hasOwn(placement.material_datum, field), false)
    }
    const nativeFaces = section.engaging_menting.source_material_faces
    assert.equal(nativeFaces?.frame, "receiving_local")
    assert.deepEqual(nativeFaces.faces.map(face => [face.address, face.vertices.length]), [["near", 4], ["far", 4]])
    assert.equal(nativeFaces.mounted_face, null)
    if (selected) assert.equal(accepted.ordinary_five.receipt, selected)
    else selected = accepted.ordinary_five.receipt
    const carrier = await stage(chart)
    assert.equal(carrier.stage.interim_standing.selection.elected, true)
    const trialEvent = (trial_action, fields = {}) => pupil.native("at-rest-center-clip", {
      action:"trial", trial_action, chart, reference:carrier.center_clip, ...fields
    })
    const {trial: reached} = await trialEvent("read")
    const trial_stamp = reached.stamp
    const chosen = reached.marks.at(-1)
    const elected = await trialEvent("hold", {mark:chosen.identity, trial_stamp})
    assert.ok(elected.trial, elected.refusal)
    const rigid = await trialEvent("fold", {trial_stamp, angle:0})
    assert.equal(rigid.trial.hinge.phase, "rigid_regard")
    const folded = await trialEvent("fold", {trial_stamp, angle:30})
    const hinge = folded.trial?.hinge
    assert.ok(hinge, folded.refusal)
    assert.deepEqual(folded.trial.original, elected.trial.original)
    assert.equal(folded.trial.bound_five.scope.five_receipt, selected)
    assert.equal(folded.trial.bound_five.authored_occurrence.identity, pair.original.mark.identity)
    assert.deepEqual(folded.trial.bound_five.material_point, placement.material_point)
    assert.deepEqual(folded.trial.bound_five.material_datum, placement.material_datum)
    assert.equal(hinge.source, "priv/grounding/twentieth/lawful-relationings.json#/squares/constitutional:HERE")
    assert.deepEqual([hinge.vertices.length, hinge.edges.length, hinge.cells.length], [25, 40, 16])
    assert.equal(hinge.cells.filter(cell => cell.faces.length === 2).length, 4)
    assert.equal(hinge.diagonals.b.control.standing, "shared_crease")
    assert.ok(hinge.inverse_residual < 1e-9)
    assert.deepEqual(hinge.exact_return, hinge.before)
    const wall = hinge.numbered_wall
    assert.deepEqual(wall.course.map(cell => wall.labels[cell].upper_left),[5,6,2])
    assert.deepEqual(wall.crease_center,rigid.trial.hinge.numbered_wall.crease_center)
    assert.deepEqual(wall.direct_crossing,rigid.trial.hinge.numbered_wall.direct_crossing)
    assert.deepEqual(wall.return,[...wall.course].reverse())
    assert.equal(wall.passage.standing,"held")
    assert.equal(folded.trial.references.valve_order.disposition, "refused_valve_before_rigid_cloth")
    assert.ok((await trialEvent("fold", {trial_stamp, angle:91})).refusal)
    assert.ok((await trialEvent("fold", {trial_stamp:"foreign-stamp", angle:30})).refusal)
    const negative = await trialEvent("fold", {trial_stamp, angle:-30})
    assert.ok(negative.trial.hinge.upper_right.local[2] < 0)
    const original = (await trialEvent("back", {trial_stamp})).trial
    assert.deepEqual(original.exact_four, four.corners)
    assert.deepEqual(original.original, elected.trial.original)
    assert.equal(original.turn, 0)
    lastStage = carrier
    results.push({chart, recipient:turn, receipt:selected, missing, privateFrame:false, inverse:true,
      vertices:hinge.vertices.length, cells:hinge.cells.length, foldReturned:true, distinctNativeFaces:true})
  }

  const trial = (staged, trial_action, fields = {}) => pupil.native("at-rest-center-clip", {
    action:"trial", trial_action, chart:staged.stage.chart, reference:staged.center_clip, ...fields
  })
  const readTrial = await trial(lastStage, "read")
  assert.ok(readTrial.trial?.marks.length)
  const localMark = readTrial.trial.marks.at(-1)
  const trial_stamp = readTrial.trial.stamp
  assert.ok((await trial(lastStage, "hold", {trial_stamp, mark:localMark.identity})).trial)
  const edge = await trial(lastStage, "try", {trial_stamp, follows:"free-edge", angle:90})
  assert.ok(edge.trial?.preview)
  const saved = await trial(lastStage, "save", {trial_stamp})
  assert.equal(saved.saved, true)
  assert.equal((await trial(lastStage, "back", {trial_stamp})).trial.phase, "returned")

  await pupil.page.reload()
  await pupil.open()
  const reentry = await stage(results.at(-1).chart)
  assert.ok(reentry.center_clip, reentry.refusal)
  const reopened = await five("read-five", results.at(-1).chart, reentry.center_clip)
  assert.equal(reopened.ordinary_five?.receipt, selected)
  assert.equal(reopened.ordinary_five?.purchase_section.engaging_menting.authored_placement.material_datum.reference, pair.original.datum)
  const reopenedChoice = await trial(reentry, "reopen")
  assert.deepEqual(reopenedChoice.trial?.preview, edge.trial.preview)
  assert.deepEqual(reopenedChoice.trial?.original, edge.trial.original)
  const fixed = await trial(reentry, "try", {trial_stamp:reopenedChoice.trial.stamp, follows:"fixed-post", angle:-90})
  assert.deepEqual(fixed.trial.preview.before, fixed.trial.preview.point)
  const moved = await trial(reentry, "try", {trial_stamp:reopenedChoice.trial.stamp, follows:"free-edge", angle:-90})
  assert.notDeepEqual(moved.trial.preview.point, edge.trial.preview.point)
  assert.equal((await trial(reentry, "back", {trial_stamp:reopenedChoice.trial.stamp})).trial.phase, "returned")
  await pupil.open()
  await pupil.part("harbor-chart").selectOption(results.at(-1).chart)
  await pupil.fill(pair.invitation)
  await pupil.act("metadata", /Receipt of Hailing|Shared lesson/)
  await pupil.act("stage-center", /Staged toward my TWO CENTER|Shared lesson/)
  const handle = name => pupil.part(`ex-handle-${name}`)
  await pupil.reveal(handle("trial"), handle("read"))
  await pupil.press(handle("read"))
  await handle("mark").selectOption(localMark.identity)
  await pupil.press(handle("hold"))
  await handle("values").getByText(/HOLD HERE/).waitFor()
  await handle("angle").selectOption("30")
  await pupil.press(pupil.page.locator("[data-en-ex-handle-fold]:enabled"))
  await handle("values").getByText(/16 Squares · 25 vertices · 40 unit edges/).waitFor().catch(async error => {
    throw new Error(`Fold read: ${await handle("values").textContent()}`, {cause:error})
  })
  await pupil.part("ex-hinge-view").waitFor({state:"visible"})
  await pupil.part("ex-wall-reading").getByText(/5 → 6 → 2.*Crease CENTER 6.*vertex\/1\/3/).waitFor()
  await pupil.part("ex-wall-reading").getByText(/Through CENTER 2\.000000 EX-TENT.*chord 1\.366025/).waitFor()
  await pupil.part("ex-wall-origin").selectOption("lower_left")
  await pupil.part("ex-wall-reading").getByText(/9 → 10 → 14.*Crease CENTER 10.*Return 14 → 10 → 9/).waitFor()
  await pupil.press(handle("back"))
  await pupil.part("ex-hinge-view").waitFor({state:"hidden"})

  const ninth = pupil.page.locator("#regard-ninth-diorama")
  await ninth.waitFor({state:"visible"})
  await pupil.press(ninth)
  const diorama = pupil.page.locator(".phx-connected #diorama-dimensional")
  await diorama.waitFor()
  const pocketRead = await diorama.evaluate(async (node) => {
    const data = JSON.parse(node.dataset.dimensional)
    const hook = window.liveSocket.owner(node).getHook(node)
    const own = chart => new Promise(resolve => hook.pushEvent("ninth-pivot-reference", {
      ...data.access, action:"five-pocketing", election:"regard", visibility:"own", revision:data.digest, chart
    }, reply => resolve(reply.five_pocketing)))
    return [await own("A"),await own("B")]
  })
  for (const [index, read] of pocketRead.entries()) {
    const chart = index === 0 ? "A" : "B"
    assert.equal(read.b58?.receipt, selected)
    assert.equal(read.b58?.material_datum?.chart, chart)
    assert.equal(read.b58.material_datum.reference, pair.original.datum)
    near(chart === "B" ? inverseB(read.b58.material_point) : read.b58.material_point, pair.original.point)
    assert.equal(read.b58.ordered_vertices,null)
  }
  await pupil.press(pupil.page.locator("#return-ninth-diorama"))
  await pupil.page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
  const withdraw = await teacher.send({action:"withdraw", outgoing:pair.outgoing})
  assert.equal(withdraw.withdrawn, true)
  assert.ok((await five("read-five", lastStage.stage.chart, reentry.center_clip)).refusal)
  assert.ok((await trial(reentry, "reopen")).refusal)
  assert.deepEqual((await original()).placement.accepted, before.placement.accepted)
  const touch = (await pupil.snapshot()).native
  assert.ok(touch.first_touch)
  assert.equal(touch.first_touch.halves[0].extent, 0.5)
  const challenge = touch.holding_release_challenge
  assert.ok(challenge)
  assert.ok((await teacher.native("at-rest-native-iii", {
    action:"relinquish-holding", challenge, intent:"relinquish-first-touch"
  })).refusal)
  assert.equal((await teacher.snapshot()).native.holding_release, null)
  const release = pupil.page.locator("#at-rest-first-holding-release")
  await pupil.reveal(pupil.page.locator("#at-rest-native-iii"), release.locator(":scope > summary"))
  const confirm = release.locator('[data-native-iii="relinquish-holding"]')
  await pupil.reveal(release, confirm)
  assert.equal((await pupil.snapshot()).native.holding_release, null)
  await pupil.press(confirm)
  await pupil.page.locator("#at-rest-first-holding-receipt").waitFor({state:"visible"})
  const released = (await pupil.snapshot()).native
  assert.deepEqual(released.first_touch, touch.first_touch)
  assert.equal(released.holding_release.turn, 0)
  assert.equal(released.holding_release.materialEffect, "none")
  assert.equal(released.holding_release_challenge, null)
  await pupil.page.reload()
  await pupil.open()
  const restored = (await pupil.snapshot()).native
  assert.deepEqual(restored.holding_release, released.holding_release)
  assert.deepEqual(restored.first_touch, touch.first_touch)
  await teacher.ctx.close()
  await pupil.ctx.close()
  return {supplier:pair.supplier, local:pair.original.local, bothSignedStarts:results, reload:true,
    savedChoice:true, pocketingDatum:true, withdrawal:true, ownerRelinquished:true}
}

try {
  const results = []
  for (const pair of fixture) {
    results.push(await checkPair(pair))
    console.error("Verified CR-286 supplier " + pair.supplier)
  }
  assert.deepEqual(errors, [])
  console.log(JSON.stringify({build, results}))
} finally {
  await browser.close()
}
