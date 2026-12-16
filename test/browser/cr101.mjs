import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_CR101_FIXTURE_FILE, "utf8"))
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
  const part = key => panel.locator(`[data-en-${key}]`)
  const field = key => part("ex-"+key)
  const send = data => hook.evaluate((el,data)=>new Promise(resolve=>{
    const app=window.liveSocket.owner(el).getHook(el).appliance
    app.sendPreference("at-rest-harbor-exchange",{source:app.context.selected.source,purpose:"harbor-regard",...data},resolve)
  }),data)
  const enter = async () => {
    await open(part("harbor"))
    await open(part("exchange"))
  }
  const leave = async () => {
    await button(control("harbor-return"))
    assert.equal(await field("result").textContent(),"")
    assert.equal(await field("invitation").inputValue(),"")
    assert.ok(await part("harbor").locator(":scope > summary").evaluate(el=>document.activeElement===el))
  }
  const act = async (key,pattern) => {
    await button(control("ex-"+key))
    await field("status").getByText(pattern).waitFor()
    const value=await field("result").textContent()
    return value && JSON.parse(value)
  }
  return {field,act,enter,leave,control,send,page,context,part,snapshot,hook,button}
}

const empty=/No particular/
const area=/native square units/
const refused=/unavailable/
const issued=/Private Hailing available/
const preview=/Only these particulars/
const received=/Private Regard/
const evidence=[]
try {
  const a=await approach(fixture.teacher,layouts[0])
  const b=await approach(fixture.visitor,layouts[1])
  const before=await a.snapshot(), entering=await b.snapshot()
  assert.equal(before.standing.turn,1)
  assert.equal(entering.standing.turn,0)
  await a.enter()
  const restart = process.env.PSM_RESTART_REFERENCE
  if (process.env.PSM_RESUME && restart) {
    const restored=await a.act("own",area)
    assert.equal(restored.selected.reference,await readFile(restart,"utf8"))
    assert.equal(restored.selected.particular,"repeated")
    await a.act("end",empty)
  } else if (process.env.PSM_RESUME) {
    const current=await a.send({action:"own",kind:"acquired",chart:"A"})
    if (current.harbor.selected) {
      await a.act("own",area)
      await a.act("end",empty)
    }
  }
  const initial=await a.act("own",empty)
  assert.equal(initial.offices,null)
  await a.field("start").fill("3")
  await a.field("count").fill("8")
  const selected=await a.act("fashion",area)
  assert.deepEqual(selected.order,["eye","light"])
  assert.equal(selected.selected.particular,"repeated")
  assert.ok(selected.offices.eye.area > 0 && !selected.offices.light)
  assert.ok(Math.abs(selected.support.area-.2112)<1e-9)
  assert.equal(selected.support.attachment,null)
  await a.leave()
  assert.deepEqual(await a.snapshot(),before)
  await a.enter()
  assert.deepEqual(await a.act("own",area),selected)
  await a.part("harbor-chart").selectOption("B")
  const signed=await a.act("own",area)
  assert.equal(signed.source,selected.source)
  assert.deepEqual(signed.offices.eye.polygon,selected.offices.eye.polygon)
  assert.notDeepEqual(signed.offices.eye.signed,selected.offices.eye.signed)
  const offer=async()=>{
    await a.field("pupil").fill(fixture.visitor)
    const proposed=await a.act("prepare",preview)
    assert.equal(proposed.particular,"repeated")
    assert.deepEqual(Object.keys(proposed).sort(),["bearing","extent","file","particular","phase","pocket","purpose","reference","turn"])
    assert.deepEqual(Object.keys(proposed.file).sort(),["id","revision"])
    await a.act("hail",issued)
    return {invitation:await a.field("invitation").inputValue(),proposed}
  }
  const {invitation,proposed}=await offer()
  await b.enter()
  assert.ok((await a.send({action:"metadata",invitation})).refusal)
  for(const request of [{action:"respond",answer:"returned"},{action:"metadata",purpose:"situation-pathway"},{action:"metadata",source:"wrong"}]) {
    assert.ok((await b.send({...request,invitation})).refusal)
  }
  const material=await b.hook.evaluate((el,invitation)=>new Promise(resolve=>{
    const app=window.liveSocket.owner(el).getHook(el).appliance
    app.sendPreference("at-rest-situation-pathway",{source:app.context.selected.source,action:"receive",invitation},resolve)
  }),invitation)
  assert.ok(material.refusal)
  await b.field("invitation").fill(invitation)
  const reading=await b.act("metadata",received)
  assert.deepEqual(reading.metadata,proposed)
  assert.deepEqual(reading.order,["light","eye"])
  assert.notDeepEqual(reading.visitor.eye,reading.visitor.light)
  await b.leave()
  assert.deepEqual(await b.snapshot(),entering)
  await a.act("outcome",/unreturned/)
  // Hold an actual server reply across Return, then deliver it late.
  await b.enter()
  await b.field("invitation").fill(invitation)
  await b.hook.evaluate(el=>{
    const app=window.liveSocket.owner(el).getHook(el).appliance
    const send=app.sendPreference
    app.sendPreference=function(event,data,done) {
      if (event==="at-rest-harbor-exchange" && data.action==="metadata") {
        app.sendPreference=send
        return send.call(app,event,data,r=>{window.deliverHarbor=()=>done(r)})
      }
      return send.call(app,event,data,done)
    }
  })
  await b.button(b.control("ex-metadata"))
  await b.page.waitForFunction(()=>!!window.deliverHarbor)
  await b.leave()
  await b.page.evaluate(()=>window.deliverHarbor())
  assert.equal(await b.field("result").textContent(),"")
  assert.equal(await b.field("answer").isHidden(),true)
  assert.deepEqual(await b.snapshot(),entering)
  await b.enter()
  const first=await b.send({action:"metadata",invitation})
  assert.ok(first.ticket)
  await b.send({action:"return"})
  assert.ok((await b.send({action:"respond",ticket:first.ticket,invitation,answer:"returned"})).refusal)
  await b.field("invitation").fill(invitation)
  await b.act("metadata",received)
  await b.act("declined",/· declined/)
  await a.act("outcome",/· declined/)
  assert.ok((await b.send({action:"metadata",invitation})).refusal)
  const withdrawn=await offer()
  await a.act("withdraw",/withdrawn/)
  assert.ok((await b.send({action:"metadata",invitation:withdrawn.invitation})).refusal)
  const stale=await offer()
  await b.field("invitation").fill(stale.invitation)
  await b.act("metadata",received)
  await a.field("count").fill("7")
  assert.ok(await a.field("address").isHidden())
  const replacement=await a.act("fashion",area)
  assert.equal(replacement.selected.particular,"repeate")
  assert.notEqual(replacement.occasion,selected.occasion)
  assert.ok((await a.send({action:"end",kind:"acquired",chart:"B",binding:selected.source,occasion:selected.occasion})).refusal)
  await b.act("returned",refused)
  await a.act("end",empty)
  await a.field("count").fill("8")
  await a.act("fashion",area)
  assert.ok((await b.send({action:"metadata",invitation:stale.invitation})).refusal)
  const last=await offer()
  await b.field("invitation").fill(last.invitation)
  await b.act("metadata",received)
  await b.act("returned",/· returned/)
  await a.act("outcome",/· returned/)
  await b.field("kind").selectOption("saved")
  await b.act("own",empty)
  await b.field("bearing").selectOption("need-for-provision")
  const saved=await b.act("fashion",/No qualified acquired section/)
  assert.equal(saved.selected.bearing,"need-for-provision")
  assert.equal(saved.offices,null)
  await b.act("end",empty)
  await b.leave()
  assert.deepEqual(await b.snapshot(),entering)
  await a.leave()
  await a.enter()
  const final=await a.act("own",area)
  assert.deepEqual(final.offices,selected.offices)
  await a.act("end",empty)
  await a.leave()
  assert.deepEqual(await a.snapshot(),before)
  evidence.push({eye:selected.offices.eye.area,light:selected.offices.light,sail:selected.support.area,
    gap:selected.support.signed_gap,inverse:selected.support.inverse,retained:true,unreturned:true,
    lateReplyDiscarded:true,wrongPurpose:true,prematureRefused:true,declined:true,withdrawn:true,sourceChanged:true,returned:true,visitorTurn:entering.standing.turn})
  await a.context.close()
  await b.context.close()
  const k=await approach(fixture.teacher,layouts[2])
  await k.enter()
  await k.act("own",empty)
  if (restart && !process.env.PSM_RESUME) {
    await k.field("start").fill("3")
    await k.field("count").fill("8")
    const kept=await k.act("fashion",area)
    await writeFile(restart,kept.selected.reference,{mode:0o600})
  }
  await k.leave()
  await k.context.close()
  const f=await approach(fixture.filed,layouts[2])
  const frame=await f.snapshot()
  await f.enter()
  await f.button(f.control("harbor-list"))
  await f.part("harbor-status").getByText(/Elect an appointed File/).waitFor()
  await f.field("kind").selectOption("filed")
  assert.ok((await f.send({action:"own",kind:"filed",chart:"B",reference:"wrong"})).refusal)
  const filed=await f.act("own",empty)
  assert.equal(filed.kind,"filed")
  const confirmed=await f.act("fashion",area)
  assert.equal(confirmed.selected.particular,"F")
  await f.act("end",empty)
  await f.leave()
  assert.deepEqual(await f.snapshot(),frame)
  evidence.push({filed:true,wrongFileRefused:true,staleWithdrawalRefused:true,replacement:true,
    restartVerified:!!(restart && process.env.PSM_RESUME),filedEye:confirmed.offices.eye?.area??null,
    filedLight:confirmed.offices.light?.area??null})
  assert.deepEqual(errors,[])
  await writeFile(process.env.PSM_EVIDENCE,JSON.stringify({build,evidence}))
} finally {await browser.close()}
