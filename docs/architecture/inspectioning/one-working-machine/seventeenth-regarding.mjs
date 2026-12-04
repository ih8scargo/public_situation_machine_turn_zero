import rail from "../machine-atlas/third/rail-source.json" with {type:"json"};

export const SIXTEENTH_CHECKPOINT = "c59efae0b1d03854ef98fb531097f2e4571cab32";
const atlas = "docs/architecture/inspectioning/one-working-machine/";
const source = (file,fragment = null) => Object.freeze({revision:SIXTEENTH_CHECKPOINT,path:atlas+file,fragment});
const epsilon = 1e-8;
const add = (a,b) => a.map((v,i) => v+b[i]);
const sub = (a,b) => a.map((v,i) => v-b[i]);
const scale = (a,s) => a.map(v => v*s);
const dot = (a,b) => a.reduce((sum,v,i) => sum+v*b[i],0);
const length = point => Math.hypot(...point);
const mix = (a,b,t) => add(a,scale(sub(b,a),t));
const finite = point => Array.isArray(point) && point.length === 3 && point.every(Number.isFinite);

const afforded = [
  {id:"retained-purchase", plate:"A", label:"Bilateral and retained purchase", card:"resting-knee", source:source("fountain-geometry-sources.json"), model:"purchase"},
  {id:"knee-scissoring", plate:"B", label:"Particular scissoring WEDGING", card:"hip-placementings", source:source("fountain-geometry-sources.json"), model:"purchase"},
  {id:"table-staging", plate:"B", label:"Table and outer STAGING", card:"table", source:source("fifteenth-contraption-authority.json"), model:"purchase"},
  {id:"reliable-points", plate:"B", label:"Four Reliable Points", card:"table", source:source("fifteenth-contraption-authority.json"), model:"purchase"},
  {id:"here-square", plate:"C", label:"FOUR by FOUR HERE Square", card:"here-wedging", source:source("fourteenth-geometry-authority.json"), model:"purchase"},
  {id:"here-here", plate:"C", label:"HERE-HERE · Projectioning CROSS", card:"cross", source:source("fifteenth-contraption-authority.json"), model:"purchase"},
  {id:"pocketing", plate:"C", label:"Particular prospective Pocketing", card:"cross", source:source("fifteenth-contraption-authority.json"), model:"purchase"},
  {id:"lanterning", plate:"D", label:"Lanterning and emerging LEANING", card:"footings", source:source("sixteenth-geometry.mjs"), model:"purchase"},
  {id:"pinned-wall", plate:"E", label:"Pinned RE-STEP Wall", card:"pedal", source:source("fifteenth-contraption-authority.json"), model:"succession"},
  {id:"consequent-standing", plate:"F", label:"Consequent RE-ZIPPERED Standing", card:"crossing", source:source("fifteenth-contraption-authority.json"), model:"succession"},
  {id:"needle-obstruction", plate:"H", label:"Needle and complementary Bearing", card:"needle", source:source("sixteenth-geometry.mjs"), model:"succession"},
  {id:"finite-footing", plate:"D", label:"Little ROUNDING Footing", card:"footings", source:source("sixteenth-geometry.mjs"), model:"succession"},
  {id:"intermediate-holding", plate:"G", label:"Mixing Region and both LOCKINGS", card:"mixing", source:source("fourteenth-geometry-authority.json"), model:"succession"},
  {id:"onward-bends", plate:"H", label:"Onward and upstanding bends", card:"floor", source:source("fifteenth-theatre.mjs"), model:"succession"},
  {id:"gallery-succession", plate:"I", label:"Conjoint support through Gallery FLOORING", card:"gallery-door", source:source("fifteenth-theatre.mjs"), model:"succession"},
];

function pointFace(face,point) {
  const displacement = sub(point,face.center);
  const lateral = dot(displacement,face.tangent);
  const vertical = displacement[1];
  const normal = dot(displacement,face.normal);
  const spare = Math.min(face.halfWidth-Math.abs(lateral),vertical-face.rise[0],face.rise[1]-vertical);
  return {lateral,vertical,normal,spare,contained:Math.abs(normal) <= epsilon && spare >= -epsilon};
}

function lineFace(face,from,toward) {
  const direction = sub(toward,from);
  const rate = dot(direction,face.normal);
  if (Math.abs(rate) <= epsilon) return null;
  const t = dot(sub(face.center,from),face.normal)/rate;
  const point = mix(from,toward,t);
  const incidence = pointFace(face,point);
  return {t,point,...incidence,finite:t >= -epsilon && t <= 1+epsilon && incidence.contained};
}

function spanAt(index,t) {
  const from = rail.samples[index];
  const to = rail.samples[index+1];
  const point = mix(from.point,to.point,t);
  const delta = sub(to.point,from.point);
  return {
    from:from.id,to:to.id,fraction:t,point,railDistance:from.distance+t*(to.distance-from.distance),
    direction:scale(delta,1/length(delta)),
  };
}
function closestRail(point) {
  let best = null;
  for (let i=0;i<rail.samples.length-1;i++) {
    const from = rail.samples[i].point;
    const direction = sub(rail.samples[i+1].point,from);
    const t = Math.max(0,Math.min(1,dot(sub(point,from),direction)/dot(direction,direction)));
    const candidate = spanAt(i,t);
    const distance = length(sub(candidate.point,point));
    if (!best || distance < best.distance) best = {...candidate,distance};
  }
  return best;
}

function finiteNativeHits(face) {
  return rail.samples.slice(0,-1).flatMap((sample,i) => {
    const incidence = lineFace(face,sample.point,rail.samples[i+1].point);
    return incidence?.finite ? [spanAt(i,incidence.t)] : [];
  });
}

export function composeExteriorJoin(stand) {
  const {inner,outer} = stand.geometry;
  // The intervening region is between the two witnessed face planes, using
  // the stand's registered local section. No Tuple ordinal supplies a plane.
  const start = closestRail(inner.center);
  const nativeOuter = finiteNativeHits(outer);
  const nativeInner = finiteNativeHits(inner);
  const extension = sub(inner.center,start.point);
  const seam = sub(outer.center,inner.center);
  const extensionLength = length(extension);
  const span = length(seam);
  const continuity = extensionLength > epsilon && span > epsilon
    ? dot(extension,seam)/(extensionLength*span) : 1;
  return Object.freeze({
    id:stand.id,address:stand.address,station:stand.station,source:stand.source,
    region:{inner,outer,openInterval:[dot(inner.center,outer.normal),dot(outer.center,outer.normal)].sort((a,b) => a-b)},
    rail:{revision:rail.revision,source:{
      revision:SIXTEENTH_CHECKPOINT,path:"docs/architecture/inspectioning/machine-atlas/third/rail-source.json",
    },start,nativeInner,nativeOuter},
    trial:{points:[start.point,inner.center,outer.center],extensionLength,span,
      inwardInterpolation:lineFace(inner,start.point,inner.center),
      outwardInterpolation:lineFace(outer,inner.center,outer.center),continuity,
      nativeTangentAgreement:extensionLength > epsilon ? dot(start.direction,extension)/extensionLength : 1},
    standing:nativeOuter.length ? "Finite outer-face incidence; occupied continuity remains YELLOW." :
      "Native RAIL LINE ends short of this finite gathering plane or passes outside it. Signed candidate extension; mounted passage YELLOW.",
    receipt:null, authority:"regarding-only",
  });
}

export function furnishSeventeenthRegarding(inherited,{purchase,succession}) {
  const cards = new Map();
  for (const spec of afforded) {
    const predecessor = inherited.byCard.get(spec.card);
    const model = spec.model === "purchase" ? purchase : succession;
    const part = model?.paths?.find(path => path.id === spec.id);
    if (!predecessor || !part?.paths?.length || !part.paths.every(path => path.length && path.every(finite))) continue;
    const registration = model?.stations?.find(station => station.id === part.id);
    const point = registration?.point || part.point || part.paths[0][0];
    cards.set(spec.id,Object.freeze({...spec,address:`${predecessor.station.address}/seventeenth/${spec.id}`,
      origin:point, paths:part.paths, predecessor, office:predecessor.office, source:registration?.source ?? spec.source,
      standing:registration?.standing || part.standing || "Signed architectural comparison · Regarding only",
    }));
  }
  const stands = new Map(inherited.stands.map(stand => [stand.id,composeExteriorJoin(stand)]));
  const origin = inherited.stands[0]?.origin;
  const read = (id,address) => {
    const item = cards.get(id) || stands.get(id);
    return item?.address === address ? item : null;
  };
  const traverse = (from,to,direction,address) => {
    const next = inherited.navigate(from,to,direction,origin);
    if (!next.ok || next.stand.address !== address) return null;
    return stands.get(to);
  };
  return {cards,stands,read,traverse};
}

function printPoint(point) {
  return point.map(value => Number(value.toFixed(5))).join(", ");
}

export function renderExteriorGatheringPlate(inherited) {
  const joins = inherited.stands.map(composeExteriorJoin);
  const project = ([x,y,z]) => [251+49*x-10*z,398-43*y+14*z];
  const points = paths => paths.map(point => project(point).map(value => value.toFixed(2)).join(",")).join(" ");
  const polygon = (face,kind) => `<polygon class="${kind}" points="${points(face.corners)}"/>`;
  const traces = joins.map((join,i) => {
    const [x,y] = project(join.region.outer.center);
    return `    <g aria-label="${join.id}">${polygon(join.region.inner,"inner")}${polygon(join.region.outer,"outer")}` +
      `<polyline class="condition" points="${points(join.trial.points)}"/><circle cx="${x.toFixed(2)}" cy="${y.toFixed(2)}" r="4"/>` +
      `<text class="marker" x="${(x+7).toFixed(2)}" y="${(y-6).toFixed(2)}">${i+1}</text></g>`;
  }).join("\n");
  const readings = joins.map((join,i) => {
    const normal = printPoint(join.region.outer.normal);
    const y = 516+i*23;
    return `    <text x="39" y="${y}">${i+1}. ${inherited.byStand.get(join.id).title} · normal (${normal})</text>` +
      `<text x="436" y="${y}">${join.rail.start.from} → ${join.rail.start.to.split("/").at(-1)} · outer: ${join.rail.nativeOuter.length}</text>`;
  }).join("\n");
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 900 774" role="img" aria-labelledby="title description">
  <title id="title">Plate J · signed Exterior Gathering Stands</title>
  <desc id="description">The inherited continuous RAIL LINE sample chords and nine registered finite face pairs in one signed view. Dashed paths connect surveyed Rail spans to the inherited faces as bounded comparisons. Each outer native finite intersection count is shown separately.</desc>
  <style>
    text{font:14px system-ui,sans-serif;fill:#f1f0d9}
    .title{font:bold 27px system-ui,sans-serif}
    .marker{font:bold 12px system-ui,sans-serif;stroke:#142e35;stroke-width:3px;paint-order:stroke}
    .native,.condition,.inner,.outer{fill:none;stroke-width:1.7px;stroke-linejoin:round}
    .native{stroke:#a9e3c8}.inner{stroke:#a9c8e8}.outer,circle{stroke:#ffe2a5}
    .condition{stroke:#dfb2a5;stroke-dasharray:5 4}circle{fill:#142e35}
  </style>
  <rect width="900" height="774" fill="#142e35"/>
  <text class="title" x="39" y="52">Plate J · signed Exterior Gathering Stands</text>
  <text x="39" y="82">Exact Sixteenth predecessor ${SIXTEENTH_CHECKPOINT}</text>
  <text x="39" y="106">Inherited RAIL LINE chart ${rail.revision}</text>
  <text x="39" y="146">Green RAIL LINE · blue inner faces · gold outer faces · dashed conditional joins</text>
  <g>
    <polyline class="native" points="${points(rail.samples.map(sample => sample.point))}"/>
${traces}
  </g>
  <text x="39" y="483">Registered Thing and signed face normal</text>
  <text x="436" y="483">Closest continuous source span · native outer incidences</text>
${readings}
  <text x="39" y="744">Candidate connections are bounded Regarding. Installed occupation and material passage remain YELLOW.</text>
</svg>
`;
}
