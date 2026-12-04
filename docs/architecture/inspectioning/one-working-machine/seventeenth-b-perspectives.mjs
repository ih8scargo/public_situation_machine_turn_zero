export const predecessor = "d97abd638e9f83c5d45fe5e491b0fd50e2e7fcba";

export const particularDeformation = Object.freeze({scissor:.65,bias:.2,operativeFoot:"left"});
export const views = Object.freeze(["plan","elevation","section"]);
const tolerance = 1e-8;
const subtract = (a,b) => a.map((value,i) => value-b[i]);
const interpolate = (a,b,t) => a.map((value,i) => value+t*(b[i]-value));
const dot = (a,b) => a.reduce((sum,value,i) => sum+value*b[i],0);
const negate = values => values.map(value => -value || 0);

const chart = Object.freeze({
  plan: {u:[1,0,0],v:[0,0,-1],normal:[0,1,0]},
  elevation: {u:[1,0,0],v:[0,1,0],normal:[0,0,1]},
  // The perpendicular comparison in a native Seat/Table world section.
  section: {u:[0,0,-1],v:[0,1,0],normal:[1,0,0]},
});

export function regardingBasis(view,role) {
  if (!views.includes(view) || !["ft","tf"].includes(role)) throw new RangeError("Use one registered perspective and LiveView");
  const basis = chart[view];
  if (role === "ft") return structuredClone(basis);
  return {u:negate(basis.u),v:[...basis.v],normal:negate(basis.normal)};
}

export function projectSigned(point,origin,basis) {
  const local = subtract(point,origin);
  return [dot(local,basis.u),dot(local,basis.v),dot(local,basis.normal)];
}

export function finiteSection(paths,plane) {
  const results = [];
  for (const path of paths) {
    if (path.length === 1) {
      if (Math.abs(dot(subtract(path[0],plane.origin),plane.normal)) <= tolerance) results.push(path);
      continue;
    }
    for (let i=1;i<path.length;i++) {
      const from = path[i-1];
      const toward = path[i];
      const a = dot(subtract(from,plane.origin),plane.normal);
      const b = dot(subtract(toward,plane.origin),plane.normal);
      if (Math.abs(a) <= tolerance && Math.abs(b) <= tolerance) results.push([from,toward]);
      else if (Math.abs(a) <= tolerance) results.push([from]);
      else if (Math.abs(b) <= tolerance) results.push([toward]);
      else if (a*b < 0) results.push([interpolate(from,toward,a/(a-b))]);
    }
  }
  const unique = new Map(results.map(path => [
    path.map(point => point.map(value => value.toFixed(9)).join(",")).sort().join(";"),path,
  ]));
  return [...unique.values()];
}

export function composePerspective({view,role,origin,registered,exercised=[],context=[]}) {
  const basis = regardingBasis(view,role);
  const signed = point => projectSigned(point,origin,basis);
  const plane = {origin,normal:basis.normal};
  const section = view === "section" ? finiteSection(registered,plane) : [];
  const sectionExercised = view === "section" ? finiteSection(exercised,plane) : [];
  return {basis,signed,plane,registered,exercised,context,section,sectionExercised};
}

const escape = text => String(text).replace(/[&<>"]/g,char => ({
  "&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;",
})[char]);
const points = paths => paths.flatMap(record => record.paths);
const fmt = value => Number.isFinite(value) ? Number(value.toFixed(6)) : value;

export function renderSeventeenthBPlateF(atRest,particular) {
  const rest = atRest.subjects.find(subject => subject.id === "knee-wedging");
  const change = particular.subjects.find(subject => subject.id === "knee-wedging");
  const context = points(atRest.paths.filter(record =>
    ["groundward","seated-pittoning","hip-reference","here-square","here-here","reliable-points","table-camera"].includes(record.id)));
  const discoveryExtent = [[atRest.table.center,atRest.reliable.centroid]];
  const panes = views.flatMap((view,i) => ["ft","tf"].map((role,j) => {
    const project = composePerspective({view,role,origin:rest.point,registered:rest.paths,
      exercised:change.paths,context});
    const all = [...rest.paths,...change.paths,...context,...discoveryExtent].flat().map(project.signed);
    const xs = all.map(sample => sample[0]);
    const ys = all.map(sample => sample[1]);
    const cx = (Math.max(...xs)+Math.min(...xs))/2;
    const cy = (Math.max(...ys)+Math.min(...ys))/2;
    const extent = Math.max(Math.max(...xs)-Math.min(...xs),2.39*(Math.max(...ys)-Math.min(...ys)),1);
    const scale = 465/extent;
    const gain = ([x,y,z]) => [246+(x-cx)*scale,132-(y-cy)*scale,z];
    const toSVG = (records,style) => records.map(path => {
      const samples = path.map(project.signed).map(gain);
      if (samples.length === 1) {
        const [[x,y]] = samples;
        return `<circle class="${style}" cx="${fmt(x)}" cy="${fmt(y)}" r="2.8"/>`;
      }
      return `<polyline class="${style}" points="${samples.map(([x,y]) => `${fmt(x)},${fmt(y)}`).join(" ")}"/>`;
    }).join("");
    const caption = `View ${role === "ft" ? "A" : "B"} · ${view}`;
    return `    <g transform="translate(${46+j*506},${132+i*228})" aria-label="${caption}">` +
      `<rect width="486" height="212" rx="7"/><text x="15" y="25">${caption}</text>` +
      toSVG(context,"reference")+toSVG(rest.paths,"rest")+toSVG(change.paths,"exercised")+
      toSVG(discoveryExtent,"discovery")+
      toSVG(project.section,"rest")+toSVG(project.sectionExercised,"exercised")+"</g>";
  })).join("\n");
  const finding = atRest.discovery.find(item => item.id?.includes("reliable")) ?? atRest.discovery[0];
  const offset = atRest.reliable.centroidOffset.map(fmt).join(", ");
  const findingLabel = escape(`${finding?.title ?? "Reliable references"} · signed Camera-axis displacement (${offset}).`);
  const retained = escape(`AT REST and the prospective scissoring share the originating PITTONING. Geometry source ${atRest.revision}.`);
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1090 945" role="img" aria-labelledby="title desc">
  <title id="title">Plate F · reciprocal Regarding and scissoring comparison</title>
  <desc id="desc">Three signed presentations of the same native registrations through Views A and B. The two LiveViews retain independent Regarding. The comparison does not issue material custody.</desc>
  <style>
    text{font:15px system-ui,sans-serif;fill:#f1eed7} .heading{font:bold 28px system-ui,sans-serif}
    rect{fill:#18383f;stroke:#527578} polyline{fill:none;stroke-linejoin:round;stroke-width:1.2}
    .reference{stroke:#7f9b9d;opacity:.58}.rest{stroke:#afe5cf}.exercised{stroke:#ffe0a5;stroke-dasharray:4 3}.discovery{stroke:#f4aeb2;stroke-width:2}
    circle.rest{fill:#afe5cf}circle.exercised{fill:#ffe0a5}circle.reference{fill:#7f9b9d}
  </style>
  <path d="M0,0 H1090 V945 H0Z" fill="#112a32"/>
  <text class="heading" x="46" y="55">Plate F · reciprocal Regarding and Particular Deformationing</text>
  <text x="46" y="88">Native references in blue-gray · AT REST in green · prospective scissoring in gold</text>
${panes}
  <text x="46" y="840">${retained}</text>
  <text x="46" y="867">Discovery · ${findingLabel} Mounted transfer remains YELLOW.</text>
  <text x="46" y="894">View B presents the same signed source and separate visual bearings. Neither view issues a physical receipt.</text>
  <text x="46" y="919">Exact Seventeenth predecessor ${predecessor}</text>
</svg>
`;
}
