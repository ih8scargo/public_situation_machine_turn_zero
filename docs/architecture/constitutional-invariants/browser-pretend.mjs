import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"
const {chromium}=await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM})
const home=process.env.STEERING_URL
assert.match(home,/^http:\/\/127\.0\.0\.1:\d+\/$/)
const entry=home+"?constitutional-pretend"
const source=new URL("./pretend-registration.mjs",import.meta.url)
const intact=await readFile(source,"utf8")
const data=async page=>JSON.parse(await page.locator("#complete-data").textContent())
const dot=(a,b)=>a.reduce((sum,n,i)=>sum+n*b[i],0)
function pixel(point,camera) {
  const offset=point.map((p,i)=>p-camera.eye[i]), d=dot(offset,camera.forward)
  return [300+300*dot(offset,camera.right)*camera.lens/(d*camera.aspect),
    300-300*dot(offset,camera.up)*camera.lens/d]
}
async function circle(page) {
  const {camera}=await data(page)
  const paths=await page.locator('[data-complete-geometry="AI:landinging"]').evaluateAll(nodes=>
    nodes.map(node=>node.getAttribute("points").split(/\s+/).map(pair=>pair.split(",").map(Number))))
  assert.equal(paths.length,8)
  for(const [i,path] of paths.entries()) {
    assert.equal(path.length,5)
    for(const [j,point] of path.entries()) {
      const angle=(i+j/4)*Math.PI/4
      const expected=pixel([3+4*Math.cos(angle),0,-3-4*Math.sin(angle)],camera)
      assert.ok(point.every((n,k)=>Math.abs(n-expected[k])<.012),"actual SIXTH ring vertices")
    }
  }
}
async function exercise(width,height,touch) {
  const ctx=await browser.newContext({viewport:{width,height},hasTouch:touch,isMobile:touch})
  try {
    const page=await ctx.newPage()
    const errors=[]
    page.on("pageerror",e=>errors.push(e.message))
    await page.goto(entry)
    await page.locator("#complete-inspection").waitFor()
    assert.ok(await page.locator("[data-complete-geometry]").count()>50)
    await circle(page)
    const opening=await data(page)
    assert.equal(opening.witness.revision,"originating-relationings/2")
    assert.deepEqual(opening.fixedTable,[6,6,-2])
    assert.deepEqual(opening.snail.eye,[3,2.4,-1])
    assert.equal(opening.snail.angle,45)
    assert.deepEqual(opening.placement.body.origin,[6,4,-2])
    assert.equal(opening.placement.material.refusal.solid,"cb:seat")
    assert.equal(opening.placement.material.receipt,null)
    assert.equal(await page.locator('[data-complete-articulation="complete-cob"]').count(),4)
    await page.locator("#complete-thing").selectOption("nine:fold")
    assert.equal(await page.locator("#complete-detail").getAttribute("open"),"")
    const fold=page.locator('[data-complete-geometry="nine:fold"]')
    const before=await fold.getAttribute("points")
    await page.locator("#complete-fold").fill("90")
    assert.notEqual(await fold.getAttribute("points"),before)
    await page.locator("#complete-fold").fill("0")
    assert.equal(await fold.getAttribute("points"),before)
    await page.locator("#complete-dismiss").click()
    assert.equal(await page.locator("#complete-detail").getAttribute("open"),null)
    assert.equal(await page.locator("[data-purchase]").count(),0)
    assert.equal((await data(page)).selected,"nine:fold")
    await page.locator("#complete-thing").selectOption("cage-bore")
    assert.equal(await page.locator("#complete-detail").getAttribute("open"),"")
    await page.locator("#complete-placement").selectOption("segmentationing")
    const placed=await data(page)
    assert.deepEqual(placed.placement.body.origin,[3,1.63,-2.62])
    assert.deepEqual(placed.placement.regarding.snail.eye,[3,2.4,-1])
    assert.deepEqual(placed.placement.regarding.table.eye,[6,6,-2])
    assert.notDeepEqual(placed.placement.regarding.snail.body,placed.placement.regarding.table.body)
    assert.equal(placed.placement.body.section,opening.placement.body.section)
    for(const [kind,eye] of [["snail",[3,2.4,-1]],["table",[6,6,-2]]]) {
      await page.locator("#complete-camera").selectOption(kind)
      const regarded=await data(page)
      assert.deepEqual(regarded.camera.eye,eye)
      assert.deepEqual(regarded.placement,placed.placement)
      assert.deepEqual(regarded.guards,opening.guards)
    }
    await page.locator("#complete-camera").selectOption("free")
    const drawing=page.locator("#geometry")
    const world=(await data(page)).camera.eye
    await drawing.scrollIntoViewIfNeeded()
    const box=await drawing.boundingBox()
    const point=[box.x+box.width*.4,box.y+box.height*.49]
    if (touch) {
      const session=await ctx.newCDPSession(page)
      const send=(type,xy)=>session.send("Input.dispatchTouchEvent",{type,touchPoints:xy?[{x:xy[0],y:xy[1],id:1}]:[]})
      await send("touchStart",point)
      await send("touchMove",[point[0]+52,point[1]-21])
      await send("touchEnd")
    } else {
      await page.mouse.move(...point)
      await page.mouse.down()
      await page.mouse.move(point[0]+52,point[1]-21,{steps:4})
      await page.mouse.up()
    }
    await page.waitForFunction(prior=>JSON.parse(document.querySelector("#complete-data").textContent).camera.eye.join()!==prior.join(),world)
    assert.deepEqual((await data(page)).placement,placed.placement)
    await drawing.press("Home")
    assert.deepEqual((await data(page)).camera.eye,world)
    await drawing.press("ArrowUp")
    await page.waitForFunction(prior=>JSON.parse(document.querySelector("#complete-data").textContent).camera.eye.join()!==prior.join(),world)
    await drawing.press("Home")
    assert.deepEqual((await data(page)).camera.eye,world)
    const lens=(await data(page)).camera.lens
    await drawing.press("+")
    await page.waitForFunction(prior=>JSON.parse(document.querySelector("#complete-data").textContent).camera.lens!==prior,lens)
    assert.deepEqual((await data(page)).camera.eye,world)
    await page.locator("#complete-approach").click()
    await page.waitForFunction(prior=>JSON.parse(document.querySelector("#complete-data").textContent).camera.eye.join()!==prior.join(),world)
    await page.locator("#complete-withdraw").click()
    await page.waitForFunction(prior=>JSON.parse(document.querySelector("#complete-data").textContent).camera.eye
      .every((n,i)=>Math.abs(n-prior[i])<1e-9),world)
    for(let i=0;i<10;i++) await drawing.press("ArrowDown")
    await page.waitForFunction(()=>JSON.parse(document.querySelector("#complete-data").textContent).camera.eye[1]<1.85)
    await page.locator("#complete-return").click()
    assert.deepEqual((await data(page)).camera.eye,world)
    assert.deepEqual((await data(page)).placement,placed.placement)
    if (!touch) {
      const shape=page.locator('[data-complete-anchor="AI:seam"]')
      const rect=await shape.boundingBox()
      await page.mouse.click(rect.x+rect.width/2,rect.y+rect.height/2)
      assert.notEqual((await data(page)).selected,"cage-bore","actual SVG picking")
    }
    assert.deepEqual(errors,[])
    console.log("Complete Inspectioning "+width+"px "+(touch?"touch":"pointer")+
      " passed · Sixth ring, both Cameras, shared Body, exact Fold/return, surfaced registered purchase and no consequence.")
  } finally {await ctx.close()}
}
async function heldMaterial() {
  const ctx=await browser.newContext({viewport:{width:1180,height:920}})
  try {
    const page=await ctx.newPage()
    await page.goto(home)
    await page.locator("[data-hollow-square]").waitFor()
    for(const key of ["Enter","ArrowDown","Enter"]) await page.locator("#embodied-next").press(key)
    for(let i=0;i<6;i++) await page.locator("#embodied-next").click()
    await page.locator("#embodied-next").click()
    await page.locator("#mobile-text").fill("STILL HELD")
    const typed=JSON.parse(await page.locator("#embodied-readback").textContent())
    assert.equal(typed.material.term.text,"STILL HELD")
    await page.locator("#human-geometry").click()
    await page.locator("#complete-open").click()
    const visible=await data(page)
    assert.equal(visible.placement.body.form,"Square")
    assert.equal(visible.placement.material.held.id,typed.material.term.material)
    assert.equal(visible.placement.material.held.revision,typed.material.term.revision)
    await page.locator("#complete-thing").selectOption("complete-held")
    await page.locator("#complete-dismiss").click()
    const withdrawn=await data(page)
    await page.locator("#geometry").press("ArrowRight")
    await page.waitForFunction(prior=>JSON.parse(document.querySelector("#complete-data").textContent).camera.eye.join()!==prior.join(),
      withdrawn.camera.eye)
    await page.locator("#complete-detail summary").click()
    await page.waitForFunction(()=>JSON.parse(document.querySelector("#complete-data").textContent).disclosed)
    assert.deepEqual((await data(page)).guards,withdrawn.guards)
    assert.deepEqual((await data(page)).placement.material.held,visible.placement.material.held)
    await page.locator("#complete-open").click()
    assert.deepEqual(JSON.parse(await page.locator("#embodied-readback").textContent()).material.term,typed.material.term)
    console.log("Ordinary held TERM survived entry, dismissal, reciprocal RE-disclosure and return from the same Inspectioning.")
  } finally {await ctx.close()}
}
async function mutation(name,from,to,expected,activate=null) {
  assert.equal(intact.split(from).length,2,name)
  const ctx=await browser.newContext()
  try {
    const page=await ctx.newPage()
    const errors=[]
    page.on("pageerror",e=>errors.push(e.message))
    page.on("console",e=>{if(e.type()==="error") errors.push(e.text())})
    await page.route("**/pretend-registration.mjs",route=>
      route.fulfill({contentType:"text/javascript",body:intact.replace(from,to)}))
    await page.goto(entry)
    if(activate) await activate(page)
    await assert.doesNotReject(async()=>{
      for(let tick=0;tick<30;tick++) {
        if(errors.some(error=>expected.test(error))) return
        await new Promise(resolve=>setTimeout(resolve,50))
      }
      throw Error(name+" · actual diagnostic "+errors.join("\n"))
    })
    console.log(name+" · expected refusal in actual Inspectioning")
  } finally {await ctx.close()}
}
try {
  await exercise(1180,920,false)
  await exercise(390,844,true)
  await heldMaterial()
  await mutation("CI-001/127 correct circle misplaced","locality:appointed.sixth.locality","locality:'SEVENTH'",/CI-001\/127.*SIXTH locality/)
  await mutation("CI-129 overwritten AT REST","points, sections, developed:length(points)","points:moved, sections, developed:length(points)",/CI-001\/127.*AT REST/)
  await mutation("CI-031/130 detached Eye","id:appointed.ceiling.id, eye, support:seam.id","id:appointed.ceiling.id, eye:add(eye,[0,.5,0]), support:seam.id",/CI-031\/130.*SEAM midpoint/)
  await mutation("CI-031/130 reversed address","ordering:origin.references.ceiling.orderedReferences","ordering:[[0,8],[8,0]]",/CI-031\/130.*ordered/)
  await mutation("CI-132 lost invariant Camera","invariantCamera:model.table.id","invariantCamera:'transient'",/CI-130\/132.*Table Camera/)
  await mutation("CI-132 Body detached from JANUSITE", 'const placing=kind==="table" ? add(model.table.datum,appointed.body.tableUp) : section.point',
    'const placing=kind==="table" ? add(model.table.datum,appointed.body.tableUp) : add(section.point,[0,1,0])' ,
    /CI-130\/132.*JANUSITE section/,page=>page.locator("#complete-placement").selectOption("segmentationing"))
  await mutation("CI-133 receiving course detached from Body",
    "course:[model.nozzle.origin,model.nozzle.top,placing]","course:[model.nozzle.origin,model.nozzle.top,[0,0,0]]",
    /CI-133\/134.*INTO/)
  await mutation("CI-133 duplicate String identity",
    "const held={...identity,purchase:placing","const held={...identity,id:'substituted',purchase:placing",
    /CI-133\/134.*same String/)
  await mutation("CI-133 issued String detached from Body","outgoing={...identity,from:placing","outgoing={...identity,from:[0,0,0]",/CI-133\/134.*FROM COB/)
  await mutation("CI-134 Nozzle detached from Table","origin:table.datum,top:tableTop","origin:origin.here.center,top:tableTop",/CI-034\/134.*Table-center/)
  await mutation("CI-135 substituted issuing cursor","const issuingCursor=appointed.issuance.cursor","const issuingCursor=table.datum",/CI-135\/136.*cursor/)
  await mutation("CI-136 detached letter Cage","[stage.cageMouth,stage.cage,stage.cageExit]","[stage.cageMouth,table.datum,stage.cageExit]",/CI-135\/136.*Cage/)
  await mutation("CI-042 unsupported Fold movement",'supportMount:null, motion:"M02"','supportMount:null, motion:"other"',/CI-042\/045.*Fold DOWN/)
  assert.equal(await readFile(source,"utf8"),intact)
  await exercise(1180,920,false)
} finally {await browser.close()}
