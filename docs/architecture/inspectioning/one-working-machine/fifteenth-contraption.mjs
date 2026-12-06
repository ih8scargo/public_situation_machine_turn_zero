import authority from "./fifteenth-contraption-authority.json" with {type: "json"};
import {createFountainGeometry, fountainGaugeGeometry} from "./fountain-geometry.mjs";
import {VAMP_SOURCES} from "./vamp-geometry.mjs";
import {FOURTEENTH_PERPENDICULAR} from "./fourteenth-geometry.mjs";

const epsilon = 1e-9;
function deepFreeze(value) {
  if (value && typeof value === "object" && !Object.isFrozen(value)) {
    for (const item of Object.values(value)) deepFreeze(item);
    Object.freeze(value);
  }
  return value;
}
const {table, cross, crossing, profile, pan, pedal, camera, valve, nativeRefusal} = deepFreeze(authority);
export const FIFTEENTH_CONTRAPTION_REVISION = authority.revision;
const nativeOptics = VAMP_SOURCES.optical;
const dimensions = [profile.width / 2, profile.thickness / 2, profile.representativeLength / 2];
const halfHeightAtPitch = (dimensions[1] + dimensions[2]) / Math.SQRT2;
const verticalTravel = table.surface[1] - table.underside + 2 * halfHeightAtPitch;
const delta = [0, -verticalTravel, verticalTravel];
const terminal = [pedal.shoeAnkle[0], pan.high[1] + pedal.halfThickness, (pan.low[2] + pan.high[2]) / 2];
const halfDepth = Math.abs(pedal.shoeToe[2] - pedal.shoeAnkle[2]) / 2;
const step = [pedal.halfWidth, pedal.halfThickness, halfDepth];
const archivedFooting = VAMP_SOURCES.coil.footings[0];
const inheritedHandoff = createFountainGeometry({transfer: "raised-half-twist"}).joint.alternative;

const plus = (p, q) => p.map((value, index) => value + q[index]);
const minus = (p, q) => p.map((value, index) => value - q[index]);
const times = (p, factor) => p.map(value => value * factor);
const lerp = (p, q, part) => plus(p, times(minus(q, p), part));
const radial = p => Math.hypot(p[0] - table.surface[0], p[2] - table.surface[2]);
const close = points => [...points, points[0]];
const degrees = angle => angle * Math.PI / 180;

const orderedSquare = (center, half, u, v) => close([
  plus(center, plus(times(u, -half), times(v, -half))),
  plus(center, plus(times(u, half), times(v, -half))),
  plus(center, plus(times(u, half), times(v, half))),
  plus(center, plus(times(u, -half), times(v, half))),
]);

const sides = [-1, 1];
const signs = sides.flatMap(x => sides.flatMap(y => sides.map(z => [x, y, z])));
const edges = signs.flatMap((from, i) => signs.flatMap((toward, j) =>
  j > i && from.filter((value, axis) => value !== toward[axis]).length === 1 ? [[i, j]] : []));
const box = (origin, half, rotation = p => p) =>
  signs.map(sign => plus(origin, rotation(sign.map((side, axis) => side * half[axis]))));
const wires = vertices => edges.map(pair => pair.map(index => vertices[index]));
const aroundX = (p, angle) => [p[0], p[1] * Math.cos(angle) - p[2] * Math.sin(angle),
  p[1] * Math.sin(angle) + p[2] * Math.cos(angle)];
const aroundY = (p, angle) => [p[0] * Math.cos(angle) + p[2] * Math.sin(angle), p[1],
  -p[0] * Math.sin(angle) + p[2] * Math.cos(angle)];

const circle = (center, radius) => close(Array.from({length: 48}, (_, index) => {
  const angle = index * 2 * Math.PI / 48;
  return [center[0] + radius * Math.cos(angle), center[1], center[2] + radius * Math.sin(angle)];
}));

const inRange = (value, lower, upper) => typeof value === "number" && Number.isFinite(value)
  && lower - epsilon <= value && value <= upper + epsilon;

const nativeDirection = minus(nativeRefusal.toward, nativeRefusal.from);
const nativeEntry = (pan.low[1] - nativeRefusal.from[1]) / nativeDirection[1];
const nativeEntryPoint = lerp(nativeRefusal.from, nativeRefusal.toward, nativeEntry);
const nativeBottomFaceInterference = inRange(nativeEntry, 0, 1) &&
  inRange(nativeEntryPoint[0], pan.low[0], pan.high[0]) &&
  inRange(nativeEntryPoint[2], pan.low[2], pan.high[2]);
const verifiedNativeRefusal = {
  ...nativeRefusal,
  replay: {body: nativeRefusal.id, profile, entry: nativeEntryPoint, side: "Seat Pan underside",
    signedTravel: nativeEntryPoint[1] - nativeRefusal.toward[1], admitted: !nativeBottomFaceInterference},
};

/** An exact plane intersection of all finite carrier edges in the named chart. */
export function sectionFifteenthStock(vertices, y) {
  const points = [];
  const insert = p => {
    if (!points.some(point => Math.hypot(...minus(point, p)) < epsilon)) points.push(p);
  };
  for (const [from, toward] of wires(vertices)) {
    const f = from[1] - y;
    const t = toward[1] - y;
    if (Math.abs(f) < epsilon) insert(from);
    if (Math.abs(t) < epsilon) insert(toward);
    if (f * t < 0) insert(lerp(from, toward, f / (f - t)));
  }
  if (points.length < 3) return points;
  const center = times(points.reduce(plus, [0, 0, 0]), 1 / points.length);
  return points.sort((a, b) =>
    Math.atan2(a[2] - center[2], a[0] - center[0]) - Math.atan2(b[2] - center[2], b[0] - center[0]));
}

/** Bound the whole swept oriented box against the cylindrical bore. For a
 * linear centerline, convexity bounds radial offset by its two endpoints.
 * Rotation preserves each material vertex's distance from the center. */
export function measureFifteenthSweep({from, toward, half = dimensions} = {}) {
  if (![from, toward, half].every(value => Array.isArray(value) && value.length === 3 &&
      value.every(Number.isFinite)) || half.some(value => value <= 0)) {
    return {clear: false, reason: "Missing signed finite stock"};
  }
  const shapeRadius = Math.hypot(...half);
  const maximumCenterRadius = Math.max(radial(from), radial(toward));
  const margin = table.bore - maximumCenterRadius - shapeRadius;
  return {shapeRadius, maximumCenterRadius, margin, clear: margin > epsilon,
    mountedSupport: false, receipt: null};
}

/** The upper Seat Pan receives one appointed finite pedal in the terminal
 * posture. A missed face, other stock, reverse approach, or overtravel refuses.
 * The original Ribbon interference is a separate prohibited specimen. */
export function evaluateFifteenthPedal({
  part, id = pedal.id, receiver = pan.id, offset = [0, 0, 0], bearing = pedal.bearing,
} = {}) {
  if (!inRange(part, 0, 1)) return {contact: false, refused: true, reason: "Unqualified overtravel"};
  if (id !== pedal.id || receiver !== pan.id) {
    return {contact: false, refused: true, reason: "Unappointed contacting Thing or receiving Pan"};
  }
  if (!Array.isArray(bearing) || bearing.length !== 3 ||
      !pedal.bearing.every((value, axis) => value === bearing[axis])) {
    return {contact: false, refused: true, reason: "Opposite or substituted contact Bearing"};
  }
  if (!Array.isArray(offset) || offset.length !== 3 || !offset.every(Number.isFinite)) {
    return {contact: false, refused: true, reason: "Missing finite pedal position"};
  }
  const rest = minus(plus(terminal, offset), delta);
  const origin = plus(rest, times(delta, part));
  const stock = box(origin, step);
  const contactPoint = [origin[0], origin[1] - step[1], origin[2]];
  const separation = contactPoint[1] - pan.high[1];
  const footprintMargin = Math.min(
    contactPoint[0] - step[0] - pan.low[0], pan.high[0] - contactPoint[0] - step[0],
    contactPoint[2] - step[2] - pan.low[2], pan.high[2] - contactPoint[2] - step[2],
  );
  const completed = Math.abs(part - 1) < epsilon;
  const contact = completed && Math.abs(separation) < epsilon && footprintMargin >= 0;
  const refused = separation < -epsilon || (completed && !contact);
  return {id, receiver, rest, terminal: plus(terminal, offset), origin, contactPoint, separation,
    bearing: times(pedal.bearing, 1 / Math.SQRT2), stroke: Math.hypot(...delta), travel: Math.hypot(...delta) * part,
    displacement: delta, stock, footprintMargin, contact, refused,
    reason: refused ? "Finite occupied pedal missed the appointed upper face" : null};
}

const phaseTravel = {
  rest: 0, pivoting: 0, crossing: halfHeightAtPitch / verticalTravel, under: 1, upstanding: 1,
};
const phaseLabel = {
  rest: "AT REST", pivoting: "PIVOTING UPON THE TABLE", crossing: "DOWN THROUGH THE CROSSING",
  under: "FROM DOWN UNDER FOR PROJECTIONING", upstanding: "REGARDING THE UPSTANDING EXTENT",
};
const phaseNames = {pivot: "pivoting", "down-under": "under"};

function basisImage(point, basis) {
  return point.reduce((image, value, axis) => plus(image, times(basis[axis], value)), [0, 0, 0]);
}

/** Transport the native TWO plane through the appointed proper −90° transform.
 * The FOUR chart is retained independently, including its original center. */
export function projectFifteenthCross(point) {
  return plus(table.surface, basisImage(minus(point, VAMP_SOURCES.cross.center), FOURTEENTH_PERPENDICULAR.rotation));
}

export function returnFifteenthCross(point) {
  return plus(VAMP_SOURCES.cross.center, basisImage(minus(point, table.surface), FOURTEENTH_PERPENDICULAR.inverse));
}

/** One native composition gives both the fixed regarding frame and changing
 * PRETEND section. Election of a Regarding has no custody consequence. */
export function composeFifteenthContraption({
  phase = "rest", material = null, progress = null, gaugeAddress = 12, regarding = "section",
  valveClosed = false, bellowsSlice = 0,
} = {}) {
  phase = phaseNames[phase] ?? phase;
  if (!Object.hasOwn(phaseTravel, phase)) throw new RangeError("Unknown Fifteenth contraption posture.");
  const part = progress ?? phaseTravel[phase];
  if (!inRange(part, 0, 1)) throw new RangeError("The Fifteenth PRETEND stroke runs from zero to first contact.");
  if (phase === "crossing" ? part <= 0 || part >= 1 : part !== phaseTravel[phase]) {
    throw new RangeError("The signed stroke does not agree with the elected posture.");
  }
  const pivoting = phase !== "rest";
  const pitch = pivoting ? degrees(45) : 0;
  const yaw = pivoting ? 0 : degrees(45);
  const lineFrom = plus(table.surface, [0, halfHeightAtPitch, 0]);
  const lineToward = plus(lineFrom, delta);
  const origin = pivoting ? lerp(lineFrom, lineToward, part) :
    plus(table.surface, [0, dimensions[1], 0]);
  const transform = point => aroundX(aroundY(point, yaw), pitch);
  const stock = box(origin, dimensions, transform);
  const length = transform([0, 0, dimensions[2]]);
  const lineEnds = [minus(origin, length), plus(origin, length)];
  const intersect = sectionFifteenthStock(stock, table.surface[1]);
  const wholeSweep = measureFifteenthSweep({from: lineFrom, toward: lineToward});
  const identity = material ? structuredClone(material) : null;
  const line = {
    id: "contraption-line", origin, center: origin, points: lineEnds, stock, material: identity,
    turn: pivoting ? authority.bearing.rotationDegrees : null,
    bearing: pivoting ? FOURTEENTH_PERPENDICULAR.down : times(length, 1 / dimensions[2]),
    receivingBearing: FOURTEENTH_PERPENDICULAR.up,
    depth: origin[1] - table.surface[1],
    upstandingExtent: Math.max(0, ...stock.map(point => point[1] - table.surface[1])),
    under: stock.every(point => point[1] <= table.underside + epsilon),
  };
  const fixedCross = {
    ...cross,
    center: projectFifteenthCross(VAMP_SOURCES.cross.center),
    basis: VAMP_SOURCES.cross.basis.map(axis => basisImage(axis, FOURTEENTH_PERPENDICULAR.rotation)),
    corners: VAMP_SOURCES.cross.corners.map(projectFifteenthCross),
    native: VAMP_SOURCES.cross,
    retainedHere: VAMP_SOURCES.crossing,
    mountQualified: false,
  };
  const cob = {
    id: "AI:cob",
    nativeTableReference: [6, 4, -2],
    origin,
    stock,
    material: identity,
    upstandingExtent: line.upstandingExtent,
    inheritedOffice: "Same bounded COB carrier through the Table gap",
  };
  const operated = {...crossing, source: cross.id, plane: table.surface,
    normal: table.basis[2], line: lineEnds, through: pivoting && part > 0 && intersect.length >= 3,
    section: intersect, retainedId: identity?.id ?? identity?.term ?? null, material: identity,
    qualifiedOccupiedPassage: false};
  const gap = {id: "table-gap", center: table.surface, radius: table.bore, depth: verticalTravel,
    radialMargin: wholeSweep.margin, sweep: wholeSweep, tableThickness: table.surface[1] - table.underside};
  const movingPedal = evaluateFifteenthPedal({part});
  const valveState = {
    ...valve, closed: Boolean(valveClosed || movingPedal.contact), receivedContact: movingPedal.contact,
    cause: movingPedal.contact ? pedal.id : valveClosed ? "retained closure" : null,
    receipt: null, issued: false, wouldAutomaticallyReopen: false,
  };
  const idealPad = archivedFooting.platform[1][0] - archivedFooting.platform[0][0];
  const padOrigin = [origin[0], Math.min(...stock.map(point => point[1])), origin[2]];
  const footing = {
    id: archivedFooting.id, native: archivedFooting, origin: padOrigin,
    platform: orderedSquare(padOrigin, idealPad / 2, table.basis[0], table.basis[1]),
    mounted: false, relinquished: false, elevatedHandoff: inheritedHandoff,
    footprintMargin: idealPad / 2 - Math.max(...stock.map(point =>
      Math.max(Math.abs(point[0] - padOrigin[0]), Math.abs(point[2] - padOrigin[2])))),
  };
  const optics = {
    tableCamera: camera,
    snail: nativeOptics.snail,
    human: nativeOptics.human,
    humanRay: {id: "human-regarding-ray", from: nativeOptics.human.point, toward: table.surface},
    illumination: nativeOptics.light,
    main: nativeOptics.main,
    pretend: nativeOptics.pretend,
    pretendPretend: {id: "AI:pp-computer", point: [6, 1.5, -2], toward: table.surface,
      office: "PRETEND PRETEND Projectioning-er", exactInstalledLight: null},
    glass: {id: "AI:glass", highZ: -1.025, lowZ: -1.034},
  };
  const gauge = fountainGaugeGeometry(0, gaugeAddress);
  const bellows = nativeOptics.bellows.sections[bellowsSlice];
  if (!bellows) throw new RangeError("Select a registered Bellows Sectioning.");
  const depth = {
    section: intersect,
    material: identity,
    actual: lineEnds,
    projected: lineEnds.map(point => [point[0], table.surface[1], point[2]]),
    upstandingExtent: line.upstandingExtent,
    registeredBellows: {id: nativeOptics.bellows.id, ...bellows, slice: bellowsSlice, material: identity},
  };
  const shoeCases = [
    {id: "table-camera", steady: table.datum, alongside: camera.origin,
      medium: [table.surface, camera.origin], bearing: camera.direction},
    {id: "table-cross", steady: table.surface, alongside: fixedCross.center,
      medium: fixedCross.corners, bearing: table.basis[2]},
    {id: "crossing-footing", steady: fixedCross.center, alongside: archivedFooting.contact,
      medium: [lineFrom, lineToward], bearing: line.bearing},
    {id: "pedal-seat-pan", steady: pan.high, alongside: movingPedal.contactPoint,
      medium: [movingPedal.rest, movingPedal.terminal], bearing: movingPedal.bearing},
  ];
  const panCenter = lerp(pan.low, pan.high, .5);
  const panHalf = times(minus(pan.high, pan.low), .5);
  const tableOutline = circle(table.surface, table.radius);
  const path = (id, type, paths) => ({id, type, paths});
  const paths = [
    path("table", "table", [tableOutline]),
    path("table-gap", "gap", [circle(table.surface, table.bore), circle([table.surface[0], table.underside, table.surface[2]], table.bore)]),
    path("projectioning-cross", "cross", [close(fixedCross.corners)]),
    path("projectioning-crossing", "crossing", [lineEnds, ...(intersect.length > 2 ? [close(intersect)] : [])]),
    path("contraption-line", "line", wires(stock)),
    path("table-camera", "camera", [[camera.origin, camera.toward]]),
    path("restep-pedal", "pedal", wires(movingPedal.stock)),
    path("seat-pan", "pan", wires(box(panCenter, panHalf))),
    path("pedal-track", "track", [[movingPedal.rest, movingPedal.terminal]]),
    path("pedal-contact", "contact", movingPedal.contact ? [[movingPedal.contactPoint]] : []),
    path("rounding-footing", "support", [footing.platform]),
    path("human-regarding-ray", "regarding", [[optics.humanRay.from, optics.humanRay.toward]]),
    path("projectioning-light", "light", [[optics.illumination.from, optics.illumination.toward]]),
    path("snail-house-eye", "optical", [[optics.snail.point]]),
    path("pretend-pretend-projectioner", "optical", [[optics.pretendPretend.point, optics.pretendPretend.toward]]),
    path("groundward-selectioning-valve", "valve", [[nativeRefusal.toward]]),
    path("native-seat-pan-refusal", "refusal", [[nativeRefusal.from, nativeRefusal.hit, nativeRefusal.toward]]),
  ];
  return {
    revision: authority.revision, source: authority.source, phase, label: phaseLabel[phase], regarding,
    table, cross: fixedCross, crossing: operated, gap, camera, optics, line, cob, footing, pedal: movingPedal,
    valve: valveState, nativeRefusal: verifiedNativeRefusal, shoeCases, gauge: {...gauge, posture: depth}, paths,
    standing: {
      appointment: "Established Fifteenth constitutional offices",
      mathematics: "Signed bounded PRETEND envelope, section and contact comparison",
      implementation: "One composition with exact invariant camera and native negative",
      support: "Occupied installed fit, receiving support and relinquishment unqualified",
      authority: "Regarding and computational PRETEND; actual acquisition and receipt HELD",
    },
  };
}
