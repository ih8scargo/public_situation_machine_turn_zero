import assert from "node:assert/strict"
import "./registration.js"
import {atAngle,chartPoint,frameFor,length,minus,opening,move,sphereClearance} from "./model.mjs"

const native = globalThis.docentNative
const near = (a,b) => assert.ok(Math.abs(a-b)<1e-10,`${a} ≠ ${b}`)
for (const card of [1,3,6]) {
  const frame = frameFor(native,card)
  const meeting = atAngle(frame,0).point
  assert.notDeepEqual(meeting,native.groundward_zero)
  for (const angle of [-180,-45,0,45,180]) {
    const {point,tangent} = atAngle(frame,angle)
    near(length(minus(point,frame.center)),.5)
    near(length(tangent),1)
    const reciprocal = chartPoint(point,native.chart,"B")
    near(length(minus(point,chartPoint(reciprocal,native.chart,"B",true))),0)
  }
  for (const side of [-1,1]) {
    const opposite = atAngle(frame,side*180).point
    near(length(minus(meeting,opposite)),1)
    let state = {...opening(),card,held:true}
    state = move(move(move(state,side*45),side*180),0)
    near(state.developed,Math.PI)
    near(state.directed,0)
  }
}

const seat = frameFor(native,1)
near(length(minus(atAngle(seat,0).point,native.seated_eye))-native.globe.radius,-.06)
near(sphereClearance(atAngle(seat,180).point,native.globe.radius,native.geometry.seat.shapes[2].points),-.19)

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,args:["--no-sandbox"]})
try {
  const results = []
  for (const viewport of [{width:1200,height:900},{width:390,height:844}]) {
    const page = await browser.newPage({viewport,hasTouch:viewport.width<500,reducedMotion:"reduce"})
    const errors = []
    const writes = []
    page.on("pageerror",err=>errors.push(err.message))
    page.on("request",request=>{if(request.method()!=="GET") writes.push(request.method())})
    assert.equal((await page.goto(process.env.DOCENT_URL || "http://127.0.0.1:4382/docent/")).status(),200)
    const canvas = page.locator("#scene")
    const regard = () => canvas.getAttribute("data-regarding").then(JSON.parse)
    const signed = () => canvas.getAttribute("data-native").then(JSON.parse)
    const choose = card => page.locator(`[data-card="${card}"]`).click()
    const read = page.locator("#readback")
    await page.locator("#pose").getByText("CENTER · Globular").waitFor()
    const standing = await signed()
    assert.equal(standing.build,native.build)
    assert.equal((await regard()).card,1)
    assert.match(await read.innerText(),/ONE and THREE illuminated · FOUR dim/)
    assert.match(await read.innerText(),/-0\.06 · Globe encloses the Eye point/)
    for (const card of [1,3,6]) {
      await choose(card)
      const start = (await signed()).point
      if (viewport.width>=1000 && card===1 && process.env.DOCENT_SCREENSHOT) {
        await page.screenshot({path:process.env.DOCENT_SCREENSHOT})
      }
      await page.locator("#take").click()
      await page.locator(card===3 ? "#left" : "#right").click()
      assert.equal((await regard()).angle,card===3 ? -45 : 45)
      await page.locator("#opposite").click()
      near(length(minus((await signed()).point,start)),1)
      if (card===1) assert.match(await read.innerText(),/-0\.19 · Occupied stock overlap/)
      const beforeChart = await signed()
      await page.locator("#chart").selectOption("B")
      const afterChart = await signed()
      assert.deepEqual(beforeChart.point,afterChart.point)
      near(afterChart.residual,0)
      await page.locator("#release").click()
      assert.equal((await regard()).held,false)
      assert.deepEqual((await signed()).point,start)
      near((await regard()).developed,Math.PI)
      near((await regard()).directed,0)
      assert.deepEqual((await signed()).eye,standing.eye)
      assert.deepEqual((await signed()).zero,standing.zero)
      assert.equal((await signed()).materialTurn,null)
      assert.equal((await signed()).receipt,null)
      await page.locator("#chart").selectOption("A")
    }
    assert.match(await read.innerText(),/SIX brightest · FIVE \/ SEVEN secondary · FOUR \/ EIGHT dim/)
    await choose(3)
    await page.locator("#take").press("Enter")
    await page.locator("#left").press("Enter")
    await choose(1)
    const prior = (await regard()).preceding
    assert.equal(prior.card,3)
    assert.equal(prior.angle,-45)
    await page.locator("#chart").selectOption("B")
    await page.locator("#face").selectOption("back")
    await page.locator("#overlay").uncheck()
    if (viewport.width<500) await page.locator("#underside").tap()
    else {
      const control = page.locator("#underside")
      const bounds = await control.boundingBox()
      await page.mouse.move(bounds.x+bounds.width/2,bounds.y+bounds.height/2)
      await page.mouse.down()
      await page.waitForFunction(()=>document.querySelector("#underside").getAttribute("aria-pressed")==="true")
      await page.mouse.up()
      assert.equal((await regard()).underside,true)
      await control.press("Enter")
      await control.dispatchEvent("pointerdown",{isPrimary:true,button:0,clientX:10,clientY:10})
      await control.dispatchEvent("pointermove",{isPrimary:true,clientX:26,clientY:10})
      await control.dispatchEvent("pointercancel",{})
      assert.equal((await regard()).underside,false)
      await control.press("Enter")
    }
    assert.equal((await regard()).underside,true)
    const entry = await regard()
    await page.locator("#tunnel").click()
    await page.locator("#tunnel-range").fill("145")
    assert.equal(await page.locator("#pose").innerText(),"Tunnel · 145°")
    if (viewport.width<500) await page.locator("#return").tap()
    else await page.keyboard.press("Escape")
    assert.deepEqual(await regard(),entry)
    assert.equal(await page.locator("#tunnel").evaluate(el=>document.activeElement===el),true)
    assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth))
    assert.deepEqual(errors,[])
    assert.deepEqual(writes,[])
    results.push({viewport,threeCards:true,bothLateralDirections:true,a_b_inverse:true,
      globular_return:true,prior_card_and_bearing:true,exact_tunnel_and_focus_return:true,no_network_writes:true})
    await page.close()
  }
  console.log(JSON.stringify({build:native.build,math:{radius:.5,threeCards:3,oppositeChord:1,seatEyeComparison:-.06,seatAxleComparison:-.19,roundTripDeveloped:Math.PI},results},null,2))
} finally {
  await browser.close()
}
