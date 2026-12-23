import assert from "node:assert/strict"
import {readFile, writeFile, rename} from "node:fs/promises"
import {dirname, join} from "node:path"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const url = process.env.PSM_BROWSER_MACHINE_URL
const expected = process.env.THIRTIETH_EXPECT_BUILD
const input = process.env.PSM_CR181_FIXTURE
const manifest = JSON.parse(await readFile(input, "utf8"))
const {names} = manifest
assert.match(expected, /^[0-9a-f]{40}$/)
assert.match(url, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.equal(new Set(Object.values(names)).size, 3)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []

async function open(name, touch = false) {
  const context = await browser.newContext({reducedMotion: "reduce", hasTouch: touch,
    viewport: touch ? {width: 390, height: 840} : {width: 1280, height: 920}})
  const page = await context.newPage()
  page.setDefaultTimeout(60000)
  page.on("pageerror", error => errors.push(error.message))

  const use = button => touch ? button.tap() : button.click()
  const details = async (id) => {
    const panel = page.locator(id)
    if (await panel.getAttribute("open") === null) await use(panel.locator(":scope > summary"))
  }
  const electPerch = async () => {
    await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), expected)
    await details("#at-rest-things")
    await use(page.locator("#at-rest-choice-ninth-perch"))
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
  }

  await page.goto(url)
  await page.locator(".phx-connected #steward-profile").waitFor()
  await details("#steward-profile")
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(name)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([
    page.waitForNavigation({waitUntil: "domcontentloaded"}),
    use(form.locator('[name="profile[action]"][value="return"]'))
  ])
  await electPerch()

  const hook = page.locator("#at-rest-hook")
  return {
    close: () => context.close(),
    call: (action, fields = {}) => hook.evaluate((element, packet) => new Promise(resolve => {
      const app = window.liveSocket.owner(element).getHook(element).appliance
      app.sendPreference("at-rest-harbor-exchange", {source: app.context.selected.source, purpose: "harbor-regard", ...packet}, resolve)
    }), {action, ...fields}),
    resume: async () => { await page.reload(); await electPerch() },
    phase: () => hook.evaluate(element => {
      const app = window.liveSocket.owner(element).getHook(element).appliance
      const {turn, sequence, material_present} = app.context.standing
      const gallery = document.querySelector("#at-rest-gallery-plan")
      return {turn, sequence, material_present, receipt: app.context.restep.acquired ?? null,
        plan: {body: JSON.parse(gallery.dataset.body), reference: JSON.parse(gallery.dataset.reference),
          doors: Array.from(gallery.querySelectorAll("[data-plan-door]"), door => Number(door.dataset.planDoor))}}
    })
  }
}

const close = (a, b) => {
  a.forEach((value, i) => assert.ok(Math.abs(value - b[i]) < 1e-9))
}
const inverse = ([x, y, z]) => [x - 3, .4 - z, y - 5.02]
const refused = reply => {
  assert.ok(reply.refusal)
  for (const key of ["receipt", "metadata", "marble", "invitation", "review"]) {
    assert.equal(reply[key], undefined)
  }
}

try {
  const a = await open(names.origin)
  const b = await open(names.receiver)
  const baseline = [await a.phase(), await b.phase()]
  assert.deepEqual(baseline.map(phase => phase.turn), [1, 0])
  assert.deepEqual(baseline.map(phase => phase.plan.doors), [[1,2,3,4,5,6,7,8],[1,2,3,4,5,6,7,8]])

  console.log("Furnishing the saved FT section on the authenticated native Harbor.")
  const own = {kind: "acquired", chart: "A"}
  const originated = await a.call("own", own)
  assert.ok(originated.harbor?.source, originated.refusal)
  const selection = {...own, binding: originated.harbor.source, occasion: null,
    bearing: "provision", start: 3, count: 8}
  const preparedSelection = await a.call("inquire", selection)
  assert.ok(preparedSelection.ticket, preparedSelection.refusal)
  const fashioned = await a.call("fashion", {...selection, ticket: preparedSelection.ticket})
  assert.ok(fashioned.harbor?.occasion, fashioned.refusal)
  const fields = {...own, binding: fashioned.harbor.source, occasion: fashioned.harbor.occasion,
    includeSection: true, pupil: names.receiver}
  const hail = async () => {
    const prepared = await a.call("prepare", fields)
    assert.ok(prepared.ticket && prepared.includesSection, prepared.refusal)
    const issued = await a.call("hail", {...fields, ticket: prepared.ticket})
    assert.ok(issued.invitation, issued.refusal)
    return issued.invitation
  }

  const preWithdraw = await hail()
  const revocation = await a.call("withdraw", {invitation: preWithdraw})
  assert.equal(revocation.withdrawn, true, revocation.refusal)
  refused(await b.call("metadata", {invitation: preWithdraw}))
  const invitation = await hail()
  refused(await a.call("metadata", {invitation}))
  refused(await b.call("metadata", {invitation, holding: "foreign"}))
  const unrelated = await open(names.unrelated)
  refused(await unrelated.call("metadata", {invitation}))
  await unrelated.close()

  const pending = await b.call("metadata", {invitation})
  assert.equal(pending.hailingReceived, false)
  const marble = pending.marble
  assert.ok(marble?.charts?.A && marble.charts.B)
  const prepared = pending.review?.prepared_receiver
  assert.ok(prepared, pending.refusal)
  close(prepared.receiver.origin, manifest.own_two_b)
  for (const chart of ["A", "B"]) assert.equal(marble.charts[chart].stations.length, 17)
  close(inverse(marble.charts.B.fifth), marble.charts.A.fifth)
  assert.deepEqual(await b.call("return"), {returned: true})
  assert.deepEqual(await b.phase(), baseline[1])

  const current = await b.call("metadata", {invitation})
  refused(await b.call("respond", {invitation, ticket: pending.ticket, answer: "receive-hailing"}))
  const latest = await b.call("metadata", {invitation})
  assert.deepEqual(latest.review, current.review)
  console.log("Receiving the addressed section from the independent prepared TWO.")
  const accepted = await b.call("respond", {invitation, ticket: latest.ticket, answer: "receive-hailing"})
  assert.ok(accepted.receipt, accepted.refusal)
  assert.equal(accepted.hailingReceived, true)
  const receipt = accepted.receipt
  const optics = receipt.optical_approach
  assert.deepEqual([optics.furnishing.turn, optics.approaching.turn], [1, 0])
  assert.notEqual(optics.furnishing.provenance, optics.approaching.provenance)
  assert.deepEqual(optics.approaching.ray, receipt.receiving.rays.eye)
  assert.deepEqual(optics.approaching.light, receipt.receiving.rays.light)
  assert.ok(optics.furnished_ray_in_approaching_chart.inverse_residual < 1e-9)
  assert.ok(receipt.inverse < 1e-9)
  assert.equal(receipt.finite_receiving.common_forward_light, false)
  assert.equal(receipt.mounted, null)
  const projected = receipt.projected_hailing ?? null
  if (expected === "7ab0ced5877c2e2c7c4a5d8a43e2589090a72f9e") {
    assert.deepEqual(latest.review.projected_hailing, projected)
    assert.equal(projected.registration, receipt.registration)
    assert.equal(projected.source, "FurnishingSurface.fifth_projection/0")
    assert.equal(projected.toward.office, "TENTH · addressed Hailing")
    assert.equal(projected.toward.regarding_from, "own TWO")
    assert.notEqual(projected.from.rooming, projected.toward.rooming)
    for (const chart of ["A", "B"]) {
      assert.equal(marble.charts[chart].installed_join.registration, receipt.registration)
      assert.deepEqual(marble.charts[chart].installed_join.geometry, projected.charts[chart])
    }
    close(projected.charts.B.own_two, manifest.own_two_b)
    close(inverse(projected.charts.B.from_five), projected.charts.A.from_five)
    assert.equal(optics.finite_following.common_forward_point, null)
    for (const result of Object.values(optics.finite_following.cuts)) {
      assert.equal(result.standing, "outside finite Screen")
      assert.ok(result.hit.parameter > 0)
      assert.equal(result.return_to_origin, null)
    }
  }

  const refreshed = await b.call("metadata", {invitation})
  assert.deepEqual(refreshed.receipt, receipt)
  assert.equal(refreshed.hailingReceived, true)
  refused(await b.call("respond", {invitation, ticket: refreshed.ticket, answer: "receive-hailing"}))
  const returnRead = await b.call("metadata", {invitation})
  const sentBack = await b.call("respond", {invitation, ticket: returnRead.ticket, answer: "returned"})
  assert.equal(sentBack.response, "returned", sentBack.refusal)
  const originatingRead = await a.call("outcome", {invitation})
  assert.equal(originatingRead.outcome, "returned")
  assert.equal(originatingRead.hailingReceived, true)
  assert.equal(originatingRead.term, manifest.term)

  await b.resume()
  const desktop = await b.call("metadata", {invitation})
  assert.equal(desktop.outcome, "returned")
  assert.equal(desktop.receipt.registration, receipt.registration)
  await a.resume()
  assert.deepEqual(await a.call("outcome", {invitation}), originatingRead)
  assert.deepEqual(await a.phase(), baseline[0])
  assert.deepEqual(await b.phase(), baseline[1])
  await b.close()

  const touch = await open(names.receiver, true)
  const touchResult = await touch.call("metadata", {invitation})
  assert.deepEqual(touchResult, desktop)
  assert.deepEqual(touchResult.receipt.optical_approach.finite_following, desktop.receipt.optical_approach.finite_following)
  assert.deepEqual(await touch.phase(), baseline[1])
  assert.deepEqual(errors, [])

  const output = join(dirname(input), "browser.json")
  const selectedOptics = {
    order: optics.order, signed_transport: optics.furnished_ray_in_approaching_chart,
    issuing_ray: optics.furnishing.ray, receiving_ray: optics.approaching.ray,
    receiving_light: optics.approaching.light, finite_following: optics.finite_following,
    receiving_ray_interface: optics.approaching.ray_interface,
    receiving_light_interface: optics.approaching.light_interface
  }
  const evidence = {
    build: expected,
    initial: baseline.map(({turn, sequence, material_present, plan}) =>
      ({turn, sequence, material_present, orderedPlanDoors: plan.doors})),
    preparedTwo: {origin: prepared.receiver.origin, chart: prepared.chart, from: prepared.here.point},
    installedJoin: Object.fromEntries(["A", "B"].map(chart =>
      [chart, {fifth: marble.charts[chart].fifth, stations: marble.charts[chart].stations.length,
        installed_join: marble.charts[chart].installed_join}])),
    receipt: {registration: receipt.registration, inverse: receipt.inverse, finite_receiving: receipt.finite_receiving,
      optics: selectedOptics, mounted: receipt.mounted, prospectiveDeparture: receipt.pretending_departure},
    projectedHailing: projected && {
      scope: projected.scope, registration: projected.registration, source: projected.source,
      from: {office: projected.from.office, turn: projected.from.turn},
      toward: {office: projected.toward.office, turn: projected.toward.turn,
        address: projected.toward.address, regarding_from: projected.toward.regarding_from},
      charts: projected.charts, distinctRoomings: projected.from.rooming !== projected.toward.rooming
    },
    after_receipt_marble_present: Boolean(refreshed.marble),
    outcome: {returned: true, sameTerm: originatingRead.term, exactDesktopReload: true, exactTouchRead: true},
    controls: {withdrawnRefused: true, foreignRefused: true, wrongHoldingRefused: true,
      staleTicketRefused: true, duplicateReceiptRefused: true, immutablePlan: true}
  }
  await writeFile(output + ".next", JSON.stringify(evidence, null, 2) + "\n")
  await rename(output + ".next", output)
  console.log("The authorized receipt and Return survived desktop reload and touch readback.")
} finally {
  await browser.close()
}
