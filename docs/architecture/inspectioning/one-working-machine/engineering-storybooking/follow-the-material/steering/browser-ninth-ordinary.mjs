import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"
import {projection} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"
import registered from "../../../../../constitutional-invariants/ninth-material-expectations.json" with {type:"json"}

const {chromium}=await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM})
const url=process.env.STEERING_URL || "http://127.0.0.1:4286/"
const exact=(actual,expected,witness)=>assert.deepEqual(actual,expected,"witness: "+witness)
const near=(actual,expected,witness)=>assert.ok(Number.isFinite(actual) && Math.abs(actual-expected)<1e-8,"witness: "+witness)
const drawPath=(points,camera)=>points.map(point=>{
  const {x,y}=projection(point,camera,600,600)
  return x.toFixed(2)+","+y.toFixed(2)
}).join(" ")

const faults=[
  {file:"eighth-netting.mjs",from:"ninth:entry.material,conjoint:entry.ninth,",
    to:"ninth:entry.material && {...entry.material,road:{...entry.material.road,length:undefined}},conjoint:entry.ninth,",
    witness:"Road length with its index"},
  {file:"ninth-material.mjs",from:"start+chart.radius*chart.sweep*a,start+chart.radius*chart.sweep*b",
    to:"start+chart.length*a,start+chart.length*b",witness:"developed reservation"},
  {file:"ninth-material.mjs",from:"sixth:{id:standing.id,center:standing.center",
    to:"sixth:{id:standing.id,center:chart.head",witness:"retained SIXTH"},
  {file:"ninth-material.mjs",from:"source:term.source.id,text:term.text,revision:term.revision,\n        projected:",
    to:'source:"navigation",text:term.text,revision:term.revision,\n        projected:',witness:"separate authored source"},
  {file:"ninth-material.mjs",from:"receipt:null,actualAcquisitionDelta:0,",
    to:'receipt:"unqualified purchase",actualAcquisitionDelta:1,',witness:"no prospective acquisition"},
  {file:"embodied-drawing.mjs",from:'"data-ninth-fit":"unqualified"',
    to:'"data-ninth-fit":"fitted"',witness:"unqualified handoff"},
  {file:"embodied-drawing.mjs",from:'course([road.from,road.toward],camera,"ninth-road"',
    to:'course([road.toward,road.from],camera,"ninth-road"',witness:"signed Road in the Square"},
  {file:"embodied-drawing.mjs",from:'if (stringing) course(stringing.points',
    to:'if (false) course(stringing.points',witness:"Stringing in the Square"}
]

async function occasion(width,height,touch,fault=null) {
  const context=await browser.newContext({viewport:{width,height},hasTouch:touch,isMobile:touch,
    acceptDownloads:true,reducedMotion:"reduce"})
  let used=false
  try {
    const page=await context.newPage(), errors=[]
    page.on("pageerror",error=>errors.push(error.message))
    if (fault) await page.route("**/"+fault.file,async route=>{
      const response=await route.fetch(), source=await response.text()
      assert.ok(source.includes(fault.from),"alteration must reach the served consumer source")
      used=true
      await route.fulfill({response,body:source.replace(fault.from,fault.to)})
    })
    const $=id=>page.locator("#"+id)
    const read=async id=>JSON.parse(await $(id).textContent())
    const state=()=>read("eighth-data"), continuity=()=>read("continuity-data")
    const click=async locator=>{
      await locator.scrollIntoViewIfNeeded()
      if (touch) await locator.tap()
      else await locator.click()
    }
    const press=id=>click($(id))
    const square=$("geometry"), next=$("embodied-next")
    await page.goto(url)
    await next.waitFor({timeout:8000})
    await page.waitForFunction(()=>document.getElementById("geometry").dataset.embodiedPhase==="closed")
    for (const input of ["Enter","ArrowDown","Escape"]) await next.press(input)
    exact(await square.getAttribute("data-embodied-phase"),"closed","ordinary opening remains available")
    for (const input of ["Enter","ArrowDown","Enter"]) await next.press(input)
    for (const phase of ["theatre-puffed","interior","door-puffed","grounded","pocket-poofed","table"]) {
      await click(next)
      exact(await square.getAttribute("data-embodied-phase"),phase,"ordinary opening through Eighth")
    }
    const initial=await continuity()
    await click(page.locator("#eighth-netting > summary"))
    await press("eighth-select")
    await $("eighth-name").fill("Garden chair")
    await $("eighth-here").fill("Beside the gate")
    await $("eighth-region").selectOption("0.5,0.5")
    await $("eighth-words").fill("R")
    const single=await state()
    exact(single.ninth.accounts.chaining.reservations.map(slot=>slot.character),["R"],"single prospective reservation")
    await $("eighth-words").fill(registered.current.termText)
    const prospect=await state(), m=prospect.ninth
    exact(prospect.held,null,"no prospective acquisition")
    exact(prospect.confirmed,null,"no prospective acquisition")
    exact(prospect.transfer,null,"no prospective acquisition")
    exact(m.actualAcquisitionDelta,0,"no prospective acquisition")
    exact(m.receipt,null,"no prospective acquisition")
    exact(m.accounts.chaining.acquisition,false,"no prospective acquisition")
    exact(m.accounts.chaining.disposition,"prospective","prospective Chaining")
    exact((await continuity()).retained,initial.retained,"prospective leaves earlier Standing")
    const expected=registered.road, current=registered.current
    exact(m.road.index,expected.index,"Road index")
    exact(m.road.bearing,expected.bearing,"Road bearing")
    exact(m.road.unit,expected.unit,"Road measure unit")
    exact(m.road.frame,expected.frame,"Road source frame")
    near(m.road.length,expected.length,"Road length with its index")
    m.road.from.forEach((coordinate,index)=>near(coordinate,expected.from[index],"signed Road world endpoints"))
    m.road.toward.forEach((coordinate,index)=>near(coordinate,expected.toward[index],"signed Road world endpoints"))
    exact(m.road.continuation,null,"R20 refusal")
    exact(m.road.installedDeveloped,null,"installed Road measure remains open")
    exact(m.road.id,m.turn+"/diagonal-B","turn-indexed Road identity")
    assert.notEqual(m.term,m.turn,"witness: differentiated TERM and TURN")
    exact(m.room,current.room,"continued ROOMING")
    near(m.placement.projected,current.projected,"signed Pointer extent")
    near(m.placement.developed,current.developed,"developed material")
    exact(m.pointer.tail,m.placement.tail,"particular Pointer Tail")
    exact(m.placement.path.at(0),m.placement.head,"exact material Head")
    m.placement.path.at(-1).forEach((coordinate,index)=>near(coordinate,m.placement.tail[index],"exact material Tail"))
    exact(m.sixth,single.ninth.sixth,"stable SIXTH")
    exact(m.sixth.center,registered.current.sixthCenter,"retained SIXTH")
    exact(m.seventh.chart.head,m.placement.head,"prospective SEVENTH")
    exact(m.seventh.material,m.material,"prospective SEVENTH material")
    exact(m.accounts.authored.source,m.source,"separate authored source")
    exact(m.accounts.authored.text,current.termText,"separate authored source")
    exact(m.accounts.stringing.appointedComparison,current.lineComparison,"Stringing comparison")
    exact(m.accounts.stringing.gathered,null,"Road residual is not Stringing")
    exact(m.accounts.navigation.materialCharge,null,"NAV has no material charge")
    exact(m.accounts.chaining.reservations.map(slot=>slot.character),current.markOrder,"authored mark order")
    m.accounts.chaining.reservations.forEach((slot,index)=>{
      near(slot.interval[0],current.developed*index/4,"developed reservation")
      near(slot.interval[1],current.developed*(index+1)/4,"developed reservation")
      exact(slot.roadId,m.road.id,"same indexed Road")
      exact(slot.physicalStitching,null,"physical stitching unqualified")
    })
    near(m.accounts.road.occupied,current.developed,"bounded occupation")
    near(m.accounts.road.residual,expected.length-current.developed,"remaining Road")
    exact(m.zeroeth.currentLocalMoment,"FROM WITHIN THIS OUR CURRENT LOCAL MOMENT","current local moment")
    exact(m.zeroeth.regardingRequiresOriginalOccasion,false,"ZEROETH reciprocal availability")
    exact(m.zeroeth.term,m.term,"ZEROETH custody")

    await click(page.locator("#ninth-inspection > summary"))
    await page.waitForFunction(()=>JSON.parse(document.getElementById("eighth-data").textContent).conjoint)
    const before=(await state()).conjoint
    await $("ninth-platform").selectOption("0.05")
    const comparison=await state(), geometry=comparison.conjoint
    near(geometry.platform.slide.amount,.05,"signed platform comparison")
    exact(geometry.platform.original,before.platform.original,"appointed platform reference")
    exact(geometry.platform.support.fitted,false,"only a platform comparison")
    exact(comparison.ninth,m,"Regarding preserves the appointment")
    exact(geometry.measures.centered,[[-1,1],[-1.5,1.5],[-2,2]],"independent centered measures")
    exact(geometry.handoff.fit,null,"unqualified handoff")
    near(geometry.handoff.refusals.pan.margin,current.margin,"retained native Seat Pan")
    exact(geometry.gauge.references.map(item=>item.variance),[-.5,0,.5],"signed Airiness comparison")
    const plotted=await square.evaluate(svg=>({
      camera:JSON.parse(svg.dataset.constitutionalView).camera,
      road:svg.querySelector('[data-ninth-part="diagonal-B"]')?.getAttribute("points"),
      platform:svg.querySelector('[data-ninth-part="platform"]')?.getAttribute("points"),
      fit:svg.querySelector('[data-ninth-part="table-to-tube"]')?.dataset.ninthFit,
      refusedBend:Boolean(svg.querySelector('[data-ninth-part="refused-bend"]')),
      gauge:svg.querySelectorAll("[data-ninth-gauge]").length,
      slots:[...svg.querySelectorAll("[data-ninth-reservation]")].map(path=>path.dataset.ninthMaterial),
      stringing:svg.querySelector("[data-ninth-stringing-source]")?.getAttribute("points")
    }))
    exact(plotted.road,drawPath([m.road.from,m.road.toward],plotted.camera),"signed Road in the Square")
    exact(plotted.platform,drawPath(geometry.platform.path,plotted.camera),"platform in the Square")
    exact(plotted.fit,"unqualified","unqualified handoff")
    exact(plotted.refusedBend,true,"earlier refused bend beside current comparison")
    exact(plotted.gauge,3,"Airiness in the Square")
    exact(plotted.slots,Array(4).fill(m.material),"same material reservations in the Square")
    exact(plotted.stringing,drawPath(m.accounts.stringing.course.points,plotted.camera),"Stringing in the Square")

    if (fault?.narrowPocket) {
      const obstructor="LONG MATERIAL AT THE WORKING TABLE"
      await $("eighth-words").fill(obstructor)
      await press("eighth-confirm")
      await press("eighth-step")
      const refused=await state()
      exact(await $("eighth-reading").textContent(),
        "The interim Tail exceeds the receiving Pocketing limit with its .10 extent reserve.","exact refusal")
      exact(refused.confirmed.words,obstructor,"refusal preserves exact authored source")
      exact(refused.settled,undefined,"refusal cannot secure Standing")
      exact(refused.ninth.actualAcquisitionDelta,0,"refusal cannot acquire")
      exact(errors,[],"serving the actual refusal")
      return
    }

    await press("eighth-confirm")
    const confirmed=await state(), carried=confirmed.transfer
    exact(confirmed.held,null,"confirmation preserves ordinary hold")
    exact(confirmed.settled,undefined,"confirmation stays prospective")
    exact(carried.term,m.term,"same carried TERM")
    exact(carried.road,m.road,"same carried Road")
    exact(carried.placement,m.placement,"same carried material placement")
    exact(carried.fieldside.sourcePaths,confirmed.thing.paths,"exact carried Groundward path")
    exact(carried.fieldside.sourceOrientation,confirmed.thing.orientation,"exact carried orientation")
    exact(carried.fieldside.receivingPocketing,m.pocket,"exact receiving Pocketing")
    const file=page.waitForEvent("download")
    await press("ninth-carry-fieldside")
    const downloaded=await file
    exact(downloaded.suggestedFilename(),"ninth-fieldside-term.json","public carry action")
    exact(JSON.parse(await readFile(await downloaded.path(),"utf8")),carried,"same portable prospect")

    await press("eighth-step")
    const ready=()=>page.waitForFunction(()=>JSON.parse(document.getElementById("eighth-data").textContent).settled?.ninth)
    await ready()
    const first=await state(), record=first.settled.ninth
    exact(record.office,"FIVE · secured computational PRETEND through COB RE-ZIPPERING","exact qualified local Standing")
    exact(record.term,m.term,"secured same TERM")
    exact(record.turn,m.turn,"secured same TURN")
    exact(record.placement,m.placement,"secured material geometry")
    exact(record.sixth,m.sixth,"retained SIXTH")
    exact(record.seventh,m.seventh,"retained prospective SEVENTH")
    exact(record.accounts.chaining.reservations,m.accounts.chaining.reservations,"same resolved Chaining")
    exact(record.accounts.chaining.disposition,"resolved for the same qualified TERM","qualification settles Chaining")
    exact(first.settled.secured.actualAcquisitionDelta,0,"PRETEND has no acquisition")
    exact(first.settled.secured.receipt,null,"PRETEND has no receipt")
    assert.ok(first.reading.FIVE.start && first.reading.FIVE.end,"witness: actual reciprocal FIVE")
    await square.press("ArrowRight")
    if (touch) await page.setViewportSize({width:height,height:width})
    exact((await state()).settled,first.settled,"free Regarding and orientation preserve Standing")
    if (touch) await page.setViewportSize({width,height})

    await press("eighth-rereference")
    await $("eighth-here").fill("At the path")
    await $("eighth-words").fill("R")
    await press("eighth-confirm")
    const nextTerm=await state()
    assert.notEqual(nextTerm.ninth.term,record.term,"witness: distinct next TERM")
    exact(nextTerm.ninth.turn,record.turn,"subsequent TERM on the same TURN")
    exact(nextTerm.ninth.road,record.road,"same indexed and measured Road")
    exact(nextTerm.confirmed.predecessor,{term:record.term,revision:record.revision,turn:record.turn},"earlier authored Standing")
    near(nextTerm.ninth.accounts.chaining.reservations[0].interval[0],record.placement.developed,"retained occupation precedes new reservation")
    await press("eighth-step")
    await ready()
    exact((await state()).settled.ninth.term,nextTerm.ninth.term,"qualified subsequent particular TERM")
    const stood=await continuity()
    exact(stood.retained.map(term=>term.ninth.term),[record.term,nextTerm.ninth.term],"both qualified TERMs retained")
    await $("eighth-history").selectOption(record.term)
    exact((await state()).settled,first.settled,"earlier exact TERM available through current moment")
    await press("eighth-rereference")
    await press("eighth-cancel")
    exact((await continuity()).retained,stood.retained,"cancellation preserves both qualified TERMs")
    exact(errors,[],"serving the actual consumer")
  } finally {
    await context.close()
    if (fault) assert.ok(used,"served dependency was altered")
  }
}

try {
  for (const [width,height,touch] of [[1180,920,false],[390,844,true],[844,390,true]]) {
    await occasion(width,height,touch)
    console.log("Ninth ordinary "+width+"×"+height+" · signed joint geometry, separate accounts, carry and exact reciprocal TERMs passed")
  }
  await occasion(1180,920,false,{file:"model.mjs",from:"limit: address.source.limit, edge: address.edge",
    to:"limit: address.source.limit-4.1, edge: address.edge",narrowPocket:true})
  console.log("Expected Ninth ordinary refusal · exact revised Pocketing reserve with preserved authored prospect")
  for (const fault of faults) {
    await assert.rejects(occasion(1180,920,false,fault),new RegExp("witness: "+fault.witness))
    console.log("Expected Ninth ordinary refusal · "+fault.witness)
  }
} finally {await browser.close()}
