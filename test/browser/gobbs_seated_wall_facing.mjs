import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_SEATED_FIXTURE, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const near = (a, b) => assert.ok(Math.abs(a - b) < 1e-9, `${a} ≠ ${b}`)
const pointB = ([x, y, z]) => [x + 3, z + 5.02, 0.4 - y]
const pointNear = (a, b) => a.forEach((value, index) => near(value, b[index]))
const errors = []

try {
  const page = await browser.newPage({viewport: {width: 1280, height: 920}, reducedMotion: "reduce"})
  page.setDefaultTimeout(35000)
  page.on("pageerror", error => errors.push(error.message))
  const open = async details => {
    if (await details.getAttribute("open") === null) await details.locator(":scope > summary").click()
  }
  const chooseNinth = async () => {
    await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    await open(page.locator("#at-rest-things"))
    await page.locator("#at-rest-choice-ninth-perch").click()
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
  }

  assert.equal((await page.goto(entrance)).status(), 200)
  await open(page.locator(".phx-connected #steward-profile"))
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(fixture.visitor)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([page.waitForNavigation({waitUntil: "domcontentloaded"}),
    form.locator('[name="profile[action]"][value="return"]').click()])
  await chooseNinth()

  const panel = page.locator("#at-rest-conjoint")
  const hook = page.locator("#at-rest-hook")
  const wallPanel = panel.locator("[data-seated-wall]")
  const chart = name => panel.locator(`[data-conjoint-action="${name}"]`)
  const local = async name => {
    await page.locator(`#at-rest-conjoint[data-chart="${name}"]`).waitFor()
    return hook.evaluate(el => window.liveSocket.owner(el).getHook(el).appliance.conjointRegard.measurement.local_opening)
  }
  const send = (event, input) => hook.evaluate((el, {event, input}) => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    const current = app.conjointRegard
    return new Promise(resolve => app.sendPreference(event, {
      source: app.context.selected.source, revision: app.root.dataset.build,
      token: current.token, chart: current.chart,
      local_reference: current.measurement?.local_opening?.reference, ...input
    }, resolve))
  }, {event, input})
  const view = () => hook.evaluate(el => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    const {center, yaw, elevation, range, zoom} = app.model.view
    return {camera: [center.toArray(), yaw, elevation, range, zoom],
      standing: app.context.standing, receiver: app.context.receiver_revision}
  })

  await open(panel)
  const unelected = await local("A")
  assert.equal(unelected.wall_facing, null)
  assert.ok((await send("at-rest-conjoint", {action: "elect-wall", order: ["one", "two"],
    local_reference: "different File"})).refusal)
  assert.ok((await send("at-rest-conjoint", {action: "elect-wall", order: ["two", "one"]})).refusal)
  await open(wallPanel)
  await wallPanel.locator("[data-wall-elect]").click()
  await page.locator('#at-rest-conjoint:not([open])').waitFor()
  await open(panel)
  await open(wallPanel)
  const a = await local("A")
  const wall = a.wall_facing
  assert.ok(wall, "the elected WEDGE must bind the seated Facing")
  assert.equal(wall.reference, JSON.parse(await wallPanel.locator("[data-wall-registration]").textContent()).reference)
  assert.equal(wall.file.id, "garden-log")
  assert.equal(wall.frame, a.frame)
  assert.deepEqual(wall.phase, a.seventh.phase)
  assert.deepEqual(wall.through.order, ["ONE", "TWO"])
  assert.equal(wall.through.aperture.wall[0].status, "outside_face")
  assert.equal(wall.through.aperture.two[0].status, "inside")
  assert.equal(wall.through.aperture.through_along, null)
  assert.deepEqual(wall.four_squares.map(square => square.corners.length), [4, 4, 4, 4])
  near(wall.width, 4)
  near(wall.inverse_residual, 0)
  near(wall.through.from[1], wall.through.toward[1])
  near(a.fifth.here_to_two_offsets[0], -0.605)
  near(a.fifth.depth, 0.04)
  near(a.fifth.transverse_pair.bands[0].width, 1.455952433670218)
  assert.ok(a.holding_zeroes.head.point && a.holding_zeroes.tail.point)
  assert.equal(wall.particular, null)
  assert.equal(wall.actual_tail_pinning, null)
  assert.equal(wall.receipt, null)
  assert.equal(wall.tone, null)
  assert.equal(wall.new_occupancy, 0)

  const entry = await view()
  await chart("B").click()
  const b = (await local("B")).wall_facing
  assert.equal(b.reference, wall.reference)
  assert.deepEqual(b.wedge, wall.wedge)
  pointNear(b.pivot.pivot, pointB(wall.pivot.pivot))
  pointNear(b.through.aperture.wall[0].point, pointB(wall.through.aperture.wall[0].point))
  pointNear(b.through.aperture.two[0].point, pointB(wall.through.aperture.two[0].point))
  b.wall.corners.forEach((point, i) => pointNear(point, pointB(wall.wall.corners[i])))
  await chart("A").click()
  assert.deepEqual((await local("A")).wall_facing, wall)
  await chart("return").click()
  assert.deepEqual(await view(), entry)

  const harbor = page.locator("[data-docent-furnishing]")
  const field = key => harbor.locator(`[data-en-ex-${key}]`)
  const control = key => harbor.locator(`[data-docent="furnishing-${key}"]`)
  const visit = async pattern => {
    await open(page.locator("#at-rest-understage"))
    await open(harbor.locator("[data-en-harbor]"))
    await open(harbor.locator("[data-en-exchange]"))
    await field("invitation").fill(fixture.invitation)
    await control("ex-metadata").click()
    await field("status").getByText(pattern).waitFor()
  }

  await visit(/Private Regard/)
  const metadata = await send("at-rest-harbor-exchange",
    {action: "metadata", purpose: "harbor-regard", invitation: fixture.invitation})
  assert.equal(metadata.review.elected_facing, wall.reference)
  assert.equal(metadata.receipt, null)
  assert.ok((await send("at-rest-harbor-exchange", {action: "metadata", purpose: "harbor-regard",
    invitation: fixture.invitation + "bad"})).refusal)

  await visit(/Private Regard/)
  await control("ex-receive-hailing").click()
  await field("status").getByText(/this one Hailing received/).waitFor()
  const receipt = JSON.parse(await field("result").textContent())
  const {issuing, receiving} = receipt.reseating
  assert.deepEqual(issuing.order, ["THREE", "FOUR"])
  assert.deepEqual(receiving.order, ["ONE", "TWO"])
  assert.equal(issuing.file.id, "garden-notes")
  assert.equal(issuing.particular, fixture.selected)
  assert.equal(issuing.condition.if, "seated")
  assert.equal(issuing.condition.then, "return")
  assert.deepEqual(issuing.appointments, {})
  assert.equal(issuing.accounts.stringing.extent, 1.5)
  assert.equal(issuing.accounts.selected_j06.extent, 6)
  assert.equal(issuing.accounts.chaining, null)
  assert.equal(receiving.facing.reference, b.reference)
  assert.equal(receiving.facing.file.id, "garden-log")
  assert.equal(receiving.facing.receipt, null)
  assert.deepEqual(Object.keys(receiving.footing_courses).sort(), ["ALONGSIDE WITH TOWARD", "FROM WITHIN"])
  assert.equal(receipt.mounted, null)
  assert.equal((await view()).standing.turn, 0)
  await control("harbor-return").click()

  await page.reload({waitUntil: "domcontentloaded"})
  await chooseNinth()
  await open(panel)
  assert.deepEqual((await local("A")).wall_facing, wall)
  await chart("return").click()
  await visit(/this one Hailing received/)
  assert.deepEqual(JSON.parse(await field("result").textContent()), receipt)
  assert.deepEqual(errors, [])

  await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({
    build, route: "/machine/at-rest", view: "authenticated Chromium pointer",
    wall: {width: wall.width, pivot: wall.pivot, bounds: wall.wall.corners,
      neutralHit: wall.through.aperture.wall[0], savedTwo: wall.through.aperture.two[0],
      through_along: wall.through.aperture.through_along, localSquares: wall.four_squares.length,
      inverseResidual: wall.inverse_residual},
    table: {entryOffset: a.fifth.here_to_two_offsets[0], depth: a.fifth.depth,
      transverse: a.fifth.transverse_pair.bands[0]},
    controls: {unelected: true, foreignReference: true, reversedElection: true, alteredInvitation: true, chartInverse: true,
      exactReturn: true, reload: true},
    reciprocal: {issuing: issuing.order, receiving: receiving.order, authoredAppointments: issuing.appointments,
      condition: issuing.condition, stringingExtent: issuing.accounts.stringing.extent,
      selectedJ06: issuing.accounts.selected_j06, footingCourses: receiving.footing_courses},
    holds: {turn: 0, receipt: wall.receipt, tail: wall.actual_tail_pinning, occupied: wall.new_occupancy,
      tone: wall.tone, mounted: receipt.mounted}
  }, null, 2) + "\n")
} finally {
  await browser.close()
}
