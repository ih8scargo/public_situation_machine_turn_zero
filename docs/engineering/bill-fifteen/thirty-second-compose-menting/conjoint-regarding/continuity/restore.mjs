import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"

const url = "http://127.0.0.1:4376/machine"
const expected = process.env.THIRTIETH_EXPECT_BUILD
const candidate = "f6f75dd0b7822203a30d9d77e1c99fbf81b0d0ab"
const prior = "310f4240c4fb4b4e8b41c22e0843ba175f4aeb08"
assert.ok([candidate, prior].includes(expected))
const saved = JSON.parse(await readFile(process.env.PSM_PRIVATE_RESTART_RECORD, "utf8"))
assert.equal(saved.build, candidate)
const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const browser = await chromium.launch({executablePath:process.env.STEERING_CHROMIUM,
  args:["--no-sandbox","--use-angle=swiftshader","--enable-unsafe-swiftshader"]})

try {
  const context = await browser.newContext({storageState:saved.storage, viewport:{width:1180,height:920}})
  const page = await context.newPage()
  assert.equal(await (await page.request.get(url + "/status")).text(), "PSM private appliance " + expected)
  assert.equal((await page.goto(url)).status(), 200)
  await page.locator(".phx-connected #at-rest-aperture[data-renderer=three]").waitFor()
  const root = page.locator("#at-rest")
  assert.equal(await root.getAttribute("data-build"), expected)
  const read = JSON.parse(await root.getAttribute("data-standing"))
  for (const key of ["holding","revision","sequence","turn","material_present"])
    assert.deepEqual(read[key],saved.standing[key],key)
  let recoveredDraft = false
  if (expected === candidate) {
    assert.equal(await root.getAttribute("data-identity"),"recognized")
    await page.locator("#at-rest-architecture > summary").press("Enter")
    await page.locator('[data-architecture="open"][data-value="framing"]:visible').press("Enter")
    await page.locator('[data-architecture="framing-panel"][data-value="stringing"]:visible').press("Enter")
    assert.equal(await page.locator("#at-rest-native-string").inputValue(),saved.draft)
    assert.match(await page.locator("#at-rest-native-string-source").textContent(),/Garden Notes/)
    recoveredDraft = true
  }
  console.log(JSON.stringify({build:expected,exactStanding:true,fixtureTurn:read.turn,
    sourceBoundDraftRecovered:recoveredDraft,profileRecognized:expected===candidate},null,2))
} finally {
  await browser.close()
}
