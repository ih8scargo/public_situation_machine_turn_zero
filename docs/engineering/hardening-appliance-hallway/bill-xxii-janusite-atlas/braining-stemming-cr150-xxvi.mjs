import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { writeFileSync } from 'node:fs';

const native = 'c44b49b389076726d17292896b1ace8c958edbc8';
const cardPath = 'priv/grounding/twentieth/lawful-relationings.json';
const civicPath = 'priv/grounding/eighteenth/civic-registration.json';
const registerPath = 'docs/architecture/constitutional-invariants/register.json';
const registerCommit = '683c0a59085dd1accbfc13dc4e04bc60a2ec2032';
const read = (commit, path) => JSON.parse(execFileSync('git', ['show', commit + ':' + path], { encoding: 'utf8' }));
const { chart, squares } = read(native, cardPath);
const civic = read(native, civicPath).registration;
const registry = read(registerCommit, registerPath);

const add = (a, b) => a.map((n, i) => n + b[i]);
const sub = (a, b) => a.map((n, i) => n - b[i]);
const scale = (a, factor) => a.map(n => n * factor);
const dot = (a, b) => a.reduce((sum, n, i) => sum + n * b[i], 0);
const cross = ([x, y, z], [a, b, c]) => [y * c - z * b, z * a - x * c, x * b - y * a];
const norm = a => Math.hypot(...a);
const unit = a => scale(a, 1 / norm(a));
const resolve = (origin, basis, local) => basis.reduce((p, axis, i) => add(p, scale(axis, local[i])), origin);
const local = (origin, basis, point) => basis.map(axis => dot(axis, sub(point, origin)));
const toB = point => resolve(chart.table, chart.basis, sub(point, chart.native));
const toA = point => add(chart.native, local(chart.table, chart.basis, point));
const epsilon = 1e-9;
const near = (a, b) => assert.ok(Math.abs(a - b) < epsilon, `${a} differs from ${b}`);
const fmt = x => String(Number(x.toFixed(11)));
const vector = point => point.map(fmt).join(' ');
const href = path => new URL(path, import.meta.url);
const names = ['C1', 'C2', 'C3', 'C4'];

const civicLetters = civic.inscription.letters.map(row => row.letter).join('');
const center = civic.inscription.letters[12];
assert.equal(center.id, 'inscription-letter-13');
const civicU13 = center.samples.find(sample => sample.purchase === 12.5).point;
const inscriptions = [
  ['THE PUBLIC SITUATION MACHINE', [3, 6, 9, 7], 'U'],
  ['THIS ONE MACHINE FOR EVERY ONE', [4, 3, 7, 3, 5, 3], 'N'],
  ['THIS ONE MACHINE FOUR EVERY ONE', [4, 3, 7, 4, 5, 3], 'N│E'],
];
assert.equal(civicLetters, inscriptions[0][0].replaceAll(' ', ''));
for (const [text, counts, middle] of inscriptions) {
  const compact = text.replaceAll(' ', '');
  assert.deepEqual(text.split(' ').map(word => word.length), counts);
  const k = Math.floor(compact.length / 2);
  assert.equal(compact.length % 2 ? compact[k] : compact[k - 1] + '│' + compact[k], middle);
}
assert.equal(inscriptions[2][0].replaceAll(' ', '').indexOf('U') + 1, 17);

const groundedHere = squares[0].center;
const here = [3, 2.4, -3];
const zeroeth = chart.native;
const roadU13 = [4.249314874098486, 2.5562088123840065, -1.7739490215114482];
const roadRemainder = 1.7960562856192914 - 0.44901407140482286;
const guide = [1, 0, 0];
const roadChord = sub(here, roadU13);
const guideMiss = norm(sub(roadChord, scale(guide, dot(roadChord, guide))));
near(norm(sub(here, zeroeth)), 2);
near(norm(roadChord), 1.7573815321559725);
near(roadRemainder, 1.3470422142144685);
near(guideMiss, 1.235962052378291);
near(dot(roadChord, [0, 1, 0]), -0.1562088123840066);
near(norm(sub(sub(toB(here), toB(roadU13)), resolve([0, 0, 0], chart.basis, roadChord))), 0);
near(dot(cross(...chart.basis.slice(0, 2)), chart.basis[2]), 1);

const stockFaces = squares.map(square => {
  const corners = (square.sourceBoundary ?? square.boundary).slice(0, 4);
  const [a, b, c, d] = corners;
  const edgeU = sub(b, a);
  const edgeV = sub(d, a);
  const normal = unit(cross(edgeU, edgeV));
  const basis = [unit(edgeU), unit(edgeV), normal];
  near(dot(basis[0], basis[1]), 0);
  near(norm(sub(c, add(a, add(edgeU, edgeV)))), 0);
  const centroid = scale(add(a, c), 0.5);
  return { ...square, corners, basis, centroid, signedCivicOffset: dot(sub(civicU13, centroid), normal) };
});
const rows = stockFaces.flatMap(face => face.corners.map((point, i) => {
  const origin = face.corners[0];
  const pLocal = local(origin, face.basis, point);
  const localInverse = norm(sub(resolve(origin, face.basis, pLocal), point));
  const b = toB(point);
  const chartInverse = norm(sub(toA(b), point));
  near(localInverse, 0);
  near(chartInverse, 0);
  return [face.id, names[i], vector(origin), ...face.basis.map(vector), vector(pLocal),
    vector(point), vector(b), vector(sub(face.centroid, point)), vector(sub(point, face.centroid)),
    vector(civicU13), vector(toB(civicU13)), fmt(face.signedCivicOffset), localInverse.toExponential(3),
    chartInverse.toExponential(3), 'YELLOW: common U13 origin to mounted face and finite receiver not registered'];
}));
assert.equal(rows.length, 16);

const byId = new Map(registry.records.map(record => [record.id, record]));
const additions = ['Five', 'Six', 'Seven', 'Eight', 'Nine']
  .map(n => registry['round' + n + 'Coverage'].authorizedDependencyAdditions);
function reachable(from, expanded = false, proposed = false) {
  const queue = [[from]];
  const seen = new Set([from]);
  for (const chain of queue) {
    const id = chain.at(-1);
    const next = [...byId.get(id).supportingThings, ...(expanded ? additions.flatMap(section => section[id] ?? []) : [])];
    if (proposed && id === 'CI-088') next.push('CI-085');
    for (const adjacent of next) {
      if (seen.has(adjacent)) continue;
      seen.add(adjacent);
      queue.push([...chain, adjacent]);
    }
  }
  return new Map(queue.map(chain => [chain.at(-1), chain]));
}
const path = (from, toward, expanded = false) => reachable(from, expanded).get(toward) ?? null;
function dependencyDelta(id, expanded = false) {
  const before = reachable(id, expanded);
  const after = reachable(id, expanded, true);
  return [...after.keys()].filter(candidate => !before.has(candidate)).sort();
}

assert.equal(byId.size, 145);
assert.equal(path('CI-088', 'CI-085'), null);
for (const id of ['CI-086', 'CI-091', 'CI-139']) assert.deepEqual(path(id, 'CI-085'), [id, 'CI-085']);
assert.equal(path('CI-141', 'CI-085'), null);
const expandedPath = path('CI-088', 'CI-085', true);
assert.deepEqual(expandedPath, ['CI-088', 'CI-083', 'CI-085']);
assert.deepEqual(dependencyDelta('CI-088'), ['CI-035', 'CI-036', 'CI-037', 'CI-038', 'CI-039', 'CI-085']);
assert.deepEqual(dependencyDelta('CI-141'), ['CI-085']);
assert.deepEqual(dependencyDelta('CI-088', true), []);
assert.deepEqual(dependencyDelta('CI-141', true), []);

const headings = ['source_face', 'ordered_reference_corner', 'face_origin_A', 'axis_U_A', 'axis_V_A', 'normal_A',
  'face_local_corner', 'point_A', 'point_B', 'corner_to_face_center_A', 'inverse_A', 'civic_U13_A',
  'civic_U13_B', 'signed_civic_U13_offset_from_face_plane', 'face_local_inverse_residual', 'chart_inverse_residual', 'operative_disposition'];
writeFileSync(href('./braining-stemming-cr150-xxvi.csv'), [headings, ...rows].map(row => row.join(',')).join('\n') + '\n');

const colors = ['#267357', '#90702f', '#295993', '#825a87'];
const guides = [
  {label:'Groundward', path:[groundedHere], color:colors[0]},
  {label:'Eye', path:[civic.eye], color:'#212b38'},
  {label:'ZEROETH origin → HERE', path:[zeroeth, here], color:'#212b38'},
  {label:'Prepared Road U13 → HERE', path:[roadU13, here], color:'#ba4528', dashed:true},
  {label:'Civic U13', path:[civicU13], color:'#6a2576'},
];
const roundtripColors = stockFaces.map((face, i) => ({
  path:[...face.corners, face.corners[0]], color:colors[i]
}));
function panel(x, y, chartName, label, axes, transport) {
  const all = [...roundtripColors, ...guides].map(item => ({...item, path:item.path.map(transport)}));
  const points = all.flatMap(item => item.path);
  const [ax, ay] = axes;
  const bounds = [ax, ay].map(axis => [Math.min(...points.map(p => p[axis])), Math.max(...points.map(p => p[axis]))]);
  const zoom = Math.min(204 / (bounds[0][1] - bounds[0][0]), 124 / (bounds[1][1] - bounds[1][0]));
  const place = p => [
    x + 143 + (p[ax] - (bounds[0][0] + bounds[0][1]) / 2) * zoom,
    y + 92 - (p[ay] - (bounds[1][0] + bounds[1][1]) / 2) * zoom,
  ];
  const drawing = all.map(({path, color, dashed}) => {
    const p = path.map(place);
    if (p.length === 1) return `<circle cx="${fmt(p[0][0])}" cy="${fmt(p[0][1])}" r="4" fill="${color}"/>`;
    return `<polyline points="${p.map(q=>q.map(fmt).join(',')).join(' ')}" fill="none" stroke="${color}" stroke-width="2" ${dashed?'stroke-dasharray="6 4"':''}/>`;
  }).join('');
  return `<rect x="${x}" y="${y}" width="286" height="168" rx="7" fill="#fff" stroke="#cfd6de"/><text x="${x+12}" y="${y+19}" class="panel">${chartName} · ${label}</text>${drawing}`;
}
const grid = [[0,2],[0,1],[2,1]];
const captions = ['Plan', 'Elevation', 'Transverse'];
const transforms = [p=>p,toB];
const panels = transforms.flatMap((transform, row) => grid.map((axes, col) =>
  panel(24+296*col, 62+178*row, row?'Chart B':'Chart A', captions[col], axes, transform))).join('');
const lex = inscriptions.map(([text, counts, middle], i) =>
  `<text x="26" y="${502+i*23}">${text}   ·   ${counts.join('–')}   ·   center ${middle}</text>`).join('');
const legend = stockFaces.map((face, i) =>
  `<text x="${26+220*i}" y="433" fill="${colors[i]}">${face.id}</text>`).join('');
writeFileSync(href('./braining-stemming-cr150-xxvi.svg'), `<svg xmlns="http://www.w3.org/2000/svg" width="930" height="650" viewBox="0 0 930 650" role="img" aria-labelledby="title desc">
<title id="title">CR-150 · Source planes, signed chart expressions and Inscriptioning centers</title>
<desc id="desc">Plan, elevation and transverse views show the same public Card stock in two signed charts, with a detached prepared Road comparison and three lexical centers.</desc>
<style>text{font:14px system-ui,sans-serif;fill:#182837}.title{font-size:24px;font-weight:700}.panel{font-weight:650}</style>
<rect width="930" height="650" fill="#f2f5f7"/>
<text x="24" y="34" class="title">CR-150 · Braining Stemming source comparison</text>
<text x="24" y="53">Public Card stock and source-registered references. Independent owner mounts remain open.</text>
${panels}
${legend}
<text x="26" y="456">Black: native HERE and Eye · purple point: civic U13 · dashed orange: prepared comparison</text>
${lex}
<text x="26" y="580">Space positions retain their textual word boundaries. FOR and FOUR remain the fourth word.</text>
<text x="26" y="603">Civic U13, prepared Road U13, and mounted U13 have separate source and fitment requirements.</text>
<text x="26" y="626">AT REST YELLOW · operative U13 Return remains NIL</text>
</svg>\n`);

console.log(JSON.stringify({
  rows: rows.length, civicU13_A: civicU13, civicU13_B: toB(civicU13),
  maximumLocalResidual: Math.max(...rows.map(row => Number(row[14]))),
  maximumChartResidual: Math.max(...rows.map(row => Number(row[15]))),
  signedCivicOffsets: Object.fromEntries(stockFaces.map(face => [face.id, face.signedCivicOffset])),
  roadRemainder, guideMiss, declaredDependency: null, expandedPath,
  declaredAdditionsFor088: dependencyDelta('CI-088'), declaredAdditionsFor141: dependencyDelta('CI-141'),
  expandedAdditionsFor088: dependencyDelta('CI-088', true), expandedAdditionsFor141: dependencyDelta('CI-141', true),
  declaredFrom141: path('CI-141', 'CI-085'), expandedFrom141: path('CI-141', 'CI-085', true)
}, null, 2));
