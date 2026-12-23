import assert from "node:assert/strict"
import {readFileSync, writeFileSync} from "node:fs"
import {registerDoors} from "../../../../../assets/js/at-rest-gallery-plan.mjs"
import {across, inverse, vectorB, incidence, lantern} from "../../../../../assets/js/at-rest-bars.js"

const read = name => JSON.parse(readFileSync(new URL("../" + name, import.meta.url)))
const pointer = read("cr173-pointer-evidence.json")
const bars = read("cr173-bars-evidence.json")
const hailing = read("hailing-marble-cr166-a-b.json")
const gallery = read("groundward-gallery-cr164-a-b.json").native_comparisons_A_B
const previous = read("cr174-yt-evidence.json")
const wharf = JSON.parse(readFileSync(new URL("../../gobbs-resounding-wharf/verification.json", import.meta.url)))
const tolerance = 1e-9
const add = (a, b) => a.map((x, i) => x + b[i])
const sub = (a, b) => a.map((x, i) => x - b[i])
const scale = (v, k) => v.map(x => x * k)
const dot = (a, b) => a.reduce((sum, x, i) => sum + x * b[i], 0)
const cross = ([a,b,c], [d,e,f]) => [b*f-c*e, c*d-a*f, a*e-b*d]
const length = v => Math.hypot(...v)
const unit = v => scale(v, 1 / length(v))
const close = (a, b) => length(sub(a, b)) < tolerance
const xyz = (label, trace) => {
  const line = trace.split("\n").find(row => row.startsWith(label + " "))
  assert.ok(line, label)
  const point = line.slice(label.length + 1).split(", ").map(Number)
  assert.ok(point.length === 3 && point.every(Number.isFinite), label)
  return point
}

const surveyPath = "priv/grounding/eighteenth/responsive-registration.json"
const registeredDoors = JSON.parse(readFileSync(new URL("../../../../../" + surveyPath, import.meta.url))).doors
const plan = registerDoors(new Map(registeredDoors.map(door => [
  door.id, {id: door.id, registration: {bearing: door.bearing}}
])))
const center = points => scale(points.reduce(add, [0, 0, 0]), 1 / points.length)
const centers = new Map(registeredDoors.map(door => [door.id, center(door.points)]))
assert.ok(plan)
for (const [i, row] of plan.entries()) {
  assert.ok(Math.abs(row.survey - pointer.survey[i].survey) < tolerance)
  assert.equal(row.regular, pointer.survey[i].regular)
}

const seat = pointer.sourceComparison.seat
const monitor = pointer.sourceComparison.monitor
const firstTrace = bars.lanterns[0].a
const foot = xyz("Foot", firstTrace)
const table = sub(foot, [0, 0, 3])
const tableCamera = xyz("Fixed TABLE Camera", firstTrace)
const eye = xyz("EYE FROM", firstTrace)
const light = xyz("LIGHT FROM", firstTrace)
const face = bars.A29.face
assert.ok(close(centers.get("ROOMING/01"), pointer.sourceComparison.offsets[0].doorA))
const lattice = plan.flatMap((row, index) => {
  const bug = lantern(row, table, monitor)
  const trace = bars.lanterns[index].a
  assert.equal(bug.id, bars.lanterns[index].id)
  return ["T", "W"].map(ring => {
    const point = bug[ring]
    assert.ok(length(sub(point, xyz(ring + " head", trace))) < 1e-6)
    const anchor = ring === "T" ? table : [monitor[0], table[1], monitor[2]]
    return {
      address: row.door.id + "/" + ring,
      bug: bug.id, ring, anchorA: anchor, pointA: point, pointB: across(point),
      comparisonOffset: sub(point, anchor),
      monitorToWAnchor: ring === "W" ? sub(anchor, monitor) : null,
      eye: incidence({origin: eye, direction: sub(point, eye)}, face, 1),
      light: incidence({origin: light, direction: sub(point, light)}, face, 1),
      towardOwnDoor: incidence({origin: point, direction: sub(centers.get(row.door.id), point)}, face, 1),
      emitter: null, mountedSupport: null, evidencedLight: false,
      radiusFromSeat: length(sub([point[0], seat[1], point[2]], seat))
    }
  })
})
assert.deepEqual(lattice.filter(row => row.eye === "HIT").map(row => row.address), ["ROOMING/07/T"])
assert.deepEqual(lattice.filter(row => row.towardOwnDoor === "HIT").map(row => row.address), ["ROOMING/01/W"])
const unreachable = lattice.find(row => row.address === "ROOMING/06/T")
assert.equal(unreachable.eye, "MISS")
assert.equal(unreachable.light, "MISS")
assert.equal(unreachable.towardOwnDoor, "MISS")
assert.equal(lattice.filter(row => row.light === "HIT").length, 0)

function section([a, b, c, d]) {
  const u = unit(sub(b, a)), v = unit(sub(d, a))
  assert.ok(Math.abs(dot(u, v)) < tolerance)
  assert.ok(close(add(b, sub(d, a)), c))
  return {origin: a, u, v, n: cross(u, v), extent: [length(sub(b, a)), length(sub(d, a))]}
}

function finiteCut(first, second) {
  const direction = cross(first.n, second.n)
  const squared = dot(direction, direction)
  if (squared < tolerance) return {status: "parallel"}
  const point = scale(
    add(scale(cross(second.n, direction), dot(first.n, first.origin)),
      scale(cross(direction, first.n), dot(second.n, second.origin))), 1 / squared)
  const line = unit(direction)
  let low = -Infinity, high = Infinity
  for (const plane of [first, second]) {
    for (const [index, axis] of [plane.u, plane.v].entries()) {
      const at = dot(sub(point, plane.origin), axis)
      const along = dot(line, axis)
      const end = plane.extent[index]
      if (Math.abs(along) < tolerance) {
        if (at < -tolerance || at > end + tolerance) return {status: "outside finite sections"}
        continue
      }
      const bounds = [-at / along, (end - at) / along].sort((a, b) => a - b)
      low = Math.max(low, bounds[0])
      high = Math.min(high, bounds[1])
    }
  }
  if (high - low <= tolerance) return {status: "outside finite sections"}
  return {status: "finite line", ends: [add(point, scale(line, low)), add(point, scale(line, high))]}
}

function signedComparison(a, b, axis, pivotA, pivotB) {
  if (!close(pivotA, pivotB)) return {status: "different pivot"}
  if (dot(cross(b.u, b.v), b.n) < 1 - tolerance) return {status: "reflected basis"}
  if (Math.abs(dot(a.u, axis)) > tolerance || Math.abs(dot(b.u, axis)) > tolerance) {
    return {status: "nonperpendicular transverse lines"}
  }
  return {status: "detached section angle", degrees: Math.atan2(dot(axis, cross(a.u, b.u)), dot(a.u, b.u)) * 180 / Math.PI}
}

const aSlices = gallery.A.projection.slices
const bSlices = gallery.B.projection.slices
const [first, second] = aSlices.map(slice => section(slice.section))
const [firstB, secondB] = bSlices.map(slice => section(slice.section))
for (const [a, b] of [[first, firstB], [second, secondB]]) {
  assert.ok(close(across(a.origin), b.origin))
  for (const key of ["u", "v", "n"]) assert.ok(close(vectorB(a[key]), b[key]))
}
const cut = finiteCut(first, second)
assert.equal(cut.status, "outside finite sections")
const sightIncidences = aSlices.map(slice => {
  const [origin, endpoint] = slice.sight
  return incidence({origin, direction: sub(endpoint, origin)}, slice.section, 1)
})
assert.deepEqual(sightIncidences, ["HIT", "HIT"])
const postMargins = aSlices.map(slice => slice.post_section.margin)
assert.ok(postMargins.every(value => value < 0))
const axis = first.v
const trial = signedComparison(first, second, axis, first.origin, first.origin)
assert.ok(Math.abs(Math.abs(trial.degrees) - 36) < tolerance)
const adverseSections = [
  signedComparison(first, second, axis, first.origin, second.origin).status,
  signedComparison(first, {...second, n: scale(second.n, -1)}, axis, first.origin, first.origin).status,
  signedComparison(first, second, first.u, first.origin, first.origin).status,
  cut.status
]
assert.deepEqual(adverseSections, [
  "different pivot", "reflected basis", "nonperpendicular transverse lines", "outside finite sections"
])
const sectionResidual = Math.max(...aSlices.flatMap((slice, i) => slice.section.map((p, j) =>
  length(sub(p, inverse(bSlices[i].section[j]))))))
assert.ok(sectionResidual < tolerance)

const [firstTurn, secondTurn, exhausted] = previous.chain.steps
for (const [i, step] of [firstTurn, secondTurn].entries()) {
  assert.equal(step.receipt.turn, i + 1)
  assert.equal(step.account.issued, 1)
  assert.equal(step.account.remaining, 1 - i)
  assert.equal(step.account.pending, step.account.receipt)
  assert.deepEqual(step.roomRevisions, [2, 3, 4])
  assert.equal(step.tail.headComparison, step.head.comparisonReceipt)
  assert.equal(step.account.prepared, null)
  assert.equal(step.account.carried, 0)
  assert.equal(step.account.physicalPayout, null)
}
assert.deepEqual(secondTurn.accountBefore, firstTurn.account)
assert.deepEqual(exhausted.account, secondTurn.account)
for (const lane of [previous.chain, previous.held, previous.empty]) {
  const refusal = lane.steps.at(-1)
  assert.ok(refusal.refused)
  assert.deepEqual(refusal.account, refusal.accountBefore)
  assert.ok(lane.connected.rows.every(row => row.sequence === refusal.sequenceBefore && row.turn === refusal.prior))
}

const filed = hailing.ordinary.with_saved_two.evidence.find(row => row.method === "keyboard")
assert.ok(filed.exactReturn && filed.repeatNoReceipt)
assert.match(filed.aRead, /Saved TWO affords a separate receipt election/)
assert.match(filed.aRead, /Finite FOUR forward REFUSED/)
const fixture = Object.freeze({
  owner: "synthetic receiver from filed keyboard reading",
  occurrence: "CR-166 / saved TWO / keyboard",
  route: "/machine/at-rest",
  build: hailing.build,
  readout: filed.aRead,
  receiver: "rooming:pretend/01/pocketing/02"
})

function availability(input, station) {
  if (!input) return "quiet"
  if (input.owner !== station.owner) return "foreign"
  if (input.occurrence !== station.occurrence || input.build !== station.build) return "stale"
  if (input.receiver !== station.receiver || !input.readout) return "unavailable"
  return "available to Regard"
}

const checks = [
  [null, "quiet"], [fixture, "available to Regard"],
  [{...fixture, receiver: null}, "unavailable"],
  [{...fixture, owner: "other synthetic receiver"}, "foreign"],
  [{...fixture, occurrence: "earlier occurrence"}, "stale"], [null, "quiet"]
]
for (const [input, expected] of checks) assert.equal(availability(input, fixture), expected)

const data = {
  scope: "Detached PRETEND replay of public readings",
  nativeBuild: previous.served, seat, table, tableCamera, monitor, eye, light,
  plan: plan.map(({door, regular, survey, bearing}) => ({id: door.id, regular, survey, bearing, centerA: centers.get(door.id)})),
  lattice, fixedFace: face, fixture,
  sourceKeys: {
    doors: "cr173-pointer-evidence.json#/survey",
    registeredCenters: surveyPath,
    lattice: "cr173-bars-evidence.json#/lanterns and /A29/face",
    section: "groundward-gallery-cr164-a-b.json#/native_comparisons_A_B",
    hailing: "hailing-marble-cr166-a-b.json#/ordinary/with_saved_two",
    cuppingRearSupport: "../gobbs-resounding-wharf/verification.json#/local_geometry",
    custody: "cr174-yt-evidence.json#/chain/steps"
  },
  finite: {
    a: [first, second], b: [firstB, secondB], cornersA: aSlices.map(slice => slice.section),
    comparatorLines: aSlices.map(slice => slice.comparator), sights: aSlices.map(slice => slice.sight),
    translationAtoB: across([0,0,0]), axesAtoB: gallery.B.frame.axes,
    postMargins, sightIncidences, sectionResidual, trial, adverseSections, pairedCut: cut,
    lilyIntervals: gallery.A.lily.intervals, lilyEndpoints: gallery.A.lily.tube_endpoints,
    lilyTerminalTangents: gallery.A.lily.tube_tangents
  },
  cupping: {
    pointCount: 5,
    measuredReceiverPoints: null,
    purchasingFIVE: gallery.A.projection.fifth,
    purchasingPlane: gallery.A.projection.plane,
    preparedTWO: pointer.sourceComparison.prepared,
    preparedNearFace: pointer.sourceComparison.nearFace,
    preparedAxis: pointer.sourceComparison.axis,
    rearCupAlongRegard: wharf.local_geometry.cup_along_prepared_regard,
    localCylinderThreshold: wharf.local_geometry.local_cylinder_threshold,
    installedWharfJoin: wharf.local_geometry.public_installed_joint
  },
  replay: checks.map(([,result]) => result),
  inherited: {turn: 2, balance: 0, priorTurns: [1,2], newTurns: 0, newDebits: 0, newReceipts: 0}
}

const html = `<!doctype html>
<html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Gobbs · CR-175 PRETEND Regarding</title>
<style>
:root{color-scheme:light;--ink:#1f2c2a;--muted:#4a5d59;--line:#b9c9c1;--paper:#faf9f3;--accent:#006054}
*{box-sizing:border-box}body{margin:0;background:#e6ede7;color:var(--ink);font:16px/1.52 system-ui,sans-serif}
main{max-width:70rem;margin:auto;padding:clamp(1rem,4vw,3rem)}header{margin-bottom:1.5rem}
h1,h2,p{margin-top:0}h1{font-size:clamp(1.7rem,4vw,2.65rem);line-height:1.12;margin-bottom:.6rem}
h2{font-size:1.22rem;margin-bottom:.75rem} h3{font-size:1rem}
section{background:var(--paper);border:1px solid var(--line);border-radius:.7rem;padding:1rem;margin-bottom:1rem}
.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,28rem),1fr));gap:1rem}
.controls{display:flex;gap:.55rem;flex-wrap:wrap;margin-bottom:1rem}
button,select{font:inherit;color:inherit;background:white;border:1px solid #647d72;border-radius:.35rem;min-height:44px;padding:.35rem .7rem}
button[aria-pressed=true]{color:white;background:var(--accent)}button:disabled{opacity:.45}
:focus-visible{outline:3px solid #8b4600;outline-offset:2px}
svg{width:100%;max-height:21rem;background:#f0f3ec;border:1px solid var(--line);border-radius:.4rem}
table{width:100%;border-collapse:collapse;font-variant-numeric:tabular-nums}
th,td{text-align:left;border-bottom:1px solid var(--line);padding:.35rem .3rem;font-size:.9rem}
caption{text-align:left;font-weight:bold;margin:.6rem 0}.muted{color:var(--muted)}
pre{white-space:pre-wrap;overflow-wrap:anywhere;background:#edf2e9;padding:.7rem;border-radius:.3rem;margin:.7rem 0}
output{font-weight:700;color:var(--accent)}a{color:#004d43}ul{padding-left:1.3rem}
</style>
<main><header><h1>Coming Aboard at seated NINTH</h1><p>Gobbs · CR-175 · Detached PRETEND · AT REST YELLOW</p>
<p id="ledger">Inherited TURN 2 · balance 0. This Regarding records 0 new TURNs, debits and receipts.</p></header>
<div class="grid">
<section><h2>Frozen Gallery plan</h2><svg id="plan" viewBox="0 0 324 290" role="img" aria-label="Plan of the eight addresses at NINTH"></svg>
<p class="muted">Solid spokes show regular BAR headings. Dashed spokes reach the surveyed Door centers in the same orientation. The regular BAR radius is schematic.</p>
<p id="camera"></p><table><caption>Ordered ROOMING addresses</caption><thead><tr><th>Door</th><th>Regular</th><th>Survey</th><th>Center A</th></tr></thead><tbody id="doors"></tbody></table></section>
<section><h2>Lanterning address election</h2><label for="node">Address</label>
<div class="controls"><select id="node"></select><button id="clear-node" type="button">Clear election</button></div>
<svg id="lattice" viewBox="0 0 324 290" role="img" aria-label="Finite T and W offsets and the elected address"></svg>
<p class="muted">T anchors at TABLE. W starts from the Monitor’s plan position at TABLE height. Circles and squares mark prepared T/W addresses. The accent marks the selected projection.</p>
<output id="node-status" aria-live="polite">No address elected.</output><pre id="node-data" hidden></pre></section>
<section><h2>Hailing OUT-Reading-Menting</h2><label for="fixture">Filed reading replay</label>
<div class="controls"><select id="fixture"><option value="">Quiet</option><option value="valid">Saved TWO · filed Hailing</option><option value="unavailable">Unavailable receiver</option><option value="foreign">Foreign receiver</option><option value="stale">Stale occurrence</option></select>
<button id="inspect" type="button" disabled>Regard</button><button id="defer" type="button" disabled>Defer</button><button id="quiet" type="button">Return to quiet</button></div>
<output id="hailing-status" aria-live="polite">quiet</output><pre id="hailing-data" hidden></pre>
<p>BOBBINGING affords an offered Hailing. The held readout may be regarded with no receipt election. The existing native Receiving office controls that election separately.</p></section>
<section><h2>Two cupping dispositions for Regard</h2>
<p>FIVE points are requested. Their actual coordinates and correspondence remain open.</p>
<svg id="cups" viewBox="0 0 324 250" role="img" aria-label="Purchasing FIVE descent and prepared TWO approach shown in separate signed comparisons"></svg>
<ol><li><strong>Purchasing FIVE.</strong> Follow the furnished downward read toward the finite FOUR comparison. Its earlier forward test refused. The Wharf or Collar continuation needs one measured relation.</li>
<li><strong>Prepared TWO.</strong> Use the existing Near/Monitor comparison as the screen-facing approach. The preserved rear Cup is −.69 along its prepared Regard. The Valve Collar, Looking-FOR-Findinging, rear Seat and rear Computatorium remain candidate correspondences for the Human to regard.</li></ol></section>
</div>
<section><h2>Bellows paired sections</h2><svg id="bellows" viewBox="0 0 324 220" role="img" aria-label="Finite Bellows sections in x-z plan, sight lines, and Lily endpoints"></svg><p id="bellows-data"></p>
<p>The regular Gallery headings, signed Bellows section angle, WEDGING, 90° PINNING and Purchasing Angle retain their separate sources. The reported angle is a detached orientation comparison. The registered rectangles do not share a finite line and the Post falls outside both.</p></section>
<section><h2>Filed sources</h2><ul id="sources"></ul></section></main>
<script>
const data = ${JSON.stringify(data).replaceAll("<", "\\u003c")};
const checkAvailability = ${availability.toString()};
const id = value => document.getElementById(value);
const svgNS = "http://www.w3.org/2000/svg";
function shape(parent, tag, attrs, label) {
  const element = document.createElementNS(svgNS, tag);
  for (const [key, value] of Object.entries(attrs)) element.setAttribute(key, value);
  if (label) element.textContent = label;
  parent.append(element);
}
function line(parent, a, b, stroke, dash = "", width = 1.7) {
  shape(parent, "line", {x1:a[0],y1:a[1],x2:b[0],y2:b[1],stroke,"stroke-width":width,"stroke-dasharray":dash});
}
function label(parent, point, text) {
  shape(parent,"text",{x:point[0], y:point[1], fill:"#223935", "font-size":12},text);
}
function dotAt(parent, point, fill, radius = 4) {
  shape(parent,"circle",{cx:point[0],cy:point[1],r:radius,fill});
}
const fixed = document.getElementById("plan");
const planPoint = (deg, radius) => [162 + radius * Math.sin(deg * Math.PI / 180), 145 - radius * Math.cos(deg * Math.PI / 180)];
for (const [i, row] of data.plan.entries()) {
  const regular = planPoint(row.regular, 93), survey = planPoint(row.survey, 23 * Math.hypot(row.centerA[0]-data.seat[0], row.centerA[2]-data.seat[2]));
  line(fixed, [162,145], regular, "#496b64");
  line(fixed, [162,145], survey, "#8c5738", "3 4");
  dotAt(fixed, survey, "#8c5738", 3);
  label(fixed,[regular[0]+5,regular[1]-3],String(i+1).padStart(2,"0"));
  const tr = id("doors").insertRow();
  for (const cell of [row.id, row.regular.toFixed(1)+"°", row.survey.toFixed(2)+"°", row.centerA.map(x=>x.toFixed(2)).join(", ")]) tr.insertCell().textContent = cell;
}
dotAt(fixed, [162,145], "#006054", 6);
label(fixed,[170,161],"NINTH");
id("camera").textContent = "Registered TABLE Camera A ("+data.tableCamera.join(", ")+"). Seat A ("+data.seat.join(", ")+").";
const option = (select, value, name) => select.add(new Option(name, value));
option(id("node"), "", "No address");
for (const row of data.lattice) option(id("node"), row.address, row.address);
const position = p => [145 + (p[0]-3)*24, 145-(p[2]+3)*24];
function drawLattice() {
  const visual = id("lattice");
  visual.replaceChildren();
  const selected = data.lattice.find(row => row.address === id("node").value);
  for (const row of data.lattice) {
    const p = position(row.pointA), origin = position(row.anchorA);
    const active = selected === row;
    const style = active ? "#006054" : row.ring === "T" ? "#657d76" : "#967155";
    line(visual, origin, p, style, active ? "" : "2 4", active ? 3 : 1.1);
    if (row.ring === "T") dotAt(visual, p, style, active ? 6 : 4);
    else shape(visual,"rect",{x:p[0]-3.5,y:p[1]-3.5,width:7,height:7,fill:style});
  }
  label(visual,[15,23],"T / W plan · chart A");
  const panel = id("node-data"); panel.hidden = !selected;
  if (!selected) {id("node-status").textContent = "No address elected."; panel.textContent = ""; return;}
  id("node-status").textContent = selected.address + " · selected for projection";
  panel.textContent = [
    selected.bug,
    "Finite Eye → Bug /02: "+selected.eye,
    "Finite Light → Bug /02: "+selected.light,
    "Bug → its surveyed Door through /02: "+selected.towardOwnDoor,
    "A: "+selected.pointA.map(x=>x.toFixed(5)).join(", "),
    "B: "+selected.pointB.map(x=>x.toFixed(5)).join(", "),
    selected.eye === "MISS" && selected.light === "MISS" && selected.towardOwnDoor === "MISS"
      ? "Unavailable on all three finite comparison segments."
      : "Finite comparison available for Regarding.",
    "Actual light: none evidenced. Physical emitter and support: held."
  ].join("\\n");
}
id("node").addEventListener("change",drawLattice);
id("clear-node").addEventListener("click",()=>{id("node").value="";drawLattice();});
drawLattice();
let offered = null;
function offer() {
  const fixture = data.fixture;
  const selection = id("fixture").value;
  const variations = {valid:{}, unavailable:{receiver:null}, foreign:{owner:"foreign synthetic receiver"}, stale:{occurrence:"earlier occurrence"}};
  offered = selection ? {...fixture, ...variations[selection]} : null;
  const result = checkAvailability(offered, fixture);
  id("hailing-status").textContent = result === "available to Regard" ? "offered · available to Regard" : result;
  id("inspect").disabled = result !== "available to Regard";
  id("defer").disabled = id("inspect").disabled;
  id("hailing-data").hidden = true;
  id("hailing-data").textContent = "";
}
id("fixture").addEventListener("change",offer);
id("inspect").addEventListener("click",()=>{
  if(checkAvailability(offered, data.fixture) !== "available to Regard") return;
  id("hailing-status").textContent = "regarded · held";
  id("hailing-data").textContent = offered.readout;
  id("hailing-data").hidden = false;
});
id("defer").addEventListener("click",()=>{
  id("hailing-status").textContent = "deferred";
  id("hailing-data").hidden = true;
  id("hailing-data").textContent = "";
});
id("quiet").addEventListener("click",()=>{id("fixture").value="";offer();});
const cups = id("cups");
const elevation = (p, scale, left, bottom, ground) => [left + (p[0]-ground)*scale,bottom-p[1]*scale];
const down = [[4.5,8,0],[4.5,6.5,1.5]].map(p=>elevation(p,18,50,205,3));
const five = elevation(data.cupping.purchasingFIVE,18,50,205,3);
line(cups,down[0],down[1],"#8c5738","",2);dotAt(cups,five,"#8c5738");
label(cups,[12,28],"Purchasing FIVE");
label(cups,[down[1][0]+6,down[1][1]],"DOWN");label(cups,[five[0]-10,five[1]+19],"FIVE");
const to = elevation(data.cupping.preparedTWO,42,222,225,3);
const from = elevation(data.cupping.preparedNearFace,42,222,225,3);
line(cups,from,to,"#006054","",2);dotAt(cups,to,"#006054");dotAt(cups,from,"#006054");
label(cups,[174,28],"Prepared TWO");label(cups,[from[0]-24,from[1]-8],"Near");label(cups,[to[0]+6,to[1]],"TWO");
line(cups,[158,12],[158,230],"#9aa99e","3 4");
const cylinder = elevation(data.cupping.localCylinderThreshold,42,222,225,3);
dotAt(cups,cylinder,"#645272");
label(cups,[cylinder[0]-43,cylinder[1]+17],"Local Cylinder");
label(cups,[12,244],"Separate A elevations · schematic origins");
const bellows = id("bellows");
const xz = p => [22+(p[0]-2.65)*62, 174-(p[2]+3)*54];
for (const [i, corners] of data.finite.cornersA.entries()) {
  const color = i ? "#8c5738" : "#006054";
  line(bellows,xz(corners[0]),xz(corners[1]),color,"",3);
  line(bellows,...data.finite.sights[i].map(xz),color,"3 4");
  label(bellows,[xz(corners[0])[0]+4,xz(corners[0])[1]-7],i?"36° FOR THERE":"0° FOR HERE");
}
for(const [i,p] of data.finite.lilyEndpoints.entries()) {
  dotAt(bellows,xz(p),"#645272");
  label(bellows,[xz(p)[0]-9,xz(p)[1]+14],"Lily "+(i+1));
}
id("bellows-data").textContent = "A/B inverse residual "+data.finite.sectionResidual.toExponential(2)+" · Post margins "+data.finite.postMargins.map(x=>x.toFixed(2)).join(" / ")+" · both own finite sights hit · common finite line absent.";
const baselineRoot = "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/05591e22030321e8eb1680c61cbcf54aa73dcc59/";
const hallwayRoot = baselineRoot + "docs/engineering/hardening-appliance-hallway/";
for(const [name,path] of Object.entries(data.sourceKeys)){
  const li = document.createElement("li"), link = document.createElement("a");
  link.textContent = name + " · " + path;
  link.href = path.startsWith("priv/")
    ? "https://github.com/ih8scargo/public_situation_machine_turn_zero/blob/ed7687086aa3a02ca5edbce42a83fad18980f74b/" + path
    : path.startsWith("../")
      ? hallwayRoot + path.slice(3).split("#")[0]
      : hallwayRoot + "gobbs-groundward-standing/" + path.split("#")[0];
  li.append(link); id("sources").append(li);
}
</script>
</html>
`
writeFileSync(new URL("regarding.html", import.meta.url), html)
writeFileSync(new URL("evidence.json", import.meta.url), JSON.stringify(data, null, 2) + "\n")
console.log("CR-175 PRETEND replay passed: 8 ordered doors, 16 T/W addresses, finite slice refusals, quiet/valid/adverse/quiet, inherited CR-174 controls.")
