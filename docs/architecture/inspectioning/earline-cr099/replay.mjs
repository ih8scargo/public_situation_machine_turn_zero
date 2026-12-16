import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

// Run from the exact sealed operative checkout. This option does not open a browser.
if (process.env.PSM_CR099_PRESENTATION_ONLY === "1") {
  const {pathToFileURL} = await import("node:url")
  const {resolve} = await import("node:path")
  const load = path => import(pathToFileURL(resolve(path)))
  const {SameMaterial} = await load("assets/js/at-rest-same-material.js")
  const {storyLabel} = await load("assets/js/at-rest-storybooking.js")
  const binding = {token:"disposable-test",reservation:{extent:1}}
  const parts = new Map()
  const part = key => {
    if (!parts.has(key)) parts.set(key,{})
    return parts.get(key)
  }
  Object.assign(part("address"),{reportValidity:()=>true,valueAsNumber:1})
  const presenter = Object.create(SameMaterial.prototype)
  Object.assign(presenter,{
    host:{arcSource:{occasion:1,packet:{chart:"A"}},occasion:1,withdrawArc(){},
      appliance:{sendPreference(_event,_request,reply){
        reply({course:{binding,occurrence:{address:1,fraction:[0,1],mark:"R"},
          chart:"A",directed:"unavailable"}})
      }}},
    binding,part,controls(){},draw(){},
    mount:{wedge:{seam:[],waist_seam:[],monitor:[],here:[]},counts:[[13,0,16],[26,0,32],[39,0,48]]}
  })
  // Jason's actual serialization of the native refusal atom is a string.
  assert.throws(()=>presenter.bind(),/reading 'filter'/)

  const ray = {aimed:{uv:[0.5,0.5]},retained:null,through_perch:false}
  const story = {phase:"acquired",turn:2,count:1,optics:{rays:{eye:ray,light:ray}}}
  const own = storyLabel(story)
  const visit = storyLabel({...story,phase:"visiting",from:"synthetic",text:"R"})
  const displayOrder = label => label.indexOf("eye aimed UV") < label.indexOf("light aimed UV")
  assert.ok(displayOrder(own) && displayOrder(visit))
  process.stdout.write(JSON.stringify({
    scope:"isolated presentation with known native refusal shape",
    directedRefusal:"unavailable",readoutThrowsBeforeControlRefresh:true,
    displayListing:{own:["eye","light"],visit:["eye","light"]}
  })+"\n")
  process.exit(0)
}

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_CR094_FIXTURE_FILE, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []
const layouts = [[1280,920,"pointer"], [390,844,"touch"], [844,390,"keyboard"]]

async function approach(profile, [width,height,input]) {
  const context = await browser.newContext({viewport:{width,height}, hasTouch:input === "touch", reducedMotion:"reduce"})
  const page = await context.newPage()
  page.setDefaultTimeout(18000)
  page.on("pageerror", error => errors.push(error.message))
  const button = locator => input === "touch" ? locator.tap() : input === "keyboard" ? locator.press("Enter") : locator.click()
  const open = async details => {
    if (await details.getAttribute("open") === null) await button(details.locator(":scope > summary"))
  }

  assert.equal((await page.goto(entrance)).status(),200)
  const profilePanel = page.locator(".phx-connected #steward-profile")
  await profilePanel.waitFor()
  await open(profilePanel)
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(profile)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([page.waitForNavigation({waitUntil:"domcontentloaded"}),
    button(form.locator('[name="profile[action]"][value="return"]'))])
  await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"),build)
  await open(page.locator("#at-rest-things"))
  await button(page.locator("#at-rest-choice-ninth-perch"))
  await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
  await open(page.locator("#at-rest-understage"))

  const hook = page.locator("#at-rest-hook")
  const snapshot = () => hook.evaluate(el => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    return {standing:app.context.standing, receiver:app.context.receiver_revision,
      view:app.aperture.dataset.view, source:app.context.selected.source}
  })
  const panel = page.locator("[data-docent-furnishing]")
  const control = key => panel.locator(`[data-docent="furnishing-${key}"]`)
  const read = key => panel.locator(`[data-en-conditioning-${key}]`)
  const harbor = panel.locator("[data-en-harbor]")
  const conditioning = panel.locator("[data-en-conditioning]")
  const part = key => panel.locator(`[data-en-${key}]`)
  const inspect = async (name, key, value, expected) => {
    await read(key).fill(value)
    await button(control(`conditioning-${name}`))
    await read("status").getByText(expected).waitFor()
    const result = await read("result").textContent()
    return result ? JSON.parse(result) : null
  }
  const pathway = async () => {
    if (!await part("controls").isVisible()) {
      await button(control("ask"))
      await part("status").getByText(/through U13/).waitFor()
      await control("yes").waitFor()
      await button(control("yes"))
      await part("controls").waitFor()
    }
    const details = part("invitation").locator("xpath=ancestor::details[1]")
    await open(details)
  }
  return {page,context,open,button,hook,snapshot,control,part,read,harbor,conditioning,inspect,pathway}
}

async function region(actor,name,expected) {
  const before=await actor.snapshot()
  await actor.open(actor.conditioning)
  const result=await actor.inspect("region","pupil",name,expected ? /Both private directions/ : /No current shared region/)
  assert.equal(!!result,expected)
  await actor.button(actor.control("conditioning-return"))
  assert.deepEqual(await actor.snapshot(),before)
  return result
}

async function ownHarbor(actor, hasFile = false) {
  const {open,harbor,part,control,button,hook}=actor
  const entering=await actor.snapshot()
  await open(harbor)
  const result=part("harbor-result")
  const source=part("harbor-source")
  const status=part("harbor-status")
  assert.equal(await result.textContent(),"")
  await button(control("harbor-list"))
  await status.getByText(/Current signed TURN/).waitFor()
  const list=JSON.parse(await result.textContent())
  assert.ok(!("orderedPassage" in list) && !("looking" in list) && !("region" in list))
  const count=await source.locator("option").count()
  assert.equal(count>0,hasFile)
  let observedTurn=null
  let signedReadKeys=[]
  if(hasFile) {
    await source.selectOption({index:0})
    await button(control("harbor-read"))
    await status.getByText(/chart A/).waitFor()
    const a=JSON.parse(await result.textContent())
    await part("harbor-chart").selectOption("B")
    await button(control("harbor-read"))
    await status.getByText(/chart B/).waitFor()
    const b=JSON.parse(await result.textContent())
    assert.equal(a.term,b.term)
    assert.equal(a.observedTurn,b.observedTurn)
    assert.ok(a.secondXT.corners.length===4 && b.secondXT.corners.length===4)
    for(const value of [a,b]) {
      assert.ok(!("orderedPassage" in value) && !("looking" in value) && !("region" in value))
    }
    observedTurn=a.observedTurn
    signedReadKeys=Object.keys(a).sort()
  }
  await hook.evaluate(el=>{
    const app=window.liveSocket.owner(el).getHook(el).appliance
    const send=app.sendPreference.bind(app)
    app.sendPreference=(event,packet,receive)=>send(event,packet,data=>{
      if(event!=="at-rest-harbor-observation") return receive(data)
      app.sendPreference=send
      window.releaseHarbor=()=>receive(data)
    })
  })
  await button(control(hasFile ? "harbor-read" : "harbor-list"))
  await actor.page.waitForFunction(()=>typeof window.releaseHarbor==="function")
  await button(control("harbor-return"))
  await actor.page.evaluate(()=>window.releaseHarbor())
  assert.equal(await result.textContent(),"")
  assert.ok(await harbor.locator(":scope > summary").evaluate(el=>el===document.activeElement))
  assert.deepEqual(await actor.snapshot(),entering)
  return {initialEmpty:true,eligibleFiledObservations:count,sameTermAcrossCharts:hasFile,observedTurn,
    listKeys:Object.keys(list).sort(),signedReadKeys,orderedResultPresent:false,lateReplyDiscarded:true,exactReturn:true}
}

async function visitingResize(actor) {
  await actor.pathway()
  await actor.button(actor.control("pathway-read"))
  await actor.part("status").getByText(/Signed Pathways/).waitFor()
  const reference=(await actor.part("received").textContent()).match(/visit\/[0-9a-f]{64}/)[0]
  const before=await actor.snapshot()
  await actor.open(actor.part("helmet"))
  await actor.part("helmet-reference").fill(reference)
  await actor.part("helmet-face").selectOption("B")
  await actor.button(actor.control("helmet-arcs"))
  await actor.part("helmet-story").getByText(/visiting/).waitFor()
  const packet=await actor.part("helmet-arc-reading").textContent()
  assert.equal(JSON.parse(packet).story.phase,"visiting")
  const sizes=[]
  for(const viewport of [{width:1280,height:920},{width:390,height:844},{width:844,height:390}]) {
    await actor.page.setViewportSize(viewport)
    await actor.page.waitForFunction(({width,height})=>{
      const raw=document.querySelector("[data-en-helmet-screen]").dataset.reference
      return raw && JSON.parse(raw).screen.join() === [width,height].join()
    },viewport)
    const screen=JSON.parse(await actor.part("helmet-screen").getAttribute("data-reference"))
    assert.ok(screen.near[0][0]<screen.near[1][0])
    assert.equal(await actor.part("helmet-arc-reading").textContent(),packet)
    sizes.push({screen:screen.screen,aperture:screen.aperture})
  }
  assert.ok(new Set(sizes.map(row=>row.aperture.join())).size>1)
  await actor.page.setViewportSize({width:1280,height:920})
  await actor.button(actor.control("helmet-return"))
  assert.deepEqual(await actor.snapshot(),before)
  assert.ok(await actor.part("helmet").locator(":scope > summary").evaluate(el=>el===document.activeElement))
  return {sizes,sameSignedPacket:true,transverseLeftToRight:true,exactReturn:true}
}

try {
  const a=await approach(fixture.teacher,layouts[0])
  if(process.env.PSM_CR099_RESIZE_ONLY==="1") {
    const observation=await visitingResize(a)
    assert.deepEqual(errors,[])
    await writeFile(process.env.PSM_EVIDENCE,JSON.stringify({build,...observation},null,2)+"\n")
    await a.context.close()
  } else {
  const before=await ownHarbor(a)
  const bilateral=await region(a,fixture.pupil,true)
  assert.ok(bilateral.region.eye.passage.area>0)
  assert.equal(bilateral.region.light.passage,null)
  const after=await ownHarbor(a)
  assert.deepEqual(after,before)

  const b=await approach(fixture.pupil,layouts[0])
  const settled=await a.snapshot()
  await region(b,fixture.teacher,true)
  assert.deepEqual(await a.snapshot(),settled)
  assert.equal(await a.part("harbor-result").textContent(),"")
  const independent=await ownHarbor(b)
  assert.equal(independent.orderedResultPresent,false)
  await b.context.close()
  await a.context.close()
  const filedFixture=JSON.parse(await readFile(process.env.PSM_CR058_FIXTURE_FILE,"utf8"))
  const filedActor=await approach(filedFixture.name,layouts[0])
  const filed=await ownHarbor(filedActor,true)
  await filedActor.context.close()
  assert.deepEqual(errors,[])
  await writeFile(process.env.PSM_EVIDENCE,JSON.stringify({build,ownHarbor:before,
    diagnosticPairedEye:bilateral.region.eye.passage.area,diagnosticPairedLight:null,
    sameOwnHarborBeforeAndAfterBilateral:true,unrelatedOtherReadLeftOwnStanding:true,
    separateProfileOwnHarbor:independent, verifiedFiledObservation:filed
  },null,2)+"\n")
  }
}finally{await browser.close()}
