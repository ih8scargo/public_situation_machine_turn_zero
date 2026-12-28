import assert from "node:assert/strict"
import {mkdir, readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_REGISTER_PROFILES, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []
const captures = process.env.PSM_REGISTER_CAPTURE
if (captures) await mkdir(captures, {recursive:true})

async function enter(profile, method, viewport) {
  const hasTouch = method === "touch"
  const ctx = await browser.newContext({
    viewport,
    hasTouch, reducedMotion: "reduce"
  })
  const page = await ctx.newPage()
  await page.route("**/phoenix/live_reload/**", route => route.abort())
  await page.routeWebSocket(/\/phoenix\/live_reload\//, socket => socket.close())
  page.setDefaultTimeout(90000)
  page.on("pageerror", error => {
    errors.push(error.message)
    console.error(error.message)
  })
  const press = (el, options) => method === "keyboard" ? el.press("Enter", options) :
    method === "touch" ? el.tap(options) : el.click(options)
  const details = async (el, options) => {
    if (await el.getAttribute("open", options) === null) await press(el.locator(":scope > summary"), options)
  }
  const reveal = async (el, target) => {
    for (let attempt = 0; attempt < 5; attempt++) {
      try {
        if (await target.isVisible()) return
        await details(el, {timeout: 4000})
        await target.waitFor({state: "visible", timeout: 2000})
        return
      } catch (error) {
        if (error.name !== "TimeoutError" || attempt === 4) throw error
      }
    }
  }
  assert.equal((await page.goto(entrance)).status(), 200)
  await page.waitForTimeout(2100)
  const form = page.locator("#steward-credentials")
  await reveal(page.locator(".phx-connected #steward-profile"), form.locator("#profile_name"))
  await form.locator("#profile_name").fill(profile)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await form.locator('[name="profile[action]"][value="return"]').click({noWaitAfter:true})
  await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
  const ninth = page.locator("#at-rest-choice-ninth-perch")
  await reveal(page.locator("#at-rest-things"), ninth)
  await press(ninth)
  await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
  const snapshot = () => page.locator("#at-rest-hook").evaluate(node => {
    const app = window.liveSocket.owner(node).getHook(node).appliance
    return {standing: app.context.standing, restep: app.context.restep, native: app.context.native_iii,
      selected: app.context.selected, view: app.aperture.dataset.view,
      markers: ["door-one-current-regard", "door-one-held-cross"].map(name => Boolean(app.scene?.getObjectByName(name)))}
  })
  return {ctx, page, snapshot, press, reveal}
}

try {
  if (fixture.successor) {
    const {ctx,page,press,snapshot,reveal} = await enter(fixture.successor,"pointer",{width:1280,height:920})
    const before = await snapshot()
    assert.ok(before.native.successor, "Fresh authored first receipt must expose a successor")
    const card=id=>page.locator("#ninth-course-"+id)
    await press(card("open"))
    const rows=[]
    for(const chart of ["A","B"]){
      if(chart==="B") await press(card("reciprocal"))
      for(const ordinal of (chart==="A"?[0,1,2,3,4,5,6,7,8,9]:[9,8,7,6,5,4,3,2,1,0])){
        await card("card").selectOption(String(ordinal))
        await page.waitForFunction(([n,c])=>{const r=JSON.parse(document.querySelector("[data-ninth-course]").dataset.reading||"null");return r?.ordinal===n&&r.chart===c},[ordinal,chart])
        const r=JSON.parse(await page.locator("[data-ninth-course]").getAttribute("data-reading"))
        const g=r.standing_geometry
        if([2,5,9].includes(ordinal)) assert.equal(g.closing_register.floor.length,12)
        if([2,5,9].includes(ordinal)) assert.equal(g.seat_contact.patches.L.supported_occurrence,null)
        if([2,5,9].includes(ordinal)) assert.equal(g.seat_contact.prepared.fifth_point,null)
        assert.deepEqual((await snapshot()).native.receipt,before.native.receipt)
        assert.ok(Object.hasOwn(r.nav_regard,"cob_course"))
        assert.equal(r.nav_regard.cob_course,null)
        assert.match(r.nav_regard.cob_refusal,/ordered COB course/)
        rows.push({ordinal,chart,card:r.card,cob_course:r.nav_regard.cob_course,refusal:r.nav_regard.cob_refusal,
          closing:Object.keys(g?.closing_register||{}),patch:g?.seat_contact.patches.L.supported_occurrence,installed:g?.seat_contact.prepared.highest_installed,
          fifth:g?.seat_contact.prepared.fifth_point,firstEqual:true})
      }
    }
    await press(card("return"))
    await card("sign").waitFor({state:"hidden"})
    assert.deepEqual((await snapshot()).native.receipt,before.native.receipt)
    console.log("CARDS",JSON.stringify(rows))
    const panel = page.locator("#at-rest-native-iii")
    const action = name => panel.locator(`[data-native-iii="${name}"]:visible:enabled`)
    await reveal(panel,action("successor"))
    await page.locator("#at-rest-successor-u").fill("0.12")
    await page.locator("#at-rest-successor-v").fill("-0.08")
    await press(action("successor"))
    await press(action("lock"))
    await action("unlock").waitFor()
    assert.ok((await snapshot()).native.token)
    await press(action("unlock"))
    await action("unlock").waitFor({state:"hidden"})
    const free=await snapshot()
    assert.ok(!free.native.token && !free.native.successor_receipt)
    assert.deepEqual(free.native.receipt,before.native.receipt)
    console.log("released",free.native.phase,!!free.native.successor_pending)
    await press(action("return"))
    await page.waitForTimeout(1100)
    const back=await snapshot()
    console.log(JSON.stringify({build,phase:back.native.phase,first:!!back.native.receipt,pending:!!back.native.successor_pending,second:!!back.native.successor_receipt,turn:back.standing.turn}))
    assert.ok(!back.native.successor_receipt && !back.native.token)
    assert.equal(back.standing.turn,before.standing.turn)
    assert.deepEqual(back.native.receipt,before.native.receipt)
    assert.ok(!back.native.successor_pending)
    await reveal(panel,action("successor"))
    await page.locator("#at-rest-successor-u").fill("0.12")
    await page.locator("#at-rest-successor-v").fill("-0.08")
    await press(action("successor"))

    await press(action("lock"))
    await press(action("confirm"))
    await page.waitForFunction(() => {
      const node = document.querySelector("#at-rest-hook")
      return window.liveSocket?.owner(node)?.getHook(node)?.appliance?.context.native_iii?.successor_receipt
    })
    const after = await snapshot()
    console.log("FOCUS",await page.evaluate(()=>[document.activeElement.tagName,document.activeElement.id]))
    assert.equal(after.native.receipt.pocket,"rooming:pretend/01/pocketing/01")
    assert.deepEqual(after.native.receipt,before.native.receipt)
    assert.equal(after.native.successor_receipt.source,"rooming:pretend/01/pocketing/02")
    assert.deepEqual(after.native.successor_receipt.address,[0.12,-0.08])
    assert.equal(after.standing.turn,before.standing.turn)
    assert.deepEqual(after.restep?.acquired,before.restep?.acquired)
    console.log(JSON.stringify({build,ordinaryOwnSuccessor:true,firstReceiptRetained:true,turn:after.standing.turn}))
    await ctx.close()
  }
  assert.deepEqual(errors,[])
} finally {
  await browser.close()
}
