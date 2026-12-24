import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const scratch = process.env.EARLINE_CR200_SCRATCH
const build = process.env.THIRTIETH_EXPECT_BUILD
const entrance = process.env.PSM_BROWSER_MACHINE_URL
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT)
const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
const output = []
const fixture = JSON.parse(await readFile(scratch + "/entering-fixture.json", "utf8"))
fixture.fresh = await readFile(scratch + "/fresh-profile", "utf8")

try {
  for (const [name, input] of [["fresh","touch"], ["a","keyboard"], ["b","touch"]]) {
    const touch = input === "touch"
    const ctx = await browser.newContext({viewport:{width:1100,height:900},hasTouch:touch,reducedMotion:"reduce"})
    await ctx.addInitScript(() => {
      window.headAContacts = []
      window.headAAudio = []
      const start = AudioScheduledSourceNode.prototype.start
      AudioScheduledSourceNode.prototype.start = function (...args) {
        window.headAAudio.push(this.constructor.name)
        return start.apply(this,args)
      }
      for (const type of ["pointerdown","pointerup","pointercancel","keydown"]) {
        document.addEventListener(type, event => {
          const target = event.target.closest?.("[data-native-iii], [data-plan-door], [data-en-netting-hold]")
          if (target) window.headAContacts.push({type, trusted:event.isTrusted,
            target:target.dataset.nativeIii || target.dataset.planDoor || (target.hasAttribute("data-en-netting-hold") ? "hold" : target.id),
            pointer:event.pointerType || null})
        }, true)
      }
    })
    const page = await ctx.newPage()
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    page.setDefaultTimeout(16000)
    const activate = locator => touch ? locator.tap() : locator.press("Enter")
    const open = async locator => {
      if (await locator.getAttribute("open") === null) await activate(locator.locator(":scope > summary"))
    }
    await page.goto(entrance)
    await open(page.locator(".phx-connected #steward-profile"))
    const credentials = page.locator("#steward-credentials")
    await credentials.locator("#profile_name").fill(fixture[name])
    await credentials.locator("#profile_password").fill("synthetic-private-passphrase")
    await credentials.locator('[name="profile[action]"][value="return"]').click()
    await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"),build)
    const hook = page.locator("#at-rest-hook")
    const state = () => hook.evaluate(node => {
      const app = window.liveSocket.owner(node).getHook(node).appliance
      return {turn:app.context.standing.turn, acquired:app.context.restep.acquired,
        lockPresent:Boolean(app.context.restep.token), phase:app.native.phase,
        room:app.native.rooming?.id || null, source:app.context.selected?.source || null}
    })
    const initial = await state()
    const audio = await page.evaluate(() => window.headAAudio.length)
    if (name === "fresh") {
      assert.equal(initial.phase,"rest")
      assert.equal(initial.turn,0)
      await open(page.locator("#at-rest-native-iii"))
      await activate(page.locator('[data-native-iii="touch"]'))
      await page.waitForFunction(() => {
        const hook = document.querySelector("#at-rest-hook")
        return window.liveSocket.owner(hook).getHook(hook).appliance.native.phase === "seated"
      })
    } else {
      assert.equal(initial.turn,1)
      await open(page.locator("#at-rest-things"))
      await activate(page.locator("#at-rest-choice-ninth-perch"))
      await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
      await open(page.locator("#at-rest-native-iii"))
    }
    const gallery = page.locator("#at-rest-gallery-plan")
    await gallery.waitFor()
    const surveyed = await hook.evaluate(node => {
      const app = window.liveSocket.owner(node).getHook(node).appliance
      return app.galleryPlan.rows.map(row => ({id:row.door.id, regular:row.regular,survey:row.survey,
        origin:row.door.registration.first,threshold:row.door.registration.threshold}))
    })
    assert.deepEqual(surveyed.map(row => row.regular),[0,45,90,135,180,225,270,315])
    assert.equal(surveyed.filter(row => Math.abs(row.regular-row.survey)>1e-6).length,7)
    const openState = await state()
    const selected = async n => {
      await activate(gallery.locator(`[data-plan-door="${n}"]`))
      const active = gallery.locator('[data-plan-door][aria-pressed="true"]')
      assert.equal(await active.count(),1)
      assert.equal(await active.getAttribute("data-plan-door"),String(n))
      assert.deepEqual(await state(),openState)
    }
    await selected(2)
    await selected(5)
    const contact = await page.evaluate(() => window.headAContacts)
    if (touch) assert.deepEqual(contact.filter(x=>["2","5"].includes(x.target)).map(x=>[x.type,x.target,x.trusted]),
      [["pointerdown","2",true],["pointerup","2",true],["pointerdown","5",true],["pointerup","5",true]])
    else assert.deepEqual(contact.filter(x=>["2","5"].includes(x.target)).map(x=>[x.type,x.target,x.trusted]),
      [["keydown","2",true],["keydown","5",true]])

    let held = null
    if (name !== "fresh") {
      await open(page.locator("#at-rest-understage"))
      await activate(page.locator('[data-docent="furnishing-ask"]'))
      await activate(page.locator("[data-en-purchasing-open]"))
      await open(page.locator("[data-en-netting]"))
      const hold = page.locator("[data-en-netting-hold]")
      const reading = page.locator("[data-en-netting-reading]")
      const status = page.locator("[data-en-netting-status]")
      const show = async text => {
        try {
          await page.waitForFunction(value => document.querySelector("[data-en-netting-reading]").textContent.includes(value),text)
        } catch (error) {
          throw new Error("Held read: " + (await reading.textContent()) + " · " + (await status.textContent()), {cause:error})
        }
      }
      const release = () => activate(page.locator("[data-en-netting-release]"))
      if (touch) {
        await hold.scrollIntoViewIfNeeded()
        const rect = await hold.boundingBox()
        const client = await ctx.newCDPSession(page)
        const x = Math.round(rect.x + rect.width / 2)
        const y = Math.round(rect.y + rect.height / 2)
        const start = () => client.send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[{x,y}]})
        const end = kind => client.send("Input.dispatchTouchEvent",{type:kind,touchPoints:[]})
        await start()
        await end("touchCancel")
        assert.equal(await reading.textContent(),"")
        await start()
        await show("Held field-side")
        held = await reading.textContent()
        await end("touchEnd")
        assert.equal(await reading.textContent(), held)
        await start()
        await end("touchCancel")
        await page.waitForFunction(() => document.querySelector("[data-en-netting-status]").textContent.includes("Gesture cancelled. Held reference retained."))
        assert.equal(await reading.textContent(), held)
      } else {
        await activate(hold)
        await show("Held field-side")
        held = await reading.textContent()
      }
      await activate(page.locator('[data-en-net-move="down"]'))
      await page.waitForFunction(previous => {
        const current = document.querySelector("[data-en-netting-reading]").textContent
        return current !== previous && current.includes("Held field-side")
      },held)
      const wobble = await reading.textContent()
      assert.deepEqual(wobble.split("\n").slice(0,2),held.split("\n").slice(0,2))
      await release()
      await page.waitForFunction(() => document.querySelector("[data-en-netting-reading]").textContent === "")
      await activate(hold)
      await show("Held field-side")
      assert.deepEqual((await reading.textContent()).split("\n").slice(0,2),held.split("\n").slice(0,2))
      await release()
      await page.waitForFunction(() => document.querySelector("[data-en-netting-reading]").textContent === "")
    }
    assert.deepEqual(await state(),openState)
    assert.equal((await state()).lockPresent,false)
    assert.equal(await page.evaluate(() => window.headAAudio.length),audio)
    assert.deepEqual(errors,[])
    output.push({name,input,materialTurn:initial.turn,phase:openState.phase,
      rooming:openState.room,lockPresent:openState.lockPresent,surveyed,held,
      trace:await page.evaluate(() => window.headAContacts),quiet:true})
    await writeFile(scratch + "/contact.json", JSON.stringify({build,output}, null, 2))
    await ctx.close()
  }
} finally {
  await browser.close()
}
await writeFile(scratch + "/contact.json", JSON.stringify({build,output}, null, 2))
process.env.EARLINE_CR199_SCRATCH = scratch
await import("../earline-head-cr199/browser-readback.mjs")
