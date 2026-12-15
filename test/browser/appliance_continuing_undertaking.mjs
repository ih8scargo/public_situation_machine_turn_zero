import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const profile = process.env.PSM_SYNTHETIC_PROFILE
const passphrase = process.env.PSM_SYNTHETIC_PASSPHRASE
const evidencePath = process.env.PSM_EVIDENCE
const resume = process.env.PSM_CR053_RESUME === "1"
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)
assert.ok(profile && passphrase && evidencePath)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const content = "A continuing synthetic Garden Notes undertaking."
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
  const wire = []
  const receipts = new Map()
  page.on("websocket", socket => {
    socket.on("framesent", ({payload}) => {
      const [, ref, , type, packet] = JSON.parse(String(payload))
      if (type === "event" && packet?.event === "at-rest-undertaking" && packet.value?.action === "next")
        receipts.set(ref, Buffer.byteLength(payload))
    })
    socket.on("framereceived", ({payload}) => {
      const [, ref, , type] = JSON.parse(String(payload))
      if (type === "phx_reply" && receipts.has(ref)) {
        wire.push({requestBytes: receipts.get(ref), replyBytes: Buffer.byteLength(payload)})
        receipts.delete(ref)
      }
    })
  })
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
  return {page, context, id, open, button, snapshot, wire, input, viewport: [width, height]}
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

async function follow(actor) {
  const {button, id, open, page, snapshot} = actor
  await open(id("understage"))
  const furnishing = id("docenting").locator("[data-docent-furnishing]")
  const piece = name => furnishing.locator(`[data-en-${name}]`)
  const control = name => furnishing.locator(`[data-docent="furnishing-${name}"]`)
  const action = name => button(control(name))
  const result = piece("undertaking-result")
  const status = piece("undertaking-status")
  await id("canvas").evaluate(() => new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve))))
  const entering = await snapshot()
  assert.equal(entering.standing.turn, 0)
  await action("ask")
  await piece("status").getByText(/through U13/).waitFor()
  await action("yes")
  await piece("controls").waitFor()
  assert.equal(await piece("zero").inputValue(), "0")
  assert.equal(await piece("latitude").inputValue(), "")
  for (const name of ["guide", "wedging", "cartridge"]) await action(name)
  await piece("subtract").selectOption("cartridge")
  await action("subtract")
  await piece("overlay-status").getByText(/guide \+ wedging/).waitFor()
  await button(furnishing.getByText("Continue the File-backed undertaking", {exact: true}))
  await piece("undertaking-limit").selectOption("2")
  await action("undertaking-start")
  await result.getByText(content, {exact: false}).waitFor()
  await action("undertaking-next")
  await status.getByText(/elected step limit was reached/).waitFor()
  assert.equal(await piece("undertaking-next").isDisabled(), true)

  await piece("undertaking-limit").selectOption("6")
  await action("undertaking-start")
  await result.getByText(content, {exact: false}).waitFor()
  await status.getByText(/Step 1 of at most 6/).waitFor()
  assert.equal(await result.locator("li").count(), 1)
  for (const [index, label] of ["Garden Notes", "Garden Situationing", "My personal Folder"].entries()) {
    await action("undertaking-next")
    await result.locator("li").nth(index + 1).filter({hasText: label}).waitFor()
  }
  await status.getByText(/Reached the current Groundward Holding/).waitFor()
  const rows = await result.locator("li").allTextContents()
  const standing = await status.textContent()
  await action("undertaking-start")
  await result.getByText(content, {exact: false}).waitFor()
  await status.getByText(/Step 1 of at most 6/).waitFor()
  await action("undertaking-cancel")
  await status.getByText(/inquiry was relinquished/).waitFor()
  assert.equal(await result.locator("li").count(), 0)
  assert.equal(await piece("undertaking-next").isDisabled(), true)
  await id("hook").evaluate(el => {
    const hook = window.liveSocket.owner(el).getHook(el)
    const push = hook.pushEvent
    hook.pushEvent = function(event, packet, reply) {
      if (event !== "at-rest-undertaking" || packet.action !== "start") return push.call(this, event, packet, reply)
      this.pushEvent = push
      return push.call(this, event, packet, result => {
        window.deliverUndertaking = () => reply(result)
      })
    }
  })
  await action("undertaking-start")
  await page.waitForFunction(() => typeof window.deliverUndertaking === "function")
  await action("return")
  await page.evaluate(() => {
    window.deliverUndertaking()
    delete window.deliverUndertaking
  })
  assert.equal(await result.locator("li").count(), 0)
  await page.waitForFunction(view => document.querySelector("#at-rest-aperture").dataset.view === view, entering.view)
  assert.deepEqual(await snapshot(), entering)
  assert.ok(await control("ask").evaluate(el => el === document.activeElement))
  return {rows, standing, source: entering.selected, turn: entering.standing.turn,
    viewport: actor.viewport, input: actor.input}
}

try {
  if (resume) {
    const prior = JSON.parse(await readFile(evidencePath, "utf8"))
    const desktop = await approach(1280, 920, "pointer")
    await desktop.id("hook").evaluate(el => {
      const hook = window.liveSocket.owner(el).getHook(el)
      const push = hook.pushEvent
      window.undertakingTimings = []
      hook.pushEvent = function(event, packet, reply) {
        if (event !== "at-rest-undertaking" || packet.action !== "next") return push.call(this, event, packet, reply)
        const sent = performance.now()
        return push.call(this, event, packet, result => {
          const received = performance.now()
          reply(result)
          const updated = performance.now()
          window.undertakingTimings.push({replyMs: received - sent, updateMs: updated - received})
        })
      }
    })
    const recovered = await follow(desktop)
    assert.deepEqual(recovered, prior.courses[0])
    const timing = await desktop.page.evaluate(() => window.undertakingTimings)
    assert.equal(timing.length, 4)
    assert.equal(desktop.wire.length, 4)
    await writeFile(evidencePath, JSON.stringify({...prior, restartedProcess: true, recovered,
      measurements: {timing, wire: desktop.wire}}, null, 2) + "\n")
  } else {
    const desktop = await approach(1280, 920, "pointer")
    await author(desktop)
    const initial = await follow(desktop)
    await desktop.open(desktop.page.locator("#steward-profile"))
    await Promise.all([
      desktop.page.waitForNavigation({waitUntil: "domcontentloaded"}),
      desktop.button(desktop.page.locator("#steward-relinquish button"))
    ])
    const portrait = await approach(390, 844, "touch")
    const landscape = await approach(844, 390, "keyboard")
    await portrait.page.reload()
    await portrait.page.locator(".phx-connected #groundward-identity-expired").waitFor({state: "attached"})
    const landscapeCourse = await follow(landscape)
    const returnedPortrait = await approach(390, 844, "touch")
    const portraitCourse = await follow(returnedPortrait)
    const courses = [initial, portraitCourse, landscapeCourse]
    for (const course of courses.slice(1)) {
      assert.deepEqual(course.rows, initial.rows)
      assert.equal(course.standing, initial.standing)
      assert.equal(course.source, initial.source)
    }
    assert.deepEqual(errors, [])
    await writeFile(evidencePath, JSON.stringify({build, relinquishment: true, supersededRefusal: true, courses}, null, 2) + "\n")
  }
} finally {
  await browser.close()
}
