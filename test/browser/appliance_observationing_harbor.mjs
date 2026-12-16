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
  await open(page.locator("#at-rest-understage"))
  const harbor = page.locator("[data-en-harbor]")
  await open(harbor)
  return {page, context, act, harbor, errors}
}

const part = (harbor, key) => harbor.locator(`[data-en-harbor-${key}]`)
const control = (harbor, key) => harbor.locator(`[data-docent="furnishing-harbor-${key}"]`)
const snapshot = page => page.locator("#at-rest-hook").evaluate(el => {
  const app = window.liveSocket.owner(el).getHook(el).appliance
  return {standing:app.context.standing, receiver:app.context.receiver_revision,
    material:app.context.restep.acquired?.material, view:app.aperture.dataset.view}
})
const reciprocal = ([x,y,z]) => [x+3,z+5.02,.4-y]

try {
  let exactFile
  for (const [width,height,input] of layouts) {
    const {page, context, act, harbor, errors} = await approach(fixture.name,width,height,input)
    try {
      const entering = await snapshot(page)
      assert.equal(entering.standing.turn,2)
      await page.locator("#at-rest-hook").evaluate(el => {
        const app = window.liveSocket.owner(el).getHook(el).appliance
        const preference = app.sendPreference.bind(app)
        window.harborSamples = []
        app.sendPreference = (event, packet, receive) => {
          if (event !== "at-rest-harbor-observation") return preference(event, packet, receive)
          const start = performance.now()
          return preference(event, packet, reply => {
            if (window.holdHarborReply) {
              window.releaseHarborReply = () => receive(reply)
              return
            }
            const received = performance.now()
            receive(reply)
            const updated = performance.now()
            window.harborSamples.push({
              reading: !!packet.reference,
              replyMs: received - start,
              updateMs: updated - received,
              replyBytes: new TextEncoder().encode(JSON.stringify(reply)).byteLength
            })
          })
        }
      })
      const source = part(harbor,"source")
      const status = part(harbor,"status")
      const result = part(harbor,"result")
      await act(control(harbor,"list"))
      await status.getByText(/Current signed TURN 2/).waitFor()
      assert.equal(await source.locator("option").count(),1)
      const current = JSON.parse(await result.textContent())
      assert.equal(current.chart,"A")
      assert.equal(current.acquired.turn,2)
      assert.equal(current.acquired.material,entering.material)
      assert.equal(current.acquired.plane.corners.length,4)
      const reference = await source.inputValue()
      await act(control(harbor,"read"))
      await status.getByText(/Retained observation · TURN 1 · current TURN 2 · chart A/).waitFor()
      const a = JSON.parse(await result.textContent())
      await part(harbor,"chart").selectOption("B")
      await act(control(harbor,"read"))
      await status.getByText(/Retained observation · TURN 1 · current TURN 2 · chart B/).waitFor()
      const b = JSON.parse(await result.textContent())
      assert.deepEqual(a.file,b.file)
      assert.equal(a.term,b.term)
      assert.equal(a.occasion,b.occasion)
      assert.equal(a.rooming,b.rooming)
      assert.equal(a.file.reference,reference)
      assert.notEqual(a.material,entering.material)
      assert.equal(a.secondYT.contact,null)
      assert.equal(a.netting,null)
      assert.equal(a.lanterning,null)
      assert.ok(a.outerCourse.stitch)
      for (const key of ["attention","activation","participation","bellReceipt","sounding"])
        assert.equal(a.outerCourse[key],null)
      if (fixture.directed) {
        const net = a.outerCourse.comparison
        assert.equal(net.monitor.verified,true)
        assert.equal(net.nativePaths.length,2)
        assert.equal(net.evaluatedTerm,null)
        assert.equal(net.mountedReceiver,null)
        for (const key of ["eye","projection"]) assert.ok(net.rays[key].illuminated)
        for (const [i,corner] of net.corners.entries())
          assert.ok(reciprocal(corner).every((v,j) => Math.abs(v-b.outerCourse.comparison.corners[i][j]) < 1e-9))
      } else assert.equal(a.outerCourse.comparison,null)
      assert.deepEqual(a.outerEncounter,b.outerEncounter)
      assert.equal(a.outerEncounter.term,a.term)
      assert.equal(a.outerEncounter.turn,a.observedTurn)
      await status.getByText(/Joined outer EIGHTH Observationing is unavailable for this filed TURN/).waitFor()
      assert.equal(a.secondXT.corners.length,4)
      assert.ok(a.road.developed > 0)
      assert.ok(a.road.chord > 0)
      assert.ok(Number.isInteger(a.inscription.count))
      assert.equal(a.fileToSegmentationingPinning,null)
      for (const [point, image] of a.secondXT.corners.map((point,i) => [point,b.secondXT.corners[i]])) {
        assert.ok(reciprocal(point).every((component,i) => Math.abs(component-image[i]) < 1e-9))
      }
      assert.equal(await page.locator("#at-rest-canvas").count(),1)
      assert.equal(await page.locator("#at-rest-cob").count(),1)
      await page.evaluate(() => { window.holdHarborReply = true })
      await act(control(harbor,"read"))
      await page.waitForFunction(() => typeof window.releaseHarborReply === "function")
      await act(control(harbor,"return"))
      await page.evaluate(() => window.releaseHarborReply())
      assert.equal(await result.textContent(),"")
      assert.ok(await harbor.locator(":scope > summary").evaluate(el => el === document.activeElement))
      assert.deepEqual(await snapshot(page),entering)
      const helmet = page.locator("[data-en-helmet]")
      await act(helmet.locator(":scope > summary"))
      await act(helmet.locator('[data-docent="furnishing-helmet-arcs"]'))
      await helmet.locator("[data-en-helmet-arcs-status]").getByText(/Acquired Road · TURN 2/).waitFor()
      const acquiredArc = JSON.parse(await helmet.locator("[data-en-helmet-arc-reading]").textContent()).acquired
      const frame = JSON.parse(await helmet.locator("[data-en-helmet-arc-reading]").textContent()).local_frame
      assert.equal(frame.term,acquiredArc.term)
      assert.equal(frame.material,entering.material)
      assert.equal(frame.turn,2)
      assert.equal(frame.predecessor,1)
      assert.equal(frame.mounted_thickness,null)
      assert.ok(frame.inverse_error < 1e-9)
      assert.deepEqual(frame.registration.sourceInterval,[0,0.04])
      assert.equal(frame.faces_and_toes.at(-1).length,2)
      assert.equal(acquiredArc.turn,2)
      assert.equal(acquiredArc.material,entering.material)
      assert.notEqual(acquiredArc.term,a.term)
      assert.ok(acquiredArc.developed > 0)
      assert.equal(acquiredArc.inverse_residual,0)
      await act(helmet.locator('[data-docent="furnishing-helmet-return"]'))
      assert.deepEqual(await snapshot(page),entering)
      assert.deepEqual(errors,[])
      evidence.push({viewport:[width,height],input,currentTurn:2,observedTurn:1,
        exactStandingAndView:true,exactFocus:true,sourceReceipt:a.file,occasion:a.occasion,
        rooming:a.rooming,term:a.term,screenA:a.secondXT.corners,screenB:b.secondXT.corners,
        secondContact:a.secondYT.contact,heldLanterning:a.lanterning,outerEncounter:a.outerEncounter,lateReplyDiscarded:true,
        currentAcquiredTurn:current.acquired.turn,acquiredArc,road:a.road,inscription:a.inscription,pointer:a.pointer,
        timings:await page.evaluate(() => window.harborSamples)})
      exactFile = a.file
    } finally {
      await context.close()
    }
  }

  const {page, context, act, harbor, errors} = await approach(fixture.observer,1280,920,"pointer")
  try {
    await act(control(harbor,"list"))
    await part(harbor,"status").getByText(/No verified local observations/).waitFor()
    assert.equal(await control(harbor,"read").isDisabled(),true)
    const refused = await page.locator("#at-rest-hook").evaluate((el, reference) =>
      new Promise(resolve => {
        const app = window.liveSocket.owner(el).getHook(el).appliance
        app.sendPreference("at-rest-harbor-observation",
          {source:app.context.selected.source, chart:"A", reference}, resolve)
      }),exactFile.reference)
    assert.match(refused.refusal,/unavailable in this authenticated ROOMING/)
    assert.deepEqual(errors,[])
  } finally {
    await context.close()
  }
  await writeFile(evidencePath,JSON.stringify({build,profiles:"synthetic",foreignReferenceRefused:true,evidence},null,2)+"\n")
} finally {
  await browser.close()
}
