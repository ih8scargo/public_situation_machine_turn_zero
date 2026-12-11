import source from "./fourteenth-geometry-authority.json" with {type: "json"};
import measurements from "../machine-atlas/third/measurements.json" with {type: "json"};
import {createFountainGeometry, FOUNTAIN_GEOMETRY_SOURCES} from "./fountain-geometry.mjs";
import {createVampGeometry, VAMP_SOURCES} from "./vamp-geometry.mjs";
import {add, cross, distance, dot, norm, sub, times, yaw} from "./model.mjs";

function freeze(value) {
  if (value && typeof value === "object" && !Object.isFrozen(value)) {
    Object.values(value).forEach(freeze);
    Object.freeze(value);
  }
  return value;
}

const {bearings, landing, seam, barring, enclosure, table, controls} = freeze(source);
const X = [1, 0, 0];
const UP = landing.groundNormal;
const Z = seam.normal;
const EPSILON = 1e-9;
const PHASES = new Set(["rest", "readying", "pulled", "selected", "within", "approaching",
  "clasped", "unclasped", "common-onward"]);
const OPEN_PHASES = new Set(["selected", "within", "approaching", "clasped", "unclasped", "common-onward"]);
const CLOSE_PHASES = new Set(["clasped", "unclasped", "common-onward"]);
const neutral = FOUNTAIN_GEOMETRY_SOURCES.body;
const nativeSide = createVampGeometry();
const doorSource = measurements.reinspection.roomings;
const CARD_STANDINGS = Object.freeze({
  appointment: "appointed", mathematical: "exercised", implementation: "composed browser witness",
  occupiedSupport: "not qualified for material passage", consequentialAuthority: "held",
});

const finitePoint = (value, dimension = 3) => Array.isArray(value) && value.length === dimension && value.every(Number.isFinite);
const near = (a, b) => finitePoint(a) && finitePoint(b) && distance(a, b) <= EPSILON;
const mix = (a, b, amount) => add(a, times(sub(b, a), amount));
const unitBetween = (a, b) => norm(sub(b, a));
const loop = points => [...points, points[0]];
const ray = (from, toward) => ({from, toward, direction: unitBetween(from, toward), path: [from, toward]});
const vec = (u, v, n, [a, b, c]) => add(times(u, a), add(times(v, b), times(n, c)));
const place = ({origin, basis}, offsets) => add(origin, vec(...basis, offsets));
const coordinates = ({origin, basis}, point) => basis.map(axis => dot(sub(point, origin), axis));

export const FOURTEENTH_GEOMETRY_REVISION = source.revision;

function polygonSquare({origin, basis}, side) {
  const half = side / 2;
  return [[-half, -half, 0], [half, -half, 0], [half, half, 0], [-half, half, 0]]
    .map(point => place({origin, basis}, point));
}

/** Array of image basis vectors for the exact proper rotation, with retained +X. */
export const FOURTEENTH_PERPENDICULAR = Object.freeze({
  down: Object.freeze(norm(bearings.down)),
  up: Object.freeze(norm(bearings.up)),
  transverse: Object.freeze([...bearings.transverse]),
  rotation: Object.freeze([[1, 0, 0], [0, 0, -1], [0, 1, 0]].map(Object.freeze)),
  inverse: Object.freeze([[1, 0, 0], [0, 0, 1], [0, -1, 0]].map(Object.freeze)),
  angle: bearings.rotationDegrees,
  inverseAngle: bearings.inverseDegrees,
});

export function examineFourteenthBearing(rotation) {
  if (!Array.isArray(rotation) || rotation.length !== 3 || !rotation.every(axis => finitePoint(axis))) {
    return {ok: false, reason: "Incomplete signed bearing basis"};
  }

  const {down, up, transverse} = FOURTEENTH_PERPENDICULAR;
  const proper = near(cross(rotation[0], rotation[1]), rotation[2]);
  const orthonormal = rotation.every((axis, index) =>
    rotation.every((other, second) => Math.abs(dot(axis, other) - Number(index === second)) <= EPSILON));
  if (!proper || !orthonormal) return {ok: false, reason: "Reflected or non-rigid signed bearing basis"};

  const image = vec(...rotation, down);
  if (!near(rotation[0], transverse) || !near(image, up)) {
    return {ok: false, reason: "Wrong transverse bearing or DOWN-to-UP direction", image};
  }
  return {ok: true, image, determinant: dot(cross(rotation[0], rotation[1]), rotation[2])};
}

function circle(origin, radius) {
  return Array.from({length: 64}, (_, index) => {
    const angle = index / 64 * 2 * Math.PI;
    return add(origin, [radius * Math.cos(angle), 0, radius * Math.sin(angle)]);
  });
}

function signedRoom(selection) {
  const raw = typeof selection === "string" ? selection : selection?.id;
  if (!raw) return null;
  const canonical = /^door-([1-8])$/.test(raw) ? `ROOMING/0${raw.at(-1)}` : raw;
  const room = doorSource.find(candidate => candidate.id === canonical);
  if (!room) throw new RangeError("Unknown signed ROOMING WEDGING");
  return room;
}

function gallery() {
  const eyeGround = landing.center;
  const setback = 4.6;
  const width = .84;
  const height = 2.05;
  const inNativeVolume = point => point.every((value, axis) => value >= enclosure.low[axis] && value <= enclosure.high[axis]);
  const doors = doorSource.map(door => {
    const {id, u: bearing, angle, first, edge, seam: threshold} = door;
    const center = add(eyeGround, times(bearing, setback));
    const across = norm(cross(UP, bearing));
    const basis = [across, UP, bearing];
    const corners = [[-width / 2, 0, 0], [width / 2, 0, 0], [width / 2, height, 0], [-width / 2, height, 0]]
      .map(offset => place({origin: center, basis}, offset));
    return {id, angle, bearing, origin: eyeGround, center, first, edge, threshold, corners, basis};
  });
  const corners = doors.map(({bearing}, index) => {
    const next = doors[(index + 1) % doors.length].bearing;
    return add(eyeGround, times(add(bearing, next), setback / (1 + dot(bearing, next))));
  });
  const conflicts = doors.filter(door => !door.corners.every(inNativeVolume)).map(door => door.id);
  return {doors, flooring: loop(corners), setback, width, height, fittedJambs: false,
    conflicts, nativeCommonEnvelope: conflicts.length === 0 && corners.every(inNativeVolume),
    nativeAddress: "measurements.json#/reinspection/roomings",
    derivation: "bounded SIX-to-SEVEN receiving envelope, preserving the native signed bearings"};
}

function hereAndNext(phase, room, time) {
  const isOpen = Boolean(room && OPEN_PHASES.has(phase));
  const slideSpan = seam.center[2] - seam.comparisonFrom[2];
  // Translation keeps the Ground contact on the same TOP FACE in every pose.
  const slide = isOpen ? slideSpan : 0;
  const basis = [X, times(Z, -1), UP];
  const origin = add(landing.center, times(landing.outward, slide));
  const corners = polygonSquare({origin, basis}, landing.side);
  const here = {id: landing.hereId, approachingId: landing.hereApproach, origin, center: origin, basis, corners,
    diagonal: [corners[3], corners[1]], side: landing.side, time: time.here,
    topFace: {id: "constitutional:HERE/top", origin, normal: basis[2], corners, support: landing.center,
      office: "The appointed Ground FROM which the Traversaling Seat stands UP ONE"},
    slide: {from: landing.center, toward: origin, direction: landing.outward, extent: slide, room: room?.id ?? null}};

  // The moved FACE is compared on MY SIDE in an optical receiving chart. A
  // projected copy may face the Glass without turning the physical seat support.
  const receivingRotation = FOURTEENTH_PERPENDICULAR.inverse;
  const presentedBasis = basis.map(axis => vec(...receivingRotation, axis));
  const faceOrigin = isOpen ? seam.comparisonFrom : seam.center;
  const presentedCorners = polygonSquare({origin: faceOrigin, basis: presentedBasis}, landing.side);
  here.receivingFace = {id: here.topFace.id, sourceBasis: basis, source: here.topFace.origin,
    origin: faceOrigin, basis: presentedBasis, corners: presentedCorners, viewingNormal: times(Z, -1),
    diagonal: [presentedCorners[3], presentedCorners[1]], rotation: receivingRotation,
    inverse: FOURTEENTH_PERPENDICULAR.rotation, facing: "MY SIDE of the monitor Glass",
    depthFromGlass: seam.center[2] - faceOrigin[2], belowCentreRetainsGround: true};

  const nextBasis = [X, ...basis.slice(1).map(axis => vec(...FOURTEENTH_PERPENDICULAR.rotation, axis))];
  const nextOrigin = add(landing.center, landing.nextRise);
  const next = {id: landing.nextId, approachingId: landing.nextApproach, origin: nextOrigin,
    center: nextOrigin, basis: nextBasis, time: time.next, side: landing.side,
    corners: polygonSquare({origin: nextOrigin, basis: nextBasis}, landing.side), received: false};
  const zeroeth = {id: landing.zeroeth, ...ray(here.center, next.center), through: landing.id,
    invariantPurchase: landing.center};
  const through = {id: landing.id, center: landing.center, radius: landing.radius,
    nativeRadius: landing.historicRadius, path: loop(circle(landing.center, landing.radius)),
    from: here.id, toward: next.id, zeroeth, time, scope: "Appointed EIGHT-diameter Groundward Standing"};
  return {here, next, through, isOpen};
}

export function hereFacePoint(here, supportPoint) {
  const {origin, rotation, source} = here.receivingFace;
  return add(origin, vec(...rotation, sub(supportPoint, source)));
}

export function hereSupportPoint(here, facePoint) {
  const {origin, inverse, source} = here.receivingFace;
  return add(source, vec(...inverse, sub(facePoint, origin)));
}

/** R05 diagonal lies directly up/down in the centered Flat, in extent units.
 * The returned ordinate is positive DOWN, as for the ordinary screen. */
export function centeredFourteenthPoint(point, here = null) {
  const reference = here?.receivingFace ?? {origin: seam.center, basis: [X, UP, Z],
    diagonal: [[1, 4.4, -1], [5, .4, -1]]};
  const down = unitBetween(...reference.diagonal);
  const right = norm(cross(down, reference.basis[2])).map(value => -value);
  const relative = sub(point, reference.origin);
  return [dot(relative, right), dot(relative, down)];
}

function openingFace(isOpen, room, projected) {
  const from = barring.from;
  const toward = barring.toward;
  const center = mix(from, toward, .5);
  // The inherited bar is a signed line. This bounded face section gives its
  // independent inscription a surface without inferring a manufactured mount.
  const halfHeight = .04;
  const face = [add(from, [0, -halfHeight, 0]), add(from, [0, halfHeight, 0]),
    add(toward, [0, halfHeight, 0]), add(toward, [0, -halfHeight, 0])];
  const inscription = [add(center, [-.13, 0, 0]), add(center, [.13, 0, 0])];
  const camera = VAMP_SOURCES.optical.snail;
  const bellows = nativeSide.bellows.sections[0];
  const openingSection = bellows.corners;
  const jaw = isOpen ? [[openingSection[0], openingSection[1]], [openingSection[3], openingSection[2]]] : [];


  return {
    bar: {id: barring.id, line: [from, toward], center, hereFace: {id: barring.hereFace,
      polygon: face, normal: barring.hereNormal, inscription, text: "HERE", fitted: false}},
    opening: {id: seam.nearAperture, open: isOpen, room: room?.id ?? null, center: seam.center,
      camera, jaw, framing: isOpen ? openingSection : [], eyeLine: [projected.origin, camera.point],
      bar: barring.hereFace, seam: seam.id, mountedClearance: false, consequentialEffect: null},
  };
}

function volumeAssignment() {
  const {low, high, splitZ, glassZ} = enclosure;
  const side = position => position[2] < splitZ - EPSILON ? "HERE"
    : position[2] > splitZ + EPSILON ? "OVER ACROSS" : "division";
  const glassSide = position => position[2] < glassZ - EPSILON ? "MY SIDE"
    : position[2] > glassZ + EPSILON ? "beyond Glass" : "Glass";
  const width = high[0] - low[0];
  const height = high[1] - low[1];
  const hereDepth = splitZ - low[2];
  const thereDepth = high[2] - splitZ;
  const here = {name: "FOUR HERE", low, high: [high[0], high[1], splitZ], depth: hereDepth,
    volume: width * height * hereDepth, outward: Z};
  const across = {name: "FOUR TOWARD HERE FROM OVER ACROSS", low: [low[0], low[1], splitZ], high,
    depth: thereDepth, volume: width * height * thereDepth, towardHere: times(Z, -1)};
  const seats = {A: {position: nativeSide.A.seat, half: side(nativeSide.A.seat), glass: glassSide(nativeSide.A.seat)},
    B: {position: nativeSide.B.seat, half: side(nativeSide.B.seat), glass: glassSide(nativeSide.B.seat)}};
  const receiver = {position: table.receiver, half: side(table.receiver), glass: glassSide(table.receiver)};
  return {id: enclosure.id, here, across, seats, receiver, splitZ, glassZ, directedSource: landing.hereId,
    correspondence: {A: nativeSide.A, B: nativeSide.B, reflectZ: nativeSide.seam.mirrorPlane.worldZ,
      materialTransform: "separately qualified", signedPartition: "Z"}};
}

function embodiedHuman(waist, regarding, fountain) {
  const wholeWaist = point => add(neutral.sacral, yaw(sub(point, neutral.sacral), waist));
  const landmarks = Object.fromEntries(Object.entries(neutral.landmarks).map(([key, point]) =>
    [key, /seat$|ankle$|toe$/i.test(key) ? point : wholeWaist(point)]));
  const pairs = [["Lseat", "Lhip"], ["Rseat", "Rhip"], ["Lhip", "Rhip"], ["Lhip", "Lknee"], ["Rhip", "Rknee"],
    ["Lknee", "Lankle"], ["Rknee", "Rankle"], ["Lankle", "Ltoe"], ["Rankle", "Rtoe"], ["hip", "chest"],
    ["Lshoulder", "Rshoulder"], ["chest", "neck"], ["neck", "head"], ["Lshoulder", "Lelbow"],
    ["Rshoulder", "Relbow"], ["Lelbow", "Lwrist"], ["Relbow", "Rwrist"], ["Lwrist", "Lfingers"], ["Rwrist", "Rfingers"]];
  const appendages = pairs.map(([from, toward]) => [landmarks[from], landmarks[toward]]);
  const issue = fountain.landmarks.issuing;
  return {...fountain.body, regarding: {...fountain.body.regarding, input: regarding},
    upOne: {from: landing.center, toward: landing.seat, bearing: UP}, landmarks, appendages,
    purchase: {center: neutral.sacral, fixed: true, supports: [landmarks.Lseat, landmarks.Rseat]},
    shoulders: {left: landmarks.Lshoulder, right: landmarks.Rshoulder},
    gripping: {left: landmarks.Lfingers, right: landmarks.Rfingers, coupling: "independent"},
    pointable: {id: VAMP_SOURCES.optical.pointing.id, ...fountain.body.reach},
    rays: {regarding: fountain.body.regarding, appointmenting: fountain.body.reach, light: VAMP_SOURCES.optical.light},
    issue: {cup: issue.cup, collar: issue.collar, cushion: issue.cushion, mixing: issue.mixing,
      voice: [landmarks.mouth, landmarks.neck, issue.cup], course: issue.course},
    supportingStock: "signed native Seat and composed body; fitted linkage remains separate"};
}

function ribbonRoute(fountain, embodied) {
  const {down, up, transverse, rotation, inverse} = FOURTEENTH_PERPENDICULAR;
  const liveStrings = nativeSide.strings;
  const exactJoint = liveStrings[0].points.at(-1);
  const departure = liveStrings[1].points.at(-1);
  const toTable = fountain.joint.ribbon;
  const receiver = fountain.backPlane.prospective?.center ?? table.receiver;
  const bendExit = add(departure, times(up, .25));
  const visible = [embodied.landmarks.mouth, seam.comparisonFrom, ...liveStrings[0].points.slice(1),
    ...liveStrings[1].points.slice(1), bendExit, ...toTable, receiver];
  const material = fountain.A.material;
  return {
    id: "fourteenth:issuing-ribbon", source: material?.source ?? null, material, origin: seam.center,
    head: fountain.joint.representative.head, tail: fountain.joint.representative.tail,
    nearAperture: seam.nearAperture, course: visible,
    appointed: {down, up, transverse, rotation, inverse, joint: exactJoint},
    incoming: liveStrings[0], outgoing: liveStrings[1], bend: [departure, bendExit, toTable[0]],
    receiver: {id: table.receiverId, position: receiver},
    supports: fountain.joint.support, terminal: {upright: fountain.joint.upright,
      halfTwist: fountain.joint.halfTwist, elevated: fountain.joint.alternative},
    actualPassage: false, receipt: null, scope: "Prospective visual course assembled from exact inherited sections",
  };
}

function steadyShoe(landings) {
  const section = nativeSide.coil.sections[12];
  const {shoeWidth, shoeReceiverWidth, shoeOffset} = controls;
  const centeredMargin = (shoeReceiverWidth - shoeWidth) / 2;
  return {
    name: "STEADY PLUS STEADY MEDIUM SHOE CASE", lanterning: 2,
    steady: {id: landings.here.id, origin: landings.here.topFace.support, bearing: landings.here.topFace.normal},
    alongside: {id: nativeSide.footings[0].id, origin: nativeSide.footings[0].point, transverse: section.width},
    medium: {from: neutral.sacral, toward: seam.center, measure: distance(neutral.sacral, seam.center),
      source: "constitutional origin registration · retained seated-to-monitor comparison"},
    cases: [
      {from: "AI:groundward-zero", toward: "AI:seat", steady: landings.through.id,
        alongside: landings.here.topFace.id, medium: "UP ONE", bearing: UP},
      {from: landings.here.id, toward: landings.next.id, steady: landings.through.id,
        alongside: landings.here.topFace.id, medium: landings.through.zeroeth.id,
        bearing: landings.through.zeroeth.direction},
      {from: VAMP_SOURCES.cross.id, toward: VAMP_SOURCES.crossing.id, steady: VAMP_SOURCES.cross.center,
        alongside: VAMP_SOURCES.crossing.center, medium: "bound signed WEDGING address", bearing: FOURTEENTH_PERPENDICULAR.transverse},
      {from: section.id, toward: nativeSide.footings[0].id, steady: section.point,
        alongside: nativeSide.footings[0].point, medium: "atlas:medium-shoe", bearing: section.width},
    ],
    shoe: {section: section.id, width: shoeWidth, receiverWidth: shoeReceiverWidth,
      centeredMargin, offset: shoeOffset, worldDisplacement: times(section.width, shoeOffset),
      liftedComparison: centeredMargin - Math.abs(shoeOffset), loaded: false},
  };
}

function resolvedBackPlane(plane) {
  if (!plane) return null;
  const [u, v, normal] = plane.basis;
  return {...plane, id: "fourteenth:back-plane", sourceChart: VAMP_SOURCES.cross,
    receivingChart: {origin: plane.center, basis: [u, v, normal]},
    tangent: u, normal, inheritedFrom: ["seat", "cup", "table"],
    shape: "signed reciprocal .25 staging surface",
    material: plane.material};
}

export function backPlanePoint(plane, offsets) {
  return place(plane.receivingChart, offsets);
}

export function backPlaneCoordinates(plane, point) {
  return coordinates(plane.receivingChart, point);
}

export function examineFourteenthCornerCard(corners) {
  if (!Array.isArray(corners) || corners.length !== 4 || !corners.every(point => finitePoint(point, 2))) {
    return {ok: false, reason: "The Noticing-Menting requires a finite four-corner carrier"};
  }
  const {cornerHalfSide: half, cornerRadius: radius} = controls;
  const quadrant = axis => corners.every(point => point[axis] >= 0) || corners.every(point => point[axis] <= 0);
  if (![0, 1].every(quadrant) || corners.some(point => point.some(value => Math.abs(value) > half))) {
    return {ok: false, reason: "Card exceeds its single appointed corner"};
  }
  const edges = corners.map((from, index) => [from, corners[(index + 1) % corners.length]]);
  const orientations = edges.map(([from, toward], index) => {
    const [x, y] = sub(toward, from);
    const [dx, dy] = sub(edges[(index + 1) % edges.length][1], toward);
    return x * dy - y * dx;
  });
  if (!orientations.every(value => value > EPSILON) && !orientations.every(value => value < -EPSILON)) {
    return {ok: false, reason: "Card is folded or has no finite supporting area"};
  }
  const clearances = edges.map(([from, toward]) => {
    const delta = sub(toward, from);
    const t = Math.max(0, Math.min(1, -dot(from, delta) / dot(delta, delta)));
    return Math.hypot(...mix(from, toward, t)) - radius;
  });
  const margin = Math.min(...clearances);
  return {ok: margin >= -EPSILON, margin, edge: clearances.indexOf(margin),
    reason: margin < -EPSILON ? "An intervening card edge clips the circular aperture" : null};
}

/** Continuous swept ball comparison against finite rectangular stock. A
 * conservative bounding radius can refuse signed passage without proving the
 * exact loaded Ribbon envelope or its supporting relations. */
export function sweepFourteenthStock(from, toward, radius, low, high) {
  if (![from, toward, low, high].every(point => finitePoint(point)) || !Number.isFinite(radius)
      || radius < 0 || low.some((value, index) => value > high[index])) {
    throw new RangeError("An occupied comparison requires finite stock and profile");
  }
  const travel = sub(toward, from);
  const knots = [0, 1];
  travel.forEach((velocity, axis) => {
    if (velocity === 0) return;
    for (const wall of [low[axis], high[axis]]) {
      const t = (wall - from[axis]) / velocity;
      if (t > 0 && t < 1) knots.push(t);
    }
  });
  knots.sort((a, b) => a - b);
  const point = t => mix(from, toward, t);
  function distanceAt(t) {
    return Math.hypot(...point(t).map((value, axis) => Math.max(low[axis] - value, value - high[axis], 0)));
  }
  let witness = {distance: Infinity, t: null};
  for (let index = 0; index < knots.length - 1; index += 1) {
    const first = knots[index];
    const last = knots[index + 1];
    const middle = point((first + last) / 2);
    const active = middle.flatMap((value, axis) =>
      value < low[axis] ? [axis] : value > high[axis] ? [axis] : []);
    const denominator = active.reduce((total, axis) => total + travel[axis] ** 2, 0);
    const numerator = active.reduce((total, axis) => {
      const wall = middle[axis] < low[axis] ? low[axis] : high[axis];
      return total + (from[axis] - wall) * travel[axis];
    }, 0);
    const optimum = denominator === 0 ? first : Math.max(first, Math.min(last, -numerator / denominator));
    const candidate = distanceAt(optimum);
    if (candidate < witness.distance) witness = {distance: candidate, t: optimum};
  }
  const margin = witness.distance - radius;
  return {...witness, margin, point: point(witness.t), open: margin > EPSILON,
    mountedSupport: false, consequentialAuthority: false};
}

function postureState(phase, room, standing) {
  const common = ray(neutral.eye, barring.commonOnwardReceiver);
  const names = {
    rest: "AT REST", readying: "READying-Menting", pulled: "READying-Menting", selected: "READying-Menting",
    within: "STANDING FROM WITHIN", approaching: "APPROACHING", clasped: "CLASPING",
    unclasped: "UN-CLASPING", "common-onward": "COMMON ONWARD",
  };
  return {
    id: names[phase], phase, computerPrepared: true, humanTurn: "unchanged by this Regarding",
    mountedTime: null, prospective: room?.id ?? null, commonOnward: common,
    reciprocal: {visible: CLOSE_PHASES.has(phase), held: phase === "clasped" ? standing : null,
      retained: standing, purchase: acknowledgedPurchase(phase, room)},
  };
}

function acknowledgedPurchase(phase, room) {
  return room && OPEN_PHASES.has(phase) ? {id: room.id, address: room.first, qualifiedForMaterial: false} : null;
}

function displayPaths(snapshot, design, fountain) {
  const {here, next, landing: local, barring: bar, opening, ribbon, embodied, backPlane, theatre} = design;
  const path = (id, type, paths) => ({id, type, paths});
  const paths = [
    path(here.id, "here", [loop(here.corners), here.diagonal]),
    path(here.receivingFace.id, "here-face", [loop(here.receivingFace.corners), here.receivingFace.diagonal]),
    path(next.id, "next", [loop(next.corners)]),
    path(local.id, "ground", [local.path]),
    path(local.zeroeth.id, "bearing", [local.zeroeth.path]),
    path(bar.id, "transverse", [bar.line]),
    path(bar.hereFace.id, "here-face", [loop(bar.hereFace.polygon), bar.hereFace.inscription]),
    path(seam.id, "seam", [[seam.from, seam.toward]]),
    path(opening.id, "opening", opening.open ? [loop(opening.framing), ...opening.jaw, opening.eyeLine] : []),
    path(ribbon.id, "ribbon", [ribbon.course]),
    path("embodied", "human", [embodied.upOne ? [embodied.upOne.from, embodied.upOne.toward] : [],
      ...embodied.appendages, embodied.issue.voice]),
    path("ray-regarding", "bearing", [embodied.rays.regarding.ray]),
    path("ray-appointmenting", "bearing", [embodied.rays.appointmenting.ray]),
    path("seat", "support", fountain.landmarks.seat.paths),
    path("table", "receiver", [fountain.table.path]),
    path("pan-refusal", "refusal", [[design.nativeRefusal.hit]]),
    ...theatre.doors.map(door => path(door.id, "door", [loop(door.corners)])),
    path("gallery-floor", "ground", [theatre.flooring]),
  ];
  for (const plane of [backPlane.prospective, backPlane.constituted]) {
    if (plane) paths.push(path(`${plane.id}:${plane.state}`, "receiver", [plane.outline]));
  }
  const replaced = new Set([landing.nativeId, "here-square", ...paths.map(record => record.id)]);
  return [...paths, ...(snapshot?.things ?? []).filter(item => !replaced.has(item.id))
    .map(item => path(item.id, "native", item.paths))];
}

export function composeFourteenthGeometry({phase = "rest", waist = 0, regarding = {}, appointment = null,
    standing = null, selection = null, time = 0, snapshot = null, slice = 0, transfer = "upright",
    transferProgress = 1} = {}) {
  if (!PHASES.has(phase)) throw new RangeError("Unknown Fourteenth posture");
  if (!Number.isSafeInteger(time) || time < 0 || time >= Number.MAX_SAFE_INTEGER) {
    throw new RangeError("The Here and Next Squares require consecutive exact pieces of Time");
  }
  const room = signedRoom(selection);
  const timeReference = {here: `piece-of-time:${time}`, next: `piece-of-time:${time + 1}`, sequence: [time, time + 1]};
  const landings = hereAndNext(phase, room, timeReference);
  const {bar, opening} = openingFace(landings.isOpen, room, landings.here.receivingFace);
  const fountain = createFountainGeometry({prospective: appointment, standing, regarding, waist, slice, transfer, transferProgress});
  const embodied = embodiedHuman(waist, regarding, fountain);
  const posture = postureState(phase, room, fountain.B.material);
  const ribbon = ribbonRoute(fountain, embodied);
  const native = fountain.joint.nativeRefusal;
  const design = {
    revision: FOURTEENTH_GEOMETRY_REVISION, phase, here: landings.here, next: landings.next, landing: landings.through,
    bearings: FOURTEENTH_PERPENDICULAR, barring: bar, opening, seam, embodied, ribbon, posture,
    halves: volumeAssignment(), theatre: gallery(), room, shoe: steadyShoe(landings),
    backPlane: {prospective: resolvedBackPlane(fountain.backPlane.prospective),
      constituted: resolvedBackPlane(fountain.backPlane.constituted)},
    finite: {bellows: fountain.bellows, footings: fountain.footings, terminal: ribbon.terminal},
    nativeRefusal: {...native, receipt: null, issued: false},
    standing: CARD_STANDINGS,
  };
  return {...design, paths: displayPaths(snapshot, design, fountain)};
}
