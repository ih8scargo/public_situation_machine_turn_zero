import { add, cross, dot, sub, times } from "./model.mjs";
import { apertureRegistration } from "./inhabiting-stage.mjs";
import { VAMP_SOURCES } from "./vamp-geometry.mjs";
import source from "./fountain-geometry-sources.json" with {type: "json"};
import motorRegister from "./register.json" with {type: "json"};

const X = [1, 0, 0];
const Y = [0, 1, 0];
const Z = [0, 0, 1];
const EPSILON = 1e-8;
const norm = point => Math.hypot(...point);
const point = value => Array.isArray(value) && value.length === 3 && value.every(Number.isFinite);
const pixel = value => Array.isArray(value) && value.length === 2 && value.every(Number.isFinite);
const equal = (first, second) => JSON.stringify(first) === JSON.stringify(second);
const close = (first, second) => point(first) && point(second) && norm(sub(first, second)) < EPSILON;
const unit = value => times(value, 1 / norm(value));
const mix = (first, second, amount) => add(first, times(sub(second, first), amount));
const cycle = points => [...points, points[0]];
const fixed = values => structuredClone(values);
const exact = value => typeof value === "string" && value.length > 0;

/** The finite bar, FOUR SEAM and signed NINTH plane have different selectable identities. */
export function registeredInscriptionThings(snapshot) {
  if (!Array.isArray(snapshot?.things)) return null;
  const monitor = snapshot.things.find(thing => thing.id === "monitor");
  if (!Array.isArray(monitor?.paths) || !monitor.paths.length || !monitor.paths.flat().every(point)) return null;
  const measurement = apertureRegistration(snapshot, {seam: VAMP_SOURCES.seam,
    outbearing: {perch: {path: [source.offices.perch.from, source.offices.perch.toward]}},
    measures: {cross: VAMP_SOURCES.cross, crossing: VAMP_SOURCES.crossing},
  });
  if (!measurement || !Array.isArray(measurement.ninth)) return null;
  const {center, monitorBar, fullWidth, ninth} = measurement;
  const expectedBar = [ninth[0][0], ninth[1][0]].map(x => [x, center[1], center[2]]);
  if (!equal(monitorBar, expectedBar) || norm(sub(fullWidth[1], fullWidth[0])) !== 4 ||
      norm(sub(monitorBar[1], monitorBar[0])) >= 4) return null;
  return fixed({
    bar: {id: "transverse-bar", name: "Transverse bar", anchor: center, paths: [monitorBar],
      source: "composition.json#/things/id=seam", related: ["ninth", "constitutional-seam", "seat"],
      office: "Finite native transverse purchase across the monitor · 2.40 extents"},
    seam: {id: "constitutional-seam", name: "Constitutional FOUR SEAM", anchor: center, paths: [fullWidth],
      source: "ninth-geometry-witness.json#/optics/seam", related: ["transverse-bar", "ninth"],
      office: "Independent FOUR span through the shared center"},
    ninth: {id: "ninth", name: "NINTH Segmentationing", anchor: center, paths: [ninth], frame: monitor.frame,
      source: "composition.json#/things/id=monitor", related: ["transverse-bar", "groundward-file", "lower-crossing", "table"],
      office: "Signed flat monitor mid-plane in correspondence with Groundward Standing and OVER ACROSS"},
  });
}

function rectangleAt(points, u, v, signedSource) {
  const open = close(points[0], points.at(-1)) ? points.slice(0, -1) : points;
  const center = times(open.reduce(add), 1 / open.length);
  const basis = [u, v, cross(u, v)];
  const signed = open.map(value => sub(value, center));
  const breadth = Math.max(...signed.map(vector => dot(vector, u))) - Math.min(...signed.map(vector => dot(vector, u)));
  const height = Math.max(...signed.map(vector => dot(vector, v))) - Math.min(...signed.map(vector => dot(vector, v)));
  const traverse = offset => [-.34, .34].map(fraction =>
    add(center, add(times(u, breadth * fraction), times(v, height * offset))));
  return {kind: "surface", anchor: center, basis, surface: cycle(open), path: traverse(.13),
    detailPath: traverse(-.17), signedSource};
}

function seatFace(thing) {
  // The first ordered stock is the Pan; the second ordered six paths are Seat-back.
  const back = thing.paths.slice(6).flat();
  if (!back.length) return null;
  const front = Math.max(...back.map(value => value[2]));
  const samples = back.filter(value => value[2] === front);
  const [left, right] = [Math.min, Math.max].map(fn => fn(...samples.map(value => value[0])));
  const [bottom, top] = [Math.min, Math.max].map(fn => fn(...samples.map(value => value[1])));
  const face = [[left, bottom, front], [right, bottom, front], [right, top, front], [left, top, front]];
  if (right - left <= EPSILON || top - bottom <= EPSILON || !face.every(value => samples.some(sample => close(sample, value)))) return null;
  return rectangleAt(face, X, Y, "composition.json#/things/id=seat · native finite Seat-back");
}

function nativeSurface(thing) {
  if (thing.id === "seat") return seatFace(thing);
  if (thing.id === "gallery-floor") return rectangleAt(thing.paths[0], X, times(Z, -1), thing.source);
  if (thing.id === "ninth") return rectangleAt(thing.paths[0], X, Y, thing.source);
  if (thing.id === "table") {
    const platform = VAMP_SOURCES.tableFooting;
    return rectangleAt(platform.path, platform.basis[0], platform.basis[1], "ninth-geometry-witness.json#/platform/path");
  }
  const face = thing.faces?.find(samples => Array.isArray(samples) && samples.length >= 3 && samples.every(point) &&
    norm(cross(sub(samples[1], samples[0]), sub(samples[2], samples[0]))) > EPSILON);
  if (!face) return null;
  // The inner triangle belongs to the exact native face even for a skewed panel.
  const triangle = face.slice(0, 3);
  const u = unit(sub(triangle[1], triangle[0]));
  const n = unit(cross(u, sub(triangle[2], triangle[0])));
  const v = cross(n, u);
  const traverse = progress => {
    const endpoints = [triangle[0], triangle[1]].map(value => mix(value, triangle[2], progress));
    return [.18, .82].map(fraction => mix(...endpoints, fraction));
  };
  return {kind: "surface", anchor: times(triangle.reduce(add), 1 / 3), basis: [u, v, n],
    surface: cycle(triangle), path: traverse(.51), detailPath: traverse(.24), signedSource: thing.source};
}

function nativeLine(thing) {
  let longest;
  let length = 0;
  for (const path of thing.paths) {
    for (let index = 1; index < path.length; index += 1) {
      const segment = [path[index - 1], path[index]];
      const extent = norm(sub(segment[1], segment[0]));
      if (extent <= length) continue;
      longest = segment;
      length = extent;
    }
  }
  if (!longest) {
    const anchor = thing.paths.flat()[0];
    return {kind: "point", anchor, basis: null, surface: null, path: [anchor], detailPath: [anchor], signedSource: thing.source};
  }
  const [from, toward] = longest;
  const u = unit(sub(toward, from));
  return {kind: "line", anchor: mix(from, toward, .5), basis: [u], surface: null,
    path: longest, detailPath: longest, signedSource: thing.source};
}

function materialBinding(thing, appointment) {
  const binding = appointment?.placementing ?? appointment;
  if (!binding) return null;
  if (binding.thing !== thing.id || !exact(binding.source) || !close(binding.nativeOrigin, thing.frame?.origin) ||
      !equal(binding.surface, thing.paths)) return false;
  if (thing.id === "seat" && (binding.source !== "composition.json#/things/id=seat" ||
      binding.footingOpportunity?.extent !== .5 || binding.footingOpportunity?.station !== 12 ||
      binding.footingOpportunity?.source !== "operating-witness.json#/assembly/footings/0" ||
      binding.footingOpportunity?.qualification !== "prospective-only")) return false;
  return {placementing: fixed(binding), material: appointment.placementing ? fixed({
    term: appointment.term, turn: appointment.turn, source: appointment.source, revision: appointment.revision,
    material: appointment.material, phase: appointment.phase, text: appointment.text,
  }) : null};
}

function groundwardBinding(thing, snapshot, appointedResource) {
  const registered = snapshot?.things?.find(record => record.id === "groundward-file");
  if (!registered || thing.locator.id !== registered.id || thing.locator.source !== registered.source ||
      !equal(thing.anchor, registered.anchor) || !equal(thing.paths, registered.paths)) return null;
  const {id, source: materialSource, revision, label} = appointedResource ?? {};
  if (!exact(id) || !exact(materialSource) || !exact(revision) || !exact(label) ||
      (thing.id !== id && thing.id !== registered.id) ||
      (thing.registeredId && thing.registeredId !== id) || thing.source !== materialSource || thing.revision !== revision) return null;
  if (thing.resource && (thing.resource.id !== id || thing.resource.source !== materialSource || thing.resource.revision !== revision)) {
    return null;
  }
  return {registered, label, material: {id, source: materialSource, revision}};
}

/** Inaugural PRETEND reconstruction from the Human's named Thing and its exact native geometry. */
export function inscriptionPlacement(thing, {snapshot, appointment, material, appointedResource} = {}) {
  const refuse = reason => ({ok: false, id: thing?.id ?? null, reason});
  if (!exact(thing?.id) || !exact(thing.source) || !point(thing.anchor) || !Array.isArray(thing.paths) ||
      !thing.paths.length || !thing.paths.every(path => Array.isArray(path) && path.length && path.every(point))) {
    return refuse("The elected Thing has no exact native Placementing source.");
  }
  const resource = thing.locator ? groundwardBinding(thing, snapshot, appointedResource) : null;
  if (thing.locator && !resource) return refuse("The selected resource lacks its exact signed appointment or native Pointing locality.");
  const signed = resource ? null : snapshot?.things?.find(record => record.id === thing.id);
  const named = ["transverse-bar", "constitutional-seam", "ninth"].includes(thing.id) && snapshot ?
    Object.values(registeredInscriptionThings(snapshot) ?? {}).find(record => record.id === thing.id) : null;
  const registered = signed ?? named;
  if ((registered && (thing.source !== registered.source || !equal(thing.anchor, registered.anchor) ||
      !equal(thing.paths, registered.paths))) || (snapshot && !registered && !resource)) {
    return refuse("The elected Thing or appointed native geometry was substituted.");
  }
  const authored = materialBinding(thing, appointment ?? material);
  if (authored === false) return refuse("The authored Placementing substituted the Thing, native origin or surface.");
  const geometry = resource?.registered ?? thing;
  const found = nativeSurface(geometry);
  if (thing.id === "seat" && !found) return refuse("The native finite Seat-back surface is incomplete.");
  const placement = found ?? nativeLine(geometry);
  const staging = thing.id === "seat" ? {
    office: "STAGING FOR STANDING through the TWO/THREE SEAM",
    two: VAMP_SOURCES.cross.center, three: source.table.center,
    footingOpportunity: authored?.placementing.footingOpportunity ?? {
      extent: .5, source: "operating-witness.json#/assembly/footings/0", station: 12, qualification: "prospective-only",
    },
  } : null;
  const origin = {thing: geometry.id, source: geometry.source, revision: geometry.revision ?? snapshot?.revision ?? null,
    pittoning: geometry.anchor, nativeOrigin: geometry.frame?.origin ?? geometry.anchor, ...placement};
  if (resource) origin.material = resource.material;
  return fixed({
    ok: true, id: thing.id, source: thing.source, origin,
    headline: resource?.label ?? thing.name ?? thing.id, detail: thing.office ?? thing.standing ?? "",
    standing: thing.standing ?? null,
    relations: (thing.related ?? []).slice(), placementing: authored?.placementing ?? null,
    material: resource?.material ?? authored?.material ?? null, staging,
    scope: "originating Human's inaugural PRETEND · local native Placementing",
  });
}

function receivingProjection(aperture, bearing, resolution) {
  const basis = aperture?.basis;
  if (!point(aperture?.center) || !Array.isArray(basis) || basis.length !== 3 || !basis.every(point) ||
      basis.some(axis => Math.abs(norm(axis) - 1) > EPSILON) || !close(cross(basis[0], basis[1]), basis[2]) ||
      !point(bearing) || norm(bearing) < EPSILON) return null;
  const [u, v, n] = basis;
  const direction = unit(bearing);
  const incidence = dot(direction, n);
  const width = aperture.width;
  const height = aperture.height ?? aperture.width;
  if (![width, height, resolution.width, resolution.height].every(value => Number.isFinite(value) && value > 0) ||
      Math.abs(incidence) < EPSILON) return null;
  return value => {
    const relative = sub(value, aperture.center);
    const onPlane = sub(relative, times(direction, dot(relative, n) / incidence));
    return [resolution.width * (.5 + dot(onPlane, u) / width), resolution.height * (.5 - dot(onPlane, v) / height)];
  };
}

/** Resolve an exact origin into one receiving lens without writing a placement back. */
export function resolveInscriptionPlacement(placement, {project, aperture, bearing, resolution = {width: 780, height: 780},
    netting = null, deformation = 0} = {}) {
  const refuse = reason => ({ok: false, id: placement?.id ?? null, reason, origin: placement?.origin ?? null});
  if (!placement?.ok || !placement.origin || !exact(placement.source)) return refuse("The originating Placementing is unavailable.");
  if ((netting?.source && netting.source !== placement.source) || (netting?.thing && netting.thing !== placement.id)) {
    return refuse("Receiving Netting must retain the originating Thing and source.");
  }
  if (![resolution?.width, resolution?.height].every(value => Number.isFinite(value) && value > 0)) {
    return refuse("The receiving aperture has no measured Resolutioning.");
  }
  if (!Number.isFinite(deformation) || deformation < 0 || deformation > 1 ||
      (deformation > 0 && (!point(aperture?.basis?.[1]) || Math.abs(norm(aperture.basis[1]) - 1) > EPSILON))) {
    return refuse("SEVENTH readback requires an appointed receiving basis and bounded interpolation.");
  }
  const projection = project ?? receivingProjection(aperture, bearing, resolution);
  if (!projection) return refuse("The receiving Bearing has no signed incidence in the aperture.");
  const apply = value => projection(value.slice());
  const {origin} = placement;
  const anchor = apply(origin.anchor);
  const offsets = motorRegister.deformationTrial;
  const resolvePath = path => !deformation || path.length !== 2 ? path.map(apply) : offsets.map((offset, index) => {
    const position = mix(path[0], path[1], index / (offsets.length - 1));
    return apply(add(position, times(aperture.basis[1], offset * deformation)));
  });
  const baseline = resolvePath(origin.path);
  const detail = resolvePath(origin.detailPath);
  const surface = origin.surface?.map(apply) ?? null;
  if (!pixel(anchor) || !baseline.every(pixel) || !detail.every(pixel) || surface && !surface.every(pixel)) {
    return refuse("The appointed geometry is clipped at this receiving Bearing.");
  }
  const distance = norm(sub(baseline.at(-1), baseline[0]));
  const width = resolution.width;
  const height = resolution.height;
  const inside = [...baseline, ...detail, anchor].every(([x, y]) => x >= 0 && x <= width && y >= 0 && y <= height);
  const side = Math.min(width, height);
  const headline = origin.kind === "point" ? side * .044 : Math.min(side * .065, Math.max(side * .026, distance * .15));
  return {
    ok: true, id: placement.id, source: placement.source, origin: fixed(origin),
    anchor, baseline, detail, surface, readable: inside && (origin.kind === "point" || distance > 2),
    lettering: {headline, detail: headline * .57},
    resolution: fixed(resolution), bearing: bearing ? fixed(bearing) : null,
    netting: netting ? fixed(netting) : null,
    interpolation: {amount: deformation, source: "register.json#/deformationTrial",
      offsets: offsets.slice(), stations: VAMP_SOURCES.world.seventh[0].stations.slice(), mountedTransform: null},
  };
}

export function verifyInscriptionPlacement(origin, receiver, settings) {
  const conserved = origin?.ok && receiver?.ok && origin.id === receiver.id && origin.source === receiver.source &&
    equal(origin.origin, receiver.origin) && pixel(receiver.anchor) && receiver.baseline?.length > 0;
  if (!conserved) return false;
  return settings ? equal(resolveInscriptionPlacement(origin, settings), receiver) : true;
}
