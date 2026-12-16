import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_CR058_FIXTURE_FILE, "utf8"))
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
  page.setDefaultTimeout(18000)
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
  const card = key => page.locator("#ninth-course-" + key)
  const press = key => act(card(key))
  const before = await pose()
  await press("open")
  const at = async chart => {
    await page.waitForFunction(chart => JSON.parse(document.querySelector("[data-ninth-course]").dataset.reading ?? "null")?.chart === chart,chart)
    return JSON.parse(await page.locator("[data-ninth-course]").getAttribute("data-reading"))
  }
  await at("A")
  await card("card").selectOption("3")
  await page.waitForFunction(() => JSON.parse(document.querySelector("[data-ninth-course]").dataset.reading ?? "null")?.ordinal === 3)
  const rows = []
  let source
  for (const chart of ["A","B"]) {
    if (chart === "B") await press("reciprocal")
    const read = await at(chart)
    assert.equal(read.receiver.phase,"acquired")
    assert.equal(read.receiver.identity.turn,2)
    if (source) assert.deepEqual(read.receiver.identity,source)
    source = read.receiver.identity
    await open(card("approach"))
    const status = () => card("approach-status").textContent()
    for (const id of ["two","monitor","flat","inscribed"]) {
      await card("square").selectOption(id)
      const entry = await pose()
      await press("toward")
      assert.match(await status(),/Begin FROM/)
      assert.equal(await pose(),entry)
      await press("from")
      const from = await pose()
      await press("through")
      assert.match(await status(),/Finite entry refused/)
      assert.notEqual(await pose(),from)
      await press("toward")
      assert.match(await status(),/Center within/)
      assert.notEqual(await pose(),from)
      await press("restore")
      assert.equal(await pose(),entry)
      await press("from")
      await press("through")
      await press("material")
      assert.match(await status(),/SECOND XT toward YT/)
      const obstruction = (await status()).includes("Monitor obstructs")
      const ray = read.receiver.approaches[id]
      if (!obstruction && ray.hit?.parameter > 0) {
        const end = await page.locator("#at-rest-hook").evaluate(el => {
          const group = window.liveSocket.owner(el).getHook(el).appliance.cardMeasure
          const points = group.children.at(-1).geometry.getAttribute("position")
          return [points.getX(1),points.getY(1),points.getZ(1)]
        })
        const [x,y,z] = ray.hit.point
        const native = chart === "A" ? [x,y,z] : [x-3,.4-z,y-5.02]
        assert.ok(Math.hypot(...end.map((v,i) => v-native[i])) < 1e-5)
      }
      await press("reference")
      assert.match(await status(),/WEDGING/)
      await press("restore")
      assert.equal(await pose(),entry)
      rows.push({id,chart,obstruction,finite:read.receiver.approaches[id].forward_inside})
    }
  }
  const motor = []
  for (const ordinal of [8,9]) {
    await card("card").selectOption(String(ordinal))
    await page.waitForFunction(n => JSON.parse(document.querySelector("[data-ninth-course]").dataset.reading ?? "null")?.ordinal === n,ordinal)
    for (let side = 0; side < 2; side++) {
      const read = JSON.parse(await page.locator("[data-ninth-course]").getAttribute("data-reading"))
      await open(card("approach"))
      assert.equal(read.motor.moves.length,ordinal+4)
      assert.equal(read.motor.bearing,ordinal === 8 ? "ROUNDABOUT" : "DOWN UNDER")
      const entry = await pose()
      for (const [index,move] of read.motor.moves.entries()) {
        await card("move").selectOption({index})
        await press("motor")
        assert.ok((await card("approach-status").textContent()).includes(move.label))
        if (move.operation === "square") {
          const view = JSON.parse(await pose())
          assert.ok(Math.hypot(...view.center.map((v,i) => v-move.focus[i])) < 1e-6)
        }
        await press("restore")
        assert.equal(await pose(),entry)
      }
      motor.push([read.chart,ordinal,read.motor.moves.length])
      if (!side) {
        await press("reciprocal")
        await at(read.chart === "A" ? "B" : "A")
      }
    }
  }
  await press("return")
  assert.equal(await pose(),before)
  await open(page.locator("#at-rest-understage"))
  const part = key => page.locator("[data-en-helmet-" + key + "]")
  const operate = key => act(page.locator('[data-docent="furnishing-helmet-' + key + '"]'))
  await open(page.locator("[data-en-helmet]"))
  const arcs = []
  for (const chart of ["A","B"]) {
    await part("face").selectOption(chart)
    await operate("arcs")
    await part("arcs-status").getByText(new RegExp("Chart " + chart + ".*Acquired Road")).waitFor()
    const arc = JSON.parse(await part("arc-reading").textContent())
    assert.equal(arc.acquired.turn,2)
    assert.equal(arc.acquired.material,source.material)
    assert.equal(arc.pocketing.binding.revision,source.draft_revision)
    assert.equal(arc.pocketing.binding.material,source.material)
    assert.equal(arc.pocketing.fit,"finite_tip_and_fold_unqualified")
    const snapshot = await pose()
    for (const name of ["reference","excursion","helical","acquired"]) {
      await part("path").selectOption(name)
      await operate("point")
      const first = await pose()
      await operate("earlier")
      assert.match(await part("position").textContent(), /End of/)
      assert.equal(await pose(),first)
      await operate("later")
      const next = await pose()
      assert.notEqual(next,first)
      await operate("around")
      assert.notEqual(await pose(),next)
      await operate("around")
      assert.equal(await pose(),next)
      await operate("withdraw")
      assert.equal(await pose(),snapshot)
    }
    arcs.push({chart,turn:arc.acquired.turn,marks:arc.pocketing.binding.marks?.count,
      gap:arc.pocketing.samples[2].gap,helical:arc.pocketing.stations.length})
  }
  await operate("return")
  assert.equal(await pose(),before)
  const architecture = page.locator("#at-rest-architecture")
  const arch = (action,value) => architecture.locator('[data-architecture="' + action + '"]' +
    (value ? '[data-value="' + value + '"]' : '')).filter({visible:true})
  await open(architecture)
  await act(arch("open","framing"))
  await act(arch("furnishing-open","gauge"))
  const aperture = page.locator("#at-rest-aperture")
  await page.waitForFunction(() => JSON.parse(document.querySelector("#at-rest-aperture").dataset.furnishingReading || "null")?.mode === "gauge")
  const gauge = async () => JSON.parse(await aperture.getAttribute("data-furnishing-reading"))
  const initial = await gauge(), gaugeView = await pose()
  const command = value => act(arch("furnishing-gauge",value))
  for (const label of ["upper-right","upper-left","lower-left","lower-right"]) {
    await command("roof")
    const row = await gauge()
    assert.equal(row.offset.label,label)
    assert.deepEqual(row.held,initial.held)
    assert.match(row.status,/Finite Wall miss/)
    await command("seven")
    assert.match((await gauge()).status,/in order/)
    for (const [index,value] of ["resolve","resolve","resolve","five","seven"].entries()) {
      await command(value)
      const next = await gauge()
      assert.equal(next.step,index)
      assert.deepEqual(next.held,initial.held)
      if (index < 3) assert.match(next.status,new RegExp("vertical-rail-" + [8,6,4][index]))
      if (index === 3) assert.match(next.status,/Direct sightline refused/)
      if (index === 4) assert.match(next.status,/YT TOWARD YT TOWARD HERE/)
    }
    await command("bearing")
    assert.deepEqual((await gauge()).offset,row.offset)
    await command("bearing")
  }
  await command("bearing")
  await command("down")
  await command("roof-return")
  assert.deepEqual(await gauge(),initial)
  assert.equal(await pose(),gaugeView)
  await command("down")
  assert.equal((await gauge()).controls.address,11)
  await command("up")
  assert.deepEqual(await gauge(),initial)
  await act(arch("furnishing-return"))
  assert.deepEqual(errors,[])
  evidence.push({width,height,input,rows,arcs,motor,rail:true,roof:4,exactReturn:true})
  await context.close()
}
try {
  for (const layout of layouts) await approach(fixture.name,...layout)
  await writeFile(evidencePath,JSON.stringify({build,evidence}))
} finally { await browser.close() }
