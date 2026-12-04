import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {readFileSync} from "node:fs"
import expectations from "../../../../../constitutional-invariants/eighth-glass-expectations.json" with {type:"json"}

const root = new URL("../../../../../../../",import.meta.url)
const evidence = Object.fromEntries(Object.entries(expectations.sourceSHA256).map(([path,expected])=>{
  const bytes=readFileSync(new URL(path,root))
  assert.equal(createHash("sha256").update(bytes).digest("hex"),expected,"retained source bytes for "+path)
  return [path.split("/").at(-1),JSON.parse(bytes)]
}))
const {footing,varied} = expectations
const measurements = evidence["measurements.json"]
assert.equal(measurements.baseline,varied.revision)
assert.equal(measurements.shoeTrial.widths[1],varied.width)
assert.equal(measurements.reinspection.shoes[1].turnOffsets[1],varied.offset)
const native = evidence["operating-witness.json"].assembly
const stock = native.footings.find(({station})=>station===footing.station)
const section = native.ribbon[footing.station]
assert.equal(stock.section,footing.section)
assert.equal(section.id,footing.section)
const station = offset=>section.point.map((value,axis)=>value+offset*section.width[axis])
const limits = [-varied.width/2,varied.width/2]
const originalShoe = limits.map(station)
const displacedShoe = limits.map(limit=>station(limit+varied.offset))
const dot = (a,b)=>a.reduce((sum,value,axis)=>sum+value*b[axis],0)
const inScreen = (point,camera)=>{
  const displacement=point.map((value,axis)=>value-camera.eye[axis])
  const depth=dot(displacement,camera.forward)
  return [300+300*camera.lens*dot(displacement,camera.right)/(depth*camera.aspect),
    300-300*camera.lens*dot(displacement,camera.up)/depth]
}
const samePoints = (actual,expected,tolerance,message)=>{
  assert.equal(actual.length,expected.length,message)
  expected.forEach((point,i)=>{
    assert.equal(actual[i].length,point.length,message)
    point.forEach((value,axis)=>assert.ok(Math.abs(actual[i][axis]-value)<=tolerance,message))
  })
}

const violations = [
  {name:"Footing provenance assigned to unchanged displaced Shoe",witness:"varied attribution",file:"seventh-regarding.mjs",
    original:"source:shoe.source,revision:shoe.revision,",
    altered:"source:subject.source,revision:subject.revision,"},
  {name:"SVG painter attributes unchanged displaced Shoe to Footing",witness:"painted attribution",file:"embodied-drawing.mjs",
    original:'"data-seventh-variation-source":glass.prospective.source,',
    altered:'"data-seventh-variation-source":glass.subject.source,'},
  {name:"unshifted Shoe painted with correct attribution",witness:"painted geometry",file:"embodied-drawing.mjs",
    original:'course(path,camera,"seventh-prospective",false,{',
    altered:'course(path.map(point=>point.map((value,axis)=>value-glass.prospective.offset*glass.reference.frame[0][axis])),camera,"seventh-prospective",false,{'},
]
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM})
const url = process.env.STEERING_URL || "http://127.0.0.1:4283/"

async function visit([width,height,touch],violation) {
  const context=await browser.newContext({viewport:{width,height},isMobile:touch,hasTouch:touch,reducedMotion:"reduce"})
  let served=false
  try {
    const page=await context.newPage()
    page.setDefaultTimeout(12000)
    const errors=[]
    page.on("pageerror",error=>errors.push(error.message))
    if (violation) await page.route("**/"+violation.file,async route=>{
      const response=await route.fetch()
      const text=await response.text()
      assert.ok(text.includes(violation.original),"locate actual altered consumer")
      served=true
      await route.fulfill({response,body:text.replace(violation.original,violation.altered)})
    })
    const $=id=>page.locator("#"+id)
    const act=element=>touch ? element.tap() : element.click()
    const read=async id=>JSON.parse(await $(id).textContent())
    const square=$("geometry")

    await page.goto(url)
    await $("embodied-next").waitFor()
    for (const key of ["Enter","ArrowDown","Enter"]) await $("embodied-next").press(key)
    for (let step=0;step<6;step++) await act($("embodied-next"))
    await page.waitForFunction(()=>document.querySelector("#geometry").dataset.embodiedPhase==="table")
    await $("embodied-author").fill("ROOM")
    await act($("qualify-local-footing"))
    await act($("seal-particular-term"))
    await page.waitForFunction(()=>JSON.parse(document.querySelector("#continuity-data").textContent).retained.length===1)
    const retained=await read("continuity-data")
    const term=retained.retained[0]
    assert.equal(retained.groundward,"rooming:pretend/01")
    assert.equal(retained.towardFolder,"rooming:pretend/01/toward-standing")
    assert.equal(retained.pocketFile,"rooming:pretend/01/pocketing/01/file-file")
    assert.equal(term.source.id,"rooming:pretend/01/pocketing/01/term/1/authored-string")
    assert.deepEqual(term.revisions,[{revision:1,text:"ROOM"}])

    await act($("seventh-regarding").locator("summary"))
    const purchase=square.locator("[data-seventh-purchase="+JSON.stringify(footing.id)+"]")
    await square.scrollIntoViewIfNeeded()
    await purchase.waitFor()
    await act(purchase)
    await page.waitForFunction(()=>Boolean(JSON.parse(document.querySelector("#seventh-regarding-data").textContent).glass))

    const original=(await read("seventh-regarding-data")).glass
    const originalFooting=original.reference
    const originalVaried=original.subject
    assert.equal(original.prospective,null)
    assert.equal(originalFooting.id,footing.id)
    assert.equal(originalFooting.source,footing.source)
    assert.equal(originalFooting.section,footing.section)
    assert.equal(originalFooting.revision,term.revision)
    assert.deepEqual(originalFooting.paths,[stock.platform,section.vertices])
    for (const key of ["id","name","source","revision","width"])
      assert.equal(originalVaried[key],varied[key])
    samePoints(originalVaried.paths[0],originalShoe,1e-9,"canonical unshifted Shoe")

    await act($("seventh-glass-prospective"))
    for (const [reference,subject] of [[originalFooting,originalVaried],[originalVaried,originalFooting]]) {
      if (reference===originalVaried) await act($("seventh-glass-reciprocal"))
      const {glass}=await read("seventh-regarding-data")
      assert.deepEqual(glass.reference,reference,"witness: reference")
      assert.deepEqual(glass.subject,subject,"witness: subject")
      for (const key of ["id","name","source","revision","offset"])
        assert.equal(glass.prospective[key],varied[key],"witness: varied attribution "+key)
      assert.equal(glass.prospective.support,footing.section)
      assert.equal(glass.prospective.paths.length,1)
      samePoints(glass.prospective.paths[0],displacedShoe,1e-9,"witness: displaced Shoe source geometry")

      const paint=square.locator("[data-seventh-prospective]")
      assert.equal(await paint.count(),1,"witness: actual mark")
      assert.equal(await paint.getAttribute("data-seventh-prospective"),footing.section,"witness: actual native section")
      for (const [key,value] of Object.entries({variation:varied.id,"variation-source":varied.source,
        "variation-revision":varied.revision,"variation-reference":reference.id,"variation-subject":subject.id}))
        assert.equal(await paint.getAttribute("data-seventh-"+key),value,"witness: painted attribution "+key)
      const {camera}=JSON.parse(await square.getAttribute("data-constitutional-view"))
      const points=(await paint.getAttribute("points")).split(" ").map(point=>point.split(",").map(Number))
      samePoints(points,displacedShoe.map(point=>inScreen(point,camera)),.00501,"witness: painted geometry")
      assert.ok((await $("seventh-glass-reading").textContent()).includes(
        "Regard "+subject.name+" THROUGH "+reference.name+" · "+footing.section+" · PRETEND Medium Shoe offset"),
        "witness: ordinary readback")
      assert.equal(glass.occupiedFit,null)
      assert.equal(glass.actualAcquisitionDelta,0)
      assert.equal(glass.receipt,null)
      assert.deepEqual(await read("continuity-data"),retained,"witness: retained material, Footing and TURN")
    }

    if (touch) await act($("seventh-glass-prospective"))
    else await $("seventh-glass-prospective").press("Space")
    assert.equal(await square.locator("[data-seventh-prospective]").count(),0)
    assert.equal((await read("seventh-regarding-data")).glass.prospective,null)
    assert.deepEqual(await read("continuity-data"),retained)
    assert.deepEqual(errors,[])
  } finally {
    await context.close()
    if (violation) assert.ok(served,"served altered "+violation.name)
  }
}

try {
  const views=[[1180,920,false],[390,844,true],[844,390,true]]
  for (const view of views) {
    await visit(view)
    console.log("Eighth Glass "+view[0]+"×"+view[1]+" · actual reciprocal attribution and displaced Shoe geometry passed.")
  }
  for (const violation of violations) {
    await assert.rejects(visit(views[0],violation),new RegExp("witness: "+violation.witness),violation.name)
    console.log("Expected Eighth Glass refusal · "+violation.name)
  }
} finally {
  await browser.close()
}
