import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const build = process.env.THIRTIETH_EXPECT_BUILD
const janusiteLocalityWitness = process.env.PSM_JANUSITE_NEXT_WITNESS === "1"
assert.match(build, /^[a-f0-9]{40}$/)
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4402/machine/at-rest"
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--use-angle=swiftshader","--enable-unsafe-swiftshader"]
})
const results = []
try {
  for (const [width,height,hasTouch] of [[1280,920,false],[390,844,true],[844,390,true]]) {
    const page = await browser.newPage({viewport:{width,height},hasTouch,reducedMotion:"reduce"})
    const documents = [], errors = [], events = []
    page.on("domcontentloaded", () => documents.push(page.url()))
    page.on("pageerror", error => errors.push(error.message))
    page.on("websocket", socket => socket.on("framesent", ({payload}) => {
      const frame = JSON.parse(payload.toString())
      if (frame[3] === "event") events.push(frame[4].event)
    }))
    const $ = id => page.locator("#at-rest-" + id)
    const button = action => $("roundabout").locator('[data-roundabout="' + action + '"]')
    const press = node => hasTouch ? node.tap() : node.press("Enter")
    const basisStatus = $("native-basis-status")
    const read = () => $("hook").evaluate(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      return {context:app.context, view:app.aperture.dataset.view}
    })
    const waitStatus = expected => $("roundabout-status").filter({hasText:expected}).waitFor()
    const paint = () => page.evaluate(() => new Promise(resolve =>
      requestAnimationFrame(() => requestAnimationFrame(resolve))))
    const near = (a,b) => assert.ok(Math.abs(a-b) < 1e-9, a+" differs from "+b)

    assert.equal((await page.goto(entrance)).status(),200)
    await page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"),build)
    assert.equal(await page.locator("#at-rest canvas").count(),1)
    assert.equal(await $("cob").count(),1)

    await $("things").locator(":scope > summary").press("Enter")
    await $("thing-list").locator('[data-thing="bodily-cob"]').press("Enter")
    await page.locator('#at-rest-aperture[data-selected="bodily-cob"]').waitFor()
    await $("native-basis").locator(":scope > summary").press("Enter")
    await basisStatus.filter({hasText:"View A"}).waitFor()
    await $("roundabout").locator(":scope > summary").press("Enter")
    await paint()
    const entering = await read()
    await press(button("elect"))
    await waitStatus("Placed ZERO")
    assert.equal(await $("roundabout-condition").textContent(), "")
    for (const [station,angle] of [[24,90],[48,180],[72,270],[96,360],[120,450],[144,540]]) {
      await press(button("next"))
      await waitStatus("Placed " + station + " · " + angle.toFixed(2))
      await paint()
      near(JSON.parse((await read()).view).yaw - JSON.parse(entering.view).yaw, angle*Math.PI/180)
    }
    await press(button("previous"))
    await waitStatus("Placed 120")
    const travelled = JSON.parse(await $("roundabout-measures").textContent())
    assert.equal(travelled.rail.count,169)
    assert.equal(travelled.placed.index,120)
    const passage = travelled.prepared_passage
    assert.equal(passage.door, "gallery-door:1")
    assert.deepEqual(passage.phases.map(phase => phase.source), ["double-outward","double-around","double-return"])
    assert.deepEqual(passage.phases[0].toward, passage.phases[1].from)
    assert.deepEqual(passage.phases[1].toward, passage.phases[2].from)
    assert.equal(passage.central_corridor_clear, true)
    assert.equal(passage.four_point_furnishing, null)
    assert.equal(passage.material_receipt, null)
    near(travelled.glass.current.stock_depth, .009)
    assert.notDeepEqual(travelled.glass.current.eye.origin, travelled.glass.current.light.origin)
    assert.equal(travelled.glass.current.samples[2].finite_computation, false)
    assert.deepEqual(travelled.rail.stations.find(row => row.id.endsWith("/024")).a,[4,1.43,-2.62])
    assert.deepEqual(travelled.rail.stations.find(row => row.id.endsWith("/096")).a,[7.4,.71,-4.52])
    await press(button("reverse"))
    assert.equal(await button("reverse").getAttribute("aria-pressed"),"true")
    await $("roundabout-speed").selectOption("12")
    await press(button("play"))
    await page.waitForFunction(() => {
      const panel = document.querySelector("#at-rest-roundabout")
      return window.liveSocket.owner(panel).getHook(document.querySelector("#at-rest-hook")).appliance.roundabout.index < 120
    })
    await press(button("play"))
    assert.match(await button("play").textContent(), /Play course/)
    await press(button("landing"))
    await $("roundabout-condition").filter({hasText:"measured receiving junction"}).waitFor()
    assert.match(await $("roundabout-condition").textContent(), /ALONGSIDE WITH · STANDING FROM HERE OVER ACROSS TOWARD NEXT/)
    assert.match(await $("roundabout-condition").textContent(), /Bearinging FOR Bearinging FOR Regarding/)
    const signedJunctionA = travelled.junction
    assert.equal(signedJunctionA.finite_entry, null)
    assert.equal(signedJunctionA.support, null)
    assert.equal(signedJunctionA.exit, null)
    await press(button("occupied"))
    await $("roundabout-condition").filter({hasText:"Roller Feet and continuing Line"}).waitFor()
    await $("roundabout").locator("details summary").press("Enter")
    const law = await $("roundabout-law").textContent()
    assert.match(law,/THE PUBLIC SITUATION MACHINE/)
    assert.match(law,/26-to-25/)
    assert.match(law,/ASSENT/)
    assert.match(law,/Plump Croissant Pair Regarding/)
    assert.match(law,/YT outward, AROUND ABOUT the Seat, XT return/)
    await press(button("return"))
    await waitStatus("Returned to the entering Regard")
    await paint()
    assert.deepEqual(await read(),entering)
    assert.equal(await $("roundabout-condition").textContent(), "")

    const refusal = await $("hook").evaluate(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      return new Promise(resolve => app.sendPreference("at-rest-roundabout-read",{
        chart:"B", a:"old", revision:app.root.dataset.build, source:app.context.selected.source
      }, resolve))
    })
    assert.match(refusal.refusal,/View A/)
    await $("draft-bearing").press("Enter")
    await basisStatus.filter({hasText:"View B"}).waitFor()
    const reciprocal = await read()
    await press(button("elect"))
    await waitStatus("View B")
    await press(button("next"))
    await waitStatus("Placed 24")
    await press(button("landing"))
    await $("roundabout-condition").filter({hasText:"STANDING FROM HERE OVER ACROSS TOWARD NEXT"}).waitFor()
    const reciprocalMeasures = JSON.parse(await $("roundabout-measures").textContent())
    const signedJunctionB = reciprocalMeasures.junction
    const [outX,outY,outZ] = passage.phases[0].from
    reciprocalMeasures.prepared_passage.phases[0].from.forEach((value,index) =>
      near(value, [outX+3,outZ+5.02,.4-outY][index]))
    for (const key of ["placed_terminal","rail_endpoint"]) {
      const [x,y,z] = signedJunctionA[key]
      signedJunctionB[key].forEach((coordinate, index) => near(coordinate, [x+3,z+5.02,.4-y][index]))
    }
    assert.equal(signedJunctionB.finite_entry, null)
    assert.equal(signedJunctionB.support, null)
    assert.equal(signedJunctionB.exit, null)
    await button("next").press("Escape")
    await waitStatus("Returned to the entering Regard")
    await paint()
    assert.deepEqual(await read(),reciprocal)
    assert.equal(await $("roundabout-condition").textContent(), "")
    if (janusiteLocalityWitness) {
      assert.deepEqual(errors, [])
      assert.equal(documents.length, 1)
      results.push({viewport:[width,height], signedJunctionA, signedJunctionB, exactReturn:true,
        inscriptionAtSignedJunction:true, inscriptionClearedOnReturn:true})
      await page.close()
      continue
    }
    const architecture = $("architecture")
    const arch = (action,value) => architecture.locator('[data-architecture="' + action + '"]' +
      (value ? '[data-value="' + value + '"]' : "")).filter({visible:true})
    const beforeHarbor = await read()
    await architecture.locator(":scope > summary").press("Enter")
    await press(arch("open","harbor"))
    await $("harbor-mouthing").waitFor()
    await $("harbor-mouthing").locator("summary").press("Enter")
    await $("harbor-regard").filter({hasText:"View A"}).waitFor()
    const harborA = JSON.parse(await $("harbor-signed").textContent())
    assert.ok(harborA.regarding.available)
    assert.equal(harborA.passage.standing,"REFUSED")
    near(harborA.passage.seat_pan_margin,-.15)
    assert.equal(harborA.passage.closed_light.inside,false)
    await press(arch("side"))
    await $("harbor-regard").filter({hasText:"View B"}).waitFor()
    const harborB = JSON.parse(await $("harbor-signed").textContent())
    assert.deepEqual(harborB.passage.interval,harborA.passage.interval)
    assert.notDeepEqual(harborB.passage.signed_block,harborA.passage.signed_block)
    assert.equal(harborB.passage.closed_light.inside,false)
    assert.ok(harborB.regarding.available)
    await press(arch("return"))
    await paint()
    assert.deepEqual(await read(),beforeHarbor)
    // Horn is expressly elected in the same source-bound ordinary aperture.
    if (await $("draft-bearing").getAttribute("aria-pressed") === "true") await $("draft-bearing").press("Enter")
    await $("things").locator(":scope > summary").press("Enter")
    await $("thing-list").locator('[data-thing="transverse-bar"]').press("Enter")
    await page.locator('#at-rest-aperture[data-selected="transverse-bar"]').waitFor()
    await $("native-basis").locator(":scope > summary").press("Enter")
    await basisStatus.filter({hasText:"View A"}).waitFor()
    await $("horn-ribbon").locator(":scope > summary").press("Enter")
    const horn = action => $("horn-ribbon").locator('[data-ribbon-horn="' + action + '"]')
    const hornState = async () => JSON.parse(await $("ribbon-horn-measures").textContent())
    const hornStatus = $("ribbon-horn-status")
    const hornEntering = await read()
    await press(horn("own"))
    await hornStatus.filter({hasText:/Own Tuple Ship · ZERO, ?ZERO/}).waitFor()
    assert.equal((await hornState()).ribbon,null)
    await press(horn("re-sound"))
    await hornStatus.filter({hasText:"current View A Cross LOCK and signed pending Return"}).waitFor()
    assert.equal((await hornState()).pending_return,undefined)
    const readings = []
    for (const hand of [-1,1]) {
      await press(horn(String(hand)))
      await hornStatus.filter({hasText:"PRETEND Ribbon purchase 17.5"}).waitFor()
      await press($("horn-ribbon").locator('[data-ribbon-sample="4"]'))
      await hornStatus.filter({hasText:"PRETEND Ribbon purchase 18"}).waitFor()
      const elected = await hornState()
      near(elected.elected_station.degrees,hand*90)
      assert.equal(elected.steering_column.signed_ribbon_to_column,null)
      assert.deepEqual(elected.steering_column.endpoints,[[3,1.5,-2.48],[3,1.5,-2.36]])
      assert.equal(elected.receiving.physical_face,null)
      assert.equal(elected.receiving.prepared_face.length,4)
      readings.push({hand,normal:elected.elected_station.normal,room:elected.receiving.source})
    }
    assert.notDeepEqual(readings[0].normal,readings[1].normal)
    await press(horn("re-sound"))
    await hornStatus.filter({hasText:"independently assenting receiving Monitor"}).waitFor()
    const directHorn = options => $("hook").evaluate((el, extra) => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      return new Promise(resolve => app.sendPreference("at-rest-horn-ribbon",{
        action:"re-sound", chart:"A", revision:app.root.dataset.build, source:app.context.selected.source,
        a:app.nativeBasisA, ship:"approaching", hand:1, receiver:app.hornRibbon.receiving.source, ...extra
      },resolve))
    },options)
    const duplicate = await directHorn({already_rolled:true})
    const wrongReceiver = await directHorn({receiver:"ROOMING/02"})
    const wrongHand = await directHorn({hand:0})
    const staleHorn = await directHorn({a:"old"})
    assert.match(duplicate.refusal,/duplicate roll/)
    assert.match(wrongReceiver.refusal,/wrong receiving locality/)
    assert.match(wrongHand.refusal,/unregistered hand/)
    assert.match(staleHorn.refusal,/current signed steering-column/)
    await horn("return").press("Escape")
    await hornStatus.filter({hasText:"Returned to the entering Horn Regard"}).waitFor()
    await paint()
    assert.deepEqual(await read(),hornEntering)
    assert.deepEqual(documents,[entrance])
    assert.deepEqual(errors,[])
    assert.ok(events.every(event => ["at-rest-context","at-rest-regard","at-rest-native-basis","at-rest-roundabout-read","at-rest-architecture","at-rest-horn-ribbon"].includes(event)),
      JSON.stringify(events))
    results.push({viewport:[width,height],hasTouch,geometry:entering.context.geometry_revision,
      quarters:[0,24,48,72,96,120,144], rail:travelled.rail.stations, exactReturnA:true,
      exactReturnB:true, paused:true, speed:12, materialTurn:entering.context.standing.turn,
      law:law.trim(), stale:refusal.refusal, harbor:{a:harborA,b:harborB,exactReturn:true}, horn:{readings,exactReturn:true, refusals:[duplicate.refusal,wrongReceiver.refusal,wrongHand.refusal,staleHorn.refusal]}, events})
    console.log(width+"×"+height+" · signed ROUNDABOUT, separate Rail and exact reciprocal Return")
    await page.close()
  }
} finally {
  await browser.close()
}
if (process.env.PSM_EVIDENCE) await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({build,entrance,results},null,2)+"\n")
