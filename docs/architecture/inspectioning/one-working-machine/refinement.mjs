import { add, sub, times, center, dot, distance, valveSection, course } from "./model.mjs";

// These functions derive comparisons. Surveyed mounting remains a separate office.
export function resolution(data) {
  const ninth = data.perch.perchTrial.origin;
  const head = data.body.landmarks.head;
  const bearing = sub(head, ninth);
  const at = t => add(ninth, times(bearing, t));
  const groundY = data.world.eight[0][1];
  const monitor = data.world.stock["cb:monitor"].bounds;
  const planeZ = center(monitor)[2];
  const onMonitor = at((planeZ - ninth[2]) / bearing[2]);
  return {
    ninth, head, bearing, ground: at((groundY - ninth[1]) / bearing[1]), onMonitor,
    monitorInside: onMonitor.slice(0, 2).every((v, i) => v >= monitor[0][i] && v <= monitor[1][i]),
    signedMount: null
  };
}

export function gallery(data, register, throughAxis = "Z", opening = 0) {
  const seat = data.world.fixed.zero_one[2];
  const table = data.perch.table.center;
  const bridge = data.perch.bearings.priorBridge;
  const monitorZ = center(data.world.stock["cb:monitor"].bounds)[2];
  const zEdges = data.joints.axle.portal.map(p => p[2]);
  const valveZ = (zEdges[0] + zEdges[1]) / 2;
  const halfPortal = (zEdges[1] - zEdges[0]) / 2;
  const valveOffset = seat[2] - valveZ;
  const bridgeFromSeat = bridge.toward[2] - seat[2];
  const { through, bearingDegrees, crossingHalf } = register.refinement;
  const up = through * Math.tan(bearingDegrees * Math.PI / 180);
  const equalLegs = throughAxis === "X" ? [through, up, 0] : [0, up, through];
  const mouthTrial = sub(table, equalLegs);
  const compared = {
    "Staging Door": data.joints.mix.course[4], "Slate Door": data.joints.exchange.door.origin,
    "LONGHOUSE receiver": data.joints.exchange.longhouse.origin, "Bridge endpoint": bridge.toward
  };
  return {
    seat, table, bridge, monitorZ, valveZ, zEdges, halfPortal, valveOffset, bridgeFromSeat,
    residual: bridgeFromSeat + valveOffset - halfPortal,
    bridgeToMonitor: monitorZ - bridge.toward[2],
    straight: { from: mouthTrial, toward: table, legs: equalLegs, chord: Math.hypot(...equalLegs) },
    compared, misses: Object.fromEntries(Object.entries(compared).map(([k, p]) => [k, distance(p, mouthTrial)])),
    panOverlap: sub(...data.joints.axle.panOverlap.toReversed())[1],
    portal: valveSection(opening), crossing: {center: 0, material: [-crossingHalf, crossingHalf], axis: null},
    riseDegrees: bearingDegrees, quarterDegrees: 360 * register.dimensions.framingTurn,
    footingDegrees: 360 * register.dimensions.footingTurn,
    nextLandinging: null, commonLevel: null, threeEndpoints: null, actualCageEntrance: null
  };
}

export function issuing(data, register) {
  // The archived finite ribbon supports directional readback at its own station only.
  const station = course(data, "ribbon").find(frame => frame.id === register.refinement.issuingWitness);
  const {center: point, width, up, normal, vertices} = station;
  const widths = vertices.map(v => dot(sub(v, point), width));
  const thicknesses = vertices.map(v => dot(sub(v, point), up));
  const span = (values) => Math.max(...values) - Math.min(...values);
  const ordinate = times(width, span(widths) / 2);
  return { id: station.id, point, width, up, normal, vertices,
    line: [sub(point, ordinate), add(point, ordinate)],
    widthExtent: span(widths), thickness: span(thicknesses),
    aperture: null, receipt: null, payout: null, turn: null
  };
}

export function presentation(side, w, h, pixel) {
  const scale = Math.min(w, h) / side;
  const center = [w / 2, h / 2];
  return {center, scale, side,
    local: [(pixel[0] - center[0]) / scale, (center[1] - pixel[1]) / scale]};
}

export const roomFor = name => ({
  reading: name + " · File File TOWARD and Folder File FROM of the same ROOMING",
  effect: "Named fixture target for RE-BUCKLING TOWARD THIS ONE ROOMING. Authority and actual entry are still separate."
});

export function authority(actor, resource, valve, reference) {
  const allowedResult = actor !== "revoked";
  return {
    device: resource === "desktop" ? "Private desktop resource · unavailable on this phone fixture" :
      "Already furnished result · access governed by its own grant",
    access: allowedResult ? "Check scope, resource and revision on the authoritative boundary" :
      "Historical and collected readback withheld after revocation",
    valve: (valve ? "Open comparison" : "Closed comparison") + " · no transfer or charge",
    harbor: reference ? (allowedResult ? "Reference retained · recheck before reopening" : "Reference retained · reopen withheld") :
      "No retained reference",
    acquisition: "No material appointment, payout or receipt"
  };
}
