import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const native = JSON.parse(await readFile(new URL("./native.json", import.meta.url), "utf8"))
const build = "29bc8b90bd4423037b66eda384acda5275f75f7d"
const route = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4398/machine/at-rest"
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})
const results = []

try {
  for (const [width, height, touch] of [[1280, 900, false], [390, 844, true], [844, 390, true]]) {
    const page = await browser.newPage({viewport: {width, height}, hasTouch: touch})
    const events = [], writes = [], errors = []
    page.on("request", req => { if (!["GET", "HEAD"].includes(req.method())) writes.push(req.method()) })
    page.on("pageerror", err => errors.push(err.message))
    page.on("websocket", ws => ws.on("framesent", ({payload}) => {
      const message = JSON.parse(payload.toString())
      if (message[3] === "event") events.push(message[4].event)
    }))
    const id = name => page.locator("#shell-" + name)
    const activate = target => touch ? target.tap() : target.click()
    const root = id("aperture")
    const note = id("ninth")
    const canvas = id("theatre")
    const machine = page.locator("#appliance-shell")
    const state = () => root.getAttribute("data-witness").then(JSON.parse)
    const focus = () => page.evaluate(() => document.activeElement.id)
    const observe = async () => {
      const w = await state()
      return {card: w.address, side: w.side, leg: w.leg, note: await note.isVisible(),
        title: await note.locator("[data-note-title]").textContent()}
    }

    await page.goto(route)
    await page.locator("#shell-aperture[data-witness]").waitFor()
    assert.equal(await machine.getAttribute("data-build"), build)
    const source = await root.getAttribute("data-source")
    const standing = await machine.getAttribute("data-standing")
    assert.equal((await state()).revision, native.source_geometry)
    const labels = await root.locator("[data-regard]").allTextContents()
    const ids = await root.locator("[data-regard]").evaluateAll(nodes => nodes.map(n => n.dataset.regard))
    assert.deepEqual(ids, ["0", "1", "3", "6"])

    const initial = await state()
    await canvas.press("i")
    await note.waitFor()
    assert.equal((await observe()).title, "Groundward")
    const starting = await state()
    const startingFocus = await focus()
    const readA = []
    for (const [index, card] of native.shell_cards.entries()) {
      if (index === 1) await activate(id("regard-1"))
      if (index > 1) await activate(note.locator("[data-through]"))
      const row = await observe()
      assert.equal(row.card, ids[index])
      assert.equal(row.title, card.shell.title)
      if (index > 0) {
        assert.deepEqual(row.leg.points, [native.shell_cards[index - 1].shell.signed.a, card.shell.signed.a])
      }
      if (index === 1) {
        await activate(id("needle"))
        const opened = await state()
        assert.equal(opened.sourceReview.office, "needle")
        await activate(note.locator("[data-site-return]"))
        assert.deepEqual(await observe(), row)
        assert.equal((await state()).sourceReview, null)
      }
      readA.push(row)
    }
    assert.equal(await note.locator("[data-through]").isVisible(), false)
    await activate(id("reciprocal"))
    const reciprocal = await observe()
    assert.equal(reciprocal.side, "B")
    assert.equal(reciprocal.title, readA[3].title)
    const rounded = point => point.map(v => +v.toFixed(7))
    assert.deepEqual(reciprocal.leg.points,
      native.shell_cards.slice(2).map(c => rounded(c.shell.signed.b)))
    await activate(id("reciprocal"))
    assert.deepEqual(await observe(), readA[3])
    await activate(id("shake-off"))
    assert.deepEqual(await state(), starting)
    assert.equal(await note.isVisible(), true)
    const restoredFocus = await focus()
    assert.equal(restoredFocus, startingFocus)
    await canvas.press("Home")
    assert.deepEqual(await state(), initial)
    assert.equal(await note.isVisible(), false)
    assert.equal(await machine.getAttribute("data-standing"), standing)
    assert.equal(await root.getAttribute("data-source"), source)
    assert.deepEqual(events, [])
    assert.deepEqual(writes, [])
    assert.deepEqual(errors, [])
    results.push({viewport: [width, height], touch, labels: labels.map(s => s.trim().replace(/\s+/g, " ")),
      readA, reciprocal, restoredFocus, sourcesPreserved: true, contextualReturn: true,
      contextualNeedleReturn: true, noteReturn: true, events, writes, errors})
    await page.close()
  }
} finally {
  await browser.close()
}
console.log(JSON.stringify({build, route, results}, null, 2))
