import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_HERE_FIXTURE, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[0-9a-f]{40}$/)
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const near = (a, b) => assert.ok(Math.abs(a - b) < 1e-9, `${a} ≠ ${b}`)
const close = (a, b) => a.forEach((value, index) => near(value, b[index]))
const toB = ([x, y, z]) => [x + 3, z + 5.02, 0.4 - y]
const forward = ["tunnel", "flat", "nozzle", "wall", "road-return"]
const errors = []

async function witness(name, input, file) {
  const viewport = input === "touch" ? {width: 390, height: 844} : {width: 1280, height: 920}
  const context = await browser.newContext({viewport, hasTouch: input === "touch", reducedMotion: "reduce"})
  const page = await context.newPage()
  page.setDefaultTimeout(35000)
  page.on("pageerror", error => errors.push(error.message))
  const press = locator => input === "touch" ? locator.tap() : input === "keyboard" ? locator.press("Enter") : locator.click()
  const open = async details => {
    if (await details.getAttribute("open") === null) await press(details.locator(":scope > summary"))
  }
  const chooseNinth = async () => {
    await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    await open(page.locator("#at-rest-things"))
    await press(page.locator("#at-rest-choice-ninth-perch"))
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
    await page.evaluate(() => new Promise(done => requestAnimationFrame(() => requestAnimationFrame(done))))
  }

  assert.equal((await page.goto(entrance)).status(), 200)
  const profile = page.locator(".phx-connected #steward-profile")
  await profile.waitFor()
  await open(profile)
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(name)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([page.waitForNavigation({waitUntil: "domcontentloaded"}),
    press(form.locator('[name="profile[action]"][value="return"]'))])
  await chooseNinth()
  const panel = page.locator("#at-rest-conjoint")
  const chart = name => panel.locator(`[data-conjoint-action="${name}"]`)
  const summary = panel.locator(":scope > summary")
  const circuit = panel.locator("[data-conjoint-circuit]")
  const circuitAction = name => circuit.locator(`[data-circuit-read="${name}"]`)
  const hook = page.locator("#at-rest-hook")
  const snapshot = () => hook.evaluate(el => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    const {center, yaw, elevation, range, zoom} = app.model.view
    return {standing: app.context.standing, acquired: app.context.restep.acquired,
      receiver: app.context.receiver_revision, source: app.context.selected.source,
      camera: [center.toArray(), yaw, elevation, range, zoom]}
  })
  const signed = () => hook.evaluate(el => {
    const view = window.liveSocket.owner(el).getHook(el).appliance.conjointRegard
    return {opening: view.measurement.local_opening, sacral: view.measurement.local_sacral, token: view.token}
  })
  const send = data => hook.evaluate((el, data) => {
    const live = window.liveSocket.owner(el).getHook(el)
    const app = live.appliance
    return new Promise(resolve => live.pushEvent("at-rest-conjoint", {
      chart: app.conjointRegard.chart, token: app.conjointRegard.token, scope: app.context.scope,
      source: app.context.selected.source, revision: app.root.dataset.build,
      receiver_revision: app.context.receiver_revision, geometry_revision: app.context.geometry_revision,
      local_reference: app.conjointRegard.measurement?.local_opening?.reference, ...data
    }, resolve))
  }, data)
  const readChart = async name => {
    await panel.and(page.locator(`[data-chart="${name}"]`)).waitFor()
    return signed()
  }
  const ids = () => circuit.locator("[data-leg]").evaluateAll(rows => rows.map(row => row.dataset.leg))
  const initial = await snapshot()
  await open(panel)
  const a = await readChart("A")
  assert.equal(a.sacral.file.id, file)
  assert.equal(a.sacral.frame, a.opening.frame)
  assert.deepEqual(a.sacral.file, a.opening.file)
  assert.equal(a.sacral.originating_pinning, null)
  assert.equal(a.sacral.common_tunneling, null)
  assert.equal(a.sacral.acquired_landing, null)
  assert.notDeepEqual(a.sacral.left_hip.native, a.sacral.right_hip.native)
  assert.notDeepEqual(a.sacral.sacral.native, a.sacral.groundward.native)
  const prepared = a.sacral.prepared_tunneling
  assert.equal(prepared.entry.source, a.opening.here.source)
  assert.equal(prepared.exit.source, a.opening.two.source)
  assert.equal(prepared.occupied, null)
  for (const face of [prepared.entry, prepared.exit]) {
    assert.ok(face.elected_ray.inside && face.elected_ray.parameter > 0)
    assert.ok(face.center_reverse.parameter < 0)
    assert.equal(face.exterior.inside, false)
  }
  near(a.sacral.support.support_minimum, -0.027539882582141254)
  assert.equal(a.opening.new_occupancy, 0)
  assert.equal(a.opening.material_receipt, null)
  near(a.opening.fifth.here_to_two_alignment, 0)
  a.opening.fifth.here_to_two_offsets.forEach((value, i) => near(value, [-0.605, -0.645][i]))
  assert.equal(a.opening.fifth.receiving_pair, null)
  const [band] = a.opening.fifth.transverse_pair.bands
  assert.equal(a.opening.fifth.transverse_pair.bands.length, 1)
  near(band.width, 1.455952433670218)
  close(band.parameters, [2.605, 2.645])
  assert.ok(band.exit_margin > 0)
  const facing = a.opening.aperture_facing
  const facingStatus = panel.locator("[data-conjoint-facing]")
  await facingStatus.waitFor({state: "visible"})
  assert.match(await facingStatus.textContent(), /Aperture Facing/)
  assert.equal(facing.width_preserved, true)
  close([facing.squares.wall.width, facing.receiving.width, facing.stock.width], [4, 4, 3])
  close(facing.facing.pivot, [3, 1.1, -1])
  near(facing.stock.upper_from_seat, 0.025)
  near(facing.stock.diagonal_excess, 0.6213203435596426)
  assert.equal(facing.stock.supports.installed, null)
  assert.deepEqual(facing.stock.supports.references.map(row => row.rim_vertex), [4, 12, 20, 28])
  for (const row of facing.stock.supports.references) close(row.placed_reference, a.opening.fifth.exit.outer[row.rim_vertex])
  assert.equal(facing.approach.aperture.wall[0].status, "outside_face")
  close(facing.approach.aperture.wall[0].uv, [1.111111111111111, 1.1325])
  near(facing.approach.aperture.above_wall, 0.53)
  assert.equal(facing.approach.aperture.two[0].status, "inside")
  assert.equal(facing.approach.aperture.through_along, null)
  assert.equal(facing.authored.aperture.through_along, null)
  assert.equal(facing.approach.stock.pair, null)
  assert.equal(facing.inter_ship_passage, null)
  assert.equal(facing.approach.stock.entry[0].status, "parallel")
  near(facing.approach.stock.entry[0].offset, 0.605)
  near(facing.approach.stock.exit[0].offset, -0.645)
  assert.match(await facingStatus.textContent(), /Table stock parallel · 0.605 u/)


  await open(circuit)
  await circuit.locator('[data-leg="road-return"]').waitFor()
  assert.deepEqual(await ids(), forward)
  await press(circuitAction("reverse"))
  await circuit.getByText("View A · reverse", {exact: true}).waitFor()
  assert.deepEqual(await ids(), [...forward].reverse())
  await press(circuitAction("one"))
  await circuit.getByText("Saved references in View A", {exact: true}).waitFor()
  const {ledger} = await send({action: "references", references: ["one", "two"]})
  assert.equal(ledger.file.id, file)
  assert.equal(ledger.condition.if, "seated")
  assert.equal(ledger.condition.then, "return")
  assert.equal(ledger.condition.count, 2)
  assert.equal(ledger.human_importance, null)
  assert.equal(ledger.receipt, null)
  near(ledger.stringing.extent, 1.5)
  near(ledger.chaining.developed_reserved + ledger.chaining.developed_remaining, ledger.chaining.developed_available)
  close(ledger.balances.B.from.point, toB(ledger.balances.A.from.point))
  close(ledger.balances.B.toward.point, toB(ledger.balances.A.toward.point))
  assert.deepEqual(ledger.balances.A.signed_developed_interval, ledger.balances.B.signed_developed_interval)
  const {ledger: reverse} = await send({action: "references", references: ["two", "one"]})
  assert.deepEqual(reverse.balances.A.signed_developed_interval, [...ledger.balances.A.signed_developed_interval].reverse())
  assert.deepEqual(reverse.balances.A.from, ledger.balances.A.toward)
  assert.deepEqual(reverse.condition, ledger.condition)

  for (const extra of [{references: ["one", "one"]}, {references: ["one", "other"]},
    {local_reference: "foreign"}, {chart: "B"}, {receiver_revision: []}]) {
    assert.ok((await send({action: "references", references: ["one", "two"], ...extra})).refusal)
  }
  assert.ok((await send({action: "circuit", direction: "sideways"})).refusal)
  await press(chart("B"))
  const b = await readChart("B")
  await circuit.getByText("Saved references in View B", {exact: true}).waitFor()
  assert.deepEqual(await ids(), [...forward].reverse())
  for (const id of ["left_hip", "right_hip", "sacral", "groundward", "voicing_mouth"]) {
    close(b.sacral[id].native, a.sacral[id].native)
    close(b.sacral[id].signed, toB(a.sacral[id].signed))
  }
  assert.equal(b.sacral.frame, a.sacral.frame)
  a.sacral.prepared_tunneling.through.forEach((p, i) => close(b.sacral.prepared_tunneling.through[i], toB(p)))
  const [reciprocal] = b.opening.fifth.transverse_pair.bands
  for (const office of ["from", "entry", "exit"]) close(reciprocal[office], toB(band[office]))
  close(reciprocal.parameters, band.parameters)
  const facingB = b.opening.aperture_facing
  close(facingB.facing.pivot, toB(facing.facing.pivot))
  close(facingB.stock.placed_anchor, toB(facing.stock.placed_anchor))
  facing.squares.wall.corners.forEach((point, i) => close(facingB.squares.wall.corners[i], toB(point)))
  close(facingB.approach.aperture.wall[0].point, toB(facing.approach.aperture.wall[0].point))
  assert.equal(facingB.approach.aperture.through_along, null)
  close(facingB.stock.supports.references[0].placed_reference, toB(facing.stock.supports.references[0].placed_reference))

  await press(chart("A"))
  assert.deepEqual((await readChart("A")).sacral, a.sacral)
  await press(circuit.locator("[data-circuit-return]"))
  await circuit.and(page.locator(":not([open])")).waitFor({state: "visible"})
  if (input !== "touch") assert.ok(await circuit.locator(":scope > summary").evaluate(el => el === document.activeElement))
  await press(chart("return"))
  await panel.and(page.locator(":not([open])")).waitFor({state: "visible"})
  if (input !== "touch") assert.ok(await summary.evaluate(el => el === document.activeElement))
  assert.deepEqual(await snapshot(), initial)
  assert.ok((await send({action: "circuit", direction: "forward", token: a.token, chart: "A"})).refusal)
  await page.reload({waitUntil: "domcontentloaded"})
  await chooseNinth()
  await open(panel)
  const reloaded = await readChart("A")
  assert.deepEqual(reloaded.sacral, a.sacral)
  assert.deepEqual(reloaded.opening.fifth, a.opening.fifth)
  assert.deepEqual(reloaded.opening.aperture_facing, facing)
  const {ledger: reloadedLedger} = await send({action: "references", references: ["one", "two"]})
  assert.deepEqual(reloadedLedger, ledger)
  let pending = null
  if (input === "keyboard") {
    await press(chart("return"))
    const room = page.locator("#at-rest-rooming-fashion")
    await open(room)
    const two = room.locator('[data-rooming-fashion="two"]')
    await two.and(page.locator(":enabled")).waitFor()
    await press(two)
    await open(room.locator("details").filter({has: page.getByText("Particular Pocketing", {exact: true})}))
    const button = room.locator('[data-rooming-fashion="pending"]')
    await button.and(page.locator(":enabled")).waitFor()
    await press(button)
    await room.getByText("PENDING UN-BUTTONING appointed at locality TWO.", {exact: true}).waitFor()
    const record = await hook.evaluate(el => {
      const {roomingFashion} = window.liveSocket.owner(el).getHook(el).appliance
      return roomingFashion.reading.record
    })
    assert.equal(record.pending.turn, 0)
    assert.equal(record.pending.mountedPin, null)
    assert.equal(record.election, null)
    assert.equal(record.lastAcquisition, null)
    assert.deepEqual((await snapshot()).standing, initial.standing)
    pending = {turn: record.pending.turn, mountedPin: record.pending.mountedPin, elected: false}
    await press(room.locator('[data-rooming-fashion="return"]'))
    assert.ok(await room.locator(":scope > summary").evaluate(el => el === document.activeElement))
  }
  await context.close()
  return {input, file, frame: a.sacral.frame, circuit: forward, ledger,
    sacral: [a.sacral, b.sacral], transverse: [band, reciprocal], parallelOffsets: a.opening.fifth.here_to_two_offsets,
    facing: [facing, facingB].map(row => ({width: row.width, pivot: row.facing,
      wall: row.approach.aperture.wall[0], aboveWall: row.approach.aperture.above_wall,
      authoredWall: row.authored.aperture.wall, approach: row.approach.aperture.through_along,
      stock: row.approach.stock, supportReferences: row.stock.supports})),
    exactReturn: true, exactReload: true, pending}
}

try {
  const a = await witness(fixture.first, "pointer", "garden-notes")
  const b = await witness(fixture.second, "touch", "garden-log")
  const keyboard = await witness(fixture.second, "keyboard", "garden-log")
  assert.notEqual(a.frame, b.frame)
  assert.equal(b.frame, keyboard.frame)
  assert.deepEqual(errors, [])
  const checks = [a, b].map(({frame, ...evidence}) => {
    delete evidence.ledger.frame
    delete evidence.ledger.receiver
    for (const read of evidence.sacral) delete read.frame
    return evidence
  })
  await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({build, checks,
    keyboard: {exactReload: keyboard.exactReload, pending: keyboard.pending}}, null, 2) + "\n")
  console.log("Independent transverse, sacral, circuit and paired accounts passed pointer, touch and keyboard")
} finally {
  await browser.close()
}
