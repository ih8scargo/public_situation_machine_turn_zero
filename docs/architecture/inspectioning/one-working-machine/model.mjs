import { apparatus, around, yaw, pitch, distance } from "../machine-atlas/third/human/frames.js";
import { box, valveSection } from "../machine-atlas/third/conjoint/assembly.js";
import { compose, poses } from "../../../../assets/js/workshop/coming_aboard_composition.js";

export { box, valveSection, distance, yaw, pitch };
export const add = (a, b) => a.map((n, i) => n + b[i]);
export const sub = (a, b) => a.map((n, i) => n - b[i]);
export const times = (a, n) => a.map(x => x * n);
export const norm = a => times(a, 1 / Math.hypot(...a));
export const dot = (a, b) => a.reduce((sum, n, i) => sum + n * b[i], 0);
export const cross = ([x, y, z], [a, b, c]) => [y * c - z * b, z * a - x * c, x * b - y * a];
export const center = points => times(points.reduce(add), 1 / points.length);
export const length = points => points.slice(1).reduce((sum, p, i) => sum + distance(p, points[i]), 0);
export const initial = Object.freeze({
  view: "operating-view", lens: "common", thing: "eight", bearing: "around", yaw: -30,
  headYaw: 0, headPitch: 0, torso: 0, plane: "all", course: "ribbon", step: 0,
  stage: 0, face: "concave", actor: "origin", plan: "arrival",
  entrance: "yt", room: "ROOMING A", posture: "clasping", divisionPreview: false,
  joint: "gallery", disposition: "ground", throughAxis: "Z", opening: 0, piece: 0,
  device: "desktop", flatSize: 90, pointerU: 0, pointerV: 0, issueView: "point",
  draft: "THIS ONE", revision: 0, eligible: true, needleHeld: false,
  resource: "result", custodyValve: false, harborReference: null, harborNotice: ""
});

export function chart(register, world) {
  const { here, toward, quadrangling, crossing, atRestDegrees } = register.dimensions;
  const six = world.six[1][0] - world.six[0][0];
  const eight = world.eight[1][2] - world.eight[0][2];
  const bodyElevation = Math.atan(1 / Math.SQRT2) * 180 / Math.PI;
  return {
    here, toward, six, eight, quadrangling, crossing,
    margin: (six - here) / 2, A: [[0, 0], [here, here]], B: [[0, here], [here, 0]],
    referenceChord: here * Math.SQRT2, inheritedChord: six * Math.SQRT2,
    atRestDegrees, bodyElevation, sharedAzimuthDelta: bodyElevation - atRestDegrees,
    seamOrdinate: null, seatToSeam: null, mountedAxes: null
  };
}

export function embodied(data, state) {
  const { body, world } = data;
  const seat = world.fixed.zero_one[2];
  const pose = apparatus(body, seat, "A", 0, state.headYaw, state.headPitch);
  const pivot = pose.landmarks.hip;
  const tilt = vector => pitch(vector, state.torso);
  const landmarks = Object.fromEntries(Object.entries(pose.landmarks).map(([k, point]) =>
    [k, /seat|hip|knee|ankle|toe/i.test(k) ? point : around(point, pivot, tilt)]));
  const ray = tilt(pose.ray);
  const right = tilt(yaw(pitch([1, 0, 0], state.headPitch), state.headYaw));
  const up = norm(cross(ray, right));

  // A normalized carried glyph gives the orientation without mounting the actual Square.
  const glyph = add(landmarks.eye, ray);
  const carried = [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(([u, v]) =>
    add(glyph, add(times(right, .35 * u), times(up, .35 * v))));

  return { seat, contact: center(pose.patches.flat()), landmarks, ray, carried, right, up,
    uppermost: null, headZero: null };
}

export function course(data, type) {
  if (type === "rail") {
    return data.rail.samples.map(sample => {
      const normal = norm(sample.tangent);
      const width = norm(cross(sample.up, normal));
      return { id: sample.id, center: sample.point, width, normal, up: norm(cross(normal, width)),
        distance: sample.distance };
    });
  }
  return data.joints.mix.sectionFrames.map(frame => ({
    id: "R58 /" + frame.station, center: frame.center, width: frame.width_axis,
    normal: frame.normal, up: frame.thickness_axis, vertices: frame.vertices
  }));
}

export function compareArcStations(reference, trial, bounds, direction = 1) {
  const refusal = "The two arc courses need one verified sample at each Station 24–28 in the chosen order.";
  const validBounds = bounds?.length === 2 && bounds[0] === 24 && bounds[1] === 28;
  if (!validBounds || ![1, -1].includes(direction)) return {rows: [], maximum: null, refusal};
  const stations = Array.from({length: 5}, (_, i) => direction === 1 ? bounds[0] + i : bounds[1] - i);
  const ordered = samples => samples?.length === stations.length && stations.every((station, i) => {
    const item = samples[i];
    return item?.station === station && Array.isArray(item.point) && item.point.length === 3 && item.point.every(Number.isFinite);
  });
  if (!ordered(reference) || !ordered(trial)) return {rows: [], maximum: null, refusal};
  const byStation = new Map(trial.map(sample => [sample.station, sample.point]));
  const rows = reference.map(({station, point}) => {
    const particular = byStation.get(station);
    const displacement = sub(particular, point);
    return {station, reference: point, particular, displacement, magnitude: Math.hypot(...displacement),
      signedUp: displacement[1]};
  });
  const maximum = rows.reduce((largest, item) => item.magnitude > largest.magnitude ? item : largest);
  return {rows, maximum, refusal: null};
}

export function arcPair(data, register) {
  const { id, points = [], stations = [] } = data.world.seventh[0];
  const rises = register.deformationTrial ?? [];
  const reference = points.map((point, i) => ({station: stations[0] + i, point}));
  const trialSamples = rises.map((rise, i) => ({
    station: stations[0] + i,
    point: points[i] && add(points[i], [0, rise, 0])
  }));
  const comparison = compareArcStations(reference, trialSamples, stations);
  const trial = comparison.rows.map(row => row.particular);
  return {id, stations, points, trial, delta: comparison.refusal ? null : length(trial) - length(points),
    ...comparison};
}

export function planes(data) {
  const [a, b] = data.world.eight;
  const z = data.world.partitions.primary_Z;
  const monitor = data.world.stock["cb:monitor"].bounds;
  const monitorZ = center(monitor)[2];
  const rect = (lo, hi, at) => [[lo[0], lo[1], at], [hi[0], lo[1], at],
    [hi[0], hi[1], at], [lo[0], hi[1], at]];
  return {
    ground: [[a[0], a[1], a[2]], [b[0], a[1], a[2]], [b[0], a[1], b[2]], [a[0], a[1], b[2]]],
    shell: rect(a, b, z), monitor: rect(...monitor, monitorZ), depth: monitorZ - z
  };
}

export function arrivalStock(register, step) {
  return compose(poses[register.arrival[step][2]]);
}

export function custody(actor) {
  // These are fixture decisions for reading the architectural contract. This page has no sessions.
  const approvedDerivative = actor === "recipient";
  return {
    principal: { origin: "Originating Human · device A", return: "Same Human · device B",
      recipient: "Other Human · authorized TOWARD only", revoked: "Other Human · grant withdrawn" }[actor],
    projected: actor === "revoked" ? "Withheld · grant withdrawn" : "Authorized reference and projected result",
    source: approvedDerivative || actor === "revoked" ? "Withheld · check source authority separately" :
      "Eligible after server authorization · fixture only",
    here: approvedDerivative || actor === "revoked" ? "Own Groundward context · originating HERE remains private" :
      "Retained Groundward reference · device calibration stays separate",
    revision: actor === "revoked" ? "Recheck and refuse historical and Harbor readback" :
      "Resolve exact authorized revision · retain provenance",
    consequence: "No receipt · no newly acquired Standing"
  };
}
