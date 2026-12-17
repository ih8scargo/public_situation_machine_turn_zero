import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"
import {fitmentTreadmillStep} from "../../../../assets/js/elementary_opening_fitment.js"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const route = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
assert.match(route, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[0-9a-f]{40}$/)
const fixture = JSON.parse(await readFile(process.env.PSM_SEATED_FIXTURE, "utf8"))
const profiles = JSON.parse(await readFile(process.env.PSM_HERE_FIXTURE, "utf8"))
assert.notEqual(profiles.first, fixture.visitor)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})

async function open(details) {
  if (await details.getAttribute("open") === null) await details.locator(":scope > summary").click()
}

async function enter(name) {
  const page = await browser.newPage({viewport: {width: 1280, height: 920}, reducedMotion: "reduce"})
  page.setDefaultTimeout(35000)
  assert.equal((await page.goto(route)).status(), 200)
  await open(page.locator(".phx-connected #steward-profile"))
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(name)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([page.waitForNavigation({waitUntil: "domcontentloaded"}),
    form.locator('[name="profile[action]"][value="return"]').click()])
  await chooseNinth(page)
  return page
}

async function chooseNinth(page) {
  await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
  await open(page.locator("#at-rest-things"))
  await page.locator("#at-rest-choice-ninth-perch").click()
  await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
}

async function standing(page) {
  return page.locator("#at-rest-hook").evaluate(el => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    const model = app.model.view
    return {standing: app.context.standing, receiver: app.context.receiver_revision,
      view: [model.center.toArray(), model.yaw, model.elevation, model.range, model.zoom]}
  })
}

async function opening(page, chart) {
  await page.locator(`#at-rest-conjoint[data-chart="${chart}"]`).waitFor()
  await page.waitForFunction((side) => {
    const element = document.querySelector("#at-rest-hook")
    const regard = window.liveSocket.owner(element).getHook(element).appliance.conjointRegard
    return regard.measurement?.local_opening?.chart === side
  }, chart)
  return page.locator("#at-rest-hook").evaluate(el =>
    window.liveSocket.owner(el).getHook(el).appliance.conjointRegard.measurement.local_opening)
}

async function receiving() {
  const page = await enter(fixture.visitor)
  const panel = page.locator("#at-rest-conjoint")
  await open(panel)
  const original = await standing(page)
  const a = await opening(page, "A")
  const c = a.receiving_course
  assert.ok(a.wall_facing && c, "Use the exact elected B seated fixture")
  assert.equal(c.binding.turn, 0)
  assert.equal(c.receipt, null)
  assert.equal(c.new_occupancy, 0)
  assert.equal(c.sequence.bound_intervals, null)
  assert.equal(c.positions.walls.through_along, null)
  await panel.locator('[data-conjoint-action="B"]').click()
  const b = await opening(page, "B")
  assert.equal(b.receiving_course.reference, c.reference)
  await panel.locator('[data-conjoint-action="A"]').click()
  assert.deepEqual((await opening(page, "A")).receiving_course, c)
  await panel.locator('[data-conjoint-action="return"]').click()
  assert.deepEqual(await standing(page), original)

  await open(page.locator("#at-rest-understage"))
  const harbor = page.locator("[data-docent-furnishing]")
  await open(harbor.locator("[data-en-harbor]"))
  await open(harbor.locator("[data-en-exchange]"))
  await harbor.locator("[data-en-ex-invitation]").fill(fixture.invitation)
  await harbor.locator('[data-docent="furnishing-ex-metadata"]').click()
  await harbor.locator("[data-en-ex-status]").getByText(/this one Hailing received/).waitFor()
  const hailing = JSON.parse(await harbor.locator("[data-en-ex-result]").textContent())
  assert.equal(hailing.reseating.receiving.facing.reference, a.wall_facing.reference)
  assert.equal(hailing.mounted, null)
  assert.ok(hailing.issuing.seams && hailing.receiving.seams)
  await harbor.locator('[data-docent="furnishing-harbor-return"]').click()
  await page.reload({waitUntil: "domcontentloaded"})
  await chooseNinth(page)
  await open(panel)
  assert.deepEqual((await opening(page, "A")).receiving_course, c)
  await page.close()
  return {
    here: a.here.point, two: a.two.point, road: a.road.native, roadDeveloped: a.road.developed,
    receiver: a.receiver, wall: a.wall_facing.wall, seam: a.wall_facing.pivot.seam,
    signedRoadB: b.road.signed, signedReceiverB: b.receiver,
    nativeApproach: c.positions.walls, nativeAuthored: a.aperture_facing.authored.aperture,
    bar: [c.bar.points[0], c.bar.points[2]], sequence: c.sequence.ordered,
    gauge: c.gauge.section, stock: c.positions.table_stock,
    reciprocal: {issuingPivot: hailing.issuing.seams.table_pivot, receivingPivot: hailing.receiving.seams.table_pivot,
      commonKind: hailing.purchase.kind, opticalSameForwardAddress: hailing.optical_course.same_forward_address,
      issuingOrder: hailing.reseating.issuing.order, receivingOrder: hailing.reseating.receiving.order,
      selectedBounds: hailing.bounds, purchaseB: hailing.receiving.purchase,
      transportedSectionB: hailing.receiving.traces.map(({from,toward,interval})=>({from,toward,interval}))},
    holdingZeros: Boolean(a.holding_zeroes.head.point && a.holding_zeroes.tail.point),
    exactReturnAndReload: true, turn: c.binding.turn, phase: c.binding.phase,
    materialReceipt: c.receipt, newOccupancy: c.new_occupancy
  }
}

async function tread() {
  const page = await enter(profiles.first)
  const original = await standing(page)
  const ask = (action, input = {}) => page.locator("#at-rest-hook").evaluate((el, [action, input]) => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    return new Promise(resolve => app.gaugeTreadmillEvent(action, input, resolve))
  }, [action, input])
  const ticks = []
  for (const direction of ["forward", "reverse"]) {
    const {ticket, course, refusal} = await ask("begin", {direction})
    assert.ok(ticket, refusal)
    assert.ok(course.source.turn > 0)
    const drive = fitmentTreadmillStep(course.drive, course.course, "working", course.tick_seconds, course.settings)
    assert.ok((await ask("step", {ticket, drive: course.drive})).refusal)
    assert.ok((await ask("step", {ticket: "unbound-ticket", drive})).refusal)
    const {tick} = await ask("step", {ticket, drive})
    assert.ok(tick)
    assert.equal(tick.station_arrival, null)
    assert.equal(tick.tick_id, course.tick_id)
    assert.deepEqual((await ask("read", {ticket})).tick, tick)
    assert.ok((await ask("step", {ticket, drive})).refusal)
    assert.equal((await ask("return", {ticket})).returned, true)
    assert.ok((await ask("read", {ticket})).refusal)
    assert.ok(tick.geometry_revision && tick.receiver_revision && tick.source.road_revision)
    ticks.push({direction, sourceTurn: tick.source.turn, station: tick.station.station, phase: tick.phase,
      signedScopePresent: true, roadLength: tick.course.length, tickSeconds: tick.tick_seconds,
      realized: tick.realized, roadPose: tick.road_pose, realizedPose: tick.realized_pose,
      roadSegment: tick.road_segment, gaugePose: tick.gauge_pose, comparisons: tick.filed_section_comparison,
      effectiveSeatBack: tick.realized_seat_back, arrival: tick.station_arrival})
  }
  assert.deepEqual(await standing(page), original)
  await page.close()
  return ticks
}

try {
  const receiver = await receiving()
  const ticks = await tread()
  // Export numerical operands only. Browser session, invitation and owner scopes stay private.
  await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({build, receiver, ticks}, null, 2) + "\n")
} finally {
  await browser.close()
}
