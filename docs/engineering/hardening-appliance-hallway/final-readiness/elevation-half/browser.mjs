import assert from "node:assert/strict"
import {createHash} from "node:crypto"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const expected = process.env.PSM_HALF_BUILD
assert.match(expected ?? "", /^[a-f0-9]{40}$/)
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox","--use-gl=angle","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
const target = process.env.PSM_HALF_URL || "http://127.0.0.1:4394/machine/at-rest"
const all = []
const difference = (a,b) => a.map((x,i) => x-b[i])
const near = (a,b) => assert.ok(Math.hypot(...difference(a,b)) < 1e-8, `${a} / ${b}`)
const reciprocal = ([x,y,z]) => [x+3,z+5.02,.4-y]

try {
  for (const [width,height,touch] of [[1280,900,false],[390,844,true]]) {
    const context = await browser.newContext({viewport:{width,height},hasTouch: touch})
    const page = await context.newPage()
    page.setDefaultTimeout(12000)
    const errors = [], writes = [], events = []
    page.on("pageerror", e => errors.push(e.message))
    page.on("request", r => {if (!["GET","HEAD"].includes(r.method())) writes.push(r.method())})
    page.on("websocket", s => s.on("framesent", e => {
      if (String(e.payload).includes('"event"')) events.push("LiveView event")
    }))
    await page.goto(target)
    await page.waitForFunction(() => document.querySelector("#shell-aperture")?.dataset.witness)
    const primary = page.locator("#appliance-shell")
    assert.equal(await primary.getAttribute("data-build"), expected)
    const standing = await primary.getAttribute("data-standing")
    const canvas = page.locator("#shell-theatre")
    const press = id => page.locator(id).press("Enter")
    const tap = id => touch ? page.locator(id).tap() : page.locator(id).click()
    const state = async () => JSON.parse(await page.locator("#shell-aperture").getAttribute("data-witness"))
    const frame = async () => createHash("sha256").update(await canvas.evaluate(e => e.toDataURL())).digest("hex")
    await press("#shell-cob")
    await canvas.press("i")
    await page.locator("#shell-presentation-grip").press("ArrowUp")
    const rows = []
    for (const id of ["seat","table"]) {
      const before = await state(), hash = await frame()
      assert.ok(before.purchase)
      assert.deepEqual(before.presentation.offset,[0,-24])
      await tap("#shell-approach-things")
      assert.equal((await state()).halfApproaching.election,null)
      await tap("#shell-elect-"+id)
      const elected = await state()
      assert.deepEqual(elected.view,before.view)
      assert.deepEqual(elected.purchase,before.purchase)
      const {election} = elected.halfApproaching
      assert.equal(election.id,id)
      const rays = []
      for (let step=0;step<2;step++) {
        const entering = await state()
        await tap("#shell-approach-half")
        const entered = await state()
        assert.equal(entered.halfApproaching.refusal,null)
        const segment = entered.halfApproaching.legs[step]
        const travel = difference(segment.here,segment.from)
        const aimed = difference(election.target,segment.from)
        near(segment.from,entering.nativeEye)
        assert.ok(Math.abs(Math.hypot(...travel)-.5)<1e-9)
        near(travel,aimed.map(x=>x*.5/Math.hypot(...aimed)))
        near(entered.view.center,election.target)
        assert.deepEqual(entered.purchase,before.purchase)
        assert.deepEqual(entered.presentation.offset,before.presentation.offset)
        assert.equal(segment.side,before.side)
        const world = before.side==="A" ? segment.here : reciprocal(segment.here)
        near(entered.presentation.camera.eye,world)
        rays.push({
          a:{from:segment.from,here:segment.here,toward:election.target},
          b:{from:reciprocal(segment.from),here:reciprocal(segment.here),toward:reciprocal(election.target)},
          extent:Math.hypot(...travel)
        })
      }
      await tap("#shell-presentation-center")
      assert.deepEqual((await state()).presentation.offset,[0,0])
      await tap("#shell-shake-off")
      assert.deepEqual(await state(),before)
      assert.equal(await frame(),hash)
      assert.equal(await page.locator(":focus").getAttribute("id"),"shell-approach-things")
      rows.push({id,side:before.side,source:election.source,rays,exactOriginAndPixels:true})
      if (id==="seat") {
        await press("[data-sign]")
        assert.equal((await state()).side,"B")
      }
    }
    assert.equal(await primary.getAttribute("data-standing"),standing)
    assert.deepEqual([errors,writes,events],[[],[],[]])
    all.push({viewport:[width,height],touchEmulated:touch,things:rows,standingUnchanged:true,writes,events,errors})
    await context.close()
  }
  console.log(JSON.stringify({build:expected,viewports:all},null,2))
} finally {
  await browser.close()
}
