import assert from "node:assert/strict"
import {createHash, randomBytes} from "node:crypto"
import {writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
const build = process.env.THIRTIETH_EXPECT_BUILD
assert.match(build, /^[a-f0-9]{40}$/)
const isolated = process.env.PSM_TEST_SYNTHETIC_RESTEP === "1"
const docenting = process.env.PSM_DOCENTING === "1"
const groundwardUpstanding = process.env.PSM_GROUNDWARD_UPSTANDING === "1"
const engaging = process.env.PSM_AT_REST_ENGAGING_MENTING === "1"
const observePeer = process.env.PSM_CR018_PEER === "1"
const dropCommittedReply = process.env.PSM_CR018_REPLY_LOSS === "1"
const operativeStringing = process.env.PSM_CR038 === "1"
const tenthDatum = process.env.PSM_CR034 === "1"
const interpolationing = process.env.PSM_CR030 === "1"
const exercising = process.env.PSM_CR026 === "1"
const situated = process.env.PSM_CR018_SURFACINGS === "1"
const porting = process.env.PSM_CR050 === "1"
const enFurnishing = porting || process.env.PSM_CR047 === "1"
const conjointReceiving = process.env.PSM_CR044 === "1"
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const evidence = []

async function approachProfile(page, action, profile) {
  const form = page.locator("#steward-credentials")
  const panel = page.locator("#steward-profile")
  if (await panel.getAttribute("open") === null) await panel.locator(":scope > summary").press("Enter")
  await form.locator("#profile_name").fill(profile.name)
  await form.locator("#profile_password").fill(profile.passphrase)
  await Promise.all([
    page.waitForNavigation({waitUntil:"domcontentloaded"}),
    form.locator(`[name="profile[action]"][value="${action}"]`).click()
  ])
  assert.equal(page.url(),entrance)
  await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
}

const situatedRead = async page => page.locator("#at-rest-hook").evaluate(el => {
  const {aperture,context} = window.liveSocket.owner(el).getHook(el).appliance
  return {receipt:context.restep.acquired, selected:context.selected?.id, view:aperture.dataset.view}
})

async function authenticatedDeviceReturn(browser, desktop, receipt, expected) {
  const profile = {
    name: `cr044-${randomBytes(8).toString("hex")}`,
    passphrase: randomBytes(24).toString("base64url")
  }
  await approachProfile(desktop, "appoint", profile)
  await desktop.locator("#at-rest-restep-status").getByText(/RE-CLASPED at TURN 2/).waitFor({state:"attached"})
  assert.deepEqual((await situatedRead(desktop)).receipt, receipt)

  const viewport = {width:390,height:844}
  const mobileContext = await browser.newContext({viewport, hasTouch:true, isMobile:true, reducedMotion:"reduce"})
  try {
    const mobile = await mobileContext.newPage()
    const errors = []
    mobile.on("pageerror", error => errors.push(error.message))
    mobile.setDefaultTimeout(18000)
    assert.equal((await mobile.goto(entrance)).status(), 200)
    await mobile.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
    assert.equal((await situatedRead(mobile)).receipt ?? null,null)
    await approachProfile(mobile, "return", profile)
    await mobile.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
    await mobile.locator("#at-rest-restep-status").getByText(/RE-CLASPED at TURN 2/).waitFor({state:"attached"})
    const things = mobile.locator("#at-rest-things")
    if (await things.getAttribute("open") === null) await things.locator(":scope > summary").tap()
    await mobile.locator("#at-rest-choice-ninth-perch").tap()
    await mobile.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
    await mobile.locator("#at-rest-canvas").evaluate(() => new Promise(resolve =>
      requestAnimationFrame(() => requestAnimationFrame(resolve))))
    const entering = await situatedRead(mobile)
    assert.deepEqual(entering.receipt,receipt)
    const docenting = mobile.locator("#at-rest-docenting")
    const under = mobile.locator("#at-rest-understage")
    if (await under.getAttribute("open") === null) await under.locator(":scope > summary").tap()
    await docenting.getByLabel("Storybooking locality").selectOption("lanterning-passages")
    await docenting.locator('[data-docent="elect"]').tap()
    await mobile.locator('#at-rest-aperture[data-selected="lanterning-passages"]').waitFor()
    await docenting.locator('[data-docent="office"]').tap()
    await docenting.locator("[data-docent-sounding-readiness]").getByText(/Appointed \/02 Gauge · opposite-side finite UV/).waitFor()
    const reread = await mobile.locator("#at-rest-hook").evaluate(el => new Promise(resolve => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      app.sendPreference("at-rest-docenting-sounding", {source:app.context.selected.source}, resolve)
    }))
    assert.deepEqual(reread.reading.readiness.centered_receiver,expected)
    await docenting.locator('[data-docent="return"]').tap()
    await mobile.waitForFunction(selection => document.querySelector("#at-rest-aperture").dataset.selected === selection,entering.selected)
    await mobile.waitForFunction(pose => document.querySelector("#at-rest-aperture").dataset.view === pose,entering.view)
    assert.deepEqual(await situatedRead(mobile),entering)
    assert.equal(await mobile.locator("#at-rest-canvas").count(),1)
    assert.deepEqual(errors,[])

    await desktop.reload()
    await desktop.locator(".phx-connected #groundward-identity-expired").waitFor({state:"attached"})
    assert.equal((await situatedRead(desktop)).receipt ?? null,null)
    await approachProfile(desktop,"return",profile)
    await desktop.locator("#at-rest-restep-status").getByText(/RE-CLASPED at TURN 2/).waitFor({state:"attached"})
    assert.deepEqual((await situatedRead(desktop)).receipt,receipt)
    return {viewport,independentAuthentication:true,unauthenticatedRefused:true,supersededDesktopRefused:true,desktopRecovered:true,
      exactCustody:true,exactDeviceReturn:true,centeredReceiving:expected}
  } finally {
    await mobileContext.close()
  }
}

try {
  for (const [width, height, touch] of [[1280, 920, false], [390, 844, true], [844, 390, true]]) {
    if (process.env.PSM_VIEWPORT_WIDTH && Number(process.env.PSM_VIEWPORT_WIDTH) !== width) continue
    const browserContext = await browser.newContext({viewport: {width, height}, hasTouch: touch, reducedMotion: "reduce"})
    const page = await browserContext.newPage()
    page.setDefaultTimeout(18000)
    let droppedReply = false
    let lostReply
    if (dropCommittedReply && isolated) await page.routeWebSocket("**/live/websocket*", socket => {
      const server = socket.connectToServer()
      const sweepRefs = new Set()
      socket.onMessage(message => {
        const frame = JSON.parse(String(message))
        if (frame[3] === "event" && frame[4].event === "at-rest-native-iii" &&
            frame[4].value.action === "restep-sweep") sweepRefs.add(frame[1])
        server.send(message)
      })
      server.onMessage(message => {
        const frame = JSON.parse(String(message))
        const reply = frame[4]?.response?.diff?.r
        if (!droppedReply && frame[3] === "phx_reply" && sweepRefs.has(frame[1]) &&
            reply?.context?.standing?.turn === 1 && !reply.refusal) {
          droppedReply = true
          lostReply = reply.context.restep.acquired
          socket.close({code:1012, reason:"Controlled loss after commit before browser receipt"})
          return
        }
        socket.send(message)
      })
    })
    const errors = [], materialRequests = [], doorRequests = []
    let privacyFrames, privacyRequests, furnishingWitness, privacyHeartbeats
    page.on("request", request => {
      if (privacyRequests) privacyRequests.push(request.url() + (request.postData() ?? ""))
    })
    page.on("pageerror", error => errors.push(error.message))
    page.on("websocket", socket => socket.on("framesent", ({payload}) => {
      const frame = JSON.parse(payload.toString())
      if (privacyFrames) {
        if (porting && frame[2] === "phoenix" && frame[3] === "heartbeat" && Object.keys(frame[4]).length === 0) privacyHeartbeats++
        else privacyFrames.push(payload.toString())
      }
      if (frame[3] === "event" && frame[4].event === "at-rest-native-iii" &&
          frame[4].value.action === "door-sweep") doorRequests.push(frame[4].value)
      if (frame[3] === "event" && frame[4].event === "at-rest-native-iii" &&
          frame[4].value.action === "restep-sweep") materialRequests.push(frame[4].value)
    }))
    const $ = name => page.locator(`#at-rest-${name}`)
    const expose = name => $(name).locator(":scope > summary").press("Enter")
    const canvas = $("canvas")
    const native = $("native-iii")
    const action = name => native.locator(`[data-native-iii="${name}"]`)
    const phase = name => native.and(page.locator(`[data-phase="${name}"]`)).waitFor()
    const data = async () => $("hook").evaluate(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      return {standing: app.context.standing, restep: app.context.restep, selected: app.context.selected, native: app.context.native_iii, view: app.aperture.dataset.view}
    })
    const send = (event, data) => $("hook").evaluate((el, [event, data]) => new Promise(resolve => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      const {selected} = app.context
      const packet = event === "at-rest-rooming-fashion"
        ? {source: selected.source, holding: selected.groundward?.folder?.id, ...data}
        : data
      app.sendPreference(event, packet, reply => {
        if (reply.context) app.acceptReply({context: reply.context})
        resolve(reply)
      })
    }), [event, data])
    const savePending = async () => {
      const operate = async (action, params, read) => {
        const result = await send("at-rest-rooming-fashion", {action, ...params,
          frame: read?.frame.identity, expected: read?.revision})
        assert.ok(result.reading, result.refusal)
        return result.reading
      }
      let read = await operate("read", {}, null)
      for (const locality of ["one", "two"]) {
        read = await operate("save", {locality, digest: read.stringRevision}, read)
      }
      read = await operate("pending", {locality: "two", draft: read.record.two.id}, read)
      const pending = read.record.pending
      read = await operate("elect", {pending: pending.id, receiver: pending.preparedReceiver}, read)
      assert.equal(read.record.election.materialConfirmation, null)
      return {id: pending.id, election: read.record.election.id, frame: read.frame.identity}
    }
    const opticalRegard = async pivot => {
      const reply = await send("at-rest-native-iii", {action: "material-regard", pivot})
      assert.ok(!reply.refusal, reply.refusal)
      assert.equal(reply.context.restep.prepared.optical.pivot, pivot)
    }
    const docent = name => $("docenting").locator(`[data-docent="${name}"]`)
    const openUnderstage = async () => {
      if (await $("understage").getAttribute("open") === null) await expose("understage")
    }
    const docentInput = async name => {
      const control = docent(name)
      if (width === 390 || (engaging && width === 844 && name.startsWith("stand-"))) return control.tap()
      if (width === 844 || (engaging && width === 1280 &&
          ["return", "stand-return", "stand-pause"].includes(name))) return control.press("Enter")
      return control.click()
    }
    const standPanel = $("docenting").locator("[data-docent-stand-choice]").locator("xpath=ancestor::details[1]")
    const openStands = async () => {
      await openUnderstage()
      if (await standPanel.getAttribute("open") === null) await standPanel.locator(":scope > summary").press("Enter")
    }
    const standReading = async () => JSON.parse(await standPanel.locator("[data-docent-stand-reading]").textContent())
    let frozen, loomEvidence, interpolationEvidence
    const elected = id => page.locator(`#at-rest-aperture[data-selected="${id}"]`).waitFor()
    const settle = () => canvas.evaluate(() => new Promise(resolve =>
      requestAnimationFrame(() => requestAnimationFrame(resolve))))
    const course = ["groundward-cylinder", "seat", "ninth-perch", "projectioning-crossing", "letter-cage",
      "table", "gallery-floor", "rail", "lanterning-passages"]
    let visited, exercisedCards, datumReadings, centeredReceiving, deviceReturn
    const exerciseCards = async () => {
      const entering = await data()
      const editor = $("native-string")
      const draft = await editor.inputValue()
      const button = name => page.locator(`#ninth-course-${name}`)
      const press = name => touch ? button(name).tap() : button(name).press("Enter")
      const at = (ordinal, chart) => page.waitForFunction(([ordinal, chart]) => {
        const reading = JSON.parse(document.querySelector("[data-ninth-course]").dataset.reading ?? "null")
        return reading?.ordinal === ordinal && reading.chart === chart && reading.measuring.comparison
      }, [ordinal, chart])
      await press("open")
      const initial = await page.waitForFunction(() => JSON.parse(
        document.querySelector("[data-ninth-course]").dataset.reading ?? "null"
      )).then(handle => handle.jsonValue())
      if (initial.chart === "B") {
        await press("reciprocal")
        await at(initial.ordinal, "A")
      }
      const addressed = []
      datumReadings = []
      for (let ordinal = 0; ordinal < 10; ordinal++) {
        await button("card").selectOption(String(ordinal))
        for (const chart of ["A", "B"]) {
          await at(ordinal, chart)
          const reading = JSON.parse(await page.locator("[data-ninth-course]").getAttribute("data-reading"))
          addressed.push(reading.card)
          if (ordinal === 3 && isolated && !entering.restep.acquired) {
            const summary = button("approach").locator(":scope > summary")
            await (touch ? summary.tap() : summary.press("Enter"))
            for (const id of ["two","monitor","flat","inscribed"]) {
              await button("square").selectOption(id)
              for (const name of ["from","through","toward","restore"]) await press(name)
              assert.deepEqual((await data()).standing,entering.standing)
            }
            if (chart === "B") {
              assert.equal(reading.receiver,null)
              for (const name of ["from","through","material"]) await press(name)
              assert.match(await button("approach-status").textContent(), /B requires its receipt/)
              await press("restore")
            }
            await (touch ? summary.tap() : summary.press("Enter"))
          }
          if (tenthDatum && [0,5].includes(ordinal)) {
            const reference = button(ordinal === 0 ? "datum" : "fifth")
            const label = reference.locator(":scope > summary")
            if (await reference.getAttribute("open") === null)
              await (touch ? label.tap() : label.press("Enter"))
            await reference.getByText(new RegExp(`^View ${chart} ·`)).waitFor()
            const text = await reference.textContent()
            assert.match(text, ordinal === 0 ? /World ZERO.*Human datum references/s : /finite passage refused/)
            if (operativeStringing && ordinal === 5) {
              assert.match(text, /centered clearance 0.257631487/)
              assert.match(text, /closed lower THREE refuses.*Upper bend misses/s)
            }
            datumReadings.push({ordinal,chart})
            await (touch ? label.tap() : label.press("Enter"))
          }
          if (ordinal === 8) {
            const disclosure = button("inquiry").locator(":scope > summary")
            if (await button("inquiry").getAttribute("open") === null)
              await (touch ? disclosure.tap() : disclosure.press("Enter"))
            await button("bow").getByText(/ordered Bow samples.*developed.*spatial chord/).waitFor()
            await page.waitForFunction(() => {
              const el = document.querySelector("#at-rest-hook")
              const mark = window.liveSocket.owner(el).getHook(el).appliance.cardMeasure
              return mark?.children[1].geometry.attributes.position.count === 17
            })
          }
          await press("reciprocal")
        }
        await at(ordinal, "A")
      }
      assert.equal(new Set(addressed).size, 20)
      await press("return")
      await button("sign").waitFor({state:"hidden"})
      await settle()
      assert.deepEqual(await data(), entering)
      assert.equal(await editor.inputValue(), draft)
      assert.equal(await $("aperture").locator("canvas").count(), 1)
      assert.equal(await $("cob").count(), 1)
      return addressed
    }
    const traverse = async () => {
      await settle()
      const entering = await data()
      if (exercising) exercisedCards = await exerciseCards()
      await openUnderstage()
      for (const id of course) {
        const title = situated
          ? await $("docenting").getByLabel("Storybooking locality").locator(`option[value="${id}"]`).textContent()
          : null
        if (situated) assert.equal(await docent("next").textContent(), `Accompany the COB to ${title}`)
        await docentInput("next")
        await elected(id)
        await $("docenting").locator("[data-docent-source]").getByText((await data()).selected.source, {exact: false}).waitFor()
        if (situated) {
          assert.equal(await $("docenting").locator("[data-docent-subject]").textContent(), title)
          assert.equal(await docent("elect").textContent(), `Regard ${title}`)
          assert.equal(await docent("office").isEnabled(), true)
        }
        assert.equal((await data()).standing.turn, 0)
        if (id === "groundward-cylinder" && groundwardUpstanding) {
          await docentInput("plate")
          const plate = $("docenting").locator("[data-docent-plate]")
          await plate.locator("p").getByText(/REAL REAL TERRESTRIAL COMPUTER/).waitFor()
          await plate.locator("p").getByText(/^REAL PRETEND TERRESTRIAL COMPUTER/).waitFor()
          await plate.locator("p").getByText(/^PRETEND PRETEND TERRESTRIAL COMPUTER/).waitFor()
          await plate.getByRole("button", {name: "View B", exact: true}).press("Enter")
          await plate.locator("[data-ground-plate-status]").getByText(/View B.*0 → 1 → 4 → 5/).waitFor()
          const reading = JSON.parse(await plate.locator("[data-ground-plate-details]").textContent())
          assert.ok(reading.paths.every(path => path.pinning.chart === "B"))
          assert.equal(reading.resounding.additional_roll_applied, false)
          assert.equal(reading.resounding.echo_cups.length, 2)
          assert.equal(reading.weaving.acquired, null)
          assert.equal((await data()).standing.turn, 0)
          await plate.locator("[data-ground-plate-close]").press("Enter")
        }
        if (id === "gallery-floor" && groundwardUpstanding && !touch) {
          const door = await send("at-rest-regard", {address: "ROOMING/02"})
          assert.equal(door.context.selected.id, "ROOMING/02")
          await docentInput("office")
          await elected("ROOMING/02")
          const refused = await send("at-rest-docenting-restore", {address: "table", source: "superseded"})
          assert.match(refused.refusal, /prior Docenting source/)
          assert.equal((await data()).selected.id, "ROOMING/02")
        }
        if (id === "lanterning-passages" && engaging) {
          await docentInput("office")
          const readiness = $("docenting").locator("[data-docent-sounding-readiness]")
          await readiness.getByText(/Prepared Lanterning locality.*Lanterning awaits.*THE OBSERVATIONING CLASS BELL IS IN SESSIONING.*Internal RE-SOUNDING HELD/).waitFor()
          if (process.env.PSM_CR042 === "1" || conjointReceiving) {
            await readiness.getByText(/PITTONING BAR.*25 Letter addresses and 26 Bar extents.*middle U13.*four source purchases.*180° appointed/).waitFor()
            const packet = await send("at-rest-docenting-sounding", {source:(await data()).selected.source})
            const fit = packet.reading.readiness
            if (conjointReceiving) {
              await readiness.getByText(/Appointed \/02 Gauge · awaits the matching retained receipt/).waitFor()
              assert.equal(fit.centered_receiver.gauge,null)
              assert.equal(fit.centered_receiver.mounting,null)
            }
            assert.equal(fit.bar.middle.id,"inscription-letter-13")
            assert.equal(fit.bar.mounting,null)
            assert.equal(fit.cloth.receiving.purchases.length,4)
            assert.equal(fit.cloth.fitted_support,null)
            assert.equal(fit.twist.applied,false)
            assert.equal(fit.twist.supported_cup,null)
          }
          const refused = await send("at-rest-docenting-sounding", {source:"someone-elses-source"})
          assert.match(refused.refusal, /signed Lanterning locality/)
          assert.equal((await data()).standing.turn, 0)
        }
        if (id === "seat" && !touch) {
          await docentInput("office")
          await $("two-origins").and(page.locator('[data-regard="seat"]')).waitFor()
          await $("two-reading").getByText(/Taking the Seat BY-WAY-OF PUFFING.*Axial ZERO, ZERO/).waitFor()
          await $("two-reading").getByText(/HALF FOR HERE.*HALF FOR HERE FROM OVER ACROSS FROM HERE/).waitFor()
          const halves = async () => JSON.parse(await $("two-measures").textContent()).seat_taking.half_offices
          assert.deepEqual((await halves()).map(leg => leg.direction.signed), [[0, 0, -0.5], [0.5, 0, 0]])
          await $("two-return").press("Enter")
          await $("two-chart").press("Enter")
          await $("two-reading").getByText(/Chart B/).waitFor()
          assert.deepEqual((await halves()).map(leg => leg.direction.signed), [[0, -0.5, 0], [0.5, 0, 0]])
          await $("two-chart").press("Enter")
          await $("two-reading").getByText(/Chart A/).waitFor()
        }
        if (id === "ninth-perch" && enFurnishing) {
          await settle()
          const prior = await data()
          const panel = $("docenting").locator("[data-docent-furnishing]")
          const piece = name => panel.locator(`[data-en-${name}]`)
          const stale = await send("at-rest-en-furnishing", {source:"stale-source"})
          assert.match(stale.refusal,/signed NINTH/)
          await docentInput("furnishing-ask")
          await piece("status").getByText(/through U13/).waitFor()
          assert.equal(await piece("controls").isVisible(),false)
          await docentInput("furnishing-no")
          await piece("status").getByText(/declined/).waitFor()
          assert.deepEqual(await data(),prior)
          await docentInput("furnishing-ask")
          await piece("status").getByText(/through U13/).waitFor()
          await panel.locator('[data-docent="furnishing-yes"]').waitFor()
          await docentInput("furnishing-yes")
          await piece("controls").waitFor()
          if (porting) {
            await panel.getByText("Source-backed inquiry", {exact:true}).click()
            await docentInput("furnishing-inquiry")
            await piece("status").getByText(/same signed ZERO/).waitFor()
            await docentInput("furnishing-inquiry-next")
            await piece("status").getByText(/Bearingings.zeroeth/).waitFor()
            await docentInput("furnishing-inquiry-next")
            await piece("status").getByText(/entering camera/).waitFor()
            await docentInput("furnishing-inquiry-next")
            await piece("status").getByText(/End of this inquiry/).waitFor()
            const unauthorized = await send("at-rest-situation-pathway", {source:prior.selected.source, action:"read"})
            assert.match(unauthorized.refusal, /ROOMING/)
          }
          privacyFrames = []
          privacyRequests = []
          privacyHeartbeats = 0
          await piece("zero").fill("330")
          await piece("direction").fill("10")
          await docentInput("furnishing-reference")
          await piece("reference").getByText(/Relative azimuth 40°/).waitFor()
          if (porting) {
            await piece("zero").fill("10")
            await piece("direction").fill("330")
            await docentInput("furnishing-reference")
            await piece("reference").getByText(/Relative azimuth -40°/).waitFor()
            await piece("zero").fill("330")
            await piece("direction").fill("10")
            await docentInput("furnishing-reference")
          }
          await panel.getByText(/FROM WITHIN the Snail House/, {exact:false}).first().click()
          await piece("latitude").fill("12.456789")
          await piece("longitude").fill("-76.123456")
          await docentInput("furnishing-placement")
          await piece("placement").getByText(/12.456789.*-76.123456/).waitFor()
          if (porting) {
            assert.deepEqual(privacyFrames, [])
            assert.deepEqual(privacyRequests, [])
            const localOnly = piece("overlay-status")
            await localOnly.getByText(/local · 1 displayed paths/).waitFor()
            await piece("observation-time").fill("2025-03-20T12:00")
            await piece("horizon-alignment").fill("35")
            await docentInput("furnishing-celestial")
            await piece("positions").getByText(/Sun.*U\/V bearing.*Moon.*Polaris/).waitFor()
            if (process.env.PSM_CR053 === "1") {
              const elected = piece("positions")
              await elected.getByText(/UTC 2025-03-20 12:00 · geometric topocentric horizon/).waitFor()
              const first = await elected.textContent()
              await piece("observation-time").fill("2025-03-20T18:00")
              assert.equal(await elected.textContent(), first)
              await docentInput("furnishing-celestial")
              await elected.getByText(/UTC 2025-03-20 18:00 · geometric topocentric horizon/).waitFor()
              assert.notEqual(await elected.textContent(), first)
            }
            assert.ok(privacyRequests.every(url => url === new URL("/assets/js/celestial-engine.js", entrance).href))
          } else {
            await piece("ephemeris").getByText(/ephemeris unavailable/).waitFor()
          }
          await docentInput("furnishing-guide")
          await docentInput("furnishing-wedging")
          await piece("overlay-status").getByText(porting ? /guide \+ wedging \+ local.*4 displayed paths/ : /guide \+ wedging.*4 displayed paths/).waitFor()
          await docentInput("furnishing-partial")
          await piece("overlay-status").getByText(/Partial.*3 displayed paths/).waitFor()
          await docentInput("furnishing-cartridge")
          await piece("overlay-status").getByText(/its own filed chart.*receiving floor/).waitFor()
          if (porting) {
            await piece("subtract").selectOption("cartridge")
            await docentInput("furnishing-subtract")
            await piece("overlay-status").getByText(/guide \+ wedging \+ local.*3 displayed paths/).waitFor()
            assert.deepEqual(await piece("subtract").locator("option").evaluateAll(options => options.map(option => option.value)), ["guide", "wedging", "local"])
          }
          await piece("subtract").selectOption("wedging")
          await docentInput("furnishing-subtract")
          await piece("overlay-status").getByText(porting ? /guide \+ local.*2 displayed paths/ : /guide \+ cartridge.*2 displayed paths/).waitFor()
          if (porting) {
            await piece("subtract").selectOption("guide")
            await docentInput("furnishing-subtract")
            await piece("overlay-status").getByText(/local · 1 displayed paths/).waitFor()
          }
          assert.equal(await piece("cards").locator("li").count(),10)
          assert.equal(await piece("cards").locator("li").filter({hasText:"unchanged"}).count(),7)
          await docentInput("furnishing-return")
          assert.equal(await piece("latitude").inputValue(),"")
          assert.equal(await piece("longitude").inputValue(),"")
          assert.ok([...privacyFrames,...privacyRequests].every(frame => !frame.includes("12.456789") && !frame.includes("-76.123456")))
          const frameCount = privacyFrames.length
          const requestCount = privacyRequests.length
          privacyFrames = privacyRequests = null
          await page.waitForFunction(view => document.querySelector("#at-rest-aperture").dataset.view === view, prior.view)
          assert.deepEqual(await data(),prior)
          if (porting) {
            assert.ok(await docent("furnishing-ask").evaluate(el => document.activeElement === el))
            assert.equal(await piece("subtract").locator("option").count(), 0)
            assert.equal(await piece("positions").textContent(), "")
            assert.equal(frameCount, 0)
          }
          furnishingWitness = {confirmed:true,declined:true,staleRefused:true,azimuth:40,privateFrames:frameCount,privateRequests:requestCount,transportHeartbeats:privacyHeartbeats,reverseAzimuth:porting ? -40 : undefined,
            exactReturn:true,localPlacementCleared:true,affectedCards:3,unchangedCards:7,partialAndSubtracted:true,
            ephemeris:porting ? "local UTC worker" : "unavailable", exactFocus:porting, independentCartridgeWithdrawal:porting}
        }
        if (id === "ninth-perch" && !touch) {
          if (await $("two-origins").getAttribute("open") === null) await expose("two-origins")
          await $("two-issuing").press("Enter")
          await $("two-origins").and(page.locator('[data-regard="issuing"]')).waitFor()
          await $("two-reading").getByText(/Voicing Boxing Thing.*Snail House Camera Eye/).waitFor()
          await $("two-return").press("Enter")
        }
      }
      if (situated) {
        assert.equal(await docent("next").isDisabled(), true)
        assert.match(await docent("back").textContent(), /^Back to .*Footings/)
        assert.equal(await docent("return").textContent(), "Return to the entering Regard")
      }
      await docentInput("back")
      await elected("rail")
      await docentInput("return")
      await elected(entering.selected.id)
      await page.waitForFunction(view => document.querySelector("#at-rest-aperture").dataset.view === view, entering.view)
      assert.deepEqual((await data()).standing, entering.standing)
      assert.equal(await docent("next").evaluate(el => el === document.activeElement), true)
      if (await $("understage").getAttribute("open") !== null) {
        await $("understage").locator('[data-understage="return"]').press("Enter")
      }
      await page.waitForFunction(() => !document.querySelector("#at-rest-understage").open)
      visited = [...course]
    }
    const act = async name => {
      if (await native.getAttribute("open") === null) await expose("native-iii")
      await action(name).waitFor()
      await action(name).press("Enter")
    }
    const arch = (name, value) => $("architecture").locator(`[data-architecture="${name}"]` +
      (value ? `[data-value="${value}"]` : "")).filter({visible: true}).first()
    const waitSection = section => page.waitForFunction(section =>
      JSON.parse(document.querySelector("#at-rest-aperture").dataset.architectureReading || "null")?.section === section, section)
    const openFile = async viaDocent => {
      if (viaDocent) await docentInput("file")
      else await $("groundward-open").press("Enter")
      const folder = $("groundward")
      await folder.getByRole("button", {name: "Garden Situationing", exact: true}).press("Enter")
      await folder.getByRole("button", {name: "Garden Notes", exact: true}).press("Enter")
      await $("groundward-source").getByText(/garden-notes\.txt/).waitFor()
      await $("groundward-use").waitFor()
      await $("groundward-use").press("Enter")
      await folder.waitFor({state: "hidden"})
    }
    const author = async (text, viaDocent = false) => {
      if (viaDocent) {
        await openUnderstage()
        await $("docenting").getByLabel("Storybooking locality").selectOption("letter-cage")
        await docentInput("elect")
        await elected("letter-cage")
        await openFile(true)
        await docentInput("office")
        await waitSection("stringing")
      } else {
        await openFile()
        if (await $("architecture").getAttribute("open") === null) await expose("architecture")
        await arch("open", "framing").press("Enter")
        await waitSection("diorama")
        await arch("framing-panel", "stringing").press("Enter")
        await waitSection("stringing")
        await $("signed-editor-link").press("Enter")
      }
      await $("native-string").fill(text)
      await $("draft-editor-return").press("Enter")
      await arch("stringing-save").press("Enter")
      const digest = createHash("sha256").update(text).digest("hex")
      await page.waitForFunction(digest => {
        const hook = document.querySelector("#at-rest-hook")
        return window.liveSocket.owner(hook).getHook(hook)?.appliance.context.restep.prepared?.draft_revision === digest
      }, digest)
      if (await $("architecture").getAttribute("open") !== null) await expose("architecture")
      if (viaDocent) {
        if (engaging) {
          await $("hook").evaluate(el => {
            const app = window.liveSocket.owner(el).getHook(el).appliance
            const push = app.hook.pushEvent
            app.hook.pushEvent = function(event, payload, reply) {
              if (event !== "at-rest-docenting-restore") return push.call(this, event, payload, reply)
              this.pushEvent = push
              return push.call(this, event, payload, packet => {
                window.releaseDocentRestore = () => reply(packet)
              })
            }
          })
        }
        await docentInput("return")
        if (engaging) {
          await page.waitForFunction(() => typeof window.releaseDocentRestore === "function")
          await $("understage").locator('[data-understage="return"]').press("Enter")
          await $("understage-return-status").getByText(/Return pending.*signed restore/).waitFor()
          assert.equal(await $("hook").evaluate(el =>
            typeof window.liveSocket.owner(el).getHook(el).appliance.docenting.understageReturn), "function")
          await page.evaluate(() => {
            window.releaseDocentRestore()
            delete window.releaseDocentRestore
          })
        }
        await elected("ninth-perch")
        await page.waitForFunction(() => {
          const el = document.querySelector("#at-rest-hook")
          const docent = window.liveSocket.owner(el).getHook(el).appliance.docenting
          return !docent.entering && !docent.busy
        })
        if (await $("understage").getAttribute("open") !== null) {
          await $("understage").locator('[data-understage="return"]').press("Enter")
        }
        await page.waitForFunction(() => !document.querySelector("#at-rest-understage").open)
        await elected("ninth-perch")
        await settle()
      }
    }

    assert.equal((await page.goto(entrance)).status(), 200)
    await page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    await expose("native-iii")
    await act("touch")
    await phase("seated")
    await canvas.evaluate(el => el.scrollIntoView({block: "center"}))
    const b = await canvas.boundingBox()
    for (let i = 0; i <= 28; i++) {
      const theta = i * Math.PI * 1.75 / 28
      await page.mouse.move(b.x + b.width * (.5 + .18 * Math.cos(theta)), b.y + b.height * (.5 + .18 * Math.sin(theta)))
      if (!i) await page.mouse.down()
    }
    await page.mouse.up()
    await phase("within")
    await native.locator('[data-native-door="ROOMING/01"]').press("Enter")
    await page.locator('#at-rest-aperture[data-selected="ROOMING/01"]').waitFor()
    if (!touch) {
      const door = await $("hook").evaluate(el => {
        const app = window.liveSocket.owner(el).getHook(el).appliance
        const rect = app.canvas.getBoundingClientRect()
        const id = app.context.selected.id
        for (let row = 10; row < 34; row++) {
          for (let column = 4; column < 37; column++) {
            const x = rect.left + rect.width * column / 40
            const y = rect.top + rect.height * row / 40
            if (document.elementFromPoint(x, y) === app.canvas && app.hitIds({clientX: x, clientY: y}).includes(id)) {
              const hit = app.ray.intersectObject(app.meshes.get(id), true).find(hit => !hit.object.material.isLineMaterial && hit.object.isMesh)
              if (!hit) continue
              return {x, y, height: rect.height, door: id, receiver: app.context.selected.door_receiver,
                source: app.context.selected.source, contact: hit.point.toArray()}
            }
          }
        }
      })
      assert.ok(door, "The elected finite Door exposes a Monitor hit")
      const base = {...door, action: "door-sweep", from: [300, 350], toward: [300, 280]}
      for (const invalid of [{door: "ROOMING/02"}, {receiver: "foreign"},
        {contact: [0, 0, 0]}, {toward: [300, 410]}]) {
        const refusal = await send("at-rest-native-iii", {...base, ...invalid})
        assert.match(refusal.refusal, /upward approach|Door source/)
        assert.equal(refusal.context.native_iii.phase, "within")
      }
      await page.mouse.move(door.x, door.y)
      await page.mouse.down()
      assert.ok(await $("hook").evaluate(el => window.liveSocket.owner(el).getHook(el).appliance.doorContact))
      await canvas.dispatchEvent("pointercancel", {pointerId: 1, bubbles: true})
      await page.mouse.up()
      await phase("within")
      await page.mouse.move(door.x, door.y)
      await page.mouse.down()
      await page.mouse.move(door.x, door.y - door.height * .15, {steps: 4})
      await page.mouse.up()
      await phase("rooming").catch(async error => {
        throw new Error(JSON.stringify({door, doorRequests, status: await $("native-status").textContent()}), {cause: error})
      })
    } else {
      await act("door")
    }
    for (const step of ["pocket", "lock", "confirm"]) await act(step)
    await phase("confirmed").catch(async error => {
      throw new Error(await $("native-status").textContent(), {cause: error})
    })
    if (await native.getAttribute("open") === null) await expose("native-iii")
    await expose("things")
    await $("choice-ninth-perch").press("Enter")
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
    if (docenting) await traverse()
    const exercisePending = (isolated || groundwardUpstanding) && !touch
    if (exercisePending) {
      for (const step of ["successor", "lock", "confirm"]) await act(step)
      await $("native-status").getByText(/Pocketing 2 confirmed/).waitFor()
    }
    await author("The first signed draft.", docenting)
    await opticalRegard(9)
    const saved = exercisePending ? await savePending() : null
    await act("material-lock")
    await action("material-unlock").waitFor()
    const settledView = () => canvas.evaluate(() => new Promise(resolve =>
      requestAnimationFrame(() => requestAnimationFrame(resolve))))
    await settledView()
    const before = await data()
    assert.equal(before.standing.turn, 0)
    assert.equal(before.restep.isolated, isolated)
    assert.ok(before.restep.token)

    if (interpolationing) {
      const panel = $("rooming-fashion")
      const measure = panel.locator("[data-rooming-measuring]")
      const measureStatus = panel.locator("[data-rooming-measure-status]")
      const values = panel.locator("[data-rooming-measure-values]")
      const chart = panel.locator("[data-rooming-measure-chart]")
      const setting = panel.locator("[data-rooming-measure-setting]")
      const context = () => $("hook").evaluate(el =>
        window.liveSocket.owner(el).getHook(el).appliance.roomingFashion.measuring)
      const read = label => values.getByText(label, {exact:true}).waitFor()
      await panel.locator(":scope > summary").press("Enter")
      await panel.locator("[data-rooming-fashion-status]").getByText(/ready for the current String/).waitFor()
      await measure.locator(":scope > summary").press("Enter")
      await measureStatus.getByText(/Current signed reading/).waitFor()
      const current = await context()
      assert.equal(current.turn, 0)
      assert.equal(current.acquired, null)
      assert.equal(current.fitted_room, null)
      assert.equal(current.road.registration, before.restep.prepared.reservation.registration)
      assert.equal(current.opening_degrees, 90)
      assert.equal(current.reservation_fraction, .125)
      assert.equal(current.charts.A.half.length, 3)
      assert.equal(current.charts.B.half.length, 3)
      assert.notDeepEqual(current.charts.A.opening, current.charts.B.opening)
      assert.ok(current.head.chord > 0)
      assert.ok(current.head.reciprocal_residual < 1e-10)
      for (const label of ["FROM STANDING · Road spatial chord","Developed String","Projected incidence",
        "Prepared Fashioning","Reserved Road interval","Actual material and fashioned extent"]) await read(label)
      if (tenthDatum) {
        await read("FIFTH purchase inquiry")
        await read("Stringing and Chaining · common signed occurrence")
        assert.equal(current.purchasing.contact, true)
        assert.equal(current.accounts.balance, null)
      }
      if (operativeStringing) {
        const custody = current.custody
        assert.deepEqual([custody.origin,custody.reciprocal], ["A","B"])
        assert.deepEqual(custody.authoredSource.descriptor.id, "garden-notes")
        assert.equal(custody.term,current.term)
        assert.equal(custody.stringing.appointment,current.pocket)
        assert.equal(custody.stringing.extent,1.5)
        assert.equal(custody.stringing.physicalIssue,null)
        assert.equal(custody.result,null)
        assert.equal(custody.chaining.disposition,"prospective reservation")
        assert.deepEqual(custody.chaining.road.interval,current.road.interval)
        assert.equal(custody.sourceLetter.cage,"inscription-letter-1")
        assert.notDeepEqual(custody.receiver.frame,custody.receiver.frameB)
      }
      await chart.selectOption("B")
      await measureStatus.getByText(/View B/).waitFor()
      await panel.locator("[data-rooming-measure-extent]").selectOption("tail")
      assert.deepEqual(await context(), current)

      const compare = async index => {
        await setting.selectOption(String(index))
        await page.waitForFunction(expected => {
          const el = document.querySelector("#at-rest-hook")
          const app = window.liveSocket.owner(el).getHook(el).appliance
          return app.roomingFashion.measuring?.formation === expected
        }, index)
        assert.deepEqual((await data()).restep, before.restep)
        return context()
      }
      const zero = await compare(0)
      const half = await compare(2)
      const full = await compare(4)
      assert.deepEqual([zero, half, full].map(item => item.projection.condition.humanFraction), [0,.5,1])
      assert.ok(full.projection.presented >= zero.projection.presented)
      for (const prepared of [zero,half,full]) {
        assert.equal(prepared.road.developed, current.road.developed)
        assert.deepEqual(prepared.road.interval, current.road.interval)
        assert.ok(prepared.projection.condition.reciprocalResidual < 1e-9)
      }
      const adverse = await send("at-rest-rooming-fashion", {
        action:"measure", frame:"different-frame", digest:current.term, index:2
      })
      assert.match(adverse.refusal, /current ROOMING Framing/)
      await panel.locator('[data-rooming-fashion="return"]').press("Enter")
      await settledView()
      assert.deepEqual(await data(), before)
      assert.ok(await panel.locator(":scope > summary").evaluate(element => element === document.activeElement))
      assert.equal(await canvas.count(), 1)
      assert.equal(await $("cob").count(), 1)
      interpolationEvidence = {
        current, prepared:[zero,half,full], exactReturn:true, staleSourceRefused:true, oneCanvas:true, oneCob:true
      }
    }

    const peer = observePeer && isolated ? await browserContext.newPage() : null
    const peerTurn = turn => peer.waitForFunction(expected => {
      const hook = document.querySelector("#at-rest-hook")
      const appliance = window.liveSocket?.owner(hook)?.getHook(hook)?.appliance
      return appliance?.context?.standing?.turn === expected
    }, turn, {polling: 100})
    if (peer) {
      assert.equal((await peer.goto(entrance)).status(), 200)
      await peer.locator(".phx-connected #at-rest-aperture[data-renderer=three]").waitFor()
      await peerTurn(0)
      await page.bringToFront()
    }

    if (groundwardUpstanding) {
      await openUnderstage()
      await docentInput("plate")
      const plate = $("docenting").locator("[data-docent-plate]")
      const pocket = before.restep.prepared.pocket
      const details = plate.locator("[data-ground-plate-details]")
      const read = async chart => {
        await plate.getByRole("button", {name: `View ${chart}`, exact: true}).press("Enter")
        await plate.locator("[data-ground-plate-status]").getByText(new RegExp(`^View ${chart} ·`)).waitFor()
        return JSON.parse(await details.textContent())
      }
      const a = await read("A")
      const b = await read("B")
      assert.equal(a.weaving.loom.pocket, pocket)
      assert.deepEqual(a.weaving.loom.receiver.corners, before.restep.prepared.plane.corners)
      assert.deepEqual(b.weaving.loom.receiver.corners, before.restep.prepared.groundward.receiving.corners)
      assert.deepEqual(b.weaving.loom.road_tail, before.restep.prepared.tail.charts.B)
      assert.deepEqual(b.weaving.loom.road, before.restep.prepared.reservation)
      assert.equal(b.weaving.accepted.authoredRevision, before.restep.prepared.draft_revision)
      assert.equal(b.weaving.accepted.entries.length, before.restep.prepared.mark_count)
      assert.deepEqual(a.weaving.accepted, b.weaving.accepted)
      assert.equal(await plate.locator("[data-ground-plate-occurrences] li").count(), b.weaving.accepted.entries.length)
      assert.equal(b.weaving.loom.pointer.fitted_segment_pinning, null)
      assert.deepEqual(a.prepared_step.order, b.prepared_step.order)
      assert.deepEqual(a.prepared_step.order.map(half => half.id), ["half-here", "half-across"])
      assert.ok(Math.abs(b.prepared_step.developed - 1) < 1e-12)
      const halfReadout = plate.locator("[data-ground-plate-prepared-step]")
      await halfReadout.getByText(exercising
        ? /Prepared Projectioning STEP · View B.*\[0\.000000, -0\.500000, 0\.000000\].*\[0\.500000, 0\.000000, 0\.000000\].*Developed 1.000000000 · chord 0.707106781/
        : /Prepared Projectioning STEP.*(?:Developed extent 1.*View B|View B.*Developed 1.000000000)/).waitFor()
      if (process.env.PSM_CR022 === "1") {
        const measure = name => plate.locator(`[data-ground-plate-measure="${name}"]`)
        const current = plate.locator("[data-ground-plate-current-measure]")
        await measure("xt-to-xt").press("Enter")
        await current.getByText(/XT TO XT · View B.*spatial extents.*partition remains open/).waitFor()
        assert.equal(await plate.locator("[data-ground-plate-relation='xt-to-xt'][data-illuminated]").count(), 1)
        await measure("xt-toward-yt").press("Enter")
        await current.getByText(/XT TOWARD YT.*YT TO XT.*partition remains open/).waitFor()
        assert.equal(await plate.locator("[data-ground-plate-relation='xt-toward-yt'][data-illuminated]").count(), 2)
        await measure("tail").press("Enter")
        if (pocket.endsWith("/02")) {
          await current.getByText(/Tail INTERPOLATIONING unavailable.*count-dependent Pointer/).waitFor()
          assert.equal(await plate.locator("[data-ground-plate-relation='tail']").count(), 0)
        } else {
          await current.getByText(/prepared Pointer.*interim Tail.*Projected.*reserved.*fitted PINNING receiver remain open/).waitFor()
          assert.equal(await plate.locator("[data-ground-plate-relation='tail'][data-illuminated]").count(), 1)
        }
        assert.deepEqual((await data()).standing, before.standing)
      }
      if (pocket.endsWith("/02")) {
        for (const reading of [a, b]) {
          const {within_segment, incidence} = reading.weaving.loom.receiving_comparison
          assert.ok(within_segment)
          assert.ok(Math.abs(incidence.parameter - 1) < 1e-12)
          assert.ok(incidence.uv.every(value => Math.abs(value - 0.5) < 1e-12))
        }
        assert.equal(await plate.locator("[data-ground-plate-receiver-incidence]").count(), 1)
        assert.equal(b.weaving.loom.pointer.chart_source, null)
        assert.equal(b.weaving.loom.pointer.reserved_extent, null)
        await plate.locator("[data-ground-plate-loom]").getByText(/\/02 count-dependent Pointer chart awaits/).waitFor()
      } else assert.ok(b.weaving.loom.pointer.chart_source)
      assert.equal(await plate.locator("[data-ground-plate-loom-receiver]").count(), 1)
      const wrongSource = await send("at-rest-groundward-plate", {chart: "B", source: "unrelated"})
      assert.match(wrongSource.refusal, /Groundward plate locality/)
      await plate.locator("[data-ground-plate-close]").press("Enter")
      const afterPlate = await data()
      assert.equal(afterPlate.selected.id, before.selected.id)
      assert.deepEqual(afterPlate.standing, before.standing)
      assert.equal(afterPlate.restep.token, before.restep.token)
      loomEvidence = {pocket, file: b.weaving.accepted.file.id, authoredRevision: b.weaving.accepted.authoredRevision,
        acceptedOccurrences: b.weaving.accepted.entries.length, readA: true, readB: true, refusedWrongSource: true,
        pointer: b.weaving.loom.pointer, incidence: b.weaving.loom.receiving_comparison,
        preparedStep: {A: a.prepared_step, B: b.prepared_step}, exactReturn: true}
    }

    if (engaging) {
      await openStands()
      assert.equal(await docent("stand-reciprocal").isDisabled(), true)
      const readings = []
      for (const [id, number] of [["ninth-perch",9],["working-seam",3],["seat",1],["groundward-cylinder",0]]) {
        await standPanel.locator("select").selectOption(id)
        await docentInput("stand-own")
        await elected(id)
        await page.waitForFunction(id => {
          const el = document.querySelector("[data-docent-stand-reading]")
          return el?.textContent && JSON.parse(el.textContent).stand.id === id
        }, id)
        const reading = await standReading()
        assert.equal(reading.stand.number, number)
        if (number === 9) {
          assert.equal(reading.reliable_six.regard, "FROM UP UPON NINTH")
          assert.ok(reading.reliable_six.framing.path.length > 1)
        } else assert.equal(reading.reliable_six, null)
        assert.ok(reading.bearing.wall.length === 4 && reading.bearing.material.file.id === "garden-notes")
        assert.equal(reading.prepared_receiving.chart, "B")
        assert.deepEqual(reading.framing.succeeding, reading.prepared_receiving)
        assert.equal(reading.string_offices.material.head.draftRevision, before.restep.prepared.draft_revision)
        assert.deepEqual(reading.string_offices.material.interim_tail, before.restep.prepared.tail.charts.A)
        assert.equal(reading.string_offices.interim_head_reappointment, null)
        await standPanel.locator("[data-docent-stand-string-offices]").getByText(/INTERIM Tail of String.*INTERIM INTERIM Tail of String/).waitFor()
        assert.equal(reading.authored.authoredRevision, before.restep.prepared.draft_revision)
        assert.equal(reading.authored.entries.length, before.restep.prepared.mark_count)
        assert.equal((await data()).restep.token, before.restep.token)
        readings.push(number)
      }
      await docentInput("stand-next")
      await standPanel.locator("[data-docent-stand-status]").getByText(/native station 1/).waitFor()
      await docentInput("stand-pause")
      assert.equal(await docent("stand-next").isDisabled(), true)
      const blocked = await send("at-rest-native-iii", {action: "restep-sweep",
        token: before.restep.token, face: "A", from: [300, 0], toward: [300, 360]})
      assert.match(blocked.refusal, /frozen Regarding Stand/)
      assert.equal(blocked.context.standing.turn, 0)
      const foreign = await send("at-rest-docenting-stand", {view: "A", station: 1, source: "other"})
      assert.match(foreign.refusal, /signed native Regarding Stand/)
      const stale = await $("hook").evaluate(el => new Promise(resolve => {
        const hook = window.liveSocket.owner(el).getHook(el)
        const context = hook.appliance.context
        hook.pushEvent("at-rest-docenting-stand", {view:"A", station:1,
          source:context.selected.source, geometry_revision:context.geometry_revision,
          receiver_revision:context.receiver_revision, scope:"outside-current-scope"}, resolve)
      }))
      assert.match(stale.refusal, /signed native Regarding Stand/)
      await docentInput("stand-pause")
      await docentInput("stand-return")
      await elected("ninth-perch")
      await standPanel.locator("[data-docent-stand-status]").getByText(/Elect a native Regard/).waitFor()
      assert.deepEqual((await data()).restep, before.restep)
      const wrongView = await send("at-rest-native-iii", {action:"restep-sweep",
        token:before.restep.token, face:"B", from:[300,0], toward:[300,360]})
      assert.match(wrongView.refusal, /originating Face/)
      assert.equal(wrongView.context.standing.turn, 0)
      if (await $("understage").getAttribute("open") !== null) {
        await $("understage").locator('[data-understage="return"]').press("Enter")
        await page.waitForFunction(() => !document.querySelector("#at-rest-understage").open)
      }
      frozen = {stands: readings, viewA: true, exactPrepared: true, signedStringOffices: true, refusedFrozenAdvance: true, coalescedUnderstageReturn: true, refusedForeignScope: true, refusedWrongView: true, lawfulSoundingReadiness: true, standInput: touch ? "tap" : "pointer"}
    }

    await canvas.evaluate(el => el.scrollIntoView({block: "center"}))
    const monitorPoint = () => canvas.evaluate(el => {
      const rect = el.getBoundingClientRect()
      for (const y of [.13, .1, .15, .17]) {
        for (const x of [.5, .45, .55, .4, .6, .35, .65]) {
          const point = {x: rect.left + x * rect.width, y: rect.top + y * rect.height}
          if (document.elementFromPoint(point.x, point.y) === el) return {...point, height: rect.height}
        }
      }
      return null
    })
    let start = await monitorPoint()
    assert.ok(start, "The top Monitor band has an exposed canvas hit")
    let finish = {x: start.x, y: start.y + start.height * .48}
    await page.mouse.move(start.x, start.y)
    await page.mouse.down()
    assert.ok(await $("hook").evaluate(el => window.liveSocket.owner(el).getHook(el).appliance.restepContact), "The Monitor has current sweep capture")
    await $("understage").locator(":scope > summary").waitFor()
    await page.waitForFunction(() => {
      const hook = document.querySelector("#at-rest-hook")
      const app = window.liveSocket.owner(hook).getHook(hook).appliance
      return app.restepContact?.held && app.element("understage").open
    })
    await $("understage").getByText("STAGING FOR STANDING in THE MIXING REGION", {exact: true}).press("Enter")
    await $("mixing-lockings").getByText(/Incoming LOCKING closed.*cordon empty.*outgoing LOCKING closed/).waitFor()
    await $("mixing-sources").getByText(/nineteenth-registration.json#\/mixing/).waitFor()
    await page.mouse.up()
    assert.equal((await data()).standing.turn, 0)
    await $("understage").locator('[data-understage="return"]').press("Enter")
    await page.waitForFunction(() => !document.querySelector("#at-rest-understage").open)
    await page.waitForFunction(view => document.querySelector("#at-rest-aperture").dataset.view === view, before.view)
    const returned = await data()
    assert.equal(returned.view, before.view)
    assert.equal(returned.restep.token, before.restep.token)

    if (docenting) {
      await openUnderstage()
      await $("docenting").getByLabel("Storybooking locality").selectOption("letter-cage")
      await docentInput("elect")
      await elected("letter-cage")
      assert.equal((await data()).restep.token, returned.restep.token)
      await settle()
    }

    await canvas.evaluate(el => el.scrollIntoView({block: "center"}))
    start = await monitorPoint()
    assert.ok(start)
    finish = {x: start.x, y: start.y + start.height * .48}
    const refused = await send("at-rest-native-iii", {
      action: "restep-sweep", token: returned.restep.token, face: "A",
      from: [300, 86], toward: [300, 42]
    })
    assert.match(refused.refusal, /strictly below its equator/i)
    assert.equal(refused.context.standing.turn, 0)
    for (const y of [92, 300]) {
      const short = await send("at-rest-native-iii", {
        action: "restep-sweep", token: returned.restep.token, face: "A",
        from: [300, 60], toward: [300, y]
      })
      assert.match(short.refusal, /strictly below its equator/i)
      assert.equal(short.context.restep.token, returned.restep.token)
      assert.equal(short.context.standing.turn, 0)
    }
    const buttoning = groundwardUpstanding && !isolated && !touch && Boolean(saved)
    const dispatch = async () => {
      if (buttoning) {
        assert.equal(returned.restep.pending_buttoning?.pending, saved.id)
        const control = docent("buttoning")
        const panel = control.locator("..")
        if (await panel.getAttribute("open") === null) await panel.locator("summary").press("Enter")
        return docentInput("buttoning")
      }
      if (width === 844) return docenting ? docentInput("restep-accessible") : act("restep-accessible")
      if (touch) {
        const cdp = await page.context().newCDPSession(page)
        await cdp.send("Input.dispatchTouchEvent", {type: "touchStart", touchPoints: [{x: start.x, y: start.y}]})
        await cdp.send("Input.dispatchTouchEvent", {type: "touchMove", touchPoints: [{x: finish.x, y: finish.y}]})
        await cdp.send("Input.dispatchTouchEvent", {type: "touchEnd", touchPoints: []})
        await cdp.detach()
        return
      }
      await page.mouse.move(start.x, start.y)
      await page.mouse.down()
      await page.mouse.move(finish.x, finish.y, {steps: 4})
      await page.mouse.up()
    }
    await dispatch()

    if (!isolated) {
      await $("restep-status").getByText(/Consequential RE-STEPPING is HELD/).waitFor()
      assert.equal((await data()).standing.turn, 0)
      assert.equal((await data()).restep.acquired, null)
      evidence.push({viewport: [width, height], held: true, exactProspectiveReturn: true, visited, exercisedCards, datumReadings, furnishingWitness, interpolation:interpolationEvidence, loom: loomEvidence,
        buttoningRefused: buttoning, frozen})
      await page.close()
      continue
    }

    await $("restep-status").getByText(/RE-CLASPED at TURN 1/).waitFor()
    const first = (await data()).restep.acquired
    assert.equal(first.pocket, before.restep.prepared.pocket)
    assert.deepEqual(first.address, before.restep.prepared.address)
    assert.deepEqual(first.plane, before.restep.prepared.plane)
    assert.equal(first.draft_revision, before.restep.prepared.draft_revision)
    assert.equal(first.authored_origin.descriptor.id, "garden-notes")
    assert.deepEqual(first.reservation, before.restep.prepared.reservation)
    assert.ok(first.pointingable.point)
    assert.equal(first.optical.pivot, 9)
    assert.ok(first.optical.eye.direction)
    assert.ok(first.marks.count)
    assert.deepEqual(first.marks.road, first.reservation)
    if (groundwardUpstanding) {
      const course = first.groundward
      assert.equal(course.receiving.chart, "B")
      assert.equal(course.originating.chart, "A")
      assert.equal(course.receiving.pocket, first.pocket)
      assert.equal(course.handle.turn, 1)
      assert.equal(course.weaving.material, first.material)
      assert.equal(course.weaving.predecessor, 0)
      assert.equal(course.weaving.file.authoredRevision, first.draft_revision)
      assert.equal(course.weaving.file.file.revision, first.authored_origin.descriptor.revision)
      assert.equal(course.weaving.file.entries.length, first.marks.count)
      assert.equal(course.handle.handedness, "XT TOWARD YT IS ALWAYS FROM LEFT TO RIGHT.")
      if (first.pocket.endsWith("/01")) {
        assert.ok(course.pointer.file, `${course.pointer.status} · ${first.pocket} · ${JSON.stringify(first.address)}`)
        assert.equal(course.pointer.file.revision, first.authored_origin.descriptor.revision)
        assert.equal(course.pointer.authoredRevision, first.draft_revision)
        assert.equal(course.pointer.cage.length, first.marks.count)
        assert.deepEqual(course.pointer.cage.at(-1).trailingToe, course.pointer.interimTail)
        assert.deepEqual(course.pointer, before.restep.prepared.groundward.pointer)
      }
    }
    if (engaging) {
      await openStands()
      await standPanel.locator("select").selectOption("ninth-perch")
      await docentInput("stand-reciprocal")
      await standPanel.locator("[data-docent-stand-status]").getByText(/View B.*ACQUIRED/).waitFor()
      const read = await standReading()
      assert.equal(read.bearing.material.id, first.material)
      assert.equal(read.bearing.material.revision, first.draft_revision)
      assert.equal(read.bearing.material.file.id, "garden-notes")
      assert.equal(read.bearing.phase, "ACQUIRED")
      assert.deepEqual(read.string_offices.material.terminal, first.pointingable)
      assert.equal(read.string_offices.material.interim_tail, undefined)
      await standPanel.locator("[data-docent-stand-string-offices]").getByText(/Acquired terminal/).waitFor()
      assert.equal(read.authored.authoredRevision, read.bearing.material.revision)
      assert.equal(read.authored.entries.length, first.marks.count)
      await docentInput("stand-return")
      await elected("letter-cage")
      await standPanel.locator("[data-docent-stand-status]").getByText(/Elect a native Regard/).waitFor()
      assert.deepEqual((await data()).restep.acquired, first)
      frozen.viewB = true
    }
    if (saved) assert.equal(first.saved_rooming.pending, saved.id)
    assert.equal((await data()).restep.token, null)
    const used = materialRequests.at(-1)
    assert.ok(used?.token && used?.from && used?.toward)
    const replay = await $("hook").evaluate((el, values) => new Promise(resolve =>
      window.liveSocket.owner(el).getHook(el).pushEvent("at-rest-native-iii", values, resolve)), used)
    assert.match(replay.refusal, /signed native context has changed/i)
    assert.equal(replay.context.standing.turn, 1)
    assert.deepEqual(replay.context.restep.acquired, first)

    if (docenting) {
      await $("docenting").locator("[data-docent-standing]").getByText(/Acquired TURN 1.*Garden Notes/).waitFor()
      await docentInput("next")
      await elected("table")
      assert.deepEqual((await data()).restep.acquired, first)
      await docentInput("return")
      await elected("ninth-perch")
      assert.deepEqual((await data()).restep.acquired, first)
    }

    await page.reload()
    await page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
    await canvas.waitFor({state: "attached"})
    await $("cob").waitFor({state: "attached"})
    await $("restep-status").getByText(/RE-CLASPED at TURN 1/).waitFor({state: "attached"})
    const reopened = (await data()).restep.acquired
    if (dropCommittedReply) {
      assert.equal(droppedReply, true)
      assert.deepEqual(reopened, lostReply)
    }
    assert.deepEqual(reopened, first)
    if (peer) await peerTurn(1)
    assert.deepEqual(errors, [])
    assert.equal(await canvas.count(), 1)
    assert.equal(await $("cob").count(), 1)
    let successor, reorderedRefusal
    if (!touch) {
      if (await native.getAttribute("open") === null) await expose("native-iii")
      await expose("things")
      await $("choice-ninth-perch").press("Enter")
      await page.locator('#at-rest-aperture[data-selected="ninth-perch"]').waitFor()
      await author("The succeeding signed draft at the same Pocketing.")
      await opticalRegard(17)
      await act("material-lock")
      await action("material-unlock").waitFor()
      const prepared = (await data()).restep.prepared
      assert.equal(prepared.preceding, 1)
      assert.equal(prepared.pocket, first.pocket)
      if (operativeStringing) {
        const lock = (await data()).restep.token
        assert.ok(lock && lock !== used.token)
        const delayed = await send("at-rest-native-iii", {
          action:"restep-sweep", token:used.token, face:"A", from:used.from, toward:used.toward
        })
        assert.match(delayed.refusal,/current signed Cross LOCK/)
        assert.equal(delayed.context.standing.turn,1)
        assert.equal(delayed.context.restep.token,lock)
        assert.deepEqual(delayed.context.restep.acquired,first)
        reorderedRefusal = delayed.refusal
      }
      await act("restep-accessible")
      await $("restep-status").getByText(/RE-CLASPED at TURN 2/).waitFor()
      successor = (await data()).restep.acquired
      if (peer) await peerTurn(2)
      if ((process.env.PSM_CR042 === "1" || conjointReceiving) && docenting) {
        await openUnderstage()
        await $("docenting").getByLabel("Storybooking locality").selectOption("lanterning-passages")
        await docentInput("elect")
        await elected("lanterning-passages")
        await docentInput("office")
        await $("docenting").locator("[data-docent-sounding-readiness]").getByText(/TURN 1 Tail.*TURN 2 FROM.*finite successor receiver UV.*finite Glass refusal/).waitFor()
        const packet = await send("at-rest-docenting-sounding", {source:(await data()).selected.source})
        const {continuity,twist} = packet.reading.readiness
        assert.deepEqual(continuity.charts.A.terminal,continuity.charts.A.head)
        assert.ok(continuity.eye.A.incidence.uv.every(value => Math.abs(value - .5) < 1e-9))
        assert.equal(continuity.glass.incidence.inside,false)
        assert.deepEqual(twist.receiving_axis.a.direction,[0,1,0])
        assert.deepEqual(twist.receiving_axis.b.direction,[0,0,-1])
        assert.equal(twist.applied,false)
        if (conjointReceiving) {
          centeredReceiving = packet.reading.readiness.centered_receiver
          const {gauge,five,seventh,mounting} = centeredReceiving
          await $("docenting").locator("[data-docent-sounding-readiness]").getByText(/Cup UP OVER the Horn.*opposite-side finite UV/).waitFor()
          assert.notDeepEqual(five.a,seventh.a)
          assert.equal(mounting,null)
          assert.ok(gauge.a.uv.every(value => Math.abs(value - .5) < 1e-9))
          assert.ok(Math.abs(gauge.a.signed + .198337116880) < 1e-9)
          assert.ok(Math.abs(gauge.b.signed - gauge.a.signed) < 1e-9)
          assert.ok(Math.abs(gauge.prior_eye_signed - .630702034831) < 1e-9)
          assert.ok(gauge.inverse_residual < 1e-9)
          assert.equal(centeredReceiving.five_comparison.directed_projection,null)
        }
        await docentInput("return")
        await elected("ninth-perch")
        assert.deepEqual((await data()).restep.acquired,successor)
      }
      assert.deepEqual(successor.plane, prepared.plane)
      assert.equal(successor.pocket, first.pocket)
      assert.equal(successor.authored_origin.predecessor.material, first.material)
      assert.equal(successor.authored_origin.descriptor.id, "garden-notes")
      assert.ok(successor.tail)
      if (operativeStringing) {
        const earlier = first.stringing_custody
        const retained = successor.stringing_custody
        assert.equal(earlier.result.turn,1)
        assert.equal(retained.result.turn,2)
        assert.equal(retained.result.material,successor.material)
        assert.equal(retained.preceding.material,first.material)
        assert.deepEqual(retained.stringing,earlier.stringing)
        assert.equal(retained.chaining.disposition,"retained computational reservation")
        assert.equal(retained.chaining.physicalSecuring,null)
        assert.notEqual(retained.chaining.road.registration,earlier.chaining.road.registration)
        assert.equal(retained.sourceLetter.cage,earlier.sourceLetter.cage)
        assert.equal(retained.authoredSource.descriptor.id,"garden-notes")
        assert.deepEqual(retained.chaining.road.interval,successor.reservation.interval)
        if (peer) {
          const mirrored = await peer.locator("#at-rest-hook").evaluate(el =>
            window.liveSocket.owner(el).getHook(el).appliance.context.restep.acquired.stringing_custody)
          assert.deepEqual(mirrored,retained)
        }
      }
      assert.equal(successor.transport.terminal.material, first.material)
      assert.equal(successor.transport.head.material, successor.material)
      assert.deepEqual(successor.transport.charts.A.terminal, first.pointingable.point)
      assert.deepEqual(successor.prior_eye_to_tail.A.eye, first.optical.eye.origin)
      assert.deepEqual(successor.prior_eye_to_tail.A.direction, first.optical.eye.direction)
      assert.equal(successor.prior_eye_to_tail.source, first.optical.source)
      assert.equal(successor.prior_eye_to_tail.predecessor, 1)
      assert.ok(Math.abs(successor.prior_eye_to_tail.bearing) > 0)
      assert.ok(successor.prior_eye_to_tail.inverseResidual < 1e-8)
      if (docenting) {
        assert.equal(successor.archway.incoming.receipt.turn, 1)
        assert.equal(successor.archway.outgoing.receipt.turn, 2)
        assert.equal(successor.archway.incoming.receipt.bearing, first.archway.outgoing.receipt.bearing)
        assert.ok(successor.archway.outgoing.receipt.bearing > successor.archway.incoming.receipt.bearing)
        const glass = successor.glass_comparison
        assert.ok(Math.abs(glass.incidence.point[0] - 5.413053190864) < 1e-9)
        assert.equal(glass.incidence.inside, false)
        assert.equal(glass.reciprocal.inside, false)
        await openUnderstage()
        await docentInput("rising")
        await elected("pointingable")
        assert.deepEqual((await data()).restep.acquired, successor)
        await docentInput("glass")
        await elected("projectioning-crossing")
        await $("docenting").getByText(/outside finite Glass stock/).waitFor()
      }
    }
    if (peer) await peer.close()
    if (conjointReceiving && successor) deviceReturn = await authenticatedDeviceReturn(browser,page,successor,centeredReceiving)
    evidence.push({viewport: [width, height], turn: first.turn, pocket: first.pocket,
      peerTurn: peer ? successor?.turn ?? first.turn : undefined,
      droppedReply,
      samePlane: true, exactSource: first.authored_origin.descriptor.id, repeatSafe: true,
      exactProspectiveReturn: true, reconstructedReceipt: true,
      successorTurn: successor?.turn, savedPending: Boolean(saved),
      stringingCustody: operativeStringing ? [first.stringing_custody,successor?.stringing_custody] : undefined,
      reorderedRefusal, centeredReceiving, deviceReturn,
      optical: successor?.prior_eye_to_tail, occupiedMarkCount: first.marks.count, frozen, loom: loomEvidence,
      visited, continuedDocenting: docenting, authoredThroughDocent: docenting, groundward: first.groundward, archway: successor?.archway, glass: successor?.glass_comparison,
      finiteDoorPointer: !touch, mixingReadback: true,
      deliberateInput: width === 844 ? "keyboard" : touch ? "touch Monitor sweep" : "pointer Monitor sweep"})
    await browserContext.close()
  }
} finally {
  await browser.close()
}
if (process.env.PSM_EVIDENCE) await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({build, isolated, evidence}, null, 2) + "\n")
console.log(JSON.stringify(evidence))
