import {add, cross, dot, scale, subtract, unit} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"
import {suspendedTab} from "../../../../../../../assets/js/elementary_opening.js"
import {footingTable, recoveredCob} from "./registration.mjs"

import {appointedCircle, embodiedReferences, expectation, originChart, protect, registeredTableCamera, revision, samePoint, squareUse, verifyCircle} from "../../../../../constitutional-invariants/origin-registration.mjs"

const tolerance = 1e-8
const magnitude = vector => Math.hypot(...vector)
const midpoint = (a, b) => scale(add(a,b), .5)
const up = [0,1,0]
export const embodimentRevision = revision
const worldSource = "motor-witness.json#/composition; operating-witness.json#/datum; stage-apron-rooming-witness.json#/seatLock"
const equal = samePoint
const pathsMatch = (a,b) => a?.length === b.length && a.every((path,i) =>
  path.length === b[i].length && path.every((point,j) => equal(point,b[i][j])))

// These are the four values of the original Opening.new/0 purchase.
export const tabSource = Object.freeze({
  sheet: {half_width: 2.8, half_height: 2.8, z: 0},
  circle: {center: [0,0,0], radius: 1.15},
  purchase: {anchor: [0,0,0], length: .9, anchor_radius: .045, tab_half: .16, hollow_half: .085},
  revision: "17ae071e29a289e88fa95d27311b22b3e39a206d",
  source: "lib/public_situation_machine_turn_zero/architecture/opening.ex#/new",
})
export function openingTab(displacement = [0,0,0]) {
  const purchase = tabSource.purchase
  return {origin: suspendedTab(purchase, {x: 0, z: 0}, displacement), ...tabSource}
}

function square(key, center, across, above) {
  const normal = cross(across, above)
  const corners = [[-2,-2],[2,-2],[2,2],[-2,2]].map(([u,v]) =>
    add(center, add(scale(across,u),scale(above,v))))
  return {id: key, center, basis: [across,above,normal], corners}
}

export function originate(geometry) {
  const {monitor, seat, sacral, landings, worldZERO} = geometry.motor.composition
  const native = Object.fromEntries(geometry.composition.things.map(thing => [thing.id, thing]))
  const cup = native.cup.anchor
  // The native monitor and seated/sacral coordinates determine the descending trial section.
  const down = unit(subtract(sacral, monitor.origin))
  const across = monitor.axes[0]
  const here = square("constitutional:HERE", midpoint(monitor.origin,sacral), across, scale(down,-1))
  const move = subtract(landings.upOne, midpoint(landings.rest[0], landings.rest[2]))
  const next = square("constitutional:NEXT", add(here.center,move), across, here.basis[2])
  const zeroeth = {id: "zeroeth:xt-toward-yt", from: here.center, toward: next.center,
    direction: unit(move), worldZERO, source: "motor-witness.json#/composition/landings/interpolation"}
  const floor = geometry.joints.exchange.floor
  const references = embodiedReferences(geometry)
  const chart = {
    chart:originChart, references,
    revision: embodimentRevision, source: worldSource,
    here, next, zeroeth, standing: appointedCircle(native.landinging,geometry.operating.datum.axleFoot),
    monitor: {origin: monitor.origin, basis: monitor.axes},
    // The modeled Slate and constitutional full-width SEAM retain different warrants.
    seam: {id: "AI:seam", native: native.seam.paths, slate: geometry.joints.exchange.door.origin,
      projected: [-2,2].map(length => add(monitor.origin,scale(across,length))), span: 4, mounted: null},
    seat, sacral, cup, axleFoot: geometry.operating.datum.axleFoot,
    lock: {seatY: seat[1], point: add(monitor.origin,scale(down,(seat[1]-monitor.origin[1])/down[1]))},
    down, cupRay: [sacral,cup], projectedElevation: Math.asin(down[1])*180/Math.PI,
    foldAxis: across, apron: {support: next.id, basis: next.basis,
      ancestor: native.hinge.paths, mounted: null},
    EIGHT: geometry.joints.eight, splits: [4,4], floor: {id: "AI:gallery-floor", origin: floor.origin,
      basis: [floor.u,floor.v,floor.n], path: floor.points, scope: "native Gallery Floor comparison for FLOORING ZERO"},
    medium: {id: "STEADY PLUS STEADY", origin: sacral, toward: monitor.origin, direction: scale(down,-1),
      measure: magnitude(subtract(monitor.origin,sacral)), scope: "modeled sacral-to-monitor chord"},
    sourceCorners: {here: landings.rest, next: landings.particular},
    provenance: "Oriented PRETEND registration from native references. Installed hinge, working Table and occupied joints remain separate.",
  }
  validateOrigin(geometry,chart)
  return chart
}

function independentOrigin(geometry) {
  const {monitor, sacral, landings} = geometry.motor.composition
  const center = midpoint(monitor.origin,sacral)
  const rise = subtract(landings.upOne,midpoint(landings.rest[0],landings.rest[2]))
  const upper = unit(subtract(monitor.origin,sacral))
  return {center, move: rise, across: monitor.axes[0], upper, normal: cross(monitor.axes[0],upper)}
}

export function validateOrigin(geometry, chart, mounting = null) {
  const compare = independentOrigin(geometry)
  if (mounting && (mounting.basis.length !== 3 || mounting.basis.some((axis,i) =>
    mounting.basis.some((other,j) => Math.abs(dot(axis,other)-(i===j ? 1 : 0)) > tolerance)) ||
    !equal(cross(mounting.basis[0],mounting.basis[1]),mounting.basis[2]))) throw Error("Incompatible conjoint basis")
  const vector = v => mounting ? mounting.basis.reduce((p,axis,i) => add(p,scale(axis,v[i])),[0,0,0]) : v
  const pt = p => mounting ? add(mounting.translation,vector(p)) : p
  function require(test, message) { if (!test) throw Error("Originating Registrationing refusal · " + message) }
  const {here,next,zeroeth,standing} = chart
  require(chart.chart === originChart && chart.revision === revision,"incompatible chart")
  if (!mounting) require(equal(here.center,expectation.squares.comparisonHere) &&
    equal(next.center,expectation.squares.comparisonNext),"displaced center from independently registered comparison")
  require(here.id === "constitutional:HERE" && next.id === "constitutional:NEXT","differentiated Squares")
  for (const [frame, center, above] of [[here,compare.center,compare.upper],[next,add(compare.center,compare.move),compare.normal]]) {
    const ordered = square(frame.id,pt(center),vector(compare.across),vector(above))
    require(equal(frame.center,ordered.center),"displaced center")
    require(frame.basis.every((axis,i) => equal(axis,ordered.basis[i])),"incompatible ordered basis")
    require(frame.corners.length === 4 && frame.corners.every((point,i) => equal(point,ordered.corners[i])),"ordered FOUR × FOUR")
  }
  require(equal(zeroeth.from,here.center) && equal(zeroeth.toward,next.center) &&
    equal(zeroeth.direction,unit(subtract(next.center,here.center))),"detached ZEROETH center")
  require(Math.abs(dot(here.basis[2],next.basis[2])) < tolerance &&
    chart.apron.support === next.id && chart.apron.mounted === null && chart.apron.basis.every((axis,i) => equal(axis,next.basis[i])),"perpendicular Apron")
  squareUse(chart,"origin validation")
  const motor = geometry.motor.composition
  const native = key => geometry.composition.things.find(thing => thing.id === key)
  verifyCircle(standing,"origin validation", {center:pt(expectation.circle.groundwardComparison),
    basis:expectation.circle.basis.map(vector)})
  require(standing.native?.id === expectation.circle.nativeSpecimen &&
    equal(standing.native.center,native("landinging").anchor) && pathsMatch(standing.native.paths,native("landinging").paths),
  "historical circular Landinging specimen")
  require(chart.references?.bodily.reflection.from === native("collar").id &&
    chart.references.bodily.reflection.toward === native("cup").id &&
    chart.references.bodily.reflection.installedCoupling === null,"Cup–Collar source reflection")
  require(equal(chart.seat,pt(motor.seat)) && equal(chart.sacral,pt(motor.sacral)) &&
    equal(chart.cup,pt(native("cup").anchor)) && equal(chart.monitor.origin,pt(motor.monitor.origin)),
    "seated and optical source")
  const down = unit(subtract(motor.sacral,motor.monitor.origin))
  const lock = add(motor.monitor.origin,scale(down,(motor.seat[1]-motor.monitor.origin[1])/down[1]))
  require(equal(chart.down,vector(down)) && equal(chart.lock.point,pt(lock)) &&
    equal(chart.foldAxis,vector(compare.across)) && equal(chart.cupRay[0],chart.sacral) &&
    equal(chart.cupRay[1],chart.cup),"supported Fold and Cup")
  require(chart.seam.span===expectation.embodied.seamSpan && chart.seam.mounted === null && equal(chart.seam.slate,pt(geometry.joints.exchange.door.origin)) &&
    equal(chart.seam.projected[0],pt(add(motor.monitor.origin,scale(compare.across,-2)))) &&
    equal(chart.seam.projected[1],pt(add(motor.monitor.origin,scale(compare.across,2)))) &&
    chart.monitor.basis.every((axis,i)=>equal(axis,vector(motor.monitor.axes[i]))),"SEAM and represented monitor")
  require(chart.splits.length===2 && chart.splits.every(extent=>extent===4) &&
    chart.EIGHT.length===2 && chart.EIGHT.every((point,i)=>equal(point,geometry.joints.eight[i])) &&
    subtract(chart.EIGHT[1],chart.EIGHT[0]).every(value=>value===8),"native EIGHT and FOUR + FOUR division")
  const floor = geometry.joints.exchange.floor
  require(equal(chart.axleFoot,pt(geometry.operating.datum.axleFoot)) && chart.floor?.id === "AI:gallery-floor" &&
    equal(chart.floor.origin,floor.origin) && pathsMatch([chart.floor.basis],[[floor.u,floor.v,floor.n]]) && pathsMatch([chart.floor.path],[floor.points]) &&
    pathsMatch([chart.sourceCorners.here,chart.sourceCorners.next],[motor.landings.rest,motor.landings.particular]) &&
    pathsMatch(chart.seam.native,native("seam").paths) && pathsMatch(chart.apron.ancestor,native("hinge").paths) &&
    equal(zeroeth.worldZERO,motor.worldZERO), "required dependent or retained native chart")
  require(equal(chart.medium?.origin,chart.sacral) && equal(chart.medium.toward,chart.monitor.origin) &&
    equal(chart.medium.direction,scale(chart.down,-1)) && Math.abs(chart.medium.measure-expectation.embodied.medium)<tolerance,
  "required dependent seating measure")
  if (mounting) require(chart.conjoint?.chart === originChart && chart.conjoint.revision === revision,
    "missing authorized conjoint scope")
  return true
}

export const conjointScope = Object.freeze({
  chart:originChart, revision,
  carried:"HERE, NEXT, ZEROETH endpoints, comparison circle, SEAM projection and datum, monitor, Seat, sacral, Cup, foot, LOCK and direction",
  fixed:"native EIGHT, native circle specimen, Gallery Floor, SEAM stock, apron ancestor, Motor source corners, World ZERO, Camera offices",
  derived:"apron basis, cup ray, seating endpoints and direction",
  authority:"proper rigid comparison only", inverse:"subtract translation, then apply transpose"
})

export function transformOrigin(geometry, origin, mounting) {
  const vector=v=>mounting.basis.reduce((p,axis,i)=>add(p,scale(axis,v[i])),[0,0,0])
  const point=p=>add(mounting.translation,vector(p))
  const frame=value=>({...value, center:point(value.center), basis:value.basis.map(vector), corners:value.corners.map(point)})
  const here=frame(origin.here), next=frame(origin.next)
  const chart={...origin, here,next, conjoint:conjointScope,
    zeroeth:{...origin.zeroeth,from:here.center,toward:next.center,direction:vector(origin.zeroeth.direction)},
    seam:{...origin.seam,slate:point(origin.seam.slate),projected:origin.seam.projected.map(point)},
    standing:{...origin.standing, center:point(origin.standing.center), basis:origin.standing.basis.map(vector), paths:origin.standing.paths.map(path=>path.map(point))},
    monitor:{...origin.monitor,origin:point(origin.monitor.origin),basis:origin.monitor.basis.map(vector)},
    seat:point(origin.seat),sacral:point(origin.sacral),cup:point(origin.cup),axleFoot:point(origin.axleFoot),
    lock:{...origin.lock,point:point(origin.lock.point)},down:vector(origin.down),cupRay:origin.cupRay.map(point),
    medium:{...origin.medium,origin:point(origin.medium.origin),toward:point(origin.medium.toward),direction:vector(origin.medium.direction)},
    foldAxis:vector(origin.foldAxis),apron:{...origin.apron,basis:next.basis}}
  validateOrigin(geometry,chart,mounting)
  return chart
}

export function returnOrigin(geometry, transformed, mounting, predecessor) {
  validateOrigin(geometry,transformed,mounting)
  validateOrigin(geometry,predecessor)
  const inverse = point => mounting.basis.map(axis => dot(subtract(point,mounting.translation),axis))
  protect([transformed.here.center,transformed.next.center,transformed.axleFoot,transformed.medium.origin]
    .map(inverse).every((p,i) => equal(p,[predecessor.here.center,predecessor.next.center,
      predecessor.axleFoot,predecessor.medium.origin][i])), "CI-004/005", "conjoint reciprocal", "returns to registered predecessor")
  return predecessor
}

export function pinnedLine(origin, target, predecessor = null) {
  const from = origin.here.center
  const point = target ?? origin.next.center
  const delta = subtract(point,from)
  return {id: "xt-toward-yt/nozzle", pin: origin.zeroeth.id, from, toward: point,
    direction: unit(delta), measure: magnitude(delta), predecessor,
    originRevision: origin.revision, chart:origin.chart, office: "XT TOWARD YT · Nozzle FOR THIS TURN"}
}
export function validatePin(origin, line) {
  if (line.id !== expectation.squares.pin || line.chart !== origin.chart || line.pin !== origin.zeroeth.id || line.originRevision !== origin.revision || !equal(line.from,origin.here.center) ||
    line.measure < tolerance || Math.abs(line.measure-magnitude(subtract(line.toward,line.from))) > tolerance ||
    !equal(line.direction,unit(subtract(line.toward,line.from)))) throw Error("Originating Registrationing refusal · detached Line PINNING")
  return true
}

export function pullLabor(origin, projected) {
  const {start,end,raw,method} = projected
  const width = tabSource.purchase.tab_half * 2
  const directed = start[1]-end[1]
  if (!Number.isFinite(directed) || directed < width/2 || Math.abs(start[0]-end[0]) > directed) return null
  // Resolve source displacements as the same fraction of the two registered square extents.
  const correspondence = directed*4/width
  return {id: "opening/pull/1", purchase: "historical opening/central circular purchase", raw, start,end,method,directed,
    correspondence, chart: embodimentRevision, profile: origin.medium.id, zeroZero: origin.medium.origin,
    measure: {id:"seating/1", value: origin.medium.measure, from: origin.medium.origin, toward: origin.medium.toward,
      direction: origin.medium.direction, profile: origin.medium.id, revision:1, predecessor:null,
      authority: "PRETEND modeled chord", gain: null},
    receipt: null, actualAcquisitionDelta:0}
}

export function reappointMeasure(labor, value, profile="Particular Human measure") {
  if (!labor || !Number.isFinite(value) || value <= 0) return labor
  const previous=labor.measure, revision=previous.revision+1
  return {...labor, measure:{...previous, id:"seating/"+revision, value, revision, predecessor:previous,
    profile, authority:"Explicit Human PRETEND RE-relationing"}}
}

export function workingTable(geometry, door) {
  const source = footingTable(geometry)
  const datum = source.datum
  const fixedCamera = registeredTableCamera(geometry)
  const forward = door.direction
  const across = unit(cross(forward,up))
  const rotation = [across,up,scale(forward,-1)]
  // The two ordered charts share the native local metric. The Door's first working extent fixes the trial origin.
  const place = point => rotation.reduce((out,axis,index) =>
    add(out,scale(axis,point[index]-datum[index])),door.toward)
  const bore = geometry.motor.composition.table.boreRadius
  const center = place(source.center)
  return {id:source.id, door:door.id, center, datum:door.toward, radius: source.outerRadius, bore,
    seat: add(door.toward,up), place, camera: place(fixedCamera.eye), nativeCamera: fixedCamera.eye,
    cameraOffice:fixedCamera.id, cameraAdapter:{from:datum,toward:door.toward,basis:rotation, scope:"native fixed eye expressed in trial working chart"},
    face: {center, normal:up, right:across, up:forward, halfSpans:[source.outerRadius,source.outerRadius]},
    rings:source.rings.map(ring=>({...ring,points:ring.points.map(place)})), scope:"Door ONE PRETEND working face and reversible rigid registration",
    source:"motor-witness.json#/composition/table; measurements.json#/reinspection/roomings", native:datum, rotation, pivot:{axis:up,signedRadians:Math.atan2(-across[2],across[0]), nativeDatum:datum}}
}

export function bodyFrame(geometry, point, forward) {
  const path = geometry.composition.things.find(thing=>thing.id==="cob").paths[0]
  const center = geometry.composition.things.find(thing=>thing.id==="cob").anchor
  const diameter = Math.max(...path.map(p=>magnitude(subtract(p,center))))*2
  const sourceSpan = 85
  const right = unit(cross(forward,up))
  return {id:"AI:cob", origin:point, right, up, scale:diameter/sourceSpan, source:recoveredCob.revision}
}
