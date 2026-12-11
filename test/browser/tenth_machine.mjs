import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = new URL(process.env.TENTH_MACHINE_URL || "http://127.0.0.1:4310/machine")
assert.deepEqual([entrance.hostname,entrance.port,entrance.pathname],["127.0.0.1","4310","/machine"])
const atlas = JSON.parse(await readFile(new URL("../../docs/architecture/inspectioning/one-working-machine/composition.json",import.meta.url)))
const ninth = JSON.parse(await readFile(new URL("../../docs/architecture/constitutional-invariants/ninth-geometry-witness.json",import.meta.url)))
const selector = "#machine-material-state"
const scene = "#conjoint-scene"
const record = page => page.locator(selector).getAttribute("data-state").then(JSON.parse)
const posture = page => page.locator(scene).evaluate(node => Object.fromEntries(
  ["yaw","pitch","zoom","distance","eye","center","pan"].map(key => [key,node.dataset[key]])
))
const phase = (page,value) => page.locator(`${selector}[data-phase="${value}"]`).waitFor()
const compass = page => page.locator(scene).getAttribute("data-regard")
const press = async (page,id,touch) => {
  const target = page.locator(id)
  await target.scrollIntoViewIfNeeded()
  if (touch) {
    await page.bringToFront()
    await target.tap()
  } else await target.click()
}
const exact = (actual,wanted,label) => assert.deepEqual(actual,wanted,label)
const nearing = (x,y) => Math.abs(x-y)<1e-7

async function open(page,url = entrance.href) {
  const response = await page.goto(url)
  assert.equal(response?.status(),200)
  await page.locator(scene).waitFor()
  await page.getByText("Shared Repo revision confirmed",{exact:true}).waitFor()
}

async function orbit(page,touch) {
  const square = page.locator(scene)
  await square.scrollIntoViewIfNeeded()
  const bounds = await square.boundingBox()
  assert.ok(Math.abs(bounds.width-bounds.height)<2 && bounds.width>=245)
  const x = Math.round(bounds.x+bounds.width*.32)
  const y = Math.round(bounds.y+bounds.height*.31)
  if (touch) {
    const session = await page.context().newCDPSession(page)
    await session.send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[{x,y}]})
    await session.send("Input.dispatchTouchEvent",{type:"touchMove",touchPoints:[{x:x+48,y:y+34}]})
    await session.send("Input.dispatchTouchEvent",{type:"touchEnd",touchPoints:[]})
    await session.detach()
  } else {
    await page.mouse.move(x,y)
    await page.mouse.down()
    await page.mouse.move(x+52,y+39,{steps:5})
    await page.mouse.up()
  }
}

async function prepare(page,touch,text,region="center") {
  await page.locator("#machine-region").selectOption(region)
  await page.locator("#machine-field-name").fill("Chair for this witness")
  await page.locator("#machine-here-here").fill("Beside the Door")
  await page.locator("#machine-words").fill(text)
  await press(page,"#machine-prepare",touch)
  await phase(page,"staging")
}

async function witness(browser,width,height,touch) {
  const context = await browser.newContext({viewport:{width,height},hasTouch:touch,isMobile:touch})
  try {
    const page = await context.newPage()
    const failures=[], origins = new Set()
    const observe=mount=>{
      mount.on("pageerror",error=>failures.push(error.message))
      mount.on("request",request=>{
        if (/^https?:/.test(request.url())) origins.add(new URL(request.url()).origin)
      })
    }
    observe(page)
    await open(page)
    const build = await page.locator("#human-machine").getAttribute("data-build")
    assert.match(build,/^[a-f0-9]{40}$/)
    if (process.env.TENTH_EXPECT_BUILD) exact(build,process.env.TENTH_EXPECT_BUILD,"running exact candidate")
    exact(await page.locator(scene).getAttribute("data-pose"),"rest","inaugural AT REST")
    exact(await page.locator(scene).getAttribute("data-revision"),atlas.revision,"exact Ninth registered Diorama")
    exact(await page.locator("#conjoint-pose option").evaluateAll(options=>options.map(option=>option.value)),
      atlas.poses.map(pose=>pose.id),"all exact ordered frozen poses")
    const rest = await posture(page)
    const initialCustody = await record(page)
    await orbit(page,touch)
    const mobileOrbit = await posture(page)
    assert.notEqual(mobileOrbit.yaw,rest.yaw,"pointer/touch full orbit starts independently")
    assert.notEqual(mobileOrbit.pitch,rest.pitch,"approach from above/below")
    await press(page,"#conjoint-approach",touch)
    await page.waitForFunction(previous=>+document.querySelector("#conjoint-scene").dataset.distance < +previous,mobileOrbit.distance)
    const approach = await posture(page)
    assert.ok(+approach.distance < +mobileOrbit.distance && approach.zoom===mobileOrbit.zoom)
    await press(page,"#conjoint-plus",touch)
    await page.waitForFunction(previous=>+document.querySelector("#conjoint-scene").dataset.zoom > +previous,approach.zoom)
    const zoom = await posture(page)
    assert.ok(+zoom.zoom > +approach.zoom && zoom.distance===approach.distance)
    await press(page,"#conjoint-withdraw",touch)
    await page.waitForFunction(previous=>+document.querySelector("#conjoint-scene").dataset.distance > +previous,zoom.distance)
    assert.ok(nearing(+(await posture(page)).distance,+mobileOrbit.distance))
    await press(page,"#conjoint-return",touch)
    exact(await posture(page),rest,"exact AT REST Return")

    await page.locator("#conjoint-pose").selectOption("closure")
    exact(await page.locator(scene).getAttribute("data-pose"),"closure")
    await page.locator(".conjoint-viewer-details > summary").click()
    await page.locator("#conjoint-thing").selectOption("chair")
    exact(await page.locator(scene).getAttribute("data-selected"),"chair","registered Thing Within a pose")
    await press(page,"#conjoint-address-world",touch)
    assert.match(await page.locator("#conjoint-cubical").textContent(),/512/)
    assert.match(await page.locator("#conjoint-half-here").textContent(),/256/)
    assert.match(await page.locator("#conjoint-half-reciprocal").textContent(),/256/)
    await press(page,"#conjoint-address-table-receiver",touch)
    assert.match(await page.locator("#conjoint-footing-office").textContent(),/Little ROUNDING Footing/)
    assert.match(await page.locator("#conjoint-footing-anchor").textContent(),/6\.75.*3\.02.*-2/)
    await page.locator(".conjoint-sectional > summary").click()
    await page.locator("#conjoint-section-axis").selectOption("x")
    assert.equal(await page.locator(scene).getAttribute("data-section"),"signed-world")
    await page.locator("#conjoint-section-half").selectOption("positive")
    assert.match(await page.locator("#conjoint-section-note").textContent(),/World X|World x/i)
    exact(await record(page),initialCustody,"Regarding, section and frozen poses have zero material effect")
    await press(page,"#conjoint-return",touch)
    exact(await page.locator(scene).getAttribute("data-section"),null,"exact Return also withdraws the section")

    const opposite = await context.newPage()
    observe(opposite)
    await open(opposite,new URL("/machine/tf",entrance).href)
    await page.bringToFront()
    exact(await compass(opposite),"tf")
    assert.equal(await opposite.locator("#machine-author").count(),0,"reciprocal mount has no authoring")
    const tfRest=await posture(opposite)
    const words="Read this original TERM"
    await prepare(page,touch,words)
    await phase(opposite,"staging")
    const draft=(await record(page)).draft
    exact((await record(opposite)).draft,draft,"one prospective authorized revision across connected LiveViews")
    exact(draft.text,words,"exact Human-authored material")
    exact(draft.road.index,[0,1],"immutable Road index")
    assert.ok(nearing(draft.road.length,4*Math.SQRT2))
    exact(draft.placement.path.length,9,"registered signed CI-139 material")
    assert.ok(Array.isArray(draft.placement.head) && Array.isArray(draft.placement.tail))
    assert.notDeepEqual(draft.placement.head,draft.placement.tail)
    assert.ok(draft.placement.developed>draft.placement.projected)
    assert.equal(draft.sixth.id,"AI:landinging")
    exact(draft.seventh.material,draft.material,"prospective SEVENTH keeps authored revision")
    assert.equal(draft.receipt,null)
    assert.equal(draft.actualAcquisitionDelta,0)
    await press(page,"#conjoint-material-in-view",touch)
    const ftPath=page.locator('[data-ninth-projection="material"]').first()
    await ftPath.waitFor()
    exact(JSON.parse(await ftPath.getAttribute("data-world")),draft.placement.path,"same material path is rendered")
    exact(await ftPath.getAttribute("data-direction"),"head-to-tail")
    exact(JSON.parse(await page.locator('[data-ninth-handoff="table-to-tube"]').first().getAttribute("data-world")),
      ninth.handoff.path,"actual World geometry retains signed Table-to-Tube")
    const sampled=page.locator("[data-story-sample]").first()
    const samples=[]
    for (const point of draft.placement.path) {
      await press(page,"#conjoint-material-sample",touch)
      const expected=JSON.stringify(point)
      await page.waitForFunction(value=>document.querySelector("[data-story-sample]")?.dataset.storyAddress===value,expected)
      samples.push(JSON.parse(await sampled.getAttribute("data-story-address")))
    }
    exact(samples,draft.placement.path,"each of the nine authored addresses is rendered in signed order")
    await page.locator("#conjoint-speed").selectOption("slow")
    const focusPose=await page.locator(scene).getAttribute("data-pose")
    await press(page,"#conjoint-play",touch)
    await page.waitForFunction(({scene,pose})=>document.querySelector(scene).dataset.pose!==pose,{scene,pose:focusPose})
    if ((await page.locator("#conjoint-play").textContent()).includes("Pause"))
      await press(page,"#conjoint-play",touch)
    exact((await record(page)).draft,draft,"slow traversal and pause preserve source and Standing")

    await press(page,"#machine-confirm",touch)
    await phase(opposite,"confirmed")
    exact((await record(page)).standing,null,"Confirmationing is not acquisition or qualification")
    await press(page,"#machine-qualify",touch)
    await phase(page,"qualified")
    await phase(opposite,"qualified")
    const qualified=await record(page)
    exact(await record(opposite),qualified,"one owning revision for both connected views")
    exact(qualified.standing.term,draft.term)
    exact(qualified.standing.turn,draft.turn)
    exact(qualified.standing.source,draft.source)
    exact(qualified.standing.placement,draft.placement)
    assert.equal(qualified.standing.receipt,null)
    assert.equal(qualified.standing.actualAcquisitionDelta,0)
    exact([qualified.standing.physicalPassage.station,qualified.standing.physicalPassage.margin],[24,-.15])
    assert.match(await page.locator("#machine-seat-pan-refusal").textContent(),/24.*−?0\.15|24.*-0\.150/)
    exact(await posture(opposite),tfRest,"other mount keeps its own Regard")
    assert.equal(await opposite.locator("#machine-qualify").count(),0,"TF command unavailable")
    await press(page,"#machine-regard-tf",touch)
    await page.waitForURL(url=>url.pathname==="/machine/tf")
    await page.locator(scene+'[data-regard="tf"]').waitFor()
    await press(page,"#conjoint-material-in-view",touch)
    await page.locator('[data-ninth-projection="material"][data-direction="tail-to-head"]').first().waitFor()
    exact(await record(page),qualified,"reciprocal Regarding retains authority")
    await press(page,"#machine-pending-unbuttoning",touch)
    await page.waitForURL(url=>url.pathname==="/machine")
    await page.locator(scene+'[data-regard="ft"]').waitFor()
    exact(await record(page),qualified,"PENDING UN-BUTTONING preserves Standing, TERM and TURN")
    await prepare(page,touch,"Continue Fashioning","above")
    const continued=await record(page)
    exact(continued.standing,qualified.standing,"second prospect retains the first exact Standing")
    assert.notEqual(continued.draft.term,qualified.standing.term)
    exact(continued.draft.turn,qualified.standing.turn)
    await press(page,"#machine-cancel",touch)
    await phase(page,"qualified")
    exact((await record(page)).standing,qualified.standing,"cancelled continuation leaves retained Standing")

    await press(page,'nav[aria-label="Machine entrances"] a[href="#machine-gallery"]',touch)
    await page.locator("#machine-gallery-history").waitFor()
    const workshop='#machine-gallery-workshops a[href^="/workshop/"] >> nth=0'
    const destination=new URL(await page.locator(workshop).getAttribute("href"),entrance)
    exact(destination.origin,entrance.origin,"Gallery rehearsal in this Phoenix appliance")
    const [rehearsal] = await Promise.all([
      context.waitForEvent("page"),
      press(page,workshop,touch),
    ])
    await rehearsal.waitForURL(url=>url.pathname===destination.pathname)
    await rehearsal.close()
    await page.goto("about:blank")
    await open(page)
    exact(await page.locator(scene).getAttribute("data-pose"),"rest")
    exact((await record(page)).standing,qualified.standing,"same entrance after withdrawal restores custody")
    exact([...origins],[entrance.origin],"ordinary, receiving and workshop activity share one origin")
    exact(failures,[],"browser runtime errors")
    console.log(`Tenth Human Using ${width}×${height} · one entrance, exact frozen poses, local Regard, signed Storybooking, FT/TF and Return passed.`)
  } finally {
    await context.close()
  }
}

const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM})
try {
  for (const [width,height,touch] of [[1180,920,false],[390,844,true],[844,390,true]])
    await witness(browser,width,height,touch)
} finally {
  await browser.close()
}
