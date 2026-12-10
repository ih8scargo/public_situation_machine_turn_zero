import {readFileSync} from "node:fs";

export const eps = 1e-9;
export const add = (a, b) => a.map((x, i) => x + b[i]);
export const sub = (a, b) => a.map((x, i) => x - b[i]);
export const scale = (p, factor) => p.map(x => x * factor);
export const dot = (a, b) => a.reduce((sum, x, i) => sum + x * b[i], 0);
export const length = p => Math.hypot(...p);
export const unit = p => scale(p, 1 / length(p));
export const distance = (a, b) => length(sub(a, b));
export const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
export const det = ([u, v, n]) => dot(u, cross(v, n));
export const load = path => JSON.parse(readFileSync(path));
export const native = load(new URL("./native.json", import.meta.url));
export const earlier = path => load(new URL("../../inaugural-winding/evidence/" + path, import.meta.url));

export const bBasis = native.chart.unit_points.map(point => sub(point, native.chart.origin));
export const toB = point => bBasis.reduce((result, axis, i) =>
  add(result, scale(axis, point[i])), native.chart.origin);
export const fromB = point => bBasis.map(axis => dot(axis, sub(point, native.chart.origin)));
export const chart = (point, origin, basis) => basis.map(axis => dot(sub(point, origin), axis));

export function rotateX(point, radians) {
  const [x, y, z] = point;
  return [x, y * Math.cos(radians) - z * Math.sin(radians),
    y * Math.sin(radians) + z * Math.cos(radians)];
}

export function meet(corners, from, direction) {
  const [origin, next, , last] = corners;
  const u = sub(next, origin);
  const v = sub(last, origin);
  const normal = unit(cross(u, v));
  const signed = dot(normal, direction);
  if (Math.abs(signed) < eps) return {signed, parameter: null, margin: null};
  const parameter = dot(normal, sub(origin, from)) / signed;
  const point = add(from, scale(direction, parameter));
  const local = sub(point, origin);
  const uv = [dot(local, u) / dot(u, u), dot(local, v) / dot(v, v)];
  const margin = Math.min(uv[0], 1 - uv[0], uv[1], 1 - uv[1]);
  return {signed, parameter, point, uv, margin, inside: margin >= -eps, forward: parameter > eps};
}

export function slab([min, max], origin, direction, limits = [0, Infinity]) {
  let [lower, upper] = limits;
  for (const [axis, component] of direction.entries()) {
    if (Math.abs(component) < eps) {
      if (origin[axis] < min[axis] - eps || origin[axis] > max[axis] + eps) return null;
      continue;
    }
    const ends = [(min[axis] - origin[axis]) / component, (max[axis] - origin[axis]) / component].sort((a, b) => a - b);
    lower = Math.max(lower, ends[0]);
    upper = Math.min(upper, ends[1]);
    if (upper < lower - eps) return null;
  }
  return {entry: lower, exit: upper};
}

export function faceAt([[minX, minY], [maxX, maxY]], z) {
  return [[minX, minY, z], [maxX, minY, z], [maxX, maxY, z], [minX, maxY, z]];
}

export function bounds(points) {
  return [Math.min, Math.max].map(f => [0, 1, 2].map(i => f(...points.map(p => p[i]))));
}

export function stockHits(origin, direction, limits = [eps, Infinity]) {
  return Object.fromEntries(Object.entries(native.stock).flatMap(([name, box]) => {
    const result = slab(box, origin, direction, limits);
    return result ? [[name, result]] : [];
  }));
}
