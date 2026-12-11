import assert from "node:assert/strict"
import {readFileSync} from "node:fs"
import {resolve} from "node:path"
import {pathToFileURL} from "node:url"

const checkout = process.argv[2]
if (!checkout) throw new Error("Pass the exact compiled recursive-framing checkout.")
const {default: initialize} = await import(pathToFileURL(resolve(checkout,
  "assets/manifold-service/node_modules/manifold-3d/manifold.js")))
const api = await initialize()
api.setup()
const {Manifold} = api
const native = JSON.parse(readFileSync(new URL("./conjoint-native.json", import.meta.url)))
const route = JSON.parse(readFileSync(resolve(checkout,
  "docs/architecture/inspectioning/one-working-machine/operating-witness.json"))).route
const {valve} = native
const stations = route.ribbon.filter(({id}) =>
  ["Mixing · ONWARD", "Groundward Selectioning Valve", "Mixing · UPSTANDING"].includes(id))
const [entry, , exit] = stations
const [left, right, back, front] = valve.relieved_pan
const lower = [left[1][0], left[0][1], back[1][2]]
const upper = [right[0][0], right[1][1], front[0][2]]
const epsilon = 1e-9
const relationB = ([x, y, z]) => [x + 3, z + 5.02, .4 - y]
const subtract = (a, b) => a.map((x, i) => x - b[i])
const low = [0, 1, 2].map(i => Math.min(...valve.station_section.map(point => point[i])))
const high = [0, 1, 2].map(i => Math.max(...valve.station_section.map(point => point[i])))
const margin = valve.relieved_margin / 2
const apertureLow = [low[0] - margin, lower[1], low[2] - margin]
const apertureHigh = [high[0] + margin, upper[1], high[2] + margin]
const shapes = []
function retain(shape) {
  assert.equal(shape.status(), "NoError")
  shapes.push(shape)
  return shape
}
function box([minimum, maximum]) {
  return retain(retain(Manifold.cube(subtract(maximum, minimum))).translate(minimum))
}
const overlap = (a, b) => retain(a.intersect(b)).volume()
const face = y => [
  [apertureLow[0], y, apertureHigh[2]], [apertureHigh[0], y, apertureHigh[2]],
  [apertureHigh[0], y, apertureLow[2]], [apertureLow[0], y, apertureLow[2]]
]

try {
  const bore = box([apertureLow, apertureHigh])
  const fit = retain(box([lower, upper]).subtract(bore))
  const moved = retain(Manifold.hull([...entry.vertices, ...exit.vertices]))
  const offset = retain(moved.translate([valve.relieved_margin, 0, 0]))
  const pan = box(valve.native_pan)
  const relieved = retain(Manifold.union(valve.relieved_pan.map(box)))
  const fixedStock = Object.fromEntries(Object.entries(route.stock).filter(([name]) => name !== "cb:seat")
    .map(([name, {bounds}]) => [name, box(bounds)]))
  const test = {
    nativePan: overlap(moved, pan),
    archivedRelievedPan: overlap(moved, relieved),
    axialTrialRing: overlap(moved, fit),
    offsetControl: overlap(offset, fit),
    ringAgainstRelievedPan: overlap(fit, relieved),
    otherProtectedStock: Object.fromEntries(Object.entries(fixedStock)
      .map(([name, solid]) => [name, {ring: overlap(fit, solid), sweep: overlap(moved, solid)}]))
  }
  assert.ok(test.nativePan > epsilon)
  assert.ok(test.offsetControl > epsilon)
  assert.ok(Math.abs(test.archivedRelievedPan) < epsilon)
  assert.ok(Math.abs(test.axialTrialRing) < epsilon)
  assert.ok(Math.abs(test.ringAgainstRelievedPan) < epsilon)
  assert.ok(Object.values(test.otherProtectedStock).every(item => item.ring < epsilon && item.sweep < epsilon))

  const share = [face(lower[1]), face(upper[1])]
  console.log(JSON.stringify({
    source: native.executable,
    stock: {reliefBounds: [lower, upper], retainedNativePan: valve.native_pan},
    trial: {
      profile: route.profile,
      span: [entry.point, exit.point],
      inside: subtract(apertureHigh, apertureLow),
      minimumLateralClearance: margin,
      ringVolume: fit.volume(),
      entryAndExit: {A: share, B: share.map(points => points.map(relationB))},
      axialDirectionA: [0,1,0], axialDirectionB: [0,0,-1]
    },
    intersections: test,
    installedActuation: valve.installed_actuation,
    scope: "Local removable-ring comparison in the archived relief. Native Pan remains a refusal. Downstream joining and occupied operation remain open."
  }, null, 2))
} finally {
  for (const shape of shapes.reverse()) shape.delete()
}
