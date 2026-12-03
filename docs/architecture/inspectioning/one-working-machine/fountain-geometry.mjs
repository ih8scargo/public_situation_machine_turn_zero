import gaugeOffice from "./fourteenth-gauge-office.json" with {type: "json"};
import inherited from "./fountain-geometry-sources.json" with {type: "json"};
import { add, cross, distance, dot, norm, pitch, sub, times, yaw } from "./model.mjs";
import { createVampGeometry, VAMP_SOURCES } from "./vamp-geometry.mjs";
import { turnAbout } from "../../../../assets/js/workshop/floatationing/aperture.js";

const X = [1, 0, 0];
const Y = [0, 1, 0];
const Z = [0, 0, 1];
const EPSILON = 1e-8;
const radians = degrees => degrees * Math.PI / 180;
const degrees = angle => angle * 180 / Math.PI;
const finite = value => Number.isFinite(value);
const point = value => Array.isArray(value) && value.length === 3 && value.every(finite);
const near = (first, second) => point(first) && point(second) && distance(first, second) < EPSILON;
const mix = (first, second, t) => add(first, times(sub(second, first), t));
const equal = (first, second) => JSON.stringify(first) === JSON.stringify(second);
const loop = points => [...points, points[0]];

function freeze(value) {
  if (value && typeof value === "object" && !Object.isFrozen(value)) {
    for (const child of Object.values(value)) freeze(child);
    Object.freeze(value);
  }
  return value;
}

export const FOUNTAIN_GEOMETRY_SOURCES = freeze(inherited);
export const FOUNTAIN_TRANSFERS = freeze(["upright", "half-twist", "raised-half-twist"]);
const {table: nativeTable, body: neutral, route, offices, things, voice} = FOUNTAIN_GEOMETRY_SOURCES;
const {marking, carrierSize, course} = route;
const lastSection = course.at(-1);
const vamp = createVampGeometry();
const table = freeze({
  ...nativeTable, eye: VAMP_SOURCES.optical.table.point, bore: nativeTable.boreRadius, path: nativeTable.outline,
});
const plateCorners = [[-1, -1], [1, -1], [1, 1], [-1, 1]];

function inRange(value, min, max, description) {
  if (!finite(value) || value < min || value > max) throw new RangeError(description);
  return value;
}

function coordinates(origin, basis, value) {
  return basis.map(axis => dot(sub(value, origin), axis));
}

function resolve(origin, basis, values) {
  return basis.reduce((position, axis, index) => add(position, times(axis, values[index])), origin);
}

function outline(center, basis, width) {
  return plateCorners.map(([u, v]) => resolve(center, basis, [u * width / 2, v * width / 2, 0]));
}

function ray(from, toward) {
  return {from, toward, direction: norm(sub(toward, from)), ray: [from, toward]};
}

/** The ordinary eye reference and Reach are independent of an appointed Table plane. */
function embodiedGeometry(waist, regarding) {
  const {yaw: gazeYaw = 0, pitch: gazePitch = 0} = regarding;
  inRange(waist, -45, 45, "The seated waist trial is bounded at ±45°");
  inRange(gazeYaw, -90, 90, "Regarding yaw is bounded at ±90°");
  inRange(gazePitch, -60, 60, "Regarding pitch is bounded at ±60°");
  const swing = source => add(neutral.sacral, yaw(sub(source, neutral.sacral), waist));
  const reach = ray(swing(neutral.eye), swing(neutral.near));
  const forward = yaw(pitch(Z, gazePitch), gazeYaw);
  const eye = swing(neutral.eye);
  const gaze = ray(eye, add(eye, times(forward, neutral.reach)));
  // Observable planar correspondence of the same Reach and Regarding vectors.
  const combined = add(reach.direction, gaze.direction);
  const bearing = norm([combined[0], 0, combined[2]]);
  const angle = degrees(Math.atan2(dot(bearing, X), dot(bearing, Z)));
  const center = things["cob-table-through"].anchor;
  const cobDirection = yaw(X, angle);
  const reachRegion = outline(reach.toward, [yaw(X, waist), Y, reach.direction], neutral.reach);
  return {
    seat: neutral.seat, seatGeometry: things.seat.paths, sacral: neutral.sacral, contact: neutral.contact,
    hips: {left: swing(neutral.landmarks.Lhip), right: swing(neutral.landmarks.Rhip), center: swing(neutral.landmarks.hip)},
    waist, eye,
    reach: {...reach, extent: neutral.reach, region: loop(reachRegion)},
    regarding: {...gaze, yaw: gazeYaw, pitch: gazePitch},
    cob: {center, angle, ray: [center, add(center, times(cobDirection, neutral.reach))],
      tableBearing: cobDirection, mountedTransmission: null},
  };
}

function signedAppointment(record) {
  const {wedging} = record;
  const {cross: two, crossing: four} = VAMP_SOURCES;
  if (wedging.cross?.id !== two.id || wedging.cross?.revision !== two.revision ||
      wedging.crossing?.id !== four.id || wedging.crossing?.revision !== four.revision ||
      !point(wedging.anchor) || !point(wedging.crossing.anchor)) {
    throw new RangeError("Back Plane requires the inherited signed TWO Cross and FOUR Crossing appointments");
  }
  const [u, v, n] = coordinates(two.center, two.basis, wedging.anchor);
  if (Math.abs(n) > EPSILON || Math.max(Math.abs(u), Math.abs(v)) > .5 + EPSILON ||
      !near(resolve(four.center, four.basis, [u, v, 0]), wedging.crossing.anchor)) {
    throw new RangeError("WEDGING placement is outside its matching signed appointment");
  }
  return [u, v];
}

function identity(record) {
  if (!record) return null;
  const {term, turn, source, sourceRevision, material, revision, text, placement, phase} = record;
  return structuredClone({term, turn, source, sourceRevision, material, revision, text, placement, phase});
}

/** The bounded Table transform depends on the signed appointment, never on the current camera or the current waist. */
function backPlane(record, state) {
  if (!record?.wedging) return null;
  const [u, v] = signedAppointment(record);
  const {receiver, basis, surface} = table;
  const [width] = receiver.span;
  const from = [...record.wedging.anchor];
  const crossing = [...record.wedging.crossing.anchor];
  const center = resolve(receiver.anchor, basis, [u * width, v * width, 0]);
  const inTable = coordinates(surface, basis, center);
  const angle = degrees(Math.atan2(inTable[1], inTable[0]));
  const radial = norm(sub(center, surface));
  const radialPlane = [radial, cross(Y, radial), Y];
  const corners = outline(center, radialPlane, width);
  const rim = Math.min(...corners.map(corner => table.radius - distance(corner, surface)));
  // Exact nearest Table-center distance to this radially aligned rectangle.
  const bore = distance(center, surface) - width / 2 - table.bore;
  return {
    state, appointment: {choice: record.wedging.choice, address: [u, v], chart: VAMP_SOURCES.cross.revision},
    material: identity(record), originSeat: neutral.seat, from, crossing, center, basis: radialPlane,
    corners, outline: loop(corners), angle, signedTableCoordinates: inTable,
    route: [from, crossing, route.departure, route.under, ...course.map(section => section.point), center],
    support: {rim, bore, mounted: null},
    scope: "bounded STAGING UPON the Table · installed material transform YELLOW",
  };
}

function transferPoint(value, frame, spin, lift) {
  const local = coordinates(marking.materialFrame.origin, marking.materialFrame.axes, value);
  const received = resolve(frame.origin, frame.axes, local);
  const turned = turnAbout(received, frame.origin, frame.axes[2], radians(spin));
  return add(turned, times(Y, lift));
}

function finiteHandoff(transfer, progress, material) {
  if (!FOUNTAIN_TRANSFERS.includes(transfer)) throw new RangeError("Select a registered handoff comparison");
  inRange(progress, 0, 1, "Handoff progress is bounded from zero to one");
  const half = carrierSize / 2;
  const raised = .04;
  const receive = marking.receivedFrame;
  const place = (degrees, lift) => transferPoint(marking.atCage, receive, degrees, lift);
  const clearance = location => location[1] - marking.radius - table.top;
  const upright = place(0, 0);
  const twisted = place(marking.halfTwist, 0);
  const atRibbon = Math.min(...lastSection.vertices.map(value => value[1]));
  const supportStart = course.at(-2);
  const footprint = lastSection.vertices.map(value => distance([value[0], table.top, value[2]], table.surface));
  const radialMargin = {
    rim: table.radius - Math.max(...footprint),
    bore: supportStart.point[0] - table.center[0] - table.bore,
  };
  const minExtent = receive.origin[1] - table.top;
  const carriedLocal = coordinates(marking.materialFrame.origin, marking.materialFrame.axes, marking.atCage);
  const scalarRadius = Math.hypot(carriedLocal[0], carriedLocal[1]);
  const alternative = {
    lift: raised, degrees: marking.halfTwist,
    markingMargin: minExtent + raised - scalarRadius - marking.radius,
    envelopeMargin: minExtent + raised - Math.hypot(half, half),
    returnedTwistedMargin: clearance(twisted),
    mounting: null, supportedReception: false, requires: "retained elevated carrier or a separately qualified receiver",
  };

  const approach = course.slice(-3);
  const approachFraction = Math.min(progress / .4, 1);
  const approached = approachFraction === 1;
  const handoffProgress = Math.max(0, (progress - .4) / .6);
  const lifted = transfer === "raised-half-twist";
  // Enter the comparison already above the face. Lifting a zero-clearance
  // envelope from the Table before turning would begin inside native stock.
  const lift = lifted ? raised * Math.min(approachFraction * 2, 1) : 0;
  const spin = transfer === "upright" ? 0 : marking.halfTwist * handoffProgress;
  const entering = approachFraction < .5;
  const sectionFrom = approach[entering ? 0 : 1];
  const sectionTo = approach[entering ? 1 : 2];
  const leg = entering ? approachFraction * 2 : approachFraction * 2 - 1;
  const frame = approached ? receive : {
    origin: mix(sectionFrom.point, sectionTo.point, leg), axes: [sectionTo.width, sectionTo.up, sectionTo.normal],
  };
  const moving = value => transferPoint(value, frame, spin, lift);
  const center = moving(marking.atCage);
  const phase = !approached ? "approaching" : progress === 1 ? "held for Inspectioning" :
    spin ? "turning" : "at supported Ribbon";
  return {
    id: route.id, approach: approach.map(section => section.point), ribbon: course.map(section => section.point),
    material, representative: {id: marking.sourceID, address: marking.address, cage: marking.atCage, radius: marking.radius,
      head: things["head-string"].anchor, tail: lastSection.point,
      leading: marking.leading, trailing: marking.trailing, loop: marking.upperLoop,
      stitching: {needle: things.needle, doll: things.doll, actualReceipt: null}},
    support: {planeY: table.top, ribbonLowY: atRibbon, margin: atRibbon - table.top,
      from: approach[1].vertices, terminal: lastSection.vertices, radialMargin, inherited: route.support},
    upright: {center: upright, margin: clearance(upright), halfTwist: 0},
    halfTwist: {center: twisted, margin: clearance(twisted), halfTwist: marking.halfTwist}, alternative,
    current: {transfer, progress, phase, point: center, center, frame, lift, angle: spin,
      leading: moving(marking.leading), trailing: moving(marking.trailing), loop: marking.upperLoop.map(moving),
      margin: approached ? clearance(center) : null, contact: approached,
      ribbonSupported: approached, elevatedCarrier: lifted, markingReceipt: null, relinquished: false},
    nativeRefusal: {station: route.nativeStation, ...route.nativeRefusal},
    qualification: "bounded finite representative · actual occupied passage and receipt HELD",
    actualReceipt: null,
  };
}

function bellowsGeometry(index, material) {
  if (!Number.isInteger(index) || !vamp.bellows.sections[index]) throw RangeError("Select a registered Bellows slice");
  const sections = vamp.bellows.sections.map(section => ({...section, material,
    materialSection: material ? outline(section.center, section.basis, carrierSize) : null}));
  return {...vamp.bellows, sections, current: sections[index], material,
    placement: "signed native section · computational readback · coupled optical mounting YELLOW"};
}

const ground = {
  zero: neutral.ground, worldZero: neutral.worldZero, atRest: things.landinging,
  holdingStand: {id: "THIS ONE GROUNDING HOLDING STAND", locality: neutral.ground, mountedContact: null},
  fromOneThroughZero: [neutral.seat, neutral.ground],
};
const landmarks = freeze({
  ground, seat: things.seat,
  issuing: {course: [neutral.ground, neutral.seat, neutral.contact, neutral.sacral, voice.neck, voice.mouth, voice.slate],
    cup: voice.rear, cloth: voice.cloth, collar: things.collar, hook: voice.hook, hookReserve: voice.budget,
    retainedPurchase: voice.retainedPurchase, cushion: neutral.contact, mixing: things.mixing, mountedAnatomy: null},
  harbor: {office: "Observationing Harbor · doorstep toward NINTH", locality: things["here-approaching"].anchor,
    groundward: neutral.ground, perch: offices.perch, installedMount: null},
  five: {stand: offices.tuple[1].stand, purchase: offices.wall[2],
    four: offices.tuple[0].stand, wall: things["longhouse-wall"], six: offices.tuple[2].stand,
    upOut: VAMP_SOURCES.coil.transitions[0].displacement},
  ceiling: vamp.ceiling,
  aperture: {glass: things.glass, seam: offices.lens, lowerCrossing: things["lower-crossing"]},
  lockings: {valve: route.valve, mixing: things.mixing, floor: things["gallery-floor"],
    door: things["gallery-door"], road: route.longhouse, mountedMechanism: null},
});

/** Signed, browser-local inspection using only the acknowledged A and B records. */
export function createFountainGeometry({prospective = null, standing = null, observed = null, waist = 0, regarding = {},
    slice = 0, transfer = "upright", transferProgress = 1} = {}) {
  const body = embodiedGeometry(waist, regarding);
  const proposal = backPlane(prospective, "PRETENDING FOR PRETENDING");
  const constituted = backPlane(standing, "PRETENDING FOR REAL");
  const retained = identity(standing);
  const candidate = identity(prospective);
  const particularSlice = observed ? structuredClone(observed) : retained ?? candidate;
  const A = {seat: body.seat, eye: body.eye, material: candidate ?? retained, plane: proposal ?? constituted,
    ...ray(body.eye, (proposal ?? constituted)?.from ?? VAMP_SOURCES.cross.center)};
  const B = {seat: body.seat, eye: body.eye, material: retained, prospective: candidate, prospectivePlane: proposal, plane: constituted,
    ...ray(body.eye, route.under), mappedRay: [route.under, constituted?.center ?? proposal?.center ?? table.receiver.anchor]};
  return freeze({revision: FOUNTAIN_GEOMETRY_SOURCES.revision, body, A: {...A, bearing: A.direction}, B: {...B, bearing: B.direction},
    backPlane: {prospective: proposal, constituted, overAcross: constituted?.outline ?? null},
    table, landmarks,
    joint: finiteHandoff(transfer, transferProgress, retained ?? candidate),
    bellows: bellowsGeometry(slice, particularSlice),
    coil: vamp.coil, footings: vamp.footings,
    actualPassage: false, actualReceipt: null,
  });
}

const gaugeReturn = (() => {
  const {fromThere, towardTwo, seatBack} = gaugeOffice.returnSection;
  const [lower, upper] = seatBack.bounds;
  const faceEntry = (from, toward, z) => {
    const fraction = (z - from[2]) / (toward[2] - from[2]);
    const point = mix(from, toward, fraction);
    const topGap = upper[1] - point[1];
    const edgeMargin = Math.min(point[0] - lower[0], upper[0] - point[0], point[1] - lower[1], topGap);
    return {from, toward, point, topGap, edgeMargin,
      interior: fraction >= 0 && fraction <= 1 && edgeMargin > 0};
  };
  const raised = [0, .1, 0];
  return freeze({stock: seatBack, fromThere: faceEntry(fromThere, towardTwo, lower[2]),
    fromTwo: faceEntry(towardTwo, fromThere, upper[2]),
    raisedControl: faceEntry(add(fromThere, raised), add(towardTwo, raised), lower[2])});
})();

/** FOUR reads one matched A04 address. Pivot changes the readback while the source stays fixed. */
export function fountainGaugeGeometry(pivot = 0, address = 12) {
  inRange(pivot, 0, 90, "Reference Arc pivot is bounded from 0° to 90°");
  const {gauge: {id, source, fixed, reading, references, threshold}} = FOUNTAIN_GEOMETRY_SOURCES;
  if (!reading.addresses.includes(address)) {
    throw new RangeError("Select a registered A04 angular address");
  }

  const center = table.surface;
  const axis = table.basis[0];
  const samples = references.map(({overlay, ...sample}) => ({...sample, points: overlay,
    pivoted: pivot === 0 ? overlay : overlay.map(value => turnAbout(value, center, axis, radians(pivot)))}));
  const reference = samples.find(sample => sample.bearing === 6);
  const from = reference.pivoted[address];
  const offset = sub(reference.points[address], center);
  const angle = degrees(Math.atan2(dot(offset, table.basis[1]), dot(offset, axis)));
  const readings = samples.map(sample => {
    const toward = sample.pivoted[address];
    return {bearing: sample.bearing, radius: distance(toward, center),
      delta: dot(sub(toward, from), norm(sub(from, center))), from, toward};
  });
  const station = {address, angle, reference: from, readings};

  return freeze({id, source, office: gaugeOffice, fixed, pivot, center, axis, samples, reference, station,
    returnInspection: gaugeReturn, thresholds: threshold, mount: null});
}

/** Smaller signed readback for the ordinary in-place inspection controls. */
export function fountainReadback(geometry) {
  const {body, A, B, backPlane, bellows, joint} = geometry;
  return {
    seat: body.seat, sacral: body.sacral, reach: body.reach,
    A: {ray: A.ray, material: A.material}, B: {ray: B.ray, mappedRay: B.mappedRay, material: B.material},
    prospective: backPlane.prospective && {from: backPlane.prospective.from, toward: backPlane.prospective.center,
      material: backPlane.prospective.material},
    constituted: backPlane.constituted && {from: backPlane.constituted.from, toward: backPlane.constituted.center,
      material: backPlane.constituted.material},
    bellows: {center: bellows.current.center, angle: bellows.current.angle, basis: bellows.current.basis},
    table: {top: joint.support.planeY, upright: joint.upright.margin, halfTwist: joint.halfTwist.margin,
      alternative: joint.alternative.envelopeMargin, contact: joint.current.contact},
    actualReceipt: null,
  };
}

/** Deliberately independent checks of geometry against the acknowledged appointment readbacks. */
export function verifyFountainGeometry(model, {prospective = null, standing = null} = {}) {
  const issues = [];
  if (!near(model?.body?.seat, neutral.seat) || !near(model?.A?.seat, neutral.seat) || !near(model?.B?.seat, neutral.seat) ||
      !near(model?.body?.sacral, neutral.sacral) || !equal(model?.body?.seatGeometry, things.seat.paths) ||
      !point(model?.body?.hips?.left) || !point(model?.body?.hips?.right) ||
      Math.abs(distance(model.body.hips.left, model.body.hips.right) - neutral.hipSpacing) > EPSILON) {
    issues.push("fixed Traversaling Seat or conjoint sacral HIP placement omitted or displaced");
  }
  if (!near(model?.table?.eye, VAMP_SOURCES.optical.table.point) || !near(model?.A?.eye, model?.B?.eye) ||
      !(model?.A?.bearing?.[1] > 0) || !(model?.B?.bearing?.[1] < 0)) {
    issues.push("independent seated A/B Regarding or invariant Table Camera replaced");
  }
  if (!equal(model?.backPlane?.prospective, backPlane(prospective, "PRETENDING FOR PRETENDING"))) {
    issues.push("prospective Back Plane missing or unchanged following a different WEDGING appointment");
  }
  if (!equal(model?.backPlane?.constituted, backPlane(standing, "PRETENDING FOR REAL")) ||
      !equal(model?.B?.material, identity(standing)) ||
      !equal(model?.backPlane?.overAcross, model?.backPlane?.constituted?.outline ?? null)) {
    issues.push("retained material, Standing or B source altered");
  }
  if (!equal(model?.bellows?.sections?.map(({center, basis, angle}) => ({center, basis, angle})),
      vamp.bellows.sections.map(({center, basis, angle}) => ({center, basis, angle}))) || model?.bellows?.mount !== null) {
    issues.push("registered Bellows planes omitted, reordered or replaced");
  }
  if (Math.abs((model?.joint?.upright?.margin ?? Infinity) - marking.uprightContact) > EPSILON ||
      Math.abs((model?.joint?.halfTwist?.margin ?? Infinity) - marking.halfTwistedContact) > EPSILON ||
      Math.abs((model?.joint?.support?.ribbonLowY ?? Infinity) - table.top) > EPSILON ||
      !(model?.joint?.alternative?.envelopeMargin > 0) || model?.joint?.alternative?.supportedReception !== false ||
      model?.joint?.nativeRefusal?.margin !== route.nativeRefusal.margin ||
      model?.joint?.nativeRefusal?.station !== route.nativeStation || model?.joint?.actualReceipt !== null) {
    issues.push("Table contact, twist comparison, native Pan refusal or independent receipt replaced");
  }
  if (!equal(model?.landmarks?.ceiling, landmarks.ceiling) || !equal(model?.landmarks?.harbor, landmarks.harbor) ||
      !equal(model?.landmarks?.five, landmarks.five)) issues.push("independent ceiling, Harbor or FIVE witnesses substituted");
  return issues;
}
