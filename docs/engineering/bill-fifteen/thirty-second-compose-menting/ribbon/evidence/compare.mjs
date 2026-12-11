import assert from "node:assert/strict"
import {readFileSync} from "node:fs"
import {resolve} from "node:path"
import {pathToFileURL} from "node:url"

const root = process.argv[2]
if (!root) throw new Error("Pass the compiled NINTH checkout.")
const loadFrom = path => import(pathToFileURL(resolve(root, path)))
const {default: load} = await loadFrom("assets/manifold-service/node_modules/manifold-3d/manifold.js")
const {finiteBridge} = await loadFrom("docs/architecture/inspectioning/one-working-machine/seventeenth-f-geometry.mjs")
const manifold = await load()
manifold.setup()
const {Manifold, CrossSection} = manifold

const read = name => JSON.parse(readFileSync(new URL(name, import.meta.url)))
const d = read("./native.json")
const inaugural = read("../../evidence/native.json")
const preceding = read("../../evidence/comparisons.json")
const eps = 1e-9
const add = (a, b) => a.map((value, i) => value + b[i])
const sub = (a, b) => a.map((value, i) => value - b[i])
const scale = (p, n) => p.map(value => value * n)
const dot = (a, b) => a.reduce((sum, value, i) => sum + value * b[i], 0)
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]]
const length = p => Math.hypot(...p)
const unit = p => scale(p, 1 / length(p))
const y = [0, 1, 0]
const world = (coordinates, origin, basis) => basis.reduce((p, axis, i) => add(p, scale(axis, coordinates[i])), origin)
const local = (p, origin, basis) => basis.map(axis => dot(sub(p, origin), axis))
const limits = points => [0, 1, 2].map(i => [Math.min(...points.map(p => p[i])), Math.max(...points.map(p => p[i]))])
const corners = [[-1,-1], [1,-1], [1,1], [-1,1]]
const aToB = ([x, y, z]) => [x + 3, z + 5.02, .4 - y]
const bToA = ([x, y, z]) => [x - 3, .4 - z, y - 5.02]
const stops = []
const keep = shape => {
  if (shape instanceof Manifold) assert.equal(shape.status(), "NoError")
  stops.push(shape)
  return shape
}
const volume = solid => solid.volume()
const box = ([lo, hi]) => keep(keep(Manifold.cube(sub(hi, lo))).translate(lo))
const hull = points => keep(Manifold.hull(points))
const join = solids => keep(Manifold.union(solids))
const segments = stations => stations.slice(1).map((s, i) => [...stations[i], ...s])
const overlaps = (solid, stock) => Object.fromEntries(Object.entries(stock).map(([name, body]) =>
  [name, volume(keep(solid.intersect(body)))]))

function sections(path, width, thickness, initialAcross) {
  let previous = initialAcross
  return path.map((center, index) => {
    const tangent = unit(sub(path[Math.min(path.length - 1, index + 1)], path[Math.max(0, index - 1)]))
    const across = unit(sub(previous, scale(tangent, dot(previous, tangent))))
    const normal = unit(cross(tangent, across))
    previous = across
    return corners.map(([u, v]) => add(center, add(scale(across, u * width / 2), scale(normal, v * thickness / 2))))
  })
}

function chain(path) {
  let developed = 0
  return path.map((point, index) => {
    if (index) developed += length(sub(point, path[index - 1]))
    return {index, point, developed}
  })
}

function prefix(path, extent) {
  const spans = chain(path)
  const end = spans.findIndex(station => station.developed >= extent)
  assert.ok(end > 0)
  const {point, developed} = spans[end - 1]
  const to = spans[end]
  const fraction = (extent - developed) / (to.developed - developed)
  return [...path.slice(0, end), add(point, scale(sub(to.point, point), fraction))]
}

function pose(groups, shift) {
  return groups.map(group => group.map(point => add(point, shift)))
}

const legacy = finiteBridge()
const refusalLegacy = finiteBridge(2, {width: .17, thickness: .02})
const width = d.carrier.width
const thickness = legacy.profile.thickness
const road = d.road.path
const nativeAcross = d.carrier.native.from.basis[1]
const nativePreparedPrefix = prefix(road, d.road.interval[1])
const rawCoupon = road.slice(0, 3)
const couponBasis = d.carrier.native.from.basis
const detachedBasis = [[0,0,1], [1,0,0], [0,1,0]]
const isolatedCoupon = p => world(local(p, road[0], couponBasis), [3,1.1,-1], detachedBasis)
const restoreCoupon = p => world(local(p, [3,1.1,-1], detachedBasis), road[0], couponBasis)
const coupon = rawCoupon.map(isolatedCoupon)
const couponSections = sections(coupon, width, thickness, detachedBasis[1])
const terminal = coupon.at(-1)
const topCenter = scale(add(couponSections.at(-1)[2], couponSections.at(-1)[3]), .5)
const distalTangent = unit(sub(terminal, coupon.at(-2)))
const distalAcross = unit(sub(couponSections.at(-1)[1],couponSections.at(-1)[0]))
const distalNormal = unit(cross(distalTangent,distalAcross))
const markerBasis = [distalAcross,distalNormal,distalTangent]
const marker = inaugural.historicalMarker
const markerRange = limits(marker.faces.flat())
const markerBounds = markerRange.map(([minimum]) => minimum)
const dims = markerRange.map(([minimum,maximum]) => maximum - minimum)
const tGroups = []
const bottomBlocks = []
for (let start = 0; start < marker.faces.length; start += 6) {
  const points = marker.faces.slice(start, start + 6).flat()
  const block = limits(points)
  if (Math.abs(block[1][0] - markerBounds[1]) < eps) bottomBlocks.push(block)
  tGroups.push(points.map(point => world(sub(sub(point,markerBounds),[dims[0]/2,0,dims[2]]),topCenter,markerBasis)))
}
const markerContactArea = bottomBlocks.reduce((area,block) => area +
  (block[0][1]-block[0][0])*(block[2][1]-block[2][0]),0)
const footZone = couponSections.at(-1).map(point => sub(point,scale(distalTangent,dims[2])))
const splitSections = [...couponSections.slice(0,-1), footZone, couponSections.at(-1)]
const ribbonGroups = segments(splitSections)
const combined = [...ribbonGroups, ...tGroups]

const extent = limits(combined.flat()).at(-1).map(z => z + 1)
const touch = -extent[1]
const trail = -extent[0]
const through = (touch + trail) / 2
const positions = [
  ["HERE", touch - .12], ["first incidence", touch], ["partial passage", (touch + through) / 2],
  ["through", through], ["trailing contact", trail], ["OVER ACROSS", trail + .12],
  ["withdraw", through], ["exact Return", touch - .12]
]
const stock = Object.fromEntries(Object.entries(inaugural.world.stock).map(([name, s]) => [name, box(s.bounds)]))
for (const s of [...inaugural.ninth.supports, inaugural.ninth.plate]) stock[`ninth:${s.id}`] = box(s.bounds)
const prospective = inaugural.proposedTWO
const [u, v, n] = prospective.basis
const cube = keep(box([[-1,-1,-2],[1,1,0]]).transform([
  ...u, 0, ...v, 0, ...n, 0, ...prospective.centerOfFront, 1
]))
const oneCenter = inaugural.bodyCases[0].proposedONE.center
const sectionAt = (a, b, seam) => {
  const localDepth = [a[2] - seam, b[2] - seam]
  const change = localDepth[1] - localDepth[0]
  if (Math.abs(change) < eps) return null
  const t = -localDepth[0] / change
  if (t < -eps || t > 1 + eps) return null
  return {point: add(a, scale(sub(b, a), t)), forward: t, reciprocal: 1 - t}
}

const issue = d.issue
const rim = issue.opening.slice(0,4)
const apertureU = unit(sub(rim[1], rim[0]))
const apertureV = unit(sub(rim[3], rim[0]))
const apertureNormal = unit(cross(apertureU, apertureV))
const spanU = length(sub(rim[1], rim[0]))
const spanV = length(sub(rim[3], rim[0]))
const [axis, across, normal] = issue.proposedVoiceTransform.receiver.basis
const incidenceProfile = corners.map(([u, v]) => {
  const point = add(issue.openingCenter, add(scale(across,u*width/2),scale(normal,v*thickness/2)))
  const t = -dot(sub(point, rim[0]), apertureNormal) / dot(axis, apertureNormal)
  const hit = add(point, scale(axis,t))
  const [x,y] = local(hit, rim[0], [apertureU, apertureV])
  return {point, hit, t, margin: [Math.min(x,spanU-x),Math.min(y,spanV-y)]}
})
const phase = positions.map(([name,value]) => {
  const moved = pose(combined, [0,0,value])
  const side = limits(moved.flat()).at(-1).map(z => z + 1)
  const path = coupon.map(point => add(point, [0,0,value]))
  return {name, translation: value, limits: side,
    order: side[1] < -eps ? ["FOUR","THREE"] : side[0] > eps ? ["THREE","FOUR"] : null,
    path, centerIncidences: path.slice(1).map((end,i) => sectionAt(path[i],end,-1)).filter(Boolean),
    forward: path.slice(1).map((end,i) => sub(end,path[i])),
    reverse: path.slice(1).map((end,i) => sub(path[i],end)).reverse()}
})

try {
  const actualRoadComparison = join(segments(sections(road,width,thickness,nativeAcross)).map(hull))
  const nativeAtONE = keep(actualRoadComparison.slice(oneCenter[2]))
  const oneFace = keep(keep(CrossSection.square([1,1], true)).translate(oneCenter.slice(0,2)))
  const finiteInsideONE = keep(nativeAtONE.intersect(oneFace)).area()
  const legacyComparison = join(segments(legacy.sections.map(ring => ring.slice(0,4))).map(hull))
  const low = [0,0,positions[0][1]]
  const high = [0,0,positions[5][1]]
  const swept = join(combined.map(points => hull([...points.map(p => add(p, low)), ...points.map(p => add(p, high))])))
  const refused = join(pose(combined, [0,1.3,through]).map(hull))
  const crossRibbon = join(pose(ribbonGroups, [0,1.3,through]).map(hull))
  const crossT = join(pose(tGroups, [0,1.3,through]).map(hull))
  const cubeStock = overlaps(cube, stock)
  const sweepStock = overlaps(swept, stock)
  const raisedStock = overlaps(refused, stock)
  const roadStock = overlaps(actualRoadComparison, stock)
  const legacyStock = overlaps(legacyComparison, stock)
  const rootChord = [issue.voiceTerminus, issue.openingCenter]
  const rootComparison = join(segments(sections(rootChord,width,thickness,apertureU)).map(hull))
  const mountedDirect = overlaps(rootComparison, stock)
  const joinedAtTerminal = volume(keep(join(ribbonGroups.map(hull)).intersect(join(tGroups.map(hull)))))
  const measuredSweep = [...pose(combined,low).flat(), ...pose(combined,high).flat()]
  const inverseResidual = Math.max(...measuredSweep.map(point => length(sub(point,bToA(aToB(point))))))
  const couponInverse = Math.max(...rawCoupon.map((point,index) => length(sub(point,restoreCoupon(coupon[index])))))
  const output = {
    availableTWO: {dimensions: [2,2,2], worldRegistration: prospective,
      occupiedComparatorVolume: volume(cube), occupiedComparatorOverlaps: cubeStock},
    profile: {sourceWidth: width, mountedThickness: d.carrier.thickness,
      borrowedComparisonThickness: thickness, historicalBridge: legacy.profile,
      refusedHistoricalWidth: refusalLegacy.profile.width},
    issuingTrial: {rootChord, rootComparisonStock: mountedDirect,
      opening: {span: [spanU,spanV], origin: rim[0], basis: [apertureU,apertureV,apertureNormal]},
      placedTrialProfile: incidenceProfile, exactMount: issue.bodilyOrigin.exactOrigin},
    atComparedONE: {z: oneCenter[2], actualArea: nativeAtONE.area(), boundsXY: nativeAtONE.bounds(),
      insideArea: finiteInsideONE, outsideArea: nativeAtONE.area()-finiteInsideONE,
      centerlineHits: road.slice(1).map((end,i) => sectionAt(road[i],end,oneCenter[2])).filter(Boolean)},
    roadComparison: {chart: "World A native prepared Road; finite profile comparison",
      stations: chain(road), stock: roadStock, volume: volume(actualRoadComparison),
      inAvailableTWO: volume(keep(actualRoadComparison.intersect(cube))),
      axialZ: road.at(-1)[2]-road[0][2], projectedXZChord: Math.hypot(...[0,2].map(i => road.at(-1)[i]-road[0][i])),
      chord: d.road.chord, developed: d.road.developed},
    historicBridge: {stations: chain(legacy.stages), sections: legacy.sections,
      originalDeveloped: legacy.bridgeFirst.ancestorLength, doorMargins: legacy.door.clearance,
      widthRefusal: refusalLegacy.door.clearance, originalSupports: legacy.supports,
      currentStockCrossCheck: legacyStock, installed: legacy.mount.installed},
    distal: {source: marker.id, originalLowerLeft: prospective.lowerLeftXT,
      preparedLowerLeft: preceding.placement.preparedFrom, couponTerminal: terminal, seatContactCandidate: topCenter,
      shapeBounds: dims, supportOverlap: joinedAtTerminal,
      supportFootprintArea: markerContactArea, markerBasis, facesAtZero: tGroups},
    coupon: {origin: coupon[0], nativeSource: chain(rawCoupon), axis: detachedBasis, detachedPath: chain(coupon),
      sections: splitSections, phases: phase, inverseResidual, couponInverse,
      sourceJointDegrees: Math.atan2(length(cross(sub(coupon[1],coupon[0]),sub(coupon[2],coupon[1]))),
        dot(sub(coupon[1],coupon[0]),sub(coupon[2],coupon[1]))) * 180 / Math.PI,
      distinctPreparedPrefix: chain(nativePreparedPrefix),
      lowSweptStock: sweepStock, raisedCombinedStock: raisedStock, raisedRibbonStock: overlaps(crossRibbon,stock),
      raisedMarkerStock: overlaps(crossT,stock), depositedMaterial: null, heldTail: null},
  }

  assert.ok(Math.abs(cubeStock["cb:monitor"] - preceding.cube.stockOverlaps["cb:monitor"]) < eps)
  assert.ok(Math.abs(cubeStock["ninth:right-stile"] - preceding.cube.stockOverlaps["ninth:right-stile"]) < eps)
  assert.ok(Object.values(sweepStock).every(x => x < eps))
  assert.ok(raisedStock["cb:monitor"] > eps && raisedStock["cb:glass"] > eps)
  assert.deepEqual(pose(combined,low), pose(combined,[0,0,phase.at(-1).translation]))
  assert.deepEqual(phase[0].path, phase.at(-1).path)
  assert.ok(phase[3].centerIncidences.length > 0 && !phase[3].order)
  assert.ok(phase[5].limits[0] > eps)
  assert.ok(inverseResidual < eps && couponInverse < eps)
  assert.ok(legacy.supports.clear && !refusalLegacy.supports.clear)
  assert.ok(joinedAtTerminal < eps)
  assert.ok(markerContactArea > eps && dims[0] <= width)
  assert.ok(incidenceProfile.some(corner => corner.margin[0] < 0))
  assert.ok(finiteInsideONE < eps && nativeAtONE.area() > eps)
  assert.ok(Object.values(output.coupon.raisedMarkerStock).every(x => x < eps))
  assert.ok(Object.values(roadStock).every(x => x < eps))
  assert.equal(d.carrier.thickness, null)
  assert.equal(d.authored.turn, null)
  assert.equal(d.authored.material, null)
  console.log(JSON.stringify(output, null, 2))
} finally {
  for (const shape of stops.reverse()) shape.delete()
}
