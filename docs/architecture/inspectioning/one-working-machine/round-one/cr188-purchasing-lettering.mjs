import assert from 'node:assert/strict'
import {readFileSync} from 'node:fs'
import {join, resolve} from 'node:path'
import {pathToFileURL} from 'node:url'

const [, , nativePath, checkout] = process.argv
const read = JSON.parse(readFileSync(nativePath, 'utf8'))
const installation = await import(pathToFileURL(join(resolve(checkout), 'assets/js/workshop/inspection.js')))
const {letterBodies} = installation
const subtract = (a, b) => a.map((x, i) => x - b[i])
const add = (a, b) => a.map((x, i) => x + b[i])
const scale = (a, s) => a.map(x => x * s)
const dot = (a, b) => a.reduce((sum, x, i) => sum + x * b[i], 0)
const norm = a => Math.hypot(...a)
const error = (a,b) => norm(subtract(a,b))
const center = points => points[0].map((_, i) => {
  const coords = points.map(p => p[i])
  return (Math.min(...coords) + Math.max(...coords)) / 2
})
const unique = points => [...new Map(points.map(p => [p.map(n => n.toFixed(12)).join(','),p])).values()]
const ranges = points => points[0].map((_, i) => {
  const coords = points.map(p => p[i])
  return Math.max(...coords) - Math.min(...coords)
})

const frame = read.rest_bar_frame
const local = ([u,v,w]) => frame.axes.reduce(
  (point, axis, i) => add(point, scale(axis, [u,v,w][i])), frame.origin
)
const native = ({native, table, basis}) => ({
  toB(point) {
    const delta = subtract(point, native)
    return basis.reduce((sum, axis, i) => add(sum, scale(axis,delta[i])), table)
  },
  fromB(point) {
    const delta = subtract(point, table)
    return add(native, basis.map(axis => dot(axis,delta)))
  },
  vectorB(vector) {
    return basis.reduce((sum, axis, i) => add(sum, scale(axis,vector[i])), [0,0,0])
  },
})
const transport = native(read.chart_transport)
const exactB = read.native_working_bar_controls.find(row => row.chart === 'B' && row.station === 0)
const exactA = read.native_working_bar_controls.find(row => row.chart === 'A' && row.station === 0)
assert.ok(error(transport.toB(exactA.toward), exactB.toward) < 1e-10)

const materials = read.materials
const sourceM = materials.M
const sourceR = materials.R
const firstM = sourceM.segments[0][0]
const firstR = sourceR.segments[0][0]
const axesM = p => [p[0]-firstM[0],firstM[2]-p[2],p[1]-firstM[1]]
const axesR = p => subtract(p, firstR)
const middleM = sourceM.segments.slice(1,3).map(seg => seg.map(axesM))
assert.ok(error(middleM[0][1], middleM[1][0]) < 1e-10)
assert.ok(middleM[0][1][1] < middleM[0][0][1] && middleM[0][1][1] < middleM[1][1][1])
const mCenterline = sourceM.segments.map(seg => seg.map(axesM))
const mCenter = center(mCenterline.flat())
const outlines = {
  W: {
    family: 'PRETEND ordered centerline candidate',
    derivation: 'The M centerline rotated by pi in its comparison plane, about its bounding-box midpoint',
    source: sourceM.source_id,
    orderedSegments: mCenterline.map(seg => seg.map(([u,v,w]) => [2*mCenter[0]-u,2*mCenter[1]-v,w])),
  },
  V: {
    family: 'PRETEND ordered centerline candidate',
    derivation: 'The two original centerline segments through the middle valley of the native M',
    source: sourceM.source_id,
    orderedSegments: middleM,
  },
}

const picks = {}
for (const label of ['C','I','T','M']) {
  const station = read.historical_display_stations.find(s => s.letter === label)
  const faces = letterBodies({steeling:{stations:[station]}})
  assert.ok(faces.length > 0 && faces.every(face => face.station === station.index))
  const vertices = unique(faces.flatMap(face => face.points)).map(p => subtract(p, station.point))
  picks[label] = {
    family: 'Native Steeling display pixels',
    source: station.id,
    immutableStation: station.point,
    orderedBoundary: faces.flatMap(face => face.boundary).map(edge => edge.map(p => subtract(p, station.point))),
    localVertices: vertices,
    frontCells: faces.filter(face => face.front).length,
  }
}
function materialGeometry(part, normalize) {
  return {
    family: 'Native CoBuilding strap study',
    source: part.source_id,
    sourceAddress: part.source_address,
    sourceHash: part.source_hash,
    orderedSegments: part.segments.map(seg => seg.map(normalize)),
    localVertices: part.vertices.map(normalize),
    sourceFaces: part.source_faces,
  }
}

const letters = {
  C:picks.C, I:picks.I, T:picks.T,
  M:materialGeometry(sourceM,axesM), W:outlines.W, V:outlines.V, R:materialGeometry(sourceR,axesR),
  M_display:picks.M,
}

const rooms = read.source_bearings.rooms
const [barU,barV,barN] = frame.axes
function compare(vertices) {
  const midpoint = center(vertices)
  const placed = vertices.map(p => local(subtract(p,midpoint)))
  const across = placed.map(transport.toB)
  const returned = across.map(transport.fromB)
  const inverseResidual = Math.max(...placed.map((p,i) => error(p,returned[i])))
  const transportResidual = Math.max(...placed.map((p,i) =>
    Math.max(...placed.map((q,j) => Math.abs(error(p,q)-error(across[i],across[j]))))
  ))
  assert.ok(inverseResidual < 1e-10 && transportResidual < 1e-10)

  const rays = rooms.map(room => {
    const offsetDegrees = room.survey_bearing_degrees - rooms[0].survey_bearing_degrees
    const radians = offsetDegrees*Math.PI/180
    const rightA = add(scale(barU,Math.cos(radians)),scale(barN,-Math.sin(radians)))
    const rightB = transport.vectorB(rightA)
    const upB = transport.vectorB(barV)
    const projectedA = placed.map(p => {
      const d = subtract(p,frame.origin)
      return [dot(d,rightA),dot(d,barV)]
    })
    const projectedB = across.map(p => {
      const d = subtract(p,transport.toB(frame.origin))
      return [dot(d,rightB),dot(d,upB)]
    })
    assert.ok(projectedA.every((p,i) => error(p,projectedB[i]) < 1e-10))
    return {room:room.rooming,relativeSurveyDegrees:offsetDegrees,extent:ranges(projectedA)}
  })
  return {localExtent:ranges(vertices), inverseResidual, transportResidual, projected:rays}
}

const noLetter = exactA.curve
const variants = Object.fromEntries(Object.entries(letters).map(([name, shape]) => {
  const before = JSON.stringify(shape)
  const answer = compare(shape.localVertices ?? unique(shape.orderedSegments.flat()))
  assert.equal(JSON.stringify(shape),before)
  return [name,{...shape,...answer,
    measuredMaterialDeformation:null,
  }]
}))
const glyphOperations = {
  scope: 'Read-only source comparison in the Bar transverse / TWO-to-sacral candidate frame; no ordinary Letter consumer on this build',
  planeView: 'Orthographic, measured at the eight existing survey angle differences relative to ROOMING/01; candidate front is a comparison convention',
  rigidTransport: 'Exact A to B point and vector transform and B to A inverse; same source geometry returns',
  variants,
  noLetterControl: noLetter,
}
console.log(JSON.stringify({...read, glyphOperations}, null, 2))
