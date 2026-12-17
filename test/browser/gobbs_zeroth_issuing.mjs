import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const url = process.env.PSM_BROWSER_MACHINE_URL
const fixture = JSON.parse(await readFile(process.env.PSM_CR109_FIXTURE_FILE, "utf8"))
const build = process.env.THIRTIETH_EXPECT_BUILD
const resume = process.env.PSM_ZEROTH_RESUME === "1"
assert.match(url, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader"]
})

async function actor(profile) {
  const page = await browser.newPage({viewport: {width: 1180, height: 920}})
  page.setDefaultTimeout(60000)
  await page.goto(url)
  const login = page.locator(".phx-connected #steward-profile")
  if (await login.getAttribute("open") === null) await login.locator(":scope > summary").press("Enter")
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(profile)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([page.waitForNavigation({waitUntil: "domcontentloaded"}),
    form.locator('[name="profile[action]"][value="return"]').click()])
  await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)

  const hook = page.locator("#at-rest-hook")
  const send = (event, data) => hook.evaluate((el, [event, data]) => new Promise(resolve => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    app.sendPreference(event, data, reply => {
      if (reply.context) app.acceptReply({context: reply.context})
      resolve(reply)
    })
  }), [event, data])
  const select = async name => {
    const menu = page.locator("#at-rest-things")
    if (await menu.getAttribute("open") === null) await menu.locator(":scope > summary").press("Enter")
    await page.locator("#at-rest-choice-" + name).press("Enter")
    await page.locator('#at-rest-aperture[data-selected="' + name + '"]').waitFor()
  }
  return {page, send, select}
}

async function compare(reader) {
  await reader.select("pointingable")
  const panel = reader.page.locator("#at-rest-tamping")
  if (await panel.getAttribute("open") === null) await panel.locator(":scope > summary").press("Enter")
  const command = action => panel.locator('[data-tamping="' + action + '"]').press("Enter")
  const read = async (position, chart) => {
    await reader.page.waitForFunction(([position, chart]) => {
      const view = document.querySelector("#at-rest-tamping")
      const raw = document.querySelector("#at-rest-tamping-measures")?.textContent
      return view?.dataset.position === position && view.dataset.chart === chart && raw &&
        JSON.parse(raw).material_section?.seventh_assembly?.zeroth_issuing
    }, [position, chart])
    return JSON.parse(await panel.locator("#at-rest-tamping-measures").textContent()).material_section
  }
  await command("elect")
  const a = await read("square", "A")
  const issuing = a.seventh_assembly.zeroth_issuing
  assert.equal(a.turn, 2)
  assert.equal(issuing.current_file.turn, 2)
  assert.equal(issuing.originating_file.turn, 1)
  assert.equal(issuing.needle_occasion, a.needle_occasion)
  assert.equal(issuing.current_file.file.revision, issuing.originating_file.file.revision)
  assert.notEqual(issuing.current_file.term, issuing.originating_file.term)
  const [here, monitor] = [issuing.here.basis[2], issuing.monitor.basis[2]]
  assert.equal(here.reduce((dot, n, axis) => dot + n * monitor[axis], 0), 0)
  assert.ok(Object.values(a.seventh_assembly.issued).every(value => value === null))
  await command("away")
  assert.deepEqual(await read("tamp", "A"), a)
  await command("chart")
  const b = (await read("tamp", "B")).seventh_assembly.zeroth_issuing
  assert.deepEqual(b.originating_file, issuing.originating_file)
  assert.notDeepEqual(b.here.corners, issuing.here.corners)
  await command("return")
  await panel.locator("#at-rest-tamping-status").getByText(/entering reliable-center Regard/).waitFor()
  return issuing
}

try {
  const issuer = await actor(fixture.successor)
  if (!resume) {
    await issuer.select("ninth-perch")
    const event = "at-rest-native-iii"
    const locked = await issuer.send(event, {action: "material-lock"})
    assert.ok(locked.context?.restep?.token, locked.refusal)
    const gesture = {action: "restep-sweep", token: locked.context.restep.token,
      face: "A", from: [300, 0], toward: [300, 54]}
    assert.ok((await issuer.send(event, {...gesture, face: "B"})).refusal)
    const confirmed = await issuer.send(event, gesture)
    assert.equal(confirmed.context?.restep?.acquired?.turn, 2, confirmed.refusal)
    assert.ok((await issuer.send(event, gesture)).refusal)
  }
  const issuing = await compare(issuer)

  const stranger = await actor(fixture.visitor)
  await stranger.select("pointingable")
  const foreign = await stranger.page.locator("#at-rest-hook").evaluate((el, revision) => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    return new Promise(resolve => app.sendPreference("at-rest-tamping", {
      action: "elect", revision, source: app.context.selected.source
    }, resolve))
  }, build)
  assert.ok(foreign.reading, foreign.refusal)
  assert.equal(foreign.reading.material_section, null)

  await issuer.page.reload()
  await issuer.page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
  assert.deepEqual(await compare(issuer), issuing)
  await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({
    build, nativeLiveViewSweep: !resume, oppositeAndReplayRefused: !resume, foreignWithheld: true,
    exactReload: true, openingTurn: issuing.originating_file.turn, currentTurn: issuing.current_file.turn,
    needleOccasion: issuing.needle_occasion, perpendicularPlanes: true,
    issuing
  }))
} finally {
  await browser.close()
}
