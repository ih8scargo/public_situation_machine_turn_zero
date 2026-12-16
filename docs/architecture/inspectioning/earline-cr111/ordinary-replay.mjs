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
const content = "Synthetic project: plan a Garden Notes work session."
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
  await open(page.locator("#steward-profile"))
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


async function follow(actor, authorize) {
  const {button, id, open, snapshot} = actor
  const entering = await snapshot()
  assert.equal(entering.standing.turn, 0)
  await open(id("understage"))
  const panel = id("docenting").locator("[data-docent-furnishing]")
  const action = name => button(panel.locator(`[data-docent="furnishing-${name}"]`))
  const piece = name => panel.locator(`[data-en-${name}]`)
  await action("ask")
  await piece("status").getByText(/through U13/).waitFor()
  assert.equal(await piece("controls").isVisible(), false)
  if (authorize) {
    await action("no")
    await piece("status").getByText(/declined/).waitFor()
    assert.deepEqual(await snapshot(), entering)
    await action("ask")
    await piece("status").getByText(/through U13/).waitFor()
  }
  await action("yes")
  await piece("controls").waitFor()
  const folder = await piece("groundward").textContent()
  assert.match(folder, /EN.STANDING.MENTING/i)
  const undertaking = panel.getByText("Continue the File-backed undertaking", {exact:true})
  await button(undertaking)
  const limit = piece("undertaking-limit")
  const result = piece("undertaking-result")
  const status = piece("undertaking-status")
  await limit.selectOption("2")
  await action("undertaking-start")
  await result.getByText(content,{exact:false}).waitFor()
  await action("undertaking-next")
  await result.locator("li").nth(1).filter({hasText:"Garden Notes"}).waitFor()
  await status.getByText(/elected step limit was reached/).waitFor()
  assert.equal(await piece("undertaking-next").isDisabled(),true)

  await limit.selectOption("6")
  await action("undertaking-start")
  await status.getByText(/Step 1 of at most 6/).waitFor()
  const lineage = ["Garden Notes", "Garden Situationing", "My personal Folder"]
  for (const [index, label] of lineage.entries()) {
    await action("undertaking-next")
    await result.locator("li").nth(index+1).filter({hasText:label}).waitFor()
  }
  await status.getByText(/Reached the current Groundward Holding/).waitFor()
  await action("undertaking-start")
  await result.getByText(content,{exact:false}).waitFor()
  await action("undertaking-cancel")
  await status.getByText(/inquiry was relinquished/).waitFor()
  assert.equal(await result.locator("li").count(), 0)
  await action("return")
  assert.deepEqual(await snapshot(), entering)
  return lineage
}

async function recoverOutgoing(actor, recipient) {
  const {id, button, open, snapshot} = actor
  const standing = await snapshot()
  await open(id("understage"))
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
  await enter()
  await read("own",/No particular/)
  await field("count").fill("9")
  await read("inquire",/Prepared on TWO/)
  await read("fashion",/Looking continues/)
  await field("pupil").fill(recipient)
  await read("prepare",/if eligible/)
  await read("hail",/Private Hailing available/)
  const retainedByHuman = await field("invitation").inputValue()
  assert.ok(retainedByHuman.length > 0)
  await action("harbor-return")
  assert.deepEqual(await snapshot(),standing)
  await enter()
  await read("own",/Looking continues/)
  await field("inquiry").getByText(/unanswered 1/).waitFor()
  assert.equal(await field("invitation").inputValue(),"")
  assert.equal(await field("pupil").inputValue(),"")
  await read("outcome",/unavailable/)
  await field("invitation").fill(retainedByHuman)
  await read("outcome",/unreturned/)
  await read("withdraw",/Hailing withdrawn/)
  await read("own",/Looking continues/)
  await field("inquiry").getByText(/no Hailing recorded/).waitFor()
  await action("harbor-return")
  assert.deepEqual(await snapshot(),standing)
  return {exactOccasionCountRecovered:true, currentOutcomeNeededRetainedInvitation:true, withdrawnWithoutStandingChange:true}
}

try {
  const desktop = await approach(1280,920,"pointer")
  const destination = process.env.PSM_CR111_OUTGOING_DESTINATION
  if (destination) {
    const outcome = await recoverOutgoing(desktop,destination)
    assert.deepEqual(errors,[])
    await writeFile(evidencePath,JSON.stringify({build,...outcome}))
  } else {
    await author(desktop)
    const path = await follow(desktop,true)
    await desktop.context.close()
    for (const [width,height,input] of [[390,844,"touch"],[844,390,"keyboard"]]) {
      const actor = await approach(width,height,input)
      assert.deepEqual(await follow(actor,false),path)
      await actor.context.close()
    }
    assert.deepEqual(errors,[])
    await writeFile(evidencePath,JSON.stringify({
      build, layouts:["pointer","touch","keyboard"], explicitDeclineAndElection:true,
      fileUnderOwnHolding:true, stepLimit:true, relinquishmentAndExactReturn:true, recoveredOnReentry:true
    }))
  }
} finally {
  await browser.close()
}
