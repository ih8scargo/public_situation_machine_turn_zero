import assert from "node:assert/strict"
import {pathToFileURL} from "node:url"

const {chromium} = await import(pathToFileURL(process.env.STEERING_PLAYWRIGHT))
const entrance = "http://127.0.0.1:4402"
const build = "4dde8dabdff74ac4e0be3b0b33dcd15decf2eddd"
const geometry = "b4953629968702c9e07a7a1db1a5f37f847b26b29c78a46261069303cc6b4741"
const launch = {
  executablePath: process.env.STEERING_CHROMIUM,
  args: ["--use-angle=swiftshader", "--enable-unsafe-swiftshader"]
}

const browser = await chromium.launch(launch)
const evidence = {build, geometry, routes: {}, viewports: []}
try {
  for (const [width, height, touch] of [[1280, 920, false], [390, 844, true], [844, 390, true]]) {
    const context = await browser.newContext({viewport: {width, height}, hasTouch: touch})
    if (!Object.keys(evidence.routes).length) {
      for (const [path, status] of [
        ["/machine/status", 200],
        ["/machine", 302],
        ["/machine/tf", 404],
        ["/machine/inspectioning", 404],
        ["/machine/engineering/history", 404],
        ["/machine/at-rest?regard=flat", 200],
        ["/machine/at-rest?regard=diorama", 200]
      ]) {
        const response = await context.request.get(entrance + path, {maxRedirects: 0})
        assert.equal(response.status(), status, path)
        if (path === "/machine") {
          assert.equal(new URL(response.headers().location, entrance).pathname, "/machine/at-rest")
        }
        const body = await response.text()
        if (path === "/machine/status") assert.ok(body.includes(build))
        if (path.includes("?regard=")) {
          assert.ok(body.includes('data-build="' + build + '"'))
          assert.equal((body.match(/id="at-rest-canvas"/g) || []).length, 1)
        }
        evidence.routes[path] = {status, ...(path === "/machine" && {redirect: "/machine/at-rest"})}
      }
    }

    const page = await context.newPage()
    const errors = []
    page.on("pageerror", error => errors.push(error.message))
    await page.goto(entrance + "/machine/at-rest")
    const shell = page.locator("#at-rest")
    await page.waitForFunction(() => {
      const hook = document.querySelector("#at-rest-hook")
      const socket = window.liveSocket
      return socket?.isConnected() && socket.owner(hook)?.getHook(hook)?.appliance?.context
    })
    const read = () => shell.evaluate(root => {
      const hook = root.querySelector("#at-rest-hook")
      const appliance = window.liveSocket.owner(hook).getHook(hook).appliance
      const {view} = appliance.model
      const {center, ...camera} = view
      const component = id => root.querySelector("#" + id)
      const flag = selector => Boolean(root.querySelector(selector))
      const visible = node => node && node.checkVisibility() && node.getClientRects().length > 0
      const controls = [...root.querySelectorAll("details > summary")]
      const label = node => node.textContent.trim().replace(/\s+/g, " ")
      return {
        build: root.dataset.build,
        geometry: root.dataset.geometryRevision,
        identity: root.dataset.identity,
        turn: appliance.context.standing.turn,
        focus: document.activeElement.id || null,
        pose: {center: center.toArray(), ...camera},
        regarding: component("at-rest-aperture").dataset.regarding || null,
        counts: {
          canvas: root.querySelectorAll("canvas").length,
          cob: root.querySelectorAll("#at-rest-cob").length,
          nativeWriterField: root.querySelectorAll("#at-rest-native-string").length,
          signedSave: root.querySelectorAll('[data-architecture="stringing-save"]').length,
          prospectiveCeilingInput: root.querySelectorAll("#at-rest-ceiling-string").length
        },
        nativeAndRehearsal: [
          "at-rest-native-iii", "at-rest-coming-aboard", "at-rest-ribbon", "at-rest-architecture"
        ].map(id => [id, Boolean(component(id))]),
        initialVisibleDisclosures: controls.filter(visible).map(label),
        workshopChoices: [...root.querySelectorAll('[data-architecture="open"]')].map(label),
        persistenceDisabled: root.querySelector('[data-architecture="stringing-save"]').disabled,
        ordinaryFileReader: flag("#at-rest-groundward")
      }
    })
    const button = page.locator("#at-rest-draft-regard")
    await button.focus()
    const before = await read()
    assert.equal(before.build, build)
    assert.equal(before.geometry, geometry)
    assert.equal(before.identity, "fresh")
    assert.equal(before.turn, 0)
    assert.ok(before.nativeAndRehearsal.every(([, present]) => present))
    assert.deepEqual(before.counts, {
      canvas: 1, cob: 1, nativeWriterField: 1, signedSave: 1, prospectiveCeilingInput: 1
    })
    assert.equal(before.persistenceDisabled, true)
    if (touch) await button.tap()
    else await button.press("Enter")
    await page.waitForFunction(() => document.querySelector("#at-rest-aperture").dataset.regarding === "ninth-flat")
    const during = await read()
    assert.notDeepEqual(during.pose, before.pose)
    if (touch) await page.locator("#at-rest-draft-return").tap()
    else await page.keyboard.press("Escape")
    const after = await read()
    assert.deepEqual(after.pose, before.pose)
    assert.equal(after.focus, before.focus)
    assert.equal(after.regarding, null)
    assert.equal(after.turn, before.turn)
    assert.equal(after.persistenceDisabled, true)
    assert.deepEqual(errors, [])
    evidence.viewports.push({width, height, touch, before, during: during.pose, after: after.pose})
    await context.close()
  }
} finally {
  await browser.close()
}
console.log(JSON.stringify(evidence, null, 2))
