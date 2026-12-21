import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []
async function approach(profile, [width,height]) {
  const context = await browser.newContext({viewport:{width,height}, hasTouch:true, reducedMotion:"reduce"})
  const page = await context.newPage()
  page.setDefaultTimeout(45000)
  page.on("pageerror", error => errors.push(error.message))
  const button = locator => locator.tap()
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
    form.locator('[name="profile[action]"][value="return"]').click()])
  await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"),build)
  await open(page.locator("#at-rest-things"))
  await button(page.locator("#at-rest-choice-ninth-perch"))
  await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
  await open(page.locator("#at-rest-understage"))
  const hook = page.locator("#at-rest-hook")
  const el=id=>page.locator("#at-rest-"+id)
  const arch=(name,value)=>el("architecture").locator(`[data-architecture="${name}"][data-value="${value}"]`).filter({visible:true})
  await open(el("architecture"))
  await button(arch("open","framing"))
  await button(arch("framing-panel","diorama"))
  await button(arch("atlas-focus","cards"))
  const atlas=()=>el("aperture").evaluate(e=>JSON.parse(e.dataset.architectureReading).atlas)
  const cardStart=await atlas()
  assert.equal(cardStart.index,9)
  for(let i=9;i>5;i--) await button(arch("atlas-step","-1"))
  const cut=await atlas()
  assert.match(cut.note,/Table underside 5.462800.*Structural THREE 5.520915.*Finished Table 5.579030.*Passage held/)
  assert.match(cut.note,/full profile 5.361329380 → 5.680500325/)
  const flip=()=>button(el("architecture").locator('[data-architecture="side"]').filter({visible:true}))
  await flip()
  assert.notEqual((await atlas()).face,cut.face)
  assert.match((await atlas()).note,/cb:table stock 5.462800 → 5.579030/)
  await flip()
  assert.deepEqual(await atlas(),cut)
  await button(arch("atlas-step","1"))
  assert.equal((await atlas()).index,6)
  assert.doesNotMatch((await atlas()).note,/cb:table stock/)
  for(let i=6;i<9;i++) await button(arch("atlas-step","1"))
  assert.deepEqual(await atlas(),cardStart)
  await button(el("architecture").locator('[data-architecture="atlas-return"]').filter({visible:true}))
  await button(arch("framing-panel","on-on"))
  await page.waitForFunction(()=>JSON.parse(document.querySelector("#at-rest-aperture").dataset.view).center.join(",")==="3,2,-1.05")
  await el("canvas").scrollIntoViewIfNeeded()
  const read=()=>el("aperture").evaluate(e=>JSON.parse(e.dataset.architectureReading))
  const before=await read()
  const snapshot=()=>hook.evaluate(e=>{
    const app=window.liveSocket.owner(e).getHook(e).appliance
    return [app.context.standing,app.context.receiver_revision,app.aperture.dataset.view]
  })
  const prior=await snapshot()
  const [left,right]=await hook.evaluate(e=>{
    const app=window.liveSocket.owner(e).getHook(e).appliance
    const bounds=app.canvas.getBoundingClientRect()
    return app.architecture.source.on_on.bar.endpoints.map(point=>{
      const p=app.camera.position.clone().fromArray(point).project(app.camera)
      return [bounds.left+(1+p.x)*bounds.width/2,bounds.top+(1-p.y)*bounds.height/2]
    })
  })
  const point=(id,delta=0)=>{
    const t=(id === 1 ? .2 : .8)+delta/6
    return {id,x:left[0]+t*(right[0]-left[0]),y:left[1]+t*(right[1]-left[1])}
  }
  const cdp=await context.newCDPSession(page)
  const touch=(type,...touchPoints)=>cdp.send("Input.dispatchTouchEvent",{type,touchPoints})
  const caption=await el("caption").textContent()
  const waitPair=async(l,r)=>{
    await page.waitForFunction(([l,r])=>{
      const pair=JSON.parse(document.querySelector("#at-rest-aperture").dataset.architectureReading).pair
      return pair && pair.contacts[0].delta===l && pair.contacts[1].delta===r
    },[l,r],{timeout:8000})
    const {pair}=await read()
    assert.equal(pair.registration.width,null)
    assert.equal(pair.registration.station_arrival,null)
    assert.ok(pair.registration.residual<1e-10)
    assert.match(await el("architecture-status").textContent(),/Bar margin.*WIDTH unelected.*Same grip references/)
    assert.equal(pair.common,(l+r)/2)
    assert.equal(pair.wedging.binding.phase,"regarding")
    assert.deepEqual(pair.wedging.contacts.map(c=>c.id),pair.contacts.map(c=>c.id))
    assert.ok(Math.abs(pair.wedging.separation-4*Math.abs(Math.sin(Math.PI*(r-l)/20)))<1e-10)
    assert.equal(pair.wedging.stock_contact,null)
    assert.equal(pair.differential,(r-l)/2)
    assert.notEqual(pair.contacts[0].id,pair.contacts[1].id)
    assert.equal(pair.subject.turn,0)
    assert.equal(pair.subject.pocket,process.env.PSM_PAIR_POCKET || "rooming:pretend/01/pocketing/01")
    assert.equal(pair.registration.cuts===null,l!==r)
    assert.match(await el("architecture-status").textContent(),/PRETEND/)
    assert.match(await el("caption").textContent(),/PRETEND/)
    if(l||r) assert.notDeepEqual(pair.corners,pair.prior)
    if(!l) assert.deepEqual([pair.corners[0],pair.corners[3]],[pair.prior[0],pair.prior[3]])
    if(!r) assert.deepEqual(pair.corners.slice(1,3),pair.prior.slice(1,3))
    return pair
  }
  for(const [l,r] of [[1,1],[-1,-1],[1,-1],[0,1],[-1,0]]){
    if(l===0) {
      await touch("touchStart",point(2))
      await touch("touchStart",point(2),point(1))
    } else await touch("touchStart",point(1),point(2))
    await waitPair(0,0)
    await touch("touchMove",point(1,l),point(2,r))
    await waitPair(l,r)
    await touch(l===0?"touchCancel":"touchEnd")
    assert.deepEqual(await read(),before)
    assert.equal(await el("caption").textContent(),caption)
    assert.deepEqual(await snapshot(),prior)
  }
  // Lost capture on either side cancels both and leaves the ordinary purchase reusable.
  for(const side of [0,1]){
    await touch("touchStart",point(1),point(2))
    await waitPair(0,0)
    await hook.evaluate((e,i)=>{
      const app=window.liveSocket.owner(e).getHook(e).appliance
      app.aperture.releasePointerCapture(app.onOnDrag.pair[i].id)
    },side)
    await touch("touchMove",point(1,1),point(2,1))
    await touch("touchEnd")
    assert.deepEqual(await read(),before)
    assert.deepEqual(await snapshot(),prior)
  }
  // A single drag still elects a station. Return also works from the keyboard.
  const start=point(1), finish=point(1,1)
  await page.mouse.move(start.x,start.y)
  await page.mouse.down()
  await page.mouse.move(finish.x,finish.y)
  await page.mouse.up()
  await el("on-on-sound").and(page.locator(":enabled")).waitFor()
  assert.equal((await read()).readback.station,1)
  await el("on-on-return").press("Enter")
  await el("on-on-sound").and(page.locator(":disabled")).waitFor()
  assert.deepEqual(await snapshot(),prior)
  await context.close()
  console.log(width,"paired preview and Return passed")
}
try {
  const profile=(await readFile(process.env.PSM_PAIR_PROFILE,"utf8")).trim()
  for(const layout of [[1280,920],[390,844]]) await approach(profile,layout)
  assert.deepEqual(errors,[])
} finally {
  await browser.close()
}
