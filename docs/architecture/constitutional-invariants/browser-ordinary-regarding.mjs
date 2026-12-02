import assert from "node:assert/strict"
import {mkdir} from "node:fs/promises"
import {join} from "node:path"
import wanted from "./expectations-v3.json" with {type:"json"}

const {chromium}=await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM})
const home=process.env.STEERING_URL || "http://127.0.0.1:4255/"
const captures=process.env.ORDINARY_CAPTURE_DIR
if (captures) await mkdir(captures,{recursive:true})

function substitute(pattern,from,to) {
  return {pattern,from,to}
}
const controls=source=>substitute("**/embodied-controls.mjs",...source)
const drawing=source=>substitute("**/embodied-drawing.mjs",...source)
const mutants=[
  ["detached originating Thing","origin",drawing(['"data-consoling-tether":cob.id','"data-consoling-tether":"different-thing"'])],
  ["missing dismissal","dismiss",controls(['bindDisclosureButton("embodied-dismiss",()=>setDisclosure(false))','$("embodied-dismiss").hidden=true'])],
  ["inoperative dismissal","withdraw",controls(['bindDisclosureButton("embodied-dismiss",()=>setDisclosure(false))','bindDisclosureButton("embodied-dismiss",()=>{})'])],
  ["withdrawn surface blocks geometry","unobstructed",substitute("**/appliance.css","#embodied-disclosure[data-visible-purchase",
    '#embodied-surface[hidden] { display:block !important; position:absolute; inset:auto 0 100%; height:34rem; z-index:10; }\n#embodied-disclosure[data-visible-purchase')],
  ["disclosure disables ROUNDABOUT","open-orbit",controls(['orbit.orbit(data.dx,data.dy,data.pan)',
    'if ($("embodied-surface").hidden) orbit.orbit(data.dx,data.dy,data.pan)'])],
  ["withdrawal releases Time","held",controls(['withdrawnTerm=open ? null : term.id',
    'withdrawnTerm=open ? null : term.id\n    if (!open) apply({...state,held:null})'])],
  ["RE-disclosure substitutes authored revision","same-term",controls(['withdrawnTerm=open ? null : term.id',
    'withdrawnTerm=open ? null : term.id\n    if (open) { const key=state.held.pocket, file=state.towardStanding[key]; apply({...state,towardStanding:{...state.towardStanding,[key]:{...file,terms:[...file.terms.slice(0,-1),{...term,revision:term.revision+1}]}}}) }'])],
  ["Regarding advances the Motor","motor",controls(['orbit.orbit(data.dx,data.dy,data.pan)',
    'orbit.orbit(data.dx,data.dy,data.pan)\n      apply({...read(),framework:{...read().framework,frameIndex:read().framework.frameIndex+1}})'])],
  ["mobile motion relocates invariant Table Camera","invariant",drawing(['fixedTable={camera:fixedCamera,office:fixedOffice}',
    'fixedTable={camera:orbit.atRest() ? fixedCamera : {...fixedCamera,eye:[0,0,0]},office:fixedOffice}'])],
]

async function exercise(width,height,touch,mutant) {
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
    if (mutant) await page.route(mutant.pattern,async route=>{
      const response=await route.fetch()
      const source=await response.text()
      assert.ok(source.includes(mutant.from),"missing independent mutation site")
      substituted=true
      await route.fulfill({response,body:source.replace(mutant.from,mutant.to)})
    })
    const id=name=>page.locator("#"+name)
    const square=id("geometry")
    const surface=id("embodied-surface")
    const purchase=square.locator("[data-consoling-purchase]")
    const read=async key=>JSON.parse(await id(key).textContent())
    const camera=async()=>JSON.parse(await square.getAttribute("data-constitutional-view"))
    const motion=async()=>JSON.parse(await square.getAttribute("data-orbit"))
    const press=target=>touch ? target.tap() : target.click()
    async function returnRegard() {
      await id("embodied-return").scrollIntoViewIfNeeded()
      await press(id("embodied-return"))
      await page.waitForFunction(()=>Object.values(JSON.parse(document.querySelector("#geometry").dataset.orbit)).join()==="0,0,1,1,0,0",null,{timeout:5000})
    }
    const capture=async name=>{
      if(captures && !mutant && width===390) await page.screenshot({path:join(captures,name+".png"),animations:"disabled"})
    }
    async function drag(dx,dy) {
      await square.scrollIntoViewIfNeeded()
      const box=await square.boundingBox()
      const x=box.x+.27*box.width, y=box.y+.49*box.height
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
    async function snapshot() {
      const [embodied,mobile,framework,standing]=await Promise.all(
        ["embodied-readback","mobile-readback","frame-readback","human-readback"].map(read))
      return {material:embodied.material,held:mobile.held,motor:[framework,await id("frame-status").textContent()],
        standing,view:embodied.local,occasions:embodied.occasions}
    }
    async function checkClear(label) {
      const clear=await page.evaluate(()=>{
        const bounds=document.querySelector("#geometry").getBoundingClientRect()
        const pane=document.querySelector("#embodied-surface").getBoundingClientRect()
        return !pane.height || pane.top>=bounds.bottom-0.5
      })
      assert.ok(clear,"witness: "+label)
    }
    async function checkUnchanged(before,label) {
      const after=await snapshot()
      assert.deepEqual(after.motor,before.motor,"witness: motor")
      assert.deepEqual(after,before,"witness: "+label)
    }

    await page.goto(new URL("?at-rest",home).href,{waitUntil:"load"})
    await id("embodied-next").waitFor()
    assert.equal(await square.getAttribute("data-embodied-phase"),"interior")
    for (const phase of ["door-puffed","grounded","pocket-poofed","table"]) {
      await press(id("embodied-next"))
      assert.equal(await square.getAttribute("data-embodied-phase"),phase)
    }
    await press(id("embodied-next"))
    await id("mobile-text").fill("ROOM")
    const authored=await snapshot()
    assert.equal(authored.held.text,"ROOM")
    assert.equal(authored.occasions.at(-1).receipt,null)
    assert.equal(authored.occasions.at(-1).actualAcquisitionDelta,0)
    const homeView=await camera()
    const pinned=homeView.fixedTable
    assert.deepEqual(pinned.office.nativeEye,wanted.reciprocal.invariantEye)
    assert.deepEqual(homeView.camera,pinned.camera)
    assert.equal(await surface.isVisible(),true)
    await checkClear("open-surface")
    assert.equal(await purchase.getAttribute("data-consoling-purchase"),wanted.ordinary.purchase,"witness: origin")
    assert.equal(await surface.getAttribute("data-origin"),wanted.ordinary.purchase,"witness: origin")
    assert.equal(await square.locator("[data-consoling-tether]").getAttribute("data-consoling-tether"),
      wanted.ordinary.purchase,"witness: origin")
    assert.match(await square.locator("[data-consoling-tether]").getAttribute("d"),/ 600$/,"witness: origin")
    assert.equal(await id("embodied-disclosure").getAttribute("data-visible-purchase"),"true","witness: origin")
    for (const part of wanted.ordinary.originSections) {
      const item=square.locator('[data-cob-course="'+part+'"]')
      assert.ok(await item.count()>0,"ordinary registered course "+part)
      assert.equal(await item.first().getAttribute("data-material"),authored.held.material)
      assert.equal(await item.first().getAttribute("data-revision"),String(authored.held.revision))
      assert.equal(await item.first().getAttribute("data-held-term"),authored.held.id)
    }
    await capture("open-consoling")
    const silhouette=square.locator("[data-cob]")
    const restingShape=await silhouette.getAttribute("points")
    await drag(41,-30)
    assert.notEqual((await motion()).yaw,0,"witness: open-orbit")
    await page.waitForFunction(()=>JSON.parse(document.querySelector("#geometry").dataset.constitutionalView).office.cameraRole==="transient-regarding")
    assert.deepEqual((await camera()).fixedTable,pinned,"witness: invariant")
    assert.notEqual(await silhouette.getAttribute("points"),restingShape)
    await checkUnchanged(authored,"held")
    await capture("roundabout-cob")
    await returnRegard()
    assert.deepEqual(await camera(),homeView,"witness: exact appointed Regard")
    assert.equal(await id("embodied-dismiss").isVisible(),true,"witness: dismiss")
    await press(id("embodied-dismiss"))
    const withdrawn=await page.waitForFunction(()=>document.querySelector("#embodied-surface").hidden,null,{timeout:1000}).catch(()=>false)
    assert.ok(withdrawn,"witness: withdraw")
    await checkClear("unobstructed")
    assert.equal(await surface.isVisible(),false,"witness: withdraw")
    assert.equal(await square.locator("[data-consoling-tether]").count(),0)
    assert.equal(await id("mobile-text").isVisible(),false)
    await checkUnchanged(authored,"held")
    await capture("withdrawn-consoling")
    await drag(-54,-20)
    assert.notEqual((await motion()).yaw,0)
    assert.deepEqual((await camera()).fixedTable,pinned,"witness: invariant")
    await returnRegard()
    await square.press("ArrowUp")
    assert.ok((await motion()).pitch>0,"UP OVER")
    await page.waitForFunction(y=>JSON.parse(document.querySelector("#geometry").dataset.constitutionalView).camera.eye[1]>y,
      homeView.camera.eye[1]-.01)
    for (let i=0;i<12;i++) await square.press("ArrowDown")
    assert.ok((await motion()).pitch<-75,"DOWN UNDER")
    await page.waitForFunction(y=>JSON.parse(document.querySelector("#geometry").dataset.constitutionalView).camera.eye[1]<y,
      pinned.office.adapter.toward[1])
    await id("geometry").press("+")
    assert.ok((await motion()).zoom>1)
    await checkUnchanged(authored,"held")
    await returnRegard()
    assert.deepEqual(await camera(),homeView)
    await square.scrollIntoViewIfNeeded()
    const box=await purchase.boundingBox()
    const x=box.x+box.width/2,y=box.y+box.height/2
    if (touch) await page.touchscreen.tap(x,y)
    else await page.mouse.click(x,y)
    assert.equal(await surface.isVisible(),true,"witness: reciprocal RE-disclosure")
    assert.equal(await surface.getAttribute("data-term"),authored.held.id,"witness: same-term")
    assert.equal(await surface.getAttribute("data-material"),authored.held.material,"witness: same-term")
    assert.equal(await surface.getAttribute("data-revision"),String(authored.held.revision),"witness: same-term")
    await checkUnchanged(authored,"same-term")
    await id("mobile-text").fill("ROOM continues")
    const continued=await snapshot()
    assert.equal(continued.held.id,authored.held.id)
    assert.equal(continued.held.material,authored.held.material)
    assert.equal(continued.held.revision,authored.held.revision+1)
    assert.equal(continued.held.text,"ROOM continues")
    assert.deepEqual(continued.motor,authored.motor)
    assert.deepEqual(continued.occasions,authored.occasions)
    assert.deepEqual(errors,[])
    await capture("resumed-fashioning")
  } finally {
    await context.close()
    if (mutant) assert.ok(substituted,"actual consumer response did not contain the substituted code")
  }
}
try {
  for (const [width,height] of wanted.ordinary.layout) {
    await exercise(width,height,width!==1180)
    console.log("Ordinary Human Using "+width+"×"+height+" · COB and JANUSITE, withdrawal, ROUNDABOUT, exact Return and same TERM resumed")
  }
  for (const [name,reason,mutant] of mutants) {
    await assert.rejects(exercise(1180,920,false,mutant),new RegExp("witness: "+reason),name)
    console.log("Ordinary expected refusal · "+name)
  }
  await exercise(1180,920,false)
} finally {
  await browser.close()
}
