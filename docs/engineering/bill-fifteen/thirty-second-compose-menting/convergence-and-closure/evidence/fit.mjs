import assert from "node:assert/strict"
import {readFileSync} from "node:fs"
import {resolve} from "node:path"
import {pathToFileURL} from "node:url"

const checkout = process.argv[2]
if (!checkout) throw new Error("Pass the exact compiled conjoint checkout.")
const {default: initialize} = await import(pathToFileURL(resolve(checkout,
  "assets/manifold-service/node_modules/manifold-3d/manifold.js")))
const api = await initialize()
api.setup()
const {Manifold} = api
const native = JSON.parse(readFileSync(new URL("./native.json", import.meta.url)))
const closure = native.closure
const [from, toward] = closure.coils
const [halfU, halfV] = closure.receivingFootprint
const stock = from.thickness
assert.equal(toward.thickness, stock)
const surround = [halfU + stock, halfV + stock]
const objects = []
function keep(solid) {
  assert.equal(solid.status(), "NoError")
  objects.push(solid)
  return solid
}

function prism([low, high]) {
  return keep(keep(Manifold.cube(high.map((v,i) => v - low[i]))).translate(low))
}

const overlap = (left, right) => keep(left.intersect(right)).volume()
function ring(start, end) {
  const outer = prism([[start,-surround[0],-surround[1]], [end,...surround]])
  const bore = prism([[start-stock,-halfU,-halfV], [end+stock,halfU,halfV]])
  return keep(outer.subtract(bore))
}
const shift = (points, dx, dz = 0) => points.map(([x,y,z]) => [x+dx,y,z+dz])
const insert = coil => keep(Manifold.hull(coil.localGateStations.flat()))
const footA = insert(from)
const footB = insert(toward)

function wholeAxialSweep(coil, displaceV = 0) {
  const points = coil.localGateStations.flat()
  const rear = Math.max(...points.map(p => p[0])) + stock
  return keep(Manifold.hull([
    ...shift(points, -rear, displaceV),
    ...shift(points, stock, displaceV)
  ]))
}

const firstSweep = wholeAxialSweep(from)
const secondSweep = wholeAxialSweep(toward)
const offCenter = wholeAxialSweep(from, stock)
const ceiling = ring(-stock,0)
const landing = ring(0,stock)
const clearances = coil => {
  const points = coil.localGateStations.flat()
  return [halfU - Math.max(...points.map(p => Math.abs(p[1]))),
    halfV - Math.max(...points.map(p => Math.abs(p[2])))]
}

const worldTransform = [
  ...closure.translationBasis.flatMap(axis => [...axis, 0]),
  ...closure.source.ceiling.a, 1
]
const closureInWorld = keep(keep(Manifold.union([ceiling,landing])).transform(worldTransform))
const firstInWorld = keep(firstSweep.transform(worldTransform))
const secondInWorld = keep(secondSweep.transform(worldTransform))
try {
  const finite = {
    first: [overlap(ceiling, firstSweep), overlap(landing, firstSweep)],
    second: [overlap(ceiling, secondSweep), overlap(landing, secondSweep)],
    sharedOccupiedIncidence: overlap(footA, footB),
    offsetFirst: [overlap(ceiling, offCenter), overlap(landing, offCenter)],
    adjoiningSections: overlap(ceiling, landing)
  }
  const namedStockOverlaps = Object.fromEntries(Object.entries(native.protectedStock).map(([name,bounds]) => {
    const support = prism(bounds)
    return [name, [closureInWorld,firstInWorld,secondInWorld].map(solid => overlap(solid,support))]
  }))
  const epsilon = 1e-9
  assert.ok(Object.values(namedStockOverlaps).flat().every(value => value < epsilon))
  assert.ok(finite.first.every(value => value < epsilon))
  assert.ok(finite.second.every(value => value < epsilon))
  assert.ok(finite.offsetFirst.every(value => value > epsilon))
  assert.ok(finite.sharedOccupiedIncidence > epsilon)
  assert.ok(finite.adjoiningSections < epsilon)
  assert.equal(closure.source.opening.mounted_entry, null)
  assert.equal(closure.source.ceiling.qualification.qualified, false)
  assert.equal(native.held.turn, null)

  const [, a, b] = native.seatBack.stock.corners
  const [c] = native.seatBack.stock.corners
  const diagonal = Math.hypot(...c.map((v,i) => v - b[i]))
  const seatBackWidth = Math.hypot(...c.map((v,i) => v - a[i]))
  assert.ok(diagonal < Math.SQRT2)
  console.log(JSON.stringify({
    executable: native.executable,
    scope: "Proposed local finite register on the native shared boundary. The two Footings retain their measured shared collision.",
    geometry: {
      originA: closure.source.ceiling.a,
      originB: closure.source.ceiling.b,
      entranceNormalA: closure.source.ceiling.normal,
      approachingNormalA: closure.source.opening.normal,
      orderedBasisA: closure.translationBasis,
      inside: [2*halfU, 2*halfV],
      outer: surround.map(v => 2*v),
      axialIntervals: [[-stock,0],[0,stock]],
      sharedBoundaryContactArea: 4*(surround[0]*surround[1]-halfU*halfV),
      firstClearance: clearances(from),
      secondClearance: clearances(toward),
      offsetControl: stock
    },
    finiteIntersections: finite,
    namedStockOverlaps,
    seatBack: {width: seatBackWidth, maxSurfaceChord: diagonal, flatSquareToCenter: Math.SQRT2},
    acquired: false
  }, null, 2))
} finally {
  for (const object of objects.reverse()) object.delete()
}
