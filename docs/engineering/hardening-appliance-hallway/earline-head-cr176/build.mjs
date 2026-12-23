import assert from "node:assert/strict"
import {execFileSync} from "node:child_process"
import {readFileSync, writeFileSync} from "node:fs"

const native = "ed7687086aa3a02ca5edbce42a83fad18980f74b"
const gaugeCommit = "53f01552b2d9ab0f86c64a39e61fa174b141a261"
const galleryCommit = "6cd808784d50df7940621e59e2bdb1e48b063f5f"
const bellowsPath = "priv/grounding/twentieth/twentieth-c-relationings.json"
const gaugePath = "docs/architecture/constitutional-invariants/ninth-geometry-witness.json"
const galleryPath = "docs/engineering/hardening-appliance-hallway/earline-head-cr175/evidence.json"
const read = (ref, path) => JSON.parse(execFileSync("git", ["show", ref + ":" + path], {encoding:"utf8"}))
const distance = (a, b) => Math.hypot(...a.map((x, i) => x - b[i]))
const sub = (a, b) => a.map((x, i) => x - b[i])
const dot = (a, b) => a.reduce((sum, x, i) => sum + x * b[i], 0)
const near = (a, b) => assert.ok(Math.abs(a - b) < 1e-8, `${a} differs from ${b}`)
const source = read(native, bellowsPath)
const gallery = read(galleryCommit, galleryPath)
const gauge = read(gaugeCommit, gaugePath).gauge

const slices = source.bellows.map((slice, index) => {
  const [eye, target] = slice.sight
  const direction = sub(target, eye)
  const sectionT = dot(sub(slice.section[0], eye), slice.basis[2]) / dot(direction, slice.basis[2])
  const openingT = (slice.opening[0][2] - eye[2]) / direction[2]
  const monitor = eye.map((x, i) => x + openingT * direction[i])
  const blocked = openingT < sectionT
  near(sectionT, 1)
  near(openingT, [1.012722646, .924669404, .853687789, .797912844][index])
  assert.equal(Boolean(slice.nativeOcclusion), blocked)
  if (blocked) near(distance(monitor, slice.nativeOcclusion), 0)
  const common = [3.9, target[1], -1.035]
  const commonU = dot(sub(common, slice.section[0]), slice.basis[0])
  if (index > 0) near(commonU - distance(slice.section[0], slice.section[1]), .59)
  return {index, angle:slice.angle, eye, target, sectionT, openingT, blocked,
    monitor: blocked ? monitor : null, corners:slice.section.slice(0, 4)}
})

const address = 12
const marks = Object.fromEntries(gauge.references.map((ref, i) => [
  ["FOUR", "SIX", "EIGHT"][i], ref.overlay[address]
]))
const radius = sub(marks.EIGHT, marks.SIX).map(x => x / .5)
for (const [name, expected] of [["FOUR", -.5], ["EIGHT", .5]]) {
  near(dot(sub(marks[name], marks.SIX), radius), expected)
}
assert.equal(gallery.gallery.length, 8)
const model = {
  sources:{bellows:[native, bellowsPath], gauge:[gaugeCommit, gaugePath],
    gallery:[galleryCommit, galleryPath]},
  slices, marks, radius, address,
  gallery:gallery.gallery,
  references:gallery.references_A,
  hailing:{build:gallery.hailing.inherited_connected_build,
    point:gallery.hailing.purchasing_five_A, stations:gallery.hailing.prepared_elevator_station_count},
  finiteMiss:.59,
  ledger:{turn:0, receipt:null, debit:0},
}
const json = JSON.stringify(model, null, 2)
const file = new URL("./first-approach.html", import.meta.url)
const evidence = new URL("./evidence.json", import.meta.url)
const html = readFileSync(file, "utf8")
const embedded = html.replace(/(<script id="model" type="application\/json">)[\s\S]*?(<\/script>)/,
  (_, start, end) => start + "\n" + json + "\n" + end)
assert.notEqual(embedded.indexOf('"sources"'), -1, "model slot missing")
if (process.argv.includes("--write")) {
  writeFileSync(file, embedded)
  writeFileSync(evidence, json + "\n")
} else {
  assert.equal(html, embedded)
  assert.equal(readFileSync(evidence, "utf8"), json + "\n")
}
console.log("Four finite section hits, three earlier Monitor hits. Signed A04 marks reproduced.")
