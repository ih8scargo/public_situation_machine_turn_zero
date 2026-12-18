import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const fixture = JSON.parse(await readFile(process.env.PSM_CR109_FIXTURE_FILE, "utf8"))
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const usingDesktop = process.env.PSM_ACTUAL_FOLDER_CHOOSER === "1"
const expectDenied = usingDesktop && process.env.PSM_EXPECT_LOCAL_FILE_REFUSAL === "1"
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const browser = await chromium.launch({
  executablePath:process.env.STEERING_CHROMIUM, headless:!usingDesktop,
  args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]
})
const errors = []
const page = await browser.newPage({viewport:{width:1280,height:820}})
page.on("pageerror", error => errors.push(error.message))
page.setDefaultTimeout(60000)

try {
  assert.equal((await page.goto(entrance)).status(),200)
  const profilePanel = page.locator(".phx-connected #steward-profile")
  await profilePanel.locator(":scope > summary").click()
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(fixture.teacher)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await form.locator('[name="profile[action]"][value="return"]').click()
  await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"),build)

  const hook = page.locator("#at-rest-hook")
  const snapshot = () => hook.evaluate(element => {
    const app = window.liveSocket.owner(element).getHook(element).appliance
    return {standing:app.context.standing, receiver:app.context.receiver_revision,
      view:JSON.parse(app.aperture.dataset.view), source:app.context.selected.source}
  })
  await page.locator("#at-rest-things > summary").click()
  await page.locator("#at-rest-choice-ninth-perch").click()
  await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
  await page.evaluate(() => new Promise(done => requestAnimationFrame(() => requestAnimationFrame(done))))
  const before = await snapshot()

  const regard = page.locator("#at-rest-conjoint")
  if (await regard.getAttribute("open") === null) await regard.locator(":scope > summary").click()
  const camera = regard.locator("[data-there-here-camera]")
  await camera.locator("..").waitFor()
  await regard.getByText(/Camera View A/).waitFor()
  const cameraRead = () => camera.evaluate(element => JSON.parse(element.dataset.reading))
  const a = await cameraRead()
  const reading = () => hook.evaluate(element =>
    window.liveSocket.owner(element).getHook(element).appliance.conjointRegard.measurement.placed_inscriptions.there_here)
  const pointsA = await reading()
  assert.ok(Math.abs(pointsA.opening.developed - 2.5132242802596187) < 1e-8)
  assert.equal(pointsA.opening.boundary_gap,0)
  assert.equal(pointsA.opening.tangent_difference,0)
  assert.equal(pointsA.opening.mounted,null)
  assert.ok(Math.abs(pointsA.two.up[1][1]-pointsA.two.up[0][1]-2)<1e-9)
  assert.ok(Math.abs(pointsA.near_corner.extent-Math.SQRT2)<1e-9)
  assert.ok(a.field.vertical > 0 && a.field.horizontal > 0)
  assert.ok(a.points.every(point => !point.visible || point.projected))
  const pos = ([x,y,z]) => [x+3,z+5.02,.4-y]
  const dir = ([x,y,z]) => [x,z,-y]
  const close = (x,y) => x.every((item,i) => Math.abs(item-y[i]) < 1e-8)

  await regard.locator('[data-conjoint-action="B"]').click()
  await regard.getByText(/Camera View B/).waitFor()
  const b = await cameraRead()
  const pointsB = await reading()
  const nativeB = (await snapshot()).view
  const along = nativeB.center.map((value,i)=>value-nativeB.eye[i])
  const distance = Math.hypot(...along)
  assert.ok(close(b.position,pos(nativeB.eye)))
  assert.ok(close(b.direction,dir(along.map(value=>value/distance))))
  assert.ok(pointsA.two.up.every((point,i)=>close(pos(point),pointsB.two.up[i])))
  await regard.locator('[data-conjoint-action="return"]').click()
  await page.waitForFunction(pose => document.querySelector("#at-rest-aperture").dataset.view === pose, JSON.stringify(before.view))
  assert.deepEqual(await snapshot(),before)

  const opener = page.locator("#at-rest-groundward-open")
  await opener.click()
  const folder = page.locator("#at-rest-groundward")
  await folder.getByRole("button",{name:"Garden Situationing",exact:true}).click()
  await folder.getByRole("button",{name:"Garden observations",exact:true}).click()
  await folder.getByRole("button",{name:"Parent Folder",exact:true}).click()
  await folder.getByRole("button",{name:"Garden Notes",exact:true}).click()
  await folder.getByRole("heading",{name:"Garden Notes",exact:true}).waitFor()
  assert.match(await folder.locator("#at-rest-groundward-opening").textContent(), /THE PUBLIC.*E ENGAGINGMENTING/)
  assert.match(await folder.locator("#at-rest-groundward-source").textContent(), /garden-notes\.txt · sha256:[a-f0-9]{64}/)

  const status = folder.locator("#at-rest-groundward-local-status")
  const localFolder = folder.getByRole("button",{name:"Choose local folder",exact:true})
  const localFile = folder.getByRole("button",{name:"Check local file",exact:true})
  assert.ok(await localFile.isDisabled())

  if (!usingDesktop) {
    const bytes = await readFile("priv/grounding/garden-notes.txt","utf8")
    await page.evaluate(bytes => {
      window.showDirectoryPicker = async () => ({
        resolve:async () => ["garden-notes.txt"], queryPermission:async () => "granted"
      })
      window.showOpenFilePicker = async () => [{getFile:async () => new File([bytes],"garden-notes.txt")}]
    },bytes)
  }
  console.log("Elect the local folder")
  await localFolder.click()
  if (expectDenied) {
    await status.getByText("Local folder access refused.",{exact:true}).waitFor()
    console.log("Native browser refused local Folder access")
  } else {
    await status.getByText(/Local folder elected/).waitFor({timeout:120000})
    console.log("Elect the registered local file")
    await localFile.click()
    await status.getByText(/Local file matches the exact Groundward revision/).waitFor({timeout:120000})
    console.log("Local File revision verified")
    await folder.getByRole("button",{name:"Forget local folder",exact:true}).click()
  }
  assert.ok(await localFile.isDisabled())
  await folder.getByRole("button",{name:"Parent Folder",exact:true}).click()
  await folder.getByRole("heading",{name:"My personal Folder",exact:true}).waitFor()
  assert.equal(await folder.locator("#at-rest-groundward-preview").textContent(),"")
  await folder.getByRole("button",{name:"Return",exact:true}).click()
  await folder.waitFor({state:"hidden"})
  assert.deepEqual(await snapshot(),before)
  assert.ok(await opener.evaluate(element => element === document.activeElement))
  assert.deepEqual(errors,[])
  await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({
    build, chartA:a, chartB:b, pointsA, pointsB, verifiedLocalFile:!expectDenied, exactReturn:true,
    actualNativePicker:usingDesktop, nativePickerRefused:expectDenied
  }), {mode:0o600})
} finally {
  await browser.close()
}
