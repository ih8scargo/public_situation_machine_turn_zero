import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const machine = new URL(process.env.ELEVENTH_MACHINE_URL || "http://127.0.0.1:4310/machine")
assert.equal(machine.hostname, "127.0.0.1", "exercise the private Phoenix appliance")
const catalogue = JSON.parse(await readFile(
  new URL("../../priv/gallery/eleventh-roundabout.json", import.meta.url), "utf8"))
const ledger = JSON.parse(await readFile(new URL("../../" + catalogue.ledger, import.meta.url), "utf8"))
const rigidSix = ledger.thingRecords.find(record => record.id === "AI:six")
const historical = JSON.parse(await readFile(
  new URL("../../priv/gallery/eleventh-historical-workshop.json", import.meta.url), "utf8"))
const eighth = catalogue.occasions.findIndex(
  event => event.revision === "4d0738317bdd3875db2c9468a7b8a1238442677a")
const tenth = catalogue.occasions.length - 1
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM || process.env.BROWSER_BIN})

async function exercise(viewport, touch) {
  const context = await browser.newContext({viewport, isMobile: touch, hasTouch: touch})
  try {
    const page = await context.newPage()
    await page.route("**/phoenix/live_reload/**", route => route.abort())
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    const press = selector => touch ? page.locator(selector).tap() : page.locator(selector).click()
    const visible = selector => page.locator(selector).waitFor()
    const current = page.locator("#machine-viewer")
    await page.goto(machine.href)
    if (await page.locator("#machine-equivalent-controls").count()) {
      await page.locator(".phx-connected #machine-equivalent-controls").waitFor()
      await page.locator("#machine-equivalent-controls").click()
    }
    await visible(".phx-connected #machine-gallery")
    await visible("#conjoint-scene")
    const svg = page.locator("#conjoint-scene")
    const before = await svg.boundingBox()
    const revision = await page.locator("#machine-material-state").getAttribute("data-revision")
    const registration = await current.getAttribute("data-snapshot")

    await press('a[href="#machine-gallery"]')
    await visible("#gallery-bearing")
    assert.equal(await page.locator("#gallery-bearing option").count(), 9)
    await page.locator("#gallery-from").selectOption(String(eighth))
    await page.locator("#gallery-through").selectOption(String(eighth))
    await page.waitForFunction(() => !document.querySelector("#gallery-range").textContent.includes("Tenth"))
    assert.match(await page.locator("#gallery-range").textContent(), /Eighth/)
    await press('[data-gallery-row="eighth-ordinary"]')
    await visible("#gallery-provenance")
    assert.match(await page.locator("#gallery-provenance").textContent(), /Eighth historical witness/)
    await press("#gallery-provenance details summary")
    assert.equal(await page.locator('#gallery-provenance').getByRole('link',{name:'Open the pinned repository source'}).getAttribute("href"),
      "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/" +
      "4d0738317bdd3875db2c9468a7b8a1238442677a/docs/architecture/inspectioning/one-working-machine/" +
      "engineering-storybooking/follow-the-material/steering/index.html")

    await press("#gallery-detail-comparison")
    await visible("#gallery-aperture-comparison")
    const display = page.frameLocator("#gallery-historical-frame")
    await display.locator("#geometry").waitFor()
    await display.locator("#geometry :is(path,polyline,line,polygon)").first().waitFor({state: "attached"})
    const frame = page.frames().find(item => item.url().includes("steering/index.html"))
    assert.ok(frame, "the original historical geometry actually executes")
    const earlier = new URL(frame.url())
    assert.equal(earlier.hostname, "localhost", "historical assets cannot receive the appliance host-only cookie")
    assert.equal(earlier.search, "?at-rest")
    const security = await page.request.get(earlier.href)
    assert.equal(security.status(), 200)
    const bytes = await security.body()
    assert.equal(createHash("sha256").update(bytes).digest("hex"), historical.files[historical.entry+"index.html"])
    assert.ok((await context.cookies(earlier.href)).every(cookie=>!cookie.name.includes("public_situation_machine")))
    assert.match(security.headers()["content-security-policy"], /form-action 'none'/)
    assert.ok(security.headers()["content-security-policy"].includes("frame-ancestors " + machine.origin))
    assert.equal((await page.request.put(new URL("/sixth-custody", earlier).href)).status(), 405)
    assert.equal((await page.request.get(new URL("/sixth-custody", earlier).href)).status(), 404)
    assert.equal((await page.request.get(new URL("/AGENTS.md", earlier).href)).status(), 404)
    assert.equal(await page.locator("#gallery-historical-frame").getAttribute("sandbox"),
      "allow-scripts allow-same-origin")
    assert.equal(page.url().split("#")[0], machine.href)
    const together = await svg.boundingBox()
    assert.ok(together.width > 0 && Math.abs(together.width - together.height) <= 2)
    assert.ok(Math.abs(before.width - together.width) <= 2, "comparison preserves the exact aperture allocation")
    await press("#gallery-close-comparison")
    await page.locator("#gallery-aperture-comparison").waitFor({state: "detached"})
    assert.match(await page.locator("#gallery-range").textContent(), /Eighth/)
    assert.equal(await page.locator("#gallery-detail-comparison").evaluate(button => button === document.activeElement), true)
    assert.equal(await current.getAttribute("data-snapshot"), registration)
    assert.equal(await page.locator("#machine-material-state").getAttribute("data-revision"), revision)

    await press('#gallery-locality-relations button[phx-value-thing="world"][phx-value-bearing="thing"]')
    await page.waitForFunction(() => document.getElementById("gallery-bearing").value === "thing")
    assert.equal(await page.locator("#gallery-bearing").inputValue(), "thing")
    assert.match(await page.locator("#gallery-related-locality").textContent(), /Native World EIGHT/)
    await press("#gallery-return-bearing")
    await visible("#gallery-provenance")
    assert.match(await page.locator("#gallery-provenance h3").textContent(), /Eighth Observationary Netting/)
    await press("#gallery-return")

    for (const bearing of ["office", "purpose", "round", "geometry", "pose", "verification", "succession"]) {
      await page.locator("#gallery-bearing").selectOption(bearing)
      assert.equal(page.url().split("#")[0], machine.href)
    }
    await page.locator("#gallery-from").selectOption(String(eighth))
    await page.locator("#gallery-through").selectOption(String(tenth))
    await page.waitForFunction(() => document.querySelector("#gallery-range").textContent.includes("Tenth"))
    assert.equal(await current.getAttribute("data-snapshot"), registration)
    assert.equal(await page.locator("#machine-material-state").getAttribute("data-revision"), revision)

    const panel = "#machine-material-state"
    const vamp = page.locator("#vamp-presentation")
    const usingVamp = await page.locator("#vamp-start").count() === 1
    const custody = () => page.locator(panel).getAttribute("data-state").then(JSON.parse)
    const motion = () => vamp.evaluate(node => [node.dataset.progress, node.dataset.world, node.dataset.traceTerm])
    let heldMotion
    if (usingVamp) {
      await page.locator("#machine-region").selectOption("toward")
      await page.locator("#machine-wedging").selectOption("below")
      await page.locator("#machine-field-name").fill("Chair for the Gallery witness")
      await page.locator("#machine-here-here").fill("By the appointed opening")
      await page.locator("#machine-words").fill("SIX")
      await press("#machine-prepare")
      await press("#machine-confirm")
      await visible(`${panel}[data-phase="confirmed"]`)
      await press("#machine-qualify")
      await visible(`${panel}[data-phase="qualified"]`)
      await press("#vamp-start")
      await press("#vamp-play")
      await page.waitForFunction(() => Number(document.getElementById("vamp-presentation").dataset.progress) > .05)
      await press("#vamp-hold")
      heldMotion = await motion()
      assert.ok(heldMotion[2], "the active COB holds the qualified TERM")
      await press('a[href="#machine-gallery"]')
    }
    const materialBefore = await custody()
    await page.locator("#gallery-bearing").selectOption("thing")
    await page.locator("#gallery-query").fill("Rigid SIX at rest")
    await press('[data-gallery-row="AI:six"]')
    await visible("#gallery-provenance")
    assert.equal((await page.locator("#gallery-office").textContent()).trim(), rigidSix.constitutionalOffice.scopedOffice)
    assert.equal((await page.locator("#gallery-office-scope").textContent()).trim(), rigidSix.constitutionalOffice.scope)
    const pinned = rigidSix.authoritativeSources.pinned
    await press("#gallery-provenance details summary")
    assert.equal(await page.locator('#gallery-provenance').getByRole('link',{name:'Open the pinned repository source'}).getAttribute("href"),
      `https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/${pinned.revision}/${pinned.file}`)
    assert.equal(await page.locator("#cob-particular-name").textContent(), rigidSix.canonicalInscriptioning)
    if (usingVamp) {
      assert.deepEqual(await motion(), heldMotion, "Gallery Regarding keeps exact progress, signed World position and TERM")
      await page.locator('#vamp-world-copy[data-source="six"]').waitFor({state: "attached"})
    }
    await press("#gallery-return")
    await page.locator("#gallery-provenance").waitFor({state: "detached"})
    await page.locator("#gallery-bearing").selectOption("office")
    await page.locator("#gallery-query").fill("five ordered Relationings")
    await visible('[data-gallery-row="AI:six"]')
    if (usingVamp) {
      assert.deepEqual(await motion(), heldMotion)
      await press("#vamp-play")
      await page.waitForFunction(progress => Number(document.getElementById("vamp-presentation").dataset.progress) > Number(progress), heldMotion[0])
      assert.equal((await motion())[2], heldMotion[2])
      await page.locator('#vamp-world-copy[data-source="six"]').waitFor({state: "attached"})
    }
    assert.deepEqual(await custody(), materialBefore)
    assert.deepEqual(errors, [])
    console.log(`Eleventh Gallery ${viewport.width}×${viewport.height} · exact comparison, bearings, Time, rigid SIX source, COB, custody and Return passed.`)
  } finally {
    await context.close()
  }
}

try {
  await exercise({width: 1180, height: 920}, false)
  await exercise({width: 390, height: 844}, true)
  await exercise({width: 844, height: 390}, true)
} finally {
  await browser.close()
}
