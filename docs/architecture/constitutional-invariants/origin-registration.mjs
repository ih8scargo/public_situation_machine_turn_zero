import appointed from "./expectations.json" with {type: "json"}
import {add, cross, dot, scale, subtract, unit} from "../../../assets/js/workshop/floatationing/renderer.js"

export const revision = appointed.revision
export const originChart = "World · bounded originating section"
export const nativePocketChart = "World · registered ROOMING/Pocketing"
export const samePoint = (a, b) => Array.isArray(a) && Array.isArray(b) && a.length === 3 && b.length === 3 &&
  Math.hypot(...subtract(a, b)) < 1e-8

function freeze(value) {
  if (value && typeof value === "object" && !Object.isFrozen(value)) {
    for (const child of Object.values(value)) freeze(child)
    Object.freeze(value)
  }
  return value
}

export const expectation = freeze(appointed)

export function protect(condition, ci, consumer, relation) {
  if (!condition) throw Error(ci + " · " + consumer + " · " + relation)
}

const close = (a, b) => Math.abs(a - b) < 1e-8
const pointListsMatch = (a,b) => a?.length === b.length && a.every((p,i) => samePoint(p,b[i]))

export function appointedCircle(native, footprint) {
  const {id, office, radius, sectors, basis, source} = expectation.circle
  const center = footprint
  const paths = Array.from({length: sectors}, (_, sector) =>
    Array.from({length: 5}, (_, sample) => {
      const angle = (sector + sample / 4) * Math.PI * 2 / sectors
      return add(center, add(scale(basis[0], radius * Math.cos(angle)), scale(basis[1], radius * Math.sin(angle))))
    }))
  return {id, office, radius, center, basis, paths, source, revision, chart: originChart,
    mount: null, relatesFrom: "AI:groundward-zero",
    native: {id: expectation.circle.nativeSpecimen, radius: expectation.circle.nativeRadius, center: native.anchor,
      paths: native.paths, scope: "historical native specimen"}}
}

export function verifyCircle(circle, consumer, {center = expectation.circle.groundwardComparison, basis = expectation.circle.basis} = {}) {
  const want = expectation.circle
  const first = circle?.paths?.[0]?.[0]
  const actual = first && circle.center ? Math.hypot(...subtract(first,circle.center)) : null
  const detail = "appointed circular Landinging · " + want.office + " · appointed diameter " + want.diameter + " / radius " + want.radius +
    " (" + want.source + ") · " + (close(actual, want.nativeRadius) && actual !== null
      ? "substituted historical " + want.nativeSpecimen + " radius " + want.nativeRadius
      : "consumed radius " + (actual ?? "missing")) + " · Groundward axle foot → Theatre ROUND; signed sector paths"
  protect(circle?.id === want.id && circle.revision === revision && circle.relatesFrom === "AI:groundward-zero" &&
    samePoint(circle.center,center) && pointListsMatch(circle.basis,basis) && circle.paths?.length === want.sectors &&
    circle.paths.every((path, sector) => path.length === 5 && path.every((point, sample) => {
      const angle = (sector + sample/4) * Math.PI / 4
      return samePoint(point, add(center, add(scale(basis[0],want.radius*Math.cos(angle)),
        scale(basis[1],want.radius*Math.sin(angle)))))
    })), want.ci, consumer, detail)
  return circle
}

export function squareUse(origin, consumer) {
  const want = expectation.squares
  const {here,next,zeroeth} = origin
  protect(here?.id === want.here && next?.id === want.next && zeroeth?.id === want.zeroeth &&
    [here,next].every(frame => {
      const [u,v,n] = frame.basis
      return frame.corners?.length === 4 && [u,v,n].every(axis => close(dot(axis,axis),1)) &&
        close(dot(u,v),0) && samePoint(cross(u,v),n) &&
        [[-1,-1],[1,-1],[1,1],[-1,1]].every(([x,y],i) =>
          samePoint(subtract(frame.corners[i],frame.center), add(scale(u,x*want.extent/2),scale(v,y*want.extent/2))))
    }) && samePoint(zeroeth.from,here.center) && samePoint(zeroeth.toward,next.center) &&
    samePoint(zeroeth.direction,unit(subtract(next.center,here.center))),
  "CI-004/005", consumer, "ordered FOUR × FOUR, source basis and ZEROETH through both centers")
  return {revision, chart:originChart, here:here.id, next:next.id, zeroeth:zeroeth.id}
}

export function requireOriginUse(actual, expected, consumer) {
  protect(actual?.revision === expected.revision && actual.chart === expected.chart && actual.here === expected.here &&
    actual.next === expected.next && actual.zeroeth === expected.zeroeth && actual.receiverChart === expected.receiverChart,
  "CI-004/005/006", consumer, "incompatible chart or detached required originating dependency")
}

export function embodiedReferences(geometry) {
  const c = expectation.ceiling
  const bodily = expectation.embodied
  const {monitor,seat,sacral} = geometry.motor.composition
  const collar = geometry.composition.things.find(thing => thing.id === "collar")
  const cup = geometry.composition.things.find(thing => thing.id === "cup")
  protect(samePoint(monitor.origin,bodily.monitor) && samePoint(seat,bodily.seat) && samePoint(sacral,bodily.sacral) &&
    samePoint(cup?.anchor,bodily.cup) && collar?.paths.length && pointListsMatch(geometry.joints.eight,bodily.eight),
  "CI-009/014/022/026", "embodied constructor", "native monitor, seat, sacral PITTONING, Cup, Collar and EIGHT source chain")
  return freeze({
    revision, chart:originChart,
    nine: {id:"NINE", perpendicular:true, outer:"actual Human Eyes upon Coming Aboard", inner:"THROUGH the qualified NINTH correspondence",
      monitor:structuredClone(monitor), mount:null, opticalRefusal:"native monitor/Glass stock remains finite"},
    ceiling:{...c, mount:null, directionOffice:"UP OVER the Diorama THROUGH NINTH · signed installed offset open"},
    bar:{axis:bodily.barAxis, trial:bodily.barTrial, alternate:bodily.alternateBarTrial, mount:null},
    offset:{shellToMonitor:[0,0,1.5], bodilyToCeiling:null, scope:"native Shell translation; actual signed bodily offset YELLOW"},
    fold:{seamSpan:bodily.seamSpan, apronOffice:"perpendicular NEXT", hinge:null, reciprocal:"retain purchase and reverse signed Fold angle"},
    bodily:{seat:bodily.seat, sacral:bodily.sacral, cup:bodily.cup, medium:bodily.medium,
      collar:{id:collar.id, sourceMount:structuredClone(geometry.joints.needle.inkwell), purchaseOffice:"particular signed angle"},
      reflection:{from:collar.id,toward:cup.id,office:"Sounding Cup reflects JANUSITE Collar DEFORMATIONING",
        computation:"impression.mjs · bounded signed forward and reciprocal point mapping", installedCoupling:null}}
  })
}

export function verifyCeiling(ceiling, consumer) {
  const want = expectation.ceiling
  protect(ceiling?.id === want.id && ceiling.support === want.support && ceiling.eye === null &&
    ceiling.orderedReferences?.length === 2 &&
    ceiling.orderedReferences.every((pair,i) => pair.length === 2 && pair.every((n,j) => n === want.orderedReferences[i][j])) &&
    pointListsMatch(ceiling.rearEdge,want.rearEdge) && pointListsMatch(ceiling.rearBasis,want.rearBasis) &&
    JSON.stringify(ceiling.segmentationings) === JSON.stringify(want.segmentationings),
  want.ci, consumer, "ceiling support, ordered EIGHT, ZERO and ZERO, EIGHT; unresolved signed NINTH mounting forbids arbitrary Camera")
}

export function registeredTableCamera(geometry) {
  const want = expectation.table
  const datum = geometry.motor.composition.table.center
  const source = geometry.composition.things.find(thing => thing.id === "table-camera")
  protect(samePoint(datum,want.table) && samePoint(source?.anchor,want.eye) &&
    samePoint(subtract(source.anchor,datum),[0,want.extent,0]),
  want.ci, "native Table Camera", "THREE UP from native Table datum · " + want.source)
  return want
}

export function verifyCameraUse(camera, registration, consumer, expectedRole = registration?.cameraRole) {
  const role = registration?.cameraRole
  protect(camera && registration?.revision === revision && role === expectedRole && camera.eye?.every(Number.isFinite),
    "CI-031/034", consumer, "invalid Camera or chart custody")
  if (role === "native-table") {
    const want = expectation.table
    const {adapter, nativeEye} = registration
    const rightHanded = adapter?.basis?.length === 3 &&
      adapter.basis.every((axis,i) => adapter.basis.every((other,j) => close(dot(axis,other),i===j ? 1 : 0))) &&
      samePoint(cross(adapter.basis[0],adapter.basis[1]),adapter.basis[2])
    const expectedEye = rightHanded && adapter.basis.reduce((point,axis,i) =>
      add(point,scale(axis,want.eye[i]-want.table[i])),adapter.toward)
    protect(rightHanded && samePoint(nativeEye,want.eye) && samePoint(adapter.from,want.table) &&
      samePoint(camera.eye,expectedEye) && registration.id === want.id,
    want.ci, consumer, "relocated or replaced invariant Table Camera despite stored native coordinates")
  } else if (role === "section-comparison" || role === "addressed-door") {
    verifyCeiling(registration.ceiling,consumer)
    protect(registration.id !== expectation.ceiling.id && registration.appointsCeiling === false,
      "CI-031",consumer,"bounded comparison cannot replace the ceiling Camera")
  } else {
    protect(["opening-specimen","transient-regarding"].includes(role) && registration.id !== expectation.table.id &&
      registration.id !== expectation.ceiling.id, "CI-031/034", consumer, "unrecognized Camera office")
  }
  return registration
}
