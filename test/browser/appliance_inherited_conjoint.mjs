import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const url = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
assert.match(url, /^http:\/\/127\.0\.0\.1:(14554|4402)\/machine\/at-rest$/)
assert.match(build, /^[0-9a-f]{40}$/)
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const cases = []
try {
  for (const [width, height, hasTouch] of [[1280, 920, false], [390, 844, true], [844, 390, true]]) {
    const page = await browser.newPage({viewport: {width, height}, hasTouch})
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    const press = node => hasTouch ? node.tap() : node.press("Enter")
    const aperture = page.locator("#at-rest-aperture")
    const panel = page.locator("#at-rest-conjoint")
    const summary = panel.locator(":scope > summary")
    const action = name => panel.locator('[data-conjoint-action="' + name + '"]')
    const chart = name => panel.and(page.locator('[data-chart="' + name + '"]')).waitFor()
    const read = () => page.locator("#at-rest-hook").evaluate(node => {
      const app = window.liveSocket.owner(node).getHook(node).appliance
      return {holding: app.context.standing, packet: app.conjointRegard.measurement, view: app.aperture.dataset.view}
    })

    assert.equal((await page.goto(url)).status(), 200)
    await page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    const before = await read()
    const retired = page.locator('[data-architecture="furnishing-open"][data-value="pedal"]')
    assert.equal(await retired.count(), 0)
    const refusal = await page.locator("#at-rest-hook").evaluate(node => {
      const hook = window.liveSocket.owner(node).getHook(node)
      return new Promise(resolve => hook.pushEvent("at-rest-bounded-furnishing",
        {mode: "pedal", request: "historical-pedal-transport"}, resolve))
    })
    assert.equal(refusal.request, "historical-pedal-transport")
    assert.match(refusal.refusal, /withdrawn.*Projectioning Cross/)
    assert.deepEqual((await read()).holding, before.holding)

    await page.locator("#at-rest-things > summary").press("Enter")
    await page.locator('#at-rest-thing-list [data-thing="ninth-perch"]').press("Enter")
    await aperture.and(page.locator('[data-selected="ninth-perch"]')).waitFor()
    const entry = await read()
    await press(summary)
    await chart("A")
    await press(panel.locator("[data-conjoint-zero] > summary"))
    await panel.locator("[data-conjoint-body]").getByText(/0.0113575/).waitFor()

    await panel.locator("[data-conjoint-pan]").getByText(/intentional refusal -0.15/).waitFor()
    await panel.locator("[data-conjoint-ray-line]").getByText(/intentionally misses/).waitFor()
    const packet = (await read()).packet
    const rayLine = packet.ray_line
    assert.equal(rayLine.closed_crossing_witness, true)
    assert.equal(rayLine.regarding.hit.inside, true)
    assert.equal(rayLine.projectioning.hit.inside, false)
    assert.ok(rayLine.projectioning.hit.parameter > 0)
    assert.ok(Math.abs(rayLine.projectioning.hit.uv[1] - 1.2174246911) < 1e-8)
    assert.equal(rayLine.line.mounted_transfer, null)
    assert.equal(rayLine.material_permission, null)
    const pan = packet.phase.seat_pan
    assert.equal(packet.phase.pending.phase, "pending")
    assert.equal(packet.phase.pending.opened, false)
    assert.equal(pan.mounted_opening, null)
    assert.equal(pan.material_release, null)
    assert.equal(pan.closed_stock.refusal.occupiedPassageAvailable, false)
    assert.ok(pan.detached_relief.margin > 0)
    const a = packet.appointed_body
    assert.equal(a.body.locality, "FROM TWO")
    assert.deepEqual(a.letter.address, [0, 0])
    assert.ok(Math.abs(a.letter.unit_chart.extent - Math.SQRT2) < 1e-12)
    assert.ok(Math.abs(a.letter.stock.extent - 1.5) < 1e-12)
    assert.equal(a.glass.fixed_eye_hit.inside, false)
    assert.equal(a.openings.machine.pupil, null)
    assert.equal(a.openings.human.issue_point, null)
    const currentA = (await read()).view
    await press(action("B"))
    await chart("B")
    const bPacket = (await read()).packet
    const b = bPacket.appointed_body
    assert.deepEqual(bPacket.phase.seat_pan.closed_stock.outward.map(value => value || 0), [0, 0, 1])
    assert.equal(bPacket.ray_line.closed_crossing_witness, true)
    assert.equal(bPacket.ray_line.projectioning.hit.inside, false)
    assert.ok(Math.abs(b.glass.issuing_residual[2] + a.glass.issuing_residual[1]) < 1e-12)
    await press(action("A"))
    await chart("A")
    await page.waitForFunction(pose => document.querySelector("#at-rest-aperture").dataset.view === pose, currentA)
    await press(action("return"))
    await page.waitForFunction(pose => document.querySelector("#at-rest-aperture").dataset.view === pose, entry.view)
    assert.ok(await summary.evaluate(node => node === document.activeElement))
    assert.deepEqual((await read()).holding, entry.holding)
    assert.deepEqual(errors, [])
    cases.push({viewport: [width, height], hasTouch, exactReciprocalReturn: true,
      letter: a.letter.address, diagonal: a.letter.unit_chart.extent, monitorExtent: a.letter.stock.extent,
      glassResidualA: a.glass.issuing_residual, glassResidualB: b.glass.issuing_residual, retiredPedal: refusal.refusal, protectedPan: pan.invariant, occupiedMargin: pan.closed_stock.refusal.margin,
      rayLine: {eye: rayLine.regarding.hit, light: rayLine.projectioning.hit}})
    await page.close()
  }
} finally {
  await browser.close()
}

const evidence = JSON.stringify({build, entrance: url, cases}, null, 2) + "\n"
if (process.env.PSM_INHERITED_EVIDENCE) await writeFile(process.env.PSM_INHERITED_EVIDENCE, evidence)
process.stdout.write(evidence)
