import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const route = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const profiles = JSON.parse(await readFile(process.env.PSM_CR173_RESOUNDING_FIXTURE, "utf8"))
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
assert.match(route, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const rows = []

try {
  const atlas = process.env.PSM_CHECK_BARS === "1"
  const empty = atlas && process.env.PSM_THIRTIETH_FIXTURE_EXTENTS === "0"
  const released = !empty && process.env.PSM_THIRTIETH_SYNTHETIC_RESTEP === "1"
  let sibling
  for (const mode of ["sibling","pointer","touch","keyboard","sibling"]) {
    const touch = mode === "touch"
    const viewport = touch ? {width:390,height:844} : {width:1280,height:920}
    const context = await browser.newContext({viewport,hasTouch:touch,reducedMotion:"reduce"})
    const page = await context.newPage()
    page.setDefaultTimeout(100000)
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
    const action = name => native.locator(`[data-native-iii="${name}"]`)
    await page.goto(route)
    await open(page.locator(".phx-connected #steward-profile"))
    const form = page.locator("#steward-credentials")
    await form.locator("#profile_name").fill(profiles[mode])
    await form.locator("#profile_password").fill("synthetic-private-passphrase")
    await Promise.all([page.waitForNavigation({waitUntil:"domcontentloaded"}),
      click(form.locator('[name="profile[action]"][value="return"]'))])
    await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"),build)
    await open($("things"))
    await click($("choice-ninth-perch"))
    await $("aperture").and(page.locator('[data-selected="ninth-perch"]')).waitFor()
    await open(native)
    const read = () => $("hook").evaluate(el => {
      const {standing,restep} = window.liveSocket.owner(el).getHook(el).appliance.context
      return {turn:standing.turn,sequence:standing.sequence,...restep}
    })
    const before = await read()
    assert.equal(before.turn,0)
    assert.ok(before.prepared)
    if (mode === "sibling") {
      if (sibling) assert.deepEqual(before,sibling)
      sibling = before
      await context.close()
      continue
    }
    const activate = locator => mode === "keyboard" ? locator.press("Enter") : click(locator)
    await activate(action("material-lock"))
    await action("material-unlock").waitFor()
    if (mode === "keyboard") {
      await activate(action("material-unlock"))
      await action("material-lock").waitFor()
      assert.equal((await read()).token,null)
      assert.equal((await read()).turn,0)
      await activate(action("material-lock"))
      await action("material-unlock").waitFor()
    }
    const held = await read()
    const lanterns = atlas ? await (await import("./gobbs_cr173_bars.mjs")).checkLanterns({
      page,touch,click,read,open,width:viewport.width,mode
    }) : undefined
    assert.ok(held.pending_buttoning?.pin)
    assert.deepEqual(held.prepared.plane,before.prepared.plane)
    assert.deepEqual(held.elected_line.charts,held.prepared.signed_corners)
    // Negative protocol probes are separate from the Human gesture count.
    const refuse = async patch => {
      const result = await $("hook").evaluate((el, data) => new Promise(resolve => {
        const hook = window.liveSocket.owner(el).getHook(el)
        const {scope,geometry_revision,receiver_revision} = hook.appliance.context
        hook.pushEvent("at-rest-native-iii",{scope,geometry_revision,receiver_revision,...data},
          reply => resolve({refused:Boolean(reply.refusal),turn:reply.context.standing.turn,
            sequence:reply.context.standing.sequence, receipt:reply.context.restep.acquired}))
      }),{action:"restep-sweep",face:"A",token:held.token,from:[300,0],toward:[300,360],...patch})
      return result
    }
    for (const patch of [{scope:"expired"},{face:"B"},{paired_preview:true},{token:"expired"}])
      assert.deepEqual(await refuse(patch),{refused:true,turn:0,sequence:held.sequence,receipt:null})
    const probeCount = actions.length
    if (mode === "keyboard") await activate(action("restep-accessible"))
    else {
      const canvas = $("canvas")
      await canvas.evaluate(el => el.scrollIntoView({block: "center"}))
      const monitorPoint = () => canvas.evaluate(el => {
        const rect = el.getBoundingClientRect()
        for (const y of [.13, .1, .15, .17]) {
          for (const x of [.5, .45, .55, .4, .6, .35, .65]) {
            const point = {x: rect.left + x * rect.width, y: rect.top + y * rect.height}
            if (document.elementFromPoint(point.x, point.y) === el) return {...point, height: rect.height}
          }
        }
        return null
      })
      const start = await monitorPoint()
      assert.ok(start)
      const stroke = async dy => {
        const {x,y,height} = start
        if (touch) {
          for (const [type,touchPoints] of [["touchStart",[{x,y}]],["touchMove",[{x,y:y+dy*height}]],["touchEnd",[]]])
            await cdp.send("Input.dispatchTouchEvent",{type,touchPoints})
        } else {
          await page.mouse.move(x,y)
          await page.mouse.down()
          await page.mouse.move(x,y+dy*height)
          await page.mouse.up()
        }
      }
      if (!touch) {
        await page.mouse.move(start.x,start.y)
        await page.mouse.down()
        await page.waitForFunction(() => document.querySelector("#at-rest-understage").open)
        await page.mouse.up()
        await $("understage").locator('[data-understage="return"]').press("Enter")
        await page.waitForFunction(() => !document.querySelector("#at-rest-understage").open)
        await canvas.evaluate(el => el.scrollIntoView({block:"center"}))
      }
      await stroke(-.06)
      await stroke(.02)
      assert.deepEqual(await read(),held)
      assert.ok(!actions.slice(probeCount).includes("restep-sweep"))
      await stroke(.48)
    }
    await $("restep-status").filter({hasText:released ? /RE-CLASPED/ : empty ? /Insufficient/ : /HELD/}).waitFor()
    const after = await read()
    if (atlas) {
      assert.equal(await $("restep-status").evaluate(el=>getComputedStyle(el).position),"static")
      if (released) assert.match(await $("gallery-plan").locator("[data-material-cross]").textContent(),/Filed TURN 1/)
    }
    if (!released && !empty) assert.match(await $("restep-status").textContent(),/pointerInterval.*Y relative to Ground = -0\.37/)
    assert.equal(actions.slice(probeCount).filter(a=>a==="restep-sweep").length,1)
    if (released) {
      if (atlas) {
        assert.deepEqual(after.acquired.isolated_extent,{opening:1,issued:1,remaining:0,
          unit:"EX-TENT",turn:1,office:"new-aperture",prepared:null,carried:0,physicalPayout:null})
        assert.ok(after.acquired.seventh_material)
        assert.match(await $("restep-status").textContent(),/issued 1 · remaining 0/)
      }
      assert.equal(after.turn,1)
      assert.equal(after.sequence,held.sequence+1)
      assert.equal(after.token,null)
      assert.deepEqual(await refuse({}),{refused:true,turn:1,sequence:after.sequence,receipt:after.acquired})
      for (const key of ["plane","signed_corners","pocket","address","reservation","draft_revision"])
        assert.deepEqual(after.acquired[key],held.prepared[key],key)
      for (const key of ["pending","pin","election","frame"])
        assert.equal(after.acquired.saved_rooming[key],held.pending_buttoning[key])
    } else assert.deepEqual(after,held)
    await page.reload()
    await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
    await page.waitForFunction(() => {
      const el = document.querySelector("#at-rest-hook")
      return window.liveSocket.owner(el)?.getHook(el)?.appliance?.context?.standing
    })
    const restored = await read()
    assert.equal(restored.token,null)
    assert.equal(restored.turn,after.turn)
    assert.equal(restored.sequence,after.sequence)
    assert.deepEqual(restored.acquired,after.acquired)
    assert.deepEqual(errors,[])
    rows.push({mode,lanterns:mode==="pointer"?lanterns:lanterns?.length,
      extent:after.acquired?.isolated_extent,turn:after.turn,sequence:[held.sequence,after.sequence],
      expected:held.prepared.plane,acquired:after.acquired?.plane??null, probes:4, duplicateRefused:released, reload:true, actions})
    await writeFile(process.argv[2],JSON.stringify({build,released,rows},null,2))
    await context.close()
  }
  await writeFile(process.argv[2],JSON.stringify({build,released,rows,siblingUnchanged:true},null,2))
} finally { await browser.close() }
