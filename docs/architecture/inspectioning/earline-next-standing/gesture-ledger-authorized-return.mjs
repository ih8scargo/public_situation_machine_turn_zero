import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {readdir, writeFile} from "node:fs/promises"
import {createHash, randomUUID} from "node:crypto"

// The ordinary gallery, Groundward and profile controls follow appliance_authenticated_regard.mjs.
const entrance = "http://127.0.0.1:15657/machine/at-rest"
const build = "fb64afe4789287271ce34316d3e68a94aafea95a"
const geometry = "b4953629968702c9e07a7a1db1a5f37f847b26b29c78a46261069303cc6b4741"
const [output] = process.argv.slice(2)
assert.ok(output, "Supply an evidence output path")
assert.equal(process.env.PSM_DEV_DATABASE, "psm_thirtieth_earline_gesture")
assert.equal(process.env.PGPORT, "15652")
assert.equal(process.env.PSM_GROUNDWARD_CABINET_ROOT, "/workspace/earline-gesture-workshop/cabinet")
const name = "synthetic-" + randomUUID().slice(0, 12)
const password = "fixture-only-" + randomUUID()
const press = node => node.press("Enter")
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT ?? "playwright")
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const ledger = []
const maps = new WeakMap()
const safeFile = file => file && {id: file.id, source: file.source, revision: file.revision}
const signed = value => Boolean(value?.scope) && value.geometry_revision === geometry &&
  Array.isArray(value.receiver_revision)
const digest = value => createHash("sha256").update(value).digest("hex")

function observe(page) {
  const traffic = []
  maps.set(page, traffic)
  page.on("websocket", socket => {
    const pending = new Map()
    socket.on("framesent", ({payload}) => {
      if (typeof payload !== "string") return
      const [, ref, , type, message] = JSON.parse(payload)
      if (type !== "event") return
      const {event, value} = message
      const row = {event, action: value.action ?? null}
      if (event === "at-rest-native-iii" && value.action === "swirl") {
        row.sampleCount = value.samples.length
        row.normalizedSampleTravel = polylineLength(value.samples)
      }
      if (["at-rest-groundward", "at-rest-native-iii", "at-rest-fashion-string", "at-rest-conjoint"].includes(event)) {
        row.signed = signed(value)
        if (event === "at-rest-groundward") row.holding = value.holding
        pending.set(ref, row)
      }
      traffic.push(row)
      ledger.push(row)
    })
    socket.on("framereceived", ({payload}) => {
      if (typeof payload !== "string") return
      const [, ref, , event, payloadData] = JSON.parse(payload)
      if (event !== "phx_reply" || !pending.has(ref)) return
      const row = pending.get(ref)
      pending.delete(ref)
      const reply = payloadData.response?.diff?.r
      if (!reply) return
      row.refusal = Boolean(reply.refusal)
      if (reply.context?.native_iii) {
        row.phase = reply.context.native_iii.phase
        row.locativeReceipt = Boolean(reply.context.native_iii.receipt)
      }
      if (reply.reading?.path && row.event === "at-rest-groundward") {
        row.folderPath = reply.reading.path
        row.file = safeFile(reply.reading.file)
      }
      if (row.event === "at-rest-fashion-string") row.saved = Boolean(reply.saved)
      if (reply.retained) {
        row.retained = {
          chart: reply.retained.chart, turn: reply.retained.turn, focus: reply.retained.focus,
          rooming: reply.retained.rooming, file: safeFile(reply.retained.authoredSource)
        }
      }
      if (reply.current) row.currentTurn = reply.current.turn
    })
  })
}

function polylineLength(points) {
  return points.slice(1).reduce((sum, [x, y], index) =>
    sum + Math.hypot(x - points[index][0], y - points[index][1]), 0)
}

function snapshot() {
  const query = `
    SELECT json_build_object(
      'standingFingerprint', md5(s.standing::text),
      'revision', s.revision,
      'retained', s.standing->'authenticatedRegard',
      'currentSource', s.standing #> '{lanes,personal,cardMotor,furnishing_surface,draftSource}',
      'groundingCount', (SELECT count(*) FROM grounding_stands),
      'profileCount', (SELECT count(*) FROM steward_profiles),
      'arrangementCount', (SELECT count(*) FROM at_rest_arrangements),
      'stagingCount', (SELECT count(*) FROM storybooking_staging_records))
    FROM grounding_stands s JOIN steward_profiles p ON p.owner_id = s.id
    WHERE p.name = :'name';`
  return JSON.parse(execFileSync("psql", ["-XAt", "-h", "127.0.0.1", "-U", "postgres",
    "-d", process.env.PSM_DEV_DATABASE, "-v", "ON_ERROR_STOP=1", "-v", "name=" + name],
  {input: query, encoding: "utf8"}))
}

async function cabinetEntries() {
  return (await readdir(process.env.PSM_GROUNDWARD_CABINET_ROOT, {recursive: true})).sort()
}

async function connect() {
  const page = await browser.newPage({viewport: {width: 1280, height: 920}, reducedMotion: "reduce"})
  observe(page)
  await page.goto(entrance)
  await page.locator(".phx-connected #at-rest-aperture[data-renderer=three]").waitFor()
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
  return page
}

async function credentials(page, action) {
  const surface = page.locator("#steward-profile")
  if (!await surface.evaluate(el => el.open)) await surface.locator(":scope > summary").press("Enter")
  await surface.locator('[name="profile[name]"]').fill(name)
  await surface.locator('[name="profile[password]"]').fill(password)
  await Promise.all([
    page.waitForNavigation({waitUntil: "domcontentloaded"}),
    surface.locator('[value="' + action + '"]').press("Enter")
  ])
  await page.locator(".phx-connected #at-rest-aperture[data-renderer=three]").waitFor()
  await page.locator("#steward-authenticated").waitFor({state: "attached"})
}

async function conjoint(page) {
  await selectThing(page, "ninth-perch")
  await page.locator("#at-rest-conjoint > summary").press("Enter")
  await page.locator('#at-rest-conjoint[data-chart="A"]').waitFor()
}

const act = (page, name) => page.locator('#at-rest-conjoint [data-conjoint-action="' + name + '"]').press("Enter")
const pose = page => page.locator("#at-rest-aperture").getAttribute("data-view")
const status = page => page.locator("#at-rest-conjoint [data-conjoint-status]")
const read = page => page.locator("#at-rest-hook").evaluate(node => {
  const app = window.liveSocket.owner(node).getHook(node).appliance
  return {standing: app.context.standing, receipt: app.context.native_iii.receipt}
})

async function ordinaryGallery(page) {
  const canvas = page.locator("#at-rest-canvas")
  const native = page.locator("#at-rest-native-iii")
  const action = value => native.locator('[data-native-iii="' + value + '"]')
  await canvas.evaluate(el => el.scrollIntoView({block: "center"}))
  const winding = await canvas.evaluate(el => {
    const box = el.getBoundingClientRect()
    for (let index = 0; index < 12; index++) {
      const angle = index * Math.PI / 6
      const x = box.x + box.width * (.5 + .18 * Math.cos(angle))
      const y = box.y + box.height * (.5 + .18 * Math.sin(angle))
      if (document.elementFromPoint(x,y) === el)
        return {angle, x: box.x, y: box.y, width: box.width, height: box.height}
    }
    return null
  })
  assert.ok(winding)
  const input = []
  for (let index = 0; index <= 26; index++) {
    const angle = winding.angle + index * Math.PI * 1.75 / 26
    const x = winding.x + winding.width * (.5 + .18 * Math.cos(angle))
    const y = winding.y + winding.height * (.5 + .18 * Math.sin(angle))
    input.push([x, y])
    await page.mouse.move(x, y)
    if (index === 0) await page.mouse.down()
  }
  await page.mouse.up()

  await page.locator('#at-rest-native-iii[data-phase="within"]').waitFor()
  await native.locator('[data-native-door="ROOMING/02"]').press("Enter")
  await page.locator('#at-rest-aperture[data-selected="ROOMING/02"]').waitFor()
  await action("door").press("Enter")
  await page.locator("#at-rest-native-status").getByText(/no directed receiver/).waitFor()
  await native.locator('[data-native-door="ROOMING/01"]').press("Enter")
  await page.locator('#at-rest-aperture[data-selected="ROOMING/01"]').waitFor()
  await press(action("door"))
  await page.locator('#at-rest-native-iii[data-phase="rooming"]').waitFor()
  await press(action("default-lock"))
  await native.and(page.locator('[data-here-open="true"]')).waitFor()
  await press(action("confirm"))
  const nativeStatus = page.locator("#at-rest-native-status")
  try {
    await nativeStatus.getByText(/Pocketing 1 confirmed/).waitFor()
  } catch (error) {
    throw new Error(await nativeStatus.textContent(), {cause: error})
  }
  assert.ok((await read(page)).receipt)

  return input
}

async function selectFileAndSaveDraft(page, file, text) {
  await selectThing(page, "ninth-perch")
  await page.locator("#at-rest-groundward-open").press("Enter")
  const cabinet = page.locator("#at-rest-groundward")
  for (const id of [...file.path, file.id]) {
    await cabinet.locator(`[data-id="${id}"]`).press("Enter")
  }
  await cabinet.locator(`[data-id="${file.id}"][aria-pressed="true"]`).waitFor()
  await cabinet.and(page.locator(":not([aria-busy])")).waitFor()
  const use = page.locator("#at-rest-groundward-use")
  await use.waitFor()
  await press(use)
  try {
    await cabinet.waitFor({state:"hidden"})
  } catch (error) {
    throw new Error(await cabinet.innerText(), {cause: error})
  }

  const architecture = page.locator("#at-rest-architecture")
  const arch = (type,value) => architecture.locator('[data-architecture="' + type + '"]' +
    (value ? '[data-value="' + value + '"]' : "")).filter({visible:true})
  await architecture.locator(":scope > summary").press("Enter")
  await arch("open","framing").press("Enter")
  await arch("framing-panel","stringing").press("Enter")
  await page.locator("#at-rest-draft-edit").press("Enter")
  await page.locator("#at-rest-native-string").fill(text)
  await page.locator("#at-rest-draft-editor-return").press("Enter")
  await arch("stringing-save").press("Enter")
  await page.waitForFunction(({id, text}) => {
    const reading = JSON.parse(document.querySelector("#at-rest-aperture").dataset.architectureReading || "null")
    return reading?.material?.draft === text && reading.material?.draft_source?.id === id
  }, {id: file.id, text})
  await arch("return").press("Enter")
}

async function selectThing(page, id) {
  const things = page.locator("#at-rest-things")
  if (!await things.evaluate(el => el.open)) await things.locator(":scope > summary").press("Enter")
  await page.locator('#at-rest-thing-list [data-thing="' + id + '"]').press("Enter")
  await page.locator('#at-rest-aperture[data-selected="' + id + '"]').waitFor()
}


try {
  const first = await connect()
  await first.locator("#at-rest-native-iii > summary").press("Enter")
  await first.locator('#at-rest-native-iii [data-native-iii="touch"]').press("Enter")
  await first.locator('#at-rest-native-iii[data-phase="seated"]').waitFor()
  const input = await ordinaryGallery(first)
  const notes = {id: "garden-notes", path: ["garden"]}
  const log = {id: "garden-log", path: ["garden", "plans"]}
  await selectFileAndSaveDraft(first, notes, "Synthetic Gesture Ledger first String")
  assert.equal(await first.locator('[data-conjoint-action="recover-regard"]').count(), 0)
  await credentials(first, "appoint")
  await conjoint(first)
  await act(first, "B")
  await first.locator('#at-rest-conjoint[data-chart="B"]').waitFor()
  const initialPose = await pose(first)
  await first.locator("#at-rest-canvas").press("ArrowRight")
  await first.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view !== prior, initialPose)
  const remembered = {pose: await pose(first), live: await read(first)}
  await act(first, "remember-regard")
  await status(first).getByText(/retained under the authenticated Groundward Holding/).waitFor()
  const saved = snapshot()
  assert.equal(saved.retained.chart, "B")
  assert.equal(saved.retained.authoredSource.id, notes.id)
  const {eye, ...poseOperands} = JSON.parse(remembered.pose)
  assert.equal(eye.length, 3)
  assert.deepEqual(saved.retained.pose, poseOperands)
  assert.equal(saved.retained.turn, 0)
  await first.close()

  const second = await connect()
  await credentials(second, "return")
  await selectFileAndSaveDraft(second, log, "Synthetic Gesture Ledger current String")
  assert.deepEqual((await read(second)).receipt, remembered.live.receipt)
  const advanced = snapshot()
  assert.deepEqual(advanced.retained, saved.retained)
  assert.notEqual(advanced.standingFingerprint, saved.standingFingerprint)
  assert.equal(advanced.currentSource.descriptor.id, log.id)
  assert.deepEqual(advanced.currentSource.path, log.path)
  const profile = second.locator("#steward-profile")
  if (!await profile.evaluate(el => el.open)) await profile.locator(":scope > summary").press("Enter")
  await Promise.all([
    second.waitForNavigation({waitUntil: "domcontentloaded"}),
    profile.locator('[value="relinquish"]').press("Enter")
  ])
  await second.locator("#steward-authenticated").waitFor({state: "detached"})
  await second.close()

  const third = await connect()
  await credentials(third, "return")
  await conjoint(third)
  const before = {live: await read(third), stored: snapshot(), files: await cabinetEntries()}
  assert.equal(before.live.standing.turn, 0)
  assert.notEqual(await pose(third), remembered.pose)
  const traffic = maps.get(third)
  const start = traffic.length
  await act(third, "recover-regard")
  await status(third).getByText(/Retained View B.*current String has advanced/).waitFor()
  await third.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view === prior, remembered.pose)
  assert.equal(await third.locator("#at-rest-conjoint").getAttribute("data-chart"), "B")
  assert.ok(await third.locator("#at-rest-conjoint > summary").evaluate(el => el === document.activeElement))
  const after = {live: await read(third), stored: snapshot(), files: await cabinetEntries()}
  assert.deepEqual(after, before)
  assert.equal(after.files.length, 0)
  const recovery = traffic.slice(start)
  assert.deepEqual(recovery.map(row => [row.event, row.action]), [
    ["at-rest-conjoint", "recover-regard"], ["at-rest-conjoint", "B"]
  ])
  assert.ok(recovery.every(row => row.signed && row.refusal === false), JSON.stringify(recovery))
  const record = ledger.filter(row => row.signed !== undefined)
  const scopedReads = record.filter(row => row.event === "at-rest-groundward" && row.file)
  assert.deepEqual(scopedReads.map(row => [row.holding, row.folderPath, row.file.id]), [
    ["personal", notes.path, notes.id], ["personal", log.path, log.id]
  ])
  assert.deepEqual(scopedReads[0].file, safeFile(saved.retained.authoredSource))
  assert.deepEqual(scopedReads[1].file, safeFile(after.stored.currentSource.descriptor))
  assert.equal(record.filter(row => row.saved).length, 2)
  assert.ok(record.some(row => row.event === "at-rest-native-iii" && row.action === "confirm" && row.locativeReceipt))
  const swirl = record.find(row => row.event === "at-rest-native-iii" && row.action === "swirl")
  assert.ok(swirl.signed && swirl.refusal === false && swirl.phase === "within")
  const evidence = {
    build, geometry, viewport: [1280, 920], workshop: "loopback-only synthetic",
    gesture: {kind: "mouse SWIRL", driverPoints: input.length, plannedTravelCssPixels: polylineLength(input),
      packetSampleCount: swirl.sampleCount, packetTravelInNormalizedApertureUnits: swirl.normalizedSampleTravel},
    signedCourse: record,
    authorizedReturn: {
      retainedFile: safeFile(saved.retained.authoredSource),
      currentDraftFile: scopedReads[1].file,
      anonymousRecoverControlAbsent: true,
      explicitRelinquishmentBeforeRecovery: true,
      historicalAndCurrentDraftDiffer: true,
      chart: "B", focus: "ninth-conjoint-summary", pose: JSON.parse(remembered.pose),
      storedRowByteComparison: digest(JSON.stringify(before.stored)) === digest(JSON.stringify(after.stored)),
      liveStandingAndLocativeReceiptUnchanged: true, recoveryTraffic: recovery,
      materialTurnBefore: before.live.standing.turn, materialTurnAfter: after.live.standing.turn,
      cabinetEntriesBefore: before.files.length, cabinetEntriesAfter: after.files.length
    }
  }
  await writeFile(output, JSON.stringify(evidence, null, 2) + "\n")
} finally {
  await browser.close()
}
