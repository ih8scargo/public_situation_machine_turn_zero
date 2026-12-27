import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const profiles = JSON.parse(await readFile(process.env.PSM_CR109_FIXTURE_FILE, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const layouts = [[1280, 920, "pointer"], [390, 844, "touch"], [844, 390, "keyboard"]]
const pointInB = ([x, y, z]) => [x + 3, z + 5.02, .4 - y]
const close = (a, b) => assert.ok(Math.abs(a - b) < 1e-9, `${a} != ${b}`)
const reciprocal = (a, b) => a.forEach((point, index) =>
  pointInB(point).forEach((ordinate, axis) => close(ordinate, b[index][axis])))
const corners = ["lower-left", "upper-left", "upper-right", "lower-right"]
const legs = ["XT TOWARD XT", "XT TOWARD YT", "YT TOWARD YT", "YT TOWARD XT"]
const evidence = {build, layouts: []}

async function owner(profile, electedTurn, [width, height, mode]) {
  const viewport = {width: 1280, height: 920}
  const context = await browser.newContext({viewport, hasTouch: mode === "touch", reducedMotion: "reduce"})
  const page = await context.newPage()
  page.setDefaultTimeout(60000)
  const errors = []
  page.on("pageerror", error => errors.push(error.message))
  const act = locator => mode === "touch" ? locator.tap() : mode === "keyboard" ? locator.press("Enter") : locator.click()
  const open = async locator => {
    if (await locator.getAttribute("open") === null) await act(locator.locator(":scope > summary"))
  }

  try {
    assert.equal((await page.goto(entrance)).status(), 200)
    const account = page.locator(".phx-connected #steward-profile")
    await account.waitFor()
    if (await account.getAttribute("open") === null) await account.locator(":scope > summary").click()
    const form = page.locator("#steward-credentials")
    await form.locator("#profile_name").fill(profile)
    await form.locator("#profile_password").fill("synthetic-private-passphrase")
    await Promise.all([page.waitForNavigation({waitUntil: "domcontentloaded"}),
      form.locator('[name="profile[action]"][value="return"]').click()])
    await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
    await page.setViewportSize({width, height})
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    await open(page.locator("#at-rest-things"))
    await act(page.locator("#at-rest-choice-ninth-perch"))
    const aperture = page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]')
    await aperture.waitFor()
    const hook = page.locator("#at-rest-hook")
    const snapshot = () => hook.evaluate(element => {
      const app = window.liveSocket.owner(element).getHook(element).appliance
      return {standing: app.context.standing, receiver: app.context.receiver_revision,
        view: app.aperture.dataset.view, source: app.context.selected.source}
    })
    const read = () => hook.evaluate(element => {
      const {sixth_to, turn_regard, placed_inscriptions} = window.liveSocket.owner(element).getHook(element)
        .appliance.conjointRegard.measurement
      return {sixth: sixth_to, conjoint: turn_regard, inscriptions: placed_inscriptions}
    })

    await page.evaluate(() => new Promise(done => requestAnimationFrame(() => requestAnimationFrame(done))))
    const before = await snapshot()
    assert.equal(before.standing.turn, electedTurn)
    const panel = page.locator("#at-rest-conjoint")
    const control = name => panel.locator(`[data-conjoint-action="${name}"]`)
    await open(panel)
    await panel.and(page.locator('[data-chart="A"]')).waitFor()
    await panel.getByText(/XT TO YT · Straight Doll Upstanding Stand reference/).waitFor()
    await panel.getByText(/YT TO XT · Situationing Stage Floor \/ ROUNDABOUT Gallery Ceiling/).waitFor()
    const enteringPose = await hook.evaluate(element => {
      const {entry} = window.liveSocket.owner(element).getHook(element).appliance.conjointRegard
      const {center, yaw, elevation, range, zoom} = entry.view
      return {center: center.toArray(), yaw, elevation, range, zoom}
    })
    const {sixth: A, conjoint: conjointA, inscriptions: inscriptionsA} = await read()
    const historic = ["stable_wobble","wobble_wobble","directional_escalation","repair_rebalancing","regulated_wobble"]
    assert.deepEqual(conjointA.weather_shapes.map(shape => shape.id),historic)
    assert.deepEqual(conjointA.weather_shapes.map(shape => shape.label),[
      "Stable Wobble-Wobbling", "Free Wobble-Wobbling", "Directionally Escalationing Excursioning",
      "Repairing-Rebalancing through Recursioning Directioning-able Escalationing Excursioning",
      "Regulationing Wobble-Wobbling"
    ])
    conjointA.weather_shapes.forEach((shape,i) => {
      assert.match(shape.source,new RegExp("situation_families[.]csv#L" + (i + 2) + "$"))
      assert.match(shape.display_source,/situation_shape_display[.]ex#L/)
      assert.equal(Object.hasOwn(shape,"current"),false)
    })
    const weather = panel.getByText("Historical Weather Shapes",{exact:true}).locator("..")
    await open(weather)
    assert.deepEqual(await weather.locator("[data-weather-shape]").evaluateAll(rows => rows.map(row=>row.dataset.weatherShape)),historic)
    assert.equal(await weather.locator("button").count(),0)
    assert.match(await weather.textContent(), /Registrationing records the signed TURNs.*Interpretationing of this Traversaling remains with the Constitutioning Human/)
    assert.match(await weather.getByRole("link", {name: "mastery", exact: true}).getAttribute("href"), /ribbon_mastery_path[.]csv/)
    assert.match(await weather.getByRole("link", {name: "false recovery", exact: true}).getAttribute("href"), /ribbon_false_recovery_path[.]csv/)
    const nearA = inscriptionsA.there_here.near_corner
    close(nearA.toward_center.extent,Math.hypot(.2,.35))
    nearA.toward_center.points[0].forEach((v,i)=>close(v,nearA.points[1][i]))
    assert.equal(nearA.toward_center.mounted,null)
    const {opening, engagingmenting: glassA} = inscriptionsA.there_here
    assert.deepEqual(opening.e.addresses, [3])
    close(opening.e.developed, .2792471422510687)
    close(opening.developed, 2.5132242802596187)
    const {archive, current} = glassA
    const {between, beyond, outside, reverse} = archive.through
    close(archive.near.width, .40)
    close(archive.near.height, .28)
    close(archive.far.width, .66)
    close(archive.far.height, .462)
    close(archive.intervening, .65)
    close(between.near.parameter, .7547169811320755)
    close(between.far.parameter, 1.2452830188679245)
    assert.ok(between.near.forward && between.far.forward)
    close(beyond.near.parameter, .5405405405405406)
    close(beyond.far.parameter, .8918918918918919)
    assert.ok(beyond.near.forward && beyond.far.forward)
    close(outside.near.uv[0], -.12264150943396238)
    assert.equal(outside.near.inside || outside.far.inside, false)
    close(reverse.near.parameter, -5)
    close(reverse.far.parameter, -8.25)
    assert.ok(reverse.near.inside && reverse.far.inside)
    assert.equal(reverse.near.forward || reverse.far.forward, false)
    assert.deepEqual(current.zero, [3, 2.4, -1.025])
    close(current.stock_depth, .009)
    assert.notDeepEqual(current.eye.origin, current.light.origin)
    assert.deepEqual(current.samples.map(row => row.finite_computation), [true, true, false])
    assert.ok(current.samples.every(row => row.stock && !row.material_passage && row.inverse_residual < 1e-9))
    close(current.samples[2].receiver.uv[0], 7 / 6)
    assert.equal(glassA.mounted_e3_transform, null)
    assert.equal(glassA.mounted_independent_receiver, null)
    assert.match(await panel.locator("[data-glass-pair]").textContent(), /Archived Glass Pair.*Current Glass E zero.*stock obstruction/)

    const caging = await hook.evaluate(element =>
      window.liveSocket.owner(element).getHook(element).appliance.conjointRegard.measurement.caging_passage)
    assert.equal(caging.stand, "Separate straight Doll Upstanding Stand")
    assert.equal(caging.entrance, "XT TO XT RAIL LINE FROM HERE")
    assert.equal(caging.exit, "XT TO YT issuing point FROM HERE")
    assert.equal(caging.workshop.matched_cob_source, true)
    for (const letter of caging.workshop.letters) {
      assert.deepEqual(letter.toes.map(toe => toe.office), ["leading", "trailing"])
      assert.equal(letter.overhead_guide_specimen.stitch, false)
    }
    if (electedTurn === 0) assert.equal(caging.authored, null)
    else {
      const authored = caging.authored
      assert.equal(authored.turn, electedTurn)
      assert.equal(authored.count, 27)
      assert.equal(authored.adjacency.length, authored.count - 1)
      authored.adjacency.forEach((pair, i) => {
        assert.equal(pair.trailing, authored.toe_order[i].mark_identity)
        assert.equal(pair.leading, authored.toe_order[i+1].mark_identity)
      })
      assert.equal(authored.mounted_stitches, null)
      const {groups, bridges} = authored.three_nines
      assert.deepEqual(groups.flatMap(group => group.addresses), authored.toe_order.map(row => row.address))
      assert.deepEqual(groups.map(group => group.internal.length), [8, 8, 8])
      assert.deepEqual(bridges.map(bridge => bridge.addresses), [[9, 10], [18, 19]])
      assert.deepEqual(bridges.map(bridge => bridge.toes), [authored.adjacency[8], authored.adjacency[17]])
      assert.deepEqual(groups.flatMap((group, i) =>
        i < bridges.length ? group.internal.concat(bridges[i].toes) : group.internal), authored.adjacency)
    }
    await act(control("B"))
    await panel.and(page.locator('[data-chart="B"]')).waitFor()
    const {sixth: B, conjoint: conjointB, inscriptions: inscriptionsB} = await read()
    const aCrossing = inscriptionsA.crossing
    const bCrossing = inscriptionsB.crossing
    assert.equal(inscriptionsA.wharf.outing.tuple_position, 5)
    assert.equal(inscriptionsA.wharf.outing.outgoing_course, null)
    assert.equal(inscriptionsB.wharf.outing.outgoing_course, null)
    assert.ok(inscriptionsA.wharf.down_from_ninth.rise < 0)
    reciprocal([inscriptionsA.wharf.outing.eighth], [inscriptionsB.wharf.outing.eighth])
    for (const key of ["through_four", "down_from_ninth"]) {
      const a = inscriptionsA.wharf[key], b = inscriptionsB.wharf[key]
      reciprocal([a.from, a.toward], [b.from, b.toward])
    }
    for (const a of [...inscriptionsA.particular, ...inscriptionsA.comparisons].filter(row => row.directed)) {
      const b = [...inscriptionsB.particular, ...inscriptionsB.comparisons].find(row => row.id === a.id)
      const delta = a.toward.map((value, i) => value - a.from[i])
      const projections = a.directed.axes.map(axis => axis.reduce((sum, value, i) => sum + value * delta[i], 0))
      projections.forEach((value, i) => close(value, [a.directed.up_by, a.directed.out_by, a.directed.across_by][i]))
      for (const key of ["up_by", "out_by", "across_by"]) close(a.directed[key], b.directed[key])
    }
    reciprocal(aCrossing.circuit, bCrossing.circuit)
    assert.deepEqual(aCrossing.legs, legs)
    assert.deepEqual(aCrossing.entrances.map(row => row.corner), corners)
    assert.deepEqual(aCrossing.circuit[0], aCrossing.circuit.at(-1))
    for (const reading of [inscriptionsA, inscriptionsB]) {
      const {crossing, inaugural_points: points} = reading
      assert.deepEqual(points.named_points.map(row => row.id), ["sacral-point", "left-hip", "right-hip"])
      close(Math.hypot(...points.named_points[1].point.map((value, i) => value - points.named_points[2].point[i])), .35)
      assert.equal(points.enrolled_endpoints, null)
      assert.deepEqual(crossing.native_squares.map(row => row.id), [
        "grounded-HERE", "constitutional:HERE", "monitor-FOUR-projected-HERE", "field-side"
      ])
      assert.equal(crossing.local_squares.length, 4)
      assert.equal(crossing.common_square_binding.ordered_four.length, 4)
      assert.ok(crossing.common_square_binding.inverse_residual < 1e-9)
      assert.equal(crossing.common_square_binding.installed_crossing, null)
      assert.equal(crossing.installed_crossing, null)
      for (const diagonal of Object.values(crossing.diagonals)) {
        close(diagonal.unit_diagonal, Math.SQRT2)
        close(diagonal.chord, crossing.edge_extent * Math.SQRT2)
        assert.deepEqual(diagonal.halves.map(half => half.office), ["HALF FOR HERE", "HALF FOR OVER ACROSS"])
        assert.deepEqual(diagonal.halves[0].toward, diagonal.halves[1].from)
        assert.deepEqual(diagonal.halves[0].toward, crossing.center)
        diagonal.halves.forEach(half => close(half.extent, diagonal.chord / 2))
      }
    }
    reciprocal(inscriptionsA.inaugural_points.named_points.map(row => row.point),
      inscriptionsB.inaugural_points.named_points.map(row => row.point))
    for (const [i, square] of aCrossing.native_squares.entries())
      reciprocal(square.corners, bCrossing.native_squares[i].corners)
    await panel.getByText(/Projectioning Crossing.*HALF FOR HERE.*Fashioning requires its own election/).waitFor()
    assert.deepEqual(conjointA.weather_shapes,conjointB.weather_shapes)
    reciprocal(nearA.toward_center.points,inscriptionsB.there_here.near_corner.toward_center.points)
    const glassB = inscriptionsB.there_here.engagingmenting
    assert.deepEqual(glassB.archive, archive)
    for (const face of ["front", "back", "receiver"]) reciprocal(current[face], glassB.current[face])
    reciprocal([current.zero, current.eye.origin, current.light.origin],
      [glassB.current.zero, glassB.current.eye.origin, glassB.current.light.origin])
    assert.equal(glassB.mounted_e3_transform, null)
    assert.equal(glassB.mounted_independent_receiver, null)

    assert.equal(A.chart, "A")
    assert.equal(B.chart, "B")
    for (const reading of [A, B]) {
      const {xt_to_yt: stand, yt_to_xt: wall, turn} = reading
      assert.equal(stand.toward, "XT TOWARD YT OVER ACROSS XT TO YT")
      assert.equal(wall.toward, "YT TOWARD XT OVER ACROSS YT TO XT")
      assert.equal(stand.mounted_stand, null)
      assert.equal(wall.mounted_wall, null)
      assert.equal(stand.current_turn_diagonal, "diagonal-B")
      assert.equal(stand.historical_workshop.course.signed.length, 25)
      const {a, b} = reading.diagonals
      assert.deepEqual([a.id, a.orientation, a.native], ["diagonal-A", "ascending", [[0,0,0],[6,6,0]]])
      assert.deepEqual([b.id, b.orientation, b.native], ["diagonal-B", "descending", [[0,6,0],[6,0,0]]])
      close(a.course.chord, 6 * Math.SQRT2)
      close(b.course.chord, 6 * Math.SQRT2)
      close(reading.xt_to_xt.transverse.chord, 4)
      close(reading.xt_to_xt.local_unit.chord, 1)
      const tunnel = reading.tunneling
      assert.equal(tunnel.corner.corner, "lower-left")
      assert.deepEqual(tunnel.corner_comparison[0], tunnel.diagonals.a.from)
      assert.deepEqual(tunnel.central_comparison[1], tunnel.corner_comparison[1])
      assert.notDeepEqual(tunnel.ray.signed[0], tunnel.light.signed[0])
      assert.equal(tunnel.historical_to_ninth_mount, null)
      const depths = reading.screen.chest_depths
      close(depths.reliable_monitor.depth, 1.96)
      close(depths.physical_monitor.depth, 1.95)
      close(depths.near.depth, 1.926)
      assert.deepEqual(wall.face_offices, ["Situationing Stage Floor", "ROUNDABOUT Gallery Ceiling"])
      assert.equal(wall.appointed_extent, 6)
      close(wall.collar.chord, 6)
      close(wall.surveyed.developed, 4 * Math.SQRT2)
      assert.deepEqual(wall.surveyed.reciprocal, [...wall.surveyed.signed].reverse())
      close(reading.screen.diagonal_over_edge, Math.SQRT2)
      assert.equal(reading.framing.point_fifteen_identity, null)
      if (electedTurn === 0) {
        assert.deepEqual(turn, {standing: "AT REST", index: 0, acquired: null})
      } else {
        assert.equal(turn.standing, "recorded")
        assert.equal(turn.index, electedTurn)
        assert.equal(turn.event.operation, "surface_open")
        assert.equal(turn.seventh.phase.office, "new-aperture")
        assert.ok(turn.seventh.inverse_residual < 1e-9)
        assert.notDeepEqual(turn.seventh.source.signed, turn.seventh.carried.signed)
        assert.deepEqual(turn.quadrangling.entrances.map(corner => corner.corner), corners)
        assert.deepEqual(turn.quadrangling.legs, legs)
        assert.deepEqual(turn.quadrangling.projectionings, ["A", "B", "A"])
        close(turn.cob.address_separation, 0)
        assert.deepEqual(turn.cob.pin, turn.cob.retained_reference.tail)
        assert.ok(turn.cob.retained_reference.length > 0 && turn.cob.traversaling.length > 0)
        assert.notEqual(turn.cob.retained_reference.extent, turn.cob.traversaling.extent)
        assert.equal(turn.cob.mounted_return, null)
      }
    }

    reciprocal(A.diagonals.a.course.signed, B.diagonals.a.course.signed)
    reciprocal(A.diagonals.b.course.signed, B.diagonals.b.course.signed)
    reciprocal(A.tunneling.ordered_circuit, B.tunneling.ordered_circuit)
    reciprocal(A.yt_to_xt.surveyed.signed, B.yt_to_xt.surveyed.signed)
    reciprocal(A.yt_to_xt.collar.signed, B.yt_to_xt.collar.signed)
    for (const {projectioning_reference: reference, gauge, purchases, scissors, succession} of
        [conjointA, conjointB]) {
      assert.equal(reference.curvature.positions.length, 25)
      assert.deepEqual(reference.curvature.intervals, Array.from({length: 24}, (_, i) => [i, i + 1]))
      assert.equal(reference.inscription.letters.length, 25)
      assert.deepEqual(reference.inscription.letters.slice(12, 13).map(({index, glyph}) => [index, glyph]), [[13, "U"]])
      assert.equal(reference.correspondence, null)
      assert.equal(gauge.a04.fixed, "gauge-6-x")
      assert.deepEqual(gauge.a04.addresses.map(row => row.degrees),
        Array.from({length: 25}, (_, address) => 90 * address / 24))
      assert.deepEqual(gauge.a04.comparisons.map(row => [row.radius, row.delta]), [[1, -.5], [1.5, 0], [2, .5]])
      for (const {reference: point, samples} of gauge.a04.addresses) {
        assert.deepEqual(point, samples[1])
        const distances = samples.map(sample => Math.hypot(...sample.map((x, i) => x - point[i])))
        distances.forEach((distance, i) => close(distance, [.5, 0, .5][i]))
      }
      assert.ok(purchases.every(row => row.source === "AtRestFitment.reservations/0"))
      assert.deepEqual(purchases.map(row => [row.locality, row.amount]), [["HERE", .01], ["OVER ACROSS", .01]])
      assert.equal(scissors.bridge_binding, null)
      if (electedTurn === 0) {
        assert.equal(succession, null)
        assert.equal(await panel.locator("[data-purchasing-turn]").count(), 0)
      }
      else {
        assert.equal(succession.turn, caging.authored.turn)
        assert.equal(succession.road.registration, caging.authored.road)
        assert.deepEqual(succession.road.reciprocal, [...succession.road.forward].reverse())
        assert.equal(succession.occurrence.operation, "surface_open")
        assert.equal(succession.oag.arrival, null)
        assert.equal(succession.light_toward_here.measured, null)
        assert.ok(Number.isFinite(succession.up_by) && Number.isFinite(succession.out_by))
        assert.deepEqual(succession.door_sequence.map(row => [row.preceding, row.turn]), [[0, 1], [1, 2]])
        for (const row of succession.door_sequence) {
          assert.ok(row.door && row.aperture && Array.isArray(row.address))
          assert.ok(Number.isFinite(row.bearing))
          assert.equal(row.purchase, null)
          assert.match(await panel.locator(`[data-purchasing-turn="${row.turn}"]`).textContent(),
            /no registered Purchase Angle/)
        }
        const {history, first_delta, successive_delta} = succession.anchored_traversaling
        assert.deepEqual(history.map(row => row.turn), [1, 2])
        close(first_delta, history[1].delta - history[0].delta)
        assert.equal(successive_delta, null)
        const {turn, opening, forward, reciprocal, camera} = succession.issuing
        assert.equal(turn, electedTurn)
        assert.equal(opening, electedTurn)
        forward.forEach((x, i) => close(x, -reciprocal[i]))
        assert.equal(camera, null)
      }
    }
    reciprocal(conjointA.projectioning_reference.curvature.positions.map(row => row.point),
      conjointB.projectioning_reference.curvature.positions.map(row => row.point))
    if (electedTurn > 0) {
      const circuitA = A.turn.quadrangling
      const circuitB = B.turn.quadrangling
      assert.deepEqual(circuitA.circuit[0], circuitA.circuit.at(-1))
      reciprocal(circuitA.circuit, circuitB.circuit)
      for (const name of Object.keys(circuitA.diagonals)) {
        const first = circuitA.diagonals[name], second = circuitB.diagonals[name]
        reciprocal([first.from, first.toward], [second.from, second.toward])
      }
      reciprocal(A.turn.seventh.carried.signed, B.turn.seventh.carried.signed)
    }

    const inscriptionRows = own => [...own.fixed, ...own.particular, ...own.comparisons]
    const labels = aperture.locator("[data-placed-inscription]:visible")
    await labels.first().waitFor()
    const shown = await hook.evaluate(element => {
      const app = window.liveSocket.owner(element).getHook(element).appliance
      return Object.fromEntries(app.conjointRegard.inscriptionLabels
        .map(({label, anchor}) => [label.dataset.placedInscription, anchor.clone().project(app.camera).toArray()]))
    })
    const seen = await labels.evaluateAll(elements => elements.map(element => {
      const label = element.getBoundingClientRect()
      const view = element.parentElement.getBoundingClientRect()
      const menu = element.closest("#at-rest-aperture").querySelector("#at-rest-things > summary").getBoundingClientRect()
      return {id: element.dataset.placedInscription,
        within: label.top >= view.top && label.bottom <= view.bottom &&
          label.left >= view.left && label.right <= view.right,
        menuClear: label.left >= menu.right || label.right <= menu.left ||
          label.top >= menu.bottom || label.bottom <= menu.top,
        leader: Number.parseFloat(element.previousElementSibling.style.width),
        anchor: [Number.parseFloat(element.previousElementSibling.style.left) / view.width,
          Number.parseFloat(element.previousElementSibling.style.top) / view.height]}
    }))
    assert.ok(seen.length >= 3 && seen.every(row => row.within && row.menuClear && row.leader > 0))
    for (const {id, anchor} of seen) {
      assert.ok(Math.abs(anchor[0] - (shown[id][0] + 1) / 2) < .001)
      assert.ok(Math.abs(anchor[1] - (1 - shown[id][1]) / 2) < .001)
    }
    const flags = {
      references: ["XT TO XT", "XT TO YT", "YT TO YT", "YT TO XT"],
      directed: ["XT TOWARD XT", "XT TOWARD YT", "YT TOWARD YT", "YT TOWARD XT"]
    }
    for (const reading of [inscriptionsA, inscriptionsB]) {
      const fixed = new Map(reading.fixed.map(row => [row.id, row]))
      const ordered = reading.particular.filter(row => row.id.endsWith("-leg"))
      assert.deepEqual(reading.fixed.slice(0, 4).map(row => row.inscription), flags.references)
      assert.deepEqual(ordered.map(row => row.inscription), flags.directed)
      assert.deepEqual(fixed.get("yt-to-yt").points, fixed.get("yt-to-xt").points)
      assert.deepEqual(fixed.get("yt-to-yt").source, fixed.get("yt-to-xt").source)
      close(fixed.get("yt-to-xt").measure.value, 6)
      close(fixed.get("wall-survey").measure.value, 4 * Math.SQRT2)
      close(fixed.get("table-here").measure.value, 1.5)
      close(fixed.get("table-across").measure.value, 1.5)
      assert.equal(fixed.get("reference-pinning").office, "held")
      assert.equal(fixed.get("traversaling-pinning").office, "held")
      assert.deepEqual(ordered[0].from, ordered.at(-1).toward)
      ordered.slice(1).forEach((row, i) => assert.deepEqual(ordered[i].toward, row.from))
      assert.equal(reading.head_trial.mounted_head, null)
      assert.equal(reading.head_trial.withdraw_existing_transform, null)
      close(reading.head_trial.displacement, .45)
      assert.equal(reading.head_trial.boundary_controls.corner.inside, false)
      assert.equal(reading.head_trial.boundary_controls.midpoint.inside, false)
      assert.equal(reading.table_regarding.where_within, null)
      assert.equal(reading.table_regarding.stand_binding, null)
      const {triangle, screen, bow_string: bow, own_screen: ownScreen} = reading.bow_string
      close(triangle.full_edge, .90)
      close(triangle.half_edge, .45)
      close(triangle.normalized_dot, 0)
      close(triangle.diagonal_extent, .45 * Math.SQRT2)
      assert.notDeepEqual(triangle.edge_midpoint, screen.center)
      assert.deepEqual(triangle.base, [triangle.edge_midpoint, screen.center])
      assert.deepEqual(triangle.diagonal, [triangle.edge[0], screen.center])
      assert.equal(reading.reference_bar.conjoint_extent, 12)
      assert.equal(reading.reference_bar.junction, null)
      assert.equal(reading.coiling.phase, "prepared stations and winding")
      assert.equal(reading.coiling.next.degrees - reading.coiling.from.degrees, 45)
      close(reading.coiling.down_from_here, -reading.coiling.up_from_here)
      assert.ok(reading.coiling.radial_chord > 0)
      assert.equal(reading.coiling.acquired_yt_to_yt, null)
      assert.equal(reading.coiling.maximum.lanterning_bugs, 12)
      assert.equal(reading.coiling.maximum.upshift_extents, 8)
      assert.equal(reading.coiling.maximum.elected, null)
      assert.deepEqual(triangle.edge_midpoint, reading.head_trial.midpoint)
      assert.deepEqual(bow.original_return, [...bow.forward].reverse())
      assert.deepEqual(bow.center_return[0], bow.forward.at(-1))
      assert.deepEqual(bow.center_return.at(-1), screen.center)
      assert.ok(bow.inverse_residual < 1e-9 && bow.original_return_gap > 0)
      assert.equal(bow.mounted, null)
      assert.equal(bow.finite_passage, null)
      if (ownScreen) {
        assert.deepEqual(ownScreen.bow_comparison.at(-1), ownScreen.center)
        assert.ok(ownScreen.center_residual < 1e-9)
        assert.equal(ownScreen.turn, electedTurn)
        assert.equal(ownScreen.phase, electedTurn > 0 ? "recorded" : "prepared")
      }
      if (electedTurn > 0) assert.ok(ownScreen)
      const tableMotion = reading.table_regarding.road_in_table_basis
      if (electedTurn === 0) assert.equal(tableMotion, null)
      else {
        close(tableMotion.displacement[2], -.77)
        close(tableMotion.displacement[0], 2.498361316135508)
        close(tableMotion.displacement[1], -2.044113804110867)
      }
      assert.equal(reading.lanterning, null)
      assert.equal(reading.linchpin.fitted_cage_endpoint, null)
      assert.equal(reading.linchpin.measured_extent, null)
      close(reading.linchpin.nozzle_comparison.chord, Math.SQRT2)
      if (electedTurn === 0) assert.equal(reading.head_trial.direct_candidates, undefined)
      else {
        assert.equal(reading.head_trial.turn, electedTurn)
        assert.ok(reading.particular.some(row => row.id === "new-material"))
        assert.ok(reading.particular.some(row => row.id === "nozzle"))
      }
    }
    const right = new Map(inscriptionRows(inscriptionsB).map(row => [row.id, row]))
    for (const row of inscriptionRows(inscriptionsA)) {
      const reflected = right.get(row.id)
      assert.deepEqual(row.source, reflected.source)
      reciprocal(row.points, reflected.points)
      row.native.forEach((point, i) => point.forEach((ordinate, j) => close(ordinate, reflected.native[i][j])))
      assert.equal(await panel.locator(`[data-placed-source="${row.id}"]`).count(), 1)
    }
    reciprocal(inscriptionsA.head_trial.wall, inscriptionsB.head_trial.wall)
    reciprocal([inscriptionsA.head_trial.midpoint], [inscriptionsB.head_trial.midpoint])
    reciprocal(inscriptionsA.bow_string.bow_string.center_return, inscriptionsB.bow_string.bow_string.center_return)
    reciprocal(inscriptionsA.bow_string.triangle.diagonal, inscriptionsB.bow_string.triangle.diagonal)

    if (mode === "pointer" && electedTurn > 0 && process.env.PSM_INSCRIPTION_IMAGES) {
      const canvas = aperture.locator("canvas")
      const frames = () => page.evaluate(() =>
        new Promise(done => requestAnimationFrame(() => requestAnimationFrame(done))))
      const view = () => hook.evaluate(element => window.liveSocket.owner(element)
        .getHook(element).appliance.model.view.elevation)
      async function orbit(key, accept) {
        for (let step = 0; step < 30 && !accept(await view()); step++) {
          await canvas.press(key)
          await frames()
        }
      }
      // Two positions of the same ordinary camera. Both are reached through its existing controls.
      const original = await view()
      await orbit("ArrowUp", angle => angle > 1.25)
      if (await view() === original) await orbit("ArrowDown", angle => angle > 1.25)
      assert.ok(await view() > 1.2)
      await labels.first().waitFor()
      await aperture.screenshot({path: `${process.env.PSM_INSCRIPTION_IMAGES}/regard-plan.png`})
      await orbit("ArrowDown", angle => angle < .12)
      assert.ok(Math.abs(await view()) < .17)
      await labels.first().waitFor()
      await aperture.screenshot({path: `${process.env.PSM_INSCRIPTION_IMAGES}/triangle-regard.png`})
    }

    await act(control("return"))
    assert.equal(await panel.getAttribute("open"), null)
    const afterPose = await hook.evaluate(element => {
      const {center, yaw, elevation, range, zoom} =
        window.liveSocket.owner(element).getHook(element).appliance.model.view
      return {center: center.toArray(), yaw, elevation, range, zoom}
    })
    assert.deepEqual(afterPose, enteringPose)
    const {view: _afterView, ...after} = await snapshot()
    const {view: _beforeView, ...antecedent} = before
    assert.deepEqual(after, antecedent)
    assert.equal(await aperture.locator("[data-placed-inscription]").count(), 0)
    assert.deepEqual(errors, [])
    return {A, B, caging, conjoint: {A: conjointA, B: conjointB},
      inscriptions: {A: inscriptionsA, B: inscriptionsB}, seen, exactReturn: true}
  } finally {
    await context.close()
  }
}

try {
  for (const layout of layouts) {
    const acquired = await owner(profiles.teacher, 2, layout)
    const atRest = await owner(profiles.visitor, 0, layout)
    const pick = ({xt_to_yt, yt_to_xt, screen, return_reference}) =>
      ({xt_to_yt, yt_to_xt, screen, return_reference})
    assert.deepEqual(pick(acquired.A), pick(atRest.A))
    assert.deepEqual(pick(acquired.B), pick(atRest.B))
    const stable = ({id, source, points, measure}) => ({id, source, points, measure})
    for (const chart of ["A", "B"]) {
      const fixed = x => x.inscriptions[chart].fixed
        .filter(row => !row.id.endsWith("-pinning"))
        .map(stable)
      assert.deepEqual(fixed(acquired), fixed(atRest))
    }
    for (const chart of ["A", "B"]) {
      const reference = a => {
        const {triangle, screen, bow_string} = a.inscriptions[chart].bow_string
        return {triangle, screen, bow_string}
      }
      assert.deepEqual(reference(acquired), reference(atRest))
    }
    evidence.layouts.push({layout, acquired, atRest})
    await writeFile(process.env.PSM_EVIDENCE, JSON.stringify(evidence), {mode: 0o600})
    console.log("Completed", layout)
  }
} finally {
  await browser.close()
}
