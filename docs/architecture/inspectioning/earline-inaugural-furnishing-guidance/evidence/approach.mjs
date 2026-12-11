import assert from "node:assert/strict"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const expected = process.env.THIRTIETH_EXPECT_BUILD
const port = Number(new URL(entrance).port)
assert.equal(new URL(entrance).hostname, "127.0.0.1")
assert.ok(port > 0 && ![4310, 4351, 4360, 4361, 4362, 4363, 4364, 4365].includes(port),
  "Use a dedicated disposable database, Cabinet and local entrance.")
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})

try {
  const page = await browser.newPage({viewport: {width: 1180, height: 920}})
  page.setDefaultTimeout(10000)
  const aperture = page.locator("#at-rest-aperture")
  const native = page.locator("#at-rest-native-iii")
  const status = page.locator("#at-rest-native-status")
  const button = action => native.locator(`[data-native-iii="${action}"]`)
  const phase = value => page.waitForFunction(expectedPhase =>
    document.querySelector("#at-rest-native-iii").dataset.phase === expectedPhase, value)
  const readStanding = async () => JSON.parse(await page.locator("#at-rest").getAttribute("data-standing"))

  assert.equal((await page.goto(entrance)).status(), 200)
  assert.equal(await page.locator("#at-rest").getAttribute("data-build"), expected)
  await page.locator(".phx-connected #at-rest-aperture[data-context-generation][data-renderer=three]").waitFor()
  await native.locator("summary").press("Enter")
  await button("touch").press("Space")
  await phase("seated")
  assert.match(await status.innerText(), /POOF.*SWIRL/)
  const canvas = page.locator("#at-rest-canvas")
  await canvas.scrollIntoViewIfNeeded()
  const box = await canvas.boundingBox()
  const track = async (samples, cancel = false) => {
    for (let index = 0; index <= samples; index++) {
      const angle = index * Math.PI * 1.8 / 26
      await page.mouse.move(box.x + box.width * (.5 + .2 * Math.cos(angle)),
        box.y + box.height * (.5 + .2 * Math.sin(angle)))
      if (index === 0) await page.mouse.down()
    }
    if (cancel) await aperture.evaluate(element => {
      const hook = document.querySelector("#at-rest-hook")
      const app = window.liveSocket.owner(hook).getHook(hook).appliance
      assertPointer(element, app.rehearsalContact.id)
      function assertPointer(parent, pointerId) {
        if (!parent.hasPointerCapture(pointerId)) throw new Error("Missing SWIRL pointer capture")
        parent.dispatchEvent(new PointerEvent("pointercancel", {bubbles: true, pointerId}))
      }
    })
    await page.mouse.up()
  }

  const beforeSwirl = await readStanding()
  await track(12, true)
  assert.equal(await native.getAttribute("data-phase"), "seated")
  assert.deepEqual(await readStanding(), beforeSwirl)
  await canvas.press("ArrowLeft")
  assert.equal(await native.getAttribute("data-phase"), "seated")
  await track(26)
  await phase("within")
  const beforeRooming = await readStanding()
  const door = native.getByRole("button", {name: "Door 1", exact: true})
  await door.press("Enter")
  await page.waitForFunction(() => document.querySelector('[data-native-door="ROOMING/01"]').getAttribute("aria-pressed") === "true")
  await button("door").press("Enter")
  await phase("rooming")
  assert.equal(await button("confirm").isVisible(), false)
  assert.equal(await button("lock").isVisible(), false)
  await button("pocket").press("Enter")
  await button("lock").waitFor({state: "visible"})
  assert.equal(await button("confirm").isVisible(), false)
  await button("lock").press("Enter")
  await button("confirm").waitFor({state: "visible"})
  assert.match(await status.innerText(), /Cross locked/)
  const locked = await readStanding()
  assert.equal(locked.turn, beforeRooming.turn)
  assert.equal(locked.material_present, false)
  await button("unlock").press("Enter")
  await button("confirm").waitFor({state: "hidden"})
  assert.match(await status.innerText(), /Cross prepared/)
  await button("close").press("Enter")
  await phase("within")
  await button("return").press("Enter")
  assert.equal(await native.getAttribute("data-phase"), "within")
  const end = await readStanding()
  assert.equal(end.turn, 0)
  assert.equal(end.material_present, false)
  const sound = page.locator("#at-rest-sounding")
  await sound.getByRole("button", {name: "Enable SOUNDING", exact: true}).click()
  await sound.getByText("SOUNDING enabled", {exact: true}).waitFor()
  assert.equal(await sound.getByRole("button", {name: "Test SOUNDING", exact: true}).isEnabled(), true)

  const list = page.locator("#at-rest-things")
  if ((await list.getAttribute("open")) === null) await list.locator("summary").first().press("Enter")
  await list.locator('[data-thing="ninth-perch"]').press("Enter")
  const sourceDetails = page.locator("#at-rest-details-toggle")
  if ((await page.locator("#at-rest-readback-details").getAttribute("open")) === null) await sourceDetails.press("Enter")
  const folder = page.getByText("Standing-Menting Folder", {exact: true})
  const file = page.getByText("No verified current material File", {exact: true})
  await folder.waitFor({state: "attached"})
  await file.waitFor({state: "attached"})
  const originalViewDisclosedFolder = await folder.isVisible()
  const theatre = page.locator("#at-rest-theatre")
  if ((await theatre.getAttribute("open")) === null) await theatre.locator("summary").press("Enter")
  await theatre.locator('[data-theatre="through-ninth"]').press("Enter")
  assert.equal(await aperture.getAttribute("data-theatre"), "through-ninth")
  const ninthViewDisclosedFolder = await folder.isVisible()
  await theatre.locator('[data-theatre="machine"]').press("Enter")

  let groundedFileElection
  const opener = page.locator("#at-rest-groundward-open")
  if ((await opener.count()) === 1) {
    await opener.waitFor()
    const sourcePanel = page.locator("#at-rest-groundward")
    const beforeBrowse = await readStanding()
    const beforeView = await aperture.getAttribute("data-view")
    await opener.press("Enter")
    await sourcePanel.getByRole("button", {name: "Garden Situationing", exact: true}).click()
    await sourcePanel.getByRole("button", {name: "Garden Notes", exact: true}).click()
    await sourcePanel.getByRole("heading", {name: "Garden Notes", exact: true}).waitFor()
    const source = await page.locator("#at-rest-groundward-source").textContent()
    assert.match(source, /Originating File · personal · priv\/grounding\/garden-notes\.txt · sha256:[0-9a-f]{64}/)
    assert.ok((await page.locator("#at-rest-groundward-preview").textContent()).length > 0)
    await sourcePanel.getByRole("button", {name: "Parent Folder", exact: true}).press("Enter")
    await sourcePanel.getByRole("heading", {name: "My personal Folder", exact: true}).waitFor()
    assert.equal(await page.locator("#at-rest-groundward-preview").textContent(), "")
    await sourcePanel.getByRole("button", {name: "Return", exact: true}).press("Enter")
    await sourcePanel.waitFor({state: "hidden"})
    assert.equal(await aperture.getAttribute("data-view"), beforeView)
    assert.equal(await aperture.getAttribute("data-selected"), "ninth-perch")
    assert.deepEqual(await readStanding(), beforeBrowse)
    assert.ok(await opener.evaluate(el => el === document.activeElement))
    groundedFileElection = {exactContextualReturn: true, standingUnchanged: true, originatingPreview: true}
  }

  if ((await list.getAttribute("open")) === null) await list.locator("summary").first().press("Enter")
  await list.locator('[data-thing="waistband"]').press("Enter")
  const flat = page.locator("#at-rest-on-ninth")
  await flat.waitFor({state: "visible"})
  await flat.click()
  await page.locator('#at-rest-aperture[data-ninth-flat="waistband"]').waitFor()
  await flat.click()
  await page.locator("#at-rest-aperture[data-ninth-flat]").waitFor({state: "detached"})
  assert.equal((await readStanding()).turn, end.turn)
  const result = {build: expected, profile: "thirtieth-at-rest", canvasCount: await page.locator("#at-rest-aperture canvas").count(),
    keyboardTouchAndDoor: true, canceledSwirlPreservedSeatedStanding: true, arrowDidNotCompleteSwirl: true,
    initiallyUnlockedProspect: true, releaseHidConfirmationing: true, withdrawalAndViewReturnPreservedTurn: 0,
    localSoundingEnabled: true, signedFolderReadCurrentFileAbsent: true, originalViewDisclosedFolder, ninthViewDisclosedFolder, singleWaistbandFlatReturned: true, groundedFileElection}
  assert.equal(result.canvasCount, 1)
  console.log(JSON.stringify(result, null, 2))
} finally {
  await browser.close()
}
