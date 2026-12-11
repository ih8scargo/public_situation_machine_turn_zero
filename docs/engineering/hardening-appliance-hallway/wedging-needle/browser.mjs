import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {readFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const geometry = JSON.parse(await readFile(new URL("./native.json", import.meta.url)))
const build = "ce88844b1c263b0fd66aff36642e287187888b82"
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4390/machine/at-rest"
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const output = []

try {
  for (const viewport of [{width: 1280, height: 900}, {width: 390, height: 844}]) {
    const touch = viewport.width < 500
    const page = await browser.newPage({viewport, hasTouch: touch})
    const writes = [], operations = []
    await page.route("**/*", route => {
      const method = route.request().method()
      if (["GET", "HEAD", "OPTIONS"].includes(method)) return route.continue()
      writes.push(method)
      return route.abort()
    })
    page.on("websocket", socket => socket.on("framesent", ({payload}) => {
      const frame = JSON.parse(payload)
      if (frame[3] === "event") operations.push(frame[4]?.event)
    }))
    await page.goto(entrance)
    const root = page.locator("#shell-aperture[data-witness]")
    await root.waitFor()
    const main = page.locator("#appliance-shell")
    assert.equal(await main.getAttribute("data-build"), build)
    const canvas = root.locator("canvas")
    assert.equal(await canvas.count(), 1)
    assert.equal(await root.locator("#shell-cob").count(), 1)
    const read = () => root.getAttribute("data-witness").then(JSON.parse)
    const pixels = async () => createHash("sha256")
      .update(await canvas.evaluate(node => node.toDataURL())).digest("hex")
    const activate = target => touch ? target.tap() : target.click()
    const initial = await read()
    const canvasStart = await pixels()
    const packet = await root.getAttribute("data-source")
    const standing = await main.getAttribute("data-standing")

    await activate(root.locator("#shell-regard-1"))
    const seat = await read()

    // Draw a temporary witness through the active projector. Dashed material
    // comparisons ignore occlusion for inspection and establish no passage.
    const draw = () => root.evaluate((element, lines) => {
      const hook = window.liveSocket.owner(element).getHook(element)
      if (hook.authorized) throw new Error("Use an isolated read-only browser context")
      element.querySelector("#needle-witness")?.remove()
      const ns = "http://www.w3.org/2000/svg"
      const svg = document.createElementNS(ns, "svg")
      svg.id = "needle-witness"
      svg.setAttribute("role", "img")
      svg.setAttribute("aria-label", "PRETEND Seat passage and protected Station 24 refusal")
      svg.style.cssText = "position:absolute;inset:0;width:100%;height:100%;z-index:6;pointer-events:none"
      const key = document.createElementNS(ns, "text")
      const aperture = element.getBoundingClientRect()
      const help = element.querySelector("#shell-regarding-help").getBoundingClientRect()
      key.setAttribute("x", "21")
      key.setAttribute("y", String(Math.min(help.bottom - aperture.top + 20, aperture.height - 20)))
      key.setAttribute("fill", "#fff3d3")
      key.setAttribute("font-size", "13")
      key.setAttribute("paint-order", "stroke")
      key.setAttribute("stroke", "#152121")
      key.setAttribute("stroke-width", "4")
      key.textContent = "PRETEND path · red: Seat Pan refusal"
      svg.append(key)
      element.append(svg)
      const results = {}
      for (const {id, points, color, dash} of lines) {
        const p = points.map(point => hook.theatre.project(point))
        if (!p.every(row => row.every(Number.isFinite) && Math.abs(row[2]) < 1)) continue
        const line = document.createElementNS(ns, "polyline")
        line.dataset.reference = id
        line.setAttribute("points", p.map(([x, y]) => [x, y].join(",")).join(" "))
        line.setAttribute("stroke", color)
        line.setAttribute("stroke-width", id === "pan-refusal" ? "5" : "3")
        line.setAttribute("fill", "none")
        if (dash) line.setAttribute("stroke-dasharray", "5 5")
        svg.append(line)
        if (id === "pan-refusal") {
          const stop = document.createElementNS(ns, "circle")
          stop.setAttribute("cx", p[0][0])
          stop.setAttribute("cy", p[0][1])
          stop.setAttribute("fill", "#ff6055")
          stop.setAttribute("r", "5")
          svg.append(stop)
        }
        results[id] = p
      }
      return {side: hook.state.side, projected: results}
    }, [
      {id: "groundward-tie", points: geometry.needle.grounded_tie.a, color: "#dfefc7", dash: true},
      {id: "approach", points: geometry.needle.route_to_stop.a, color: "#8defd2"},
      {id: "pan-refusal", points: geometry.needle.seat_stock.a, color: "#ff6055"},
      {id: "prospective", points: geometry.needle.prospective.a, color: "#fff0a0", dash: true},
      {id: "shaft", points: geometry.needle.shaft.a, color: "#ffbd61"},
      {id: "elected-direction", points: geometry.needle.directed_election.a, color: "#ffbd61", dash: true}
    ])

    const aView = await draw()
    assert.equal(aView.side, "A")
    assert.ok(aView.projected["pan-refusal"])
    if (process.env.WITNESS_SCREENSHOTS) {
      await root.screenshot({path: `${process.env.WITNESS_SCREENSHOTS}/seat-A-${viewport.width}.png`})
    }
    await canvas.press("r")
    const bView = await draw()
    assert.equal(bView.side, "B")
    assert.ok(bView.projected["pan-refusal"])
    assert.notDeepEqual(bView.projected, aView.projected)
    if (process.env.WITNESS_SCREENSHOTS && !touch) {
      await root.screenshot({path: `${process.env.WITNESS_SCREENSHOTS}/seat-B-${viewport.width}.png`})
    }

    await root.locator("#needle-witness").evaluate(node => node.remove())
    await canvas.press("Escape")
    assert.deepEqual(await read(), seat)
    await canvas.press("Escape")
    assert.deepEqual(await read(), initial)
    assert.equal(await pixels(), canvasStart)
    assert.equal(await main.getAttribute("data-standing"), standing)
    assert.equal(await root.getAttribute("data-source"), packet)
    assert.deepEqual(writes, [])
    assert.deepEqual(operations, [])
    output.push({viewport, initialCard: initial.address, seatCard: seat.address, aView, bView,
      identicalCanvas: true, exactReturn: true, unchangedStanding: true, writes, operations})
    await page.close()
  }
} finally {
  await browser.close()
}

console.log(JSON.stringify({build, viewports: output}, null, 2))
