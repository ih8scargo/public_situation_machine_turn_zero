import assert from "node:assert/strict"
import { readFile, writeFile } from "node:fs/promises"

const { chromium } = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
assert.match(build, /^[a-f0-9]{40}$/)
const browser = await chromium.launch({ executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"] })

async function checkCards(profile, startChart, touch) {
  const page = await browser.newPage({ viewport: { width: 1280, height: 940 }, hasTouch:touch })
  const errors = []
  page.on("pageerror", error => errors.push(error.message))
  assert.equal((await page.goto(entrance)).status(), 200)
  await page.locator("#at-rest-aperture[data-view]").waitFor()
  if (profile) {
    const steward = page.locator("#steward-profile")
    await steward.locator(":scope > summary").click()
    await steward.locator("#profile_name").fill(profile)
    await steward.locator("#profile_password").fill("synthetic-private-passphrase")
    await steward.locator('[name="profile[action]"][value="return"]').click()
    await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
  }

  const main = page.locator("#at-rest")
  const aperture = page.locator("#at-rest-aperture")
  const item = id => page.locator(`#ninth-course-${id}`)
  const course = page.locator("[data-ninth-course]")
  const context = async () => ({
    standing: await main.getAttribute("data-standing"),
    receiver: await main.getAttribute("data-encompassing-context"),
    view: await aperture.getAttribute("data-view")
  })
  const read = () => course.getAttribute("data-reading").then(JSON.parse)
  const act = id => touch ? item(id).tap() : item(id).press("Enter")
  const at = (ordinal, chart) => page.waitForFunction(([number, side]) => {
    const value = JSON.parse(document.querySelector("[data-ninth-course]").dataset.reading || "null")
    return value?.ordinal === number && value?.chart === side && value?.shared_seat
  }, [ordinal, chart])
  const compare = async (ordinal, chart) => {
    await at(ordinal, chart)
    const card = await read()
    assert.equal(card.shared_seat.material_delta, 0)
    assert.equal(card.shared_seat.supported_join, null)
    assert.equal(card.shared_seat.approval.office, "Stewardly Co-Occupancyingship")
    assert.equal(card.shared_seat.operative_seam.optics.common_forward_light, null)
    assert.equal(card.shared_seat.operative_seam.road_and_gauge.realized_arrival, null)
    assert.equal(card.shared_seat.operative_seam.receiving.accepted_interval, null)
    assert.equal(card.shared_seat.previous === null, ordinal === 0)
    assert.equal(card.shared_seat.next === null, ordinal === 9)
    assert.match(await item("shared-turn").textContent(), /TURN 0.*change from this read: 0/)
    assert.match(await item("shared-support").textContent(), /Seat.*Table.*UP/)
    return card
  }

  assert.equal(await main.getAttribute("data-build"), build)
  const before = await context()
  await item("open").focus()
  await page.keyboard.press("Enter")
  await at(0, "A")
  if (startChart === "B") {
    await act("reciprocal")
    await at(0, "B")
  }
  await item("shared-seat").locator(":scope > summary").click()
  assert.match(await item("shared-approval").textContent(), /Stewardly Co-Occupancyingship.*embodied PRETEND/)
  await item("operative-seam").locator(":scope > summary").press("Enter")
  assert.equal(await item("operative-roots").locator("dt").count(), 5)
  assert.match(await item("operative-roots").textContent(), /finite forward hits in the pure-UP comparison: 0/)
  const a = []
  for (let n = 0; n < 10; n += 1) {
    if (n > 0) await act("next")
    a.push(await compare(n, startChart))
  }

  const other = startChart === "A" ? "B" : "A"
  await act("reciprocal")
  const b = []
  for (let n = 9; n >= 0; n -= 1) {
    if (n < 9) await act("back")
    const card = await compare(n, other)
    assert.equal(a[n].native_return_to, card.card)
    assert.equal(card.native_return_to, a[n].card)
    b.push(card.card)
  }
  assert.equal(await item("shared-seat").getAttribute("open"), "")
  assert.equal(new Set([...a.map(card => card.card), ...b]).size, 20)

  if (profile) {
    await item("card").selectOption("8")
    await at(8, other)
    const expose = id => item(id).locator(":scope > summary").press("Enter")
    const waitRead = (domain, expect) => page.waitForFunction(([domain, expect]) => {
      const result = JSON.parse(document.getElementById("ninth-course").dataset.reading || "null")
      const value = result?.[domain]
      return (value?.registered?.face?.id ?? value?.signed?.station?.index) === expect
    }, [domain, expect])
    await expose("cage-face")
    await act("cage-read")
    await waitRead("cage_addressing","EIGHT/3/3/3/face/Y/1")
    const selected = (await read()).cage_addressing
    assert.equal(selected.census.addresses,512)
    assert.equal(selected.census.localFaces,3072)
    assert.equal(selected.census.interiorInterfaces,1344)
    assert.equal(selected.census.boundaryFaces,384)
    assert.equal(selected.pipe.emitted_boundary_occurrences,200)
    const expectedOrigin = other === "A" ? [4,4,-3] : [7,2.02,-3.6]
    assert.ok(selected.registered.signed.origin.every((value,index) => Math.abs(value - expectedOrigin[index]) < 1e-9))
    await act("cage-opposite")
    await waitRead("cage_addressing","EIGHT/3/4/3/face/Y/-1")
    const opposite = (await read()).cage_addressing.registered
    assert.equal(opposite.face.interface,selected.registered.face.interface)
    assert.deepEqual(opposite.signed.origin,selected.registered.signed.origin)
    for (const [axis, sign] of [[0,1],[1,-1],[2,-1]]) {
      assert.ok(opposite.signed.basis[axis].every((n,i) =>
        Math.abs(n - sign * selected.registered.signed.basis[axis][i]) < 1e-9))
    }
    await item("cage-cell").fill("EIGHT/0/0/0")
    await item("cage-normal").selectOption("X/-1")
    await act("cage-read")
    await waitRead("cage_addressing","EIGHT/0/0/0/face/X/-1")
    await act("cage-opposite")
    await item("cage-status").getByText(/no neighboring Cage/).waitFor()
    assert.equal((await read()).cage_addressing.registered.status,"boundary")

    await expose("signed-winding")
    await act("winding-start")
    await waitRead("winding_addressing",0)
    for (let index = 1; index <= 8; index++) {
      await act("winding-next")
      await waitRead("winding_addressing",index)
    }
    const wrapped = (await read()).winding_addressing.signed
    assert.equal(wrapped.station.winding,1)
    assert.equal(wrapped.station.sample,96)
    assert.equal(wrapped.adjacent.prior.sample_step,12)
    assert.equal(wrapped.adjacent.prior.degrees,-45)
    assert.ok(wrapped.adjacent.prior.residual < 1e-9)
    await act("winding-back")
    await waitRead("winding_addressing",7)
    const beforeWrap = (await read()).winding_addressing.signed
    assert.equal(beforeWrap.station.sample,12)
    assert.equal(beforeWrap.station.winding,0)
    assert.equal(beforeWrap.adjacent.next.sample_step,-12)
    assert.ok(beforeWrap.adjacent.next.residual < 1e-9)

    await item("card").selectOption("0")
    await at(0,other)
    const five = (await read()).prepared_stations
    assert.deepEqual(five.rows.map(row => row.station),[24,25,26,27,28])
    assert.equal(five.maximum,26)
    const fixed = five.rows[2].reference
    await expose("prepared-stations")
    await item("prepared-station").selectOption("26")
    await item("hip-pitch").selectOption("45")
    await item("prepared-station-status").getByText(/Station 26.*0.050000000.*45°/).waitFor()
    await item("hip-pitch").selectOption("-45")
    await item("prepared-station-status").getByText(/Station 26.*-45°/).waitFor()
    await item("hip-pitch").selectOption("0")
    await item("prepared-station-status").getByText(/Station 26.*pitch 0°/).waitFor()
    assert.deepEqual((await read()).prepared_stations.rows[2].reference,fixed)
  }

  await item("return").click()
  assert.equal(await course.getAttribute("data-reading"), null)
  assert.equal(await item("shared-turn").textContent(), "")
  assert.equal(await item("operative-roots").textContent(), "")
  assert.deepEqual(await context(), before)
  assert.equal(await page.evaluate(() => document.activeElement.id), "ninth-course-open")
  assert.deepEqual(errors, [])
  await page.close()
  return {
    build, faces: 20, startChart, reciprocalIdentities: true, unchangedStanding: true,
    exactReturn: true, cageAndWinding: Boolean(profile), pageErrors: errors
  }
}

try {
  const fixture = process.env.PSM_CARD_OWNERS_FILE
  const profiles = fixture ? JSON.parse(await readFile(fixture, "utf8")).map(pair => [pair.pupil,pair.chart]) : [[null,"A"]]
  const evidence = []
  for (const [profile, chart] of profiles) evidence.push(await checkCards(profile, chart, chart === "B"))
  if (process.env.PSM_SHARED_SEAT_EVIDENCE) {
    const report = fixture ? {build, ownerCourses:evidence} : {
      build, faces: 20, order: "A ZERO → NINTH, B NINTH → ZERO",
      reciprocalIdentities: true, unchangedStanding: true, exactReturn: true, pageErrors:evidence[0].pageErrors
    }
    await writeFile(process.env.PSM_SHARED_SEAT_EVIDENCE, JSON.stringify(report, null, 2) + "\n")
  }
  console.log(fixture ? JSON.stringify(evidence) : "PASS shared Seat reading through twenty native faces and exact Return")
} finally {
  await browser.close()
}
