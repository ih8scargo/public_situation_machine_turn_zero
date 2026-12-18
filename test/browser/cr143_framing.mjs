import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_CR109_FIXTURE_FILE, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []

async function approach(profile, [width,height,input]) {
  const context = await browser.newContext({viewport:{width,height}, hasTouch:input === "touch", reducedMotion:"reduce"})
  const page = await context.newPage()
  page.setDefaultTimeout(60000)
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

  const hook = page.locator("#at-rest-hook")
  return {context,page,button,open,hook}
}

const bar=fixture.bar
const checks=[]
try {
 for(const layout of [[1280,920,"pointer"],[390,844,"touch"],[844,390,"keyboard"]]){
  const {context,hook}=await approach(fixture.visitor,layout)
  const result=await hook.evaluate(async(el,bar)=>{
    const app=window.liveSocket.owner(el).getHook(el).appliance
    const send=p=>new Promise(r=>app.sendPreference("at-rest-on-on",p,r))
    const snapshot=()=>JSON.stringify([app.context.standing.turn,app.context.restep,el.closest("main").dataset.encompassingContext])
    const before=snapshot()
    let state=await send({operation:"begin"})
    if(!state.token) throw Error(state.refusal)
    const opening=state.token
    state=await send({operation:"move",side:"A",source:bar.source,point:bar.center,station:1,token:opening})
    if(!state.token) throw Error(state.refusal)
    const attempt=(action,value)=>send({operation:"closure",action,value,token:state.token})
    const stale=await send({operation:"closure",action:"begin",token:opening})
    state=await attempt("begin")
    if(!state.token) throw Error(state.refusal)
    const first=state.closure.fit
    const {support,shared}=state.closure.receiving_boundary
    const piece=support.machine_piece
    if(piece.appointment!=="Constitutioning Human Machine Piece" || piece.signed_loaded_purchase!==null ||
      piece.installed_screen!==null || piece.mounted_ray_light_width!==null || support.receipt!==null)
      throw Error("Machine Piece standing")
    const aperture = piece.aperture_widths.faces
    const widths = [aperture.near.width, aperture.far.width, aperture.monitor_near.width, aperture.reliable_four.width]
    if(widths.some((width,i)=>Math.abs(width-[1.6,1.6,2.4,4][i])>1e-9) ||
      aperture.near.native_depth>=aperture.far.native_depth || aperture.far.native_depth>=aperture.monitor_near.native_depth)
      throw Error("NEAR, FAR, Monitor stock and reliable FOUR must read their own faces")
    if(shared.separation!==0 || shared.ceiling.receiving_normal.a[1]!==-1 ||
      shared.flooring.receiving_normal.a[1]!==1) throw Error("opposite boundary facings")
    const variants=[]
    for (const relation of ["within","alongside"]) for(const incoming of ["first","second"]) {
      state=await attempt("arrange",relation)
      if(!state.token||state.closure.sequence) throw Error(state.refusal||"carry")
      state=await attempt("fit",incoming)
      if(!state.token) throw Error(state.refusal)
      const {sequence:s}=state.closure
      const {standing,approaching,parent}=s.pocketing
      if(standing!==piece.binding.pocket || (relation==="within" ? (parent!==standing || approaching!==null) :
        (parent!==null || !approaching || approaching===standing))) throw Error("Pocketing scope")
      if(s.framing.footings.extent.footing!==3 || s.framing.footings.extent.framing!==6 ||
        s.framing.next_footing.address!==s.incoming.address || s.framing.next_footing.receipt!==null)
        throw Error("prepared next Footing")
      if(s.cob.from!==0 || s.cob.retained!==null || s.cob.release!==null || s.cob.following.debit!==null || s.cob.outstanding!==(relation==="within") || (s.cob.prior_pocket===s.cob.toward)!==s.cob.outstanding) throw Error("held COB")
      const denied=await attempt("entry")
      variants.push({relation:s.arrangement,carrier:s.incoming.address,prior:s.standing.address,
        margins:s.sweep.bore_margins,interval:s.trial_neighbour.contact_interval,
        mounted:s.trial_neighbour.installed_clear,receipt:s.receipt,refused:denied.refusal?.includes("Machine Piece"),
        pocketing:s.pocketing, footings:s.framing.footings.extent})
    }
    const back=await send({operation:"return",token:state.token})
    return {variants,turn:app.context.standing.turn,unchanged:before===snapshot(),returned:back.returned,stale:!!stale.refusal,
      floor:first.floor, ceiling:shared.ceiling.a, approachingFloor:shared.flooring.a,
      piece:{appointment:piece.appointment,purchase:piece.signed_loaded_purchase,aperture:piece.aperture_widths}}
  },bar)
  assert.equal(result.turn,0)
  assert.ok(result.stale&&result.returned&&result.unchanged)
  for(const row of result.variants){
    assert.notEqual(row.carrier,row.prior)
    assert.equal(!!row.interval,row.relation==="within")
    assert.equal(row.mounted,null)
    assert.equal(row.receipt,null)
    assert.ok(row.refused&&row.margins.every(m=>m>0))
  }
  checks.push({layout,...result})
  console.log(layout[2])
  await context.close()
 }
 assert.deepEqual(errors,[])
 await writeFile(process.env.PSM_EVIDENCE,JSON.stringify({build,checks}))
} finally{await browser.close()}
