import authority from "./fourteenth-geometry-authority.json" with {type: "json"};

import measurements from "../machine-atlas/third/measurements.json" with {type: "json"};

const sourceDoors = measurements.reinspection.roomings;
const axes = [0, 2];
const epsilon = 1e-9;
const finitePoint = point => Array.isArray(point) && point.length === 3 && point.every(Number.isFinite);
const sub = (a, b) => a.map((value, axis) => value - b[axis]);
const add = (a, b) => a.map((value, axis) => value + b[axis]);
const translateHorizontally = (point, vector, factor) => point.map(
  (value, axis) => axis === 1 ? value : value + factor * vector[axis]
);

function signedConstraints(support, offset, low, high) {
  return axes.flatMap(axis => {
    const fixed = support.origin[axis] + offset[axis];
    const travel = support.delta[axis];
    if (fixed < low[axis] || fixed > high[axis]) return [0];
    if (travel > epsilon) return [(high[axis] - fixed) / travel];
    if (travel < -epsilon) return [(low[axis] - fixed) / travel];
    return [];
  });
}

export function composeFifteenthTheatre(theatre) {
  if (!theatre || theatre.doors?.length !== 8 || theatre.flooring?.length !== 9 ||
      !(theatre.setback > 0)) {
    throw new TypeError("SIX requires its eight registered Door supports and closed FLOORING");
  }

  const {low, high} = authority.enclosure;
  const origin = authority.landing.center;
  for (const [index, door] of theatre.doors.entries()) {
    const source = sourceDoors[index];
    if (door.id !== source.id || door.angle !== source.angle || !finitePoint(door.center) || !finitePoint(door.bearing) ||
        !door.corners?.every(finitePoint) || door.corners.length !== 4 ||
        !finitePoint(door.origin) || door.origin.some((value, axis) => value !== origin[axis])) {
      throw new TypeError("SIX includes a substituted Door, support or source");
    }
    if (door.bearing.some((value, axis) => value !== source.u[axis])) {
      throw new RangeError("An inherited signed Door Bearing was substituted");
    }
    const expected = add(origin, door.bearing.map(value => value * theatre.setback));
    if (door.center.some((value, axis) => Math.abs(value - expected[axis]) > epsilon)) {
      throw new RangeError("The Door center departs from its appointed signed Bearing");
    }
  }

  if (!theatre.flooring.every(finitePoint)) throw new TypeError("A FLOORING vertex lost its source");
  const flooringConstraints = theatre.flooring.flatMap(vertex =>
    signedConstraints({origin, delta: sub(vertex, origin)}, [0, 0, 0], low, high));
  const doorConstraints = theatre.doors.flatMap(door => door.corners.flatMap(corner =>
    signedConstraints({origin, delta: sub(door.center, origin)}, sub(corner, door.center), low, high)));
  const scale = Math.min(1, ...flooringConstraints, ...doorConstraints);
  if (!(scale > epsilon)) throw new RangeError("No positive signed receiving setback can carry these native widths");

  const setback = theatre.setback * scale;
  const flooring = theatre.flooring.map(vertex => translateHorizontally(origin, sub(vertex, origin), scale));
  const doors = theatre.doors.map(door => {
    const adjustment = door.bearing.map(value => value * (setback - theatre.setback));
    return {
      ...door,
      center: add(door.center, adjustment),
      corners: door.corners.map(point => add(point, adjustment)),
      sourceCenter: door.center,
      sourceCorners: door.corners,
      receivingOffset: adjustment
    };
  });

  const inWorld = point => point.every((value, axis) =>
    value >= low[axis] - epsilon && value <= high[axis] + epsilon);
  const conflicts = doors.filter(door => !door.corners.every(inWorld)).map(door => door.id);
  const inheritedConflicts = theatre.doors.filter(door => !door.corners.every(inWorld)).map(door => door.id);

  const scaleFloor = (point, factor) => point.map((value, axis) =>
    axis === 1 ? value : origin[axis] + (value - origin[axis]) * factor);
  const toReceivingFloor = point => scaleFloor(point, scale);
  const toSourceFloor = point => scaleFloor(point, 1 / scale);
  return {
    ...theatre,
    doors,
    flooring,
    setback,
    sourceSetback: theatre.setback,
    scale,
    inheritedConflicts,
    sourceFlooring: theatre.flooring,
    conflicts,
    nativeCommonEnvelope: conflicts.length === 0 && flooring.every(inWorld),
    fitment: "Finite receiving carriers, with installation and occupied passage separately unqualified.",
    fittedJambs: false,
    approachAuthority: false,
    derivation: "SIX → SEVEN bounded receiving setback, preserving the signed source bearings and jamb widths.",
    toReceivingFloor,
    toSourceFloor,
  };
}
