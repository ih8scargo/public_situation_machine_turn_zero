// The signed half-space retains the original chart and ordinates.
// Intersections are sampled for presentation only.
export function sectionPlane(axis, offset, retained) {
  const coordinate = ["x","y","z"].indexOf(axis);
  const sign = retained === "positive" ? 1 : -1;
  if (coordinate < 0 || !Number.isFinite(offset)) return null;

  const distance = point => sign * (point[coordinate] - offset);
  const contains = point => distance(point) >= -1e-9;
  function intersection(a, b) {
    const t = distance(a) / (distance(a) - distance(b));
    return a.map((value, i) => i === coordinate ? offset : value + t * (b[i] - value));
  }

  function segment(a, b) {
    const first = contains(a);
    const last = contains(b);
    if (first && last) return [a,b];
    if (!first && !last) return null;
    const point = intersection(a,b);
    return first ? [a,point] : [point,b];
  }

  function face(points) {
    if (points.every(contains)) return points;
    return points.flatMap((current, i) => {
      const next = points[(i + 1) % points.length];
      const first = contains(current);
      const last = contains(next);
      return first === last ? (first ? [next] : []) : (first ? [intersection(current,next)] : [intersection(current,next),next]);
    });
  }

  return {contains, segment, face};
}
