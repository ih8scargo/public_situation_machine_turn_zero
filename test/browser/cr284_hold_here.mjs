import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const fixture = JSON.parse(await readFile(process.env.PSM_CR284_FIXTURE_FILE, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:4374\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const errors = []

async function enter(profile, method, openHarbor = true) {
  const hasTouch = method === "touch"
  const ctx = await browser.newContext({
    viewport: method === "touch" ? {width: 390, height: 840} : {width: 1280, height: 920},
    hasTouch, reducedMotion: "reduce"
  })
  const page = await ctx.newPage()
  page.setDefaultTimeout(90000)
  page.on("pageerror", error => errors.push(error.message))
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
  await form.locator('[name="profile[action]"][value="return"]').click({noWaitAfter:true})
  await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
  const open = async () => {
    if (await part("harbor-chart").isVisible()) return
    await page.locator(".phx-connected #steward-authenticated").waitFor({state: "attached"})
    const ninth = page.locator("#at-rest-choice-ninth-perch")
    await reveal(page.locator("#at-rest-things"), ninth)
    await press(ninth)
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
    await details(page.locator("#at-rest-understage"))
    await details(part("harbor"))
    await details(part("exchange"))
  }
  const panel = page.locator("[data-docent-furnishing]")
  const part = key => panel.locator(`[data-en-${key}]`)
  const control = key => panel.locator(`[data-docent="furnishing-${key}"]`)
  const act = async (key, pattern) => {
    await press(control(`ex-${key}`))
    const status = part("ex-status")
    await status.getByText(pattern).waitFor().catch(async error => {
      throw new Error(`${key}: ${await status.textContent()}`, {cause: error})
    })
  }
  const snapshot = () => page.locator("#at-rest-hook").evaluate(node => {
    const app = window.liveSocket.owner(node).getHook(node).appliance
    return {standing: app.context.standing, restep: app.context.restep,
      selected: app.context.selected, view: app.aperture.dataset.view}
  })
  const fill = token => part("ex-invitation").fill(token)
  if (openHarbor) await open()
  const native = async (event, fields) => {
    for (let attempt = 0; attempt < 3; attempt++) {
      await page.waitForFunction(() => {
        const node = document.querySelector("#at-rest-hook")
        return node && Boolean(window.liveSocket?.owner(node)?.getHook(node)?.appliance?.context?.selected)
      })
      const reply = await page.locator("#at-rest-hook").evaluate((node, {event, fields}) => {
        const app = window.liveSocket?.owner(node)?.getHook(node)?.appliance
        if (!app?.context?.selected) return null
        return new Promise(resolve => {
          const limit = setTimeout(() => resolve({missingReply:event, action:fields.action}), 30000)
          app.sendPreference(event, {source:app.context.selected.source, ...fields}, answer => {
            clearTimeout(limit)
            resolve(answer)
          })
        })
      }, {event, fields})
      if (reply?.missingReply) throw new Error(`No reply for ${reply.missingReply} ${reply.action}`)
      if (reply !== null) return reply
    }
    throw new Error("The ordinary NINTH hook was replaced before the request could be sent.")
  }
  const send = fields => native("at-rest-harbor-exchange", {purpose: "harbor-regard", ...fields})
  return {ctx, page, part, control, act, snapshot, fill, press, open, reveal, send, native}
}

async function checkTouch(profile) {
  const owner = await enter(profile, "keyboard", false)
  const native = owner.page.locator("#at-rest-native-iii")
  const button = native.locator('[data-native-iii="touch"]')
  await owner.reveal(native, button)
  await owner.press(button)
  const output = owner.page.locator("#at-rest-first-touch-purchase")
  await output.getByText(/COB .50 toward the Finger · Human .50 retained/).waitFor()
  const saved = () => owner.page.locator("#at-rest-hook").evaluate(node =>
    window.liveSocket.owner(node).getHook(node).appliance.context.native_iii.first_touch)
  const first = await saved()
  assert.equal(first.mode, "keyboard-or-assistive")
  assert.deepEqual(first.halves.map(row => row.id), ["human-retained", "cob-toward-finger"])
  assert.equal(first.presentation.viewport, null)
  assert.equal(first.poofingCrossLock, null)
  assert.equal(first.materialEffect, "none")
  await owner.page.reload()
  await owner.page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
  await owner.page.waitForFunction(() => {
    const node = document.querySelector("#at-rest-hook")
    return Boolean(node && window.liveSocket?.owner(node)?.getHook(node)?.appliance?.context?.native_iii?.first_touch)
  })
  assert.deepEqual(await saved(), first)
  await owner.ctx.close()
  return {mode:first.mode, bothHalves:true, exactReload:true, turn:first.turn}
}

async function checkOwner(pair) {
  const side = pair.chart
  const pupil = await enter(pair.pupil, side === "B" ? "touch" : "keyboard")
  const foreign = await enter(pair.foreign, "pointer")
  const invite = {invitation:pair.invitation}
  await pupil.part("harbor-chart").selectOption(side)
  await pupil.fill(pair.invitation)
  await pupil.act("metadata", /Private Regard/)
  await pupil.act("receive-hailing", /Receipt of Hailing/)
  const {receipt} = await pupil.send({action:"metadata", ...invite})
  assert.ok(receipt)
  const stageCenter = chart => pupil.send({action:"stage-center", ...invite, chart,
    registration:receipt.registration, center:receipt.projected_hailing.charts[chart].own_two})
  assert.ok((await stageCenter(side)).stage)
  const conjoint = pupil.page.locator("#at-rest-conjoint")
  const wall = conjoint.locator("[data-seated-wall]")
  if (await conjoint.getAttribute("open") === null) await pupil.press(conjoint.locator(":scope > summary"))
  await pupil.page.waitForFunction(() => {
    const node = document.querySelector("#at-rest-hook")
    return Boolean(node && window.liveSocket.owner(node).getHook(node).appliance.conjointRegard.measurement?.local_opening)
  })
  if (await wall.getAttribute("open") === null) await pupil.press(wall.locator(":scope > summary"))
  await pupil.press(wall.locator("[data-wall-elect]"))
  await pupil.page.locator("#at-rest-conjoint:not([open])").waitFor()
  const views = []
  for (const chart of [side, side === "A" ? "B" : "A"]) {
    const staged = await stageCenter(chart)
    assert.ok(staged.center_clip, staged.refusal)
    const address = {reference:staged.center_clip, chart, action:"trial"}
    const call = (trial_action, fields = {}, owner = pupil) =>
      owner.native("at-rest-center-clip", {...address, trial_action, ...fields})
    const prepared = await call("read")
    assert.ok(prepared.trial?.marks.length, prepared.refusal)
    const {marks, stamp} = prepared.trial
    const repeated = marks.find(mark => marks.filter(a => a.mark === mark.mark).length > 1)
    assert.ok(repeated)
    const different = marks.find(mark => mark.mark === repeated.mark && mark.identity !== repeated.identity)
    const first = await call("hold",{trial_stamp:stamp,mark:repeated.identity})
    assert.ok(first.trial, first.refusal)
    assert.equal(first.trial.original.material_point, undefined)
    assert.equal(first.trial.original.actual_material_point, null)
    assert.equal(first.trial.original.actual_material_datum, null)
    assert.ok((await call("hold",{trial_stamp:stamp,mark:different.identity})).refusal)
    const run = async (follows, angle) => call("try",{trial_stamp:stamp,follows,angle})
    const edge = await run("free-edge",90)
    const post = await run("fixed-post",-90)
    assert.ok(edge.trial, edge.refusal)
    assert.ok(post.trial, post.refusal)
    assert.notDeepEqual(edge.trial.preview.before, edge.trial.preview.point)
    assert.deepEqual(post.trial.preview.before, post.trial.preview.point)
    assert.deepEqual(edge.trial.original, post.trial.original)
    assert.deepEqual(edge.trial.sweep.return,edge.trial.sweep.before)
    assert.ok(edge.trial.sweep.inverse_residual < 1e-9)
    assert.equal(edge.trial.sweep.mounted_coupling,null)
    const section = edge.trial.separate_needle_section
    assert.deepEqual(section.positive.pair.return_order, ["two", "one"])
    assert.deepEqual(section.adverse.cuts.map(cut => cut.forward.inside), [true, false])
    assert.equal(section.adverse.pair, null)
    const wrong = await run("foreign-carrier",90)
    assert.equal(wrong.out_reading.after,null)
    assert.ok((await call("try",{trial_stamp:stamp,follows:"free-edge",angle:90},foreign)).refusal)
    assert.ok((await call("try",{chart:chart==="A"?"B":"A",trial_stamp:stamp,follows:"free-edge",angle:90})).refusal)
    const back = await call("back",{trial_stamp:stamp})
    assert.equal(back.trial.phase,"returned")
    assert.deepEqual(back.trial.exact_four,staged.stage.center.corners)
    assert.deepEqual(back.trial.original,first.trial.original)
    assert.equal(back.trial.turn,0)
    assert.equal(back.trial.effect,"none")
    console.error(`Verified signed CR-284 ${side}-start ${chart} before visible controls`)
    await pupil.open()
    await pupil.part("harbor-chart").selectOption(chart)
    await pupil.fill(pair.invitation)
    await pupil.act("metadata", /Receipt of Hailing|Shared lesson/)
    await pupil.act("stage-center", /Staged toward my TWO CENTER|Shared lesson/)
    const trial = pupil.part("ex-handle-trial")
    const handle = key => pupil.part(`ex-handle-${key}`)
    const shown = pattern => pupil.page.waitForFunction(pattern => {
      const output = document.querySelector("[data-en-ex-handle-values]")
      return Boolean(output && new RegExp(pattern).test(output.textContent))
    }, pattern.source)
    await pupil.reveal(trial, handle("read"))
    await pupil.press(handle("read"))
    await shown(/Choose your authored occurrence/)
    await handle("mark").selectOption(repeated.identity)
    await pupil.press(handle("hold"))
    await shown(/HOLD HERE/)
    await handle("follows").selectOption("free-edge")
    await handle("angle").selectOption("90")
    await pupil.press(handle("try"))
    await shown(/notice follows free edge/)
    await handle("follows").selectOption("fixed-post")
    await handle("angle").selectOption("0")
    await pupil.press(handle("try"))
    await shown(/notice follows fixed post/)
    await pupil.press(handle("back"))
    await shown(/BACK HERE.*ordered FOUR/)
    views.push({chart, mark:repeated.address, stood:back.trial.turn, effect:back.trial.effect, ordinaryControls:true})
  }
  await pupil.ctx.close()
  await foreign.ctx.close()
  return {startingChart:side,views}
}

try {
  const firstTouch = await checkTouch(fixture.fresh)
  const owners = []
  for (const pair of fixture.pairs) {
    owners.push(await checkOwner(pair))
    console.error("Verified ordinary CR-284 owner start " + pair.chart)
  }
  assert.deepEqual(errors,[])
  console.log(JSON.stringify({build,firstTouch,owners}))
} finally {
  await browser.close()
}
