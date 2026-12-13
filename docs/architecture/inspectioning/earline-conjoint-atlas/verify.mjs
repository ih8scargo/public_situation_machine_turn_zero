import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {createHash} from "node:crypto"
import {readFileSync} from "node:fs"

const git = (...args) => execFileSync("git", args)
const gitText = (...args) => git(...args).toString("utf8").trim()
const json = file => JSON.parse(readFileSync(new URL(file, import.meta.url)))
const data = json("data.json")
const native = json("native.json")
const browser = json("browser.json")
const close = (a, b) => assert.ok(Math.abs(a - b) < 1e-11, `${a} ≠ ${b}`)
const points = (a, b) => {
  assert.equal(a.length, b.length)
  a.forEach((value, i) => close(value, b[i]))
}
const B = ([x, y, z]) => [x + 3, z + 5.02, .4 - y]
const A = ([x, y, z]) => [x - 3, .4 - z, y - 5.02]
const direction = ([x, y, z]) => [x, z, -y]
const length = ([x, y, z]) => Math.hypot(x, y, z)
const offset = (from, to) => to.map((value, i) => value - from[i])
const high = "docs/architecture/constitutional-invariants/"
const canonical = [high + "register.json", high + "constructioning-gate.mjs",
  high + "engineering-round.mjs", ".github/workflows/constitutional-gate.yml"]

for (const {commit, path, blob, sha256} of Object.values(data.source_inventory)) {
  assert.equal(gitText("rev-parse", `${commit}:${path}`), blob)
  assert.equal(createHash("sha256").update(git("show", `${commit}:${path}`)).digest("hex"), sha256)
}
for (const path of canonical) {
  assert.equal(gitText("rev-parse", `${data.executable}:${path}`), gitText("rev-parse", `HEAD:${path}`))
}
assert.equal(JSON.parse(git("show", `${data.executable}:${canonical[0]}`)).records.length, 145)
for (const anchor of Object.values(data.stack)) {
  points(B(anchor.A), anchor.B)
  points(A(anchor.B), anchor.A)
}
for (const ray of Object.values(data.section.prepared_pair)) {
  points(offset(B(ray.start_A), B(ray.stop_A)), direction(offset(ray.start_A, ray.stop_A)))
  points(direction(ray.forward_A), ray.forward_B)
  close(length(offset(ray.start_A, ray.stop_A)), ray.length)
}
const {Eye, Light} = data.section.prepared_pair
points(Eye.stop_A, Light.stop_A)
assert.ok(length(offset(Eye.start_A, Light.start_A)) > 0)
close(Eye.length, 1.5)
close(Light.length, 2.53979787748)
const signed = data.source_inventory.groundward_sections
const {groundward_attachment: groundward} = JSON.parse(git("show", `${signed.commit}:${signed.path}`))
assert.equal(data.signed_cases.ordinary_closed_light_inside, false)
assert.equal(groundward.mounted_eye_socket_extents, null)
assert.equal(groundward.physical_folder_attachment, null)

const waist = native.waistband
assert.deepEqual(waist.square_source_indices, [0, 1, 4, "receiving"])
assert.deepEqual(waist.adjacent_index_intervals, [[0, 1], [1, 4], [4, "receiving"]])
assert.equal(waist.centers_a.length, 6)
assert.equal(waist.sample_5_shared_center, true)
const receiver = waist.squares_a.at(-1)
const sample = waist.sample_5_corners_a
const max = Math.max(...receiver.map((corner, i) => length(offset(corner, sample[i]))))
close(max, Math.sqrt(8))
close(max, waist.sample_5_max_corner_delta)
assert.equal(waist.mounted_cloth_to_cob_to_wedging, null)
assert.equal(data.section.three_ray_comparisons_degrees.length, 3)

assert.equal(native.cloth.native_a.length, 4)
close(length(offset(native.cloth.native_a[0], native.cloth.native_a[1])), .96)
close(length(offset(native.cloth.native_a[1], native.cloth.native_a[2])), .22)
native.cloth.second_a.forEach((corner, i) => points(B(corner), native.cloth.second_b[i]))
assert.ok(native.cloth.rigid_inverse_residual < 1e-12)
assert.equal(native.cloth.installed_valve, null)
points(B(native.regard.geometric_pin_a), native.regard.geometric_pin_b)
assert.equal(native.regard.exact_ab_return, true)
assert.equal(native.regard.source_identity_held, true)
assert.equal(native.regard.prior_turn_held, true)
assert.equal(native.computering.real_real.point, null)
assert.equal(native.doors.length, 8)
assert.deepEqual(native.doors.map(door => door.locative_pocket_count), [2, 0, 0, 0, 0, 0, 0, 0])

assert.equal(browser.executable, data.executable)
assert.equal(browser.geometry, data.geometry)
assert.deepEqual(browser.results.map(result => result.viewport), [[1280, 920], [390, 844], [844, 390]])
for (const result of browser.results) {
  for (const field of ["optionalSignedReadingInitiallyClosed", "BWhileSignedReadingClosed",
    "samePacketAfterDisclosure", "AWhileSignedReadingOpen", "sameGroundwardAndMaterialAcrossCharts",
    "exactQuiescentReturn", "returnedFocusToElection"]) assert.equal(result[field], true)
  assert.equal(result.canvases, 1)
  assert.deepEqual(result.events, ["read-context", "restore", "elect", "B", "A", "return"])
}

console.log("Conjoint atlas source custody, signed geometry, finite holds and three ordinary reads passed.")
