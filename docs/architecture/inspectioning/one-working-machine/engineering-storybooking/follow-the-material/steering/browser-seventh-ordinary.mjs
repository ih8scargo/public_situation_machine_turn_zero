import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {readFileSync} from "node:fs"
import expectations from "../../../../../constitutional-invariants/seventh-ordinary-expectations.json" with {type:"json"}

const root=new URL("../../../../../../../",import.meta.url)
const evidence=Object.fromEntries(Object.entries(expectations.sourceSHA256).map(([path,digest])=>{
  const bytes=readFileSync(new URL(path,root))
  assert.equal(createHash("sha256").update(bytes).digest("hex"),digest,"immutable expectation source "+path)
  return [path.split("/").at(-1),JSON.parse(bytes)]
}))
const {eighth,glass,letter}=expectations
const table=evidence["composition.json"].things.find(thing=>thing.id==="table")
const sourceFooting=evidence["operating-witness.json"].assembly.footings[0]
const sourceRibbon=evidence["operating-witness.json"].assembly.ribbon[sourceFooting.station]
const sourceMarking=evidence["motor-witness.json"].composition.tube.marking
const {chromium}=await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM})
const url=process.env.STEERING_URL || "http://127.0.0.1:4282/"
const mutations=[
  {name:"EIGHTH omitted",check:"eighth-office",file:"seventh-regarding.mjs",
    from:"ordered:reciprocal ? [...intermediates].reverse() : intermediates",
    to:"ordered:intermediates.filter(office=>!office.startsWith(eighthOffice))"},
  {name:"unrelated Thing source supplied",check:"source",file:"seventh-regarding.mjs",
    from:"source:table.source,point:table.center","to":"source:\"illustration.svg\",point:table.center"},
  {name:"separate illustrative Flat drawing supplied",check:"flat",file:"embodied-drawing.mjs",
    from:'course(path,camera,"seventh-source",false,{"data-seventh-flat"',
    to:'course(path.map(([x,y,z])=>[x+.3,y,z]),camera,"seventh-source",false,{"data-seventh-flat"'},
  {name:"unqualified new Standing follows Pointing",check:"no-acquisition",file:"seventh-regarding.mjs",
    from:"subject, flat:{source:subject.source,revision:subject.revision,world,basis,coordinates:flat},\n    ...unchanged",
    to:"subject, flat:{source:subject.source,revision:subject.revision,world,basis,coordinates:flat},\n    actualAcquisitionDelta:1, receipt:null"},
  {name:"substituted authored letter source",check:"letter-source",file:"seventh-regarding.mjs",
    from:"revision:term.revision,source:projection.source,scope:",
    to:'revision:term.revision,source:"unrelated authored material",scope:'},
  {name:"retained DEFORMATIONING reset at AT REST",check:"retention",file:"seventh-regarding.mjs",
    from:"retained:term.secured?.placement ?? null",to:"retained:term.secured ? origin.standing : null"},
  {name:"unqualified Glass reference",check:"glass-reference",file:"seventh-regarding.mjs",
    from:'id:"atlas:medium-shoe"',to:'id:"unregistered:arbitrary-shoe"'},
  {name:"lost Shoe revision after reciprocal Regarding",check:"glass-reciprocal",file:"seventh-regarding.mjs",
    from:"const [reference,subject]=reversed ? [shoe,footing] : [footing,shoe]",
    to:"const [reference,subject]=reversed ? [{...shoe,revision:null},footing] : [footing,shoe]"},
  {name:"Glass Regarding mutates material",check:"glass-custody",file:"embodied-controls.mjs",
    from:'$("seventh-glass-reciprocal").onclick=()=>{glassReciprocal=!glassReciprocal;repaintRegarding()}',
    to:'$("seventh-glass-reciprocal").onclick=()=>{glassReciprocal=!glassReciprocal;const state=read();apply({...state,cob:{...state.cob,id:"replaced material COB"}});repaintRegarding()}'},
]
const add=(a,b)=>a.map((value,index)=>value+b[index])
const delta=(a,b)=>a.map((value,index)=>value-b[index])
const scale=(a,n)=>a.map(value=>value*n)
const dot=(a,b)=>a.reduce((total,value,index)=>total+value*b[index],0)
const near=(a,b,message)=>assert.ok(a.length===b.length && a.every((n,i)=>Math.abs(n-b[i])<1e-9),message)
const equalPath=(actual,expected,message)=>{
  assert.equal(actual.length,expected.length,message)
  actual.forEach((point,index)=>near(point,expected[index],message))
}
const tablePoint=(point)=>{
  const [x,y,z]=delta(point,eighth.table.nativeDatum)
  const [u,,v]=eighth.table.doorForward
  return add(eighth.table.doorToward,[-v*x-u*z,y,u*x-v*z])
}
const expectedRing=table.paths[0].map(tablePoint)
const screen=(point,camera)=>{
  const measured=delta(point,camera.eye),depth=dot(measured,camera.forward)
  return [300+300*camera.lens*dot(measured,camera.right)/(depth*camera.aspect),
    300-300*camera.lens*dot(measured,camera.up)/depth]
}

async function visit(width,height,touch,mutation=null) {
  const context=await browser.newContext({viewport:{width,height},isMobile:touch,hasTouch:touch,reducedMotion:"reduce"})
  let interpreted=false
  try {
    const page=await context.newPage()
    const errors=[]
    page.on("pageerror",error=>errors.push(error.message))
    const $=id=>page.locator("#"+id)
    const gesture=element=>touch ? element.tap() : element.click()
    const read=async id=>JSON.parse(await $(id).textContent())
    const square=$("geometry")
    const pick=async id=>{
      const target=square.locator("[data-seventh-purchase="+JSON.stringify(id)+"]")
      await square.scrollIntoViewIfNeeded()
      await target.waitFor({timeout:5000})
      const point=await target.boundingBox()
      const x=point.x+point.width/2, y=point.y+point.height/2
      if (touch) await page.touchscreen.tap(x,y)
      else await page.mouse.click(x,y)
      await page.waitForFunction(id=>JSON.parse(document.querySelector("#seventh-regarding-data").textContent).encounter?.subject.id===id,id)
      return Number(await target.getAttribute("data-seventh-purchase-address"))
    }
    const seal=async ()=>{
      await gesture($("seal-particular-term"))
      await page.waitForFunction(()=>JSON.parse(document.querySelector("#continuity-data").textContent).retained.length===1)
    }
    if(mutation) {
      await page.route("**/"+mutation.file,async route=>{
        const response=await route.fetch(),text=await response.text()
        assert.ok(text.includes(mutation.from),"located actual consumer mutation")
        interpreted=true
        await route.fulfill({response,body:text.replace(mutation.from,mutation.to)})
      })
    }
    await page.goto(url)
    await $("embodied-next").waitFor()
    for (const key of ["Enter","ArrowDown","Enter"]) await $("embodied-next").press(key)
    for (let i=0;i<6;i++) await gesture($("embodied-next"))
    await page.waitForFunction(()=>document.querySelector("#geometry").dataset.embodiedPhase==="table")
    const initial=await read("continuity-data")
    await gesture($("seventh-regarding").locator("summary"))
    const address=await pick(eighth.table.id)
    const {encounter:first}=await read("seventh-regarding-data")
    const prefix="witness: "
    assert.equal(first.office,eighth.office,prefix+"eighth-office")
    assert.ok(first.ordered.includes(eighth.office),prefix+"eighth-office")
    assert.equal(first.subject.revision,eighth.table.revision,prefix+"source")
    assert.equal(first.subject.source,eighth.table.source,prefix+"source")
    assert.equal(first.flat.source,first.subject.source,prefix+"source")
    assert.equal(first.flat.revision,first.subject.revision,prefix+"source")
    assert.equal(first.cob,eighth.cob)
    assert.equal(first.inscription,eighth.inscription)
    assert.equal(first.pointing.id,eighth.pointing)
    near(first.pointing.embodiedFrom,eighth.sacral,prefix+"source")
    near(first.pointing.particularToward,expectedRing[address],prefix+"source")
    near(first.subject.point,tablePoint(eighth.table.nativeCenter),prefix+"source")
    assert.equal(first.relation,eighth.directions[0])
    assert.equal(first.antecedent,eighth.from[0])
    equalPath(first.flat.world[0],expectedRing,prefix+"source")
    assert.equal(first.flat.world[0].length,eighth.table.pointCount)
    const viewport=JSON.parse(await square.getAttribute("data-constitutional-view"))
    const actual=(await square.locator("[data-seventh-flat]").getAttribute("points"))
      .split(" ").map(point=>point.split(",").map(Number))
    assert.equal(actual.length,expectedRing.length,prefix+"flat")
    expectedRing.forEach((point,index)=>assert.ok(screen(point,viewport.camera).every((n,axis)=>
      Math.abs(n-actual[index][axis])<=.00501),prefix+"flat"))
    assert.equal(first.actualAcquisitionDelta,0,prefix+"no-acquisition")
    assert.equal(first.receipt,null,prefix+"no-acquisition")
    await gesture($("seventh-eighth-reciprocal"))
    const {encounter:reciprocal}=await read("seventh-regarding-data")
    assert.equal(reciprocal.relation,eighth.directions[1])
    assert.equal(reciprocal.antecedent,eighth.from[1])
    assert.deepEqual(reciprocal.subject,first.subject)
    assert.deepEqual(reciprocal.ordered,[...first.ordered].reverse())
    assert.deepEqual(reciprocal.pointing,first.pointing)
    assert.deepEqual(reciprocal.flat.world[0],[...first.flat.world[0]].reverse())
    assert.deepEqual(await read("continuity-data"),initial,prefix+"no-acquisition")

    await $("embodied-author").fill("ROOM")
    await gesture($("seventh-letter").locator("summary"))
    await page.waitForFunction(()=>Boolean(document.getElementById("seventh-letter-data").textContent))
    const staged=await read("seventh-letter-data")
    const held=await read("continuity-data")
    assert.equal(staged.native.id,letter.native)
    assert.equal(staged.native.reservation,letter.reservation)
    assert.equal(staged.native.marking,letter.marking)
    assert.equal(staged.native.sourceHash,letter.sourceHash)
    assert.equal(staged.native.source,letter.source)
    assert.deepEqual(staged.native.allocation.measure,letter.allocation)
    assert.deepEqual(staged.native.inscription,letter.inscription)
    assert.deepEqual(staged.native.allocations,letter.allocations)
    assert.deepEqual(staged.native.return.map(record=>record.id),letter.return)
    assert.deepEqual(staged.native.nativeToes,[sourceMarking.leading,sourceMarking.trailing])
    assert.deepEqual(staged.native.carriage,{points:sourceMarking.upperLoop,stitch:false})
    assert.deepEqual(staged.atRest.center,letter.retainedLanding)
    assert.equal(staged.authored.source,held.projection.source,prefix+"letter-source")
    assert.equal(staged.authored.material,held.projection.material)
    assert.equal(staged.authored.revision,held.projection.revision)
    assert.deepEqual(staged.authored.roles.pointing.addresses,letter.toeAddressesForRoom)
    assert.deepEqual(staged.authored.slots,staged.authored.forward)
    assert.equal(staged.authored.roles.stitching.physical,null)
    assert.equal(await square.locator("[data-seventh-letter]").getAttribute("data-seventh-letter-stage"),"SEVENTH")
    await gesture($("qualify-local-footing"))
    await seal()
    const secured=await read("seventh-letter-data")
    const retained=await read("continuity-data")
    assert.deepEqual(secured.authored.retained,retained.retained[0].secured.placement,prefix+"retention")
    assert.deepEqual(secured.atRest,staged.atRest,prefix+"retention")
    assert.deepEqual(secured.authored.forward,staged.authored.forward,prefix+"retention")
    assert.deepEqual(secured.authored.path,staged.authored.path,prefix+"retention")
    assert.deepEqual(secured.authored.reciprocal,[...staged.authored.forward].reverse())
    assert.equal(secured.authored.turn,retained.retained[0].secured.turn)
    assert.equal(await square.locator("[data-seventh-letter]").getAttribute("data-seventh-letter-stage"),"SIXTH")

    await pick(glass.footing)
    const {glass:direct}=await read("seventh-regarding-data")
    assert.equal(direct.reference.id,glass.footing,prefix+"glass-reference")
    assert.equal(direct.reference.section,glass.section,prefix+"glass-reference")
    assert.equal(direct.subject.id,glass.shoe,prefix+"glass-reference")
    assert.equal(direct.subject.source,glass.shoeSource,prefix+"glass-reference")
    assert.equal(direct.subject.revision,glass.shoeRevision,prefix+"glass-reference")
    assert.equal(direct.subject.width,glass.shoeWidth,prefix+"glass-reference")
    assert.deepEqual(direct.reference.paths,[sourceFooting.platform,sourceRibbon.vertices])
    near(direct.reference.point,glass.footingPoint,prefix+"glass-reference")
    near(direct.subject.point,glass.ribbonCenter,prefix+"glass-reference")
    const expectedShoe=[-.05,.05].map(offset=>add(sourceRibbon.point,scale(sourceRibbon.width,offset)))
    equalPath(direct.subject.paths[0],expectedShoe,prefix+"glass-reference")
    await gesture($("seventh-glass-reciprocal"))
    const {glass:reversed}=await read("seventh-regarding-data")
    assert.deepEqual(reversed.subject,direct.reference,prefix+"glass-reciprocal")
    assert.deepEqual(reversed.reference,direct.subject,prefix+"glass-reciprocal")
    assert.deepEqual(await read("continuity-data"),retained,prefix+"glass-custody")
    await gesture($("seventh-glass-prospective"))
    const {glass:prospective}=await read("seventh-regarding-data")
    assert.deepEqual(prospective.subject,direct.reference,prefix+"glass-custody")
    assert.deepEqual(prospective.reference,direct.subject,prefix+"glass-custody")
    assert.equal(prospective.actualAcquisitionDelta,0,prefix+"no-acquisition")
    assert.equal(prospective.receipt,null,prefix+"no-acquisition")
    assert.equal(prospective.occupiedFit,null)
    assert.equal(prospective.prospective.offset,glass.offset)
    equalPath(prospective.prospective.paths[0],expectedShoe.map(point=>add(point,scale(sourceRibbon.width,glass.offset))),prefix+"glass-reciprocal")
    assert.equal(await square.locator("[data-seventh-prospective]").count(),1)
    await page.setViewportSize({width:height,height:width})
    assert.deepEqual((await read("seventh-regarding-data")).glass,prospective)
    assert.deepEqual(await read("continuity-data"),retained,prefix+"glass-custody")

    await gesture($("embodied-next"))
    await $("mobile-text").fill("SEAM")
    const further=await read("continuity-data")
    assert.deepEqual(further.retained[0],retained.retained[0],prefix+"retention")
    assert.notEqual(further.turn,secured.authored.turn)
    await $("retained-term").selectOption(retained.retained[0].id)
    const conjunction=await read("seventh-letter-data")
    assert.deepEqual(conjunction.atRest,staged.atRest,prefix+"retention")
    assert.deepEqual(conjunction.earlier,secured.authored,prefix+"retention")
    assert.equal((await read("continuity-data")).heldMaterial.text,"SEAM")
    assert.equal(await square.locator("[data-seventh-letter]").getAttribute("data-seventh-letter-source"),held.projection.source)
    assert.deepEqual(errors,[])
  } finally {
    await context.close()
    if (mutation) assert.ok(interpreted,"served actual consumer mutation "+mutation.name)
  }
}

try {
  for (const [width,height,touch] of [[1180,920,false],[390,844,true],[844,390,true]]) {
    await visit(width,height,touch)
    console.log("Seventh ordinary "+width+"×"+height+" · exact EIGHTH Pointing, reciprocal Glass and same-letter retention passed.")
  }
  for (const mutation of mutations) {
    await assert.rejects(visit(1180,920,false,mutation),new RegExp("witness: "+mutation.check),mutation.name)
    console.log("Expected actual Seventh refusal · "+mutation.name)
  }
} finally { await browser.close() }
