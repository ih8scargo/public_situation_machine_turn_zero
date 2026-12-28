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
const layout = process.env.PSM_BAR_LAYOUT || "pointer"
const viewport = {pointer: {width: 1280, height: 920}, touch: {width: 390, height: 844},
  keyboard: {width: 844, height: 390}}[layout]
const press = locator => layout === "touch" ? locator.tap() : layout === "keyboard" ? locator.press("Enter") : locator.click()


try {
  const page = await browser.newPage({viewport, hasTouch: layout === "touch", reducedMotion: "reduce"})
  page.setDefaultTimeout(35000)
  page.on("pageerror", error => errors.push(error.message))
  const open = async details => {
    if (await details.getAttribute("open") === null) await press(details.locator(":scope > summary"))
  }
  const chooseNinth = async () => {
    await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    await open(page.locator("#at-rest-things"))
    await press(page.locator("#at-rest-choice-ninth-perch"))
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
  }

  assert.equal((await page.goto(entrance)).status(), 200)
  await open(page.locator(".phx-connected #steward-profile"))
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(fixture.visitor)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([page.waitForNavigation({waitUntil: "domcontentloaded"}),
    press(form.locator('[name="profile[action]"][value="return"]'))])
  await chooseNinth()

  const panel = page.locator("#at-rest-conjoint")
  const hook = page.locator("#at-rest-hook")
  const wallPanel = panel.locator("[data-seated-wall]")
  const chart = name => panel.locator(`[data-conjoint-action="${name}"]`)
  const local = async name => {
    await page.locator(`#at-rest-conjoint[data-chart="${name}"]`).waitFor()
    return hook.evaluate(el => window.liveSocket.owner(el).getHook(el).appliance.conjointRegard.measurement.local_opening)
  }
  const send = (event, input) => page.evaluate(async ({event, input}) => {
    const deadline = performance.now() + 10000
    while (performance.now() < deadline) {
      const el = document.querySelector(".phx-connected #at-rest-hook")
      const app = el && window.liveSocket?.owner(el)?.getHook(el)?.appliance
      if (app?.context?.selected && app.conjointRegard) {
        const current = app.conjointRegard
        return new Promise(resolve => app.sendPreference(event, {
          source: app.context.selected.source, revision: app.root.dataset.build,
          token: current.token, chart: current.chart,
          local_reference: current.measurement?.local_opening?.reference, ...input
        }, resolve))
      }
      await new Promise(resolve => setTimeout(resolve, 25))
    }
    throw Error("The connected conjoint Regard did not restore its context")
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
  assert.equal(unelected.receiving_course, null)
  assert.ok((await send("at-rest-conjoint", {action: "elect-wall", order: ["one", "two"],
    local_reference: "different File"})).refusal)
  assert.ok((await send("at-rest-conjoint", {action: "elect-wall", order: ["two", "one"]})).refusal)
  await open(wallPanel)
  await press(wallPanel.locator("[data-wall-elect]"))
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

  const course = a.receiving_course
  const coursePanel = wallPanel.locator("[data-receiving-course]")
  await open(coursePanel)
  const framing = course.file_framing
  assert.match(await coursePanel.textContent(), /The File is the Projectioning Framing FOR THIS ONE discrete TURN/)
  assert.deepEqual(framing.from.folder, a.folder_path)
  assert.equal(framing.from.holding, wall.holding)
  assert.deepEqual(framing.toward.file, a.file)
  assert.equal(framing.toward.revision, a.saved_revision)
  assert.equal(framing.toward.term, wall.authored_revision)
  assert.equal(framing.predecessor, wall.wedge.from_occasion)
  assert.equal(framing.occasion, wall.wedge.toward_occasion)
  assert.equal(framing.projectioning.opening, a.reference)
  assert.equal(framing.projectioning.wall, wall.reference)
  assert.deepEqual(framing.direction.reverse_regarding, framing.direction.forward.slice().reverse())
  const here = course.here_here
  const pinning = course.pinning
  assert.deepEqual(pinning.address, wall.wedge.address)
  assert.equal(pinning.fitted_opening, null)
  assert.equal(pinning.directed_yt_toward_xt, null)
  assert.deepEqual(pinning.signed_wall.reverse_regarding.signed_depths,
    [...pinning.signed_wall.xt_toward_yt.signed_depths].reverse())
  assert.match(await coursePanel.textContent(), /Prepared PINNING comparison.*Installed common opening held/)
  assert.deepEqual(here.file, framing.toward.file)
  assert.deepEqual(here.receiving.address, wall.wedge.address)
  assert.equal(here.road, a.road.registration)
  assert.deepEqual(here.comparison.forward.from, here.comparison.reverse.toward)
  assert.deepEqual(here.comparison.forward.toward, here.comparison.reverse.from)
  here.comparison.forward.signed.forEach((offset, axis) => near(offset + here.comparison.reverse.signed[axis], 0))
  assert.equal(here.installed_disk, null)
  const herePanel = coursePanel.locator("[data-here-here]")
  const hereStatus = herePanel.locator("[data-here-here-reading]")
  const feltFrom = herePanel.locator("[data-here-here-from]")
  const direction = herePanel.locator("[data-here-here-direction]")
  const returnFromHere = herePanel.locator("[data-here-here-return]")
  const chooseFeeling = choice => press(herePanel.locator(`[data-here-here-choice="${choice}"]`))
  const regardDirection = async value => {
    if (layout === "keyboard") await direction.press(value === "forward" ? "Home" : "End")
    else await direction.selectOption(value)
    assert.equal(await direction.inputValue(), value)
  }
  const sourceRead = await hereStatus.textContent()
  const sourceView = await view()
  assert.equal(await herePanel.locator("[data-here-here-medium]").textContent(),
    "Established comparison · MEDIUM CASE · MEDIUM SHOE · STEADY PLUS STEADY")
  await chooseFeeling("snug")
  assert.match(await feltFrom.textContent(), /^RE-REFERENCE FROM A LITTLE TOO SNUG · FROM → TOWARD/)
  assert.equal(await hereStatus.textContent(), sourceRead)
  await regardDirection("reverse")
  assert.match(await hereStatus.textContent(), /TOWARD → FROM/)
  assert.match(await feltFrom.textContent(), /^RE-REFERENCE FROM A LITTLE TOO SNUG · FROM → TOWARD/)
  await press(returnFromHere)
  assert.equal(await hereStatus.textContent(), sourceRead)

  await regardDirection("reverse")
  const reverseRead = await hereStatus.textContent()
  await chooseFeeling("medium")
  assert.match(await feltFrom.textContent(), /^FEELING ABOUT RIGHT FROM HERE · TOWARD → FROM/)
  assert.equal(await hereStatus.textContent(), reverseRead)
  assert.equal(await herePanel.locator('[data-here-here-choice="medium"]').getAttribute("aria-pressed"), "true")
  await chooseFeeling("loose")
  assert.match(await feltFrom.textContent(), /^RE-REFERENCE FROM A LITTLE TOO LOOSE · TOWARD → FROM/)
  await regardDirection("forward")
  assert.match(await feltFrom.textContent(), /^RE-REFERENCE FROM A LITTLE TOO LOOSE · TOWARD → FROM/)
  assert.equal(await hereStatus.textContent(), sourceRead)
  assert.ok(await herePanel.evaluate(panel => [...panel.querySelectorAll("button")].every(button => {
    const bounds = button.getBoundingClientRect()
    return bounds.left >= -1 && bounds.right <= window.innerWidth + 1
  })), "all HERE HERE controls remain in the viewport")
  if (process.env.PSM_HERE_HERE_CAPTURE && layout === "touch") {
    await herePanel.scrollIntoViewIfNeeded()
    await page.screenshot({path: process.env.PSM_HERE_HERE_CAPTURE, animations: "disabled"})
  }
  assert.deepEqual((await local("A")).receiving_course.here_here, here)
  await press(returnFromHere)
  assert.equal(await hereStatus.textContent(), reverseRead)
  assert.equal(await feltFrom.isVisible(), false)
  await press(returnFromHere)
  assert.equal(await hereStatus.textContent(), sourceRead)
  assert.deepEqual(await view(), sourceView)
  assert.deepEqual((await local("A")).receiving_course.file_framing, framing)
  assert.equal((await local("A")).material_receipt, null)
  assert.match(await coursePanel.textContent(), /WITHIN HERE/)
  assert.match(await coursePanel.textContent(), /authorized counterpart unavailable/)
  assert.match(await coursePanel.textContent(), /crossing outside finite face/)
  assert.match(await coursePanel.textContent(), /Medium Bump/)
  assert.match(await coursePanel.textContent(), /installed support held/)
  assert.match(await coursePanel.textContent(), /Straight COB Return.*Appointed 6 u through HERE.*signed endpoints held/)
  assert.match(await coursePanel.textContent(), /Groundward → Ceiling.*acquired ROOMING held/)
  assert.match(await coursePanel.textContent(), /OAG Surfacing.*successive supported Footings/)
  assert.match(await coursePanel.textContent(), /PENDING UN-BUTTONING/)
  assert.match(await coursePanel.textContent(), /0 < normalized V < 0\.3675/)
  assert.match(await coursePanel.textContent(), /Finite passage refused/)
  assert.match(await coursePanel.textContent(), /Road start at s=0 u/)
  assert.match(await coursePanel.textContent(), /Road endpoint at s=3\.592112571 u/)
  assert.match(await coursePanel.textContent(), /continuing Tail interval held/)
  assert.equal(course.eligibility.geometry, "refused")
  assert.equal(course.eligibility.authorization, "saved_owner_regard")
  assert.equal(course.eligibility.custody, "held")
  assert.equal(course.eligibility.reciprocal_registration, null)
  near(course.eligibility.road.above_wall, 0.53)
  near(course.eligibility.height_domain.two_normalized_v[1], 0.3675)
  const signedPoint = point => point.map(n => Number(n.toFixed(6))).join(", ")
  const signedInterval = ends => ends.map(signedPoint).join(" → ")
  const inspectPassageLabels = async current => {
    const terms = coursePanel.locator("[data-receiving-course-terms]")
    const reading = label => terms.getByText(label, {exact: true}).locator("xpath=following-sibling::dd[1]")
    assert.equal(current.positions.walls.through_along, null)
    assert.equal(await reading("THROUGH ALONG").textContent(), "Finite passage unavailable")
    assert.equal(await reading("Prospective HERE → TWO").textContent(), signedInterval(current.positions.forward))
  }
  const inspectSquareLabels = async current => {
    const labels = coursePanel.locator("[data-receiving-course-squares]")
    const projectioning = labels.locator('dt').getByText("Projectioning Square", {exact: true})
      .locator("xpath=following-sibling::dd[1]")
    const projected = current.squares.projectioning
    const diagonal = signedInterval([projected.signed[0], projected.signed[2]])
    assert.equal(await projectioning.textContent(), `Signed diagonal ${diagonal} · ${projected.source}`)
    assert.ok(!(await projectioning.textContent()).includes(signedPoint(current.regard.center)))
    const here = labels.locator('dt').getByText("HERE", {exact: true}).locator("xpath=following-sibling::dd[1]")
    assert.equal(await here.textContent(), `Lower Wall seam ${signedInterval(current.squares.here.lower_wall_seam)}`)
  }
  await inspectSquareLabels(course)
  await inspectPassageLabels(course)
  assert.equal(course.upper_monitor.chord.entry, null)
  assert.equal(course.upper_monitor.road.entry, null)
  assert.equal(course.upper_monitor.chord.intersections[0].status, "outside_face")
  assert.notDeepEqual(course.ninth_optics.prepared.eye.from, course.ninth_optics.prepared.aimed_light.from)
  assert.equal(course.ninth_optics.prepared.aimed_light.hits[0].parameter, 0)
  assert.equal(course.ninth_optics.mounted_camera, null)
  assert.equal(course.ninth_optics.same_occurrence_seventh, null)
  assert.equal(course.issuing.same_occurrence_joint, null)
  assert.match(await coursePanel.textContent(), /Camera UP FROM UPON the NINTH/)
  assert.match(await coursePanel.textContent(), /mounted owner-local Camera WITH Eye unavailable/)
  assert.match(await coursePanel.textContent(), /TOWARD the material standing OVER ACROSS FROM HERE/)
  assert.match(await coursePanel.textContent(), /ALONGSIDE WITH Ray FOR Regarding/)
  const optics = course.ninth_optics.owner_local
  assert.equal(optics.ninth_clearance.faces.length, 2)
  assert.equal(optics.near_aperture.source, "twentieth-c-relationings.json#/paths/c-pane-near")
  near(optics.near_aperture.width, 1.6)
  near(optics.near_aperture.height, 1.3)
  near(optics.near_aperture.hits.eye.parameter, 1.966)
  near(optics.near_aperture.hits.light.parameter, -0.0374437215)
  assert.equal(optics.near_aperture.hits.eye.inside, false)
  assert.equal(optics.near_aperture.hits.light.inside, false)
  assert.equal(optics.near_aperture.signed_ray_span, null)
  assert.equal(optics.archways.incoming.direction, "XT TOWARD YT TOWARD OVER ACROSS THERE")
  assert.equal(optics.archways.outgoing.direction, "YT TOWARD YT TOWARD HERE")
  assert.notDeepEqual(optics.readings.eye.origin, optics.readings.light.origin)
  assert.equal(optics.readings.light.through_ninth_clearance, false)
  assert.deepEqual(optics.projected_two.seam, course.squares.here.monitor_seam)
  assert.match(await coursePanel.textContent(), /YT TOWARD YT Issuing.*same-occurrence finite joint unavailable/)

  assert.equal(course.binding.reference, wall.reference)
  assert.equal(course.binding.frame, a.frame)
  assert.equal(course.road, a.road.registration)
  assert.deepEqual(course.binding.phase, wall.phase)
  assert.equal(course.binding.turn, 0)
  assert.deepEqual(course.sequence.ordered.map(row => row.station), ["medium_bump", "little_bump", "tail"])
  const [medium, little, tail] = course.sequence.ordered
  assert.deepEqual(medium.inverse_regarding, [...medium.directed_reference].reverse())
  assert.ok(little.directed_reference.length === 2 && tail.directed_reference.length === 2)
  assert.deepEqual(tail.provisional, a.holding_zeroes.tail.point)
  assert.equal(course.sequence.bound_intervals, null)
  assert.equal(course.bar.station_limit, 5)
  near(course.bar.extent, 2.4)
  assert.deepEqual(course.bar.points[1], wall.pivot.pivot)
  assert.equal(course.positions.walls.through_along, null)
  assert.deepEqual(course.positions.reverse_regarding, [...course.positions.forward].reverse())
  const stock = course.positions.table_stock
  assert.deepEqual(stock.offsets.map(row => row.station), ["entry", "midpoint", "exit"])
  stock.offsets.forEach(({offset}, i) => near(offset, -[0.605, 0.625, 0.645][i]))
  near(stock.alignment, 0)
  assert.deepEqual(stock.transverse, a.fifth.transverse_pair)
  assert.equal(course.gauge.realized_arrival, null)
  assert.notDeepEqual(course.squares.here.monitor_seam, course.squares.here.lower_wall_seam)
  assert.notDeepEqual(course.squares.here.corners, course.squares.projectioning.signed)
  const table = course.squares.there.table
  assert.deepEqual(table.here[1], table.over_across[0])
  near(table.over_across[1][0] - table.here[0][0], 3)
  near(table.here_extent, 1.5)
  near(table.over_across_extent, 1.5)
  near(table.inverse_residual, 0)
  assert.ok(course.squares.groundward_here.contacts.length > 0)
  assert.equal(course.receipt, null)
  assert.equal(course.new_occupancy, 0)
  const standing = course.standing
  assert.equal(standing.return.appointed_extent, 6)
  assert.equal(standing.return.registered_endpoints, null)
  near(standing.return.inverse_residual, 0)
  assert.deepEqual(standing.groundward_to_ceiling.from, [3, 0, -3])
  assert.deepEqual(standing.groundward_to_ceiling.toward, [3, 6, -3])
  assert.deepEqual(standing.groundward_to_ceiling.axis, [0, 1, 0])
  assert.equal(standing.surfacing.acquired, null)
  assert.deepEqual(standing.surfacing.prepared_footings.map(f => [f.station, f.acquired]),
    [[12, false], [24, false]])

  const entry = await view()
  await press(chart("B"))
  const reciprocalOpening = await local("B")
  const b = reciprocalOpening.wall_facing
  const reciprocalCourse = reciprocalOpening.receiving_course
  const reciprocalOptics = reciprocalCourse.ninth_optics.owner_local
  assert.equal(reciprocalOptics.door, optics.door)
  for (const key of ["eye", "light"]) {
    const ray = optics.readings[key]
    const reciprocalRay = reciprocalOptics.readings[key]
    pointNear(reciprocalRay.origin, pointB(ray.origin))
    assert.equal(reciprocalRay.through_ninth_clearance, ray.through_ninth_clearance)
    near(reciprocalOptics.near_aperture.hits[key].parameter, optics.near_aperture.hits[key].parameter)
    near(reciprocalRay.inverse_residual, 0)
  }
  pointNear(reciprocalCourse.squares.there.table.center, pointB(table.center))
  near(reciprocalCourse.squares.there.table.here_extent, 1.5)
  near(reciprocalCourse.squares.there.table.over_across_extent, 1.5)
  const reciprocalFraming = reciprocalCourse.file_framing
  const bHere = reciprocalCourse.here_here
  assert.equal(reciprocalCourse.pinning.signed_wall.xt_toward_yt.disposition,
    pinning.signed_wall.xt_toward_yt.disposition)
  assert.deepEqual(bHere.file, here.file)
  assert.equal(bHere.road, here.road)
  pointNear(bHere.fixed_here.center, pointB(here.fixed_here.center))
  bHere.fixed_here.corners.forEach((corner, index) => pointNear(corner, pointB(here.fixed_here.corners[index])))
  pointNear(bHere.comparison.forward.from, pointB(here.comparison.forward.from))
  pointNear(bHere.comparison.forward.toward, pointB(here.comparison.forward.toward))
  assert.deepEqual(reciprocalFraming.from, framing.from)
  assert.deepEqual(reciprocalFraming.toward, framing.toward)
  assert.equal(reciprocalFraming.turn, framing.turn)
  assert.equal(reciprocalFraming.projectioning.wall, framing.projectioning.wall)
  assert.equal(reciprocalFraming.projectioning.opening, reciprocalOpening.reference)
  reciprocalFraming.direction.forward.forEach((point, index) =>
    pointNear(point, pointB(framing.direction.forward[index])))
  pointNear(reciprocalCourse.standing.return.center, pointB(standing.return.center))
  near(reciprocalCourse.standing.return.inverse_residual, 0)
  assert.equal(reciprocalCourse.standing.return.registered_endpoints, null)
  pointNear(reciprocalCourse.standing.groundward_to_ceiling.from,
    pointB(standing.groundward_to_ceiling.from))
  pointNear(reciprocalCourse.standing.groundward_to_ceiling.toward,
    pointB(standing.groundward_to_ceiling.toward))
  assert.deepEqual(reciprocalCourse.standing.surfacing, standing.surfacing)
  await inspectSquareLabels(reciprocalCourse)
  await inspectPassageLabels(reciprocalCourse)
  pointNear(reciprocalCourse.ninth_optics.reference, pointB(course.ninth_optics.reference))
  pointNear(reciprocalCourse.ninth_optics.prepared.eye.from,
    pointB(course.ninth_optics.prepared.eye.from))
  reciprocalCourse.upper_monitor.corners.forEach((point, index) =>
    pointNear(point, pointB(course.upper_monitor.corners[index])))
  assert.equal(b.reference, wall.reference)
  assert.deepEqual(b.wedge, wall.wedge)
  pointNear(b.pivot.pivot, pointB(wall.pivot.pivot))
  pointNear(b.through.aperture.wall[0].point, pointB(wall.through.aperture.wall[0].point))
  pointNear(b.through.aperture.two[0].point, pointB(wall.through.aperture.two[0].point))
  b.wall.corners.forEach((point, i) => pointNear(point, pointB(wall.wall.corners[i])))
  assert.equal(reciprocalCourse.reference, course.reference)
  assert.deepEqual(reciprocalCourse.binding, course.binding)
  reciprocalCourse.bar.points.forEach((point, i) => pointNear(point, pointB(course.bar.points[i])))
  reciprocalCourse.gauge.section.forEach((point, i) => pointNear(point, pointB(course.gauge.section[i])))
  reciprocalCourse.squares.there.table.over_across.forEach((point, i) => pointNear(point, pointB(table.over_across[i])))
  reciprocalCourse.sequence.ordered.forEach((row, i) => row.directed_reference.forEach((point, k) =>
    pointNear(point, pointB(course.sequence.ordered[i].directed_reference[k]))))
  await press(chart("A"))
  assert.deepEqual((await local("A")).wall_facing, wall)
  assert.deepEqual((await local("A")).receiving_course, course)
  await press(chart("return"))
  assert.deepEqual(await view(), entry)

  const harbor = page.locator("[data-docent-furnishing]")
  const field = key => harbor.locator(`[data-en-ex-${key}]`)
  const control = key => harbor.locator(`[data-docent="furnishing-${key}"]`)
  const visit = async pattern => {
    await open(page.locator("#at-rest-understage"))
    await open(harbor.locator("[data-en-harbor]"))
    await open(harbor.locator("[data-en-exchange]"))
    await field("invitation").fill(fixture.invitation)
    await press(control("ex-metadata"))
    await field("status").getByText(pattern).waitFor()
  }

  await visit(/Private Regard/)
  const metadata = await send("at-rest-harbor-exchange",
    {action: "metadata", purpose: "harbor-regard", invitation: fixture.invitation})
  assert.equal(metadata.review.elected_facing, wall.reference)
  assert.equal(metadata.receipt, null)
  assert.equal(metadata.review.seam_accounts, undefined)
  assert.ok((await send("at-rest-harbor-exchange", {action: "respond", answer: "receive-hailing",
    purpose: "harbor-regard", invitation: fixture.invitation, ticket: metadata.ticket, phase: "changed"})).refusal)
  assert.ok((await send("at-rest-harbor-exchange", {action: "metadata", purpose: "harbor-regard",
    invitation: fixture.invitation + "bad"})).refusal)

  await visit(/Private Regard/)
  await press(control("ex-receive-hailing"))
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
  const ledger = receipt.seam_accounts
  assert.ok(ledger?.occurrence)
  assert.equal(ledger.authored_what_for, null)
  assert.equal(ledger.material_receipt, null)
  assert.equal(ledger.reconciliation, null)
  assert.equal(ledger.accounting.material_debit, null)
  assert.equal(ledger.new_occupancy, 0)
  assert.deepEqual(ledger.seams.map(seam => seam.office),
    ["Near Monitor S-E-A-M", "OVER ACROSS Table S-E-A-M through FIVE"])
  for (const seam of ledger.seams) {
    assert.equal(seam.issuing.local_file.id, "garden-notes")
    assert.equal(seam.receiving.local_file.id, "garden-log")
    assert.notEqual(seam.issuing.reference, seam.receiving.reference)
    assert.equal(seam.accepted_interval, null)
  }
  assert.ok(ledger.seams[0].issuing.interval.length === 2)
  assert.ok(ledger.seams[1].issuing.boundary.length > 3)
  pointNear(ledger.seams[1].receiving.pivot, pointB(ledger.seams[1].issuing.pivot))
  assert.equal(ledger.seams[1].common_forward_light, false)
  assert.match(await field("comparison").textContent(), /Bilateral material reconciliation unavailable/)

  assert.equal((await view()).standing.turn, 0)
  await press(control("harbor-return"))

  await page.reload({waitUntil: "domcontentloaded"})
  await chooseNinth()
  await open(panel)
  assert.deepEqual((await local("A")).wall_facing, wall)
  assert.deepEqual((await local("A")).receiving_course, course)
  await press(chart("return"))
  await visit(/this one Hailing received/)
  assert.deepEqual(JSON.parse(await field("result").textContent()), receipt)
  const beforeGallery = await view()
  await press(control("harbor-return"))
  const conditioning = harbor.locator("[data-en-conditioning]")
  await open(conditioning)
  const galleryField = key => harbor.locator(`[data-en-conditioning-${key}]`)
  await galleryField("invitation").fill(fixture.gallery)
  await press(control("conditioning-gallery"))
  const gallery = galleryField("gallery-reading")
  await gallery.getByText(fixture.gallery_text, {exact: true}).waitFor()
  assert.match(await gallery.textContent(), /FROM OVER ACROSS THERE TOWARD HERE · TURN 0/)
  assert.doesNotMatch(await gallery.textContent(), /garden-notes|garden-log|[0-9a-f]{40}/)
  for (const invitation of [fixture.revoked, fixture.expired, fixture.unoffered, fixture.gallery + "x"]) {
    const denied = await send("at-rest-situation-pathway", {action: "gallery-regard", invitation})
    assert.ok(denied.refusal)
    assert.equal(denied.gallery, undefined)
  }
  const wrongSource = await send("at-rest-situation-pathway",
    {action: "gallery-regard", invitation: fixture.gallery, source: "wrong-view"})
  assert.ok(wrongSource.refusal)
  await press(control("conditioning-return"))
  assert.equal(await gallery.textContent(), "")
  assert.deepEqual(await view(), beforeGallery)
  const refused = await send("at-rest-native-iii", {action: "restep-sweep", token: "unarmed",
    face: "A", from: [300, 0], toward: [300, 360]})
  assert.ok(refused.refusal)
  assert.deepEqual(await view(), beforeGallery)
  const accepted = await send("at-rest-harbor-exchange",
    {action: "metadata", purpose: "harbor-regard", invitation: fixture.invitation})
  assert.ok((await send("at-rest-harbor-exchange", {action: "respond", answer: "receive-hailing",
    purpose: "harbor-regard", invitation: fixture.invitation, ticket: accepted.ticket})).refusal)
  const checkAgain = await send("at-rest-harbor-exchange",
    {action: "metadata", purpose: "harbor-regard", invitation: fixture.invitation})
  assert.deepEqual(checkAgain.receipt.seam_accounts, ledger)
  const returned = await send("at-rest-harbor-exchange", {action: "respond", answer: "returned",
    purpose: "harbor-regard", invitation: fixture.invitation, ticket: checkAgain.ticket})
  assert.equal(returned.response, "returned")
  const afterReturn = await send("at-rest-harbor-exchange",
    {action: "metadata", purpose: "harbor-regard", invitation: fixture.invitation})
  assert.equal(afterReturn.receipt.seam_accounts.disposition, "Hailing returned · prepared seam comparison")
  assert.equal(afterReturn.receipt.seam_accounts.occurrence, ledger.occurrence)
  assert.equal(afterReturn.receipt.seam_accounts.material_receipt, null)
  let acquiredGauge = null
  if (layout === "pointer") {
    const profiles = JSON.parse(await readFile(process.env.PSM_HERE_FIXTURE, "utf8"))
    const issuer = await browser.newPage({viewport, reducedMotion: "reduce"})
    issuer.on("pageerror", error => errors.push(error.message))
    await issuer.goto(entrance)
    await open(issuer.locator(".phx-connected #steward-profile"))
    const registration = issuer.locator("#steward-credentials")
    await registration.locator("#profile_name").fill(profiles.first)
    await registration.locator("#profile_password").fill("synthetic-private-passphrase")
    await Promise.all([issuer.waitForNavigation({waitUntil: "domcontentloaded"}),
      press(registration.locator('[name="profile[action]"][value="return"]'))])
    await issuer.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
    assert.equal(await issuer.locator("#at-rest").getAttribute("data-build"), build)
    await open(issuer.locator("#at-rest-things"))
    await press(issuer.locator("#at-rest-choice-ninth-perch"))
    await issuer.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
    const issuerHook = issuer.locator("#at-rest-hook")
    const scope = () => issuerHook.evaluate(el => window.liveSocket.owner(el).getHook(el).appliance.context.standing)
    const before = await scope()
    assert.equal(before.turn, 1)
    const architecture = issuer.locator("#at-rest-architecture")
    await open(architecture)
    await press(architecture.locator('[data-architecture="open"][data-value="framing"]'))
    await press(architecture.locator("#at-rest-toy-gauge"))
    const gauge = architecture.locator("#at-rest-furnishing-gauge")
    const status = gauge.locator("#at-rest-gauge-treadmill-status")
    acquiredGauge = []
    for (const direction of ["forward", "reverse"]) {
      await press(gauge.locator(`[data-architecture="furnishing-treadmill"][data-value="${direction}"]`))
      const label = `Acquired TURN 1 · realized ${direction === "forward" ? "+" : "-"}0.00003125 u · Road Point`
      await status.getByText(label, {exact: false}).waitFor()
      assert.match(await status.textContent(), /Gauge station arrival held/)
      const result = await issuerHook.evaluate(el => window.liveSocket.owner(el).getHook(el).appliance.furnishing.treadmillReading)
      assert.equal(result.station_arrival, null)
      assert.equal(result.road_point.on_segment, true)
      assert.equal(result.source.turn, 1)
      near(result.realized.displacement, direction === "forward" ? 0.00003125 : -0.00003125)
      await press(gauge.locator('[data-architecture="furnishing-treadmill"][data-value="return"]'))
      await issuer.waitForFunction(() => document.querySelector("#at-rest-gauge-treadmill-status").textContent === "")
      acquiredGauge.push({direction, displacement: result.realized.displacement, turn: result.source.turn, phase: result.phase.fraction,
        stationArrival: result.station_arrival, exactReturn: true})
    }
    assert.deepEqual(await scope(), before)
    await issuer.close()
  }
  await open(page.locator("#at-rest-things"))
  await press(page.locator('#at-rest-thing-list [data-thing="bodily-cob"]'))
  await page.locator('#at-rest-aperture[data-selected="bodily-cob"]').waitFor()
  const basisPanel = page.locator("#at-rest-native-basis")
  await open(basisPanel)
  await page.locator("#at-rest-native-basis-status").filter({hasText: "View A"}).waitFor()
  const orbit = page.locator("#at-rest-roundabout")
  const pose = orbit.locator("#at-rest-roundabout-camera")
  const moveCamera = action => press(orbit.locator(`[data-roundabout="${action}"]`))
  const renderedView = async () => JSON.parse(await page.locator("#at-rest-aperture").getAttribute("data-view"))
  await open(orbit)
  await page.evaluate(() => new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve))))
  const enteringPose = await renderedView()
  const enteringStanding = (await view()).standing
  await moveCamera("elect")
  await pose.filter({hasText: "Authenticated local session"}).waitFor()
  const zeroPose = await renderedView()
  const initialPoseLabel = await pose.textContent()
  assert.match(initialPoseLabel, /rendered scene Eye.*target.*direction.*reference UP/)
  await moveCamera("next")
  await pose.filter({hasNotText: initialPoseLabel}).waitFor()
  const movedPose = await renderedView()
  assert.notDeepEqual(movedPose.eye, zeroPose.eye)
  assert.deepEqual(movedPose.center, zeroPose.center)
  near(movedPose.yaw - zeroPose.yaw, Math.PI / 2)
  await moveCamera("previous")
  await pose.filter({hasText: initialPoseLabel}).waitFor()
  await moveCamera("return")
  await pose.waitFor({state: "hidden"})
  await page.evaluate(() => new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve))))
  assert.deepEqual(await renderedView(), enteringPose)
  assert.deepEqual((await view()).standing, enteringStanding)
  const staleRoundabout = await hook.evaluate(el => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    return new Promise(resolve => app.sendPreference("at-rest-roundabout-read", {
      chart: "A", a: "stale", revision: app.root.dataset.build, source: app.context.selected.source
    }, resolve))
  })
  assert.match(staleRoundabout.refusal, /current signed native-basis/)
  assert.deepEqual(errors, [])

  await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({
    build, route: "/machine/at-rest", view: "authenticated Chromium " + layout,
    wall: {width: wall.width, pivot: wall.pivot, bounds: wall.wall.corners,
      neutralHit: wall.through.aperture.wall[0], savedTwo: wall.through.aperture.two[0],
      through_along: wall.through.aperture.through_along, localSquares: wall.four_squares.length,
      inverseResidual: wall.inverse_residual},
    table: {entryOffset: a.fifth.here_to_two_offsets[0], depth: a.fifth.depth,
      transverse: a.fifth.transverse_pair.bands[0]},
    receivingCourse: {bar: course.bar, sequence: course.sequence, squares: course.squares,
      stockOffsets: stock.offsets, gauge: course.gauge, regard: course.regard, eligibility: course.eligibility,
      hereHere: {binding: here, reciprocal: bHere, allThreeFromReadings: true, independentToward: true,
        exactSourceReturn: true, nativeMediumComparison: true, unchangedMaterial: true},
      pinning,
      inverse: true, exactReturnAndReload: true,
      upperMonitor: course.upper_monitor, ninthOptics: course.ninth_optics,
      issuing: course.issuing},
    roundaboutCamera: {entering: enteringPose, moved: movedPose, restored: true, staleBasisRefused: true},
    acquiredGauge,
    controls: {unelected: true, foreignReference: true, reversedElection: true, alteredInvitation: true, chartInverse: true,
      exactReturn: true, reload: true, changedPhaseRefused: true, unarmedCrossRefused: true,
      reverseSweepRefused: true, repeatedReceiptRefused: true, returnedHailingHasSameOccurrence: true,
      distinctSquareLabels: true, distinctProspectAndFinitePassage: true},
    reciprocal: {issuing: issuing.order, receiving: receiving.order, authoredAppointments: issuing.appointments,
      condition: issuing.condition, stringingExtent: issuing.accounts.stringing.extent,
      selectedJ06: issuing.accounts.selected_j06, footingCourses: receiving.footing_courses},
    pairedSeams: {offices: ledger.seams.map(s => s.office), independentFiles: true,
      commonForwardLight: ledger.seams[1].common_forward_light, reconciliation: ledger.reconciliation,
      debit: ledger.accounting.material_debit},
    gallery: {scope: "authorized TURN ZERO read", exactReturn: true, authorizedLabel: true,
      differentPermissionRefused: true, alteredRefused: true, expiredRefused: true, revokedRefused: true,
      wrongViewRefused: true, privateIdentifiersDisplayed: false},
    holds: {turn: 0, receipt: wall.receipt, tail: wall.actual_tail_pinning, occupied: wall.new_occupancy,
      tone: wall.tone, mounted: receipt.mounted}
  }, null, 2) + "\n")
} finally {
  await browser.close()
}
