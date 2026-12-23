import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const route = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const baseline = process.env.PSM_HISTORY_BEFORE === "1"
const profiles = JSON.parse(await readFile(process.env.PSM_CR173_RESOUNDING_FIXTURE, "utf8"))
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
assert.match(route, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const rows = []

try {
  for (const viewport of [{width:1280,height:920},{width:390,height:844}]) {
    const touch = viewport.width === 390
    const context = await browser.newContext({viewport,hasTouch:touch,reducedMotion:"reduce"})
    const page = await context.newPage()
    page.setDefaultTimeout(35000)
    const actions = []
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    page.on("websocket", socket => socket.on("framesent", ({payload}) => {
      const frame = JSON.parse(payload.toString())
      if (frame[3] === "event" && frame[4].event === "at-rest-native-iii") actions.push(frame[4].value.action)
    }))
    const $ = id => page.locator("#at-rest-" + id)
    const click = locator => touch ? locator.tap() : locator.click()
    const open = async details => {
      if (await details.getAttribute("open") === null) await click(details.locator(":scope > summary"))
    }
    const native = $("native-iii")
    const offer = $("first-turn-offer")
    const action = name => native.locator(`[data-native-iii="${name}"]`)
    const phase = expected => native.and(page.locator(`[data-phase="${expected}"]`)).waitFor()
    const selected = id => $("aperture").and(page.locator(`[data-selected="${id}"]`)).waitFor()
    const read = () => $("hook").evaluate(el => {
      const app = window.liveSocket.owner(el).getHook(el).appliance
      return {
        view: app.aperture.dataset.view, phase: app.native.phase, shown: app.element("first-turn-offer").textContent,
        door: app.native.door?.id ?? null, prospect: app.native.prospect, lock: Boolean(app.native.token),
        prepared: app.native.gallery?.prepared ?? null, nativeReceipt: Boolean(app.native.receipt),
        detent: app.element("detent").textContent, turn: app.context.standing.turn,
        sequence: app.context.standing.sequence, generation: app.context.generation,
        selected: app.selected, receiverOrdinal: app.context.receiver_revision[2],
        privateScope: app.context.scope, material: app.context.restep.acquired
      }
    })
    const noConsequence = state => {
      assert.equal(state.turn,0)
      assert.equal(state.material,null)
      assert.equal(state.detent,"")
      assert.equal(state.nativeReceipt,false)
    }
    const viewReturn = before => page.waitForFunction(view =>
      document.querySelector("#at-rest-aperture").dataset.view === view, before.view)

    await page.goto(route)
    await open(page.locator(".phx-connected #steward-profile"))
    const form = page.locator("#steward-credentials")
    await form.locator("#profile_name").fill(profiles[touch ? "touch" : "pointer"])
    await form.locator("#profile_password").fill("synthetic-private-passphrase")
    await Promise.all([page.waitForNavigation({waitUntil:"domcontentloaded"}),
      click(form.locator('[name="profile[action]"][value="return"]'))])
    await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"),build)
    await open($("things"))
    await click($("choice-ninth-perch"))
    await selected("ninth-perch")
    await open(native)
    await phase("rest")
    const rest = await read()
    assert.equal(rest.prepared,null)
    assert.ok(await offer.isHidden())

    await click(action("touch"))
    await phase("seated")
    await offer.waitFor()
    const seated = await read()
    assert.equal(seated.sequence,1)
    assert.equal(await $("hook").evaluate(el =>
      window.liveSocket.owner(el).getHook(el).appliance.context.restep.isolated),false)
    const planned = seated.prepared
    assert.equal(planned.door,"ROOMING/01")
    assert.equal(planned.pocket,"rooming:pretend/01/pocketing/01")
    assert.deepEqual(planned.center.map(x=>Number(x.toFixed(6))),[4.160936,1.63,-2.050143])
    assert.equal(seated.selected,"ninth-perch")
    assert.equal(seated.door,null)
    assert.equal(seated.lock,false)
    assert.equal(seated.privateScope,rest.privateScope)
    assert.ok(seated.shown.includes("Pocketing survey center in A"))
    const roomButton = native.locator('[data-native-door="ROOMING/01"]')
    assert.ok(await roomButton.isHidden())
    noConsequence(seated)

    const plan = $("gallery-plan")
    const gallery = process.env.PSM_CHECK_GALLERY === "1" ?
      await (await import("./gobbs_cr173_pointer.mjs")).checkPlan({page,touch,click,read,open,width:viewport.width}) : undefined
    const ordinary = $("door-regard")
    const count = actions.length
    await open(ordinary)
    await click(ordinary.locator('[data-direct-door="ROOMING/01"]'))
    await selected("ROOMING/01")
    const control = name => click(ordinary.locator(`[data-door-correction="${name}"]`))
    const center = ordinary.locator("[data-door-field=center]")
    await center.getByText("6.560204, 1.025000, -0.087106",{exact:true}).waitFor()
    const direct = await read()
    assert.deepEqual(direct.prepared,planned)
    assert.equal(direct.door,null)
    assert.equal(direct.lock,false)
    assert.equal(direct.phase,"seated")
    assert.match(direct.shown,/Selected · ROOMING\/01.*election pending.*LOCK open/)
    for (const name of ["hold","preview","pull","pull","withhold"]) await control(name)
    const corrections = await ordinary.locator("[data-door-corrections] li").allTextContents()
    assert.deepEqual(corrections,["Preview 0.00 → +0.10 EX-TENT","PULL +0.10 → +0.05 EX-TENT","PULL +0.05 → 0.00 EX-TENT"])
    await control("back")
    await viewReturn(seated)
    const beforeSwirl = await read()
    assert.deepEqual({...beforeSwirl,generation:seated.generation},seated)
    assert.ok(beforeSwirl.generation>seated.generation)
    assert.deepEqual(actions.slice(count),[])
    const door = ordinary.locator('[data-direct-door="ROOMING/01"]')
    const review = ordinary.locator("[data-door-review]")
    const history = () => review.locator("li").allTextContents()
    const reopen = async () => {
      await click(door)
      await selected("ROOMING/01")
      await center.waitFor()
      // Selection replies precede the next camera frame. Compare only after centering.
      await page.waitForFunction(expected => {
        const view = JSON.parse(document.querySelector("#at-rest-aperture").dataset.view)
        return view.center.every((value,i) => Math.abs(value-expected[i]) < 1e-6)
      }, (await center.textContent()).split(",").map(Number))
      assert.deepEqual(await ordinary.locator("[data-door-corrections] li").allTextContents(), [])
      assert.ok(await ordinary.locator('[data-door-correction="pull"]').isDisabled())
    }
    await reopen()
    const fresh = await read()
    assert.equal(fresh.privateScope,seated.privateScope)
    assert.equal(fresh.receiverOrdinal,seated.receiverOrdinal)
    assert.equal(fresh.lock,false)
    noConsequence(fresh)
    const marks = await ordinary.locator("[data-door-reading]").evaluate(el =>
      Object.fromEntries(["center","axis","cob"].map(name =>
        [name,el.querySelector("[data-door-field="+name+"]").textContent])))
    assert.match(marks.cob,/TIP/)
    let recorded = []
    if (baseline) assert.equal(await review.count(), 0)
    else {
      assert.equal(await review.getAttribute("open"), null)
      // Vary one field of a copy only. No injected context reaches the live Machine.
      const isolated = await $("hook").evaluate((el,galleryCheck) => {
        const {doorRegard: regard, context} = window.liveSocket.owner(el).getHook(el).appliance
        const {door, key} = regard.entry
        const mismatches = [
          {...context,scope:"other"},
          {...context,geometry_revision:"other"},
          ...(galleryCheck ? [{...context,standing:{...context.standing,revision:-1}}] : []),
          {...context,receiver_revision:[context.receiver_revision[0],-1,...context.receiver_revision.slice(2)]},
          {...context,selected:{...context.selected,door_receiver:"other"}},
          {...context,standing:{...context.standing,turn:2}}
        ]
        if (galleryCheck) {
          // Synthetic key operands only. Neither copy is a receipt or a native command.
          const acquired = {authored_origin:{file:"sample"},marks:{count:2}}
          const makeKey = value => regard.particular({...context,restep:{acquired:value}},door)
          for (const name of ["authored_origin","marks"]) {
            if (makeKey(acquired) === makeKey({...acquired,[name]:null})) return false
          }
        }
        return regard.history.has(key) &&
          mismatches.every(other => !regard.history.has(regard.particular(other,door)))
      },Boolean(gallery))
      assert.equal(isolated,true)
      for (let i=0;i<2;i++) {
        await open(review)
        await review.locator("li").first().waitFor()
        recorded = await history()
        assert.equal(recorded.length, 6)
        for (const correction of corrections) assert.ok(recorded.some(row => row.includes(correction)))
        assert.match(recorded.at(-1), /BACK/)
        assert.deepEqual(await read(), fresh)
        await click(review.locator("summary"))
      }
      await control("hold")
      await control("preview")
      await control("inverse")
      await control("preview")
      await control("reset")
      await control("withdraw")
      assert.ok(await ordinary.locator('[data-door-correction="preview"]').isDisabled())
    }
    await control("back")
    await viewReturn(seated)
    if (!baseline) {
      await reopen()
      await open(review)
      await review.locator("li").first().waitFor()
      const all = await history()
      assert.deepEqual(all.slice(0,6),recorded)
      assert.equal(all.length,13)
      recorded = all
      assert.match(all.join(" "), /Inverse.*Reset proposal.*Withdraw.*BACK/)
      await control("back")
      await viewReturn(seated)
    }
    const bearing = $("draft-bearing")
    await click(bearing)
    await $("aperture").and(page.locator('[data-regard-chart="B"]')).waitFor()
    assert.equal(await door.isVisible(),baseline)
    if (gallery) assert.ok(await plan.isHidden())
    if (baseline) await click(door)
    assert.equal((await read()).selected,"ninth-perch")
    await click($("ninth-switch"))
    await door.waitFor()
    assert.deepEqual(actions.slice(count),[])
    assert.deepEqual(errors,[])
    if (gallery) {
      await page.reload()
      await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
      await open($("things"))
      await click($("choice-ninth-perch"))
      await selected("ninth-perch")
      await open(native)
      await open(ordinary)
      await reopen()
      await open(review)
      await review.getByText(/No recorded changes here/).waitFor()
      assert.notEqual((await read()).privateScope,seated.privateScope)
      assert.deepEqual(await history(),[])
      gallery.reload = "new live scope, no recovered record"
    }
    rows.push({viewport,build,baseline,gallery,corrections,recorded,selectionRestored:true,
      marks,receiverOrdinals:[seated,direct,beforeSwirl,fresh].map(state => state.receiverOrdinal),
      sameLiveScope:true,turn:fresh.turn,sequence:fresh.sequence,preparedPocket:planned.pocket,
      activeLogAfterBack:[],nativeCommands:[],visibleDoorInB:baseline})
    await context.close()
  }
  await writeFile(process.argv[2],JSON.stringify(rows,null,2)+"\n")
} finally {
  await browser.close()
}
