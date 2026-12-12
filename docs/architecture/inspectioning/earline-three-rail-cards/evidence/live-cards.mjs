import assert from "node:assert/strict"
import {writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT ?? "playwright")
const entry = "http://127.0.0.1:4398/machine/at-rest"
const build = "29bc8b90bd4423037b66eda384acda5275f75f7d"
const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
const cases = []
const near = (a,b,tol=1e-8) => assert.ok(Math.abs(a-b)<tol, `${a} differs from ${b}`)

async function witness(width,height,touch) {
  const ctx=await browser.newContext({viewport:{width,height},hasTouch:touch})
  const denied=[], events=[], errors=[]
  await ctx.route("**/*", route=>{
    const req=route.request()
    if (new URL(req.url()).host==="127.0.0.1:4398" && ["GET","HEAD"].includes(req.method())) return route.continue()
    denied.push(req.method()); return route.abort()
  })
  await ctx.routeWebSocket("**/live/websocket*", ws=>{
    const server=ws.connectToServer()
    ws.onMessage(message=>{
      const row=JSON.parse(String(message))
      if (row[3]==="event") {
        if (row[4]?.event!=="at-rest-circuit-read" || !["seat","framing"].includes(row[4]?.value?.office)) {
          denied.push(row[4]?.event); return
        }
        const {office,id,chart}=row[4].value
        events.push([office,id,chart])
      }
      server.send(message)
    }); server.onMessage(data=>ws.send(data))
  })
  try {
    const page=await ctx.newPage()
    page.setDefaultTimeout(7000)
    page.on("pageerror", error=>errors.push(error.name))
    const main=page.locator("#appliance-shell"), aperture=page.locator("#shell-aperture")
    const button=id=>page.locator("#shell-"+id)
    const act=id=>touch?button(id).tap():button(id).click()
    const state=async()=>JSON.parse(await aperture.getAttribute("data-witness"))
    await page.goto(entry)
    assert.equal(await main.getAttribute("data-build"),build)
    await page.waitForFunction(()=>window.liveSocket?.isConnected()&&document.querySelector("#shell-aperture")?.dataset.witness)
    const source=await aperture.getAttribute("data-source")
    const contract=JSON.parse(await aperture.getAttribute("data-circuit-registration"))
    const standing=await main.getAttribute("data-standing")
    const initial=await state()
    assert.equal(initial.address,"0")
    const labels=await aperture.evaluate(root=>[...root.querySelectorAll("[data-regard]")].map(el=>el.textContent.trim().replace(/\s+/g," ")))
    assert.equal(labels.length,4)
    const affordments=await aperture.evaluate(root=>[...root.querySelectorAll("button")]
      .map(el=>el.textContent.trim().replace(/\s+/g," "))
      .filter(label=>/PRETEND|WHEEL|TOY BOX/i.test(label)))
    const cards=[]
    for (const id of ["1","3","6"]) {
      await act("regard-"+id)
      const at=await state()
      assert.equal(at.address,id)
      assert.equal(at.stageOne.advance,null)
      assert.equal(await main.getAttribute("data-standing"),standing)
      const cornersVisible=await aperture.locator("[data-corner]").evaluateAll(nodes=>nodes.filter(node=>!node.hidden).length)
      if (id==="3") {
        await act("advance-thing")
        const advanced=await state()
        assert.equal(advanced.stageOne.advance.id,"table")
        assert.deepEqual(advanced.view,at.view)
        await act("source-approach")
        const advancedHalf=await state()
        assert.equal(advancedHalf.stageOne.leg.step,"HALF")
        near(advancedHalf.stageOne.leg.distance,.5)
        await act("withdraw")
        assert.deepEqual(await state(),advanced)
      }
      await act("shake-off")
      assert.deepEqual(await state(),initial)
      cards.push({selection:id,visibleExteriorEightActions:cornersVisible,restored:true})
    }

    await button("theatre").focus()
    await page.keyboard.press("PageUp")
    const ranged=await state()
    assert.notEqual(ranged.view.range,initial.view.range)
    assert.equal(ranged.stageOne.advance,null)
    assert.equal(ranged.stageOne.leg,null)
    await page.keyboard.press("Home")
    assert.deepEqual(await state(),initial)

    await act("cob")
    const held=await state()
    assert.ok(held.purchase)
    await act("wedge-down")
    const lower=await state()
    assert.ok(lower.purchase)
    assert.notDeepEqual(lower.purchase,held.purchase)
    await act("wedge-up")
    const upper=await state()
    assert.deepEqual(upper.purchase,held.purchase)
    await act("wedge-right")
    const lateral=await state()
    assert.deepEqual(lateral.purchase,held.purchase)
    assert.notDeepEqual(lateral.view.transverse,upper.view.transverse)
    for (let i=0;i<4;i++) {
      await button("theatre").focus()
      await page.keyboard.press("Home")
    }
    assert.deepEqual(await state(),initial)

    const outerEntryFocus=await page.evaluate(()=>document.activeElement.id)
    await act("regard-6")
    const six=await state()
    const innerEntryFocus=await page.evaluate(()=>document.activeElement.id)
    await act("traversaling-seat")
    await page.waitForFunction(()=>JSON.parse(document.querySelector("#shell-aperture").dataset.witness).circuit?.id==="seat")
    await act("circuit-framing")
    await page.waitForFunction(()=>JSON.parse(document.querySelector("#shell-aperture").dataset.witness).circuit?.id==="what-for")
    const read=chart=>aperture.evaluate((element,{contract,chart})=>new Promise(resolve=>
      window.liveSocket.owner(element).getHook(element).pushEvent("at-rest-circuit-read",{
        office:"framing",id:"what-for",chart,revision:contract.revision,geometry_revision:contract.geometry_revision
      },resolve)),{contract,chart}).then(reply=>reply.reading)
    const a=await read("A"), b=await read("B")
    assert.deepEqual(a.offices,b.offices)
    assert.deepEqual(a.interval,[6,0,6])
    assert.equal(a.actual_acquisition,false)
    assert.equal(a.receipt,null)
    const old=a.offices[1], receiving=a.offices[2]
    for (const side of ["a","b"]) {
      assert.deepEqual(old[side].center,receiving[side].center)
      old[side].normal.forEach((n,i)=>near(n+receiving[side].normal[i],0))
    }
    await act("reciprocal")
    assert.equal((await state()).side,"B")
    await act("shake-off")
    assert.deepEqual(await state(),six)
    const focus=await page.evaluate(()=>document.activeElement.id)
    await act("shake-off")
    assert.deepEqual(await state(),initial)
    const outerReturnFocus=await page.evaluate(()=>document.activeElement.id)
    assert.equal(await main.getAttribute("data-standing"),standing)
    assert.equal(await aperture.getAttribute("data-source"),source)
    assert.deepEqual(denied,[])
    assert.deepEqual(errors,[])
    return {viewport:[width,height],touch,build,geometry:contract.geometry_revision,labels,affordments,cards,
      keyboardRange:{before:initial.view.range,after:ranged.view.range,advance:false,leg:false},
      rail:{held:held.purchase.point,down:lower.purchase.point,up:upper.purchase.point,
        rightKeptHeld:true,rightChangedPresentationView:true},
      whatFor:{interval:a.interval,old:{a:old.a.center,b:old.b.center,normals:[old.a.normal,old.b.normal]},
        receiving:{a:receiving.a.center,b:receiving.b.center,normals:[receiving.a.normal,receiving.b.normal]},
        receipt:false,acquired:false,innerEntryFocus,innerReturnFocus:focus,outerEntryFocus,outerReturnFocus,exactOuterReturn:true},
      unchangedStandingAndPacket:true,events,denied}
  } finally {await ctx.close()}
}
try {
  for (const size of [[1280,900,false],[390,844,true],[844,390,true]]) cases.push(await witness(...size))
  await writeFile(process.argv[2],JSON.stringify({entry,cases},null,2)+"\n")
} finally {await browser.close()}
