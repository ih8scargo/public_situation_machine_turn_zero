import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL
const build = process.env.THIRTIETH_EXPECT_BUILD
const profiles = JSON.parse(await readFile(process.env.PSM_CR094_FIXTURE_FILE, "utf8"))
assert.match(entrance, /^http:\/\/127\.0\.0\.1:\d+\/machine\/at-rest$/)
assert.match(build, /^[a-f0-9]{40}$/)

const layouts = {
  pointer: {width:1280,height:920},
  touch: {width:430,height:932},
  keyboard: {width:844,height:790}
}
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})

async function open(name, mode, errors) {
  const context = await browser.newContext({reducedMotion:"reduce",viewport:layouts[mode],hasTouch:mode === "touch"})
  const page = await context.newPage()
  page.on("pageerror", error => errors.push(error.message))
  page.setDefaultTimeout(14000)
  const press = async control => {
    await control.waitFor({state:"visible"})
    return mode === "touch" ? control.tap() : mode === "keyboard" ? control.press("Enter") : control.click()
  }
  const details = async element => {
    if (await element.getAttribute("open") === null) {
      const summary = element.locator(":scope > summary")
      if (mode === "keyboard") await summary.press("Space")
      else await press(summary)
    }
  }
  const part = key => page.locator(`[data-en-${key}]`)
  const control = key => page.locator(`[data-docent="furnishing-${key}"]`)
  const check = async (element, pattern) => element.getByText(pattern).waitFor()
  const pick = async (select, value) => {
    if (mode !== "keyboard") return select.selectOption(value)
    const index = await select.locator("option").evaluateAll((options, target) =>
      options.findIndex(option => option.value === target), value)
    assert.ok(index >= 0)
    await select.press("Home")
    for (let i = 0; i < index; i++) await select.press("ArrowDown")
    assert.equal(await select.inputValue(), value)
  }

  async function perch() {
    await page.locator(".phx-connected #steward-authenticated").waitFor({state:"attached"})
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), build)
    await details(page.locator("#at-rest-things"))
    await press(page.locator("#at-rest-choice-ninth-perch"))
    await page.locator('#at-rest-aperture[data-selected="ninth-perch"][data-renderer="three"]').waitFor()
    await details(page.locator("#at-rest-understage"))
  }

  await page.goto(entrance)
  await details(page.locator(".phx-connected #steward-profile"))
  const form = page.locator("#steward-credentials")
  await form.locator("#profile_name").fill(name)
  await form.locator("#profile_password").fill("synthetic-private-passphrase")
  await Promise.all([page.waitForNavigation({waitUntil:"domcontentloaded"}),
    press(form.locator('[name="profile[action]"][value="return"]'))])
  await perch()

  const cartridge = async () => {
    for (let attempt = 0; attempt < 3; attempt++) {
      try {
        if (!await part("controls").isVisible()) {
          if (!await control("yes").isVisible()) await press(control("ask"))
          await press(control("yes"))
        }
        await details(part("invitation").locator("xpath=ancestor::details[1]"))
        await part("invitation").waitFor({timeout:2200})
        return
      } catch (error) {
        if (error.name !== "TimeoutError" || attempt === 2) throw error
        await page.reload()
        await perch()
      }
    }
  }
  const load = async () => {
    for (let attempt = 0; attempt < 3; attempt++) {
      await cartridge()
      await pick(part("four-a-action"), "read")
      await press(part("four-a-apply"))
      try {
        await part("four-a-status").getByText(/available FOUR A records read/).waitFor({timeout:2400})
        return
      } catch (error) {
        if (error.name !== "TimeoutError" || attempt === 2) throw error
        await page.reload()
        await perch()
      }
    }
  }
  const choices = () => part("four-a-choice").locator('option:not([value=""])')
  const choice = async (action, pattern) => {
    await pick(part("four-a-action"), action)
    const option = choices().filter({hasText:pattern}).first()
    await pick(part("four-a-choice"),await option.getAttribute("value"))
  }
  const phase = async () => {
    const {turn, material_present} = JSON.parse(await page.locator("#at-rest").getAttribute("data-standing"))
    return {turn, material_present}
  }
  return {context,page,part,control,press,check,details,pick,cartridge,load,choices,choice,phase,
    resume: async () => { await page.reload(); await perch() }}
}

async function circuit(origin, visitor, originName, visitorName, threshold, steps, expected, withdraw) {
  const c = key => origin.part(`conditioning-${key}`)
  await origin.details(origin.part("conditioning"))
  await c("pupil").fill(visitorName)
  await origin.pick(c("callable"), "garden-meter")
  await c("threshold").fill(String(threshold))
  await origin.press(origin.control("conditioning-preview"))
  await origin.check(c("condition"), new RegExp(`garden-meter · value at or above ${threshold} · revision`))
  await origin.press(c("offer"))
  await origin.check(c("status"), /Invitation ready/)
  const invitation = await c("invitation").inputValue()
  assert.ok(invitation)
  await visitor.cartridge()
  await visitor.part("invitation").fill(invitation)
  await visitor.press(visitor.control("pathway-receive"))
  await visitor.check(visitor.part("received"), /Received in this ROOMING/)
  assert.equal(await visitor.part("invitation").inputValue(), "")

  await visitor.load()
  await visitor.choice("four-a-elect", new RegExp(`garden-meter ≥ ${threshold}`))
  await visitor.part("four-a-steps").fill(String(steps))
  await visitor.press(visitor.part("four-a-apply"))
  await visitor.check(visitor.part("four-a-status"), /Local computation elected/)
  // A scheduled Holding revises Standing independently of this page. Re-enter
  // the ordinary surface before selecting the result from the current read.
  await new Promise(resolve => setTimeout(resolve, 2500 * (steps + 1)))
  await visitor.resume()
  const wanted = new RegExp(`Step ${steps} · ${expected} marks`)
  let ready = false
  for (let attempt = 0; attempt < 30; attempt++) {
    await new Promise(resolve => setTimeout(resolve, 1000))
    if (attempt === 10 || attempt === 20) await visitor.resume()
    await visitor.load()
    await visitor.pick(visitor.part("four-a-action"),"four-a-furnish")
    if (await visitor.choices().filter({hasText:wanted}).count()) {
      ready = true
      break
    }
  }
  assert.ok(ready, "Elected result is listed in the visitor's own ROOMING")
  await visitor.choice("four-a-furnish", wanted)
  await visitor.part("four-a-origin").fill("unaddressed-profile")
  await visitor.press(visitor.part("four-a-apply"))
  await visitor.check(visitor.part("four-a-status"), /Recover the authenticated ROOMING/)
  await visitor.part("four-a-origin").fill(originName)
  await visitor.press(visitor.part("four-a-apply"))
  await visitor.check(visitor.part("four-a-status"), /Result furnished TOWARD/)

  await origin.load()
  await origin.choice("four-a-read", /Occurrence/)
  await origin.press(origin.part("four-a-apply"))
  await origin.check(origin.part("four-a-output"), new RegExp(`Result TOWARD my HERE · ${expected} marks · step ${steps}`))
  const exact = await origin.part("four-a-output").textContent()
  await origin.resume()
  await origin.load()
  await origin.choice("four-a-read", /Occurrence/)
  await origin.press(origin.part("four-a-apply"))
  await origin.check(origin.part("four-a-status"), /Exact authorized result read/)
  assert.equal(await origin.part("four-a-output").textContent(), exact)

  if (withdraw) {
    await visitor.load()
    await visitor.pick(visitor.part("four-a-action"), "four-a-read")
    assert.equal(await visitor.choices().count(), 0)
    await visitor.choice("four-a-withdraw", /Occurrence/)
    await visitor.part("four-a-origin").fill(originName)
    await visitor.press(visitor.part("four-a-apply"))
    await visitor.check(visitor.part("four-a-status"), /Result access withdrawn/)
    await origin.resume()
    await origin.load()
    await origin.pick(origin.part("four-a-action"), "four-a-read")
    assert.equal(await origin.choices().count(),0)
  }

  return {threshold,steps,expected,exactReadAfterReconnect:true,unaddressedReaderRefused:true,withdrawn:withdraw}
}

try {
  const reports = []
  for (const mode of process.env.PSM_FOUR_A_LAYOUT ? [process.env.PSM_FOUR_A_LAYOUT] : Object.keys(layouts)) {
    const errors = []
    const {teacher,pupil} = profiles[mode]
    const a = await open(teacher,mode,errors)
    const b = await open(pupil,mode,errors)
    const forward = await circuit(a,b,teacher,pupil,6,4,9,true)
    process.stdout.write(`${mode} · first result and withdrawal verified\n`)
    await a.resume()
    await b.resume()
    const reverse = await circuit(b,a,pupil,teacher,7,3,7,false)
    process.stdout.write(`${mode} · reciprocal result verified\n`)
    const phases = await Promise.all([a.phase(),b.phase()])
    assert.deepEqual(phases,[{turn:0,material_present:false},{turn:0,material_present:false}])
    assert.deepEqual(errors,[])
    reports.push({mode,forward,reverse,phases})
    await a.context.close()
    await b.context.close()
  }
  await writeFile(process.env.PSM_EVIDENCE, JSON.stringify({build,reports},null,2)+"\n")
} catch (error) {
  const safe = String(error.stack || error).replace(/\b(?:XCP|SFMy)\.[\w.-]+\b/g, "[private invitation]")
  process.stderr.write(safe+"\n")
  process.exitCode = 1
} finally {
  await browser.close()
}
