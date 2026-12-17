import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_HERE_FIXTURE, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const errors = []
const near = (a, b) => assert.ok(Math.abs(a - b) < 1e-9, `${a} ≠ ${b}`)
const point = ([x, y, z]) => [x + 3, z + 5.02, 0.4 - y]
const vector = ([x, y, z]) => [x, z, -y]
const close = (a, b) => a.forEach((value, i) => near(value, b[i]))
const cross = ([x,y,z], [i,j,k]) => [y*k-z*j, z*i-x*k, x*j-y*i]

async function approach(name, input) {
  const viewport = input === "touch" ? {width: 390, height: 844} : {width: 1280, height: 920}
  const context = await browser.newContext({viewport, hasTouch: input === "touch", reducedMotion: "reduce"})
  const page = await context.newPage()
  page.setDefaultTimeout(35000)
  page.on("pageerror", error => errors.push(error.message))
  const use = locator => input === "touch" ? locator.tap() : input === "keyboard" ? locator.press("Enter") : locator.click()
  const open = async details => {
    if (await details.getAttribute("open") === null) await use(details.locator(":scope > summary"))
  }
  const recover = async () => {
    await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    await open(page.locator("#at-rest-things"))
    await use(page.locator("#at-rest-choice-ninth-perch"))
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
    await page.evaluate(() => new Promise(done => requestAnimationFrame(() => requestAnimationFrame(() => done()))))
  }
  assert.equal((await page.goto(entrance)).status(), 200)
  const profile = page.locator(".phx-connected #steward-profile")
  await profile.waitFor()
  await open(profile)
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(name)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([page.waitForNavigation({waitUntil: "domcontentloaded"}),
    use(form.locator('[name="profile[action]"][value="return"]'))])
  await recover()
  const panel = page.locator("#at-rest-conjoint")
  const summary = panel.locator(":scope > summary")
  const hook = page.locator("#at-rest-hook")
  const control = action => panel.locator(`[data-conjoint-action="${action}"]`)
  const read = () => hook.evaluate(el => {
    const {conjointRegard} = window.liveSocket.owner(el).getHook(el).appliance
    return {packet: conjointRegard.measurement?.local_opening ?? null, token: conjointRegard.token,
      sections: conjointRegard.measurement?.sections.map(({id}) => id)}
  })
  const wait = chart => page.waitForFunction(chart => {
    const el = document.querySelector("#at-rest-hook")
    const regarded = window.liveSocket.owner(el).getHook(el).appliance.conjointRegard
    return regarded?.token && regarded.chart === chart
  }, chart)
  const enter = async () => { await open(panel); await wait("A"); return read() }
  const snapshot = () => hook.evaluate(el => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    const {center, yaw, elevation, range, zoom} = app.model.view
    return {standing: app.context.standing, acquired: app.context.restep.acquired,
      receiver: app.context.receiver_revision, source: app.context.selected.source,
      camera: [center.toArray(), yaw, elevation, range, zoom]}
  })
  const send = data => hook.evaluate((el, data) => {
    const live = window.liveSocket.owner(el).getHook(el)
    const app = live.appliance
    return new Promise(resolve => live.pushEvent("at-rest-conjoint", {
      action: "B", token: app.conjointRegard.token, scope: app.context.scope,
      source: app.context.selected.source, revision: app.root.dataset.build,
      geometry_revision: app.context.geometry_revision, receiver_revision: app.context.receiver_revision,
      ...data
    }, resolve))
  }, data)
  const leave = async () => {
    await use(control("return"))
    await page.waitForFunction(() => !document.querySelector("#at-rest-conjoint").open)
    if (input !== "touch") assert.ok(await summary.evaluate(el => document.activeElement === el))
  }
  return {context, page, recover, read, enter, snapshot, send, leave,
    regard: async chart => { await use(control(chart)); await wait(chart); return read() }}
}

function checked(a, b, file) {
  assert.equal(a.chart, "A")
  assert.equal(b.chart, "B")
  assert.equal(a.file.id, file)
  for (const key of ["frame", "holding", "file", "folder_path", "saved_revision", "reference", "turn"]) {
    assert.deepEqual(b[key], a[key], key)
  }
  assert.deepEqual(a.route, ["NINTH", "SEVENTH", "FIFTH", "TWO"])
  assert.equal(a.turn, 0)
  for (const p of [a, b]) {
    for (const key of ["prospective", "material_receipt", "tone"]) assert.equal(p[key], null)
    assert.equal(p.new_occupancy, 0)
    const [first, second, , fourth] = p.receiver.corners
    for (const corner of [second, fourth]) {
      near(Math.hypot(...corner.map((value, i) => value - first[i])), 4)
    }
    near(p.receiver.inverse_residual, 0)
    near(p.road.inverse_residual, 0)
    near(p.fifth.depth, 0.04)
    near(p.fifth.here_to_two_alignment, 0)
    for (const ring of [p.fifth.entry, p.fifth.exit]) {
      assert.ok(ring.area > 0)
      for (const points of [ring.outer, ring.inner]) close(points.at(0), points.at(-1))
      const [cut] = ring.rim_cut
      assert.equal(ring.rim_cut.length, 1)
      near(cut.length, 1.455952434)
    }
    close(p.fifth.entry.outward, p.fifth.direction.map(value => -value))
    close(p.fifth.exit.outward, p.fifth.direction)
    near(p.fifth.entry.area, p.fifth.exit.area)
    assert.equal(p.fifth.receiving_pair, null)
    near(p.holding_zeroes.separation, 2)
    const [edgeStart, edgeEnd] = p.holding_zeroes.tail.edge
    near(Math.hypot(...edgeEnd.map((d,i) => d - edgeStart[i])), 0.12)
    assert.equal(p.holding_zeroes.tail.actual_pinning, null)
  }
  close(b.here.point, point(a.here.point))
  close(b.two.point, point(a.two.point))
  b.receiver.corners.forEach((p, i) => close(p, point(a.receiver.corners[i])))
  b.seventh.corners.forEach((p, i) => close(p, point(a.seventh.corners[i])))
  close(b.fifth.direction, vector(a.fifth.direction))
  for (const boundary of ["entry", "exit"]) {
    for (const ring of ["outer", "inner"]) {
      b.fifth[boundary][ring].forEach((p, i) => close(p, point(a.fifth[boundary][ring][i])))
    }
    b.fifth[boundary].rim_cut.forEach(({ends, length}, i) => {
      const other = a.fifth[boundary].rim_cut[i]
      near(length, other.length)
      ends.forEach((end, j) => close(end, point(other.ends[j])))
    })
  }
  for (const office of ["head", "tail"]) close(b.holding_zeroes[office].point, point(a.holding_zeroes[office].point))
  assert.deepEqual(b.road.native, a.road.native)
  assert.equal(b.road.registration, a.road.registration)
  b.road.signed.forEach((q, i) => close(q, point(a.road.signed[i])))
  const ids = a.road.letters.map(letter => letter.id)
  assert.equal(new Set(ids).size, 25)
  assert.equal(a.road.letters.map(letter => letter.letter).join(""), "THEPUBLICSITUATIONMACHINE")
  assert.deepEqual(a.road.opening, ids.slice(0, 9))
  assert.deepEqual(a.road.broad, ids.slice(3, 18))
  assert.equal(a.road.twist, ids[17])
  assert.deepEqual(a.road.return_line, ids.slice(18))
  for (const [i, letter] of a.road.letters.entries()) {
    const other = b.road.letters[i]
    assert.equal(other.id, letter.id)
    assert.deepEqual(other.address, letter.address)
    for (const end of ["from", "toward"]) {
      close(other[end].point, point(letter[end].point))
      other[end].basis.forEach((axis, j) => close(axis, vector(letter[end].basis[j])))
      const [first, second, third] = other[end].basis
      close(cross(first, second), third)
    }
  }
  const operands = p => ({
    chart: p.chart, here: p.here, two: p.two, bearing: p.bearing,
    receiver: p.receiver, ninth: p.ninth, seventh: p.seventh,
    tableDirection: p.fifth.direction,
    tableEntryOutward: p.fifth.entry.outward, tableExitOutward: p.fifth.exit.outward,
    tableEntryCut: p.fifth.entry.rim_cut, tableExitCut: p.fifth.exit.rim_cut,
    head: p.holding_zeroes.head,
    tail: {point: p.holding_zeroes.tail.point, edge: p.holding_zeroes.tail.edge,
      source: p.holding_zeroes.tail.source, actualPinning: p.holding_zeroes.tail.actual_pinning},
    roadStations: [0, 3, 8, 17, 18, 24].map(index => p.road.letters[index])
  })
  return {file: a.file, developed: a.road.developed, closureGap: a.road.closure_gap,
    nativeLetterCount: ids.length, addressOrder: ids, table: {depth: a.fifth.depth, area: a.fifth.entry.area,
      source: a.fifth.source, hereToTwoAlignment: a.fifth.here_to_two_alignment}, turn: a.turn,
    prospective: a.prospective, materialReceipt: a.material_receipt, newOccupancy: a.new_occupancy, tone: a.tone,
    maximumInverseResidual: Math.max(b.receiver.inverse_residual, b.road.inverse_residual),
    operands: [operands(a), operands(b)]}
}

try {
  const evidence = {build, profiles: []}
  let previous
  for (const [name, input, file] of [[fixture.first, "pointer", "garden-notes"], [fixture.second, "touch", "garden-log"]]) {
    const witness = await approach(name, input)
    const before = await witness.snapshot()
    const {packet: a, token, sections} = await witness.enter()
    assert.deepEqual(sections.slice(-3), ["local-opening", "local-table-entry", "local-table-exit"])
    const {packet: b} = await witness.regard("B")
    const measured = checked(a, b, file)
    assert.deepEqual((await witness.regard("A")).packet, a)
    assert.deepEqual(await witness.snapshot(), before)
    assert.match((await witness.send({receiver_revision: []})).refusal, /current signed NINTH/)
    if (previous) {
      assert.notEqual(a.frame, previous.frame)
      assert.notEqual(a.reference, previous.reference)
      assert.match((await witness.send({token: previous.token})).refusal, /Elect the current View A/)
    }
    await witness.leave()
    assert.deepEqual(await witness.snapshot(), before)
    assert.match((await witness.send({token})).refusal, /Elect the current View A/)
    await witness.page.reload({waitUntil: "domcontentloaded"})
    await witness.recover()
    assert.deepEqual((await witness.enter()).packet, a)
    if (previous) {
      assert.match((await witness.send({local_reference: previous.reference})).refusal, /exact local HERE/)
    }
    await witness.leave()
    evidence.profiles.push({...measured, input, exactReturn: true, reloaded: true})
    previous = {...a, token}
    await witness.context.close()
  }
  const stale = await approach(fixture.stale, "keyboard")
  const before = await stale.snapshot()
  assert.equal((await stale.enter()).packet, null)
  await stale.leave()
  assert.deepEqual(await stale.snapshot(), before)
  await stale.context.close()
  assert.deepEqual(errors, [])
  evidence.refusals = ["foreign token", "foreign local reference", "foreign Holding", "unknown chart",
    "swapped receiver corner order", "stale receiver", "returned token", "replaced File draft"]
  await writeFile(process.env.PSM_EVIDENCE, JSON.stringify(evidence, null, 2) + "\n")
  console.log(JSON.stringify({build, verifiedProfiles: evidence.profiles.length, refusals: evidence.refusals}))
} finally {
  await browser.close()
}
