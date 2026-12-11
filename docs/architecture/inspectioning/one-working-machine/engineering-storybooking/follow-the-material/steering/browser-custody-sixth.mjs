import assert from "node:assert/strict"
import {spawn} from "node:child_process"
import {randomBytes} from "node:crypto"
import {once} from "node:events"
import {mkdtemp, rm, writeFile} from "node:fs/promises"
import {tmpdir} from "node:os"
import {join} from "node:path"
import {fileURLToPath} from "node:url"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const serverPath = fileURLToPath(new URL("./serve.py", import.meta.url))
const directory = await mkdtemp(join(tmpdir(), "psm-sixth-custody-"))
const credentials = [
  {stand: "000000000002", human: "fixture-human-a", tupleShip: "fixture-tuple-ship-a"},
  {stand: "000000000003", human: "fixture-human-b", tupleShip: "fixture-tuple-ship-b"},
].map(identity => ({...identity, key: randomBytes(32).toString("base64url")}))
const [owner, other] = credentials
await writeFile(join(directory, "registrations.json"), JSON.stringify(credentials), {mode: 0o600})

let server, browser
let home
const traffic = []
const errors = []
const launchBrowser = () => chromium.launch({executablePath: process.env.STEERING_CHROMIUM})
const route = () => new URL("/sixth-custody", home)

async function startServer(port = "0") {
  server = spawn("python3", [serverPath, "--port", String(port), "--custody-directory", directory], {
    stdio: ["ignore", "pipe", "pipe"],
  })
  let diagnostics = ""
  server.stderr.on("data", chunk => { diagnostics += chunk })
  const [address, failure] = await Promise.race([
    once(server.stdout, "data").then(([chunk]) => [chunk.toString().match(/http:\/\/127\.0\.0\.1:\d+\//)?.[0]]),
    once(server, "exit").then(([status]) => [null, "Fixture server exited " + status]),
    once(server, "error").then(([error]) => [null, error.message]),
  ])
  assert.ok(address, [failure, diagnostics].join("\n"))
  home = address
}

async function stopServer() {
  if (!server || server.exitCode !== null || server.signalCode) return
  const exited = once(server, "exit")
  server.kill("SIGKILL")
  assert.deepEqual(await exited, [null, "SIGKILL"])
}

async function newPage(touch = false) {
  const context = await browser.newContext({
    viewport: touch ? {width: 390, height: 844} : {width: 1140, height: 920},
    hasTouch: touch, isMobile: touch,
  })
  const page = await context.newPage()
  page.on("pageerror", error => errors.push(error.message))
  page.on("request", request => {
    const url = new URL(request.url())
    if (url.origin !== new URL(home).origin) errors.push(url.origin)
    if (request.method() !== "GET" && url.pathname !== route().pathname) errors.push(request.method() + " " + url.pathname)
    if (url.pathname === route().pathname) traffic.push(request.method())
  })
  await page.goto(home)
  await page.locator("#embodied-next").waitFor()
  return page
}

const status = page => page.locator("#sixth-custody-status")
const phase = page => page.locator("#geometry").getAttribute("data-embodied-phase")
const readJson = async (page, id) => JSON.parse(await page.locator("#" + id).textContent())

async function buckle(page, registration, suppliedKey = registration.key) {
  const details = page.locator("#sixth-tuple-ship")
  if (!await details.evaluate(element => element.open)) await details.locator("summary").click()
  await page.locator("#sixth-parkinging-stand").fill(registration.stand)
  await page.locator("#sixth-buckle-key").fill(suppliedKey)
  await page.locator("#sixth-rebuckle").click()
}

function waitStatus(page, message) {
  return page.waitForFunction(text => document.querySelector("#sixth-custody-status").textContent.includes(text), message)
}

async function enterOrdinary(page) {
  const next = page.locator("#embodied-next")
  assert.equal(await phase(page), "closed")
  for (const key of ["Enter", "ArrowDown", "Enter"]) await next.press(key)
  assert.equal(await phase(page), "exterior")
  for (const expected of ["theatre-puffed", "interior", "door-puffed", "grounded", "pocket-poofed", "table"]) {
    await next.click()
    assert.equal(await phase(page), expected)
  }
}

async function authorAndSecure(page, prose) {
  await page.locator("#embodied-author").fill(prose)
  await page.locator("#qualify-local-footing").click()
  await page.locator("#seal-particular-term").click()
  await waitStatus(page, "Confirmed Standing retained")
  await page.waitForFunction(() => JSON.parse(document.getElementById("continuity-data").textContent).held === null)
}

function request(registration, payload) {
  const token = Buffer.from(registration.stand + ":" + registration.key).toString("base64")
  return fetch(route(), {
    ...(payload ? {method: "PUT", body: JSON.stringify(payload)} : {}),
    headers: {Authorization: "Basic " + token, ...(payload ? {"Content-Type": "application/json"} : {})},
  })
}

async function ownStanding(registration) {
  const response = await request(registration)
  assert.equal(response.status, 200)
  const retained = await response.json()
  const {key, ...identity} = registration
  assert.deepEqual(retained.identity, identity)
  return retained
}

function witness(retained, prose) {
  const {state} = retained.standing
  const last = state.computing.last
  const target = state.grounding[last.pocket]
  const file = state.towardStanding[last.pocket]
  const term = file.terms.find(term => term.id === last.term)
  assert.equal(term.text, prose)
  assert.equal(term.secured.placement.revision, term.revision)
  assert.equal(term.secured.placement.source, term.source.id)
  assert.equal(term.secured.placement.pocketing, target.key)
  assert.equal(term.secured.placement.chart.law, "CI-139 · directed quarter-circle/1")
  assert.equal(term.embodiedOrigin.pin, "zeroeth:xt-toward-yt")
  assert.equal(term.secured.turn, state.theatre.turns.at(-1).id)
  assert.equal(state.embodied.localSuccessions.at(-1).term, term.id)
  assert.equal(state.embodied.localSuccessions.at(-1).rooming.id, target.room)
  assert.equal(state.embodied.localSuccessions.at(-1).actualAcquisitionDelta, 0)
  for (const record of [term, term.secured, last]) {
    assert.equal(record.receipt, null)
    assert.equal(record.actualAcquisitionDelta, 0)
  }
  assert.equal(last.ordinarySeal.nativeRefusal.solid, "cb:seat")
  assert.ok(Math.abs(last.ordinarySeal.nativeRefusal.margin + .15) < 1e-8)
  assert.equal(state.framework.frameIndex, 0)
  assert.deepEqual(state.framework.history, [])
  return term
}

try {
  await startServer()
  const port = new URL(home).port
  browser = await launchBrowser()
  const first = await newPage()
  await buckle(first, owner)
  await waitStatus(first, "BUCKLED through your own Tuple Ship")
  await enterOrdinary(first)
  await authorAndSecure(first, "ORIGIN")
  const antecedent = await ownStanding(owner)
  const firstTerm = witness(antecedent, "ORIGIN")
  await authorAndSecure(first, "AFTER")
  const beforeReadback = await readJson(first, "continuity-data")
  const original = await ownStanding(owner)
  const continuingTerm = witness(original, "AFTER")
  assert.equal(continuingTerm.embodiedOrigin.term, firstTerm.id)
  assert.deepEqual(original.standing.state.towardStanding[firstTerm.secured.placement.pocketing].terms[0], firstTerm)
  assert.deepEqual(original.standing.state.embodied.localSuccessions[0], antecedent.standing.state.embodied.localSuccessions[0])

  const second = await newPage()
  await buckle(second, other)
  await waitStatus(second, "BUCKLED through your own Tuple Ship")
  await enterOrdinary(second)
  await authorAndSecure(second, "SECOND")
  const secondStanding = await ownStanding(other)
  witness(secondStanding, "SECOND")
  assert.deepEqual(traffic.filter(method => method === "PUT"), ["PUT", "PUT", "PUT"])

  await browser.close()
  browser = null
  await stopServer()
  await startServer(port)
  browser = await launchBrowser()
  const fresh = await newPage(true)
  assert.equal(await phase(fresh), "closed")
  assert.deepEqual(await fresh.evaluate(() => [localStorage.length, sessionStorage.length, document.cookie]), [0, 0, ""])
  assert.equal((await fetch(route())).status, 403)
  await buckle(fresh, owner, other.key)
  await waitStatus(fresh, "BUCKLING refused")
  assert.equal(await phase(fresh), "closed")
  assert.equal(await fresh.locator("#toward").textContent(), "{}")

  await buckle(fresh, owner)
  await waitStatus(fresh, "RE-BUCKLED through your own Tuple Ship")
  assert.equal(await phase(fresh), "table")
  const recovered = await readJson(fresh, "continuity-data")
  assert.deepEqual(recovered, beforeReadback)
  assert.ok(recovered.groundward && recovered.towardFolder && recovered.pocketFile)
  assert.equal(new Set([recovered.groundward, recovered.towardFolder, recovered.pocketFile]).size, 3)
  await fresh.locator("#referencing-size").tap()
  assert.deepEqual(await readJson(fresh, "continuity-data"), recovered)
  assert.deepEqual(await ownStanding(owner), original)
  assert.deepEqual(await ownStanding(other), secondStanding)

  const substitute = await request(other, {identity: original.identity, base: original.version, standing: original.standing})
  assert.equal(substitute.status, 403)
  const relabeled = await request(other, {identity: secondStanding.identity, base: secondStanding.version, standing: original.standing})
  assert.equal(relabeled.status, 403)
  const interrupted = structuredClone(original.standing)
  interrupted.state.held = {term: interrupted.state.computing.last.term}
  assert.equal((await request(owner, {identity: original.identity, base: original.version, standing: interrupted})).status, 422)
  const replacement = structuredClone(original.standing)
  const {last} = replacement.state.computing
  const [term] = replacement.state.towardStanding[last.pocket].terms
  term.text = "REPLACED"
  term.revisions.at(-1).text = term.text
  assert.equal((await request(owner, {identity: original.identity, base: original.version, standing: replacement})).status, 409)
  const omitted = structuredClone(original.standing)
  delete omitted.state.towardStanding[firstTerm.secured.placement.pocketing]
  assert.equal((await request(owner, {identity: original.identity, base: original.version, standing: omitted})).status, 409)
  const substitutedFooting = structuredClone(original.standing)
  substitutedFooting.state.embodied.localSuccessions.pop()
  assert.equal((await request(owner, {identity: original.identity, base: original.version, standing: substitutedFooting})).status, 422)
  assert.deepEqual(await ownStanding(owner), original)
  assert.deepEqual(await ownStanding(other), secondStanding)
  assert.equal(traffic.filter(method => method === "PUT").length, 3, "RE-BUCKLING and RE-Referencing do not write")
  assert.deepEqual(errors, [])
  assert.match(await status(fresh).textContent(), /confirmed Standing remains/)
  console.log("Sixth durable custody: two confirmed owners, fresh touch browser after SIGKILL, exact cumulative Standing, zero Return writes, and ownership/history/held refusals passed.")
} finally {
  await browser?.close()
  await stopServer()
  await rm(directory, {recursive: true, force: true})
}
