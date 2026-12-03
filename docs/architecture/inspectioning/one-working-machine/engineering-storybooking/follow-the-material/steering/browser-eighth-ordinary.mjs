import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {readFileSync} from "node:fs"
import {projection} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"
import expectations from "../../../../../constitutional-invariants/eighth-ordinary-expectations.json" with {type:"json"}

const root=new URL("../../../../../../../",import.meta.url)
const historical=Object.fromEntries(Object.entries(expectations.sourceSHA256).map(([path,digest])=>{
  const bytes=readFileSync(new URL(path,root))
  assert.equal(createHash("sha256").update(bytes).digest("hex"),digest,"inherited Eighth browser authority "+path)
  return [path.split("/").at(-1),JSON.parse(bytes)]
}))
const {authority}=expectations
const composition=historical["composition.json"]
const native=composition.things.find(thing=>thing.id===authority.thing)
const ground=historical["operating-witness.json"].datum
const motor=historical["motor-witness.json"].composition
const door=historical["joints-witness.json"].exchange.door
const {chromium}=await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM})
const url=process.env.STEERING_URL || "http://127.0.0.1:4286/"

const mutations=[
  {label:"visually plausible source displacement", witness:"resolved geometry",file:"embodied-drawing.mjs",
    from:'course(path,camera,"eighth-source",false,{"data-eighth-thing"',
    to:'course(path.map(([x,y,z])=>[x+.4,y,z]),camera,"eighth-source",false,{"data-eighth-thing"'},
  {label:"translated Groundward Thing",witness:"groundward",file:"eighth-geometry.mjs",
    from:"datum:[anchor[0],y,anchor[2]]",to:"datum:[anchor[0]+.4,y,anchor[2]]"},
  {label:"moved the held reference",witness:"held frame",file:"eighth-geometry.mjs",
    from:"const frames={...original,[moved]:",to:"const frames={...original,[held]:{...original[held],center:add(original[held].center,displacement)},[moved]:"},
  {label:"substituted ray target",witness:"same region",file:"eighth-geometry.mjs",
    from:'from:body.eye,toward:region.world,',to:'from:body.eye,toward:add(region.world,[1,0,0]),'},
  {label:"attributed slice to an unrelated image",witness:"slice provenance",file:"eighth-geometry.mjs",
    from:"source:thing.source,thing:thing.id,revision:thing.revision,",to:'source:"another-image",thing:thing.id,revision:thing.revision,'},
  {label:"erased source boundary address",witness:"slice partition",file:"eighth-geometry.mjs",
    from:"const start=Math.floor(edges*i/bellows.length)",to:"const start=Math.floor(edges*i/bellows.length)+Number(i>0)"},
  {label:"acquired upon Confirmationing",witness:"confirmation",file:"eighth-netting.mjs",
    from:"actualAcquisitionDelta:0,receipt:null,",to:'actualAcquisitionDelta:1,receipt:"fabricated",'},
  {label:"changed the continuing ROOMING",witness:"rooming",file:"eighth-netting.mjs",
    from:"name,hereHere,words,room,pocket,",to:'name,hereHere,words,room:"unauthorized-room",pocket,'},
  {label:"replaced particular ancestry",witness:"prior Standing",file:"eighth-netting.mjs",
    from:"term:earlier.id,revision:earlier.revision",to:'term:"unrelated-old-term",revision:earlier.revision'}
]

const same=(actual,expected,witness)=>assert.deepEqual(actual,expected,"witness: "+witness)
const vector=(actual,expected,witness)=>{
  assert.equal(actual?.length,expected.length,"witness: "+witness)
  actual.forEach((value,index)=>assert.ok(Math.abs(value-expected[index])<1e-8,"witness: "+witness))
}
const difference=(a,b)=>a.map((n,i)=>n-b[i])
const dot=(a,b)=>a.reduce((sum,n,i)=>sum+n*b[i],0)
const normal=a=>a.map(n=>n/Math.hypot(...a))

async function occasion(width,height,touch,mutation=null) {
  const context=await browser.newContext({viewport:{width,height},hasTouch:touch,isMobile:touch,reducedMotion:"reduce"})
  let substituted=false
  try {
    const page=await context.newPage()
    const errors=[]
    page.on("pageerror",error=>errors.push(error.message))
    page.on("request",request=>{
      if (request.method()!=="GET" || new URL(request.url()).origin!==new URL(url).origin) errors.push(request.url())
    })
    if (mutation) await page.route("**/"+mutation.file,async route=>{
      const response=await route.fetch(), source=await response.text()
      assert.ok(source.includes(mutation.from),"altered consumer must reach its exact source")
      substituted=true
      await route.fulfill({response,body:source.replace(mutation.from,mutation.to)})
    })
    const $=id=>page.locator("#"+id)
    const press=locator=>touch ? locator.tap() : locator.click()
    const square=$("geometry"), next=$("embodied-next")
    const phase=()=>square.getAttribute("data-embodied-phase")
    const camera=async()=>JSON.parse(await square.getAttribute("data-constitutional-view")).camera
    const read=async id=>JSON.parse(await $(id).textContent())
    const state=()=>read("eighth-data"), standing=()=>read("continuity-data")
    const open=$("eighth-netting").locator("summary").first()
    const inspect=$("eighth-inspection").locator("summary").first()
    const waitJS=(predicate,value)=>page.waitForFunction(predicate,value,{timeout:8000})
    const pathData=path=>square.locator(path)
    const launch=async atom=>{
      await $(atom).scrollIntoViewIfNeeded()
      await press($(atom))
    }
    await page.goto(url)
    await next.waitFor()
    same(await phase(),"closed","opening")
    await page.evaluate(()=>window.dispatchEvent(new Event("devicemotion")))
    same(await phase(),"closed","opening")
    await next.press("Enter")
    await next.press("ArrowDown")
    await next.press("Escape")
    same(await phase(),"closed","opening")
    for (const input of ["Enter","ArrowDown","Enter"]) await next.press(input)
    for (const expected of ["theatre-puffed","interior","door-puffed","grounded","pocket-poofed","table"]) {
      await press(next)
      same(await phase(),expected,"opening")
    }
    const initial=await standing()
    same(initial.groundward,authority.room,"rooming")
    await press(open)
    const sourcePick=pathData("[data-eighth-purchase]")
    await sourcePick.waitFor()
    const baseline=await state()
    same(baseline.room,authority.room,"rooming")
    same(baseline.pocket,authority.pocket,"rooming")
    same(baseline.thing.id,authority.thing,"groundward")
    same(baseline.thing.source,authority.pathSource,"groundward")
    same(baseline.thing.revision,composition.revision,"groundward")
    same(baseline.thing.anchor,native.anchor,"groundward")
    same(baseline.thing.paths,native.paths,"groundward")
    same(baseline.thing.support.fromZERO,ground.worldZero,"groundward")
    same(baseline.thing.support.datum,[native.anchor[0],ground.nativeGroundY,native.anchor[2]],"groundward")
    same(baseline.origins.common.center,motor.table.center,"common table")
    same(baseline.floors.here.sharedOrigin,motor.table.center,"common table")
    same(baseline.floors.little.sharedOrigin,motor.table.center,"common table")
    same(baseline.commonOnward.toward,door.origin,"common onward")
    vector([baseline.origins.pan.margin],[authority.nativePanMargin],"native Seat Pan")

    async function exactSourcePath() {
      const rendered=await square.evaluate(svg=>({camera:JSON.parse(svg.dataset.constitutionalView).camera,
        points:[...svg.querySelectorAll("[data-eighth-path]")].map(path=>path.getAttribute("points"))}))
      for (const [index,points] of native.paths.entries()) {
        const expected=points.map(point=>{
          const pixel=projection(point,rendered.camera,600,600)
          return pixel.x.toFixed(2)+","+pixel.y.toFixed(2)
        }).join(" ")
        same(rendered.points[index],expected,"resolved geometry")
      }
    }
    await exactSourcePath()
    if (width===844) await sourcePick.press("Enter")
    else await press(sourcePick)
    await $("eighth-name").waitFor()
    const rest=(await state()).particular
    for (const option of ["inner","outer"]) {
      const expected=authority[option], bound=rest.frames[option]
      same(bound.id,expected.id,"frame identity")
      same(bound.width,expected.width,"frame identity")
      for (const axis of bound.basis.slice(0,2)) {
        const distances=bound.corners.map(corner=>dot(difference(corner,bound.center),axis))
        vector([Math.min(...distances),Math.max(...distances)],expected.signedBounds,"frame identity")
      }
    }
    same(rest.wedging.nested.eachSide,authority.centeredMargin,"frame identity")
    await $("eighth-variation").selectOption("1")
    const expanded=(await state()).particular
    same(expanded.frames.outer,rest.frames.outer,"held frame")
    assert.notDeepEqual(expanded.frames.inner.center,rest.frames.inner.center,"witness: held frame")
    assert.notEqual(expanded.wedging.span,rest.wedging.span,"witness: held frame")
    await $("eighth-frame").selectOption("inner")
    await $("eighth-variation").selectOption("-1")
    const heldInner=(await state()).particular
    same(heldInner.frames.inner,rest.frames.inner,"held frame")
    assert.notDeepEqual(heldInner.frames.outer.center,rest.frames.outer.center,"witness: held frame")
    await launch("eighth-at-rest")
    same((await state()).particular.frames,rest.frames,"exact Return")
    const inner=rest.frames.inner
    const target=inner.center.map((coordinate,i)=>coordinate+.25*inner.basis[0][i]+.25*inner.basis[1][i])
    const pixel=projection(target,await camera(),600,600)
    await square.scrollIntoViewIfNeeded()
    const screen=await square.evaluate((svg,[x,y])=>{
      const hit=new DOMPoint(x,y).matrixTransform(svg.getScreenCTM())
      return {x:hit.x,y:hit.y}
    },[pixel.x,pixel.y])
    if (touch) await page.touchscreen.tap(screen.x,screen.y)
    else await page.mouse.click(screen.x,screen.y)
    const pointed=(await state()).particular.region.address
    assert.ok(pointed.every(coordinate=>Math.abs(coordinate-.25)<.05),"witness: pointed Cross region")
    await $("eighth-region").selectOption("0.5,0.5")
    const addressed=(await state()).particular
    same(addressed.region.address,[.5,.5],"particular address")
    same(addressed.region.id,authority.coincidentTarget,"same region")
    same(addressed.reach.target,addressed.ray.target,"same region")
    same(addressed.reach.toward,addressed.region.world,"same region")
    same(addressed.ray.toward,addressed.region.world,"same region")
    same(addressed.ray.from,motor.eye,"same region")
    same(addressed.reach.from,motor.near.origin,"same region")
    vector(addressed.reach.direction,normal(difference(addressed.region.world,motor.near.origin)),"same region")
    vector(addressed.reach.offset,difference(motor.near.origin,motor.eye),"same region")
    assert.notDeepEqual(addressed.reach.direction,addressed.ray.direction,"witness: same region")
    same(addressed.slices.length,authority.sliceCount,"slice partition")
    for (const [index,path] of native.paths.entries()) {
      let tail=0
      const recovered=[]
      for (const slice of addressed.slices) {
        same(slice.source,authority.pathSource,"slice provenance")
        same(slice.revision,composition.revision,"slice provenance")
        const piece=slice.pieces[index]
        same(piece.start,tail,"slice partition")
        same(piece.world,path.slice(piece.start,piece.end+1),"slice partition")
        piece.recovered.forEach((point,i)=>vector(point,piece.world[i],"slice inverse"))
        recovered.push(...piece.world.slice(recovered.length ? 1 : 0))
        tail=piece.end
      }
      same(recovered,path,"slice partition")
    }
    await press(inspect)
    await pathData("[data-eighth-floor]").first().waitFor()
    same(await pathData("[data-eighth-floor]").count(),2,"common table")
    same(await pathData('[data-eighth-line="reach"]').count(),1,"same region")
    const beforeOrientation=await state()
    await launch("eighth-common-onward")
    assert.equal((await state()).commonOnwardActive,true)
    await exactSourcePath()
    await launch("eighth-common-onward")
    await $("eighth-slice").evaluate(input=>{input.value="2";input.dispatchEvent(new Event("input",{bubbles:true}))})
    assert.equal(await pathData('[data-eighth-slice="eighth:source-slice/2"]').count(),native.paths.length)
    if (touch) await page.setViewportSize({width:height,height:width})
    await square.scrollIntoViewIfNeeded()
    const box=await square.boundingBox()
    await square.press("ArrowRight")
    assert.ok(box.width>0 && Math.abs(box.width-box.height)<1)
    const afterOrientation=await state()
    same(afterOrientation.thing,beforeOrientation.thing,"groundward")
    same(afterOrientation.particular,beforeOrientation.particular,"free Regarding")
    same(afterOrientation.turns,beforeOrientation.turns,"free Regarding")
    await exactSourcePath()

    if (touch) await page.setViewportSize({width,height})
    for (const [field,value] of [["eighth-name","Garden chair"],["eighth-here","Beside the gate"],["eighth-words","Here by the gate"]])
      await $(field).fill(value)
    await launch("eighth-confirm")
    const prospect=await state()
    same(prospect.confirmed.room,baseline.room,"rooming")
    same(prospect.confirmed.pocket,baseline.pocket,"rooming")
    same(prospect.confirmed.name,"Garden chair","confirmation")
    same(prospect.confirmed.hereHere,"Beside the gate","confirmation")
    same(prospect.confirmed.actualAcquisitionDelta,0,"confirmation")
    same(prospect.confirmed.receipt,null,"confirmation")
    same(prospect.settled,undefined,"confirmation")
    same(prospect.reading,null,"confirmation")
    same(prospect.held,null,"confirmation")
    const staged=await standing()
    same(staged.retained,initial.retained,"confirmation")
    same(staged.historicalTurns,initial.historicalTurns,"confirmation")
    same(staged.references.rooming,initial.references.rooming,"rooming")

    await launch("eighth-step")
    await waitJS(()=>JSON.parse(document.getElementById("eighth-data").textContent).settled?.secured)
    const first=await state()
    same(first.settled.text,"Here by the gate","sealed TERM")
    same(first.settled.fieldside.sourcePaths,native.paths,"groundward")
    same(first.settled.fieldside.sourceOrientation,prospect.thing.orientation,"groundward")
    same(first.settled.fieldside.frames,prospect.confirmed.frames,"sealed TERM")
    same(first.settled.fieldside.region,prospect.confirmed.region,"sealed TERM")
    same(first.settled.secured.actualAcquisitionDelta,0,"sealed TERM")
    same(first.settled.secured.receipt,null,"sealed TERM")
    same(first.footings,baseline.footings,"continuing custody")
    same(first.localSuccessions,baseline.localSuccessions,"continuing custody")
    same(first.reading.FIVE.relation,authority.readingFromFive,"FIVE")
    assert.ok(first.reading.FIVE.start && first.reading.FIVE.end)
    same(first.settled.fieldside.reciprocal.path,native.paths,"FIVE")
    same(first.settled.fieldside.reciprocal.chartReflectionAppliedToThing,false,"FIVE")
    same(first.settled.fieldside.reciprocal.sourceRotation,0,"FIVE")
    await exactSourcePath()

    await launch("eighth-rereference")
    await $("eighth-here").fill("At the path")
    await launch("eighth-confirm")
    const second=await state()
    same(second.confirmed.predecessor,{term:first.settled.id,revision:first.settled.revision,turn:first.settled.secured.turn},"prior Standing")
    same(second.confirmed.hereHere,"At the path","prior Standing")
    same(second.confirmed.sourcePaths,native.paths,"prior Standing")
    await launch("eighth-cancel")
    same((await state()).confirmed,null,"cancellation")
    same((await state()).held,null,"cancellation")
    same((await standing()).retained,[first.settled],"prior Standing")
    same((await standing()).references.rooming,initial.references.rooming,"rooming")
    await $("eighth-history").selectOption(first.settled.id)
    same((await state()).settled,first.settled,"prior Standing")
    await press(open)
    await press(open)
    same((await state()).settled,first.settled,"exact Return")
    same(errors,[],"actual served consumer")
  } finally {
    await context.close()
    if (mutation) assert.ok(substituted,"served actual dependency changed")
  }
}

try {
  for (const [width,height,touch] of [[1180,920,false],[390,844,true],[844,390,true]]) {
    await occasion(width,height,touch)
    console.log("Eighth ordinary "+width+"×"+height+" · room, signed selection, prospective/confirmed/secured and exact FIVE Return passed")
  }
  for (const mutation of mutations) {
    await assert.rejects(occasion(1180,920,false,mutation),new RegExp("witness: "+mutation.witness),mutation.label)
    console.log("Expected Eighth ordinary refusal · "+mutation.label)
  }
} finally {await browser.close()}
