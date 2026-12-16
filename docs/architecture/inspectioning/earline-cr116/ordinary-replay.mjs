import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const profile = process.env.PSM_SYNTHETIC_PROFILE
const passphrase = process.env.PSM_SYNTHETIC_PASSPHRASE
const evidencePath = process.env.PSM_EVIDENCE
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)
assert.ok(profile && passphrase && evidencePath)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
let content = "élan Garden notes and tasks"
const errors = []

async function approach(width, height, input) {
  const context = await browser.newContext({
    viewport: {width, height},
    hasTouch: input === "touch",
    reducedMotion: "reduce"
  })
  const page = await context.newPage()
  page.setDefaultTimeout(18000)
  page.on("pageerror", error => errors.push(error.message))
  const button = control => input === "touch" ? control.tap() : input === "keyboard" ? control.press("Enter") : control.click()
  const id = name => page.locator(`#at-rest-${name}`)
  const open = async details => {
    if (await details.getAttribute("open") === null) await button(details.locator(":scope > summary"))
  }
  assert.equal((await page.goto(entrance)).status(), 200)
  const credentials = page.locator("#steward-credentials")
  const profilePanel = page.locator(".phx-connected #steward-profile")
  await profilePanel.waitFor()
  await open(profilePanel)
  await credentials.locator("#profile_name").fill(profile)
  await credentials.locator("#profile_password").fill(passphrase)
  await Promise.all([
    page.waitForNavigation({waitUntil: "domcontentloaded"}),
    button(credentials.locator('[name="profile[action]"][value="return"]'))
  ])
  await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
  await page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)

  const select = async choice => {
    await open(id("things"))
    await button(id(`choice-${choice}`))
    await id("aperture").and(page.locator(`[data-selected="${choice}"]`)).waitFor()
  }
  await select("ninth-perch")
  const snapshot = () => id("hook").evaluate(el => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    return {standing: app.context.standing, selected: app.context.selected.source,
      receiver: app.context.receiver_revision, view: app.aperture.dataset.view}
  })
  return {page, context, id, open, button, snapshot, input, viewport: [width, height]}
}

async function author(actor) {
  const {id, open, page, button} = actor
  await button(id("groundward-open"))
  const folder = id("groundward")
  await button(folder.getByRole("button", {name: "Garden Situationing", exact: true}))
  await button(folder.getByRole("button", {name: "Garden Notes", exact: true}))
  await id("groundward-source").getByText(/garden-notes\.txt/).waitFor()
  await button(id("groundward-use"))
  await folder.waitFor({state: "hidden"})
  const architecture = id("architecture")
  const arch = (name, value) => architecture.locator(`[data-architecture="${name}"]${value ? `[data-value="${value}"]` : ""}`).filter({visible: true}).first()
  await open(architecture)
  await button(arch("open", "framing"))
  await button(arch("framing-panel", "stringing"))
  await button(id("signed-editor-link"))
  await id("native-string").fill(content)
  await button(id("draft-editor-return"))
  await id("native-string").waitFor({state:"hidden"})
  if (!await arch("stringing-save").isVisible()) {
    await open(architecture)
    if (await arch("open","framing").isVisible()) await button(arch("open","framing"))
    if (!await arch("stringing-save").isVisible()) await button(arch("framing-panel","stringing"))
  }
  await button(arch("stringing-save"))
  await page.waitForFunction(digest => {
    const el = document.querySelector("#at-rest-hook")
    const app = window.liveSocket.owner(el).getHook(el).appliance
    return app.context.restep.prepared?.draft_revision === digest
  }, createHash("sha256").update(content).digest("hex"))

  const panel = id("rooming-fashion")
  const status = panel.locator("[data-rooming-fashion-status]")
  const action = name => button(panel.locator(`[data-rooming-fashion="${name}"]`))
  await open(panel)
  await status.getByText(/ready for the current String/).waitFor()
  await action("one")
  await action("save")
  await status.getByText(/Locality ONE saved/).waitFor()
  await action("poof")
  await status.getByText(/POOFING/).waitFor()
  await action("save")
  await status.getByText(/Locality TWO saved/).waitFor()
  await action("return")
}



async function settled(actor) {
  const aperture = actor.id("aperture")
  await aperture.evaluate(el => new Promise(resolve => {
    let last, same = 0
    const step = () => {
      const view = el.dataset.view
      same = view === last ? same + 1 : 0
      last = view
      if (same >= 6) resolve()
      else requestAnimationFrame(step)
    }
    requestAnimationFrame(step)
  }))
  return actor.snapshot()
}

async function project(actor) {
  const {button, id, open, snapshot} = actor
  await open(id("understage"))
  const entering = await settled(actor)
  const panel = id("docenting").locator("[data-docent-furnishing]")
  const action = name => button(panel.locator(`[data-docent="furnishing-${name}"]`))
  const part = name => panel.locator(`[data-en-${name}]`)
  await action("ask")
  await part("status").getByText(/through U13/).waitFor()
  await action("yes")
  await part("controls").waitFor()
  const undertaking = panel.getByText("Continue the File-backed undertaking",{exact:true})
  if (await undertaking.locator("..").getAttribute("open") === null) await button(undertaking)
  const read = async (pattern, key="start") => {
    await action("undertaking-"+key)
    await part("undertaking-excerpt").getByText(pattern).waitFor()
    return part("undertaking-excerpt").textContent()
  }
  const elect = async (first,count,pattern) => {
    await part("undertaking-first").fill(String(first))
    await part("undertaking-count").fill(String(count))
    return read(pattern,"elect")
  }
  return {read,elect,action,part,entering,leave:async()=>{
    await action("return")
    assert.deepEqual(await settled(actor),entering)
  }}
}

async function outgoing(actor, recipient) {
  const {id, button, open, snapshot} = actor
  await open(id("understage"))
  const standing = await settled(actor)
  const panel = id("docenting").locator("[data-docent-furnishing]")
  const action = name => button(panel.locator(`[data-docent="furnishing-${name}"]`))
  const part = name => panel.locator(`[data-en-${name}]`)
  const field = name => part("ex-"+name)
  const read = async (name, status) => {
    await action("ex-"+name)
    await field("status").getByText(status).waitFor()
  }
  const enter = async () => {
    await open(part("harbor"))
    await open(part("exchange"))
    await field("kind").selectOption("saved")
  }
  const issue = async () => {
    await field("pupil").fill(recipient)
    await read("prepare",/if eligible/)
    await read("hail",/Private Hailing available/)
    assert.ok(await field("invitation").inputValue())
    await read("own",/Looking continues/)
    assert.equal(await field("issued").locator("option").count(),1)
    return field("issued").inputValue()
  }
  await enter()
  await read("own",/No particular/)
  await field("count").fill("7")
  await read("inquire",/Prepared on TWO/)
  await read("fashion",/Looking continues/)
  const first = await issue()
  const current = await issue()
  assert.notEqual(first,current)
  await action("harbor-return")
  assert.deepEqual(await settled(actor),standing)
  await enter()
  await read("own",/Looking continues/)
  assert.equal(await field("issued").inputValue(),current)
  assert.equal(await field("invitation").inputValue(),"")
  await read("recover",/unreturned/)
  const outgoingReadback = JSON.parse(await field("result").textContent())
  assert.equal(outgoingReadback.current,true)
  assert.equal(outgoingReadback.outcome,"unreturned")
  assert.equal(outgoingReadback.hailingReceived,false)
  assert.deepEqual(outgoingReadback.metadata.extent,[1,7])
  assert.ok(!Object.hasOwn(outgoingReadback,"invitation"))
  await read("revoke",/Hailing withdrawn/)
  await read("own",/Looking continues/)
  assert.equal(await field("outbox").isHidden(),true)
  await action("harbor-return")
  assert.deepEqual(await settled(actor),standing)
}

try {
  const desktop = await approach(1280,920,"pointer")
  await author(desktop)
  const first = await project(desktop)
  await first.read(/No NEXT elected/)
  await first.part("undertaking-first").fill("500")
  await first.part("undertaking-count").fill("1")
  await first.action("undertaking-elect")
  await first.part("undertaking-status").getByText(/nonblank interval/).waitFor()
  await first.read(/No NEXT elected/)
  const elected = await first.elect(1,4,/NEXT · marks 1–4 · élan/)
  await first.leave()
  await desktop.context.close()

  const touch = await approach(390,844,"touch")
  const second = await project(touch)
  assert.equal(await second.read(/NEXT · marks 1–4 · élan/),elected)
  await second.leave()
  await touch.context.close()

  const keyboard = await approach(844,390,"keyboard")
  const third = await project(keyboard)
  assert.equal(await third.read(/NEXT · marks 1–4 · élan/),elected)
  await third.leave()
  content = "Observe revised private project notes"
  await author(keyboard)
  const changed = await project(keyboard)
  await changed.read(/No NEXT elected/)
  await changed.part("undertaking-result").getByText(content,{exact:false}).waitFor()
  await changed.leave()
  content = "élan Garden notes and tasks"
  await author(keyboard)
  const restored = await project(keyboard)
  await restored.read(/No NEXT elected/)
  await restored.elect(1,4,/NEXT · marks 1–4 · élan/)
  await restored.leave()
  await keyboard.context.close()

  const sender = await approach(1280,920,"pointer")
  await outgoing(sender,process.env.PSM_CR116_DESTINATION)
  assert.deepEqual(errors,[])
  await writeFile(evidencePath,JSON.stringify({
    build,layouts:["pointer","touch","keyboard"],invalidRangeRefused:true,graphemeExcerpt:true,explicitReelectionOnChange:true,restoredIdenticalTextNeededNewElection:true,
    outgoingSameRangeFreshReference:true,senderReentryWithoutInvitation:true,withdrawalKeepsStanding:true
  }))
} finally { await browser.close() }
