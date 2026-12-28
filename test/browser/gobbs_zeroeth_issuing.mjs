import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const url = process.env.PSM_BROWSER_MACHINE_URL
const fixture = JSON.parse(await readFile(process.env.PSM_CR109_FIXTURE_FILE, "utf8"))
const build = process.env.THIRTIETH_EXPECT_BUILD
const resume = process.env.PSM_ZEROETH_RESUME === "1"
const layout = process.env.PSM_BAR_LAYOUT || "pointer"
const viewport = {pointer: {width: 1180, height: 920}, touch: {width: 390, height: 844},
  keyboard: {width: 844, height: 390}}[layout]
const use = control => layout === "touch" ? control.tap() : layout === "keyboard" ? control.press("Enter") : control.click()
const near = (a, b) => assert.ok(Math.abs(a - b) < 1e-9, `${a} differs from ${b}`)
assert.match(url, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader"]
})

async function actor(profile) {
  const page = await browser.newPage({viewport, hasTouch: layout === "touch", reducedMotion: "reduce"})
  page.setDefaultTimeout(60000)
  await page.goto(url)
  const login = page.locator(".phx-connected #steward-profile")
  if (await login.getAttribute("open") === null) await use(login.locator(":scope > summary"))
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(profile)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([page.waitForNavigation({waitUntil: "domcontentloaded"}),
    use(form.locator('[name="profile[action]"][value="return"]'))])
  await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)

  const send = (event, data) => page.evaluate(async ([event, data]) => {
    const deadline = performance.now() + 10000
    while (performance.now() < deadline) {
      const el = document.querySelector(".phx-connected #at-rest-hook")
      const app = el && window.liveSocket?.owner(el)?.getHook(el)?.appliance
      if (app?.context) {
        const input = {source: app.context.selected?.source, ...data}
        return new Promise(resolve => app.sendPreference(event, input, reply => {
          if (reply.context) app.acceptReply({context: reply.context})
          resolve(reply)
        }))
      }
      await new Promise(resolve => setTimeout(resolve, 25))
    }
    throw Error("The connected AT REST hook did not restore its context")
  }, [event, data])
  const select = async name => {
    const menu = page.locator("#at-rest-things")
    if (await menu.getAttribute("open") === null) await use(menu.locator(":scope > summary"))
    await use(page.locator("#at-rest-choice-" + name))
    await page.locator('#at-rest-aperture[data-selected="' + name + '"]').waitFor()
  }
  return {page, send, select}
}

async function compare(reader) {
  await reader.select("pointingable")
  const panel = reader.page.locator("#at-rest-tamping")
  if (await panel.getAttribute("open") === null) await use(panel.locator(":scope > summary"))
  const command = action => use(panel.locator('[data-tamping="' + action + '"]'))
  const read = async (position, chart) => {
    await reader.page.waitForFunction(([position, chart]) => {
      const view = document.querySelector("#at-rest-tamping")
      const raw = document.querySelector("#at-rest-tamping-measures")?.textContent
      return view?.dataset.position === position && view.dataset.chart === chart && raw &&
        JSON.parse(raw).material_section?.seventh_assembly?.zeroeth_issuing
    }, [position, chart])
    return JSON.parse(await panel.locator("#at-rest-tamping-measures").textContent()).material_section
  }
  await command("elect")
  const a = await read("square", "A")
  const issuing = a.seventh_assembly.zeroeth_issuing
  assert.equal(a.turn, 2)
  assert.equal(issuing.current_file.turn, 2)
  assert.equal(issuing.originating_file.turn, 1)
  assert.equal(issuing.needle_occasion, a.needle_occasion)
  assert.equal(issuing.current_file.file.revision, issuing.originating_file.file.revision)
  assert.notEqual(issuing.current_file.term, issuing.originating_file.term)
  const pinning = a.seventh_assembly.pinning_course
  assert.deepEqual(pinning.from, issuing.originating_file)
  assert.deepEqual(pinning.toward, issuing.current_file)
  assert.deepEqual(pinning.needle, a.seventh_assembly.needle)
  assert.equal(pinning.opening.saved_in, a.turn)
  assert.equal(pinning.opening.pocket, "rooming:pretend/01/pocketing/02")
  assert.equal(pinning.opening.retained_from, 1)
  const direction = pinning.finite_receiving_face
  assert.deepEqual(direction.reverse_regarding.line, [...direction.xt_toward_yt.line].reverse())
  assert.equal(direction.directed_yt_toward_xt, null)
  assert.equal(pinning.installed_common_opening, null)
  assert.equal(pinning.qualified_lanterning, null)
  assert.equal(pinning.signed_stitch, null)
  assert.equal(pinning.stock_axle.fitted_ft_tf, null)
  near(pinning.stock_axle.width, 0.12)
  near(pinning.stock_axle.bore, 0.20)
  pinning.stock_axle.xt_toward_yt_components.forEach((value, axis) =>
    near(value + pinning.stock_axle.reverse_regarding_components[axis], 0))
  assert.match(await panel.locator("#at-rest-tamping-status").textContent(), /TURN 2 from filed TURN 1 · Needle occasion \d+\. Same installed PINNING opening held/)
  const [here, monitor] = [issuing.here.basis[2], issuing.monitor.basis[2]]
  assert.equal(here.reduce((dot, n, axis) => dot + n * monitor[axis], 0), 0)
  const contact = a.seventh_assembly.needle_cage_comparison
  assert.deepEqual(contact.shaft, a.seventh_assembly.needle.shaft)
  near(contact.shaft_length, 0.35)
  contact.dimensions.forEach(value => near(value, 0.30))
  near(contact.intersection.parameter, 2.809876206)
  near(contact.intersection.signed_distance_from_tip, 0.633456672)
  near(contact.intersection.edge_margin, -2.873398321)
  assert.equal(contact.intersection.in_shaft, false)
  assert.equal(contact.supported_contact, null)
  assert.equal(contact.region, "pretending")
  assert.match(await panel.locator("#at-rest-tamping-status").textContent(), /ZEROETH Needle → CAGE · finite shaft misses the plane/)
  assert.match(await panel.locator("#at-rest-tamping-status").textContent(), /Region FOR PRETENDING · shaft 0\.350 u · short of the plane by 0\.633457 u/)
  assert.ok(Object.values(a.seventh_assembly.issued).every(value => value === null))
  await command("away")
  assert.deepEqual(await read("tamp", "A"), a)
  await command("chart")
  const b = (await read("tamp", "B")).seventh_assembly
  assert.deepEqual(b.zeroeth_issuing.originating_file, issuing.originating_file)
  assert.deepEqual(b.pinning_course.stock_axle.xt_toward_yt_components.map(value => Math.round(value * 1e8)),
    pinning.stock_axle.xt_toward_yt_components.map(value => Math.round(value * 1e8)))
  assert.equal(b.pinning_course.finite_receiving_face.xt_toward_yt.disposition, direction.xt_toward_yt.disposition)
  assert.notDeepEqual(b.zeroeth_issuing.here.corners, issuing.here.corners)
  const comparison = b.needle_cage_comparison
  assert.equal(comparison.region, contact.region)
  near(comparison.intersection.parameter, contact.intersection.parameter)
  near(comparison.intersection.edge_margin, contact.intersection.edge_margin)
  const [x, y, z] = contact.intersection.point
  comparison.intersection.point.forEach((value, index) => near(value, [x + 3, z + 5.02, 0.4 - y][index]))
  assert.equal(comparison.supported_contact, null)
  await command("return")
  await panel.locator("#at-rest-tamping-status").getByText(/entering reliable-center Regard/).waitFor()
  return {issuing, contact, comparison, pinning}
}

try {
  const issuer = await actor(fixture.successor)
  if (!resume) {
    await issuer.select("ninth-perch")
    const event = "at-rest-native-iii"
    const locked = await issuer.send(event, {action: "material-lock"})
    assert.ok(locked.context?.restep?.token, locked.refusal)
    const gesture = {action: "restep-sweep", token: locked.context.restep.token,
      face: "A", from: [300, 0], toward: [300, 360]}
    assert.ok((await issuer.send(event, {...gesture, face: "B"})).refusal)
    const confirmed = await issuer.send(event, gesture)
    assert.equal(confirmed.context?.restep?.acquired?.turn, 2, confirmed.refusal)
    assert.ok((await issuer.send(event, gesture)).refusal)
  }
  const measured = await compare(issuer)
  const {issuing, contact, comparison, pinning} = measured

  const stranger = await actor(fixture.visitor)
  await stranger.select("pointingable")
  const foreign = await stranger.send("at-rest-tamping", {action: "elect", revision: build})
  assert.ok(foreign.reading, foreign.refusal)
  assert.equal(foreign.reading.material_section, null)

  await issuer.page.reload()
  await issuer.page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
  assert.deepEqual(await compare(issuer), measured)
  await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({
    build, layout, nativeLiveViewSweep: !resume, oppositeAndReplayRefused: !resume, foreignWithheld: true,
    exactReload: true, openingTurn: issuing.originating_file.turn, currentTurn: issuing.current_file.turn,
    needleOccasion: issuing.needle_occasion, perpendicularPlanes: true,
    issuing, contact, comparison, pinning
  }))
} finally {
  await browser.close()
}
