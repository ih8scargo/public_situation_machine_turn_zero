import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {readFile, writeFile} from "node:fs/promises"
import {join} from "node:path"
import {pathToFileURL} from "node:url"

const scratch = process.env.GOBBS_CONJOINT_SCRATCH
const fixture = JSON.parse(await readFile(join(scratch,"browser-fixture.json"),"utf8"))
const url = "http://127.0.0.1:" + process.env.GOBBS_CONJOINT_PORT + "/machine/at-rest"
assert.match(url, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
if (process.env.EARLINE_DIRECTED_ONLY !== "1") {
  const {chromium} = await import(process.env.STEERING_PLAYWRIGHT)
  const browser = await chromium.launch({executablePath:process.env.GOBBS_CONJOINT_CHROMIUM,
    args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})
  const slices = []
  let savedMaterial, savedPose
  try {
    for (const [device, touch] of [["desktop",false],["mobile-emulated",true],["desktop-return",false]]) {
      const context = await browser.newContext({hasTouch:touch,viewport:touch?{width:390,height:844}:{width:1280,height:920}})
      const page = await context.newPage()
      page.setDefaultTimeout(18000)
      const act = locator => touch ? locator.tap() : locator.press("Enter")
      const open = async locator => {
        if (!await locator.evaluate(node=>node.open)) await act(locator.locator(":scope > summary"))
      }
      const authenticate = async () => {
        await page.goto(url)
        await open(page.locator(".phx-connected #steward-profile"))
        const form = page.locator("#steward-credentials")
        await form.locator("#profile_name").fill(fixture.a)
        await form.locator("#profile_password").fill("synthetic-private-passphrase")
        const submit = form.locator('[name="profile[action]"][value="return"]')
        await submit.evaluate(button => button.form.requestSubmit(button))
        await page.locator("#steward-authenticated").waitFor({state:"attached"})
      }
      try {
        await authenticate()
      } catch {
        await authenticate()
      }
      assert.equal(await page.locator("#at-rest").getAttribute("data-build"),fixture.build)
      await open(page.locator("#at-rest-things"))
      const choose = page.locator("#at-rest-choice-ninth-perch")
      if (touch) await choose.tap(); else await choose.click()
      const aperture = page.locator("#at-rest-aperture")
      try {
        await page.waitForFunction(() => {
          const root = document.querySelector("#at-rest-hook")
          const app = window.liveSocket?.owner(root)?.getHook(root)?.appliance
          return app?.context?.selected?.id === "ninth-perch"
        })
      } catch (error) {
        throw new Error("NINTH selection did not settle on " + device + " (" + await aperture.getAttribute("data-renderer") + ")", {cause:error})
      }
      const hook = page.locator("#at-rest-hook")
      const snapshot = () => hook.evaluate(node => {
        const app = window.liveSocket.owner(node).getHook(node).appliance
        return {turn:app.context.standing.turn, acquired:app.context.restep.acquired,
          lock:Boolean(app.context.restep.token), selected:app.context.selected.source}
      })
      const initial = await snapshot()
      assert.equal(initial.turn,1)
      assert.equal(initial.lock,false)
      assert.ok(initial.acquired)
      if (savedMaterial) assert.deepEqual(initial,savedMaterial)
      else savedMaterial = initial

      await open(page.locator("#at-rest-native-iii"))
      const gallery = page.locator("#at-rest-gallery-plan")
      await gallery.waitFor()
      const seen = []
      for (const door of [1,2,3,4,5,6,7,8]) {
        const option = gallery.locator('[data-plan-door="'+door+'"]')
        await act(option)
        assert.equal(await option.getAttribute("aria-pressed"),"true")
        assert.equal(await gallery.locator('[data-plan-door][aria-pressed="true"]').count(),1)
        seen.push(door)
      }
      const surveyed = await hook.evaluate(node=>window.liveSocket.owner(node).getHook(node).appliance.galleryPlan.rows
        .map(({door,regular,survey})=>({id:door.id,regular,survey})))
      assert.deepEqual(await snapshot(),initial)
      await act(page.locator("#at-rest-native-iii > summary"))

      const panel = page.locator("#at-rest-conjoint")
      await open(panel)
      await page.locator('#at-rest-conjoint[data-chart="A"]').waitFor()
      const control = name => panel.locator('[data-conjoint-action="'+name+'"]')
      const status = panel.locator("[data-conjoint-status]")
      if (!savedPose) {
        await act(control("B"))
        await page.locator('#at-rest-conjoint[data-chart="B"]').waitFor()
        const entry = await aperture.getAttribute("data-view")
        await page.locator("#at-rest-canvas").press("ArrowRight")
        await page.waitForFunction(previous=>document.querySelector("#at-rest-aperture").dataset.view !== previous,entry)
        savedPose = await aperture.getAttribute("data-view")
        await act(control("remember-regard"))
        await status.getByText(/retained under the authenticated Groundward Holding/).waitFor()
      } else {
        await act(control("recover-regard"))
        await status.getByText(/Retained View B/).waitFor()
        await page.waitForFunction(previous=>document.querySelector("#at-rest-aperture").dataset.view === previous,savedPose)
      }
      assert.deepEqual(await snapshot(),initial)
      slices.push({device,touch,view:await aperture.getAttribute("data-view"),regularAndSurvey:surveyed,
        ordinaryDoorRegards:seen,turn:initial.turn,lockAbsent:true,exactAcquiredAndSource:true})
      const steward = page.locator("#steward-profile")
      await open(steward)
      await act(steward.locator('[value="relinquish"]'))
      await page.locator("#steward-authenticated").waitFor({state:"detached"})
      await context.close()
      await writeFile(join(scratch,"device-return.json"), JSON.stringify(slices,null,2))
    }
  } finally {
    await browser.close()
  }
}

const source = "docs/engineering/hardening-appliance-hallway/gobbs-groundward-standing/cr207/browser.mjs"
const seal = "232c3991963a41e1d83cf7e75566b5b3982c8dcc"
const original = execFileSync("git",["show",seal+":"+source],{encoding:"utf8"})
const script = join(scratch,"head-a-ordinary-cr207.mjs")
const roomLoop = 'for (const room of rooms) {'
const sourceRows = '        assert.deepEqual(selected.e.paths,e14.groundward_incidence.e.paths)'
assert.ok(original.includes(roomLoop) && original.includes(sourceRows))
const extended = original.replace(roomLoop, `await choose("[data-en-ex-center-extent]","center")
      const localityCenter = await readClip()
      assert.equal(localityCenter.oag.selection.choice,"center")
      const localityReadback = []
      ` + roomLoop)
  .replace(sourceRows, sourceRows + `
        assert.deepEqual(spatial.oag.selection,localityCenter.oag.selection)
        assert.equal(spatial.oag.registration,e14.oag.registration)
        assert.deepEqual(spatial.grounded,e14.grounded)
        assert.deepEqual(spatial.surface,e14.surface)
        assert.equal(selected.choices.length,16)
        localityReadback.push({rooming:room.id, floor:selected.gallery.floor_source,
          threshold:selected.gallery.threshold_source, table:selected.gallery.table,
          inverse:selected.gallery.inverse, selection:spatial.oag.selection, corners:selected.choices})
`)
  .replace('letterClosure:{lexical:', 'localityReadback, letterClosure:{lexical:')
assert.ok(extended.includes('localityReadback, letterClosure'))
await writeFile(script, extended)
await import(pathToFileURL(script))
