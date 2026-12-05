import { add, pitch, sub, times, yaw } from "./model.mjs";

const flatBearings = {front: [0, 0], plan: [0, 90], section: [-90, 0]};
const clamp = (value, low, high) => Math.min(high, Math.max(low, value));
const mix = (a, b, amount) => a + (b - a) * amount;
const finitePoint = point => Array.isArray(point) && point.length === 3 && point.every(Number.isFinite);
const limits = {minDistance: .48, maxDistance: 70, minZoom: .28, maxZoom: 8};
const exactId = value => typeof value === "string" && value.length > 0;
const neutral = {yaw: -34, pitch: -18, zoom: 1, distance: 20, x: 0, y: 0, center: null, projection: "volume"};

function signedExtent(points, anchor) {
  const minimum = points[0].slice();
  const maximum = points[0].slice();
  let radius = 0;
  for (const point of points) {
    for (let i = 0; i < 3; i += 1) {
      minimum[i] = Math.min(minimum[i], point[i]);
      maximum[i] = Math.max(maximum[i], point[i]);
    }
    radius = Math.max(radius, Math.hypot(...sub(point, anchor)));
  }
  return {minimum, maximum, spans: sub(maximum, minimum), radius};
}

function cameraEye(camera, reciprocal) {
  const heading = camera.yaw + (reciprocal ? 180 : 0);
  const facing = yaw(pitch([0, 0, camera.distance], -camera.pitch), -heading);
  return add(camera.center, facing);
}

function fitDistance(points, coefficient, halfWidth, halfHeight, nearClip) {
  return Math.max(...points.map(([x, y, z]) => z +
    Math.max(Math.abs(x) * coefficient / halfWidth, Math.abs(y) * coefficient / halfHeight, nearClip)));
}

function inAperture(points, distance, coefficient) {
  const projected = points.map(([x, y, z]) => [x * coefficient / (distance - z), y * coefficient / (distance - z)]);
  const horizontal = projected.map(([x]) => x);
  const vertical = projected.map(([, y]) => y);
  const width = Math.max(...horizontal) - Math.min(...horizontal);
  const height = Math.max(...vertical) - Math.min(...vertical);
  return {width, height, projected};
}

/**
 * Measure an optical approach to one exact Thing with the ordinary Roundabout
 * perspective. The temporary camera stance leaves source geometry and authority alone.
 */
export function planThingApproach(thing, {camera, aperture, machineCenter, projectionScale = 51,
    reciprocal = false, transform = point => point, referenceDistance = 20, nearClip = .12} = {}) {
  const refuse = reason => ({ok: false, id: thing?.id ?? null, reason});
  if (!exactId(thing?.id) || !exactId(thing?.source) || !finitePoint(thing.anchor) || !Array.isArray(thing.paths)) {
    return refuse("No registered geometry and source at this selected address.");
  }
  const nativePoints = thing.paths.flat();
  if (!nativePoints.length || !nativePoints.every(finitePoint)) return refuse("The selected Thing has no complete signed samples.");
  const {width, height, usableWidth = width, usableHeight = height} = aperture ?? {};
  if (![width, height, usableWidth, usableHeight, projectionScale, referenceDistance, nearClip].every(value =>
    Number.isFinite(value) && value > 0)) return refuse("The current aperture could not be measured.");
  const entry = {...neutral, ...camera};
  const fromCenter = entry.center ?? machineCenter;
  if (!finitePoint(fromCenter) || ![entry.yaw, entry.pitch, entry.zoom, entry.distance, entry.x, entry.y].every(Number.isFinite) ||
      entry.distance <= nearClip || entry.zoom <= 0) return refuse("The current Regarding frame is incomplete.");
  const [heading, elevation] = flatBearings[entry.projection] ?? [entry.yaw, entry.pitch];
  const fromCamera = {...entry, center: fromCenter.slice(), yaw: heading, pitch: elevation, projection: "volume"};
  const anchor = thing.anchor.slice();
  const center = transform(anchor.slice());
  const positions = nativePoints.map(point => transform(point.slice()));
  if (thing.context && !Array.isArray(thing.context.paths)) return refuse("The signed support geometry is incomplete.");
  const contextPoints = thing.context?.paths.flat() ?? [];
  if (!contextPoints.every(finitePoint)) return refuse("The signed support geometry is incomplete.");
  const contextPositions = contextPoints.map(point => transform(point.slice()));
  if (!finitePoint(center) || !positions.every(finitePoint) || !contextPositions.every(finitePoint)) {
    return refuse("The selected Thing's signed chart is unavailable.");
  }
  const viewHeading = heading + (reciprocal ? 180 : 0);
  const oriented = value => pitch(yaw(sub(value, center), viewHeading), elevation);
  const points = [...positions, ...contextPositions].map(oriented);
  const extent = signedExtent(nativePoints, anchor);
  const contextExtent = contextPoints.length ? signedExtent(contextPoints, anchor) : null;
  const {minDistance, maxDistance, minZoom, maxZoom} = limits;
  const halfWidth = Math.min(width, usableWidth) * .36;
  const halfHeight = Math.min(height, usableHeight) * .36;
  const coefficient = projectionScale * referenceDistance;
  const zoomAtLimit = Math.min(...points.map(([x, y, z]) => {
    const signedDepth = maxDistance - z;
    if (signedDepth < nearClip) return 0;
    return Math.min(x === 0 ? Infinity : halfWidth * signedDepth / (Math.abs(x) * coefficient),
      y === 0 ? Infinity : halfHeight * signedDepth / (Math.abs(y) * coefficient));
  }));
  if (zoomAtLimit < minZoom) return refuse("The selected extent cannot fit this aperture at the appointed Bearing.");
  const zoom = Math.min(clamp(entry.zoom, minZoom, maxZoom), zoomAtLimit);
  const required = fitDistance(points, coefficient * zoom, halfWidth, halfHeight, nearClip);
  // A point address can be approached, but supplies no fictional width or depth.
  const distance = (contextExtent ?? extent).radius === 0 ? clamp(entry.distance, minDistance, maxDistance) :
    clamp(required + 1e-8, minDistance, maxDistance);
  const settled = {...fromCamera, center: center.slice(), distance, zoom, x: 0, y: 0};
  const fromEye = cameraEye(fromCamera, reciprocal);
  const towardEye = cameraEye(settled, reciprocal);
  const length = Math.hypot(...sub(towardEye, fromEye));
  const footprint = inAperture(points, distance, coefficient * zoom);
  const span = Math.max(footprint.width, footprint.height);
  const apertureSide = Math.min(width, height, usableWidth, usableHeight);
  const headline = clamp(span * .088, apertureSide * .038, apertureSide * .065);
  return {
    ok: true, id: thing.id, source: thing.source, revision: thing.revision ?? null,
    anchor, sourceOrigin: finitePoint(thing.frame?.origin) ? thing.frame.origin.slice() : null,
    extent, contextExtent, footprint, camera: settled, fromCamera,
    string: {from: fromEye, toward: towardEye, length, pittoning: anchor.slice(), bearing: [heading, elevation]},
    lettering: {headline, detail: headline * .57},
    scope: "browser-local Regarding · native appointment retained",
  };
}

/** Progress is a reversible address along the single straight optical String. */
export function sampleThingApproach(plan, progress) {
  if (!plan?.ok || !Number.isFinite(progress)) return null;
  const position = clamp(progress, 0, 1);
  const {fromCamera, camera, string} = plan;
  if (position === 0) return {camera: structuredClone(fromCamera), eye: string.from.slice(), progress: position};
  if (position === 1) return {camera: structuredClone(camera), eye: string.toward.slice(), progress: position};
  const center = fromCamera.center.map((value, index) => mix(value, camera.center[index], position));
  const offset = Object.fromEntries(["distance", "zoom", "x", "y"].map(key => [key, mix(fromCamera[key], camera[key], position)]));
  return {
    camera: {...camera, ...offset, center},
    eye: add(string.from, times(sub(string.toward, string.from), position)),
    progress: position,
  };
}

/** Resources keep their exact source and the independently registered Pointing locality. */
export function resourceNavigationThing(resource, locator) {
  const registration = locator?.registration;
  if (!exactId(resource?.id) || !exactId(resource?.source) || !exactId(resource?.revision) ||
      locator?.resource !== resource.id || locator.source !== resource.source || locator.revision !== resource.revision ||
      !exactId(registration?.id) || !exactId(registration?.source) || !finitePoint(registration.anchor)) return null;
  const anchor = registration.anchor.slice();
  const support = locator.support;
  if (support && (!exactId(support.id) || !exactId(support.source) || !finitePoint(support.anchor) ||
      !support.anchor.every((value, index) => value === anchor[index]) || !Array.isArray(support.paths))) return null;
  return {id: resource.id, name: resource.label, source: resource.source, revision: resource.revision,
    anchor, paths: [[anchor]], locator: {id: registration.id, source: registration.source},
    context: support ? {id: support.id, source: support.source, paths: structuredClone(support.paths)} : null,
    office: "Groundward resource at its registered Pointing locality"};
}

/** Capture the prior locality before any browser-local Navigationing. */
export function captureThingReturn(locality) {
  return structuredClone(locality);
}
