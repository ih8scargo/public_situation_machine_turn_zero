import assert from "node:assert/strict"
import {randomBytes} from "node:crypto"
import {readFile, writeFile} from "node:fs/promises"
import {performance} from "node:perf_hooks"

const url = new URL(process.env.PSM_BROWSER_MACHINE_URL)
const build = process.env.THIRTIETH_EXPECT_BUILD
const privateRecord = process.env.PSM_SEALING_PRIVATE_RECORD
const recovering = process.argv[2] === "recover"
assert.equal(url.hostname, "127.0.0.1")
assert.equal(url.port, "4372")
assert.match(build, /^[0-9a-f]{40}$/)
assert.ok(privateRecord)
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const bytes = value => Buffer.byteLength(value ?? "")
const wire = []
const page = await browser.newPage({viewport: {width: 1180, height: 920}})
page.setDefaultTimeout(12000)
page.on("websocket", socket => {
  for (const [name, way] of [["framereceived", "receive"], ["framesent", "send"]]) {
    socket.on(name, ({payload}) => {
      let event
      try { event = JSON.parse(String(payload))?.[3] } catch {}
      if (event !== "heartbeat") wire.push({way, event, bytes: bytes(payload)})
    })
  }
})
const id = name => page.locator("#at-rest-" + name)
const standing = () => page.locator("#at-rest").getAttribute("data-standing").then(JSON.parse)
const status = () => page.request.get(new URL("/machine/status", url).href)
const goto = async () => {
  const result = await page.goto(url.href)
  assert.equal(result.status(), 200)
  await page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
  return result
}
const profileResponse = async (action, credential) => {
  const response = await page.request.post(new URL("/machine/profile", url).href, {
    maxRedirects: 0,
    form: {_csrf_token: await page.locator('meta[name="csrf-token"]').getAttribute("content"),
      "profile[action]": action, "profile[name]": credential.name, "profile[password]": credential.password}
  })
  return response.status()
}
const sample = async (label, work) => {
  const from = wire.length
  const time = performance.now()
  await work()
  const events = wire.slice(from)
  const total = way => events.filter(e => e.way === way)
    .reduce((sum, e) => sum + e.bytes, 0)
  return {label, wall_ms: Math.round(performance.now() - time), frames: events.length,
    send_bytes: total("send"), receive_bytes: total("receive"),
    largest_receive: Math.max(0, ...events.filter(e => e.way === "receive").map(e => e.bytes))}
}

try {
  assert.equal(await (await status()).text(), "PSM private appliance " + build)
  const response = await goto()
  const authFormCount = await page.locator('form[action="/machine/profile"]').count()
  if (recovering) {
    const prior = JSON.parse(await readFile(privateRecord, "utf8"))
    assert.equal((await standing()).holding, false)
    assert.equal(await profileResponse("return", prior.credential), 404)
    await page.context().addCookies(prior.cookies)
    await goto()
    assert.deepEqual(await standing(), prior.standing)
    const native = await id("hook").evaluate(el => window.liveSocket.owner(el).getHook(el).appliance.native)
    assert.deepEqual(native.receipt, prior.receipt)
    assert.equal((await standing()).turn, 0)
    console.log(JSON.stringify({build, exact_synthetic_cookie_return_after_restart: true, authenticated_profile_return: false, profile_return_status: 404,
      phase: native.phase, turn: 0, same_native_iii_receipt: true, ordinary_profile_form_count: authFormCount}, null, 2))
  } else {
    const sceneBytes = bytes(await id("scene-source").getAttribute("data-scene"))
    const htmlBytes = (await response.body()).length
    const mountMicros = Number(await page.locator("#at-rest").getAttribute("data-scene-read-us"))
    const initialWire = wire.reduce((sum, e) => sum + e.bytes, 0)
    const native = id("native-iii")
    const button = action => native.locator(`[data-native-iii="${action}"]`)
    await native.locator("summary").press("Enter")
    await button("touch").press("Enter")
    await native.and(page.locator("[data-phase=seated]")).waitFor()
    const canvas = id("canvas")
    await canvas.scrollIntoViewIfNeeded()
    const box = await canvas.boundingBox()
    for (let i = 0; i <= 25; i++) {
      const arc = i * Math.PI * 1.75 / 25
      await page.mouse.move(box.x + box.width * (.5 + .18 * Math.cos(arc)),
        box.y + box.height * (.5 + .18 * Math.sin(arc)))
      if (i === 0) await page.mouse.down()
    }
    await page.mouse.up()
    await native.and(page.locator("[data-phase=within]")).waitFor()
    await native.locator('[data-native-door="ROOMING/01"]').press("Enter")
    for (const action of ["door", "pocket"]) {
      await button(action).waitFor()
      await button(action).press("Enter")
    }
    await button("lock").waitFor()
    assert.equal(await button("confirm").isVisible(), false)
    await button("lock").press("Enter")
    await button("confirm").waitFor()
    await button("unlock").press("Enter")
    await button("confirm").waitFor({state: "hidden"})
    await button("lock").waitFor()
    await button("lock").press("Enter")
    await button("confirm").waitFor()
    await button("confirm").press("Enter")
    await native.and(page.locator("[data-phase=confirmed]")).waitFor()

    await native.locator("summary").press("Enter")
    const credential = {name: "sealing-" + randomBytes(6).toString("hex"),
      password: randomBytes(18).toString("hex")}
    const receipt = await id("hook").evaluate(el => window.liveSocket.owner(el).getHook(el).appliance.native.receipt)
    const profileStatus = await profileResponse("appoint", credential)
    assert.equal(profileStatus, 404)
    const same = await id("hook").evaluate(el => window.liveSocket.owner(el).getHook(el).appliance.native.receipt)
    assert.deepEqual(same, receipt)
    assert.equal((await standing()).turn, 0)
    await writeFile(privateRecord, JSON.stringify({credential, cookies: await page.context().cookies(), receipt, standing: await standing()}),
      {mode: 0o600, flag: "wx"})

    const aperture = id("aperture")
    const startView = await aperture.getAttribute("data-view")
    const optical = await sample("browser-local approach and magnify", async () => {
      for (let i = 0; i < 4; i++) {
        await id("toward").press("Enter")
        await id("magnify").press("Enter")
      }
      await page.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view !== prior, startView)
    })
    const things = id("things")
    await things.locator("summary").first().press("Enter")
    await things.locator('[data-thing="ninth-perch"]').press("Enter")
    const open = id("groundward-open")
    await open.waitFor()
    const drawer = id("groundward")
    const heldView = await aperture.getAttribute("data-view")
    const held = await standing()
    const groundward = await sample("NINTH open, folder, file and Return", async () => {
      await open.press("Enter")
      await drawer.getByRole("button", {name:"Garden Situationing", exact:true}).click()
      await drawer.getByRole("button", {name:"Garden Notes", exact:true}).click()
      await drawer.getByRole("heading", {name:"Garden Notes"}).waitFor()
      await drawer.getByRole("button", {name:"Return", exact:true}).press("Enter")
      await drawer.waitFor({state:"hidden"})
      await page.waitForFunction(prior => document.querySelector("#at-rest-aperture").dataset.view === prior, heldView)
      assert.deepEqual(await standing(), held)
      assert.ok(await open.evaluate(el => el === document.activeElement))
    })

    // On this synthetic fixture only, delay delivery of one successful authorized response
    // to reproduce a normal input timing boundary without changing the server or source.
    await open.press("Enter")
    await drawer.getByRole("button", {name:"Garden Situationing", exact:true}).click()
    await id("hook").evaluate(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      const send = app.sendPreference.bind(app)
      app.sendPreference = (event, data, reply) => send(event, data, result => {
        if (event === "at-rest-groundward" && data.action === "file") {
          app.releaseMeasuredFile = () => reply(result)
        } else reply(result)
      })
    })
    await drawer.getByRole("button", {name:"Garden Notes", exact:true}).click()
    await page.waitForFunction(() => {
      const el = document.querySelector("#at-rest-hook")
      return typeof window.liveSocket.owner(el).getHook(el).appliance.releaseMeasuredFile === "function"
    })
    await page.keyboard.press("Escape")
    const pendingEscapeLeavesDrawerBusy = await drawer.getAttribute("aria-busy") === "true"
    await id("hook").evaluate(el => window.liveSocket.owner(el).getHook(el).appliance.releaseMeasuredFile())
    await drawer.getByRole("heading", {name:"Garden Notes"}).waitFor()
    await drawer.getByRole("button", {name:"Return", exact:true}).press("Enter")
    await drawer.waitFor({state:"hidden"})
    assert.deepEqual(await standing(), held)
    assert.ok(pendingEscapeLeavesDrawerBusy)
    console.log(JSON.stringify({build, htmlDecodedBytes: htmlBytes, sceneJsonBytes: sceneBytes,
      sceneBuildMicros: mountMicros, initialWireBytes: initialWire, ordinaryProfileFormCount: authFormCount,
      ordinaryProfileAppointmentStatus: profileStatus,
      nativeIII: {initiallyUnlocked: true, releaseRequiresRelock: true, persistedTurn: 0},
      optical, groundward, pendingEscapeLeavesDrawerBusy, returnedAfterPendingResponse: true}, null, 2))
  }
} finally {
  await browser.close()
}
