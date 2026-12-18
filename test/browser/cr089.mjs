import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_CR089_FIXTURE_FILE, "utf8"))
const evidencePath = process.env.PSM_EVIDENCE
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const layouts = [[1280, 920, "pointer"], [390, 844, "touch"], [844, 390, "keyboard"]]
const evidence = []

async function approach(profile, width, height, input) {
  const context = await browser.newContext({viewport: {width,height}, hasTouch: input === "touch", reducedMotion: "reduce"})
  const page = await context.newPage()
  page.setDefaultTimeout(32000)
  const errors = []
  page.on("pageerror", error => errors.push(error.message))
  const act = control => input === "touch" ? control.tap() : input === "keyboard" ? control.press("Enter") : control.click()
  const open = async details => {
    if (await details.getAttribute("open") === null) await act(details.locator(":scope > summary"))
  }
  assert.equal((await page.goto(entrance)).status(), 200)
  await page.locator(".phx-connected #at-rest-aperture[data-renderer=three]").waitFor()
  await open(page.locator("#steward-profile"))
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(profile)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([page.waitForNavigation({waitUntil:"domcontentloaded"}),
    act(form.locator('[name="profile[action]"][value="return"]'))])
  await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
  await open(page.locator("#at-rest-things"))
  await act(page.locator("#at-rest-choice-ninth-perch"))
  await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
  await page.locator("#at-rest-canvas").evaluate(() => new Promise(resolve =>
    requestAnimationFrame(() => requestAnimationFrame(resolve))))
  const pose = () => page.locator("#at-rest-aperture").evaluate(el =>
    new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(() => resolve(el.dataset.view)))))
  const crossed = profile === fixture.crossed
  const before = await pose()
  await open(page.locator("#at-rest-understage"))
  const part = key => page.locator("[data-en-helmet-" + key + "]")
  const button = key => page.locator('[data-docent="furnishing-helmet-' + key + '"]')
  const operate = key => act(button(key))
  await open(page.locator("[data-en-helmet]"))
  const receipts = []
  for (const chart of ["A","B"]) {
    await part("face").selectOption(chart)
    await operate("arcs")
    await part("course").waitFor()
    const read = JSON.parse(await part("arc-reading").textContent())
    assert.equal(read.chart,chart)
    assert.equal(read.acquired.turn,2)
    assert.equal(read.mount.mounted,null)
    const phases = read.mount.cushion_phases
    assert.ok(phases.first_puffing.occasion < phases.second_xt.occasion)
    assert.ok(phases.second_xt.occasion < phases.second_xt.confirmed_occasion)
    assert.equal(phases.first_puffing.fitted_footprint,null)
    assert.equal(phases.second_xt.fitted_footprint,null)
    const needle = read.mount.central_needle
    assert.equal(needle.center_appointment,"THE NEEDLE STANDS THROUGH THE CENTER")
    assert.equal(needle.fitted_center,null)
    for (const [i,trial] of needle.trial_spans.entries()) {
      assert.ok(Math.abs(trial.half-[.106536379,.127008858,.1362188625][i])<1e-9)
      const [from,toward] = trial.signed_half_offsets
      assert.ok(from.every((value,k)=>Math.abs(value+toward[k])<1e-12))
    }
    assert.ok(Math.abs(read.mount.collar.separation-(crossed ? 1.728035085 : 0)) < 1e-9)
    for (const line of [read.mount.collar.here,read.mount.collar.there]) {
      assert.equal(line.prepared_stock.interval,null)
      assert.equal(line.contact,null)
      for (const face of [line.prepared_stock.cushion,line.prepared_stock.pan_interface]) {
        assert.equal(face.segment_hit,false)
        assert.ok(Math.abs(face.forward.parameter+face.reverse.parameter-1)<1e-9)
        assert.ok(face.inverse_error<1e-9)
      }
    }
    assert.equal(await button("over").isDisabled(),true)
    await part("address").fill("0")
    await operate("bind")
    assert.equal(await button("seat").isDisabled(),true)
    await part("address").fill("1")
    await operate("bind")
    await part("course-status").getByText(/Ready to RE-SEAT/).waitFor()
    const {course,quarter} = JSON.parse(await part("course-reading").textContent())
    assert.equal(course.occurrence.mark,"R")
    assert.equal(course.binding.term,read.pocketing.binding.revision)
    assert.equal(course.binding.turn,2)
    assert.equal(course.chart,chart)
    assert.equal(course.pinning,null)
    assert.ok(course.crossing.inverse < 1e-9)
    assert.equal(course.crossing.faces.length,2)
    assert.deepEqual(course.alongside,read.pocketing.terminal_comparison)
    assert.equal(course.acquisition.pin.length,3)
    assert.equal(read.mount.quarter_controls.minimum_signed_advance,-.48)
    assert.equal(read.mount.quarter_controls.corner_minimum,-.54)
    assert.equal(read.mount.table.thickness_across,0)
    assert.equal(course.sleeve,null)
    assert.equal(course.staging.phase,"re-seated")
    assert.equal(course.seventh.carried.length,4)
    assert.ok(quarter.inverseError<1e-9)
    assert.ok(Math.abs(quarter.degrees+16.830565983)<1e-9)
    assert.ok(Math.abs(quarter.cornerMiss-.002926938)<1e-9)
    receipts.push([course.binding.token,course.occurrence.identity,course.seventh])
    for (const action of ["seat","over","around-about"]) {
      assert.equal(await button("head").isDisabled(),true)
      await operate(action)
      if (action === "seat") {
        const note = await part("course-status").textContent()
        assert.match(note,/Cushion–Pan span 0\/2 Collar lines/)
        assert.match(note,/Needle through the center/)
        assert.match(note,/FIRST PUFFING FROM WITHIN → SECOND XT TOWARD ROOMING FROM HERE/)
      }
      assert.equal(await button(action).isDisabled(),true)
    }
    assert.equal(await button("head").isDisabled(),crossed)
    if (crossed) {
      assert.equal(course.presentation,null)
      assert.match(await part("course-status").textContent(),/No matching prior Eye/)
    } else {
      await operate("head")
      assert.equal(await button("head").isDisabled(),true)
      assert.match(await part("course-status").textContent(),/180° once/)
      assert.ok(course.presentation.center.uv.every(v => Math.abs(v-.5)<1e-9))
    }
    await operate("back")
    assert.equal(await pose(),before)
    assert.equal(await part("course-reading").textContent(),"")
    assert.equal(await button("bind").evaluate(el => el === document.activeElement),true)
    await operate("bind")
    await part("address").fill("2")
    await operate("later")
    assert.equal(await button("seat").isDisabled(),true)
    assert.equal(await part("course-reading").textContent(),"")
    assert.equal(await page.locator("#at-rest-canvas").count(),1)
    evidence.push({width,height,input,chart,crossed,turn:course.binding.turn,
      separation:read.mount.collar.separation,nearest:course.terminal.sample_distance,
      comparativeNeedleHalves:needle.trial_spans.map(trial=>trial.half),
      phases,
      preparedStock:[read.mount.collar.here,read.mount.collar.there].map(line=>({
        cushionParameter:line.prepared_stock.cushion.forward.parameter,
        panParameter:line.prepared_stock.pan_interface.forward.parameter,
        inverse:[line.prepared_stock.cushion.inverse_error,line.prepared_stock.pan_interface.inverse_error],
        interval:line.prepared_stock.interval
      })),
      angle:quarter.degrees,cornerMiss:quarter.cornerMiss,inverse:quarter.inverseError,
      gauge:course.presentation?.center.uv ?? null,returned:true})
  }
  assert.deepEqual(...receipts)
  await operate("return")
  assert.equal(await pose(),before)
  assert.deepEqual(errors,[])
  await context.close()
}

try {
  for (const layout of layouts) await approach(fixture.name,...layout)
  await approach(fixture.crossed,...layouts[0])
  await writeFile(evidencePath,JSON.stringify({build,evidence}))
  console.log("Passed",evidence.length,"signed /02 browser readings",build)
} finally {
  await browser.close()
}
