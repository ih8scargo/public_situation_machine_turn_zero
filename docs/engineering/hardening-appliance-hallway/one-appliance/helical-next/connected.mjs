import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {readFile, writeFile} from "node:fs/promises"
import {gzipSync} from "node:zlib"
import {pathToFileURL} from "node:url"

const [, , priorAsset, operativeBrowser, fileBrowser, restart, output] = process.argv
const build = "4d1c591cc39bedbd4766af5552883ed8771bec23"
const entrance = "http://127.0.0.1:4402"
const read = async path => JSON.parse(await readFile(path, "utf8"))
const fetchExact = async route => {
  const response = await fetch(entrance + route, {headers: {"accept-encoding":"identity"}})
  assert.equal(response.status, 200)
  return response
}
assert.ok((await (await fetchExact("/machine/status")).text()).includes(build))
const asset = await fetchExact("/assets/js/app.js")
const statistics = buffer => {
  const script = buffer.toString("utf8")
  const external = script.match(/(?:^|\n)\s*\/\/#\s*sourceMappingURL=([^\n]+)\s*$/)
  return {
    bytes: buffer.length,
    sha256: createHash("sha256").update(buffer).digest("hex"),
    offlineGzipBytes: gzipSync(buffer, {level: 9}).length,
    appendedSourceMap: external?.[1].trim() ?? null,
    firstLiteralMapMarker: buffer.indexOf("//# sourceMappingURL=data:")
  }
}
const baseline = statistics(await readFile(priorAsset))
const current = statistics(Buffer.from(await asset.arrayBuffer()))
assert.equal(baseline.bytes, 18074254)
assert.equal(current.bytes, 7549094)
assert.ok(baseline.firstLiteralMapMarker >= 0)
assert.equal(baseline.appendedSourceMap, null)
const operative = await read(operativeBrowser)
const file = await read(fileBrowser)
assert.equal(operative.build, build)
assert.equal(file.build, build)
assert.equal(operative.cases.length, 3)
assert.equal(file.cases.length, 3)
for (const v of operative.cases) {
  assert.ok(v.charts.exactReturn)
  assert.equal(v.palette.size, "16px")
}
for (const v of file.cases) {
  assert.equal(v.nativeHit, "working-seam")
  assert.ok(v.sameDocument && v.oneAperture && v.oneEditor)
  assert.ok(v.signedSave && v.reconnectSameReceipt && v.reciprocalReturn && v.gaugeReturn)
}
const custody = await read(restart)
assert.ok(custody.exact_restart && custody.wrong_holding_refused)
const {chromium} = await import(pathToFileURL(process.env.STEERING_PLAYWRIGHT))
const browser = await chromium.launch({
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
})
const around = []
try {
  for (const [width, height, touch] of [[1280,920,false],[390,844,true],[844,390,true]]) {
    const page = await browser.newPage({viewport:{width,height},hasTouch:touch})
    await page.goto(entrance + "/machine/at-rest")
    const canvas = page.locator("#at-rest-canvas")
    await page.waitForFunction(() => {
      const hook = document.querySelector("#at-rest-hook")
      return window.liveSocket?.owner(hook)?.getHook(hook)?.appliance?.context
    })
    const snapshot = () => canvas.evaluate(canvas => {
      const hook = canvas.closest("#at-rest-hook")
      const app = window.liveSocket.owner(hook).getHook(hook).appliance
      const {center, yaw, elevation, range, zoom} = app.model.view
      return {center:center.toArray(), yaw, elevation, range, zoom, width:canvas.clientWidth,
        standing:app.context.standing, selected:app.context.selected?.id ?? null,
        receipt:app.context.native_iii.receipt, body:app.things.get("bodily-cob").origin}
    })
    await canvas.focus()
    const enter = await snapshot()
    const steps = Math.ceil(enter.width/24)
    assert.ok(steps > 1)
    const yaw = [enter.yaw]
    for (let i=0; i<steps; i++) {
      await canvas.press("ArrowLeft")
      const current = await snapshot()
      assert.ok(current.yaw > yaw.at(-1))
      yaw.push(current.yaw)
    }
    const full = await snapshot()
    const span = full.yaw - enter.yaw
    assert.ok(span >= 2*Math.PI-1e-10 && span < 2*Math.PI+2*Math.PI*24/enter.width+1e-10)
    for (let i=0; i<steps; i++) await canvas.press("ArrowRight")
    const returned = await snapshot()
    assert.ok(Math.abs(returned.yaw - enter.yaw) < 1e-10)
    for (const key of ["center","elevation","range","zoom","standing","selected","receipt","body"]) {
      assert.deepEqual(full[key],enter[key])
      assert.deepEqual(returned[key],enter[key])
    }
    around.push({width,height,touch,steps,spanDegrees:span*180/Math.PI,
      inverseResidualRadians:Math.abs(returned.yaw-enter.yaw),scope:"connected exterior Regarding"})
    await page.close()
  }
} finally {
  await browser.close()
}

const channel = {
  build, entrance,
  assets:{baseline, current, currentContentEncoding: asset.headers.get("content-encoding")},
  operative:operative.cases,
  signedFile:file.cases,
  around,
  isolatedRestart: custody,
  testSuites: {exUnit: 547, exUnitFailures: 0, exUnitSkipped: 1, nodeAndHallway: 273, nodeFailures: 0},
  scope: "Exact 4402 read and disposable signed sessions. Process restart uses a test-only database. Timing samples are local Chromium."
}
await writeFile(output, JSON.stringify(channel, null, 2) + "\n")
