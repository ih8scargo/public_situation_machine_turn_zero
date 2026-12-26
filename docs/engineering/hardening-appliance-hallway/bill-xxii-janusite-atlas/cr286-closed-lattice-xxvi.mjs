import assert from "node:assert/strict"
import { readFileSync } from "node:fs"
import { poseFive, signedFive } from "../../../../assets/js/five-purchase-comparison.js"
import { rotation } from "../../../../assets/js/pinching-workshop.js"

const filed = path => JSON.parse(readFileSync(new URL("../../../../" + path, import.meta.url)))
const lawfulPath = "priv/grounding/twentieth/lawful-relationings.json"
const signedPath = "priv/grounding/twentieth/twentieth-c-relationings.json"
const stockPath = "docs/architecture/inspectioning/machine-atlas/source-world.json"
const lawful = filed(lawfulPath)
const signed = filed(signedPath)
const stock = filed(stockPath).stock
const here = lawful.squares.find(row => row.id === "constitutional:HERE")
const [u, v, n] = signed.here.basis
const sourceFour = here.boundary.slice(0, 4)
const origin = sourceFour[0]
const epsilon = 1e-12
const add = (a, b) => a.map((value, i) => value + b[i])
const sub = (a, b) => a.map((value, i) => value - b[i])
const scale = (a, factor) => a.map(value => value * factor)
const dot = (a, b) => a.reduce((sum, value, i) => sum + value * b[i], 0)
const cross = ([x, y, z], [a, b, c]) => [y * c - z * b, z * a - x * c, x * b - y * a]
const length = a => Math.hypot(...a)
const distance = (a, b) => length(sub(a, b))
const unit = a => scale(a, 1 / length(a))
const close = (a, b) => assert.ok(distance(a, b) < epsilon)
const near = (a, b) => assert.ok(Math.abs(a - b) < epsilon)
const ints = n => Array.from({ length: n }, (_, i) => i)
const source = { affine: lawful.chart }
const sign = (p, chart, vector = false) => signedFive(source, p, chart, vector)
const fromChart = (p, chart, vector = false) => {
  if (chart === "A") return p
  const offset = vector ? p : sub(p, lawful.chart.table)
  const canonical = lawful.chart.basis.map(axis => dot(offset, axis))
  return vector ? canonical : add(lawful.chart.native, canonical)
}
const intoBasis = (local, o = origin, basis = [u, v, n]) =>
  local.reduce((point, value, i) => add(point, scale(basis[i], value)), o)
const outOfBasis = (point, o, basis) => basis.map(axis => dot(sub(point, o), axis))
const flat = ([i, j]) => [i, j, 0]
const crease = [[0, 4, 0], [4, 0, 0]]
const axis = unit(sub(crease[1], crease[0]))
const fourAddresses = [[0, 0], [4, 0], [4, 4], [0, 4]]
assert.deepEqual([u, v, n], [here.u, here.v, here.normal])
close(cross(u, v), n)
for (const [index, address] of fourAddresses.entries()) {
  close(intoBasis(flat(address)), sourceFour[index])
}
assert.deepEqual(sourceFour[0], here.boundary[4])
assert.deepEqual(lawful.diagonal.path, [sourceFour[3], sourceFour[1]])

function bend(point, originalAddress, degrees) {
  if (!Number.isFinite(degrees) || Math.abs(degrees) > 90) {
    throw new RangeError("Detached comparison admits signed angles from -90 to +90 degrees")
  }
  // Membership belongs to the retained original address across fold and inverse.
  if (originalAddress[0] + originalAddress[1] <= 4 || degrees === 0) return point
  return rotation(crease[0], axis, degrees).point(point)
}

const vertices = ints(5).flatMap(j => ints(5).map(i => ({
  id: `v:${i}:${j}`, address: [i, j], membership: i + j === 4 ? "crease" : i + j < 4 ? "fixed" : "moving"
})))
const vertex = (i, j) => vertices[j * 5 + i]
const positions = (address, degrees, chart) => {
  const before = flat(address)
  const after = bend(before, address, degrees)
  const worldOrigin = sign(origin, chart)
  const basis = [u, v, n].map(a => sign(a, chart, true))
  const signedBefore = intoBasis(before, worldOrigin, basis)
  const signedAfter = intoBasis(after, worldOrigin, basis)
  const inverseAddress = outOfBasis(fromChart(signedAfter, chart), origin, [u, v, n])
  const returned = bend(inverseAddress, address, -degrees)
  return { before, after, signedBefore, signedAfter, returned }
}

const max = { worldEdge: 0, localEdge: 0, inverse: 0, independentSignedFold: 0, normal: 0, finite: 0 }
for (const chart of ["A", "B"]) {
  for (const degrees of [-90, -30, 0, 30, 90]) {
    const byId = Object.fromEntries(vertices.map(({ id, address }) => [id, positions(address, degrees, chart)]))
    const signedCrease = crease.map(point => sign(intoBasis(point), chart))
    const signedAxis = unit(sub(signedCrease[1], signedCrease[0]))
    const inChart = rotation(signedCrease[0], signedAxis, degrees)
    for (const { id, address, membership } of vertices) {
      const row = byId[id]
      const expected = membership === "moving" ? inChart.point(row.signedBefore) : row.signedBefore
      max.independentSignedFold = Math.max(max.independentSignedFold, distance(expected, row.signedAfter))
      max.inverse = Math.max(max.inverse, distance(row.before, row.returned))
      if (membership !== "moving" || degrees === 0) assert.deepEqual(row.after, row.before)
      const [i, j] = address
      for (const [p, q] of [[i + 1, j], [i, j + 1]]) {
        if (p > 4 || q > 4) continue
        const other = byId[vertex(p, q).id]
        max.localEdge = Math.max(max.localEdge, Math.abs(distance(row.after, other.after) - 1))
        max.worldEdge = Math.max(max.worldEdge, Math.abs(distance(row.signedAfter, other.signedAfter) - 1))
      }
    }
  }
}
for (const degrees of [-91, 91, NaN]) assert.throws(() => bend([4, 4, 0], [4, 4], degrees), RangeError)
assert.throws(() => sign(origin, "C"), RangeError)

const degrees = 30
const pointBook = Object.fromEntries(vertices.map(({ id, address }) => [id, positions(address, degrees, "A").after]))
const edges = new Map()
const edge = (from, toward, cell) => {
  const ends = [from, toward].sort()
  const id = `${ends[0]}/${ends[1]}`
  const row = edges.get(id) ?? { id, ends, cells: [] }
  row.cells.push(cell)
  edges.set(id, row)
  return { id, from, toward }
}

function normalFor(ids) {
  const [a, b, c] = ids.map(id => pointBook[id])
  return unit(cross(sub(b, a), sub(c, a)))
}

// Finite triangle containment after a forward ray-plane hit.
function finiteHit([a, b, c], from, ray) {
  const normal = unit(cross(sub(b, a), sub(c, a)))
  const approach = dot(normal, ray)
  if (Math.abs(approach) <= epsilon) return null
  const parameter = dot(normal, sub(a, from)) / approach
  if (parameter <= epsilon) return null
  const p = add(from, scale(ray, parameter))
  const edges = [[a, b], [b, c], [c, a]]
  return edges.every(([x, y]) => dot(normal, cross(sub(y, x), sub(p, x))) >= -epsilon)
    ? { point: p, parameter, front: approach < 0 }
    : null
}

const cells = ints(4).flatMap(j => ints(4).map(i => {
  const id = `cell:${i}:${j}`
  const boundary = [vertex(i, j), vertex(i + 1, j), vertex(i + 1, j + 1), vertex(i, j + 1)].map(p => p.id)
  const [ll, lr, ur, ul] = boundary
  const center = [i + 0.5, j + 0.5]
  const group = i + j < 3 ? "fixed" : i + j === 3 ? "split" : "moving"
  const polygons = group === "split" ? [[ll, lr, ul], [lr, ur, ul]] : [boundary]
  const polygonRead = polygons.map((ids, index) => {
    const normal = normalFor(ids)
    const moved = group === "moving" || index === 1
    const expected = moved ? rotation(crease[0], axis, degrees).vector([0, 0, 1]) : [0, 0, 1]
    max.normal = Math.max(max.normal, distance(expected, normal))
    const triangle = ids.slice(0, 3).map(key => pointBook[key])
    const centroid = scale(triangle.reduce(add), 1 / 3)
    const hit = finiteHit(triangle, add(centroid, normal), scale(normal, -1))
    assert.ok(hit.front)
    max.finite = Math.max(max.finite, distance(hit.point, centroid))
    assert.equal(finiteHit(triangle, add(centroid, normal), normal), null)
    assert.equal(finiteHit(triangle, add(centroid, normal), unit(sub(triangle[1], triangle[0]))), null)
    assert.equal(finiteHit(triangle, add(add(centroid, normal), [12, 0, 0]), scale(normal, -1)), null)
    const reverse = finiteHit([...triangle].reverse(), add(centroid, normal), scale(normal, -1))
    assert.equal(reverse.front, false)
    for (const chart of ["A", "B"]) {
      const chartPoint = point => sign(intoBasis(point), chart)
      const chartVector = vector => sign(intoBasis(vector, [0, 0, 0]), chart, true)
      const signedTriangle = triangle.map(chartPoint)
      const signedFront = chartVector(scale(normal, -1))
      const signedHit = finiteHit(signedTriangle, chartPoint(add(centroid, normal)), signedFront)
      assert.equal(signedHit.front, true)
      near(signedHit.parameter, hit.parameter)
      max.finite = Math.max(max.finite, distance(signedHit.point, chartPoint(centroid)))
    }
    const worldNormal = intoBasis(normal, [0, 0, 0])
    return { face: `${id}/${moved ? "moving" : "fixed"}`, boundary: [...ids, ids[0]], normal: { local: normal, A: worldNormal, B: sign(worldNormal, "B", true) } }
  })
  const seam = group === "split" ? {
    id: `B:${i}`, from: ul, toward: lr, faces: polygonRead.map(row => row.face),
    rule: "One hit under this crease interval, with both face incidences and no unit edge added. At an interval endpoint use the shared vertex identity."
  } : null
  if (seam) {
    const centerPoint = flat(center)
    const from = add(centerPoint, [0, 0, 1])
    const hits = polygons.map(ids => finiteHit(ids.map(key => pointBook[key]), from, [0, 0, -1]))
    assert.ok(hits.every(cut => cut.front))
    hits.forEach(cut => close(cut.point, centerPoint))
    assert.ok(distance(polygonRead[0].normal.local, polygonRead[1].normal.local) > 0.5)
    for (const chart of ["A", "B"]) {
      const chartPoint = point => sign(intoBasis(point), chart)
      const cuts = polygons.map(ids =>
        finiteHit(ids.map(key => chartPoint(pointBook[key])), chartPoint(from), sign(scale(n, -1), chart, true)))
      cuts.forEach(cut => {
        assert.ok(cut.front)
        close(cut.point, chartPoint(centerPoint))
      })
    }
  }
  const orderedEdges = boundary.map((begin, k) => edge(begin, boundary[(k + 1) % 4], id))
  const a = positions(center, degrees, "A")
  const b = positions(center, degrees, "B")
  for (const record of [a, b]) max.inverse = Math.max(max.inverse, distance(record.returned, record.before))
  return {
    id, row: j, column: i, station: center, frame: here.id, group, winding: "LL → LR → UR → UL",
    boundary: [...boundary, ll], edges: orderedEdges, faces: polygonRead, seam,
    center: { before: flat(center), after: a.after, A: a.signedAfter, B: b.signedAfter },
    address: { forward: center, inverseA: a.returned.slice(0, 2), inverseB: b.returned.slice(0, 2) }
  }
}))

assert.equal(vertices.filter(p => p.membership === "crease").length, 5)
assert.equal(vertices.filter(p => p.membership === "moving").length, 10)
assert.deepEqual(["fixed", "moving", "split"].map(group => cells.filter(c => c.group === group).length), [6, 6, 4])
assert.equal(new Set(cells.map(c => c.station.join(","))).size, 16)
assert.equal(edges.size, 40)
assert.equal([...edges.values()].filter(e => e.cells.length === 1).length, 16)
assert.equal([...edges.values()].filter(e => e.cells.length === 2).length, 24)
const [ll, lr, ur, ul] = fourAddresses.map(address => positions(address, degrees, "A").after)
const center = [2, 2, 0]
const rectangularFourth = sub(add(lr, ul), ll)
const fourthDeparture = sub(ur, rectangularFourth)
close(ur, [3.732050807568877, 3.732050807568877, Math.sqrt(2)])
near(distance(center, ll), Math.sqrt(8))
near(distance(ur, center), Math.sqrt(8))
for (const residual of Object.values(max)) assert.ok(residual < epsilon)

const bounds = stock["cb:monitor"].bounds
const faceZ = bounds[0][2]
const stockSpan = bounds[1][2] - faceZ
const glassSpan = stock["cb:glass"].bounds[1][2] - stock["cb:glass"].bounds[0][2]
near(stockSpan, 0.020)
near(glassSpan, 0.009)
const centered = ints(5).map(i => -1.020 + i / 100)
const faceOriginated = ints(5).map(i => faceZ + i / 100)
for (const [i, z] of faceOriginated.entries()) {
  near(z - centered[i], 0.010)
  near(sign([3, 2.4, z], "B")[1], 4.010 + i / 100)
}
near(faceOriginated[2], bounds[1][2])
const shift = [0, 0, 0.010]
close(sign(shift, "B", true), [0, 0.010, 0])
close(fromChart(sign(scale(shift, -1), "B", true), "B", true), scale(shift, -1))
const fixedPoint = [0, 0, 0]
const stockDirection = [0, 1, 0]
const foldedDirection = [0, Math.SQRT1_2, Math.SQRT1_2]
const tips = [0.01, 0.02].map(extent => {
  const unitExtent = extent / Math.sqrt(2)
  const before = scale(stockDirection, unitExtent)
  const after = scale(foldedDirection, unitExtent)
  const displacement = sub(after, before)
  const signed = sign(displacement, "B", true)
  close(fromChart(signed, "B", true), displacement)
  near(length(before), length(after))
  return { extent, componentScale: unitExtent, before, after, displacement: { A: displacement, B: signed }, separation: length(displacement) }
})
near(tips[1].displacement.A[2], shift[2])

const articulation = {
  center: fixedPoint, corners: [ll, lr, rectangularFourth, ul],
  basis: { normal: [0, 0, 1], u: [1, 0, 0], v: [0, 1, 0] },
  points: [{ point: fixedPoint }, { point: [0, 1, 0] }]
}
const held = poseFive(articulation, 35, -20, "ordered")
const reverse = poseFive(articulation, 35, -20, "reverse")
assert.deepEqual(held.points[0], fixedPoint)
assert.deepEqual(held.relativePivot, fixedPoint)
near(held.chord, 1)
assert.ok(held.gapFromOtherOrder > 0 && held.inverseResidual < epsilon && reverse.inverseResidual < epsilon)
const undoRelative = rotation(fixedPoint, held.relativeAxis, 20)
const undoCentral = rotation(fixedPoint, articulation.basis.normal, -35)
held.points.forEach((p, i) => close(undoCentral.point(undoRelative.point(p)), articulation.points[i].point))
const direction = (H, R) => {
  const delta = sub(R, H)
  const extent = length(delta)
  return extent <= epsilon ? { extent, refusal: "Coincidence leaves direction and roll unresolved" }
    : { delta, extent, direction: unit(delta), roll: null }
}
assert.equal(direction(fixedPoint, fixedPoint).direction, undefined)
const frameFrom = (direction, proposedNormal) => length(cross(direction, proposedNormal)) > epsilon
assert.equal(frameFrom([1, 0, 0], [1, 0, 0]), false)
const landing = [0, 1.25, 0]
const hR = direction(fixedPoint, held.points[1])
const byChart = Object.fromEntries(["A", "B"].map(chart => [chart, {
  H: sign(fixedPoint, chart), R: sign(held.points[1], chart),
  axis: sign(held.relativeAxis, chart, true), normal: sign(articulation.basis.normal, chart, true),
  offset: sign(hR.delta, chart, true)
}]))

const compositionPath = "docs/architecture/inspectioning/one-working-machine/composition.json"
const composition = filed(compositionPath)
const thing = id => composition.things.find(row => row.id === id)
const ground = lawful.squares.find(row => row.id === "grounded-HERE")
const supports = thing("table-supports")
const markers = supports.paths.map(path => path[0])
const table = thing("table")
const real = thing("rp-computer").paths.flat()
const pretend = thing("pp-computer").paths.flat()
const groundward = ground.boundary.slice(0, 4).map((point, index) => {
  const radial = sub(point, ground.center)
  const realLower = add([3, 0.12, -3], scale(radial, 0.20))
  const pretendLower = add([6, 0, -2], scale(radial, 0.75))
  assert.ok(real.some(candidate => distance(realLower, candidate) < epsilon))
  assert.ok(pretend.some(candidate => distance(pretendLower, candidate) < epsilon))
  const marker = add(supports.anchor, scale(unit(radial), 1.5))
  const match = markers.findIndex(candidate => distance(marker, candidate) < epsilon)
  assert.equal(match + 1, [2, 1, 4, 3][index])
  const inverse = fromChart(sign(marker, "B"), "B")
  return { ground: point, realLower, pretendLower, supportMarker: match + 1,
    marker: { filed: markers[match], calculated: marker, reciprocal: sign(marker, "B") },
    residual: Math.max(distance(inverse, marker), distance(marker, markers[match])) }
})
assert.equal(new Set(groundward.map(row => row.supportMarker)).size, 4)
near(table.anchor[1] - supports.anchor[1], 0.04)

const record = {
  standing: "Detached constitutional:HERE PRETEND geometry, public filed inputs",
  source: { executable: "12d1792574e6f1b92dbde1c5b0dee2c713b4da48", frame: here.id, address: lawfulPath + "#/squares/1", signedBasis: signedPath + "#/here/basis", origin, basis: [u, v, n], orderedFour: sourceFour, exactReturn: sourceFour },
  comparison: { degrees, comparedAngles: [-90, -30, 0, 30, 90], allowedDegrees: [-90, 90], epsilon, max },
  crease: { direction: crease, vertices: vertices.filter(row => row.membership === "crease").map(row => row.id).reverse(), unitEdgesAdded: 0 },
  bendingableA: { before: [ll, center, rectangularFourth], after: [ll, center, ur], rectangularFourth, fourthDeparture, signedBDeparture: sign(intoBasis(fourthDeparture, [0, 0, 0]), "B", true) },
  section: { source: stockPath, centered, faceOriginated, knownStock: { monitor: stockSpan, glass: glassSpan }, jointA: faceOriginated[2], jointB: sign([3, 2.4, faceOriginated[2]], "B")[1], shift: { A: shift, B: sign(shift, "B", true) }, tips },
  groundward: { source: compositionPath, tableRadius: 1.5, levels: [supports.anchor[1], 3, table.anchor[1]], importedMount: null, relation: groundward },
  articulation: { byChart, ordered: hR, comparisonOrderGap: held.gapFromOtherOrder, inverse: held.inverseResidual, fixedLength: direction(fixedPoint, scale(unit(landing), 1)), followingLanding: direction(fixedPoint, landing) },
  vertices: vertices.map(row => {
    const a = positions(row.address, degrees, "A")
    const b = positions(row.address, degrees, "B")
    return { ...row, local: a.after, A: a.signedAfter, B: b.signedAfter }
  }),
  edges: [...edges.values()],
  cells
}
process.stdout.write(JSON.stringify(record, null, 2) + "\n")
