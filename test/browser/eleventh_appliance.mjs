import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = new URL(process.env.ELEVENTH_MACHINE_URL || "http://127.0.0.1:4310/machine")
assert.equal(entrance.hostname,"127.0.0.1")
assert.equal(entrance.pathname,"/machine")
const load = path => readFile(new URL(path,import.meta.url),"utf8").then(JSON.parse)
const atlas = await load("../../docs/architecture/inspectioning/one-working-machine/composition.json")
const geometry = await load("../../docs/architecture/constitutional-invariants/ninth-geometry-witness.json")
const scene = "#conjoint-scene"
const raw = (page,id) => page.locator(id).getAttribute("data-world").then(JSON.parse)
const record = page => page.locator("#machine-material-state").getAttribute("data-state").then(JSON.parse)
const close = (value, expected) => Math.abs(value - expected) < 1e-6
const stageIds = ["#appliance-ninth","#appliance-seam","#appliance-transverse-bar","#appliance-projectioning-cross",
  "#appliance-projectioning-crossing","#appliance-xt-toward-yt"]

const ordinary = page => page.waitForFunction(()=>document.querySelector("#conjoint-scene")?.dataset.applianceNinth === "retained")
async function press(page,id,touch) {
  const target = page.locator(id)
  await target.scrollIntoViewIfNeeded()
  if (touch) await target.tap()
  else await target.click()
}

function frozenLayout(page) {
  return page.evaluate(() => {
    function bounds(selector) {
      const item=document.querySelector(selector)
      if (!item) return null
      const r=item.getBoundingClientRect()
      return {left:r.left+scrollX,top:r.top+scrollY,width:r.width,height:r.height,right:r.right+scrollX,bottom:r.bottom+scrollY}
    }
    return {width:innerWidth,height:innerHeight,
      square:bounds("#conjoint-scene"),story:bounds("#machine-story"),form:bounds("#machine-author"),
      rail:bounds("#machine-use"),gallery:bounds("#machine-gallery"),
      columns:getComputedStyle(document.querySelector("#machine-use")).gridTemplateColumns.trim().split(/\s+/).length}
  })
}
const inside = (inner,outer) => inner.left>=outer.left-1 && inner.right<=outer.right+1 &&
  inner.top>=outer.top-1 && inner.bottom<=outer.bottom+1

async function verifyLayout(page,fashion=false) {
  const {width,height,square,story,rail,gallery,columns} = await frozenLayout(page)
  assert.ok(square?.width > 0,"APL-09 · operative square")
  assert.ok(Math.abs(square.width-square.height)<1.5,"APL-09 · invariant square")
  assert.ok(square.top<=Math.min(125,height*.29),"APL-10 · upper locality")
  // The device's shorter available dimension bounds a square. A very tall phone
  // consumes its available width; a wide desktop or landscape uses the height.
  assert.ok(square.width>=Math.min(rail.width*.84,height*.59),"APL-10 · dominant aperture extent")
  assert.ok(square.height + square.top <= height * 1.04,"APL-10 · initially available square")
  assert.equal(columns,1,"APL-11 · competing sidebar column")
  if (fashion) assert.ok(inside(story,square),"APL-11 · elected native Fashioning within the aperture")
  else assert.ok(story.top>=square.bottom-1,"APL-11 · authoring downstage")
  assert.ok(gallery.top>=square.bottom-1,"APL-19 · Gallery downstream of the operative square")
  assert.ok(square.right<=width+1,"ordinary viewport has no horizontal overflow")
}

async function verifyAnchors(page) {
  for (const id of stageIds) {
    assert.equal(await page.locator(scene+" "+id).count(),1,"APL-12–14 · anchored "+id)
    assert.notEqual(await page.locator(id).getAttribute("data-source"),null,id+" exact source")
  }
  const monitor=atlas.things.find(item=>item.id==="monitor")
  const theatre=await raw(page,"#appliance-ninth")
  assert.equal(theatre.length,5,"APL-12 · monitor enclosure forms the native plane")
  assert.deepEqual(theatre[0],theatre.at(-1))
  assert.ok(theatre.every(vertex=>close(vertex[2],monitor.frame.origin[2])))
  const {from,toward,midpoint} = geometry.optics.seam
  assert.deepEqual(await raw(page,"#appliance-seam"),[from,toward],"APL-13 · signed FOUR SEAM")
  assert.ok(close(Math.hypot(...from.map((point,i)=>toward[i]-point)),4))
  assert.deepEqual(from.map((point,i)=>(point+toward[i])/2),midpoint)
  assert.deepEqual(await raw(page,"#appliance-transverse-bar"),
    atlas.things.find(item=>item.id==="seam").paths[0],"APL-13 · independent transverse bar")
  assert.deepEqual(await raw(page,"#appliance-projectioning-cross"),[...geometry.measures.cross.corners,geometry.measures.cross.corners[0]],"APL-14 · TWO Cross source")
  assert.deepEqual(await raw(page,"#appliance-projectioning-crossing"),[...geometry.measures.crossing.corners,geometry.measures.crossing.corners[0]],"APL-14 · separate FOUR Crossing")
  assert.deepEqual(await raw(page,"#appliance-xt-toward-yt"),[geometry.road.from,geometry.road.toward],"APL-14 · signed Diagonal B")
  for (const id of ["landinging","here-approaching","next-approaching"])
    assert.equal(await page.locator(scene+` [data-thing="${id}"][data-out-reading]`).count(),1,"APL-17 · "+id)
}

async function verifyCurrent(page,id,prior=id) {
  assert.equal(await page.locator(scene).getAttribute("data-cob-particular"),id,"APL-15 · mediation identity")
  assert.equal(await page.locator("#cob-world-projection").getAttribute("data-thing-source"),id,"APL-15 · actual subject geometry")
  const vertex = address=>atlas.things.find(item=>item.id===address).anchor
  assert.deepEqual(await page.locator("#cob-world-projection").getAttribute("data-source-world").then(JSON.parse),
    vertex(id),"APL-15 · originating Thing stays in its registered locality")
  const points = [vertex(prior),vertex(id),geometry.measures.cross.center]
  const expected=points.filter((point,index)=>!index || point.some((value,axis)=>value!==points[index-1][axis]))
  assert.deepEqual(await raw(page,"#cob-stringing"),expected,"APL-16 · source to destination Stringing")
  assert.equal(await page.locator("#cob-stringing").getAttribute("data-source-thing"),prior,"APL-16 · prior source where appropriate")
  assert.equal(await page.locator("#cob-stringing").getAttribute("data-target-thing"),id,"APL-16 · elected locality")
  assert.match(await page.locator("#cob-exact-reading").textContent(),/FROM .*native World.*STANDING.*HERE.*NEXT/s,"APL-17 · directed OUT reading")
  assert.equal(await page.locator("#cob-exact-reading a[href^='https://github.com/']").count(),1,"APL-17 · exact provenance")
}

async function thumbSweep(context,page,touch) {
  const thumb=page.locator("#cob-thumb")
  await thumb.scrollIntoViewIfNeeded()
  const cell=await thumb.boundingBox()
  const x=Math.round(cell.x+cell.width*.23), y=Math.round(cell.y+cell.height*.52)
  if (touch) {
    const session=await context.newCDPSession(page)
    await session.send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[{x,y}]})
    for (let i=1;i<=4;i++)
      await session.send("Input.dispatchTouchEvent",{type:"touchMove",touchPoints:[{x:x+12*i,y}]})
    await session.send("Input.dispatchTouchEvent",{type:"touchEnd",touchPoints:[]})
    await session.detach()
  } else {
    await page.mouse.move(x,y)
    await page.mouse.down()
    await page.mouse.move(x+48,y,{steps:5})
    await page.mouse.up()
  }
}

async function altered(page,body,assertion,error) {
  await page.evaluate(body)
  try {
    await assert.rejects(assertion,error)
  } finally {
    await page.evaluate(()=>window.eleventhUndo())
  }
}

async function omissions(page) {
  await altered(page,()=>{
    const frame=document.querySelector("#machine-use")
    const value=frame.getAttribute("style")
    frame.style.gridTemplateColumns="1fr 1fr"
    window.eleventhUndo=()=>value===null ? frame.removeAttribute("style") : frame.setAttribute("style",value)
  },()=>verifyLayout(page),/APL-10|APL-11/)
  await altered(page,()=>{
    const svg=document.querySelector("#conjoint-scene")
    const value=svg.getAttribute("style")
    svg.style.width="200px"
    svg.style.height="200px"
    window.eleventhUndo=()=>value===null ? svg.removeAttribute("style") : svg.setAttribute("style",value)
  },()=>verifyLayout(page),/APL-10/)
  await altered(page,()=>{
    const node=document.querySelector("#appliance-ninth")
    const parent=node.parentNode
    node.remove()
    window.eleventhUndo=()=>parent.prepend(node)
  },()=>verifyAnchors(page),/APL-12–14/)
  await altered(page,()=>{
    const node=document.querySelector("#appliance-seam")
    const value=node.dataset.world
    node.dataset.world=JSON.stringify([[0,0,0],[4,0,0]])
    window.eleventhUndo=()=>node.dataset.world=value
  },()=>verifyAnchors(page),/APL-13/)
  await altered(page,()=>{
    const string=document.querySelector("#cob-stringing")
    const source=string.dataset.sourceThing
    string.dataset.sourceThing="unrelated-source"
    window.eleventhUndo=()=>string.dataset.sourceThing=source
  },()=>verifyCurrent(page,"world"),/APL-16/)
  await altered(page,()=>{
    const read=document.querySelector("#cob-exact-reading")
    const children=[...read.childNodes]
    read.replaceChildren(document.createTextNode("Generic name with no directed correspondence"))
    window.eleventhUndo=()=>read.replaceChildren(...children)
  },()=>verifyCurrent(page,"world"),/APL-17/)
  console.log("Eleventh appliance expected refusals · adjacent sidebar, undersized square, omitted NINTH, substituted SEAM, unregistered Stringing and generic OUT reading")
}

async function occasion(browser,width,height,touch) {
  const context=await browser.newContext({viewport:{width,height},hasTouch:touch,isMobile:touch,reducedMotion:"reduce"})
  try {
    const page=await context.newPage(), errors=[]
    page.on("pageerror",error=>errors.push(error.message))
    await page.goto(entrance.href)
    await ordinary(page)
    await page.getByText("Shared Repo revision confirmed",{exact:true}).waitFor()
    if (process.env.ELEVENTH_EXPECT_BUILD)
      assert.equal(await page.locator("#human-machine").getAttribute("data-build"),process.env.ELEVENTH_EXPECT_BUILD)
    await verifyLayout(page)
    await verifyAnchors(page)
    const untouched=await record(page)
    const pose=await page.locator(scene).getAttribute("data-pose")
    assert.equal(pose,"rest")
    assert.match(await page.locator("#cob-standing").textContent(),/STEADY PLUS STEADY/)
    await press(page,"#cob-elect-world",touch)
    await verifyCurrent(page,"world")
    const pocket=page.locator("#cob-presentation")
    assert.ok(await pocket.isVisible())
    assert.ok(await page.evaluate(()=>document.querySelector(".conjoint-viewport").contains(document.querySelector("#cob-presentation"))))
    if (!touch) await omissions(page)
    await press(page,"#cob-shimmer",touch)
    assert.match(await page.locator("#cob-wedging").getAttribute("data-shimmer"),/^(available|withheld)$/)
    await press(page,"#cob-shimmer-hold",touch)
    assert.equal(await page.locator("#cob-shimmer-hold").getAttribute("aria-pressed"),"true")
    await thumbSweep(context,page,touch)
    await verifyCurrent(page,"here-approaching","world")
    assert.equal(await page.locator("#cob-wedging").getAttribute("data-toward"),"standing-footing-1")
    await press(page,"#cob-reverse",touch)
    await verifyCurrent(page,"world","here-approaching")
    await press(page,"#cob-release",touch)
    assert.equal(await pocket.isVisible(),false)
    assert.match(await page.locator("#cob-standing").textContent(),/STEADY PLUS STEADY/)
    await press(page,"#cob-return",touch)
    assert.equal(await page.locator(scene).getAttribute("data-pose"),pose,"APL-18 · exact pose Return")
    assert.deepEqual(await record(page),untouched,"APL-18 · Regarding and PRETEND Traversaling leave authority unchanged")

    await press(page,"#cob-common-onward",touch)
    const offering=page.locator("#cob-onward-offering"), receiving=page.locator("#cob-onward-receiving")
    assert.equal(await offering.getAttribute("data-cob"),"cob")
    assert.equal(await receiving.getAttribute("data-cob"),"cob")
    assert.notEqual(await offering.getAttribute("data-relation"),await receiving.getAttribute("data-relation"))
    assert.ok(await offering.locator("polyline[data-world]").isVisible())
    assert.ok(await receiving.locator("polyline[data-world]").isVisible())
    await press(page,"#cob-common-onward",touch)

    await press(page,"#cob-fashion",touch)
    await verifyLayout(page,true)
    await page.locator("#machine-region").selectOption("center")
    await page.locator("#machine-field-name").fill("Chair within the aperture")
    await page.locator("#machine-here-here").fill("At the signed SEAM")
    await page.locator("#machine-words").fill("Words FOR this Cross")
    const words=page.locator("#cob-authored-words")
    assert.equal(await words.textContent(),"Words FOR this Cross")
    assert.deepEqual(await raw(page,"#cob-authored-words"),geometry.measures.cross.center)
    await press(page,"#machine-prepare",touch)
    await page.locator("#machine-material-state[data-phase=staging]").waitFor()
    const staged=await record(page)
    assert.equal(staged.draft.text,"Words FOR this Cross")
    assert.equal(staged.draft.receipt,null)
    await press(page,"#machine-confirm",touch)
    await page.locator("#machine-material-state[data-phase=confirmed]").waitFor()
    await press(page,"#machine-qualify",touch)
    await page.locator("#machine-material-state[data-phase=qualified]").waitFor()
    const secured=await record(page)
    assert.equal(secured.standing.term,staged.draft.term)
    assert.equal(secured.standing.actualAcquisitionDelta,0)
    assert.equal(secured.standing.physicalPassage.station,24)
    assert.equal(secured.standing.physicalPassage.margin,-.15)
    const closeFashion=page.locator("#appliance-fashion-close")
    if (await closeFashion.isVisible()) await press(page,"#appliance-fashion-close",touch)

    await press(page,'nav[aria-label="Machine entrances"] a[href="#machine-gallery"]',touch)
    assert.equal(new URL(page.url()).pathname,"/machine","APL-19 · Engineering and ordinary STAGING share the route")
    await ordinary(page)
    assert.deepEqual(await record(page),secured,"APL-19 · Gallery does not change material authority")
    assert.deepEqual(errors,[])
    console.log(`Eleventh appliance ${width}×${height} · dominant upper square, NINTH/SEAM, COB, signed traversal, Return and native Fashioning passed.`)
  } finally {
    await context.close()
  }
}

const browser=await chromium.launch({executablePath:process.env.STEERING_CHROMIUM})
try {
  for (const [width,height,touch] of [[1180,920,false],[390,844,true],[844,390,true]])
    await occasion(browser,width,height,touch)
} finally {
  await browser.close()
}
