import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const route = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const shown = process.env.PSM_PREPARED_CENTER_VISIBLE === "1"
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
    page.setDefaultTimeout(15000)
    const cdp = await context.newCDPSession(page)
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
    const publicState = ({privateScope, material, view, ...state}) =>
      ({...state, view: JSON.parse(view), materialPresent: Boolean(material)})
    const noConsequence = state => {
      assert.equal(state.turn,0)
      assert.equal(state.material,null)
      assert.equal(state.detent,"")
      assert.equal(state.nativeReceipt,false)
    }
    const viewReturn = before => page.waitForFunction(view =>
      document.querySelector("#at-rest-aperture").dataset.view === view, before.view)

    async function swirl(angle) {
      const canvas = $("canvas")
      await canvas.evaluate(el => el.scrollIntoView({block:"center"}))
      const start = await canvas.evaluate(el => {
        const r = el.getBoundingClientRect()
        for (let i=0; i<12; i++) {
          const t = Math.PI*i/6
          if (document.elementFromPoint(r.x+r.width*(.5+.18*Math.cos(t)),
            r.y+r.height*(.5+.18*Math.sin(t))) === el) return t
        }
      })
      assert.notEqual(start,undefined,"The first SWIRL point is on the ordinary canvas.")
      const r = await canvas.boundingBox()
      const count = touch ? 96 : 30
      const point = i => {
        const t = start + angle*i/count
        const radius = .18 + .07*i/count
        return {x:r.x+r.width*(.5+radius*Math.cos(t)),y:r.y+r.height*(.5+radius*Math.sin(t)),id:1}
      }
      if (touch) {
        await cdp.send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[point(0)]})
        for (let i=1; i<=count; i++) await cdp.send("Input.dispatchTouchEvent",{type:"touchMove",touchPoints:[point(i)]})
        await cdp.send("Input.dispatchTouchEvent",{type:"touchEnd",touchPoints:[]})
      } else {
        const from = point(0)
        await page.mouse.move(from.x,from.y)
        await page.mouse.down()
        for (let i=1; i<=count; i++) {
          const {x,y} = point(i)
          await page.mouse.move(x,y)
        }
        await page.mouse.up()
      }
    }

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
    const planned = seated.prepared
    assert.equal(planned.door,"ROOMING/01")
    assert.equal(planned.pocket,"rooming:pretend/01/pocketing/01")
    assert.deepEqual(planned.center.map(x=>Number(x.toFixed(6))),[4.160936,1.63,-2.050143])
    assert.equal(seated.selected,"ninth-perch")
    assert.equal(seated.door,null)
    assert.equal(seated.lock,false)
    assert.equal(seated.privateScope,rest.privateScope)
    assert.equal(seated.shown.includes("Pocketing survey center in A"),shown)
    const roomButton = native.locator('[data-native-door="ROOMING/01"]')
    assert.ok(await roomButton.isHidden())
    noConsequence(seated)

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
    if (shown) assert.match(direct.shown,/Selected · ROOMING\/01.*election pending.*LOCK open/)
    for (const name of ["hold","preview","pull","pull","withhold"]) await control(name)
    const corrections = await ordinary.locator("[data-door-corrections] li").allTextContents()
    assert.deepEqual(corrections,["Preview 0.00 → +0.10 EX-TENT","PULL +0.10 → +0.05 EX-TENT","PULL +0.05 → 0.00 EX-TENT"])
    await control("back")
    await viewReturn(seated)
    const beforeSwirl = await read()
    assert.deepEqual({...beforeSwirl,generation:seated.generation},seated)
    assert.ok(beforeSwirl.generation>seated.generation)
    assert.deepEqual(actions.slice(count),[])
    await click(ordinary.locator(":scope > summary"))

    await swirl(.75*Math.PI)
    let adverse
    try {
      await $("native-status").getByText(/signed SWIRL stopped short/).waitFor({timeout:3500})
      adverse = await $("native-status").textContent()
    } catch (error) {
      if (!touch) throw error
      adverse = await $("native-status").textContent()
    }
    const stayed = await read()
    assert.equal(stayed.phase,"seated")
    assert.deepEqual(stayed.prepared,planned)
    noConsequence(stayed)
    assert.ok(await roomButton.isHidden())

    let within, ready, locked, returned, unlocked, withdrawn
    for (let attempt=0;attempt<2;attempt++) {
      if ((await read()).phase==="seated") await swirl(1.75*Math.PI)
      try {
        await roomButton.waitFor({timeout:3000})
        within = await read()
        break
      } catch (error) {
        if (!touch) throw error
      }
    }
    if (within) {
      assert.equal(within.door,null)
      assert.deepEqual(within.prepared,planned)
      assert.equal(within.selected,"ninth-perch")
      await click(roomButton)
      await selected("ROOMING/01")
      await click(action("door"))
      await phase("rooming")
      await click(action("pocket"))
      await action("lock").waitFor()
      ready = await read()
      assert.deepEqual(ready.prospect.address,[0,0])
      assert.equal(ready.lock,false)
      await click(action("lock"))
      await action("unlock").waitFor()
      locked = await read()
      assert.equal(locked.lock,true)
      if (shown) assert.match(locked.shown,/Pocketing address \[0, 0\].*Native LOCK held/)
      await click(action("return"))
      await viewReturn(rest)
      returned = await read()
      assert.deepEqual({...returned,view:locked.view},locked)
      await click(action("unlock"))
      await action("lock").waitFor()
      unlocked = await read()
      assert.equal(unlocked.lock,false)
      assert.deepEqual(unlocked.prospect,locked.prospect)
      await click(action("close"))
      await phase("within")
      withdrawn = await read()
      assert.equal(withdrawn.door,null)
      assert.equal(withdrawn.prospect,null)
      assert.equal(withdrawn.lock,false)
      assert.equal(withdrawn.selected,"ROOMING/01")
      for (const row of [within,ready,locked,returned,unlocked,withdrawn]) noConsequence(row)
    }
    assert.deepEqual(errors,[])
    rows.push({viewport,rest:publicState(rest),seated:publicState(seated),direct:publicState(direct),
      surveyedDoorCenter:[6.560204,1.025,-0.087106],corrections,beforeSwirl:publicState(beforeSwirl),
      adverse, stayed:publicState(stayed), afterFull:publicState(await read()),
      ...Object.fromEntries(Object.entries({within,ready,locked,returned,unlocked,withdrawn})
        .filter(([,value])=>value).map(([name,value])=>[name,publicState(value)]))})
    await writeFile(process.env.PSM_EVIDENCE,JSON.stringify({build,shown,rows},null,2)+"\n")
    await context.close()
  }
} finally {
  await browser.close()
}
console.log("CR-173 · TWO PURCHASES ·", build, shown ? "readout exposed" : "removal comparison")
