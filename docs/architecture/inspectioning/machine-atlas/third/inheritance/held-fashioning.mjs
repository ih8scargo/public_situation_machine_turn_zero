import assert from "node:assert/strict"
import {spawn} from "node:child_process"
import {mkdtemp, rm} from "node:fs/promises"
import {tmpdir} from "node:os"
import {join} from "node:path"
import {once} from "node:events"
import {setTimeout as pause} from "node:timers/promises"

const url = new URL(process.env.DIORAMA_URL ??
  "http://127.0.0.1:4187/workshop/engineering-quarry/diorama-at-rest")
assert.equal(url.hostname, "127.0.0.1", "Use a disposable loopback appliance")
assert(process.env.BROWSER_BIN, "Set BROWSER_BIN to Chromium or Google Chrome")
const profile = await mkdtemp(join(tmpdir(), "held-fashioning-"))
const browser = spawn(process.env.BROWSER_BIN, [
  "--headless=new", "--no-sandbox", "--remote-debugging-port=0",
  "--enable-unsafe-swiftshader", `--user-data-dir=${profile}`, "about:blank",
], {stdio: ["ignore", "ignore", "pipe"]})
const exited = once(browser, "exit")
let socket
try {
  const endpoint = await Promise.race([
    new Promise(resolve => {
      let output = ""
      browser.stderr.on("data", chunk => {
        output += chunk
        const match = output.match(/DevTools listening on ws:\/\/127\.0\.0\.1:(\d+)/)
        if (match) resolve(`http://127.0.0.1:${match[1]}`)
      })
    }),
    exited.then(() => { throw new Error("Chromium exited before inspection") }),
    pause(10000, null, {ref: false}).then(() => { throw new Error("Chromium startup timed out") }),
  ])
  const target = await (await fetch(endpoint + "/json/new?about:blank", {method: "PUT"})).json()
  socket = new WebSocket(target.webSocketDebuggerUrl)
  await once(socket, "open")
  let serial = 0
  const pending = new Map()
  const exceptions = []
  socket.addEventListener("message", event => {
    const message = JSON.parse(event.data)
    if (message.method === "Runtime.exceptionThrown") exceptions.push(message.params.exceptionDetails.text)
    const request = pending.get(message.id)
    if (!request) return
    pending.delete(message.id)
    if (message.error) request.reject(new Error(message.error.message))
    else request.resolve(message.result)
  })
  const send = (method, params = {}) => new Promise((resolve, reject) => {
    const id = ++serial
    pending.set(id, {resolve, reject})
    socket.send(JSON.stringify({id, method, params}))
  })
  async function read(expression) {
    const result = await send("Runtime.evaluate", {expression, awaitPromise: true, returnByValue: true})
    if (result.exceptionDetails) throw new Error(result.exceptionDetails.exception?.description ?? result.exceptionDetails.text)
    return result.result.value
  }
  async function wait(expression) {
    for (let i = 0; i < 120; i++) {
      if (await read(expression)) return
      await pause(100)
    }
    throw new Error("Timed out waiting for " + expression)
  }
  const el = id => `document.getElementById(${JSON.stringify("diorama-" + id)})`
  const click = id => read(el(id) + ".click()")
  const hidden = value => wait(el("slate-form") + ".hidden === " + value)
  const text = id => read(el(id) + ".textContent")
  const draft = () => read(el("slate-form") + ".querySelector('input').value")
  const data = key => read(`document.querySelector('#diorama-at-rest').dataset.${key}`)
  const story = payload => read(`new Promise(resolve => {
    const host=document.querySelector('#diorama-at-rest')
    liveSocket.owner(host).getHook(host).pushEvent('storybooking', ${JSON.stringify(payload)}, resolve)
  })`)
  const sync = async () => (await story({action: "sync"})).state
  const same = ({notice, ...state}) => state

  await send("Page.enable")
  await send("Runtime.enable")
  await send("Page.bringToFront")
  await send("Emulation.setEmulatedMedia", {features:[{name:"prefers-reduced-motion", value:"reduce"}]})
  await send("Emulation.setDeviceMetricsOverride", {width: 1440, height: 1000, deviceScaleFactor: 1, mobile: false})
  await send("Page.navigate", {url: url.href})
  await wait("document.querySelector('#diorama-at-rest')?.dataset.ready === 'true'")
  const initial = await sync()
  assert.equal(initial.sealed.revision, 0, "Use an unoccupied disposable browser profile")
  const frozen = await data("frozenPoseDigest")
  const registration = JSON.parse(await data("storybooking")).registration
  await read(el("story-tools") + ".open=true")
  await read(el("ball") + ".open=true")
  await click("hold-slate")
  await hidden(false)
  const held = await sync()
  assert.equal(held.hold, true)
  assert.equal(held.purchase, null)
  const sample = "I am still fashioning this paragraph"
  await send("Input.insertText", {text: sample})
  assert.equal(await draft(), sample)
  assert.deepEqual(await sync(), held)

  const beforeBearing = await data("bearing")
  const beforeAddress = await data("selectedSource")
  await click("ground")
  assert.equal(await data("bearing"), "ground")
  assert.notEqual(await data("bearing"), beforeBearing)
  assert.equal(await draft(), sample)
  assert.deepEqual(await sync(), held)
  await click("return")
  assert.equal(await data("bearing"), beforeBearing)
  assert.equal(await data("selectedSource"), beforeAddress)
  assert.equal(await draft(), sample)
  assert.deepEqual(await sync(), held)

  await read(`(() => { const rail=${el("rail")};rail.value=13;rail.dispatchEvent(new Event('input')); })()`)
  assert.match(await data("selectedSource"), /\/013$/)
  assert.equal(await read(el("follow") + ".disabled"), true)
  // Normal click is disabled. A delegated event separately exercises the defensive notice.
  await read(el("follow") + ".dispatchEvent(new MouseEvent('click',{bubbles:true}))")
  assert.equal(await data("arrivalPhase"), "")
  assert.match(await text("notice"), /outside another active operationing/)
  assert.equal(await draft(), sample)
  assert.deepEqual(await sync(), held)

  for (const request of [
    {action:"hold_slate", source:registration.slate.id, source_revision:registration.slate.revision},
    {action:"near", source:registration.near.id, point:registration.near.origin, source_revision:registration.standing.revision},
  ]) {
    const reply = await story({...request, revision:held.revision})
    assert.equal(reply.status, "error")
    assert.deepEqual(same(reply.state), same(held))
    assert.match(reply.state.notice, /unavailable FROM this standing/)
  }
  assert.equal(await draft(), sample)
  await click("release-purchase")
  await hidden(true)
  assert.equal(await draft(), "")
  const released = await sync()
  assert.equal(released.hold, false)
  assert.equal(released.purchase, null)
  assert.equal(released.revision, held.revision + 1)
  assert.deepEqual(released.sealed, initial.sealed)

  assert.equal(await read(el("follow") + ".disabled"), false)
  await click("follow")
  assert.ok(await data("arrivalPhase"), await text("notice"))
  await wait(`document.querySelector('#diorama-at-rest').dataset.arrivalPhase === "arrived"`)
  assert.deepEqual(await sync(), released)
  await click("return")
  assert.equal(await data("arrivalPhase"), "")
  await click("hold-slate")
  await hidden(false)
  await send("Input.insertText", {text:"Écho held then completed."})
  await click("seal-slate")
  await hidden(true)
  const sealed = await sync()
  assert.equal(sealed.hold, false)
  assert.equal(sealed.sealed.text, "Écho held then completed.")
  assert.equal(sealed.sealed.source_revision, registration.slate.revision)
  assert.equal(sealed.sealed.revision, initial.sealed.revision + 1)
  assert.equal(sealed.sealed.receipt, null)
  const consequential = await story({action:"re_step", revision:sealed.revision})
  assert.equal(consequential.status, "error")
  assert.deepEqual(same(consequential.state), same(sealed))
  assert.equal(await data("frozenPoseDigest"), frozen)
  const loadedAt = await read("performance.timeOrigin")
  await send("Page.reload")
  await wait(`performance.timeOrigin !== ${loadedAt} && document.querySelector('#diorama-at-rest')?.dataset.ready === "true"`)
  const fresh = await sync()
  assert.deepEqual(fresh.sealed, sealed.sealed)
  const available = await story({action:"near", revision:fresh.revision,
    source:registration.near.id, point:registration.near.origin, source_revision:registration.standing.revision})
  assert.equal(available.status, "ok")
  assert.equal(available.state.purchase.first, registration.near.id)
  assert.deepEqual(available.state.sealed, fresh.sealed)
  assert.deepEqual(exceptions, [])
  console.log("Held draft survived Groundward Regarding, Return and RAIL selection. Follow and conflicting Storybooking purchases were refused. Release cleared only the draft and hold, then Follow arrived. Local seal survived reload with nil receipt.")
} finally {
  socket?.close()
  browser.kill()
  await exited
  await rm(profile, {recursive:true, force:true})
}
