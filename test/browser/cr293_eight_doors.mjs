import assert from "node:assert/strict"
import {mkdir, readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_EIGHT_PROFILES, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []
const captures = process.env.PSM_EIGHT_CAPTURE
if (captures) await mkdir(captures, {recursive:true})

async function enter(profile, method, viewport) {
  const hasTouch = method === "touch"
  const ctx = await browser.newContext({
    viewport,
    hasTouch, reducedMotion: "reduce"
  })
  const page = await ctx.newPage()
  await page.route("**/phoenix/live_reload/**", route => route.abort())
  await page.routeWebSocket(/\/phoenix\/live_reload\//, socket => socket.close())
  page.setDefaultTimeout(90000)
  page.on("pageerror", error => {
    errors.push(error.message)
    console.error(error.message)
  })
  const press = (el, options) => method === "keyboard" ? el.press("Enter", options) :
    method === "touch" ? el.tap(options) : el.click(options)
  const details = async (el, options) => {
    if (await el.getAttribute("open", options) === null) await press(el.locator(":scope > summary"), options)
  }
  const reveal = async (el, target) => {
    for (let attempt = 0; attempt < 5; attempt++) {
      try {
        if (await target.isVisible()) return
        await details(el, {timeout: 4000})
        await target.waitFor({state: "visible", timeout: 2000})
        return
      } catch (error) {
        if (error.name !== "TimeoutError" || attempt === 4) throw error
      }
    }
  }
  assert.equal((await page.goto(entrance)).status(), 200)
  const form = page.locator("#steward-credentials")
  await reveal(page.locator(".phx-connected #steward-profile"), form.locator("#profile_name"))
  await form.locator("#profile_name").fill(profile)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([
    page.waitForResponse(response => response.url().endsWith("/machine/profile") && response.request().method() === "POST"),
    form.locator('[name="profile[action]"][value="return"]').click()
  ])
  await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
  const hook = page.locator("#at-rest-hook")
  const read = () => hook.evaluate(node => {
    const app = window.liveSocket.owner(node).getHook(node).appliance
    return {
      native: app.context.native_iii, standing: app.context.standing,
      selected: app.context.selected, survey: app.roomingRegard?.reading.survey, route: app.roomingRegard?.reading.route,
      view: {center: app.model.view.center.toArray(), yaw: app.model.view.yaw, pitch: app.model.view.pitch}
    }
  })
  const send = (action, fields = {}, event = "at-rest-native-iii") => hook.evaluate((node, {action, fields, event}) => {
    const app = window.liveSocket.owner(node).getHook(node).appliance
    const context = app.context
    return new Promise(resolve => app.hook.pushEvent(event, {
      action, source: context.selected?.source, scope: context.scope,
      geometry_revision: context.geometry_revision, receiver_revision: context.receiver_revision,
      ...(event === "at-rest-groundward" ? {office: "agar", holding: app.groundwardAgar.holding.id,
        browse: app.groundwardBrowse, step: app.groundward.step} : {}),
      ...fields
    }, resolve))
  }, {action, fields, event})
  return {ctx, page, press, reveal, read, send}
}

const replays = [
  ["a", "pointer", "A", 1, {width:1440,height:900}],
  ["b", "touch", "B", 5, {width:390,height:844}],
  ["c", "keyboard", "B", 3, {width:900,height:900}]
]
const room = index => `ROOMING/0${index}`

try {
  for (const [key, input, chart, first, viewport] of replays.filter(([key]) =>
    !process.env.PSM_EIGHT_REPLAY || key === process.env.PSM_EIGHT_REPLAY)) {
    const {ctx, page, press, reveal, read, send} = await enter(fixture[key], input, viewport)
    const native = page.locator("#at-rest-native-iii")
    const action = id => native.locator(`button[data-native-iii="${id}"]`)

    if (input === "keyboard") {
      const scoop = page.locator("#at-rest-scoop")
      const summary = scoop.locator(":scope > summary")
      const side = scoop.getByLabel("Signed chart")
      const passage = scoop.getByLabel("Passage")
      const output = scoop.locator("output")
      const back = scoop.getByRole("button", {name:"Return to entering trial"})
      await reveal(native, summary)
      await summary.evaluate(el => {
        el.addEventListener("click", () => queueMicrotask(() => {
          const root = el.parentElement
          const chart = root.querySelector("[data-side]")
          root.dataset.firstOutput = root.querySelector("output").textContent
          chart.value = "B"
          chart.dispatchEvent(new Event("input", {bubbles:true}))
        }), {once:true})
      })
      await press(summary)
      assert.equal(await scoop.getAttribute("data-first-output"), "")
      await passage.press("Home")
      await passage.press("End")
      await press(back)
      await output.getByText(/A · Entering trial restored/).waitFor()
      assert.equal(await side.inputValue(), "A")
      assert.equal(await passage.inputValue(), "500")
      assert.ok(await summary.evaluate(el => el === document.activeElement))
      await side.selectOption("B")
      await passage.press("Home")
      await passage.press("End")
      await press(back)
      assert.equal(await side.inputValue(), "A")
      assert.equal(await passage.inputValue(), "500")
      await press(summary)
    }
    const chosen = room(first)
    const door = page.locator(`[id="at-rest-choice-${chosen}"]`)
    await reveal(native, action("touch"))
    await press(action("touch"))
    await page.waitForFunction(() => {
      const n = document.querySelector("#at-rest-hook")
      return window.liveSocket.owner(n).getHook(n).appliance.context.native_iii.phase === "seated"
    })
    const samples = Array.from({length:9}, (_, i) => {
      const angle = i * Math.PI / 5
      return [275 + 90 * Math.cos(angle), 272 + 90 * Math.sin(angle)]
    })
    assert.equal((await send("swirl", {samples})).context.native_iii.phase, "within")
    await reveal(page.locator("#at-rest-things"), door)
    await press(door)
    await page.locator(`#at-rest-aperture[data-selected="${chosen}"]`).waitFor()
    await press(action("regard-rooming"))
    await page.locator("#at-rest-gallery-regard-chart").selectOption(chart)
    const agar = page.locator("#at-rest-rooming-agar")
    const opener = agar.getByRole("button", {name:"Open Groundward File"})
    await reveal(agar, opener)
    await page.waitForFunction(() => {
      const node = document.querySelector("#at-rest-hook")
      const app = window.liveSocket.owner(node).getHook(node).appliance
      const eye = app.roomingRegard?.reading.eye
      return eye && app.camera.position.toArray().every((value, i) => Math.abs(value - eye[i]) < 1e-9)
    })
    const retained = await read()
    const section = agar.locator("[data-gallery-course]")
    const start = section.getByRole("button", {name:"Begin course at TWO"})
    await reveal(section, start)
    await section.getByText(/Idle in this ROOMING/).waitFor()
    const framing = section.locator("[data-gallery-framing]")
    const firstReading = framing.locator('[data-framing-pocket="first"]')
    const secondReading = framing.locator('[data-framing-pocket="second"]')
    const closure = framing.locator("[data-framing-closure]")
    const frameOpening = framing.locator("[data-framing-opening]")
    const identity = framing.locator("[data-framing-identity]")
    const pick = framing.getByLabel("Approach surveyed Door")
    const firstPlace = framing.getByRole("button",{name:"Place Pocketing ONE"})
    const secondPlace = framing.getByRole("button",{name:"Place Pocketing TWO"})
    const applyClosure = framing.getByRole("button",{name:"Set closure Conditioning"})
    const applyOpening = framing.getByRole("button",{name:"Set succeeding opening Conditioning"})
    const arrangement = framing.getByLabel("Pocketing arrangement")
    await reveal(framing, firstPlace)
    await firstReading.getByText(/filed source/).waitFor()
    assert.equal(await pick.locator("option").count(), 8)
    const initial = await read()
    const ordering = Array.from({length:8}, (_, i) => 1 + (first - 1 + (chart === "A" ? i : 8 - i)) % 8)
    const targets = input === "keyboard" ? [first, ordering[1]] : ordering
    const owner = ["synthetic",input,chart].join("-")

    async function go(index) {
      const address = room(index)
      await pick.selectOption(address)
      await identity.getByText(new RegExp(address + " · " + chart)).waitFor()
    }

    const fileRead = framing.locator("[data-framing-file]")
    const addressRead = framing.locator("[data-framing-receiving]")
    const nav = framing.locator("[data-gallery-nav]")
    const navStatus = nav.locator("[data-nav-status]")
    const navOutline = nav.locator("[data-nav-outline]")
    const onward = nav.getByRole("button", {name:"Check qualified ONWARD"})
    const tryOne = nav.getByRole("button", {name:"Try NAV-STEP · prepared TURN ONE"})
    const tryTwo = nav.getByRole("button", {name:"Try NAV-STEP · prepared TURN TWO"})
    const withholdNav = nav.getByRole("button", {name:"Withhold NAV-STEP"})
    const reclaspNav = nav.getByRole("button", {name:"Dry re-clasp NAV-STEP"})
    const groundwardEntries = page.locator("#at-rest-groundward-entries")
    const browse = framing.getByRole("button", {name:"Choose Groundward File for ONE"})
    const bind = page.getByRole("button", {name:"Use this exact File for ONE"})
    const pickFile = id => press(groundwardEntries.locator(`[data-id="${id}"]`))

    async function testCameraCourses() {
      const controls = nav.locator("[data-gallery-camera-courses]")
      const stop = controls.locator("[data-camera-course-stop]")
      const offsets = controls.locator("[data-camera-course-step]")
      const readings = controls.locator("[data-camera-course-bearings]")
      const selectCourse = controls.getByLabel("Camera course", {exact:true})
      const cameraSelect = controls.getByLabel("Compare Camera")
      const peek = controls.getByRole("button", {name:"Regard this Camera"})
      const advance = controls.getByRole("button",{name:"Next Camera stop"})
      const reverse = controls.getByRole("button",{name:"Previous Camera stop"})
      const cabinet = await fileRead.textContent()
      const original = await read()
      const arrived = []

      await reveal(nav, onward)
      await reveal(controls, advance)
      for (const [id, path] of [
        ["0", [2,4,6]], ["1",[8,1,2]], ["2",[2,3,4,5,6,7,8,1,2]]
      ]) {
        await selectCourse.selectOption(id)
        await stop.getByText(new RegExp(`^${room(path[0])} · stop 1`)).waitFor()
        for (const [i, door] of path.slice(1).entries()) {
          await press(advance)
          await stop.getByText(new RegExp(`^${room(door)} · stop ${i + 2}`)).waitFor()
          if (id === "1" && door === 1) {
            await offsets.getByText(/Δ raw aim 171\.219629.*Δ LEFT -8\.78037.*comparison -90/).waitFor()
          }
          if (id === "1" && door === 2) {
            await offsets.getByText(/Δ raw aim -18\.1593.*Δ LEFT 161\.840699/).waitFor()
          }
        }
        if (id !== "0") arrived.push(await readings.textContent())
        for (const [i, door] of path.slice(0,-1).reverse().entries()) {
          await press(reverse)
          await stop.getByText(new RegExp(`^${room(door)} · stop ${path.length - i - 1}`)).waitFor()
        }
      }
      assert.equal(arrived[0], arrived[1])

      await cameraSelect.selectOption("center_camera")
      await press(peek)
      await stop.getByText(/prepared Camera/).waitFor()
      assert.notDeepEqual((await read()).view, original.view)
      await press(controls.getByRole("button",{name:"Withhold Camera course"}))
      await stop.getByText(/entering view restored/).waitFor()
      assert.deepEqual((await read()).view, original.view)
      await cameraSelect.selectOption("table")
      await press(peek)
      await stop.getByText(/prepared Camera/).waitFor()
      await controls.getByLabel("Bellows slice").selectOption("3")
      await controls.locator("[data-camera-course-bellows]").getByText(/YT .*\+\.005 PRETEND/).waitFor()
      await press(controls.getByRole("button",{name:"BACK from Camera course"}))
      assert.equal(await controls.getAttribute("open"), null)
      assert.ok(await controls.locator("summary").evaluate(el => el === document.activeElement))
      const returned = await read()
      assert.deepEqual(returned.view, original.view)
      assert.deepEqual(returned.native.first_touch, original.native.first_touch)
      assert.equal(await fileRead.textContent(), cabinet)
      console.log(JSON.stringify({build,owner,cameraCourses:true,forwardAndReverse:3,
        sameTwoArrival:true,firstRetained:true,drift:0,turn:0}))
    }

    async function testU13() {
      const yt = nav.locator("[data-yt-pinning]")
      const preview = yt.getByRole("button", {name:"Preview Netting"})
      const address = yt.getByLabel("Groundward address")
      const window = yt.locator("[data-yt-window]")
      const addressRead = yt.locator("[data-yt-address]")
      const original = await read()
      const source = await fileRead.textContent()
      await reveal(nav, onward)
      await reveal(yt, preview)
      await addressRead.getByText(/PRETEND 1\.260 .*from TRUE Line 0\.090 .*from 1\.320 0\.060/).waitFor()
      await window.getByText(/0° .*HIT .*0\.05635/).waitFor()
      const held = (await window.textContent()).match(/held point (.*?) · /)[1]
      await yt.getByLabel("Bellows window for held point").selectOption("12")
      await window.getByText(/12° .*HIT .*0\.01585/).waitFor()
      await yt.getByLabel("Bellows window for held point").selectOption("24")
      await window.getByText(/24° .*MISS high/).waitFor()
      const trial = yt.getByLabel("Show .045 Monitor-plane trial")
      await trial.check()
      await window.getByText(/24° .*MISS high.*Monitor-plane trial HIT .*0\.00619/).waitFor()
      await yt.getByLabel("Bellows window for held point").selectOption("36")
      await window.getByText(/36° .*MISS left and high.*Monitor-plane trial MISS left and high/).waitFor()
      assert.equal((await window.textContent()).match(/held point (.*?) · /)[1], held)
      await yt.getByLabel("Measure origin").selectOption("table")
      await yt.getByLabel("Appointed measure").fill("3")
      await yt.getByLabel("Measure unit").fill("feet")
      await press(yt.getByRole("button",{name:"Retain PRETEND measure"}))
      await yt.getByText(/3 feet.*source TABLE/).waitFor()
      await press(yt.getByRole("button",{name:"Try Square Axle reference"}))
      await yt.getByText(/3 feet.*Square Axle PRETEND.*conversion NIL/).waitFor()
      await press(yt.getByRole("button",{name:"BACK to appointed measure"}))
      await yt.getByText(/3 feet.*originating reference/).waitFor()
      for (const tested of ["1.170","1.190","1.230","1.240","1.245","1.247","1.255","1.265","1.273","1.275","1.280","1.320"]) {
        await address.fill(tested)
        await press(preview)
        await addressRead.getByText(`PRETEND ${tested}`,{exact:false}).waitFor()
      }
      await yt.getByLabel("Netting approach").selectOption("across")
      await press(preview)
      await addressRead.getByText(/1\.320.*OVER ACROSS.*0\.150.*0\.000/).waitFor()
      await address.fill("1.321")
      await press(preview)
      await yt.getByText(/Elect an address from TRUE Line/).waitFor()
      await press(yt.getByRole("button",{name:"Withhold Netting"}))
      await window.getByText(/0° .*HIT .*0\.05635/).waitFor()
      assert.equal((await window.textContent()).match(/held point (.*?) · /)[1], held)
      await press(yt.getByRole("button",{name:"BACK from U13 Netting"}))
      assert.ok(await yt.locator("summary").evaluate(el => el === document.activeElement))
      assert.deepEqual((await read()).native.first_touch, original.native.first_touch)
      assert.deepEqual((await read()).view, original.view)
      assert.equal(await fileRead.textContent(), source)
      console.log(JSON.stringify({build,owner,u13:true,common:[1255,1265],branches:[0,12,24,36],
        observedOutside:true,keptMeasure:"3 feet",heldPointRetained:true,turn:0}))
    }

    for (const index of targets) {
      await go(index)
      await fileRead.getByText(/Elect the exact File/).waitFor()
      await press(browse)
      await pickFile("garden")
      await pickFile("garden-notes")
      await press(bind)
      await fileRead.getByText(/Antecedent File.*revision sha256:.*authorized parent/).waitFor()
      await addressRead.getByText(/PRETEND address/).waitFor()
      if (index === first) {
        await testU13()
        await testCameraCourses()
        const yt = nav.locator("[data-yt-pinning]")
        await reveal(yt, yt.getByRole("button", {name:"Preview Netting"}))
        await yt.getByText(/3 feet.*source TABLE/).waitFor()
        await press(yt.getByRole("button", {name:"BACK from U13 Netting"}))
      }
      if (index === 1) {
        const accepted = await fileRead.textContent()
        await press(browse)
        await pickFile("garden")
        await pickFile("plans")
        await groundwardEntries.locator('[data-id="garden-log"]').waitFor({state:"visible"})
        const wrong = await send("file", {id:"garden-log", revision:"wrong-revision"}, "at-rest-groundward")
        assert.match(wrong.refusal, /exact source revision/)
        await pickFile("garden-log")
        await press(bind)
        await fileRead.getByText(/active File differs from retained ONE/).waitFor()
        await press(page.locator("#at-rest-groundward-return"))
        const touch = initial.native.first_touch
        const stale = await send(null, {rooming:room(index), chart, view:"current", holding:touch.holding, occasion:"stale"}, "at-rest-gallery-framing")
        assert.match(stale.refusal, /original FIRST TOUCH/)
        await framing.getByLabel("Across ONE").fill("0.02")
        await press(firstPlace)
        await fileRead.getByText(/Antecedent File/).waitFor()
        assert.equal(await fileRead.textContent(), accepted)
      }
      for (const [plan, label] of [["within","WITHIN"],["alongside","ALONGSIDE WITH"]]) {
        await arrangement.selectOption(plan)
        await framing.locator("[data-framing-relation]").getByText(new RegExp("^" + label + " ·")).waitFor()
        await framing.getByLabel("Across ONE").fill(plan === "within" ? "0.02" : "0.04")
        await framing.getByLabel("Footing ONE elevation").fill("1.70")
        await press(firstPlace)
        await framing.getByText("Pocketing ONE placed in PRETEND.",{exact:true}).waitFor()
        const firstAfter = await firstReading.textContent()
        const fileAfter = await fileRead.textContent()
        const addressAfter = await addressRead.textContent()
        await framing.getByLabel("Across TWO").fill(plan === "within" ? "-0.01" : "-0.04")
        await framing.getByLabel("Up TWO").fill(plan === "within" ? "0.02" : "0.06")
        await framing.getByLabel("Depth TWO").fill(plan === "within" ? "0.01" : "-0.03")
        await framing.getByLabel("Footing TWO elevation").fill("1.71")
        await press(secondPlace)
        await framing.getByText("Pocketing TWO placed in PRETEND.",{exact:true}).waitFor()
        assert.equal(await firstReading.textContent(), firstAfter)
        assert.equal(await fileRead.textContent(), fileAfter)
        assert.equal(await addressRead.textContent(), addressAfter)
        await framing.getByLabel("Closure ceiling").fill("1.75")
        await framing.getByLabel("Closure rule").selectOption("both")
        await press(applyClosure)
        await framing.getByText("Closure Conditioning compared.",{exact:true}).waitFor()
        await closure.getByText(/Both required · trial condition held/).waitFor()
        await framing.getByLabel("Footing ONE elevation").fill("1.75")
        await press(firstPlace)
        await closure.getByText(/ONE first.*held/).waitFor()
        await framing.getByLabel("Footing ONE elevation").fill("1.72")
        await press(firstPlace)
        await closure.getByText(/signed Footing distances \(0.03, 0.04\)/).waitFor()
        await framing.getByLabel("Footing TWO elevation").fill("1.76")
        await press(secondPlace)
        await closure.getByText(/TWO first.*Both required · trial condition held/).waitFor()
        await framing.getByLabel("Closure rule").selectOption("first")
        await press(applyClosure)
        await closure.getByText(/TWO first.*Either sufficient · trial condition reached/).waitFor()
        await framing.getByLabel("Footing ONE elevation").fill("1.76")
        await press(firstPlace)
        await closure.getByText(/TOGETHER.*trial condition reached/).waitFor()
        await framing.getByLabel("Closure rule").selectOption("both")
        await press(applyClosure)
        await closure.getByText(/TOGETHER.*Both required · trial condition reached/).waitFor()
        const inheritedOpening = await frameOpening.getByText(/Succeeding opening/).textContent()
        await framing.getByLabel("Closure ceiling").fill("1.76")
        await press(applyClosure)
        await closure.getByText(/Ceiling 1.76.*distances \(0, 0\).*TOGETHER/).waitFor()
        assert.equal((await frameOpening.textContent()).split(" · ")[0], inheritedOpening.split(" · ")[0])
        await framing.getByLabel("Closure ceiling").fill("1.75")
        await press(applyClosure)
        await closure.getByText(/Ceiling 1.75.*TOGETHER.*Both required/).waitFor()
        const closed = await closure.textContent()
        await framing.getByLabel("Succeeding opening elevation").fill("1.82")
        await press(applyOpening)
        await framing.getByText("Opening Conditioning compared.",{exact:true}).waitFor()
        await frameOpening.getByText(/Succeeding opening 1.82 · signed gap or overlap 0.07/).waitFor()
        assert.equal(await closure.textContent(), closed)
        const before = await read()
        await reveal(nav, onward)
        await nav.getByText(/Prepared ONE 1 · chord 0.707106781/).waitFor()
        await nav.getByText(/height 0.07 · inverse/).waitFor()
        await navOutline.getByText(/finite segment MISS/).waitFor()
        const outlineBefore = await navOutline.textContent()
        await press(onward)
        await framing.getByText(/ONWARD held.*Ordered authored Ribbon marks/).waitFor()
        await press(tryOne)
        await navStatus.getByText(/THEN · prepared TURN ONE · material TURN 0/).waitFor()
        await press(tryTwo)
        await navStatus.getByText(/THEN · prepared TURN TWO · material TURN 0/).waitFor()
        assert.equal(await navOutline.textContent(), outlineBefore)
        await press(withholdNav)
        await framing.getByText(/NAV-STEP withheld/).waitFor()
        assert.deepEqual((await read()).view, before.view)
        await press(reclaspNav)
        await framing.getByText(/NAV-STEP dry re-clasped/).waitFor()
        assert.equal(await navOutline.textContent(), outlineBefore)
        await press(framing.getByRole("button", {name:"Visit succeeding framing UP OVER"}))
        await identity.getByText(/Succeeding framing/).waitFor()
        assert.notDeepEqual((await read()).view, before.view)
        const addressBeforeBack = await addressRead.textContent()
        await press(framing.getByRole("button", {name:"BACK to retained ONE"}))
        await framing.getByText("Returned to retained ONE.", {exact:true}).waitFor()
        assert.equal(await addressRead.textContent(), addressBeforeBack)
        await identity.getByText(/Current framing/).waitFor()
        assert.deepEqual((await read()).view, before.view)
        await press(framing.getByRole("button", {name:"Visit succeeding framing UP OVER"}))
        await identity.getByText(/Succeeding framing/).waitFor()
        await press(framing.getByRole("button", {name:"Withhold framing"}))
        await identity.getByText(/Current framing/).waitFor()
        assert.deepEqual((await read()).view, before.view)
        for (const [name, mode] of [["Regard TURN TWO · ALONG WITH","along"],["Regard TURN ONE · WITHIN","within"],["Regard TURN ZERO","zero"]]) {
          await press(framing.getByRole("button", {name,exact:true}))
          await section.locator("[data-bodily-readiness] button[aria-pressed=true]").getByText(
            mode === "along" ? /TURN TWO/ : mode === "within" ? /TURN ONE/ : /TURN ZERO/).waitFor()
        }
        const ended = await read()
        assert.deepEqual(ended.native.first_touch, initial.native.first_touch)
        assert.equal(ended.standing.turn, 0)
        console.log(JSON.stringify({
          build, owner, door:room(index), arrangement:label,
          first:await firstReading.textContent(), second:await secondReading.textContent(),
          closure:closed, opening:await frameOpening.textContent(),
          fixedAndMoving:await framing.locator("[data-framing-diagonal]").textContent(),
          decimal:await framing.locator("[data-framing-midpoint]").textContent(),
          receiving:await identity.textContent(), inverse:true,
          nav: await navStatus.textContent(), outline: await navOutline.textContent(),
          floor: await nav.getByText(/Preceding ceiling .*Proposed Floor/).textContent(),
          purchase: await nav.getByText(/Prepared ONE 1 · chord/).textContent(),
          fileRetained: true, signedAddress:(await addressRead.textContent()).split(" · veiling NIL")[0],
          firstFailure:"Physical loaded Footings and fitted same-occurrence receiving Square NIL",
          turn:0, demonstrated:["edit each","two closure rules","independent ceiling and opening","visit, BACK and withhold","direct TWO, ONE, ZERO"]
        }))
      }
    }

    await go(first)
    const reference = await read()
    for (const index of [...ordering.slice(1).reverse(), first]) await go(index)
    const reverse = await read()
    assert.deepEqual(reverse.view, reference.view)
    assert.deepEqual(reverse.native.first_touch, initial.native.first_touch)
    const signed = initial.native.first_touch
    const wrong = await send(null, {rooming:chosen, chart, view:"current", holding:"foreign", occasion:signed.occasion}, "at-rest-gallery-framing")
    assert.match(wrong.refusal, /original FIRST TOUCH/)
    await press(framing.getByRole("button",{name:"Withhold framing"}))
    await framing.getByText(/Withheld at the retained Door/).waitFor()
    await press(framing.getByRole("button",{name:"Re-clasp prepared framing"}))
    await framing.getByText(/Prepared framing re-clasped/).waitFor()
    await press(framing.getByRole("button",{name:"BACK to Gallery bearings"}))
    await page.locator("[data-gallery-framing]:not([open]) > summary:focus").waitFor()
    await reveal(framing, firstPlace)
    await fileRead.getByText(/Antecedent File/).waitFor()
    assert.deepEqual((await read()).native.first_touch, initial.native.first_touch)
    console.log(JSON.stringify({build, owner, circuit:true, drift:0, firstRetained:true, foreignRefused:true, turn:0}))
    await ctx.close()
  }
  assert.deepEqual(errors, [])
} finally {
  await browser.close()
}
