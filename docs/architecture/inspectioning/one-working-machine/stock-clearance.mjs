import {add, scale as times, subtract as sub} from "../../../../assets/js/workshop/floatationing/renderer.js";

const tolerance = 1e-9;
const lerp = (a, b, t) => add(a, times(sub(b, a), t));

export function boxOf(points) {
  return [0, 1, 2].reduce(([lo, hi], i) => {
    const values = points.map(p => p[i]);
    lo.push(Math.min(...values));
    hi.push(Math.max(...values));
    return [lo, hi];
  }, [[], []]);
}

export function between(a,b,bounds) {
  // Ray slab intersection restricted to the finite segment [0, 1].
  let near = 0, far = 1;
  for (let i=0; i<3; i++) {
    const delta = b[i] - a[i];
    if (Math.abs(delta) < tolerance) {
      if (a[i] < bounds[0][i] - tolerance || a[i] > bounds[1][i] + tolerance) return null;
      continue;
    }
    const params = [bounds[0][i],bounds[1][i]].map(value => (value-a[i])/delta).sort((x,y)=>x-y);
    near = Math.max(near, params[0]);
    far = Math.min(far, params[1]);
    if (near > far + tolerance) return null;
  }
  return lerp(a,b,near);
}

export function clearance(ribbon, stock) {
  const refusals = [], uncertain = [];
  let minimum = Infinity;
  for (let i=1; i<ribbon.length; i++) {
    const a = ribbon[i-1], b = ribbon[i];
    const [lo,hi] = boxOf([...a.vertices,...b.vertices]);
    for (const [solid, [low,high]] of stock) {
      const margin = Math.max(...lo.map((v, j)=>Math.max(low[j]-hi[j], v-high[j])));
      minimum = Math.min(minimum,margin);
      if (margin > tolerance) continue;
      const centerHit = between(a.point,b.point,[low,high]);
      const cornerHit = a.vertices.map((corner,j)=>between(corner,b.vertices[j],[low,high])).find(Boolean);
      const record = { interval:[a.id,b.id], solid, margin, hit:centerHit ?? cornerHit ?? null };
      (record.hit ? refusals : uncertain).push(record);
    }
  }
  return { minimumSeparatingMargin:minimum, refusals, uncertain,
    clear:!(refusals.length || uncertain.length) };
}
