import assert from "node:assert/strict"
import {readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const native = JSON.parse(await readFile(new URL("./native.json", import.meta.url), "utf8"))
const build = "3539f577e3732a7156b758e42cd6965e115ea525"
const route = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4397/machine/at-rest"
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const results = []

try {
  for (const [width, height, touch] of [[1280, 900, false], [390, 844, true], [844, 390, true]]) {
    const page = await browser.newPage({viewport: {width, height}, hasTouch: touch})
    const operations = [], writes = [], errors = []
    page.on("request", req => { if (!["GET", "HEAD"].includes(req.method())) writes.push(req.method()) })
    page.on("pageerror", err => errors.push(err.message))
    page.on("websocket", ws => ws.on("framesent", ({payload}) => {
      if (typeof payload === "string" && JSON.parse(payload)[3] === "event") operations.push(payload)
    }))
    const id = suffix => page.locator(`#shell-${suffix}`)
    const root = id("aperture")
    const canvas = id("theatre")
    const state = () => root.getAttribute("data-witness").then(JSON.parse)
    const waitState = rule => page.waitForFunction(rule)
    const act = suffix => touch ? id(suffix).tap() : id(suffix).click()
    await page.goto(route)
    await page.locator("#shell-aperture[data-witness]").waitFor()
    await page.evaluate(() => { document.documentElement.style.fontSize = "150%" })
    const machine = page.locator("#appliance-shell")
    assert.equal(await machine.getAttribute("data-build"), build)
    const standing = await machine.getAttribute("data-standing")
    const source = await root.getAttribute("data-source")
    const entry = await state()

    await canvas.press("ArrowLeft")
    const orbit = await state()
    assert.notEqual(orbit.view.yaw, entry.view.yaw)
    assert.equal(orbit.view.elevation, entry.view.elevation)
    assert.deepEqual(orbit.view.center, entry.view.center)
    await canvas.press("Home")
    assert.deepEqual(await state(), entry)

    await canvas.press("ArrowUp")
    const pitch = await state()
    assert.notEqual(pitch.view.elevation, entry.view.elevation)
    assert.equal(pitch.view.yaw, entry.view.yaw)
    assert.equal(pitch.purchase, null)
    await canvas.press("Home")
    assert.deepEqual(await state(), entry)

    await act("wedge-right")
    const pan = await state()
    assert.equal(pan.view.yaw, entry.view.yaw)
    assert.notDeepEqual(pan.view.transverse, entry.view.transverse)
    assert.equal(pan.purchase, null)
    await canvas.press("Home")
    assert.deepEqual(await state(), entry)

    const wantedTop = native.independent_indexing.theatre.find(station => station.id === "upward").point
    const wantedPrior = native.independent_indexing.rail.at(-1).point
    await act("wedge-down")
    const top = await state()
    assert.deepEqual(top.purchase.point, wantedTop)
    await act("wedge-down")
    const prior = await state()
    assert.deepEqual(prior.purchase.point, wantedPrior)
    await act("wedge-up")
    const again = await state()
    assert.deepEqual(again.purchase.point, wantedTop)
    await act("wedge-up")
    assert.match((await state()).railRefusal, /end of the Rail/)
    for (let i = 0; i < 4; i++) await canvas.press("Home")
    assert.deepEqual(await state(), entry)

    await act("regard-1")
    await act("advance-thing")
    await canvas.press("i")
    if (!(await id("ninth").isVisible())) await canvas.press("i")
    await id("ninth").waitFor()
    await waitState(() => document.querySelector("#shell-aperture").dataset.witness.includes('"id":"seat"'))
    const presentations = []
    for (const side of ["A", "B"]) {
      const sample = await page.evaluate(({circle, seat, expectedSide}) => {
        const canvas = document.querySelector("#shell-theatre")
        const root = document.querySelector("#shell-aperture")
        const hook = window.liveSocket.owner(root).getHook(root)
        const actual = JSON.parse(root.dataset.witness)
        const stage = canvas.getBoundingClientRect()
        const note = document.querySelector("#shell-ninth")
        const sign = note.getBoundingClientRect()
        const project = point => hook.theatre.projectLocal(point)
        const positions = circle.slice(0, -1).map(project)
        const inStage = ([x, y, z]) => x >= 0 && x <= stage.width && y >= 0 && y <= stage.height && Math.abs(z) < 1
        const toLocal = node => {
          const r = node.getBoundingClientRect()
          return [r.left - stage.left, r.top - stage.top, r.width, r.height]
        }
        const conflicts = (a, b) =>
          a[0] < b[0] + b[2] && a[0] + a[2] > b[0] && a[1] < b[1] + b[3] && a[1] + a[3] > b[1]
        const action = [...root.querySelectorAll("#shell-frame button:not([hidden])")].map(toLocal)
        const focusables = action.filter(r => r[2] > 0 && r[3] > 0)
        const seatCloud = seat.shapes.flatMap(shape => shape.points || []).map(project).filter(inStage)
        const seatBounds = seatCloud.length > 0 ? [
          Math.min(...seatCloud.map(p => p[0])), Math.min(...seatCloud.map(p => p[1])),
          Math.max(...seatCloud.map(p => p[0])) - Math.min(...seatCloud.map(p => p[0])),
          Math.max(...seatCloud.map(p => p[1])) - Math.min(...seatCloud.map(p => p[1]))
        ] : null
        const guard = seatBounds ? [...focusables, seatBounds] : focusables
        const boundsFit = (p, w, h) => {
          if (!inStage(p)) return false
          const r = [p[0] - w / 2, p[1] - h / 2, w, h]
          return r[0] >= 0 && r[1] >= 0 && r[0] + w <= stage.width && r[1] + h <= stage.height &&
            guard.every(protectedRect => !conflicts(r, protectedRect))
        }
        const title = note.querySelector("[data-note-title]").getBoundingClientRect()
        const titleRange = document.createRange()
        titleRange.selectNodeContents(note.querySelector("[data-note-title]"))
        const titleInk = titleRange.getBoundingClientRect()
        const titleFootprint = [titleInk.width, title.height]
        const seatAnchor = project(seat.origin)
        const hit = () => document.elementFromPoint(seatAnchor[0] + stage.left, seatAnchor[1] + stage.top)?.id
        const before = hit()
        const halo = document.createElement("span")
        halo.style.cssText = "position:fixed;z-index:100;pointer-events:none;border:2px solid #e9c795;border-radius:50%;background:#e9c79533"
        if (seatBounds) {
          Object.assign(halo.style, {left: `${stage.left + seatBounds[0]}px`,top: `${stage.top + seatBounds[1]}px`,
            width: `${seatBounds[2]}px`,height: `${seatBounds[3]}px`})
          document.body.append(halo)
        }
        const withRelief = hit()
        halo.remove()
        return {
          expectedSide, actualSide: actual.side, face: actual.stageOne.advance?.id,
          canvas: [stage.width, stage.height], seatAnchor, seatBounds, hitBeforeAndWithDecorativeRelief: [before, withRelief],
          sign: {body: [sign.width, sign.height], exterior: !conflicts(toLocal(note), [0, 0, stage.width, stage.height])},
          circleSamplesVisible: positions.filter(inStage).length,
          fullInteriorStations: positions.flatMap((p, i) => boundsFit(p, sign.width, sign.height) ? [i] : []),
          titleInteriorStations: positions.flatMap((p, i) => boundsFit(p, ...titleFootprint) ? [i] : [])
        }
      }, {circle: native.glass_side_circle.points_a, seat: native.seat, expectedSide: side})
      assert.equal(sample.actualSide, side)
      assert.equal(sample.face, "seat")
      assert.equal(sample.sign.exterior, true)
      assert.equal(sample.hitBeforeAndWithDecorativeRelief[0], sample.hitBeforeAndWithDecorativeRelief[1])
      presentations.push(sample)
      if (side === "A") {
        await act("reciprocal")
        await act("advance-thing")
        await id("ninth").waitFor()
      }
    }

    await act("shake-off")
    assert.deepEqual(await state(), entry)
    assert.equal(await machine.getAttribute("data-standing"), standing)
    assert.equal(await root.getAttribute("data-source"), source)
    assert.deepEqual(errors, [])
    assert.deepEqual(operations, [])
    assert.deepEqual(writes, [])
    results.push({viewport: [width, height], touch, orbitYawDelta: orbit.view.yaw - entry.view.yaw,
      pitchDelta: pitch.view.elevation - entry.view.elevation, pan: pan.view.transverse,
      rail: [top.purchase.point, prior.purchase.point, again.purchase.point], limitRefused: true,
      presentations, exactReturn: true})
    await page.close()
  }
} finally {
  await browser.close()
}

console.log(JSON.stringify({build, route, typography: 1.5, results}, null, 2))
