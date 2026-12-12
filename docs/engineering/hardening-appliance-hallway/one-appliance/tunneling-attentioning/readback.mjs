import assert from "node:assert/strict"
import {readFile, writeFile} from "node:fs/promises"
import {pathToFileURL} from "node:url"

const [, , source, output] = process.argv
const {chromium} = await import(pathToFileURL(process.env.STEERING_PLAYWRIGHT))
const entrance = "http://127.0.0.1:4402"
const native = JSON.parse(await readFile(source, "utf8"))
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const snapshots = []
try {
  for (const [width, height, touch] of [[1280,920,false],[390,844,true],[844,390,true]]) {
    const page = await browser.newPage({viewport: {width,height}, hasTouch: touch})
    const events = []
    // Forward only the existing context read. Refuse browser-originated owner or arrangement writes.
    await page.routeWebSocket("**/live/websocket**", socket => {
      const server = socket.connectToServer()
      socket.onMessage(message => {
        const payload = JSON.parse(message.toString())
        const event = payload[3] === "event" ? payload[4]?.event : null
        if (event) {
          events.push(event)
          assert.equal(event, "at-rest-context")
        }
        server.send(message)
      })
    })
    await page.goto(entrance + "/machine/at-rest")
    assert.equal(await page.locator("#at-rest").getAttribute("data-build"), native.build)
    const canvas = page.locator("#at-rest-canvas")
    await page.waitForFunction(() => {
      const node = document.querySelector("#at-rest-hook")
      return window.liveSocket?.owner(node)?.getHook(node)?.appliance?.context
    })
    const read = () => canvas.evaluate(el => {
      const root = el.closest("#at-rest")
      const node = el.closest("#at-rest-hook")
      const a = window.liveSocket.owner(node).getHook(node).appliance
      const tunnel = a.things.get("tunneling-reference")
      return {
        revision: root.dataset.geometryRevision, standing: a.context.standing, receipt: a.context.native_iii.receipt,
        canvas: root.querySelectorAll("canvas").length, selected: a.context.selected?.id ?? null,
        center: a.model.view.center.toArray(), yaw: a.model.view.yaw, geometrySource: tunnel.source,
        tunnelRegistered: a.meshes.has(tunnel.id), bodilyCOB: a.things.get("bodily-cob").origin,
        tunnelShapes: tunnel.shapes.length
      }
    })
    const enter = await read()
    assert.equal(enter.revision, native.geometry)
    assert.equal(enter.standing.turn, 0)
    assert.equal(enter.receipt, null)
    assert.equal(enter.canvas, 1)
    assert.equal(enter.tunnelRegistered, true)
    await canvas.press("ArrowRight")
    assert.notEqual((await read()).yaw, enter.yaw)
    await canvas.press("Home")
    assert.deepEqual(await read(), enter)
    snapshots.push({width,height,touch,ordinaryPoseReturn:true,scope:"fresh session, context read only",...enter,events})
    await page.close()
  }
} finally {
  await browser.close()
}
await writeFile(output, JSON.stringify({...native,browser:snapshots},null,2)+"\n")
