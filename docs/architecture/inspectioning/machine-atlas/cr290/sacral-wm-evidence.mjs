import assert from 'node:assert/strict'
import { execFileSync } from 'node:child_process'
import { readFile, writeFile } from 'node:fs/promises'
import { resolve } from 'node:path'
import { pathToFileURL } from 'node:url'
import { makePlate } from './sacral-wm.js'

const [capture, checkout] = process.argv.slice(2)
assert(capture && checkout, 'Supply the native capture and the exact executable checkout.')
const read = async (filename) => JSON.parse(await readFile(filename, 'utf8'))
const native = await read(capture)
const closure = await read(new URL('cap-closure-evidence.json', import.meta.url))
assert.equal(execFileSync('git', ['rev-parse', 'HEAD'], {cwd: checkout, encoding: 'utf8'}).trim(), native.executable)
assert.equal(closure.executable, native.executable)

const modulePath = resolve(checkout, 'docs/architecture/inspectioning/one-working-machine/seventeenth-c-quarter.mjs')
const { composeSeventeenthCQuarter } = await import(pathToFileURL(modulePath))
const quarter = composeSeventeenthCQuarter()
const {A, B} = native.charts
const add = (a, b) => a.map((x, i) => x + b[i])
const minus = (a, b) => a.map((x, i) => x - b[i])
const norm = (p) => Math.hypot(...p)
const dot = (a, b) => a.reduce((total, x, i) => total + x * b[i], 0)
const near = (a, b) => assert(Math.abs(a - b) < 1e-10, `${a} differs from ${b}`)
const same = (a, b) => near(norm(minus(a, b)), 0)
const signed = ([x, y, z]) => [x + 3, z + 5.02, .4 - y]
const inverse = ([x, y, z]) => [x - 3, .4 - z, y - 5.02]
const signedVector = ([x, y, z]) => [x, z, -y]

const pan = native.seat.bounds
const front = [3, pan[1][1], pan[1][2]]
const rear = [3, pan[1][1], pan[0][2]]
const depth = front[2] - rear[2]
const crown = native.back.bounds.map((point, index) => [3, native.back.bounds[1][1], point[2]])
const midpoint = (a, b) => a.map((x, i) => (x + b[i]) / 2)
const contact = midpoint(native.archived.Lseat, native.archived.Rseat)
const halfHip = norm(minus(native.archived.Lhip, native.archived.Rhip)) / 2
const fountain = await read(resolve(checkout,
  'docs/architecture/inspectioning/one-working-machine/fountain-geometry-sources.json'))
const nearAperture = fountain.body.near
const seam = quarter.bars.whole
same(seam.from, A.seam[0])
same(seam.toward, A.seam[1])
same(quarter.registrations.twoCross.point, native.projectioning_cross)
same(quarter.registrations.threeSeam.point, seam.midpoint)
same(quarter.registrations.three.point, native.optics.structural_table)
near(depth, .70)
near(front[2] - A.points.p[2], .525)
near(A.points.p[2] - rear[2], .175)
near(halfHip, .175)
near(Math.abs(rear[2] + .75 * depth - A.points.p[2]), .35)
near(Math.abs(front[2] - .75 - A.points.p[2]), .225)
same(minus(A.points.p, A.points.s), [0, .10, -.175])
same(minus(B.points.p, B.points.s), [0, -.175, -.10])
same(minus(A.points.h, A.points.p), [0, .08, .085])
near(crown[0][1], A.points.here[1])
near(crown[0][1] - A.points.g[1], 1.75)
near(crown[0][1] - A.points.s[1], .75)
near(crown[0][1] - A.points.eye[1], .12)
near(B.points.here[2], -1.35)
for (const key of Object.keys(A.points)) {
  same(signed(A.points[key]), B.points[key])
  same(inverse(B.points[key]), A.points[key])
}
assert(norm(minus(signed(B.points.p), B.points.p)) > 3)
assert(norm(minus(A.points.h, A.points.p)) > .11)

const depthComparisons = [nearAperture, seam.midpoint].map((point) => {
  const delta = front[2] - point[2]
  return {point, delta, distance: Math.abs(delta), magnitudeMinusRequested: Math.abs(delta) - .75}
})
near(depthComparisons[0].delta, -.15)
near(depthComparisons[1].delta, -1.65)

const shift = minus(A.hip[2], A.hip[0])
const hipComponents = {
  inclinedV: dot(shift, native.here.v),
  inclinedN: dot(shift, native.here.normal),
  flatV: dot(shift, native.ground.v),
  flatN: dot(shift, native.ground.normal)
}
near(hipComponents.inclinedV, .052168564059)
near(hipComponents.inclinedN, .031181210702)
near(hipComponents.flatV, -.060776862183)
near(hipComponents.flatN, 0)
for (const profile of [A, B]) {
  const [rise, neutral, opposite] = profile.trials
  near(rise.relative_height, .042975731389)
  near(neutral.relative_height, 0)
  near(opposite.relative_height, -.042975731389)
  assert.equal(profile.unsupported_pitch, null)
  for (const trial of profile.trials) {
    trial.returned.forEach((point, i) => same(point, profile.hip[i]))
  }
}
const pitchedTwice = (point) => {
  const [x, y, z] = minus(point, A.points.p)
  return add(A.points.p, [x, z, -y])
}
assert(norm(minus(pitchedTwice(A.hip[0]), A.trials[0].out_reading.after[0])) > .07)
A.trials[0].out_reading.after.forEach((point, i) => same(signed(point), B.trials[0].out_reading.after[i]))

const [fixedSix, fixedTop] = native.post.map(signed)
const rivalSix = [[6, 2.02, -8], [6, 2.02, -2]]
const intervals = (here, there) => {
  const [a, b] = [...here].sort((p, q) => p - q)
  const [c, d] = [...there].sort((p, q) => p - q)
  const intersection = Math.min(b, d) - Math.max(a, c)
  return {
    here, there, directed: [here[1] - here[0], there[1] - there[0]],
    inverse: [[...here].reverse(), [...there].reverse()],
    overlap: Math.max(0, intersection), gap: Math.max(0, -intersection),
    occupied: b - a + d - c - Math.max(0, intersection),
    outer: Math.max(b, d) - Math.min(a, c)
  }
}
const twelve = [
  {title: 'Known opposing controls · B Z', ...intervals([fixedSix[2], fixedTop[2]], rivalSix.map((p) => p[2]))},
  {title: 'Prepared edge-to-edge', ...intervals([0, 6], [6, 12])},
  {title: 'Prepared one-unit GAP', ...intervals([0, 6], [7, 13])}
]
near(twelve[0].overlap, 3.6)
near(twelve[0].occupied, 8.4)
near(twelve[1].occupied, 12)
near(twelve[2].gap, 1)
assert.deepEqual(twelve[0].directed, [-6, 6])
assert.deepEqual(twelve[0].inverse.map(([a, b]) => b - a), [6, -6])

const capRows = closure.rows.filter((row) => row.isCAP)
assert.deepEqual(capRows.map((row) => [row.door, row.pocket]), [[5, 1], [5, 2], [6, 1], [6, 2]])
for (const row of capRows) {
  for (const trial of Object.values(row.operations)) {
    const step = minus(trial.finish, trial.start)
    same(step, trial.step)
    same(add(trial.finish, step.map((x) => -x)), trial.start)
    same(minus(signed(trial.finish), signed(trial.start)), signedVector(step))
    near(norm(step), trial.extent)
    assert(norm(minus(add(trial.finish, step), trial.start)) > .019)
    let current = trial.start
    for (let cycle = 0; cycle < 20; cycle++) {
      current = add(current, step)
      current = add(current, step.map((x) => -x))
    }
    same(current, trial.start)
  }
  const cleared = row.reaim.find((trial) => trial.key === 'inset')
  near(cleared.uv[1], .99875)
  assert(cleared.rear > 0)
  assert.equal(cleared.cap, null)
  assert(row.reaim.find((trial) => trial.key === 'center').cap)
  for (const point of [row.lookup[0], row.lookup.at(-1)]) {
    const [x, y, z] = point.original
    point.horizontal = Math.hypot(x - A.points.g[0], z - A.points.g[2])
    assert(x > 1 && x < 5 && z > -5 && z < -1)
    same([point.raised[0], y, -2.94 - point.raised[1]], point.original)
  }
}
assert.equal(native.closure.status, 'held')
near(closure.reserve, .01)
const capProjection = capRows[2].lookup[0]
assert.equal(capProjection.square.edge, true)
assert.equal(capProjection.readable.inside, false)

assert.equal(A.ring.revision, B.ring.revision)
assert.equal(A.ring.stations.length, 13)
assert.equal(A.ring.edges.length, 12)
assert.equal(new Set(A.ring.faces.map((face) => face.address)).size, 96)
assert.equal(A.ring.physical_join, null)
A.ring.stations.forEach((station, i) => {
  assert.equal(station.address[1], 20 + i)
  near(station.point[1], 3.6)
  near(station.azimuth - A.ring.stations[0].azimuth, 11.25 * i)
  same(inverse(B.ring.stations[i].point), station.point)
})
A.ring.faces.forEach((face, i) => {
  assert.equal(face.address, B.ring.faces[i].address)
  face.corners.forEach((point, j) => same(signed(point), B.ring.faces[i].corners[j]))
})
near(A.sector.fraction, 7 / 24)
assert.deepEqual(A.sector.rows.slice(1, 3).map(({station, sample, occurrence}) => [station, sample, occurrence]),
  [[25, 45, 'inscription-letter-8'], [26, 42, 'inscription-letter-8']])
near(A.sector.toe_separation, .022277571534)
for (const profile of [A, B]) {
  const {u13} = profile.caging
  assert.equal(u13.prepared_next.dense_sample, 72)
  near(u13.purchase, .5)
  near(u13.centerline_residual, 0)
  assert.equal(u13.letters_before, 12)
  assert.equal(u13.letters_after, 12)
  assert.equal(u13.mounted, null)
}

const charts = Object.fromEntries(Object.entries(native.charts).map(([name, profile]) => [name, {
  points: profile.points, hip: profile.hip, trials: profile.trials, seam: profile.seam,
  stations: profile.ring.stations, sector: profile.sector, u13: profile.caging.u13,
  n18: profile.caging.n18
}]))
const data = {
  executable: native.executable, charts,
  seat: {front, rear, depth, revision: native.seat.revision, contact, halfHip, proxyBack: native.archived.back,
    civicBack: native.civic_back, nearAperture, depthComparisons},
  passage: {cross: quarter.bars.nativeCross.paths[0], threeSeam: [seam.from, seam.toward],
    mainCrossing: native.crossing, structure: native.optics.structural_table, table: native.table,
    waistband: native.waist, bar: native.bar},
  cap: {crown, centerDistances: [...crown, midpoint(...crown)].map((p) => norm(minus(p, A.points.g))),
    rows: capRows.map(({door, pocket, operations, lookup, reaim}) => ({
      door, pocket, operations, near: lookup[0], rear: lookup.at(-1),
      inset: reaim.find((trial) => trial.key === 'inset')
    })),
    ninth: closure.ninth, capProjection, reserve: closure.reserve},
  hipComponents, valve: A.valve_order, twelve, pin: native.pin,
  ring: {revision: A.ring.revision, degrees: A.ring.interval_degrees, regions: A.ring.regions,
    half: A.ring.interval_degrees * 6, faces: A.ring.faces.length},
  historicalComparativeArcs: {towardHere: quarter.arcs.towardHere.endpoints,
    overAcross: quarter.arcs.overAcross.endpoints, physicalReceivingConnection: quarter.arcs.physicalReceivingConnection}
}
await writeFile(new URL('sacral-wm-evidence.json', import.meta.url), JSON.stringify(data, null, 2) + '\n')
await writeFile(new URL('plates/sacral-wm.svg', import.meta.url), makePlate(data) + '\n')
console.log('Signed native points, stock, CAP, hip, intervals, 96 faces and two letter references checked.')
