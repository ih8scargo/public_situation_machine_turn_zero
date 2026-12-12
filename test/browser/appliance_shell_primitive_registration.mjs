import assert from "node:assert/strict"
import {createHash} from "node:crypto"
import {writeFile} from "node:fs/promises"

const {chromium} = await import(process.env.STEERING_PLAYWRIGHT || "playwright")
const entrance = process.env.PSM_BROWSER_MACHINE_URL || "http://127.0.0.1:4396/machine/at-rest"
const build = process.env.THIRTIETH_EXPECT_BUILD
assert.match(build, /^[a-f0-9]{40}$/)
const browser = await chromium.launch({executablePath: process.env.STEERING_CHROMIUM,
  args: ["--no-sandbox", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"]})

try {
  const page = await browser.newPage({viewport: {width: 1280, height: 900}})
  const errors = [], otherEvents = [], writes = []
  page.on("pageerror", error => errors.push(error.message))
  page.on("request", request => {
    if (!["GET", "HEAD"].includes(request.method())) writes.push(request.method())
  })
  page.on("websocket", socket => socket.on("framesent", ({payload}) => {
    if (typeof payload !== "string") return
    const frame = JSON.parse(payload)
    if (frame[3] === "event" && frame[4].event !== "at-rest-primitive-read") otherEvents.push(frame[4].event)
  }))
  const root = page.locator("#shell-aperture")
  const machine = page.locator("#appliance-shell")
  const pixels = async () => createHash("sha256")
    .update(await root.locator("canvas").evaluate(canvas => canvas.toDataURL())).digest("hex")
  const response = await page.goto(entrance)
  assert.equal(response.status(), 200)
  await page.locator("#shell-aperture[data-witness]").waitFor()
  assert.equal(await machine.getAttribute("data-build"), build)
  assert.equal(await root.locator("canvas").count(), 1)
  assert.equal(await root.locator("#shell-cob").count(), 1)
  const read = query => root.evaluate((element, params) => {
    const hook = window.liveSocket.owner(element).getHook(element)
    return new Promise(resolve => hook.pushEvent("at-rest-primitive-read", params, resolve))
  }, {revision: build, chart: "A", ...query})
  const record = async (id, query = {}) => {
    const reply = await read({id, ...query})
    assert.ok(reply.registration, JSON.stringify(reply))
    assert.equal(reply.registration.id, id)
    assert.equal(reply.registration.revision, build)
    assert.equal(reply.registration.consequential.approved_by_this_read, false)
    return reply.registration
  }

  const before = await root.getAttribute("data-witness")
  const standing = await machine.getAttribute("data-standing")
  const scene = await root.getAttribute("data-source")
  const paint = await pixels()
  const manifest = JSON.parse(await root.getAttribute("data-primitive-registration"))
  assert.equal(manifest.revision, build)
  assert.equal(manifest.next_stage, "held")
  assert.equal(manifest.audit_rows, 306)
  assert.deepEqual(["ac", "requirements", "witnesses", "earline", "invariants"]
    .map(id => manifest.closures["closure-" + id].count), [54, 69, 16, 22, 145])
  assert.equal(manifest.addresses.length, 29)
  const families = {}
  for (const id of manifest.addresses) {
    const a = await record(id)
    const b = await record(id, {chart: "B"})
    assert.equal(a.digest, b.digest)
    assert.deepEqual(a.geometry, b.geometry)
    assert.equal(a.scene.source_geometry, manifest.geometry_revision)
    assert.equal(b.held_here.holding, false)
    if (a.frame.va_vb) {
      const {a: origin, b: signed, inverse} = a.frame.va_vb.origin
      assert.deepEqual(a.frame.selected.origin, origin)
      assert.deepEqual(b.frame.selected.origin, signed)
      origin.forEach((value, axis) => assert.ok(Math.abs(value - inverse[axis]) < 1e-10))
    } else {
      assert.ok(a.frame.scope)
    }
    families[id] = {digest: a.digest, purpose: a.purpose, source: a.source,
      frame: a.frame.scope, held: a.consequential.boundary, witness: a.positive.operands}
  }

  const eight = (await record("G02")).geometry
  const six = (await record("G03")).geometry
  assert.equal(eight.ids.length, 512)
  assert.equal(six.ids.length, 216)
  assert.ok(six.ids.every(id => eight.ids.includes(id)))
  assert.equal(eight.census.sourceDigest, JSON.parse(scene).census.sourceDigest)
  const cell = await record("EIGHT/1/0/1", {within: "SIX"})
  assert.equal(cell.family, "G03")
  const face = await record("EIGHT/1/0/1/face/Y/-1", {chart: "B"})
  assert.deepEqual(face.geometry.originB, face.frame.selected.origin)
  assert.equal(face.geometry.stitch, null)

  const letterSummary = (await record("G07")).geometry
  const railSummary = (await record("G06")).geometry
  const bar = (await record("G11")).geometry.stations
  const directions = (await record("G23")).geometry
  const cages = []
  for (const source of letterSummary.cages) {
    const row = await record(source.id, {chart: "B"})
    assert.equal(row.frame.va_vb, null)
    assert.equal(row.geometry.native.faces.length, 34)
    cages.push({id: row.id, word: row.geometry.word, letter: row.geometry.letter,
      interval: row.geometry.interval, digest: row.digest})
  }
  assert.equal(cages.map(row => row.letter).join(""), "THEPUBLICSITUATIONMACHINE")
  for (const station of railSummary.rail) {
    assert.deepEqual((await record(station.id)).geometry.point, station.point)
  }
  for (const station of railSummary.stations) {
    assert.deepEqual((await record("theatre-station/" + station.id)).geometry.point, station.point)
  }
  for (const station of bar) {
    assert.ok((await record(station.id, {chart: "B"})).geometry.inverse_residual < 1e-10)
  }
  for (const id of Object.keys((await record("G22")).geometry.roomings)) {
    assert.equal((await record(id)).geometry.id, id)
  }
  assert.equal(directions.length, 4)
  for (const ray of directions) {
    assert.ok(ray.lower.finite_incidence.every(hit => hit.inside && hit.parameter > 0))
    assert.ok(ray.upper.versus_lower_plane.every(hit => hit.parameter < 0))
    assert.equal(ray.mounted_receiver, null)
  }

  const refused = []
  for (const [query, reason] of [
    [{id: "G02", revision: "previous"}, "stale_revision"],
    [{id: "G02", chart: "C"}, "unregistered_chart"],
    [{id: ["G02", "G03"]}, "ambiguous_identity"],
    [{id: "G30"}, "unregistered_identity"],
    [{id: "inscription-letter-26"}, "unregistered_letter"],
    [{id: "EIGHT/8/0/0"}, "unregistered_cell_or_face"],
    [{id: "EIGHT/1/0/1/face/Y/0"}, "unregistered_cell_or_face"],
    [{id: "EIGHT/0/0/0", within: "SIX"}, "outside_named_region"],
    [{id: "bar/6"}, "unregistered_station"]
  ]) {
    assert.deepEqual(await read(query), {refusal: reason})
    refused.push({query, reason})
  }

  assert.equal(await root.getAttribute("data-witness"), before)
  assert.equal(await root.getAttribute("data-source"), scene)
  assert.equal(await machine.getAttribute("data-standing"), standing)
  assert.equal(await pixels(), paint)
  assert.deepEqual(otherEvents, [])
  assert.deepEqual(writes, [])
  assert.deepEqual(errors, [])
  const witness = JSON.stringify({build, entrance, manifest, families, cages, refused,
    world: {eight: eight.ids.length, six: six.ids.length, census: eight.census.sourceDigest},
    rail: railSummary.rail.length, theatre: railSummary.stations.length, bar: bar.length,
    comparisonRays: directions, unchangedScene: true, unchangedStanding: true, unchangedPixels: true,
    otherEvents, writes, errors}, null, 2) + "\n"
  if (process.env.PRIMITIVE_WITNESS_FILE) await writeFile(process.env.PRIMITIVE_WITNESS_FILE, witness)
  console.log(witness)
} finally {
  await browser.close()
}
