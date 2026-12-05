import assert from "node:assert/strict"
import expected from "../../../../../constitutional-invariants/seventh-embodiment-expectations.json" with {type:"json"}

const {chromium}=await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM})
const url=process.env.STEERING_URL || "http://127.0.0.1:4216/"
const module="seventh-embodiment.mjs"
const substitutions=[
  ["independent hip displacement","hip",module,
    'hips:{left:Lhip,right:Rhip}', 'hips:{left:add(Lhip,[.1,0,0]),right:Rhip}'],
  ["substitute anatomical center for sacral purchase","sacral",module,
    "const sacral=origin.sacral","const sacral=geometry.operating.datum.sacral"],
  ["illumination follows Head","light",module,
    "const illumination=inheritedIllumination(geometry,thing,apertureTurn)",
    "const illumination=inheritedIllumination(geometry,thing,apertureTurn); illumination.origin=add(illumination.origin,[head/100,0,0])"],
  ["extra 45° rotation","bearing",module,
    "const localDirection=[.5,Math.SQRT1_2,.5]","const localDirection=[Math.SQRT1_2,Math.SQRT1_2,0]"],
  ["floating Voicing Boxing source","voice",module,
    "paths:voice.paths,origin:voice.anchor","paths:voice.paths,origin:[0,0,0]"],
  ["Machine-supplied authored material","material",module,
    "material:term?{source:term.source?.id","material:term?{source:'Machine-supplied'"],
  ["disconnected actual Collar drawing with correct registration","drawing","embodied-drawing.mjs",
    'course(path.points,camera,"seventh-embodied"',
    'course(path.id==="collar-through-cloth"?path.points.map(p=>[p[0]+.2,p[1],p[2]]):path.points,camera,"seventh-embodied"'],
]

const dot=(a,b)=>a.reduce((sum,n,i)=>sum+n*b[i],0)
const sub=(a,b)=>a.map((n,i)=>n-b[i])
const near=(a,b,scope)=>assert.ok(Math.abs(a-b)<1e-8,"witness: "+scope)
const point=(a,b,scope)=>b.forEach((part,i)=>near(a[i],part,scope))
const angle=n=>n*180/Math.PI

function exactPixel(position,camera) {
  const p=sub(position,camera.eye)
  const d=dot(p,camera.forward)
  assert.ok(d>.035,"native line stays in front of the ordinary aperture")
  return [
    300+300*camera.lens*dot(p,camera.right)/(d*camera.aspect),
    300-300*camera.lens*dot(p,camera.up)/d,
  ].map(n=>n.toFixed(2)).join(",")
}

async function visit(width,height,touch,specimen) {
  const context=await browser.newContext({viewport:{width,height},hasTouch:touch,isMobile:touch,reducedMotion:"reduce"})
  let substituted=false
  try {
    const page=await context.newPage()
    const errors=[]
    page.on("pageerror",error=>errors.push(error.message))
    const $=id=>page.locator("#"+id)
    const press=node=>touch?node.tap():node.click()
    const read=async id=>JSON.parse(await $(id).textContent())
    const seven=async()=>{
      await page.waitForFunction(()=>document.getElementById("seventh-embodiment-data").textContent.length>10,null,{timeout:6000})
      return read("seventh-embodiment-data")
    }
    const continuity=()=>read("continuity-data")
    const square=$("geometry")
    async function pathPoints(id) {
      return square.locator('[data-seventh-embodiment="'+id+'"]').getAttribute("points",{timeout:3500})
    }
    async function verifyDrawing(record,id) {
      const {camera}=JSON.parse(await square.getAttribute("data-constitutional-view"))
      const registered=record.paths.find(path=>path.id===id)
      assert.ok(registered,"source-addressed path "+id)
      const drawn=await pathPoints(id)
      const wanted=registered.points.map(p=>exactPixel(p,camera)).join(" ")
      assert.equal(drawn,wanted,"witness: drawing "+id)
      for (const pair of drawn.split(" ")) {
        for (const coord of pair.split(",").map(Number))
          assert.ok(coord>0&&coord<600,"witness: original aperture contains "+id+" at "+drawn)
      }
      return drawn
    }
    if (specimen) {
      const [,name,file,from,to]=specimen
      await page.route("**/"+file,async route=>{
        const response=await route.fetch()
        const source=await response.text()
        assert.equal(source.split(from).length,2,"exact mutation site · "+name)
        substituted=true
        await route.fulfill({response,body:source.replace(from,to)})
      })
    }
    await page.goto(url)
    await $("embodied-next").waitFor()
    for (const key of ["Enter","ArrowDown","Enter"]) await $("embodied-next").press(key)
    for (let i=0;i<6;i++) await press($("embodied-next"))
    assert.equal(await square.getAttribute("data-embodied-phase"),"table")
    const referenceBefore=await continuity()
    const cameraBefore=await square.getAttribute("data-constitutional-view")
    await press($("seventh-embodiment").locator("summary"))
    const rest=await seven()
    point(rest.body.sacral,expected.sacral,"sacral")
    point(rest.body.hips.left,expected.leftHip,"hip")
    point(rest.body.hips.right,expected.rightHip,"hip")
    point(rest.body.head.eye,[3,1.63,-3],"Eye")
    point(rest.reach.voice.origin,expected.voicingOrigin,"voice")
    point(rest.reach.pointing.toward,expected.pointingToward,"pointing")
    point(rest.reach.floor.origin,expected.galleryFloor,"Floor")
    point(rest.reach.door.origin,expected.registeredDoorPlane,"Door")
    near(rest.reach.bodilyReach.heldNeedle.outer_reach,.583,"finite modeled bodily reach")
    near(rest.bridgeTube.gap,2.2597566240637503,"retained Bridge comparison")
    near(rest.bridgeTube.nativeRefusal.margin,-.15,"native refusal")
    assert.equal(rest.bridgeTube.directCoMating,false)
    const [x,y,z]=rest.illumination.localDirection
    near(angle(Math.atan2(x,z)),expected.inheritedIlluminationAzimuth,"bearing")
    near(angle(Math.atan2(y,Math.hypot(x,z))),expected.inauguralIlluminationElevation,"bearing")
    const hipAtRest=await verifyDrawing(rest,"hip-bar")
    const collarAtRest=await verifyDrawing(rest,"collar-through-cloth")
    const lightAtRest=await verifyDrawing(rest,"aperture-relative-illumination")
    const headAtRest=await verifyDrawing(rest,"head-bar")
    await verifyDrawing(rest,"voicing-boxing")
    await verifyDrawing(rest,"here-side-pointing")
    await verifyDrawing(rest,"here-reference-square")
    await verifyDrawing(rest,"next-reference-square")
    const apertureAtRest=await verifyDrawing(rest,"inherited-aperture")
    assert.equal(collarAtRest.split(" ")[0],(await pathPoints("sacral-purchase")).split(" ")[0],"one originating purchase in actual canvas")
    await $("seventh-embodiment-head").selectOption("15")
    const head=await seven()
    assert.deepEqual(head.body.hips,rest.body.hips)
    assert.deepEqual(head.body.sacral,rest.body.sacral)
    assert.notDeepEqual(head.body.regarding,rest.body.regarding)
    assert.deepEqual(head.illumination,rest.illumination,"witness: light")
    assert.equal(await pathPoints("aperture-relative-illumination"),lightAtRest)
    assert.equal(await pathPoints("hip-bar"),hipAtRest)
    assert.notEqual(await pathPoints("head-bar"),headAtRest)
    await $("seventh-embodiment-hip").selectOption("10")
    await $("seventh-embodiment-head").selectOption("-15")
    const turned=await seven()
    point(turned.body.hipInSacralChart,expected.hipInSacralChart,"conjoint readback")
    assert.notEqual(await pathPoints("hip-bar"),hipAtRest)
    assert.equal(await pathPoints("collar-through-cloth"),collarAtRest)
    await $("seventh-embodiment-aperture").selectOption("12")
    const inherited=await seven()
    point(inherited.illumination.aperture.origin,expected.twelveDegreeApertureOrigin,"source aperture")
    point(inherited.illumination.localPosition,rest.illumination.localPosition,"relative position")
    point(inherited.illumination.reciprocalOrigin,rest.illumination.origin,"exact inverse")
    assert.notEqual(await verifyDrawing(inherited,"aperture-relative-illumination"),lightAtRest)
    assert.notEqual(await verifyDrawing(inherited,"inherited-aperture"),apertureAtRest)
    assert.deepEqual(await continuity(),referenceBefore,"Regarding preserves the appointed Standing")
    await press($("seventh-embodiment").locator("summary"))
    await page.waitForFunction(()=>document.getElementById("seventh-embodiment-data").textContent==="")
    assert.equal(await square.getAttribute("data-constitutional-view"),cameraBefore,"the earlier Regarding resumes on closure")
    await $("embodied-author").fill("ROOM")
    const authored=await continuity()
    await press($("seal-particular-term"))
    await page.waitForFunction(()=>JSON.parse(document.getElementById("continuity-data").textContent).retained.length===1)
    const retained=await continuity()
    assert.equal(retained.retained[0].material,authored.heldMaterial.material)
    await press($("seventh-embodiment").locator("summary"))
    const retainedStanding=await seven()
    assert.equal(retainedStanding.reach.material.source,retained.retained[0].source.id,"witness: material")
    assert.deepEqual(retainedStanding.collar.retained.placement,retained.retained[0].secured.placement)
    assert.equal(retainedStanding.reach.material.projectedChord,retained.retained[0].secured.placement.chart.length)
    assert.equal(retainedStanding.reach.material.developed,retained.retained[0].secured.placement.chart.developed)
    assert.ok(Number.isFinite(retainedStanding.collar.retained.signedPurchase?.transfer?.particularPurchase),"source-addressed signed retained Collar purchase")
    await $("seventh-embodiment-head").selectOption("-15")
    const after=await seven()
    assert.deepEqual(after.collar.retained,retainedStanding.collar.retained)
    assert.deepEqual(await continuity(),retained)
    assert.deepEqual(errors,[])
  } finally {
    await context.close()
    if (specimen) assert.ok(substituted,"altered consumer actually ran · "+specimen[0])
  }
}

try {
  for (const [width,height,touch] of [[1180,920,false],[390,844,true],[844,390,true]]) {
    await visit(width,height,touch)
    console.log(`Seventh ordinary embodied ${width}×${height} · source-bound geometry, light, reach and retained material passed.`)
  }
  for (const specimen of substitutions) {
    await assert.rejects(visit(1180,920,false,specimen),new RegExp("witness: "+specimen[1]),specimen[0])
    console.log("Expected Seventh served embodied refusal · "+specimen[0])
  }
} finally {
  await browser.close()
}
