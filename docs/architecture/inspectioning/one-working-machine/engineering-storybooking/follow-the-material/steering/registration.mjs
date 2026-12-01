import {add, dot, scale, subtract, unit} from "../../../../../../../assets/js/workshop/floatationing/renderer.js"
import {TABLE_DIVISION_DIAMETERS} from "./closure.mjs"
import policy from "./registration.json" with {type: "json"}

export const version = policy.id
export const recoveredCob = policy.recovery
export const inheritedHashes = policy.sourceSHA256

export async function verifySource(name, bytes) {
  const expected = inheritedHashes[name]
  if (!expected) return
  const digest = new Uint8Array(await crypto.subtle.digest("SHA-256", bytes))
  const actual = [...digest].map(byte => byte.toString(16).padStart(2, "0")).join("")
  if (actual !== expected) throw new Error("Registrationing refusal: unauthorized substitution or displacement in " + name)
}

export function buildRegister(geometry) {
  const {composition} = geometry
  const records = new Map(composition.ledger.things.map(row => [row.thing ?? row.id.slice(3), row]))
  const materialized = new Map(composition.things.map(thing => [thing.id, thing]))
  const inherited = Array.from(new Set([...records.keys(), ...materialized.keys()])).map(id => {
    const native = records.get(id)
    const geometry = materialized.get(id)
    const relations = composition.ledger.relations.filter(relation => [relation.from, relation.to].includes(id))
    return {
      id: native?.id ?? "AI:" + id,
      key: id, name: native?.canonical ?? geometry.name, form: native?.form ?? "ordered registered paths",
      origin: geometry?.anchor ?? native?.locality ?? null, chart: geometry?.chart ?? native?.frame ?? null,
      source: native?.source ?? {path: geometry.source ?? "composition.json", revision: policy.predecessor},
      revision: policy.id, predecessor: native?.id ?? geometry?.id ?? null,
      geometry: geometry?.paths ?? [], group: geometry?.group ?? "Recovery and references",
      dimensions: geometry?.dimensions ?? native?.appointedDimensions ?? null,
      status: native?.status ?? [geometry?.standing ?? "standing registered in composition"],
      toward: [...new Set([...(native?.related ?? []), ...(geometry?.related ?? [])])],
      through: relations.map(({id, from, to, directed, measurement, invariant, mountedWitness}) =>
        ({id, from, to, directed, measurement, invariant, attachment: mountedWitness})),
      according: native?.invariantOrParticular ?? "Preserve the signed source particulars",
      office: geometry?.office ?? native?.whatFor,
      inspection: "Bug-Eyed Regarding Ball · registered geometry",
      yellow: native?.yellow ?? null,
      recovery: id === "cob" ? recoveredCob : null,
      disposition: native?.status.includes("HELD") ? "HELD" : native?.status.includes("Proposed") ? "PROPOSED" :
        native?.status.includes("Missing") || !geometry ? "STANDING BUT NOT YET REGISTERED" :
        native?.status.includes("YELLOW") ? "REGISTERED BUT NOT YET FITTED" : "REGISTERED AND ACCEPTED within source scope",
    }
  })
  const body = (key, name, origin, source, toward, attachment, office) => ({
    id: "REG:" + key, key, name, origin, source: {path: source, revision: policy.predecessor},
    toward, through: [attachment], office, chart: "Native World or separate constitutional office",
    form: origin ? "registered point reference" : "independent named office", geometry: origin ? [[origin]] : [],
    group: "Continuing attachment", dimensions: null, status: ["Source-backed", "YELLOW"],
    disposition: "REGISTERED BUT NOT YET FITTED", according: "Preserve the native joint and the bounded authority",
    revision: policy.id, predecessor: source, inspection: "Bug-Eyed Regarding Ball · registered geometry",
  })
  const {operating, motor, joints} = geometry
  return [...inherited,
    body("groundward-selectioning-valve", "Groundward Selectioning Valve", operating.route.valve,
      "operating-witness.json#/route/valve", ["pan", "pan-refusal", "tube"],
      {attachment: "Finite trial /63", dimensions: operating.route.profile, nativeStock: operating.route.stock["cb:seat"]},
      "The native stock refuses at station 24. It retains the distinct Center and directed passage."),
    body("table-purchase-five", "FIVE Purchase Surface", null,
      "../../geometry/re-step-wall-canonical-inheritance-2026-11-16.txt", ["longhouse-wall", "table", "regarding-five"],
      {attachment: "FROM the FOUR–FIVE Wall, TOWARD the separate purchase; exact fit outstanding"}, "COB Excursioning"),
    body("regarding-five", "FIVE reciprocal Regarding Stand", null,
      "../../geometry/re-step-wall-canonical-inheritance-2026-11-16.txt", ["table-purchase-five", "longhouse-wall"],
      {attachment: "Independent Regard; exact mount outstanding"}, "Human Regarding FROM FIVE at NINE"),
    body("collar-impressioning", "JANUSITE Collar · Impressioning", joints.needle.inkwell,
      "../machine-atlas/third/joints-witness.json#/needle/inkwell", ["cup", "collar", "regarding-ray"],
      {attachment: "Directed Cup TOWARD Collar; fitted transmission outstanding"}, "Beginning of particular Fashioning"),
    body("flooring-zero", "FLOORING ZERO · issuing reference", null,
      "Human Appointmenting, §§44–46", ["landinging", "groundward-zero", "roundabout-gallery"],
      {attachment: "Reserved issuing office with sparse ROOMING correspondence; assigned world transform outstanding"},
      "Reserved FROM for new named Floorings"),
  ]
}

export function footingTable(geometry) {
  const table = geometry.motor.composition.table
  const native = geometry.composition.things.find(thing => thing.id === "table")
  return {id: "AI:table", center: native.anchor, datum: table.center, outerRadius: table.radius,
    rings: TABLE_DIVISION_DIAMETERS.map(diameter => ({diameter, radius: diameter / 2,
      points: native.paths[0].map(point => add([native.anchor[0], point[1], native.anchor[2]],
        scale([point[0] - native.anchor[0], 0, point[2] - native.anchor[2]], diameter / (2 * table.radius))))})),
    support: geometry.operating.route.support, authority: "geometrical divisions only · no predicate or threshold"}
}

export function pocketingTube(geometry, target, term = null) {
  if (!target) return null
  const tube = geometry.motor.composition.tube
  return {id: target.key, pocketing: target.key, tube: target.key, sourceTube: tube.id,
    reference: target.center, aboutFrom: target.signedRay,
    origin: target.room, material: term?.material ?? null, extent: term?.extent?.id ?? null}
}

export function exchangeWitness(geometry) {
  const things = new Map(geometry.composition.things.map(thing => [thing.id, thing]))
  const native = geometry.operating
  const chamber = native.route.nativeRoute
  const bridge = things.get("bridge").paths[0]
  const tube = geometry.motor.composition.tube
  return {
    incoming: {id: "exchange/through", path: [...chamber.slice(1, 8)].reverse(), aperture: native.joint,
      ribbon: native.route.profile, governs: "Existing ordered native comparison read toward Groundward",
      chainer: [native.datum.worldZero, ...geometry.mixing.r58.incoming_sections.map(section => section.center)],
      fit: null},
    returning: {id: "exchange/over",
      sections: [bridge, chamber.slice(-2), [tube.receiver.origin, tube.course.at(-1).point]],
      seamSample: chamber.at(-1),
      mountGap: Math.hypot(...subtract(bridge.at(-1), tube.receiver.origin)),
      bow: geometry.motor.composition.closure.bow, fit: null},
    refusal: {...native.nativePoses[24].refusal, station: 24},
    order: ["TWO TOWARD THREE", "ONWARD", "UPSTANDING"],
    attachment: {width: native.route.profile.width, thickness: native.route.profile.thickness,
      cup: geometry.composition.things.find(thing => thing.id === "cup").anchor,
      door: geometry.joints.exchange.door.origin, floor: geometry.joints.exchange.floor.origin,
      signedTrial: {turnDegrees: -90, from: geometry.joints.exchange.rim, toward: tube.receiver.origin,
        centerMargin: geometry.joints.exchange.gauge.centered_margin,
        offsetControl: geometry.joints.exchange.gauge.offset_plus_width_025_margin}},
    support: ["groundward-zero", "landinging", "seat", "wind-bag", "pan", "groundward-selectioning-valve", "gallery-floor", "gallery-door", "longhouse-wall", "table"],
    scope: "Bounded source comparison; native occupied trial preserves its refusal",
  }
}

export function exchangeSide(point, geometry) {
  const {near, monitor} = geometry.motor.composition
  const plane = geometry.joints.exchange.door.origin
  const normal = monitor.axes[2]
  return {viewOrigin: near.origin, plane, signed: dot(subtract(point, plane), normal),
    direction: unit(subtract(point, near.origin)), monitor: monitor.origin}
}
