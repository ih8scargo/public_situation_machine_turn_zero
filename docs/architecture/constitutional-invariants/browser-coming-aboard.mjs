import assert from "node:assert/strict"
import {mkdir} from "node:fs/promises"
import {join} from "node:path"
import appointed from "./expectations-v4.json" with {type:"json"}

const {chromium}=await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM})
const home=process.env.STEERING_URL || "http://127.0.0.1:4256/"
const captureDir=process.env.COMING_ABOARD_CAPTURE_DIR
if (captureDir) await mkdir(captureDir,{recursive:true})
const draw="**/embodied-drawing.mjs", controls="**/embodied-controls.mjs", use="**/embodied-use.mjs"
const mutations=[
  ["omitted integral Stage","stage",draw,'if (phase!=="closed" && (!useTable || full)) inspectStage()','if (false) inspectStage()'],
  ["omitted immediate COB","COB",draw,'ordinaryOpeningCob(body.origin,body.forward)','void body'],
  ["disconnected actual COB edit","author",controls,'authorInput.oninput=author','authorInput.oninput=null'],
  ["substituted authored material","identity",use,'enterStringing(begun,text)','enterStringing(begun,text+" OTHER")'],
  ["unsigned aperture qualifies","aperture","**/theatre.mjs",'const edges=[(span-opening[0])/2,(span+opening[0])/2]',
    'const edges=[(span-opening[0])/2-.05,(span+opening[0])/2-.05]'],
  ["unauthorized acquisition on Pull","custody",use,'receipt:null, actualAcquisitionDelta:0}]}','receipt:"unauthorized", actualAcquisitionDelta:1}]}'],
]
async function occasion(width,height,touch,mutation) {
  const context=await browser.newContext({viewport:{width,height},hasTouch:touch,isMobile:touch})
  let substituted=false
  try {
    const page=await context.newPage()
    const cdp=await context.newCDPSession(page)
    const errors=[]
    page.on("pageerror",error=>errors.push(error.message))
    page.on("request",request=>{
      if(request.method()!=="GET" || new URL(request.url()).origin!==new URL(home).origin) errors.push(request.url())
    })
    if (mutation) {
      const [,,url,find,replacement]=mutation
      await page.route(url,async route=>{
        const response=await route.fetch(), source=await response.text()
        assert.ok(source.includes(find),"missing targeted actual consumer")
        substituted=true
        await route.fulfill({response,body:source.replace(find,replacement)})
      })
    }
    const $=id=>page.locator("#"+id)
    const square=$("geometry")
    const next=$("embodied-next")
    const phase=()=>square.getAttribute("data-embodied-phase")
    const camera=async()=>JSON.parse(await square.getAttribute("data-constitutional-view"))
    const motion=async()=>JSON.parse(await square.getAttribute("data-orbit"))
    const read=async id=>JSON.parse(await $(id).textContent())
    const snapshot=async()=>Promise.all(["embodied-readback","mobile-readback","frame-readback","human-readback"].map(read))
    const press=locator=>touch ? locator.tap() : locator.click()
    const capture=async name=>{
      if (captureDir && width===390 && !mutation) await page.screenshot({path:join(captureDir,name+".png"),animations:"disabled"})
    }
    async function drag(locator,dx,dy,fx=.5,fy=.5) {
      await locator.scrollIntoViewIfNeeded()
      const box=await locator.boundingBox()
      const x=box.x+fx*box.width, y=box.y+fy*box.height
      if (touch) {
        const event=(type,point)=>cdp.send("Input.dispatchTouchEvent",{type,touchPoints:point?[{x:point[0],y:point[1],id:0}]:[]})
        await event("touchStart",[x,y])
        for (const t of [.25,.5,.75,1]) await event("touchMove",[x+t*dx,y+t*dy])
        await event("touchEnd")
      } else {
        await page.mouse.move(x,y)
        await page.mouse.down()
        await page.mouse.move(x+dx,y+dy,{steps:6})
        await page.mouse.up()
      }
    }
    async function advance(expected,label) {
      await press(next)
      assert.equal(await phase(),expected,"witness: "+label)
    }
    await page.goto(home,{waitUntil:"load"})
    await next.waitFor()
    assert.equal(await phase(),"closed")
    assert.equal(await $("embodied-author").isVisible(),false)
    if (width===844) {
      for (const key of ["Enter","ArrowDown","Enter"]) await next.press(key)
    } else await drag(square.locator("[data-hollow-square]"),0,48)
    assert.equal(await phase(),"exterior")
    const afterPull=await snapshot()
    assert.equal(afterPull[0].occasions.length,1)
    assert.equal(afterPull[0].occasions[0].actualAcquisitionDelta,0,"witness: custody")
    assert.equal(afterPull[0].occasions[0].receipt,null,"witness: custody")
    assert.equal(afterPull[1].held,null)
    assert.equal(afterPull[3].room,null)
    assert.equal(await square.locator("[data-integral-stage='apron']").count(),3,"witness: stage")
    const aperture=square.locator("[data-stage-aperture='stage:ribbon-opening']")
    assert.equal(await aperture.getAttribute("data-open"),"false","witness: stage")
    const body=square.locator("[data-inaugural-cob='registered']")
    assert.ok(await body.isVisible(),"witness: COB")
    assert.equal(await body.getAttribute("data-cob"),appointed.ordinary.cob,"witness: COB")
    assert.equal(await body.locator("..").locator("[data-point-index]").count(),4,"witness: COB")
    const bodyPurchase=square.locator("[data-opening-cob-purchase]")
    await bodyPurchase.press("Enter")
    assert.match(await $("embodied-thing-reading").textContent(),/registered articulated Body/)
    await press($("embodied-thing-close"))
    assert.equal(await $("embodied-thing").isVisible(),false)
    assert.equal(await $("embodied-author").isVisible(),false)
    await capture("01-immediate-cob-and-stage")

    const original=await camera()
    await drag(square,46,-19,.30,.45)
    assert.notEqual((await motion()).yaw,0)
    assert.deepEqual((await camera()).office.ceiling,original.office.ceiling)
    assert.deepEqual(await snapshot(),afterPull)
    await press($("embodied-approach"))
    assert.ok((await motion()).distance<1)
    await press($("embodied-withdraw-regard"))
    await press($("embodied-return"))
    assert.deepEqual(await camera(),original)
    await advance("theatre-puffed","aperture")
    assert.equal(await aperture.getAttribute("data-open"),"true","witness: aperture")
    assert.deepEqual((await read("embodied-readback")).inaugural.center,appointed.seam.issuance)
    assert.equal((await read("human-readback")).room,null)
    await capture("02-ribbon-possibility")
    await advance("interior","within")
    await advance("door-puffed","second PUFFING")
    await advance("grounded","groundward qualified")
    await advance("pocket-poofed","particular POOFING")
    assert.equal(await $("embodied-author").isVisible(),false)
    await advance("table","particular Pocketing qualified")
    assert.equal((await read("mobile-readback")).held,null)
    assert.equal(await square.locator("[data-body-form]").getAttribute("data-body-form"),"Globular")
    const table=(await camera()).fixedTable
    assert.deepEqual(table.office.nativeEye,appointed.seam.fixedTableEye)
    const state=await snapshot()
    await square.locator("[data-author-purchase]").press("Enter")
    assert.ok(await $("embodied-author").evaluate(el=>el===document.activeElement),"witness: author")
    await $("embodied-author").fill(" ")
    assert.equal((await read("mobile-readback")).held,null)
    assert.equal(await square.locator("[data-body-form]").getAttribute("data-body-form"),"Globular")
    await $("embodied-author").fill("ROOM")
    const term=(await read("mobile-readback")).held
    assert.ok(term,"witness: author")
    assert.equal(term.text,"ROOM","witness: identity")
    assert.equal(term.revision,1)
    assert.equal(await square.locator("[data-body-form]").getAttribute("data-body-form"),"Square")
    assert.equal(await $("mobile-text").inputValue(),"ROOM")
    assert.equal(await square.locator("[data-cob]").getAttribute("data-material"),term.material)
    assert.deepEqual((await camera()).fixedTable,table)
    assert.deepEqual((await snapshot())[2],state[2])
    await capture("03-first-eligible-edit")
    await press($("embodied-dismiss"))
    assert.equal(await $("embodied-surface").isVisible(),false)
    assert.deepEqual((await read("mobile-readback")).held,term)
    await square.locator("[data-consoling-purchase]").press("Enter")
    assert.equal(await $("mobile-text").inputValue(),"ROOM")
    assert.deepEqual((await read("mobile-readback")).held,term)
    assert.deepEqual((await read("embodied-readback")).occasions,state[0].occasions)
    assert.deepEqual(errors,[])
  } finally {
    await context.close()
    if (mutation) assert.ok(substituted,"actual consumer response lacked the independent substitution")
  }
}
try {
  for (const [width,height,touch] of [[1180,920,false],[390,844,true],[844,390,true]]) {
    await occasion(width,height,touch)
    console.log("Ordinary Coming Aboard "+width+"×"+height+" · integral Stage, immediate COB, qualified succession and direct first edit passed")
  }
  for (const mutation of mutations) {
    await assert.rejects(occasion(1180,920,false,mutation),new RegExp("witness: "+mutation[1]),mutation[0])
    console.log("Ordinary Coming Aboard expected refusal · "+mutation[0])
  }
  await occasion(1180,920,false)
} finally {
  await browser.close()
}
