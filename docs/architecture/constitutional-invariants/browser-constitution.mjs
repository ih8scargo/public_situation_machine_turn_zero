import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"

const {chromium}=await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM})
const home=process.env.STEERING_URL
assert.match(home,/^http:\/\/127\.0\.0\.1:\d+\/$/)
const src = new URL("../inspectioning/one-working-machine/engineering-storybooking/follow-the-material/steering/embodied-drawing.mjs",import.meta.url)
const original=await readFile(src,"utf8")
const data=async page=>({
  ...JSON.parse(await page.locator("#embodied-readback").textContent()),
  consumer:JSON.parse(await page.locator("#geometry").getAttribute("data-constitutional-view"))
})
const officeIs=(page,role)=>page.waitForFunction(value=>
  JSON.parse(document.querySelector("#geometry").dataset.constitutionalView).office.cameraRole===value,role)
const dot=(a,b)=>a.reduce((sum,value,i)=>sum+value*b[i],0)
function pixel(point,camera) {
  const offset=point.map((p,i)=>p-camera.eye[i])
  const depth=dot(offset,camera.forward)
  return [300+300*dot(offset,camera.right)*camera.lens/(depth*camera.aspect),
    300-300*dot(offset,camera.up)*camera.lens/depth]
}
async function pull(page) {
  const tab=page.locator("[data-hollow-square]")
  await tab.waitFor()
  for(const key of ["Enter","ArrowDown","Enter"]) await page.locator("#embodied-next").press(key)
}
async function towardTable(page, count=6) {
  for(let i=0;i<count;i++) await page.locator("#embodied-next").click()
}
async function measuredCircle(page) {
  const {consumer}=await data(page)
  const paths=await page.locator("polyline[data-appointed-landinging]").evaluateAll(elements=>
    elements.map(shape=>shape.getAttribute("points").trim().split(/\s+/).map(pair=>pair.split(",").map(Number))))
  assert.equal(paths.length,8,"CI-001 · ordinary renderer omitted an appointed sector")
  for(const [i,path] of paths.entries()) {
    assert.equal(path.length,5)
    for(const [j,coordinate] of path.entries()) {
      const angle=(i+j/4)*Math.PI/4
      const expected=pixel([3+4*Math.cos(angle),0,-3-4*Math.sin(angle)],consumer.camera)
      assert.ok(coordinate.every((value,axis)=>Math.abs(value-expected[axis])<.012),
        "CI-001 · ordinary SVG vertices must render appointed radius 4 from the registered Groundward comparison")
    }
  }
}
async function intact(width,touch) {
  const context=await browser.newContext({viewport:{width,height:touch?844:920},hasTouch:touch,isMobile:touch})
  try {
    const page=await context.newPage()
    const errors=[]
    page.on("pageerror",error=>errors.push(error.message))
    await page.goto(home)
    await pull(page)
    await measuredCircle(page)
    const exterior=await data(page)
    assert.equal(exterior.consumer.office.cameraRole,"section-comparison")
    assert.equal(exterior.consumer.office.ceiling.eye,null)
    assert.deepEqual(exterior.consumer.office.ceiling.orderedReferences,[[8,0],[0,8]])
    await towardTable(page)
    const result=await data(page)
    const {consumer:{office,camera}}=result
    assert.equal(office.cameraRole,"native-table")
    assert.deepEqual(office.nativeEye,[6,6,-2])
    assert.deepEqual(camera.eye,[office.adapter.toward[0],office.adapter.toward[1]+3,office.adapter.toward[2]])
    assert.equal(result.registration.revision,result.material.registration.revision)
    assert.equal(result.registration.zeroeth,result.material.nozzle.pin)
    assert.equal(result.occasions.at(-1).movement,"M06")
    const annulus=await page.locator("[data-working-table]").boundingBox()
    const p=[annulus.x+annulus.width*.24,annulus.y+annulus.height*.53]
    if(touch) await page.touchscreen.tap(...p); else await page.mouse.click(...p)
    await page.locator("#mobile-text").fill("CONSTITUTION")
    const held=await data(page)
    assert.equal(held.material.term.embodiedOrigin.registration.receiverChart,held.material.registration.receiverChart)
    assert.deepEqual(held.material.term.embodiedOrigin.from,held.material.nozzle.from)
    const transfer=held.material.term.originatingImpression.at(-1).collar.transfer
    assert.equal(transfer.reflection.from,"collar")
    assert.equal(transfer.reflection.toward,"cup")
    assert.ok(Number.isFinite(transfer.particularPurchase) && transfer.inverseResidual<1e-8)
    await page.locator("#geometry").press("ArrowRight")
    await officeIs(page,"transient-regarding")
    const moving=await data(page)
    assert.equal(moving.consumer.office.cameraRole,"transient-regarding")
    assert.equal(moving.material.term.revision,held.material.term.revision)
    await page.locator("#geometry").press("Home")
    await officeIs(page,"native-table")
    const returned=await data(page)
    assert.equal(returned.consumer.office.cameraRole,"native-table")
    assert.deepEqual(returned.consumer.camera.eye,camera.eye)
    assert.deepEqual(errors,[])
    console.log("CI ordinary "+width+"px "+(touch?"touch":"pointer")+" · appointed mesh, invariant Camera, actual pick, exact TERM lineage and free Regard Return passed.")
  } finally {await context.close()}
}

async function mutation(id,before,after,trigger,diagnostic) {
  assert.equal(original.split(before).length,2,id)
  const context=await browser.newContext({viewport:{width:1180,height:920}})
  try {
    const page=await context.newPage()
    let intercepted=false
    await page.route("**/embodied-drawing.mjs",route=>{
      intercepted=true
      return route.fulfill({contentType:"text/javascript",body:original.replace(before,after)})
    })
    await page.goto(home)
    if (diagnostic) {
      const refused=page.waitForEvent("pageerror",{timeout:6000})
      await trigger(page)
      assert.match((await refused).message,diagnostic,id)
    } else {
      await trigger(page)
      await assert.rejects(()=>measuredCircle(page),/CI-001 · ordinary SVG vertices/,id)
    }
    assert.ok(intercepted)
    console.log(id+" · expected refusal")
  } finally {await context.close()}
}

try {
  await intact(1180,false)
  await intact(390,true)
  await mutation("CI-001 actual radius-1.5 substitution",
    "const standingForView = origin.standing",
    "const standingForView = {...origin.standing,paths:origin.standing.native.paths}",
    pull,/CI-001.*ordinary renderer.*THIS ONE STANDINGING LANDINGING FROM HERE.*diameter 8 \/ radius 4.*historical.*radius 1.5.*axle foot/)
  await mutation("CI-001 actual post-validation SVG substitution",
    'course(path,camera,"embodied-floor",false,{"data-appointed-landinging":sector})',
    'course(standingForView.native.paths[sector],camera,"embodied-floor",false,{"data-appointed-landinging":sector})',pull)
  await mutation("CI-031 actual ordered address swap",
    "ceiling:origin.references.ceiling",
    "ceiling:{...origin.references.ceiling,orderedReferences:[[0,8],[8,0]]}",pull,/CI-031.*ordinary renderer.*ordered/)
  await mutation("CI-034 actual Table Camera relocation",
    "fixtureCamera(table.camera,aim,1.75)",
    "fixtureCamera(add(table.camera,[0,.5,0]),aim,1.75)",
    async page=>{await pull(page);await towardTable(page)},/CI-034.*ordinary renderer.*relocated/)
  await mutation("CI-004 ordinary picker incompatible chart",
    "return {camera,office,registration,targets:",
    'return {camera,office,registration:{...registration,chart:"foreign chart"},targets:',
    async page=>{
      const tab=await page.locator("[data-hollow-square]").boundingBox()
      await page.mouse.move(tab.x+tab.width/2,tab.y+tab.height/2)
      await page.mouse.down()
    },/CI-004\/005\/006.*ordinary picker.*incompatible chart/)
  assert.equal(await readFile(src,"utf8"),original)
  await intact(1180,false)
} finally {await browser.close()}
