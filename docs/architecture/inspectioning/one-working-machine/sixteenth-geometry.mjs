import approach from "./sixteenth-approach.json" with {type: "json"};
import atlas from "./composition.json" with {type: "json"};
import native from "./fourteenth-geometry-authority.json" with {type: "json"};
import fifteenth from "./fifteenth-contraption-authority.json" with {type: "json"};
import {composeFourteenthGeometry, FOURTEENTH_PERPENDICULAR} from "./fourteenth-geometry.mjs";
import {evaluateFifteenthPedal, composeFifteenthContraption} from "./fifteenth-contraption.mjs";
import {composeFifteenthTheatre} from "./fifteenth-theatre.mjs";
import {FOUNTAIN_GEOMETRY_SOURCES, fountainGaugeGeometry} from "./fountain-geometry.mjs";
import {VAMP_SOURCES} from "./vamp-geometry.mjs";

const EPSILON = 1e-9;
const X = [1, 0, 0];
const Y = [0, 1, 0];
const add = (a, b) => a.map((value, i) => value + b[i]);
const sub = (a, b) => a.map((value, i) => value - b[i]);
const scale = (a, n) => a.map(value => value * n);
const dot = (a, b) => a.reduce((total, value, i) => total + value * b[i], 0);
const length = a => Math.hypot(...a);
const mix = (a, b, t) => add(a, scale(sub(b, a), t));
const close = points => [...points, points[0]];
const degrees = n => n * 180 / Math.PI;
const radians = n => n * Math.PI / 180;
const finite = p => Array.isArray(p) && p.length === 3 && p.every(Number.isFinite);
const rx = (p, t) => [p[0], p[1] * Math.cos(t) - p[2] * Math.sin(t), p[1] * Math.sin(t) + p[2] * Math.cos(t)];
const ry = (p, t) => [p[0] * Math.cos(t) + p[2] * Math.sin(t), p[1], -p[0] * Math.sin(t) + p[2] * Math.cos(t)];
const rotate = (p, root, angle, operator) => add(root, operator(sub(p, root), angle));
const phases = ["rest", "ankle", "walking", "exercised"];
const rawBody = FOUNTAIN_GEOMETRY_SOURCES.body;
const rest = composeFourteenthGeometry();
const theatre = composeFifteenthTheatre(rest.theatre);
const atlasThing = id => atlas.things.find(thing => thing.id === id);
const here = rest.here;
const next = rest.next;
const {down, up} = FOURTEENTH_PERPENDICULAR;
const oldFooting = VAMP_SOURCES.coil.footings[0];
const oldPedal = evaluateFifteenthPedal({part: 1});
const floor = {id: "EIGHT/floor", y: native.enclosure.low[1], low: native.enclosure.low, high: native.enclosure.high,
  source: "fourteenth-geometry-authority.json#/enclosure"};
const anatomy = rawBody.landmarks;
const toeOffset = sub(anatomy.Ltoe, anatomy.Lankle);
const ankleEnvelopeDegrees = degrees(Math.atan2(toeOffset[2], -toeOffset[1]));
const descentSource = atlasThing("gallery-door").paths[0];
const monitorLowerCenter = mix(descentSource[0], descentSource[1], 0.5);
const rotationAxis = X;

/** Finite line / plane incidence with the containment case kept separate. */
export function sixteenthPlaneIncidence({from, toward, origin, normal}) {
  if (![from, toward, origin, normal].every(finite) || length(normal) <= EPSILON ||
      length(sub(toward, from)) <= EPSILON) {
    throw new RangeError("Incidence requires a nondegenerate signed segment and plane");
  }
  const unit = scale(normal, 1 / length(normal));
  const fromDistance = dot(sub(from, origin), unit);
  const towardDistance = dot(sub(toward, origin), unit);
  const slope = towardDistance - fromDistance;
  if (Math.abs(slope) <= EPSILON) {
    return {kind: Math.abs(fromDistance) <= EPSILON ? "contained" : "parallel", point: null,
      finite: false, fromDistance, towardDistance, residual: Math.abs(fromDistance)};
  }
  const t = -fromDistance / slope;
  const point = mix(from, toward, t);
  return {kind: "intersection", point, t, finite: t >= -EPSILON && t <= 1 + EPSILON,
    fromDistance, towardDistance, residual: Math.abs(dot(sub(point, origin), unit))};
}

function leg(side, angle) {
  const [hip, knee, ankle, toe] = ["hip", "knee", "ankle", "toe"].map(name => anatomy[side + name]);
  return {hip, knee, ankle, toe, activeToe: rotate(toe, ankle, radians(angle), rx),
    radius: length(sub(toe, ankle)), hipKneeInclinationDegrees: degrees(Math.atan2(knee[1] - hip[1], knee[2] - hip[2]))};
}

const bottomToe = leg("L", ankleEnvelopeDegrees).activeToe;
const halfFootprint = [fifteenth.pedal.halfWidth, Math.abs(toeOffset[2]) / 2];
const lowerFootprint = point => [-1, 1].flatMap(x => [-1, 1].map(z =>
  add(point, [x * halfFootprint[0], 0, x * z * halfFootprint[1]])));

function floorMargin(vertices) {
  return Math.min(...vertices.flatMap(([x, , z]) => [x - floor.low[0], floor.high[0] - x,
    z - floor.low[2], floor.high[2] - z]));
}

function hereMargin(vertices) {
  return Math.min(...vertices.flatMap(point => here.basis.slice(0, 2).map(axis =>
    here.side / 2 - Math.abs(dot(sub(point, here.center), axis)))));
}

/** The inherited sagittal comparison travels only to first finite contact with the actual EIGHT floor. */
export function evaluateSixteenthGroundPurchase({from = bottomToe, displacement = oldPedal.displacement,
    support = floor.id} = {}) {
  if (!finite(from) || !finite(displacement) || length(displacement) <= EPSILON || support !== floor.id) {
    return {contact: false, reason: "The finite bearer and actual EIGHT floor are required", supportQualified: false};
  }
  const end = add(from, displacement);
  const incidence = sixteenthPlaneIncidence({from, toward: end, origin: floor.low, normal: Y});
  const vertices = incidence.finite ? lowerFootprint(incidence.point) : [];
  const footprintMargin = vertices.length ? floorMargin(vertices) : null;
  const hereFootprintMargin = vertices.length ? hereMargin(vertices) : null;
  const expectedDirection = length(sub(displacement, oldPedal.displacement)) <= EPSILON;
  const contact = expectedDirection && from[1] > floor.y && displacement[1] < 0 &&
    incidence.finite && footprintMargin >= -EPSILON && hereFootprintMargin >= -EPSILON;
  return {contact, reason: contact ? null : "The inherited first downward bearing or finite floor footprint refused",
    incidence, from, end, vertices, footprintMargin, hereFootprintMargin, expectedDirection,
    supportQualified: false, receipt: null};
}

const groundContact = evaluateSixteenthGroundPurchase();
const purchase = groundContact.incidence.point;
const footingReceives = add(purchase, sub(next.center, here.center).map((value, axis) => axis === 1 ? 0 : value));
const sourceFootingFootprint = oldFooting.platform;
const receiverFootprint = sourceFootingFootprint.map(p => add(footingReceives, sub(p, oldFooting.contact)));
const rotatedDown = rx(down, -Math.PI / 2);
const atRestPointing = approach.optics.pointing;
const preservedNeedle = atlasThing("needle");
const apertureCenter = approach.issuance.centerHere;
const monitor = {origin: apertureCenter, normal: native.seam.normal};
const compareIncidence = (from, toward) => sixteenthPlaneIncidence({from, toward, ...monitor});
const seamIncidence = compareIncidence(native.seam.from, native.seam.toward);
const centerIncidence = compareIncidence(native.seam.comparisonFrom, native.seam.comparisonToward);
const purchaseVector = sub(apertureCenter, preservedNeedle.anchor);
const projectedNeedle = add(preservedNeedle.anchor, scale(up, dot(purchaseVector, up)));
const needleResidual = sub(apertureCenter, projectedNeedle);
const fallingHere = sub(rawBody.sacral, monitorLowerCenter);
const heldFloor = atlasThing("gallery-floor");
const heldDoor = atlasThing("gallery-door");

function openingPoint(t) {
  const {from, control, toward} = approach.opening;
  return mix(mix(from, control, t), mix(control, toward, t), t);
}

function originFor(appointment, turn) {
  if (appointment !== null &&
      (typeof appointment?.id !== "string" || !Number.isSafeInteger(appointment.revision) ||
       !appointment.scope || !appointment.folder?.id || !appointment.file?.id ||
       !["XT TOWARD YT", "OVER ACROSS"].includes(appointment.bearing) ||
       appointment.approach?.revision !== approach.revision ||
       ["zero", "one", "ground", "seat", "sacral"].some(key =>
         !finite(appointment.approach[key]) || length(sub(appointment.approach[key], approach[key])) > EPSILON))) {
    throw new RangeError("A server-issued conjoint PITTONING with its exact source is required for appointed Regarding");
  }
  return {...approach, appointed: appointment !== null, appointment,
    opening: {...approach.opening, samples: Array.from({length: 25}, (_, index) => openingPoint(index / 24)),
      letters: approach.letterIdentity.map((letter, i) => ({...letter, point: openingPoint(approach.opening.segmentationParameters[i])})),
      active: openingPoint(turn / 3), turn}};
}

function seatedBody(angle, material, held) {
  const legs = {left: leg("L", angle), right: leg("R", 0)};
  const cup = {
    id: "traversaling-cup", point: rawBody.sacral, contact: rawBody.contact,
    supportingInheritancing: "Human booster-seat Appointmenting, with native Pan, Cushioning and bilateral HIP supports",
    // The sectional profile uses only inherited cushion, sacral and bilateral Seat contacts.
    profile: [anatomy.Rseat, rawBody.sacral, anatomy.Lseat],
    soundingCup: atlasThing("cup"), mounted: false,
  };
  const collar = atlasThing("collar");
  const cushioning = {id: "seat-contact", point: rawBody.contact, face: fifteenth.pan.face,
    hips: [anatomy.Rseat, anatomy.Lseat], qualifiedLoad: false};
  return {legs, cup, collar, cushioning, knee: legs.left.knee, ankle: legs.left.ankle,
    hipKneeInclinationDegrees: legs.left.hipKneeInclinationDegrees,
    hereDescentInclinationDegrees: degrees(Math.atan2(fallingHere[1], -fallingHere[2])),
    hereWedge: [monitorLowerCenter, rawBody.sacral],
    backPlane: {
      frozen: held?.wedging ? composeFourteenthGeometry({appointment: held, standing: held}).backPlane : rest.backPlane,
      exercised: material?.wedging || held?.wedging
        ? composeFourteenthGeometry({appointment: material, standing: held}).backPlane : rest.backPlane,
      mounting: false,
    }};
}

function walkingFor(phase) {
  const angle = phase === "rest" ? 0 : ankleEnvelopeDegrees;
  const hasGroundContact = phase === "walking" || phase === "exercised";
  const sample = hasGroundContact ? groundContact.incidence.t : 0;
  const pad = sample ? add(bottomToe, scale(oldPedal.displacement, sample)) : leg("L", angle).activeToe;
  const seatPan = evaluateFifteenthPedal({part: phase === "exercised" ? 1 : 0});
  return {angle, ankleEnvelopeDegrees, ankleOnlyGap: bottomToe[1] - floor.y,
    anatomicalAxis: {direction: rotationAxis, standing: "sagittal engineering comparison; anatomical axis and operating angle remain YELLOW"},
    floor, pad, padFootprint: lowerFootprint(pad), fraction: sample,
    contact: hasGroundContact ? groundContact : {...groundContact, contact: false},
    seatPan, nativeRefusal: fifteenth.nativeRefusal, valve: {...fifteenth.valve, receivedContact: seatPan.contact},
    beforeThree: {signedDepth: purchase[2] - native.seam.center[2], plane: native.seam.id,
      approachPrecedesPlane: purchase[2] < native.seam.center[2], nativeRouteQualified: false},
    succession: {here: here.center, next: next.center, sourceFooting: oldFooting.id,
      nativeAnchor: oldFooting.contact, nativeFootprint: sourceFootingFootprint,
      contact: purchase, receiving: footingReceives, receiverFootprint,
      floorMargin: floorMargin(receiverFootprint), load: false, relinquishment: null},
    support: false, physicalReceipt: null};
}

function apertureFor(phase) {
  const {center, from, toward, normal} = native.seam;
  const operatedPhase = {rest: "rest", ankle: "pivot", walking: "crossing", exercised: "down-under"}[phase];
  const operated = composeFifteenthContraption({phase: operatedPhase});
  const candidateVector = rx(sub(center, rawBody.sacral), -Math.PI / 2);
  const extent = length(purchaseVector) / length(sub(center, rawBody.sacral));
  const reverse = p => sub(center, scale(rx(sub(p, center), Math.PI / 2), 1 / extent));
  const projected = add(center, scale(candidateVector, extent));
  return {id: native.seam.id, center, from, toward, normal,
    hereCenter: approach.issuance.centerHere, acrossCenter: approach.issuance.centerOverAcross,
    centralResidual: length(sub(approach.issuance.centerHere, approach.issuance.centerOverAcross)),
    seamIncidence, centerIncidence, cross: VAMP_SOURCES.cross, crossing: VAMP_SOURCES.crossing,
    operated: operated.crossing, tableBoreGap: operated.gap,
    needle: {...preservedNeedle, target: center, signedPurchase: purchaseVector,
      nearestOnComplementaryBearing: projectedNeedle, residualVector: needleResidual,
      residual: length(needleResidual), installed: false},
    perpendicular: {down, up, dot: dot(down, up), rotationDegrees: -90,
      rotationResidual: length(sub(rotatedDown, up)), eighths: [.125, .125], quarter: .25},
    complementaryCandidate: {source: rawBody.sacral, target: projected, center,
      extent, law: "bounded proper rotation; multiplier compares native Needle span to sacral span",
      inverse: reverse(projected), inverseResidual: length(sub(rawBody.sacral, reverse(projected))),
      reflection: [center[0], center[1], 2 * native.enclosure.glassZ - center[2]],
      qualified: false}};
}

function galleryFor() {
  const delta = sub(heldFloor.anchor, approach.ground);
  const angle = degrees(Math.atan2(delta[1], Math.hypot(delta[0], delta[2])));
  const receivingResiduals = theatre.sourceFlooring.map((vertex, index) =>
    length(sub(theatre.toSourceFloor(theatre.flooring[index]), vertex)));
  return {nativeFloor: heldFloor, nativeDoor: heldDoor, theatre, halves: rest.halves,
    relation: {from: approach.ground, toward: heldFloor.anchor, delta, angle,
      doorThreshold: mix(heldDoor.paths[0][0], heldDoor.paths[0][1], .5),
      floorVsEight: heldFloor.anchor[1] - floor.y, inverseResidual: Math.max(...receivingResiduals),
      occupied: false, mounted: false}};
}

function opticPaths(optics) {
  return [[optics.regarding.from, optics.regarding.to], [optics.light.from, optics.light.toward],
    [optics.pointing.from, optics.pointing.point], [optics.table.point, native.table.center],
    [optics.upBearing.from, add(optics.upBearing.from, optics.upBearing.direction)], [optics.snail.point],
    [optics.main.point], [optics.pretend.point]];
}

function station(id, name, point, source, standing, paths, type) {
  return {id, name, point, source, standing, paths, type};
}

export function composeSixteenthGeometry({appointment = null, phase = "rest", turn = null,
    material = null, held = null} = {}) {
  const phaseIndex = phases.indexOf(phase);
  const step = turn ?? phaseIndex;
  if (phaseIndex < 0 || !Number.isInteger(step) || step < 0 || step >= phases.length) {
    throw new RangeError("Use a registered Sixteenth comparison posture and discrete TURN");
  }
  const origin = originFor(appointment, step);
  const walking = walkingFor(phase);
  const body = seatedBody(walking.angle, material, held);
  const aperture = apertureFor(phase);
  const gallery = galleryFor();
  const frozenBackPlane = body.backPlane.frozen.constituted;
  const activeBackPlane = phase === "rest" ? frozenBackPlane : body.backPlane.exercised.prospective ?? frozenBackPlane;
  const comparisonYaw = activeBackPlane?.angle ?? 0;
  const soundingCup = body.cup.soundingCup.anchor;
  const movedCup = rotate(soundingCup, rawBody.sacral, radians(comparisonYaw), ry);
  const optics = {...origin.optics, issuance: origin.issuance, nativePointing: atRestPointing,
    reciprocal: {held: body.backPlane.exercised.constituted?.material ?? null,
      staging: activeBackPlane ? [aperture.center, activeBackPlane.center] : null,
      qualification: "inherited signed staging correspondence"},
    cupPivotTrial: {source: soundingCup, root: rawBody.sacral, current: movedCup, angle: comparisonYaw,
      inverseResidual: length(sub(soundingCup, rotate(movedCup, rawBody.sacral, radians(-comparisonYaw), ry))),
      standing: "bounded independent pivot readback of the Back Plane azimuth", permanentlyMounted: false}};
  const gauge = fountainGaugeGeometry(0, 12);
  const legs = Object.values(body.legs).map(({hip, knee, ankle, activeToe}) => [hip, knee, ankle, activeToe]);
  const anchors = {zero: origin.zero, one: origin.one, ground: origin.ground, sacral: origin.sacral,
    cup: body.cup.point, collar: body.collar.anchor, cushion: body.cushioning.point, hip: body.legs.left.hip,
    knee: body.knee, ankle: body.ankle, foot: body.legs.left.activeToe, here: here.center, next: next.center,
    needle: aperture.needle.anchor, footing: oldFooting.contact, crossing: aperture.crossing.center,
    pedal: walking.seatPan.origin, valve: walking.seatPan.contactPoint, nativeFloor: purchase,
    gallery: gallery.nativeFloor.anchor, door: gallery.nativeDoor.anchor, issuance: aperture.center,
    table: native.table.center, camera: optics.table.point, eye: optics.eye.point, light: optics.light.from,
    pointing: optics.pointing.point, gauge: gauge.station.reference};
  const stations = [
    station("originating-pittoning", "Originating PITTONING", anchors.sacral, approach.antecedents.sacral,
      origin.appointed ? "Appointed computational Standing" : "Prepared joint FROM and TOWARD",
      [origin.opening.samples, ...origin.opening.letters.map(({point}) => [point]),
        [origin.ground, origin.one, origin.sacral], [origin.opening.active]], "origin"),
    station("traversaling-cup", "Traversaling Cup", anchors.cup, "fountain-geometry-sources.json#/body/contact; Fifteenth Seat Pan; Sixteenth § XI",
      "Booster-seat PRETEND support · installed load YELLOW",
      [body.cup.profile, ...body.cup.soundingCup.paths, [optics.cupPivotTrial.current], ...body.collar.paths,
        [body.cushioning.hips[0], body.cushioning.point, body.cushioning.hips[1]]], "support"),
    station("resting-knee-foot", "Resting knee and operative ankle", anchors.knee, "fountain-geometry-sources.json#/body/landmarks",
      "Inherited HIP and knee stay fixed · ankle range is a signed envelope",
      [...legs, [body.legs.left.ankle, body.legs.left.toe]], "embodied"),
    station("here-square", "HERE Square and Groundward purchase", anchors.here, "fourteenth-geometry-authority.json#/landing",
      "Independent native contact, bounded finite bearer · installed traction YELLOW",
      [close(here.corners), here.diagonal, here.receivingFace.diagonal, body.hereWedge, [bottomToe, walking.pad],
        close(walking.padFootprint)], "here"),
    station("needle-purchase", "Needle purchase", anchors.needle, "docs/architecture/inspectioning/machine-atlas/third/joints-witness.json",
      "Conjoint quarter TURN verified · spatial Needle closure YELLOW",
      [...aperture.needle.paths, [aperture.needle.anchor, aperture.needle.nearestOnComplementaryBearing],
        [aperture.needle.nearestOnComplementaryBearing, aperture.center]], "needle"),
    station("rounding-footing", "Little ROUNDING Footing", anchors.footing, "vamp-sources.json#/coil/footings/0",
      "Native /12 and bounded succeeding footprint · load and relinquishment YELLOW",
      [close(walking.succession.nativeFootprint), close(walking.succession.receiverFootprint),
        [walking.succession.contact, walking.succession.receiving], close(next.corners)], "footing"),
    station("crossing", "CROSS, CROSSING and SEAM", aperture.center, "fourteenth-geometry-authority.json#/seam; Fifteenth Crossing",
      "Unique finite axial incidence · native transverse SEAM is contained in monitor plane",
      [[aperture.from, aperture.toward], [native.seam.comparisonFrom, native.seam.comparisonToward],
        [centerIncidence.point], close(aperture.cross.corners), close(aperture.crossing.corners),
        aperture.operated.line, aperture.operated.section], "crossing"),
    station("pedal-valve", "RE-STEP pedal and Selectioning Valve", anchors.pedal, "fifteenth-contraption-authority.json#/pedal",
      "Scoped Seat Pan contact separate from station 24 refusal and physical passage",
      [[walking.seatPan.rest, walking.seatPan.origin, walking.seatPan.terminal],
        [walking.nativeRefusal.from, walking.nativeRefusal.hit, walking.nativeRefusal.toward]], "pedal"),
    station("gallery-reciprocal", "Gallery FLOORING and reciprocal Regarding", anchors.gallery,
      "docs/architecture/inspectioning/machine-atlas/third/joints-witness.json",
      "Eight bounded receivers · native Floor, Glass and complementary FOURs retain locality",
      [...heldFloor.paths, ...heldDoor.paths, [approach.ground, heldFloor.anchor], theatre.flooring,
        ...opticPaths(optics), ...(activeBackPlane ? [activeBackPlane.outline, optics.reciprocal.staging] : [])], "gallery"),
  ];
  return {revision: approach.revision, identity: "THIS ONE STEWARDLY CO-OCCUPANCYINGSHIP",
    origin, phase, turn: step, paths: stations.map(({id, type, paths}) => ({id, type, paths})), anchors,
    stations, body, walking, aperture, gallery, optics, gauge: {...gauge, posture: phase,
      compared: {station: gauge.station.address, ankleGap: walking.ankleOnlyGap,
        padHeight: walking.pad[1] - floor.y, seatPanGap: walking.seatPan.separation}},
    standing: {appointing: origin.appointed ? "Private Human-issued Groundward record" : "Prepared native charts",
      mathematics: "Signed finite comparisons and independent refusal controls",
      occupiedSupport: "YELLOW", executiveAuthority: false, receipt: null, acquisition: null}};
}
