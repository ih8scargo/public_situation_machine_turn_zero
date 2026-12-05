import sourceData from "./vamp-sources.json" with {type: "json"};
import { add, cross, distance, dot, norm, sub, times } from "./model.mjs";

const X = [1, 0, 0];
const Y = [0, 1, 0];
const EPSILON = 1e-9;
const clamp = (value, min, max) => Math.max(min, Math.min(max, value));
const mix = (from, toward, amount) => add(from, times(sub(toward, from), amount));
const along = (from, toward) => norm(sub(toward, from));
const near = (first, second) => distance(first, second) < EPSILON;
const finitePoint = value => Array.isArray(value) && value.length === 3 && value.every(Number.isFinite);

function freeze(value) {
  if (value && typeof value === "object" && !Object.isFrozen(value)) {
    Object.values(value).forEach(freeze);
    Object.freeze(value);
  }
  return value;
}

export const VAMP_SOURCES = freeze(sourceData);
export const VAMP_PHASES = freeze([
  {id: "staging", label: "STAGING through the Projectioning Crossing"},
  {id: "string-here", label: "First String ALONG THROUGH the SEAM"},
  {id: "string-across", label: "Second String OVER ACROSS"},
  {id: "receiving", label: "Reciprocal receiving and approaching"},
  {id: "coiling", label: "Little ROUNDING Footings and NEXT APPROACHING"},
  {id: "ceiling", label: "UP OVER to the ceiling contact"},
]);

const {cross: two, crossing: four, coil: placed, optical, halfPlanes, seam: nativeSeam} = VAMP_SOURCES;
const [hereZ, seamZ, acrossZ] = halfPlanes;
const inDepth = ([x, y], z) => [x, y, z];
const reflect = ([x, y, z]) => [x, y, 2 * seamZ - z];
const closed = corners => [...corners, corners[0]];

function signedPlane(id, center, u, v, width) {
  const normal = cross(u, v);
  const corners = [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(([a, b]) =>
    add(center, times(add(times(u, a), times(v, b)), width / 2)));
  return {id, center, normal, basis: [u, v, normal], width, corners, outline: closed(corners)};
}

function exactPlane(source) {
  const {basis, corners} = source;
  return {...source, normal: basis[2], outline: closed(corners)};
}

function checkedAnchor(point, surface, name) {
  if (!finitePoint(point)) throw new RangeError(`${name} requires a finite signed World address`);
  const relative = sub(point, surface.center);
  const [u, v, n] = surface.basis.map(axis => dot(relative, axis));
  if (Math.abs(n) > EPSILON || Math.max(Math.abs(u), Math.abs(v)) > surface.width / 2 + EPSILON) {
    throw new RangeError(`${name} is outside its registered plane or extent`);
  }
  return [...point];
}

function curvedString(from, toward, aimFrom, aimToward, count = 24) {
  const handle = distance(from, toward) / 3;
  const outgoing = add(from, times(aimFrom, handle));
  const incoming = sub(toward, times(aimToward, handle));
  const points = Array.from({length: count + 1}, (_, index) => {
    const t = index / count;
    const a = mix(from, outgoing, t);
    const b = mix(outgoing, incoming, t);
    const c = mix(incoming, toward, t);
    return mix(mix(a, b, t), mix(b, c, t), t);
  });
  return {from, toward, points, controls: [from, outgoing, incoming, toward], directions: [aimFrom, aimToward]};
}

function measuredPath(sourcePoints) {
  const points = sourcePoints.filter((point, index) => index === 0 || !near(point, sourcePoints[index - 1]));
  const distances = [0];
  for (let index = 1; index < points.length; index += 1) {
    distances.push(distances[index - 1] + distance(points[index - 1], points[index]));
  }
  return {points, distances, length: distances.at(-1)};
}

function assemblePhases(paths) {
  const measured = paths.map(measuredPath);
  const length = measured.reduce((sum, path) => sum + path.length, 0);
  let prefix = 0;
  return measured.map((path, index) => {
    const start = prefix / length;
    prefix += path.length;
    return {...VAMP_PHASES[index], ...path, start, end: prefix / length};
  });
}

function crossingPlanes() {
  const {down, up} = VAMP_SOURCES.directions;
  const downDirection = along(...down);
  const upDirection = along(...up);
  const here = inDepth(nativeSeam.midpoint, hereZ);
  const downAperture = signedPlane("seventh:down-aperture", here, X, cross(downDirection, X), four.width);
  const mirror = signedPlane("seventh:up-mirror", reflect(here), X, cross(upDirection, X), four.width);
  const halfLine = z => [inDepth(nativeSeam.from, z), inDepth(nativeSeam.toward, z)];
  return {
    downAperture, mirror, downDirection, upDirection,
    hereSeam: {center: here, line: halfLine(hereZ)},
    intermediate: {center: nativeSeam.midpoint, line: halfLine(seamZ)},
    reciprocal: {center: mirror.center, line: halfLine(acrossZ)},
  };
}

const bellows = freeze({
  ...optical.bellows,
  center: optical.bellows.aperture,
  radius: VAMP_SOURCES.bellowsRadius,
  sections: optical.bellows.sections.map(({center, basis}, index) => ({
    ...signedPlane(`bellows:section-${index}`, center, basis[0], basis[1], VAMP_SOURCES.bellowsWidth),
    basis,
    normal: basis[2],
    angle: optical.bellows.sectionAngles[index],
  })),
});

const ceilingPlane = VAMP_SOURCES.enclosure.trace[1][1];
const [belowCeiling, aboveCeiling] = VAMP_SOURCES.enclosure.witness;
const ceiling = freeze({
  planeY: ceilingPlane,
  witness: VAMP_SOURCES.enclosure.witness,
  trace: VAMP_SOURCES.enclosure.trace,
  crossing: inDepth([belowCeiling[0], ceilingPlane], belowCeiling[2]),
  approachExtent: ceilingPlane - belowCeiling[1],
  beyondExtent: aboveCeiling[1] - ceilingPlane,
  roof: "HELD",
});

const coilPoints = placed.ribbon.map(section => section.point);
const footings = freeze(placed.footings.map(footing => ({
  ...footing,
  point: footing.contact,
  pathPoint: coilPoints[footing.station],
  bearing: placed.ribbon[footing.station].normal,
  turn: VAMP_SOURCES.native.footingTurn,
})));

/** Immutable World references and an explicitly bounded PRETEND A-to-B specimen. */
export function createVampGeometry({stagingPoint = two.center, crossingPoint = four.center,
    sourceRevision = two.revision, chart = "ninth-two-cross"} = {}) {
  if (chart !== "ninth-two-cross" || sourceRevision !== two.revision) {
    throw new RangeError("VAMP requires the exact appointed TWO Cross chart and source revision");
  }
  const staging = checkedAnchor(stagingPoint, two, "Projectioning Cross");
  const stagedCrossing = checkedAnchor(crossingPoint, four, "Projectioning Crossing");
  const {downAperture, mirror, downDirection, upDirection, hereSeam, intermediate, reciprocal} = crossingPlanes();
  const herePoint = inDepth(staging, hereZ);
  const receiving = reflect(herePoint);
  const first = curvedString(herePoint, staging, downDirection, downDirection);
  const second = curvedString(staging, receiving, upDirection, upDirection);
  const firstCoilBearing = placed.ribbon[0].normal;
  const receiveBridge = curvedString(receiving, coilPoints[0], upDirection, firstCoilBearing);
  const phases = assemblePhases([[staging, stagedCrossing, herePoint], first.points, second.points,
    receiveBridge.points, coilPoints, [coilPoints.at(-1), belowCeiling, ceiling.crossing]]);
  const coilPhase = phases.find(({id}) => id === "coiling");
  const [low, high] = VAMP_SOURCES.world.eight;
  const railWords = [
    ["FROM OUT OF", "staging", .24], ["ALONG THROUGH", "string-here", .42],
    ["THROUGHBY", "string-here", .76], ["OVER ACROSS", "string-across", .5],
    ["TOWARD HERE", "receiving", .33], ["THROUGH ALONG", "coiling", .38],
    ["DOWN UNDER", "coiling", .65], ["UP OVER", "ceiling", .47],
  ];
  return freeze({
    id: "twelfth:one-signed-pretend-passage",
    revision: VAMP_SOURCES.revision,
    chart, sourceRevision, stagingPoint: staging, crossingPoint: stagedCrossing,
    A: {id: "A", office: "SIXTH · particular Fashioning and outgoing Projectioning", seat: VAMP_SOURCES.seat,
      eye: optical.human.point, cross: exactPlane(two), crossing: exactPlane(four), aperture: downAperture,
      bearing: downDirection, point: staging, local: herePoint},
    B: {id: "B", office: "SEVENTH · receiving and reciprocal Regarding", seat: reflect(VAMP_SOURCES.seat),
      eye: reflect(optical.human.point), cross: signedPlane("twelfth:B-receiving-cross", mirror.center, times(X, -1), Y, two.width),
      aperture: mirror, bearing: upDirection, point: receiving, inherits: "A"},
    seam: {center: nativeSeam.midpoint, line: intermediate.line, here: hereSeam, intermediate, reciprocal, mirror,
      materialPoint: staging, intervals: [seamZ - hereZ, acrossZ - seamZ], developedExtent: acrossZ - hereZ,
      mirrorPlane: {axis: "Z", worldZ: seamZ, transform: "[x,y,z] → [x,y,2zSEAM−z]", mounting: null},
      compoundAngle: Math.acos(clamp(dot(downDirection, upDirection), -1, 1)) * 180 / Math.PI},
    regions: {
      here: {office: "FOUR HERE", bounds: [low, inDepth(high, hereZ)], depth: hereZ - low[2]},
      projected: {office: "FOUR projected TOWARD HERE FROM OVER ACROSS", bounds: [inDepth(low, hereZ), high], depth: high[2] - hereZ},
      installedPartition: null,
    },
    seventh: {down: downAperture, up: mirror, signedSources: VAMP_SOURCES.directions,
      segments: VAMP_SOURCES.world.seventh, staircase: VAMP_SOURCES.stairs, mountedTransform: null},
    strings: [{id: "string-here", ...first}, {id: "string-across", ...second}],
    receiving: receiveBridge,
    coil: {sourceId: "operating-witness.json#/assembly/ribbon", points: coilPoints, sections: placed.ribbon,
      length: placed.length, transitions: placed.transitions, nativeHelix: VAMP_SOURCES.helix,
      nextApproaching: placed.transitions.at(-1).landingings.at(-1)},
    footings: footings.map(footing => ({...footing,
      progress: mixDistance(coilPhase, coilPhase.distances[footing.station] / coilPhase.length)})),
    tableFooting: VAMP_SOURCES.tableFooting,
    landings: VAMP_SOURCES.landings,
    bellows, optical, ceiling, phases,
    inscriptions: railWords.map(([text, phaseId, fraction]) => ({text, phaseId,
      authority: text === "TOWARD HERE" ? "round-six-appointmenting.txt" : "prepositioning-register.md",
      progress: mixDistance(phases.find(({id}) => id === phaseId), fraction)})),
    nativeRefusal: VAMP_SOURCES.native.refusal,
    unsolved: ["mounted A/B aperture and Mirror", "signed physical EIGHT partition", "native staircase to occupied Cabinet",
      "Cross-to-receiver and Bellows-to-passage fitted joins", "Footing mounting and occupied continuation", "roof and physical clearance"],
  });
}

function mixDistance(phase, fraction) {
  return phase.start + fraction * (phase.end - phase.start);
}

/** Progress is measured along the same continuous trace in either direction. */
export function sampleVamp(specimen, progress) {
  if (!Number.isFinite(progress)) throw new RangeError("VAMP progress requires a finite number");
  const address = clamp(progress, 0, 1);
  const phase = specimen.phases.find(({end}) => address <= end) ?? specimen.phases.at(-1);
  const fraction = clamp((address - phase.start) / (phase.end - phase.start), 0, 1);
  const measure = fraction * phase.length;
  const nextIndex = phase.distances.findIndex((value, index) => index > 0 && value > measure);
  const index = nextIndex === -1 ? phase.points.length - 1 : nextIndex;
  const [from, toward] = phase.points.slice(index - 1, index + 1);
  const start = phase.distances[index - 1];
  const offset = measure - start;
  const leg = phase.distances[index] - start;
  const local = Math.abs(offset) < EPSILON ? 0 : Math.abs(leg - offset) < EPSILON ? 1 : clamp(offset / leg, 0, 1);
  const point = local === 0 ? from : local === 1 ? toward : mix(from, toward, local);
  const tangent = along(from, toward);
  const frame = phase.id === "coiling" ? coilFrame(index, local) : perpendicularFrame(tangent);
  return {point, tangent, phase: phase.id, phaseProgress: fraction, frame, progress: address,
    station: phase.id === "coiling" ? index - 1 + local : null,
    ceilingContact: address === 1, roofStanding: false};
}

function perpendicularFrame(tangent) {
  const reference = Math.abs(dot(tangent, Y)) > .99 ? X : Y;
  const u = norm(cross(reference, tangent));
  return [u, cross(tangent, u), tangent];
}

function coilFrame(index, local) {
  const before = placed.ribbon[index - 1];
  const after = placed.ribbon[index];
  const normal = norm(mix(before.normal, after.normal, local));
  const width = mix(before.width, after.width, local);
  const u = norm(sub(width, times(normal, dot(width, normal))));
  return [u, cross(normal, u), normal];
}

/** One model-space WEDGING frame and its next comparison follow the sampled trace. */
export function vampWedging(specimen, progress, lead = .045) {
  const from = sampleVamp(specimen, progress);
  const toward = sampleVamp(specimen, progress + clamp(lead, 0, .085));
  const face = (sample, id, width) => signedPlane(id, sample.point, sample.frame[0], sample.frame[1], width);
  const head = face(from, "vamp:wedging-head", .32);
  const tail = face(toward, "vamp:wedging-tail", .58);
  return {head, tail, lines: [head.outline, tail.outline, ...head.corners.map((point, i) => [point, tail.corners[i]])]};
}

/** Retain the unscaled analytic source as a separate reference from the placed ribbon. */
export function nativeVampHelix(parameter, ascending = true) {
  if (!Number.isFinite(parameter) || parameter < 0 || parameter > 1) {
    throw new RangeError("The native Snail parameter is within zero and one");
  }
  const {radius, sweep_radians: sweep, axial_drop: drop, embedding} = VAMP_SOURCES.helix;
  const t = ascending ? 1 - parameter : parameter;
  const angle = sweep * t;
  const point = [radius * Math.cos(angle), -.55 - drop * t, radius * Math.sin(angle)];
  return {nativePoint: point, point: add(embedding.translation, point), parameter: t,
    tangent: times(norm([-radius * sweep * Math.sin(angle), -drop, radius * sweep * Math.cos(angle)]), ascending ? -1 : 1)};
}

/** Independent refusal of incomplete or substituted geometry in a readback. */
export function verifyVampGeometry(specimen) {
  const failures = [];
  const equal = (first, second) => JSON.stringify(first) === JSON.stringify(second);
  if (!equal(specimen?.A?.cross?.corners, two.corners) || !equal(specimen?.A?.crossing?.corners, four.corners)) {
    failures.push("signed TWO Cross or FOUR Crossing omitted or substituted");
  }
  if (!finitePoint(specimen?.B?.seat) || !near(specimen.B.seat, reflect(VAMP_SOURCES.seat)) ||
      !equal(specimen?.A?.aperture?.corners, crossingPlanes().downAperture.corners) ||
      !equal(specimen?.B?.aperture?.corners, crossingPlanes().mirror.corners) ||
      !equal(specimen?.seventh?.staircase?.references, VAMP_SOURCES.stairs.references)) {
    failures.push("reciprocal Seat, mirror aperture or native staircase omitted or substituted");
  }
  if (!equal(specimen?.seam?.line, [nativeSeam.from, nativeSeam.toward]) ||
      !equal(specimen?.seam?.intervals, [1.5, 1.5]) || specimen?.regions?.here?.depth !== 4 ||
      specimen?.regions?.projected?.depth !== 4 || specimen?.regions?.installedPartition !== null) {
    failures.push("SEAM or differentiated FOUR and FOUR omitted or substituted");
  }
  if (!equal(specimen?.coil?.points, coilPoints) || !equal(specimen?.footings?.map(({point}) => point), footings.map(({point}) => point))) {
    failures.push("placed coil or its signed Footings omitted or substituted");
  }
  if (!equal(specimen?.bellows?.sections?.map(({center, basis}) => ({center, basis})), optical.bellows.sections) ||
      specimen?.bellows?.mount !== null) failures.push("independent Bellows sections omitted or substituted");
  if (!equal(specimen?.ceiling, ceiling) || !equal(specimen?.nativeRefusal, VAMP_SOURCES.native.refusal)) {
    failures.push("ceiling stop, roof hold or native Seat Pan refusal omitted or substituted");
  }
  const first = specimen?.strings?.[0];
  const second = specimen?.strings?.[1];
  const phases = specimen?.phases ?? [];
  if (!first?.points?.length || !second?.points?.length ||
      !equal(first.points.at(-1), second.points[0]) || !equal(first.points.at(-1), specimen?.stagingPoint) ||
      !equal(second.points.at(-1), specimen?.B?.point) || !equal(phases.map(({id}) => id), VAMP_PHASES.map(({id}) => id)) ||
      phases.some(({points}, index) => index > 0 && !equal(points?.[0], phases[index - 1].points?.at(-1))) ||
      !equal([phases[1]?.points, phases[2]?.points, phases[4]?.points], [first.points, second.points, coilPoints]) ||
      !equal(phases.at(-1)?.points?.at(-1), ceiling.crossing)) {
    failures.push("ordered two-String and coil passage omitted, displaced or discontinuous");
  }
  return failures;
}
