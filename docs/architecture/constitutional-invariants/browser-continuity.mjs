import assert from "node:assert/strict"
import {join} from "node:path"
import {mkdir} from "node:fs/promises"
import current from "./expectations-v5.json" with {type:"json"}
import predecessor from "./expectations.json" with {type:"json"}

const {chromium}=await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM})
const base=process.env.STEERING_URL || "http://127.0.0.1:4257/"
const saved=process.env.CONTINUITY_CAPTURE_DIR
if (saved) await mkdir(saved,{recursive:true})
const mutations=[
  ["substituted local curvature","law","**/projectioning.mjs","const radius=length/Math.SQRT2","const radius=length"],
  ["displaced originating purchase","purchase","**/assembly-comparison.mjs","purchase:origin.sacral","purchase:[0,0,0]"],
  ["Tail substituted by the final occupying Toe","boundary","**/reservations.mjs",
    'tail:boundary("interim-tail",1,interimTail.point)','tail:{id:spaces.at(-1)?.trailingToe.id,q:1,point:interimTail.point}'],
  ["display re-registration changes geometry","display","**/projectioning.mjs",
    "const radius=length/Math.SQRT2",
    'const radius=length/Math.SQRT2*(document.getElementById("diorama")?.dataset.display==="compact" ? 1.2 : 1)'],
  ["departure erases held material","departure","**/inhabit.mjs","{...state, aboard: false}","{...state, aboard: false,held:null}"],
  ["loss of previously secured material","history","**/model.mjs","terms: [...file.terms, term]","terms: [term]"],
  ["TERM advances the Motor","turn","**/computation.mjs","status=secured ? \"secured-pretend\" : \"staged\"","if (secured) next={...next,framework:{...next.framework,frameIndex:next.framework.frameIndex+1}}; status=secured ? \"secured-pretend\" : \"staged\""],
]
async function visit(width,height,touch,mutant) {
  const context=await browser.newContext({viewport:{width,height},isMobile:touch,hasTouch:touch})
  let applied=false
  try {
    const page=await context.newPage()
    const errors=[]
    page.on("pageerror",error=>errors.push(error.message))
    page.on("request",request=>{if (request.method()!=="GET" || new URL(request.url()).origin!==new URL(base).origin) errors.push(request.url())})
    if(mutant) await page.route(mutant[2],async route=>{
      const response=await route.fetch()
      const source=await response.text()
      assert.ok(source.includes(mutant[3]),"actual consumer pattern changed")
      applied=true
      await route.fulfill({response,body:source.replace(mutant[3],mutant[4])})
    })
    const $=id=>page.locator("#"+id)
    const square=$("geometry")
    const read=async id=>JSON.parse(await $(id).textContent())
    const state=()=>read("continuity-data")
    const phase=()=>square.getAttribute("data-embodied-phase")
    const press=el=>touch ? el.tap() : el.click()
    const capture=async name=>{
      if (saved && width===390 && !mutant) await page.screenshot({path:join(saved,name+".png"),animations:"disabled"})
    }
    const within=async expected=>{
      await press($("embodied-next"))
      assert.equal(await phase(),expected)
    }
    await page.goto(base,{waitUntil:"load"})
    await $("embodied-next").waitFor()
    assert.equal(await phase(),"closed")
    for (const key of ["Enter","ArrowDown","Enter"]) await $("embodied-next").press(key)
    assert.equal(await phase(),"exterior")
    assert.equal(await square.locator("[data-inaugural-cob]").count(),1)
    assert.equal(await square.locator("[data-integral-stage]").count(),3)
    for (const expectedPhase of ["theatre-puffed","interior","door-puffed","grounded","pocket-poofed","table"]) await within(expectedPhase)
    const open=await state()
    const table=JSON.parse(await square.getAttribute("data-constitutional-view")).fixedTable
    assert.deepEqual(table.office.nativeEye,current.mounting.tableEye)
    assert.ok(open.turn)
    assert.equal(open.retained.length,0)
    await square.locator("[data-author-purchase]").press("Enter")
    await $("embodied-author").fill("ROOM")
    const initial=(await state()).projection
    assert.equal(initial.spaces.length,4)
    assert.ok(Math.abs(initial.chart.radius-initial.chart.length/Math.SQRT2)<1e-9,"witness: law")
    assert.ok((await state()).bodily.purchase.every((n,i)=>Math.abs(n-predecessor.embodied.sacral[i])<1e-8),"witness: purchase")
    assert.deepEqual((await state()).bodily.hereHere,initial.head.point)
    assert.ok((await state()).bodily.collar.transfer)
    await $("mobile-text").fill("ROAM")
    const replaced=(await state()).projection
    assert.equal(replaced.spaces.length,4)
    assert.equal(replaced.spaces[0].id,initial.spaces[0].id)
    assert.equal(replaced.spaces[3].id,initial.spaces[3].id)
    assert.equal(replaced.tail.id,initial.tail.id)
    await $("mobile-text").fill("RAM")
    const shortened=(await state()).projection
    assert.ok(shortened.chart.length<replaced.chart.length)
    await $("mobile-text").fill("MARCH")
    const inserted=(await state()).projection
    assert.ok(inserted.chart.length>shortened.chart.length)
    assert.equal(inserted.spaces[0].id,shortened.spaces[2].id)
    assert.equal(inserted.accounts.gatheredPhysical,null)
    assert.notEqual(inserted.tail.id,inserted.spaces.at(-1).trailingToe.id,"witness: boundary")
    assert.equal((await state()).turn,open.turn)
    assert.equal(await square.locator("[data-finite-section]").count(),1)

    await press($("embodied-dismiss"))
    assert.equal(await $("embodied-surface").isVisible(),false)
    const suspended=await state()
    assert.deepEqual(suspended.projection,inserted)
    await press($("depart-standing"))
    const away=await state()
    assert.equal(away.aboard,false)
    assert.deepEqual(away.held,suspended.held,"witness: departure")
    assert.deepEqual(away.projection,suspended.projection,"witness: departure")
    await press($("depart-standing"))
    assert.deepEqual(await state(),suspended,"witness: departure")
    await square.locator("[data-consoling-purchase]").press("Enter")
    assert.equal(await $("mobile-text").inputValue(),"MARCH")
    const target=square.locator("[data-reservation-address]")
    await target.scrollIntoViewIfNeeded()
    const pixel=await target.boundingBox()
    if (touch) await page.touchscreen.tap(pixel.x+pixel.width/2,pixel.y+pixel.height/2)
    else await page.mouse.click(pixel.x+pixel.width/2,pixel.y+pixel.height/2)
    assert.match(await $("embodied-thing-reading").textContent(),/HALF/)
    const priorSide=(await square.boundingBox()).width
    await press($("referencing-size"))
    assert.ok((await square.boundingBox()).width<priorSide)
    await target.press("Enter")
    assert.match(await $("embodied-thing-reading").textContent(),/HALF/)
    assert.deepEqual((await state()).projection,inserted,"witness: display")
    assert.deepEqual(JSON.parse(await square.getAttribute("data-constitutional-view")).fixedTable,table)
    await press($("referencing-size"))
    await capture("01-held-addressed-material")
    await press($("mobile-native"))
    await page.waitForFunction(()=>JSON.parse(document.querySelector("#mobile-readback").textContent).last?.route==="native")
    assert.match(await $("term-securing-status").textContent(),/refused.*-0.150000/)
    assert.deepEqual((await state()).projection,inserted)
    assert.equal((await state()).turn,open.turn,"witness: turn")
    await press($("seal-particular-term"))
    await page.waitForFunction(()=>JSON.parse(document.querySelector("#continuity-data").textContent).retained.length===1)
    const first=await state()
    assert.equal(first.frame,open.frame,"witness: turn")
    assert.equal(first.turn,open.turn,"witness: turn")
    assert.equal(first.held,null)
    assert.equal(first.retained[0].secured.receipt,null)
    assert.equal(first.retained[0].secured.actualAcquisitionDelta,0)
    assert.deepEqual(first.retained[0].secured.placement,inserted)
    await press($("depart-standing"))
    await press($("depart-standing"))
    assert.deepEqual(await state(),first)
    await $("embodied-author").fill("SEAM")
    assert.equal((await state()).retained.length,1,"witness: history")
    assert.notEqual((await state()).projection.material,first.projection.material)
    await press($("seal-particular-term"))
    await page.waitForFunction(()=>JSON.parse(document.querySelector("#continuity-data").textContent).retained.length===2)
    const second=await state()
    assert.equal(second.turn,first.turn,"witness: turn")
    assert.equal(second.frame,first.frame,"witness: turn")
    assert.equal(second.history,first.history)
    assert.deepEqual(second.footings,first.footings)
    assert.deepEqual(second.retained[0],first.retained[0],"witness: history")
    assert.equal(await square.locator("[data-material-projection]").count(),2)
    await $("retained-term").selectOption(first.retained[0].id)
    const nav=await state()
    assert.equal(nav.projection.term,first.retained[0].id)
    assert.deepEqual(nav.retained,second.retained)
    await press($("material-return"))
    assert.deepEqual(await state(),second)
    await capture("02-same-TURN-two-secured-TERMs")
    await $("assembly-comparison").locator("summary").click()
    for (const family of ["embodied","coiling","cloth","seam"]) {
      await $("assembly-family").selectOption(family)
      assert.ok(await square.locator('[data-assembly-joint="'+family+'"]').count()>0)
    }
    await $("assembly-sample").fill("9")
    assert.ok(await square.locator("[data-assembly-sample='9']").count()>0)
    assert.equal((await read("assembly-data")).nativeBoundary.station,24)
    assert.deepEqual(await state(),second)
    assert.deepEqual(errors,[])
  } finally {
    await context.close()
    if (mutant) assert.ok(applied,"served actual mutation not executed")
  }
}
try {
  for (const [w,h,touch] of [[1180,920,false],[390,844,true],[844,390,true]]) {
    await visit(w,h,touch)
    console.log("Continuing ordinary Ball "+w+"×"+h+" · two exact TERMs, same TURN, finite material, NAV, departure, signed display and assembly passed.")
  }
  for (const mutant of mutations) {
    await assert.rejects(visit(1180,920,false,mutant),new RegExp("witness: "+mutant[1]),mutant[0])
    console.log("Expected actual continuity refusal · "+mutant[0])
  }
} finally {
  await browser.close()
}
