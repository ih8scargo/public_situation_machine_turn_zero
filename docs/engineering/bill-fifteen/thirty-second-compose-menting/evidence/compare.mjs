import assert from "node:assert/strict"
import {readFileSync} from "node:fs"
import {resolve} from "node:path"
import {pathToFileURL} from "node:url"

const root = process.argv[2]
if (!root) throw new Error("Pass the exact compiled NINTH checkout path.")
const {default: load} = await import(pathToFileURL(resolve(root, "assets/manifold-service/node_modules/manifold-3d/manifold.js")))
const api = await load()
api.setup()
const {Manifold} = api
const d = JSON.parse(readFileSync(new URL("./native.json", import.meta.url)))
const plus = (a, b) => a.map((x, i) => x + b[i])
const minus = (a, b) => a.map((x, i) => x - b[i])
const mul = (a, s) => a.map(x => x * s)
const dot = (a, b) => a.reduce((s, x, i) => s + x * b[i], 0)
const pointIn = (p, center, basis) => basis.map(axis => dot(minus(p, center), axis))
const world = (p, center, basis) => basis.reduce((v, axis, i) => plus(v, mul(axis, p[i])), center)
const bounds = points => [
  points[0].map((_, i) => Math.min(...points.map(point => point[i]))),
  points[0].map((_, i) => Math.max(...points.map(point => point[i])))
]
const eps = 1e-9
const stock = d.world.stock
const objects = []
function keep(shape) {
  objects.push(shape)
  assert.equal(shape.status(), "NoError")
  return shape
}
function box([lo, hi]) {
  return keep(keep(Manifold.cube(minus(hi, lo))).translate(lo))
}

const cube = d.proposedTWO
const [u, v, n] = cube.basis
const cubeFrame = [u, v, n]
const earth = d.bodyCases[0]
const a = earth.proposedONE
const center = cube.centerOfFront
const stage = d.preparedT.proposal.plane

function transport(p) {
  return world(pointIn(p, center, cubeFrame), stage.center, stage.basis)
}
function restore(p) {
  return world(pointIn(p, stage.center, stage.basis), center, cubeFrame)
}
const marker = d.historicalMarker
const faceSets = []
for (let i = 0; i < marker.faces.length; i += 6) faceSets.push(bounds(marker.faces.slice(i, i + 6).flat()))
const original = bounds(faceSets.flat())
const localBlocks = faceSets.map(pair => pair.map(p => minus(p, original[0])))
const tFrontWorld = localBlocks.map(([lo, hi]) => [
  [lo[0], lo[1], 0], [hi[0], lo[1], 0], [hi[0], hi[1], 0], [lo[0], hi[1], 0]
].map(([x, y, z]) => world([x - 1, y - 1, z], center, cubeFrame)))
const tStageWorld = tFrontWorld.map(face => face.map(transport))
const markerResidual = Math.max(...tFrontWorld.flat().map(p => Math.hypot(...minus(p, restore(transport(p))))))

function faceHit(origin, direction, target, basis, half) {
  const denom = dot(basis[2], direction)
  if (Math.abs(denom) < eps) return null
  const parameter = dot(basis[2], minus(target, origin)) / denom
  const point = plus(origin, mul(direction, parameter))
  const local = pointIn(point, target, basis)
  return {parameter, point, local, signed: denom,
    eligible: parameter > eps && Math.abs(local[0]) < half[0] && Math.abs(local[1]) < half[1]}
}
const aimed = d.preparedT.twoArrows.head.prospectivePinning.rays.eye
const opticalChain = {
  centeredNativeEyeAtTWO: faceHit(earth.body.eye.origin, earth.body.eye.direction, center, cubeFrame, [1, 1]),
  aimedEyeAtONE: faceHit(aimed.origin, aimed.direction, d.bodyCases[1].proposedONE.center, d.bodyCases[1].proposedONE.basis, [.5, .5]),
  aimedEyeAtTWO: faceHit(aimed.origin, aimed.direction, center, cubeFrame, [1, 1])
}
const working = d.workingSeam
const seam = mul(plus(...working), .5)
const seamZ = seam[2]
const [modelLow, modelHigh] = bounds(localBlocks.flat())
const localCenter = mul(plus(modelLow, modelHigh), .5)
const dz = (modelHigh[2] - modelLow[2]) / 2
const positions = [
  ["HERE", -0.33], ["first incidence", -dz], ["partial passage", -dz / 2],
  ["through the section", 0], ["trailing boundary", dz],
  ["OVER ACROSS", 0.33], ["withdraw through", 0], ["exact Return", -0.33]
]

function posed(letterCenter) {
  return localBlocks.map(block => block.map(p => plus(minus(p, localCenter), letterCenter)))
}
function stockVolumes(solid, solids) {
  return Object.fromEntries(Object.entries(solids).map(([id, other]) =>
    [id, keep(solid.intersect(other)).volume()]))
}
try {
  const solids = Object.fromEntries(["cb:seat", "cb:seat-back", "cb:monitor", "cb:glass", "cb:square-axle"]
    .map(name => [name, box(stock[name].bounds)]))
  for (const section of [...d.ninth.supports, d.ninth.plate]) solids[`ninth:${section.id}`] = box(section.bounds)
  const closedTWO = keep(box([[-1, -1, -2], [1, 1, 0]]).transform([
    ...u, 0, ...v, 0, ...n, 0, ...center, 1
  ]))
  const marked = center => keep(Manifold.union(posed(center).map(box)))
  const samples = positions.map(([phase, travel]) => {
    const letterCenter = plus(seam, [0, 0, travel])
    const placed = posed(letterCenter)
    const [low, high] = bounds(placed.flat())
    const distances = [low[2] - seamZ, high[2] - seamZ]
    const section = distances[0] < -eps && distances[1] > eps
    const endpoints = [[letterCenter[0], letterCenter[1], low[2]], [letterCenter[0], letterCenter[1], high[2]]]
    const incidence = section || distances.some(value => Math.abs(value) <= eps) ?
      {point: [letterCenter[0], letterCenter[1], seamZ],
        parameters: [-distances[0] / (high[2] - low[2]), distances[1] / (high[2] - low[2])]} : null
    return {phase, travel, letterCenter, placed, distances, endpoints, incidence,
      sourceDirection: minus(endpoints[1], endpoints[0]),
      reciprocalDirection: minus(endpoints[0], endpoints[1]),
      centerComparisonOrder: travel < -eps ? ["FOUR", "THREE"] : travel > eps ? ["THREE", "FOUR"] : null,
      wholeSideOrder: distances[1] < -eps ? ["FOUR", "THREE"] : distances[0] > eps ? ["THREE", "FOUR"] : null,
      holdings: {material: null, receipt: null, turn: 0}}
  })
  const sweepBounds = bounds([...posed(plus(seam, [0, 0, -0.33])).flat(), ...posed(plus(seam, [0, 0, 0.33])).flat()])
  const protectedClearance = stockVolumes(box(sweepBounds), solids)
  const stoppedControl = stockVolumes(marked([seam[0], 2.4, seamZ]), solids)
  const volumeOverlaps = stockVolumes(closedTWO, solids)
  assert.ok(Math.abs(closedTWO.volume() - 8) < eps)
  assert.ok(markerResidual < eps)
  assert.equal(d.preparedT.turn, null)
  assert.equal(d.preparedT.material, null)
  assert.deepEqual(samples[0].placed, samples.at(-1).placed)
  assert.ok(Object.values(protectedClearance).every(volume => Math.abs(volume) < eps))
  assert.ok(stoppedControl["cb:monitor"] > eps && stoppedControl["cb:glass"] > eps)
  assert.ok(volumeOverlaps["cb:monitor"] > eps, "Positive office/stock overlap is the retained obstruction.")
  assert.equal(opticalChain.centeredNativeEyeAtTWO.eligible, false)
  assert.equal(opticalChain.aimedEyeAtTWO.eligible, true)
  assert.equal(opticalChain.aimedEyeAtONE.eligible, false)
  assert.equal(samples[1].wholeSideOrder, null)
  assert.equal(samples[2].wholeSideOrder, null)
  assert.deepEqual(samples[5].wholeSideOrder, ["THREE", "FOUR"])
  console.log(JSON.stringify({
    opticalChain, cube: {volume: closedTWO.volume(), stockOverlaps: volumeOverlaps},
    crossing: {role: "detached rigid marker translation", source: marker.id, seam, sweepBounds,
      protectedClearance, stoppedControl, phases: samples},
    placement: {reference: tFrontWorld, prepared: tStageWorld, nativeFrom: cube.lowerLeftXT,
      preparedFrom: transport(cube.lowerLeftXT), markerResidual}
  }, null, 2))
} finally {
  for (const object of objects.reverse()) object.delete()
}
