import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const route = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.BILL_LESSON_FIXTURE, "utf8"))
const errors = []
const digest = text => createHash("sha256").update(text).digest("hex")
assert.match(route, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})

async function approach(role, input, viewport) {
  const context = await browser.newContext({viewport, hasTouch: input === "touch", reducedMotion: "reduce"})
  const page = await context.newPage()
  page.setDefaultTimeout(35000)
  page.on("pageerror", error => errors.push(error.message))
  const act = locator => input === "touch" ? locator.tap() : input === "keyboard" ? locator.press("Enter") : locator.click()
  const id = name => page.locator("#at-rest-" + name)
  const open = async details => {
    if (await details.getAttribute("open") === null) await act(details.locator(":scope > summary"))
  }
  const recover = async () => {
    await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    await open(id("things"))
    await act(id("choice-ninth-perch"))
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
  }
  assert.equal((await page.goto(route)).status(), 200)
  await open(page.locator(".phx-connected #steward-profile"))
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(fixture[role])
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([
    page.waitForNavigation({waitUntil: "domcontentloaded"}),
    act(form.locator('[name="profile[action]"][value="return"]'))
  ])
  await recover()
  return {page, context, act, open, recover, id, input}
}

async function author(actor, text, path) {
  const {page, act, open, id} = actor
  await act(id("groundward-open"))
  const folder = id("groundward")
  for (const part of path) await act(folder.getByRole("button", {name: part, exact: true}))
  await act(id("groundward-use"))
  await folder.waitFor({state: "hidden"})
  const panel = id("architecture")
  const arch = (name, value) => {
    const attribute = value ? '[data-value="' + value + '"]' : ""
    return panel.locator('[data-architecture="' + name + '"]' + attribute).filter({visible: true}).first()
  }
  await open(panel)
  await act(arch("open", "framing"))
  await act(arch("framing-panel", "stringing"))
  await act(id("signed-editor-link"))
  await id("native-string").fill(text)
  await act(id("draft-editor-return"))
  await act(arch("stringing-save"))
  await page.waitForFunction(term => {
    const el = document.querySelector("#at-rest-hook")
    return window.liveSocket.owner(el).getHook(el).appliance.context.restep.prepared?.draft_revision === term
  }, digest(text))
  const room = id("rooming-fashion")
  const roomStatus = room.locator("[data-rooming-fashion-status]")
  const use = action => act(room.locator('[data-rooming-fashion="' + action + '"]'))
  await open(room)
  await roomStatus.getByText(/ready for the current String/).waitFor()
  await use("one")
  await use("save")
  await roomStatus.getByText(/Locality ONE saved/).waitFor()
  await use("poof")
  await roomStatus.getByText(/POOFING/).waitFor()
  await use("save")
  await roomStatus.getByText(/Locality TWO saved/).waitFor()
  await use("return")
  await page.reload({waitUntil: "domcontentloaded"})
  await actor.recover()
}

const signed = ([x, y, z]) => [x + 3, z + 5.02, 0.4 - y]
const close = (p, q) => p.forEach((v, i) => assert.ok(Math.abs(v - q[i]) < 1e-9))

async function measure(actor) {
  const {page, id, act, open} = actor
  const panel = id("conjoint")
  const snapshot = () => id("hook").evaluate(el => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    const {center, yaw, elevation, range, zoom} = app.model.view
    return {standing: app.context.standing, receiver: app.context.receiver_revision,
      camera: [center.toArray(), yaw, elevation, range, zoom]}
  })
  const read = async chart => {
    await page.waitForFunction(side => {
      const el = document.querySelector("#at-rest-hook")
      const app = window.liveSocket.owner(el).getHook(el).appliance
      return app.conjointRegard?.measurement?.local_opening?.chart === side
    }, chart)
    return id("hook").evaluate(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      return app.conjointRegard.measurement.local_opening
    })
  }
  const use = action => act(panel.locator('[data-conjoint-action="' + action + '"]'))
  const before = await snapshot()
  await open(panel)
  const a = await read("A")
  await use("B")
  const b = await read("B")
  assert.equal(a.turn, 0)
  assert.equal(b.material_receipt, null)
  assert.equal(b.new_occupancy, 0)
  assert.equal(b.holding_zeroes.tail.actual_pinning, null)
  assert.equal(a.frame, b.frame)
  assert.deepEqual(a.file, b.file)
  close(signed(a.here.point), b.here.point)
  close(signed(a.two.point), b.two.point)
  a.receiver.corners.forEach((point, i) => close(signed(point), b.receiver.corners[i]))
  await use("A")
  assert.deepEqual(await read("A"), a)
  await use("return")
  await page.waitForFunction(() => !document.querySelector("#at-rest-conjoint").open)
  assert.deepEqual(await snapshot(), before)
  return {input: actor.input, turn: a.turn, file: a.file, frame: a.frame,
    localHeres: [a.here.point, b.here.point], localTwos: [a.two.point, b.two.point],
    eighthToNinth: [a.ninth, b.ninth], exactReturn: true, reloadedBeforeReading: true}
}

const harbor = (actor, packet) => actor.id("hook").evaluate((el, request) => {
  const app = window.liveSocket.owner(el).getHook(el).appliance
  return new Promise(resolve => app.sendPreference("at-rest-harbor-exchange",
    {source: app.context.selected.source, purpose: "harbor-regard", ...request}, resolve))
}, packet)

async function shareLesson(teacher, student, control) {
  const request = {kind: "saved", chart: "A"}
  const {harbor: selected} = await harbor(teacher, {...request, action: "own"})
  const extent = {...request, binding: selected.source, occasion: selected.occasion,
    bearing: "provision", start: 1, count: 39}
  const proposed = await harbor(teacher, {...extent, action: "inquire"})
  const lesson = "Order C A B. A precedes B; C follows B."
  assert.equal(proposed.proposed.particular, lesson)
  const {harbor: confirmed} = await harbor(teacher, {...extent, action: "fashion", ticket: proposed.ticket})
  const offer = {...request, binding: confirmed.source, occasion: confirmed.occasion, pupil: fixture.student}
  const stopped = await harbor(teacher, {...offer, action: "prepare", includeSection: true})
  assert.match(stopped.refusal, /Harbor reference is unavailable/)
  const prepared = await harbor(teacher, {...offer, action: "prepare"})
  assert.equal(prepared.includesSection, false)
  const {invitation} = await harbor(teacher, {...offer, action: "hail", ticket: prepared.ticket})
  assert.ok(invitation)
  const review = {invitation, action: "metadata"}
  assert.match((await harbor(control, review)).refusal, /Harbor reference is unavailable/)
  const seen = await harbor(student, review)
  assert.equal(seen.metadata.particular, lesson)
  assert.deepEqual(Object.keys(seen.metadata).sort(),
    ["bearing", "extent", "file", "particular", "phase", "pocket", "purpose", "reference", "turn"])
  assert.equal(seen.visitor.chart, "B")
  assert.equal(seen.includesSection, false)
  assert.equal(seen.review, null)
  assert.equal(seen.receipt, null)
  assert.ok(!JSON.stringify(seen).includes("WITHHELD TEACHER KEY"))
  const response = {invitation, action: "respond", answer: "returned"}
  assert.match((await harbor(student, {...response, ticket: "old-preview"})).refusal, /Harbor reference is unavailable/)
  const refreshed = await harbor(student, review)
  assert.notEqual(refreshed.ticket, seen.ticket)
  assert.deepEqual(refreshed.metadata, seen.metadata)
  assert.equal((await harbor(student, {...response, ticket: refreshed.ticket})).response, "returned")
  assert.match((await harbor(student, review)).refusal, /Harbor reference is unavailable/)
  assert.match((await harbor(teacher, review)).refusal, /Harbor reference is unavailable/)
  return {offeredMarks: seen.metadata.extent, surface: "ordinary NINTH LiveView",
    receiverOwnChart: seen.visitor.chart, unauthorisedOwnerRefused: true, sectionRefused: true,
    stalePreviewRefused: true, recipientReturn: true, noReceipt: true}
}

try {
  const teacher = await approach("teacher", "pointer", {width: 1280, height: 920})
  const reuse = process.env.BILL_LESSON_REUSE === "1"
  const privateSource = reuse ? null : JSON.parse(await readFile(process.env.BILL_LESSON_PRIVATE, "utf8"))
  if (!reuse) {
    await author(teacher, "Order C A B. A precedes B; C follows B. WITHHELD TEACHER KEY: " + privateSource.teacher, [
      "Garden Situationing", "Garden Notes"
    ])
  }
  const a = await measure(teacher)
  console.log("Teacher ordinary File, saved TWO and NINTH Return verified")

  const student = await approach("student", "touch", {width: 390, height: 844})
  if (!reuse) {
    await author(student, "I placed A before B. PRIVATE STUDENT NOTES: " + privateSource.student, [
      "Garden Situationing", "Garden observations", "Garden observations File"
    ])
  }
  const b = await measure(student)
  assert.notEqual(a.frame, b.frame)
  assert.notEqual(a.file.id, b.file.id)
  console.log("Student independent ordinary File, saved TWO and NINTH Return verified")

  const control = await approach("control", "keyboard", {width: 844, height: 390})
  await control.open(control.id("conjoint"))
  assert.equal(await control.id("hook").evaluate(el => {
    const app = window.liveSocket.owner(el).getHook(el).appliance
    return app.conjointRegard?.measurement?.local_opening ?? null
  }), null)
  const grant = await shareLesson(teacher, student, control)
  console.log("Ordinary TURN ZERO grant, bounded preview, foreign refusal and recipient Return verified")
  await Promise.all([teacher.context.close(), student.context.close(), control.context.close()])
  assert.deepEqual(errors, [])
  await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({build,
    teacher: a, student: b, grant, authoredThroughOrdinaryControls: !reuse,
    noSavedReceiverForKeyboardControl: true}, null, 2) + "\n")
} finally {
  await browser.close()
}
