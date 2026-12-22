// Read retained synthetic receipts in both directions. Browser actions follow CR-094's ordinary pathways.
import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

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
  page.setDefaultTimeout(45000)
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
      view:app.aperture.dataset.view, source:app.context.selected?.source}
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

async function regard(actor,face,reference="") {
  const {part,button,control,open}=actor
  await open(actor.page.locator("#at-rest-understage"))
  await open(part("helmet"))
  await part("helmet-reference").fill(reference)
  await part("helmet-face").selectOption(face)
  await button(control("helmet-arcs"))
  await part("helmet-arcs-status").getByText(/Chart |Choose B/).waitFor()
  const result=await part("helmet-arc-reading").textContent()
  if(!result) {
    assert.match(await part("helmet-arcs-status").textContent(),/Choose B/)
    return null
  }
  const {story,condition}=JSON.parse(result)
  if (story?.phase === "prepared") {
    assert.equal(condition.requested,false)
    assert.equal(condition.buttoned,true)
    await button(control("helmet-request"))
    await part("helmet-condition").getByText(/Cup UP OVER Horn/).waitFor()
    const preview=JSON.parse(await part("helmet-arc-reading").textContent())
    assert.deepEqual(preview.story,story)
    assert.equal(preview.condition.twist.degrees,180)
    assert.equal(preview.condition.twist.applied,false)
  } else assert.equal(condition,null)
  if (story?.phase === "visiting") {
    const wedging=story.optics.wedging
    assert.ok(wedging.inverse < 1e-9)
    assert.ok(wedging.offices.eye.sight.ordered)
    assert.deepEqual(wedging.offices.eye.sight.reverse,["eighth","far","near","seventh"])
    assert.equal(wedging.offices.light.sight,null)
    const size=actor.page.viewportSize()
    const screen=async()=>JSON.parse(await part("helmet-screen").getAttribute("data-reference"))
    const first=await screen()
    for(const next of [{width:390,height:844},{width:844,height:390},size]) {
      await actor.page.setViewportSize(next)
      await actor.page.waitForFunction(({width,height})=>{
        const value=document.querySelector("[data-en-helmet-screen]").dataset.reference
        return value && JSON.parse(value).screen.join() === [width,height].join()
      },next)
      const view=await screen()
      assert.ok(view.near[0][0]<view.near[1][0])
      if (next.width!==size.width) assert.notDeepEqual(view.aperture,first.aperture)
      assert.equal(await part("helmet-arc-reading").textContent(),result)
    }
  }
  if (story) {
    const original=await actor.snapshot()
    await part("helmet-path").selectOption("story")
    await button(control("helmet-point"))
    await part("helmet-position").getByText(/station 1/).waitFor()
    if(story.seventh) {
      await button(control("helmet-later"))
      await part("helmet-position").getByText(/station 2/).waitFor()
    }
    await button(control("helmet-withdraw"))
    await actor.page.waitForFunction(view=>document.querySelector("#at-rest-aperture").dataset.view===view,original.view)
    assert.deepEqual(await actor.snapshot(),original)
  }
  await button(control("helmet-return"))
  assert.equal(await part("helmet-arc-reading").textContent(),"")
  assert.ok(await part("helmet").locator(":scope > summary").evaluate(el=>document.activeElement===el))
  return story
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

async function offer(actor,name,source) {
  await actor.open(actor.conditioning)
  await actor.read("acquired").check()
  await actor.read("paired").check()
  const prepared=await actor.inspect("preview","pupil",name,/Prepared locally/)
  assert.equal(prepared.derivative.course.order,source.order)
  assert.equal(prepared.derivative.paired,true)
  await actor.button(actor.control("conditioning-offer"))
  await actor.read("status").getByText(/Invitation ready/).waitFor()
  const token=await actor.read("invitation").inputValue()
  await actor.button(actor.control("conditioning-return"))
  return {token,id:prepared.derivative.id}
}

async function receive(actor,name,{token,id},source) {
  await actor.open(actor.conditioning)
  const hailed=await actor.inspect("regard","invitation",token,/Available private Hailing/)
  assert.equal(hailed.derivative,undefined)
  assert.match(hailed.scope,/common EIGHTH/)
  await actor.button(actor.control("conditioning-return"))
  await region(actor,name,false)
  await actor.pathway()
  await actor.part("invitation").fill(token)
  await actor.button(actor.control("pathway-receive"))
  await actor.part("received").getByText(new RegExp(id)).waitFor()
  await actor.open(actor.conditioning)
  assert.equal(await actor.inspect("regard","invitation",token,/Recover the authenticated ROOMING/),null)
  await actor.button(actor.control("conditioning-return"))
  const story=await regard(actor,"B","visit/"+id)
  for(const key of ["order","count","term","road","standing","seventh","signed","turn"]) assert.deepEqual(story[key],source[key],key)
  return {hailing: hailed.scope, term: story.term, count: story.count, turn: story.turn, order: story.order}
}


async function material(actor) {
  return actor.hook.evaluate(el => {
    const state = window.liveSocket.owner(el).getHook(el).appliance.context
    const acquired = state.restep.acquired
    return {turn: acquired.turn, material: acquired.material, marks: acquired.marks,
      standingTurn: state.standing.turn}
  })
}

try {
  const b = await approach(fixture.pupil, layouts[1])
  const a = await approach(fixture.teacher, layouts[0])
  const [enterB, enterA] = await Promise.all([material(b), material(a)])
  if (process.env.PSM_CHECK_PERSISTED === "1") {
    const fromB = await region(b, fixture.teacher, true)
    const fromA = await region(a, fixture.pupil, true)
    assert.equal(fromA.outward, fromB.inward)
    assert.equal(fromA.inward, fromB.outward)
    assert.deepEqual(await material(b), enterB)
    assert.deepEqual(await material(a), enterA)
    assert.equal(fromA.region.eye.passage.area, fromB.region.eye.passage.area)
    assert.deepEqual(errors, [])
    await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({
      build, bothReceiptsRecovered:true, materialUnchanged:true, bothReadFromOwnProfiles:true,
      area:fromA.region.eye.passage.area, outwardA:fromA.outward, outwardB:fromB.outward
    }))
  } else {
    const localB = await regard(b, "B")
    const localA = await regard(a, "B")
    assert.equal(enterA.turn, 1)
    assert.equal(enterB.turn, 1)
    assert.equal(enterA.marks.count, 31)
    assert.equal(enterB.marks.count, 17)
    assert.notEqual(localA.term, localB.term)

    await region(b, "synthetic-unbound-comparison", false)
    await region(b, fixture.teacher, false)
    await region(a, fixture.pupil, false)
    const ba = await offer(b, fixture.teacher, localB)
    await region(a, fixture.pupil, false)
    const incomingA = await receive(a, fixture.pupil, ba, localB)
    await region(a, fixture.pupil, false)
    await region(b, fixture.teacher, false)
    const ab = await offer(a, fixture.pupil, localA)
    const incomingB = await receive(b, fixture.teacher, ab, localA)
    const fromB = await region(b, fixture.teacher, true)
    const fromA = await region(a, fixture.pupil, true)
    assert.equal(fromA.outward, fromB.inward)
    assert.equal(fromA.inward, fromB.outward)
    const areaA = fromA.region.eye.passage.area
    const areaB = fromB.region.eye.passage.area
    assert.ok(areaA > 0 && Math.abs(areaA - areaB) < 1e-9)
    assert.equal(fromA.region.light.passage, null)

    for (const [actor, expected] of [[b, enterB], [a, enterA]]) {
      assert.deepEqual(await material(actor), expected)
      await actor.page.reload()
      await actor.page.waitForFunction(() => {
        const el = document.querySelector("#at-rest-hook")
        return el && window.liveSocket?.isConnected() &&
          window.liveSocket.owner(el)?.getHook(el)?.appliance?.context?.restep?.acquired
      })
      assert.deepEqual(await material(actor), expected)
    }
    assert.deepEqual(errors, [])
    await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({build,
      local: {A:{term:localA.term,count:localA.count}, B:{term:localB.term,count:localB.count}},
      order: ["B approaches", "A approaches", "B offers to A", "A elects",
        "A offers to B", "B elects", "both read the common region", "both reload"],
      controls: {absentCounterpartRefused:true, unelectedRefused:true, oneWayRefused:true,
        exactReturn:true, bothReloaded:true, materialUnchanged:true},
      received: {A:incomingA,B:incomingB},
      shared:{A:{outward:fromA.outward,inward:fromA.inward,area:areaA},
        B:{outward:fromB.outward,inward:fromB.inward,area:areaB}, light:null}
    },null,2))
  }
} finally {
  await browser.close()
}
